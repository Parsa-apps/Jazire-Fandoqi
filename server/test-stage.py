#!/usr/bin/env python3
"""Real loopback Auth and REST isolation test; synthetic accounts only."""
import base64, json, secrets, urllib.request, urllib.error
from pathlib import Path
base=Path(__file__).resolve().parent
env={}
for line in (base/'.env').read_text().splitlines():
 if not line or line.startswith('#'): continue
 k,v=line.split('=',1); env[k]=v.strip("'")
anon=env['ANON_KEY']; admin=env['SERVICE_ROLE_KEY']
auth='http://127.0.0.1:18092'
rest='http://127.0.0.1:18093'
created=[]
def request(base,path,method='GET',token=anon,data=None,headers=None):
 h={'Authorization':'Bearer '+token,'apikey':anon,'Content-Type':'application/json','Accept':'application/json'}
 h.update(headers or {})
 req=urllib.request.Request(base+path,method=method,headers=h,data=None if data is None else json.dumps(data).encode())
 try:
  with urllib.request.urlopen(req,timeout=15) as result:
   body=result.read()
   return result.status,json.loads(body) if body else None
 except urllib.error.HTTPError as error:
  return error.code,None
def ok(code,step):
 if not 200 <= code < 300: raise SystemExit(f'STOP: {step} HTTP {code}')
def make_parent():
 email='fandoqi-qa-'+secrets.token_hex(8)+'@example.invalid'
 password=secrets.token_urlsafe(24)
 status,body=request(auth,'/admin/users','POST',admin,{'email':email,'password':password,'email_confirm':True})
 ok(status,'create test parent')
 uid=body.get('id') or body['user']['id']; created.append(uid)
 status,body=request(auth,'/token?grant_type=password','POST',anon,{'email':email,'password':password})
 ok(status,'sign in test parent')
 assert body['user']['id']==uid and body['user'].get('email_confirmed_at')
 return uid,body['access_token']
def envelope(value):
 return {'v':1,'salt':base64.b64encode(b'a'*16).decode(),'nonce':base64.b64encode(b'b'*12).decode(),'mac':base64.b64encode(b'c'*16).decode(),'ciphertext':base64.b64encode(value).decode()}
try:
 status,body=request(auth,'/signup','POST',anon,{'email':'blocked-'+secrets.token_hex(8)+'@example.invalid','password':secrets.token_urlsafe(24)})
 if 200 <= status < 300 and isinstance(body,dict):
  possible=body.get('id') or (body.get('user') or {}).get('id')
  if possible: created.append(possible)
 assert status in (400,403,422), 'public signup was not rejected'
 unverified_email='fandoqi-unverified-'+secrets.token_hex(8)+'@example.invalid'
 unverified_password=secrets.token_urlsafe(24)
 status,body=request(auth,'/admin/users','POST',admin,{'email':unverified_email,'password':unverified_password,'email_confirm':False})
 ok(status,'create unconfirmed test parent')
 created.append(body.get('id') or body['user']['id'])
 status,_=request(auth,'/token?grant_type=password','POST',anon,{'email':unverified_email,'password':unverified_password})
 assert status in (400,401,403), 'unconfirmed test account signed in'
 status,_=request(rest,'/parent_backups')
 assert status in (401,403), 'anonymous backup access not rejected'
 alice,at=make_parent(); bob,bt=make_parent()
 payload=envelope(b'encrypted fixture A')
 status,_=request(rest,'/parent_backups','POST',at,{'user_id':alice,'encrypted':payload})
 ok(status,'insert own backup')
 status,rows=request(rest,'/parent_backups?select=user_id,encrypted',token=at)
 ok(status,'owner read'); assert rows==[{'user_id':alice,'encrypted':payload}]
 status,rows=request(rest,'/parent_backups?select=user_id,encrypted&user_id=eq.'+alice,token=bt)
 ok(status,'isolated read'); assert rows==[]
 status,_=request(rest,'/parent_backups','POST',bt,{'user_id':alice,'encrypted':envelope(b'foreign fixture')})
 assert status in (400,401,403,409), 'cross-account insert accepted'
 status,rows=request(rest,'/parent_backups?user_id=eq.'+alice,'PATCH',bt,{'encrypted':envelope(b'foreign fixture')},{'Prefer':'return=representation'})
 ok(status,'cross-account patch filter'); assert rows==[]
 status,_=request(rest,'/parent_backups','POST',bt,{'user_id':bob,'encrypted':envelope(b'encrypted fixture B')})
 ok(status,'insert second account backup')
 status,_=request(rest,'/rpc/delete_parent_account','POST',bt,{})
 ok(status,'delete second account')
 status,rows=request(rest,'/parent_backups?select=user_id',token=at)
 ok(status,'first backup retained'); assert rows==[{'user_id':alice}]
 status,_=request(auth,'/admin/users/'+bob,token=admin)
 assert status==404, 'deleted account still exists'
 print('REAL LOOPBACK AUTH, EMAIL CONFIRM REQUIRED, RLS AND ACCOUNT DELETION OK')
finally:
 for uid in created:
  status,_=request(auth,'/admin/users/'+uid,'DELETE',admin)
  if status not in (200,204,404): print('WARNING: synthetic QA cleanup needs inspection (no user data affected).')
