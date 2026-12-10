# Outline stage

Writes `~/tasks/<slug>/OUTLINE.md`.
Turn the approved design and structure into a concise, phased outline of logical pull requests.
Interview the user until the phase boundaries, ordering, and verification strategy are settled.
The conventions in `references/stages.md` and the Interview protocol in `references/interview.md` apply throughout.

This is a skeleton, not an implementation plan.
Target approximately two pages maximum.

## Rules

1. **Read both inputs completely.**
   The design (`CONTEXT.md` plus `DECISIONS.md`) defines intent and scope, and `STRUCTURE.md` defines contracts,
   behavior, and tests.
   Treat their decisions as settled unless they conflict.
2. **What counts as a fork.**
   A choice that materially changes pull request boundaries, ordering, compatibility, rollout,
   or what proves a phase complete.
3. **Make every phase a valid pull request.**
   Each phase must:
   - deliver one coherent change;
   - be completable in a single agent session;
   - be independently verifiable;
   - leave the system working if no later phase is completed;
   - preserve compatibility or explicitly include the migration needed to make the stopping point safe;
   - have a pull request description.
4. **Stay at outline depth.**
   Do not include code snippets, implementation pseudocode, function bodies, detailed file changes,
   line-by-line instructions, or TDD cycles.
   Name files and components touched in each phase, but names only.
5. **Minimize and order phases.**
   Prefer the smallest number of reviewable pull requests that satisfy the rules.
   Favor foundation first and composition later, using this sequence when applicable:
   1. data structures and types;
   2. core business logic;
   3. integration points;
   4. composition and orchestration;
   5. edge cases and error handling.

   Prefer small horizontal slices by layer or component so each pull request stays focused and touches the narrowest
   practical surface.
   This sequence is a default, not permission to create an incoherent or unsafe phase:
   combine or reorder work when required for independent verification or a working stopping point.
   Use a vertical slice only when a horizontal boundary cannot produce a coherent, independently verifiable,
   safe pull request.

## Phase 1. Load and validate inputs

Read `CONTEXT.md`, `DECISIONS.md`, and `STRUCTURE.md` fully.
Extract:

- desired end state and acceptance criteria (`CONTEXT.md` Desired End State);
- settled design decisions and scope exclusions (`DECISIONS.md`, `CONTEXT.md` Out of Scope);
- data definitions, behavior, signatures, and test list;
- named files, components, boundaries, and dependencies;
- migration, compatibility, rollout, and operational constraints.

If the inputs conflict, do not invent a resolution.
Identify the conflict with source references and ask which one governs.

## Phase 2. Research the repository

Inspect only what is needed to ground the outline:

- current component and package boundaries;
- dependency direction and integration seams;
- existing test organization and exact verification commands;
- CI, migration, feature-flag, and compatibility conventions when relevant;
- whether named files and components still exist.

Repository facts may change how phases can be divided, but do not use them to silently revise settled product or
structural decisions.

## Phase 3. Draft the dependency graph

Map the required work into the minimum ordered set of safe pull requests.
Start with foundational definitions, proceed through business logic and integrations,
and defer composition plus edge-case hardening until their prerequisites exist.
For every candidate phase, establish:

- the coherent outcome delivered;
- prerequisite phases;
- files and components touched, by name only;
- observable automated and, where necessary, manual verification;
- why the repository remains valid at that stopping point;
- whether the work fits one agent session.

Split a candidate phase if it cannot fit one session or has multiple independently reviewable outcomes.
Prefer splitting at layer or component boundaries to keep the pull requests small and focused.
Merge candidates that are not useful, safe, or verifiable on their own.
A horizontal foundation or setup phase is valid only when it is itself a safe, logical,
and independently verifiable pull request.

## Phase 4. Run the rounds

The first turn creates `OUTLINE.md` as a draft holding the complete current proposal,
with every unresolved fork marked inline by its handle.
Pull request descriptions may be omitted until the sequence is settled.
Titles and descriptions follow "PR descriptions" in [the PR Story skill](../../pr-story/SKILL.md),
which publishes them later; read it before writing them.
If the ticket is still unknown, use `<TICKET_ID>` in the draft and resolve it before publishing.
Leave the repo's PR template out, because `pr-story` frames the description in it at publish time.
Include every current belief as a reviewable claim rather than hiding assumptions.
Draft phases use these fields:

```markdown
### Phase 1: <name>
- **Outcome:** <coherent result>
- **Touches:** <file/component names only>
- **Depends on:** <phase or Nothing>
- **Verification:** <observable checks and exact commands where known>
- **Safe stopping point:** <why the system remains working>
- **Session fit:** <brief reason this fits one agent session>
```

Then ask the frontier one question per turn, per the Interview protocol.

## Phase 5. Process feedback

- Apply requested splits, merges, reordering, scope corrections, and verification changes to the draft,
  then present the next question.
- When an answer reopens a decision, provisional marks cover every phase that depends on it.
- If feedback reveals a conflict with the design or structure,
  pause decomposition and ask for resolution rather than changing the source decision yourself.
- Approval follows Approval and reopening in `references/stages.md`.

## Phase 6. Complete the outline

Ask for approval only when:

1. every handle has an answer;
2. the design and structure inputs agree, or their conflicts have been resolved;
3. dependencies and phase boundaries are settled;
4. every phase is coherent, independently verifiable, safe to stop after, and small enough for one agent session;
5. every required behavior belongs to a phase;
6. the whole outline remains approximately two pages or less;
7. the file holds no inline forks and every phase has its pull request description.

The completed `OUTLINE.md` contains only this document:

```markdown
# Pull Request Outline: <feature name>

**Status:** draft

<One or two sentences describing the outcome and number of pull requests.>

## Phase 1: <pull request title>

**Goal:** <one sentence>

**Pull request description:**
- **What and why:** <the outcome in two or three sentences>
- **Not in this PR:** <what a reviewer might expect but won't find, and which phase carries it>
- **Verify:** <exact commands, plus manual steps only when automated checks don't prove the outcome>

**Touches:** <file and component names only>

**Depends on:** Nothing

**Verification:**
- **Automated:** `<exact command>`: <observable result>
- **Manual:** <observable check, only when needed>

**Safe stopping point:** <why merging only through this phase leaves the system
working and compatible>

## Phase N: <descriptive pull request title>

<same fields>

## Sequencing Rationale

<Briefly explain why this order is required and why the boundaries produce logical,
single-session pull requests.>
```

Use multiple automated or manual verification bullets only when necessary.
Omit manual verification when automated checks fully establish the phase outcome.

When the gates and the final self-check pass, tell the user and recommend approval.
The user can ask for revisions, approve, or stop.
If feedback opens a fork, return to the questions and ask for approval again only after the fork is settled.
If approval includes outline-changing feedback, revise and ask for approval again.

## Self-check

Before every turn, besides the self-check in `interview.md`:

- The draft reflects all settled feedback.
- No candidate phase exceeds one session or leaves a broken stopping point.

Before asking for approval:

- It is approximately two pages or less.
- It contains no code snippets or detailed file changes.
- Every phase names touched files and components only.
- Every phase is a logical pull request with its own description.
- Every phase has independent verification and an exact command where available.
- Every phase is safe to stop after and completable in one agent session.
- Dependencies are explicit and every required behavior is covered once.
- The sequence favors types and data, business logic, integrations, composition, then edge cases,
  except where safety or independent verification requires otherwise.
