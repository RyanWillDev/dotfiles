---
name: task
description: Start work on a new task or ticket by creating an isolated git worktree, feature branch, and task record; finish a task (remove its worktree, archive its record); or list ongoing tasks. Invoke on /task, when the user says to start/begin/finish/wrap up a ticket, feature, or task, or asks what tasks are in progress/ongoing/active. Also runs the planning stages /task structure, /task outline and /task plan (design structure, pull request outline, implementation plan for the current task) and /task design (regenerates DESIGN.md).
hooks:
  UserPromptSubmit:
    - hooks:
        - type: command
          command: |
            jq -n '{hookSpecificOutput:{hookEventName:"UserPromptSubmit",additionalContext:"If this session is working on a task from the task skill, make any record edits before writing any reply text. Update CONTEXT.md, PROGRESS.md, or DECISIONS.md in ~/tasks/<slug>/ only for what this turn settles (decisions, status changes, confirmed facts); unsettled findings and open questions go in SCRATCHPAD.md as resume notes, except that a draft STRUCTURE.md, OUTLINE.md, or PLAN.md may hold unsettled content. If nothing needs updating, or no task is in progress, just reply."}}'
---

# Task

Sets up a task directory at `~/tasks/<slug>/` that holds every document pertaining to the task
and, for each git repo the task touches, a worktree of that repo at `~/tasks/<slug>/<repo>/`.
Code and notes sit in one tree, and the record sits beside the worktrees rather than inside them,
so removing a worktree doesn't touch it. This is the durable record for the task, not Claude's memory: any
new session (yours or another) must be able
to pick up the task from these files alone, and a human must be able to audit them without
any tool.

These documents are artifacts: the primary way to capture and share information with the
user, not just an internal log written for a future session. Markdown files and Mermaid diagrams
are the default, but reach for whatever format communicates best — a table, an ASCII sketch,
an exported data file, anything else useful — rather than forcing everything into prose.

Most tasks are coding-adjacent enough to also warrant `software-design-philosophy` (code-shape
decisions) and `solution-design-practice` (the design work before code exists — problem
statements, decision matrices). Consider both when starting a task; skip only when the task is
clearly outside their scope.

The record splits by audience:

- **`CONTEXT.md`, `PROGRESS.md`, `DECISIONS.md`** — the audit trail. Write these plainly —
  run drafts through `writing-for-humans` before saving. Unsettled findings and
  open threads stay out of them until settled; those go in `SCRATCHPAD.md` instead.
  - **`CONTEXT.md`** — what the task is: ticket summary, key files, links, constraints, and —
    when the problem isn't already obvious from the ticket — a problem statement (see
    `solution-design-practice`). Read this first to get oriented.
  - **`PROGRESS.md`** — a todo list: what's done, what's current, what's next, at the phase level. Once a plan is approved, step-level status lives in `PLAN.md`. Completed items stay, never deleted — it's the record of how the task moved, not just its state.
  - **`DECISIONS.md`** — an append-only decision log: what was decided and why, in the style of a lightweight ADR. Never edit or delete a past entry; if a decision is reversed, add a new entry that says so.
  - **`GLOSSARY.md`** (optional, ad hoc) — not one of the four created at setup. Add it later,
    directly in `~/tasks/<slug>/`, only once the task's vocabulary is actually ambiguous enough
    to need it (see `solution-design-practice`). One definition per term, in one place; no
    fixed template. Fix or drop an entry the moment it stops fitting rather than let it go stale.

  The planning stages (see Planning stages) add more files to the record:

  - **`STRUCTURE.md`, `OUTLINE.md`, `PLAN.md`** — one per stage,
    each starting with its heading and a `**Status:** draft` or `**Status:** approved` field.
    They describe current understanding and are edited in place.
    A stage file in `draft` status may hold unsettled content,
    an exception to the rule that unsettled material goes in `SCRATCHPAD.md`.
    Open questions and leads not yet reflected in the draft still go in `SCRATCHPAD.md`.
  - **`DESIGN.md`** — a generated, human-friendly view of what's being built and why; see `references/stages.md`.
  - **`CONTEXT.md`** also gains `## Desired End State` and `## Out of Scope` sections,
    added by the structure stage when its rounds settle them.

  A subtask with real weight of its own gets its own `CONTEXT.md`/`DECISIONS.md` under
  `subtasks/<slug>/` (see Maintaining, below) — so reviewing one piece of the plan doesn't
  require reading the whole task.

  Reach for a Mermaid diagram in `CONTEXT.md` or a `DECISIONS.md` entry any time it'll show
  architecture, flow, or the relationship between files or components more clearly than
  prose would (syntax in Reference) — it renders in most markdown viewers and still reads
  fine as plain text otherwise, no tool required, same as everything else in the record.
