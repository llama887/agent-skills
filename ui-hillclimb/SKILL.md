---
name: ui-hillclimb
description: Improve UI's via hillclimbing against judge panel. 
---

# UI hill climb

Turn "make the UI good" into a score that agents can climb: screenshots go to a council of reviewer models, each scores fixed categories out of 10, you fix what they find, and you repeat with fresh reviewers until every reviewer gives every category the target score.

## Defaults

- **Target:** 9/10 in every category from every reviewer, unless the user names another. Never tell reviewers the target. Knowing it inflates their scores.
- **Council:** Run your configured review council from `AGENTS.md` in parallel each round, using each reviewer's configured effort and service-speed defaults. Never run an uncapped single-reviewer loop waiting for approval. Confirm model availability through your harness first; reviewers inspect directly and must not spawn subagents.
- **Unreachable reviewers:** any council model that cannot be reached (unavailable in your harness, provider error, or no report after one retry) is dropped from the council for the rest of the run. Do not substitute another model. Note the dropped model in `rounds.md` and in the final report.
- **Rounds:** each review pass is one round. A re-review after fixes is a new round with fresh subagent calls, never a follow-up message to an old reviewer. **Hard cap: 6 rounds total** unless the user explicitly raises it.

## Workflow

```
- [ ] 1. Find the user's real viewport(s)
- [ ] 2. Make the page reachable and persistent
- [ ] 3. Round 0: capture, check layout, collect baseline scores before editing
- [ ] 4. Fix: consensus problems first, then highest impact
- [ ] 5. Verify: layout check passes, no console errors, data still correct
- [ ] 6. Next round with new reviewers; repeat 4-6 until target met
- [ ] 7. Report rounds x reviewers x categories, and what changed
```

### 1. Find the real viewport

The size the user actually uses is the primary acceptance condition. Don't guess it. On macOS with Chrome:

```bash
osascript -e 'tell application "Google Chrome" to execute active tab of front window javascript "innerWidth + \"x\" + innerHeight + \"@\" + devicePixelRatio"'
system_profiler SPDisplaysDataType | rg -i 'resolution|looks like'
```

Half-width windows on a 1920-wide monitor (about 960 CSS px) are common. Also check one large size (for example 1920x1080) and, if relevant, a narrow one (390x844).

### 2. Keep the page up

Servers started in an agent's background shell can be killed when the turn ends. For a local server that must outlive the turn, use launchd:

```bash
launchctl submit -l local.<name> -o /tmp/<name>.log -e /tmp/<name>.log -- /abs/path/node /abs/path/server.mjs
launchctl kickstart -k gui/$(id -u)/local.<name>   # restart after server edits
```

### 3. Capture and check

Run the bundled scripts from this skill's `scripts/` directory (execute them in place; don't copy them into the project):

```bash
# screenshots: WIDTHxHEIGHT[@SCALE], ":full" for a tall whole-page capture
<skill-dir>/scripts/screenshot.sh URL ROUND_DIR 962x822@2 962x822:full 1920x1080
# layout: page overflow, elements past the viewport, console errors; exit 1 on problems
node <skill-dir>/scripts/layout-check.mjs URL 962x822@2 1920x1080
# interactive states: ACTION runs page JS before the probe and prints what it returns
ACTION='document.querySelector(".row").click(); return document.activeElement.id' node <skill-dir>/scripts/layout-check.mjs URL 962x822@2
```

Look at every screenshot yourself before sending it to reviewers. A clean layout check does not prove the page rendered: an exception caught by a refresh loop and logged with `console.warn` is invisible to it, so log refresh failures with `console.error`, and use `ACTION` to assert that key elements (charts, tables) actually have content.

Look at every screenshot yourself before sending it. Keep each round's images in `ROUND_DIR` (`r0/`, `r1/`, ...) so before/after comparisons stay possible.

### 4. Council brief

Write one brief file and give every reviewer the same one; only the screenshot list changes per round. Use [brief-template.md](brief-template.md). It covers:

- what the product is for and who reads it, in plain language;
- the primary viewport, stated in CSS px and scale;
- fixed scoring categories, calibrated against named best-in-class products (score about 9 at their level);
- a read-only instruction: no edits, no restarts, no PRs;
- a reply format: score table, prioritized problems with concrete fixes, and anything broken.

From round 1 on, include the previous round's screenshots as "before". Reviewers judge relative quality better than absolute quality. Optionally add reference screenshots of products the user wants to beat, and score those too.

### 5. Fixing

- Fix problems that several reviewers raise first, then the highest-impact single findings. Record findings you reject and why.
- Prefer structural fixes (layout, hierarchy, what the page shows first) over cosmetic ones. A good first screen answers the user's main question within five seconds.
- Never trade correctness for looks: numbers, statuses and labels must stay true. Check the rendered data against its source after each round.
- After edits, rerun the layout check at every viewport, and recapture screenshots, before starting the next round.

### 6. Cost and pacing

- Scores vary between runs of the same model. One reviewer's single jump or drop is noise until another round confirms it. Apply any reviewer skepticism rules from `AGENTS.md`: ignore pedantic micro-nits that do not visibly improve the primary viewport.
- Stop when the council meets the target across every category (or when any remaining sub-target points are rejected pedantic nits), when you hit the **6-round hard cap**, or when **2 consecutive rounds produce no net score gain** (stop and report the remaining tradeoff to the user instead of churning).

### 7. Report

Keep `ROUND_DIR/../rounds.md` updated with one row per reviewer per round. Columns are round, reviewer model, each category's score and overall. Under the table, list the changes made in each round. In the final reply, give the score table across rounds, the main changes, and embed the first-vs-final screenshots at the primary viewport — plus, following `ui-visual-evidence`, a paced Before→After video when interactive/dynamic states changed, and update the open PR's `## Proof` / `## Testing Evidence` with rendered GitHub embeds (never prose-only claims).

## Additional resources

- Brief template: [brief-template.md](brief-template.md)
