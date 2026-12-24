import tempfile,pathlib,subprocess
from pathlib import Path
src=Path(__file__).resolve().parents[1]/'prepare-nginx.py'
with tempfile.TemporaryDirectory() as t:
 root=Path(t)
 a=root/'sites-available';a.mkdir();e=root/'sites-enabled';e.mkdir()
 conf=a/'parsa'
 text='''# do not modify this comment { }
server {
 listen 80;
 server_name parsa-apps.ir www.parsa-apps.ir;
 return 301 https://$host$request_uri;
}
server {
 listen 443 ssl;
 server_name parsa-apps.ir;
 location /nichmarket-api/ { proxy_pass http://127.0.0.1:18091/; }
 location / { return 200 "}"; }
}
server { listen 443 ssl; server_name another.test; }
'''
 conf.write_text(text); (e/'parsa').symlink_to(conf)
 out=root/'patched'; result=subprocess.check_output(['python3',str(src),str(out),str(root)],text=True).strip()
 assert Path(result)==conf
 changed=out.read_text()
 include='    include /etc/nginx/snippets/fandoqi-parent-account.conf;'
 assert changed.count(include)==1
 assert changed.index(include)>changed.index('/nichmarket-api/')
 assert changed.index(include)<changed.index('server { listen 443 ssl; server_name another.test; }')
 assert conf.read_text()==text
 conf.write_text(changed)
 rejected=subprocess.run(['python3',str(src),str(out),str(root)],capture_output=True,text=True)
 assert rejected.returncode!=0 and 'already present' in rejected.stderr
 print('NGINX HTTPS SERVER PATCH AND DUPLICATE GUARD OK (no real config touched)')
