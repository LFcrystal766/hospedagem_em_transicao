#!/usr/bin/env bash
# Junta num ÚNICO arquivo .env todas as chaves de API, tokens, webhooks e segredos da VPS (pedido do dono, 17/12/2026).
# Roda na VPS como root.
#
# - Nenhum valor aparece na tela: só os nomes, que podem ir para o chat.
# - O .env sai CIFRADO com uma senha que você escolhe na hora (guarde a senha no Bitwarden). Para abrir: ver o fim.
# - O que está em claro fica só na memória (/dev/shm) e é apagado no fim, mesmo se der erro.
# - Só lê: não muda nada no app, no n8n nem no Chatwoot.
#
# O que entra: os arquivos de /root/crystal (.segredos, .externos, *.env, .backup-fora, .vigia, .painel-ips e os
# arquivos das stacks), o login do Docker no ghcr, o crontab, as variáveis de cada serviço do Docker, as credenciais
# do n8n (decifradas) e os fluxos dele, a lista de webhooks do n8n e os webhooks e robôs do Chatwoot.
set -uo pipefail
umask 077
BASE="${CRYSTAL_DIR:-/root/crystal}"
TS=$(date +%Y%m%d-%H%M)
W=$(mktemp -d "${TMP_SEGURO:-/dev/shm}/.recolher.XXXXXX") || { echo "não consegui criar a pasta temporária"; exit 1; }
trap 'rm -rf "$W"' EXIT
mkdir -p "$W/arquivos" "$W/servicos" "$W/n8n" "$W/chatwoot"
nome_arq() { printf '%s' "$1" | sed 's#^/##; s#/#__#g'; }

echo "== 1. Arquivos de configuração em $BASE"
n=0
while IFS= read -r f; do
  cp -p "$f" "$W/arquivos/$(nome_arq "$f")" && n=$((n + 1))
done < <(find "$BASE" -maxdepth 3 -path "$BASE/backups" -prune -o -type f \( -name '.segredos*' -o -name '.externos*' \
  -o -name '*.env' -o -name '.backup-fora' -o -name '.vigia' -o -name '.painel-ips' -o -name '*.yaml' -o -name '*.yml' \) -print 2>/dev/null)
