---
description: Commit message format and prefix conventions
trigger: model_decision
alwaysApply: false
---

# Commit messages

- Start with the implementation or area prefix, followed by a colon and a concise imperative summary.
  Use the implementation directory name as the prefix:
  `cpp:`, `csharp:`, `go:`, `java:`, `kotlin:`, `kotlin-native:`, `python:`, `rust:`, `swift:`, or `typescript:`.
  Use `docs:`, `ci:`, or `build:` for documentation, GitHub Actions workflows, and the shared build scripts.
- Omit the prefix for a change that touches several implementations equally, such as a parity fix across all of them.
- For a plain dependency refresh commit, use the ecosystem command with its implementation prefix as the whole message,
  such as `rust: cargo update`, `python: uv lock --upgrade`, `go: go get -u ./...`, or `typescript: bun update`.
- Choose the most specific applicable area. Omit a prefix when none of the established areas fits naturally.
- Never use `feat:` or `chore:`, and never use scoped forms such as `feat(area):` or `refactor(area):`.
- Write the body in the semantic line break style used by the project prose.
- Keep each commit focused on one logical unit of work.
