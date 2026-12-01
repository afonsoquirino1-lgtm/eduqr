create table if not exists public.eduqr_state(owner uuid primary key references auth.users(id) on delete cascade, payload jsonb not null, revision bigint not null default 1);
alter table public.eduqr_state enable row level security;
create policy "read own" on public.eduqr_state for select to authenticated using (auth.uid()=owner);
create policy "insert own" on public.eduqr_state for insert to authenticated with check (auth.uid()=owner);
create policy "update own" on public.eduqr_state for update to authenticated using (auth.uid()=owner) with check (auth.uid()=owner);
create or replace function public.eduqr_save(expected_revision bigint,payload jsonb) returns bigint language plpgsql security invoker set search_path=public as $$
declare r bigint; begin
if auth.uid() is null then raise exception 'Login required'; end if;
if expected_revision=0 then insert into public.eduqr_state(owner,payload,revision) values(auth.uid(),eduqr_save.payload,1) on conflict do nothing returning revision into r;
else update public.eduqr_state s set payload=eduqr_save.payload,revision=s.revision+1 where s.owner=auth.uid() and s.revision=expected_revision returning s.revision into r; end if; return r; end; $$;
revoke execute on function public.eduqr_save(bigint,jsonb) from public, anon;
grant execute on function public.eduqr_save(bigint,jsonb) to authenticated;
