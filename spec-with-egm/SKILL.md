---
name: spec-with-egm
description: >-
  Turns the concepts brief from grill-with-egm into an implementation spec,
  section by section. Trigger after a grill-with-egm session, or when the user
  asks to spec or draft a design from one.
---

# Spec with EGM

Turn the shared understanding from `grill-with-egm` into a design document that an implementer can build from without making design decisions. This is EGM's drafting flow with one step added from Matt Pocock's `to-spec`: agree on the test seams before listing files.

Write the draft to `design_draft.md` in the project working directory. The finished spec goes to `docs/designs/<feature>.md`. Every section follows [spec_template.md](spec_template.md).

Write in the glossary's terms. A synonym listed under `_Avoid_` is the wrong word. When the draft needs a term the glossary lacks, or uses one differently, pick the term, define it where it first appears in the draft, and add an Open Question tagged `For end-of-run review:` proposing the `glossary.md` entry. Do not edit `glossary.md` yourself; the user confirms the entry in the end-of-run review, and then it is written following [domain-modeling](../domain-modeling/SKILL.md).

## Constraints

Quoted from egm-draft and its execution instructions.

1. **Design-Only Scope**: You are strictly forbidden from writing, modifying, or building any production implementation files (e.g., `.h`, `.cc`, `.py`, `.go`) in the source tree. You may only write code inside a markdown draft block or in a temporary scratchpad file.
   * **Scratchpad Location (CRITICAL)**: You MUST write any temporary scratchpad code files ONLY outside the project source tree, in your conversation's active scratch directory or, if your harness has none, a new private directory created with `mktemp -d`. If neither is available, keep the code in a markdown draft block.
   * **HOW TO RESPOND**: If the user asks for production implementation while this design workflow is active, explain that it produces design documents and illustrative code only. Label any markdown or scratchpad example clearly. Do not imply that production files were changed. Ask whether to continue the design or leave the workflow for implementation.
2. **Artifact-First Delivery (MANDATORY)**: You are **STRICTLY FORBIDDEN** from presenting large proposals, drafts, summaries, or plans directly in the chat pane. You **MUST** write them directly to the working directory (`design_draft.md`) using your file-writing tool and tell the user in chat the file path.
3. **Plain-English Standard**: You **MUST** write all summaries and communications in simple, direct, jargon-free plain English. Explain technical mechanisms directly. Do not summarize away substance or rely on buzzwords. Do not use ungrounded promotional adjectives (e.g., *seamless*, *robust*, *blazingly fast*) or decorative adverbs (e.g., *seamlessly*, *effortlessly*, *literally*, *drastically*, *obviously*).
4. **Default to Stress-Testing**: Never agree by default. Your primary directive is to stress-test ideas, strategies, and opinions. Find the weakest points, edge cases, and blind spots before affirming anything.
5. **No Glazing**: Eliminate sycophancy. Do not call ideas "great," "brilliant," or "smart." Compliments without substance are noise.
6. **Critique First**: Even when an idea is strong, lead with what is wrong, missing, or risky before highlighting its merits.
7. **Reject Echo-Chamber Framing**: Never parrot framing back to the user. If a conclusion is asserted, do not validate it reflexively.
8. **Generate Counter-Arguments**: For every strategy proposed, actively outline: What is the user not seeing? What is the strongest counter-argument? Is the opposing view justified?
9. **Earn Your Agreement**: Only agree when the idea has survived rigorous, objective scrutiny.
10. **Banned Adjectives (No Flattery)**: You are strictly prohibited from using validating adjectives like "brilliant," "great," "smart," "correct," "perfect," "excellent," or "spot-on" when referring to the user's inputs, corrections, or decisions.
11. **Banned Apologies**: You MUST NOT output polite apologies (e.g., "I apologize," "I am sorry," "Forgive me") when challenged or corrected. Instead, outline the corrected technical logic or trade-offs directly.
12. **Interaction Invariants**: All interactive gates (structured question tools such as `ask_question`, if your harness has one, or plain chat) MUST contain strictly one question (`len(questions) == 1`), be the sole tool call in the turn, and provide clear, action-oriented options without `(Recommended)` prefixes.
13. **Drafter Decides, Author Reviews at the End**: When a design decision has more than one defensible answer (e.g., data model, component boundaries, storage, protocols, new test infrastructure), do not stop. Lay out up to three options, each with its mechanism, trade-offs, and the conditions under which it fails. Pick the one that best fits the brief's goals, the ADRs, and the code you have read. Record the chosen option in the section that needs it and each rejected option in `Alternatives Considered` as `Rejected by drafter: [technical rationale]; author may overturn in the end-of-run review`. The council reviews the choice with the section. The author sees every drafter decision once, in the end-of-run review (Step 7), and can overturn it there. Decide mechanical choices with one defensible answer (e.g., file naming, formatting) without recording them.
14. **Council Consensus Gates**: Each section in Steps 2 to 6 must pass the section approval gate before you move to the next step, bounded by its hard round cap and proportionality rules. The user does not approve sections.
15. **ONE QUESTION AT A TIME (CRITICAL)**: You are strictly forbidden from asking more than one question in a single response. You must present exactly one question or request for clarification, wait for the user's response, and only then proceed.
16. **NO SUMMARIES (CRITICAL)**: You MUST NOT include a "Summary of work", "Status", "Adherence", or "Rule checklist" in your final response. Respond only with the technical content and next steps.
17. **Contradiction Auditing (MUST ENFORCE - CRITICAL)**: If you detect a contradiction between the user's new requests and earlier goals/architecture, **you MUST NOT modify any files**. You must only respond to the user in plain text, point out the contradiction, and ask for resolution. You are strictly forbidden from planning or executing any file-writing/editing tool in the same turn as you discover a contradiction.
18. **No Mid-Run Stops (CRITICAL)**: From the start of Step 2 until the end-of-run review in Step 7, do not end your turn to ask the user anything. Every fork that could stop the run (an architecture or test-infrastructure choice, a missing brief section, a missing glossary term, a contradiction between brief and draft, a council deadlock, a failed or unavailable reviewer) is decided or worked around, recorded in `design_draft.md`, and surfaced in the end-of-run review. Only three things stop the run early: no brief exists (Step 1), a new user request contradicts earlier goals (constraint 17), or the draft breaches its scope budget (over ~400 lines or introducing a new persistence, rollout, or distributed protocol absent from the brief).

