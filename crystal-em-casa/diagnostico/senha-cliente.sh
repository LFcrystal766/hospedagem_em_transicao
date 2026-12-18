#!/usr/bin/env bash
# Senha provisória para um cliente que não consegue criar a dele pelo código (pedido do dono, 18/12/2026).
# Roda na VPS como root:   bash senha-cliente.sh email@do.cliente
#   Cliente que nunca entrou (sem conta no app):
#                           bash senha-cliente.sh email@do.cliente --criar ID_DA_BASE "Nome" +5599999999999
#   O ID_DA_BASE, o nome e o telefone vêm da base (Supabase, app_verificar_login_email): a conta nasce igual à que o
#   primeiro acesso criaria (papel user, ativa, ligada ao contato da base). Se já existir conta ligada a esse contato
#   com outro e-mail, o e-mail dela passa a ser o da base (como o login faz) e ganha a senha.
#
# - Só mexe na senha de UMA conta de cliente (papel "user", nem equipe nem conta de revisão), e só depois de SIM.
# - A senha é gerada aqui, só com 10 números (sem maiúscula para o celular trocar), e aparece SÓ na sua tela.
# - No fim, o roteiro testa a senha nova na própria API, de dentro do servidor, e diz se ela funciona.
# - A senha é guardada do mesmo jeito que o app guarda (scrypt, N=131072, r=8, p=1), calculada dentro do container da API.
# - Para trocar depois, o cliente usa "Esqueci a senha" na tela de entrada (código no e-mail e senha nova).
# - O resto do login segue igual: compra ativa na base, conta não desligada e o OK na política no primeiro acesso.
set -uo pipefail
EMAIL=$(printf '%s' "${1:-}" | tr 'A-Z' 'a-z' | tr -d '[:space:]')
printf '%s' "$EMAIL" | grep -Eq '^[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}$' || { echo "uso: bash $0 email@do.cliente"; exit 1; }
PG=$(docker ps -q -f name=crystal_app_app_postgres | head -1)
API=$(docker ps -q -f name=crystal_app_app_api | head -1)
[ -n "$PG" ] && [ -n "$API" ] || { echo "O banco ou a API do app não está rodando. Nada mudou."; exit 1; }
psql_app() { docker exec -i "$PG" sh -c 'psql -U "${POSTGRES_USER:-postgres}" -d crystal_web_chat -v ON_ERROR_STOP=1 -At -F " | " "$@"' sh "$@"; }

CRIAR=""; CONTATO=""; NOME=""; TEL=""
if [ "${2:-}" = "--criar" ]; then
  CRIAR=1; CONTATO=$(printf '%s' "${3:-}" | tr 'A-F' 'a-f'); NOME="${4:-}"; TEL="${5:-}"
  printf '%s' "$CONTATO" | grep -Eq '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' || { echo "ID_DA_BASE inválido. Nada mudou."; exit 1; }
  [ "${#NOME}" -ge 2 ] && [ "${#NOME}" -le 120 ] || { echo "Nome com 2 a 120 caracteres. Nada mudou."; exit 1; }
  [ -z "$TEL" ] || printf '%s' "$TEL" | grep -Eq '^\+[1-9][0-9]{7,14}$' || { echo "Telefone no formato +5599999999999 (ou vazio). Nada mudou."; exit 1; }
fi

echo "== Conta no app"
linhas=$(psql_app -v email="$EMAIL" <<'SQL'
select id, role, status, review, (password_hash is not null) from users where lower(btrim(email)) = :'email';
SQL
)
n=$(printf '%s\n' "$linhas" | grep -c ' | ')
TROCA_EMAIL=""
if [ "$n" = 0 ] && [ -n "$CRIAR" ]; then
  linhas=$(psql_app -v contato="$CONTATO" <<'SQL'
select id, role, status, review, (password_hash is not null), coalesce(email, '') from users where crystal_contact_id = :'contato';
SQL
)
  if [ "$(printf '%s\n' "$linhas" | grep -c ' | ')" = 1 ]; then
    TROCA_EMAIL=1
    echo "  não há conta com esse e-mail, mas há uma ligada a esse contato da base, com o e-mail $(printf '%s' "$linhas" | awk -F' [|] ' '{print $6}')"
    echo "  ela passa a usar $EMAIL (o e-mail da base), como o primeiro acesso faria."
    n=1
  else
    linhas=""
  fi
fi
if [ "$n" = 0 ] && [ -n "$CRIAR" ]; then
  echo "  nenhuma conta com esse e-mail nem com esse contato: vou CRIAR a conta de cliente (ativa, ligada ao contato da base)."
  id=""; papel="user"; status="active"; revisao="f"; tem_senha="f"
