---
name: "product-hardening-protocol"
description: "Use when the owner starts a software project built with Claude Code, drafts a terminal paste for a version, asks if something is ready to ship, or asks for a security, privacy, testing, backup or release check."
---

# Product hardening protocol

The owner builds with Claude Code and does not read the code herself, so every check here either runs
mechanically or produces a report she can act on without reading source. Correctness reviews are not
security reviews, and pre-release discipline is not post-release operations; both halves are needed.

**This file holds the rules. Project values live in a project skill** (named `<product>-hardening`: sites, databases, seat table, standing rulings, incident log). Load both.
On a value (a URL, a model, a database name) the project skill wins; on a rule, this file wins.
**`ruling-integrity-checks` runs around every ruling** (recording one, reporting a defect, speccing an
option, dispatching a seat, writing a spec from a mockup). §1 here states the principles; that file
holds the procedures. Where they overlap, the procedure there is how the principle here is met.

**Maintaining this skill.** When a new process enters the owner's development strategy, propose an update
in the same turn: the rule goes here in one or two lines, the project value and the incident behind it
go to the project skill. Before adding a rule, check whether it replaces or duplicates one; edit or
delete rather than append. Keep this file under ~400 lines; length is how rules stop being followed.
The Last saved line names only the latest two saves; the history goes to the project skill.

**Saving safely — a skill save replaces the whole file.** Once, one session's save silently
deleted two rules another session had saved that morning. So: every skill in this set carries a
**Last saved** line (date, time, what changed). Immediately before proposing any of them, re-read the
saved file and compare its Last saved line with the one this session first read. If it changed, merge
the other session's changes in and say so; never propose over a version this session has not read.
Update the Last saved line in every proposal. One session saves this skill set at a time.
**Snapshots:** after a save, the planning session writes each changed skill verbatim to the product
repo's `docs/skill-snapshot/`, and the next paste it drafts commits the copy with its sha1 in the
`TASKS.md` line. That copy is the restore source when a save is lost.

**Status markers.** A practice marked *unverified* is one the owner could not confirm is running.
Treat it as not built: never cite it as a control, and the first paste that depends on it
confirms it with evidence or files a chore to build it.

## 1. Evidence rules

- **Model confidence is not evidence.** Before claiming something is present or missing, read the repo
  (grep, git log, headers). A finding is a claim until the cited line is seen. A fact that matters is
  re-checked against its source, not repeated from memory or a note.
- **A note naming a defect is a claim, and the expensive error is the false positive.** Re-measure the
  defect against the thing itself before building a fix; if the note is wrong, say so plainly.
- **Invented words become facts by the third repetition.** When citing a decision, name who made it.
  If nobody did ("the freeze", "the plan"), say so and drop the word.
- **A builder's claim about disk state, rows or cleanup is a claim** until a different seat (reviewer
  or orchestrator) has checked it and cited the evidence.
- **A backup never restored is a belief. A clean review round is weak evidence.**
- **Agent model assignment is a claim.** An unrecognised alias silently falls back to the session
  default. Reports state model **IDs**, not agent names; any seat table, including one changed for
  cost, is checked against the pairing rule (§7) before it is pasted.
- **Spot-check before relaying.** Read the cited lines of at least the top findings of any audit or
  review before passing them on, and say which were checked.
- **Answer "why is it like this" from the code, fully.** That is the moment depth is wanted. The real
  rule is usually narrower than the remembered one; show the call sites and what differs.

## 2. Risk tiers — what each version runs

Every paste states the tier and one line of reason. The planning session assigns it; the owner can override. **Any doubt
goes up a tier.** Legs a tier excludes are still named in the paste as "out: T1", never omitted.

| Tier | Scope | Runs |
|---|---|---|
| **T0** | Docs, chores, queue pastes, audits; no shipped code changes | Push leg (or "out" with reason if not a version). No version bump. |
| **T1** | Changes values or copy only (colours, spacing, wording, a bug fix), with no new control, state, layout or setting; **or a CSS-only layout change (the CSS lane, below)** | Builder, verify loop (§6), code reviewer, CI, renderer baseline if a shared renderer is touched, Impeccable audit on built output if rendered, test-site fit check and browser suite, gate, live check, push |
| **T2** | Adds or changes a control, state, layout, setting or block attribute (a new option with a safe default included), or adds an entry point: REST, AJAX, admin-post, form or shortcode | T1 plus: surface artifact (§5), architect, plan-reviewer **and** blind adversary with the automatic fix round (§7), Security section, accessibility and keyboard pass, performance budget, structured-data check if rendered output changed |
| **T3** | Changes the database schema, migrates stored values, or changes how existing stored data is read | T2 plus: the four systems-design questions, backup first, upgrade-path leg, migration rehearsal with mid-way kill, rollback executed on fixtures |
| **T4** | A Layer 3 trigger fired (§8) | T3 plus the full security audit |

