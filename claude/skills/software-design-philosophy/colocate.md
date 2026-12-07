# Co-locate: Explicit Branching and Comments

## Explicit Branching Is Not Noise

Resist refactoring explicit branching into indirection just to eliminate a `case` or `if`.
Keeping a decision's arms together in one `case` statement is almost always clearer
than distributing them across function clauses or helpers that must be read in combination to understand the decision.

```elixir
# GOOD: the decision and its outcomes are co-located
case items do
  [item] -> resolve(item) || default
  _      -> default   # zero or multiple: always fall back
end

# LESS GOOD: looks simpler, but hides the branching across two clauses
defp try_resolve([item]), do: resolve(item)
defp try_resolve(_),      do: nil

try_resolve(items) || default
```

The second form appears to eliminate the `case`, but it has only moved the branching,
so a reader now has to hold two function clauses in mind to understand a single decision.
The `case` was not the problem; it was the honest expression of the logic.

**The signal that you've over-refactored:** a helper whose only purpose is to return `nil` for the uninteresting case,
so the caller can use `||` to reach a default.
That nil is doing the work the `case` arm was already doing explicitly.

## Comments Mean "Why", Not "How"

Follow the *Philosophy of Software Design* approach:
comments should explain things that aren't obvious from reading the code, meaning the reasoning, constraints, and design decisions.

**Before adding any comment, ask:** "Does this comment convey information that cannot be determined by reading the code?"

- **Add:** explains a constraint, business rule, assumption, or *why* a decision was made this way
- **Skip:** restates what the code already clearly says
- **Skip:** repeats the name of a function, class, or test group

Good comments explain the forces that shaped the code:
why this approach over an alternative, what constraint makes this necessary, what would break if you changed it.
Bad comments narrate what the code does, which the reader can already see.

If the comment explains why the code needs to *exist* (a workaround, a compensation), stop and reconsider the design first,
because that comment is compensating for a problem upstream (see Subtract in [SKILL.md](SKILL.md)).

### Writing a comment well

- **Name the subject explicitly.** Don't use pronouns or vague references.
  "retry_budget is also decremented here" is immediately parseable; "also decremented here" leaves the reader guessing what "it" is.
  The same trap applies when two different values share a name:
  reusing the identical noun for both (e.g. "checksum" for the value being written and the value it's overwriting)
  forces the reader to infer which one each mention means.
  Give at least one a distinguishing label ("the existing value from a prior run") instead of repeating the name.
- **Put volatile context in parentheticals.** When a comment references current implementation state that could change, parenthesize it.
  The invariant (the *why*) should stand on its own;
  the parenthetical gives orientation without making the comment load-bearing on details that may rot.
- **Clarity is not the same as brevity.** Trimming a comment until the subject is ambiguous is not an improvement.
  A comment that's slightly longer but unambiguous is better than one that's terse but forces the reader to infer what's being said.
- **At a bug-fix or workaround site, keep the comment to the causal core.** State cause → consequence in one or two lines.
  Save the mechanism's full chain of effects, alternatives considered, and cross-references to sibling files
  for the commit message, PR description, or a decision log, not the source comment.
  Check the codebase for an established convention on anchoring such comments to a tracking ID
  (e.g. existing `# TICKET-123:` or CVE/issue-ID comments elsewhere) and follow it if present.
  That's Consistency (local precedent over a general "don't reference tickets in code" default), applied to comments specifically.
- **Distribute explanation across the lines it belongs to; don't front-load it into one block.**
  When a short sequence of code carries several facts that only matter one at a time
  (why this match can't crash, why *this* value gets used two lines later, why the next call needs the whole list instead of one item),
  attach each fact to the line it explains, in the order the reader reaches them.
  One comment justifying four downstream decisions at once forces the reader to hold all four in mind
  before they've seen any of the code that needs them.
  As the code unfolds line by line, let the comments unfold with it.
  Also don't restate a fact a nearby comment already covers (a sibling function's header, a module attribute's own comment);
  trust it's already been said.
