# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

# Fails when a Mull run leaves a mutant alive that the list of equivalent
# mutants does not hold. A mutant is named by its file, its mutator, the
# text of its line and its column in that text, so an entry outlives a
# change to the lines above it. With COMPLETE set, also fails on an entry
# that no surviving mutant matches, which a run over every line would have,
# unless the run made no mutant with that entry's mutator: one list serves
# runs with different sets of mutators.
#
#   cmake -DREPORT=<mutation.json> -DLIST=<tsv> -DSOURCE_DIR=<dir>
#         [-DCOMPLETE=ON] -P mutation_survivors.cmake
#
# Each line of the list is: path, mutator, column, line text, reason,
# separated by tabs. Lines that begin with # are comments.

cmake_minimum_required(VERSION 3.21)

foreach(required REPORT LIST SOURCE_DIR)
    if(NOT DEFINED ${required})
        message(FATAL_ERROR "mutation_survivors: ${required} is not set")
    endif()
endforeach()

# Semicolons, brackets and backslashes end, join or escape CMake list
# elements, and C uses all three
function(encode out text)
    string(REPLACE "\\" "<backslash>" text "${text}")
    string(REPLACE ";" "<semicolon>" text "${text}")
    string(REPLACE "[" "<open>" text "${text}")
    string(REPLACE "]" "<close>" text "${text}")
    set(${out} "${text}" PARENT_SCOPE)
endfunction()

function(decode out text)
    string(REPLACE "<semicolon>" ";" text "${text}")
    string(REPLACE "<open>" "[" text "${text}")
    string(REPLACE "<close>" "]" text "${text}")
    string(REPLACE "<backslash>" "\\" text "${text}")
    set(${out} "${text}" PARENT_SCOPE)
endfunction()

file(READ "${LIST}" list_text)
encode(list_text "${list_text}")
string(REPLACE "\n" ";" list_lines "${list_text}")
set(expected "")
set(number 0)
foreach(line IN LISTS list_lines)
    math(EXPR number "${number} + 1")
    if(line STREQUAL "" OR line MATCHES "^#")
        continue()
    endif()
    string(REPLACE "\t" ";" fields "${line}")
    list(LENGTH fields count)
    if(NOT count EQUAL 5)
        message(FATAL_ERROR "${LIST}:${number}: expected 5 fields separated by tabs, found ${count}")
    endif()
    list(GET fields 4 reason)
    if(reason STREQUAL "")
        message(FATAL_ERROR "${LIST}:${number}: the entry gives no reason")
    endif()
    list(SUBLIST fields 0 4 key)
    string(JOIN "\t" key ${key})
    list(APPEND expected "${key}")
endforeach()

# Mull writes no report when no line it mutates is in the run
if(NOT EXISTS "${REPORT}")
    if(COMPLETE)
        message(FATAL_ERROR "mutation_survivors: no report at ${REPORT}")
    endif()
    return()
endif()

file(READ "${REPORT}" report)
string(JSON file_count LENGTH "${report}" files)
set(unlisted "")
set(mutators_run "")
if(file_count GREATER 0)
    math(EXPR last_file "${file_count} - 1")
    foreach(f RANGE ${last_file})
        string(JSON path MEMBER "${report}" files ${f})
        file(RELATIVE_PATH relative "${SOURCE_DIR}" "${path}")
        string(JSON mutants GET "${report}" files "${path}" mutants)
        string(JSON mutant_count LENGTH "${mutants}")
        if(mutant_count EQUAL 0)
            continue()
        endif()
        set(lines_read OFF)
        math(EXPR last_mutant "${mutant_count} - 1")
        foreach(m RANGE ${last_mutant})
            string(JSON status GET "${mutants}" ${m} status)
            string(JSON mutator GET "${mutants}" ${m} mutatorName)
            list(APPEND mutators_run "${mutator}")
            if(status STREQUAL "Killed" OR status STREQUAL "Timeout")
                continue()
            endif()
            if(NOT lines_read)
                string(JSON source GET "${report}" files "${path}" source)
                encode(source "${source}")
                string(REPLACE "\n" ";" source_lines "${source}")
                set(lines_read ON)
            endif()
            string(JSON line_number GET "${mutants}" ${m} location start line)
            string(JSON column GET "${mutants}" ${m} location start column)
            math(EXPR index "${line_number} - 1")
            list(GET source_lines ${index} text)
            string(REGEX MATCH "^[ \t]*" indent "${text}")
            string(LENGTH "${indent}" indent_length)
            math(EXPR column "${column} - ${indent_length}")
            string(STRIP "${text}" text)
            set(key "${relative}\t${mutator}\t${column}\t${text}")
            list(FIND expected "${key}" at)
            if(at EQUAL -1)
                list(APPEND unlisted "${relative}:${line_number}: ${mutator} at column ${column} of: ${text}")
            else()
                list(REMOVE_AT expected ${at})
            endif()
        endforeach()
    endforeach()
endif()

set(failed OFF)
foreach(entry IN LISTS unlisted)
    decode(shown "${entry}")
    message("survived and not in the list of equivalent mutants: ${shown}")
    set(failed ON)
endforeach()
if(COMPLETE)
    list(REMOVE_DUPLICATES mutators_run)
    foreach(entry IN LISTS expected)
        string(REPLACE "\t" ";" fields "${entry}")
        list(GET fields 1 mutator)
        if(NOT mutator IN_LIST mutators_run)
            continue()
        endif()
        decode(shown "${entry}")
        string(REPLACE "\t" " | " shown "${shown}")
        message("in the list of equivalent mutants and not among the survivors: ${shown}")
        set(failed ON)
    endforeach()
endif()
if(failed)
    message(FATAL_ERROR "mutation_survivors: the survivors and ${LIST} disagree")
endif()
