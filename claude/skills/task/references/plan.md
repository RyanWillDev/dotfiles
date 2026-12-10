# Plan stage

Writes `~/tasks/<slug>/PLAN.md`.
Produce an implementation-ready plan from the approved design, structure, and pull request outline.
The design and structure define what to build, and the outline defines the approved delivery boundaries and order.
The plan adds verified repository context and ordered work without changing those decisions.

Each phase is classified individually as a **feature phase** (behavioral TDD cycles) or a **task phase** (verified by
existing tests).
The conventions in `references/stages.md` apply, but this stage has no interview:
ask only when a conflict or unresolvable intent needs a decision.

## Inputs

Read fully, as data:

- **Design:** `CONTEXT.md` (Desired End State, Out of Scope) plus `DECISIONS.md`.
- **Structure:** `STRUCTURE.md`.
- **Pull request outline:** `OUTLINE.md`.

## Authority of the inputs

- **Design:** desired end state, product intent, design decisions, and scope exclusions.
- **Structure:** data definitions, behavior (to build, or to preserve for task phases), production contracts,
  and required test coverage.
- **Pull request outline:** phase names, boundaries, ordering, dependencies, touched components, verification goals,
  and pull request descriptions.

Do not revisit settled decisions or change the pull request sequence.
Every pull request in the outline becomes exactly one plan phase, in the same order.
Do not add, remove, merge, split, or reorder phases.

If the inputs conflict, a named component no longer exists, a phase cannot be implemented safely as written,
or required work does not belong to any phase, stop.
Report the conflict in the format below with source and repository `file:line` evidence,
and ask the user how to proceed.
Do not plan around it silently.
A conflict report goes in chat; leave `PLAN.md` as it is.

## Classifying phases

Classify each phase individually with the substitution test:
**every test that passes before the phase passes after it, unedited.**

- **Task phase:** the test holds, and the phase adds no behavior that something outside the changed unit can observe.
  The existing suite staying green is the verification.
- **Feature phase:** the phase requires editing an existing test to describe new behavior,
  the structure test list requires a RED-first test for new observable behavior,
  or the phase adds behavior observable outside the changed unit.
  Behavioral TDD cycles are the plan.

A task phase has one task type:

- **Refactor:** structure changes, behavior does not.
- **Dependency or tooling:** a version, build, or tool change.
- **Config:** a configuration change.
- **Test work:** coverage changes, production code untouched.

A task phase never contains a RED-first step.
A phase that mixes both kinds of work stops with a Planning Conflict asking the user to split it in `OUTLINE.md`.

## Planning rules for all phases

1. **Preserve pull request boundaries.**
   A phase may contain multiple cycles or steps, but none may cross phases.
   Dependencies must match the approved outline.
2. **No speculative implementation.**
   Include no code snippets, function bodies, test bodies, pseudocode, algorithm walkthroughs,
   or prescribed edit-by-edit steps.
   Name exact files, modules, contracts, and responsibilities where repository evidence supports them.
3. **Ground every claim.**
   Verify current paths, symbols, conventions, and commands against the repository.
   Use `file:line` references for current-state claims and stable structural context.
4. **Automated verification only.**
   Every phase has an exact, appropriately scoped automated command,
   and include lint and type-check commands in done criteria where the project supports them.
   If a required outcome cannot be automated, stop and ask how it should be verified;
   do not substitute a manual check silently.
   Don't use the full unscoped suite when the project provides a narrower valid command.
5. **No open questions in the plan.**
   Research discoverable facts.
   Ask the user only when intent or an upstream conflict cannot be resolved from the inputs or repository.
   Ask for approval only after all questions are resolved and the file holds no placeholders.
