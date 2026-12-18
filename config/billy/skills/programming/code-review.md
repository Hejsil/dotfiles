# Reviewing a change with sub agents

Do not finish a coding task before sub agents have reviewed it. Spawn one sub agent per review
below, with a title naming the review. Keep each sub agent prompt short: ask it to read the review
skill, review the change without editing files, and state the original task. Do not copy the review
checks into the prompt; each skill holds them.

- Requirements and behaviour: `review-requirements`
- Tests and edge cases: `review-tests`
- Integration and regressions: `review-integration`
- Failure handling and safety: `review-safety`
- Readability and conventions: `review-conventions`

For example: `Read the review-tests skill and review the change. Do not edit files. Task: add a
TTL parameter to Cache.set.`

Call the sub agents together in one message so they run at once. After the reviews, address every
real finding, rerun the tests and formatter, and report what remains.
