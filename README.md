# Agent skills

Portable personal skills for coding agents. Keep this repository free of company paths, private URLs, emails, cloud project IDs, and hardcoded model IDs. Store machine-specific and repo-specific skills locally and list them in `.gitignore`.

## 1. Install and wire skills across harnesses

Clone this repository into one canonical directory on your machine, either `~/.agents/skills` or `~/.codex/skills`.

```bash
git clone https://github.com/llama887/agent-skills.git ~/.codex/skills
```

Wire each coding harness to that single checkout so edits apply everywhere:

- **Codex:** Reads `~/.codex/skills` or `~/.agents/skills` directly. If you clone to `~/.agents/skills`, symlink `~/.codex/skills -> ~/.agents/skills` (or the reverse).
- **Claude Code:** Symlink each skill folder into `~/.claude/skills/`:

  ```bash
  mkdir -p ~/.claude/skills
  for d in ~/.codex/skills/*/; do
    name=$(basename "$d")
    [ "$name" = ".system" ] && continue
    ln -sfn "$d" ~/.claude/skills/"$name"
  done
  ```

- **Cursor:** Point `~/.cursor/skills` at the canonical directory:

  ```bash
  ln -sfn ~/.codex/skills ~/.cursor/skills
  ```

- **Gemini / Antigravity:** Symlink individual skill directories into `~/.gemini/config/skills/`, or register skill directories in `~/.gemini/config/skills.json`.

Keep repo-specific and machine-specific skills out of git:

1. Store repo-specific skills inside the target repository under `.agents/skills/<skill-name>/` and ignore `.agents/skills/` in `.git/info/exclude` (or the repo's `.gitignore` if the team prefers).
2. Symlink each local skill into your global skills folder (`ln -sfn /path/to/repo/.agents/skills/<skill-name> ~/.codex/skills/<skill-name>`).
3. Add `<skill-name>` to `~/.codex/skills/.gitignore` so `git status` stays clean and git worktrees inherit the skill automatically.

## 2. Write global `AGENTS.md` and keep harnesses synced

Maintain one canonical global instructions file, such as `~/.codex/AGENTS.md`, and symlink or import it into every other harness so preferences never drift:

```bash
ln -sfn ~/.codex/AGENTS.md ~/.claude/CLAUDE.md
ln -sfn ~/.codex/AGENTS.md ~/.gemini/GEMINI.md
```

For Cursor, reference or symlink the same file from your global rules directory.

Copy and fill in the placeholders below (`<provider-id>`, `<model-id>`, `<effort>`, `<trace-cli>`). Every skill in this repo reads these policies instead of hardcoding model or tool names.

```markdown
# Global agent preferences

Keep this file, local guides, and untracked scratch files out of commits, PRs, and issue trackers. Summarize scope inline instead.

## Hard locks

- Default service speed: Use default speed unless asked otherwise. Set it explicitly on delegated and launched threads (separate from reasoning effort).
- Safety and data integrity: Never cut trust-boundary validation, data-loss error handling, security checks, accessibility, tests for risky logic, or explicit user requests.

## Minimalism (ponytail)

Make the smallest complete change and stop at the first rung that works:
1. Unnecessary (skip it)
2. Already in the codebase
3. Standard library or platform feature
4. Already installed dependency
5. One readable line
6. Minimum new code

Skip unrequested wrappers, config knobs, feature flags, and speculative code. Deletion beats addition.

## Routing and subagents

Used by `grill-with-egm`, `spec-with-egm`, `implement-with-egm`, and `ui-hillclimb`.

- Providers and models:
  - Family A: `<model-id-a>` (`<effort>`, default speed) on `<provider-id-a>`
  - Family B: `<model-id-b>` (`<effort>`, default speed) on `<provider-id-b>`
  - Family C: `<model-id-c>` (`<effort>`, default speed) on `<provider-id-c>`
- Parent vs child ownership: Keep coding, design decisions, and user replies in the top-level parent. Children work directly and do not spawn nested subagents unless asked.
- Review council: Pair the two other model families in parallel for read-only code, PR, spec, brainstorm, and UI reviews. Pass the PR description or scope plus a committed SHA, never an actively edited working tree. Run once per logical milestone or PR-ready checkpoint, not on every micro-commit.
- Reviewer skepticism: Verify every review finding against the actual diff and real impact. Drop false positives, obscure theoretical edge cases, and low-impact or out-of-scope nits with a one-line reason. Stop review rounds once only those remain instead of polling for approval.
- Workers: Assign mechanical tasks (exploration, tracing, log inspection, repros, merges, small isolated diffs with paths/lines/diffs) to `<fast-worker-model>` and coupled or stateful implementation to `<strong-worker-model>`.
- Local checks: Inside a single worker, run heavy local checks (typecheck, compiler build, linters, unit test suites, local dev server scripts) sequentially rather than concurrently.

## Standing workflows

- UI visual evidence: Follow `ui-visual-evidence` on UI changes using the real running application, never custom demos or isolated widgets.
- Pull requests: Open PRs ready for review unless asked for a draft. Use `pr-babysit` for active PR monitoring on repos that configure it.
- Compute offload: Optional. Point to repo-local offload skills once generated.
- Domain docs: Check root `glossary.md` and relevant `docs/adr/*` once before exploring. Use glossary terms, flag ADR contradictions, and update via `domain-modeling` only after confirmation.

## Pointers

- Session traces (`retro` and `gcp-offload-setup`): Query via `<trace-cli> query 'SELECT ...'` (read-only CLI wrapper). Sample SQL file at `<path/to/debug.sql>`.
- Repo pointer files: `<repo-name>` -> `<path/to/local-repo-pointers.md>`.
```

## 3. Set up local DuckDB session trace recording

Local DuckDB trace storage consolidates transcripts from T3 Code, Codex, Claude Code, and Cursor (plus optional localhost HTTP/WebSocket proxy traffic) into one local SQL database. That lets `/retro` and `$gcp-offload-setup` inspect real command counts, wall-clock durations, exit codes, and token usage instead of guessing.

Two patterns work well on macOS:

- **Transcript syncer (for example `agent-analytics`):** A LaunchAgent runs every few minutes, imports new session transcripts into `history.duckdb`, and exposes a read-only CLI (`agent-analytics query 'SELECT ...'`).
- **Live HTTP/WS proxy plus transcript importer (for example `agent-usage`):** A LaunchAgent daemon captures localhost API traffic and syncs native transcripts every 10 seconds into `usage.duckdb`, queried via `agent-usage query 'SELECT ...'`. Add an optional weekly cold archive to daily-partitioned Parquet files to keep the live database compact.

Enforce four DuckDB guardrails from day one:

1. **Read-only CLI wrapper:** Because the background syncer or daemon holds the DuckDB writer lock, always query through a CLI wrapper that opens the database with `read_only=True` instead of opening the `.duckdb` file directly.
2. **Memory and spill bounds:** Configure DuckDB with a fixed memory cap (for example `SET memory_limit = '2GB'`), `SET preserve_insertion_order = false`, and an explicit disk `temp_directory` so DuckDB does not reserve 80% of system RAM.
3. **Directory permissions and privacy:** Transcripts contain prompts, source code, and tool output. Keep the database folder owner-only (`chmod 700`) and outside git repositories or public cloud-sync folders.
4. **Wire into global `AGENTS.md`:** Record the read-only query command and your sample SQL file path under `## Pointers` so `retro` and `gcp-offload-setup` find it automatically.

## 4. Optional GCP compute offload (Mode 1, discover-first workflow)

Every skill in this repo works with no cloud VMs at all. Start locally with sequential heavy-check caps per worker and any cloud leaf workers already included in your subscriptions.

If you have a Google AI Ultra or Neon subscription (which includes monthly Gen AI and Cloud credits plus a welcome credit), or you want paid cloud CPU for heavy builds and test bursts, follow this three-step workflow:

1. **Run locally first with DuckDB tracing enabled.** Work in your repositories locally for a few weeks so DuckDB captures real shell command frequencies, durations, and concurrency bursts.
2. **Audit bottlenecks and generate repo-local skills.** Run `/retro` or `$gcp-offload-setup` against your DuckDB history. It finds the heaviest repeated pure-CPU and RAM commands, separates them from workloads that must stay local (private-registry databases, local auth/SSO/cookies, local browser/Playwright runs, fast `<10s` checks, and `.git`-dependent diff checks), estimates monthly VM-hours and spend, and writes gitignored repo-local offload skills.
3. **Apply Mode 1 security and cost guardrails:**
   - **Zero secrets on GCP:** Coding agents stay on your local machine with no AI keys or company credentials on the VM. Run heavy commands over direct SSH plus `rsync` (for example through a Mode 1 MCP runner such as `t3gcp`) with default exclusions for `.git`, `.env`, `.env.*`, `*.pem`, `*.key`, and auth directories.
   - **One shared warm E2 VM per burst:** Default to `e2-standard-4` for steady single-agent work and `e2-standard-8` for concurrent bursts. Avoid `c3-*` machine types by default, cap at 2 VMs total, and enable `spot: true` once off Free Trial credits.
   - **Hard auto-stop timers:** Set `idleMinutes: 15`, `ttlMinutes: 120` backed by GCE `--max-run-duration` with instance termination `DELETE`, and `keepAlive: false`.
   - **Per-worktree isolation with shared caches:** Sync each local worktree to `/home/<user>/worktrees/<wt>` while sharing package and compiler caches across worktrees on the VM.
   - **Cold-boot threshold:** Skip booting a cold VM for a single check under 30 seconds. Offload immediately when a warm VM is already running.

## 5. Quick bootstrap checklist for a new machine

1. Clone `llama887/agent-skills` to `~/.codex/skills` (or `~/.agents/skills`) and wire symlinks into Codex, Claude Code, Cursor, and Gemini/Antigravity.
2. Create `~/.codex/AGENTS.md` from the template above and symlink or import it into every other harness.
3. Set up local DuckDB session trace recording (`agent-analytics` or `agent-usage`) with `read_only=True` queries, a `2GB` memory limit, and `chmod 700` storage, then add the query command to `AGENTS.md`.
4. Enforce sequential heavy local checks per worker (and configure optional cloud leaf workers) so parallel sessions stay responsive locally.
5. Once DuckDB has real workload history and you want remote CPU offload, run `$gcp-offload-setup` to estimate cost and generate gitignored repo-local Mode 1 offload skills.
