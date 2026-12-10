create table if not exists public.suggestions (
  id         bigint generated always as identity primary key,
  item_id    text not null unique check (item_id ~ '^s-[a-z0-9-]{1,80}$'),
  section    text not null check (char_length(section) between 1 and 60),
  name       text not null check (char_length(name) between 1 and 120),
  price      text check (char_length(price) <= 80),
  note       text check (char_length(note) <= 600),
  link       text check (link ~ '^https?://' and char_length(link) <= 500),
  local_name text check (char_length(local_name) <= 120),
  author     text not null check (char_length(author) between 1 and 40),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists suggestions_section_idx on public.suggestions (section, created_at);

alter table public.suggestions enable row level security;

create policy "read suggestions"   on public.suggestions for select using (true);
create policy "insert suggestions" on public.suggestions for insert with check (true);
create policy "update suggestions" on public.suggestions for update using (true) with check (true);
create policy "delete suggestions" on public.suggestions for delete using (true);
