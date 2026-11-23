---
name: hillclimb-design
description: Aligns users with user on hillclimb direction. Must apply before every hillclimb. 
---

# Hill climb design

A hill climb burns hours of agent time and real API spend. Most of that waste comes from decisions nobody made out loud: a clock that wasn't pinned, a baseline rerun three times, a case list that shrank mid-climb, a runner that died with the agent's shell. This skill makes every one of those decisions explicit, gets the user's sign-off, and proves the setup works on a few cases before the expensive run.

No paid full-suite run starts until the user has approved the design file and the preflight has passed. Before asking for design approval, share the exact version for review with a clickable Markdown link to its absolute path, such as `[Review the design](/tmp/saga-hillclimb/DESIGN.md)`. If the approval prompt cannot render links, send the link in an accompanying message before opening the prompt. Share the updated link before requesting approval of a revised design.

## How to run the conversation

1. Investigate before asking. Read the eval corpus, runner, judge, previous run directories, state files and dashboard config. Each question should come with a proposed answer and the evidence behind it.
2. Go one section at a time, in the order below. Ask only what you couldn't settle from evidence. Use AskQuestion when available, otherwise short numbered questions.
3. Write each answer into the design file as it's decided (template in [design-template.md](design-template.md)). Keep it in the run root, for example `/tmp/<project>-hillclimb-<date>/DESIGN.md`.
4. Mark each decision as one of: user-decided, agent-proposed and approved, or open. Never present an agent assumption as the user's choice.
5. Push back. If an answer will waste compute or invalidate comparisons, say so plainly with the cost, then accept the user's call.

## Decisions to walk through

### 1. Goal and what may change

- The objective in one sentence: which score, on which cases. Add a secondary goal only if the user wants one, such as a shorter prompt at equal score.
- What each lane may change: prompt and tool descriptions, the method's implementation, RPC response shapes, and so on. Also what is off limits, such as eval cases, the judge, or other lanes' code.
- Leave the method to the coding agent. Don't write loop rules like "rerun every flip 3 times" or "pair each candidate with a control" unless the user asks for them. They shape how the agent works and usually double the compute.

### 2. Eval scope

- Corpus revision, the full case list, and domain coverage.
- Which cases are scored, held, placeholder or fixture-only, with a reason for each non-scored case. The user approves every hold. Show the list; don't summarize it.
- Duplicate cases that re-record the same question, and whether to report a distinct-question score.
- Known oracle disputes: record them, keep the case scored, never tune toward a disputed reference.
- Tuning versus validation. If there's no held-out set, agree now that results are exploratory.
- Once frozen, nobody drops, holds, adds or edits cases without the user.

### 3. Grading

- Judge model, reasoning setting, and how a case passes.
- Spot-check the judge on two or three known passes and failures before trusting it.

### 4. Frozen conditions

- Agent model and reasoning setting, judge model, source revision, database snapshot, eval clock, concurrency.
- Audit every source of nondeterminism or drift, not just the prompt date. Grep the code paths the eval exercises for wall-clock reads (`time.Now()`, `Date.now()`), relative time windows, caches, random IDs, and live external services. A prompt-level date pin does not pin a backend that calls `time.Now()`.
- Decide what happens when a condition must change mid-climb: rerun only the cases the change affects, and label the comparison.

### 5. Baselines

- One baseline per comparison, named explicitly. If two lanes compare against the same thing (for example "eager" and "flat"), it's one baseline run once, shared by both lanes.
- Reuse existing graded results whenever conditions match. List the run directories and check their case IDs against the frozen scope.
- Never rerun the current best. Candidates are compared against its stored results.

### 6. Lanes and isolation

- One lane per variant, each with its own worktree, branch and run directory.
- Who owns which uncommitted files. No lane edits another lane's checkout or the user's working tree unless the user assigns it.

### 7. Compute and cost

- Record per-lane and aggregate case concurrency and API request limits separately. Read the local calibration from AGENTS.md. Apply the measured allocation to mini sweeps as well as full runs, up to the number of runnable cases. Start uncalibrated setups at the local starting allocation and scale on measured headroom.
- If lanes share an API key, use a shared request gate and record each lane's allocation. Trace the actual launcher and runner through case scheduling, request admission, spend reservations, and downstream services. Resolve serial loops, compiled caps, and stale gate state before paying for a sweep. Keep comparison arms on matched settings and record any revised configuration separately from earlier results.
- Cost tracking that covers agent, judge, postprocessors and cache writes, plus any per-call tool fees. Disclose missing usage instead of presenting a partial total.
- Spend ceiling, or none. Ask; don't assume.

### 8. Runner recovery

- Runners must survive the agent's turn ending: run them detached (`setsid`, `nohup`, or `launchctl submit`), not in the agent's shell.
- Runners must resume: skip cases that already have a graded result.
- Agree on the interruption policy now. The default is to resume unfinished cases and never rerun completed ones unless a frozen condition changed. "Restart everything" throws away finished work, so treat it as a deliberate choice.

### 9. Observability

- Where results show up for the user, such as a dashboard and how it discovers runs (directory layout, naming, `--label`, state file paths).
- The per-lane state file that lets someone else resume: source, score, cost and decision for each run.

### 10. Coding agents and reporting

- Provider, model and effort for each lane thread.
- What the user wants reported and when: score on the full scope with passed/attempted counts, distinct-question score, full cost per run, and the reason for each kept or reverted change.
- The stop condition: a target score, a spend ceiling, or "until I stop it".

## Execute

Once you agree with the user, contiuously iterate to make the proposed metric go up. After getting subpar metrics, deep dive into the root cause of the failures and think about the types of solutions that can resolve those failures. Future iterations in the hillclimb should seek to tackle these root cause problems instead of monkey patching. Often, instead of starting another round to fix all errors of the previous round, it is useful to run mini-hillclimbs where you focus on tackling a specific common error modality with a limit evaluation scope. You do not need to confirm the design of these mini-hillclimbs with the user. 
