# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

# Runs the check of surviving mutants, SCRIPT, on trees made under WORK of a
# Mull report and a list of equivalent mutants, and fails when a run does not
# end as expected. The report has a survivor on a line with an indent and one
# on a line without, which is where Mull places a mutant of the sum of an
# OpenMP reduction.

cmake_minimum_required(VERSION 3.21)

set(source [==[
static int positive_sum(const double *values, const int count)
{
    int n;
    double sum = 0.0;

#pragma omp simd reduction(+ : sum)
    for (n = 0; n < count; n++)
        sum += values[n];
    return sum > 0.0;
}
]==])
string(REPLACE "\n" "\\n" source "${source}")

set(on_the_pragma "src/sum.c\tcxx_add_to_sub\t1\tpositive_sum\t1\t#pragma omp simd reduction(+ : sum)\ta reason\n")
set(on_the_return "src/sum.c\tcxx_gt_to_ge\t12\tpositive_sum\t1\treturn sum > 0.0;\ta reason\n")

set(runs 0)

function(expect_check outcome list said)
    math(EXPR runs "${runs} + 1")
    set(runs ${runs} PARENT_SCOPE)
    set(tree "${WORK}/${runs}")
    file(REMOVE_RECURSE "${tree}")
    file(WRITE "${tree}/list.tsv" "${list}")
    file(WRITE "${tree}/report.json" "{\"files\": {\"${tree}/src/sum.c\": {\"source\": \"${source}\", \"mutants\": [
        {\"mutatorName\": \"cxx_add_to_sub\", \"status\": \"Survived\", \"location\": {\"start\": {\"line\": 6, \"column\": 1}}},
        {\"mutatorName\": \"cxx_add_to_sub\", \"status\": \"Killed\", \"location\": {\"start\": {\"line\": 8, \"column\": 13}}},
        {\"mutatorName\": \"cxx_gt_to_ge\", \"status\": \"Survived\", \"location\": {\"start\": {\"line\": 9, \"column\": 16}}}]}}}\n")
    execute_process(
        COMMAND "${CMAKE_COMMAND}" -DREPORT=${tree}/report.json -DLIST=${tree}/list.tsv -DSOURCE_DIR=${tree} -P "${SCRIPT}"
        RESULT_VARIABLE result
        OUTPUT_QUIET
        ERROR_VARIABLE messages)
    if(result EQUAL 0)
        set(ended passes)
    else()
        set(ended fails)
    endif()
    if(NOT ended STREQUAL outcome)
        message(SEND_ERROR "The check of survivors ${ended} in run ${runs}: ${messages}")
    endif()
    if(NOT said STREQUAL "")
        string(FIND "${messages}" "${said}" at)
        if(at EQUAL -1)
            message(SEND_ERROR "The check of survivors does not say '${said}' in run ${runs}: ${messages}")
        endif()
    endif()
endfunction()

expect_check(passes "${on_the_pragma}${on_the_return}" "")
expect_check(fails "${on_the_return}"
    "survived and not in the list of equivalent mutants: src/sum.c:6: cxx_add_to_sub at column 1 of occurrence 1 in positive_sum of: #pragma omp simd reduction(+ : sum)")
expect_check(fails "${on_the_pragma}"
    "survived and not in the list of equivalent mutants: src/sum.c:9: cxx_gt_to_ge at column 12 of occurrence 1 in positive_sum of: return sum > 0.0;")
