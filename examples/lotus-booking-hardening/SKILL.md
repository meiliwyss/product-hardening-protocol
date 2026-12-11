---
name: "lotus-booking-hardening"
description: "Use alongside product-hardening-protocol for any work on Lotus Booking — instructions for the coding terminal, versions, mockups, decisions, releases — for its sites, seat table, standing decisions and incident log."
---

# Lotus Booking — project values for the hardening protocol

<!--
A FICTIONAL example: Lotus Studio, its people, addresses and incidents are invented to show what a
filled-in project skill looks like. Model IDs are placeholders; use the IDs your tools report.
-->

**Last saved:** 14.03.2027, 18:42 — restore rehearsal recorded; incident 12.03 logged.

## Product and stack

- **What it is:** class timetable and drop-in booking for Lotus Studio, a two-room yoga studio.
- **Repository:** `alex-example/lotus-booking`. Every terminal session starts with this folder as its
  root.
- **Language and framework:** TypeScript on Next.js, Postgres through Prisma.
- **How it ships:** a merge to `main` deploys to live on the host; preview deploys for every branch.
- **Lowest platform version supported:** Node 20. CI runs Node 20 and Node 22.
- **Lint and security checks:** ESLint with eslint-plugin-security; `npm audit` in CI.
- **Tests and CI:** Vitest unit tests and Playwright, both in GitHub Actions on every code push.
- **Browser tests:** Playwright covers book, cancel, full class and the owner's timetable save.
  Waitlist is "not covered yet".
- **Repo conventions:** `docs/specs/`, `docs/mockups/`, `docs/reviews/`, `docs/verify/`, `TASKS.md`.
- **Mechanical checks in the repo:** `scripts/preflight.sh` (built 02.02.2027),
  `.githooks/pre-push` secrets and personal-data scan, verify-loop Stop hook in `.claude/settings.json`.

## Sites

- **Test site:** `https://preview.lotus-booking.example`. Data: fixtures only, reseeded by
  `npm run seed`. Browser tests and any write test run only here.
- **Live site:** `https://book.lotus-studio.example`, hosted on a managed Node host. Admin at
  `/admin`. Releases go live by merging to `main`; the owner presses merge.
- **Platform versions on live:** Node 20.11, Postgres 16.2 (measured 14.03.2027).
- **Live checks after each release:** open the timetable and one class page at desktop, 1000px and
  375px; book nothing; check the error log for the first hour.

## People

- **Owner:** Alex Example. Decides through survey questions, reads each release's plain-language
  summary before merging.
- **User tester:** Sam Example (studio manager). Told when a build is on the preview site.
- **Clients or stakeholders:** the studio's teachers raise timetable requests through Sam.

## Lists

- **Ideas list:** GitHub Issues with label `idea`. Statuses as labels: clarified, planned, built, live.
- **Chores list:** GitHub Issues with label `chore`, a milestone for the version it must precede, and
  label `blocks` when it stops a release.

## Seat table

| Seat | Model ID | Pinned in |
|---|---|---|
| Architect | `<model-a>` | `.claude/agents/architect.md` |
| Plan reviewer | `<model-b>` | `.claude/agents/plan-reviewer.md` |
| Outside adversary | another vendor's model, highest setting for specs | relayed by Alex |
| Finding verifier | `<model-b>` | `.claude/agents/finding-verifier.md` |
| Builder | `<model-c>` | `.claude/agents/builder.md` |
| Verifier | `<model-a>` | `.claude/agents/verifier.md` |
| Code reviewer | `<model-a>` | `.claude/agents/reviewer.md` |
| Docs | `<model-c>` | `.claude/agents/docs.md` |

- Builder (`<model-c>`) differs from verifier and code reviewer (`<model-a>`); architect differs from
  the outside adversary. Preflight checks the pinned IDs against this table.
- If a pinned model is unavailable, the run stops.

## Fake roster

- **Names:** Robin Example, Kai Example, Mika Example, Jordan Example-Fairweather (the long-name case).
- **Emails:** `robin.example@example.com` and so on.
- **Phones:** `+1 555 0100` to `+1 555 0199` (reserved for fiction).
- **Every file using them** starts with `<!-- fake-data -->` and shows "Sample data – not real people".

## Backups and undo

- **Backup method:** the host's daily Postgres snapshot, kept 14 days, plus a manual dump before
  every migration.
- **Restore rehearsal:** passed 14.03.2027 — the latest snapshot restored to a scratch database in
  12 minutes; 412 bookings and 9 classes matched live.
- **Undo for a normal release:** revert the merge commit on `main`, which redeploys the previous
  build. Never run `prisma migrate reset` on live: it drops all data.

## Trials running

- **Semgrep in CI** (from 01.03.2027): non-blocking for three code versions, then Alex decides.

## Standing decisions (dated)

- 10.01.2027: drop-in bookings are deleted 30 days after the class; only counts are kept.
- 02.02.2027: preflight script replaces the checks each instruction used to list.
- 20.02.2027: a real Medium finding from the outside code review blocks the merge.

## Incident log — why the rules exist

- **25.01:** the builder reported "all fixtures removed" while three test bookings remained on preview
  → a disk or data claim counts only once another seat has checked it.
- **18.02:** a timetable fix looked right on desktop and overflowed in the last column at 375px →
  the fit check opens every container at three widths.
- **12.03:** a migration ran before anyone could name the last restore rehearsal → the restore was
  rehearsed on 14.03, and an unknown rehearsal date now stops the migration.
