# SQL security guardrails

The repository CI runs `scripts/check-sql-security.py` against every SQL file under `supabase/`.

For each `SECURITY DEFINER` function, the check requires:
- An explicitly empty `search_path`, preventing attacker-controlled schema objects from shadowing trusted references.
- An explicit `REVOKE ALL ON FUNCTION ... FROM PUBLIC/anon/authenticated` immediately after the function definition. Any intended API access must then be granted explicitly and narrowly.

The check supports both standard and tagged PostgreSQL dollar-quoted function bodies. PostgreSQL syntax validation runs separately through `pglast`.

These static checks reduce common privilege/search-path mistakes; they do not replace review of function logic, RLS policies, grants, trigger ownership or live role-based tests.
