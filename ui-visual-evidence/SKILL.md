---
name: ui-visual-evidence
description: Capture and embed real rendered browser PNG screenshots and human-paced, on-screen-labeled video recordings for any visual or UI change (layout, styling, charts, components, states, or interactive flows) before declaring work done or updating a PR.
---

# Visual evidence for UI changes

Whenever you make a visual or UI change (layout, styling, charts, components, states, or interactive flows), capture and include real visual evidence before declaring the work done. Never rely on unit tests or prose descriptions alone.

## What to capture

- **High-resolution PNG screenshots** covering every changed visual surface and key state at relevant target viewports (for example `1280x800` desktop plus narrow/responsive states when applicable).
- **A short video (`.webm` or `.mp4`)** demonstrating interactive flows, toggles, hover/tooltip interactions, or animated/async state transitions whenever the change has interactive or dynamic behavior.

## Video readability, labels, and Before->After context (mandatory)

- Include clear, high-contrast on-screen step labels or banners with a step counter, short title, and explicit **Before / what was broken** vs **After / what is fixed** callout so a viewer understands what was wrong and what each beat proves without reading surrounding prose.
- Pace videos for human reading. Dwell at least **3 to 4 seconds** on each scene or state and **2.5 to 3 seconds** on each toggle, hover tooltip, or state transition. Render a visible pointer/click indicator when demonstrating interactive clicks or hovers.
- Reserve dedicated top or bottom banner space so the label banner never overlaps or obscures the UI under test.

## Capture and delivery

- Prefer real rendered browser captures (Playwright Chromium against the live app, ephemeral preview, or a temporary Vite/component harness rendered with the app's real CSS). Always leave the git tree clean of temporary harness files.
- Save artifacts outside the repository (such as under the conversation artifact directory).
- Embed images and video directly in the final reply using Markdown image syntax with absolute file paths (`![caption](/abs/path/file.png)` / `![caption](/abs/path/demo.webm)`), and include them in PR Testing Evidence when opening or updating a PR.
- If a real browser cannot run, state the exact blocker explicitly instead of skipping visual proof silently.
