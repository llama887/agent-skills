---
name: ui-visual-evidence
description: Capture and embed real rendered browser PNG screenshots and human-paced, on-screen-labeled video recordings for any visual or UI change (layout, styling, charts, components, states, or interactive flows) before declaring work done or updating a PR.
---

# Visual evidence for UI changes

Whenever you make a visual or UI change (layout, styling, charts, components, states, or interactive flows) — including **initial implementations, follow-up UI pushes/fixes, visual hillclimbs, and visual behavior comparisons** — capture and show real rendered visual evidence before declaring the work done or opening/updating a PR. Never rely on unit tests, ephemeral URLs, or prose descriptions alone.

## What to capture

- **High-resolution PNG screenshots** covering every changed visual surface and key state at relevant target viewports (for example `1280x800` desktop plus narrow/responsive states when applicable).
- **A short video (`.webm` or `.mp4`)** demonstrating interactive flows, toggles, hover/tooltip interactions, or animated/async state transitions whenever the change has interactive or dynamic behavior (and whenever showing a before→after UX difference).

## Video readability, labels, and Before->After context (mandatory)

- Include clear, high-contrast on-screen step labels or banners with a step counter, short title, and explicit **Before / what was broken** vs **After / what is fixed** callout so a viewer understands what was wrong and what each beat proves without reading surrounding prose.
- Pace videos for human reading. Dwell at least **3 to 4 seconds** on each scene or state and **2.5 to 3 seconds** on each toggle, hover tooltip, or state transition. Render a visible pointer/click indicator when demonstrating interactive clicks or hovers.
- Reserve dedicated top or bottom banner space so the label banner never overlaps or obscures the UI under test.

## Capture

- Prefer real rendered browser captures with headless Playwright Chromium against the live app, ephemeral preview, or a temporary Vite/component harness rendered with the app's real CSS. Headless Playwright capture is independent of interactive shared-browser preview tools (such as `preview_*`).
- Always leave the git tree clean of temporary harness files, and save local capture files outside the repository (such as under the conversation artifact directory).
- If a real browser cannot run, state the exact blocker explicitly instead of skipping visual proof silently.

## Delivering to the user (chat)

- Embed both the key PNG screenshots and the walkthrough video directly in your reply using Markdown image syntax with absolute local file paths (`![caption](/abs/path/file.png)` and `![caption](/abs/path/demo.webm)`).
- Do this proactively on **every** UI milestone — including follow-up pushes or iterative visual fixes in the same thread — without waiting for the user to ask.

## Delivering to GitHub PRs (`## Proof` / `## Testing Evidence`)

- **Never** substitute prose claims (e.g., *"captured 5 PNGs and a .webm locally"*) and **never** embed local filesystem paths in a PR description.
- **Host media on a `[skip ci]` orphan evidence branch** (for example `<branch>-pr-assets` or `<user>/<slug>-evidence`), never on the PR's code branch, and embed via pinned commit SHA `?raw=true` URLs:
  - Screenshots: `![caption](https://github.com/<owner>/<repo>/blob/<sha>/<file>.png?raw=true)`
  - Video: raw `.webm`/`.mp4` blob URLs download rather than playing inline on GitHub. Generate a lightweight inline `.gif` preview (`![Walkthrough preview](https://github.com/<owner>/<repo>/blob/<sha>/<file>.gif?raw=true)`) using `ffmpeg` (or Playwright's bundled `ffmpeg` in the Playwright cache when `ffmpeg` is not on `PATH`), and place a link to the full-resolution `.mp4`/`.webm` right beneath it.
- **Refresh on UI follow-up pushes:** Whenever a follow-up commit changes visible UI behavior or appearance on an open PR, re-capture and update both the PR body's visual embeds and your chat update.
