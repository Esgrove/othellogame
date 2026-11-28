---
name: plan-workflow
description: Create or adjust implementation plans following othellogame scope, commit, testing, coding guideline, and verification standards. Use whenever Plan Mode is active or when creating, updating, or refining an implementation plan.
argument-hint: "[goal or plan to adjust]"
---

# Plan implementation work

Apply these standards whenever Plan Mode is active, when authoring a new implementation plan,
or when adjusting an existing plan.
Arguments: $ARGUMENTS
Treat arguments or instructions appended to this command as the goal, scope, or plan to adjust.
If the arguments line still shows a literal `$ARGUMENTS` placeholder, use the text the user wrote after the command.

## Creating or adjusting a plan

- When creating a new plan, structure every task, test, commit, and verification step around the rules below.
- When adjusting an existing plan, preserve the requested scope and technical direction
  while adding any missing scope, commit, regression test, coding guideline, or verification steps.
- Keep plans proportional to the task complexity without omitting the required testing, commit, or verification steps.

## Scope

- Plan for the full scope the user asked for.
  Do not infer a narrower scope from the open file, the current directory, or the most recent discussion.
- Every implementation must keep the same behavior and printed output as the Rust reference in `rust/`.
  Unless the user names specific languages, plan a behavior or output change for every implementation:
  `cpp`, `csharp`, `go`, `java`, `kotlin`, `kotlin-native`, `python`, `rust`, `swift`, and `typescript`.
- When the user names one or more languages, limit the plan to them,
  and note any resulting divergence from the other implementations explicitly.
- Keep the shared module structure and conceptual names consistent across the touched implementations.
- Plan a parity check with `./compare_output.sh` after every behavior or output change,
  and regenerate the root `othello_<lang>.txt` files with `./check.sh` only when the expected results change.
- Read the agent instructions of every touched project before planning its changes:
  root `AGENTS.md` and the README of each touched implementation.

## Task and commit structure

- Structure each subitem or task as one or more logical, self-contained commits.
- Follow `.agents/rules/commit-messages.md` and `.agents/commands/commit.md` for commit splitting and message format.
- Use the area prefix when appropriate,
  such as `rust:`, `go:`, `cpp:`, `python:`, `kotlin:`, `docs:`, `ci:`, or `build:`,
  and never use `feat:` or `chore:`.
- Include a concise commit body explaining what changed and why.
- Stage with explicit paths, and do not amend existing commits or push changes unless explicitly asked.

## Bugfix and shortcoming tests

- Whenever a task fixes an identified bug, issue, or shortcoming,
  plan test cases that reproduce the issue before implementing the fix.
- Confirm those tests fail against the existing behavior,
  then verify they pass after the fix to demonstrate the resolution and prevent future regressions.
- Follow the testing conventions in `AGENTS.md` and `.agents/rules/code-organization.md`,
  adding the same test case to each touched implementation's test suite.
- Do not plan implementation-specific expected values or widened tolerances to make divergent results pass.
  When a fix changes fixtures or expected output, regenerate only the affected entries.

## Per-task lightweight verification

- Require lightweight, targeted checks and tests for each task and commit
  rather than deferring all validation to the end.
- Prefer fast scoped checks for the affected area,
  such as `cargo test` in `rust/`, `go test ./othello/` in `go/`, `uv run pytest tests` in `python/`,
  or `bun test` in `typescript/`, plus the formatter and linter for each touched implementation.
- Require running the repository pre-commit hooks (`prek`, configured in `.pre-commit-config.yaml`) for each commit.

## Coding guidelines

Plan for the repository's organization, style, and documentation conventions from the start
rather than deferring cleanup to the end:

- **Structure and parity**: keep the shared module layout and conceptual names in every implementation,
  and follow `.agents/rules/code-organization.md`, including the Rust item order.
- **Language idioms and tooling**: follow each language's naming conventions, formatter, and linter
  as listed in `AGENTS.md`, with a 100-column limit and the `.editorconfig` settings.
- **Docs, comments, and config**: keep each file's header comment style, current-state comments,
  semantic line breaks in Markdown,
  and README updates when CLI options, supported versions, or languages change.
- **Guideline check for larger edits**: when a task adds modules, changes public APIs, or refactors existing code,
  include a lightweight guideline pass over the changed files matching `.agents/commands/guidelines-review.md`,
  using `AGENTS.md`, `.agents/rules/code-organization.md`, and `.agents/rules/comments.md` as authority.

## Final full verification

- Always include a final task after all implementation items are complete to run the full applicable checks,
  tests, builds, and lints, following `.agents/commands/all-checks.md`.
- Require fixing any findings, warnings, formatting issues, or test failures surfaced by the full run before finishing.

## Plan checklist

Before presenting or updating a plan, verify that it covers:

- [ ] The full requested scope across every affected implementation, with matching tests and a parity check
- [ ] Each subitem or task maps to one or more logical commits with area prefixes and a concise commit body
- [ ] Every bugfix or shortcoming task writes reproducing tests first, then verifies the fix and prevents regression
- [ ] Each task includes targeted lightweight checks, tests, and pre-commit hooks
- [ ] Implementation tasks explicitly adhere to repository coding and documentation guidelines
- [ ] A final task runs the full applicable checks, tests, builds, and lints and fixes any findings or errors
