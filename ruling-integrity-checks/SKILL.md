---
name: "ruling-integrity-checks"
description: "Use alongside product-hardening-protocol whenever a ruling is taken, a defect is reported, a plugin option is about to be specced, a seat is dispatched, or a spec is written from a mockup — the checks that stop a wrong ruling, a phantom defect, an unownable task or a corrupted record reaching a spec."
---

# Ruling integrity checks

Companion to `product-hardening-protocol`. The protocol's §1 states the evidence principles; this file
holds the procedures that run *around* a ruling: before it is recorded, before a defect is reported,
before a spec is written, before a seat is dispatched. **On any conflict, the protocol wins.** Project
values (which site is the test site, where surface files live) come from the project skill, e.g. `<product>-hardening`. The protocol's "Saving safely" rule applies to this file too.

## 1. Check a new ruling against the surface file before recording it

Rulings accumulate per surface, and a ruling taken today can silently reverse one from last week.

**The surface file** is the one place a surface's rulings are written: one file per surface in the project's notes (e.g. `schedule-row`, `admin-screens`). A surface with no file gets one at its first ruling.

Before recording a ruling, read that file for an earlier ruling on the same element. If the two
cannot both hold, **report the conflict and make the owner resolve it. Never pick.** Say which is older,
quote both, and stop. The losing ruling is written down as reversed, not deleted.

*Seen:* a 12px meta-text deadline ruled in the morning contradicted a filled badge ruled on
12.09; the badge won from a mockup.

## 2. Test the cheap version on the test site before speccing a plugin option

Before specifying a new setting, attribute or toggle, check whether the existing configuration already
does the job. Set the fields on the test site (never live), render, measure, revert, and re-read the
reverted state against the original. Record the measured result either way: a negative result
justifies the option; a positive one saves a version.

*Seen:* emptying a block's `kicker` and `heading` fell back to a default heading, the
opposite of the assumed result.

## 3. Confirm a visual defect against computed values before reporting it

A screenshot is one frame; lazy-loaded images, web fonts and intersection observers can show a
placeholder that is fine a moment later. Confirm in the DOM — `naturalWidth` for an image, the
computed value for a size, colour or position, a full-resolution zoom for what painted — and report
the measured number, not the impression.

*Seen:* a "placeholder" hero was a 1920px image mid-lazy-load over the container gradient.

## 4. Report a ruling the division of labour cannot execute

A ruling can name an owner who cannot do the work (a code seat handed a site change, or the terminal
handed a file outside the repo). **Report it rather than quietly reassigning:** name the blocking
constraint and offer the ownership options. A silent reassignment leaves a ruling on file that no
longer describes what happened.

*Seen:* the terminal was handed a redirect map living in project docs plus a site rename.

## 5. A ruling can be wrong about the mechanism — verify the premise, then stop

When a seat finds that a ruled mechanism cannot do what it was believed to do, **stop and report. Do
not substitute a better mechanism, and do not soften the shipped comment to match the code.** A comment
that overstates its code reads as a guarantee. The replacement is a new ruling, proved by execution on
every stack the product targets, never by reasoning about framework internals.

*Seen:* `get_queried_object_id() === get_the_ID()` was equal in a footer too on singular
requests, so the fence did nothing; the seat proved it over HTTP and stopped.

## 6. Check what a stack actually is before building an argument on it

A risk argument resting on "the site runs X" is worth nothing until X is measured; stacks get
conflated between sibling projects. **A ruling's stated reason is checkable, or explicitly marked
unchecked.** Hedging ("very likely") records that a premise is unverified; it does not make it safe to
build on.

*Seen:* "both sites run Avada" (one is a block theme), then an unmeasured loop claim reached
a shipped code comment before a reviewer refuted it.

## 7. Verbatim records are moved, never rewritten — and check a seat's tools first

A file holding another seat's verbatim output is moved with `git mv` and edited line by line, never
rewritten whole. Before dispatching any seat, confirm it has the tools its instructions require.

*Seen:* a docs seat with no shell "renamed" review files by rewriting them, flattening a
non-breaking space inside a verbatim test case into its opposite; caught only by diffing bytes.

## 8. A mockup's CSS values are illustrative, not a specification

The owner rules from what a mockup *shows*. Its property values are illustrative unless a ruling names
them. When a spec and its mockup differ: **the spec wins on any value nobody ruled, and records the
difference and why.** Where the difference is visible on every instance of a component, put it to her
rather than deciding it.

*Seen:* four spec/mockup divergences — two noise, one real design choice for her ruling, one
provenance error crediting the mockup for a ruling measured on the test site.

## Also worth carrying

- A stop condition names a property, never a stored value. "Byte-identical within this run" is a test;
  "matches these hashes from earlier" fails the moment legitimate state moves underneath it.
- Segment structured content by its structure, never by a human-readable label that may not exist.
- A check that produced a surprising result goes into the surface file, or the next session will make
  the same assumption.