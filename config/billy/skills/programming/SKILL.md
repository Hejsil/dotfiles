---
name: programming
description: How to structure code in any language. Read it before you write, change or review code.
---

# Writing code

Write code for a human reader, not for the machine. Keep the number of facts needed to follow a
piece of code as small as possible.

- Do not add validation, options, configuration, lookups or abstraction nobody asked for.
- Use the smallest subset of the language that does the job.
- Use names and values that say what they are; avoid tables and mappings a reader has to memorise.
- When one condition holds several facts, name the parts and test the names. Do that inside the
  function, not with a function per condition.
- Use a helper to hide work behind a small interface, not to rename a condition. Prefer a few deep
  modules to many shallow ones.
- Prefer a little duplication to a needless dependency.
- Comment what a piece of code is for, what is subtle about it, and any reading of the task you had
  to choose. Never restate the next line.

## Return early instead of nesting

Handle each case that finishes the work as soon as it is known, and return. Leave the code that
remains at one level of indentation.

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

In a loop, `continue` past an item that does not apply instead of wrapping the rest of the body in
an `if`.

## Before you finish

1. Run the project's tests and its formatter, and fix what they report.
2. Read your whole diff. Take out anything the task did not ask for, or name it in your reply as a
   change you made unasked.
3. If you can spawn a sub agent, ask for review as specified in code-review.md.
