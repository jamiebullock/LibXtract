# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

# Writes the table of reference values that the tests check
# (tests/xttest_reference_values.c) from the files of tests/reference/values,
# one for each source of values, and from the series in
# tests/reference/series that their records name, after checking every
# record against src/features.json. The written file is committed. With
# CHECK set it is written under WORK instead and compared with the committed
# one, and a difference is an error.
#
# With EXTRA set, a directory that has values and series of its own, the
# table has those sources as well and is written to OUTPUT. The committed
# table never has them.

cmake_minimum_required(VERSION 3.21)

get_filename_component(root "${CMAKE_CURRENT_LIST_DIR}/.." ABSOLUTE)
set(table tests/xttest_reference_values.c)
set(directories "${root}/tests/reference")
if(EXTRA)
    if(CHECK OR NOT OUTPUT)
        message(FATAL_ERROR "EXTRA needs OUTPUT, a file to write to, and cannot be given with CHECK")
    endif()
    list(APPEND directories "${EXTRA}")
endif()
set(NUMBER "^-?[0-9]+(\\.[0-9]+)?(e[-+]?[0-9]+)?$")
set(VALUES_PER_LINE 8)
# What a record may say it varies from the record of its feature that
# varies nothing
set(VARIATIONS nothing count_least count_small count_large sign constant level_up level_down threshold setting)
set(INT_MAX 2147483647)
# A whole argument is a ptrdiff_t, which holds this on every host
set(PTRDIFF_MAX_32 2147483647)

function(fail where message)
    message(FATAL_ERROR "${data_file}: ${where}: ${message}")
endfunction()

include("${CMAKE_CURRENT_LIST_DIR}/json.cmake")

# Sets ${out} to the C array of the numbers of the JSON array at the key,
# named ${c_name}, and ${out}_count to their number. An absent array has
# none, and gives no C array
function(c_values out where json key c_name)
    optional(array "${where}" "${json}" ARRAY ${key} "[]")
    string(JSON count LENGTH "${array}")
    set(${out}_count ${count} PARENT_SCOPE)
    if(count EQUAL 0)
        set(${out} "" PARENT_SCOPE)
        return()
    endif()
    set(rows "")
    set(row "")
    set(in_row 0)
    # Each string(JSON) call parses the whole array again, and a series has
    # thousands of members, so they are split from the array's text. A
    # member that is not a number leaves a piece that does not match NUMBER
    string(REGEX REPLACE "[ \t\r\n]" "" members "${array}")
    string(REGEX REPLACE "^\\[(.*)\\]$" "\\1" members "${members}")
    string(REPLACE "," ";" members "${members}")
    foreach(value IN LISTS members)
        if(NOT value MATCHES "${NUMBER}")
            fail("${where}" "'${key}' has a member that is not a number, at '${value}'")
        endif()
        if(in_row EQUAL VALUES_PER_LINE)
            string(APPEND rows "    ${row},\n")
            set(row "")
            set(in_row 0)
        endif()
        if(in_row GREATER 0)
            string(APPEND row ", ")
        endif()
        # A whole number is written as a floating constant, since C reads an
        # integer constant that starts with 0 as octal
        if(value MATCHES "^-?[0-9]+$")
            string(APPEND value ".0")
        endif()
        string(APPEND row "${value}")
        math(EXPR in_row "${in_row} + 1")
    endforeach()
    if(count GREATER VALUES_PER_LINE)
        set(${out} "static const double ${c_name}[${count}] = {\n${rows}    ${row}};\n\n" PARENT_SCOPE)
    else()
        set(${out} "static const double ${c_name}[${count}] = {${row}};\n" PARENT_SCOPE)
    endif()
endfunction()

