-- Run once in Supabase: SQL Editor > New query (clear the editor first) > paste > Run.

alter table orders add column if not exists coupon_code text;
alter table orders add column if not exists discount numeric default 0;

create table if not exists coupons (
  code text primary key,
  type text not null check (type in ('percent','fixed')),
  value numeric not null check (value > 0),
  min_subtotal numeric default 0,
  max_uses int,
  uses int default 0,
  expires_at timestamptz,
  active boolean default true,
  created_at timestamptz default now()
);

alter table coupons enable row level security;

create policy "owner manages coupons" on coupons
  for all to authenticated
  using ((auth.jwt() ->> 'email') = 'shujilm10@gmail.com')
  with check ((auth.jwt() ->> 'email') = 'shujilm10@gmail.com');

grant select, insert, update, delete on table public.coupons to authenticated;

-- Customers can only ask "is this code valid for this subtotal?" They cannot list your codes.
create or replace function public.check_coupon(p_code text, p_subtotal numeric)
returns jsonb language plpgsql security definer set search_path = public as $$
declare c coupons%rowtype; d numeric;
begin
  select * into c from coupons where upper(code) = upper(trim(p_code));
  if not found or not c.active then
    return jsonb_build_object('ok', false, 'message', 'This code is not valid.');
  end if;
  if c.expires_at is not null and c.expires_at < now() then
    return jsonb_build_object('ok', false, 'message', 'This code has expired.');
  end if;
  if c.max_uses is not null and c.uses >= c.max_uses then
    return jsonb_build_object('ok', false, 'message', 'This code has reached its usage limit.');
  end if;
  if p_subtotal < coalesce(c.min_subtotal, 0) then
    return jsonb_build_object('ok', false, 'message', 'Minimum order for this code is $' || c.min_subtotal);
  end if;
  if c.type = 'percent' then d := round(p_subtotal * least(c.value, 100) / 100, 2);
  else d := least(c.value, p_subtotal); end if;
  return jsonb_build_object('ok', true, 'code', c.code, 'type', c.type, 'value', c.value, 'discount', d);
end $$;

grant execute on function public.check_coupon(text, numeric) to anon, authenticated;

-- When an order is placed, the server re-checks the coupon, sets the real discount and counts the use.
create or replace function public.apply_coupon_to_order()
returns trigger language plpgsql security definer set search_path = public as $$
declare r jsonb;
begin
  if new.coupon_code is null or trim(new.coupon_code) = '' then
    new.coupon_code := null; new.discount := 0; return new;
  end if;
  r := public.check_coupon(new.coupon_code, new.subtotal);
  if not (r ->> 'ok')::boolean then
    raise exception 'Invalid coupon: %', r ->> 'message';
  end if;
  new.coupon_code := r ->> 'code';
  new.discount := (r ->> 'discount')::numeric;
  new.total := greatest(new.subtotal + coalesce(new.shipping, 0) - new.discount, 0);
  update coupons set uses = uses + 1 where code = new.coupon_code;
  return new;
end $$;

drop trigger if exists orders_apply_coupon on orders;
create trigger orders_apply_coupon before insert on orders
  for each row execute function public.apply_coupon_to_order();
