'use strict';
const el = id => document.getElementById(id);
const hash = new URLSearchParams(location.hash.slice(1));
const query = new URLSearchParams(location.search);
const kind = hash.get('type') || query.get('type');
let tokenHash = hash.get('token_hash') || '';
let accessToken = hash.get('access_token') || '';
let error = hash.has('error') || query.has('error');
/* Secrets never enter storage, query logs, analytics or other origins. */
history.replaceState(null, '', location.pathname);
let config;
const known = new Set(['signup','email','recovery','invite','magiclink','email_change']);
function status(text, fail=false) {
  el('message').textContent = text;
  el('message').classList.toggle('error', fail);
  el('message').hidden = false;
}
function configureTitle(k) {
  if (k === 'recovery') {
    el('heading').textContent = 'بازیابی رمز عبور';
    el('description').textContent = 'ابتدا درخواست بازیابی خود را تأیید کنید، سپس رمز جدیدتان را وارد کنید.';
    el('verify').textContent = 'تأیید درخواست بازیابی';
  } else if (k === 'invite') {
    el('heading').textContent = 'پذیرش دعوت به جزیره فندقی';
    el('description').textContent = 'دعوت خود را تأیید کنید و برای حساب‌تان رمز عبور انتخاب کنید.';
    el('verify').textContent = 'پذیرش دعوت';
  } else if (k === 'email_change') {
    el('heading').textContent = 'تأیید نشانی جدید ایمیل';
    el('description').textContent = 'با انتخاب دکمه، درخواست تغییر ایمیل حساب شما تأیید می‌شود.';
    el('verify').textContent = 'تأیید ایمیل جدید';
  } else {
    el('heading').textContent = 'تأیید حساب پارسا اپس';
    el('description').textContent = 'برای ادامه، درخواست حساب خود را تأیید کنید.';
    el('verify').textContent = 'تأیید و فعال‌سازی';
  }
}
async function loadConfig() {
  const r = await fetch('config.json', {cache:'no-store', credentials:'same-origin'});
  if(!r.ok) throw new Error('config unavailable');
  const c = await r.json();
  if (c.basePath !== '/fandoqi-api' || typeof c.anonKey !== 'string') throw new Error('bad config');
  const pieces = c.anonKey.split('.');
  if (pieces.length !== 3 || pieces.some(p => !p)) throw new Error('bad key');
  const payload = JSON.parse(atob(pieces[1].replace(/-/g,'+').replace(/_/g,'/').padEnd(Math.ceil(pieces[1].length/4)*4,'=')));
  if (payload.role !== 'anon' || payload.iss !== 'fandoqi-parent-auth') throw new Error('wrong key audience');
  config = c;
}
async function api(path, method='GET', payload, authenticated=false) {
  const headers = {'apikey': config.anonKey, 'Content-Type':'application/json', 'Accept':'application/json'};
  if(authenticated) {
    if(!accessToken) throw new Error('no session');
    headers.Authorization = 'Bearer '+accessToken;
  }
  const opts={method, headers, cache:'no-store', credentials:'same-origin', redirect:'error'};
  if(payload !== undefined) opts.body=JSON.stringify(payload);
  const r=await fetch(config.basePath+path,opts);
  if(!r.ok) throw new Error('request failed');
  const raw=await r.text();
  return raw ? JSON.parse(raw) : {};
}
async function finishSession(){
  if(accessToken) { try { await api('/auth/v1/logout','POST',{},true); } catch(_) {} }
  accessToken=''; tokenHash='';
}
function showAppLogin(label='ورود به جزیره فندقی'){
  const link=el('open-app');
  link.textContent=label;
  if(/Android/i.test(navigator.userAgent) && /Chrome/i.test(navigator.userAgent)){
    link.href='intent://account/login#Intent;scheme=fandoqi;package=com.parsaapps.amoozesh_fandoghi;S.browser_fallback_url=https%3A%2F%2Fparsa-apps.ir%2F%23projects;end';
  } else if(!/Android/i.test(navigator.userAgent)){
    link.href='https://parsa-apps.ir/#projects';
    link.textContent='دریافت برنامه اندروید';
  }
  el('next-step').hidden=false;
}
async function afterVerification(){
  el('verify').hidden=true;
  if(kind==='recovery'||kind==='invite'){
    if(!accessToken) throw new Error('no reset session');
    await api('/auth/v1/user','GET',undefined,true);
    el('heading').textContent='رمز جدید خود را انتخاب کنید';
    el('description').textContent='رمز جدید، رمز ورود شما در اپ جزیره فندقی خواهد بود.';
    el('reset').hidden=false;
    el('password').focus();
  } else {
    if(accessToken) await api('/auth/v1/user','GET',undefined,true);
    await finishSession();
    el('heading').textContent='درخواست شما تأیید شد';
    el('description').textContent='می‌توانید به اپ جزیره فندقی برگردید و وارد حساب شوید.';
    status('تأیید با موفقیت انجام شد.');
    showAppLogin();
  }
}
async function verify(){
  el('verify').disabled=true;
  try {
    await loadConfig();
    if(tokenHash) {
      const result=await api('/auth/v1/verify','POST',{token_hash:tokenHash,type:kind});
      tokenHash='';
      accessToken=result.access_token||result.session?.access_token||'';
    }
    await afterVerification();
  } catch(_) {
    tokenHash=''; accessToken='';
    el('verify').hidden=true;
    status('لینک نامعتبر، استفاده‌شده یا منقضی است. لطفاً از اپ درخواست جدید ثبت کنید.',true);
    showAppLogin('بازگشت به جزیره فندقی');
  }
}
el('verify').addEventListener('click',verify);
el('toggle').addEventListener('click',()=>{
  const visible=el('password').type==='text';
  el('password').type=visible?'password':'text';
  el('toggle').textContent=visible?'نمایش':'پنهان';
  el('toggle').setAttribute('aria-pressed',String(!visible));
});
el('reset').addEventListener('submit',async e=>{
  e.preventDefault();
  const pw=el('password').value;
  if(pw.length<12 || pw.length>128 || pw!==el('confirm').value) return status('دو رمز باید یکسان و حداقل ۱۲ کاراکتر باشند.',true);
  el('submit').disabled=true;
  try {
    await api('/auth/v1/user','PUT',{password:pw},true);
    await finishSession();
    el('password').value=''; el('confirm').value='';
    el('reset').hidden=true;
    el('heading').textContent='رمز عبور با موفقیت تغییر کرد';
    el('description').textContent='به اپ جزیره فندقی برگردید و با رمز جدیدتان وارد شوید.';
    status('حساب شما آماده ورود است.');
    showAppLogin();
  } catch(_) {
    status('تغییر رمز انجام نشد. اگر لینک منقضی شده، درخواست جدید ثبت کنید.',true);
    showAppLogin('بازگشت به جزیره فندقی');
    el('submit').disabled=false;
  }
});
if(error){
  tokenHash=''; accessToken='';
  status('این لینک قابل استفاده نیست. لطفاً از اپ درخواست جدید ثبت کنید.',true);
  showAppLogin('بازگشت به جزیره فندقی');
}else if(known.has(kind) && (tokenHash||accessToken)){
  configureTitle(kind);
  el('verify').hidden=false;
}else{
  tokenHash=''; accessToken='';
  showAppLogin();
}
