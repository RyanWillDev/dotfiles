# Untangle: State, Hidden Coupling, Type Specificity

## State Complects Value and Time

A mutable reference conflates two things that should be independent: *what* the value is, and *when* you asked.
Call the same getter twice and get two different answers, and every consumer now has to reason about timing, not just data.

Elixir mostly avoids this by construction.
Rebinding a name isn't mutation, and anywhere state genuinely exists, it already sits behind a process boundary (`GenServer`, `Agent`),
so callers get one coherent snapshot per message, not a shared mutable structure they can alias.
That boundary exists precisely to keep value and time from complecting; the failure mode isn't gone, it's fenced in.

It still shows up in two places:

- **Reaching for a raw escape hatch** (`:ets`, `Process.put`, config read mid-request from somewhere mutable),
  where the language's usual guarantee doesn't apply.
- **Letting a process's state become an everything-bucket.**
  A `GenServer` holding a dozen unrelated fields still complects value and time for each of them.
  Sampling `state` at two points gives two different composite answers even though only one field changed.
  Keep a process's state to one coherent concept, not a dumping ground.

In languages without an enforced boundary (mutable objects passed by reference, shared globals),
this is the default failure mode, not the exception, because every plain `var` conflates value and time.
The fix is the same: isolate the mutation behind something that hands out a stable value per ask,
rather than letting statefulness leak through every caller.

## Organization Is Not Simplicity

Separate files, modules, or classes that never call each other can still be fully complected
if each one presumes facts about the other's internal state or invariants that aren't expressed anywhere.
Modularity is what makes simplicity possible; it doesn't guarantee it.
You can build "modular" software this way and get none of the benefits.

Two independent tests catch this:

- **Hickey's question:** can you change A's internals without knowing anything about B's, even though they never call each other?
  If changing one silently breaks the other, they were never separate; the separation was cosmetic.
- **Ousterhout's question** (*A Philosophy of Software Design*, deep vs. shallow modules):
  does this module's interface actually hide meaningful complexity, or is its interface about as complicated as what's behind it?
  A shallow module (many small classes each doing one trivial thing, one-to-one with what they wrap)
  imposes the cost of an abstraction (a name to learn, an indirection to trace) without the benefit, because nothing was actually hidden.

Both questions point at the same failure: code organization was mistaken for the thing it's supposed to produce.
When reviewing something described as "modular," ask directly whether it passes either test;
don't accept file/class separation as evidence on its own.

## Type Specificity: Find the Golden Mean

Types and specs should be specific enough to communicate intent but general enough to remain useful.
Think Postel's Law: be liberal in what you accept, conservative in what you produce,
but don't be so liberal that your types say nothing.

An untyped dictionary as a parameter tells the caller nothing about what a function expects.
A rigid struct with every field locks you into implementation details.
The golden mean is somewhere between: name the expected keys and their types so callers know what to pass,
without over-constraining the internal representation.

- Too loose: `attrs: dict` / `attrs: map` (what keys? what types?)
- Too tight: a dedicated struct or class for a bag of attributes passed once
- Right: a type that names the keys and their expected shapes

This also applies to function behavior.
Don't hide decisions inside a function that the caller should own.
If a behavior is sometimes desired and sometimes not (e.g., setting a timestamp, activating a flag),
make it an explicit argument rather than defaulting it internally.
Let the caller state their intent; let the function do the work.

Clojure's spec library is a good reference point:
describe the shape of data at boundaries without creating rigid types that couple everything together.
Specs live at the edges, not in the core.
