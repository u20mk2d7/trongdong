find_package(GTest QUIET CONFIG)
find_package(benchmark QUIET CONFIG)

if(GTest_FOUND)
    add_executable(math_unit_tests
	    test_tick_math.cpp
    )
    target_link_libraries(math_unit_tests
        PRIVATE
            math::src
            GTest::gtest_main
    )
    include(GoogleTest)
    gtest_discover_tests(math_unit_tests)
endif()

if(benchmark_FOUND)
    add_executable(math_bench
	    bench_tick_math.cpp
    )
    target_link_libraries(math_bench
        PRIVATE
            math::src
            benchmark::benchmark_main
    )
endif()
