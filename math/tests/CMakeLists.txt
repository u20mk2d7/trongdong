find_package(GTest QUIET CONFIG)
find_package(benchmark QUIET CONFIG)

if(GTest_FOUND)
    add_executable(antikythera_unit_tests
        # unit/example_test.cpp
    )
    target_link_libraries(antikythera_unit_tests
        PRIVATE
            antikythera::core
            GTest::gtest_main
    )
    include(GoogleTest)
    gtest_discover_tests(antikythera_unit_tests)
endif()

if(benchmark_FOUND)
    add_executable(antikythera_bench
        # bench/example_bench.cpp
    )
    target_link_libraries(antikythera_bench
        PRIVATE
            antikythera::core
            benchmark::benchmark_main
    )
endif()
