/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#ifndef XTRACT_MEAN_PRIVATE_H
#define XTRACT_MEAN_PRIVATE_H

#include <stddef.h>

/** \brief The mean of count elements, at least 1, as two doubles whose sum is the mean: *mean, a double near it, and *rest, the mean of the differences of the elements from *mean
 *
 * A difference from the mean taken as (element - *mean) - *rest is accurate at the size of the difference, however large the elements. Elements that are all equal give a *mean equal to them and a *rest of 0. Elements whose offsets from the first add up to more than a double holds still give both parts
 */
void xtract_mean_in_two_parts(const double *series, const ptrdiff_t count, double *mean, double *rest);

#endif
