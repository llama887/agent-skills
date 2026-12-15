# Review outside T3 Code

Use this route only when T3 orchestration tools are absent. A failure or unavailable requested provider in T3 is not permission to switch routes.

Use a fresh native Codex reviewer where supported. If this host has none, use an installed, authenticated Codex CLI in a fresh read-only session. Verify `codex exec --help` first, then supply the completed brief on stdin:

```bash
codex exec --sandbox read-only --ephemeral - < "$review_prompt_file"
```

Use the installed Codex default model unless the user requests another. Do not resume an existing session or disable sandboxing. If Codex is unavailable, report the missing review route as a blocker.

For Claude, verify Cursor CLI availability with `agent --help` and `agent models`. Select a listed Claude model explicitly; never `auto`. Model IDs differ between the T3 catalog and Cursor CLI, so do not copy one into the other blindly.

Run from the intended checkout in Ask mode. Put the completed independent review brief in a unique local temporary file and use a shell variable with normal quoting:

```bash
review_prompt=$(cat "$review_prompt_file")
agent --mode ask --model "$claude_model" --print --output-format text "$review_prompt"
```

Do not use `--force`, `--yolo`, `--approve-mcps`, or a continuation/resume session. Keep the checkout stable while the reviews run. Capture the output locally and verify the actual reported model and reviewed SHA. An authentication failure requires the host's secure login/secret mechanism, not a token pasted into chat or an unasked provider change.

Cursor Ask mode and a review prompt do not create a persistent PR watcher. If the current host has no documented event-driven watcher, handle immediate fixes and give an explicit monitoring limitation. Never claim the PR will be watched after the session ends, and do not add an improvised polling script.
