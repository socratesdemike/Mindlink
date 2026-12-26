-- MINDLINK member-directory search indexes
-- Apply once in the Supabase SQL Editor after confirming the target project.
-- Idempotent: safe to re-run. These indexes accelerate the directory's
-- case-insensitive substring search and stable alphabetical ordering.

create schema if not exists extensions;
create extension if not exists pg_trgm with schema extensions;

create index if not exists profiles_full_name_id_idx
  on public.profiles (full_name asc, id asc);

create index if not exists profiles_full_name_trgm_idx
  on public.profiles using gin (full_name extensions.gin_trgm_ops);

create index if not exists profiles_username_trgm_idx
  on public.profiles using gin (username extensions.gin_trgm_ops);

create index if not exists profiles_bio_trgm_idx
  on public.profiles using gin (bio extensions.gin_trgm_ops);

analyze public.profiles;
