# Interview protocol

Loaded by the structure and outline stages, which interview the user.
Plan does not, and asks only when a conflict needs a decision.

1. **Never settle a fork yourself.**
   Every question carries your recommendation and why, and says why when the call is close.
   A fork quietly resolved is an unreviewed decision.
2. **Never ask the human for a fact.**
   If the record or repository answers it, look it up.
   Ask only for intent, judgment, priorities, and undocumented context.
3. **The frontier** is every live fork whose prerequisites are settled.
   Hold back questions that depend on an open one, and recompute after each answer.
   A frontier question is a genuine fork where several choices remain viable and the choice changes the stage file.
   It is never a fact, a request to ratify something established, a comprehension check,
   or a detail that affects no contract or observable behavior.
4. **One question per turn.**
   Open each turn with the frontier as short word handles plus a count on one line, then develop only the first.
   Handles are permanent: never reused, and a settled one is never re-asked.
   ```markdown
   Frontier (3): retry-policy, queue-shape, error-surface

   ❓ **retry-policy**: <The fork, its viable options, and what each costs.>

   ➡️ <Your recommended answer and why.>

   Draft: <one line on what changed in the stage file.>
   ```
5. **Silence settles nothing.**
   A reply that doesn't answer (a follow-up, pushback, a tangent,
   a request to re-present) keeps the current question open.
   Answer it and stay on the question.
6. **Every belief is a claim, written in the draft.**
   Chat carries only the current question and the one-line pointer to what changed.
7. **A later answer that contradicts an earlier one wins.**
   Mark the reopened decision and everything downstream of it provisional in the draft.
   A correction to one of your claims invalidates whatever depended on it.
8. **If the user stops,** leave the file in `draft` and put the open handles in SCRATCHPAD.md.

## Self-check before every turn

- The question is a live fork that changes the stage file, carries a recommendation, asks for no discoverable fact,
  and depends on no open handle.
- Every untouched earlier handle is still in the frontier line, and no settled one is repeated.
- Every new belief is a claim in the draft, and chat holds only the question and the one-line pointer.
