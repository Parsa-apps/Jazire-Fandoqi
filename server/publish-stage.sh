#!/usr/bin/env bash
# Expose the tested Fandoqi staging endpoint and branded account page only.
# Public signup remains CLOSED. Existing NichMarket and website config preserved.
set -Eeuo pipefail
umask 077
here=$(cd -- "$(dirname -- "$0")" && pwd)
base=/mnt/storage/fandoqi-parent-auth
cd "$base"
[[ -f .fandoqi-parent-stage-v1 && -f .env && -f account-web/config.json ]] || { echo "STOP: local Fandoqi stage not ready"; exit 1; }
[[ "$(df --output=avail -B1 / | tail -1)" -ge 2100000000 ]] || { echo "STOP: insufficient root reserve"; exit 1; }
compose=(docker compose --project-name fandoqi-parent-auth --env-file .env -f compose.yml)
"${compose[@]}" config --quiet
grep -qx "DISABLE_SIGNUP='true'" .env || { echo "STOP: signup must remain closed"; exit 1; }
python3 "$base/test-stage.py"
sudo -v
sudo nginx -t
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
snippet=/etc/nginx/snippets/fandoqi-parent-account.conf
web=/var/www/fandoqi-account
if sudo test -e "$snippet" || sudo test -e "$web"; then echo "STOP: an existing deployment was found"; exit 1; fi
sudo nginx -T > "$work/nginx.full" 2>/dev/null
if grep -Eq '^[[:space:]]*location[^;]*(/fandoqi-api/|/fandoqi-account/)' "$work/nginx.full"; then
 echo "STOP: existing Fandoqi route detected"; exit 1
fi
conf=$(python3 "$here/prepare-nginx.py" "$work/nginx.new")
[[ "$conf" = /etc/nginx/sites-available/* ]] || { echo "STOP: unverified nginx configuration location"; exit 1; }
stamp=$(date -u +%Y%m%d-%H%M%S)
envbackup="$base/.env.before-https-$stamp"
confbackup="/etc/nginx/sites-available/.fandoqi-backup-$stamp"
cp -p .env "$envbackup"; chmod 600 "$envbackup"
sudo cp -p "$conf" "$confbackup"
conf_changed=0; snippet_created=0; web_created=0; env_changed=0
rollback() {
 trap - ERR
 set +e
 if [[ "$env_changed" == 1 ]]; then
   cp -p "$envbackup" .env.rollback
   chmod 600 .env.rollback
   mv .env.rollback .env
   "${compose[@]}" up -d --wait --wait-timeout 180 --pull never auth
 fi
 if [[ "$conf_changed" == 1 ]]; then sudo cp -p "$confbackup" "$conf"; fi
 if [[ "$snippet_created" == 1 ]]; then sudo rm -f -- "$snippet"; fi
 if [[ "$conf_changed" == 1 ]]; then sudo nginx -t && sudo nginx -s reload; fi
 if [[ "$web_created" == 1 ]]; then echo "Inactive static directory retained at $web; no private data in it."; fi
 echo "HTTPS SETUP FAILED; ORIGINAL AUTH AND NGINX CONFIG RESTORED. Review health."
 exit 1
}
trap rollback ERR
sudo mkdir -m 755 "$web"; web_created=1
for f in index.html account.css account.js config.json; do sudo install -m 644 "$base/account-web/$f" "$web/$f"; done
sudo mkdir -m 755 "$web/assets"
sudo install -m 644 "$base/account-web/assets/parsa-logo.png" "$web/assets/parsa-logo.png"
sudo install -m 644 "$base/account-web/assets/fandoqi-logo.webp" "$web/assets/fandoqi-logo.webp"
sudo install -m 644 "$here/fandoqi-nginx.snippet" "$snippet"; snippet_created=1
conf_changed=1
sudo install -m "$(stat -c %a "$conf")" "$work/nginx.new" "$conf"
sudo nginx -t
env_changed=1
python3 - <<'PY'
from pathlib import Path
import re,os
p=Path('.env'); s=p.read_text()
for k,v in {'API_EXTERNAL_URL':'https://parsa-apps.ir/fandoqi-api/auth/v1','SITE_URL':'https://parsa-apps.ir/fandoqi-account/','VERIFY_PATH':'/fandoqi-api/auth/v1/verify'}.items():
 s,n=re.subn(r'^'+re.escape(k)+r'=.*$',k+"='"+v+"'",s,flags=re.M)
 assert n==1,k
assert "DISABLE_SIGNUP='true'" in s
tmp=Path('.env.https.new'); tmp.write_text(s); tmp.chmod(0o600); os.replace(tmp,p)
PY
"${compose[@]}" up -d --wait --wait-timeout 180 --pull never auth
sudo nginx -s reload
curl -fsS --max-time 15 --resolve parsa-apps.ir:443:127.0.0.1 https://parsa-apps.ir/fandoqi-api/auth/v1/health >/dev/null
curl -fsS --max-time 15 --resolve parsa-apps.ir:443:127.0.0.1 https://parsa-apps.ir/fandoqi-account/ -o "$work/account-response.html"
grep -q 'حساب امن والدین' "$work/account-response.html"
python3 - <<'PY'
import subprocess,json,hashlib
from pathlib import Path
local=json.loads(Path('account-web/config.json').read_text())
raw=subprocess.check_output(['curl','-fsS','--max-time','15','--resolve','parsa-apps.ir:443:127.0.0.1','https://parsa-apps.ir/fandoqi-account/config.json'])
assert json.loads(raw)==local
print('FANDOQI PUBLIC ANON SHA256:',hashlib.sha256(local['anonKey'].encode()).hexdigest())
PY
trap - ERR
echo "FANDOQI HTTPS STAGED; PUBLIC SIGNUP CLOSED. REAL EMAIL TEST REQUIRED."
