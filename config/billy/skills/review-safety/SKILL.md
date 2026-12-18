---
name: review-safety
description: How to review a change's failure handling and safety. Read it when asked to review error paths, cleanup, untrusted input or limits of a code change.
---

# Reviewing failure handling and safety

Read the rules in the relevant skills and the project's AGENTS.md, and test that the change
follows them. Check every error path, cleanup, timeout, cancellation, interrupted operation and
partial failure. Check untrusted input: paths and path traversal, symlinks, commands, permissions,
escaping, NUL bytes, encoding and untrusted sizes or limits. Check resources such as file handles,
temporary files, allocations and locks, including what is left behind when a step fails or is
repeated.
