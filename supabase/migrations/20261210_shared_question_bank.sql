-- Public student reading, teacher-only question-bank writes.
create table if not exists public.shared_questions (
  id text primary key,
  exam text not null,
  subject text not null,
  chapter text not null,
  question jsonb not null check (jsonb_typeof(question) = 'object'),
  updated_at timestamptz not null default now()
);

create index if not exists shared_questions_filter_idx
  on public.shared_questions (exam, subject, chapter);

alter table public.shared_questions enable row level security;

grant select on public.shared_questions to anon, authenticated;
grant insert, update, delete on public.shared_questions to authenticated;

drop policy if exists "Anyone can read the public question bank" on public.shared_questions;
create policy "Anyone can read the public question bank"
  on public.shared_questions for select
  using (true);

drop policy if exists "Teacher accounts can add questions" on public.shared_questions;
create policy "Teacher accounts can add questions"
  on public.shared_questions for insert to authenticated
  with check (
    coalesce(auth.jwt() -> 'app_metadata' ->> 'papercraft_role', auth.jwt() -> 'app_metadata' ->> 'role') = 'teacher'
  );

drop policy if exists "Teacher accounts can update questions" on public.shared_questions;
create policy "Teacher accounts can update questions"
  on public.shared_questions for update to authenticated
  using (
    coalesce(auth.jwt() -> 'app_metadata' ->> 'papercraft_role', auth.jwt() -> 'app_metadata' ->> 'role') = 'teacher'
  )
  with check (
    coalesce(auth.jwt() -> 'app_metadata' ->> 'papercraft_role', auth.jwt() -> 'app_metadata' ->> 'role') = 'teacher'
  );

drop policy if exists "Teacher accounts can remove questions" on public.shared_questions;
create policy "Teacher accounts can remove questions"
  on public.shared_questions for delete to authenticated
  using (
    coalesce(auth.jwt() -> 'app_metadata' ->> 'papercraft_role', auth.jwt() -> 'app_metadata' ->> 'role') = 'teacher'
  );
