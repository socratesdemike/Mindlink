-- MINDLINK release-hardening migration
-- Apply this file in Supabase SQL Editor after reviewing it.
-- It is transactional and safe to re-run. It does not drop member data.

begin;

-- Message reports are part of the moderation audit vocabulary.
alter table public.moderation_actions
  drop constraint if exists moderation_actions_target_type_check;
alter table public.moderation_actions
  add constraint moderation_actions_target_type_check
  check (target_type in ('member','post','comment','message','opportunity'));

-- Move staff-only notes into separate tables so member-facing rows never
-- expose them through PostgREST column selection.
create table if not exists public.moderation_report_private_notes (
  report_id bigint primary key references public.content_reports(id) on delete cascade,
  notes text not null default '' check (char_length(notes) <= 2000),
  updated_by uuid references auth.users(id) on delete set null,
  updated_at timestamptz not null default now()
);
create table if not exists public.moderation_appeal_private_notes (
  appeal_id bigint primary key references public.report_appeals(id) on delete cascade,
  notes text not null default '' check (char_length(notes) <= 2000),
  updated_by uuid references auth.users(id) on delete set null,
  updated_at timestamptz not null default now()
);
create table if not exists public.account_deletion_private_notes (
  request_id bigint primary key references public.account_deletion_requests(id) on delete cascade,
  notes text not null default '' check (char_length(notes) <= 2000),
  updated_by uuid references auth.users(id) on delete set null,
  updated_at timestamptz not null default now()
);

-- Normalize the author FK for installations that created these tables earlier.
alter table public.moderation_report_private_notes alter column updated_by drop not null;
alter table public.moderation_report_private_notes
  drop constraint if exists moderation_report_private_notes_updated_by_fkey;
alter table public.moderation_report_private_notes
  add constraint moderation_report_private_notes_updated_by_fkey
  foreign key (updated_by) references auth.users(id) on delete set null;
alter table public.moderation_appeal_private_notes alter column updated_by drop not null;
alter table public.moderation_appeal_private_notes
  drop constraint if exists moderation_appeal_private_notes_updated_by_fkey;
alter table public.moderation_appeal_private_notes
  add constraint moderation_appeal_private_notes_updated_by_fkey
  foreign key (updated_by) references auth.users(id) on delete set null;
alter table public.account_deletion_private_notes alter column updated_by drop not null;
alter table public.account_deletion_private_notes
  drop constraint if exists account_deletion_private_notes_updated_by_fkey;
alter table public.account_deletion_private_notes
  add constraint account_deletion_private_notes_updated_by_fkey
  foreign key (updated_by) references auth.users(id) on delete set null;

alter table public.moderation_report_private_notes enable row level security;
alter table public.moderation_appeal_private_notes enable row level security;
alter table public.account_deletion_private_notes enable row level security;

drop policy if exists "Staff can manage private report notes" on public.moderation_report_private_notes;
create policy "Staff can manage private report notes"
on public.moderation_report_private_notes for all to authenticated
using (public.is_mindlink_moderator())
with check (public.is_mindlink_moderator() and updated_by = auth.uid());

drop policy if exists "Staff can manage private appeal notes" on public.moderation_appeal_private_notes;
create policy "Staff can manage private appeal notes"
on public.moderation_appeal_private_notes for all to authenticated
using (public.is_mindlink_moderator())
with check (public.is_mindlink_moderator() and updated_by = auth.uid());

drop policy if exists "Admins can manage private deletion notes" on public.account_deletion_private_notes;
create policy "Admins can manage private deletion notes"
on public.account_deletion_private_notes for all to authenticated
using (public.is_mindlink_admin())
with check (public.is_mindlink_admin() and updated_by = auth.uid());

revoke all on public.moderation_report_private_notes,
  public.moderation_appeal_private_notes,
  public.account_deletion_private_notes from public, anon, authenticated;
grant select, insert, update on public.moderation_report_private_notes,
  public.moderation_appeal_private_notes to authenticated;
grant select, insert, update on public.account_deletion_private_notes to authenticated;

-- Preserve existing notes before removing their API visibility.
insert into public.moderation_report_private_notes(report_id, notes, updated_by)
select id, moderator_notes, reviewed_by
from public.content_reports
where moderator_notes <> ''
on conflict (report_id) do nothing;

insert into public.moderation_appeal_private_notes(appeal_id, notes, updated_by)
select id, moderator_notes, reviewed_by
from public.report_appeals
where moderator_notes <> ''
on conflict (appeal_id) do nothing;

insert into public.account_deletion_private_notes(request_id, notes, updated_by)
select id, admin_notes, reviewed_by
from public.account_deletion_requests
where admin_notes <> ''
on conflict (request_id) do nothing;

-- Revoke broad grants first, then grant only member-safe columns.
revoke all on public.content_reports from authenticated;
grant select (id, reporter_id, target_type, target_id, reported_member_id,
  reason, details, status, created_at, reviewed_by, reviewed_at)
on public.content_reports to authenticated;
grant insert (reporter_id, target_type, target_id, reason, details)
on public.content_reports to authenticated;
grant update (status, reviewed_by, reviewed_at)
on public.content_reports to authenticated;

revoke all on public.report_appeals from authenticated;
grant select (id, report_id, appellant_id, appeal_text, status, reviewed_by,
  reviewed_at, created_at)
on public.report_appeals to authenticated;
grant insert (report_id, appellant_id, appeal_text)
on public.report_appeals to authenticated;
grant update (status, reviewed_by, reviewed_at)
on public.report_appeals to authenticated;

revoke all on public.account_deletion_requests from authenticated;
grant select (id, user_id, reason, status, reviewed_by, reviewed_at, created_at)
on public.account_deletion_requests to authenticated;
grant insert (user_id, reason)
on public.account_deletion_requests to authenticated;
grant update (status, reviewed_by, reviewed_at)
on public.account_deletion_requests to authenticated;

commit;
