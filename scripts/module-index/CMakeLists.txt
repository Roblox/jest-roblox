cmake_minimum_required(VERSION 3.16)
project(JestModuleIndex LANGUAGES CXX C)

set(LUAU_BUILD_CLI OFF CACHE BOOL "" FORCE)
set(LUAU_BUILD_TESTS OFF CACHE BOOL "" FORCE)
add_subdirectory("${LUAU_SOURCE}" luau EXCLUDE_FROM_ALL)
add_executable(module-index main.cpp)
target_compile_features(module-index PRIVATE cxx_std_17)
target_link_libraries(module-index PRIVATE Luau.Ast)
