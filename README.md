# Agent skills

Portable personal skills for coding agents. Machine-specific and repo-specific skills stay gitignored locally.

## Required `AGENTS.md` setup

These skills stay harness- and model-agnostic: never hardcode model IDs, provider names, subagent tool names, or local trace paths here. Configure your environment in global or repo `AGENTS.md`:

1. **Model routing & subagents** (`grill-with-egm`, `spec-with-egm`, `implement-with-egm`, `ui-hillclimb`):
   - Subagent dispatch tool (plus fresh top-level review-thread launcher if supported).
   - **Review council:** parallel reviewer models, effort, default speed, round caps, and per-model skepticism notes (so over-engineering/synthetic-edge-case findings are rejected cleanly without approval loops).
   - **Workers:** fast/mechanical worker (exploration, isolated tasks, merges) vs strong worker (coupled/stateful tasks, fallback fixes).
2. **Session traces** (`retro`): trace log/DB location and read-only query command.
3. **Optional defaults:** PR open state (ready vs draft), repo-specific `pr-babysit` watch/ignore rules and CI/issue-tracker tools, automatic `ui-visual-evidence` on UI changes (plus repo dev/auth helpers), and local/gitignored `glossary.md` conventions (`domain-modeling`).
