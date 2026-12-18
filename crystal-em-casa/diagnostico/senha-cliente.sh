#!/usr/bin/env bash
# Senha provisória para um cliente que não consegue criar a dele pelo código (pedido do dono, 18/12/2026).
# Roda na VPS como root:   bash senha-cliente.sh email@do.cliente
#
# - Só mexe na senha de UMA conta de cliente (papel "user", nem equipe nem conta de revisão), e só depois de SIM.
# - A senha é gerada aqui, no formato "Crystal" + 6 números (fácil de digitar), e aparece SÓ na sua tela.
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

echo "== Conta no app"
linhas=$(psql_app -v email="$EMAIL" <<'SQL'
select id, role, status, review, (password_hash is not null) from users where lower(btrim(email)) = :'email';
SQL
)
n=$(printf '%s\n' "$linhas" | grep -c ' | ')
if [ "$n" != 1 ]; then echo "  achei $n contas com esse e-mail (precisa ser 1). Nada mudou."; exit 1; fi
IFS='|' read -r id papel status revisao tem_senha <<<"$(printf '%s' "$linhas" | tr -d ' ')"
echo "  conta: $id   papel: $papel   situação: $status   já tem senha: $tem_senha"
[ "$papel" = "user" ] && [ "$revisao" = "f" ] || { echo "  não é conta de cliente. Nada mudou."; exit 1; }
[ "$status" = "active" ] || echo "  ATENÇÃO: a conta não está ativa; com a senha ele ainda vai ver o aviso da conta."
[ "$tem_senha" = "t" ] && echo "  ATENÇÃO: ele já tem senha; a dele deixa de valer."

read -rp "Criar a senha provisória para $EMAIL? Digite SIM: " ok
[ "$ok" = "SIM" ] || { echo "Nada mudou."; exit 0; }

export SENHA; SENHA="Crystal$(python3 -c 'import secrets; print(f"{secrets.randbelow(10**6):06d}")')"
HASH=$(docker exec -i -e SENHA "$API" node -e '
const { randomBytes, scrypt } = require("node:crypto");
const sal = randomBytes(16);
scrypt(process.env.SENHA, sal, 32, { N: 131072, r: 8, p: 1, maxmem: 512 * 1024 * 1024 }, (e, k) => {
  if (e) { console.error("scrypt falhou"); process.exit(1); }
  process.stdout.write(`scrypt$131072$8$1$${sal.toString("base64url")}$${k.toString("base64url")}`);
});')
printf '%s' "$HASH" | grep -Eq '^scrypt\$131072\$8\$1\$[A-Za-z0-9_-]{22}\$[A-Za-z0-9_-]{43}$' || { unset SENHA; echo "Não consegui calcular a senha. Nada mudou."; exit 1; }

mudou=$(psql_app -v id="$id" -v hash="$HASH" <<'SQL'
update users set password_hash = :'hash' where id = :'id' and role = 'user' and review = false returning id;
SQL
)
HASH=""
if printf '%s' "$mudou" | grep -q "$id"; then
  echo
  echo "  Pronto. Senha provisória de $EMAIL:"
  echo
  echo "      $SENHA"
  echo
  echo "  Mande ao cliente: entrar com o e-mail e essa senha (tela de entrada normal, campo Senha)."
  echo "  Para trocar depois: \"Esqueci a senha\" na tela de entrada. Não cole a senha aqui no chat."
else
  echo "Nada foi gravado."
fi
unset SENHA
