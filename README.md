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

## Scripts

**`scripts/scan-secrets.sh`** is the mechanical gate behind the protocol's "no secrets, no personal
data in a push" rule. It scans the lines each commit adds, and the names of the files it adds, for:

- **secrets:** private keys; AWS, GitHub, Slack, Stripe, Anthropic and OpenAI tokens; literal
  password assignments; newly tracked `.env` files, database dumps, HAR files and cookie files
- **e-mail addresses** on any domain except `example.com`
- **diallable phone numbers**, international and national format

It also reads the **author and committer e-mail address** of every commit in the push, because a
commit publishes that address even when no file contains it. Anything other than a GitHub noreply
address (on `users.noreply.github.com`), a `noreply@` address or an `example.com` address is reported
as `identity-email`. To fix a hit, set a noreply address with `git config user.email`, then re-author
the commit with `git commit --amend --reset-author --no-edit`.

Exit 0 is clean, 1 is at least one hit (printed as `file:line: category: match`, with tokens masked),
2 means it could not run. Phone-number false positives can be exempted, per file and exact string,
in a `.scan-allowlist` file; secrets, e-mail addresses and commit addresses cannot. It does not catch
personal names, so human review stays.

Install it as a pre-push hook, from your repo root:

```bash
mkdir -p scripts .githooks
cp <this repo>/scripts/scan-secrets.sh scripts/
cp <this repo>/scripts/pre-push .githooks/pre-push
chmod +x scripts/scan-secrets.sh .githooks/pre-push
git config core.hooksPath .githooks
```

Run it by hand on the staged changes before a commit with `scripts/scan-secrets.sh --staged`, or on a
range with `scripts/scan-secrets.sh <base> <head>`. Example run on a commit that adds AWS's published
example key to `config.ini`:

```text
$ scripts/scan-secrets.sh - HEAD
config.ini:1: secret-aws-key: AKIAIOSF...(20 chars)  [commit 9c35460]
scan-secrets: BLOCKED - 1 hit(s) in 1 commit(s). Fix them, or push with 'git push --no-verify' if you are sure.
```

`sh scripts/tests/run.sh` checks that it blocks a file built from `scripts/tests/fixtures/leaky.txt.in`
(a fake key and password, filled in at run time) and passes `clean.txt`, and that it blocks a commit
made under a personal e-mail address and passes one made under a noreply address. No file in this repo
holds a fake secret itself, so the repo passes its own scan. Needs only git, grep, sed and awk (BSD or GNU).

## Status

A working document, not a finished standard. It is longer than its own 400-line target, and
several practices are marked *unverified* where they are not yet built.

## License

The protocol and documentation are licensed under [CC BY 4.0](LICENSE): use and adapt them freely, with credit to Meili Wyss. The scripts in `scripts/` are licensed under the [MIT License](LICENSE-CODE).
