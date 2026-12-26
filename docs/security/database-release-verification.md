# Database release verification

Run `supabase/verify_release_readiness.sql` in the SQL Editor of the intended MINDLINK Supabase project after applying:

1. `20261226_member_search_indexes.sql`
2. `20261226_block_enforcement.sql`
3. `20261226_release_hardening_private_notes.sql`

The verification script is read-only. It returns one row per database check with either `PASS` or `ACTION REQUIRED`. Do not sign off the database while any check requires action.

## Important limits

- The script checks schema objects, selected RLS policies, extension/index presence, RLS activation and column/table grants.
- It does not prove the policies behave correctly for real users. Complete the separate-account member/block tests and moderator/admin workflow tests in the migration guides.
- It does not verify backups, restore capability, email delivery, rate limits, monitoring or production traffic.
- Run it only after confirming the Supabase project reference is `llblhfaohbwymyxqyazm`.
