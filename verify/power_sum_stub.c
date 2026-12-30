/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include "xtract_power_sum_private.h"

#include "verify.h"

/* Any number of the count elements, after a check that each can be read */
static ptrdiff_t any_number_of(const double *series, const ptrdiff_t count)
{
    const ptrdiff_t selected = nondet_ptrdiff();

    __CPROVER_assert(count < 1 || __CPROVER_r_ok(series, (size_t)count * sizeof(double)), "a series has count elements that can be read");
    __CPROVER_assume(selected >= 0 && selected <= (count < 0 ? 0 : count));

    return selected;
}

int xtract_mean_power_holds(const double mean_power)
{
    return nondet_bool();
}

ptrdiff_t xtract_largest_magnitude(const double *series, const ptrdiff_t count, const int sign, double *largest)
{
    *largest = nondet_double();

    return any_number_of(series, count);
}

ptrdiff_t xtract_power_sum_over_largest(const double *series, const ptrdiff_t count, const int sign, const double order, double *unit, double *sum)
{
    *unit = nondet_double();
    *sum = nondet_double();

    return any_number_of(series, count);
}

ptrdiff_t xtract_power_sum(const double *series, const ptrdiff_t count, const int sign, const double order, double *unit, double *sum)
{
    *unit = nondet_double();
    *sum = nondet_double();

    return any_number_of(series, count);
}

double xtract_power_root(const double sum, const double order)
{
    return nondet_double();
}

ptrdiff_t xtract_geometric_mean(const double *series, const ptrdiff_t count, double *mean)
{
    *mean = nondet_double();

    return any_number_of(series, count);
}
