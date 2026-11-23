---
name: design-alternatives
description: Explores alternatives to current proposed approach.
---

# Design alternatives

Choose an approach that meets the user's goal with justified maintenance and runtime costs. Do not confuse the first workable implementation with the best supported choice. Keep this review proportional to the decision; a short comparison in the existing plan or commentary is usually enough. It does not require a separate document, approval step, or extra agents.

## Separate the goal from the proposed mechanism

Write the desired behavior and constraints before selecting the implementation. Distinguish explicit user requirements, existing guarantees to preserve, agent assumptions, and negotiable preferences. A user asking for a minimal change has not approved weaker timeouts, security, reliability, or compatibility.

If the user has explicitly chosen a mechanism, honor that scope and explain material tradeoffs. Do not silently replace it with a broader redesign. Never describe an agent-selected constraint as user-approved or carry it into reviewer instructions as the user's requirement.

## Compare real alternatives

Inspect the relevant execution path and supported extension points. Identify where the unwanted cost or dependency actually occurs. Consider materially different approaches at that boundary, including preserving existing machinery while replacing an underlying connection, storage backend, scheduler, or other dependency. Consider an official library facility when available; verify its version and compatibility rather than assuming its name implies equivalent behavior.

Include the simplest existing path when leaving it in place or making a smaller change is credible. Do not invent alternatives to meet a quota, and do not assume a lower-level adapter or standard library is always preferable.

For each serious candidate, account for:

- Existing responsibilities it reuses and responsibilities our code would take over.
- Behavior under failure, cancellation, deadlines, shutdown, concurrency, and resource pressure, where applicable.
- Identity, permissions, metadata trust, and request-state isolation when crossing a security boundary.
- Integration and migration work across actual callers, including tests, CLIs, and evaluation paths.
- Maintenance burden and runtime costs, with measured facts separated from expectations.

Choose based on the behavior and code we must maintain over time, not merely the smallest initial diff. Briefly explain the strongest alternative, why the recommendation wins for this task, and what evidence could change the choice. Inspect or prototype a disputed assumption when a small, authorized check can resolve it; do not claim a performance gain without measurement.

## Reconsider when the design accumulates replacement behavior

If an adapter starts recreating several responsibilities normally supplied by a framework, or a review exposes weaker existing behavior, pause implementation long enough to revisit the relevant alternatives. Fixing each issue locally may leave the original design choice wrong. Do not normalize a regression by documenting it or renaming it an accepted constraint.

Example: removing a backend's network trip can mean calling its HTTP handler directly, or keeping the HTTP client and server and connecting them through memory. The direct call may require response collection, panic recovery, request-context isolation, and server-lifecycle bridges. The memory connection reuses more HTTP behavior but retains encoding and parsing and needs connection/lifecycle integration. Compare these responsibilities against the real requirements; this example is not a universal preference for either approach.

Resolve the new uncertainty, update the recommendation if warranted, and continue. Do not keep restarting design exploration without new evidence.

## Keep review and verification tied to behavior

When a review is already authorized, distinguish checking implementation correctness from challenging the choice of design. Give the reviewer the original goal and hard constraints. Label the selected approach and its assumptions as open to challenge. More reviewers given the same assumed answer are not a substitute for comparing alternatives. This skill does not itself authorize delegation or external actions.

Verify the guarantees that distinguish the options using checks appropriate to the change. Compare old and new behavior under matched conditions when claiming parity. For timeouts, distinguish a cooperative handler from one that ignores cancellation, and distinguish the caller returning from the underlying work actually stopping. Test the user's requirement, such as no real network connection, rather than unnecessarily requiring an implementation detail, such as no listener object.

Report the chosen approach, material tradeoffs, verification evidence, and remaining limitations. Separate a good underlying design from incomplete rollout or missing validation. A passing suite supports the behavior it exercised; it does not establish that no better design exists.
