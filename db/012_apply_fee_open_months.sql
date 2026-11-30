-- 012_apply_fee_open_months.sql — Áp giá mặc định hiện tại cho mọi buổi thuộc tháng CHƯA chốt (chỉ Admin).
-- Buổi thuộc tháng đã chốt giữ nguyên giá (lịch sử không đổi). Dùng khi đổi giá sau khi đã điểm danh trong tháng.
create or replace function public.apply_default_fee_to_open_sessions()
returns int
language plpgsql
set search_path = ''
as $$
declare
  v_n int;
begin
  if not public.is_admin() then
    raise exception 'Chỉ Admin được đổi giá các buổi đã điểm danh.';
  end if;
  update public.sessions set fee = public.get_default_fee()
   where not public.is_month_closed(date);
  get diagnostics v_n = row_count;
  return v_n;
end;
$$;
revoke execute on function public.apply_default_fee_to_open_sessions() from public, anon;
grant execute on function public.apply_default_fee_to_open_sessions() to authenticated;
