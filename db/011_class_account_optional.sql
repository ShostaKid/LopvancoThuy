-- 011_class_account_optional.sql — Cho phép lớp chưa chọn tài khoản nhận học phí (lúc mới cài đặt),
-- nhưng KHÔNG cho chốt tháng khi còn lớp có em có mặt mà chưa có tài khoản, để hóa đơn không bao giờ thiếu / sai tài khoản.

alter table public.classes alter column bank_account_id drop not null;

create or replace function public.month_closings_before_insert()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_missing text;
begin
  select string_agg(distinct c.name, ', ' order by c.name) into v_missing
  from public.sessions se
  join public.classes c on c.id = se.class_id
  where to_char(se.date, 'YYYY-MM') = new.month
    and c.bank_account_id is null
    and exists (select 1 from public.attendance a where a.session_id = se.id and a.present);
  if v_missing is not null then
    raise exception 'Chưa chốt được: % chưa chọn tài khoản nhận học phí. Thêm tài khoản ở Cài đặt rồi chọn cho lớp ở màn hình Lớp & khóa.', v_missing;
  end if;
  return new;
end;
$$;

create trigger month_closings_before_insert
before insert on public.month_closings
for each row execute function public.month_closings_before_insert();
