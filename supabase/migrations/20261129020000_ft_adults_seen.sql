-- First-time adults: one row per person the first time they submit the DC
-- Digital Connect Card (form 605667). The form has no "Are you new here?"
-- question, so first submission ever is the signal (confirmed by Zach
-- Nov 29, 2026). Written by Code.js syncFirstTimeAdults_() / backfill.
-- first_week is the Sunday of the submission week, matching first_time_counts.
create table if not exists public.ft_adults_seen (
  pco_person_id text primary key,
  first_week date not null,
  campus_id uuid not null references public.campuses(id),
  created_at timestamptz not null default now()
);

alter table public.ft_adults_seen enable row level security;

drop policy if exists "ft_adults_seen campus read" on public.ft_adults_seen;
drop policy if exists "ft_adults_seen campus write" on public.ft_adults_seen;
create policy "ft_adults_seen campus read" on public.ft_adults_seen
  for select to authenticated using (public.can_access_campus(campus_id));
create policy "ft_adults_seen campus write" on public.ft_adults_seen
  for all to authenticated using (public.can_access_campus(campus_id))
  with check (public.can_access_campus(campus_id));
