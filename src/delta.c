/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2006 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

/* xtract_delta.c: defines functions that extract a feature as a single value from more than one input vector */

#include <math.h>
#include <stdlib.h>
#include "xtract/libxtract.h"
#include "xtract_context_private.h"
#include "xtract_macros_private.h"
#include "xtract_power_sum_private.h"

/* Whether the order and the filter are ones that a norm takes */
static int lnorm_settings_are_valid(const double *settings)
{
    const double order = settings[0], filter = settings[1];

    return order > 0.0 &&
           (filter == XTRACT_NO_LNORM_FILTER || filter == XTRACT_POSITIVE_SLOPE || filter == XTRACT_NEGATIVE_SLOPE);
}

int xtract_flux(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n, M;
    int rv;
    double *diff;

    if (N < 2 || (N & 1) || argv == NULL || !lnorm_settings_are_valid(argv))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    M = N >> 1;

    diff = xtract_scratch_take(ctx, N, (size_t)M);
    if (diff == NULL)
        return XTRACT_BAD_STATE;

    for (n = 0; n < M; n++)
        diff[n] = data[n] - data[M + n];

    rv = xtract_lnorm(ctx, diff, M, argv, result);

    xtract_scratch_return(ctx, diff, (size_t)M);

    return rv;
}

int xtract_lnorm(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t selected;
    int sign;
    double order, filter, unit, sum;

    if (N < 1 || argv == NULL || !lnorm_settings_are_valid(argv))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    order = ((const double *)argv)[0];
    filter = ((const double *)argv)[1];

    if (filter == XTRACT_POSITIVE_SLOPE)
        sign = 1;
    else if (filter == XTRACT_NEGATIVE_SLOPE)
        sign = -1;
    else
        sign = 0;

    if (isinf(order))
        selected = xtract_largest_magnitude(data, N, sign, result);
    else
    {
        selected = xtract_power_sum(data, N, sign, order, &unit, &sum);

        *result = unit * xtract_power_root(sum, order);

        /* The sum of the powers is rounded, and its root can be above the
         * largest double when the norm is not. Over the largest magnitude
         * the root is near 1, and the norm is the product of the two */
        if (!isfinite(*result))
        {
            xtract_power_sum_over_largest(data, N, sign, order, &unit, &sum);
            *result = unit * xtract_power_root(sum, order);
        }
    }

    if (selected == 0)
        return XTRACT_NO_RESULT;

    return XTRACT_SUCCESS;
}

int xtract_difference_vector(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const double *frame1,
        *frame2;

    ptrdiff_t n = N >> 1;

    if (N < 2 || (N & 1))
        return XTRACT_ARGUMENT_ERROR;

    frame1 = data;
    frame2 = data + n;

    while (n--)
        result[n] = frame1[n] - frame2[n];

    return XTRACT_SUCCESS;
}

int xtract_kullback_leibler_divergence(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n, M;
    const double *current = data;
    const double *previous;
    double current_total = 0.0;
    double previous_total = 0.0;
    double weighted_log_ratio = 0.0;

    if (N < 2 || (N & 1) || !xtract_all_at_least_zero(data, N))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    M = N >> 1;
    previous = data + M;

    for (n = 0; n < M; n++)
    {
        previous_total += previous[n];
        if (current[n] > 0.0)
        {
            if (!(previous[n] > 0.0))
            {
                *result = 0.0;
                return XTRACT_NO_RESULT;
            }
            current_total += current[n];
            weighted_log_ratio += current[n] * log(current[n] / previous[n]);
        }
    }

    if (current_total == 0.0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    *result = weighted_log_ratio / current_total + log(previous_total / current_total);
    if (*result < 0.0)
        *result = 0.0;

    return XTRACT_SUCCESS;
}

int xtract_itakura_saito_divergence(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n, M;
    double ratio;
    double sum = 0.0;

    if (N < 2 || (N & 1) || !xtract_all_at_least_zero(data, N))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    M = N >> 1;

    for (n = 0; n < M; n++)
    {
        if (!(data[n] > 0.0) || !(data[M + n] > 0.0))
        {
            *result = 0.0;
            return XTRACT_NO_RESULT;
        }
        ratio = data[n] / data[M + n];
        sum += ratio - log(ratio) - 1.0;
    }

    *result = sum < 0.0 ? 0.0 : sum;

    return XTRACT_SUCCESS;
}

int xtract_modified_kullback_leibler(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n, M;
    double epsilon, previous;
    double sum = 0.0;

    if (N < 2 || (N & 1) || argv == NULL || !xtract_all_at_least_zero(data, N))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    epsilon = *(const double *)argv;
    if (!isfinite(epsilon) || epsilon < 0.0)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    M = N >> 1;

    for (n = 0; n < M; n++)
    {
        previous = data[M + n] + epsilon;
        if (data[n] == 0.0)
            continue;
        if (previous == 0.0)
        {
            *result = 0.0;
            return XTRACT_NO_RESULT;
        }
        sum += log(1.0 + data[n] / previous);
    }

    *result = sum;

    return XTRACT_SUCCESS;
}
