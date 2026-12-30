#!/usr/bin/env bash
# Banco e login do Jarvis no VPS (item 5000 do Nexus). Roda como root. Pode rodar de novo: não apaga dado nem troca senha.
# Precisa de /opt/jarvis/banco/env (600): POSTGRES_PASSWORD, AUTH_DB_PASSWORD, WORKER_DB_PASSWORD, PAINEL_DB_PASSWORD,
# JWT_SECRET, PUBLIC_URL, SMTP_REMETENTE e SMTP_PASS. Nenhum valor aparece na tela.
set -euo pipefail
AQUI="$(cd "$(dirname "$0")" && pwd)"; D=/opt/jarvis/banco
erro() { echo "ERRO: $*" >&2; exit 1; }
valor() { grep -m1 "^$1=" "$D/env" | cut -d= -f2-; }
[ "$(id -u)" = 0 ] || erro "rode como root"
[ -r "$D/env" ] || erro "falta $D/env"
for n in POSTGRES_PASSWORD AUTH_DB_PASSWORD WORKER_DB_PASSWORD PAINEL_DB_PASSWORD JWT_SECRET PUBLIC_URL SMTP_REMETENTE SMTP_PASS; do [ -n "$(valor $n || true)" ] || erro "falta $n em $D/env"; done
install -m 600 "$AQUI/docker-compose.yml" "$D/docker-compose.yml"
install -m 700 "$AQUI/copia.sh" "$D/copia.sh"
cd "$D"; C=(docker compose --env-file "$D/env" -f "$D/docker-compose.yml")
"${C[@]}" up -d --wait db
# as senhas entram pela entrada padrão, nunca na linha de comando
{ echo "\\set worker '$(valor WORKER_DB_PASSWORD)'"; echo "\\set painel '$(valor PAINEL_DB_PASSWORD)'"; echo "\\set auth '$(valor AUTH_DB_PASSWORD)'"; cat "$AQUI/papeis.sql"; } \
  | docker exec -i jarvis-db psql -X -q -U postgres -d jarvis >/dev/null
"${C[@]}" up -d auth
install -m 644 "$AQUI/jarvis-copia.service" "$AQUI/jarvis-copia.timer" /etc/systemd/system/
systemctl daemon-reload && systemctl enable -q --now jarvis-copia.timer
echo "PRONTO: jarvis-db e jarvis-auth no ar; cópia de segurança diária ligada."
