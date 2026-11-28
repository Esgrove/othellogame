#!/bin/bash
set -eo pipefail

USAGE="Usage: $(basename "$0") [OPTIONS]

Build Othello C++ binary.

OPTIONS: All options are optional
    -h | --help                 Display these instructions.
    -b | --build-type <type>    Specify build type for CMake. Default is 'Release'.
    -c | --clean                Clean temporary files before building.
    -f | --force                Force rebuild of main file so version info gets updated.
    -n | --ninja                Use Ninja generator instead of Visual Studio on Windows.
    -t | --test                 Build and run tests.
    -v | --verbose              Display commands being executed.
"

# Import common functions
DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source-path=SCRIPTDIR
# shellcheck source=../common.sh
source "$DIR/../common.sh"

init_options() {
    BUILD_TARGET=othello_cpp
    BUILD_TESTS=false
    BUILD_TESTS_FLAG=OFF
    BUILD_TYPE="Release"
    CLEAN=false
    FORCE_BUILD=false
    USE_NINJA=false

    while [ $# -gt 0 ]; do
        case "$1" in
            -h | --help)
                echo "$USAGE"
                exit 1
                ;;
            -b | --build-type)
                BUILD_TYPE="$2"
                shift
                ;;
            -c | --clean)
                CLEAN=true
                print_magenta "Cleaning..."
                git -C "$DIR" clean -fdx
                ;;
            -f | --force)
                FORCE_BUILD=true
                ;;
            -n | --ninja)
                USE_NINJA=true
                ;;
            -t | --test)
                BUILD_TARGET=othello_tests
                BUILD_TESTS=true
                BUILD_TESTS_FLAG=ON
                ;;
            -v | --verbose)
                set -x
                ;;
            *)
                print_warn "Unknown argument '$1'"
                print_usage_and_exit
                ;;
        esac
        shift
    done

    PROJECT_PATH="$REPO_ROOT/cpp"
    CMAKE_BUILD_DIR="$PROJECT_PATH/cmake-build-$BASH_PLATFORM"
    if [ "$BASH_PLATFORM" = windows ] && [ "$USE_NINJA" = false ]; then
        CMAKE_BUILD_DIR+="-vs"
    else
        CMAKE_BUILD_DIR+="-ninja"
    fi
    CMAKE_BUILD_DIR+="-$(echo "$BUILD_TYPE" | tr '[:upper:]' '[:lower:]')"
}

ccache_zero_stats() {
    if [ -n "$(command -v ccache)" ]; then
        echo "ccache: $(ccache --zero-stats)"
    else
        echo "ccache not installed"
    fi
}

ccache_show_stats() {
    if [ -n "$(command -v ccache)" ]; then
        echo "ccache:"
        ccache --show-stats
    else
        echo "ccache not installed"
    fi
}

generate_msvc_project() {
    if [ "$BASH_PLATFORM" != windows ]; then
        print_error_and_exit "Visual Studio generator can't be used on $BASH_PLATFORM"
    fi
    cmake -B "$CMAKE_BUILD_DIR" \
        -G "Visual Studio 18 2026" \
        -A x64 \
        -S "$PROJECT_PATH" \
        -DCMAKE_BUILD_TYPE="$BUILD_TYPE" \
        -DBUILD_TESTS=$BUILD_TESTS_FLAG
}

generate_ninja_project() {
    if [ -z "$(command -v ninja)" ]; then
        print_error_and_exit "ninja not found in path"
    fi
    # Use brew Clang which is typically more recent than Xcode's
    if [ "$BASH_PLATFORM" = "mac" ] && brew ls --versions llvm > /dev/null; then
        CC="$(brew --prefix llvm)/bin/clang"
        CXX="$(brew --prefix llvm)/bin/clang++"
        export CC
        export CXX
    fi
    cmake -B "$CMAKE_BUILD_DIR" \
        -G Ninja \
        -S "$PROJECT_PATH" \
        -DCMAKE_BUILD_TYPE="$BUILD_TYPE" \
        -DBUILD_TESTS=$BUILD_TESTS_FLAG
}

build_project() {
    cd "$PROJECT_PATH"
    if [ "$CLEAN" = true ]; then
        rm -rf "$CMAKE_BUILD_DIR"
    fi
    mkdir -p "$CMAKE_BUILD_DIR"

    export CCACHE_DIR="$CMAKE_BUILD_DIR/ccache"

    if [ "$FORCE_BUILD" = true ]; then
        # Touch main file to trigger rebuild so version info gets updated
        touch "$PROJECT_PATH/src/main.cpp"
    fi

    print_magenta "Building Othello C++..."

    if [ "$BASH_PLATFORM" = windows ] && [ "$USE_NINJA" = false ]; then
        echo "Generating Visual Studio project..."
        if ! generate_msvc_project; then
            print_yellow "CMake failed, removing existing cache and trying again..."
            rm -rf "$CMAKE_BUILD_DIR"
            generate_msvc_project
        fi
        print_magenta "Building $BUILD_TYPE"
        time cmake --build "$CMAKE_BUILD_DIR" --target "$BUILD_TARGET" --config "$BUILD_TYPE"
    else
        echo "Generating Ninja build..."
        if ! generate_ninja_project; then
            print_yellow "CMake failed, removing existing cache and trying again..."
            rm -rf "$CMAKE_BUILD_DIR"
            generate_ninja_project
        fi
        print_magenta "Building $BUILD_TYPE"
        ccache_zero_stats
        time ninja -C "$CMAKE_BUILD_DIR" "$BUILD_TARGET"
        ccache_show_stats
    fi
    print_green "Build successful"
}

move_exe_to_root() {
    cd "$PROJECT_PATH"
    local executable="othello_cpp"
    if [ "$BASH_PLATFORM" = windows ]; then
        executable="othello_cpp.exe"
    fi
    # Move executable from build dir to project root
    find "$CMAKE_BUILD_DIR" -type f -name "$executable" | head -n 1 | xargs -I {} mv {} "$executable"
    file "$executable"
    # Run executable to check it works and print the version info
    print_magenta "Version:"
    ./"$executable" --version
    print_magenta "Usage:"
    ./"$executable" -h || :
}

run_tests() {
    cd "$CMAKE_BUILD_DIR"
    print_magenta "Running tests..."
    ctest --output-on-failure
}

init_options "$@"
build_project

if [ "$BUILD_TESTS" = true ]; then
    run_tests
else
    move_exe_to_root
fi
