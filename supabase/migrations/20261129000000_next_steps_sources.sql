-- Allow the Next Steps sync to store the follow-up queues that live in
-- Planning Center workflows beyond decisions and baptism interest.
-- The hourly sync (Code.js syncNextSteps_) pulls these new sources:
--   new_here       New Here workflows (all campuses)
--   dk_first_time  DK First Time Guest (Columbia)
--   post_baptism   Post Baptism Communications (Columbia)
-- Apply BEFORE deploying the Code.js change that writes these sources,
-- or the hourly sync will fail on the check constraint.
alter table public.next_steps_people
  drop constraint if exists next_steps_people_source_check;
alter table public.next_steps_people
  add constraint next_steps_people_source_check
  check (source in ('decision', 'baptism_interest', 'baptism_reg',
                    'new_here', 'dk_first_time', 'post_baptism'));
