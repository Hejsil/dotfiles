---
name: programming
description: How to structure code in any language. Read it before you write, change or review code.
---

# Writing code

Write code for a human reader, not for the machine. They hold about four things at once, so keep the
number of facts needed to follow a piece of code as small as possible.

- No validation, options, configuration, lookups or abstraction nobody asked for: extra code is
  extra to read, and it changes behaviour nobody wanted.
- Use the smallest useful subset of the language, so that reading it needs no knowledge of its
  corners.
- Use names and values that say what they are; avoid tables and mappings a reader has to memorise.
- When one condition holds several facts, name the parts and test the names. Do that inside the
  function: do not give each condition a function of its own.
- A helper earns its place by hiding work behind a small interface, not by renaming a condition;
  prefer a few deep modules to many shallow ones.
- Do not over-apply DRY: a little duplication is cheaper to read than a needless dependency.
- Comment the why: what a piece of code is for, what is subtle about it, and any reading of the task
  you had to choose. Never restate the next line.

## Return early instead of nesting

Handle each case that finishes the work as soon as it is known, and return. The code that is left
then stays at one level of indentation. A reader can drop each case once it is handled, instead of
keeping every enclosing condition in mind down to the end of a nested block.

Don't:

```
if (a) {
    if (b) {
        return 2;
    }
}
return 1;
```

Do:

```
if (!a) return 1;
if (!b) return 1;
return 2;
```

The same goes for loops: `continue` past an item that doesn't apply, instead of wrapping the rest
of the body in an `if`.

## Before you finish

1. Run the project's tests and its formatter, and fix what they report.
2. Read your whole diff. Take out anything the task did not ask for, or name it in your reply as a
   change you made unasked, so the user can decide whether to keep it.
3. If you can spawn a sub agent, ask for review as specified in code-review.md.
