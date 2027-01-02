ctest --test-dir "${BUILD_DIR}" --output-on-failure --parallel
    for bin in "${BUILD_DIR}/tests"/*; do
      [[ -f "$bin" && -x "$bin" ]] || continue
      "$bin"
      "$bin" --gtest_filter='Suite.*'
      "$bin" --gtest_list_tests
      "$bin" --gtest_repeat=3 --gtest_shuffle
    done
