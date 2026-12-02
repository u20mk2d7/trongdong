add_library(dragold_ipc STATIC
)

target_include_directories(dragold_ipc
    PUBLIC
        ${CMAKE_SOURCE_DIR}/src
)

target_link_libraries(dragold_ipc
    PRIVATE
        Boost::boost
        OpenSSL::SSL
        OpenSSL::Crypto
)

target_compile_features(dragold_ipc PUBLIC cxx_std_23)

target_compile_options(dragold_ipc PRIVATE
    -Wall -Wextra -Wpedantic
    -Wconversion -Wsign-conversion -Wshadow
)
