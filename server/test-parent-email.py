#!/usr/bin/env python3
"""Real owner-email verification and recovery; never opens public signup."""
import argparse, getpass, json, os, re, secrets, subprocess, time
from pathlib import Path
import urllib.request, urllib.error
os.umask(0o077)
base=Path('/mnt/storage/fandoqi-parent-auth')
parser=argparse.ArgumentParser()
parser.add_argument('mode',choices=['signup','login-recover','verify-delete'])
parser.add_argument('--owner-email',help='Owner mailbox for one synthetic +alias; required only for signup')
args=parser.parse_args()
env={}
for line in (base/'.env').read_text().splitlines():
 if not line or line.startswith('#'): continue
 k,v=line.split('=',1);env[k]=v.strip("'")
assert env.get('DISABLE_SIGNUP')=='true', 'Public signup must still be closed'
assert env.get('SITE_URL')=='https://parsa-apps.ir/fandoqi-account/', 'HTTPS stage required'
assert env.get('API_EXTERNAL_URL')=='https://parsa-apps.ir/fandoqi-api/auth/v1'
anon=env['ANON_KEY']
auth='http://127.0.0.1:18092'
rest='http://127.0.0.1:18093'
redirect='https://parsa-apps.ir/fandoqi-account/'
record=base/'.owner-email-qa'
def req(origin,path,method='POST',data=None,token=anon):
 h={'Authorization':'Bearer '+token,'apikey':anon,'Content-Type':'application/json','Accept':'application/json'}
 q=urllib.request.Request(origin+path,method=method,headers=h,data=None if data is None else json.dumps(data).encode())
 try:
  with urllib.request.urlopen(q,timeout=20) as r:
   body=r.read()
   return r.status,json.loads(body) if body else {}
 except urllib.error.HTTPError as error:
  return error.code,{}
def ok(code,step):
 if not 200<=code<300:raise SystemExit(f'STOP: {step} HTTP {code}')
def pw(label):
 value=getpass.getpass(label)
 if len(value)<12 or len(value)>128:raise SystemExit('Password must have 12–128 characters.')
 return value
def login(email,password):
 status,body=req(auth,'/token?grant_type=password',data={'email':email,'password':password})
 ok(status,'login'); assert body['user']['email']==email and body['user'].get('email_confirmed_at')
 return body['access_token']
if args.mode=='signup':
 if record.exists(): raise SystemExit('STOP: existing synthetic email test must be finished first.')
 if not args.owner_email or not re.fullmatch(r'[^\s@+]+@[^\s@]+',args.owner_email):
  raise SystemExit('Supply the owner mailbox using --owner-email.')
 local,domain=args.owner_email.split('@')
 email=local+'+fandoqiqa'+secrets.token_hex(5)+'@'+domain
 password=pw('NEW FANDOQI QA PASSWORD (hidden): ')
 name='fandoqi-signup-qa-'+secrets.token_hex(4)
 if subprocess.run(['sh','-c',"ss -ltn | grep -Eq ':18094[[:space:]]'"]).returncode==0:
  raise SystemExit('STOP: loopback test port is already used')
 compose=['docker','compose','--project-name','fandoqi-parent-auth','--env-file','.env','-f','compose.yml']
 # Run a single temporary Auth service with the same DB/JWT. It is reachable only
 # on loopback; the primary externally proxied service remains closed.
 subprocess.run(compose+['run','--rm','-d','--no-deps','--name',name,'-p','127.0.0.1:18094:9999','-e','GOTRUE_DISABLE_SIGNUP=false','auth'],cwd=base,check=True,stdout=subprocess.DEVNULL)
 try:
  for _ in range(40):
   try:
    status,_=req('http://127.0.0.1:18094','/health','GET')
    if status==200:break
   except OSError:pass
   time.sleep(2)
  else:raise SystemExit('STOP: temporary Auth did not become ready')
  from urllib.parse import quote
  status,body=req('http://127.0.0.1:18094','/signup?redirect_to='+quote(redirect,safe=''),data={'email':email,'password':password})
  ok(status,'signup')
  if body.get('access_token') or body.get('session'):raise SystemExit('STOP: confirmation requirement was not enforced')
  with record.open('x') as out:out.write(email+'\n')
  os.chmod(record,0o600)
  print('REAL SIGNUP CONFIRMATION REQUIRED OK')
  print('TEST EMAIL:',email)
 finally:
  subprocess.run(['docker','stop',name],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
  running=subprocess.check_output(['docker','ps','--filter','name=^/'+name+'$','--format','{{.Names}}'],text=True).strip()
  if running:raise SystemExit('STOP: temporary loopback auth cleanup needs attention; primary signup remains closed')
 print('TEMPORARY AUTH STOPPED; PRIMARY PUBLIC SIGNUP CLOSED')
else:
 email=record.read_text().strip()
 if not re.fullmatch(r'[^\s@+]+\+fandoqiqa[0-9a-f]{10}@[^\s@]+',email):
  raise SystemExit('STOP: invalid synthetic QA email')
 token=login(email,pw('FANDOQI '+('NEW RECOVERED' if args.mode=='verify-delete' else 'TEST ACCOUNT')+' PASSWORD (hidden): '))
 if args.mode=='login-recover':
  status,_=req(auth,'/logout',token=token);ok(status,'logout')
  from urllib.parse import quote
  status,_=req(auth,'/recover?redirect_to='+quote(redirect,safe=''),data={'email':email});ok(status,'recovery')
  print('CONFIRMED LOGIN, LOGOUT AND RECOVERY EMAIL REQUEST OK')
 else:
  status,_=req(rest,'/rpc/delete_parent_account',data={},token=token);ok(status,'delete synthetic test account')
  record.unlink()
  print('RECOVERED PASSWORD LOGIN AND SYNTHETIC ACCOUNT DELETION OK')
