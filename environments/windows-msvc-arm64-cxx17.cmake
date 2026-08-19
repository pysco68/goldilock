include_guard()

# Cross compilation to arm64, driven from an x64 host through vcvarsamd64_arm64.bat.
#
# Declaring the target system is not optional here: without it CMake assumes the host
# architecture, and Boost.Context then picks its x86_64 assembly sources and goes looking
# for the 32 bit masm assembler rather than armasm64.
set(CMAKE_SYSTEM_NAME Windows)
set(CMAKE_SYSTEM_PROCESSOR ARM64)

# Build Boost.Context on the windows fiber API rather than on its own assembly.
#
# On arm64 Boost.Context wants to assemble make/jump/ontop_arm64_aapcs_pe_armasm.asm with
# armasm64, which it does by calling enable_language(ASM_ARMASM). CMake has no such
# assembler dialect - the one it knows for the microsoft arm assembler is ASM_MARMASM - so
# configuring dies on a missing CMakeASM_ARMASMLinkerInformation.cmake. Boost upstream has
# since made this switch automatically on windows/arm64 for the same reason; boost 1.85, the
# revision this project pins, still has to be told. The enable_language() call is guarded on
# the implementation being fcontext, so choosing winfib skips the assembler altogether.
set(BOOST_CONTEXT_IMPLEMENTATION winfib CACHE STRING "Boost.Context implementation (fcontext, ucontext, winfib)")

include(${CMAKE_CURRENT_LIST_DIR}/windows-msvc-cxx17.cmake)
