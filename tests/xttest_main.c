/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <errno.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#if defined(__unix__) || defined(__APPLE__)
#include <unistd.h>
#define XTTEST_CAN_LIMIT_A_TEST 1
#else
#define XTTEST_CAN_LIMIT_A_TEST 0
#endif

#include "utest.h"

UTEST_STATE();

/* The tests that take longest under the mutation run. They run after every
 * other test, so that a mutant an earlier test kills never reaches them */
static const char *const slowest[] = {
    "rules.a_builder_builds_exactly_where_its_relation_holds",
};

static int is_slowest(const char *name)
{
    size_t k;

    for (k = 0; k < sizeof slowest / sizeof slowest[0]; k++)
    {
        if (strcmp(name, slowest[k]) == 0)
            return 1;
    }
    return 0;
}

/* Whether every name in slowest is that of a test. A renamed test would
 * otherwise run among the others, and nothing would fail */
static int names_every_slowest_test(void)
{
    size_t k, index;
    int named = 1;

    for (k = 0; k < sizeof slowest / sizeof slowest[0]; k++)
    {
        int found = 0;

        for (index = 0; index < utest_state.tests_length; index++)
            found = found || strcmp(utest_state.tests[index].name, slowest[k]) == 0;
        if (!found)
            printf("[  FAILED  ] no test is named %s\n", slowest[k]);
        named = named && found;
    }
    return named;
}

/* Ends the process with SIGALRM once a test has run for seconds, or never
 * when seconds is 0 */
static void limit_the_test(const unsigned int seconds)
{
#if XTTEST_CAN_LIMIT_A_TEST
    alarm(seconds);
#else
    (void)seconds;
#endif
}

/* Runs the tests until one fails, the slowest last, and returns 1 at that one
 * or 0 when every test passes. A mutation test needs only whether some test
 * fails, and a test after the first failure cannot change that */
static int run_to_the_first_failure(const unsigned int seconds_per_test)
{
    size_t index;
    int failed = !names_every_slowest_test(), last;

    for (last = 0; last < 2; last++)
    {
        for (index = 0; !failed && index < utest_state.tests_length; index++)
        {
            int result = UTEST_TEST_PASSED;

            if (is_slowest(utest_state.tests[index].name) != last)
                continue;
            limit_the_test(seconds_per_test);
            utest_state.tests[index].func(&result, utest_state.tests[index].index);
            limit_the_test(0u);
            failed = result == UTEST_TEST_FAILURE;
            if (failed)
                printf("[  FAILED  ] %s\n", utest_state.tests[index].name);
        }
    }
    for (index = 0; index < utest_state.tests_length; index++)
        free(utest_state.tests[index].name);
    free(utest_state.tests);
    return failed;
}

/* Reads --seconds-per-test=N, N a whole number of decimal digits that an
 * unsigned int holds, into seconds, and gives whether it could */
static int read_seconds_per_test(const char *option, unsigned int *seconds)
{
    const char *const prefix = "--seconds-per-test=";
    const size_t prefix_length = strlen(prefix);
    unsigned long value;
    char *end;

    if (strncmp(option, prefix, prefix_length) != 0 || option[prefix_length] < '0' || option[prefix_length] > '9')
        return 0;
    errno = 0;
    value = strtoul(option + prefix_length, &end, 10);
    if (errno != 0 || *end != '\0' || value > UINT_MAX)
        return 0;
    *seconds = (unsigned int)value;
    return 1;
}

int main(int argc, const char *const argv[])
{
    if (argc >= 2 && strcmp(argv[1], "--stop-at-first-failure") == 0)
    {
        unsigned int seconds_per_test = 0u;

        if (argc > 3 || (argc == 3 && (!read_seconds_per_test(argv[2], &seconds_per_test) ||
                                       (seconds_per_test > 0u && !XTTEST_CAN_LIMIT_A_TEST))))
        {
            printf("usage: xttest --stop-at-first-failure [--seconds-per-test=N], N > 0 on POSIX only\n");
            return 2;
        }
        return run_to_the_first_failure(seconds_per_test);
    }
    return utest_main(argc, argv);
}
