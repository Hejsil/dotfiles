---
name: review-simplicity
description: How to review a change's simplicity. Read it when asked to review accidental complexity, duplication, state, abstraction or code that is harder to reason about than it needs to be.
---

# Reviewing simplicity

Read the review skill and follow its rules.

Simplicity means not interwoven: one concern, one direction, few things to hold in the head at
once. It is not line count, and it is not the same as code that is quick or familiar to write. A
long, deep module with a small interface can be simple. A short wrapper around shared mutable state
can be complex. Judge the structure and the number of concepts, states and dependencies a reader
must know.

Check for:

- **Speculative generality.** Options, flags, modes, extension points, configuration knobs with one
  caller, generic helpers for a future second use, backward-compatibility paths with no users. Ask
  what present requirement each piece serves.
- **Duplicated knowledge.** A rule, format, list of cases, invariant, magic number or decision
  written in more than one place. Duplication of a few lines is fine when it avoids coupling unlike
  things to a shared abstraction; the same knowledge in two places is not.
- **State.** Shared mutable state, globals, flags that describe a mode, optionals valid only in some
  cases, values that can be put in an impossible state, and behaviour that depends on the order of
  calls. Look for fewer possible states, state carried in a value rather than in time, and parsing
  at a boundary into something that needs no re-checking inside.
- **Abstraction and interfaces.** Wrappers that only forward arguments, layers that hide nothing,
  interfaces wider than the work they do, parameters that switch behaviour such as booleans and
  mode enums, many knobs when the module could choose. Good modules are deep: a small interface over
  real hidden work.
- **Control flow.** Deep nesting, boolean puzzles, repeated checks, callbacks where a direct call
  would do, errors used as ordinary flow. Prefer a linear reading order, early returns and named
  intermediate values.
- **Cleverness and vocabulary.** Implicit conventions a reader must memorise, metaprogramming or
  tricks where plain code would work, several names for one thing, extra concepts that carry no
  weight. Clear is better than clever.
- **Dead and left-over code.** Unreachable branches, unused fields and functions, commented-out
  code, code kept only because a test or an old path once used it. Removing it is simpler than
  maintaining it.

Do not demand shorter code for its own sake, fewer functions, more abstraction, or the removal of
complexity that belongs to the problem. If a domain genuinely has five states or a format genuinely
has awkward cases, say that the complexity is essential rather than asking for it to disappear.

Report every real finding with its file and line: what is unnecessarily complex, what simpler form
would do the same job, and whether the complexity is accidental or inherent in the task.