- **`SCRATCHPAD.md`** — resume notes: a dense handoff written for the next agent session
  picking up the task, optimized for it to load context cheaply. Shorthand is fine; no
  `writing-for-humans` pass. Holds what isn't settled enough for the other three: findings
  from checks and subagents, facts the user clarified, proposals under discussion, open
  questions, leads not yet checked. Record what was found and what's still open, not how the
  current session got there. Don't move things out of it into the other
  three unless they've become a real fact, a real decision, or a real status change.

The user can also start a task without Claude: `prefix g` in tmux (or `~/dotfiles/bin/task-start <ticket-link-or-slug>`
from a shell) creates the record and opens a tmux session named `<slug>` in `~/tasks/<slug>/`, with no worktrees,
and starts `claude '/task <slug>'` in it. That session finds the record (step 2), fills in what's missing, and adds
worktrees for whichever repos the task needs (step 5).

Invoking this skill registers a `UserPromptSubmit` hook (in frontmatter above) for the rest
of the session. Alongside every user prompt it adds a reminder as context you see: if this
session is working on a task, update `CONTEXT.md`, `PROGRESS.md`, or `DECISIONS.md` in
`~/tasks/<slug>/` for what the turn settles, before writing any reply text. Doing the edits
first keeps the reply the last thing in the turn; a `Stop` hook would reopen the turn after
the reply and leave bookkeeping output below it. The hook doesn't know the slug; you do, from
the `/task` invocation in this conversation. If a session resumes without it, run
`/task <slug>` again.

## Steps

1. **Derive the slug and branch name** from the invocation argument.
   - Ticket-shaped (`[A-Za-z]+-[0-9]+`, e.g. `abc-42`, `ABC-42`): uppercase it for the slug and branch — `ABC-42` — regardless of the case given.
   - Free-text description, no ticket: compress it to a short kebab-case slug, 2–4 words, that still reads as the task — not a full slugified sentence (e.g. "fix the bug where login redirects to the wrong page after SSO" → `fix-login-redirect`).
   - Ticket link (alone, or after the slug as `task-start` passes it, e.g. `ABC-42 https://…/browse/ABC-42`): the key in the link is the ticket, uppercased as above. Use the link as the `CONTEXT.md` Ticket link and read the ticket (`jira-acli` for Jira) to fill in the Summary in step 4.
   - No argument: ask what the task is before continuing.

   Branch name is always `feature/<slug>`, in every repo the task touches.

2. **Check for a pre-existing task** at `~/tasks/<slug>/` or `~/tasks/archive/<slug>/`. Never overwrite existing record files.
   - **Archived:** reopen it first. If the shell is inside the archived record, `cd ~/tasks` before the move and `cd ~/tasks/<slug>` after it; `mv ~/tasks/archive/<slug> ~/tasks/<slug>`, add `**Reopened:** <date>` to the `CONTEXT.md` header fields, and add a "Task reopened" entry under Current in `PROGRESS.md`. Then treat it as active.
   - **Active:** resume it instead of creating anything. For each `Worktree` in `CONTEXT.md` that isn't `none` and is missing, recreate it with step 5's script, which reattaches to `feature/<slug>` if the branch survived. If `CONTEXT.md`'s Summary is still the template placeholder (the user started the task with `prefix g`), continue from step 4; otherwise skip to step 6.

