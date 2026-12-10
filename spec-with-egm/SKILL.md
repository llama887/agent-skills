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

1. **Design-Only Scope:** Never write, modify, or build production files in the source tree. Keep illustrative code in markdown draft blocks or an external scratchpad (active scratch dir or `mktemp -d`). If asked for production implementation, explain this workflow is design-only, label any example clearly, and ask whether to continue or exit.
2. **Artifact-First Delivery (MANDATORY):** Never dump large drafts or proposals in chat. Write to `design_draft.md` and report its path.
3. **Plain-English Standard:** Write directly without buzzwords, ungrounded promotional adjectives (*seamless*, *robust*, *blazingly fast*), or decorative adverbs (*seamlessly*, *effortlessly*, *literally*, *drastically*, *obviously*).
4. **Skeptical Critique First (No Glazing or Apologies):** Never agree by default or parrot framing. Lead with weaknesses, edge cases, blind spots, and the strongest counter-argument; earn agreement through scrutiny. Never use flattery (*brilliant*, *great*, *smart*, *correct*, *perfect*, *excellent*, *spot-on*) or polite apologies (*I apologize*, *I am sorry*, *Forgive me*) — state corrected logic and trade-offs directly.
5. **Drafter Decides, Author Reviews Once at the End:** Run Steps 2–7 without pausing for user input. When a design decision has multiple defensible options (data model, boundaries, storage, protocols, new test infrastructure), weigh up to 3 options, pick the best fit, record rejected options in `Alternatives Considered` as `Rejected by drafter: [rationale]; author may overturn in the end-of-run review`, and record all other forks (missing brief/glossary items, brief-vs-draft contradictions, council deadlocks, unavailable reviewers) as Open Questions tagged `For end-of-run review:`. Decide trivial mechanical choices silently. Only stop early if: no brief exists (Step 1), a new user request contradicts earlier goals (constraint 7), or the draft breaches its scope budget (~400 lines or a new persistence/rollout/distributed protocol absent from the brief).
6. **Interaction & Response Invariants:** Every interactive turn asks strictly one question (`len(questions) == 1`, sole tool call, no `(Recommended)` prefix). Never include a "Summary of work", "Status", "Adherence", or "Rule checklist" block in final replies.
7. **Contradiction Auditing (CRITICAL):** If a new user request contradicts earlier goals/architecture, modify NO files in that turn — point out the contradiction in plain text and ask for resolution.

## Workflow

Execute Steps 1–7 sequentially; for Steps 2–6, the council section gate provides consensus instead of pausing for the user.

### Section approval gate (Steps 2 to 6)

After writing/updating each section in `design_draft.md`, dispatch fresh read-only subagents using the review council configured in `AGENTS.md` (parallel, configured effort/speed; reviewers never spawn subagents). Give them the section, `design_draft.md`, the brief, glossary, ADRs, [spec_template.md](spec_template.md), constraint 4, and this **proportionality rule**: block only on realistic user-impact bugs, data/security risks, broken repo invariants, or ambiguities that leave an implementer guessing; also flag over-engineering to cut (Ponytail minimalism). Return blocking findings with concrete fixes, or `APPROVE`.

1. **Round 1 + YAGNI triage:** Before editing `design_draft.md`, audit every finding against realistic user impact, the brief's goals, and `AGENTS.md`'s per-model skepticism rules. Keep real catches; reject synthetic precision proofs, theoretical failure modes untied to real goals, regex/heuristic edge-case whack-a-mole beyond two domain examples, and unrequested tables/protocols/state machines. Log rejections in `<!-- Drafting log -->` with a one-line reason. If only `APPROVE` or rejected findings remain, advance immediately without waiting for reviewer re-approval.
2. **Round 2 max (hard cap):** Fix accepted findings and run at most one verification pass with only the reviewer(s) whose accepted blockers were fixed (2 rounds total per section across all reviewers). If Round 2 still has unresolved items or no net reduction in blockers, log the simplest defensible choice as `For end-of-run review:` and move on.
3. **Unreachable reviewers:** After one retry, drop an unavailable council model for the rest of the run (no silent substitution) and log it as `For end-of-run review:`.
4. **Scope budget & heartbeat:** Before advancing past Step 3 or Step 6, if `design_draft.md` exceeds ~400 lines or adds a persistence/rollout/distributed protocol absent from `concepts_brief.md`, pause and ask the user whether to trim scope. Otherwise append one line to `<!-- Drafting log -->` (section, rounds/2, accepted/rejected, line count), post a matching one-line progress note in chat, and continue.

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
3. **Non-functional requirements**: Turn each Goldfish risk in the brief's `Analysis` that the user chose to address (cost, compatibility and migrations, observability, security) into a requirement. Leave out risks the user accepted or dismissed, and leave the section as "None" if nothing critical remains.
4. Update `design_draft.md` and run the section approval gate for `Technical Plan`.

### Step 4: Alternatives

1. **Review Alternatives**: Read the alternatives rejected during brainstorming from the `Alternatives Weighed` section of the ingested context. Do not rely on memory: drafting often runs in a new session. If the section is absent, reconstruct the alternatives from the brief's analysis, the ADRs, and the code, mark each `Reconstructed by drafter`, and add an Open Question tagged `For end-of-run review:` so the author can correct them.
2. **Detail Reasons**: For each alternative, explicitly state *why* it was rejected (e.g., higher latency, scaling limitations, team unfamiliarity). Document decisions the brief records as `Rejected by author: [technical rationale]`, and options you rejected under constraint 5 as `Rejected by drafter: [technical rationale]; author may overturn in the end-of-run review`. Do NOT state `Rejected by maintainer` unless quoting an upstream maintainer issue, discussion, or PR URL.
3. Update `design_draft.md` and run the section approval gate for `Alternatives Considered`.

### Step 5: Test seams

Quoted from to-spec:

> Sketch out the seams at which you're going to test the feature. Existing seams should be preferred to new ones. Use the highest seam possible. If new seams are needed, propose them at the highest point you can. The fewer seams across the codebase, the better - the ideal number is one.

Search the codebase for existing tests near the change and name them as prior art. A good test checks external behavior at the seam, not implementation details. Map each Critical User Journey to the seam that proves it.

Write the `Test Seams` subsection of the template and run the section approval gate for `Test Seams`. A seam that needs new test infrastructure (a new harness, a subprocess driver, a fixture layer) is an architecture choice: decide it yourself under constraint 5, state in the seam entry what the chosen infrastructure does and does not exercise, record the rejected options in `Alternatives Considered` as `Rejected by drafter`, and keep going.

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
7. **Handoff**: Give the user a link to the finished spec. If your harness supports launching a fresh top-level review thread (as configured in `AGENTS.md`), launch one on your configured fresh-review model with a read-only skeptical review prompt citing the finished spec, concepts brief, glossary, ADRs, and relevant repo/PR context so the spec gets an unbiased fresh-context review before implementation starts, and include the new thread link in the handoff reply (if your harness has no thread-launch tool, recommend a fresh-context review instead). Then point them to `implement-with-egm` to build it once the fresh-context review is clean.
