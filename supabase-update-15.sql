-- 追加の設定（15）：モンスターの効果音（MP3）をみんなに聞こえるようにする（2026-11-29）
-- すでに supabase-setup.sql を実行したプロジェクトで、1 回だけ実行してください。
-- 実行しないと、えらんだ MP3 は自分の画面だけで鳴ります。

-- 1. 置いた物の表に「効果音」の列（どの時にどの MP3 を鳴らすか。短い文字だけ）
alter table public.props add column if not exists snd text check (snd is null or char_length(snd) <= 1200);
grant update (snd) on public.props to anon, authenticated;

-- 2. 保存場所（props バケット）に MP3 も入れられるようにする
update storage.buckets
  set allowed_mime_types = array['model/gltf-binary', 'application/octet-stream', 'audio/mpeg', 'audio/mp3']
  where id = 'props';
drop policy if exists "props files add" on storage.objects;
create policy "props files add" on storage.objects for insert to anon, authenticated
  with check (bucket_id = 'props' and name ~ '^[0-9a-f-]{36}\.(glb|mp3)$');
