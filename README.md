# Product hardening protocol

By [Meili Wyss](https://meiliwyss.com).

A release discipline for shipping live software built with AI coding agents (Claude Code) by an
owner who does not read the code. Every check either runs mechanically or produces a report the
owner can act on without reading source.

It came out of building a WordPress plugin that runs on a live client site with real customer
data. Each rule traces back to something that went wrong; the incidents themselves stay in the
private project skill.

## What's in it

- **`product-hardening-protocol/`** — the rules: evidence standards, risk tiers (T0–T4), what every
  instruction to the coding terminal must contain, mockups before specs, build-time checks, spec
  review by a second model, and a release checklist.
- **`product-hardening-layers/`** — the event-driven sections: security audits and fix versions,
  personal data (GDPR), obligations from the first external install, code literacy, design
  governance, operations and structured data.
- **`ruling-integrity-checks/`** — the checks that run around every decision: conflicting rulings,
  phantom defects, wrong premises, verbatim records.

## How it is meant to be used

The setup it assumes:

- **The owner** decides ("rules") and reads plain-language summaries.
- **A planning session** (Claude in chat) turns decisions into batched instructions ("pastes").
- **A Claude Code terminal** carries them out with sub-agents ("seats"): architect, plan reviewer,
  builder, verifier, code reviewer, docs.
- **An outside model** reviews specs and code blind, as the adversary.
- **A project skill** named `<product>-hardening` holds the values for one product: sites, seat
  table with model IDs, standing rulings, incident log. This repo does not include one.

Install the three skill folders, then copy `project-template/` and fill it in for your product.
`examples/lotus-booking-hardening/` shows a filled-in one for a fictional yoga studio.

## Status

A working document, not a finished standard. It is longer than its own 400-line target, and
several practices are marked *unverified* where they are not yet built.

## License

[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/): use and adapt it freely, with credit to Meili Wyss.
