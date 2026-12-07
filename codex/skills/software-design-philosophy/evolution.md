# Tell the Story of the Evolution

When an implementation involves multiple genuinely different requirements building on each other,
don't land the final, unified design as one large change.
Build it in the order the design would actually be discovered:
start from the simplest case, and generalize only when a second, genuinely different requirement demands it,
not because the general form is foreseeable.

Each phase should be:

- **Independently correct and tested.** A complete step, not a fragment of a bigger unseen plan.
- **Independently reviewable.** Its diff reads as one step in the story, not "part 3 of 7."
- **Sized as a single reviewable unit,** following the project's convention for what belongs together
  (e.g., a behavior's tests paired with the code that satisfies it), regardless of whether or when it's actually committed.

This is "earn your abstractions" (Subtract, in [SKILL.md](SKILL.md)) applied to sequencing instead of code shape:
premature generalization is additive, because it builds structure to handle a requirement that doesn't exist yet.

A plan that starts from the unified mechanism and only later shows the simple case is presenting the destination as the journey.
It denies the reviewer (and future git-blame/bisect) the ability to see which requirement justified which piece of generality.
