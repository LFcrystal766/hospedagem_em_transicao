#!/usr/bin/env bash
# Troca a transcrição dos áudios do Groq (limite de 100 por dia desde 14/12/2026) para o OpenRouter, sem mudar código:
# a API já fala o formato de /audio/transcriptions, e o OpenRouter tem o mesmo endpoint. Roda na VPS como root.
#
# Usa uma chave NOVA do OpenRouter, só para a transcrição e com limite de crédito (nunca a chave da Crystal).
# A chave é digitada sem aparecer na tela e não vai para o histórico.
#
# Ordem: (1) testa a chave nova com 1 s de apito, de dentro do container da API, sem mudar nada; (2) pede SIM;
# (3) aplica só no serviço da API com `docker service update` (nunca `app-subir`); (4) guarda no .externos, com cópia
# do arquivo antigo; (5) confere no container novo.
# Volta: docker service rollback crystal_app_app_api   (e, se quiser, copiar de volta o .externos.antes-openrouter-*)
set -uo pipefail
API=crystal_app_app_api
EXT=/root/crystal/app/.externos
URL=https://openrouter.ai/api/v1/audio/transcriptions
MODELO="${MODELO:-openai/whisper-large-v3-turbo}"
PRECO_HORA="${PRECO_HORA:-0.012}"

container() { docker ps -q -f "name=${API}\." | head -1; }

read -r -d '' TESTE <<'JS'
const url = process.env.TRANSCRIPTION_API_URL || "https://api.groq.com/openai/v1/audio/transcriptions";
const key = process.env.TRANSCRIPTION_API_KEY;
const modelo = process.env.TRANSCRIPTION_MODEL || "whisper-large-v3-turbo";
if (!key) { console.log("  SEM chave dentro do container"); process.exit(0); }
const taxa = 16000, n = taxa, b = Buffer.alloc(44 + n * 2);
b.write("RIFF", 0); b.writeUInt32LE(36 + n * 2, 4); b.write("WAVE", 8); b.write("fmt ", 12); b.writeUInt32LE(16, 16);
b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(taxa, 24); b.writeUInt32LE(taxa * 2, 28); b.writeUInt16LE(2, 32);
b.writeUInt16LE(16, 34); b.write("data", 36); b.writeUInt32LE(n * 2, 40);
for (let i = 0; i < n; i++) b.writeInt16LE(Math.round(8000 * Math.sin((2 * Math.PI * 440 * i) / taxa)), 44 + i * 2);
const f = new FormData();
f.append("file", new Blob([b], { type: "audio/wav" }), "audio.wav");
f.append("model", modelo); f.append("language", "pt"); f.append("response_format", "json");
const destino = new URL(url.endsWith("/audio/transcriptions") ? url : url.replace(/\/+$/, "") + "/audio/transcriptions");
console.log(`  destino: ${destino.host}  modelo: ${modelo}  chave: ${key.slice(0, 6)}... (${key.length} caracteres)`);
try {
  const r = await fetch(destino, { method: "POST", headers: { authorization: `Bearer ${key}` }, body: f, signal: AbortSignal.timeout(30000) });
  console.log(`  resposta HTTP: ${r.status}`);
  for (const [h, v] of r.headers) if (/ratelimit|retry-after/i.test(h)) console.log(`  ${h}: ${v}`);
  const corpo = await r.text();
  let j = null; try { j = JSON.parse(corpo); } catch {}
  if (!r.ok) {
    const m = j ? `${j.error?.code ?? ""} ${j.error?.message ?? ""}` : corpo;
    console.log(`  erro do serviço: ${String(m).replace(/(gsk_|sk-or-)[A-Za-z0-9_-]+/g, "[chave]").slice(0, 300)}`);
  } else if (j && typeof j.text === "string") {
    console.log(`  RESPOSTA_OK: o serviço aceitou a chave e devolveu texto (${j.text.trim().length} caracteres)${j.usage?.cost !== undefined ? `, custo US$ ${j.usage.cost}` : ""}`);
  } else console.log("  resposta 200 sem o campo text: formato inesperado");
} catch (e) { console.log(`  falha de rede: ${e.name} ${String(e.cause?.code ?? "")}`); }
JS

C=$(container)
[ -n "$C" ] || { echo "Container da API não encontrado. Nada mudou."; exit 1; }

