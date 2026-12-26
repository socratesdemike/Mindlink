-- MINDLINK member-directory search indexes
-- Apply in the confirmed MINDLINK Supabase project.
-- Idempotent: safe to re-run. These indexes accelerate case-insensitive
-- substring searches on profile names, usernames and bios.

create schema if not exists extensions;
create extension if not exists pg_trgm with schema extensions;

-- pg_trgm may already be installed in a different schema. Resolve its actual
-- extension schema instead of assuming it lives in "extensions".
do $$
declare
  trigram_schema text;
begin
  select n.nspname
    into trigram_schema
  from pg_extension e
  join pg_namespace n on n.oid = e.extnamespace
  where e.extname = 'pg_trgm';

  if trigram_schema is null then
    raise exception 'pg_trgm extension is not installed';
  end if;

  execute format(
    'create index if not exists profiles_full_name_trgm_idx on public.profiles using gin (full_name %I.gin_trgm_ops)',
    trigram_schema
  );
  execute format(
    'create index if not exists profiles_username_trgm_idx on public.profiles using gin (username %I.gin_trgm_ops)',
    trigram_schema
  );
  execute format(
    'create index if not exists profiles_bio_trgm_idx on public.profiles using gin (bio %I.gin_trgm_ops)',
    trigram_schema
  );
end
$$;

analyze public.profiles;
