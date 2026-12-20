# Plan format

Turn the spec into a **compact task graph** (typically **2–5 vertical slices**, up to 8 only when real parallelism pays back subagent cold-start and worktree overhead). Each slice cuts an end-to-end path through the layers it needs and can be verified on its own.

- The spec already settled the design. Do not reopen it; where the spec is silent, rule and note the ruling in the plan.
- **Right granularity:** Fold setup, plumbing, config, and small follow-ups into the slice that needs them. Only split tasks when they can run in parallel (and save more time than subagent cold-start + worktree setup) or represent distinct deliverables. Avoid micro-tasks that serialize on the same files. Separate iterative prompt/eval tuning into its own follow-up task after the feature is working.
- **Parallel safety:** Tasks without a blocking path between them must not edit the same file. If two tasks need the same file, add a blocking edge or pull the shared interface into an earlier slice.
- **Wide refactors:** Sequence as expand → migrate (parallel batches) → contract.
- **Proportion:** Document only the decisions the implementer cannot infer from the codebase (exact files, signatures, spec values, and concrete acceptance checks). Never write code transcripts longer than the spec.

## Plan template

```markdown
# [Feature] Implementation Plan

**Spec:** [path to spec in docs/designs/]
**Goal:** [One sentence]
**Integration branch:** egm/<feature>

## Global Constraints

- [Project-wide spec invariants with exact values, one line each]

## Review Focus

- [Up to 5 realistic failure modes or cross-slice risks to verify at final review]

## Task Graph

1. <title> — blocked by: none
2. <title> — blocked by: 1
3. <title> — blocked by: 1
```

## Task template

```markdown
### Task N: [Title]

**Blocked by:** [task numbers | None]
**Review gate:** [skip (small/mechanical) | 1 reviewer (high-risk/contract)]
**Delivers:** [User-facing behavior / CUJ / Test Seam this slice completes]

**Files:**
- Create / Modify: `exact/path/to/file`
- Test (if warranted by repo rules / risky logic): `exact/path/to/test_file`

**Interfaces:**
- Consumes: [exact signatures from blockers, or "none"]
- Produces: [exact signatures later tasks rely on, or "none"]

**Acceptance & targeted checks:**
- [Concrete behavior / invariant 1]
- [Concrete behavior / invariant 2]
- Targeted check command: `<fast package test + lint/typecheck command>`
```

## Self-review (quick pass, no subagent)

1. **Coverage:** Every CUJ, named Test Seam, and required file in the spec belongs to a task.
2. **Parallel safety:** No two concurrent tasks edit the same file; graph is acyclic.
3. **Right-sized:** Total task count is compact (usually 2–5, max ~8); no filler scaffolding tasks; no code transcripts.
4. **Targeted commands:** Every task lists a fast, package-scoped verification command (not the full repo CI suite).
