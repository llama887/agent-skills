# Agent skills

Portable personal skills for coding agents. Machine-specific and repo-specific skills stay gitignored on the local machine.

## Required `AGENTS.md` setup

These skills are intentionally harness-agnostic and model-agnostic. They never hardcode specific model IDs, provider names, subagent tool names, or local trace paths. Instead, put your environment's concrete configuration in your global or repo `AGENTS.md` so you can install these skills on any machine or harness without editing them.

Add sections covering the following to your `AGENTS.md`:

### 1. Model routing and subagent dispatch

Required by `grill-with-egm`, `spec-with-egm`, `implement-with-egm`, and `ui-hillclimb`:

- **Subagent dispatch:** How to spawn fresh-context subagents in your harness (and how to discover available providers/models), plus how to launch a fresh top-level review thread if your harness supports it.
- **Role mapping:**
  - **Review council:** One or more reviewer models/providers to run in parallel for brainstorms, spec gates, task/final/drift reviews, and UI hill climbs, along with any effort or service-speed defaults.
  - **Reviewer skepticism notes:** Call out any reviewer model that tends to over-engineer, chase synthetic edge cases, or loop forever so orchestrators triage its findings skeptically and move past rejected findings without waiting for approval.
  - **Mechanical worker:** Fast/cheap model for exploration, small isolated tasks, and merges (plus any regression caveats).
  - **Strong worker:** Capable model for coupled or stateful tasks and fallback fix rounds.
- **Loop and speed defaults:** Default service tier/speed and review round caps.

### 2. Session traces and telemetry

Required by `retro`:

- Where session logs or trace databases live on this machine and the exact read-only command to query them (for example, a CLI wrapper if a background daemon owns a database lock).

### 3. Local workflow defaults (optional)

- **PR defaults:** Whether new PRs should open as ready for review or draft (`implement-with-egm` follows `AGENTS.md`).
- **Visual evidence:** Whether UI changes automatically trigger `ui-visual-evidence`.
- **Domain docs:** Whether `glossary.md` at the repo root is gitignored locally (`domain-modeling`).

### Example `AGENTS.md` snippet

```markdown
## Agent routing and subagents

- **Dispatch:** Discover available models first, then spawn fresh-context subagents via your harness's delegation tool. Launch fresh top-level review threads via your thread-launch tool when available.
- **Review council:** Run `<reviewer-a>` (medium effort, default speed) and `<reviewer-b>` (medium effort, default speed) in parallel for spec, code, and UI reviews. Cap review loops at 2 rounds.
- **Reviewer skepticism:** Treat `<reviewer-b>` findings as unverified hypotheses. Keep real bugs and invariant catches; reject synthetic precision proofs, speculative failure modes, and out-of-scope rewrites with a one-line rationale. Never loop waiting for approval on rejected findings.
- **Workers:** Use `<fast-model>` for exploration, small isolated tasks, and merges. Use `<strong-model>` for coupled/stateful tasks and Round 2 fallback fixes.
- **PR default:** Open PRs ready for review unless asked for draft.

## Session traces (for `retro`)

- Query local session traces with `<your-read-only-query-cmd>` (schema/examples at `<path>`).
```
