---
name: ui-visual-evidence
description: Show UI changes in the running product using real screenshots and direct browser recordings, not custom demos.
---

# Visual evidence for UI changes

Applies to every visual/UI change (initial implementation, follow-up UI fixes/pushes, visual hillclimbs) and UI state/transition comparisons. Never rely on unit tests, ephemeral links, or prose alone.

## Capture

- **Screenshots (PNG):** every changed visual surface and key state at relevant viewports (e.g., `1280x800` desktop plus narrow/responsive states when applicable).
- **Real product only:** Open the actual product route in a signed-in local build or deployed preview with the change (check the repo or user `AGENTS.md` for local dev boot and auth helpers). Keep the surrounding product navigation and layout visible. Use normal app controls and safe test data. Do not replace the page, router, or API responses for evidence. Isolated components and mocks are fine for diagnosis only, never as walkthroughs or proof.
- **Video:** For interactive changes, record the browser directly while using the feature at a natural pace. Show how to reach it, perform the interaction, and pause on the result. Keep the real cursor if available. No standalone demo pages, screenshot slideshows, simulated clicks, title cards, banners, or overlays.
- **Comparisons:** Capture the same route, viewport, and task on the original and changed builds when available. Label Before and After in surrounding text. If only the changed build is available, show it alone and say so. Never reconstruct a missing baseline.
- **Blocked access:** If the app, authentication, data, or recording is unavailable, report the specific blocker and share only genuine evidence available. Ask for access if needed; do not fabricate a substitute. Keep captures outside the repo and exclude sensitive information.

## Chat delivery

- Embed real PNGs and, for interactive changes, the direct recording in the reply. Put short captions outside the media.
- Do this proactively on every visual UI milestone, including follow-up pushes that change visible layout, styling, or interaction. Non-visual resilience, timing, or internal state follow-ups (e.g., timeouts, retries, visibility pauses, caching) do not require re-recording full multi-viewport videos or GIFs—a targeted automated test or single focused check suffices.

## GitHub PR delivery (`## Proof` / `## Testing Evidence`)

- Never write prose-only claims (*"captured 5 PNGs"*), local file paths, or links to private/untracked local design or implementation files (e.g., uncommitted `docs/designs/...` or `docs/plans/...`) in a PR body.
- Push captures to a `[skip ci]` orphan evidence branch (e.g., `<branch>-pr-assets`) — never the PR's code branch — and embed via pinned commit SHA `?raw=true` URLs:
  - Prefer the bundled out-of-tree publisher so you never touch the working tree, misspell refspecs, or hand-roll `ffmpeg` flags: `scripts/publish-evidence.sh --repo <repo-path> --branch <orphan-branch> <files...>` (auto-generates inline `.gif` previews for `.webm`/`.mp4` files and prints ready-to-paste `?raw=true` Markdown).
  - PNGs: `![caption](https://github.com/<owner>/<repo>/blob/<sha>/<file>.png?raw=true)`
  - Video: raw `.webm`/`.mp4` blob URLs download instead of playing inline on GitHub. Always embed a lightweight inline `.gif` preview (`![Walkthrough](https://github.com/<owner>/<repo>/blob/<sha>/<file>.gif?raw=true)`) with a link to the full-res `.mp4`/`.webm` right beneath it.
- Refresh PR visuals whenever a follow-up push changes visible UI behavior or styling; skip full video/multi-viewport re-captures for non-visual timing/resilience fixes when existing visuals remain accurate.
