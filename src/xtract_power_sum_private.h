/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#ifndef XTRACT_POWER_SUM_PRIVATE_H
#define XTRACT_POWER_SUM_PRIVATE_H

#include <stddef.h>

/** \brief Whether a mean of powers of magnitudes, found from the powers themselves, is accurate: it is finite, and no power that counts in it was rounded as a subnormal */
int xtract_mean_power_holds(const double mean_power);

/** \brief The largest of the selected magnitudes of count elements, as *largest: 0 when none is selected, and a NaN when one of them is a NaN
 *
 * sign selects the elements: 0 takes the magnitude of every element, 1 the elements above 0 and -1 the magnitudes of the elements below 0. Returns the number of elements selected
 */
ptrdiff_t xtract_largest_magnitude(const double *series, const ptrdiff_t count, const int sign, double *largest);

/** \brief The sum of the powers of the selected magnitudes of count elements, each magnitude divided by the largest of them: *unit is that largest magnitude and *sum the sum, so that the sum of the powers is *sum times *unit to the order
 *
 * sign selects the elements as for xtract_largest_magnitude(). order is above 0. A largest magnitude of 0, or one that is not finite, gives a *unit of 1 and the sum of the powers themselves. Returns the number of elements selected
 */
ptrdiff_t xtract_power_sum_over_largest(const double *series, const ptrdiff_t count, const int sign, const double order, double *unit, double *sum);

/** \brief The sum of the powers of the selected magnitudes of count elements, as *sum times *unit to the order, whatever the size of the magnitudes
 *
 * *unit is 1 where the sum of the powers themselves is accurate. Where it is not, *unit is the largest magnitude as for xtract_power_sum_over_largest() at an order above 0, and at an order below 0 the smallest magnitude, or 1 when that is 0 or no magnitude is selected. sign is as there. Returns the number of elements selected
 */
ptrdiff_t xtract_power_sum(const double *series, const ptrdiff_t count, const int sign, const double order, double *unit, double *sum);

/** \brief The root of the order given, which is not 0, of a sum of powers of that order: sum to the power of 1 over the order
 *
 * At a finite order above 0 a sum of 0 gives 0, and one that is infinite or a NaN gives itself. At an infinite order every sum gives 1
 */
double xtract_power_root(const double sum, const double order);

/** \brief The geometric mean of the elements above 0 among count elements, as *mean: 0 when there is none, and infinite when one of them is
 *
 * Returns the number of elements above 0
 */
ptrdiff_t xtract_geometric_mean(const double *series, const ptrdiff_t count, double *mean);

#endif