3. **Create the record** with the setup script:
   ```
   ~/dotfiles/bin/task-start <slug> --no-session
   ```
   It creates `~/tasks/<slug>/` with `CONTEXT.md`, `PROGRESS.md`, `DECISIONS.md`, and `SCRATCHPAD.md` from `templates/`, filling in Ticket and Started.
   `--no-session` keeps it from switching the user's tmux client.
   If it fails, report the error and stop rather than recreating its work by hand.

4. **Fill in `CONTEXT.md`** from whatever is known now: the ticket summary or the user's own description under Summary, nothing invented.
   Delete the Problem Statement section unless the task's problem isn't already clear from the ticket.
   `PROGRESS.md`, `DECISIONS.md`, and `SCRATCHPAD.md` stay as the script wrote them; don't invent a first decision or note.

5. **Add a worktree for each repo the task needs.** Pick them from what's known: a repo the user named, the repo
   the session was started in (`git rev-parse --show-toplevel`), or one the ticket clearly points at. Repos live under
   `~/Projects/` and `~/Projects/tools/`. If it's unclear, ask; if the task needs no repo, add none and leave
   Location/Branch/Worktree as `none`. A repo that only becomes relevant later gets added the same way then.

   For each repo, with `<root>` its checkout and `<repo>` its basename:
   ```
   ~/dotfiles/bin/task-worktree-add <root> <slug>
   ```
   It creates `~/tasks/<slug>/<repo>` on `feature/<slug>`, branching from `<root>`'s current `HEAD`, or attaching to
   `feature/<slug>` if that branch already exists. It then seeds the worktree with APFS clones of `<root>`'s gitignored
   `deps`, `_build`, `.expert/build`, `node_modules`, and `priv/plts` (at any depth; never `.expert/indexes`, which is keyed by absolute path), so the worktree skips the fresh fetch,
   compile, PLT build, and install. The seed is a starting point, not a guarantee: if `<root>`'s artifacts don't match
   the branch's lockfile, the usual `mix deps.get` or package install still runs, just incrementally.
   If the script fails, report the error and stop rather than recreating its work by hand.

   Then record it in `CONTEXT.md`: replace the `none` Location/Branch/Worktree fields for the first repo, and add another Location/Worktree pair for each further one.

6. **Report** the record path (plus branch and worktrees, if any). `cd ~/tasks/<slug>` and work from there for the rest of the session.
   The task directory isn't a git repo, so run git, build, and test commands from inside a worktree
   (`cd <repo> && ...` or `git -C <repo> ...`).

## Completion criterion

`~/tasks/<slug>/` exists with all four of `{CONTEXT,PROGRESS,DECISIONS,SCRATCHPAD}.md` and a filled-in Summary;
each repo the task needs has a worktree on `feature/<slug>` (new or reattached) at `~/tasks/<slug>/<repo>`, recorded in `CONTEXT.md`;
and the user has been told where they are.

Each planning stage is complete when its stage file exists with `**Status:** approved`,
a DECISIONS.md entry points at it, `DESIGN.md` has been regenerated, and its PROGRESS.md item is in Done.
Structure additionally requires `## Desired End State` and `## Out of Scope` in `CONTEXT.md`.
Plan additionally requires one Todo item per phase in PROGRESS.md, each linking to its section in `PLAN.md`.
`/task design` is complete when `DESIGN.md` has been rewritten from the current sources.

## Maintaining the record after setup

This is the task's memory — not the assistant's. Every session working on this task, including this one, keeps it current:

