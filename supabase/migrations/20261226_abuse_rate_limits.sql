-- MINDLINK database-side anti-abuse rate limits
-- Apply after the core schema, knowledge library and community-spaces migrations.
-- Limits are deliberately generous starter defaults and should be tuned from pilot evidence.
begin;

create or replace function public.enforce_mindlink_insert_rate_limit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor_id uuid;
  actor_column text;
  max_actions integer;
  window_size interval;
  recent_actions bigint;
begin
  case tg_table_name
    when 'posts' then
      actor_id := new.user_id;
      actor_column := 'user_id';
      max_actions := 10;
      window_size := interval '1 hour';
    when 'post_comments' then
      actor_id := new.user_id;
      actor_column := 'user_id';
      max_actions := 40;
      window_size := interval '1 hour';
    when 'messages' then
      actor_id := new.sender_id;
      actor_column := 'sender_id';
      max_actions := 60;
      window_size := interval '1 hour';
    when 'connection_requests' then
      actor_id := new.requester_id;
      actor_column := 'requester_id';
      max_actions := 20;
      window_size := interval '1 day';
    when 'opportunities' then
      actor_id := new.owner_id;
      actor_column := 'owner_id';
      max_actions := 5;
      window_size := interval '1 day';
    when 'content_reports' then
      actor_id := new.reporter_id;
      actor_column := 'reporter_id';
      max_actions := 10;
      window_size := interval '1 day';
    when 'community_posts' then
      actor_id := new.author_id;
      actor_column := 'author_id';
      max_actions := 20;
      window_size := interval '1 hour';
    when 'knowledge_resources' then
      actor_id := new.owner_id;
      actor_column := 'owner_id';
      max_actions := 10;
      window_size := interval '1 day';
    else
      raise exception 'Rate-limit trigger is not configured for this table';
  end case;

  if actor_id is null then
    raise exception 'An authenticated member is required';
  end if;

  perform pg_advisory_xact_lock(
    hashtextextended('mindlink_rate:' || tg_table_name || ':' || actor_id::text, 0)
  );

  execute format(
    'select count(*) from public.%I where %I = $1 and created_at > now() - $2',
    tg_table_name,
    actor_column
  )
  into recent_actions
  using actor_id, window_size;

  if recent_actions >= max_actions then
    raise exception 'You have reached the activity limit. Please wait before trying again.'
      using errcode = 'P0001';
  end if;

  return new;
end;
$$;

revoke all on function public.enforce_mindlink_insert_rate_limit() from public, anon, authenticated;

drop trigger if exists mindlink_rate_limit_posts on public.posts;
create trigger mindlink_rate_limit_posts
before insert on public.posts
for each row execute function public.enforce_mindlink_insert_rate_limit();

drop trigger if exists mindlink_rate_limit_comments on public.post_comments;
create trigger mindlink_rate_limit_comments
before insert on public.post_comments
for each row execute function public.enforce_mindlink_insert_rate_limit();

drop trigger if exists mindlink_rate_limit_messages on public.messages;
create trigger mindlink_rate_limit_messages
before insert on public.messages
for each row execute function public.enforce_mindlink_insert_rate_limit();

drop trigger if exists mindlink_rate_limit_connections on public.connection_requests;
create trigger mindlink_rate_limit_connections
before insert on public.connection_requests
for each row execute function public.enforce_mindlink_insert_rate_limit();

drop trigger if exists mindlink_rate_limit_opportunities on public.opportunities;
create trigger mindlink_rate_limit_opportunities
before insert on public.opportunities
for each row execute function public.enforce_mindlink_insert_rate_limit();

drop trigger if exists mindlink_rate_limit_reports on public.content_reports;
create trigger mindlink_rate_limit_reports
before insert on public.content_reports
for each row execute function public.enforce_mindlink_insert_rate_limit();

drop trigger if exists mindlink_rate_limit_community_posts on public.community_posts;
create trigger mindlink_rate_limit_community_posts
before insert on public.community_posts
for each row execute function public.enforce_mindlink_insert_rate_limit();

drop trigger if exists mindlink_rate_limit_knowledge_resources on public.knowledge_resources;
create trigger mindlink_rate_limit_knowledge_resources
before insert on public.knowledge_resources
for each row execute function public.enforce_mindlink_insert_rate_limit();

commit;
