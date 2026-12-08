# 우리 결혼 준비 (Wedding Planner)

A mobile-first wedding planner for two people, in one HTML file. Built on Supabase (Postgres + Realtime + Storage).

- D-day header with budget and progress stats
- Tabs for to-dos, a vendor quote and budget sheet, notes, and photos
- Both partners sign in to one shared account, and edits sync live through Supabase Realtime
- Row Level Security so only signed-in users can read or write

## Setup
1. Create a Supabase project, paste `setup.sql` into the SQL Editor, and run it.
2. In `index.html`, fill in `CFG` (project URL, publishable key, login email).
3. Open `index.html`, or serve it with GitHub Pages.

Stack: vanilla HTML/CSS/JS, Supabase JS v2