# Sets ${out} to the C initialiser of the values that the JSON object gives
# as a series file does: its prefix, the cycle that follows the prefix, and
# the number of times the cycle is taken. Sets ${out}_arrays to the C arrays
# that the initialiser names, which are named from ${c_name}
function(c_repeating out where doc c_name)
    c_values(prefix "${where}" "${doc}" prefix ${c_name}_prefix)
    c_values(cycle "${where}" "${doc}" cycle ${c_name}_cycle)
    optional(repeats "${where}" "${doc}" NUMBER repeats 0)
    if(NOT repeats MATCHES "^[0-9]+$")
        fail("${where}" "'repeats' is ${repeats}, expected a whole number")
    endif()
    # The test holds the count of the values in an int
    string(LENGTH "${repeats}" digits)
    if(digits GREATER 10 OR repeats GREATER ${INT_MAX})
        fail("${where}" "'repeats' is ${repeats}, which is above ${INT_MAX}")
    endif()
    if(cycle_count EQUAL 0 AND NOT repeats EQUAL 0)
        fail("${where}" "'repeats' is ${repeats}, and there is no 'cycle' to repeat")
    endif()
    if(cycle_count GREATER 0 AND repeats EQUAL 0)
        fail("${where}" "it has a 'cycle', and 'repeats' is missing or 0")
    endif()
    if(prefix_count EQUAL 0 AND cycle_count EQUAL 0)
        fail("${where}" "it has no values")
    endif()
    set(parts "")
    if(prefix_count GREATER 0)
        list(APPEND parts ".prefix = ${c_name}_prefix, .prefix_count = ${prefix_count}")
    endif()
    if(cycle_count GREATER 0)
        math(EXPR most "(${INT_MAX} - ${prefix_count}) / ${cycle_count}")
        if(repeats GREATER most)
            fail("${where}" "it has more than ${INT_MAX} values")
        endif()
        list(APPEND parts ".cycle = ${c_name}_cycle, .cycle_count = ${cycle_count}, .repeats = ${repeats}")
    endif()
    list(JOIN parts ", " parts)
    set(${out} "{${parts}}" PARENT_SCOPE)
    set(${out}_arrays "${prefix}${cycle}" PARENT_SCOPE)
endfunction()

# Adds the series in the directory of series to series_text, the first time
# a record names it
function(use_series where directory name)
    if(name IN_LIST used_series)
        return()
    endif()
    check_name("${where}" data "${name}")
    set(file "${directory}/${name}.json")
    if(NOT EXISTS "${file}")
        fail("${where}" "'data' is '${name}', and ${directory} has no ${name}.json")
    endif()
    file(READ "${file}" doc)
    set(where "the series '${name}'")
    only_keys("${where}" "${doc}" prefix cycle repeats)
    c_repeating(values "${where}" "${doc}" series_${name})
    string(APPEND series_text
        "${values_arrays}"
        "static const xttest_reference_series series_${name} = {.name = \"${name}\", .values = ${values}};\n\n")
    list(APPEND used_series "${name}")
    set(series_text "${series_text}" PARENT_SCOPE)
    set(used_series "${used_series}" PARENT_SCOPE)
endfunction()

set(data_file "${root}/src/features.json")
file(READ "${data_file}" features_doc)
string(JSON feature_count LENGTH "${features_doc}" features)
math(EXPR last_feature "${feature_count} - 1")
foreach(i RANGE ${last_feature})
    string(JSON name GET "${features_doc}" features ${i} name)
    set(feature_index_${name} ${i})
endforeach()
string(JSON builder_count LENGTH "${features_doc}" builders)
math(EXPR last_builder "${builder_count} - 1")
foreach(i RANGE ${last_builder})
    string(JSON name GET "${features_doc}" builders ${i} name)
    set(builder_index_${name} ${i})
endforeach()

# Sets ${out} to the C array, named ${c_name}, of the values the record gives
# for the parameters of the builder, in the builder's order
function(c_parameters out where given built_by c_name)
    string(JSON parameters GET "${features_doc}" builders ${builder_index_${built_by}} parameters)
    string(JSON parameter_count LENGTH "${parameters}")
    math(EXPR last_parameter "${parameter_count} - 1")
    set(names "")
    set(values "")
    foreach(p RANGE ${last_parameter})
        string(JSON name GET "${parameters}" ${p} name)
        string(JSON type GET "${parameters}" ${p} type)
        required(value "${where}" "${given}" NUMBER "${name}")
        # The values are written as doubles, so a whole number may have a
        # fraction of zeros
        if(type STREQUAL "int" AND
           (NOT value MATCHES "^-?[0-9]+(\\.0+)?$" OR value LESS -${PTRDIFF_MAX_32} OR value GREATER ${PTRDIFF_MAX_32}))
            fail("${where}" "'${name}' is ${value}, which a ptrdiff_t of 32 bits cannot be")
        endif()
        list(APPEND names "${name}")
        list(APPEND values "${value}")
    endforeach()
    only_keys("${where}" "${given}" ${names})
    list(JOIN values ", " values)
    set(${out} "static const double ${c_name}[] = {${values}};\n" PARENT_SCOPE)
endfunction()

