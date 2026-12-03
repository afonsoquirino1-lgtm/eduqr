-- Execute SOMENTE em projeto de testes separado.
create table public.school_members (
 user_id uuid primary key references auth.users(id),
 name text not null check(length(name) between 1 and 150),
 role text not null default 'teacher' check(role in ('teacher','admin')),
 status text not null default 'pending' check(status in ('pending','approved','disabled'))
);
create table public.school_years(year integer primary key check(year between 2000 and 2100), closed boolean not null default false);
create table public.school_classes(id uuid primary key default gen_random_uuid(), year integer not null references public.school_years, name text not null, unique(year,name), unique(id,year));
create table public.school_students(id uuid primary key default gen_random_uuid(), name text not null, registration text unique);
create table public.school_enrollments(student_id uuid references public.school_students, year integer references public.school_years, class_id uuid not null, primary key(student_id,year), foreign key(class_id,year) references public.school_classes(id,year), unique(student_id,class_id,year));
create table public.school_assignments(id uuid primary key default gen_random_uuid(), teacher uuid not null references public.school_members(user_id), class_id uuid not null references public.school_classes, subject text not null check(length(subject) between 1 and 100), unique(teacher,class_id,subject), unique(id,class_id));
create table public.school_activities(id uuid primary key default gen_random_uuid(), assignment_id uuid not null references public.school_assignments, title text not null, bim integer not null check(bim between 1 and 4), due date, unique(id,assignment_id));
create table public.school_completions(activity_id uuid not null, assignment_id uuid not null, student_id uuid not null, class_id uuid not null, year integer not null, completed_at timestamptz not null default now(), primary key(activity_id,student_id), foreign key(activity_id,assignment_id) references public.school_activities(id,assignment_id), foreign key(assignment_id,class_id) references public.school_assignments(id,class_id), foreign key(student_id,class_id,year) references public.school_enrollments(student_id,class_id,year));
create table public.school_grades(assignment_id uuid not null, student_id uuid not null, class_id uuid not null, year integer not null, draft jsonb not null default '{}', published jsonb, primary key(assignment_id,student_id), foreign key(assignment_id,class_id) references public.school_assignments(id,class_id), foreign key(student_id,class_id,year) references public.school_enrollments(student_id,class_id,year));
create schema if not exists eduqr_private;
revoke all on schema eduqr_private from public;
grant usage on schema eduqr_private to authenticated;
create function eduqr_private.admin() returns boolean language sql stable security definer set search_path='' as $$select exists(select 1 from public.school_members where user_id=auth.uid() and role='admin' and status='approved')$$;
create function eduqr_private.assigned(a uuid) returns boolean language sql stable security definer set search_path='' as $$select exists(select 1 from public.school_assignments a1 join public.school_members m on m.user_id=a1.teacher where a1.id=a and m.user_id=auth.uid() and m.status='approved')$$;
create function eduqr_private.class_access(c uuid) returns boolean language sql stable security definer set search_path='' as $$select eduqr_private.admin() or exists(select 1 from public.school_assignments a join public.school_members m on m.user_id=a.teacher where a.class_id=c and m.user_id=auth.uid() and m.status='approved')$$;
revoke all on all functions in schema eduqr_private from public,anon,authenticated;
grant execute on all functions in schema eduqr_private to authenticated;
do $$declare t text; begin foreach t in array array['school_members','school_years','school_classes','school_students','school_enrollments','school_assignments','school_activities','school_completions','school_grades'] loop execute format('alter table public.%I enable row level security',t); execute format('revoke all on public.%I from public,anon,authenticated',t); execute format('grant select,insert,update on public.%I to authenticated',t); end loop; end $$;
create policy members_read on public.school_members for select to authenticated using(user_id=auth.uid() or eduqr_private.admin());
create policy members_request on public.school_members for insert to authenticated with check(user_id=auth.uid() and role='teacher' and status='pending');
create policy members_admin_update on public.school_members for update to authenticated using(eduqr_private.admin()) with check(eduqr_private.admin());
create policy years_admin on public.school_years for all to authenticated using(eduqr_private.admin()) with check(eduqr_private.admin());
create policy years_read on public.school_years for select to authenticated using(exists(select 1 from public.school_classes c where c.year=school_years.year and eduqr_private.class_access(c.id)));
create policy classes_admin on public.school_classes for all to authenticated using(eduqr_private.admin()) with check(eduqr_private.admin());
create policy classes_read on public.school_classes for select to authenticated using(eduqr_private.class_access(id));
create policy students_admin on public.school_students for all to authenticated using(eduqr_private.admin()) with check(eduqr_private.admin());
create policy students_read on public.school_students for select to authenticated using(exists(select 1 from public.school_enrollments e where e.student_id=school_students.id and eduqr_private.class_access(e.class_id)));
create policy enrollment_admin on public.school_enrollments for all to authenticated using(eduqr_private.admin()) with check(eduqr_private.admin());
create policy enrollment_read on public.school_enrollments for select to authenticated using(eduqr_private.class_access(class_id));
create policy assignments_admin on public.school_assignments for all to authenticated using(eduqr_private.admin()) with check(eduqr_private.admin());
create policy assignments_read on public.school_assignments for select to authenticated using(eduqr_private.assigned(id));
create policy activities_teacher on public.school_activities for all to authenticated using(eduqr_private.assigned(assignment_id)) with check(eduqr_private.assigned(assignment_id));
create policy completions_teacher on public.school_completions for all to authenticated using(eduqr_private.assigned(assignment_id)) with check(eduqr_private.assigned(assignment_id));
create policy grades_teacher on public.school_grades for all to authenticated using(eduqr_private.assigned(assignment_id)) with check(eduqr_private.assigned(assignment_id));
-- Bootstrap: administrator must be explicitly assigned by database operator after verified test-account signup.
-- No automatic elevation, no production import, no public student endpoint in this initial migration.
