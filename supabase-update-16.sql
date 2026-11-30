-- 追加の設定（16）：野良モンスターを倒した記録（2026-11-30）
-- すでに supabase-setup.sql を実行したプロジェクトで、1 回だけ実行してください。
-- 実行しないと、倒したことは「いまいる人」と自分の画面にしか残りません（あとから来た人の画面では、まだ生きています）。

-- 何回目のモンスター（slot）を、いつ（t：ミリ秒）、だれが倒したか。いちばん先に書いた人の記録が残る
create table if not exists public.wild_kills (
  slot integer primary key check (slot between 0 and 100000000),
  t bigint not null check (t > 0),
  by text not null check (char_length(by) between 1 and 40),
  name text not null default '' check (char_length(name) <= 24),
  created_at timestamptz not null default now()
);
alter table public.wild_kills enable row level security;
drop policy if exists "wild read" on public.wild_kills;
drop policy if exists "wild add" on public.wild_kills;
create policy "wild read" on public.wild_kills for select to anon, authenticated using (true);
create policy "wild add" on public.wild_kills for insert to anon, authenticated with check (true);
grant select, insert on public.wild_kills to anon, authenticated;

-- 倒したことを すぐ知らせる
do $$ begin
  alter publication supabase_realtime add table public.wild_kills;
exception when duplicate_object then null;
end $$;
