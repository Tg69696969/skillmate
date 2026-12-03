-- SkillMate additions: one-time setup OR rename the previous nine v3_ tables.
-- Back up and test first. Stop if there are conflicting or partial table sets.
-- Do not run schema.sql again. This script preserves existing rows on rename.
begin;
do $$
declare
  t text;
  names text[] := array['posts', 'rooms', 'room_members', 'room_messages', 'sessions', 'reviews', 'post_likes', 'saved_posts', 'post_comments'];
  old_count integer := 0;
begin
  foreach t in array names loop
    if to_regclass(format('public.%I', t)) is not null then
      raise exception 'Target public.% already exists; stop to avoid overwriting or duplicating data', t;
    end if;
    if to_regclass(format('public.%I', 'v3_' || t)) is not null then
      old_count := old_count + 1;
    end if;
  end loop;
  if old_count <> 0 and old_count <> cardinality(names) then
    raise exception 'Partial old v3_ table set (% of %); resolve before migration', old_count, cardinality(names);
  end if;
  if to_regprocedure('public.respond_session(bigint,text)') is not null or
     to_regprocedure('public.confirm_completion(bigint)') is not null then
    raise exception 'Target function already exists; resolve before migration';
  end if;
  if old_count = cardinality(names) then
    foreach t in array names loop
      execute format('alter table public.%I rename to %I', 'v3_' || t, t);
    end loop;
  end if;
