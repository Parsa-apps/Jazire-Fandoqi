import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { PGlite } from '@electric-sql/pglite';
const db = new PGlite();
const A='11111111-1111-4111-8111-111111111111';
const B='22222222-2222-4222-8222-222222222222';
const envelope = {v:1,salt:Buffer.alloc(16,3).toString('base64'),
 nonce:Buffer.alloc(12,5).toString('base64'),
 mac:Buffer.alloc(16,7).toString('base64'),ciphertext:Buffer.from('test ciphertext').toString('base64')};
const claims = async (id,role='authenticated') => {
 await db.exec('reset role');
 await db.query("select set_config('request.jwt.claim.sub', $1, false), set_config('request.jwt.claim.role', $2, false)",[id,role]);
 await db.exec('set role '+role);
};
const denied = async (label, action) => {
 await assert.rejects(action,label); console.log('PASS',label);
};
try {
 await db.exec(`create role anon nologin; create role authenticated nologin;
 create schema auth; create table auth.users(id uuid primary key);
 create function auth.uid() returns uuid language sql stable as $$
 select nullif(current_setting('request.jwt.claim.sub', true),'')::uuid $$;
 create function auth.role() returns text language sql stable as $$
 select nullif(current_setting('request.jwt.claim.role', true),'') $$;
 grant usage on schema auth to anon,authenticated;
 grant execute on function auth.uid(),auth.role() to anon,authenticated;`);
 await db.query('insert into auth.users values ($1),($2)',[A,B]);
 const sql=await readFile(new URL('../parent_account.sql',import.meta.url),'utf8');
 await db.exec(sql);
 await claims('', 'anon');
 await denied('anonymous backup read denied',()=>db.query('select * from public.parent_backups'));
 await denied('anonymous account deletion denied',()=>db.query('select public.delete_parent_account()'));
 await claims(A);
 await db.query('insert into public.parent_backups(user_id, encrypted) values ($1,$2)',[A,envelope]);
 await denied('cross-user backup insertion denied',()=>db.query(
   'insert into public.parent_backups(user_id, encrypted) values ($1,$2)',[B,envelope]));
 await denied('plaintext extras rejected',()=>db.query('update public.parent_backups set encrypted=$1 where user_id=$2',[{...envelope,name:'child'},A]));
 await claims(B);
 assert.equal((await db.query('select * from public.parent_backups')).rows.length,0);
 assert.equal((await db.query('update public.parent_backups set encrypted=$1 where user_id=$2 returning user_id',[envelope,A])).rows.length,0);
 assert.equal((await db.query('delete from public.parent_backups where user_id=$1 returning user_id',[A])).rows.length,0);
 console.log('PASS second parent cannot read, modify or delete first backup');
 await db.query('insert into public.parent_backups(user_id, encrypted) values ($1,$2)',[B,envelope]);
 await db.query('select public.delete_parent_account()');
 await db.exec('reset role');
 assert.equal((await db.query('select id from auth.users order by id')).rows[0].id,A);
 assert.equal((await db.query('select user_id from public.parent_backups')).rows[0].user_id,A);
 console.log('PASS deleting second account cascades only its own backup');
 await claims(A);
 assert.equal((await db.query('select user_id,encrypted from public.parent_backups')).rows[0].user_id,A);
 console.log('PASS first parent still has own encrypted backup');
} finally { await db.close(); }
