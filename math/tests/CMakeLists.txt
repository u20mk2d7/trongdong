find_package(GTest REQUIRED)
include(GoogleTest)

function(add_gtest_file target_name source_file)
  add_executable(${target_name} ${source_file})
  target_link_libraries(
    ${target_name}
      PRIVATE
        GTest::gtest_main
        ${PROJECT_NAME}_common
        ${PROJECT_NAME}_utility
        ${PROJECT_NAME}_exchange
        abseil::abseil
        absl::flags
        absl::flags_parse
        absl::strings
        boost::boost
        simdjson::simdjson
        jemalloc::jemalloc
        openssl::openssl
        flatbuffers::flatbuffers
        benchmark::benchmark_main
  )
  gtest_discover_tests(${target_name})
endfunction()

add_gtest_file(example example.cpp)
