# DestinyMetrics improvements — Nov 29, 2026 (Zach approved 1, 3, 4, 5)

Working copy of https://github.com/zach579/destinymetrics (public repo, cloned
Nov 29, 2026).

## Deploy status

- Migrations: APPLIED Nov 29, 2026 via the Supabase Management API and
  verified (test `new_here` row inserted and deleted; both new tables
  readable and empty). See "Deploy order" below.
- GitHub `main` push and Apps Script `Code.js` deploy: see the deploy log
  at the bottom of this file.

## What changed

### #1 — The real waiting work, where the team already looks
- `Code.js` `syncNextSteps_()` now also pulls New Here, DK First Time Guest,
  and Post Baptism workflow cards into `next_steps_people` (new sources
  `new_here`, `dk_first_time`, `post_baptism`; Columbia + Lewisburg +
  Shelbyville New Here; Columbia only for the other two — no DL/DS
  equivalents were found).
- The older unprefixed "Post-Baptism Communications" workflow 538585 is
  Columbia (confirmed by Zach Nov 29, 2026) and is pulled by a separate
  `pullWorkflows` call. It has 82 cards but 0 ready, so it adds history, not
  open follow-ups.
- The Sunday 2 PM and Thursday metrics emails now carry a "Needs follow-up
  (open now)" block with open counts and the over-7-days share per queue.
  The email still sends if that read fails. Since Nov 29, 2026 the block
  prints one line per campus (Columbia / Lewisburg / Shelbyville) instead
  of one mixed total, so Zach reads the Columbia line; the sync itself
  still stores all campuses because the dashboard is a shared three-campus
  app.
- `index.html` Next Steps section: three new stat cards (New Here, Baptism
  follow-up, DK first-time guests); the "Needs follow-up" list and badge now
  cover all four queues, not just decisions; new list filters for each queue;
  the at-a-glance overdue count covers all four queues too.

### #3 — Null vs zero on salvations
- `index.html`: Enter Counts now says "Salvations: enter 0 when there were
  none. A blank means not entered yet." The Salvations info text says the same.
- The habit half is a nudge to Jonathan (see below) — nothing in code can
  tell a real zero from a blank that was never entered.

### #4 — First-time guests on the dashboard
- New table `first_time_counts` (see migration
  `20261129010000_first_time_counts.sql`): one row per (week, campus,
  service label); kids and youth count PCO check-ins with `one_time_guest`.
- Adults count each person's FIRST DC Digital Connect Card submission ever
  (form 605667; Zach confirmed Nov 29, 2026 that adult first-timers come
  from the DC connect card). The form has no "Are you new here?" question,
  so first submission is the signal. Tracked in the new `ft_adults_seen`
  table (migration `20261129020000_ft_adults_seen.sql`): the hourly
  `syncFirstTimeAdults_()` checks recent submissions against it, and the
  first run ever (empty table) does a full backfill pass instead, so nobody
  is missed. `syncFirstTimeAdultsBackfill()` is the manual redo.
- `Code.js` `syncFirstTime_()` runs hourly inside `syncNextSteps()`
  (current week); `syncFirstTimeBackfill_(weeks)` is a manual backfill for
  kids/youth.
- `index.html`: a "First-time guests" table in the Next Steps section
  (Adults / Youth (Wed) / Kids by week).

### #5 — Who to contact stops going stale
- `Code.js` `syncGTContact_()` ports the dashboard's `gtContactDerive()`
  server-side and runs hourly inside `syncNextSteps()`. The dashboard's own
  `syncGTContact()` stays as an idempotent backup.

## Deploy order (matters)

1. Apply the migrations in Supabase first (SQL editor or `supabase db push`):
   - `20261129000000_next_steps_sources.sql` — widens the
     `next_steps_people_source_check` constraint to allow the three new
     sources. WITHOUT THIS, the hourly Next Steps sync will fail on the
     constraint the moment the new Code.js goes live (verified Nov 29, 2026:
     the upsert RPC returns 400 / check-constraint violation for a
     `new_here` row).
   - `20261129010000_first_time_counts.sql` — creates `first_time_counts`
     with campus-scoped RLS (same `can_access_campus` pattern as
     `next_steps_people`).
   - `20261129020000_ft_adults_seen.sql` — creates `ft_adults_seen` with
     the same RLS pattern.
2. Deploy `Code.js` to the Apps Script project (`clasp push` from this
   directory — see `.clasp.json` — or paste into the script editor).
3. Push this branch to GitHub `main`; Netlify auto-deploys the frontend.
4. Verify: run `syncNextSteps()` once manually in the Apps Script editor
   and check the log lines ("Next steps synced", "GT contact sync",
   "First-time sync"); open the dashboard and check the new stat cards and
   the First-time guests table; run `syncFirstTimeBackfill_(12)` once for
   history (kids/youth — adults backfill happens automatically on the first
   hourly run, or run `syncFirstTimeAdultsBackfill()` manually).
5. Send the Jonathan nudge (below) so Wednesday youth salvations get
   entered as 0 when there are none.

## Nudge draft for Jonathan (Zach to send)