[ -f "${DOCKER_CFG:-/root/.docker/config.json}" ] && cp -p "${DOCKER_CFG:-/root/.docker/config.json}" "$W/arquivos/root__.docker__config.json" && n=$((n + 1))
crontab -l > "$W/arquivos/crontab-root.txt" 2>/dev/null && n=$((n + 1))
for f in /etc/cron.d/*; do [ -f "$f" ] && grep -qiE 'crystal|backup|vigia' "$f" && cp -p "$f" "$W/arquivos/$(nome_arq "$f")" && n=$((n + 1)); done
echo "  $n arquivos"

echo "== 2. Variáveis de cada serviço do Docker"
n=0
for s in $(docker service ls --format '{{.Name}}' 2>/dev/null); do
  {
    echo "# serviço: $s"
    echo "# imagem: $(docker service inspect "$s" --format '{{.Spec.TaskTemplate.ContainerSpec.Image}}' 2>/dev/null)"
    docker service inspect "$s" --format '{{range .Spec.TaskTemplate.ContainerSpec.Env}}{{println .}}{{end}}' 2>/dev/null
  } > "$W/servicos/$s.env"
  n=$((n + 1))
done
{ echo "# docker secrets (o Docker não devolve o valor; só os nomes)"; docker secret ls --format '{{.Name}}' 2>/dev/null
  echo "# docker configs"; docker config ls --format '{{.Name}}' 2>/dev/null; } > "$W/servicos/_secrets-e-configs.txt"
echo "  $n serviços"

echo "== 3. n8n: credenciais (decifradas), fluxos e webhooks"
cid=$(docker ps -q -f name=n8n_editor_n8n_editor | head -1)
if [ -n "$cid" ]; then
  for tipo in credentials workflow; do
    t=/tmp/.exp-$tipo-$$.json
    extra=""; [ "$tipo" = credentials ] && extra="--decrypted"
    if docker exec "$cid" n8n "export:$tipo" --all $extra --output="$t" >/dev/null 2>&1; then
      docker cp "$cid:$t" "$W/n8n/$tipo.json" >/dev/null 2>&1 && echo "  $tipo: ok" || echo "  $tipo: não copiei do container"
    else echo "  $tipo: o n8n recusou a exportação"; fi
    docker exec "$cid" rm -f "$t" >/dev/null 2>&1
  done
else echo "  editor do n8n não está rodando: credenciais e fluxos ficaram de fora"; fi
pg=$(docker ps -q -f name=n8n_postgres_n8n_postgres | head -1)
if [ -n "$pg" ]; then
  docker exec "$pg" psql -U postgres -d n8n_queue -A -F ' | ' -c \
    'select w.method, w."webhookPath", wf.name as fluxo, wf.active as ativo from webhook_entity w join workflow_entity wf on wf.id = w."workflowId" order by wf.name' \
    > "$W/n8n/webhooks.txt" 2>&1 && echo "  webhooks: ok" || echo "  webhooks: a consulta falhou (detalhe no arquivo)"
else echo "  banco do n8n não está rodando"; fi

echo "== 4. Chatwoot: webhooks, robôs e canais"
pg=$(docker ps -q -f name=crystal_atendimento_cw_postgres | head -1)
if [ -n "$pg" ]; then
  for q in "select id, account_id, url, webhook_type, subscriptions from webhooks" \
           "select id, name, outgoing_url from agent_bots" \
           "select i.id, i.name, c.webhook_url from inboxes i join channel_api c on c.id = i.channel_id where i.channel_type = 'Channel::Api'"; do
    echo "-- $q"; docker exec "$pg" psql -U chatwoot -d chatwoot -A -F ' | ' -c "$q" 2>&1; echo
  done > "$W/chatwoot/webhooks-e-robos.txt"
  echo "  ok"
else echo "  banco do Chatwoot não está rodando"; fi

echo
echo "== 5. Juntando tudo num único .env"
python3 -I - "$W" > "$W/crystal-tudo.env" <<'PY2' || { echo "não consegui montar o .env"; exit 1; }
import json, os, re, sys
W = sys.argv[1]
tudo, ordem = {}, []
def slug(t): return re.sub(r"[^A-Z0-9]+", "_", str(t).upper()).strip("_")[:60] or "SEM_NOME"
def por(chave, valor, fonte):
    valor = "" if valor is None else str(valor).replace("\n", "\\n")
    if chave in tudo:
        if tudo[chave][0] == valor: return
        chave = f"{chave}__{slug(fonte)}"
        if chave in tudo: return
    tudo[chave] = (valor, fonte); ordem.append(chave)
def env_de(caminho, fonte):
    for linha in open(caminho, errors="replace"):
        l = linha.strip()
        m = re.match(r"^-?\s*([A-Z][A-Z0-9_]*)\s*[=:]\s*(.*)$", l)
        if not m or l.startswith("#"): continue
        v = m.group(2).strip()
        if len(v) >= 2 and v[0] == v[-1] and v[0] in "\"'": v = v[1:-1]
        por(m.group(1), v, fonte)
for pasta in ("arquivos", "servicos"):
    d = os.path.join(W, pasta)
    for nome in sorted(os.listdir(d)) if os.path.isdir(d) else []:
        caminho = os.path.join(d, nome)
        fonte = nome.replace("__", "/")
        if nome.endswith("config.json"):
            try:
                for reg, a in (json.load(open(caminho)).get("auths") or {}).items():
                    if a.get("auth"): por(f"DOCKER_LOGIN_{slug(reg)}_BASE64", a["auth"], "login do Docker")
            except Exception: pass
        elif nome.startswith("crontab") or nome.startswith("_secrets"): continue
        else: env_de(caminho, fonte)
try:
    for c in json.load(open(os.path.join(W, "n8n", "credentials.json"))):
        base = f"N8N_CRED_{slug(c.get('name'))}"
        for k, v in (c.get("data") or {}).items():
            por(f"{base}__{slug(k)}", v if isinstance(v, str) else json.dumps(v), f"n8n: credencial {c.get('name')} ({c.get('type')})")
except Exception: pass
url_n8n = next((tudo[k][0] for k in ordem if k.startswith("WEBHOOK_URL")), "").rstrip("/")
try:
    for linha in open(os.path.join(W, "n8n", "webhooks.txt")):
        p = [x.strip() for x in linha.split(" | ")]
        if len(p) < 4 or p[0] == "method": continue
        por(f"N8N_WEBHOOK_{slug(p[2])}_{slug(p[0])}", f"{url_n8n}/webhook/{p[1]}", f"n8n: fluxo {p[2]} ({'ativo' if p[3] == 't' else 'parado'})")
except Exception: pass
try:
    bloco = ""
    for linha in open(os.path.join(W, "chatwoot", "webhooks-e-robos.txt")):
        if linha.startswith("-- "): bloco = linha; continue
        p = [x.strip() for x in linha.split(" | ")]
        if len(p) < 3 or p[0] == "id" or not p[0].isdigit(): continue
        if "from webhooks" in bloco: por(f"CHATWOOT_WEBHOOK_{p[0]}_URL", p[2], f"Chatwoot: webhook da conta {p[1]}")
        elif "agent_bots" in bloco: por(f"CHATWOOT_ROBO_{slug(p[1])}_URL", p[2], "Chatwoot: robô")
        elif "channel_api" in bloco: por(f"CHATWOOT_CANAL_{slug(p[1])}_WEBHOOK_URL", p[2], "Chatwoot: canal API")
except Exception: pass
sb = "https://hwbllqepvhddakszqdbk.supabase.co/functions/v1"
for f in ("crystal_assiny_webhook_ingest", "crystal_guru_webhook_ingest", "crystal_paypal_webhook_ingest"):
    por(f"SUPABASE_WEBHOOK_{slug(f)}", f"{sb}/{f}", "Supabase: Edge Function que recebe webhook (endereço público)")
print("# Crystal: todas as chaves, tokens, webhooks e segredos da VPS, num arquivo só.")
print("# GUARDE NO BITWARDEN E APAGUE ESTA CÓPIA. Nunca no GitHub (o repositório é público), nunca no chat.")
print("# Quando a mesma chave aparece com valores diferentes, a segunda ganha o sufixo __<fonte>.")
fonte_atual = None
for k in ordem:
    v, fonte = tudo[k]
    if fonte != fonte_atual:
        print(f"\n# --- {fonte}"); fonte_atual = fonte
    print(f"{k}={v}")
print("""
# --- Fora da VPS (não dá para ler daqui): preencher à mão a partir de cada painel
# CLOUDFLARE_API_TOKEN=          (Cloudflare > My Profile > API Tokens)
# HOSTINGER_API_TOKEN=           (hPanel > API)
# GITHUB_TOKEN=                  (GitHub > Settings > Developer settings; o do ghcr já está acima em DOCKER_LOGIN_*)
# SUPABASE_ANON_KEY=             (Supabase > Project Settings > API)
# SUPABASE_ACCESS_TOKEN=         (Supabase > Account > Access Tokens)
# SUPABASE_EDGE_FUNCTION_SECRETS (Supabase > Edge Functions > Secrets; o painel não mostra o valor depois de salvo)
# ASSINY_WEBHOOK_SECRET=         (Assiny > Integrações > Webhooks)
# PAYPAL_CLIENT_ID= / PAYPAL_SECRET=  (PayPal Developer > Apps)
# STAPE_API_KEY=                 (Stape > Account)
# RESEND_API_KEY (se não apareceu acima: Resend > API Keys)""")
PY2
echo "  $(grep -cE '^[A-Z]' "$W/crystal-tudo.env") chaves no arquivo"

echo
echo "== 6. Os nomes que entraram (sem valor: pode colar no chat)"
awk -F= '/^# --- /{ print "  " $0; next } /^[A-Z]/{ print "    " $1 }' "$W/crystal-tudo.env"

echo
echo "== 7. Cifrando. Escolha uma SENHA forte e guarde no Bitwarden (sem ela o arquivo não abre)."
SAIDA="${SAIDA_DIR:-/root}/crystal-tudo-$TS.env"
if command -v age >/dev/null 2>&1; then
  OUT="$SAIDA.age"
  age -p -o "$OUT" "$W/crystal-tudo.env" || { rm -f "$OUT"; echo "A cifra falhou: nada ficou gravado."; exit 1; }
  ABRIR="age -d -o crystal-tudo.env $(basename "$OUT")"
else
  OUT="$SAIDA.enc"
  openssl enc -aes-256-cbc -pbkdf2 -iter 600000 -salt -in "$W/crystal-tudo.env" -out "$OUT" \
    || { rm -f "$OUT"; echo "A cifra falhou: nada ficou gravado."; exit 1; }
  ABRIR="openssl enc -d -aes-256-cbc -pbkdf2 -iter 600000 -in $(basename "$OUT") -out crystal-tudo.env"
fi
chmod 600 "$OUT"
echo
echo "Pronto: $OUT ($(du -h "$OUT" | cut -f1)). O que estava em claro já foi apagado da memória."
echo "Baixar no computador:   scp root@$(hostname -I 2>/dev/null | awk '{print $1}'):$OUT ."
echo "Abrir no computador:    $ABRIR"
echo "Depois de guardar no Bitwarden, apague da VPS e do computador:   shred -u $OUT"
