-- Alpha 3: ambiente de testes exclusivamente.
create function public.school_import_students(p_class uuid,p_rows jsonb) returns integer
language plpgsql security invoker set search_path='' as $$
declare y integer; item jsonb; sid uuid; n integer:=0; nm text; reg text;
begin
 if not eduqr_private.admin() then raise exception 'Acesso restrito'; end if;
 select c.year into y from public.school_classes c join public.school_years a on a.year=c.year where c.id=p_class and not a.closed;
 if y is null then raise exception 'Turma inválida ou ano encerrado'; end if;
 if jsonb_typeof(p_rows) is distinct from 'array' or jsonb_array_length(p_rows) not between 1 and 100 then raise exception 'Lista inválida: 1 a 100 estudantes'; end if;
 for item in select value from pg_catalog.jsonb_array_elements(p_rows) loop
 nm:=trim(item->>'name'); reg:=trim(item->>'registration');
 if nm is null or length(nm) not between 1 and 150 or reg is null or length(reg) not between 1 and 100 then raise exception 'Nome ou matrícula inválida'; end if;
 select id into sid from public.school_students where registration=reg;
 if sid is null then insert into public.school_students(name,registration) values(nm,reg) returning id into sid;
 elsif not exists(select 1 from public.school_students where id=sid and lower(trim(name))=lower(nm)) then raise exception 'Matrícula já associada a outro nome';
 end if;
 if exists(select 1 from public.school_enrollments where student_id=sid and year=y and class_id<>p_class) then raise exception 'Estudante já matriculado em outra turma neste ano'; end if;
 insert into public.school_enrollments(student_id,year,class_id) values(sid,y,p_class) on conflict(student_id,year) do nothing;
 if found then n:=n+1; end if;
 end loop;
 return n;
end $$;
revoke all on function public.school_import_students(uuid,jsonb) from public,anon,authenticated;
grant execute on function public.school_import_students(uuid,jsonb) to authenticated;
