create table if not exists public.votes (
  traveler   text primary key,
  stars      text[] not null default '{}',
  passes     text[] not null default '{}',
  updated_at timestamptz not null default now()
);

alter table public.votes enable row level security;

create policy "read votes"   on public.votes for select using (true);
create policy "insert votes" on public.votes for insert with check (traveler in ('Jun','Mei'));
create policy "update votes" on public.votes for update using (traveler in ('Jun','Mei')) with check (traveler in ('Jun','Mei'));
