# In-app notifications migration

Apply `supabase/migrations/20261226_in_app_notifications.sql` after the core schema and block-enforcement migration.

The migration creates private per-member notification records for:
- New connection requests.
- Accepted connection requests.
- New direct messages.
- Comments on a member's post.
- Likes on a member's post.

Notifications contain only an event type and record reference. They do not copy private message content or post/comment text. Database triggers create the records; authenticated clients cannot insert or delete notifications directly. Members can read only their own notifications and update only the `read_at` field. Notifications from a blocked account are hidden by the block-aware read policy.

## Apply and verify

1. Confirm the target project reference is `llblhfaohbwymyxqyazm`.
2. Confirm backup/PITR availability.
3. Apply the core schema and block-enforcement migration first.
4. Run this migration in Supabase SQL Editor.
5. Confirm the `notifications` table, indexes, RLS and five trigger attachments exist.
6. Test using two independent member accounts: request/accept a connection, send a message, comment on a post and like a post. Confirm the recipient sees the event, cannot see another member's events, and can mark only their own event read.
7. Repeat a relevant test after blocking to confirm blocked actors' notifications are hidden.

The migration is not production-verified merely because SQL syntax checks pass. Test trigger execution and RLS in the target database.