end $$;
alter index if exists public.v3_posts_author_idx rename to posts_author_idx;
alter index if exists public.v3_room_messages_room_idx rename to room_messages_room_idx;
alter index if exists public.v3_sessions_host_idx rename to sessions_host_idx;
alter index if exists public.v3_sessions_guest_idx rename to sessions_guest_idx;
create table if not exists public.posts (
 id bigint generated always as identity primary key,
 author_id uuid not null references public.profiles(id) on delete cascade,
 title text not null check (length(title) between 1 and 100),
 caption text not null default '' check (length(caption)<=1000),
 media_url text check (media_url is null or media_url like 'https://%'),
 kind text not null check (kind in ('feed','portfolio')),
 created_at timestamptz not null default now()
);
create table if not exists public.rooms (
 id bigint generated always as identity primary key,
 owner_id uuid not null references public.profiles(id) on delete cascade,
 title text not null check (length(title) between 1 and 80),
 description text not null default '' check(length(description)<=500),
 created_at timestamptz not null default now()
);
create table if not exists public.room_members (
 room_id bigint references public.rooms(id) on delete cascade,
 user_id uuid references public.profiles(id) on delete cascade,
 primary key(room_id,user_id)
);
create table if not exists public.room_messages (
 id bigint generated always as identity primary key,
 room_id bigint not null references public.rooms(id) on delete cascade,
 sender_id uuid not null references public.profiles(id) on delete cascade,
 body text not null check(length(body) between 1 and 1000),
 created_at timestamptz not null default now()
);
create table if not exists public.sessions (
 id bigint generated always as identity primary key,
 request_id bigint not null references public.requests(id) on delete cascade,
 host_id uuid not null references public.profiles(id) on delete cascade,
 guest_id uuid not null references public.profiles(id) on delete cascade,
 title text not null check(length(title) between 1 and 100),
 starts_at timestamptz not null,
 status text not null default 'proposed' check(status in ('proposed','confirmed','cancelled','completed')),
 host_completed boolean not null default false,
 guest_completed boolean not null default false,
 completed_at timestamptz,
 check(host_id<>guest_id), unique(request_id,starts_at)
);
create table if not exists public.reviews (
 id bigint generated always as identity primary key,
 session_id bigint not null references public.sessions(id) on delete cascade,
 reviewer_id uuid not null references public.profiles(id) on delete cascade,
 rating int not null check(rating between 1 and 5),
 body text not null default '' check(length(body)<=500),
 created_at timestamptz not null default now(),
 unique(session_id,reviewer_id)
);
alter table public.posts enable row level security;
alter table public.rooms enable row level security;
alter table public.room_members enable row level security;
alter table public.room_messages enable row level security;
alter table public.sessions enable row level security;
alter table public.reviews enable row level security;
drop policy if exists v3_posts_read on public.posts;
drop policy if exists posts_read on public.posts;
create policy posts_read on public.posts for select to authenticated using(author_id=auth.uid() or exists(select 1 from public.public_profiles p where p.id=author_id));
drop policy if exists v3_posts_insert on public.posts;
drop policy if exists posts_insert on public.posts;
create policy posts_insert on public.posts for insert to authenticated with check(author_id=auth.uid());
drop policy if exists v3_posts_delete on public.posts;
drop policy if exists posts_delete on public.posts;
create policy posts_delete on public.posts for delete to authenticated using(author_id=auth.uid());
drop policy if exists v3_rooms_read on public.rooms;
drop policy if exists rooms_read on public.rooms;
create policy rooms_read on public.rooms for select to authenticated using(true);
drop policy if exists v3_rooms_insert on public.rooms;
drop policy if exists rooms_insert on public.rooms;
create policy rooms_insert on public.rooms for insert to authenticated with check(owner_id=auth.uid());
drop policy if exists v3_members_read on public.room_members;
drop policy if exists members_read on public.room_members;
create policy members_read on public.room_members for select to authenticated using(user_id=auth.uid());
drop policy if exists v3_members_join on public.room_members;
drop policy if exists members_join on public.room_members;
create policy members_join on public.room_members for insert to authenticated with check(user_id=auth.uid());
drop policy if exists v3_members_update on public.room_members;
drop policy if exists members_update on public.room_members;
create policy members_update on public.room_members for update to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
drop policy if exists v3_messages_read on public.room_messages;
drop policy if exists messages_read on public.room_messages;
create policy messages_read on public.room_messages for select to authenticated using(exists(select 1 from public.room_members m where m.room_id=room_messages.room_id and m.user_id=auth.uid()) and (sender_id=auth.uid() or exists(select 1 from public.public_profiles p where p.id=sender_id)));
drop policy if exists v3_messages_send on public.room_messages;
drop policy if exists messages_send on public.room_messages;
create policy messages_send on public.room_messages for insert to authenticated with check(sender_id=auth.uid() and exists(select 1 from public.room_members m where m.room_id=room_messages.room_id and m.user_id=auth.uid()));
drop policy if exists v3_sessions_read on public.sessions;
drop policy if exists sessions_read on public.sessions;
create policy sessions_read on public.sessions for select to authenticated using(auth.uid() in (host_id,guest_id));
drop policy if exists v3_sessions_book on public.sessions;
drop policy if exists sessions_book on public.sessions;
create policy sessions_book on public.sessions for insert to authenticated with check(host_id=auth.uid() and starts_at>now() and status='proposed' and not host_completed and not guest_completed and completed_at is null and exists(select 1 from public.requests r where r.id=request_id and r.status='accepted' and ((r.sender_id=host_id and r.receiver_id=guest_id) or (r.receiver_id=host_id and r.sender_id=guest_id))));
drop policy if exists v3_reviews_read on public.reviews;
drop policy if exists reviews_read on public.reviews;
create policy reviews_read on public.reviews for select to authenticated using(exists(select 1 from public.sessions s where s.id=session_id and auth.uid() in (s.host_id,s.guest_id)));
drop policy if exists v3_reviews_insert on public.reviews;
drop policy if exists reviews_insert on public.reviews;
create policy reviews_insert on public.reviews for insert to authenticated with check(reviewer_id=auth.uid() and exists(select 1 from public.sessions s where s.id=session_id and s.status='completed' and auth.uid() in (s.host_id,s.guest_id)));
revoke all on public.posts,public.rooms,public.room_members,public.room_messages,public.sessions,public.reviews from anon,authenticated;
grant select,insert,delete on public.posts to authenticated;
grant select,insert on public.rooms,public.room_messages,public.sessions,public.reviews to authenticated;
grant select,insert,update on public.room_members to authenticated;
-- Mutations use restricted functions. Clients cannot mark sessions complete unilaterally.
create or replace function public.respond_session(session_key bigint,new_status text) returns void language plpgsql security definer set search_path='' as $$
begin
 if auth.uid() is null or new_status not in ('confirmed','cancelled') then raise exception 'Invalid response'; end if;
 update public.sessions set status=new_status where id=session_key and status='proposed' and guest_id=auth.uid();
 if not found then raise exception 'Session unavailable'; end if;
