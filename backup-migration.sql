create or replace function public.eduqr_restore_backup(p_revision bigint,p_state jsonb,p_grades jsonb)
returns jsonb language plpgsql security invoker set search_path='' as $$
declare u uuid:=auth.uid(); r bigint; n integer; 
begin
 if u is null then raise exception 'Login required'; end if;
 if p_state is null or jsonb_typeof(p_state->'students') is distinct from 'array' or jsonb_typeof(p_state->'activities') is distinct from 'array' or jsonb_typeof(p_state->'records') is distinct from 'object' or jsonb_typeof(p_grades) is distinct from 'array' then raise exception 'Backup invalid'; end if;
 r:=public.eduqr_save(p_revision,p_state);
 if r is null then raise exception 'Revision conflict: sync first'; end if;
 insert into public.eduqr_grades(owner,student_id,year,subject,draft,published)
 select u,g.student_id,g.year,g.subject,g.draft,null from pg_catalog.jsonb_to_recordset(p_grades) as g(student_id text,year integer,subject text,draft jsonb,published jsonb)
 on conflict(owner,student_id,year,subject) do nothing;
 get diagnostics n=row_count;
 return pg_catalog.jsonb_build_object('revision',r,'inserted',n,'skipped',pg_catalog.jsonb_array_length(p_grades)-n);
end $$;
revoke all on function public.eduqr_restore_backup(bigint,jsonb,jsonb) from public,anon,authenticated;
grant execute on function public.eduqr_restore_backup(bigint,jsonb,jsonb) to authenticated;