---
name: ui-visual-evidence
description: Capture and embed real rendered browser PNG screenshots and human-paced, on-screen-labeled video recordings for any visual or UI change before declaring work done or updating a PR.
---

# Visual evidence for UI changes

Applies to every visual/UI change (initial implementation, follow-up UI fixes/pushes, visual hillclimbs) and UI state/transition comparisons. Never rely on unit tests, ephemeral links, or prose alone.

## Capture

- **Screenshots (PNG):** every changed visual surface and key state at relevant viewports (e.g., `1280x800` desktop plus narrow/responsive states when applicable).
- **Video (`.webm` or `.mp4`):** required for interactive flows, toggles, hover/tooltip states, animations, or Before→After UX comparisons.
- **Labels & pacing (mandatory):**
  - High-contrast banner in dedicated non-overlapping top/bottom space with step counter, short title, and explicit **Before (broken)** vs **After (fixed)** callout.
  - Dwell **3–4s** per scene/state and **2.5–3s** per toggle, tooltip, or transition; render a visible pointer/click indicator on interactions.
- **Runner:** use headless Playwright Chromium against the live app, ephemeral preview, or a temporary component harness with the app's real CSS (independent of interactive preview tools like `preview_*`). Save captures outside the repo (e.g., conversation artifact dir) and leave the git tree clean. If a real browser cannot run, state the exact blocker explicitly.

## Chat delivery

- Embed both PNG screenshots and the walkthrough video directly in the reply (`![caption](/abs/path/file.png)` and `![caption](/abs/path/demo.webm)`).
- Do this proactively on every UI milestone, including follow-up pushes in the same thread.

## GitHub PR delivery (`## Proof` / `## Testing Evidence`)

- Never write prose-only claims (*"captured 5 PNGs"*) or local file paths in a PR body.
- Push captures to a `[skip ci]` orphan evidence branch (e.g., `<branch>-pr-assets`) — never the PR's code branch — and embed via pinned commit SHA `?raw=true` URLs:
  - Prefer the bundled out-of-tree publisher so you never touch the working tree, misspell refspecs, or hand-roll `ffmpeg` flags: `scripts/publish-evidence.sh --repo <repo-path> --branch <orphan-branch> <files...>` (auto-generates inline `.gif` previews for `.webm`/`.mp4` files and prints ready-to-paste `?raw=true` Markdown).
  - PNGs: `![caption](https://github.com/<owner>/<repo>/blob/<sha>/<file>.png?raw=true)`
  - Video: raw `.webm`/`.mp4` blob URLs download instead of playing inline on GitHub. Always embed a lightweight inline `.gif` preview (`![Walkthrough](https://github.com/<owner>/<repo>/blob/<sha>/<file>.gif?raw=true)`) with a link to the full-res `.mp4`/`.webm` right beneath it.
- Refresh PR visuals whenever a follow-up push changes visible UI behavior or styling.
