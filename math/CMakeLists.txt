cmake_minimum_required(VERSION 3.30)
project(math LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 26)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

include(CTest)

find_package(simdjson REQUIRED CONFIG)
find_package(OpenSSL REQUIRED CONFIG)

if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
    find_package(jemalloc QUIET CONFIG)
endif()

add_library(math_flags INTERFACE)
target_compile_options(math_flags INTERFACE
    -Wall -Wextra -Wpedantic -Werror
)
if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
    target_link_options(math_flags INTERFACE -Wl,--gc-sections)
elseif(APPLE)
    target_link_options(math_flags INTERFACE -Wl,-dead_strip)
endif()

add_subdirectory(src)

if(BUILD_TESTING AND EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/tests/CMakeLists.txt")
    add_subdirectory(tests)
endif()
