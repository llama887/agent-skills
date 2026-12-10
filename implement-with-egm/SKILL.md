---
name: implement-with-egm
description: >-
  Implements a spec from spec-with-egm with parallel test-first subagents, a
  review gate per task, and a drift loop that runs until the code matches the
  spec. Trigger after spec-with-egm, or when the user asks to implement an EGM
  spec.
---

# Implement with EGM

Build a finished spec from `spec-with-egm` on one **integration branch**. Three sources are combined:

- **Superpowers** gives each task its discipline: a test written and watched failing before any code, a fresh reviewer checking spec compliance and quality, and a capped fix loop.
- **Matt Pocock's implement-spec** runs those tasks in parallel. Each task gets its own worktree and branch, and a merger brings finished work into the integration branch.
- **EGM's drift report** closes the run. A fresh reviewer compares the spec with the code, and the loop repeats until nothing has drifted.

Read [plan_format.md](plan_format.md) at Step 1 and [prompts.md](prompts.md) before the first dispatch.

The spec is the binding authority. The plan is its argument. Use the glossary's terms in briefs, prompts, and commit messages.

## Running rules

Quoted from superpowers:

> **Continuous execution:** Do not pause to check in with your human partner between tasks. Execute all tasks from the plan without stopping.

> **Rulings, not stalls.** Conflicts, ambiguities, plan defects: decide them. The spec is the binding authority, the plan is its argument, and your judgment settles what neither answers. Record every decision in the ledger as `Ruling: <what you decided> — <why> — <what it costs if wrong>`, and keep going.

> Four things stop you, and only these: an irreversible or destructive operation; a security-sensitive action; a side effect outside this worktree that norms say you ask about first (a merge, a push to a shared branch, a publish); and a plan so broken that every path forward is a guess. For those, stop and ask.

The integration branch is local and belongs to this run, so merging task branches into it is not a stop. Merging into `main` or pushing is.

The human gates in this skill are plan approval (Step 1), drift items that need a spec decision (Step 6), and the finish (Step 7). Nothing else waits on the user.

Never fix code yourself in the controller session. Implementers fix, reviewers check, and your context stays free for coordination.

> **Narration and heartbeat:** between tool calls, narrate at most one short line. After every merged wave or every 15 minutes of wall time, post one status line with tasks complete, active round counts, and whether open findings are shrinking or churning.

> **Scope and minimalism (Ponytail):** Build the smallest clean change that satisfies the spec. Do not let reviewers expand task scope or drag tasks into synthetic precision proofs, speculative hardening, or heuristic whack-a-mole. Always re-grade reviewer findings by realistic user impact before launching a fix round.

## Step 1: Plan

1. Read the spec (default: the newest file in `docs/designs/` that `spec-with-egm` wrote, or the path the user gives). Read `glossary.md` (or `glossary-map.md` and the context glossaries it lists) and the ADRs the spec cites.
2. Write the plan following [plan_format.md](plan_format.md): vertical-slice tasks, each with its blocking edges, its interfaces, and RED-GREEN steps. Save it to `docs/plans/YYYY-MM-DD-<feature>.md`.
3. Run the plan's self-review.
4. Show the user the breakdown as a numbered list: title, blocked by, and what each task delivers. Quoted from to-tickets, ask:
   - Does the granularity feel right? (too coarse / too fine)
   - Are the blocking edges correct: does each ticket only depend on tickets that genuinely gate it?
   - Should any tickets be merged or split further?

   Iterate until the user approves. This is the last gate before execution.

## Step 2: Set up

