---
name: pr-story
description: "Turn a branch into a stack of draft PRs, each reviewable in isolation, or commit review fixes to the stack layers that own them."
---

# PR Story

Turns a branch into a stack of PRs a reviewer reads bottom to top, where each PR is a self-contained chapter.
Commits inside each PR follow commit-story.
Read [the Commit Story skill](../commit-story/SKILL.md) before step 1, because its Story rules, Checks, and steps are referenced
here by name.
Load the `gh-stack` skill for its non-interactive rules.
Follow Codex command approval requirements for Git and GitHub operations.
Use the publish approval step for the active mode and get explicit approval in the current session.

Two approvals gate the work:

- **Plan approval** (step 3) authorizes local work: rewriting history after the base, cutting branches,
  `gh stack init`, and verification.
- **Publish approval** authorizes everything that leaves the machine: `gh stack push`, `gh pr create`,
  `gh stack link`, and replies to review comments.

## PR rules

1. **Self-contained.** Each PR delivers one outcome a reviewer can state in one sentence.
2. **Safe stopping point.** Merging the stack only through this PR leaves the system working and compatible.
   A migration lands with its backfill; a changed contract lands with its callers.
3. **Foundation first.** Default order: types and data, core logic, integrations, composition, edge cases.
   Prefer horizontal slices by layer or component.
4. **Fewest PRs.** Merge a candidate PR into its neighbour when it isn't useful or verifiable on its own.
5. **Contiguous.** Each PR is an unbroken run of the commit story, so its tip is a commit on the linear branch.

## Verification scope

Read `gh repo view --json squashMergeAllowed,mergeCommitAllowed,rebaseMergeAllowed`.

- **Squash only:** verify PR tips.
  Each PR lands on trunk as one commit, so commits inside a PR may fail checks,
  which relaxes commit-story's **Bisectable** rule to PR tips.
- **Otherwise:** verify every commit, as commit-story does.

## PR descriptions