end $$;
create or replace function public.confirm_completion(session_key bigint) returns void language plpgsql security definer set search_path='' as $$
declare r public.sessions%rowtype;
begin
 select * into r from public.sessions where id=session_key and status='confirmed' and starts_at+interval '1 hour'<=now() and auth.uid() in(host_id,guest_id) for update;
 if not found then raise exception 'Session not ready for completion'; end if;
 update public.sessions set host_completed=host_completed or host_id=auth.uid(),guest_completed=guest_completed or guest_id=auth.uid() where id=session_key;
 update public.sessions set status='completed',completed_at=now() where id=session_key and host_completed and guest_completed;
end $$;
revoke all on function public.respond_session(bigint,text),public.confirm_completion(bigint) from public,anon;
grant execute on function public.respond_session(bigint,text),public.confirm_completion(bigint) to authenticated;
create index if not exists posts_author_idx on public.posts(author_id,created_at desc);
create index if not exists room_messages_room_idx on public.room_messages(room_id,created_at);
create index if not exists sessions_host_idx on public.sessions(host_id);
create index if not exists sessions_guest_idx on public.sessions(guest_id);
-- Public media: do not upload confidential images. URL possession permits viewing.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('skillmate-media','skillmate-media',true,5242880,array['image/jpeg','image/png','image/webp']) on conflict(id) do nothing;
drop policy if exists v3_media_insert on storage.objects;
drop policy if exists media_insert on storage.objects;
create policy media_insert on storage.objects for insert to authenticated with check(bucket_id='skillmate-media' and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists v3_media_delete on storage.objects;
drop policy if exists media_delete on storage.objects;
create policy media_delete on storage.objects for delete to authenticated using(bucket_id='skillmate-media' and (storage.foldername(name))[1]=auth.uid()::text);
alter table public.posts add column if not exists media_type text not null default 'image' check(media_type in ('image','video'));
create table if not exists public.post_likes(post_id bigint references public.posts(id) on delete cascade,user_id uuid references public.profiles(id) on delete cascade,primary key(post_id,user_id));
create table if not exists public.saved_posts(post_id bigint references public.posts(id) on delete cascade,user_id uuid references public.profiles(id) on delete cascade,primary key(post_id,user_id));
create table if not exists public.post_comments(id bigint generated always as identity primary key,post_id bigint not null references public.posts(id) on delete cascade,author_id uuid not null references public.profiles(id) on delete cascade,body text not null check(length(body) between 1 and 500),created_at timestamptz not null default now());
alter table public.post_likes enable row level security;
alter table public.saved_posts enable row level security;
alter table public.post_comments enable row level security;
drop policy if exists v3_likes_read on public.post_likes;
drop policy if exists likes_read on public.post_likes;
create policy likes_read on public.post_likes for select to authenticated using(exists(select 1 from public.posts p where p.id=post_id));
drop policy if exists v3_likes_write on public.post_likes;
drop policy if exists likes_write on public.post_likes;
create policy likes_write on public.post_likes for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid() and exists(select 1 from public.posts p where p.id=post_id));
drop policy if exists v3_saved_own on public.saved_posts;
drop policy if exists saved_own on public.saved_posts;
create policy saved_own on public.saved_posts for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid() and exists(select 1 from public.posts p where p.id=post_id));
drop policy if exists v3_comments_read on public.post_comments;
drop policy if exists comments_read on public.post_comments;
create policy comments_read on public.post_comments for select to authenticated using(exists(select 1 from public.posts p where p.id=post_id) and (author_id=auth.uid() or exists(select 1 from public.public_profiles p where p.id=author_id)));
drop policy if exists v3_comments_write on public.post_comments;
drop policy if exists comments_write on public.post_comments;
create policy comments_write on public.post_comments for insert to authenticated with check(author_id=auth.uid() and exists(select 1 from public.posts p where p.id=post_id));
revoke all on public.post_likes,public.saved_posts,public.post_comments from anon,authenticated;
grant select,insert,update,delete on public.post_likes,public.saved_posts to authenticated;
grant select,insert on public.post_comments to authenticated;
update storage.buckets set file_size_limit=20971520,allowed_mime_types=array['image/jpeg','image/png','image/webp','video/mp4','video/webm'] where id='skillmate-media';
-- Old RPC bodies reference the old table names; remove only these exact functions.
drop function if exists public.v3_respond_session(bigint,text);
drop function if exists public.v3_confirm_completion(bigint);
notify pgrst, 'reload schema';
commit;