1. **Workspace.** Create `<git-common-dir>/egm-implement/<feature>/`, where `<git-common-dir>` is `git rev-parse --git-common-dir` from the main checkout. Git never commits this directory, and every worktree can reach it. Briefs, reports, review packages, and drift reports live here.
2. **Ledger.** Superpowers, quoted: "Conversation memory does not survive compaction. In real sessions, controllers that lost their place have re-dispatched entire completed task sequences, the single most expensive failure observed." Keep `<workspace>/progress.md` with the first line `# EGM ledger — plan: <plan path> — spec: <spec path>`. If it already exists, tasks with a `Task <N>: complete` line are done. Trust the ledger and `git log` over your memory, and resume at the frontier.
3. **Integration branch.** Create `egm/<feature>` from the current branch. Never start on `main`/`master` without the user's explicit consent.
4. **Pre-flight scan.** Write one ledger row for every pair of tasks that share a file or an interface, and one row per task checking that its tests and code agree. Rule on each conflict. Two tasks that can run at the same time (no blocking path between them) and modify the same file are a conflict. Rule on it by adding a blocking edge.
5. **Exploration (optional).** Quoted from implement-spec: "Use an exploration subagent to conduct any exploration required by the tickets - relevant codebase files or external documentation." It saves notes to `<workspace>/notes/` so implementers can skip exploration.

## Step 3: Run the frontier

The **frontier** is every task whose blockers all have a `complete` ledger line. Dispatch every task on the frontier at once, in the background where the harness allows. Each time a merge lands, recompute the frontier and dispatch what it unblocked.

For each task:

1. **Brief.** Copy the task's full text from the plan into `<workspace>/task-<N>-brief.md`. Never make a subagent read the whole plan.
2. **Worktree.** Record the integration tip as `BASE`. Create the task's worktree and branch from it: `git worktree add <repo-parent>/.<repo>-worktrees/<feature>/task-<N> -b egm/<feature>/task-<N> <BASE>`.
3. **Dispatch the implementer** with the implementer prompt from [prompts.md](prompts.md). It works test first, commits in its worktree, merges the integration tip into its branch, runs the full suite, and writes `<workspace>/task-<N>-report.md`. Record its agent identity for the fix loop.
4. **Handle the report.** On DONE, review. On anything else, quoted from superpowers: "**Never** ignore an escalation or force the same model to retry without changes. If the implementer said it's stuck, something needs to change." Give more context, a stronger model, or split the task, and ledger the ruling.
5. **Review.** Write the review package (`git log --oneline`, `git diff --stat`, and `git diff -U10` for `<merged integration tip>..<task head>`) to `<workspace>/task-<N>-review-<R>.md`. Dispatch the task reviewer(s) using the review council configured in `AGENTS.md` (one reviewer or co-primary reviewers in parallel for key/integration tasks) with the brief, the report, the package, and the plan's Global Constraints copied verbatim. Superpowers, quoted: "Do not pre-judge findings for the reviewer: never instruct a reviewer to ignore or not flag a specific issue."
6. **Triage and fix loop (2 rounds max).** Before launching any fix round, re-grade every reviewer finding by realistic user impact and the task brief's scope, applying any per-model skepticism rules in `AGENTS.md`. Keep real catches, and reject out-of-scope hardening, synthetic numeric precision proofs outside realistic domain values, theoretical failure modes not in the spec, and heuristic/regex edge-case chasing beyond two real examples; ledger rejected items as `Task <N>: rejected (<reason>)`. Minor findings go straight to the ledger as `Task <N>: minor (deferred): <one-liner>`. Only surviving Spec ❌, Critical, or Important findings start a fix round; you never need a reviewer's `APPROVE` to move past rejected findings.
   - **Hard cap: 2 fix rounds per task.** Each round is one fix plus one scoped re-review of the fix diff. Round 1 fixes the surviving findings (preferring the original implementer, or pulling small fixes into a stronger worker if a fast/mechanical worker introduced regressions). Round 2 uses a fresh implementer on your strong worker model from `AGENTS.md` if Round 1 left issues open.
   - **Churn breaker:** If a fix round introduces new Critical/Important regressions or fails to reduce the open finding count, stop looping on that implementer: adjudicate with the smallest safe change or pull the fix onto a stronger model. After round 2, adjudicate each open finding: park it with a ruling, or rule on the smallest change that unblocks dependent tasks. Never run rounds 3 to 5. Ledger each round as `Task <N>: fix round <R>/2 (<X> addressed, <Y> open, <Z> rejected)`.