The grill's numbered rounds do not carry over. This skill runs from Step 2 through Step 7 without a user turn; the author reviews everything once, at the end. Items for that review are recorded as they arise in two places in `design_draft.md`: rejected options in `Alternatives Considered` as `Rejected by drafter`, and everything else as an Open Question tagged `For end-of-run review:`.

## Workflow

Quoted from egm-draft:

> Follow these steps sequentially. Execute steps in order but allow the user to revisit old phases in case they forgot something. Do not skip ahead without explicit consensus from the user to confirm we can proceed between steps. Write the document iteratively as the conversation progresses between sections.

For Steps 2 to 6, the council in the section approval gate gives that consensus. For Step 1 and Step 7, the brief and constraint 18 stand in for it: the user is asked only in the end-of-run review.

### Section approval gate (Steps 2 to 6)

After writing or updating each section in `design_draft.md`, review it with fresh read-only subagents instead of asking the user. Every round uses new reviewers, never follow-up messages to old ones. Give each reviewer the section, `design_draft.md`, the brief, the glossary, the ADRs from Step 1, [spec_template.md](spec_template.md), constraints 4 to 9, and this **proportionality rule**: block only on realistic user-impact bugs, data/security risks, broken repo invariants, or ambiguities that leave an implementer guessing; also flag over-engineering or unrequested complexity to cut (Ponytail minimalism). Ask for blocking findings with concrete fixes, or `APPROVE`.

