#!/bin/bash
# Quick-tunnel variant for appi.sh: start cloudflared (no token), capture the
# trycloudflare.com domain, then generate config + sub.txt and start xray.
# Binaries (/app/web = xray, /app/bot = cloudflared) are baked into the
# ms-node base image, so there is no runtime download.
#
# 2026-12-07 fix (Bitsreef): cloudflared's log can contain the API endpoint
# https://api.trycloudflare.com (e.g. in a failed tunnel-request error line).
# That is NOT a tunnel domain. The old grep took the first match and wrote
# api.trycloudflare.com into sub.txt, so the node never worked. Now we
# explicitly exclude it and keep waiting for a real tunnel subdomain; if
# none appears in 120s we fail loudly instead of serving a bogus sub.
set -u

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

exec python3 -m http.server "${PORT:-8080}" --directory /app/www
