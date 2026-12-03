-- EduQR 7.0: execute no SQL Editor. Nenhuma tabela existente é modificada.
begin;
create table if not exists public.eduqr_grades (
 owner uuid not null references auth.users(id) on delete cascade,
 student_id text not null check (student_id ~ '^[a-zA-Z0-9-]{1,100}$'),
 year integer not null check (year between 2000 and 2100),
 subject text not null check (length(subject) between 1 and 100),
 draft jsonb not null default '{}'::jsonb check (jsonb_typeof(draft)='object'),
 published jsonb check (published is null or jsonb_typeof(published)='object'),
 revision integer not null default 1 check (revision>0),
 primary key(owner,student_id,year,subject)
);
alter table public.eduqr_grades enable row level security;
revoke all on public.eduqr_grades from public,anon,authenticated;
grant select,insert,update on public.eduqr_grades to authenticated;
drop policy if exists grades_owner on public.eduqr_grades;
create policy grades_owner on public.eduqr_grades for all to authenticated using (owner=auth.uid()) with check (owner=auth.uid());
create or replace function public.eduqr_grades_read(p_owner uuid,p_student text,p_code text)
returns jsonb language plpgsql security definer set search_path='' as $$
declare outdata jsonb;
begin
 if p_student is null or length(p_student)>100 or p_code is null or p_code !~ '^[0-9a-f]{24}$' then return null; end if;
 if not exists(select 1 from public.eduqr_portal_access a join public.eduqr_state s on s.owner=a.owner
 where a.owner=p_owner and a.student_id=p_student
 and a.code_hash=pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(p_code,'UTF8')),'hex')
 and exists(select 1 from pg_catalog.jsonb_array_elements(s.payload->'students') x where x->>'id'=p_student)) then return null; end if;
 select coalesce(pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('year',g.year,'subject',g.subject,'notes',g.published) order by g.year desc,g.subject),'[]'::jsonb) into outdata
 from public.eduqr_grades g where g.owner=p_owner and g.student_id=p_student and g.published is not null;
 return outdata;
end; $$;
revoke all on function public.eduqr_grades_read(uuid,text,text) from public,anon,authenticated;
grant execute on function public.eduqr_grades_read(uuid,text,text) to anon,authenticated;
commit;
