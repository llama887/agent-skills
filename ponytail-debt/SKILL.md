---
name: ponytail-debt
description: >
  List every `shortcut:` (and legacy `ponytail:`) comment as a debt ledger.
  One-shot read-only report. Use for "ponytail debt", "list shortcuts",
  /ponytail-debt.
---

Collect deliberate `shortcut: <ceiling>, <upgrade path>` (or legacy `ponytail:`) deferral comments into one ledger so shortcuts cannot quietly rot.

## Scan

```bash
git grep --no-index --exclude-standard -nE '(#|//|/[*]) ?(shortcut|ponytail):'
```

Adjust comment prefixes for the repo's stack, or grep a custom marker word if the user passes one (`/ponytail-debt TODO`). Skip non-deferral hits (e.g., keyboard shortcuts).

## Output

Group by file, one row per marker:

`<file>:<line>, <what was simplified>. ceiling: <limit>. upgrade: <trigger>.`

Tag markers missing an upgrade path with `no-trigger`. End with `<N> markers, <M> with no trigger.` (or `No shortcut debt. Clean ledger.`). Add `git blame -L<line>,<line>` if the user wants owners.

Read-only unless the user asks to write the ledger to a file (e.g., `PONYTAIL-DEBT.md`).