if [ "${USAR_CHAVE_DA_CRYSTAL:-}" = "1" ]; then
  # Decisão do dono (17/12/2026): a mesma chave da Crystal. Lida do serviço da Crystal, sem aparecer na tela.
  K=$(docker service inspect crystal_app_app_crystal --format '{{range .Spec.TaskTemplate.ContainerSpec.Env}}{{println .}}{{end}}' 2>/dev/null | sed -n 's/^OPENROUTER_API_KEY=//p' | head -1)
  if [ -z "$K" ]; then
    CC=$(docker ps -q -f "name=crystal_app_app_crystal\." | head -1)
    [ -n "$CC" ] && K=$(docker exec "$CC" printenv OPENROUTER_API_KEY 2>/dev/null)
  fi
  echo "Usando a chave do OpenRouter da Crystal (lida do serviço, não aparece na tela)."
else
  read -rsp "Cole a chave NOVA do OpenRouter, só da transcrição (não aparece na tela) e aperte Enter: " K; echo
fi
K=$(printf '%s' "$K" | tr -d '[:space:]')
case "$K" in sk-or-*) ;; *) echo "Isso não parece chave do OpenRouter (começa com sk-or-). Nada mudou."; exit 1 ;; esac

echo
echo "== 1. Teste com a chave, sem mudar nada no servidor"
export TRANSCRIPTION_API_KEY="$K"
saida=$(docker exec -i -e TRANSCRIPTION_API_KEY -e "TRANSCRIPTION_API_URL=$URL" -e "TRANSCRIPTION_MODEL=$MODELO" "$C" node --input-type=module <<<"$TESTE" 2>&1)
echo "$saida"
if ! printf '%s' "$saida" | grep -q "RESPOSTA_OK"; then
  unset K TRANSCRIPTION_API_KEY
  echo "O teste não passou. NADA mudou no servidor. Me mande a saída acima."
  exit 1
fi

echo
read -rp "== 2. Teste ok. Trocar a transcrição para o OpenRouter agora? A API reinicia (uns 30 s). Digite SIM: " ok
if [ "$ok" != "SIM" ]; then unset K TRANSCRIPTION_API_KEY; echo "Nada mudou."; exit 0; fi

echo
echo "== 3. Aplicando só no serviço da API"
if ! docker service update \
  --env-add "TRANSCRIPTION_API_URL=$URL" \
  --env-add "TRANSCRIPTION_MODEL=$MODELO" \
  --env-add "TRANSCRIPTION_API_KEY=$K" \
  --env-add "TRANSCRIPTION_PRICE_PER_HOUR_USD=$PRECO_HORA" \
  "$API" > /dev/null; then
  unset K TRANSCRIPTION_API_KEY
  echo "A atualização do serviço falhou. Volta: docker service rollback $API"
  exit 1
fi
echo "  serviço atualizado"

echo
echo "== 4. Guardando no $EXT (para não se perder numa próxima publicação)"
if [ -f "$EXT" ]; then
  copia="$EXT.antes-openrouter-$(date +%Y%m%d-%H%M)"
  cp -p "$EXT" "$copia" && echo "  cópia do arquivo antigo: $copia"
fi
(
  umask 077
  { [ -f "$EXT" ] && grep -vE '^TRANSCRIPTION_(API_URL|API_KEY|MODEL|PRICE_PER_HOUR_USD)=' "$EXT"; true; } > "$EXT.tmp"
  printf 'TRANSCRIPTION_API_URL=%s\nTRANSCRIPTION_MODEL=%s\nTRANSCRIPTION_API_KEY=%s\nTRANSCRIPTION_PRICE_PER_HOUR_USD=%s\n' \
    "$URL" "$MODELO" "$K" "$PRECO_HORA" >> "$EXT.tmp"
  mv "$EXT.tmp" "$EXT" && chmod 600 "$EXT"
) && echo "  gravado"
unset K TRANSCRIPTION_API_KEY

echo
echo "== 5. Conferência no container novo (o mesmo teste, agora com o que está no serviço)"
for i in $(seq 1 24); do
  N=$(container)
  if [ -n "$N" ] && [ "$N" != "$C" ]; then break; fi
  sleep 5
done
N=$(container)
if [ -z "$N" ] || [ "$N" = "$C" ]; then
  echo "  o container novo ainda não subiu; rode de novo daqui a 1 minuto: docker service ps $API"
  exit 1
fi
sleep 5
docker exec -i "$N" node --input-type=module <<<"$TESTE" 2>&1
echo
echo "Pronto. Quem recebeu o erro C07 pode tocar em \"Tentar de novo\". Volta, se precisar: docker service rollback $API"
