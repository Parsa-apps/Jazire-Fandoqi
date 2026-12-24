#!/usr/bin/env bash
# Run as the VPS owner. Stage only; no public nginx edit or signup.
set -euo pipefail
umask 077
here=$(cd -- "$(dirname -- "$0")" && pwd)
base=/mnt/storage/fandoqi-parent-auth
[ "$(df --output=avail -B1 / | tail -1)" -ge 2600000000 ] || { echo "STOP: need a 2.6 GB root reserve before staging"; exit 1; }
[ "$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)" -ge 1600000 ] || { echo "STOP: need 1.6 GB available memory"; exit 1; }
for image in supabase/postgres:17.6.1.136 supabase/gotrue:v2.200.0 postgrest/postgrest:v14.18; do
  docker image inspect "$image" >/dev/null || { echo "STOP: expected existing image missing: $image"; exit 1; }
done
if [ -e "$base" ]; then
  [ -f "$base/.fandoqi-parent-stage-v1" ] && [ -f "$base/.env" ] || { echo "STOP: unrecognized existing directory"; exit 1; }
else
  if ss -ltn | grep -Eq ':(18092|18093)[[:space:]]'; then echo "STOP: loopback port already used"; exit 1; fi
  mkdir -m 700 "$base"
  cp "$here/compose.yml" "$here/parent_account.sql" "$here/test-stage.py" "$base/"
  cp -a "$here/db-init" "$here/account-web" "$base/"
  mkdir -m 700 "$base/database"
  python3 - "$base" <<'PY'
import os,sys,json,subprocess,secrets,hmac,base64,hashlib,time,pathlib
base=pathlib.Path(sys.argv[1])
# Reuse only the SMTP transport configuration already authorized by the owner.
# Never display it, never copy any NichMarket users, database or JWT keys.
old=json.loads(subprocess.check_output(['docker','inspect','--format','{{json .Config.Env}}','supabase-auth']))
env=dict(i.split('=',1) for i in old if '=' in i)
secret=secrets.token_hex(40)
def b64(b): return base64.urlsafe_b64encode(b).rstrip(b'=').decode()
def jwt(role):
 now=int(time.time())
 h=b64(b'{"alg":"HS256","typ":"JWT"}')
 p=b64(json.dumps({'role':role,'iss':'fandoqi-parent-auth','iat':now,'exp':now+5*365*24*3600},separators=(',',':')).encode())
 return h+'.'+p+'.'+b64(hmac.new(secret.encode(),(h+'.'+p).encode(),hashlib.sha256).digest())
values={'POSTGRES_PASSWORD':secrets.token_hex(30),'JWT_SECRET':secret,
        'ANON_KEY':jwt('anon'),'SERVICE_ROLE_KEY':jwt('service_role'),
        'DISABLE_SIGNUP':'true','API_EXTERNAL_URL':'http://127.0.0.1:18092',
        'SITE_URL':'http://127.0.0.1:18092','VERIFY_PATH':'/verify'}
for k in ('SMTP_ADMIN_EMAIL','SMTP_HOST','SMTP_PORT','SMTP_USER','SMTP_PASS'):
 v=env.get('GOTRUE_'+k)
 if not v: raise SystemExit('Missing existing SMTP configuration: '+k)
 values[k]=v
def quote(v):
 if '\n' in v or '\r' in v or '\x00' in v: raise SystemExit('Invalid environment value')
 return "'"+v.replace("'","\\'")+"'"
with open(base/'.env','x') as out:
 for k,v in values.items(): out.write(k+'='+quote(v)+'\n')
(base/'account-web'/'config.json').write_text(json.dumps({'basePath':'/fandoqi-api','anonKey':values['ANON_KEY']}))
(base/'.fandoqi-parent-stage-v1').touch()
print('Separate private keys and public anon config created (no keys printed).')
PY
fi
cd "$base"
compose=(docker compose --project-name fandoqi-parent-auth --env-file .env -f compose.yml)
"${compose[@]}" config --quiet
reserve() {
  if [ "$(df --output=avail -B1 / | tail -1)" -lt 2000000000 ]; then
    echo "STOP: minimum root reserve touched; stopping only Fandoqi services, preserving DB"
    "${compose[@]}" stop rest auth db
    exit 1
  fi
}

"${compose[@]}" up -d --wait --wait-timeout 240 --pull never db auth
reserve
"${compose[@]}" exec -T db psql -v ON_ERROR_STOP=1 -U postgres -d postgres < parent_account.sql
"${compose[@]}" up -d --wait --wait-timeout 120 --pull never rest
reserve
curl -fsS --max-time 10 http://127.0.0.1:18092/health >/dev/null
python3 - <<'PY'
import json,urllib.request
key=json.load(open('account-web/config.json'))['anonKey']
request=urllib.request.Request('http://127.0.0.1:18093/parent_backups', headers={'Authorization':'Bearer '+key})
try:
 urllib.request.urlopen(request,timeout=10)
except urllib.error.HTTPError as e:
 assert e.code in (401,403), e.code
else:
 raise SystemExit('STOP: anonymous backup access not rejected')
print('Anonymous backup access rejected.')
PY
python3 "$base/test-stage.py"
reserve
mkdir -p -m 700 "$base/private-backups"
dump="$base/private-backups/fandoqi-stage-$(date -u +%Y%m%d-%H%M%S).dump"
"${compose[@]}" exec -T db pg_dump -Fc -U postgres postgres > "$dump.part"
chmod 600 "$dump.part"
"${compose[@]}" exec -T db pg_restore -l < "$dump.part" >/dev/null
mv "$dump.part" "$dump"
echo "Private database backup archive verified (not a restore test)."
"${compose[@]}" ps
df -h /
echo "FANDOQI LOCAL STAGE READY; PUBLIC SIGNUP CLOSED; NICHMARKET UNCHANGED."
