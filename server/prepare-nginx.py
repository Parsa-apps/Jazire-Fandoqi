#!/usr/bin/env python3
"""Find exactly one existing parsa-apps.ir HTTPS server and prepare an include."""
import re,sys,pathlib
out=pathlib.Path(sys.argv[1])
root=pathlib.Path(sys.argv[2]) if len(sys.argv)==3 else pathlib.Path('/etc/nginx')
enabled=root/'sites-enabled'
available=(root/'sites-available').resolve()
candidates=[]
for link in enabled.iterdir():
 try: p=link.resolve(strict=True)
 except OSError: continue
 if p.parent != available or not p.is_file(): continue
 if p not in candidates:candidates.append(p)
matches=[]
# Preserve source positions; mask comments and braces within quoted values.
def mask(text):
 a=list(text); quote=None; escaped=False; comment=False
 for i,ch in enumerate(text):
  if comment:
   if ch=='\n': comment=False
   else:a[i]=' '
   continue
  if quote:
   if escaped: escaped=False
   elif ch=='\\': escaped=True
   elif ch==quote:quote=None
   elif ch in '{}':a[i]=' '
   continue
  if ch=='#': comment=True;a[i]=' '
  elif ch in ('"',"'"):quote=ch
 return ''.join(a)
for p in candidates:
 text=p.read_text(); clean=mask(text)
 for m in re.finditer(r'\bserver\s*\{',clean):
  depth=1; end=m.end()
  while end<len(clean) and depth:
   depth+=int(clean[end]=='{')-int(clean[end]=='}'); end+=1
  if depth:raise SystemExit('Unbalanced nginx file: '+p.name)
  body=clean[m.end():end-1]
  names=re.findall(r'\bserver_name\s+([^;]+);',body)
  if not any('parsa-apps.ir' in name.replace('"','').replace("'",'').split() for name in names):continue
  if not any(re.search(r'\b443\b',i) and re.search(r'\bssl\b',i) for i in re.findall(r'\blisten\s+([^;]+);',body)):continue
  matches.append((p,text,end-1))
if len(matches)!=1: raise SystemExit('STOP: expected exactly one matching HTTPS server; found '+str(len(matches)))
p,text,i=matches[0]
if 'fandoqi-parent-account.conf' in text or '/fandoqi-api/' in text or '/fandoqi-account/' in text:
 raise SystemExit('STOP: Fandoqi locations already present; inspect instead of replacing')
patched=text[:i]+'\n    include /etc/nginx/snippets/fandoqi-parent-account.conf;\n'+text[i:]
out.write_text(patched)
print(str(p))