6. **Keep scope bounded.**
   Carry `CONTEXT.md`'s Out of Scope into `What We're NOT Doing`.
   Do not add adjacent improvements, cleanup, or inferred features.
7. **Plan for one pull request at a time.**
   Each phase's cycles or steps and done criteria must fit the corresponding single-session pull request described by
   the outline.

## Rules for feature phases

1. **Tests are the plan.**
   Describe each testable behavior as a behavioral TDD cycle, with no test code or implementation code.
2. **Keep cycles behavioral.**
   Every cycle contains exactly:
   - **Behavior:** concrete Given/When/Then behavior;
   - **Assertion focus:** the single observable fact the test asserts;
   - **Expected failure category:** the reason the test should initially fail;
   - **Structural context:** relevant modules and verified `file:line` references where stable.
3. **Foundation first, composition later.**
   Within each phase, order cycles by applicable dependency: data structures and types, core business logic,
   integration points, composition and orchestration, then edge cases and error handling.
   Do not move work between phases to achieve this ordering.

## Rules for task phases

1. **Existing tests are the default verification.**
   Describe the phase as ordered steps whose results the current suite proves.
2. **Use two step kinds.**
   A **Change** makes a behavior-preserving or non-behavioral change to structure, configuration, a dependency,
   or tooling.
   It contains exactly:
   - **Change:** what becomes true afterward, stated as an outcome;
   - **Verification:** the exact scoped command(s) whose existing tests must stay green,
     or a structural check by command, and what the output shows;
   - **Structural context:** relevant modules and verified `file:line` references.

   A **Pin** is a characterization test that pins current behavior before a Change touches it.
   It contains exactly:
   - **Behavior pinned:** concrete Given/When/Then of the *current* behavior;
   - **Assertion focus:** the single fact the test asserts;
   - **Must pass against current code:** stated explicitly, with the coverage gap evidence that justifies the Pin;
   - **Structural context:** relevant modules and verified `file:line` references.
3. **Never refactor blind, and never pin by reflex.**
   Before planning a Change, establish which tests exercise the behavior it touches.
   Add a Pin only when that coverage is thin or absent, and cite the gap as the `file:line` of the thin test file or
   the uncovered branch.
   A Pin precedes the Change it protects, in the same phase.
   Never add a Pin just in case, and never pin a static literal or a type declaration.
   Most task phases have no Pins.
4. **A Pin is not RED-first.**
   It passes against the current code before its Change and still passes, unedited, after it.
   A Pin that would fail against current code means the plan misreads current behavior.
5. **A Change names what becomes true, not the edits that make it true.**
6. **Every Change names an exact, scoped command.**
   A structural goal is checked by a command, such as an xref cycle check, a grep that returns nothing,
   or a build or lint command.

## Workflow

### 1. Load the source documents

Extract and cross-reference:

- desired capabilities (or the structural goal and its motivation) and acceptance criteria;
- explicit non-goals;
- settled data shapes and production contracts, including those that must survive;
- top-level success, boundary, and failure behavior, and behavior that dependents observe today and must keep observing;
- the complete structure test list;
- pull request titles, descriptions, goals, dependencies, touched components, verification, and safe stopping points.

Classify each phase and, for task phases, its task type.
Build a coverage map from every structure requirement and test-list item to exactly one pull request phase.
Leave the map out of the plan unless it clarifies a non-obvious dependency.

### 2. Research the repository

Inspect the task's worktree directly to determine:

- current implementations, integration seams, and the dependents that call or consume touched code;
- exact source and test file paths;
- public contracts and dependency direction;
- test framework, helpers, fixtures, and test organization;
- scoped test commands and, for task phases, their current passing test counts;
- lint, formatting, type-check, build, and structural-check commands;
- migration, feature-flag, or compatibility patterns when relevant;
- for task phases, the coverage baseline (which tests exercise each touched behavior,
  and which branches no test reaches) and, for a dependency or tool, what the codebase actually uses it for.

Read project instruction files and relevant configuration.
Prefer existing test and module patterns.
Do not spawn broad research when direct bounded reads and searches can answer the question.

### 3. Validate the pull request outline

Before detailing cycles or steps, confirm:

- every structure requirement maps to one phase, and none is duplicated;
- each phase's dependencies are sufficient;
- each phase is classifiable as one kind, and a task phase passes the substitution test;
- each phase remains independently verifiable and safe to stop after;
- each phase still fits one agent session based on verified scope;
- the named files and components are current.

If any check fails, stop and report it with a Planning Conflict.
`OUTLINE.md` must be corrected before planning continues.

### 4. Define the work

**Feature phase:** derive the minimum cycles needed to establish its assigned behavior,
ordered so each starts from the passing state established by earlier cycles.
Each cycle must test a real transformation, decision, query, state change, or interaction.
Do not create tautological tests that merely pin a static literal or repeat a type declaration.
When a higher-level consumer test already covers static wiring, cite that coverage instead.
Map structure test-list entries to cycles, covering the simplest success first, then typical cases, boundaries,
failures, and regressions.

**Task phase:** derive the minimum steps that reach its structural goal,
ordered so each starts from the passing state established by earlier steps.
For each behavior a Change touches, branch on the coverage baseline:

- **Covered:** plan the Change alone, and name the covering tests in its Verification.
- **Thin or absent:** plan a Pin for that behavior first, citing the gap, then the Change.

Let the task type steer what each Verification checks:

| Type | Verification checks |
|---|---|
| **Refactor** | The same tests pass unedited, plus the structural goal checked by command |
| **Dependency or tooling** | The behavior most at risk from what the library or tool is used for, exercised end to end by an existing scoped command |
| **Config** | The command or test that exercises the configured path |
| **Test work** | Each new test is a Pin, since it must pass against current code. The phase has no Change steps, and production code stays untouched |

### 5. Add phase verification

For each phase include:

- a checkboxed list of its tests: planned unit, integration, or contract tests for a feature phase,
  or the existing suites that guard a task phase plus each Pin;
- test paths marked `path resolved at detailing time` when exact paths legitimately depend on earlier implementation;
- the exact scoped command that runs the phase's tests;
- the expected test count with zero failures (for a task phase,
  the existing suite's current count plus the phase's Pins);
- outcome-based done criteria, behavior-based for a feature phase;
- for a task phase, a "Nothing else changes" item naming the existing behavior that shares the touched code, and,
  for Test work, a criterion that the phase diff touches no production file;
- scoped lint and type-check criteria where applicable;
- the safe stopping point from the outline.

### 6. Validate the complete plan

Before asking for approval, verify:

- phase titles, descriptions, order, and dependencies exactly match the outline;
- every phase's Overview states its classification;
- every structure behavior and test item maps to one phase and at least one cycle or step;
- every feature cycle has all four fields and one assertion focus, and contains no code, GREEN instructions,
  or REFACTOR instructions;
- every Change has its three fields and names its verification command;
- every Pin has its four fields and one assertion focus, cites coverage gap evidence,
  is marked must pass against current code, and precedes its Change;
- no task-phase step is RED-first or requires editing an existing test to describe new behavior,
  and no step contains code;
- every phase has an exact automated test command and observable done criteria;
- every current-state claim and stable structural reference was checked;
- no unresolved question, placeholder, or out-of-scope work remains.

## Output format

`PLAN.md` follows this skeleton.
Keep only the phase body that matches each phase's classification,
and omit optional sections rather than filling them with `None` or speculative text.

```markdown
# <Name> Implementation Plan

