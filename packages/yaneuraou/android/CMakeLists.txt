cmake_minimum_required(VERSION 3.18)

project(yaneuraou LANGUAGES CXX)

# The engine is always optimized, in debug builds of the app too: it is too slow to be used
# otherwise.
set(CMAKE_BUILD_TYPE Release)

set(SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../src")
file(GLOB_RECURSE ENGINE_SOURCES CONFIGURE_DEPENDS "${SOURCE_DIR}/*.cpp")

if(ANDROID_ABI STREQUAL "arm64-v8a")
  set(CPU ARMV8)
  set(CPU_OPTIONS -DUSE_NEON=8)
elseif(ANDROID_ABI STREQUAL "x86_64")
  set(CPU SSE42)
  set(CPU_OPTIONS -DUSE_SSE42 -msse4.2 -mpopcnt)
else()
  message(FATAL_ERROR "The engine has no optimized code for ${ANDROID_ABI}")
endif()

# The engine is a program, started as a process of its own. Android only installs, and only lets an
# app run, files that are named like libraries.
add_executable(yaneuraou ${ENGINE_SOURCES})
set_target_properties(yaneuraou PROPERTIES
  PREFIX "lib"
  SUFFIX ".so"
  RUNTIME_OUTPUT_DIRECTORY "${CMAKE_LIBRARY_OUTPUT_DIRECTORY}"
)
target_include_directories(yaneuraou PRIVATE "${SOURCE_DIR}")
# The options of source/Makefile, for the edition that reads the TsuyouraOu 11 mini network.
target_compile_definitions(yaneuraou PRIVATE
  NDEBUG
  _LINUX
  UNICODE
  NO_EXCEPTIONS
  IS_64BIT
  YANEURAOU_ENGINE_SFNN
  YANEURAOU_ENGINE_SFNN_ka2_4096_8_64_progress8
  "NNUE_ARCHITECTURE_HEADER=\"architectures/SFNN_ka2_4096_8_64_progress8.h\""
  # What the author of the network recommends.
  "ENGINE_OPTIONS=\"FV_SCALE=24\""
  "TARGET_CPU=\"${CPU}\""
)
target_compile_options(yaneuraou PRIVATE
  -std=c++17 -O3 -ffast-math -fno-exceptions -fno-rtti -fpermissive -flto -w
  ${CPU_OPTIONS}
)
# Android 15 supports pages of 16 kB.
target_link_options(yaneuraou PRIVATE -flto -fuse-ld=lld -Wl,-z,max-page-size=16384 -Wl,-s)