7. **Merge.** Dispatch the merger prompt from [prompts.md](prompts.md). Run one merger at a time, so merges reach the integration branch in order. The merger merges the task branch, resolves mechanical conflicts, and runs the full suite on the integration branch. A conflict that needs a design decision, or a red suite, comes back as BLOCKED. Send it to the task's implementer as a new fix round.
8. **Complete.** After a green merge, append `Task <N>: complete (commits <base7>..<head7>, review clean | <K> parked, suite <command> → <result>)` and remove the task's worktree.

Pick models by task, quoted from superpowers: "Use the least powerful model that can handle each role to conserve cost and increase speed." Mechanical one- or two-file tasks get a cheap model. Integration work gets a standard model. Reviewers get a mid-tier model at least. **Always specify the model explicitly when dispatching a subagent.**

Waiting, quoted from superpowers: "When you are genuinely idle, wait in bounded stretches (five to ten minutes, where your platform allows), and between stretches post one line of status and reconcile your live children: list them, and chase any that finished without reporting."

## Step 4: Final review

When every task is complete, write the whole-branch package (`git merge-base main egm/<feature>` to the branch tip) and dispatch the final reviewer from [prompts.md](prompts.md) on the most capable model. Give it the spec, the plan's Review Focus, and the ledger's `Ruling:`, `parked`, and `minor (deferred)` lines.

Re-grade each finding by its effect on a person using the software, not by the reviewer's label. Critical and Important findings go to ONE fix subagent in one worktree, followed by one scoped re-review and a merge. Minor findings stay deferred. Rule on every item in the reviewer's "Declined to judge" list and ledger it. There is no second fix wave.

## Step 5: Drift check

Dispatch the drift Goldfish from [prompts.md](prompts.md) in a fresh context. It reads the spec and the integration branch and writes `<workspace>/drift/YYYY-MM-DD-round-<R>.md`. A drift check from this session is not a drift check: the controller agrees with its own rulings.

If the report says "No drift detected" for every section, go to Step 7.

## Step 6: Close the drift

Read each divergence, check it against the code yourself, then sort it:

- **Code falls short of the spec** (missing feature, incomplete model, shortcut where the spec planned real logic) and no ledger ruling covers it. Make it a drift task in the plan, with RED-GREEN steps, and run it through Step 3. Independent drift tasks run in parallel.
- **The Goldfish misread the spec.** The code does what the spec means, but the spec's wording let a fresh reader think otherwise. Tighten the spec's wording without changing its meaning. Add file links where the Goldfish could not find the code, which EGM recommends to make later checks cheaper. Ledger it as `Drift: Ruling: <item> — wording clarified`.
- **The code and spec disagree on purpose.** This covers a ledgered ruling that departed from the spec, architecture that diverged, or work on the branch that the spec never mentions. This is the user's call. Ask one question per turn, with exactly these two options: change the code to match the spec, or amend the spec to match the code. When the user amends the spec, edit it in place and write a superseding ADR if the change reverses one.

Then return to Step 5 with a fresh Goldfish only if concrete missing user-facing behavior was fixed. Cap the drift loop at **2 rounds total** (1 round if only wording clarifications or minor items remain). Apply the same proportionality filter as Step 3 so drift never chases wording nitpicks or speculative hardening. If an item survives round 2, stop sorting it and bring it to the user.

## Step 7: Finish

Superpowers, quoted: "Before you delete anything, collect every ledger line containing `Ruling:` into your final message under 'Rulings I made', in the order you made them, each with what it costs if wrong." Also list every `minor (deferred)` line under "Deferred minors", and every spec amendment the drift loop made.

Verify before you claim anything. Run the full suite, build, and lint on the integration branch tip in this turn, and quote the results. Superpowers, quoted: "NO COMPLETION CLAIMS WITHOUT FRESH VERIFICATION EVIDENCE." If the branch includes any visual or UI changes, follow the `ui-visual-evidence` skill to capture and embed real browser screenshots and paced, labeled video before finishing.

Then ask one question: open a PR from the integration branch (ready for review unless the user asks for draft), merge it into the base branch locally, keep the branch as is, or discard it. Discarding needs a second confirmation. After the user answers, remove any remaining task worktrees and delete the workspace. The git history and the spec are the record.
