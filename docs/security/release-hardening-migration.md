# Release-hardening database migration

The application changes in this pull request use three separate tables for staff-only moderation and deletion notes. Apply `supabase/migrations/20261226_release_hardening_private_notes.sql` to the MINDLINK Supabase project before deploying the updated moderation interface.

## Safe application sequence

1. Confirm the project ref is `llblhfaohbwymyxqyazm`.
2. Take/confirm a current database backup or point-in-time recovery availability.
3. Open Supabase SQL Editor and review the migration.
4. Run the migration as a trusted database owner/admin.
5. Verify the three private-note tables and column privileges using the read-only checks below.
6. Only then enable the updated moderation interface for staff testing.

The migration is wrapped in a transaction, creates the private tables idempotently, preserves existing notes with `ON CONFLICT DO NOTHING`, and restricts authenticated table grants to member-safe columns. It assumes the current MINDLINK schema created by `supabase/setup.sql`, including the moderation helper functions and report tables. It does not create moderator roles or grant anyone a moderator/admin role.

## Read-only verification

```sql
select table_name
from information_schema.tables
where table_schema = 'public'
  and table_name in (
    'moderation_report_private_notes',
    'moderation_appeal_private_notes',
    'account_deletion_private_notes'
  )
order by table_name;

select table_name, column_name, privilege_type
from information_schema.column_privileges
where table_schema = 'public'
  and grantee = 'authenticated'
  and table_name in (
    'content_reports',
    'report_appeals',
    'account_deletion_requests'
  )
order by table_name, column_name, privilege_type;
```

Expected: all three private tables exist; authenticated members have no SELECT privilege on the legacy `moderator_notes` or `admin_notes` columns. Row-level policies still determine which safe rows members and moderators can access.

## Important

Do not run the entire `supabase/setup.sql` just to apply this change. Use this focused migration. Test with separate ordinary-member, moderator, and admin accounts before relying on the workflow in production.
