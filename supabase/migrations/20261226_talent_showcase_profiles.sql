-- MINDLINK talent showcase profile fields
-- Apply after the core schema. Existing profile data is preserved.
begin;

alter table public.profiles
  add column if not exists skills text not null default '',
  add column if not exists portfolio_url text;

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'profiles_skills_length'
      and conrelid = 'public.profiles'::regclass
  ) then
    alter table public.profiles
      add constraint profiles_skills_length
      check (char_length(skills) <= 500);
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'profiles_portfolio_https'
      and conrelid = 'public.profiles'::regclass
  ) then
    alter table public.profiles
      add constraint profiles_portfolio_https
      check (portfolio_url is null or portfolio_url ~* '^https://');
  end if;
end
$$;

-- Add a trigram index when pg_trgm is installed by the member-search migration.
do $$
declare
  trigram_schema text;
begin
  select n.nspname into trigram_schema
  from pg_extension e
  join pg_namespace n on n.oid = e.extnamespace
  where e.extname = 'pg_trgm';

  if trigram_schema is not null then
    execute format(
      'create index if not exists profiles_skills_trgm_idx on public.profiles using gin (skills %I.gin_trgm_ops)',
      trigram_schema
    );
  end if;
end
$$;

commit;
