---
name: "<product>-hardening"
description: "Use alongside product-hardening-protocol for any work on <product> — instructions for the coding terminal, versions, mockups, decisions, releases — for its sites, seat table, standing decisions and incident log."
---

# <Product> — project values for the hardening protocol

**Last saved:** <date and time from the clock> — created from the template.

<!--
How to use this template
- Copy this folder, rename it to <product>-hardening, and replace every <...>.
- Every section says what goes in it and why. Keep that line or delete it once the section is filled.
- "Unknown" is a valid answer. Write it rather than guessing: the protocol treats an unknown as not
  done, which is the safe default (an unknown restore rehearsal stops every migration).
- The rules live in product-hardening-protocol. This file holds only facts about one product:
  addresses, models, decisions and what went wrong. On a fact this file wins; on a rule the
  protocol wins.
- See examples/ for a filled-in version.
-->

## Product and stack

*What the agents need to know before they touch the code.*

- **What it is:** <one sentence: what the product does and for whom>
- **Repository:** <host/owner/repo>. Every terminal session starts with this folder as its root.
- **Language and framework:** <e.g. TypeScript on Next.js; PHP WordPress plugin>
- **How it ships:** <e.g. push to main deploys; zip uploaded in an admin screen; app store review>
- **Lowest platform version supported:** <e.g. Node 20; PHP 7.4>. CI tests this version, because
  that is where compatibility bugs show up.
- **Lint and security checks:** <tool and ruleset, e.g. ESLint + eslint-plugin-security>
- **Tests and CI:** <test framework; CI service; what runs on every push>
- **Browser tests:** <tool, or "none yet". The protocol treats "none yet" as an open finding.>
- **Repo conventions:** <where specs, mockups, reviews and verify reports are saved, e.g. docs/specs/,
  docs/mockups/, docs/reviews/, docs/verify/>
- **Mechanical checks in the repo:** <preflight script, pre-push scan, verify-loop Stop hook: path, or
  "not built". Each one that exists replaces a line every instruction would otherwise repeat.>

## Sites

*Where code runs. The test site and live site must never be confused, and the test site must never
hold real customer data.*

- **Test site:** <address>. Data: <fixtures only / copy with personal data removed>. Browser tests
  and any test that writes data run only here.
- **Live site:** <address>, hosted on <host>. Admin at <address>. Who installs releases: <name or
  role>.
- **Platform versions on live:** <e.g. Node 20.11, Postgres 16; measured on <date>>. Re-measure
  before each release; a mismatch with the test site is named in the report.
- **Live checks after each release:** <what is opened and how, e.g. purge the cache, open the
  booking page at three widths, submit nothing>.

## People

*Who decides, who tests, who asks for things.*

- **Owner:** <name>. Makes every decision through a survey question, reads the plain-language summary
  of each release before it goes live.
- **User tester:** <name or "none">. Told prominently when a build is ready for them.
- **Clients or stakeholders:** <names and what they raise; their requests are captured like any other>

## Lists

*Ideas and owed jobs live in one place each, reachable from every session, never in a chat.*

- **Ideas list:** <tool and name, e.g. GitHub Issues with label idea; a Notion database>. Statuses:
  Idea → Clarified → Planned → Built → Live, or Dropped with a reason.
- **Chores list:** <tool and name>. Each chore has an owner, the version it must precede, and a
  "blocks" flag. A blocking chore stops the release until it is done or dropped by the owner.

## Seat table

*Which model does which job. Writer and checker never share a model: a reviewer on the writer's
model reads the code the way the writer wrote it.*

| Seat | Model ID | Pinned in |
|---|---|---|
| Architect (writes specs) | <model ID> | <agent file path> |
| Plan reviewer (attacks specs) | <model ID> | <agent file path> |
| Outside adversary (blind review) | <other vendor's model and setting> | relayed by the owner |
| Finding verifier (checks review findings) | <model ID> | <agent file path> |
| Builder (writes code) | <model ID> | <agent file path> |
| Verifier (checks the build against the spec) | <model ID, not the builder's> | <agent file path> |
| Code reviewer | <model ID, not the builder's> | <agent file path> |
| Docs | <model ID> | <agent file path> |

- Pairs that must differ: builder and code reviewer; builder and verifier; architect and adversary.
- If a pinned model is unavailable, the run stops. No silent fallback to another model.

## Fake roster

*Every person in a mockup, test, fixture or outside-model brief comes from this list, so real
customer data never leaves the live site.*

- **Names:** <one obviously fake family, e.g. Alex Example, Sam Example, Jordan Example-Longname
  (the long-name case)>
- **Emails:** firstname.lastname@example.com only (the domain is reserved and never delivers).
- **Phones:** <numbers that cannot be dialled in your country>
- **Every file using them** starts with `<!-- fake-data -->` and shows a visible "Sample data – not
  real people" banner.

## Backups and undo

*A backup never restored is a belief.*

- **Backup method:** <tool, schedule, where copies are kept, how long>
- **Restore rehearsal:** <date it was last done, how long it took, what was checked — or "unknown",
  which stops every migration until it is done>
- **Undo for a normal release:** <e.g. redeploy the previous tag; upload the previous zip over the
  installed one. Write what must never be done, e.g. a platform "delete" that wipes data.>

## Trials running

*New checks enter as trials: a length, a control they run beside, and the owner's decision at the
end. Until then they block nothing.*

- <none yet>

## Standing decisions (dated)

*Decisions that apply to every future release. One line each, newest last, with the date.*

- <dd.mm.yyyy>: <decision, in one line>

## Incident log — why the rules exist

*One or two lines per thing that went wrong, ending in the rule it produced. Keep at most 20; when a
21st arrives, roll the oldest five into one summary line.*

- **<dd.mm>:** <what happened> → <the rule or check it produced>
