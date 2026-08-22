-- MyCashculator Supabase schema - run in Supabase SQL Editor
-- Creates single table to store entire app state per user (jsonb)
-- Free tier: 500MB, handles multi-device sync

-- 1. Table
create table if not exists public.app_state (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null,
  updated_at timestamptz default now()
);

-- 2. Enable RLS (required)
alter table public.app_state enable row level security;

-- 3. Policies: users can only access their own row
drop policy if exists "Users can select own state" on public.app_state;
create policy "Users can select own state"
  on public.app_state for select
  using (auth.uid() = user_id);

drop policy if exists "Users can upsert own state" on public.app_state;
create policy "Users can upsert own state"
  on public.app_state for insert
  with check (auth.uid() = user_id);

drop policy if exists "Users can update own state" on public.app_state;
create policy "Users can update own state"
  on public.app_state for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can delete own state" on public.app_state;
create policy "Users can delete own state"
  on public.app_state for delete
  using (auth.uid() = user_id);

-- 4. Optional: updated_at trigger
create or replace function public.handle_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end; $$;

drop trigger if exists set_updated_at on public.app_state;
create trigger set_updated_at
  before update on public.app_state
  for each row execute function public.handle_updated_at();

-- Verify
-- select * from public.app_state;
