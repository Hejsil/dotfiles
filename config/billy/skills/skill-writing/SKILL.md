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
- `description` says when to read the skill, not only what is in it.
- Skills for all work go in `~/.config/billy/skills/<name>/`, and skills for one project go in
  `.billy/skills/<name>/` at the project's root.

## Adding a rule

1. Read the skills that could hold it. Add to an existing skill when the rule is about the same kind
   of work, and only start a new one when none fits.
2. If the skill already says something close, sharpen that instead of adding a second rule next to
   it. If the new rule contradicts it, point that out to the user instead of keeping both.
3. Write one rule per correction, at the size of the correction: a sentence or two, not a summary
   of the conversation.

## How a rule reads

State only what the agent needs to understand and do the right behaviour. Leave out every reason,
even one that came with the correction, and any fallback the agent can work out.

```
## Name the receiver, not `self`

Give a method's first parameter a real name: the type's name in lowercase.

Don't: `pub fn deinit(self: *Pool) void`

Do: `pub fn deinit(pool: *Pool) void`
```

Spell out every case a rule covers: "empty names" is one kind of name, "an empty name wherever a
name can appear" is every kind. Make sure any code in an example compiles.

## Do not copy another skill's rules

When a skill needs rules that already belong to another skill, name that skill and tell the agent
to read it and follow its rules instead of repeating them.
