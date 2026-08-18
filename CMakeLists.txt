# == DO NOT EDIT THE FOLLOWING LINES for the Raspberry Pi Pico VS Code Extension to work ==
if(WIN32)
    set(USERHOME $ENV{USERPROFILE})
else()
    set(USERHOME $ENV{HOME})
endif()
set(sdkVersion 2.3.0)
set(toolchainVersion 15_2_Rel1)
set(picotoolVersion 2.3.0)
set(picoVscode ${USERHOME}/.pico-sdk/cmake/pico-vscode.cmake)
if (EXISTS ${picoVscode})
    include(${picoVscode})
endif()
# ====================================================================================
set(PICO_BOARD pico CACHE STRING "Board type")

cmake_minimum_required(VERSION 3.21)

project(PicoRiscV ASM)
add_executable(PicoRiscV main.s)

set_target_properties(PicoRiscV PROPERTIES SUFFIX ".elf")

target_link_options(PicoRiscV PRIVATE
    -T${CMAKE_CURRENT_SOURCE_DIR}/cmake/RP2W.ld # Use our linker script
    -nostartfiles       # Don't use standard startup files (like crt0.o)
    -nodefaultlibs      # Don't use standard system libraries like libc
)