---
name: no-comments
description: >
  Audit and strip free-text comments across a diff, module, or repo while
  fixing root causes behind workaround comments and lint suppressions.
  Adapted from Lauren Tan's Comment Sicko workflow. Use for "no comments",
  "remove comments", "strip comments", "reduce free text", or /no-comments.
argument-hint: "[path|diff|module]"
---

# No comments

Strip free-text comments until only code, compiler/linter directives, legal headers, and irreducible external constraints remain. Adapted from Lauren Tan's Comment Sicko workflow.

## 1. Define scope and audit first

Pick the target scope (the current diff, a specific module, or named paths). Exclude generated files (`*.pb.go`, `*.generated.*`, `// Code generated ... DO NOT EDIT.`), vendored code, and runtime prompt assets unless asked.

Before deleting anything, scan the scope for:
- Lint and type suppressions (`//nolint`, `oxlint-disable`, `eslint-disable`, `@ts-expect-error`, `@ts-ignore`, `# noqa`, `# type: ignore`)
- Workaround markers (`HACK`, `FIXME`, `XXX`, `workaround`, `do not remove`, `TODO`)
- Test and build directives (`//go:*`, `// +build`, `// Output:`, `@vitest-environment`, repo architecture directives such as `//archtest:*`)
- Legal/license headers and upstream issue or PR links

## 2. Fix root causes before deleting

Comments often hide fixable code problems:
- **Lint/type suppressions:** Fix the underlying code when the rule protects correctness, safety, or types. Delete dead suppressions for linters that do not run on that directory. Keep a suppression only when a rule is pedantic, style-only, or forced by an external interface signature.
- **Surprises in your own code:** Never keep a comment explaining a confusing name, magic constant, or hidden invariant you control. Rename the symbol, extract a named constant or helper, tighten the type, or add a small test, then delete the comment.
- **Dead or commented-out code:** Delete it. Git holds history.

## 3. Keep list (everything else goes)

Delete all narration, section banners, JSDoc/godoc that restates signatures, restating inline comments, and prose essays in CSS/Python/JS/Go.

Keep only:
1. **Machine directives required by compilers, linters, or tests:**
   - Go: `//go:*`, `// +build`, `// Code generated ... DO NOT EDIT.`, `// Output:` / `// Unordered output:` inside `func Example*` tests, required repo architecture directives (for example `//archtest:*`), minimal `// Package <name>.` lines where `staticcheck ST1000` requires one, and verified-necessary `//nolint:*` lines. Delete comment-only `doc.go` files once the package header lives on a real source file.
   - TS/TSX/JS: `@vitest-environment`, `@internal` JSDoc tags on deliberate test hooks required by dead-export ratchets (for example `knip`), `@ts-expect-error` (only when unfixable), `oxlint-disable` / `eslint-disable` (only where that linter runs and the rule cannot be satisfied), `/// <reference`, `@__PURE__`, `@vite-ignore`, `@jsxImportSource`, `v8`/`c8`/`istanbul ignore`, `prettier-ignore`. Preserve directive string literals such as `"use no memo"`.
   - Python: `#!` shebangs, `# noqa`, `# type: ignore`, `# pragma:`, `# ruff:`, `# fmt:`.
   - CSS: `stylelint-disable` / `prettier-ignore` where active.
2. **Legal and license headers:** Copyright notices, SPDX tags, and required upstream attribution.
3. **External constraints you cannot reshape:** Non-obvious behavior forced by an external library, platform quirk, vendor bug, or wire protocol, ideally with an upstream issue or PR link.

## 4. Strip safely with real parsers

For a handful of files, edit directly. For a whole module or large directory, use a real parser/lexer (never naive regex, which corrupts URLs, raw strings, regex literals, and JSX):
- **Go:** `go/parser` + `go/token` + `go/format` (`gofmt`).
- **TS/TSX/JS:** TypeScript compiler AST (`ts.createSourceFile`), removing empty JSX comment containers (`{/* ... */}`) cleanly as full `JsxExpression` nodes, then run the repo formatter.
- **Python:** stdlib `tokenize` + `ast` (replacing sole-statement body docstrings with `pass`).
- **CSS:** string-aware `/* ... */` tokenizer, then run the repo style linter.

When auditing a large module, you may dispatch scoped read-only workers per `AGENTS.md` to review suppressions and external constraints in parallel.

## 5. Optional enforcement (respect team vs local scope)

Only add a repo-wide lint rule if the user asks to enforce it for the whole team. If the user asks to keep lint rules local to themselves, install a standalone out-of-tree checker (for example in `~/.local/bin/`) and leave all tracked repo linter configs, hooks, and CI untouched.

## 6. Verify and report

Run the repo's real formatters, linters (including new-code/diff linters and architecture/doc-reference tests), typecheck, and targeted unit tests.

Report concrete numbers:
- Files scanned and modified by language
- Comments and lines removed, plus empty doc files deleted
- Exact breakdown of kept comments by category (directives, licenses, external constraints)
- Root-cause fixes made for exposed workarounds or suppressions
- Local checker path and verification output (if created)
