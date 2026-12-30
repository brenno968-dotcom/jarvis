#!/usr/bin/env bash
# Cópia de segurança do banco do Jarvis: 1 por noite, guarda 3 diárias e 4 semanais (mesma regra do Nexus). Roda como root.
set -euo pipefail
P=/opt/jarvis/banco/copias; install -d -m 700 "$P"; umask 077
A="$P/diaria-$(date +%Y%m%d-%H%M).dump"
docker exec jarvis-db pg_dump -U postgres -d jarvis -Fc > "$A.parte"
[ "$(docker exec -i jarvis-db pg_restore -l < "$A.parte" | grep -c 'TABLE DATA public tarefas')" = 1 ] || { rm -f "$A.parte"; echo "ERRO: cópia incompleta" >&2; exit 1; }
mv "$A.parte" "$A"
if [ "$(date +%u)" = 7 ]; then cp -a "$A" "$P/semanal-$(date +%Y%m%d).dump"; fi
{ ls -1t "$P"/diaria-*.dump 2>/dev/null || true; } | tail -n +4 | xargs -r rm -f
{ ls -1t "$P"/semanal-*.dump 2>/dev/null || true; } | tail -n +5 | xargs -r rm -f
echo "cópia ok: $(du -h "$A" | cut -f1)"
