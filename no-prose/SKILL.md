---
name: no-prose
description: >
  Reduce unstructured developer and agent-facing prose (READMEs, rules, design
  notes, stale logs) by deleting claims code already shows, converting
  checkable rules into code/tests/linters, and keeping only irreducible
  operational guardrails. Adapted from Lauren Tan's /no-prose prompt. Use for
  "no prose", "reduce prose", "reduce free text", "prune READMEs", or /no-prose.
argument-hint: "[path|module]"
---

# No prose

Unstructured prose drifts, duplicates code, and wastes human and agent context. Move every checkable claim into code, types, tests, or linters, delete everything code already expresses, and leave only irreducible operational facts. Adapted from Lauren Tan's `/no-prose` workflow.

## 1. Inventory target docs first

Find every developer- and agent-facing markdown file in the requested scope and record exact line and byte counts before editing.

Exclude unless the user explicitly asks:
- Customer-facing product docs or user guides
- Runtime LLM prompts, agent skill templates, or test fixtures
- Vendored license and attribution files (`VENDOR.md`, `LICENSE`)

Before deleting or renaming any file, grep the repo (including scripts, comments, and CI doc-link or guidance tests) for references to that path so you never break a reference check.

## 2. Delete what code already says

Remove without mercy:
- **Stale historical logs:** One-off sweep reports, dated experiment snapshots, migration diaries, and "Future Enhancements" wishlists.
- **Restatements of code:** Architecture diagrams or file trees that mirror imports and directory layout, struct field tables, validator rule essays, and copy-paste templates already produced by scaffold scripts.
- **Restatements of CLI help and config:** Flag tables already documented in `--help` and defaults readable in config structs.
- **Rules already enforced:** Constraints already checked by linters, typecheckers, or architecture tests.

## 3. Convert checkable rules into structure

When a surviving claim describes a mechanical invariant not yet enforced (naming, import boundary, forbidden call, schema bound, prose cap):
1. Encode it in types, an existing test suite, or a linter check.
2. Prove the check works: confirm it fails on a deliberate violation and passes on the real tree.
3. Delete the prose sentence it replaced.

If the user asks not to force new lint rules on the rest of the team, put new checks in a local out-of-tree script (for example in `~/.local/bin/`) instead of tracked repo configs or CI.

## 4. Keep only irreducible survivors

Keep a file (shrunk to terse bullets, tables, or runnable commands) only when it holds facts code cannot express or when repo scripts/checks require the file to exist:
- Security, privacy, and production-data guardrails (for example threat models, "never record from production", unmasked output warnings)
- Non-obvious runtime environment variables, external service dependencies, and deployment/cutover steps
- Cross-repo or multi-step operational commands that `--help` does not tie together
- Intentional architectural decisions explaining why something is absent (for example why tables are excluded from sync, with ticket IDs)

Delete any file that has zero irreducible survivors and zero active references.

## 5. Verify and report

Run any repo guidance/link checks and local checks you added.

Report a compact before/after table:
- Each file kept (before bytes -> after bytes) and each file deleted
- Total bytes and lines removed (with percentage)
- Any claims converted into code, tests, or local checks
