-- DRESSY schema. Jalankan di Supabase: SQL Editor > New query > Run
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text, style_pref text, role text not null default 'user' check (role in ('user','admin')),
  created_at timestamptz default now());
create table public.categories (id serial primary key, name text unique not null);
create table public.colors (id serial primary key, name text not null, group_name text not null
  check (group_name in ('neutral','pastel','earth','bright','monochrome')), hex text);
create table public.clothes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  name text not null, category_id int not null references public.categories(id),
  color_id int references public.colors(id), style text, image_path text not null,
  created_at timestamptz default now());
create table public.outfits (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  name text, activity text, style text, score numeric, created_at timestamptz default now());
create table public.outfit_details (
  outfit_id uuid references public.outfits(id) on delete cascade,
  cloth_id uuid references public.clothes(id) on delete cascade,
  primary key (outfit_id, cloth_id));
create table public.favorites (
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  outfit_id uuid references public.outfits(id) on delete cascade,
  primary key (user_id, outfit_id));
create table public.outfit_schedules (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  outfit_id uuid not null references public.outfits(id) on delete cascade,
  scheduled_date date not null, note text, unique (user_id, scheduled_date));
create table public.outfit_history (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  outfit_id uuid not null references public.outfits(id) on delete cascade,
  worn_on date not null default current_date);
create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  title text not null, body text, is_read boolean default false, created_at timestamptz default now());

create function public.handle_new_user() returns trigger language plpgsql security definer set search_path = '' as $$
begin insert into public.profiles(id, display_name) values (new.id, split_part(new.email,'@',1)); return new; end $$;
create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();

create function public.is_admin() returns boolean language sql security definer set search_path = '' stable as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin') $$;

alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.colors enable row level security;
alter table public.clothes enable row level security;
alter table public.outfits enable row level security;
alter table public.outfit_details enable row level security;
alter table public.favorites enable row level security;
alter table public.outfit_schedules enable row level security;
alter table public.outfit_history enable row level security;
alter table public.notifications enable row level security;

create policy "own profile" on public.profiles for select using (id = auth.uid());
create policy "update own profile" on public.profiles for update using (id = auth.uid()) with check (id = auth.uid() and role = 'user');
create policy "read categories" on public.categories for select to authenticated using (true);
create policy "admin categories" on public.categories for all using (public.is_admin()) with check (public.is_admin());
create policy "read colors" on public.colors for select to authenticated using (true);
create policy "admin colors" on public.colors for all using (public.is_admin()) with check (public.is_admin());
create policy "own clothes" on public.clothes for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own outfits" on public.outfits for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own outfit details" on public.outfit_details for all
  using (exists (select 1 from public.outfits o where o.id = outfit_id and o.user_id = auth.uid()))
  with check (exists (select 1 from public.outfits o where o.id = outfit_id and o.user_id = auth.uid())
    and exists (select 1 from public.clothes c where c.id = cloth_id and c.user_id = auth.uid()));
create policy "own favorites" on public.favorites for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own schedules" on public.outfit_schedules for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own history" on public.outfit_history for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own notifications" on public.notifications for all using (user_id = auth.uid()) with check (user_id = auth.uid());

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('clothes','clothes',false, 5242880, array['image/jpeg','image/png','image/webp']);
create policy "own photos" on storage.objects for all to authenticated
  using (bucket_id='clothes' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id='clothes' and (storage.foldername(name))[1] = auth.uid()::text);

insert into public.categories(name) values ('Atasan'),('Bawahan'),('Outerwear'),('Dress'),('Alas Kaki'),('Aksesori');
insert into public.colors(name, group_name, hex) values
 ('Putih','neutral','#FFFFFF'),('Beige','neutral','#E8DCC8'),('Abu-abu','neutral','#9CA3AF'),
 ('Pink Pastel','pastel','#F9C6D4'),('Biru Pastel','pastel','#BFD7EA'),('Mint','pastel','#C5E8D5'),
 ('Coklat','earth','#8B5E3C'),('Olive','earth','#6B7A3A'),('Terracotta','earth','#C8643C'),
 ('Merah','bright','#E11D48'),('Kuning','bright','#FACC15'),('Biru Terang','bright','#2563EB'),
 ('Hitam','monochrome','#111111'),('Putih Mono','monochrome','#F5F5F5'),('Abu Tua','monochrome','#4B5563');
