-- Jalankan script ini di Supabase → SQL Editor → New Query

-- 1. Buat tabel user_data
create table if not exists public.user_data (
  user_id  uuid primary key references auth.users(id) on delete cascade,
  data     jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- 2. Aktifkan Row Level Security (penting! biar data tiap user terisolasi)
alter table public.user_data enable row level security;

-- 3. Policy: user hanya bisa baca & tulis data miliknya sendiri
create policy "user_own_data"
  on public.user_data
  for all
  using  (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- 4. Auto-update timestamp saat data berubah
create or replace function public.handle_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger set_updated_at
  before update on public.user_data
  for each row execute procedure public.handle_updated_at();
