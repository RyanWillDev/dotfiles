---
name: software-design-philosophy
description: Guiding principles for software design decisions. Load this proactively whenever you open, read, write, edit, or review a code file in any language. Also load when choosing between implementation approaches, adding abstractions or workarounds, encountering friction with existing code, or fixing errors, warnings, or test failures. Any time you're deciding HOW to respond to a problem (not just WHAT to build) or judging whether code is the right shape, these principles apply. When in doubt, load it; the cost is low and it catches design mistakes (and softened review feedback) early. This skill applies to ALL languages and codebases.
---

# Software Design Philosophy

How to think about code, not what syntax to use.
The _how_ of responding to an error, warning, test failure, or friction is a design decision too, so this applies then as well.
For diagnosis method (isolating causes, simplifying repros, verifying hypotheses), use the `debugging` skill.
This skill covers the design decisions a diagnosis surfaces: how to fix, and what shape.

Three moves carry the whole skill: **Untangle**, **Subtract**, **Co-locate**.
Each is defined below, then [Signals by activity](#signals-by-activity) maps what you're doing to what to check.
When a signal points at a sibling file, read that file before acting on the signal.

## Untangle

**Simple** and **easy** are used interchangeably but mean different things (Rich Hickey, "Simple Made Easy").
**Simple** (Latin _sim-plex_, "one fold") means unentangled, free of interleaving with something else.
It's _objective_: look at the code and check whether one thing is braided together with another.
**Easy** means near: at hand, familiar, or within current skill.
It's _relative_: easy for whom?

Simple doesn't mean "fewer things", because cardinality and entanglement are different axes.
Untangling one complected thing often produces _more_ named things, not fewer.
What matters is whether those things are independent, not how many there are.

Hickey's word for the failure is **complecting**: braiding together things that could have been independent,
so you can no longer reason about one without the other.
Its opposite is **composing**: placing simple things together without entangling them.
Naming a review comment this way ("this complects X and Y") is a sharper, more falsifiable claim than "this feels messy",
so use it that way.

The recurring complections, each in a sibling file:

- **Absence with no name.** A nil-check at a call site is an unnamed concept announcing itself.
  See Active Nothing in [roles.md](roles.md).
- **A role hidden inside a class or a variant dispatch.** The urge to subclass means you've found two things.
  See Specialization in [roles.md](roles.md).
- **Value and time.** Mutable state makes every consumer reason about _when_, not just _what_.
  See State in [untangle.md](untangle.md).
- **Modules that presume each other's internals.** Separate files can still be one braided thing.
  See Organization Is Not Simplicity in [untangle.md](untangle.md).
- **Caller intent and function behavior.** A decision the caller should own, hidden as an internal default,
  and types too loose or too tight to say what's expected.
  See Type Specificity in [untangle.md](untangle.md).

## Subtract

This is the keystone move; the other two are often subtraction in disguise.

Research shows humans have a cognitive bias toward addition.
When solving problems, subtraction simply doesn't come to mind as readily, even when it's the better answer.
In Leidy Klotz's Lego experiment, participants were shown a bridge with one support tower taller than the other.
Most added blocks to the shorter tower.
The optimal solution was to remove a block from the taller one.

This bias is especially strong in code.
When existing code causes friction, the instinct is to add: a wrapper, a transaction, a special-case function, a compatibility shim.
Each addition is code that exists only to compensate for a design problem,
and it has to be understood, tested, and maintained forever.

**Before adding, ask whether you can subtract.**
Split an overloaded function.
Remove a responsibility that doesn't belong.
Narrow an interface.
The best solution often has less code than what you started with.

Splitting or naming a role is still subtraction in this sense, even when the result has more named parts than you started with,
because you're removing a hidden coupling, not reducing a count (see [Untangle](#untangle): entanglement is the target, not cardinality).

**The signal that you're adding when you should subtract:** your solution needs a comment explaining _why_ it exists.
That comment is compensating for a design problem upstream.

Example: a shared `changeset/2` had side-effect callbacks that only applied on update but fired on both insert and update.
The side effects crashed on insert because the record had no id yet.

- Additive: wrap insert + update in a transaction to work around the crash
- Additive: create a near-duplicate changeset function that skips the callbacks
- Subtractive: split `changeset/2` into `insert_changeset/1` and `update_changeset/2`,
  so the side effects structurally cannot fire on insert

The subtractive solution had less code than any workaround and left the module better designed than before.

**Ask yourself:**

- "Why can this even happen?" before "How do I work around this?"
- "Is the existing abstraction doing too much?" before "What do I add on top?"
- "Can I solve this by splitting or removing something?" before reaching for new code

### Earn your abstractions

The additive bias also shows up as premature extraction.
Before creating a helper, wrapper, or utility, ask "why is this needed?"
Simple inline code is often clearer than an abstraction with a name to learn.
Only extract when there's clear reuse or the abstraction genuinely clarifies.
Three similar lines of code is better than a premature abstraction.

The mirror image is just as real.
When a block reappears with only the nouns swapped (same operation, different field/source/label), that is earned reuse,
and copying it instead of collapsing it is the additive mistake.
When you do collapse it, parameterize over the **values that differ** (pass the extracted list, the lookup source, the label),
not over a **discriminator you branch on inside the helper**.
A `case kind do …` inside the "shared" function hasn't removed the branch, only relocated it
(see Explicit Branching in [colocate.md](colocate.md)).
The values are what vary, so the values are what you pass.

### No passthrough functions

A function whose whole body forwards to another call (same arguments, or one fixed transformation, nothing added)
is an abstraction that hasn't earned its name.
The reader pays an indirection and learns nothing, so call the target directly at the call site.
If a change leaves a function as a passthrough (removing logic from a function often does), inline it in the same change.
Keep a forwarding function only when it does real work at a boundary, such as implementing a behaviour callback or public API contract,
or supplying a default that callers would otherwise repeat.

### Simplest sufficient return type

Don't add structure that doesn't carry information.
If an atom conveys the meaning, don't wrap it in a tuple.

- ✅ `:ok | :duplicate`
- ❌ `{:ok, :no_duplicate} | {:skip, :duplicate_appointment}`

The tagged tuple adds two names (`:no_duplicate`, `:duplicate_appointment`) that restate what the caller already knows from the tag.
The simpler form is easier to match on and harder to get wrong.

### The minimal change carries information; extra is misinformation

A change should include only what the job demonstrably needs.
A diff is read as a _claim about what mattered_: a reviewer, a `git bisect`, and a future debugger all trust that the change _is_ the change.
Every incidental edit (a drive-by rename, an unrelated reformat, a "while I'm here" tweak, a defensive guard you never proved necessary)
is a false signal.
It tells the next reader "this was required" when it wasn't, and it buries the load-bearing edit in noise.
So narrow the change to what you can show is essential: if you can remove a line and the goal still holds, it was never part of the job.
Work that's genuinely worth doing but isn't part of _this_ job belongs in its own change.

## Co-locate

Put information where the reader meets it, so understanding one thing never requires holding another in mind first.

- **A decision's arms belong in one place.** Distributing them across function clauses or helpers hides the branching.
  See Explicit Branching in [colocate.md](colocate.md).
- **A comment's explanation belongs on the line it explains,** and only when the code can't say it.
  See Comments in [colocate.md](colocate.md).
- **One pattern per codebase.** See Consistency below.

### Consistency over personal preference

When working in an existing codebase, match what's there.
Introducing a different style, even a "better" one, creates two patterns where there was one,
and every reader now has to understand both.

This applies to naming conventions, error handling patterns, test structure, abstraction levels, and architectural decisions.
If the codebase uses pattern A and you prefer pattern B, use pattern A.
The cost of inconsistency (cognitive load for every future reader) almost always exceeds the benefit of the "better" pattern.

The exception is when the existing pattern is actively harmful (security issues, correctness bugs, unmaintainable complexity).
In that case, refactor broadly rather than introducing a second pattern in one place.

## When Untangle and Co-locate pull apart

Untangle says split; Co-locate says keep together.
The rule that reconciles them: **separate what varies independently; keep together what is one decision.**
A role that varies on its own axis (ordering, formatting) is a second thing, so name it and inject it.
The arms of a `case` choosing among outcomes of one decision are one thing, so keep them side by side.
If a reader can understand and change one piece without the other, split it; if one arm only makes sense next to the others, keep it.

## Signals by activity

You always know which activity you're in, even when you don't know which principle applies.
Find your activity, scan its signals, and follow the pointer.

### Writing or changing code (including reading code you're about to change)

- About to extract a helper, wrapper, or utility → **Subtract**, [Earn your abstractions](#earn-your-abstractions)
- A block repeats with only the nouns swapped → **Subtract**, [Earn your abstractions](#earn-your-abstractions)
- A function's body only forwards to another call, or removing logic left it that way → **Subtract**, [No passthrough functions](#no-passthrough-functions)
- A return value wraps a tag in a tuple that restates it → **Subtract**, [Simplest sufficient return type](#simplest-sufficient-return-type)
- A nil/empty check at a call site, or a function returning `nil` for "no result" → **Untangle**, Active Nothing in [roles.md](roles.md)
- The urge to subclass, or a function dispatching on a variant atom → **Untangle**, Specialization in [roles.md](roles.md)
- Refactoring a `case` away, or a helper returning `nil` so the caller can `||` a default → **Co-locate**, Explicit Branching in [colocate.md](colocate.md)
- Writing or editing a comment → **Co-locate**, Comments in [colocate.md](colocate.md)
- A mutable escape hatch, a process's state growing unrelated fields, or a shared mutable object → **Untangle**, State in [untangle.md](untangle.md)
- A parameter typed as a bare map/dict, or a function defaulting a behavior callers sometimes don't want → **Untangle**, Type Specificity in [untangle.md](untangle.md)
- Your approach differs from the pattern the codebase already uses → **Co-locate**, [Consistency](#consistency-over-personal-preference)

### Fixing an error, warning, test failure, or friction

- Any error, warning, or failure to fix → **Subtract**: ask "why can this even happen?" first
- Something doesn't fit, a side effect fires incorrectly, or an abstraction leaks → **Subtract**
- About to add a workaround, suppression, shim, compatibility layer, or wrapping transaction → **Subtract**
- A comment you're writing explains why the code exists → **Subtract**
- A chain of failures → trace the root cause before deciding on a fix (method: `debugging` skill),
  then weigh a local fix against an upstream design fix with **Subtract**

### Reviewing (a diff, a PR, or your own change before presenting it)

- Judging any change → judge the _shape_, not just correctness within the structure as given, per [review.md](review.md)
- About to write "tidiness", "minor", "nitpick", or offer "option A or B"
  → name the smell and recommend, per [review.md](review.md)
- Code described or defended as "modular" → **Untangle**, Organization Is Not Simplicity in [untangle.md](untangle.md)

### Sizing a change

- A drive-by rename, unrelated reformat, or unproven defensive guard in the diff → **Subtract**, [The minimal change](#the-minimal-change-carries-information-extra-is-misinformation)
- Several genuinely different requirements landing as one unified design → **Subtract** applied to sequencing, [evolution.md](evolution.md)
