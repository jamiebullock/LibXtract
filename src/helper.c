/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2006 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

/* helper.c: helper functions. */

#include <stdio.h>
#include <string.h>
#include <stdint.h>

#include "xtract/libxtract.h"

#include "xtract_macros_private.h"
#include "xtract_window_private.h"

int xtract_windowed(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n;
    const xtract_window *window;

    if (N < 1 || argv == NULL)
        return XTRACT_ARGUMENT_ERROR;

    window = (const xtract_window *)argv;
    if (window->N != N)
        return XTRACT_BAD_STATE;

    n = N;
    while (n--)
        result[n] = data[n] * window->values[n];

    return XTRACT_SUCCESS;
}

int xtract_features_from_subframes(xtract_context *ctx, const double *data, const ptrdiff_t N, const int feature, const void *argv, double *result)
{
    const double *frame1,
        *frame2;
    double *result1,
        *result2;

    ptrdiff_t n, length;
    int rv, rv2;

    if (N < 2 || (N & 1))
        return XTRACT_ARGUMENT_ERROR;

    n = N >> 1;
    length = xtract_result_length(feature, n, argv);
    if (length < 1 || length > n)
        return XTRACT_ARGUMENT_ERROR;

    frame1 = data;
    frame2 = data + n;
    result1 = result;
    result2 = result + n;

    rv = xtract[feature](ctx, frame1, n, argv, result1);
    if (rv == XTRACT_NO_RESULT)
        memset(result1, 0, n * sizeof(double));
    else if (rv != XTRACT_SUCCESS)
        return rv;

    rv2 = xtract[feature](ctx, frame2, n, argv, result2);
    if (rv2 == XTRACT_NO_RESULT)
        memset(result2, 0, n * sizeof(double));

    return rv2 != XTRACT_SUCCESS ? rv2 : rv;
}

int xtract_smoothed(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double gain;
    double oneminusgain;
    double before, first;
    ptrdiff_t i;

    if (N < 1 || argv == NULL)
        return XTRACT_ARGUMENT_ERROR;

    gain = *(double *)argv;
    if (!(gain >= 0.0 && gain <= 1.0))
        return XTRACT_ARGUMENT_ERROR;
    oneminusgain = 1.0 - gain;
    first = data[0];

    result[N - 1] = data[N - 1];
    for (i = N - 2; i >= 0; i--)
        result[i] = gain * data[i] + oneminusgain * result[i + 1];

    /* The average that the pass from the start would have reached at the
     * first element had the vector gone on before it at its first value:
     * the values before the start have the weight `before` in it */
    before = oneminusgain / (2.0 - gain);
    result[0] = (1.0 - before) * result[0] + before * first;
    for (i = 1; i < N; i++)
        result[i] = gain * result[i] + oneminusgain * result[i - 1];

    return XTRACT_SUCCESS;
}

int xtract_is_denormal(double const d)
{
    uint64_t bits;
    int exponent;

    memcpy(&bits, &d, sizeof(bits));
    exponent = (int)((bits >> 52) & 0x7ff);
    return exponent == 0 && d != 0.0;
}

bool xtract_is_poweroftwo(const ptrdiff_t x)
{
    return x > 0 && (x & (x - 1)) == 0;
}
