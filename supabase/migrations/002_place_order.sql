-- Secure order creation for SHOPPING LIBYA.
-- Run after supabase/schema.sql in the Supabase SQL Editor.
create or replace function public.place_order(
  p_store_id uuid,
  p_customer_name text,
  p_customer_phone text,
  p_delivery_address text,
  p_items jsonb
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_order_id uuid;
  v_total numeric(12,2) := 0;
  v_item jsonb;
  v_product public.products%rowtype;
  v_quantity integer;
begin
  if auth.uid() is null then
    raise exception 'يجب تسجيل الدخول أولاً';
  end if;
  if length(trim(coalesce(p_customer_name,''))) = 0
     or length(trim(coalesce(p_customer_phone,''))) = 0
     or length(trim(coalesce(p_delivery_address,''))) = 0 then
    raise exception 'بيانات التوصيل مطلوبة';
  end if;
  if jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) = 0 then
    raise exception 'السلة فارغة';
  end if;
  if not exists (
    select 1 from public.stores s
    where s.id = p_store_id and s.is_approved = true
  ) then
    raise exception 'المتجر غير متاح حالياً';
  end if;

  for v_item in select value from jsonb_array_elements(p_items)
  loop
    v_quantity := (v_item->>'quantity')::integer;
    if v_quantity < 1 or v_quantity > 99 then
      raise exception 'كمية غير صحيحة';
    end if;
    select * into v_product
      from public.products p
      where p.id = (v_item->>'product_id')::uuid
        and p.store_id = p_store_id
        and p.is_available = true;
    if not found then
      raise exception 'يوجد منتج غير متاح في السلة';
    end if;
    v_total := v_total + (v_product.price * v_quantity);
  end loop;

  insert into public.orders (
    customer_id, store_id, customer_name, customer_phone,
    delivery_address, status, total
  ) values (
    auth.uid(), p_store_id, trim(p_customer_name), trim(p_customer_phone),
    trim(p_delivery_address), 'pending', v_total
  ) returning id into v_order_id;

  for v_item in select value from jsonb_array_elements(p_items)
  loop
    v_quantity := (v_item->>'quantity')::integer;
    select * into v_product
      from public.products p
      where p.id = (v_item->>'product_id')::uuid
        and p.store_id = p_store_id
        and p.is_available = true;
    insert into public.order_items (
      order_id, product_id, product_name, unit_price, quantity
    ) values (
      v_order_id, v_product.id, v_product.name, v_product.price, v_quantity
    );
  end loop;

  return v_order_id;
end;
$$;

revoke all on function public.place_order(uuid,text,text,text,jsonb) from public;
grant execute on function public.place_order(uuid,text,text,text,jsonb) to authenticated;
