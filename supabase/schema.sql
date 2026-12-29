-- =====================================================================
-- LUNGSURAN - skema database Supabase (PostgreSQL)
-- Jalankan seluruh file ini sekali di: Supabase > SQL Editor > New query
-- =====================================================================

-- ---------------------------------------------------------------- TABEL
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null default '',
  role text not null default 'user' check (role in ('user', 'admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.categories (
  id bigint generated always as identity primary key,
  name text not null unique,
  image_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.banners (
  id bigint generated always as identity primary key,
  title text not null,
  image_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.products (
  id bigint generated always as identity primary key,
  seller_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  category_id bigint references public.categories(id) on delete set null,
  title text not null check (char_length(title) >= 3),
  description text not null default '',
  price integer not null check (price > 0),
  size text,
  condition text,
  image_url text,
  status text not null default 'active' check (status in ('active', 'sold')),
  created_at timestamptz not null default now()
);
create index if not exists products_seller_idx on public.products(seller_id);
create index if not exists products_category_idx on public.products(category_id);

create table if not exists public.cart_items (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  product_id bigint not null references public.products(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (user_id, product_id)
);

create table if not exists public.orders (
  id bigint generated always as identity primary key,
  buyer_id uuid not null default auth.uid() references public.profiles(id),
  total integer not null,
  address text not null,
  status text not null default 'menunggu_pembayaran' check (status in (
    'menunggu_pembayaran', 'menunggu_verifikasi', 'dibayar',
    'dikirim', 'selesai', 'dibatalkan')),
  payment_proof text,
  payment_method text check (payment_method in ('qris', 'transfer')),
  created_at timestamptz not null default now()
);

create table if not exists public.order_items (
  id bigint generated always as identity primary key,
  order_id bigint not null references public.orders(id) on delete cascade,
  product_id bigint references public.products(id) on delete set null,
  seller_id uuid not null references public.profiles(id),
  title text not null,
  price integer not null,
  image_url text
);
create index if not exists order_items_order_idx on public.order_items(order_id);
create index if not exists order_items_seller_idx on public.order_items(seller_id);

-- ------------------------------------------------------ FUNGSI BANTU
-- security definer agar pemeriksaan role tidak memicu rekursi RLS.
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

create or replace function public.my_role() returns text
language sql stable security definer set search_path = public as $$
  select role from public.profiles where id = auth.uid();
$$;

create or replace function public.is_order_buyer(oid bigint) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.orders where id = oid and buyer_id = auth.uid());
$$;

create or replace function public.is_order_seller(oid bigint) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.order_items where order_id = oid and seller_id = auth.uid());
$$;

-- Buat profil otomatis saat ada pengguna baru mendaftar.
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, name)
  values (new.id, coalesce(nullif(new.raw_user_meta_data->>'name', ''), split_part(new.email, '@', 1)))
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ------------------------------------------------- ROW LEVEL SECURITY
alter table public.profiles    enable row level security;
alter table public.categories  enable row level security;
alter table public.banners     enable row level security;
alter table public.products    enable row level security;
alter table public.cart_items  enable row level security;
alter table public.orders      enable row level security;
alter table public.order_items enable row level security;

-- profiles: nama boleh dilihat semua orang (untuk nama penjual); ubah hanya milik sendiri,
-- dan pengguna tidak boleh mengubah role-nya sendiri.
drop policy if exists profiles_select on public.profiles;
drop policy if exists profiles_update on public.profiles;
create policy profiles_select on public.profiles for select using (true);
create policy profiles_update on public.profiles for update to authenticated
  using (id = auth.uid())
  with check (id = auth.uid() and role = public.my_role());

-- categories & banners: publik membaca, hanya admin yang menulis.
drop policy if exists categories_select on public.categories;
drop policy if exists categories_admin_insert on public.categories;
drop policy if exists categories_admin_update on public.categories;
drop policy if exists categories_admin_delete on public.categories;
create policy categories_select on public.categories for select using (true);
create policy categories_admin_insert on public.categories for insert to authenticated with check (public.is_admin());
create policy categories_admin_update on public.categories for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy categories_admin_delete on public.categories for delete to authenticated using (public.is_admin());

drop policy if exists banners_select on public.banners;
drop policy if exists banners_admin_insert on public.banners;
drop policy if exists banners_admin_update on public.banners;
drop policy if exists banners_admin_delete on public.banners;
create policy banners_select on public.banners for select using (true);
create policy banners_admin_insert on public.banners for insert to authenticated with check (public.is_admin());
create policy banners_admin_update on public.banners for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy banners_admin_delete on public.banners for delete to authenticated using (public.is_admin());

-- products: publik membaca; penjual (atau admin) mengubah/menghapus barangnya.
drop policy if exists products_select on public.products;
drop policy if exists products_insert on public.products;
drop policy if exists products_update on public.products;
drop policy if exists products_delete on public.products;
create policy products_select on public.products for select using (true);
create policy products_insert on public.products for insert to authenticated with check (seller_id = auth.uid());
create policy products_update on public.products for update to authenticated
  using (seller_id = auth.uid() or public.is_admin())
  with check (seller_id = auth.uid() or public.is_admin());
create policy products_delete on public.products for delete to authenticated
  using (seller_id = auth.uid() or public.is_admin());

-- cart_items: hanya milik sendiri.
drop policy if exists cart_all on public.cart_items;
create policy cart_all on public.cart_items for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- orders: dilihat pembeli, penjual terkait, atau admin. Pembuatan & perubahan status oleh pembeli
-- hanya lewat fungsi RPC di bawah; admin boleh memperbarui status.
drop policy if exists orders_select on public.orders;
drop policy if exists orders_admin_update on public.orders;
create policy orders_select on public.orders for select to authenticated
  using (buyer_id = auth.uid() or public.is_admin() or public.is_order_seller(id));
create policy orders_admin_update on public.orders for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

drop policy if exists order_items_select on public.order_items;
create policy order_items_select on public.order_items for select to authenticated
  using (seller_id = auth.uid() or public.is_admin() or public.is_order_buyer(order_id));

-- ------------------------------------------------------- FUNGSI RPC
-- Checkout atomik: membuat pesanan dari keranjang, menandai barang terjual.
create or replace function public.checkout(p_address text) returns bigint
language plpgsql security definer set search_path = public as $$
declare
  uid uuid := auth.uid();
  oid bigint;
  tot integer;
  n integer;
begin
  if uid is null then raise exception 'Silakan login terlebih dahulu'; end if;
  if p_address is null or char_length(trim(p_address)) < 10 then
    raise exception 'Alamat pengiriman terlalu pendek';
  end if;

  -- kunci baris produk agar tidak dibeli dua orang sekaligus
  perform 1 from public.products
   where id in (select product_id from public.cart_items where user_id = uid) for update;

  select count(*), coalesce(sum(p.price), 0) into n, tot
    from public.cart_items c join public.products p on p.id = c.product_id
   where c.user_id = uid;
  if n = 0 then raise exception 'Keranjang kosong'; end if;

  if exists (select 1 from public.cart_items c join public.products p on p.id = c.product_id
              where c.user_id = uid and (p.status <> 'active' or p.seller_id = uid)) then
    raise exception 'Ada barang yang sudah terjual atau milikmu sendiri. Periksa keranjang.';
  end if;

  insert into public.orders (buyer_id, total, address) values (uid, tot, trim(p_address))
  returning id into oid;

  insert into public.order_items (order_id, product_id, seller_id, title, price, image_url)
  select oid, p.id, p.seller_id, p.title, p.price, p.image_url
    from public.cart_items c join public.products p on p.id = c.product_id
   where c.user_id = uid;

  update public.products set status = 'sold'
   where id in (select product_id from public.cart_items where user_id = uid);

  delete from public.cart_items where user_id = uid;
  return oid;
end;
$$;

alter table public.orders add column if not exists payment_method text check (payment_method in ('qris', 'transfer'));

create or replace function public.submit_payment(p_order bigint, p_proof text) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.is_order_buyer(p_order) then raise exception 'Pesanan tidak ditemukan'; end if;
  update public.orders set payment_proof = p_proof, payment_method = 'transfer', status = 'menunggu_verifikasi'
   where id = p_order and status = 'menunggu_pembayaran';
  if not found then raise exception 'Pesanan tidak dapat menerima bukti pembayaran'; end if;
end;
$$;

create or replace function public.confirm_qris_payment(p_order bigint) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.is_order_buyer(p_order) then raise exception 'Pesanan tidak ditemukan'; end if;
  update public.orders set payment_method = 'qris', status = 'dibayar'
   where id = p_order and status = 'menunggu_pembayaran';
  if not found then raise exception 'Pesanan tidak dapat dibayar (status sudah berubah)'; end if;
end;
$$;

grant execute on function public.confirm_qris_payment(bigint) to authenticated;

create or replace function public.cancel_order(p_order bigint) returns void
language plpgsql security definer set search_path = public as $$
declare cur text;
begin
  select status into cur from public.orders where id = p_order;
  if cur is null then raise exception 'Pesanan tidak ditemukan'; end if;
  if cur = 'dibatalkan' then return; end if;

  if public.is_admin() then
    null;
  elsif public.is_order_buyer(p_order) and cur in ('menunggu_pembayaran', 'menunggu_verifikasi') then
    null;
  else
    raise exception 'Pesanan ini tidak dapat dibatalkan';
  end if;

  update public.orders set status = 'dibatalkan' where id = p_order;
  update public.products set status = 'active'
   where id in (select product_id from public.order_items where order_id = p_order);
end;
$$;

-- ------------------------------------------------------- STORAGE
insert into storage.buckets (id, name, public) values
  ('products', 'products', true),
  ('banners', 'banners', true),
  ('categories', 'categories', true),
  ('payments', 'payments', false)
on conflict (id) do nothing;

drop policy if exists "media_public_read" on storage.objects;
drop policy if exists "products_write_own" on storage.objects;
drop policy if exists "products_update_own" on storage.objects;
drop policy if exists "products_delete_own" on storage.objects;
drop policy if exists "admin_media_write" on storage.objects;
drop policy if exists "payments_insert_own" on storage.objects;
drop policy if exists "payments_read" on storage.objects;

create policy "media_public_read" on storage.objects for select
  using (bucket_id in ('products', 'banners', 'categories'));

create policy "products_write_own" on storage.objects for insert to authenticated
  with check (bucket_id = 'products' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "products_update_own" on storage.objects for update to authenticated
  using (bucket_id = 'products' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "products_delete_own" on storage.objects for delete to authenticated
  using (bucket_id = 'products' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "admin_media_write" on storage.objects for all to authenticated
  using (bucket_id in ('banners', 'categories') and public.is_admin())
  with check (bucket_id in ('banners', 'categories') and public.is_admin());

create policy "payments_insert_own" on storage.objects for insert to authenticated
  with check (bucket_id = 'payments' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "payments_read" on storage.objects for select to authenticated
  using (bucket_id = 'payments'
         and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin()));

-- ------------------------------------------------------- DATA AWAL
insert into public.categories (name) values
  ('Atasan'), ('Bawahan'), ('Jaket & Outer'), ('Sepatu'), ('Tas'), ('Aksesori')
on conflict (name) do nothing;

-- =====================================================================
-- LANGKAH TERPISAH (jalankan SETELAH kamu mendaftar akun lewat aplikasi):
-- jadikan akunmu admin dengan mengganti email di bawah.
--
--   update public.profiles set role = 'admin'
--   where id = (select id from auth.users where email = 'emailmu@contoh.com');
-- =====================================================================