set(value_files "")
foreach(directory ${directories})
    file(GLOB found "${directory}/values/*.json")
    if(NOT found)
        message(FATAL_ERROR "${directory}/values has no .json file")
    endif()
    list(SORT found)
    list(APPEND value_files ${found})
endforeach()

set(series_text "")
set(used_series "")
set(source_text "")
set(source_pointers "")
set(test_text "")
set(ids "")
foreach(data_file ${value_files})
    get_filename_component(id "${data_file}" NAME_WE)
    check_name("the file name" name "${id}")
    if(id IN_LIST ids)
        fail("the file name" "another file of values is named '${id}'")
    endif()
    list(APPEND ids "${id}")
    get_filename_component(series_directory "${data_file}/../../series" ABSOLUTE)
    file(READ "${data_file}" doc)
    only_keys("the file" "${doc}" source records)

    required(source "the file" "${doc}" OBJECT source)
    only_keys("'source'" "${source}" name version url licence how level)
    foreach(key name version licence how)
        required(source_${key} "'source'" "${source}" STRING ${key})
        c_string(source_${key}_c "'source'" ${key} "${source_${key}}")
    endforeach()
    optional(source_url "'source'" "${source}" STRING url "")
    required(level "'source'" "${source}" NUMBER level)
    if(NOT level MATCHES "^[1-3]$")
        fail("'source'" "'level' is ${level}, expected 1, 2 or 3")
    endif()

    required(records "the file" "${doc}" ARRAY records)
    string(JSON record_count LENGTH "${records}")
    if(record_count EQUAL 0)
        fail("the file" "no records")
    endif()
    set(array_text "")
    set(record_rows "")
    set(base_features "")
    set(twice_base_features "")
    set(level_features "")
    math(EXPR last_record "${record_count} - 1")
    foreach(r RANGE ${last_record})
        string(JSON record GET "${records}" ${r})
        set(where "record ${r}")
        only_keys("${where}" "${record}" feature data arguments expected tolerance call varies setting)
        required(name "${where}" "${record}" STRING feature)
        if(NOT DEFINED feature_index_${name})
            fail("${where}" "'feature' is '${name}', which is not a feature")
        endif()
        set(where "${where}, of '${name}'")
        string(TOUPPER "XTRACT_${name}" feature_c)
        string(JSON feature GET "${features_doc}" features ${feature_index_${name}})

        string(JSON input_format GET "${feature}" input format)
        optional(series "${where}" "${record}" STRING data "")
        if(input_format STREQUAL "no_data")
            if(NOT series STREQUAL "")
                fail("${where}" "it has 'data', and the feature takes none")
            endif()
            set(series_c "NULL")
        else()
            if(series STREQUAL "")
                fail("${where}" "'data' is missing")
            endif()
            use_series("${where}" "${series_directory}" "${series}")
            set(series_c "&series_${series}")
        endif()

        # argv points to the values of the arguments in the order of the
        # feature's record, as doubles or as ptrdiff_t, or to the object that the
        # test builds from the parameters the record gives for its builder
        optional(given "${where}" "${record}" OBJECT arguments "{}")
        optional(argument_type "${where}" "${feature}" STRING argument_type "")
        string(JSON arguments GET "${feature}" arguments)
        string(JSON argument_count LENGTH "${arguments}")
        set(argument_names "")
        set(argument_values "")
        set(setting_names "")
        set(parameters_field "")
        if(argument_count GREATER 0)
            math(EXPR last_argument "${argument_count} - 1")
            foreach(a RANGE ${last_argument})
                string(JSON argument_name GET "${arguments}" ${a} name)
                string(JSON argument_kind GET "${arguments}" ${a} kind)
                list(APPEND argument_names "${argument_name}")
                if(argument_kind STREQUAL "setting")
                    list(APPEND setting_names "${argument_name}")
                endif()
                if(argument_kind STREQUAL "object")
                    if(argument_count GREATER 1)
                        fail("${where}" "'${argument_name}' is an object and the feature has other arguments, which the test cannot give")
                    endif()
                    string(JSON argument GET "${arguments}" ${a})
                    optional(is_optional "${where}" "${argument}" BOOLEAN optional OFF)
                    string(JSON ignored ERROR_VARIABLE absent TYPE "${given}" "${argument_name}")
                    if(NOT absent OR NOT is_optional)
                        required(parameters "${where}, 'arguments'" "${given}" OBJECT "${argument_name}")
                        string(JSON built_by GET "${argument}" built_by)
                        c_parameters(parameters_text "${where}, '${argument_name}'" "${parameters}" "${built_by}" parameters_${id}_${r})
                        string(APPEND array_text "${parameters_text}")
                        set(parameters_field ".parameters = parameters_${id}_${r}, ")
                    endif()
                    continue()
                endif()
                required(value "${where}, 'arguments'" "${given}" NUMBER "${argument_name}")
                if(argument_type STREQUAL "int" AND
                   (NOT value MATCHES "^-?[0-9]+$" OR value LESS -${PTRDIFF_MAX_32} OR value GREATER ${PTRDIFF_MAX_32}))
                    fail("${where}, 'arguments'" "'${argument_name}' is ${value}, which a ptrdiff_t of 32 bits cannot be")
                endif()
                list(APPEND argument_values "${value}")
            endforeach()
        endif()
        only_keys("${where}, 'arguments'" "${given}" ${argument_names})
        list(LENGTH argument_values value_count)
        if(value_count GREATER 0)
            list(JOIN argument_values ", " argument_values)
            if(argument_type STREQUAL "int")
                set(c_type ptrdiff_t)
            else()
                set(c_type double)
            endif()
            string(APPEND array_text "static const ${c_type} arguments_${id}_${r}[] = {${argument_values}};\n")
            set(arguments_c "arguments_${id}_${r}")
        else()
            set(arguments_c "NULL")
        endif()

        optional(varies "${where}" "${record}" STRING varies "")
        if(varies STREQUAL "nothing")
            if(name IN_LIST base_features)
                list(APPEND twice_base_features "${name}")
            endif()
            list(APPEND base_features "${name}")
            set(base_index_${name} ${r})
        endif()

        # The elements of the result as a list, as a prefix and a cycle in
        # the form of a series file, or as the factor that those of the
        # feature's record that varies nothing are each times
        string(JSON expected_type ERROR_VARIABLE absent TYPE "${record}" expected)
        set(expected_field "")
        if(expected_type STREQUAL "ARRAY")
            c_values(listed "${where}" "${record}" expected expected_${id}_${r})
            if(listed_count EQUAL 0)
                fail("${where}" "'expected' has no values")
            endif()
            set(expected "{.prefix = expected_${id}_${r}, .prefix_count = ${listed_count}}")
            set(expected_arrays "${listed}")
        elseif(expected_type STREQUAL "OBJECT")
            string(JSON expected GET "${record}" expected)
            string(JSON ignored ERROR_VARIABLE absent TYPE "${expected}" times)
            if(absent)
                only_keys("${where}, 'expected'" "${expected}" prefix cycle repeats)
                c_repeating(expected "${where}, 'expected'" "${expected}" expected_${id}_${r})
            else()
                only_keys("${where}, 'expected'" "${expected}" times)
                required(times "${where}, 'expected'" "${expected}" NUMBER times)
                if(NOT times GREATER 0)
                    fail("${where}, 'expected'" "'times' is ${times}, which is not above 0")
                endif()
                if(NOT varies MATCHES "^level_(up|down)$")
                    fail("${where}, 'expected'" "it has 'times', and 'varies' is not 'level_up' or 'level_down'")
                endif()
                list(APPEND level_features "${name}")
                set(expected_arrays "")
                set(expected_field ".base = &records_${id}[@base_of_${name}@], .times = ${times}, ")
            endif()
        else()
            fail("${where}" "'expected' is missing, or is not a list or an object")
        endif()
        if(NOT expected_field)
            set(expected_field ".expected = ${expected}, ")
        endif()
        string(APPEND array_text "${expected_arrays}")

        required(tolerance "${where}" "${record}" OBJECT tolerance)
        only_keys("${where}, 'tolerance'" "${tolerance}" relative reason)
        required(relative "${where}, 'tolerance'" "${tolerance}" NUMBER relative)
        if(relative LESS 0)
            fail("${where}, 'tolerance'" "'relative' is ${relative}, which is below 0")
        endif()
        required(reason "${where}, 'tolerance'" "${tolerance}" STRING reason)
        if(reason STREQUAL "")
            fail("${where}, 'tolerance'" "'reason' is empty")
        endif()
        required(call "${where}" "${record}" STRING call)
        if(call STREQUAL "")
            fail("${where}" "'call' is empty")
        endif()

        optional(setting "${where}" "${record}" STRING setting "")
        set(varies_field "")
        if(NOT varies STREQUAL "")
            if(NOT varies IN_LIST VARIATIONS)
                fail("${where}" "'varies' is '${varies}', expected one of ${VARIATIONS}")
            endif()
            string(TOUPPER "XTTEST_VARIES_${varies}" varies_c)
            set(varies_field ".varies = ${varies_c}, ")
        endif()
        if(varies STREQUAL "setting")
            list(FIND argument_names "${setting}" setting_index)
            if(NOT setting IN_LIST setting_names)
                fail("${where}" "'setting' is '${setting}', expected a setting of the feature, which has: ${setting_names}")
            endif()
            string(APPEND varies_field ".setting = ${setting_index}, ")
        elseif(NOT setting STREQUAL "")
            fail("${where}" "it has 'setting', and its 'varies' is not 'setting'")
        endif()

        string(APPEND record_rows
            "    {.feature = ${feature_c}, .series = ${series_c}, .arguments = ${arguments_c}, ${parameters_field}"
            "${varies_field}${expected_field}.tolerance = ${relative}},\n")
    endforeach()
    # A record that gives 'times' points to the one record of its feature in
    # the file that varies nothing, wherever in the file that record is
    list(REMOVE_DUPLICATES level_features)
    foreach(name ${level_features})
        if(NOT name IN_LIST base_features)
            fail("the file" "a record of '${name}' has 'times' in 'expected', and no record of it varies 'nothing'")
        endif()
        if(name IN_LIST twice_base_features)
            fail("the file" "a record of '${name}' has 'times' in 'expected', and more than one record of it varies 'nothing'")
        endif()
        string(REPLACE "@base_of_${name}@" "${base_index_${name}}" record_rows "${record_rows}")
    endforeach()

    # An array of several rows already has an empty line after it
    string(REGEX REPLACE "\n\n$" "\n" array_text "${array_text}")
    string(APPEND source_text
        "${array_text}\n"
        "static const xttest_reference_record records_${id}[${record_count}] = {\n${record_rows}};\n\n"
        "static const xttest_reference_source source_${id} = {.id = \"${id}\", .name = ${source_name_c}, .level = ${level}, "
        ".record_count = ${record_count}, .records = records_${id}};\n\n")
    list(APPEND source_pointers "&source_${id}")
    string(APPEND test_text
        "\nUTEST(reference, results_agree_with_${id})\n{\n"
        "    xttest_reference_check(&source_${id}, utest_result);\n}\n")
