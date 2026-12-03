-- MyDigi Notebook — Stage 1: private notebooks, notes and to-do tasks
-- Run once in the Supabase SQL Editor on a TEST project first.
-- Group sharing is intentionally excluded from Stage 1.

begin;

create table if not exists public.nb_notebooks (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid()
    references auth.users(id) on delete cascade,
  template text not null
    check (template in ('study', 'personal', 'business')),
  title text not null check (length(trim(title)) between 1 and 120),
  created_at timestamptz not null default now()
);

create table if not exists public.nb_notes (
  id uuid primary key default gen_random_uuid(),
  notebook_id uuid not null
    references public.nb_notebooks(id) on delete cascade,
  title text not null default 'Untitled'
    check (length(trim(title)) between 1 and 160),
  body text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.nb_tasks (
  id uuid primary key default gen_random_uuid(),
  notebook_id uuid not null
    references public.nb_notebooks(id) on delete cascade,
  title text not null check (length(trim(title)) between 1 and 500),
  done boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists nb_notebooks_owner_id_idx
  on public.nb_notebooks (owner_id);
create index if not exists nb_notes_notebook_id_idx
  on public.nb_notes (notebook_id);
create index if not exists nb_tasks_notebook_id_idx
  on public.nb_tasks (notebook_id);

alter table public.nb_notebooks enable row level security;
alter table public.nb_notes enable row level security;
alter table public.nb_tasks enable row level security;

revoke all on public.nb_notebooks, public.nb_notes, public.nb_tasks from anon;
grant select, insert, update, delete
  on public.nb_notebooks, public.nb_notes, public.nb_tasks to authenticated;

drop policy if exists "own notebooks" on public.nb_notebooks;
create policy "own notebooks" on public.nb_notebooks
  for all to authenticated
  using (owner_id = (select auth.uid()))
  with check (owner_id = (select auth.uid()));

drop policy if exists "notes in own notebooks" on public.nb_notes;
create policy "notes in own notebooks" on public.nb_notes
  for all to authenticated
  using (
    exists (
      select 1 from public.nb_notebooks n
      where n.id = notebook_id and n.owner_id = (select auth.uid())
    )
  )
  with check (
    exists (
      select 1 from public.nb_notebooks n
      where n.id = notebook_id and n.owner_id = (select auth.uid())
    )
  );

drop policy if exists "tasks in own notebooks" on public.nb_tasks;
create policy "tasks in own notebooks" on public.nb_tasks
  for all to authenticated
  using (
    exists (
      select 1 from public.nb_notebooks n
      where n.id = notebook_id and n.owner_id = (select auth.uid())
    )
  )
  with check (
    exists (
      select 1 from public.nb_notebooks n
      where n.id = notebook_id and n.owner_id = (select auth.uid())
    )
  );

-- Normalize the template constraint even if an earlier draft of this table exists.
alter table public.nb_notebooks
  drop constraint if exists nb_notebooks_template_check;
alter table public.nb_notebooks
  add constraint nb_notebooks_template_check
  check (template in ('study', 'personal', 'business'));

-- Keep updated_at current whenever a note or task is edited.
create or replace function public.nb_set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists nb_notes_set_updated_at on public.nb_notes;
create trigger nb_notes_set_updated_at
before update on public.nb_notes
for each row execute function public.nb_set_updated_at();

drop trigger if exists nb_tasks_set_updated_at on public.nb_tasks;
create trigger nb_tasks_set_updated_at
before update on public.nb_tasks
for each row execute function public.nb_set_updated_at();

commit;
