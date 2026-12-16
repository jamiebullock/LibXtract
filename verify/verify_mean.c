/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <stdlib.h>

#include "verify.h"

/* The library's callers of the mean are linked to mean_stub.c, so the mean
 * itself is compiled here under a name of its own */
#define xtract_mean_in_two_parts mean_in_two_parts_as_compiled
#include "../src/mean.c"
#undef xtract_mean_in_two_parts

void verify_mean_in_two_parts(void)
{
    const ptrdiff_t N = nondet_length();
    double *series = nondet_doubles(N);
    double mean, rest;

    /* The library takes the mean only of counts of 1 or more */
    __CPROVER_assume(N >= 1);
    mean_in_two_parts_as_compiled(series, N, &mean, &rest);
    free(series);
}
