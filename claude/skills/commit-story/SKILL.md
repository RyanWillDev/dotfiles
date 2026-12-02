---
name: commit-story
description: Turn a branch's commits and uncommitted changes into a reviewable story: tidy commits first, dependency order, every commit passing the project's checks. Before a PR leaves draft it rewrites the branch; once the PR is in review it adds review changes as new commits on top. Use whenever work gets committed: committing changes, splitting a diff into commits, cleaning up, squashing, or reordering branch history, getting a branch ready for review, or committing PR review fixes.
allowed-tools: Bash(git commit:*), Bash(git reset:*), Bash(git branch:*), Bash(git add:*), Bash(git apply:*), Bash(git hash-object:*), Bash(git update-index:*), Bash(git checkout:*)
---

# Commit Story

Turns a branch into commits a reviewer reads top to bottom, where each commit builds on the last and passes the checks.
The input is everything between the base and the working tree: commits on the branch after the base, staged and unstaged
changes, and untracked files.
Ryan's approval of the plan in step 3 authorizes committing and rewriting the branch's local history after the base.
Pushing stays with Ryan.

## Story rules

1. **Tidy First.** Structural changes (renames, extractions, moves, formatting) get their own commits,
   separate from behavioral changes.
   Each structural commit lands before the behavioral commit that needs it.
2. **Dependency order.** A schema, migration, or new module lands before the code that uses it.
3. **Tests with code.** Each behavioral commit carries the tests that cover it.
4. **Bisectable.** Every commit in the story passes every check on its own.
5. **Messages.** Title is `<TICKET>: <brief summary>`, with the ticket taken from the branch name or task record.
   A blank line follows, then a short body saying why the commit exists.
   The branch's original commit messages are the first source for that reasoning.
   In review mode, the body also names the review comment the commit answers.
   Draft through `writing-for-humans`.

## Base

The base is the commit the story starts from. Which one depends on whether the branch has a PR in review
(`gh pr view --json state,isDraft,headRefOid`: `state` is `OPEN` and `isDraft` is false):

- **Pre-PR mode** (no PR, or a draft PR): `git merge-base HEAD <parent>`, so the whole branch is rewritten.
  The parent is the stack parent when `gh stack` tracks the branch, else the default branch
  (`git symbolic-ref refs/remotes/origin/HEAD`).
- **Review mode** (PR in review): the PR's pushed head, `headRefOid`.
  Pushed commits stay as reviewed; the story is only the review changes, stacked on top.
  If `headRefOid` isn't an ancestor of `HEAD`, stop and report, because the remote has commits this branch lacks.

## Checks

Every commit runs whichever of these the project has:

1. **Build** with warnings as errors
2. **Format check**
3. **Lint**
4. **Type check**
5. **Affected tests:** the toolchain's affected-tests mode if it has one, else the test files the commit touches

Resolve commands from a `Commit checks` section in the project's CLAUDE.md.
If there is none, infer them from project files (`mix.exs` aliases, `package.json` scripts, `Makefile`, `pyproject.toml`).
Also resolve the formatter's write mode, scoped to a file list.
Elixir example: `mix compile --warnings-as-errors`, `mix format --check-formatted`, `mix credo --strict`,
`mix dialyzer`, `mix test --stale`, and `mix format <files>` to write.

## Steps

### 1. Snapshot

Resolve the base and record `git rev-parse HEAD` as the original tip.
Save it with `git branch -f commit-story-backup/<branch> HEAD`.
Run the formatter's write mode on every file changed since the base (`git diff --name-only <base>` plus untracked files),
so formatting is settled before the split instead of failing in verification.

**Done when** the base and original tip are recorded, the backup branch points at the original tip,
and the formatter has run on the changed files.

### 2. Plan

Read `git log <base>..HEAD` with full messages, `git diff <base>` (committed plus uncommitted work), and untracked files.
Present:

- The mode, the base, and how it was resolved
- Each commit in order: title, structural or behavioral, and the files or hunks it contains
- The resolved command for each check category
- Changes left out of the sequence, and why

**Done when** every changed line and untracked file is assigned to exactly one commit or listed as left out,
and the titles, read in order, explain the change to a reviewer who hasn't seen the diff.

### 3. Approve

Wait for Ryan to approve or adjust the plan.

**Done when** Ryan has approved a plan; repeat step 2 for any requested change.

### 4. Commit

Run `git reset <base>`.
This moves the branch to the base and clears the index while the working tree keeps the final content.

Build each commit in the index without touching the working tree:

- **Whole files:** `git add <path>`
- **Subset of hunks:** write a patch with only those hunks, then `git apply --cached --recount <patch>`
- **Intermediate content** (the file at this commit matches neither base nor final):
  write that version to a temp file, then `git hash-object -w <tmp>` and
  `git update-index --cacheinfo <mode>,<sha>,<path>` (add `--add` for new files)

Before each `git commit`, compare `git diff --cached --stat` against the plan.
Commit any left-out changes last as a temporary `WIP: excluded` commit so the tree is clean for step 5.

**Done when** `git status` is clean and `git log <base>..HEAD` matches the approved plan one-to-one.

### 5. Verify

Delegate to a Haiku agent.
Brief it with the commit SHAs (oldest first, excluding `WIP: excluded`), the check commands, and the branch name.
For each SHA it runs `git checkout --detach <sha>`, runs every check, and records each check's wall-clock time.
It finishes with `git checkout <branch>`.
It reports, per commit: pass or fail per check, the tool's summary line verbatim, failures (name, `file:line`, error;
max ~10), and timings.

If a summary line's counts don't match the failures reported, rerun that check yourself.
Once verification ends, undo the temporary commit with `git reset HEAD~1` if one exists.

**Done when** every planned commit has a result for every check, and the branch is checked out again.

### 6. Report or redo

**All pass:** report the commit list, timings, and the backup branch name.
In pre-PR mode, if the branch has an upstream, note that publishing it needs `git push --force-with-lease`.
In review mode, a plain `git push` publishes it.
Flag any check over ~3 minutes per commit as a candidate for running on HEAD only.

**Fails at HEAD too:** the code is broken, not the split.
Stop and report it, because fixing code is out of scope.

**Fails only in an intermediate commit:** the split is wrong.
Run `git reset <base>`, revise the plan, show Ryan the change, and return to step 4.

**Done when** every commit passes every check, or Ryan has a report of a HEAD-level failure.
