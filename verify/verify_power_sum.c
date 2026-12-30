/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <stdlib.h>

#include "verify.h"

/* The library's callers of the sums of powers, their roots and the geometric
 * mean are linked to power_sum_stub.c, so the six are compiled here under
 * names of their own */
#define xtract_mean_power_holds mean_power_holds_as_compiled
#define xtract_largest_magnitude largest_magnitude_as_compiled
#define xtract_power_sum_over_largest power_sum_over_largest_as_compiled
#define xtract_power_sum power_sum_as_compiled
#define xtract_power_root power_root_as_compiled
#define xtract_geometric_mean geometric_mean_as_compiled
#include "../src/power_sum.c"
#undef xtract_mean_power_holds
#undef xtract_largest_magnitude
#undef xtract_power_sum_over_largest
#undef xtract_power_sum
#undef xtract_power_root
#undef xtract_geometric_mean

/* The library selects every element, those above 0 or those below 0 */
static int nondet_sign(void)
{
    return nondet_between(-1, 1);
}

void verify_mean_power_holds(void)
{
    (void)mean_power_holds_as_compiled(nondet_double());
}

void verify_largest_magnitude(void)
{
    const ptrdiff_t N = nondet_length();
    double *series = nondet_doubles(N);
    double largest;

    (void)largest_magnitude_as_compiled(series, N, nondet_sign(), &largest);
    free(series);
}

void verify_power_sum_over_largest(void)
{
    const ptrdiff_t N = nondet_length();
    double *series = nondet_doubles(N);
    double unit, sum;

    (void)power_sum_over_largest_as_compiled(series, N, nondet_sign(), nondet_double(), &unit, &sum);
    free(series);
}

void verify_power_sum(void)
{
    const ptrdiff_t N = nondet_length();
    double *series = nondet_doubles(N);
    double unit, sum;

    (void)power_sum_as_compiled(series, N, nondet_sign(), nondet_double(), &unit, &sum);
    free(series);
}

void verify_power_root(void)
{
    (void)power_root_as_compiled(nondet_double(), nondet_double());
}

void verify_geometric_mean(void)
{
    const ptrdiff_t N = nondet_length();
    double *series = nondet_doubles(N);
    double mean;

    (void)geometric_mean_as_compiled(series, N, &mean);
    free(series);
}
