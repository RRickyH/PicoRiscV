# ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
# ┃                       PicoRiscV |  RISC-V Toolchain                      ┃
# ┣━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┫
# ┃                            Roberto Hernández                             ┃
# ┃                                  2026                                    ┃
# ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛


set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR hazard3)
set(CMAKE_TRY_COMPILE_TARGET_TYPE "STATIC_LIBRARY")

# ── Validate Toolpath ──────────────────────────────────────────────────────
if(NOT "$ENV{TOOL_PATH}" STREQUAL "")
    set(TOOL_PATH $ENV{TOOL_PATH} CACHE FILEPATH "PRV tools path" FORCE)
endif()
if(NOT TOOL_PATH)
    message(
            FATAL_ERROR
            "[risc-v] You must define `TOOL_PATH` in order to use the "
            "risc-v toolchain."
    )
endif()
message(STATUS "[risc-v] TOOL_PATH found: ${TOOL_PATH}")

# ── Resolve C & ASM Compiler ────────────────────────────────────────────────
if(NOT CMAKE_C_COMPILER OR NOT CMAKE_ASM_COMPILER)
    message(STATUS "[risc-v] Auto detecting risc-v gcc...")
    find_program(
            _c_comp_path
            "riscv32-unknown-elf-gcc.exe"
            PATHS "${TOOL_PATH}/riscv-toolchain-14-x64-win/"
            PATH_SUFFIXES "bin"
    )
    if(NOT _c_comp_path)
        message(FATAL_ERROR "[risc-v] Unable to find risc-v gcc")
    endif()
    message(DEBUG "[risc-v] Found gcc: ${_c_comp_path}")

    set(CMAKE_C_COMPILER ${_c_comp_path} CACHE FILEPATH "PRV C Compiler Path" FORCE)
    set(CMAKE_ASM_COMPILER ${_c_comp_path} CACHE FILEPATH "PRV ASM Compiler Path" FORCE)

    unset(_c_comp_path)
endif()
message(STATUS "[risc-v] Using C Compiler: ${CMAKE_C_COMPILER}")
message(STATUS "[risc-v] Using ASM Compiler: ${CMAKE_ASM_COMPILER}")

# ── Resolve C++ Compiler ────────────────────────────────────────────────────
if(NOT CMAKE_CXX_COMPILER)
    message(STATUS "[risc-v] Auto detecting risc-v g++...")
    find_program(
            _cpp_comp_path
            "riscv32-unknown-elf-g++.exe"
            PATHS "${TOOL_PATH}/riscv-toolchain-14-x64-win/"
            PATH_SUFFIXES "bin"
    )
    if(NOT _cpp_comp_path)
        message(FATAL_ERROR "Unable to find risc-v g++")
    endif()
    message(DEBUG "[risc-v] Found g++: ${_cpp_comp_path}")

    set(CMAKE_CXX_COMPILER ${_cpp_comp_path} CACHE FILEPATH "PRV C++ Compiler Path" FORCE)

    unset(_cpp_comp_path)
endif()
message(STATUS "[risc-v] Using C++ Compiler: ${CMAKE_CXX_COMPILER}")

# ── CMake Flags ─────────────────────────────────────────────────────────────
set(CMAKE_ASM_FLAGS "${CMAKE_ASM_FLAGS} -march=rv32imac_zicsr -mabi=ilp32")