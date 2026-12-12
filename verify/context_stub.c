/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <stdlib.h>

#include "xtract_context_private.h"

#include "verify.h"

double *xtract_scratch_take(xtract_context *ctx, const ptrdiff_t N, const size_t count)
{
    return (double *)malloc(count * sizeof(double));
}

void xtract_scratch_return(xtract_context *ctx, double *scratch, const size_t count)
{
    free(scratch);
}

ptrdiff_t *xtract_scratch_take_indices(xtract_context *ctx, const ptrdiff_t N, const size_t count)
{
    return (ptrdiff_t *)malloc(count * sizeof(ptrdiff_t));
}

void xtract_scratch_return_indices(xtract_context *ctx, ptrdiff_t *scratch, const size_t count)
{
    free(scratch);
}

ptrdiff_t xtract_transform_limit(const xtract_context *ctx)
{
    return nondet_ptrdiff();
}

/* Any context may serve the transform or not */
ptrdiff_t xtract_transform_length(const xtract_context *ctx, const ptrdiff_t n, const ptrdiff_t least)
{
    ptrdiff_t length = least;

    while (length < n)
        length *= 2;

    return nondet_bool() ? length : 0;
}

void xtract_transform(xtract_context *ctx, const ptrdiff_t n, const int direction, double *values)
{
    __CPROVER_havoc_object(values);
}

void xtract_cosine_transform(xtract_context *ctx, const ptrdiff_t n, double *values, double *work)
{
    __CPROVER_havoc_object(values);
}
