# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

set(XTRACT_SOURCES
    builders.c
    centroid.c
    context.c
    delta.c
    descriptors.c
    features.c
    grid.c
    helper.c
    init.c
    mean.c
    multivariate.c
    power_sum.c
    scalar.c
    sort.c
    stateful.c
    vector.c
    window.c)

set(XTRACT_THIRD_PARTY_SOURCES
    c-ringbuf/ringbuf.c
    ooura/fftsg.c)

add_library(xtract ${XTRACT_SOURCES} ${XTRACT_THIRD_PARTY_SOURCES})
add_library(xtract::xtract ALIAS xtract)

target_include_directories(xtract
    PUBLIC
        $<BUILD_INTERFACE:${PROJECT_SOURCE_DIR}/include>
        $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)

set_target_properties(xtract PROPERTIES
    C_STANDARD 99
    C_STANDARD_REQUIRED ON
    C_EXTENSIONS OFF
    POSITION_INDEPENDENT_CODE ON
    WINDOWS_EXPORT_ALL_SYMBOLS ON
    VERSION ${PROJECT_VERSION}
    SOVERSION ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR})

# The style warnings apply to the first-party sources only; the third-party
# directories keep their upstream style
if(NOT MSVC)
    target_compile_options(xtract PRIVATE -Wall -pedantic)
endif()
set_source_files_properties(${XTRACT_SOURCES} PROPERTIES COMPILE_OPTIONS "${XTRACT_STYLE_WARNINGS}")

if(APPLE)
    target_link_libraries(xtract PUBLIC "-framework Accelerate")
    set(XTRACT_PC_LIBS_PRIVATE "-framework Accelerate")
else()
    set(XTRACT_PC_LIBS_PRIVATE "")
endif()
if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
    target_compile_options(xtract PRIVATE -fopenmp-simd)
endif()
if(NOT APPLE AND NOT MSVC)
    target_link_libraries(xtract PUBLIC m)
    set(XTRACT_PC_LIBS_PRIVATE "-lm")
endif()

set(XTRACT_MUTATION_PLUGIN "" CACHE FILEPATH "Mull IR frontend plugin to compile the library with")
set(XTRACT_MUTATION_DIFF_REF "" CACHE STRING "Git reference: when set, only what differs from it is mutated")
set(XTRACT_MUTATION_DIFF_SCOPE lines CACHE STRING "What XTRACT_MUTATION_DIFF_REF limits the mutants to: the lines that differ, or every line of the files that differ as found when the build is configured")
set_property(CACHE XTRACT_MUTATION_DIFF_SCOPE PROPERTY STRINGS lines files)
if(XTRACT_MUTATION_PLUGIN)
    if(NOT CMAKE_C_COMPILER_ID MATCHES "Clang")
        message(FATAL_ERROR "XTRACT_MUTATION_PLUGIN needs a Clang compiler, the C compiler is ${CMAKE_C_COMPILER_ID}")
    endif()
    set(XTRACT_MULL_CONFIG ${PROJECT_SOURCE_DIR}/mull.yml)
    set(XTRACT_MUTATION_FILES "")
    if(XTRACT_MUTATION_DIFF_REF)
        # Mull skips every mutant, and passes, when it cannot resolve the
        # reference. The configuration names the commit, so that configuring
        # again after the reference has moved compiles the library again
        find_package(Git REQUIRED)
        execute_process(
            COMMAND ${GIT_EXECUTABLE} rev-parse --verify --quiet "${XTRACT_MUTATION_DIFF_REF}^{commit}"
            WORKING_DIRECTORY ${PROJECT_SOURCE_DIR}
            RESULT_VARIABLE diff_ref_missing
            OUTPUT_VARIABLE diff_commit
            OUTPUT_STRIP_TRAILING_WHITESPACE
            ERROR_QUIET)
        if(diff_ref_missing)
            message(FATAL_ERROR "XTRACT_MUTATION_DIFF_REF '${XTRACT_MUTATION_DIFF_REF}' is not a commit in ${PROJECT_SOURCE_DIR}")
        endif()
        if(NOT XTRACT_MUTATION_DIFF_SCOPE MATCHES "^(lines|files)$")
            message(FATAL_ERROR "XTRACT_MUTATION_DIFF_SCOPE is '${XTRACT_MUTATION_DIFF_SCOPE}': it is lines or files")
        endif()
        set(mull_scope "gitDiffRef: ${diff_commit}\ngitProjectRoot: ${PROJECT_SOURCE_DIR}\n")
        if(XTRACT_MUTATION_DIFF_SCOPE STREQUAL "files")
            # A change can let a mutant survive on a line of the same file
            # that it does not touch, which the lines that differ do not
            # show. With no C file that differs, no line of one differs
            # either, and the scope of lines has no mutant
            execute_process(
                COMMAND ${GIT_EXECUTABLE} diff --name-only --diff-filter=d ${diff_commit} -- src include
                WORKING_DIRECTORY ${PROJECT_SOURCE_DIR}
                RESULT_VARIABLE diff_failed
                OUTPUT_VARIABLE files_that_differ
                OUTPUT_STRIP_TRAILING_WHITESPACE)
            if(diff_failed)
                message(FATAL_ERROR "git diff --name-only ${diff_commit} failed in ${PROJECT_SOURCE_DIR}")
            endif()
            string(REPLACE "\n" ";" files_that_differ "${files_that_differ}")
            list(FILTER files_that_differ INCLUDE REGEX "\\.[ch]$")
            if(files_that_differ)
                set(mull_scope "includePaths:\n")
                foreach(file IN LISTS files_that_differ)
                    string(REGEX REPLACE "([.+])" "\\\\\\1" pattern "${file}")
                    string(APPEND mull_scope "  - .*/${pattern}\n")
                endforeach()
                list(JOIN files_that_differ "," XTRACT_MUTATION_FILES)
            endif()
        endif()
        set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS ${PROJECT_SOURCE_DIR}/mull.yml)
        file(READ ${PROJECT_SOURCE_DIR}/mull.yml mull_config)
        set(XTRACT_MULL_CONFIG ${PROJECT_BINARY_DIR}/mull.yml)
        file(CONFIGURE OUTPUT ${XTRACT_MULL_CONFIG}
            CONTENT "${mull_config}${mull_scope}"
            @ONLY)
    endif()
    set(XTRACT_MULL_CONFIG ${XTRACT_MULL_CONFIG} PARENT_SCOPE)
    set(XTRACT_MUTATION_FILES "${XTRACT_MUTATION_FILES}" PARENT_SCOPE)
    # The plugin picks the mutants as it compiles, so the configuration that
    # limits them to the lines of a difference is set for the compiler, and a
    # change to it compiles the library again
    set_target_properties(xtract PROPERTIES C_COMPILER_LAUNCHER "${CMAKE_COMMAND};-E;env;MULL_CONFIG=${XTRACT_MULL_CONFIG}")
    get_target_property(xtract_sources xtract SOURCES)
    set_source_files_properties(${xtract_sources} PROPERTIES OBJECT_DEPENDS ${XTRACT_MULL_CONFIG})
    target_compile_options(xtract PRIVATE -fpass-plugin=${XTRACT_MUTATION_PLUGIN} -grecord-command-line)