**CSS lane.** A version whose diff is stylesheet-only
— no PHP, JS, markup, setting, attribute or stored data — runs T1 even when it changes layout. The
rulings come from the paste (and a surface mockup where a ruling needed one), not an architect; no
plan review, no adversary; the verify loop checks the paste's rulings as its acceptance items; the
builder fixes review findings and the **same** reviewer re-checks.
Fit check stays (desktop, ~1000px, 375px plus the edge cases the paste names). Target 25–40 min. If
the build finds it needs markup, PHP or JS, that is a stop and the version goes up to T2.

## 3. Ground rules for every terminal paste

- **The paste is the only delivery mechanism.** A leg that is in this file but not named in the paste
  does not run, and nothing reports its absence. Walk the release checklist (§13) while writing and
  name every leg **in or out by name**.
- **Batched.** All rulings up front, explicit stop conditions, fixed report order, one paste per job.
  Include a time estimate and name the uncertain part.
- **Name the review chain** for the tier, or say which seat is dropped and why. A paste listing fewer
  seats is followed literally.
- **Check every ruling against the schema and code before issuing it** (e.g. "null the token" against
  a UNIQUE KEY). A ruling the terminal must contradict is a stop.
- **The terminal cannot see the site.** Pin a bug in the browser first — DOM chain, the computed rule
  causing it, widths at which it shows — and pass those as numbered observations, separate from
  rulings.
- **It cannot read project docs.** Every ruling is inlined or committed. When the terminal is busy,
  write a **queue paste** (T0, 3–5 min): spec verbatim to `docs/queued/<surface>-<date>.md`, one
  `TASKS.md` line naming it (marking, never deleting, what it supersedes), commit only those files,
  paste into the same terminal after its current job; stop if `TASKS.md` has uncommitted changes. The
  version number is taken at build time, not queue time. **A queued file is a ruling in waiting:** the
  next paste for that surface names it as carried in, deferred to a version, or superseded (§13 item 0).
- **Version numbers.** Never count up from the current one; queued specs claim future numbers. Grep
  the repo for the candidate, prefer a patch number over renumbering the queue, check reserved numbers
  against the version on live (a reserved number can become a downgrade), and state the number as
  ruled with "do not correct it".
- **Prominent first lines**, each stated even when the answer is "none":
  - **Backup first:** before any migration, any stored-data version, any live cutover. For **live**
    (and any data that cannot be regenerated) name the last date a restore of that backup type was
    rehearsed; if never or unknown, that is a stop. One passed rehearsal per backup method is enough
   : a new version re-uses it and cites its date; a new rehearsal is owed only when
    the backup method, host or tool changes. A fixtures-only test site needs a backup or a working
    fixture reseed, not a rehearsal.
  - **Upload:** which site, with its full URL — or "no upload, no backup needed" as an explicit line.
    A design change needing a new theming-contract variable is a version and an upload.
  - **Undo, every live upload, every tier:** the previous version's zip by name and where it is, and
    the step to reinstall it. From T3 the ruled rollback path replaces this, because reinstalling the
    old zip over a migrated schema is not an undo. **The reinstall is always an in-place replacement
    (upload the older zip over the installed one), never the platform's "Delete" first**: on WordPress, Delete runs uninstall.php, which drops
    the plugin's tables and options. Every rollback text (spec, client help, deploy doc) says so in bold.
  - **Ready for user test**, naming the site and the person.
- **Tests-only runs** prove the shipped build unchanged by the method the project skill names (for the
  plugin: a content-identical zip comparison).
