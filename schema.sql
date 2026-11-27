-- 夜 vault cloud schema
-- 在 Supabase Dashboard > SQL Editor 以项目管理员身份执行。
create table if not exists public.vaults (
  user_id uuid primary key references auth.users(id) on delete cascade,
  salt text not null,
  check_blob jsonb not null,
  payload jsonb not null,
  updated_at timestamptz not null default now()
);
alter table public.vaults enable row level security;
revoke all on public.vaults from anon;
grant select, insert, update, delete on public.vaults to authenticated;
drop policy if exists "vault owner select" on public.vaults;
drop policy if exists "vault owner insert" on public.vaults;
drop policy if exists "vault owner update" on public.vaults;
drop policy if exists "vault owner delete" on public.vaults;
create policy "vault owner select" on public.vaults for select to authenticated using (auth.uid() = user_id);
create policy "vault owner insert" on public.vaults for insert to authenticated with check (auth.uid() = user_id);
create policy "vault owner update" on public.vaults for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "vault owner delete" on public.vaults for delete to authenticated using (auth.uid() = user_id);
-- Realtime notifications for updates from other devices:
-- 若执行后 Realtime 未生效，请在 Dashboard > Database > Replication
-- 将 public.vaults 加入 supabase_realtime publication。
