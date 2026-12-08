-- Allow operators to cancel only unstarted (RECEIVED) orders and refund
-- simulated HuskyBucks atomically. The API restricts execution to operators.
create or replace function public.cancel_received_order(p_order_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_order public.orders%rowtype;
  v_refund numeric(10, 2) := 0;
begin
  select * into v_order
  from public.orders
  where id = p_order_id
  for update;

  if not found then
    return jsonb_build_object('ok', false, 'reason', 'NOT_FOUND');
  end if;

  if v_order.status <> 'RECEIVED' then
    return jsonb_build_object('ok', false, 'reason', 'NOT_PENDING');
  end if;

  if v_order.payment_method = 'HUSKYBUCKS' then
    update public.profiles
    set huskybucks_balance = huskybucks_balance + v_order.total_amount,
        updated_at = now()
    where id = v_order.user_id;
    v_refund := v_order.total_amount;
  end if;

  update public.orders
  set status = 'CANCELLED', cancelled_at = now()
  where id = p_order_id;

  return jsonb_build_object('ok', true, 'refunded_amount', v_refund);
end;
$$;

revoke all on function public.cancel_received_order(uuid) from public, anon, authenticated;
grant execute on function public.cancel_received_order(uuid) to service_role;