endforeach()
list(LENGTH ids source_count)

set(series_names "")
foreach(directory ${directories})
    file(GLOB series_files "${directory}/series/*")
    foreach(file ${series_files})
        get_filename_component(name "${file}" NAME)
        string(REGEX REPLACE "\\.json$" "" stem "${name}")
        if(NOT stem IN_LIST used_series)
            message(FATAL_ERROR "${file}: no record names it")
        endif()
        if(stem IN_LIST series_names)
            message(FATAL_ERROR "${file}: another series is named '${stem}'")
        endif()
        list(APPEND series_names "${stem}")
    endforeach()
endforeach()

list(JOIN source_pointers ", " source_pointers)
string(CONCAT table_text
    "/* Part of LibXtract\n *\n * SPDX-FileCopyrightText: 2026 Jamie Bullock\n * SPDX-License-Identifier: Zlib\n */\n\n"
    "/* The reference values that the tests check and a test for each of their sources, "
    "written from tests/reference by the build target \"reference\" */\n\n"
    "#include <stddef.h>\n\n"
    "#include \"utest.h\"\n\n"
    "#include \"xtract/libxtract.h\"\n\n"
    "#include \"xttest_reference.h\"\n\n"
    "${series_text}"
    "${source_text}"
    "const xttest_reference_source *const xttest_reference_sources[] = {${source_pointers}};\n\n"
    "const int xttest_reference_source_count = ${source_count};\n"
    "${test_text}")

if(CHECK)
    if(NOT WORK)
        message(FATAL_ERROR "CHECK needs WORK, a directory to write to")
    endif()
    file(WRITE "${WORK}/${table}" "${table_text}")
    execute_process(
        COMMAND ${CMAKE_COMMAND} -E compare_files --ignore-eol "${root}/${table}" "${WORK}/${table}"
        RESULT_VARIABLE result
        OUTPUT_QUIET ERROR_QUIET)
    if(NOT result EQUAL 0)
        message(FATAL_ERROR "${table} is not what tests/reference gives: build the target \"reference\" and commit the result")
    endif()
elseif(EXTRA)
    file(WRITE "${OUTPUT}" "${table_text}")
else()
    file(WRITE "${root}/${table}" "${table_text}")
endif()