- **Adversary relay.** The outside reviewer's answer goes straight from the owner into the
  terminal under the line "Outside review round N answer, verbatim:", and the terminal saves it verbatim before
  anything else, then turns the findings into rulings questions. Every brief's first line is its own
  instruction ("Round N adversary review. Review only, do not edit code … end with a ship / do-not-ship
  verdict"), and the file is attached unchanged, with the message below beside it. An answer that reaches the planning session instead is saved to
  the repo by the planning session first. A brief summarising an earlier round instead of quoting it says so.
- **Outside reviewer, model and setting come from the project skill's seat table.** Every time a brief
  goes out, the reply names the model and the setting as a prominent line, and the saved answer's header
  records what the owner relays. **Severity is always our own verification's, never the reviewer's.** A new
  model or tier changes a seat only after a blind side-by-side trial on the same brief; vendor
  positioning is not evidence.
- **The message that goes with an attached brief.** The outside model treats instructions inside an
  attached file as content, so every brief is sent with this message typed or pasted beside it: "Please
  follow the instructions in the attached file. You are the independent second-pass security reviewer
  for my own plugin. Review the code in the file, don't change anything, and answer in exactly the
  format of its §6 (6.1 to 6.6), ending with the one verdict line from §6.6." (For a spec brief, the same
  with "adversary reviewer of this design" and its own answer format.) Briefs go on a page with a copy
  button each, including the message, never as a chat code block.
- **Four fields per finding.** The message beside every brief asks
  the outside reviewer to give, for each finding: the exact spec passage or file:line it challenges (quoted), a concrete
  failure scenario (inputs and state → what goes wrong), its impact, and the smallest correction. A
  finding missing a field is asked back once before it is ruled on.
- **The session is rooted in the product repo.** Every paste's first step prints the
  session's root folder; a root other than the product repo is a stop before any seat is dispatched,
  because the repo's agent definitions (pinned models, tool limits), its CLAUDE.md and its hooks load
  only from the root. A run already under way in the wrong root may finish only if the lead reads the
  repo's CLAUDE.md in full and proves every read-only seat changed nothing (git status and diff stat
  before and after each, reported as pairs); the next paste runs in the right root.
- **Preflight is a committed script, not paste lines.** Every check a paste repeats
  that a machine can decide (session root, branch, hooks path and hooks present, each seat's pinned
  model against the seat table and the pairing rule, a candidate version number unused, the test site
  answering) lives in one script in the repo, named in the project skill. A non-zero exit is a stop and
  its output is the report's first block. *Unverified* per repo until the script is built and a run is
  cited; until then the paste carries the checks as lines. Once verified, the prose it replaces is
  deleted from this file.
- **Seat models are pinned in the agent files.** Each seat's agent file names the
  seat table's model ID; a paste never relies on passing an override. A pinned ID that no longer
  resolves is a stop, never a silent fallback (§1).
- **The test site is measured, never assumed.** Before a paste names an install target, fetch it
  (status code, version shown). A retired or missing site is not a step: the install line then names
  the real target (live, with backup first) and the user test moves there.
- **Every decision goes to the owner through AskUserQuestion**, recommendation first, trade-off in each
  option. Never only in prose.
- **Report endings.** A plain-language diff summary, under 300 words, no code, which the owner reads
  before the upload (the gate, §11); `git diff <prev>..<new> -- src` is named beside it for her
  code-literacy practice. A skipped numbered item is confirmed in one line before
  the next job; unconfirmed housekeeping is not done. **Background processes**: every
  process a job or seat started (servers, watchers, searches) is stopped before its report, and the report
  says "no background process left". A disk-wide search (`find /`) is never a seat's first resort.
- **Cost and catch per leg.** Every report ends with one line per leg that ran:
  minutes (start and end stamped by the lead) and what it caught that no earlier leg had, or "caught:
  nothing". After three T2+ versions the owner rules keep, narrow or drop per leg from those lines, through
  the survey. A leg without lines is not evidence either way.
- **A new leg enters as a trial.** It gets a length in versions, a control it runs
  beside, cost-and-catch lines, and the owner's keep, change or drop ruling at the end. Until that ruling
  it blocks nothing and replaces nothing. The project skill lists the trials that are running.
- **Push leg, last step of every version.** `git fetch` and `git status -sb`; report ahead-count and
  uncommitted changes; scan every unpushed commit's added lines and newly tracked files for secrets and
  client data (keys, passwords, SMTP credentials, tokens, `.env`, DB exports, any name, email or phone
  outside the fake roster, test screenshots or traces); if clean, a normal push. A finding or a rejected push is a stop. Never
  force-push or rewrite pushed history. **Unpushed history** (after a builder squashed
  commits on its own initiative): no seat (builder, reviewer, docs, architect) ever rewrites, rebases,
  squashes or amends commits; a seat that hits a push-scan finding in an earlier commit stops and
  reports. Only the lead may rewrite unpushed commits, only after the owner rules it for that push, always
  with a backup branch first, the final tree proven identical to the backup, the old→new hashes in the
  deploy log, and the rewrite named at the top of the report. Report ahead-count before and after (after = 0). The first push after
  a gap scans the whole unpushed backlog. Push is part of the backup story: unpushed work is one copy
  on one machine.
