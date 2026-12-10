---
name: grill-with-egm
description: >-
  Used to plan large features. Trigger if the user says grill.
---

# Grill with EGM

Run an interview to gain shared understanding. Test that understanding with goldfish reviewers.

Update `glossary.md`, ADRs, and `concepts_brief.md` in the project working directory.

The design tree below is the relationship graph of decisions. Keep it current while you ask. Domain modeling runs in the same rounds. Goldfish reviews start only after approval. Read [goldfish.md](goldfish.md) at approval, not before.

## Interview

Interview the user relentlessly until you reach a shared understanding. Map this as a **design tree**: every decision branches into the decisions that hang off it. Do not use question asking tools. 

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet. Ask the whole frontier in one round: number each question and give your recommended answer. Then wait for the user's answers before the next round.

Format a round like so:

```
❓ **Q1** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>

---

❓ **Q2** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>
```

Word each question so "yes" accepts your recommended answer.

Each round the user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a _later_ round, not this one.

Finding _facts_ is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, etc.), dispatch a sub-agent with a fresh context window to find it; don't ask the user for anything you could look up yourself. Don't block on it: a running exploration is an unsettled prerequisite, so only the questions downstream of it wait for the sub-agent to report; ask the rest of the frontier now. The _decisions_ are the user's: put each to them and wait.

The session is done when the frontier is empty: every branch of the design tree visited, nothing left silently assumed. Do not act on it until the user confirms you have reached a shared understanding.

Those fact-finding subagents are lookups. They are not Goldfish reviews.

## Domain model

Read [domain-modeling](../domain-modeling/SKILL.md) before the first round and follow it for the whole interview. Its challenges to terms and its edge-case scenarios go into the same numbered rounds as the design questions.

## Approval

The grilling close is the approval. When the frontier is empty, ask the user to confirm you share an understanding, and wait.

That confirmation starts the review. Carry it forward as `AnchoredFeatureHypothesis`. That text is the two or three sentence anchor, plus the decisions the design tree settled.

Resolve the brief's `Author` from `git config user.name`, then `GIT_AUTHOR_NAME`; if neither is set, ask in chat.

## Goldfish review

Follow these constraints during review and gates:

1. **Artifact-First Delivery (MANDATORY):** Never dump large proposals, drafts, or briefs in chat. Write/update `./concepts_brief.md` (or your harness's artifact directory) and share a link in chat.
2. **Parallel Goldfish Reviews:** Launch all active Goldfish lenses simultaneously in fresh contexts to prevent sequential bias.
3. **Plain-English Standard:** Write directly and without jargon, buzzwords, ungrounded promotional adjectives (*seamless*, *robust*, *blazingly fast*), or decorative adverbs (*seamlessly*, *effortlessly*, *literally*, *drastically*, *obviously*).
4. **Skeptical Critique First (No Glazing or Apologies):** Never agree by default or parrot user framing. Lead with weaknesses, edge cases, blind spots, and the strongest counter-argument; agree only after scrutiny. Never use flattery (*brilliant*, *great*, *smart*, *correct*, *perfect*, *excellent*, *spot-on*) or polite apologies (*I apologize*, *I am sorry*, *Forgive me*) — state corrected logic and trade-offs directly.
5. **Interaction Invariants:** Interactive gates (`ask_question` if available, else plain chat) must ask strictly one question (`len(questions) == 1`), be the sole tool call in the turn, and omit `(Recommended)` prefixes.

The default lenses (4 total, keeping brainstorms focused and preventing scope inflation) plus 3 opt-in infra lenses, adapted from egm-brainstorm:

| Lens / Persona | Default? | Core Objective | Key Questions Challenged |
| --- | --- | --- | --- |
| **Contrarian / YAGNI** | **Yes (weighted highest)** | Code & complexity minimization | *Why does this feature need to exist? Can an existing library, codebase utility, API, or simpler cut solve 90% of this problem without writing new code?* |
| **Cost, Quota & Token Economics** | **Yes** | Infrastructure & budget scaling | *What is the peak QPS, memory footprint, database query load, or LLM token budget? Will this hit quota ceilings at scale?* |
| **UX & Developer Ergonomics** | **Yes** | Usability & cognitive overhead | *Is the API/CLI intuitive? Does it match ecosystem conventions? Are error messages actionable, or does it add developer friction?* |
| **Implementation Readiness & Compatibility** | **Yes** | Practical buildability & compatibility | *Are interfaces clear enough to build cleanly without breaking existing clients or stored data?* |
| **Observability & SRE Debuggability** | Opt-in (infra/services) | Telemetry & operational visibility | *Are key operations traceable via distributed tracing? How will oncall engineers triage an incident?* |
| **Long-Term Tech Debt & Maintenance** | Opt-in (large/core changes) | Future maintainability | *Does this introduce tightly coupled dependencies or brittle state machines?* |
| **Inventive Catalyst** | Opt-in (hard trade-offs) | Contradiction elimination | *Is the design accepting an avoidable fundamental trade-off?* |

Run the 4 default lenses (`egm-zoom-out`, `egm-design`, `egm-comprehension`, `egm-implementation-readiness`) from [goldfish.md](goldfish.md) unless the feature introduces new stateful infrastructure, migrations, or cross-service protocols, in which case add the relevant opt-in lenses (`egm-codebase-details`, `egm-structural`, `egm-inventive-catalyst`).

A Goldfish runs in a fresh context with no conversation history. Pass the prompt verbatim and wait for the report. If your harness has no subagent tool, stop and tell the user: a review in the same context is not a Goldfish review.

Dispatch the active Goldfish brainstormers in fresh contexts using your harness's subagent tool and the review council configured in `AGENTS.md`. Split the default lenses across your configured review council models (for example, `Contrarian / YAGNI` and `UX` on one reviewer model, and `Cost` and `Implementation Readiness` on another, or across native subagents if only one model is configured), following any effort, speed, and per-model skepticism notes in `AGENTS.md` so speculative hardening does not inflate v1 scope. Launch all active Goldfish lenses in one turn.

Each prompt is the Shared rules, that lens's section from [goldfish.md](goldfish.md), `Mode: BRAINSTORM`, and the anchored hypothesis. Set role titles ending in `-Brainstormer`.

A reviewer that times out, fails, or returns no report did not review. Retry it once. If it fails again, its status is `not run` in `concepts_brief.md`. Never count it as a lens with zero findings.

Then do the synthesizer's brainstorm close yourself. Collect findings from all active Goldfish, deduplicate overlapping points, weight **Contrarian / YAGNI** findings first to cut speculative complexity before accepting new requirements, and compile them into `concepts_brief.md`. Include an explicit **Cut from v1 (YAGNI)** list so `spec-with-egm` treats those cuts as binding non-goals.

The `concepts_brief.md` artifact follows this structure:

```markdown
# [Feature Name]

* **Author:** [Author Name or GitHub Handle]
* **Date:** [YYYY-MM-DD]

## Overview

[High-level summary of the feature, target user, and core value proposition written in plain English.]

## Analysis

[Cohesive analysis found by review lenses written in plain English, covering inventive contradictions, suggested catalog patterns, secondary trade-offs, and the Ideal Final Result.]

## Goals vs. Non-Goals

* **In-Scope Goals:** [Explicitly defined scope items]
* **Out-of-Scope Non-Goals:** [Features intentionally excluded]
* **Cut from v1 (YAGNI):** [Complexity, hardening, or extra mechanisms explicitly deferred from v1 so `spec-with-egm` will not re-introduce them]

## Alternatives Weighed

[Each option rejected during ideation, with the technical reason (e.g. "Rejected by author: <reason>"). Do not attribute a rejection to a maintainer without linking their issue, discussion, or PR. `spec-with-egm` copies
these into Alternatives Considered and has no other source for them.]

## Key Decisions & Staging for Next Steps

[Key decisions resolved during ideation to be carried forward into `spec-with-egm`.]
```

Iteration loop (max 2 brainstorm review rounds unless the user asks for another; never returns to the interview):
1. Notify the user in chat with the `concepts_brief.md` path and highlight 2–3 key Goldfish objections/risks (no chat dumps).
2. Ask how they want to address those objections, update the hypothesis, and re-run the active Goldfish lenses until satisfied.

When the user confirms alignment on the final `concepts_brief.md`, present one single-select gate (sole tool call, no `(Recommended)` prefix):
`"Brainstorming complete. concepts_brief.md is finalized. Select next step:"`
- **Publish concepts_brief.md as RFC for team feedback** → write to `docs/designs/<feature_name>.md`, register in `docs/designs/SITEMAP.md` if it exists, and tell the user `spec-with-egm` can run on it after feedback.
- **Proceed to spec-with-egm (Initialize formal design document)** → confirm `concepts_brief.md` path and point to `spec-with-egm` (which reads `concepts_brief.md`, `glossary.md`, and the ADRs).
- **Continue refining concepts_brief.md in ideation mode** → return to the iteration loop.
- **Conclude brainstorming and keep brief for later** → close gracefully and note `concepts_brief.md` remains saved.