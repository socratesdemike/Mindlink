-- MINDLINK block-enforcement migration
-- Apply after the base MINDLINK schema has created member_blocks and all core tables.
-- This migration changes database access rules; it does not alter or delete member content.
begin;

-- Restrict the helper so authenticated users can only test a pair that includes themselves.
create or replace function public.is_blocked_pair(first_member uuid, second_member uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select case
    when auth.uid() is null
      or (auth.uid() <> first_member and auth.uid() <> second_member)
    then false
    else exists (
      select 1 from public.member_blocks b
      where (b.blocker_id = first_member and b.blocked_id = second_member)
         or (b.blocker_id = second_member and b.blocked_id = first_member)
    )
  end;
$$;
revoke all on function public.is_blocked_pair(uuid, uuid) from public;
grant execute on function public.is_blocked_pair(uuid, uuid) to authenticated;

-- Hide profiles, posts, comments and messages across blocked pairs.
drop policy if exists "Signed-in members can view profiles" on public.profiles;
create policy "Signed-in members can view profiles" on public.profiles
for select to authenticated
using (id = auth.uid() or not public.is_blocked_pair(auth.uid(), id));

drop policy if exists "Signed-in members can read posts" on public.posts;
create policy "Signed-in members can read posts" on public.posts
for select to authenticated
using (not public.is_blocked_pair(auth.uid(), user_id));

drop policy if exists "Signed-in members can read comments" on public.post_comments;
create policy "Signed-in members can read comments" on public.post_comments
for select to authenticated
using (exists (
  select 1 from public.posts p
  where p.id = post_comments.post_id
    and not public.is_blocked_pair(auth.uid(), p.user_id)
    and not public.is_blocked_pair(auth.uid(), post_comments.user_id)
));

drop policy if exists "Members can comment as themselves" on public.post_comments;
create policy "Members can comment as themselves" on public.post_comments
for insert to authenticated
with check (auth.uid() = user_id and exists (
  select 1 from public.posts p
  where p.id = post_comments.post_id
    and not public.is_blocked_pair(auth.uid(), p.user_id)
));

drop policy if exists "Participants can read their messages" on public.messages;
create policy "Participants can read their messages" on public.messages
for select to authenticated
using ((auth.uid() = sender_id or auth.uid() = recipient_id)
  and not public.is_blocked_pair(sender_id, recipient_id));

drop policy if exists "Members can send messages as themselves" on public.messages;
create policy "Members can send messages as themselves" on public.messages
for insert to authenticated
with check (auth.uid() = sender_id and sender_id <> recipient_id
  and not public.is_blocked_pair(sender_id, recipient_id));

drop policy if exists "Recipients can mark messages as read" on public.messages;
create policy "Recipients can mark messages as read" on public.messages
for update to authenticated
using (auth.uid() = recipient_id
  and not public.is_blocked_pair(sender_id, recipient_id))
with check (auth.uid() = recipient_id
  and not public.is_blocked_pair(sender_id, recipient_id));

-- Prevent likes, connections and opportunity discovery across blocks.
drop policy if exists "Signed-in members can read likes" on public.post_likes;
create policy "Signed-in members can read likes" on public.post_likes
for select to authenticated using (exists (
  select 1 from public.posts p
  where p.id = post_likes.post_id
    and not public.is_blocked_pair(auth.uid(), p.user_id)
));
drop policy if exists "Members can like posts" on public.post_likes;
create policy "Members can like posts" on public.post_likes
for insert to authenticated with check (auth.uid() = user_id and exists (
  select 1 from public.posts p
  where p.id = post_likes.post_id
    and not public.is_blocked_pair(auth.uid(), p.user_id)
));

drop policy if exists "Members can send connection requests" on public.connection_requests;
create policy "Members can send connection requests" on public.connection_requests
for insert to authenticated
with check (auth.uid() = requester_id and requester_id <> recipient_id
  and not public.is_blocked_pair(requester_id, recipient_id));

drop policy if exists "Members can view their own connection requests" on public.connection_requests;
create policy "Members can view their own connection requests" on public.connection_requests
for select to authenticated
using ((auth.uid() = requester_id or auth.uid() = recipient_id)
  and not public.is_blocked_pair(requester_id, recipient_id));

drop policy if exists "Recipients can respond to requests" on public.connection_requests;
create policy "Recipients can respond to requests" on public.connection_requests
for update to authenticated
using (auth.uid() = recipient_id and status = 'pending'
  and not public.is_blocked_pair(requester_id, recipient_id))
with check (auth.uid() = recipient_id and status in ('accepted','declined')
  and not public.is_blocked_pair(requester_id, recipient_id));

drop policy if exists "Requesters can retry declined requests" on public.connection_requests;
create policy "Requesters can retry declined requests" on public.connection_requests
for update to authenticated
using (auth.uid() = requester_id and status = 'declined'
  and not public.is_blocked_pair(requester_id, recipient_id))
with check (auth.uid() = requester_id and status = 'pending'
  and not public.is_blocked_pair(requester_id, recipient_id));

drop policy if exists "Members can view open opportunities and their own" on public.opportunities;
create policy "Members can view open opportunities and their own" on public.opportunities
for select to authenticated
using ((status = 'open' or auth.uid() = owner_id)
  and (auth.uid() = owner_id or not public.is_blocked_pair(auth.uid(), owner_id)));

commit;
