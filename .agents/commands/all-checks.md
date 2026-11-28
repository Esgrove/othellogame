---
name: all-checks
description: Run the complete applicable othellogame verification suite, fix issues, and report remaining coverage gaps.
argument-hint: "[all|cpp|csharp|go|java|kotlin|kotlin-native|python|rust|swift|typescript] [check-only] [parity] [additional instructions]"
---

# Run all checks

Run the project's checks, not just a plan or a list of commands.
Arguments: $ARGUMENTS
Treat arguments or instructions appended to this command as the requested scope, mode, and constraints.
If the arguments line still shows a literal `$ARGUMENTS` placeholder, use the text the user wrote after the command.
Default to the whole repository, fixing issues found by the checks and rerunning affected validation.
`check-only` runs non-autofixing checks and reports issues
without editing tracked source, configuration, lockfiles, or test expectations.
Do not use autofixing commands in check-only mode.
State the selected scope, opt-in tiers, and mode before starting.

## Scope and preparation

Accept these scope selectors, case-insensitively:

- `all`, or no scope: every implementation, the root shell scripts, and the output parity checks.
- `cpp`: `cpp/` (CMake, sources in `cpp/src/`, tests in `cpp/tests/`).
- `csharp`: `csharp/` (`Othello/` and `Othello.Tests/`).
- `go`: `go/` (module in `go/`, package and tests in `go/othello/`).
- `java`: `java/` (Gradle).
- `kotlin`: `kotlin/` (Gradle, JVM).
- `kotlin-native`: `kotlin-native/` (Gradle, Kotlin/Native).
- `python`: `python/` (uv, package in `python/othello/`, tests in `python/tests/`).
- `rust`: `rust/` (cargo, the canonical reference implementation).
- `swift`: `swift/` (Swift Package Manager).
- `typescript`: `typescript/` (Bun).

Changes to `common.sh` or the root scripts also check the scripts that source them.
A change to `rust/` game behavior also runs the parity tier,
because Rust is the reference for every other implementation.

Optional tier flags:

- `parity`: build every selected implementation plus `rust/`,
  then run `./compare_output.sh` from the repository root.
  This tier runs by default for `all` and for any change that alters game behavior or printed output.

Read root `AGENTS.md`, `README.md`, the relevant implementation READMEs,
the root and per-implementation `build.sh` scripts, `compare_output.sh`, `check.sh`, the `.github/workflows/` files,
and the pre-commit configuration before running commands.
The current scripts are authoritative if this checklist becomes stale.

1. Record `git status --short`, the host OS and architecture, and the available toolchain versions
   (`cmake`, `clang-format`, `dotnet`, `go`, `golangci-lint`, `java`, `uv`, `cargo`, `swift`, `swiftformat`, `bun`).
   Preserve existing work.
   Do not stage, commit, or run destructive Git commands.
   Do not clean build directories unless a check requires it.
   Do not silently install global tools, modify `.env` or local configuration, or alter toolchain defaults.
2. Check prerequisites before expensive builds.
   The C++ build fetches its libraries through CMake and needs OpenSSL, plus Ninja on macOS and Linux.
3. Make a checklist of every applicable tier below.
   Run independent checks separately so one failure does not hide later checks.
   Do not run competing builds in the same implementation directory concurrently.
   Preserve exit codes when capturing logs (use `set -o pipefail` when piping).
4. Use the repository's test suites only.
   Never modify user data or user configuration from a test run.
5. Wrapper warnings:
   `check.sh` rewrites the tracked `othello_<lang>.txt` files in the repository root,
   so do not run it in check-only mode and review any diff it produces.
   `cpp/format.sh`, `python/format.sh`, `kotlin/format.sh`, and `kotlin-native/format.sh` rewrite files,
   and `go/format.sh` does unless `--check` is given.
   The `prek` hooks for C++, Go, Java, Kotlin, C#, Python, Rust, TypeScript, and shell scripts also autofix.

## Formatting and shared tooling

Run from the repository root, scoped to the selected area:

- **Shell scripts**: `shfmt -d <scripts>` (check-only) or `shfmt -w <scripts>` (fix), using `.editorconfig`,
  and `shellcheck -x <scripts>`.
