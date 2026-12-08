/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "utest.h"

UTEST_STATE();

/* Runs the tests in order until one fails, and returns 1 at that one or 0
 * when every test passes. A mutation test needs only whether some test fails,
 * and a test after the first failure cannot change that */
static int run_to_the_first_failure(void)
{
    size_t index;
    int failed = 0;

    for (index = 0; !failed && index < utest_state.tests_length; index++)
    {
        int result = UTEST_TEST_PASSED;

        utest_state.tests[index].func(&result, utest_state.tests[index].index);
        failed = result == UTEST_TEST_FAILURE;
        if (failed)
            printf("[  FAILED  ] %s\n", utest_state.tests[index].name);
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
