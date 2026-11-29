-- First-time guests per week, from Planning Center.
-- Written by Code.js syncFirstTime_() (hourly, inside syncNextSteps).
-- One row per (week, campus, service_label):
--   service_label '8:30 AM' / '10:00 AM' / '11:30 AM'  Sunday kids, kids column
--   service_label 'Youth (Wed)'                        Wednesday youth, youth column
--   service_label 'Adults'                             campus adults for the week, adults column
-- Kids and youth count check-ins with one_time_guest = true.
-- kids_unconfirmed is reserved for first-ever check-ins (not tracked yet).
-- Adults count each person's FIRST DC Digital Connect Card submission ever
-- (form 605667; confirmed by Zach Nov 29, 2026 — the form has no
-- "Are you new here?" question, so first submission is the signal).
-- Tracked in ft_adults_seen by Code.js syncFirstTimeAdults_().
create table if not exists public.first_time_counts (
  week date not null,
  campus_id uuid not null references public.campuses(id),
  service_label text not null,
  adults int,
  youth int,
  kids int,
  kids_unconfirmed int,
  updated_at timestamptz not null default now(),
  primary key (week, campus_id, service_label)
);

alter table public.first_time_counts enable row level security;

drop policy if exists "first_time_counts campus read" on public.first_time_counts;
drop policy if exists "first_time_counts campus write" on public.first_time_counts;
create policy "first_time_counts campus read" on public.first_time_counts
  for select to authenticated using (public.can_access_campus(campus_id));
create policy "first_time_counts campus write" on public.first_time_counts
  for all to authenticated using (public.can_access_campus(campus_id))
  with check (public.can_access_campus(campus_id));
