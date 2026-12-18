/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#ifndef XTRACT_CENTROID_PRIVATE_H
#define XTRACT_CENTROID_PRIVATE_H

#include <stddef.h>

/** \brief The sum of each of m frequencies times its amplitude, in *weighted, and the sum of the amplitudes, in *total: their quotient is the centroid of the spectrum
 */
void xtract_centroid_sums(const double *amps, const double *freqs, const ptrdiff_t m, double *weighted, double *total);

/** \brief The centroid of a spectrum of m amplitudes and their frequencies as two doubles whose sum is the centroid: *centroid, a double near it, and *rest, the amplitude-weighted mean of the deviations of the frequencies from *centroid
 *
 * A frequency less *centroid, less *rest, is its deviation from the centroid, rounded at the size of the deviations. Returns 1, or 0 with neither part written when the amplitudes sum to 0, which has no centroid
 */
int xtract_centroid_in_two_parts(const double *amps, const double *freqs, const ptrdiff_t m, double *centroid, double *rest);

/** \brief The sum of each of m amplitudes times a power, from 1 to 4, of the deviation of its frequency from the centre, which is `centre` plus `rest`, in *sum, and the sum of the amplitudes, in *total, each divided by the greatest power of two at or below the largest amplitude, when that is above 1
 *
 * Near the top of the range of a double either sum can overflow while their quotient, the moment, is in range, and the division cancels in it. *sum and *total keep their values when a scaled sum is not finite, as it is when the spectrum holds an infinity or a NaN
 */
void xtract_scaled_moment_sums(const double *amps, const double *freqs, const ptrdiff_t m, const double centre, const double rest,
                               const int power, double *sum, double *total);

#endif
