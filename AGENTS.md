# Agent instructions

## Project Overview

This is a polyglot implementation of Othello (Reversi),
a CLI game implemented in multiple programming languages for learning and comparison purposes.
Each implementation follows the same architecture and logic while adhering to language-specific best practices.
See [README.md](README.md) for the background and the per-language notes.

## Planning

When Plan Mode is active or when creating or adjusting an implementation plan,
read and follow `.agents/skills/plan-workflow/SKILL.md`.

## Agent Commands and Rules

Reusable command prompts live in [`.agents/commands/`](.agents/commands/)
and scoped rules live in [`.agents/rules/`](.agents/rules/).
`.claude/commands`, `.cursor/commands`, and `.opencode/commands` link to `.agents/commands/`.
`.agents/skills/<name>/SKILL.md` links to `.agents/commands/<name>.md` for agents that discover slash commands as skills.
`.claude/rules` links to `.agents/rules/`,
the `.mdc` files in `.cursor/rules/` link to its files because Cursor reads only `.mdc` rules there,
and `opencode.json` loads them as opencode instructions.
`CLAUDE.md` and `.github/copilot-instructions.md` are symlinks to this file.
Edit only the canonical files in `.agents/` and `AGENTS.md`.

- `/all-checks [scope] [check-only] [parity]` runs the applicable verification suite
  and fixes found issues by default. Add `check-only` to report without applying fixes.
- `/code-review [scope] [changes|base=<ref>] [focus]` reviews current project code without editing.
- `/guidelines-review [scope] [changes|path] [check-only]` applies small,
  behavior-preserving organization and style fixes.
- `/plan-workflow [goal or plan to adjust]` creates or adjusts an implementation plan
  with commit, test, guideline, and verification steps.
- `/update-deps [dependency|all] [version] [check-only]` updates dependencies
  and adapts the code to their release notes.
- `/commit` splits completed work into logical commits using
  [`.agents/rules/commit-messages.md`](.agents/rules/commit-messages.md).

Scopes default to `all` and accept the implementation directory names:
`cpp`, `csharp`, `go`, `java`, `kotlin`, `kotlin-native`, `python`, `rust`, `swift`, and `typescript`.
`/code-review` and `/guidelines-review` also accept `scripts` for the shell scripts.

## Project Goals

1. Learn and compare different programming languages.
2. Maintain consistent architecture across all implementations.
3. Follow best practices and idiomatic code for each language.
4. Provide a practical reference for syntax, formatting, and tooling.

## Architecture

All language implementations follow this consistent structure:

- **main**: Command line argument handling and game initialization
- **othello**: Main gameplay loop
- **board**: Game board state and logic
- **player**: Player object for moves and state management
- **models**: Shared classes and enums
- **settings**: Game and player configuration
- **utils**: Helper functions
- **colorprint**: Terminal color printing and string formatting helpers

## Behavior Parity

Every implementation must produce the same game output for the same arguments.
The Rust implementation is the canonical reference.

- `./compare_output.sh [--color] [BOARD_SIZE...]` runs every built executable in autoplay test mode (`<size> -atl`)
  and diffs the full output against `rust/othello_rust`, ignoring the language banner line and ANSI color codes
  unless `--color` is given.
- `./check.sh` runs each built executable for board sizes 4 to 10,
  rewrites the `othello_<lang>.txt` result files in the repository root, and diffs them against each other.
- `./build.sh [--test] [--force]` runs every implementation's `build.sh`, and `--test` also runs their tests.
- Each implementation directory has its own `build.sh` with `-t`/`--test` and `-f`/`--force` options.

A behavior change in one implementation is incomplete until the other implementations match it,
unless the task explicitly targets a single language.

## Language-Specific Guidelines

### Python (`python/`, Python 3.15+)

- Use type hints extensively
- Follow PEP8 style (max line length: 100 chars, not 79)
- Use uv for dependency management (`pyproject.toml` and `uv.lock`)
- Format and lint with ruff, and type-check with ty
- Use colorama for terminal colors
- Run tests with pytest

### C++ (`cpp/`, C++23)

- Uses CMake, driven by `cpp/build.sh`
- Follow ISO recommended naming style (snake_case)
- Uses fmt library for formatting and colors
- Format with ClangFormat (`cpp/.clang-format`)
- Lint with clang-tidy (`cpp/.clang-tidy`)
- Tests live in `cpp/tests/` and run with CTest
- Max line length: 100 chars

