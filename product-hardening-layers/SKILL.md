---
name: "product-hardening-layers"
description: "Use alongside product-hardening-protocol when a version is T4 or a security audit or fix version runs, for any personal-data or role question, the first external install, a design tool entering a repo, a restore rehearsal, an incident or a post-mortem."
---

# Product hardening protocol — event-driven layers (§8–§12)

Companion to `product-hardening-protocol`, which holds the per-paste rules, the tiers and the release
checklist. These sections run on an event, not on every paste, so they live here to keep that file
short. The section numbers are unchanged; §1–§7 and §13 cited below are the protocol's. **On any
conflict, the protocol wins.** Project values come from the project skill. The protocol's "Saving
safely" rule applies to this file too. The text below is the protocol's original text, with
one change: the Layer 3 trigger list stays in the protocol, because every paste assigns a tier.

## 8. Layer 3 — security, event-driven

**Triggers** (what makes a version T4): see the pointer section of `product-hardening-protocol`.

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