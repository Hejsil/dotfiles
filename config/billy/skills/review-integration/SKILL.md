---
name: review-integration
description: How to review a change's integration and regressions. Read it when asked to review callers, formats, configuration or regressions of a code change.
---

# Reviewing integration and regressions

Read the rules in the relevant skills and the project's AGENTS.md, and test that the change
follows them. Check who calls the code and whether every caller is updated for changed
signatures, return values, errors, defaults and semantics. Check stored data, file and wire
formats, configuration, command output, documentation and the public API for breakage or missed
updates. Look for regressions in adjacent code and existing tests.
