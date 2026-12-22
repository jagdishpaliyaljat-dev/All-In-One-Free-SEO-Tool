#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if curl -fsS --max-time 2 "http://127.0.0.1:3000/api/v1/health" >/dev/null 2>&1; then
  echo "SEO Tool already running on port 3000."
  exit 0
fi

node scripts/migrate.cjs
node scripts/ensure-build.cjs

HOSTNAME=0.0.0.0 PORT=3000 nohup pnpm start >"$ROOT_DIR/dev-server.log" 2>&1 &
echo "$!" >"$ROOT_DIR/.dev-server.pid"

for _ in $(seq 1 30); do
  if curl -fsS --max-time 1 "http://127.0.0.1:3000/api/v1/health" >/dev/null 2>&1; then
    echo "SEO Tool is live on port 3000."
    exit 0
  fi
  sleep 1
done

echo "SEO Tool started in background; check dev-server.log if port 3000 is not up yet."
