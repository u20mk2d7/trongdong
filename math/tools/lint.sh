#!/usr/bin/env bash
# Usage: scripts/lint.sh <build_dir> [file_or_regex]
#   no 2nd argument  all tools on src/
#   a file clang-tidy, cppcheck, Flawfinder on that file (no Infer)
#   a regex clang-tidy on matching files; the other tools on src/
# Env: JOBS, TIDY_BIN, RUN_TIDY_BIN
# Use a Debug build: Release adds GCC LTO flags that Clang-based tools may reject.
set -euo pipefail

usage="usage: $0 <build_dir> [file_or_regex]"
[[ $# -ge 1 && $# -le 2 ]] || { echo "$usage" >&2; exit 2; }
if [[ ! -f "$1/compile_commands.json" ]]; then
    echo "error: compile_commands.json not found in $1" >&2
    echo "hint: configure with CMAKE_EXPORT_COMPILE_COMMANDS=ON" >&2
    exit 2
fi

BUILD=$(cd "$1" && pwd)
ROOT=$(cd "$(dirname "$0")/.." && pwd)
DB="$BUILD/compile_commands.json"
JOBS="${JOBS:-$(nproc 2>/dev/null || sysctl -n hw.ncpu)}"
echo $BUILD
echo $ROOT
echo $DB
echo $JOBS

FILE=""
FILTER="${2:-^$ROOT/src/}"
if [[ $# -eq 2 && -f "$2" ]]; then
    FILE="$(cd "$(dirname "$2")" && pwd)/$(basename "$2")"
fi

# Keep the preferred binary if it exists, else fall back to the generic name
pick() { if command -v "$1" >/dev/null 2>&1; then echo "$1"; else echo "$2"; fi; }
TIDY_BIN=$(pick "${TIDY_BIN:-clang-tidy-19}" clang-tidy)
RUN_TIDY_BIN=$(pick "${RUN_TIDY_BIN:-run-clang-tidy-19}" run-clang-tidy)

failed=()
run() {
    local name=$1; shift
    if ! command -v "$1" >/dev/null 2>&1; then echo "== $name: not installed, skipped"; return; fi
    echo "== $name"
    "$@" || failed+=("$name")
}

# --- clang-tidy (required; includes clang-analyzer-* if enabled in .clang-tidy) ---
EXTRA=-extra-arg=-Wno-unknown-warning-option
echo "== clang-tidy"
if ! command -v "$TIDY_BIN" >/dev/null 2>&1; then
    echo "error: clang-tidy not found" >&2
    failed+=(clang-tidy)
elif [[ -n "$FILE" ]]; then
    "$TIDY_BIN" -p "$BUILD" "$EXTRA" "$FILE" || failed+=(clang-tidy)
elif command -v "$RUN_TIDY_BIN" >/dev/null 2>&1; then
    "$RUN_TIDY_BIN" -quiet -p "$BUILD" -clang-tidy-binary "$TIDY_BIN" \
        -j "$JOBS" "$EXTRA" "$FILTER" || failed+=(clang-tidy)
else
    find "$ROOT/src" -type f \( -name '*.cpp' -o -name '*.cc' -o -name '*.cxx' \) \
        | grep -E -- "$FILTER" | tr '\n' '\0' \
        | xargs -0 -P "$JOBS" -n 1 "$TIDY_BIN" -p "$BUILD" "$EXTRA" || failed+=(clang-tidy)
fi

# --- cppcheck, Flawfinder, Infer (optional) ---
TARGET="${FILE:-$ROOT/src}"
CPPCHECK_FILTER="${FILE:-$ROOT/src/*}"

# Headers have no entry in compile_commands.json, so cppcheck cannot select them
if [[ "$FILE" =~ \.(h|hh|hpp|hxx)$ ]]; then
    echo "== cppcheck: skipped for a header"
else
    run cppcheck cppcheck --project="$DB" --file-filter="$CPPCHECK_FILTER" -j "$JOBS" \
        --enable=warning,performance,portability --inline-suppr \
        --suppress=missingIncludeSystem --suppress='*:*/.conan2/*' --error-exitcode=1
fi

run flawfinder flawfinder --error-level=4 "$TARGET"

if [[ -z "$FILE" ]]; then
    run infer infer run --compilation-database "$DB" -j "$JOBS" \
        --results-dir "$BUILD/infer-out" --fail-on-issue
fi

if ((${#failed[@]})); then echo "FAILED: ${failed[*]}" >&2; exit 1; fi
echo "All available checks passed"

infer run --compilation-database compile_commands.json

CodeChecker analyze ./compile_commands.json -o ./reports

scan-build make # https://clang.llvm.org/docs/ClangStaticAnalyzer.html

cppcheck --project=compile_commands.json --enable=warning,performance,portability --inline-suppr -j $(nproc)

valgrind