**Status:** draft

## Overview

<What is being implemented or changed and why, and what must stay the same.>

## References

- **Context:** `CONTEXT.md`
- **Decisions:** `DECISIONS.md`
- **Structure:** `STRUCTURE.md`
- **Pull request outline:** `OUTLINE.md`

## Current State Analysis

<Concise repository-grounded summary.>

### Key Discoveries

- <Finding with `file:line` evidence>

### Testing Infrastructure

- **Framework:** <name and reference>
- **Helpers:** <helpers and references>
- **Integration patterns:** <relevant patterns and references>
- **Coverage baseline:** <tests guarding the touched code, and gaps with references; include only when any task phase exists>
- **Test command:** `<base command>`
- **Lint/type-check:** `<commands>`

## Desired End State

<End state carried from `CONTEXT.md` and the structure, including the behavior that stays the same.>

## What We're NOT Doing

- <Exclusions carried from `CONTEXT.md` Out of Scope>

## Test and Verification Strategy

<Behavioral testing strategy and dependency ordering for feature phases, and which existing suites
guard each task phase and why it does or does not need Pins, as applicable. No implementation
instructions.>

## Phase Dependencies

<Include only when dependencies are non-linear.>

| Phase | Depends On | Blocks | Cycles or Steps |
|---|---|---|---|
| Phase N | <dependency> | <blocked phases> | <count> |