- **The scan is a committed hook, not a paste step**. A scan that exists only as a
  paste line leaves no record. It lives in the repo as `.githooks/pre-push`, enabled with
  `git config core.hooksPath .githooks` (checked on every push leg), and runs again in CI as a job that
  fails the run. The push leg reports the hook's result; a missing or disabled hook is a stop.

## 4. Idea and chore intake

- **One list per product** for ideas, requests and backlog, reachable by every session. Not a project
  doc, memory, `TASKS.md` or a chat.
- **Same-turn capture**: whoever raises it, a row is made in that turn with status Idea, who raised it,
  date, site, surface, bundle and a link to the detail. Rows arriving without a status are Ideas to triage.
- **Every open row carries a Bundle**: a select naming the version or group it ships
  in, so the board groups by it; "Unbundled" when nothing fits yet. A version is built from one bundle,
  not from loose rows. Before proposing a roadmap, read the bundle board, check for duplicates (merge into
  the newer row, the other Dropped as "Duplicate of #n") and for loose rows that share a flow or surface.
- **Pipeline:** Idea → Clarified (ruled, surface artifact if needed) → Planned (has a roadmap slot) →
  Built (on the test site) → Live, or Dropped with the reason. Updated whenever a paste runs or a
  version ships.
- **The roadmap is built only from rows.** Before proposing any order of work, read the database, not
  memory or a status doc. Rulings stay where they are made; the row points at them.
- **Chores are a second list**: owed jobs that are not features (restore rehearsals, user tests,
  password changes, content fixes, post-release steps), with owner, area, the version they precede,
  and a Blocks flag. Before any build or live upload, read the blocking chores: an open blocking chore
  stops it until done or dropped by the owner through AskUserQuestion. A substitute does not close it.

## 5. Layer 0 — see the surface whole before any spec (T2+)

Requests land on shared pixels; ruled one at a time they collide.

- **The unit is the surface** (a screen or component), carrying **every** open request touching it,
  ruled or not — found by filtering the idea list by surface. Never one artifact per spec, never grouped
  by release.
- **A clickable HTML mockup with real data** (read-only from the live site), every related control
  present, every state clickable (on/off, cancelled, full, one item, none). Static only when
  interaction is irrelevant.
- **Fake people are recognisably fake**. Real personal data stays in the private
  artifact only. Everywhere else (the repo copy, fixtures, test data, outside-model briefs) people come
  from the project's **fake roster** (project skill): names from one obvious placeholder family,
  emails on `example.com` (reserved, never delivers), phone numbers that cannot be dialled, a visible
  "Sample data – not real people" banner and a `<!-- fake-data -->` comment at the top of
  the file. Real rows are mapped onto the roster one to one, keeping name lengths so long-name edge
  cases survive. Any name, email or phone outside the roster in a committed file is a finding.
- **Example addresses everywhere, not only in data**. Specs, reviews, briefs and
  docs use `@example.com` for any example email; every seat brief carries this line. A seat's output
  saved verbatim (a review, an audit) is scanned for addresses outside the roster **before** its commit;
  a hit is replaced in the saved copy with a bracketed note, never left for the push scan to find.
- **Editor controls drawn as the editor draws them**: same control types, order and labels as the
  built or specced settings panel, checked against the source; presets and ruling-only toggles visibly
  separate.
- **Draw the whole host screen and every output place**. A new box
  or panel inside an existing screen is drawn inside that whole screen with every existing field, so
  duplicates and conflicts show (the workshop box asked for a date the post already had). The mockup
  also shows every page where the feature's output appears (post, homepage card, schedule), each with
  its call to action, not only the main one.
