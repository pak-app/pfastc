cmake_minimum_required(VERSION 3.22)
project(pfastc VERSION 0.1.0 LANGUAGES C)

# C17 standard (strict, no compiler-specific extensions)
set(CMAKE_C_STANDARD 17)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

# Generate compile_commands.json for clangd / IDE autocomplete
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Build options
option(PFASTC_BUILD_TESTS "Build unit tests" ON)
option(PFASTC_ENABLE_ASAN "Enable AddressSanitizer and UndefinedBehaviorSanitizer" OFF)
option(PFASTC_ENABLE_TSAN "Enable ThreadSanitizer" OFF)

# Core static library (add your streaming engine .c files here)
add_library(pfastc_core STATIC
    src/pfastc.c
)
target_include_directories(pfastc_core PUBLIC
    ${CMAKE_CURRENT_SOURCE_DIR}/include
)

# Main executable
add_executable(pfastc
    src/main.c
)
target_link_libraries(pfastc PRIVATE pfastc_core)

# POSIX threads
find_package(Threads REQUIRED)
target_link_libraries(pfastc_core PUBLIC Threads::Threads)
target_link_libraries(pfastc PRIVATE Threads::Threads)

# Strict compiler warnings
if(MSVC)
    target_compile_options(pfastc_core PRIVATE /W4 /WX)
    target_compile_options(pfastc PRIVATE /W4 /WX)
else()
    set(PFASTC_WARNINGS -Wall -Wextra -Wpedantic -Wshadow -Wconversion -Werror)
    target_compile_options(pfastc_core PRIVATE ${PFASTC_WARNINGS})
    target_compile_options(pfastc PRIVATE ${PFASTC_WARNINGS})
endif()

# Release performance optimization
target_compile_options(pfastc_core PRIVATE $<$<CONFIG:Release>:-O3>)
target_compile_options(pfastc PRIVATE $<$<CONFIG:Release>:-O3>)

# Sanitizers (for debugging memory/concurrency issues)
if(PFASTC_ENABLE_TSAN)
    target_compile_options(pfastc_core PRIVATE -fsanitize=thread -g)
    target_link_options(pfastc_core PRIVATE -fsanitize=thread)
    target_compile_options(pfastc PRIVATE -fsanitize=thread -g)
    target_link_options(pfastc PRIVATE -fsanitize=thread)
elseif(PFASTC_ENABLE_ASAN)
    target_compile_options(pfastc_core PRIVATE -fsanitize=address,undefined -fno-omit-frame-pointer -g)
    target_link_options(pfastc_core PRIVATE -fsanitize=address,undefined)
    target_compile_options(pfastc PRIVATE -fsanitize=address,undefined -fno-omit-frame-pointer -g)
    target_link_options(pfastc PRIVATE -fsanitize=address,undefined)
endif()

# Unit tests via CTest
# if(PFASTC_BUILD_TESTS)
#     enable_testing()
#     add_executable(test_ringbuf tests/test_ringbuf.c)
#     target_link_libraries(test_ringbuf PRIVATE pfastc_core)
#     add_test(NAME ringbuf_basic COMMAND test_ringbuf)
# endif()
