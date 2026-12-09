# Host the Japan Trip page yourself (free) with shared voting

The page is one file, `index.html`. You host it anywhere free, and Jun and Mei's stars and passes sync through a free Supabase database. Nobody needs a Claude account.

Time: about 15 minutes. You can also hand this file to any coding agent (Claude Code, Cursor, etc.) and say "follow SETUP.md".

## 1. Create the database (Supabase, free tier)

1. Sign up at https://supabase.com and click **New project** (any name, e.g. `japan-trip`; pick a region near you; save the database password somewhere).
2. When it's ready, open **SQL Editor → New query**, paste this, and click **Run**:

```sql
create table if not exists public.votes (
  traveler   text primary key,
  stars      text[] not null default '{}',
  passes     text[] not null default '{}',
  updated_at timestamptz not null default now()
);

alter table public.votes enable row level security;

-- Anyone with the page can read and write votes (fine for a private trip page).
create policy "read votes"   on public.votes for select using (true);
create policy "insert votes" on public.votes for insert with check (traveler in ('Jun','Mei'));
create policy "update votes" on public.votes for update using (traveler in ('Jun','Mei')) with check (traveler in ('Jun','Mei'));
```

   If you change the traveler names in the page, change `'Jun','Mei'` here too.

3. Go to **Project Settings → API** (or **Data API**) and copy:
   - **Project URL** (looks like `https://abcdxyz.supabase.co`)
   - **anon public** key (a long string starting `eyJ…` or `sb_publishable_…`)

## 2. Paste the keys into the page

Open `index.html` in any text editor, search for `SETUP:` near the bottom, and fill in:

```js
var SUPABASE_URL = "https://abcdxyz.supabase.co";
var SUPABASE_ANON_KEY = "eyJ...your anon key...";
var TRAVELERS = ["Jun", "Mei"];
```

The anon key is designed to be public in web pages; the table policies above limit what it can do. Don't use the `service_role` key.

## 3. Put the page online (pick one)

- **Netlify Drop (easiest):** go to https://app.netlify.com/drop and drag the folder containing `index.html`. You get a link like `https://something.netlify.app`. Sign up (free) to keep it permanently.
- **GitHub Pages:** create a repo, upload `index.html`, then Settings → Pages → deploy from the `main` branch.
- **Vercel / Cloudflare Pages:** create a project from the folder or repo; no build step.

## 4. Use it

- Each person opens the link and picks their name in **I am:** (top of the shortlist). The choice is remembered on that device.
- Star or pass items. Votes save to Supabase and the page refreshes others' votes every ~8 seconds and whenever you come back to the tab.
- Gold = both starred; gray = someone passed. Filters: "Show starred only", "Hide passed".
- If the keys are blank, the page still works but votes save only in that browser.

## 5. Notes for whoever edits the page later

- Votes are keyed by each item's `data-id` attribute. **Never change an existing `data-id`.** If you split or merge an item, add the old id to the `ALIAS` map in the script.
- Convert Sets with `Array.from(...)` before saving (a past bug saved empty lists).
- To see raw votes: Supabase → Table Editor → `votes`.
- To reset votes: delete the rows in that table.

## Troubleshooting

- "Could not load votes (401/404)": URL or key wrong, or the SQL didn't run.
- "Could not save (401/403)": the insert/update policies are missing, or the name you picked isn't in the policy list.
- Nothing updates for the other person: wait ~8 seconds or switch tabs and back.
