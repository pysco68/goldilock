include_guard()

# Only declare a target system when we are actually cross compiling, which is the case when
# building arm64 from an x64 host through vcvarsamd64_arm64.bat. Without it CMake assumes the
# host architecture and Boost.Context picks its x86_64 assembly sources, going looking for the
# 32 bit masm assembler rather than armasm64.
#
# Setting it on an arm64 host would be wrong the other way round: it puts CMake into cross
# compilation mode for a build that is in fact native, which suppresses the checks that need
# to run a compiled program.
if(NOT "$ENV{PROCESSOR_ARCHITECTURE}" STREQUAL "ARM64" AND NOT "$ENV{PROCESSOR_ARCHITEW6432}" STREQUAL "ARM64")
  set(CMAKE_SYSTEM_NAME Windows)
  set(CMAKE_SYSTEM_PROCESSOR ARM64)
endif()

# Build Boost.Context on the windows fiber API rather than on its own assembly.
#
# On arm64 Boost.Context wants to assemble make/jump/ontop_arm64_aapcs_pe_armasm.asm with
# armasm64, which it does by calling enable_language(ASM_ARMASM). CMake has no such
# assembler dialect - the one it knows for the microsoft arm assembler is ASM_MARMASM - so
# configuring dies on a missing CMakeASM_ARMASMLinkerInformation.cmake. Boost upstream has
# since made this switch automatically on windows/arm64 for the same reason; boost 1.85, the
# revision this project pins, still has to be told. The enable_language() call is guarded on
# the implementation being fcontext, so choosing winfib skips the assembler altogether.
#
# This applies to native arm64 builds just as much as to cross builds - it is the target
# architecture that selects the assembler, not the host.
set(BOOST_CONTEXT_IMPLEMENTATION winfib CACHE STRING "Boost.Context implementation (fcontext, ucontext, winfib)")

include(${CMAKE_CURRENT_LIST_DIR}/windows-msvc-cxx17.cmake)
