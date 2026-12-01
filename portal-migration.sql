-- EduQR 6.0: execute once in Supabase SQL Editor. Does not modify existing records.
begin;
create table if not exists public.eduqr_portal_access (
 owner uuid not null references auth.users(id) on delete cascade,
 student_id text not null,
 code_hash text not null check (code_hash ~ '^[0-9a-f]{64}$'),
 primary key(owner,student_id)
);
alter table public.eduqr_portal_access enable row level security;
revoke all on public.eduqr_portal_access from public, anon, authenticated;
-- The professor can issue or revoke a code only for a student in their own synced data.
create or replace function public.eduqr_portal_manage(p_student text,p_hash text)
returns boolean language plpgsql security definer set search_path = '' as $$
declare v_owner uuid := auth.uid();
begin
 if v_owner is null then raise exception 'Authentication required'; end if;
 if p_hash is null then
  delete from public.eduqr_portal_access where owner=v_owner and student_id=p_student;
  return true;
 end if;
 if p_hash !~ '^[0-9a-f]{64}$' then raise exception 'Invalid hash'; end if;
 if not exists(select 1 from public.eduqr_state s cross join lateral pg_catalog.jsonb_array_elements(s.payload->'students') x where s.owner=v_owner and x->>'id'=p_student) then
  return false;
 end if;
 insert into public.eduqr_portal_access(owner,student_id,code_hash) values(v_owner,p_student,p_hash)
 on conflict(owner,student_id) do update set code_hash=excluded.code_hash;
 return true;
end; $$;
revoke all on function public.eduqr_portal_manage(text,text) from public,anon,authenticated;
grant execute on function public.eduqr_portal_manage(text,text) to authenticated;
-- Public endpoint returns a narrow individual report only after checking a high-entropy secret.
create or replace function public.eduqr_portal_read(p_owner uuid,p_student text,p_code text)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_payload jsonb; v_student jsonb; v_activities jsonb;
begin
 if p_student is null or length(p_student)>100 or p_code is null or p_code !~ '^[0-9a-f]{24}$' then return null; end if;
 select s.payload into v_payload from public.eduqr_portal_access a join public.eduqr_state s on s.owner=a.owner
 where a.owner=p_owner and a.student_id=p_student
 and a.code_hash=pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(p_code,'UTF8')),'hex');
 if v_payload is null then return null; end if;
 select x into v_student from pg_catalog.jsonb_array_elements(v_payload->'students') x where x->>'id'=p_student limit 1;
 if v_student is null then return null; end if;
 select coalesce(pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object(
  'titulo',a->>'titulo','disciplina',a->>'disciplina','bimestre',a->>'bimestre','data',a->>'data',
  'concluida', (v_payload->'records') ? ((a->>'id')||'|'||p_student),
  'nota', (v_payload->'records'->((a->>'id')||'|'||p_student))->>'nota',
  'conclusao', (v_payload->'records'->((a->>'id')||'|'||p_student))->>'date'
 ) order by a->>'data',a->>'titulo'),'[]'::jsonb) into v_activities
 from pg_catalog.jsonb_array_elements(v_payload->'activities') a where a->>'turma'=v_student->>'turma';
 return pg_catalog.jsonb_build_object('nome',v_student->>'nome','turma',v_student->>'turma','atividades',v_activities);
end; $$;
revoke all on function public.eduqr_portal_read(uuid,text,text) from public,anon,authenticated;
grant execute on function public.eduqr_portal_read(uuid,text,text) to anon,authenticated;
-- The public key must never provide direct access to professor data.
revoke all on public.eduqr_state from anon;
commit;
