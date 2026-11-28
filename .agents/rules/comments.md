---
description: Commenting and documentation conventions for othellogame sources, scripts, and docs
trigger: glob
globs: cpp/**, csharp/**, go/**, java/**, kotlin/**, kotlin-native/**, python/**, rust/**, swift/**, typescript/**, *.sh, *.md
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
  - "*.md"
alwaysApply: false
---

# Commenting conventions

## Comment formatting

Comments in code and files that a change touches, and the documentation related to them, may be reformatted.
Leave comments in files the change does not touch as they are, unless asked to reformat them.

Use [Semantic Line Breaks](https://sembr.org/) in Markdown, comments, and doc comments.
Start a new line at sentence boundaries or natural clause boundaries.
Target about 100 characters per line, but prefer a clean sentence break over a strict width.
Do not wrap prose by splitting a sentence at an arbitrary point in the middle.

- Avoid dashes and semicolons in prose. Use commas and periods to separate ideas.
- Quote literal user input values, for example "y", "yes", "n", and "no".
- Avoid trailing end-of-line comments. Put a comment on its own line above the code.
- Avoid banner comments inside code. Use a doc comment or a focused module to explain a group of related items.
- Keep each source file's existing header comment, in the style its implementation already uses
  (module name, a short purpose line, author, and years), and give new source files the same header.
- Keep comments concise and explain why rather than what.

## Comments describe the current state, not change history

Comments, including doc, block, and line comments and those in SQL, YAML, TOML, and shell scripts,
must document what the code currently does and why.
Do not narrate the change that introduced the code,
the previous state of the PR, or what something "used to" do.

Avoid phrases like:

- "Before this PR / change / refactor..."
- "Previously..." / "Formerly..." / "Earlier..."
- "Used to..." / "No longer..." / "Now both/have/holds..."
- "As of the X split / migration / refactor..."
- "This PR / commit / branch..."

A reader of the merged file should be able to understand the comment
without any knowledge of the diff that produced it.

Code that migrates saved settings, caches, or data stays for good:
its comments describe what the migration does and why each step exists, not the change that introduced it.

## Item documentation

Document public items in each language's native style,
and keep the equivalent items documented consistently across implementations:

- Rust: `//!` module docs at the top of every file and `///` docs on public items,
  with an `# Errors` section on fallible public functions.
- Python: module and function docstrings, with type hints carrying the types.
- Go: doc comments starting with the identifier name on exported identifiers.
- C++: `///` comments on declarations in the `.hpp` headers, not on the definitions in `.cpp` files.
- C#: `///` XML documentation comments.
- Java and Kotlin: Javadoc and KDoc comments.
- Swift: `///` documentation comments.
- TypeScript: `/** */` TSDoc comments.

Outside C++ headers, put documentation on the definition, not on a re-export or forward declaration.
Give each implementation directory a short `README.md` covering its toolchain, dependencies, and build or test commands.

## Struct field and enum variant docstrings

- When one or more fields of a struct or record have a doc comment, give every field one.
  This applies to configuration, options, and API structs in particular.
- Document either every variant in an enum or none of them, rather than documenting just one value.
  For private enums with self-explanatory variant names, prefer no individual docstrings
  and put shared context in the enum's top-level docstring instead.

## Script headers and shell function doc comments

Start every shell script with a short `#` comment near the top explaining what it does.

Put a brief doc comment immediately above every shell function.
Explain its purpose and any non-obvious inputs or side effects.