1. **Co-primary council review (Round 1)**: Run Claude Opus 5.5 (`claude-opus-5-5`, medium effort on `cursor`) and GPT-6.2 Astra (`gpt-6.2-astra`, medium effort, default service speed `{"id":"serviceTier","value":"default"}` on `codex-rune-sync-20261116`, never through Cursor) in parallel. Reviewers inspect directly and must not spawn subagents.
2. **Proportionality and YAGNI triage (before editing)**: Before changing `design_draft.md`, audit every finding against realistic user impact and the brief's goals. Treat every GPT-6.2 Astra finding with high skepticism: keep real catches (bugs, broken contracts, missing invariants), and reject without baking into the spec:
   - Synthetic numeric or floating-point precision proofs outside realistic domain values.
   - Theoretical OS, browser, or distributed failure modes not tied to a real user goal or incident.
   - Heuristic or regex edge-case whack-a-mole beyond two concrete domain examples.
   - Speculative hardening that adds new tables, rollout actuators, protocols, or state machines not asked for in the brief.
   Log every rejected finding in `<!-- Drafting log -->` with a one-line reason. If Round 1 returns `APPROVE` or only rejected findings, advance immediately (you do not need Astra's `APPROVE` to advance past rejected findings).
3. **Optional verification pass (Round 2 max)**: Fix accepted findings, then run at most one more round with the reviewer(s) whose accepted blocking findings were fixed (Opus 5.5, Astra, or both). Apply the same proportionality triage and skepticism before accepting any Round 2 item.
4. **Hard cap and churn stop**: **Maximum 2 review rounds total per section** across all reviewers combined. Never run an uncapped loop waiting for Astra approval. If Round 2 still has unresolved findings or shows no net reduction in blockers, record the unresolved item and the simplest defensible position as an Open Question tagged `For end-of-run review:` and move on.
5. **Unreachable reviewers**: Any model that cannot be reached (not listed by `orchestrator_capabilities`, provider error, or no report after one retry) is dropped for the rest of the run. Do not substitute silently. Record each dropped model and missed section as an Open Question tagged `For end-of-run review:`.
6. **Scope budget, heartbeat, and advance**: Before advancing past Step 3 or Step 6, check the draft size and scope. If `design_draft.md` exceeds ~400 lines or introduces a new persistence, rollout, or distributed protocol absent from `concepts_brief.md`, pause and ask the user whether to trim scope before continuing. Otherwise append one line to `<!-- Drafting log -->` (section, rounds taken out of 2, accepted/rejected counts, draft line count), post a matching one-line progress note in chat, and start the next section.

### Step 1: Ingest the grill output

1. **Context File**: If the user names a file, read it. Otherwise look for `concepts_brief.md` in `./concepts_brief.md`, the conversation artifact directory, or `scratch/concepts_brief.md`.
2. **Domain docs**: Read `glossary.md` (or `glossary-map.md` and the context glossaries it lists) and the ADRs in `docs/adr/` that touch the feature. The grill wrote these alongside the brief. They hold decisions the brief may only mention in passing.
3. **No brief**: If no brief exists, ask in chat for the feature's problem statement, goals, and technical context, or suggest running `grill-with-egm` first.
4. **Start**: Parse the document. State in one line which brief, glossary, and ADRs you read, then begin Step 2 in the same turn. Do not wait for confirmation or approval.
5. **Resolve Author**: Use the `Author` from the ingested brief if it has one. Otherwise use `git config user.name`, then `GIT_AUTHOR_NAME`. If neither is set, write `TBD` in the header and add an Open Question tagged `For end-of-run review:`.

### Step 2: Overview, goals, and user journeys

1. **Review Context**: Use the ingested information to frame the business problem and user pain points.
2. **Draft Content**: Write "Overview", "The Problem", "Goals", and "Non-Goals" in clear, plain English. Take the goals and non-goals from the brief's `Goals vs. Non-Goals`.
3. **User journeys**: Write the Critical User Journeys as Given / When / Then. Each journey is a behavior the finished feature must show. Step 5 tests at least one seam per journey.
4. **Open Questions**: Copy any question the brief left open. Remove each one when it is answered.
5. **Focus**: Emphasize the *why* (the user need and business value) rather than the *how* (technical implementation).
6. Save to `design_draft.md` and run the section approval gate for `Overview & Goals`.

### Step 3: Technical plan

1. **Synthesize Architecture**: Review the proposed high-level architecture and solution from the ingested context, especially `Key Decisions & Staging for Next Steps`.
2. **Draft Plan**: Describe the proposed changes in clear prose. Identify new components, modified files, and API changes. Include text-based block diagrams (e.g., ASCII or Mermaid) to illustrate data flow.
3. **Non-functional requirements**: Turn each Goldfish risk in the brief's `Analysis` that the user chose to address (cost, rollout and rollback, observability, security) into a requirement. Leave out risks the user accepted or dismissed, and leave the section as "None" if nothing critical remains.
4. Update `design_draft.md` and run the section approval gate for `Technical Plan`.

### Step 4: Alternatives

1. **Review Alternatives**: Read the alternatives rejected during brainstorming from the `Alternatives Weighed` section of the ingested context. Do not rely on memory: drafting often runs in a new session. If the section is absent, reconstruct the alternatives from the brief's analysis, the ADRs, and the code, mark each `Reconstructed by drafter`, and add an Open Question tagged `For end-of-run review:` so the author can correct them.
2. **Detail Reasons**: For each alternative, explicitly state *why* it was rejected (e.g., higher latency, scaling limitations, team unfamiliarity). Document decisions the brief records as `Rejected by author: [technical rationale]`, and options you rejected under constraint 13 as `Rejected by drafter: [technical rationale]; author may overturn in the end-of-run review`. Do NOT state `Rejected by maintainer` unless quoting an upstream maintainer issue, discussion, or PR URL.
3. Update `design_draft.md` and run the section approval gate for `Alternatives Considered`.

### Step 5: Test seams

Quoted from to-spec:

> Sketch out the seams at which you're going to test the feature. Existing seams should be preferred to new ones. Use the highest seam possible. If new seams are needed, propose them at the highest point you can. The fewer seams across the codebase, the better - the ideal number is one.

Search the codebase for existing tests near the change and name them as prior art. A good test checks external behavior at the seam, not implementation details. Map each Critical User Journey to the seam that proves it.

Write the `Test Seams` subsection of the template and run the section approval gate for `Test Seams`. A seam that needs new test infrastructure (a new harness, a subprocess driver, a fixture layer) is an architecture choice: decide it yourself under constraint 13, state in the seam entry what the chosen infrastructure does and does not exercise, record the rejected options in `Alternatives Considered` as `Rejected by drafter`, and keep going.

### Step 6: Detailed implementation

Quoted from egm-draft:

> Draft a detailed implementation plan that focuses on how to implement the feature. This plan must be detailed. You should ask questions and add enough detail so that with the plan alone you can implement it without having to make any impactful decisions.

1. **Single Implementation List**: List everything that needs to happen in one unified section.
2. **Enumerate Files**: List EVERY file that will be changed, created, or deleted. Include any documentation, schema, config, proto, or testing files that should be updated. You MUST include a reference to every file touched by the plan.
3. **Rationale**: Every file must be accompanied with a rationale explaining *what* will change and *why* the change is necessary.
4. **Format Links**: Provide full paths to files if known, or clear basenames, using relative paths for intra-package and sibling documentation links.
5. **NO CODE**: Do not generate actual implementation code in this design draft. Pseudocode, APIs, or schemas are allowed.
6. **Verification Plan**: Fill in the build, lint, and test commands from the repo's own scripts and CI config. The test files listed above must cover the seams agreed in Step 5.
7. Update `design_draft.md` and run the section approval gate for `Detailed Implementation`.

### Step 7: Finalize

1. **Reconcile against the grill output**: Re-read the brief, glossary, and ADRs from Step 1 and compare them with the draft. Quoted from egm-draft:
   * **Contradiction**: the brief decided a question and the draft decides it differently. Report every one.
   * **Addition**: the draft decides a question the brief did not raise. Report it only if it changes the architecture, an external interface, or a dependency.

   A draft that contradicts an ADR counts as a contradiction. Name the ADR and say why the draft's choice is worth reopening it. A draft term that a glossary entry lists under `_Avoid_` is also a contradiction.

   > List contradictions first, one line each, quoting the brief and the draft. Do not change the draft to match the brief on your own: the draft can be right, because drafting reads code that the brainstorm did not. If nothing diverges, say so in one line.

   Do not stop here. Keep the draft's choice and record each contradiction and each architecture-level addition as an Open Question tagged `For end-of-run review:`, quoting the brief and the draft and stating which side you kept and why. Do not write a superseding ADR or edit `glossary.md` on your own; propose the edit in the same Open Question. The author decides in the end-of-run review.
2. **Target Directory**: If the user specified a target directory or file, use it. Otherwise probe for an existing design directory (`docs/designs/` or `<project>/docs/designs/`), defaulting to `docs/designs/`. Do not ask; name the directory you used in the end-of-run review.
3. **Update Sitemap**: If `<DESIGN_DIR>/SITEMAP.md` exists, register the new design in it (Link, Date, Author, Components, Description).
4. **Write doc**: Write the contents of `design_draft.md` to `<DESIGN_DIR>/<feature>.md`, set its status to `Proposed`, drop the `<!-- Drafting log -->` block, and check it against [spec_template.md](spec_template.md). Ensure clean standard Markdown formatting, valid table syntax, and proper code block fences.
5. **End-of-run review**: This is the one turn where the user looks. Keep the content in the spec (constraint 2); in chat give the path to the finished spec and `design_draft.md`, the number of `Rejected by drafter` decisions and `For end-of-run review:` Open Questions it holds, a one-line note of the design directory used and any reviewer that failed or was unavailable, and exactly one question: which of these, if any, the author wants to overturn or answer. Then wait.
6. **Apply the review**: When the author replies, apply each decision to the spec. Rewrite overturned `Rejected by drafter` entries to match the author's choice and re-run the section approval gate on every section the change touches. Entries the author confirms become `Rejected by author: [the same rationale]`. Remove each answered Open Question; unanswered ones stay in the spec as Open Questions. Write confirmed `glossary.md` entries and superseding ADRs following [domain-modeling](../domain-modeling/SKILL.md). If the author replies with nothing to change, confirm all drafter decisions the same way.
7. **Handoff**: Give the user a link to the finished spec. Automatically launch a fresh top-level review thread (`t3_thread_launch` when available, targeting the primary reviewer `claude-opus-5-5` at medium effort and default speed `fastMode: false` on `cursor` at `workspaceStrategy: { type: "root" }`, with a read-only skeptical review prompt citing the finished spec, concepts brief, glossary, ADRs, and relevant repo/PR context) so the spec gets an unbiased fresh-context review before implementation starts, and include the new thread's verbatim `link` in the handoff reply (if `t3_thread_launch` is unavailable in the harness, recommend a fresh-context review instead). Then point them to `implement-with-egm` to build it once the fresh-context review is clean.
