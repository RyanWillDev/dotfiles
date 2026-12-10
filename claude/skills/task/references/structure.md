# Structure stage

Writes `~/tasks/<slug>/STRUCTURE.md`.
Interview the user until the two of you share one precise understanding of the solution's structure,
then settle that understanding in `STRUCTURE.md`.
The conventions in `references/stages.md` and the Interview protocol in `references/interview.md` apply throughout.

The structure has four dependent layers: data definitions, top-level behavior, production signatures,
and a behavioral test list.
Work through their unresolved decisions in that order.
Do not turn uncertainty into structure nobody reviewed.

Say what you think.
Everything you believe, find, or remain unsure about goes into the draft so the user can correct it before it is
approved.

## Stage rule

**Structure is not implementation.**
Data shapes, behavior, contracts, preconditions, postconditions, and observable tests belong here.
Function bodies, class implementations, test code, and phase plans do not.

## Phase 1. Load the inputs

Read `CONTEXT.md` and `DECISIONS.md` fully, plus any ticket, research, or design notes they point to.
A ticket describes required work, research describes the current code, and decisions may hold settled intent.
All are inputs to one interview, and none is permission to skip an unresolved structural fork.

If they are too thin to say what is being built, ask what is being built and recommend the smallest precise behavior
description available.
End the turn.

## Phase 2. Build the structure tree

Model the work as a dependency tree:

1. **Data definitions**: GraphQL types, schemas, records, structures, aliases,
   and other data shapes that are added or changed.
2. **Top-level behavior**: actors and components, boundaries, decisions, state changes, success paths,
   and failure paths using those data shapes.
3. **Production signatures**: modules, classes, functions, methods, and contracts required to realize that behavior.
4. **Test list**: smallest observable new or changed behaviors implied by all prior layers.

Ask the frontier one question per turn, as the Interview protocol describes.

### Find facts yourself

Inspect the task's worktree to determine languages, conventions, existing definitions, component boundaries,
public APIs, call paths, and test style.

- If you can name a file, read it directly.
- If you need to search, use a bounded search by directory, glob, symbol, or concept.
- Ground the structure in what the code does today.
  Don't use repository research to choose an unresolved product or design fork for the user.
- If the repository cannot answer a factual question, state that as a claim and explain the resulting risk.

## Phase 3. Run the rounds

The first turn creates `STRUCTURE.md` as a draft holding your current understanding, concise enough to review.
Besides the four sections of the final format below, the draft may carry three working sections:

- `## Current State`: relevant facts with `path:line` references.
- `## Desired End State`: observable end state and acceptance criteria as currently understood.
- `## Out of Scope`: exclusions as currently understood.

Write a claim into each section you can responsibly make one for, and mark each genuine fork inline with its handle.
Omit a section only when its prerequisites are too unsettled to make any claim about it.

When a working section settles:

- Move `Desired End State` and `Out of Scope` into `CONTEXT.md` as `## Desired End State` and `## Out of Scope`,
  and delete them from the draft.
- Move confirmed `Current State` facts into `CONTEXT.md` Key Files or Notes, and delete the section.

Chat then carries only the current question and a one-line pointer, per the Interview protocol.

## Phase 4. Process feedback

| Feedback | Action |
|---|---|
| Answers the current question | Edit the draft to settle that handle, recompute the frontier, and present the next question, if one exists |
| Contradicts an earlier answer | Provisional marks cover every definition, behavior, signature, or test downstream of the reopened decision |
| Revision feedback on the complete document | Apply factual or wording corrections directly. If it opens a fork, return to the questions and mark what is provisional |
| Approval | Follow Approval and reopening in `references/stages.md` |

## Phase 5. Complete the structure

Do not ask for approval until all of these gates hold:

1. The frontier is empty.
2. Every handle raised during the stage has an answer.
3. Every material fact available from the record or repository has been looked up.
4. No part of the structure rests on an unstated assumption.
5. Every acceptance criterion maps to top-level behavior and at least one test.
6. Every signature and test uses settled data shapes and behavior.
7. `CONTEXT.md` has both `## Desired End State` and `## Out of Scope`,
   and `STRUCTURE.md` holds no working sections or inline forks.

When the gates and the final self-check pass, tell the user and recommend approval.
The user can ask for revisions, approve, or stop.

Use the codebase's language and syntax.
Use `diff` when the point is a change to an existing shape, signature, or call tree.
Don't wrap the whole document in a code fence; use fenced blocks only for embedded Mermaid, diffs, definitions,
or signatures.

The first line is `# Structure`, followed by the status field.
Every top-level section heading is `##`, and headings inside one are `###` or deeper.

````markdown
# Structure

**Status:** draft

## Data Definitions

### <topic>
<data definitions only: GraphQL types, database schemas, structures, types, etc.>

## Top-level Behavior

### Diagram
```mermaid
<top-level behavior diagram>
```

### Summary
<Very brief summary of the diagram.>

## Signatures

### Call Tree
<Simple call-tree or call-stack diagram; use diff for a changed tree.>

### Signatures
<Production component signatures and documentation only. Include preconditions and
postconditions. Add docstrings only for public components. No implementation and no
test signatures.>

## Test List

[ ] Given <specific initial context>, when <action occurs>, then <observable result>

[ ] Given <specific initial context>, when <action occurs>, then <observable result>
````

### Data definition requirements

- Include only data definitions that are added or changed.
- Do not include functions, classes, or implementation in this section.
- Organize definitions by topic.

### Behavior requirements

- The Mermaid diagram shows top-level behavior rather than implementation detail.
- Include relevant success, boundary, and failure flows settled during the interview.
- Ensure the summary is brief and agrees with the diagram.

### Signature requirements

- Include production code only: modules, functions, classes, methods, or equivalent.
- Include signatures, public documentation, preconditions, and postconditions only.
- Include no function bodies or other implementation.
- The call tree and signatures must agree with the behavior diagram.

### Test-list requirements

- Include new or changed behavior only.
- Use Given-When-Then notation and concrete observable outcomes.
- Cover the simplest success first, then typical cases, boundaries and edge cases, failures,
  and regressions for reported bugs where applicable.
- Order tests from simplest to most complex for incremental implementation.
- Keep items brief and behavior-focused; do not prescribe implementation or include test code.
- Use `[ ]` for not implemented and `[x]` only when repository evidence establishes that the behavior already passes.
  `[?]` is allowed while the file is a draft, but no unresolved clarification may remain at approval.

After feedback on the complete document:

- If it only corrects wording, a reference, or how a settled decision was recorded, apply it and ask for approval again.
- If it creates or reopens a decision, return to the questions.
  Ask for approval again only after the frontier is empty.
- If approval includes structure-changing feedback, revise and ask for approval again.

## Self-check before asking for approval


- All seven completion gates hold.
- Definitions contain data shapes only.
- The diagram represents all settled top-level flows.
- Signatures contain contracts but no implementation.
- Every changed behavior has at least one ordered Given-When-Then test.
- No unresolved questions, implementation code, test code, or phase plan appears.