endif()

list(TRANSFORM XTRACT_SOURCES PREPEND ${CMAKE_CURRENT_SOURCE_DIR}/ OUTPUT_VARIABLE XTRACT_SOURCE_PATHS)

set(XTRACT_CLANG clang CACHE STRING "clang executable for the analyze target")
add_custom_target(analyze
    COMMAND ${CMAKE_COMMAND}
        -DCLANG=${XTRACT_CLANG}
        -DCOMPILE_COMMANDS=${PROJECT_BINARY_DIR}/compile_commands.json
        "-DSOURCES=${XTRACT_SOURCE_PATHS}"
        -P ${PROJECT_SOURCE_DIR}/cmake/analyze.cmake
    DEPENDS xtract
    VERBATIM)

# cppcheck checks every preprocessor configuration of the first-party
# sources, the Accelerate branches included. It cannot evaluate Clang's
# __has_feature(), so the configurations that define it are left out
add_custom_target(cppcheck
    COMMAND cppcheck --enable=warning,performance,portability --std=c99
        --inline-suppr --error-exitcode=1 --quiet -U__has_feature
        -I ${PROJECT_SOURCE_DIR}/include -I ${CMAKE_CURRENT_SOURCE_DIR}
        ${XTRACT_SOURCE_PATHS}
    COMMAND ${CMAKE_COMMAND} -E echo "cppcheck clean"
    VERBATIM)

include(CMakePackageConfigHelpers)

install(TARGETS xtract EXPORT xtractTargets
    ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(DIRECTORY ${PROJECT_SOURCE_DIR}/include/xtract DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT xtractTargets
    NAMESPACE xtract::
    DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/xtract)

configure_package_config_file(${PROJECT_SOURCE_DIR}/cmake/xtractConfig.cmake.in
    ${PROJECT_BINARY_DIR}/xtractConfig.cmake
    INSTALL_DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/xtract)
write_basic_package_version_file(${PROJECT_BINARY_DIR}/xtractConfigVersion.cmake
    COMPATIBILITY SameMajorVersion)
install(FILES
    ${PROJECT_BINARY_DIR}/xtractConfig.cmake
    ${PROJECT_BINARY_DIR}/xtractConfigVersion.cmake
    DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/xtract)

# The pkg-config prefix is written relative to the installed .pc file, so it
# follows an install prefix given at install time; libdir and includedir are
# written under ${prefix}, so --define-variable=prefix relocates them. An
# absolute CMAKE_INSTALL_LIBDIR or CMAKE_INSTALL_INCLUDEDIR is kept verbatim
set(XTRACT_PC_DIR ${CMAKE_INSTALL_FULL_LIBDIR}/pkgconfig)
file(RELATIVE_PATH XTRACT_PC_PREFIX ${XTRACT_PC_DIR} ${CMAKE_INSTALL_PREFIX})
string(REGEX REPLACE "/$" "" XTRACT_PC_PREFIX "${XTRACT_PC_PREFIX}")
foreach(dir LIBDIR INCLUDEDIR)
    if(IS_ABSOLUTE "${CMAKE_INSTALL_${dir}}")
        set(XTRACT_PC_${dir} "${CMAKE_INSTALL_${dir}}")
    else()
        set(XTRACT_PC_${dir} "\${prefix}/${CMAKE_INSTALL_${dir}}")
    endif()
endforeach()
configure_file(${PROJECT_SOURCE_DIR}/cmake/xtract.pc.in ${PROJECT_BINARY_DIR}/xtract.pc @ONLY)
install(FILES ${PROJECT_BINARY_DIR}/xtract.pc DESTINATION ${CMAKE_INSTALL_LIBDIR}/pkgconfig)
