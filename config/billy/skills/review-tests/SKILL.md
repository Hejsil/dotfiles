---
name: review-tests
description: How to review a change's tests and edge cases. Read it when asked to review test coverage or edge cases of a code change.
---

# Reviewing tests and edge cases

Read the rules in the relevant skills and the project's AGENTS.md, including the testing rules in
the zig skill when the code is Zig, and test that the change follows them. Check that the tests
prove each new behaviour and every case in the task. Look for missing failure paths, boundary
values, empty inputs, duplicates, ordering, invalid data and combinations of features. Check that
each test would fail before the change, and that tests do not only assert a mock or their own
setup. Run the project's tests when that is safe.
