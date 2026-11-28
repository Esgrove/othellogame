#!/bin/bash
set -eo pipefail

# Format C++ code using ClangFormat

DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

cd "$DIR"
find "$DIR/src" "$DIR/tests" -type f \( -name "*.cpp" -o -name "*.hpp" \) \
    -exec clang-format --verbose -i -style=file:".clang-format" {} +
