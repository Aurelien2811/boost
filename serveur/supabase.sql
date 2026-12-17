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

-- Liste d'attente de la page de présentation : tout le monde peut s'inscrire, personne ne peut lire la liste depuis le site.
create table if not exists public.waitlist (
  id         bigint generated always as identity primary key,
  email      text not null unique check (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  source     text,
  created_at timestamptz not null default now()
);
alter table public.waitlist enable row level security;
create policy "s'inscrire" on public.waitlist for insert to anon, authenticated with check (true);

-- Suppression du compte depuis l'appli (exigée par Apple) : efface les données ET le compte (adresse e-mail comprise).
-- Seul l'utilisateur connecté peut supprimer son propre compte.
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'Non connecté';
  end if;
  delete from public.boost_data where user_id = auth.uid();
  delete from auth.users where id = auth.uid();
end;
$$;
revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
