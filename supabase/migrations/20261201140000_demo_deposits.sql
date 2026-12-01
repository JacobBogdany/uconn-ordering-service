-- Demo-only HuskyBucks top-ups. These do not charge a payment method.
-- The API calls this function with the user id from its signed student session.

begin;

create or replace function public.deposit_demo_huskybucks(
  p_user_id uuid,
  p_amount numeric
)
returns numeric(10, 2)
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_balance numeric(10, 2);
begin
  if p_amount not in (10.00, 25.00, 50.00) then
    raise exception 'Unsupported demo top-up amount.' using errcode = '22023';
  end if;

  update public.profiles
  set huskybucks_balance = huskybucks_balance + p_amount,
      updated_at = now()
  where id = p_user_id
    and role = 'student'
  returning huskybucks_balance into v_balance;

  if not found then
    raise exception 'Student profile not found.' using errcode = 'P0002';
  end if;

  return v_balance;
end;
$$;

revoke all on function public.deposit_demo_huskybucks(uuid, numeric) from public, anon, authenticated;
grant execute on function public.deposit_demo_huskybucks(uuid, numeric) to service_role;

commit;