- **CONTEXT.md** — update whenever a new fact worth resuming from surfaces: a file that turned out to matter, a constraint discovered mid-task, a linked ticket. Edit in place; it describes current understanding, not history.
- **PROGRESS.md** — move items between Todo / Current / Done as work actually moves. Never delete a Done entry. When a Todo or Current item turns out to have real steps, break it into subtasks: nested `- [ ]` lines under it, added as soon as the breakdown is known rather than after the fact. Check off each subtask independently as it's done; the parent only moves to Done once every subtask under it is checked. PROGRESS.md stays the one place to see status at the phase level; once a plan is approved, step-level status is in PLAN.md (see Planning stages).
- **Subtask docs** — when a subtask accumulates enough of its own context or decisions that burying them in the parent's `CONTEXT.md`/`DECISIONS.md` would make either harder to review, give it `subtasks/<subtask-slug>/CONTEXT.md` and `DECISIONS.md` (same format and rules as the parent's, scoped to just that subtask) and link them from its PROGRESS.md line. Most subtasks don't need this — it's for the ones with real weight, so a person picking up just that piece can read its own docs instead of the whole task's.
- **DECISIONS.md** — append a new entry the moment a real decision gets made (a choice between approaches, a tradeoff accepted, a constraint that shaped the plan) — not for routine steps that only have one reasonable way to do them. For a decision weighty enough to warrant comparing multiple approaches side by side, build the matrix per `solution-design-practice` and fold it into the entry (template below) rather than skipping straight to a conclusion.
- **SCRATCHPAD.md** — add to it whenever something surfaces that the next session would need to resume and that isn't settled enough for the other three: a check's result, a subagent's findings, a user clarification, a proposal on the table, a question opened, a lead to check later. Date each entry. This is not read for audit; the other three are. If something there turns out to matter for resuming or auditing the task, promote it into `CONTEXT.md`, `PROGRESS.md`, or `DECISIONS.md` — don't leave the audit trail depending on the scratchpad.
- **Another repo** — if the task turns out to need a second repo, add its worktree with step 5's script as another sibling `~/tasks/<slug>/<repo>/`, and add a `Location`/`Worktree` pair for it to `CONTEXT.md`.
- The record lives in `~/tasks/<slug>/` (moved to `~/tasks/archive/<slug>/` once finished), beside the worktrees rather than inside them, so it never pollutes a branch's diff and survives worktree removal. Open the files directly, no tooling required.

## Planning stages

Three stages take a task from idea to implementation plan, in this order: **structure**, **outline**, **plan**.
`/task design` regenerates `DESIGN.md` from the record.
Each runs on the task in this session (the slug is known from the `/task` invocation) and takes no path arguments,
because inputs come from the record.
If no task is active, say so and ask which one.
Planning stages need a task record but not a ticket, repo, or worktree:
a task can be a sandbox for ideas that should persist.

Every subcommand below first loads [`references/stages.md`](references/stages.md)
(shared conventions, approval, PLAN-to-PROGRESS sync, DESIGN.md generation), then its own reference.

| Subcommand | Writes | Also load | Needs `approved` first |
|---|---|---|---|
| `/task structure` | `STRUCTURE.md` | [`structure.md`](references/structure.md), [`interview.md`](references/interview.md) | nothing |
| `/task outline` | `OUTLINE.md` | [`outline.md`](references/outline.md), [`interview.md`](references/interview.md) | `STRUCTURE.md` |
| `/task plan` | `PLAN.md` | [`plan.md`](references/plan.md) | `OUTLINE.md` |
| `/task design` | `DESIGN.md` | nothing | nothing |

If the prior stage file isn't `approved`, say so and stop.
Starting a stage adds a Current item to PROGRESS.md.
Once a plan is approved, cycle and step checkboxes live only in `PLAN.md`,
so a progress question reads both files and answers at both granularities, e.g. "Phase 2 of 4, step 3 of 6".

## Finishing a task

On `/task done <slug>`, in order:

