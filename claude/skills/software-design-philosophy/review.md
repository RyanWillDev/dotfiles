# Review: Name the Design Smell; Don't Soften It

When reviewing code, yours or someone else's, judge whether the structure is the right *shape*,
not just whether the change is correct within the structure as given.
The trap is anchoring on what's in front of you ("is this diff correct?") instead of questioning the frame ("is this the right shape?").

Two signals in your own writing mean you've spotted a design problem and are softening it into a style note:

- **Calling something "tidiness," "minor," or "nitpick."**
  You're usually treating a symptom while ignoring the root cause it points to.
  Example: flagging a repeated `to_string(value)` conversion as "tidiness to DRY up",
  when the real issue is that `value` shouldn't be that type at all if every consumer converts it.
  The fix isn't to hide the conversion in a helper; it's to subtract the wrong representation.
  "Tidiness" is the additive instinct (hide the symptom) where subtraction (fix the representation) is the better answer.
- **Offering "option A or option B."**
  You usually already have an opinion on which is better and are offloading the decision to avoid committing.
  A menu reads as thorough but is weaker review, so say which one and why.

When you catch either phrase forming, stop and ask whether you've found a design issue.
If so, name it directly and recommend.

## Incidental vs. inherent complexity

Naming which kind of complexity you're looking at sharpens this further.

**Incidental** complexity is "your fault": it came from a construct or tool choice and can be designed away, so Subtract applies.

**Inherent** complexity is the problem's own difficulty (genuine resource contention, a domain that's actually hard),
and no amount of rearranging code removes it.
The honest move is to manage it, not keep proposing refactors that can't touch it.

Say which one you mean before recommending a fix.
Treating inherent complexity as a design smell produces changes that can't work,
and waving off incidental complexity as "just how it is" misses a real fix.
