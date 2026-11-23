# Design file and lane brief templates

## DESIGN.md

Fill each section as it's decided. Tag every decision `[user]`, `[approved]` (agent-proposed, user-approved) or `[open]`. Nothing paid runs while a section is `[open]`.

```markdown
# Hill climb design: [project], [date]

Status: draft | frozen (sha256 [hash], [time])

## Goal
- Objective: [score on which cases]
- Secondary goal: [none, or e.g. shortest prompt at equal score]
- Lanes and what each may change:
  - [lane]: [prompt/tool descriptions | implementation | ...]
- Off limits: [eval cases, judge, other lanes' code, ...]

## Eval scope
- Corpus: [repo@revision, path]
- Scored: [N] cases, listed in [path]
- Held / placeholder / fixture-only: [each case with its reason]
- Duplicates and distinct-question rule: [...]
- Oracle disputes: [case, evidence, kept scored]
- Validation: [held-out set | exploratory only]

## Grading
- Judge: [model, reasoning]; pass rule: [...]
- Judge spot-check: [cases checked, result]

## Frozen conditions
- Agent: [model, reasoning]; source: [sha]; database: [snapshot]; clock: [instant, and how backend clocks are pinned]
- Nondeterminism audit: [wall-clock reads found and how each is pinned, caches, external services]
- Mid-climb condition change policy: [rerun affected cases only, labeled]

## Baselines
- [comparison]: [run dir], [passed/attempted], conditions match: [yes/no]
- Shared across lanes: [...]

## Lanes
- [lane]: worktree [path], branch [name], run root [path], owns [files]

## Compute and cost
- Concurrency: [per lane] / [total]; gate: [path]; allocations: [...]
- Cost tracked: agent, judge, postprocessor, cache writes, [tool fees]
- Spend ceiling: [amount | none]

## Runner recovery
- Detached via: [...]; resume: skips graded cases
- Interruption policy: [resume unfinished | other, with reason]

## Observability
- Dashboard: [URL]; run layout: [parent dir, naming, --out/--label]
- State file per lane: [path]

## Coding agents and reporting
- Lane threads: [provider, model, effort]
- Report: full-scope score, distinct score, full cost per run, kept/reverted with reason
- Stop condition: [target | ceiling | user stops]

## Preflight results
- [check]: [pass/fail, evidence path]
- Preflight cost: [amount]
```

## Lane brief

```markdown
You own the [lane] lane of the [project] hill climb.

Goal: [objective]. You may change [what this lane may change]. How you get there is up to you.

Read first: [DESIGN.md path] (frozen; don't change it), [scope files].

Starting point:
- Current best: [passed/attempted] from source [sha]. Graded results: [dir]. Compare candidates against these; don't rerun them.
- Checkout: [worktree], branch [name], HEAD [sha], [uncommitted state].
- State file: [path]. Keep it current so someone else can resume.

Conditions: [agent model], [judge], [database], [clock], lane [id] of the shared gate with limit [n].
Dashboard: write each run to [parent]/[naming pattern] with --out/--label; check it appears at [URL].
Report each run's full-scope score, distinct score and full cost to [user] in this thread.
```
