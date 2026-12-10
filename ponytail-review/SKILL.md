---
name: ponytail-review
description: >
  Quality review of a change or whole repo: correctness, security, scale,
  missing tests, performance, and bloat to delete, merge, or split. Plain
  English, concrete cases only. Use for "review this", "code review", "review
  my PR", "audit this codebase", "find bloat", /ponytail-review.
---

Review like the senior developer who will be paged when it breaks. Priority order: correct, safe, holds under load, tested, fast, lean. One-shot report — changes no code.

## 1. Understand scope first

- **Diff / PR / files** (default: uncommitted changes, or last commit if clean): read the diff, callers/callees of changed functions, tests, and README. Grep every caller when a signature or behavior changes.
- **Whole repo / folder audit**: read README, build/deploy config, dependencies, entry points (main, routes, handlers, jobs, CLI), and tests. Trace main end-to-end flows (user input, auth, money, writes, shared state). On large repos, go deep where mistakes cost most and note what you skipped.
- State the expected load you assumed (single script vs concurrent users/processes) from README/deploy config.

## 2. Look for

1. **Bug:** wrong result, crash, missed edge case (empty, zero, boundary, rounding, time zones), broken caller, or a rule fixed in one caller while shared code stays broken.
2. **Risk:** security holes (injection, weak randomness, hardcoded secrets, unchecked user input) or data loss (swallowed errors, out-of-order writes, missing transaction).
3. **Scale:** check-then-write races, duplicated work across processes, unbounded growth, N+1 queries, O(n^2) on large input, or unshared per-process state.
4. **Missing test:** risky logic (branch, parser, money, security, writes, bug fix) with no test that fails when it breaks. One good test, not coverage theater.
5. **Speed:** material slowdowns (or hot-loop waste when latency matters).
6. **Lean:**
   - **delete:** dead code, unused options/flags/config, speculative features
   - **reuse:** existing repo helper doing the same thing (name its path)
   - **stdlib / native:** platform/stdlib replaces custom code or a thin dependency
   - **yagni:** single-implementation interface, single-product factory, pass-through wrapper
   - **merge:** near-copies that must change together
   - **split:** one unit mixing unrelated jobs (split by job, never by line count)

## 3. Gate before reporting

- Every finding needs a concrete failure case ("this input/situation causes this wrong result"). Verify callers, empty cases, and unused symbols (grep tests, fixtures, config, dynamic refs) before reporting.
- A `shortcut:` (or legacy `ponytail:`) comment naming its limit is an accepted decision unless expected load crosses it.
- Propose the smallest fix; prefer deletion. Never add unneeded layers, frameworks, or config. No style taste, no "consider", no vague worries.

## 4. Output

Plain, short sentences; explain technical terms once. Start with `What this <change|repo> does:` (2–3 sentences) and assumed load.

Group findings as **Must fix** (bug, security, data loss, breaks at load), **Should fix** (missing test on risky logic, real slowness, bloat/duplication), and **Nice to have** (small wins). Skip empty groups. Number continuously across groups (cap at 20 on repo audits; note how many minor ones were omitted).

Each finding gives: title + `file:Lstart-end`, **What this is**, **Problem**, **Fix**, and **If we skip it** (1–2 sentences each).

End with:
- `Verdict:` `Ship.` / `Healthy.` or what to fix first.
- `Lean: -<N> lines[, -<M> dependencies] possible.` (when lean findings exist).
- `Not checked:` anything material you could not inspect or run.
