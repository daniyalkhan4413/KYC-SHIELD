-- KYC Shield: per-user scan history. Run once in Supabase Dashboard > SQL Editor.
create table if not exists public.scans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  file_name text,
  p_replay real not null check (p_replay >= 0 and p_replay <= 1),
  is_replay boolean not null,
  created_at timestamptz not null default now()
);
create index if not exists scans_user_created_idx on public.scans (user_id, created_at desc);

alter table public.scans enable row level security;

drop policy if exists scans_select_own on public.scans;
drop policy if exists scans_insert_own on public.scans;
drop policy if exists scans_delete_own on public.scans;
create policy scans_select_own on public.scans for select to authenticated using (user_id = (select auth.uid()));
create policy scans_insert_own on public.scans for insert to authenticated with check (user_id = (select auth.uid()));
create policy scans_delete_own on public.scans for delete to authenticated using (user_id = (select auth.uid()));
