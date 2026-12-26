# Member directory search indexes

The member directory searches `profiles.full_name`, `profiles.username`, and
`profiles.bio` with case-insensitive substring matching (`ILIKE '%term%'`).
Ordinary B-tree indexes do not accelerate that pattern. This migration enables
PostgreSQL's `pg_trgm` extension and adds GIN trigram indexes for those three
search fields. The directory currently orders by UUID `id`, which is already
the profile primary key; no redundant name-order index is created.

## Apply

1. Confirm that the Supabase dashboard is open to the MINDLINK project
   (project ref: `llblhfaohbwymyxqyazm`).
2. Review `supabase/migrations/20261226_member_search_indexes.sql`.
3. Run that migration in the Supabase SQL Editor using the project owner/admin
   SQL role. Do not put database credentials or service-role keys in the site.
4. Confirm all three trigram indexes exist before considering the database
   change active.

The migration is idempotent. It does not alter table data, grants, RLS policies,
or application credentials. It resolves the schema where `pg_trgm` is already
installed rather than assuming the extension is in one particular schema.
Creating indexes can consume I/O and temporary disk space; on a large
production table, schedule the operation for a low-traffic period and monitor
the database.

## Verify

Run this read-only query in the same project:

```sql
select indexname, indexdef
from pg_indexes
where schemaname = 'public'
  and tablename = 'profiles'
  and indexname in (
    'profiles_full_name_trgm_idx',
    'profiles_username_trgm_idx',
    'profiles_bio_trgm_idx'
  )
order by indexname;
```

Expected: three rows. Then use `EXPLAIN (ANALYZE, BUFFERS)` with a
representative directory search against a suitably populated test database
to confirm the planner can use trigram indexes. Small tables may correctly
prefer a sequential scan; index existence alone is not proof of a performance
gain.

## Scope and limits

This improves the database access path for substring search; it does not
prove a particular member count, latency, or global-scale capacity. Those
require representative data, measured query plans, load tests, and suitable
infrastructure. Keep the existing authenticated access and RLS rules intact.
