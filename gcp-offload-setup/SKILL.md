---
name: gcp-offload-setup
description: >
  Audit local DuckDB session traces to find pure-CPU build, lint, and test
  bottlenecks, estimate monthly GCE cost, and generate cost-safe Mode 1
  repo-local compute offload skills.
disable-model-invocation: true
---

# GCP offload setup

Analyze measured local workload history, separate commands that benefit from remote CPU from commands that must stay local, verify monthly cost bounds, and generate gitignored Mode 1 repo-local compute offload skills.

## 1. Check runner availability

Inspect the current environment for a Mode 1 GCP runner (such as `t3gcp` MCP tools or a configured `gcloud` CLI).

Do not block if no GCP runner is configured yet. Choose one of two paths with the user:

1. **Set up Mode 1 GCP first:** Walk the user through `gcloud auth login`, selecting a GCP project and zone (with monthly credits or a billing alert configured), baking a base VM image containing their compilers and linters, and wiring a Mode 1 MCP runner (`link: false`, direct SSH + `rsync`).
2. **Generate local guardrails now:** Skip cloud VMs for now and write a gitignored repo-local compute guardrail skill (sequential heavy-check locks, concurrency limits, and optional cloud leaf-worker routing) until GCP is added.

## 2. Audit DuckDB for actual bottlenecks

Read the session-trace query command from global `AGENTS.md` (`## Pointers`). Always invoke the documented read-only CLI wrapper (`read_only=True`) because the background syncer or daemon holds the DuckDB writer lock.

Query the last 30 to 45 days of shell and exec tool calls for the target repository (or all active repositories). Measure three numbers per command family:

- Total execution count
- Total and p90 wall-clock duration (plus total hours)
- Peak concurrent bursts (overlapping executions across parallel agents or worktrees)

Match your SQL to the local trace schema:

- **`agent-analytics` (`tool_calls` + `sessions`):** Join `tool_calls` to `sessions` on `session_id`, filter by `started_at >= now() - INTERVAL 45 DAY` and the repo path or session working directory, group normalized command prefixes, and compute `count(*)`, `sum(duration_ms)/3600000.0`, and `quantile_cont(duration_ms, 0.9)`.
- **`agent-usage` (`history_events` and `history_items`):** Query completed command executions from `history_items` (for example `event_type = 'turn-item.updated'` and `raw->>'type' = 'command_execution'`) and shell events in `history_events` filtered by `occurred_at >= now() - INTERVAL 45 DAY`. Inspect the local `debug.sql` pointer from `AGENTS.md` first to confirm exact columns and deduplicate streaming updates.

If DuckDB is not installed or has no history for the repository yet, inspect the repo directly (`Makefile`, `package.json`, `Cargo.toml`, `go.mod`, `pyproject.toml`, and CI workflows) to inventory heavy lint, build, typecheck, and unit-test commands, and mark durations as estimates to re-measure once tracing runs.

## 3. Classify offload vs stay local

Assign every candidate command to one bucket before writing any skill.

**Offload to GCP (pure CPU and RAM):**
- Heavy static linters and format/architecture checkers
- Typecheckers and static compilers (`go`, `cargo`, `tsc`, `vite`, `astro`)
- Race detectors (`go test -race`) and pure unit test suites with no private-network or local-service dependencies
- Headless CAD, numerical sweeps, or batch codegen

**Keep local:**
- Private-registry containers and local databases (Postgres, Docker images behind private auth)
- Commands requiring AWS, Okta, SSO, OAuth, or browser cookies
- Live browser and Playwright tests running against local dev servers
- Fast checks that finish in under 10 seconds locally
- Checks that read `.git` history or diffs (because `rsync` excludes `.git` by default)

## 4. Estimate monthly cost and enforce Mode 1 guardrails

Calculate expected monthly VM-hours from the measured burst windows (grouping commands within 15 minutes into one warm VM session, not summing raw per-command seconds linearly) and verify spend fits the user's budget. Target at most 50% of a $100/month credit (under $50/month).

Enforce these Mode 1 guardrails in every generated skill:

- **VM sizing and cap:** Reuse 1 shared warm E2 VM per burst.
  - `small`: `e2-standard-4` (roughly $0.142/hr standard, $0.048/hr spot) as the default.
  - `medium`: `e2-standard-8` (roughly $0.276/hr standard, $0.088/hr spot) only for concurrent multi-agent bursts.
  - Never pick `c3-*` machine types unless the user explicitly asks.
  - Hard cap of 2 VMs total. Never allocate 1 VM per agent.
  - Use `spot: true` once the GCP account is off Free Trial credits.
- **Mode 1 isolation and timers:** Always set `link: false` (agents stay local, zero AI keys or company secrets on GCP), `idleMinutes: 15`, `ttlMinutes: 120` paired with GCE `--max-run-duration` set to `DELETE`, and `keepAlive: false`.
- **Default `rsync` exclusions:** Exclude `.git`, `.env`, `.env.*`, `*.pem`, `*.key`, auth state directories, and heavy local build artifacts (`node_modules`, `target`, `dist`, `.next`) so secrets never leave the laptop and syncs stay fast.
- **Cold-boot rule:** Skip GCP for a single check under 30 seconds when no VM is warm. Offload immediately when a warm VM is already running.

## 5. Generate and wire repo-local skills

Write two gitignored skill files inside the target repository so every worktree and coding harness picks them up without polluting tracked repo files:

1. **`.agents/skills/<repo>-compute-offload/SKILL.md`:** Policy skill specifying trigger commands, the Offload vs Stay Local table, VM sizing (`e2-standard-4` default, `e2-standard-8` bursts), Mode 1 timers (`idleMinutes: 15`, `ttlMinutes: 120`, `keepAlive: false`), the `<30s` cold-boot rule, and secret exclusions.
2. **`.agents/skills/<repo>-gcp-verify/SKILL.md`:** Concrete command runbook mapping each offloaded check to its remote command, per-worktree remote path (`/home/<user>/worktrees/<wt>`), and shared read/write package and compiler caches across worktrees (`GOMODCACHE`, `GOCACHE`, `CARGO_HOME`, `PNPM_STORE_DIR`, `UV_CACHE_DIR` as relevant to the repo's languages).

Wire the generated skills cleanly:

1. Ignore `.agents/skills/` in the target repository (`.git/info/exclude` or repo `.gitignore`).
2. Symlink both generated skill directories into the global skills repository (`~/.codex/skills/` or `~/.agents/skills/`) and wire any secondary harnesses that require per-skill symlinks (such as `~/.claude/skills/` and `~/.gemini/config/skills/`).
3. Add both symlink names to the global skills repository's `.gitignore` so the portable skills repo never tracks repo-specific skills.
4. Add a concise one-line entry under `## Standing workflows` in global `AGENTS.md` naming the repo, the offloaded commands, and the two local skill names so agents auto-discover them in every worktree.
