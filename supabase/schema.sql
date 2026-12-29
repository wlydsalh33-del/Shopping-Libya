-- SHOPPING LIBYA database schema for Supabase.
-- Run in Supabase SQL Editor. Never put service_role key in the app.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  phone text not null default '',
  account_type text not null default 'customer'
    check (account_type in ('customer','store_owner','courier','admin')),
  approval_status text not null default 'approved'
    check (approval_status in ('pending','approved','rejected')),
  created_at timestamptz not null default now()
);

create table if not exists public.stores (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  name text not null,
  description text not null default '',
  city text not null default '',
  is_approved boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  name text not null,
  description text not null default '',
  category text not null,
  price numeric(12,2) not null check (price >= 0),
  image_url text,
  is_available boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles(id),
  store_id uuid not null references public.stores(id),
  courier_id uuid references public.profiles(id),
  customer_name text not null,
  customer_phone text not null,
  delivery_address text not null,
  status text not null default 'pending'
    check (status in ('pending','accepted','preparing','ready','assigned','on_the_way','delivered','cancelled')),
  total numeric(12,2) not null check (total >= 0),
  created_at timestamptz not null default now()
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id),
  product_name text not null,
  unit_price numeric(12,2) not null check (unit_price >= 0),
  quantity integer not null check (quantity > 0)
);

alter table public.profiles enable row level security;
alter table public.stores enable row level security;
alter table public.products enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;

drop policy if exists "profile read own" on public.profiles;
create policy "profile read own" on public.profiles for select to authenticated
using (id = auth.uid());

drop policy if exists "profile update own basic" on public.profiles;
create policy "profile update own basic" on public.profiles for update to authenticated
using (id = auth.uid()) with check (id = auth.uid());

drop policy if exists "approved stores public read" on public.stores;
create policy "approved stores public read" on public.stores for select
using (is_approved = true or owner_id = auth.uid());

drop policy if exists "store owner creates own pending store" on public.stores;
create policy "store owner creates own pending store" on public.stores for insert to authenticated
with check (owner_id = auth.uid() and is_approved = false);

drop policy if exists "store owner manages own store" on public.stores;
create policy "store owner manages own store" on public.stores for update to authenticated
using (owner_id = auth.uid()) with check (owner_id = auth.uid() and is_approved = false);

drop policy if exists "available products public read" on public.products;
create policy "available products public read" on public.products for select
using (is_available = true and exists (
  select 1 from public.stores s where s.id = store_id and s.is_approved = true
));

drop policy if exists "store owners add products" on public.products;
create policy "store owners add products" on public.products for insert to authenticated
with check (exists (
  select 1 from public.stores s where s.id = store_id and s.owner_id = auth.uid() and s.is_approved = true
));

drop policy if exists "store owners update products" on public.products;
create policy "store owners update products" on public.products for update to authenticated
using (exists (
  select 1 from public.stores s where s.id = store_id and s.owner_id = auth.uid()
)) with check (exists (
  select 1 from public.stores s where s.id = store_id and s.owner_id = auth.uid()
));

drop policy if exists "customer creates own order" on public.orders;
create policy "customer creates own order" on public.orders for insert to authenticated
with check (customer_id = auth.uid() and courier_id is null and status = 'pending');

drop policy if exists "customer or store owner reads order" on public.orders;
create policy "customer or store owner reads order" on public.orders for select to authenticated
using (
  customer_id = auth.uid() or courier_id = auth.uid()
  or exists (select 1 from public.stores s where s.id = store_id and s.owner_id = auth.uid())
);

drop policy if exists "related users read order items" on public.order_items;
create policy "related users read order items" on public.order_items for select to authenticated
using (exists (
  select 1 from public.orders o where o.id = order_id and
  (o.customer_id = auth.uid() or o.courier_id = auth.uid()
   or exists (select 1 from public.stores s where s.id = o.store_id and s.owner_id = auth.uid()))
));

-- Admin approval and courier assignment must be performed by secure server-side
-- functions after the owner account is established. Never grant admin role from the client.


-- Create a safe customer profile automatically after email signup.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, phone, account_type, approval_status)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    coalesce(new.raw_user_meta_data ->> 'phone', ''),
    'customer',
    'approved'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

-- Prevent users from promoting themselves or approving their own accounts.
create or replace function public.protect_profile_privileges()
returns trigger
language plpgsql
as $$
begin
  if new.account_type is distinct from old.account_type
     or new.approval_status is distinct from old.approval_status then
    raise exception 'Account role and approval are controlled by the app owner';
  end if;
  return new;
end;
$$;

drop trigger if exists protect_profile_privileges_trigger on public.profiles;
create trigger protect_profile_privileges_trigger
before update on public.profiles
for each row execute procedure public.protect_profile_privileges();