### C# (`csharp/`, .NET 10, C# 14)

- Follow C# style guide (PascalCase)
- Max line length: 100 chars
- Format with the `dotnet format` command
- Uses Pastel for terminal colors
- Tests live in `csharp/Othello.Tests/`

### Swift (`swift/`, Swift 6.2)

- Use Swift Package Manager (no Xcode project)
- Format with swiftformat
- Use ColorizeSwift for terminal colors
- Must work cross-platform
- Tests live in `swift/Tests/`

### Rust (`rust/`, 2024 edition)

- Use cargo for build and dependency management
- Format with rustfmt (`rust/.rustfmt.toml`, max width 100)
- Lint with clippy and treat warnings as errors
- Uses the colored crate for terminal colors and clap for argument parsing
- Unit tests live next to the code in `#[cfg(test)]` modules

### Go (`go/`, Go 1.24+)

- Format with gofmt (`go/format.sh`)
- Lint with golangci-lint (`go/.golangci.yml`)
- Follow standard Go project structure
- Uses Aurora for terminal colors
- Tests live next to the code as `*_internal_test.go` files in `go/othello/`

### Kotlin (`kotlin/` for the JVM, `kotlin-native/` for a native executable, Kotlin 2)

- Use the Gradle wrapper for build management
- Follow Kotlin coding conventions
- Format with ktlint through Spotless (`./gradlew spotlessApply`)

### Java (`java/`, Java 25)

- Use the Gradle wrapper for build management
- Follow standard Java conventions
- Format with the Eclipse formatter through Spotless (`./gradlew spotlessApply`, `java/eclipse-format.xml`)

### TypeScript (`typescript/`)

- Follow TypeScript best practices
- Use appropriate type definitions
- Use Bun
- Format with oxfmt (`bun format`)
- Lint and type-check with oxlint and `tsc` (`bun lint`)
- Uses chalk for terminal colors and Commander.js for the CLI

## Code Consistency Rules

1. **Architecture Consistency**: When modifying one language implementation,
   consider if similar changes are needed in other languages to maintain feature parity
2. **Minimal Changes**: Keep implementations as similar as possible across languages while respecting language idioms
3. **File Organization**: Match file and module structure across all implementations
4. **Naming Conventions**: Use the same conceptual names for classes, methods, and variables
   (adapted to language naming conventions)

## Development Workflow

1. **Before Making Changes**:
   - Check if similar functionality exists in other language implementations
   - Review language-specific formatting and linting rules
   - Understand the existing test infrastructure

2. **Testing**:
   - Each language has its own tests
   - Run language-specific tests before committing
   - Maintain test coverage where it exists
   - Tests should validate game logic consistency
   - Compare output against the Rust reference with `./compare_output.sh` after behavior changes

3. **Formatting and Linting**:
   - Always run the language's formatter before committing
   - Fix linting issues for the specific language
   - Follow the .editorconfig settings (4 spaces, UTF-8, LF line endings)
   - The repository uses [prek](https://prek.j178.dev) hooks configured in `.pre-commit-config.yaml`,
     including shfmt and ShellCheck for shell scripts

4. **Documentation**:
   - Update README.md if adding new languages or major features
   - Update language-specific README files for implementation details
   - Keep comments concise and explain "why" not "what"

## CI/CD

- Each language has its own GitHub Actions workflow in `.github/workflows/`
- Workflows run on pushes to main and pull requests
- Workflows include formatting checks, linting, and testing
- All checks must pass before merging
- Dependabot keeps each implementation's dependencies up to date (`.github/dependabot.yml`)

## Common Pitfalls to Avoid

1. Don't mix language conventions (e.g., don't use snake_case in C# or PascalCase in Python)
2. Don't add dependencies without checking if they're necessary
3. Don't modify unrelated language implementations when fixing a single language
4. Don't remove or disable existing tests
5. Don't commit build artifacts or language-specific temporary files (check .gitignore)

## Dependencies and Security

- Don't add new dependencies unless they're absolutely necessary

## Making Changes

When asked to implement a feature or fix a bug:

1. Identify which language(s) are affected
2. Check if the same change should apply to other implementations
3. Make minimal, focused changes
4. Test in the specific language environment
5. Run formatting and linting tools

## Editor Configuration

The repository uses .editorconfig with these settings:

- Charset: UTF-8
- Line endings: LF
- Indent: 4 spaces (tab for Go)
- Insert final newline: true
- Trim trailing whitespace: true
- Max line length: 100 chars