> Hey Jonathan, quick process thing on the metrics. When you enter Wednesday
> youth counts, can you put 0 for salvations when there weren't any, instead
> of leaving it blank? A blank reads as "not entered" everywhere, so right
> now I can't tell whether there were no salvations or nobody entered them.
> Same for the last three Wednesdays if you remember them, and the 10 AM
> service today is blank too. Thanks man.

## Open questions (both answered Nov 29, 2026)

- Adult first-timers: the DC connect card (form 605667), first submission
  per person. Implemented in #4 above.
- Workflow 538585 "Post-Baptism Communications": Columbia. Included in #1.

## Deploy log

- Nov 29, 2026 ~6:00 PM CT: all three migrations applied via the Supabase
  Management API; verified with a test `new_here` row (inserted, then
  deleted) and empty selects on both new tables.
- Nov 29, 2026 ~6:15 PM CT: pushed to GitHub `main` (commits 5d38a1c and
  19782b2); Netlify auto-deployed the frontend — "First-time guests" and
  the New Here card confirmed live on metrics.destinychurchtn.com.
- Nov 29, 2026 ~6:30 PM CT: `Code.js` pasted by Zach into the Apps Script
  editor and saved (2,184 lines). `syncNextSteps()` ran clean: 2,210 rows
  (258 decisions, 255 baptism interest, 170 baptism registrations,
  1,121 new here, 282 DK first-time, 124 post-baptism); GT contact sync 0
  patched, 0 needed; adults backfill 482 people / 63 weeks; kids/youth
  backfill 117 rows over 12 weeks. Verified in Supabase after the runs:
  `ft_adults_seen` 482 rows, `first_time_counts` 180 rows.
- Note: the manual adults backfill re-reporting 482 people is by design —
  it rebuilds the first-seen map from PCO history and upserts
  idempotently. The hourly job takes the incremental path now that the
  seen table is populated, so it will not redo the full backfill each run.
- Nov 29, 2026 ~6:45 PM CT: email follow-up block changed to one line per
  campus (commit 35c5040, pushed to GitHub). Needs one more Code.js paste
  in the Apps Script editor to go live; no migration needed for this one.
- Nov 29, 2026 ~6:55 PM CT: Columbia-only Next Steps deployed (commit
  7edbc4e, includes the per-campus email block): workflow maps Columbia
  only, registrations skip non-Columbia attendees, GT contact sync
  Columbia only. Zach pasted, `syncNextSteps()` ran clean: 1,101 rows
  (127 decisions, 73 baptism interest, 91 baptism registrations, 404 new
  here, 282 DK first-time, 124 post-baptism). Deleted 1,119 non-Columbia
  rows from `next_steps_people` (1,109 Lewisburg, 10 Shelbyville);
  verified 0 remain. Remaining by source: decision 128,
  baptism_interest 73, baptism_reg 92, dk_first_time 282, new_here 404,
  post_baptism 124 (the +1s vs the sync log are older Columbia rows the
  current sync no longer returns). First-time guest sync still pulls all
  three campuses (check-ins/form data, not the Next Steps pull); the
  dashboard filters it by campus.
- Dec 3, 2026: Zach asked to leave the "Needs follow-up (open now)" block
  out of the CampusMetrics emails (he saw it in the Dec 3 Wednesday report).
  Commit 48b76f4 removes the block from sendMetricsReport_ so it is gone
  from both the Sunday and Thursday reports, and removes the now unused
  nextStepsOpenCounts_ helper. The dashboard follow-up cards are untouched.
  This commit sits on top of ae8c00f, so deploying it also brings live the
  Columbia-only first-time and GT Step 3 change that was still waiting for
  a paste. Browser paste task browser-task:610552ad-8e9f-546e-9a68-03509d38d757
  started Dec 3, 2026 ~2:55 PM CT (Phase 1: copy new Code.js, clear editor
  without saving, stop for Zach's Cmd+V). Deploy NOT live yet until Zach
  pastes and the agent saves, verifies, and runs syncNextSteps() once.
- Dec 3, 2026: Zach asked to wire Lewisburg Wednesday kids into the
  Wednesday report (he approved the fix). The report showed 0 kids
  because the Youth (Wed) kids column was never filled in and the DK
  Lewisburg Wednesday Nights event (139450) was not in PCO_EVENT_MAP.
  Commit f5e7c97 adds that event sharing the Lewisburg Youth (Wed) row
  with metric kids, and makes syncPCONow_ and syncPCOYouthHistory_
  merge several mappings into one row instead of the backfill skipping
  the second mapping; only the youth headcount mapping writes
  volunteers. Verified counts for that event: Dec 2: 50 attendees,
  Nov 25: 0 (Thanksgiving), Nov 18: 19, Nov 11: 29. The first-time
  sync is unaffected (Columbia only). Browser paste task updated to
  deploy f5e7c97 (which also carries the 48b76f4 email block removal)
  in one paste; after the paste the agent runs syncPCONow() once and
  the Lewisburg Youth (Wed) row for week Nov 29 should show kids 50.
  Deploy NOT live yet until Zach pastes.
- Dec 3, 2026 ~5:08 PM CT: the paste task ended without the paste. It
  waited on a Google sign-in for zrt538@gmail.com that was never
  entered, then stopped. Nothing is live yet. Code f5e7c97 (email block
  removal plus Lewisburg Wednesday kids) is committed and pushed and
  ready; restart the paste task when Zach is back at his Mac and can
  sign in.
