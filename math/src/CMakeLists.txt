add_library(antikythera_core STATIC
    # add .cpp files here
)

target_include_directories(antikythera_core
    PUBLIC
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/../include>
)

target_link_libraries(antikythera_core
    PUBLIC
        antikythera_flags
    PRIVATE
        simdjson::simdjson
        OpenSSL::Crypto
)

if(CMAKE_SYSTEM_NAME STREQUAL "Linux" AND TARGET jemalloc::jemalloc)
    target_link_libraries(antikythera_core PRIVATE jemalloc::jemalloc)
endif()

add_library(antikythera::core ALIAS antikythera_core)