Each PR title uses `<TICKET_ID>: <SUMMARY>`, with the layer's outcome as its summary.
Resolve the ticket ID using the [GitHub CLI skill](../gh-cli/SKILL.md#create-pull-requests) before asking for publish approval.
The task skill's outline stage drafts titles and descriptions to these rules, so this section is their single source.

**Body:** use the repo's `.github/pull_request_template.md` as the frame when one exists, and fill these in:

- **What and why:** the PR's outcome in two or three sentences, drawn from its commit bodies
- **Not in this PR:** what a reviewer might expect here but won't find, and which PR in the stack carries it
- **Verify:** exact commands, plus manual steps only when automated checks don't prove the outcome

Leave stack navigation out, because GitHub's stacked PR UI shows it.
Draft through `writing-for-humans`.

## Mode

`gh stack view --json` decides:

- **New stack** (exit 2, branch not in a stack): split the branch into a stack. Follow "New stack steps".
- **Review** (branch in a stack): commit review fixes from the working tree. Follow "Review steps".

## New stack steps

### 1. Snapshot

Run commit-story step 1 with the base `git merge-base HEAD <default branch>`.
Resolve the verification scope and the topic for branch names (`<topic>/<concern>`, unless the repo has a convention).

Check for a task outline: when the repo root is a task worktree (`~/tasks/<slug>/<repo>`),
read `~/tasks/<slug>/OUTLINE.md` if it exists and its status is `approved`.

**Done when** commit-story step 1 is done, the verification scope and topic are recorded,
and an approved outline has been found or ruled out.

### 2. Plan

Build commit-story's step 2 plan, then group its commits into PRs.
With an approved outline, its phases are the PRs, in outline order, and their titles and descriptions are the starting
drafts, revised only for what implementation changed.
Assign commits to phases; don't regroup.
If a commit spans two phases' concerns, a phase gets no commits, or the grouping breaks the Contiguous rule,
present the mismatch and ask whether to split commits or reopen `OUTLINE.md`.
For each PR, bottom first, present: branch name, title, outcome, commits, depends on, safe stopping point,
verify commands, and the draft body.
Also present the verification scope and how it was resolved.

**Done when** every commit belongs to exactly one PR, every PR satisfies the PR rules,
and the titles read in order explain the change to a reviewer who hasn't seen the diff.

### 3. Approve

Wait for Ryan to approve or adjust the plan.

**Done when** Ryan has approved a plan; repeat step 2 for any requested change.

### 4. Commit

Run commit-story step 4.

**Done when** commit-story step 4's criterion holds.

### 5. Verify

Run commit-story step 5 with the SHAs the verification scope selects, then apply commit-story step 6's
"Fails at HEAD" and "Fails only in an intermediate commit" branches.

**Done when** every selected SHA passes every check, or Ryan has a report of a HEAD-level failure.

### 6. Cut

For each PR, run `git branch -f <name> <tip sha>`.
Then run `gh stack init <bottom> ... <top>`, which adopts the existing branches.

**Done when** `gh stack view --json` lists the branches bottom to top in plan order, each `head` equals its PR's
tip SHA, and no branch has `needsRebase`.

### 7. Approve publishing

Show the stack, each PR's title and body (revised for anything verification changed), and the verification results.
Wait for Ryan's approval.

**Done when** Ryan has approved publishing.

### 8. Publish

Follow [Open PRs for a stack](../gh-cli/SKILL.md#open-prs-for-a-stack).
Open each new PR as a draft with its approved title and body, then link the existing PRs.
If linking fails, report which drafts already opened and why linking failed.

Report the PR URLs, the verification scope, the backup branch, and the original branch, which Ryan may delete.

**Done when** every planned branch has a PR with the approved title and body, and the PRs are linked in order if there are two or more.

## Review steps

### 1. Snapshot

For each layer, `gh pr view <number> --json headRefOid` must be an ancestor of the local branch.
If one isn't, stop and report, because the remote has commits that layer lacks.
Back up each layer with `git branch -f commit-story-backup/<branch> <branch>`.
Resolve the verification scope and run the formatter's write mode on the changed files.

Before making the temporary commit and hard reset below, confirm with Ryan that you may capture and clear the
working tree as described.
Commit the whole working tree on the current branch with `git add -A` and `git commit -m "WIP: review fixes"`,
save it as `git branch -f pr-story-fixes/<branch> HEAD`, then `git reset --hard HEAD~1`.
`pr-story-fixes/<branch>` is the target content for the top of the stack.

Fetch the review comments on every PR in the stack.

**Done when** every layer is backed up, the fixes branch exists, and the working tree is clean.

### 2. Plan

Assign each hunk of `git diff <top branch> pr-story-fixes/<top branch>` to the layer that owns it,
wherever its review comment was left:

- **Changed lines:** the lowest layer that introduced or last changed those lines
- **New code:** the lowest layer whose concern it fits, with everything it depends on at or below that layer
- **Hunks spanning layers:** split, one part per owning layer

Group each layer's hunks into commits following commit-story's Story rules.
Each commit body cites the URL of the review comment it answers, even when that comment is on a different PR.
Present the commits by layer, bottom first, plus a draft reply to each comment naming the PR and commit that answers it.

**Done when** every hunk is assigned to exactly one commit or listed as left out, and every commit cites its comment.

### 3. Approve

Wait for Ryan to approve or adjust the plan.

**Done when** Ryan has approved a plan; repeat step 2 for any requested change.

### 4. Commit

For each owning layer, lowest first:

1. `gh stack checkout <layer>`
2. Build each planned commit with commit-story step 4's index techniques, applying patches with
   `git apply --cached --3way`
3. `gh stack rebase --upstack`; on exit 3, follow gh-stack's recovery

Finish with `gh stack top`.

**Done when** `git diff pr-story-fixes/<top branch> HEAD`, excluding left-out changes, is empty, and no layer in
`gh stack view --json` has `needsRebase`.

### 5. Verify

Run commit-story step 5 on the lowest edited layer and every layer above it, with the SHAs the verification scope
selects.
Apply commit-story step 6's failure branches; to redo, restore each layer from its backup branch.

**Done when** every selected SHA passes every check, or Ryan has a report of a HEAD-level failure.

### 6. Approve publishing

Show the new commits by layer, the comments they answer, and the draft replies.
Note that layers above the lowest edited one will be force-pushed with unchanged content.
Wait for Ryan's approval.

**Done when** Ryan has approved publishing.

### 7. Publish

Run `gh stack push`, then post each approved reply with
`gh api repos/{owner}/{repo}/pulls/<number>/comments/<comment id>/replies -f body=<reply>`.

**Done when** every layer's PR `headRefOid` equals its local tip and every approved reply is posted.
