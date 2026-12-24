-- Execute only against the separate Fandoqi database, never NichMarket.
begin;
create table if not exists public.parent_backups (
  user_id uuid primary key references auth.users(id) on delete cascade,
  encrypted jsonb not null,
  updated_at timestamptz not null default now(),
  constraint parent_backup_size check (
    octet_length(encrypted::text) <= 1500000 and jsonb_typeof(encrypted) = 'object'
    and encrypted ?& array['v','salt','nonce','mac','ciphertext']
    and encrypted - array['v','salt','nonce','mac','ciphertext'] = '{}'::jsonb
    and jsonb_typeof(encrypted->'v') = 'number' and encrypted->>'v' = '1'
    and jsonb_typeof(encrypted->'salt') = 'string'
    and (encrypted->>'salt') ~ '^[A-Za-z0-9+/]{22}==$'
    and jsonb_typeof(encrypted->'nonce') = 'string'
    and (encrypted->>'nonce') ~ '^[A-Za-z0-9+/]{16}$'
    and jsonb_typeof(encrypted->'mac') = 'string'
    and (encrypted->>'mac') ~ '^[A-Za-z0-9+/]{22}==$'
    and jsonb_typeof(encrypted->'ciphertext') = 'string'
    and char_length(encrypted->>'ciphertext') between 4 and 1048576
    and (encrypted->>'ciphertext') ~ '^[A-Za-z0-9+/]+={0,2}$'
  )
);
alter table public.parent_backups enable row level security;
alter table public.parent_backups force row level security;
revoke all on public.parent_backups from public, anon, authenticated;
grant select, insert, update, delete on public.parent_backups to authenticated;
drop policy if exists own_parent_backup on public.parent_backups;
create policy own_parent_backup on public.parent_backups
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create or replace function public.touch_parent_backup()
returns trigger language plpgsql set search_path = pg_catalog
as $$ begin new.updated_at := now(); return new; end $$;
drop trigger if exists touch_parent_backup on public.parent_backups;
create trigger touch_parent_backup before insert or update on public.parent_backups
for each row execute function public.touch_parent_backup();
revoke all on function public.touch_parent_backup() from public, anon, authenticated;

-- Parent can delete only their own account; cascade removes their ciphertext.
-- Access is granted only to the authenticated role and the JWT subject is used,
-- not a caller-supplied user id. The Android UI reauthenticates with password.
create or replace function public.delete_parent_account()
returns void language plpgsql security definer set search_path = pg_catalog
as $$
declare own_id uuid := auth.uid();
begin
  if own_id is null or auth.role() is distinct from 'authenticated' then
    raise exception 'not authenticated' using errcode = '42501';
  end if;
  delete from auth.users where id = own_id;
end $$;
revoke all on function public.delete_parent_account() from public, anon, authenticated;
grant execute on function public.delete_parent_account() to authenticated;
commit;
notify pgrst, 'reload schema';
