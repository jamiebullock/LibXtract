/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <float.h>
#include <math.h>

#include "xtract_power_sum_private.h"

/* Multiplication for the small integer orders, which is exact to one
 * rounding each and costs less than pow(). base is not negative */
static double power_of(const double base, const double order)
{
    if (order == 2.0)
        return base * base;
    if (order == 1.0)
        return base;
    if (order == 3.0)
        return base * base * base;
    if (order == 4.0)
    {
        const double b2 = base * base;
        return b2 * b2;
    }
    return pow(base, order);
}

/* The magnitude of an element that sign selects, and -1 for one it does not */
static double selected_magnitude(const double value, const int sign)
{
    if (sign == 0)
        return fabs(value);

    return sign * value > 0.0 ? sign * value : -1.0;
}

static ptrdiff_t sum_of_powers_over(const double unit, const double *series, const ptrdiff_t count, const int sign, const double order, double *sum)
{
    ptrdiff_t n, selected = 0;
    double magnitude;

    *sum = 0.0;
    for (n = 0; n < count; n++)
    {
        magnitude = selected_magnitude(series[n], sign);
        if (magnitude < 0.0)
            continue;
        *sum += power_of(magnitude / unit, order);
        selected++;
    }

    return selected;
}

int xtract_mean_power_holds(const double mean_power)
{
    /* A power below DBL_MIN is subnormal: it is rounded at a fixed spacing
     * and not at its own size. Beside a mean of DBL_MIN / DBL_EPSILON or
     * more, those powers and their rounding are below DBL_EPSILON squared of
     * it */
    return isfinite(mean_power) && mean_power >= DBL_MIN / DBL_EPSILON;
}

ptrdiff_t xtract_largest_magnitude(const double *series, const ptrdiff_t count, const int sign, double *largest)
{
    ptrdiff_t n, selected = 0;
    double magnitude;

    *largest = 0.0;
    for (n = 0; n < count; n++)
    {
        magnitude = selected_magnitude(series[n], sign);
        if (magnitude < 0.0)
            continue;
        if (magnitude > *largest || isnan(magnitude))
            *largest = magnitude;
        selected++;
    }

    return selected;
}

ptrdiff_t xtract_power_sum_over_largest(const double *series, const ptrdiff_t count, const int sign, const double order, double *unit, double *sum)
{
    double largest;

    xtract_largest_magnitude(series, count, sign, &largest);

    /* Over the largest magnitude every power is at most 1 and one of them is
     * 1, so the sum neither overflows nor loses the powers that count */
    *unit = largest > 0.0 && isfinite(largest) ? largest : 1.0;

    return sum_of_powers_over(*unit, series, count, sign, order, sum);
}

ptrdiff_t xtract_power_sum(const double *series, const ptrdiff_t count, const int sign, const double order, double *unit, double *sum)
{
    const ptrdiff_t selected = sum_of_powers_over(1.0, series, count, sign, order, sum);

    *unit = 1.0;
    if (selected == 0 || xtract_mean_power_holds(*sum / (double)selected))
        return selected;

    return xtract_power_sum_over_largest(series, count, sign, order, unit, sum);
}

double xtract_power_root(const double sum, const double order)
{
    double reciprocal, root, correction;

    if (order == 1.0)
        return sum;
    if (order == 2.0)
        return sqrt(sum);
    if (order == 3.0)
        return cbrt(sum);
    if (order == 4.0)
        return sqrt(sqrt(sum));

    reciprocal = 1.0 / order;
    root = pow(sum, reciprocal);

    /* The reciprocal is rounded. fma() gives exactly the part of 1 that its
     * product with the order leaves, and the root is short of the power of
     * 1 over the order by the factor of 1 and that part times the logarithm
     * of the root. A root of 0, an infinite one and a NaN have no finite
     * correction and stay as they are */
    correction = root * fma(-reciprocal, order, 1.0) * log(root);
    if (isfinite(correction))
        root += correction;

    return root;
}
