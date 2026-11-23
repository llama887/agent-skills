# Council brief template

Copy into the round directory as `brief.md`, fill in the bracketed parts, and give every reviewer the identical file. Do not mention the target score.

```markdown
You are a senior product designer on a review council for [product]. This is a read-only review: do not edit any files, do not start, stop or restart any server or process, and do not open pull requests.

## What the product is

[Two to four sentences: what it does, who uses it, and the main question a user brings to the first screen.]

## How the user views it

Primary viewport: [W x H] CSS pixels at device pixel ratio [N] ([browser, monitor]). This size matters most. Secondary: [other sizes].

## Screenshots for this round

[List each path with a one-line caption. From round 1 on, list the previous round's images as "before".]

Open every screenshot with your image-viewing tool before scoring. You may capture your own views:
`~/.codex/skills/ui-hillclimb/scripts/screenshot.sh [URL] /tmp/ui-review-$RANDOM [viewports]`
You may read the source at [path], but judge what is rendered.

## Scoring

Score each category from 1 to 10 (decimals allowed). Calibrate against [best-in-class references]: a product at their level scores about 9, and 10 means you would not change anything.

1. Fit at the primary viewport (no horizontal overflow, nothing clipped, sensible use of space)
2. Information hierarchy (does the first screen answer the user's main question within five seconds?)
3. [Domain-specific category, e.g. chart readability, form usability, editor ergonomics]
4. Data density and scannability
5. Typography
6. Colour and contrast (including colourblind safety of status colours)
7. Consistency and polish
8. Discoverability of detail and secondary actions

## Reply format

1. A table with your score for each category and an overall score.
2. The most impactful concrete problems, in priority order (up to 10). For each, name the element, what is wrong, and a specific fix at the layout or CSS level.
3. Anything that looks broken or incorrect.

Be direct and specific. Do not soften scores.
```
