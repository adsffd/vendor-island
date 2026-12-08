-- 廠商島資料庫:在 Supabase 後台 → SQL Editor 貼上整段後按 Run。

create table if not exists public.vendors (
  id uuid primary key references auth.users (id) on delete cascade, -- 一個帳號一份檔案
  name text not null check (char_length(name) between 1 and 40),
  cat text,
  plot text unique,                       -- 一塊地只能有一家
  descr text check (char_length(descr) <= 300),
  items text check (char_length(items) <= 120),
  phone text check (char_length(phone) <= 30),
  email text check (char_length(email) <= 80),
  web text check (web is null or web = '' or web like 'https://%'),
  color text,
  sample boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 管理員名單:把你的帳號 id 加進來就能刪除任何一筆(見 README)。
create table if not exists public.admins (
  user_id uuid primary key references auth.users (id) on delete cascade
);

alter table public.vendors enable row level security;
alter table public.admins enable row level security;

-- 任何人(含未登入訪客)都能看名錄
create policy "vendors are public" on public.vendors
  for select using (true);

-- 登入的廠商只能新增/修改自己那一筆
create policy "vendors insert own" on public.vendors
  for insert to authenticated with check (auth.uid() = id and sample = false);
create policy "vendors update own" on public.vendors
  for update to authenticated using (auth.uid() = id) with check (auth.uid() = id and sample = false);

-- 自己或管理員可以刪除
create policy "vendors delete own or admin" on public.vendors
  for delete to authenticated using (
    auth.uid() = id or exists (select 1 from public.admins a where a.user_id = auth.uid())
  );

-- 每個人只查得到自己是不是管理員
create policy "admins read self" on public.admins
  for select to authenticated using (user_id = auth.uid());

-- 新版 Supabase 不會自動開放新資料表給網站,需明確授權
grant usage on schema public to anon, authenticated;
grant select on public.vendors to anon, authenticated;
grant insert, update, delete on public.vendors to authenticated;
grant select on public.admins to authenticated;

-- 讓地圖即時更新
alter publication supabase_realtime add table public.vendors;
