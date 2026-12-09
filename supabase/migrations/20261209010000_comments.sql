create table if not exists public.comments (
  id         bigint generated always as identity primary key,
  item_id    text not null,
  author     text not null check (char_length(author) between 1 and 40),
  body       text not null check (char_length(body) between 1 and 1000),
  created_at timestamptz not null default now()
);

create index if not exists comments_item_id_idx on public.comments (item_id, created_at);

alter table public.comments enable row level security;

create policy "read comments"   on public.comments for select using (true);
create policy "insert comments" on public.comments for insert with check (true);
create policy "delete comments" on public.comments for delete using (true);
