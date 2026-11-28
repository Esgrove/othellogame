---
description: Code organization, module boundaries, and file structure for othellogame
trigger: glob
globs: cpp/**, csharp/**, go/**, java/**, kotlin/**, kotlin-native/**, python/**, rust/**, swift/**, typescript/**, *.sh
paths:
  - "cpp/**"
  - "csharp/**"
  - "go/**"
  - "java/**"
  - "kotlin/**"
  - "kotlin-native/**"
  - "python/**"
  - "rust/**"
  - "swift/**"
  - "typescript/**"
  - "*.sh"
alwaysApply: false
---

# Code organization

These rules apply to the first-party C++, C#, Go, Java, Kotlin, Python, Rust, Swift, and TypeScript implementations
and the shell scripts in othellogame.
Never edit build outputs, lockfiles by hand, or the build-script-generated version files
`python/othello/version.py` and `typescript/src/version.ts`.
Regenerate them with the implementation's `build.sh` instead.

## Implementation boundaries and parity

- Each implementation is self-contained in its own top-level directory with its own build, tests, and `build.sh`.
  Do not share code or build state between implementations.
- Every implementation uses the same modules:
  `main` (arguments and entry point), `othello` (gameplay loop), `board`, `player`, `models`, `settings`,
  `utils`, and `colorprint`, named according to the language's conventions.
- Every implementation must print the same output as the Rust reference in `rust/` for the same arguments,
  apart from the language banner line.
  Verify with `./compare_output.sh` after building.
- Keep the same conceptual names, function boundaries, and control flow across implementations
  where the language allows it, so the implementations stay easy to compare side by side.
- Keep each language's tests where that implementation already keeps them.

## Formatting

Every implementation follows the root `.editorconfig` (UTF-8, LF, 4-space indents, tabs for Go)
and a 100-column line limit.

## Rust (`rust/`)

Format with `cargo fmt` (`rust/.rustfmt.toml`) and lint with `cargo clippy --all-targets -- -Dwarnings`.
`unsafe_code` is forbidden, and `rust/clippy.toml` allows `unwrap` in tests.
Build metadata comes from `build.rs` through `src/version.rs`.

Keep `use` imports at the top of each file or module, never inside functions.
Place platform- or config-gated imports at file scope behind the same `#[cfg]` gate as the code that uses them.
Order items within a Rust file or module as follows:

1. Module-level constants and statics.
2. Structs (public before private).
3. Enums (public before private).
4. Trait implementations and inherent `impl` blocks, in the order their types are defined.
5. Public functions.
6. Private functions.
7. The `#[cfg(test)]` module.

Within an `impl` block, put constructors and factories first
(`new`, `default`, `from_*`, and builder-style `with_*` methods that return `Self`).
Order the remaining methods by visibility first, then by receiver:

1. Public instance methods.
2. Public associated functions (no `self` receiver).
3. Private instance methods.
4. Private associated functions.

Declaration sorting is subordinate to correctness and lifetime or initialization dependencies.

- Keep visibility as narrow as possible.
- Use `anyhow` for errors in the binary, and `clap` derive macros for arguments.
- Give every `#[allow]` or `#[expect]` a `reason = "..."` and prefer `#[expect]` for intentional exceptions.
- Keep unit tests next to the code they exercise in a root-level `#[cfg(test)]` module, never nested.
- Use named constants instead of repeated or unexplained magic literals.

## C++ (`cpp/`)

- C++23 built with CMake through `cpp/build.sh`, using fmt and cxxopts fetched by CMake.
- Use snake_case naming as in the ISO C++ Core Guidelines.
- Keep declarations in `.hpp` headers and definitions in `.cpp` files under `cpp/src/`, and tests in `cpp/tests/`.
- Format with `clang-format` (`cpp/.clang-format`, or `cpp/format.sh`) and lint with clang-tidy (`cpp/.clang-tidy`).

## C# (`csharp/`)

- .NET 10 and C# 14, with the SDK pinned in `csharp/global.json`.
- Follow the C# coding conventions (PascalCase) with a 100-column limit.
- Keep the game in `csharp/Othello/` and the xUnit tests in `csharp/Othello.Tests/`.
- Format with `dotnet format` and check with `dotnet format --verify-no-changes`.

## Go (`go/`)

- Keep `main.go` as the entry point and the game in the `othello` package in `go/othello/`.
- Keep tests next to the code as `*_internal_test.go` files.
- Format with `gofmt -s` (`go/format.sh`) and lint with `golangci-lint run` (`go/.golangci.yml`).

## Java (`java/`)

- Java 25 with the Gradle wrapper, and versions in `java/gradle/libs.versions.toml`.
- Keep sources in `java/src/main/java/othello/` and tests in `java/src/test/java/othello/`.
- Format with Spotless and the Eclipse formatter (`java/eclipse-format.xml`):
  `./gradlew spotlessApply` to fix and `./gradlew spotlessCheck` to check.

## Kotlin (`kotlin/` and `kotlin-native/`)

- `kotlin/` targets the JVM and `kotlin-native/` builds a native executable from `src/nativeMain`.
  Keep the two implementations structurally identical where the platforms allow it.
- Follow the Kotlin coding conventions, formatted with ktlint through Spotless
  (`./gradlew spotlessApply` to fix and `./gradlew spotlessCheck` to check), using each directory's `.editorconfig`.

## Python (`python/`)

- Python 3.11+ managed with uv (`python/pyproject.toml` and `python/uv.lock`).
- Use type hints throughout and follow PEP 8 with a 100-column limit.
- Keep the package in `python/othello/` and pytest tests in `python/tests/`.
- Format and lint with ruff (`uv run ruff format` and `uv run ruff check`).

## Swift (`swift/`)

- Swift 6.2 with the Swift Package Manager and no Xcode project, so it builds on every platform.
- Keep the entry point in `swift/Sources/Othello/`, the game in `swift/Sources/OthelloLib/`,
  and tests in `swift/Tests/OthelloTests/`.
- Format with `swiftformat` (`swift/.swiftformat`).

## TypeScript (`typescript/`)

- TypeScript with the Bun runtime, dependencies in `typescript/package.json` and `typescript/bun.lock`.
- Keep sources in `typescript/src/` and `bun:test` tests in `typescript/tests/`.
- Format with oxfmt (`bun format`), and lint and type-check with oxlint and `tsc` (`bun lint`).

## File size and cohesion

- Keep each module focused on its concern from the shared architecture.
- Around 1000 lines of non-test code is a signal to inspect whether a file mixes separate concerns,
  not a hard limit or permission for arbitrary splits.
  A new module in one implementation usually needs a matching module in the others.

## Shell scripts

- Keep scripts in separate files rather than embedding them in configuration files,
  so they can be syntax-highlighted, formatted with `shfmt`, and linted with `shellcheck -x`.
- Start scripts with `set -eo pipefail` and source the root `common.sh`
  for platform detection, version info, and colored print helpers.
  Use `BASH_PLATFORM` (`mac`, `windows`, or `linux`) from `common.sh` for platform checks
  unless there is a clear reason for something else.
- Never define a `main` function in a shell script.
  Handle command-line arguments in a dedicated function (such as `init_options`) called at the top level
  before running the script's work.
- Give every option defined by a shell script both a short and a long form, and list both in its usage text.
  Use `-h` / `--help` for help.
- Always pass `--locked` to `cargo install`, including in setup instructions and error messages.