1. **Remove each worktree** listed in `CONTEXT.md` (skip any `Worktree` that's `none`). If the shell is inside one, `cd ~/tasks/<slug>` first. Run `git -C <Location> worktree remove <Worktree>` without `--force`. If git refuses (uncommitted changes), report why and stop — the task stays active, nothing is forced.
2. **Ask whether to delete the local branch** `feature/<slug>` (skip with no repo).
   Ask once per repo, after its worktree is gone, because git won't delete a branch a worktree still has checked out.
   On yes, run `git -C <Location> branch -d feature/<slug>`.
   If git refuses because the branch isn't merged (common after a squash merge), report that and ask again before forcing it with `-D`.
   On no, leave the branch alone.
   Never touch the remote branch.
3. **Close the record**: add `**Finished:** <date>` to the `CONTEXT.md` header fields, and move remaining Current items to Done with a final "Task finished" entry. Unfinished Todo items stay as they are.
4. **Archive the record.** Every worktree must be gone first, because git records each worktree's absolute path and moving a live one breaks the link. If the shell is inside `~/tasks/<slug>/` (the usual case), `cd ~/tasks` first and stay there. Then `mkdir -p ~/tasks/archive && mv ~/tasks/<slug> ~/tasks/archive/<slug>`. Never merge into or overwrite an existing `~/tasks/archive/<slug>/`; if one exists, report it and stop with the record left in `~/tasks/<slug>/`.
5. **Report** that the record is kept at `~/tasks/archive/<slug>/` (`/task <slug>` reopens it) and whether the branch `feature/<slug>` was deleted or kept.

## Listing ongoing tasks

`ls ~/tasks/` — one directory per active task, except `archive/`, which holds finished ones. For each active task, read `CONTEXT.md`'s Location and `PROGRESS.md`'s Current entry (and `CONTEXT.md`'s Summary if more detail helps), so the answer is one line per task — slug, Location, Current entry — not a bare list of directory names.
For a task with an approved `PLAN.md`, read it too and give both granularities, as in Planning stages.
List only active tasks unless the user asks about finished ones; then list `~/tasks/archive/` the same way, with each task's `Finished` date.

## Reference

### Setup templates

`CONTEXT.md`, `PROGRESS.md`, `DECISIONS.md`, and `SCRATCHPAD.md` are created from
[`templates/`](templates/) by `~/dotfiles/bin/task-start`; edit them there, not here.
`{{...}}` placeholders are the header fields the script fills in; step 5 fills Location, Branch, and Worktree.

### PROGRESS.md subtasks

A Todo or Current item broken into subtasks, nested one level under it:

```markdown
## Current
- [ ] Add retry logic to job queue
  - [x] Identify all call sites
  - [ ] Add backoff config
  - [ ] Update tests
```

A subtask with its own docs, linked from its line:

```markdown
## Current
- [ ] Add retry logic to job queue — see [subtasks/retry-logic/](subtasks/retry-logic/CONTEXT.md)
  - [x] Identify all call sites
  - [ ] Add backoff config
  - [ ] Update tests
```

### subtasks/\<slug\>/ (as needed)

Same rules and format as the parent's — `CONTEXT.md` and `DECISIONS.md` only, scoped to
that subtask. Copy the parent's `templates/CONTEXT.md` and `templates/DECISIONS.md`, just
narrower in scope. No `PROGRESS.md` or `SCRATCHPAD.md` here: status stays in the parent's
`PROGRESS.md`, and resume notes stay in the parent's `SCRATCHPAD.md`, so there's still
exactly one place to check either.

### DECISIONS.md entries

Each entry, once a decision is made:

```markdown
## <date> — <what was being decided>
**Decision:** <what was chosen>
**Reasoning:** <why — the factors that made it the right call>
**Alternatives considered:** <other options and why not, if any>
```

For a decision weighty enough to compare approaches side by side, fold the matrix in under
the entry instead of just listing alternatives (see `solution-design-practice`):

```markdown
## <date> — <what was being decided>
**Decision:** <what was chosen>
**Reasoning:** <why — the factors that made it the right call>
**Tradeoffs accepted:** <what's given up by this choice, even for the winner>

<details>
<summary>Decision matrix</summary>

| Criterion | Approach A | Approach B |
|---|---|---|
| ... | ✅ ... | ⚠️ ... |

</details>
```

### Diagrams

A fenced `mermaid` block, dropped directly into `CONTEXT.md` or a `DECISIONS.md` entry.
Use `flowchart`, never `graph`, for flow diagrams.

````markdown
```mermaid
flowchart TD
  Client --> API
  API --> DB[(Database)]
```
````
