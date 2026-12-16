/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include "xtract_mean_private.h"

#include "verify.h"

void xtract_mean_in_two_parts(const double *series, const ptrdiff_t count, double *mean, double *rest)
{
    __CPROVER_assert(count >= 1, "a mean is taken of at least 1 element");
    __CPROVER_assert(__CPROVER_r_ok(series, (size_t)count * sizeof(double)), "a mean is taken of count elements that can be read");
    *mean = nondet_double();
    *rest = nondet_double();
}
