---
name: hillclimb-design
description: Aligns users with user on hillclimb direction. Must apply before every hillclimb.
---

# Hill climb design

Lock down every high-cost eval/hillclimb decision up front, get user sign-off on a design file, and prove the setup on a small preflight before starting any paid full-suite run.

**Approval gate:** Share the exact design file via clickable absolute link (e.g. `[Review the design](/tmp/saga-hillclimb/DESIGN.md)`) before asking for approval (and again after any revision).

## Interview rules

1. Investigate corpus, runner, judge, prior runs, state files, and dashboard config before asking; bring a proposed answer + evidence for each open question.
2. Walk one section at a time in order; ask only what evidence didn't settle (`AskQuestion` or short numbered list).
3. Write each decision into `/tmp/<project>-hillclimb-<date>/DESIGN.md` using [design-template.md](design-template.md), tagging it `user-decided`, `agent-proposed and approved`, or `open`.
4. Push back plainly (with cost) when an answer wastes compute or invalidates comparisons, then accept the user's call.

## Decisions to lock down

1. **Goal & allowed edits:** One-sentence objective (metric + cases) + optional secondary goal. What each lane may change vs what is off limits (evals, judge, other lanes). Don't hardcode extra loop rules ("rerun flips 3×") unless asked.
2. **Eval scope:** Corpus revision, full case list, and every scored/held/placeholder case shown explicitly (user approves every hold). Note duplicates (distinct-question score?), known oracle disputes (keep scored, never tune to disputed reference), and whether a held-out validation set exists. Once frozen, never drop/add/edit cases without user approval.
3. **Grading:** Judge model, reasoning setting, pass rule; spot-check judge on 2–3 known passes/failures before trusting it.
4. **Frozen conditions:** Agent model/reasoning, judge model, source rev, DB snapshot, eval clock, concurrency. Audit code paths for nondeterminism (`time.Now()`, `Date.now()`, relative windows, caches, random IDs, live services). Mid-climb changes: rerun only affected cases and label the comparison.
5. **Baselines:** One shared baseline per comparison; reuse matching graded runs; never rerun the current best.
6. **Lanes & isolation:** One worktree, branch, and run dir per lane; explicit ownership of uncommitted files.
7. **Compute & cost:** Record per-lane and aggregate concurrency/API caps (use local calibration from `AGENTS.md`). With a shared API key, enforce a shared gate and verify launcher/runner for serial loops or stale gate state before paying for a sweep. Track full cost (agent, judge, postprocessors, cache writes, tool fees; disclose unknown portions) and explicit spend ceiling (or none).
8. **Runner recovery:** Run detached (`setsid`/`nohup`/`launchctl submit`) so runners survive turn end; skip already-graded cases on resume; default policy is resume unfinished, never restart everything unless deliberate.
9. **Observability:** Dashboard discovery layout/naming and per-lane state file (source, score, cost, decision).
10. **Agents & stop condition:** Provider/model/effort per lane, report format (full + distinct-question scores, passed/attempted, full cost, keep/revert reason), and stop rule (target score, spend cap, or manual stop).

## Execute

After sign-off, iterate continuously to raise the metric. Deep-dive root causes of failure modes instead of monkey-patching. Run focused mini-hillclimbs on specific error modalities with a scoped subset as needed (no extra design approval required for mini-hillclimbs).
