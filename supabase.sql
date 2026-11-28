-- Jalankan di Supabase: SQL Editor > New query > Run

create table if not exists items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  name text not null,
  category text not null,
  color text default '#cccccc',
  image_url text,
  created_at timestamptz default now()
);
create table if not exists outfits (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  name text not null,
  item_ids uuid[] not null default '{}',
  created_at timestamptz default now()
);
create table if not exists schedule (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  outfit_id uuid not null references outfits on delete cascade,
  date date not null,
  unique (user_id, date)
);

alter table items enable row level security;
alter table outfits enable row level security;
alter table schedule enable row level security;

create policy "own items" on items for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own outfits" on outfits for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own schedule" on schedule for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Bucket foto pakaian
insert into storage.buckets (id, name, public) values ('items', 'items', true) on conflict do nothing;
create policy "upload own photos" on storage.objects for insert to authenticated
  with check (bucket_id = 'items' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "delete own photos" on storage.objects for delete to authenticated
  using (bucket_id = 'items' and (storage.foldername(name))[1] = auth.uid()::text);
