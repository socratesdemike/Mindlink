# Database release verification

Run `supabase/verify_release_readiness.sql` in the SQL Editor of the intended MINDLINK Supabase project only after the base schema and the focused migrations below have been applied.

## Required migration order

First confirm the base schema from `supabase/setup.sql` is already present. If the project already contains member data, do not blindly rerun the full setup script; review the current database state and use the focused migrations.

Apply one migration at a time, in this order:

1. `20261226_member_search_indexes.sql` — installs `pg_trgm` and member-directory indexes.
2. `20261226_talent_showcase_profiles.sql` — adds skills and portfolio fields; its optional trigram index uses the extension installed in step 1.
3. `20261226_block_enforcement.sql` — enforces block rules across core member interactions.
4. `20261226_release_hardening_private_notes.sql` — separates staff-only notes and restricts sensitive column grants.
5. `20261226_in_app_notifications.sql` — adds trigger-generated, member-scoped notifications; requires the block helper from step 3.
6. `20261226_knowledge_library.sql` — adds the searchable resource library and private bookmarks; requires the block helper.
7. `20261226_community_spaces.sql` — adds public/private communities, membership approvals and member-only posts; requires the block helper.
8. `20261226_abuse_rate_limits.sql` — adds per-member database-side insert limits; requires the core, knowledge and community tables.

For every migration:
- Confirm the project reference is `llblhfaohbwymyxqyazm`.
- Confirm a current backup or point-in-time recovery is available.
- Review the exact SQL file before running it.
- Run it in Supabase SQL Editor as a trusted database owner.
- Stop if any error appears; do not proceed to the next migration until it is understood.

## Verification gate

Run `supabase/verify_release_readiness.sql`. It is read-only and returns one row per database check with either `PASS` or `ACTION REQUIRED`. Do not sign off the database while any check requires action.

Then complete separate-account behavioural tests:
- Member A and B profile discovery, skills search, connections, messages, read receipts, posts, likes and comments.
- Blocking and unblocking across profiles, feed, messages, opportunities, notifications, knowledge resources and community spaces.
- Public/private community creation, join requests, manager approval, post visibility and leaving.
- Notification isolation and read-state ownership.
- Knowledge resource publishing, bookmarking and archiving.
- Controlled tests of all eight rate limits, including concurrency and reset windows.
- Moderator and administrator access, private notes, appeals and deletion requests.

## Important limits

- The script checks schema objects, selected RLS policies, extension/index presence, RLS activation, notification/community/rate-limit triggers and sensitive grants.
- It does not prove the policies behave correctly for real users. Complete the separate-account tests above and the migration-specific tests in the security guides.
- Rate limits are starter defaults; tune them from pilot data and add edge-level bot controls before broad public release.
- It does not verify backups, restore capability, email delivery, monitoring, privacy/legal compliance or production traffic.
- Run it only after confirming the Supabase project reference is `llblhfaohbwymyxqyazm`.
