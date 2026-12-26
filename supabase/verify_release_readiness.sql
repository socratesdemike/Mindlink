-- MINDLINK production release-readiness verification
-- READ ONLY: this script inspects the selected Supabase database and changes nothing.
-- Run only in the intended MINDLINK project after applying the three 20261226 migrations.
-- Expected output: one row per check; every row should be PASS before database sign-off.

with checks as (
  select
    'Base schema: core tables exist'::text as check_name,
    (
      to_regclass('public.profiles') is not null
      and to_regclass('public.posts') is not null
      and to_regclass('public.post_comments') is not null
      and to_regclass('public.post_likes') is not null
      and to_regclass('public.connection_requests') is not null
      and to_regclass('public.messages') is not null
      and to_regclass('public.opportunities') is not null
      and to_regclass('public.member_blocks') is not null
    ) as passed,
    'Profiles, posts, comments, likes, connections, messages, opportunities and member_blocks must exist.'::text as detail

  union all
  select
    'Profiles: skills and portfolio columns exist',
    (
      select count(*) = 2
      from information_schema.columns
      where table_schema = 'public'
        and table_name = 'profiles'
        and column_name in ('skills','portfolio_url')
    ),
    'Member profiles must include the skills summary and portfolio URL fields.'

  union all
  select
    'Search: pg_trgm extension installed',
    exists (select 1 from pg_extension where extname = 'pg_trgm'),
    'The pg_trgm extension must be installed.'

  union all
  select
    'Search: all profile trigram indexes exist',
    (
      select count(*) = 3
      from pg_indexes
      where schemaname = 'public'
        and indexname in (
          'profiles_full_name_trgm_idx',
          'profiles_username_trgm_idx',
          'profiles_bio_trgm_idx'
        )
    ),
    'All three profile GIN trigram indexes must exist.'

  union all
  select
    'Blocks: caller-scoped helper exists',
    exists (
      select 1 from pg_proc p
      join pg_namespace n on n.oid = p.pronamespace
      where n.nspname = 'public'
        and p.proname = 'is_blocked_pair'
        and p.prosecdef
    ),
    'public.is_blocked_pair(uuid, uuid) must exist as SECURITY DEFINER.'

  union all
  select
    'Blocks: required RLS policies exist',
    (
      select count(*) = 7
      from pg_policies
      where schemaname = 'public'
        and (
          (tablename = 'profiles' and policyname = 'Signed-in members can view profiles')
          or (tablename = 'posts' and policyname = 'Signed-in members can read posts')
          or (tablename = 'post_comments' and policyname = 'Signed-in members can read comments')
          or (tablename = 'post_likes' and policyname = 'Signed-in members can read likes')
          or (tablename = 'connection_requests' and policyname = 'Members can view their own connection requests')
          or (tablename = 'messages' and policyname = 'Participants can read their messages')
          or (tablename = 'opportunities' and policyname = 'Members can view open opportunities and their own')
        )
    ),
    'The block-aware SELECT policies must exist on all seven interaction tables.'

  union all
  select
    'Blocks: RLS enabled on all core interaction tables',
    (
      select count(*) = 7
      from pg_class c
      join pg_namespace n on n.oid = c.relnamespace
      where n.nspname = 'public'
        and c.relname in ('profiles','posts','post_comments','post_likes','connection_requests','messages','opportunities')
        and c.relrowsecurity
    ),
    'Row Level Security must be enabled on all seven core interaction tables.'

  union all
  select
    'Notifications: table and RLS are enabled',
    (
      exists (
        select 1 from pg_class c
        join pg_namespace n on n.oid = c.relnamespace
        where n.nspname = 'public'
          and c.relname = 'notifications'
          and c.relrowsecurity
      )
      and exists (
        select 1 from pg_policies
        where schemaname = 'public'
          and tablename = 'notifications'
          and policyname = 'Members can read their notifications'
      )
    ),
    'The notifications table must exist with RLS and its member-scoped read policy.'

  union all
  select
    'Notifications: all five event triggers exist',
    (
      select count(*) = 5
      from pg_trigger t
      join pg_class c on c.oid = t.tgrelid
      join pg_namespace n on n.oid = c.relnamespace
      where n.nspname = 'public'
        and not t.tgisinternal
        and t.tgname in (
          'mindlink_notify_connection_insert',
          'mindlink_notify_connection_update',
          'mindlink_notify_new_message',
          'mindlink_notify_post_like',
          'mindlink_notify_post_comment'
        )
    ),
    'Triggers must be attached to connection requests, messages, likes and comments.'

  union all
  select
    'Knowledge library: table and RLS policy exist',
    (
      exists (
        select 1 from pg_class c
        join pg_namespace n on n.oid = c.relnamespace
        where n.nspname = 'public'
          and c.relname = 'knowledge_resources'
          and c.relrowsecurity
      )
      and exists (
        select 1 from pg_policies
        where schemaname = 'public'
          and tablename = 'knowledge_resources'
          and policyname = 'Members can discover published knowledge resources'
      )
    ),
    'The knowledge_resources table must exist with RLS and its member-scoped discovery policy.'

  union all
  select
    'Knowledge library: member bookmarks are protected',
    (
      exists (
        select 1 from pg_class c
        join pg_namespace n on n.oid = c.relnamespace
        where n.nspname = 'public'
          and c.relname = 'knowledge_resource_saves'
          and c.relrowsecurity
      )
      and exists (
        select 1 from pg_policies
        where schemaname = 'public'
          and tablename = 'knowledge_resource_saves'
          and policyname = 'Members can view their saved resources'
      )
    ),
    'Member resource bookmarks must exist with RLS and an owner-only read policy.'

  union all
  select
    'Communities: all three tables have RLS enabled',
    (
      select count(*) = 3
      from pg_class c
      join pg_namespace n on n.oid = c.relnamespace
      where n.nspname = 'public'
        and c.relname in ('communities','community_members','community_posts')
        and c.relrowsecurity
    ),
    'Communities, memberships and community posts must all exist with RLS enabled.'

  union all
  select
    'Communities: owner membership trigger exists',
    exists (
      select 1 from pg_trigger t
      join pg_class c on c.oid = t.tgrelid
      join pg_namespace n on n.oid = c.relnamespace
      where n.nspname = 'public'
        and c.relname = 'communities'
        and t.tgname = 'mindlink_add_community_owner'
        and not t.tgisinternal
    ),
    'Community creation must automatically create the creator owner membership.'

  union all
  select
    'Abuse controls: private rate-event ledger is protected',
    (
      exists (
        select 1 from pg_class c
        join pg_namespace n on n.oid = c.relnamespace
        where n.nspname = 'public'
          and c.relname = 'mindlink_rate_limit_events'
          and c.relrowsecurity
      )
      and not has_table_privilege('authenticated','public.mindlink_rate_limit_events','SELECT')
      and not has_table_privilege('anon','public.mindlink_rate_limit_events','SELECT')
    ),
    'Rate-limit event history must have RLS enabled and no direct API-role SELECT grants.'

  union all
  select
    'Abuse controls: all eight rate-limit triggers exist',
    (
      select count(*) = 8
      from pg_trigger t
      join pg_class c on c.oid = t.tgrelid
      join pg_namespace n on n.oid = c.relnamespace
      where n.nspname = 'public'
        and not t.tgisinternal
        and t.tgname in (
          'mindlink_rate_limit_posts',
          'mindlink_rate_limit_comments',
          'mindlink_rate_limit_messages',
          'mindlink_rate_limit_connections',
          'mindlink_rate_limit_opportunities',
          'mindlink_rate_limit_reports',
          'mindlink_rate_limit_community_posts',
          'mindlink_rate_limit_knowledge_resources'
        )
    ),
    'All eight insert rate-limit triggers must be installed.'

  union all
  select
    'Privacy: all three private-note tables exist',
    (
      to_regclass('public.moderation_report_private_notes') is not null
      and to_regclass('public.moderation_appeal_private_notes') is not null
      and to_regclass('public.account_deletion_private_notes') is not null
    ),
    'All private-note tables must exist.'

  union all
  select
    'Privacy: private-note tables have RLS enabled',
    (
      select count(*) = 3
      from pg_class c
      join pg_namespace n on n.oid = c.relnamespace
      where n.nspname = 'public'
        and c.relname in ('moderation_report_private_notes','moderation_appeal_private_notes','account_deletion_private_notes')
        and c.relrowsecurity
    ),
    'RLS must be enabled on every private-note table.'

  union all
  select
    'Privacy: legacy staff-note columns are not readable by members',
    (
      not has_column_privilege('authenticated','public.content_reports','moderator_notes','SELECT')
      and not has_column_privilege('authenticated','public.report_appeals','moderator_notes','SELECT')
      and not has_column_privilege('authenticated','public.account_deletion_requests','admin_notes','SELECT')
    ),
    'Authenticated users must not have SELECT privilege on legacy staff-note columns.'

  union all
  select
    'Privacy: anonymous users cannot read private-note tables',
    (
      not has_table_privilege('anon','public.moderation_report_private_notes','SELECT')
      and not has_table_privilege('anon','public.moderation_appeal_private_notes','SELECT')
      and not has_table_privilege('anon','public.account_deletion_private_notes','SELECT')
    ),
    'The anon role must have no direct SELECT privilege on private-note tables.'
)
select
  check_name,
  case when passed then 'PASS' else 'ACTION REQUIRED' end as result,
  detail
from checks
order by check_name;