- Keep semantic line breaks in touched Markdown, and check `.agents/commands/` and `.agents/rules/` as well.
- Do not use autofixing pre-commit hooks in `check-only` mode.
  In fix mode, run `prek run --all-files` as a final check and review any hook edits before finishing.

## C++ (`cpp/`)

1. `clang-format --dry-run --Werror --style=file` on `cpp/src` and `cpp/tests` sources (or `./format.sh` when fixing).
2. `./build.sh` (CMake build of `othello_cpp`).
3. `./build.sh --test` (builds and runs the tests with CTest).
4. clang-tidy with `cpp/.clang-tidy` when available, reported as unavailable otherwise.

## C# (`csharp/`)

1. `dotnet format --verify-no-changes` (or `dotnet format` when fixing).
2. `./build.sh`.
3. `dotnet test`.

## Go (`go/`)

1. `./format.sh --check` (or `./format.sh` when fixing).
2. `golangci-lint run`.
3. `./build.sh`.
4. `go test ./othello/ -v`.

## Java (`java/`)

1. `./gradlew spotlessCheck` (or `./gradlew spotlessApply` when fixing).
2. `./build.sh` (builds the fat jar `othello_java.jar`).
3. `./gradlew test`.

## Kotlin (`kotlin/`) and Kotlin/Native (`kotlin-native/`)

1. `./gradlew spotlessCheck` (or `./gradlew spotlessApply` when fixing).
2. `./build.sh`.
3. `./gradlew test` in `kotlin/` and `./gradlew allTests` in `kotlin-native/`.

## Python (`python/`)

1. `uv sync --all-groups --frozen`.
2. `uv run ruff format --check` (or `uv run ruff format` when fixing).
3. `uv run ruff check` (or `uv run ruff check --fix` when fixing).
4. `uv run ty check`.
5. `uv run pytest --verbose --cov=othello tests`.

## Rust (`rust/`)

1. `cargo fmt --check` (or `cargo fmt` when fixing).
2. `cargo clippy --all-targets -- -Dwarnings`.
3. `./build.sh` (release build of `othello_rust`).
4. `cargo test --no-fail-fast`.

## Swift (`swift/`)

1. `swiftformat --lint .` (or `swiftformat .` when fixing).
2. `./build.sh`.
3. `swift test`.

## TypeScript (`typescript/`)

1. `bun install --frozen-lockfile`.
2. `bun format:check` (or `bun format` when fixing).
3. `bun lint:check` (type-check with `tsc` and `oxlint`, or `bun lint` when fixing).
4. `bun run build`.
5. `bun test`.

## Output parity

1. Build `rust/` and every selected implementation with its `build.sh`.
2. Run `./compare_output.sh` from the repository root.
   A missing executable is skipped by the script, so report it as not checked rather than as matching.
3. Investigate any mismatch with the diff command the script prints,
   and fix the diverging implementation rather than the Rust reference unless the task changes the reference behavior.
4. In fix mode, when the task intentionally changes results, run `./check.sh` and review the `othello_<lang>.txt` diffs.

Platform-specific checks that cannot run on this host are reported as unavailable, never as passed.
`compare_output.sh` and `check.sh` skip Swift on Windows.

## Completion and reporting

Wait for every started check and record its exit status.
Keep passing, failing, blocked, skipped, and diagnostic-only outcomes distinct,
including exact commands and working directories.
Report a check that could not run because of a missing tool, service, or platform as blocked, not passed.
Do not claim validation for another OS or architecture than the one actually checked.

Unless `check-only` was requested, diagnose and fix issues found by the checks with minimal scoped changes.
Use applicable formatters where appropriate, and inspect every autofix carefully.
Rerun failed checks and validation affected by the changes until they pass or a concrete blocker remains.
In `check-only` mode, report findings and suggested fixes without applying them.
Never weaken tests, lints, tolerances, expectations, or security checks to obtain a pass.

Finish with a concise summary of failures first, the parity results per implementation and board size,
validation gaps, the host OS and architecture actually checked,
any generated artifacts that were regenerated or replaced (such as `othello_<lang>.txt`),
and a final `git status --short` comparison identifying any unexpected modifications.
