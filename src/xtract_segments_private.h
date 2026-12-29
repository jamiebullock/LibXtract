/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#ifndef XTRACT_SEGMENTS_PRIVATE_H
#define XTRACT_SEGMENTS_PRIVATE_H

#include <stddef.h>

#include "xtract/xtract_context.h"

/** \brief The number of elements that the segments of L elements, L / 2 apart, read of a series of count elements, at least L. L is a power of two of at least 2 */
ptrdiff_t xtract_segments_read(const ptrdiff_t count, const ptrdiff_t L);

/** \brief A power of two that brings the largest magnitude of the count elements of series into [0.5, 1), or as near to it as a double allows: 0 when every element is 0, and 1 when an element is not finite */
double xtract_segments_scale(const double *series, const ptrdiff_t count);

/** \brief Bins 0 to L / 2 - 1 of the transform of one segment: the L elements at series times scale, less their mean, each times the element of window at its place. segment is L doubles of work, and L a power of two from 2 to xtract_transform_limit() */
void xtract_segment_bins(xtract_context *ctx, const double *series, const double scale, const double *window, const ptrdiff_t L, double *segment, double *real, double *imaginary);

#endif
