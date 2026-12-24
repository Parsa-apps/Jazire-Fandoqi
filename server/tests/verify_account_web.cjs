'use strict';
const assert=require('node:assert/strict');
const fs=require('node:fs');
const vm=require('node:vm');
const path=require('node:path');
const src=fs.readFileSync(path.join(__dirname,'../account-web/account.js'),'utf8');
function page(kind,opts={}){
  const elements=new Map(), calls=[];
  function el(id){
    if(!elements.has(id))elements.set(id,{hidden:true,value:'',type:'password',href:'fandoqi://account/login',textContent:'',disabled:false,handler:{},classList:{toggle(){}},addEventListener(e,h){this.handler[e]=h},focus(){},setAttribute(){}});
    return elements.get(id);
  }
  const context={document:{getElementById:el},URLSearchParams,atob,location:{hash:kind?'#type='+kind+'&token_hash=fixture-only':'',search:'',pathname:'/fandoqi-account/'},history:{replaceState(){}},navigator:{userAgent:opts.desktop?'Desktop':'Android Chrome/130'},fetch:async(url,request)=>{
    calls.push({url,request});
    if(url==='config.json')return {ok:true,json:async()=>({basePath:'/fandoqi-api',anonKey:'header.'+Buffer.from(JSON.stringify({role:'anon',iss:'fandoqi-parent-auth'})).toString('base64url')+'.signature'})};
    if(opts.failure && url.endsWith('/verify'))return {ok:false};
    const body=url.endsWith('/verify')?{access_token:'fixture-session'}:{};
    return {ok:true,text:async()=>JSON.stringify(body)};
  }};
  vm.runInNewContext(src,context);return {el,calls};
}
(async()=>{
  for(const kind of ['signup','email','email_change','magiclink']){
    const p=page(kind);
    assert.equal(p.el('next-step').hidden,true);
    await p.el('verify').handler.click();
    assert.equal(p.el('next-step').hidden,false,kind);
    assert.match(p.el('open-app').href,/^intent:\/\/account\/login#/);
    assert.match(p.el('open-app').href,/scheme=fandoqi;package=com.parsaapps.amoozesh_fandoghi;/);
    assert.doesNotMatch(p.el('open-app').href,/fixture|token_hash|access_token/);
  }
  for(const kind of ['invite','recovery']){
    const p=page(kind);await p.el('verify').handler.click();
    assert.equal(p.el('reset').hidden,false);
    assert.equal(p.el('next-step').hidden,true);
    p.el('password').value='example-pass-123';p.el('confirm').value='wrong';
    await p.el('reset').handler.submit({preventDefault(){}});
    assert.equal(p.el('next-step').hidden,true);
    p.el('confirm').value='example-pass-123';await p.el('reset').handler.submit({preventDefault(){}});
    assert.equal(p.el('reset').hidden,true);
    assert.equal(p.el('next-step').hidden,false,kind);
    assert.equal(p.el('password').value,'');
    assert(p.calls.some(c=>c.url.endsWith('/logout')));
  }
  const bad=page('signup',{failure:true});await bad.el('verify').handler.click();assert.equal(bad.el('next-step').hidden,false);assert.equal(bad.el('open-app').textContent,'بازگشت به جزیره فندقی');
  const blank=page(null);assert.equal(blank.el('next-step').hidden,false);
  const desktop=page('signup',{desktop:true});await desktop.el('verify').handler.click();assert.equal(desktop.el('open-app').href,'https://parsa-apps.ir/#projects');
  console.log('ACCOUNT WEB: 9 success/error/desktop paths verified');
})().catch(err=>{console.error(err);process.exit(1)});
