#!/usr/bin/env bash
# Nova senha de entrada do Chatwoot e do Portainer (pedido do dono, 18/12/2026). Roda na VPS como root.
#
# As senhas de entrada não ficam guardadas em lugar nenhum que se leia de volta (só o "hash"), então o único jeito de
# ter a senha é trocar por uma nova. A senha nova aparece SÓ na sua tela: guarde no Bitwarden e não cole no chat.
#
#   bash senhas-paineis.sh chatwoot     lista os usuários e troca a senha de um deles (Enter = o administrador)
#   bash senhas-paineis.sh portainer    troca a senha do administrador do Portainer (o painel fica fora uns 30 s)
set -uo pipefail
BASE="${CRYSTAL_DIR:-/root/crystal}"
HELPER="portainer/helper-reset-password:2.45.4"
senha_forte() { python3 -c 'import secrets,string; a=string.ascii_letters+string.digits; print("".join(secrets.choice(a) for _ in range(20))+"Aa7!")'; }

chatwoot() {
  local cid email padrao ok saida
  cid=$(docker ps -q -f name=crystal_atendimento_cw_rails | head -1)
  [ -n "$cid" ] || { echo "O Chatwoot não está rodando. Nada mudou."; exit 1; }
  padrao=$(sed -n 's/^ADMIN_EMAIL=//p' "$BASE/atendimento/.segredos" 2>/dev/null | head -1)
  echo "== Usuários do Chatwoot (leva uns 20 s)"
  printf 'User.order(:id).each { |u| puts "  #{u.id} | #{u.email} | #{u.name} | #{u.type == "SuperAdmin" ? "super admin" : "equipe"}" }\n' |
    docker exec -i "$cid" sh -c 'f=$(mktemp /tmp/cw.XXXXXX) || exit 1; cat > "$f"; RAILS_LOG_TO_STDOUT= bundle exec rails runner "$f" 2>&1; r=$?; rm -f "$f"; exit $r' |
    grep -E '^  [0-9]+ \|'
  echo
  read -rp "E-mail de quem vai ganhar senha nova [Enter = ${padrao:-nenhum}]: " email
  email=${email:-$padrao}
  [ -n "$email" ] || { echo "Nenhum e-mail. Nada mudou."; exit 1; }
  read -rp "Trocar a senha de $email? Quem estiver logado com ela sai. Digite SIM: " ok
  [ "$ok" = "SIM" ] || { echo "Nada mudou."; exit 0; }
  export CW_EMAIL="$email" CW_SENHA; CW_SENHA=$(senha_forte)
  saida=$(printf '%s\n' 'u = User.find_by(email: ENV.fetch("CW_EMAIL").strip.downcase) or abort("NAO_ACHEI")' \
    'u.password = ENV.fetch("CW_SENHA"); u.password_confirmation = ENV.fetch("CW_SENHA"); u.save!' 'puts "SENHA_OK"' |
    docker exec -i -e CW_EMAIL -e CW_SENHA "$cid" sh -c 'f=$(mktemp /tmp/cw.XXXXXX) || exit 1; cat > "$f"; RAILS_LOG_TO_STDOUT= bundle exec rails runner "$f" 2>&1; r=$?; rm -f "$f"; exit $r')
  if printf '%s' "$saida" | grep -q SENHA_OK; then
    echo
    echo "  Chatwoot: https://atendimento.crystalnowpp.com.br"
    echo "  Login:    $email"
    echo "  Senha:    $CW_SENHA"
    echo
    echo "  Guarde no Bitwarden agora. Não cole no chat."
  elif printf '%s' "$saida" | grep -q NAO_ACHEI; then echo "Não achei esse e-mail no Chatwoot. Nada mudou."
  else echo "O Chatwoot recusou a troca. Nada mudou. Últimas linhas:"; printf '%s\n' "$saida" | grep -viE 'senha|password' | tail -5; fi
  unset CW_SENHA
}

portainer() {
  local svc img rep vol ok saida
  svc=$(docker service ls --format '{{.Name}} {{.Image}}' | awk '$2 ~ /^portainer\/portainer/ { print $1; exit }')
  [ -n "$svc" ] || { echo "Não achei o serviço do Portainer. Nada mudou."; exit 1; }
  img=$(docker service inspect "$svc" --format '{{.Spec.TaskTemplate.ContainerSpec.Image}}' | sed 's/@.*//')
  rep=$(docker service inspect "$svc" --format '{{if .Spec.Mode.Replicated}}{{.Spec.Mode.Replicated.Replicas}}{{end}}')
  vol=$(docker service inspect "$svc" --format '{{range .Spec.TaskTemplate.ContainerSpec.Mounts}}{{if eq .Target "/data"}}{{.Source}}{{end}}{{end}}')
  echo "  serviço: $svc   versão: $img   volume: ${vol:-?}"
  [ -n "$vol" ] && [ -n "$rep" ] || { echo "Não achei o volume ou o número de cópias do Portainer. Nada mudou."; exit 1; }
  read -rp "O Portainer fica fora uns 30 s enquanto a senha troca. Digite SIM: " ok
  [ "$ok" = "SIM" ] || { echo "Nada mudou."; exit 0; }
  docker pull -q "$HELPER" >/dev/null || { echo "Não baixei o $HELPER. Nada mudou."; exit 1; }
  docker service scale "$svc=0" >/dev/null 2>&1
  for i in $(seq 1 30); do [ -z "$(docker ps -q -f "name=$svc\.")" ] && break; sleep 2; done
  saida=$(docker run --rm -v "$vol:/data" "$HELPER" 2>&1)
  docker service scale "$svc=$rep" >/dev/null 2>&1
  echo
  if printf '%s' "$saida" | grep -qi 'use the following password'; then
    echo "  Portainer: https://painel.crystalnowpp.com.br (só abre dos IPs liberados)"
    printf '%s\n' "$saida" | grep -iE 'user|password' | sed 's/^/  /'
    echo
    echo "  Guarde no Bitwarden agora e troque essa senha por uma sua em Portainer > My account. Não cole no chat."
  else
    echo "  A troca não confirmou. O Portainer voltou com a senha antiga. Saída do ajudante:"
    printf '%s\n' "$saida" | tail -5 | sed 's/^/  /'
  fi
}

case "${1:-}" in
  chatwoot) chatwoot ;;
  portainer) portainer ;;
  *) echo "uso: bash $0 chatwoot | portainer"; exit 1 ;;
esac
