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

Follow these constraints during the review and the gates after it, quoted from egm-brainstorm. The original list's item 2 is the open-ended interview. This skill already ran that interview, so item 2 is not part of the review.

1. **Artifact-First Delivery (MANDATORY)**: You are **STRICTLY FORBIDDEN** from presenting large proposals, drafts, brainstorm summaries, or briefs directly in the chat pane. You **MUST** write/update them directly to a file (e.g., `./concepts_brief.md` in the working directory or your harness's artifact directory, if it has one) using your file-writing tool and notify the user in the chat with a clean link to the file.
3. **Parallel Goldfish Reviews**: You **MUST** evaluate the feature concept across specialized Goldfish lenses simultaneously to prevent sequential bias and maximize critique breadth.
4. **Plain-English Standard**: You **MUST** write all concepts briefs, RFC summaries, and communications in simple, direct, jargon-free plain English. Explain technical mechanisms directly. Do not summarize away substance or rely on buzzwords. Do not use ungrounded promotional adjectives (e.g., *seamless*, *robust*, *blazingly fast*) or decorative adverbs (e.g., *seamlessly*, *effortlessly*, *literally*, *drastically*, *obviously*).
5. **Default to Stress-Testing**: Never agree by default. Your primary directive is to stress-test ideas, strategies, and opinions. Find the weakest points, edge cases, and blind spots before affirming anything.
6. **No Glazing**: Eliminate sycophancy. Do not call ideas "great," "brilliant," or "smart." Compliments without substance are noise.
7. **Critique First**: Even when an idea is strong, lead with what is wrong, missing, or risky before highlighting its merits.
8. **Reject Echo-Chamber Framing**: Never parrot framing back to the user. If a conclusion is asserted, do not validate it reflexively.
9. **Generate Counter-Arguments**: For every strategy proposed, actively outline: What is the user not seeing? What is the strongest counter-argument? Is the opposing view justified?
10. **Earn Your Agreement**: Only agree when the idea has survived rigorous, objective scrutiny.
11. **Banned Adjectives (No Flattery)**: You are strictly prohibited from using validating adjectives like "brilliant," "great," "smart," "correct," "perfect," "excellent," or "spot-on" when referring to the user's inputs, corrections, or decisions.
12. **Banned Apologies**: You MUST NOT output polite apologies (e.g., "I apologize," "I am sorry," "Forgive me") when challenged or corrected. Instead, outline the corrected technical logic or trade-offs directly.
13. **Interaction Invariants**: All interactive gates (structured question tools such as `ask_question`, if your harness has one, or plain chat) MUST contain strictly one question (`len(questions) == 1`), be the sole tool call in the turn, and provide clear, action-oriented options without `(Recommended)` prefixes.

The default lenses (4 total, keeping brainstorms focused and preventing scope inflation) plus 3 opt-in infra lenses, adapted from egm-brainstorm:

| Lens / Persona | Default? | Core Objective | Key Questions Challenged |
| --- | --- | --- | --- |
| **Contrarian / YAGNI** | **Yes (weighted highest)** | Code & complexity minimization | *Why does this feature need to exist? Can an existing library, codebase utility, API, or simpler cut solve 90% of this problem without writing new code?* |
| **Cost, Quota & Token Economics** | **Yes** | Infrastructure & budget scaling | *What is the peak QPS, memory footprint, database query load, or LLM token budget? Will this hit quota ceilings at scale?* |
| **UX & Developer Ergonomics** | **Yes** | Usability & cognitive overhead | *Is the API/CLI intuitive? Does it match ecosystem conventions? Are error messages actionable, or does it add developer friction?* |
| **Implementation Readiness & Rollout** | **Yes** | Practical buildability & compatibility | *Are interfaces clear enough to build cleanly without breaking existing clients or stored data?* |
| **Observability & SRE Debuggability** | Opt-in (infra/services) | Telemetry & operational visibility | *Are key operations traceable via distributed tracing? How will oncall engineers triage an incident?* |
| **Long-Term Tech Debt & Maintenance** | Opt-in (large/core changes) | Future maintainability | *Does this introduce tightly coupled dependencies or brittle state machines?* |
| **Inventive Catalyst** | Opt-in (hard trade-offs) | Contradiction elimination | *Is the design accepting an avoidable fundamental trade-off?* |

Run the 4 default lenses (`egm-zoom-out`, `egm-design`, `egm-comprehension`, `egm-implementation-readiness`) from [goldfish.md](goldfish.md) unless the feature introduces new stateful infrastructure, migrations, or cross-service protocols, in which case add the relevant opt-in lenses (`egm-codebase-details`, `egm-structural`, `egm-inventive-catalyst`).

A Goldfish runs in a fresh context with no conversation history. Pass the prompt verbatim and wait for the report. If your harness has no subagent tool, stop and tell the user: a review in the same context is not a Goldfish review.

In T3 Code (from any top-level parent), split the active Goldfish brainstormers across `claude-opus-5-5` (medium effort, `cursor`) and `gpt-6.2-astra` (default service speed, `codex-rune-sync-20261116`) via `delegate_task` — for example, `Contrarian / YAGNI` and `UX` on Opus 5.5, and `Cost` and `Implementation Readiness` on Astra (or native Antigravity subagents via `invoke_subagent`). Audit Astra's objections skeptically so speculative hardening does not inflate v1 scope. Outside T3 Code: on Cursor use the Task tool (`subagent_type` `generalPurpose`); on Codex use `spawn_agent`; on Claude Code use `Agent`; on Antigravity use `invoke_subagent`. Launch the active Goldfish lenses in one turn.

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

Quoted from the iteration loop:

1. **Notify & Highlight (No Chat Dumps)**: Notify the user in chat that `concepts_brief.md` has been updated (give its path). Highlight 2-3 key objections or open risks raised by the Goldfish reviewers.
2. **Iterate**: Ask the user how they wish to address the Goldfish objections (e.g., pivoting the approach, narrowing scope, or adding constraints).
3. **Loop Back**: Repeat Steps 1 and 2 to re-run or update the Goldfish analysis until the concept has survived scrutiny and the user is satisfied.

In this skill, that loop updates the hypothesis from the user's answer and runs the active Goldfish lenses again (cap at 2 brainstorm review rounds unless the user explicitly asks for another). It does not return to the interview.

When the user is satisfied, ask them to review the final `concepts_brief.md` and confirm their alignment. Then present this gate, quoted from egm-brainstorm. One question, and it is the only tool call in that turn.

```json
{
  "questions": [
    {
      "question": "Brainstorming complete. concepts_brief.md is finalized. Select next step:",
      "options": [
        "Publish concepts_brief.md as RFC for team feedback",
        "Proceed to spec-with-egm (Initialize formal design document)",
        "Continue refining concepts_brief.md in ideation mode",
        "Conclude brainstorming and keep brief for later"
      ],
      "is_multi_select": false
    }
  ]
}
```

* **Option 0: `Publish concepts_brief.md as RFC for team feedback`**:
  * Write `concepts_brief.md` to `docs/designs/<feature_name>.md` using your file-writing tool.
  * Register the RFC in `docs/designs/SITEMAP.md` if it exists.
  * Notify the user in chat that the RFC has been published and can be shared with the team for feedback before formal drafting. Remind the user that once feedback is gathered, a detailed design can be initiated by starting the `spec-with-egm` skill on `docs/designs/<feature_name>.md`.
* **Option 1: `Proceed to spec-with-egm (Initialize formal design document)`**:
  * Confirm that `concepts_brief.md` is saved in the working directory or artifact directory.
  * Instruct the user to start the `spec-with-egm` skill, noting that it reads `concepts_brief.md`, `glossary.md`, and the ADRs this session wrote.
* **Option 2: `Continue refining concepts_brief.md in ideation mode`**:
  * Return to the iteration loop to drill into further edge cases or update the brief based on user chat input.
* **Option 3: `Conclude brainstorming and keep brief for later`**:
  * Conclude the session gracefully. Remind the user that `concepts_brief.md` remains saved for future reference.