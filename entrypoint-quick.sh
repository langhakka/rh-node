#!/bin/bash
# HostStack variant: root filesystem is read-only, only /tmp is writable.
# Dockerfile moves the baked /app to /opt/app and symlinks /app -> /tmp/app,
# so gen.py writing /app/config.json and /app/www/sub lands in /tmp.
# Binaries stay in /opt/app (symlinked, not copied into tmpfs RAM).
# HTTP server starts first so the platform healthcheck passes while the
# quick tunnel is still coming up; /sub appears once gen.py has run.
set -u
export HOME=/tmp
mkdir -p /tmp/app/www
cp /opt/app/gen.py /tmp/app/gen.py
ln -sf /opt/app/web /tmp/app/web
ln -sf /opt/app/bot /tmp/app/bot
echo "ok" > /app/www/index.html
python3 -m http.server "${PORT:-8080}" --directory /app/www &
echo "http pid $!"
/app/bot tunnel --edge-ip-version auto --no-autoupdate --protocol http2 --url http://localhost:8001 > /app/cloudflared.log 2>&1 &
echo "cloudflared pid $!"
DOMAIN=""
for i in $(seq 1 120); do
  DOMAIN=$(grep -oE 'https://[A-Za-z0-9.-]+\.trycloudflare\.com' /app/cloudflared.log 2>/dev/null | grep -v '^https://api\.trycloudflare\.com$' | head -1 | sed 's|https://||')
  if [ -n "$DOMAIN" ]; then break; fi
  sleep 1
done
if [ -z "$DOMAIN" ]; then
  echo "ERROR: no trycloudflare domain in cloudflared.log" >&2
  cat /app/cloudflared.log >&2
  exit 1
fi
if [ "$DOMAIN" = "api.trycloudflare.com" ]; then
  echo "ERROR: got api.trycloudflare.com, not a real tunnel domain" >&2
  cat /app/cloudflared.log >&2
  exit 1
fi
echo "tunnel domain: $DOMAIN"
export ARGO_DOMAIN="$DOMAIN"
python3 /app/gen.py || exit 1
/app/web -c /app/config.json > /app/xray.log 2>&1 &
echo "xray pid $!"
wait
