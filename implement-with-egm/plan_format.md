# Plan format

The plan turns the spec's file list into a task graph. Each task is a vertical slice from to-tickets, written with superpowers' test-first steps. Its blocking edges decide what can run in parallel.

Quoted from writing-plans:

> Write implementation plans for an engineer who has not seen this codebase or this spec. Assume they write idiomatic code in the project's language once they know the exact interface and the exact test, and that they will make a reasonable choice wherever the plan leaves one open. What they cannot know is what you decided: which files, which names and signatures, which values from the spec, which tests prove each task. Document those.

The spec already settled the design. The plan does not reopen it. Where the spec is silent, rule and note the ruling in the plan.

## Slicing

Quoted from to-tickets:

> - Each slice cuts a narrow but COMPLETE path through every layer (schema, API, UI, tests): vertical, NOT a horizontal slice of one layer
> - A completed slice is demoable or verifiable on its own
> - Each slice is sized to fit in a single fresh context window
> - Any prefactoring should be done first

Quoted from writing-plans:

> A task is the smallest unit that carries its own test cycle and is worth a fresh reviewer's gate. When drawing task boundaries: fold setup, configuration, scaffolding, and documentation steps into the task whose deliverable needs them; split only where a reviewer could meaningfully reject one task while approving its neighbor.

**Wide refactors.** Quoted from to-tickets: a wide refactor "is one mechanical change (rename a column, retype a shared symbol) whose blast radius fans across the whole codebase." Sequence it as expand, migrate, contract. Expand adds the new form beside the old one. Migrate moves call sites over in batches, each batch its own task blocked by the expand. Contract deletes the old form in a task blocked by every batch.

**Parallel safety.** Tasks with no blocking path between them run at the same time in separate worktrees. They must not modify the same file. If two such tasks need the same file, add a blocking edge between them or move the shared change into a prefactor task that both depend on.

## Header

```markdown
# [Feature] Implementation Plan

**Spec:** [path to the spec in docs/designs/]
**Goal:** [One sentence]
**Integration branch:** egm/<feature>

## Global Constraints

[The spec's project-wide requirements, one line each, with exact values copied verbatim. Every task's requirements include this section.]

## Review Focus

[Up to five inputs or failure modes the spec implies but no task's tests exercise, most likely first. For each line, add the test that pins it to the task that owns the code.]

## Task Graph

[One line per task: `N. <title> — blocked by: <task numbers | none>`]
```

## Task

````markdown
### Task N: [Title]

**Blocked by:** [task numbers, or "None (can start immediately)"]
**Delivers:** [The end-to-end behavior this task makes work, from the user's side. Name the Critical User Journey or Test Seam from the spec it serves.]

**Files:**
- Create: `exact/path/to/file.py`
- Modify: `exact/path/to/existing.py`
- Test: `tests/exact/path/to/test_file.py`

**Interfaces:**
- Consumes: [what this task uses from its blockers, as exact signatures]
- Produces: [what later tasks rely on: exact names, parameter and return types]

- [ ] **Step 1: Write the failing test**

```python
def test_specific_behavior():
    result = function(input)
    assert result == expected
```

- [ ] **Step 2: Run it and watch it fail**

Run: `pytest tests/path/test_file.py::test_specific_behavior -v`
Expected: FAIL with "function not defined"

- [ ] **Step 3: Implement `function(input: InputType) -> ResultType` in `exact/path/to/file.py`**

[One line on the approach when the signature and the test leave a choice.]

- [ ] **Step 4: Run it and watch it pass**

Run: `pytest tests/path/test_file.py::test_specific_behavior -v`
Expected: PASS

- [ ] **Step 5: Commit**
````

Quoted from writing-plans:

> A step is done when the implementer can write exactly one reasonable thing from it. That is the whole requirement: unambiguous, not complete.

> A plan is the set of decisions the implementer cannot make alone. A plan longer than the code it describes has written the code instead.

Tests drive the seams the spec's Test Seams section agreed on. Do not add a new seam the spec did not name.

## Self-review

Run this yourself after writing the plan. It is not a subagent dispatch.

1. **Spec coverage.** Every file in the spec's Detailed Implementation Plan appears in a task. Every Critical User Journey and every Test Seam has a task whose tests exercise it. Add a task for any gap.
2. **Step scan.** Quoted from writing-plans: "Every step must let the implementer write exactly one reasonable thing, and no step may carry more than that: a line that decides nothing is a gap, a function body the signature and tests already determine is a transcript. Fix both."
3. **Interface consistency.** Names and types in each task's Consumes match the Produces of the task that defines them.
4. **Graph check.** Every Consumes points at a task in its Blocked by, directly or through another blocker. The graph has no cycles. Tasks that can run at the same time share no file.
5. **Proportion.** A plan several times longer than the spec is a transcript of the program. Replace bodies with signatures, test names, and assertions.
