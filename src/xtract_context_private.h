/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#ifndef XTRACT_CONTEXT_PRIVATE_H
#define XTRACT_CONTEXT_PRIVATE_H

#include <stddef.h>

#include "xtract/xtract_context.h"

/** \brief Take count doubles of scratch for a call of length N
 *
 * The context holds three doubles of scratch for each element of the length it was created for, and that is the most a call of that length may hold at once, counting what the calls it makes hold.
 *
 * \return the scratch, whose contents are undefined, or NULL when there is no context, when the context was created for a length below N, or when fewer than count doubles are free
 */
double *xtract_scratch_take(xtract_context *ctx, const ptrdiff_t N, const size_t count);

/** \brief Give back the count doubles at scratch, which must be the scratch taken most recently and not yet given back */
void xtract_scratch_return(xtract_context *ctx, double *scratch, const size_t count);

/** \brief Take count indices of scratch, on the terms of xtract_scratch_take(). They come out of the same doubles */
ptrdiff_t *xtract_scratch_take_indices(xtract_context *ctx, const ptrdiff_t N, const size_t count);

/** \brief Give back the count indices at scratch, on the terms of xtract_scratch_return() */
void xtract_scratch_return_indices(xtract_context *ctx, ptrdiff_t *scratch, const size_t count);

/** \brief The longest transform the context serves: the smallest power of two at or above twice the length it was created for, or 0 when that length is below 2 or there is no context */
ptrdiff_t xtract_transform_limit(const xtract_context *ctx);

/** \brief The length of the shortest transform from least that holds n values and that the context serves: the smallest power of two from least at or above n, or 0 when that is above xtract_transform_limit(). least is a power of two, and n at most PTRDIFF_MAX / 2 */
ptrdiff_t xtract_transform_length(const xtract_context *ctx, const ptrdiff_t n, const ptrdiff_t least);

/** \brief Transform n values in place, as rdft() does. n is a power of two from 2 to xtract_transform_limit() */
void xtract_transform(xtract_context *ctx, const ptrdiff_t n, const int direction, double *values);

/** \brief Take the cosine transform of n + 1 values in place, as dfct() does, with work of n / 2 + 1 doubles. n is a power of two from 2 to half of xtract_transform_limit() */
void xtract_cosine_transform(xtract_context *ctx, const ptrdiff_t n, double *values, double *work);

#endif
