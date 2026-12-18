---
name: review-requirements
description: How to review a change against its task and behaviour. Read it when asked to review the requirements or behaviour of a code change.
---

# Reviewing requirements and behaviour

Read the rules in the relevant skills and the project's AGENTS.md, and test that the change
follows them. Check that the change does every part of the task, including the inputs, paths and
results the task names. Check the observable behaviour and entry points, not only the diff. Look
for missing paths, reversed conditions, wrong defaults, changed existing behaviour and
requirements mentioned only in passing.