elif [ "$n" != 1 ]; then
  echo "  achei $n contas com esse e-mail (precisa ser 1). Nada mudou."
  [ "$n" = 0 ] && echo "  Cliente que nunca entrou: rode de novo com --criar ID_DA_BASE \"Nome\" +telefone (ver o topo do arquivo)."
  exit 1
else
  IFS='|' read -r id papel status revisao tem_senha _resto <<<"$(printf '%s' "$linhas" | tr -d ' ')"
fi
[ -n "$id" ] && echo "  conta: $id   papel: $papel   situação: $status   já tem senha: $tem_senha"
[ "$papel" = "user" ] && [ "$revisao" = "f" ] || { echo "  não é conta de cliente. Nada mudou."; exit 1; }
[ "$status" = "active" ] || echo "  ATENÇÃO: a conta não está ativa; com a senha ele ainda vai ver o aviso da conta."
[ "$tem_senha" = "t" ] && echo "  ATENÇÃO: ele já tem senha; a dele deixa de valer."

read -rp "Criar a senha provisória para $EMAIL? Digite SIM: " ok
[ "$ok" = "SIM" ] || { echo "Nada mudou."; exit 0; }

export SENHA; SENHA="$(python3 -c 'import secrets; print(f"{secrets.randbelow(9*10**9) + 10**9}")')"
HASH=$(docker exec -i -e SENHA "$API" node -e '
const { randomBytes, scrypt } = require("node:crypto");
const sal = randomBytes(16);
scrypt(process.env.SENHA, sal, 32, { N: 131072, r: 8, p: 1, maxmem: 512 * 1024 * 1024 }, (e, k) => {
  if (e) { console.error("scrypt falhou"); process.exit(1); }
  process.stdout.write(`scrypt$131072$8$1$${sal.toString("base64url")}$${k.toString("base64url")}`);
});')
printf '%s' "$HASH" | grep -Eq '^scrypt\$131072\$8\$1\$[A-Za-z0-9_-]{22}\$[A-Za-z0-9_-]{43}$' || { unset SENHA; echo "Não consegui calcular a senha. Nada mudou."; exit 1; }

if [ -z "$id" ]; then
  mudou=$(psql_app -v email="$EMAIL" -v hash="$HASH" -v contato="$CONTATO" -v nome="$NOME" -v tel="$TEL" <<'SQL'
insert into users (id, name, email, role, status, crystal_contact_id, phone_e164, password_hash)
values (gen_random_uuid()::text, :'nome', :'email', 'user', 'active', :'contato', nullif(:'tel', ''), :'hash') returning id;
SQL
)
  id=$(printf '%s' "$mudou" | grep -Eo '[0-9a-f-]{36}' | head -1)
elif [ -n "$TROCA_EMAIL" ]; then
  mudou=$(psql_app -v id="$id" -v hash="$HASH" -v email="$EMAIL" <<'SQL'
update users set password_hash = :'hash', email = :'email' where id = :'id' and role = 'user' and review = false returning id;
SQL
)
else
  mudou=$(psql_app -v id="$id" -v hash="$HASH" <<'SQL'
update users set password_hash = :'hash' where id = :'id' and role = 'user' and review = false returning id;
SQL
)
fi
HASH=""
if [ -n "$id" ] && printf '%s' "$mudou" | grep -q "$id"; then
  export EMAIL
  teste=$(docker exec -i -e EMAIL -e SENHA "$API" node -e '
fetch(`http://127.0.0.1:${process.env.PORT || 3001}/auth/senha`, { method: "POST", headers: { "content-type": "application/json" },
  body: JSON.stringify({ email: process.env.EMAIL, password: process.env.SENHA }) })
  .then(async (r) => { let c = ""; try { c = (JSON.parse(await r.text()).error || {}).code || ""; } catch {} console.log(`TESTE ${r.status} ${c}`); })
  .catch((e) => console.log(`TESTE falhou ${e.name}`));' 2>&1)
  echo
  case "$teste" in
    "TESTE 200"*|"TESTE 409"*) echo "  Teste na API: a senha FUNCIONA (o app ainda pede o OK na política no primeiro acesso)." ;;
    "TESTE 403"*) echo "  Teste na API: a senha confere, mas a conta foi barrada: ${teste#TESTE 403 } (compra ou conta)." ;;
    "TESTE 401"*) echo "  Teste na API: a senha NÃO conferiu. Me mande esta linha: $teste" ;;
    *) echo "  Teste na API não rodou ($teste). A senha foi gravada mesmo assim." ;;
  esac
  echo
  echo "  Pronto. Senha provisória de $EMAIL (só números):"
  echo
  echo "      $SENHA"
  echo
  echo "  Mande ao cliente: entrar com o e-mail e essa senha (tela de entrada normal, campo Senha), sem espaço."
  echo "  Para trocar depois: \"Esqueci a senha\" na tela de entrada. Não cole a senha aqui no chat."
else
  echo "Nada foi gravado."
fi
unset SENHA
