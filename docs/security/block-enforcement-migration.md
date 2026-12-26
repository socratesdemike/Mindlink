# Block-enforcement migration

Apply `supabase/migrations/20261226_block_enforcement.sql` only after confirming the base schema includes `member_blocks`, `profiles`, `posts`, `post_comments`, `post_likes`, `connection_requests`, `messages` and `opportunities`.

The migration replaces the block-pair helper with a caller-scoped version and enforces blocks at the database boundary for profile/post/comment/message visibility, comments, likes, direct messages, connection requests, message read receipts and opportunity discovery.

## Apply safely

1. Confirm the Supabase project reference is `llblhfaohbwymyxqyazm`.
2. Confirm a current backup or point-in-time recovery is available.
3. Review and run this migration in the Supabase SQL Editor as a trusted database owner.
4. Run the read-only checks below and then test with two independent member accounts, A and B.

## Read-only verification

```sql
select routine_name, security_type
from information_schema.routines
where routine_schema = 'public'
  and routine_name = 'is_blocked_pair';

select tablename, policyname, cmd
from pg_policies
where schemaname = 'public'
  and tablename in (
    'profiles','posts','post_comments','post_likes',
    'connection_requests','messages','opportunities'
  )
order by tablename, policyname;
```

## Required behavioural test

- With no block, A and B can use the ordinary permitted workflows.
- When A blocks B, B's profile/content/messages and direct-contact actions are no longer visible or available to A, and vice versa, according to the mutual-block policy.
- Unrelated member C must not be able to query the block relationship between A and B through the helper.
- Unblocking restores only future visibility/contact permissions; it does not recreate deleted content or historical messages.

SQL syntax validation alone does not prove RLS behaviour. Complete the two-account tests before marking this security change production-verified.
