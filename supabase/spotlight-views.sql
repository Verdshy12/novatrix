-- Run this once in the Supabase SQL Editor, then add your project URL and public anon key
-- to the novatrix-supabase-url and novatrix-supabase-anon-key meta tags in index.html.
create table if not exists public.spotlight_views (
  spotlight_slug text primary key,
  views bigint not null default 0 check (views >= 0)
);

alter table public.spotlight_views enable row level security;
revoke all on public.spotlight_views from public, anon, authenticated;

create or replace function public.increment_spotlight_view(p_spotlight_slug text)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  updated_views bigint;
begin
  if p_spotlight_slug is distinct from 'elizabeth-kilulu' then
    raise exception 'Unknown spotlight';
  end if;

  insert into public.spotlight_views as current_spotlight (spotlight_slug, views)
  values (p_spotlight_slug, 1)
  on conflict (spotlight_slug)
  do update set views = current_spotlight.views + 1
  returning views into updated_views;

  return updated_views;
end;
$$;

revoke all on function public.increment_spotlight_view(text) from public, anon, authenticated;
grant execute on function public.increment_spotlight_view(text) to anon, authenticated;
