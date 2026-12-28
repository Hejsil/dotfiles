---
name: review-tests
description: How to review a change's tests and edge cases. Read it when asked to review test coverage or edge cases of a code change.
---

# Reviewing tests and edge cases

Read the review skill and follow its rules. Check that the tests prove each new behaviour and
every case in the task. Look for missing failure paths, boundary values, empty inputs, duplicates,
ordering, invalid data and combinations of features. Check that each test would fail before the
change, and that tests do not only assert a mock or their own setup.
