add_library(math_src STATIC
	tick_math.cpp
)

target_include_directories(math_src
    PUBLIC
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/../include>
)

target_link_libraries(math_src
    PUBLIC
        math_flags
    PRIVATE
        simdjson::simdjson
        OpenSSL::Crypto
)

if(CMAKE_SYSTEM_NAME STREQUAL "Linux" AND TARGET jemalloc::jemalloc)
    target_link_libraries(math_src PRIVATE jemalloc::jemalloc)
endif()

add_library(math::src ALIAS math_src)
