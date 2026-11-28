---
name: update-deps
description: Update othellogame dependencies, then adapt the code to their release notes.
argument-hint: "[dependency|all] [version] [check-only]"
---

# Update dependencies

Move the project to newer dependency releases and adapt the code to what changed.
Arguments: $ARGUMENTS
Treat arguments or instructions appended to this command as the dependency, target version, and options.
If the arguments line still shows a literal `$ARGUMENTS` placeholder, use the text the user wrote after the command.
Without a dependency, or with `all`, refresh every dependency in every implementation.
A language directory name such as `rust` or `typescript` limits the update to that implementation.
A named dependency with a version such as `1.2.0` or `v1.2.0` selects that release.
A named dependency without a version selects its latest release.
`check-only` reports the available updates, the breaking changes, and the code they touch, without editing anything.

Each implementation manages its own dependencies:

- C++: `FetchContent_Declare` tags in `cpp/CMakeLists.txt` and `cpp/tests/CMakeLists.txt`.
- C#: `PackageReference` versions in `csharp/Othello/Othello.csproj` and `csharp/Othello.Tests/Othello.Tests.csproj`,
  and the .NET SDK version in `csharp/global.json`.
- Go: `go/go.mod` and `go/go.sum`.
- Java: `java/gradle/libs.versions.toml`, plugin versions in `java/build.gradle.kts`,
  and the Gradle wrapper in `java/gradle/wrapper/gradle-wrapper.properties`.
- Kotlin: plugin and dependency versions in `kotlin/build.gradle.kts` and its Gradle wrapper.
- Kotlin/Native: `kotlin-native/gradle/libs.versions.toml`, `kotlin-native/build.gradle.kts`, and its Gradle wrapper.
- Python: `python/pyproject.toml` and `python/uv.lock`.
- Rust: `rust/Cargo.toml` and `rust/Cargo.lock`, plus `rust-version` when a dependency raises its minimum toolchain.
- Swift: `swift/Package.swift` and `swift/Package.resolved`.
- TypeScript: `typescript/package.json` and `typescript/bun.lock`.
- GitHub Actions versions in `.github/workflows/`.

Dependabot (`.github/dependabot.yml`) opens grouped update pull requests for these ecosystems,
so check for open Dependabot pull requests that already cover the requested update.

## Find the releases

1. Read the current versions from the manifests.
2. List the available releases, for example with `cargo outdated`, `cargo search`, `uv tree --outdated`,
   `bun outdated`, `go list -m -u all`, `dotnet list package --outdated`,
   `gh release list -R <owner>/<repo>`, or the package registry (Maven Central and the Gradle plugin portal for Gradle).
   Stop and report if nothing newer than the current versions exists.
3. For each dependency with a major or otherwise breaking update, and for any named dependency,
   read the full notes of every release after the current one up to the target, not only the latest,
   because breaking changes accumulate across skipped releases.
4. Collect the breaking changes, deprecations, renamed or removed APIs, changed default features,
   and new minimum toolchain versions.

## Update the pins and lockfiles

Run each step from the implementation directory:

1. Rust: set any named dependency to the target `major.minor.patch` version in `Cargo.toml`,
   run `cargo upgrade -i` (requires `cargo install --locked cargo-edit`) for all dependencies,
   then `cargo update` to refresh `Cargo.lock`.
2. Python: `uv lock --upgrade` (or `uv lock --upgrade-package <name>`), then `uv sync --all-groups`.
3. Go: `go get -u ./...` (or `go get <module>@<version>`), then `go mod tidy`.
4. TypeScript: `bun update` (or `bun update <name>@<version>`), updating `package.json` ranges for major releases.
5. Swift: update version requirements in `Package.swift` when needed, then `swift package update`.
6. C#: `dotnet add <project> package <name> --version <version>` for each `PackageReference`,
   and the SDK version in `global.json` when moving to a new SDK release.
7. Java, Kotlin, and Kotlin/Native: edit the versions in `libs.versions.toml` or `build.gradle.kts`,
   and update the wrapper with `./gradlew wrapper --gradle-version <version>`.
8. C++: move the `GIT_TAG` of each `FetchContent_Declare` to the target release tag.
9. Keep shared tool versions, such as the ktlint version configured through Spotless,
   aligned between `kotlin/` and `kotlin-native/` unless one needs a different version.

Summarize the results for the user:
list every dependency that changed version, and flag any major bump for review.

## Adapt the code

1. Build everything the update touches (the affected implementation's `build.sh --test`).
   Fix each compile error at its cause, following the migration advice in the release notes.
2. Search the code for every API that the notes list as changed, removed, or renamed,
   because not every break is a compile error.
   Behavior changes in defaults, parsing, error types, and I/O can alter how the program or its tests behave.
3. Look for improvements the notes make possible, and apply the small ones that are clearly better:
   a new API that replaces a local workaround, a bug fix that makes a workaround unnecessary,
   or a new option that matches an existing custom implementation.
   List larger or debatable improvements for the user instead of doing them.
   Do not change user-visible behavior without asking, and report any such change the update forces.
4. Keep `AGENTS.md` and the READMEs accurate if the update changes what they state.
   Write them as current state, not as a changelog.

## Verify

1. Run the formatter, linter, and tests for every affected area, following `.agents/commands/all-checks.md`.
   Run `./compare_output.sh` after rebuilding, because a dependency such as a random number generator,
   argument parser, or color library can change the printed output.
2. Do not widen tolerances or edit expectations to make a test pass.
   A failing test after the update is either a real regression or a deliberate upstream change:
   find out which, and report it.

## Report

Do not commit unless the user asks.
When committing, follow `.agents/rules/commit-messages.md`:
a plain lockfile refresh uses the dependency refresh message, and code adaptations get their own area-prefixed commits.
Summarize:

- the old and new versions of each changed dependency, with major bumps called out,
- each code change and the release note that required it,
- improvements applied and improvements left for the user to decide,
- the verification that ran and its results, and anything that could not run.
