---
name: design-alternatives
description: Explores alternatives to current proposed approach.
---

# Design alternatives

Pick the approach with the best long-term behavior and maintenance cost, not just the first workable patch. Keep comparison proportional (a short note in the plan/commentary—no extra doc, gate, or agents).

## Separate goal from mechanism

- List desired behavior and hard constraints first; separate user requirements, preserved guarantees, agent assumptions, and negotiable preferences. Asking for a minimal change never approves weaker timeouts, security, reliability, or compatibility.
- If the user chose a mechanism, honor it and surface tradeoffs instead of silently redesigning. Never pass an agent-chosen constraint to reviewers as a user requirement.

## Compare real alternatives

- Inspect the execution path and real extension points to locate where unwanted cost/coupling occurs. Consider materially different boundaries (e.g., keeping existing framework machinery while swapping transport/storage/scheduler) and verified official library facilities alongside the simplest existing path. No fake quota alternatives.
- Evaluate each serious candidate on:
  - Responsibilities reused vs taken over by our code.
  - Failure, cancellation, deadlines, shutdown, concurrency, and load behavior.
  - Security boundary invariants (identity, permissions, metadata trust, request isolation).
  - Caller/test/CLI/eval integration and ongoing maintenance + measured runtime cost.
- Briefly state the strongest runner-up, why the winner fits best, and what evidence would flip the choice. Prototype disputed assumptions rather than guessing performance.

## Reconsider when recreating framework behavior

- If a wrapper/adapter starts reimplementing framework responsibilities (e.g., panic recovery, context isolation, lifecycle, response buffering) or a review exposes weaker behavior, pause and revisit alternatives instead of normalizing regressions as "accepted constraints." Stop re-exploring once evidence settles the choice.

## Verification & reporting

- In authorized reviews, give reviewers the goal and hard constraints and mark the chosen mechanism as open to challenge.
- Verify the guarantees that actually separate options under matched conditions (e.g., cooperative cancellation stopping underlying work, not just caller return; test the real requirement rather than an internal implementation detail).
- Report chosen approach, tradeoffs, verification evidence, and remaining gaps.
