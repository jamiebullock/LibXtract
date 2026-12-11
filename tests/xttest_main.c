/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "utest.h"

#if defined(__SANITIZE_ADDRESS__)
#define XTTEST_ADDRESS_SANITIZER
#elif defined(__has_feature)
#if __has_feature(address_sanitizer)
#define XTTEST_ADDRESS_SANITIZER
#endif
#endif

UTEST_STATE();

#ifdef XTTEST_ADDRESS_SANITIZER
const char *__asan_default_options(void);

/* An allocation larger than the sanitizer allows gives NULL, as it does
 * without the sanitizer, so that the tests of a builder that cannot allocate
 * what it needs run under it */
const char *__asan_default_options(void)
{
    return "allocator_may_return_null=1";
}
#endif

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

/* Runs the tests until one fails, the slowest last, and returns 1 at that one
 * or 0 when every test passes. A mutation test needs only whether some test
 * fails, and a test after the first failure cannot change that */
static int run_to_the_first_failure(void)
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
            utest_state.tests[index].func(&result, utest_state.tests[index].index);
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

int main(int argc, const char *const argv[])
{
    if (argc == 2 && strcmp(argv[1], "--stop-at-first-failure") == 0)
        return run_to_the_first_failure();
    return utest_main(argc, argv);
}
