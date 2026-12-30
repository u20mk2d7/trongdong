#!/usr/bin/env bash
set -euo pipefail

PROFILE="${1:?usage: $0 default|gnu|clang|intel-sycl [build|test|bench|lint]}"
MODE="${2:-test}"
OUT="build-${PROFILE}"
BUILD_DIR="${OUT}/build/Release"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

echo "=== Cleaning folder ${OUT} ==="
rm -rf "${OUT}"

echo "=== Formatting sources code ==="
find src tests -type f \( -name "*.cpp" -o -name "*.h" -o -name "*.hpp" \
    -o -name "*.c" -o -name "*.cc" -o -name "*.cxx" \) \
    -exec clang-format -i --style=file {} +

echo "=== Conan install with profile (${PROFILE}) ==="
conan install . -pr:h="${PROFILE}" -pr:b="${PROFILE}" -s build_type=Release \
    -of="${OUT}" --build=missing

echo "=== Configure ==="
cmake -S . -B "${BUILD_DIR}" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="${BUILD_DIR}/generators/conan_toolchain.cmake" \
    -DCMAKE_BUILD_TYPE=Release

echo "=== compile_commands.json ==="
cp --remove-destination ./${BUILD_DIR}/compile_commands.json ./compile_commands.json

echo "=== Building ==="
cmake --build "${BUILD_DIR}" --parallel

echo "=== Mode ${MODE}==="
case "${MODE}" in
  build)
    "${BUILD_DIR}/src/antikythera" --config_file=.env/testnet.ini
    ;;
  test)
    ctest --test-dir "${BUILD_DIR}" --output-on-failure --parallel
    for bin in "${BUILD_DIR}/tests"/*; do
      [[ -f "$bin" && -x "$bin" ]] || continue
      "$bin"
      "$bin" --gtest_filter='Suite.*'
      "$bin" --gtest_list_tests
      "$bin" --gtest_repeat=3 --gtest_shuffle
    done

    ;;
  bench)
    "${BUILD_DIR}/bench/runBench"
    ;;
  lint)
    "./scripts/lint.sh" "${BUILD_DIR}"
    CodeChecker log -b "make" -o compile_commands.json
    infer run --compilation-database compile_commands.json
    make clean && infer run -- make
    ;;
  *)
    echo "unknown mode: ${MODE} (expected build|test|bench|lint)" >&2
    exit 1
    ;;
esac
