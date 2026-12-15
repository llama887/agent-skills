---
name: ui-hillclimb
description: Improve UI's via hillclimbing against judge panel.
---

# UI hill climb

Climb UI quality by sending real-app screenshots to a fresh council of reviewer models scoring fixed categories out of 10, fixing findings, and repeating until target scores are met.

## Defaults & hard caps

- **Target:** 9/10 per category per reviewer unless the user sets another. Never tell reviewers the target (inflates scores).
- **Council:** Run `AGENTS.md`'s review council in parallel each round with configured effort/speed. Never run an uncapped single-reviewer loop. Reviewers inspect directly and never spawn subagents.
- **Unreachable reviewers:** After one retry, drop an unavailable model for the rest of the run (no substitution) and note it in `rounds.md` and the final report.
- **Stop conditions:** Fresh reviewers every round (never follow-ups). Stop when target is met (excluding rejected micro-nits), at the **6-round hard cap**, or after **2 consecutive rounds with no net score gain**.

## Workflow

1. **Find real viewport(s):** Don't guess. On macOS/Chrome:
   ```bash
   osascript -e 'tell application "Google Chrome" to execute active tab of front window javascript "innerWidth + \"x\" + innerHeight + \"@\" + devicePixelRatio"'
   system_profiler SPDisplaysDataType | grep -iE 'resolution|looks like'
   ```
   Also check one large (`1920x1080`) and, if relevant, narrow (`390x844`) viewport.
2. **Keep real app up:** Use the real product route for every round (check `AGENTS.md` for routes/auth helpers), never an isolated widget or custom demo. If blocked, report it. For a local server outliving the turn, use `launchctl submit -l local.<name> -o /tmp/<name>.log -e /tmp/<name>.log -- <cmd>` (restart: `launchctl kickstart -k gui/$(id -u)/local.<name>`).
3. **Capture & check (Round 0 baseline before editing):** Run bundled scripts in place:
   ```bash
   <skill-dir>/scripts/screenshot.sh URL ROUND_DIR 962x822@2 962x822:full 1920x1080
   node <skill-dir>/scripts/layout-check.mjs URL 962x822@2 1920x1080
   ACTION='document.querySelector(".row").click(); return document.activeElement.id' node <skill-dir>/scripts/layout-check.mjs URL 962x822@2
   ```
   Inspect every screenshot yourself and save per-round dirs (`r0/`, `r1/`, ...). Assert key content rendered (not just clean overflow); log refresh errors with `console.error`.
4. **Council brief:** Give every reviewer the same brief from [brief-template.md](brief-template.md) (product purpose, primary viewport px/scale, fixed categories calibrated to best-in-class products, read-only rule, score table + prioritized fixes format). From Round 1 on, include prior round screenshots as "before".
5. **Fix & verify:** Fix consensus issues first, then highest-impact structural problems (hierarchy, layout, 5-second readability) before cosmetics. Record rejected findings (apply `AGENTS.md` reviewer skepticism; skip pedantic micro-nits). Never trade data correctness for looks. Re-run `layout-check.mjs` across viewports and recapture before next round.
6. **Report:** Maintain `ROUND_DIR/../rounds.md` (round × reviewer × category scores + changes). In the final reply, show the score table across rounds, main changes, and embed first + final real-app screenshots at the primary viewport. Follow `ui-visual-evidence` for recordings and PR visuals.