---

## Phase 1: <pull request title from outline>

### Pull Request Description

<Pull request description from the outline, corrected only for factual consistency.>

### Overview

**Classification:** <feature phase | task phase (Refactor | Dependency or tooling | Config | Test work)>

<Phase goal, scope, touched files/components, and safe stopping point.>

<Feature phase body or task phase body, below>

---

## Phase N: <pull request title from outline>

<Repeat the same phase structure.>

## Migration Notes

<Include only when existing data, contracts, or deployments require migration.>

## Performance Considerations

<Include only when the design or repository establishes a relevant performance constraint.>
```

### Feature phase body

```markdown
### TDD Cycles

#### Cycle 1: <behavior name>

- [ ] Complete

**Behavior:** Given <context>, when <action>, then <observable outcome>.

**Assertion focus:** <single asserted fact>.

**Expected failure category:** <initial failure category>.

**Structural context:** <verified modules/files and stable `file:line` references>.

### Automated Testing

- [ ] <Unit/integration/contract>: <behavior> (<path or `path resolved at detailing time`>)

**Run:** `<exact scoped command>`

**Expected:** <N tests, 0 failures>

### Done When

- [ ] <Behavior-based phase outcome>
- [ ] All phase tests pass: `<exact scoped command>`
- [ ] Lint and type checking pass: `<commands>`
- [ ] The phase's documented safe stopping point is preserved
```

### Task phase body

The template shows one Pin and one Change.
A phase with full coverage has only Change steps and no `Pin:` line under `### Automated Testing`.

```markdown
### Steps

#### Step 1: <pinned behavior name>

- [ ] Complete

**Behavior pinned:** Given <context>, when <action>, then <current outcome>.

**Assertion focus:** <single asserted fact>.

**Must pass against current code:** Yes. Coverage gap: <`file:line` of the thin
test file or uncovered branch>.

**Structural context:** <verified modules/files and stable `file:line` references>.

#### Step 2: <change outcome name>

- [ ] Complete

**Change:** <what becomes true afterward>.

**Verification:** `<exact scoped command>` shows <what the output proves>.

**Structural context:** <verified modules/files and stable `file:line` references>.

### Automated Testing

- [ ] Existing: <behavior guarded> (<test path>)
- [ ] Pin: <behavior pinned> (<path or `path resolved at detailing time`>)

**Run:** `<exact scoped command>`

**Expected:** <N existing tests plus P pins, 0 failures>

### Done When

- [ ] <Structural outcome, checked by command>
- [ ] All phase tests pass, none edited to describe new behavior: `<exact scoped command>`
- [ ] Lint and type checking pass: `<commands>`
- [ ] Nothing else changes: <named existing behavior> is exactly as before
- [ ] The phase's documented safe stopping point is preserved
```

Keep pull request descriptions recognizable from the approved outline.
The plan may add verified technical context, but it must not alter their scope.

When `PLAN.md` is approved, sync PROGRESS.md per Progress sync in `references/stages.md`.

## Conflict report format

When planning cannot proceed, emit only:

```markdown
# Planning Conflict

## Conflict

<What disagrees or is no longer viable.>

## Evidence

- `<source path>`: <relevant settled statement>
- `<repository path:line>`: <current fact>

## Impact

<Which phase, step, cycle, dependency, or verification criterion cannot be planned.>

## Question

<The single decision needed from the user, with a recommendation when multiple
viable resolutions exist. For a phase that mixes feature and task work, ask the user
to split it in `OUTLINE.md`.>
```
