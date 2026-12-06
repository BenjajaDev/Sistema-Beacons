#!/usr/bin/env bash
# Publica la versión de `main` en el droplet. Se ejecuta como el usuario `signal`:
#   sudo -u signal /opt/signal/app/deploy/droplet/deploy.sh
# Guía: docs/despliegue-droplet.md
set -euo pipefail

APP=/opt/signal/app
ENV_FILE=/etc/signal/server.env

cd "$APP"

echo "→ Trayendo main"
git fetch origin main
git checkout main
git reset --hard origin/main

echo "→ Instalando dependencias y compilando"
npm ci --include=dev
npm run build

# Las migraciones usan DIRECT_URL (Session pooler). Si fallan, no se reinicia:
# sigue corriendo la versión anterior.
echo "→ Aplicando migraciones"
(cd server && node --env-file="$ENV_FILE" ../node_modules/prisma/build/index.js migrate deploy)

echo "→ Reiniciando el servicio"
sudo systemctl restart signal

echo "→ Esperando que responda"
for _ in $(seq 1 30); do
  if curl -fsS http://127.0.0.1:3000/api/health/live >/dev/null; then
    echo "✓ SIGNAL responde en $(git rev-parse --short HEAD)"
    exit 0
  fi
  sleep 2
done
echo "✗ El servicio no respondió. Revisa: journalctl -u signal -n 100 --no-pager" >&2
exit 1