- **Order:** draft → `/impeccable polish` → `/impeccable audit` (P0/P1 fixed) → **blind task test** →
  the owner rules → architect writes specs. The blind test: a fresh agent with only the mockup gets three
  to five real tasks in the owner's words and reports where it looked, how many clicks, where it
  hesitated. Its brief never says where anything lives. One task is always the owner's first real use
  end to end, from creating the item to a visitor acting on it from each output place ("make a workshop
  people can sign up for from the post"). Every failed or hesitant task is a finding before rulings. Heuristic critiques miss findability; this catches it.
- **Critique briefs describe users and jobs, never answers.** Rulings may be listed so they aren't
  re-litigated, but never as statements of where a control is.
- **Two homes:** published as an artifact, and committed at `docs/mockups/<surface>-<date>.html`.
  After every revision, grep the repo copy for a string only the newest edit contains. A mockup that
  differs between its homes is two specs.
- **A decision aid** (one control in three states, to settle one ruling) is legitimate without the
  polish and audit, if built from real data (fake roster as above), labelled as a decision aid on its
  face, and committed beside its surface. Once it collects unrelated requests, it is a surface artifact.
- **Retroactive:** where several unruled specs share a surface, build the artifact before ruling the
  first.

## 6. Layer 1 — every build, mechanically

- **Verify loop, T1 and up.** After the builder, before the code
  reviewer. It **takes over spec conformance** from the reviewer, who narrows to code quality, security
  and the standing checks below (a net-zero seat, not an extra one). A verifier subagent
  (`.claude/agents/verifier.md`: Read, Grep, Bash; no Edit or Write; model ID different from the
  builder's) gets only the spec's acceptance items, the rulings and `git diff <prev>..HEAD`, never the
  builder's report. Per item: pass or fail with evidence it produced itself (a test run, a cited line,
  rendered output); "builder says" is a fail. Saved to `docs/verify/<version>.md`. The builder fixes
  failed items only; the same verifier re-checks only those. **Two fix rounds**; a third fail stops and
  goes to the owner through the survey. Enforced by a **committed Stop hook** that blocks completion until
  the verify file's last verdict for that exact version says PASS. Whether a repo has the hook is
  recorded in its project skill; a repo without one names the loop as a paste line. Report line: rounds,
  items passed/total, verifier model ID, and "caught: <what the reviewer would not have>" or "caught:
  nothing".
- **Lint** with the platform's security sniffs on; check the ruleset rather than assuming.
- **CI on every push**: tests written by the terminal, riskiest paths first; credentials from env
  vars; a test DB is never a site's DB; if the local DB is unreachable, commit and let CI run it. The
  matrix includes the lowest declared platform version. Headers declare compatibility honestly.
  **Coverage is measured in CI**; every version reports one line naming the changed
  files or paths no test reaches. "Not measured" is a finding, not a pass.
- **CI runs on code, not on docs.** The CI workflow skips commits that change only
  docs, so the free allowance is spent on code changes; no payment method is added to make CI run.
  Every build also runs the full suite locally on the live site's measured platform version, and the
  report names that version. A CI allowance that runs out mid-month is a finding about the trigger.
- **CI-gap rule.** When CI cannot run for a reason outside the code (billing, outage),
  versions continue on local gates. Each deploy-log entry is marked "CI pending" with the legs not run;
  installs go only to sites whose platform version was measured and is covered by the local run (never
  a site on the lowest declared version); no marketplace submission until one green CI run on the
  latest commit, filed as a blocking chore. That first run covers the pending backlog; a failure is
  traced across the pending versions before any fix. No workaround that changes a shared machine's
  setup (package managers, runtimes) without a ruling.
- **Upgrade-path leg (T3):** each previously shipped schema fixture upgraded to the candidate in one
  step; uninstall asserts tables and options are gone.
- **Migration rehearsal (T3):** kill the migration mid-way on fixtures and check the recorded
  halfway answer; then run the recorded rollback from the migrated state, reinstall the previous
  version, render its pages, count what was lost. Contradiction of either pre-ruling is a stop.
- **Renderer baseline:** any change to a shared renderer carries a byte-level before/after diff of
  unchanged inputs, baseline captured before the build. "Byte-identical when the new option is off" is
  a stop condition.
- **Hand-rendered components forfeit framework behaviour** (header semantics, responsive stacking,
  labelling, focus) while still looking right. The spec names each forfeited behaviour and its
  replacement; the code reviewer's brief carries table/list semantics, responsive qualification and
  focus visibility as standing checks.
- **Fit check:** every changed front-end component opened in **every container it lives in** —
  narrowest and **last** column of any multi-column or scrolling container — at desktop, ~1000px and
  375px, on the test site, then read-only on live. Fit is its own report line. A rule forcing a
  component wider than its container is a finding.
- **Browser regression suite** (Playwright) executes fit and behaviour where it covers a surface; by
  eye is the named fallback ("not covered yet"). It runs **only on a site with zero real personal
  records** (count read back before the run, else stop). It **may write only there**:
  book, cancel and the owner's save run end to end on the fixtures-only test site, never on live or any
  site holding real records. It covers the everyday paths first (book, cancel, full, closed, the owner's
  save); one of those "not covered yet" is a finding. It asserts DOM, computed styles and boxes rather
  than full-page pixel baselines, and its artefacts and credentials are gitignored and treated as
  personal data. It reports pass, fail, or "not applicable because".
- **Performance:** query count and time per rendered component on realistic fixtures, with a budget;
  N+1 on a render path is a High.
- **Accessibility:** automated audit in CI; keyboard-only completion of every flow once per version
  touching UI. EU consumer booking falls under the European Accessibility Act.
- **Impeccable audit on built output** for any version touching a rendered surface: five scores,
  P0–P3. P0 stops; P1 ships only with a named follow-up; P2/P3 filed. Run in the main session
  (subagents usually can't load skills). Where the design brief is deference-only, the audit is
  constrained to structure, semantics, contrast and behaviour.
- **Browser checks need a visible tab.** Hidden tabs freeze animation, scrolling and timers, can fake a
  resize, cannot hold focus (so focus visibility is "unverified", never "pass"), and may paint images
  blank. Confirm `document.visibilityState === 'visible'` and read `innerWidth` back.

## 7. Layer 2 — spec review (T2+)

- **Security section required** for every new entry point: who may call it, how that is enforced
  server-side, accepted input, output escaping. Reviewers reject a spec without it.
- **"Differs from mockup" list in the spec's Inputs block.** Wherever the spec
  departs from the ruled mockup on an unruled value (a class the mockup lacks, a sample state), the
  spec records each difference with its section, and the repo mockup is updated in the same commit so
  the two homes still match (§5). A difference recorded nowhere is a finding.
- **Spec-size split.** A spec past ~100k characters moves its fixtures and its
  contract table/DRAFT list into sibling files (`<spec>-fixtures.md`, `<spec>-contract.md`) with one
  pointer line each in the main spec. The move is proven by rebuilding the old file from the parts
  byte-identical, by per-marker counts, and by a cross-reference sweep; character counts alone are not
  the proof.
- **Plan-reviewer plus blind adversary**, from a different vendor where possible. The adversary's
  brief is self-contained (spec, rulings, mockup, inlined code) and never includes another reviewer's
  findings.
- **Pairing rule:** builder and code reviewer on different models; builder and verifier on different
  models; architect and adversary on different models. It does not bend for cost.
- **One automatic fix round.** On back-to-architect, the architect patches every blocker whose fix
  contradicts no ruling (verified against code), and both reviewers re-review blind once. The run stops
  only if round two still says back-to-architect or a fix would contradict a ruling; those go to the owner
  through the survey. The paste names this round and any extra relay stop.
- **Text-fix exception to that stop.** A round-two back-to-architect does not stop
  the run when every remaining item is a text fix that contradicts no ruling and the plan reviewer itself
  says it can go to the builder: apply them as marked corrections, continue, and list each in the report.
  Anything else still stops. The paste names this exception, so it is a rule, not the terminal's call.
- **One adversary pass on the built code.** After the spec rounds, the adversary gets
  one blind brief with the full code diff of the version before the live install. Only a real High or
  Medium blocks the install; Lows go to the next version. No further rounds after it.
- **Six gates before a finding reaches the owner.** A fresh read-only seat takes every
  outside finding through claim, premise, trigger, guard, impact and exposure, and rulings: one line
  per gate, marked executed, read or not checked; verdict real, partly, refuted or unproven. The
  project skill names the seat's agent file. A scanner's hit is a finding and takes the same gates.
- **Ruling on an adversary finding:** measure its exposure on the real site's data (read-only) and
  state the count in the ruling question. Real bugs with zero exposure still get fixed; the ruling
  cites the evidence. Refuted findings are recorded with the refuting line; a refutation that shows the
  brief omitted code fixes the brief assembly rule.
- **Every real adversary High becomes a permanent regression test** that replays the
  finding's repro step by step, including later steps such as a second submit. The fix round names the
  test; the finding is not closed until it fails before the fix and passes after.
- **Stopping rules:** a review round that changes nothing makes the next round on that spec habit, not
  risk reduction (never a reason to review the next spec less). A late ruling adding a new mechanism is
  the likeliest cause of the next bounce. Three bounces on one spec means cut scope.

## 8. Layer 3 — security, event-driven

**Triggers** (makes a version T4): baseline once; then before a new class of partially privileged
user, the first live cutover, the first install on a site the owner does not control, any marketplace
submission, and any version adding uploads, payments, telemetry, licence checks or outbound data.

**Audit job** (audit-only, no fixes, no bump): threat model = scanners, a low-privilege user and an
anonymous visitor, never a targeted attacker. Severity: Critical = unauth/low-priv access to personal
data, SQLi, file write, privilege escalation; High = missing capability check or nonce on a write
path, stored XSS, predictable tokens, IDOR; Medium = reflected XSS, admin-only escaping gaps,
rate-limit bypass, info disclosure; Low = hardening. Every finding cites file:line, a repro and the
standard fix; every "safe" names the line that makes it safe. Output: an entry-point inventory (route →
auth → capability → nonce → sanitisation → escaping → query safety), ranked findings, what the next
feature must inherit. Then a blind second pass by another model and a diff of the two. **Under quota
limits:** The outside vendor  takes the slices carrying new or changed
personal-data code, one fresh chat per slice with a fixed answer format; a different in-house model than
the first auditor  takes the rest, blind, one fresh agent per slice, given only its brief and no
file access. Spread over days rather than upgrading a plan. Results are saved verbatim per slice and
verified against the code in one batched paste, with rulings in one survey. **An unrun second pass is a blocking chore, not
a footnote:** the moment the first pass is relayed, the second pass gets a chore row with an owner,
blocking the next stored-data version or the next trigger, whichever comes first, and its status is
reported in every stored-data version's paste. Until it agrees, "no Critical or High" is one agent's
reading.

**Fix versions:** small, no schema change, first tests on exactly the fixed paths, a `Security:`
changelog line per finding without repro detail, and the seam fixed (one authorisation helper) rather
than only the symptom. With no Critical/High, don't wait for the second pass. After install, verify on
the real site: purge cache, exercise the real form once, send the scanner-shaped request and confirm
nothing was written, drive the token path to refusal, compare a made-up token's response with a real
one. Record leftovers and any infrastructure failure as go-live items.

**Once per project and before sharing:** secrets scan of tree, history and docs; `.gitignore` checked;
repo private. Dependencies pinned, listed and checked against vulnerability databases in CI.

## 9. Layer 4 — personal data

Check what exists first (exporter/eraser hooks, retention purge, uninstall), then rule with the owner and
record the rulings as a numbered project doc that specs cite.

- **Role first.** A self-hosted plugin with no data flowing to the owner: neither controller nor
  processor. Admin access to a client's live site: processor — a data processing agreement (DPA) per client, and the client's
  privacy notice names the data and retention. Any feature sending data to a system the owner runs changes
  the role for every install: a T4 trigger and a re-ruling, never quiet.
- **Two clocks:** one-off records run from the event date; ongoing relationships from their end.
- **Deletion is outright.** Blanking a name in a row that keeps class, date and timestamp is
  pseudonymisation. Aggregate counts at purge time, then delete.
- **Never the system of record** for anything with a statutory retention period.
- **Nothing personal in email bodies**; link to an expiring signed URL.
- **No live personal data on any test site, in the repo or in an outside-model brief**, fixtures and
  mockups included (§5). Backups are encrypted and deleted on a schedule; restore rehearsals run on a
  scratch site deleted afterwards.
- **Processor paperwork:** GDPR Art. 30 record, a one-page TOMs list matching what the code does, and a
  breach path (who is told, within what window — the controller's 72-hour clock starts when the owner
  tells them — and what evidence exists). Re-read at every role change.

## 10. Layer 5 — obligations from the first external install

- Licence declared, every bundled dependency compatible, third-party code excluded from the build.
- `SECURITY.md` only once four decisions exist: acknowledgement window, fix target by severity,
  disclosure stance, and how a fix reaches installed sites.
- A written versioning policy (what bumps major, what breaks the theming contract, how long an old
  contract is supported).

## 11. Layer 6 — code literacy

- **Gate:** no version ships until the owner has read its
  plain-language summary and asked about anything unclear. Reading the diff itself is code-literacy
  practice, done when she chooses, never a gate: the code is checked by the verifier, the code reviewer
  and the outside code pass. A gate that is not done falsifies the record; change the rule instead.
- The security audit's inventory table doubles as the codebase map.

## 12. Layers 7–9 — design governance, operations, structured data

**Design governance (before any generative design tool touches a repo).**
- Write the tool's constraint files from the code as built (for Impeccable: `PRODUCT.md`, `DESIGN.md`)
  and **name every collision** with the tool's defaults in Don'ts, with the reason. Record deliberate
  absences as rules ("no motion; any motion arrives with a reduced-motion guard").
- Know which build of the tool is in play (a distilled skill reports; the full plugin detects and
  applies), say which produced the findings, and run its hooks off in any repo with an agent pipeline.
- Keep constraint files out of the shipped build.
- Admin surfaces that defer to the platform's look: a design pass may change hierarchy, order, states,
  empty states and copy, never colour, type or spacing.
- **Shared components across sites** (a theming contract): the rules live in the project skill of the
  product that ships one.

**Operations (from the first install the owner does not watch).** Until this exists, the defect channel is
an angry email.
- A diagnostics page or export an admin can send (version, platform versions, last errors, conflicts).
  Anything leaving the site automatically is a Layer 4 role change first.
- A list of every install, its version, its admin, and a decided update path.
- Restore rehearsal from nothing onto a scratch site, timed, before the first live cutover and after
  any change to how backups are taken. The project skill records its date, duration and source; the
  recorded time is what every "back up first" line promises. A product without that record treats the
  rehearsal as not done.
- *Unverified, owed:* a one-page incident response (triggers, first three actions
  each, who is told when, where the timeline is written), read aloud once. It has a chore row with a
  date and is not cited as a control until done.
- A blameless post-mortem under 300 words for every live incident, ending in one change to this
  protocol or "nothing to change".

**Structured data (wherever the product renders public pages).** The ownership rules and the
**structured-data check** live in the project skill of each product that emits it (`<product>-hardening`). A product that renders public pages and has no such section there is a
finding.

**Public claims** about the protocol (a portfolio or case-study page) follow the rules in the
project skill that owns the page; the principle is §1: a claim is a record or it is not made.

## 13. Release checklist — what each paste walks

Each line is a report item: pass, fail, or "out: <tier or reason>". Tier column = lowest tier that
runs it.

0. **Before spec (T2):** idea row at least Clarified; surface artifact exists for every touched
   surface with polish, audit (P0/P1 fixed), blind task test, the owner's rulings, and the repo copy checked
   against the newest revision. **Queued-rulings sweep:** the paste lists every
   `docs/queued/` file and `TASKS.md` line naming the touched surfaces, each marked carried in, deferred
   to a named version, or superseded by the owner; the architect's brief inlines the carried-in ones, and a
   file the terminal finds that the paste did not list is a stop before spec. A spec without these goes
   back before review.
1. **At spec (T2):** Security section; personal-data rulings cited; role unchanged; plan review and
   blind adversary with the automatic fix round named; schema ownership stated if structured data is
   emitted; version number checked and stated as ruled; "differs from mockup" list present and the repo
   mockup matching it; spec split if past ~100k characters (§7). **(T3)** four questions answered with
   rollback path.
2. **Pre-merge (T1):** verify loop passed within two fix rounds, Stop hook present (or the loop named as
   a paste line in a repo without one), report line given; lint; CI green on the full matrix
   including the lowest platform leg, or "CI pending" under the CI-gap rule (§6) with the legs not run
   named; renderer baseline if touched; Impeccable audit on built output; no
   secrets added; model IDs named and paired; builder disk claims checked by another seat. **(T2)**
   performance budget, accessibility clean, dependency check. **(T3)** upgrade-path leg.
3. **Pre-release:** **(T3)** migration rehearsed with mid-way kill and rollback executed. **(T4)**
   security audit. **(T1)** changelog `Security:` lines where relevant; headers honest; bump matches
   the versioning policy.
4. **Test site, before the gate (T1):** **(T3)** test-site backup first; build installed (upload line
   prominent); real-record count read back as zero; browser suite run; behaviour **and** fit as
   separate lines, marking suite vs eye; **(T2)** structured-data check if rendered output changed.
   Idea row → Built.
5. **Gate — governs the live install (T1):** no open Critical/High; no failing CI leg (a pending leg
   only under the CI-gap rule, with the live site's platform version measured); **(T3)**
   migration and rollback rehearsed; test site and browser suite passed; the owner has read the
   plain-language summary. All stated in the report. The planning session checks no blocking chore is open
   before the upload.
6. **Ship day (T1):** **(T3)** backup taken with its restore-rehearsal date, rollback path and cut-off
   in the first lines, who does what as pre-ruled; live upload line prominent; push leg last, with
   `core.hooksPath` confirmed, the committed hook's scan clean and CI's secrets job green (or pending
   under the CI-gap rule, the local hook's scan then the only scan).
7. **After live (T1):** read-only live check of every changed component in every container at three
   widths, cache purged first, no form submitted by Claude (write tests on live are the owner's, who deletes
   the row); structured-data check repeated on live if rendered output changed; user-test line where
   relevant; installs list updated; idea row → Live; **(T4)** post-release security check;
   diagnostics checked on one live site within a day; post-mortem if anything went wrong.