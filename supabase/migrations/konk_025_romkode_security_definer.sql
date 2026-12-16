-- konk_025: ny konkurranse feilet med «permission denied for table konk_quiz_rooms».
-- konk_new_comp_code() er standardverdi for konk_competitions.code og kjørte med den innloggedes
-- rettigheter, mens authenticated ikke har lesetilgang til konk_quiz_rooms. Kjør den som eier.
create or replace function public.konk_new_comp_code() returns text
language plpgsql volatile security definer set search_path = public as $$
declare c text; i int; alfabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ';
begin
  loop
    c := '';
    for i in 1..4 loop c := c || substr(alfabet, 1 + floor(random() * 24)::int, 1); end loop;
    exit when not exists (select 1 from konk_competitions where code = c)
          and not exists (select 1 from konk_quiz_rooms where code = c);
  end loop;
  return c;
end $$;
revoke all on function public.konk_new_comp_code() from public, anon;
grant execute on function public.konk_new_comp_code() to authenticated;
