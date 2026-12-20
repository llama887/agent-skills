---
name: implement-with-egm
description: >-
  Implements a spec from spec-with-egm with parallel vertical-slice subagents,
  lightweight per-task verification, and a single combined review-and-drift pass
  at the end. Trigger after spec-with-egm, or when the user asks to implement an
  EGM spec.
---

# Implement with EGM

Build a finished spec from `spec-with-egm` on one **integration branch** with minimum ceremony:

- **Parallel vertical slices** (typically 2–5 cohesive tasks; up to 8 only when parallelism pays back worktree/cold-start cost) execute independently without blocking each other.
- **Scoped verification** keeps iteration fast: targeted package tests/lint per task, and affected-package tests plus mandatory static checks at the end (deferring full-repo test matrices to CI).
- **One final review + drift pass** (1 combined reviewer for small/medium branches, 2-reviewer council for large/risky ones), overlapped with final checks and followed by at most one consolidated fix pass.

Read [plan_format.md](plan_format.md) at Step 1 and [prompts.md](prompts.md) before the first dispatch.

The spec is the binding authority. The plan is its argument. Use the glossary's terms in briefs, prompts, and commit messages.

## Running rules

- **Continuous execution:** Do not pause to check in between tasks. Stop and ask only for: an irreversible/destructive action, a security-sensitive action, a side effect outside the local branch (push, PR, merge to `main`/`master`), a broken plan where every path is a guess, or a scope/drift expansion that would add >2 tasks.
- **Rulings, not stalls:** Decide minor conflicts and ambiguities yourself. Record each in `<workspace>/progress.md` as `Ruling: <decision> — <why> — <cost if wrong>`.
- **Fix small things yourself:** Small, localized fixes (e.g., review nits, merge glue, <30 lines) belong in the controller directly — never spin up a worktree, fix subagent, and re-reviewer for a tiny patch.
- **Scope and minimalism (Ponytail):** Smallest clean change that satisfies the spec. Re-grade every reviewer finding by real user impact and `AGENTS.md` skepticism rules; drop synthetic edge cases, theoretical failures, and speculative hardening immediately.
- **No ceremony bloat:**
  - Never run the full repository CI test suite on every task — run only focused tests, formatting, and fast changed-file lint for touched packages per task. Even at Step 5, run affected/changed tests plus mandatory static checks (repo lint, typecheck, format, triggered arch/contract checks) and defer full-repo test suites and full production builds to CI unless required locally or shared core infrastructure changed.
  - **Separate eval/prompt tuning from implementation:** Get the feature working and wired first. If the spec includes an eval or benchmark, run it once at Step 5 to verify plumbing and get a baseline. If prompt quality or eval scores still need tuning, handle that in a **separate follow-up task or dedicated hillclimb** instead of looping prompt tweaks through full implementation worktrees, reviews, and merges.
  - Never create per-task build caches (`GOCACHE`, `node_modules`, etc.) inside `<workspace>` — reuse the system/repo caches.
  - Never build throwaway telemetry/observer binaries or record per-task UI videos. Visual evidence (`ui-visual-evidence`) runs once at Step 5 on the final build (reuse an existing local backend when backend code did not change; use screenshots for static UI changes and video only when interaction flows or animations changed).
  - Never poll running subagents with sleep loops or timers — wait for completion notifications per harness rules.
- **Narration:** Keep progress updates to one short line when a wave lands or status changes meaningfully.

## Step 1: Plan

1. Read the spec (default: newest file in `docs/designs/`), `glossary.md` (or `glossary-map.md`), and cited ADRs.
2. Write a compact plan following [plan_format.md](plan_format.md): aim for **2–5 vertical slices** (up to 8 only if real parallelism outweighs subagent cold-start and worktree overhead) with blocking edges, exact interfaces, and concrete acceptance checks. Save to `docs/plans/YYYY-MM-DD-<feature>.md`.
3. Self-review the plan for spec coverage, file-conflict safety across parallel tasks, and proportion.
4. Show the user a numbered summary (title, blocked by, what it delivers) and confirm granularity and blocking edges. This is the only gate before execution.

## Step 2: Set up

1. **Workspace.** Create `<git-common-dir>/egm-implement/<feature>/` for compact briefs, reports, and the ledger. Keep it lightweight (markdown and small diffs only — no caches, binaries, or videos).
2. **Ledger.** Maintain `<workspace>/progress.md` starting with `# EGM ledger — plan: <plan path> — spec: <spec path>`. Trust the ledger and `git log` over memory after compaction; tasks marked `Task <N>: complete` are done.
3. **Integration branch.** Create `egm/<feature>` from the current branch (never work directly on `main`/`master`).
4. **Conflict check.** Ensure no two tasks without a blocking edge touch the same file; if they do, add a blocking edge or move the shared change into an earlier slice.
5. **Exploration (optional).** Only dispatch an exploration subagent if multiple tasks share non-obvious codebase unknowns; save brief notes to `<workspace>/notes/`.

## Step 3: Execute the frontier

The **frontier** is every task whose blockers are `complete`. Dispatch independent frontier tasks in parallel. When only one task is on the frontier, or a plan is small/serial (e.g., 2–3 sequential slices), run it directly on `egm/<feature>` without extra worktree/merge plumbing.

For each task:

1. **Brief.** Write `<workspace>/task-<N>-brief.md` with only that task's section plus any relevant rulings and interfaces from completed blockers.
2. **Dispatch implementer.** Use the harness's isolated worktree option when running tasks in parallel (e.g., `delegate_task` with `isolation:"worktree"` — never hand-create child checkouts in the shell if the harness provides worktree isolation). Use the implementer prompt in [prompts.md](prompts.md).
   - The implementer writes focused tests where valuable (respecting repo test rules), runs **targeted tests, formatting, and fast changed-file lint for touched packages once**, commits cleanly, and writes a concise report (<40 lines) to `<workspace>/task-<N>-report.md`.
   - On `BLOCKED` or `NEEDS_CONTEXT`, change something before retrying (add context, split the task, or upgrade model). Never blindly retry.
3. **Right-sized task review (only when warranted).**
   - **Skip per-task review** for small, isolated, or mechanical slices — Step 4's whole-branch review covers them.
   - For high-risk, stateful, security/RBAC, or cross-cutting contract tasks, dispatch **one** fresh reviewer (not the full council) with `<workspace>/task-<N>-brief.md`, the short report, and the diff (`git diff <base>..<head>`).
   - Triage with strict skepticism: drop out-of-scope or synthetic findings (`Task <N>: rejected (<reason>)`), defer minors (`Task <N>: minor (deferred): <one-liner>`).
   - **Fix cap = 1 round:** Fix small surviving findings directly in the controller. For larger fixes, run **one** fix pass on the implementer (a second only if the fix introduced a regression) and verify the fix diff yourself rather than spawning a separate re-reviewer unless the fix was large/risky.
4. **Merge directly.** Merge the clean task branch into `egm/<feature>` with `git merge --no-ff -m "Merge task N: <title>"` directly in the controller — **no separate Merger subagent**. Resolve mechanical conflicts yourself and run only the affected-package tests if you resolved a conflict. If a merge reveals a real design conflict or red targeted test, fix it (or dispatch one fix) before marking complete.
5. **Complete & clean up.** Append `Task <N>: complete (<base7>..<head7>, <review status>, <targeted check result>)` to `progress.md` and remove any temporary task worktree/branch immediately. Recompute the frontier.

## Step 4: Final Review & Drift Pass (overlapped with checks)

Once all planned tasks are merged into `egm/<feature>`, start the **Step 5 affected tests and mandatory static checks** in parallel with (or immediately before) the final review on `git merge-base <base> egm/<feature>..egm/<feature>` so review wall time overlaps verification.

Scale review to branch size (`AGENTS.md` model routing):

- **Small/medium branches (< ~500 changed LOC, low risk):** Dispatch **one** combined reviewer ([prompts.md](prompts.md) Combined Final Reviewer) covering both code quality and material spec drift in a single pass.
- **Large or high-risk branches:** Run **one parallel review council**:
  1. **Reviewer A — Whole-branch code & quality review** ([prompts.md](prompts.md) Final Reviewer): correctness, security, edge cases, architecture, minimalism, and deferred minors.
  2. **Reviewer B — Drift Goldfish** ([prompts.md](prompts.md) Drift Goldfish): fresh-context check of spec vs. code for **material missing user-facing behavior or broken contracts** (ignoring wording differences, internal naming, and speculative edge cases).

Triage all findings together in one pass:

- **Drop noise & clarify spec:** Reject synthetic/out-of-scope items. Where code matches spec intent but spec wording misled the reviewer, tighten the spec wording and ledger `Drift: Ruling: <item> — wording clarified`.
- **Small/localized fixes:** Land them directly in the controller or in **one consolidated fix pass** (not separate task branches + mergers).
- **Large gaps or scope changes:** If drift or a user spec amendment would require **more than 2 new slices** or a major architectural expansion on an already-substantial branch, **stop and ask the user** whether to ship what's done now and move the new scope to a follow-up PR.
- **Scoped re-check (optional, max 1):** Only re-review the fix diff if the consolidated fix pass touched risky logic. Never run a second full-spec drift audit.

## Step 5: Verify & Finish

1. **Scoped final verification pass.** On the final `egm/<feature>` tip (if not already green from the Step 4 overlap, or re-running only checks affected by Step 4 fixes), run **affected/changed tests** plus the repo's **mandatory static checks** (repo lint, typecheck, format check, and triggered arch/contract checks). Defer full-repo test suites and full production builds to CI once the PR opens unless required locally or shared core infrastructure changed.
2. **Baseline eval (if in spec, once).** If the spec defines an eval or benchmark, run it once to verify wiring and capture baseline results. If prompts or eval scores need iterative tuning, stop here and propose a separate follow-up task/hillclimb rather than looping prompt edits inside this workflow.
3. **UI visual evidence (once).** If the branch includes UI changes, follow `ui-visual-evidence` once on the final build (reuse the local backend when backend code didn't change; use screenshots for static UI changes and video only for interaction/animation changes).
4. **Final report.** Summarize:
   - What was delivered and verified (exact commands and pass counts; note what is deferred to CI)
   - **Rulings made** (from `progress.md`, with cost if wrong)
   - **Deferred minors** and any spec/ADR amendments
   - Any larger drift, prompt/eval tuning, or follow-up scope split into a separate task/PR
5. **Next step.** Ask one question: open a PR from `egm/<feature>` (ready for review unless draft requested), merge locally into the base branch, keep as is, or discard (requires second confirmation). Never cite untracked local spec/plan/workspace paths in a PR body or Linear issue — summarize scope inline. After the user answers, delete `<workspace>` and any leftover worktrees.
