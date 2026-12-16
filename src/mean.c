/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <math.h>

#include "xtract_mean_private.h"

/* The two parts of the mean, each found from the elements times `scale`, a
 * power of two, and divided by it */
static void mean_in_two_parts_at(const double scale, const double *series, const ptrdiff_t count, double *mean, double *rest)
{
    double offsets = 0.0, differences = 0.0, scaled_mean;
    ptrdiff_t n;

    /* The first part is taken from each element's offset from the first, so
     * that equal elements have a mean equal to them and differences of
     * exactly zero whatever their value. It is rounded at the size of the
     * elements, and the differences from it are not: their mean is the part
     * of the mean that the rounding lost */
    for (n = 1; n < count; n++)
        offsets += series[n] * scale - series[0] * scale;
    scaled_mean = series[0] * scale + offsets / count;

    for (n = 0; n < count; n++)
        differences += series[n] * scale - scaled_mean;
    *mean = scaled_mean / scale;
    *rest = differences / count / scale;
}

void xtract_mean_in_two_parts(const double *series, const ptrdiff_t count, double *mean, double *rest)
{
    mean_in_two_parts_at(1.0, series, count, mean, rest);

    /* A sum of offsets or of differences that overflows leaves a second part
     * that is not finite. At a scale below 1 / (4 count) every term is below
     * DBL_MAX / (2 count), so neither sum reaches DBL_MAX / 2 before
     * rounding, which cannot double it. The largest such power of two keeps
     * the most of an element far smaller than the rest */
    if (!isfinite(*rest))
        mean_in_two_parts_at(ldexp(0.125, -ilogb((double)count)), series, count, mean, rest);
}
