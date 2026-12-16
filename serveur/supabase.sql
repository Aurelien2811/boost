-- Boost : table de synchronisation (à coller dans Supabase → SQL Editor → Run)
-- Une ligne par utilisateur, avec toutes ses données. Chacun ne peut lire et écrire que sa propre ligne.

create table if not exists public.boost_data (
  user_id    uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  data       jsonb not null,
  device     text,
  updated_at timestamptz not null default now()
);

alter table public.boost_data enable row level security;

create policy "lire ses données"      on public.boost_data for select using (auth.uid() = user_id);
create policy "créer ses données"     on public.boost_data for insert with check (auth.uid() = user_id);
create policy "modifier ses données"  on public.boost_data for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "supprimer ses données" on public.boost_data for delete using (auth.uid() = user_id);
