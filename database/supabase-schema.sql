-- VOKASIR PRO · Supabase schema v1
-- Jalankan seluruh file ini di Supabase SQL Editor pada project baru.
create extension if not exists pgcrypto;

create table if not exists public.stores (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.store_members (
  store_id uuid not null references public.stores(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'cashier' check (role in ('owner','manager','cashier')),
  created_at timestamptz not null default now(),
  primary key (store_id,user_id)
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  name text not null,
  barcode text,
  price numeric(14,2) not null default 0 check (price >= 0),
  stock numeric(14,3) not null default 0 check (stock >= 0),
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create unique index if not exists products_store_barcode_unique
  on public.products(store_id,barcode) where barcode is not null and barcode <> '';
create index if not exists products_store_name_idx on public.products(store_id,name);

create table if not exists public.sales (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  receipt_no text not null,
  cashier_id uuid references auth.users(id),
  subtotal numeric(14,2) not null check (subtotal >= 0),
  discount numeric(14,2) not null default 0 check (discount >= 0),
  total numeric(14,2) not null check (total >= 0),
  payment_method text not null,
  paid numeric(14,2) not null default 0,
  change_amount numeric(14,2) not null default 0,
  created_at timestamptz not null default now(),
  unique(store_id,receipt_no)
);
create index if not exists sales_store_created_idx on public.sales(store_id,created_at desc);

create table if not exists public.sale_items (
  id uuid primary key default gen_random_uuid(),
  sale_id uuid not null references public.sales(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  product_name text not null,
  quantity numeric(14,3) not null check (quantity > 0),
  unit_price numeric(14,2) not null check (unit_price >= 0),
  line_total numeric(14,2) not null check (line_total >= 0)
);
create index if not exists sale_items_sale_idx on public.sale_items(sale_id);

create or replace function public.is_store_member(target_store uuid)
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.store_members m
    where m.store_id = target_store and m.user_id = auth.uid()
  );
$$;

create or replace function public.is_store_manager(target_store uuid)
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.store_members m
    where m.store_id = target_store and m.user_id = auth.uid()
      and m.role in ('owner','manager')
  );
$$;

alter table public.stores enable row level security;
alter table public.store_members enable row level security;
alter table public.products enable row level security;
alter table public.sales enable row level security;
alter table public.sale_items enable row level security;

drop policy if exists "members read own stores" on public.stores;
create policy "members read own stores" on public.stores
for select to authenticated using (public.is_store_member(id));

drop policy if exists "members read store membership" on public.store_members;
create policy "members read store membership" on public.store_members
for select to authenticated using (public.is_store_member(store_id));

drop policy if exists "members read products" on public.products;
create policy "members read products" on public.products
for select to authenticated using (public.is_store_member(store_id));
drop policy if exists "managers insert products" on public.products;
create policy "managers insert products" on public.products
for insert to authenticated with check (public.is_store_manager(store_id));
drop policy if exists "managers update products" on public.products;
create policy "managers update products" on public.products
for update to authenticated using (public.is_store_manager(store_id))
with check (public.is_store_manager(store_id));
drop policy if exists "managers delete products" on public.products;
create policy "managers delete products" on public.products
for delete to authenticated using (public.is_store_manager(store_id));

drop policy if exists "members read sales" on public.sales;
create policy "members read sales" on public.sales
for select to authenticated using (public.is_store_member(store_id));
drop policy if exists "members create sales" on public.sales;
create policy "members create sales" on public.sales
for insert to authenticated with check (public.is_store_member(store_id) and cashier_id = auth.uid());

drop policy if exists "members read sale items" on public.sale_items;
create policy "members read sale items" on public.sale_items
for select to authenticated using (
  exists (select 1 from public.sales s where s.id = sale_id and public.is_store_member(s.store_id))
);
drop policy if exists "members create sale items" on public.sale_items;
create policy "members create sale items" on public.sale_items
for insert to authenticated with check (
  exists (select 1 from public.sales s where s.id = sale_id and public.is_store_member(s.store_id))
);

-- Catatan: buat toko dan anggota awal melalui SQL Editor sebagai administrator.
-- Jangan pernah menaruh service_role key di file frontend/GitHub.
