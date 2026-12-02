-- 追加の設定（17）：スコップで掘った・盛った地面（2026-12-02）
-- すでに supabase-setup.sql を実行したプロジェクトで、1 回だけ実行してください。
-- 実行しないと、掘った地面は「いまいる人」の画面にしか残りません（あとから来た人や、開きなおした画面では、もとの地面です）。

-- cell：2m 格子の点の番号（横の番号 × 32768 ＋ たての番号）、d：もとの地面からの高さの差（m。掘ると マイナス、盛ると プラス）
create table if not exists public.digs (
  cell integer primary key check (cell between 0 and 900000000),
  d real not null check (d between -6 and 4),
  by text not null default '' check (char_length(by) <= 40),
  updated_at timestamptz not null default now()
);
alter table public.digs enable row level security;
drop policy if exists "digs read" on public.digs;
drop policy if exists "digs add" on public.digs;
drop policy if exists "digs change" on public.digs;
create policy "digs read" on public.digs for select to anon, authenticated using (true);
create policy "digs add" on public.digs for insert to anon, authenticated with check (true);
create policy "digs change" on public.digs for update to anon, authenticated using (true) with check (true);
grant select, insert, update on public.digs to anon, authenticated;

-- 掘ったことを すぐ知らせる
do $$ begin
  alter publication supabase_realtime add table public.digs;
exception when duplicate_object then null;
end $$;
