---
name: skill-writing
description: How to add to a skill or write a new one. Read it before you suggest or make any change to a SKILL.md.
---

# Writing skills

A skill is a folder holding a `SKILL.md`. It starts with a header:

```
---
name: zig
description: How to write Zig code. Read it before you write, change or review any Zig code or tests.
---
```

- `name` is the folder's name: lowercase letters, digits and single hyphens.
- `description` is all the model sees until it opens the file, so it says when to read the skill,
  not only what is in it.
- Skills for all work go in `~/.config/billy/skills/<name>/`, and skills for one project go in
  `.billy/skills/<name>/` at the project's root.

## Adding a rule

1. Read the skills that could hold it. Add to an existing skill when the rule is about the same kind
   of work, and only start a new one when none fits.
2. If the skill already says something close, sharpen that instead of adding a second rule next to
   it. If the new rule contradicts it, point that out to the user rather than keeping both.
3. Write one rule per correction, at the size of the correction: a sentence or two, not a summary
   of the conversation.

## How a rule reads

State the rule, then why it holds, then a short Don't and Do. The model follows an example more
reliably than a description, and the reason lets it handle cases the example does not show.

```
## Name the receiver, not `self`

Give a method's first parameter a real name: the type's name in lowercase. `self` says nothing
about the value, and the name ends up in every line that uses it.

Don't: `pub fn deinit(self: *Pool) void`

Do: `pub fn deinit(pool: *Pool) void`
```

Spell out every case a rule covers. A list is followed literally, so "empty names" gets read as one
kind of name and "an empty name wherever a name can appear" does not. Make sure any code in an
example compiles.

## Do not copy another skill's rules

When a skill needs rules that already belong to another skill, do not repeat them. Name that
skill and tell the agent to read it and check or follow its rules. A copy drifts when the original
changes and doubles what the model has to read.
