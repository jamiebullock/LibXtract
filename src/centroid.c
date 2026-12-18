/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <math.h>

#ifdef __APPLE__
#include <Accelerate/Accelerate.h>
#endif

#include "xtract_centroid_private.h"

/* Multiplying by `scale`, a power of two at or below 1, is exact for a value
 * that stays above 2^-1022. A term whose product is finite is scaled after
 * the product, so that it keeps its value when its amplitude alone is too
 * small to scale exactly */
void xtract_scaled_moment_sums(const double *amps, const double *freqs, const ptrdiff_t m, const double centre, const double rest,
                               const int power, double *sum, double *total)
{
    double largest = 1.0, scale, deviation, deviation_power, product;
    double scaled_sum = 0.0, scaled_total = 0.0;
    ptrdiff_t k;
    int p;

    for (k = 0; k < m; k++)
        largest = fmax(largest, amps[k]);
    /* fmax() gives a NaN for a signalling NaN, and ilogb() of a NaN is an
     * int that cannot be negated */
    if (!isfinite(largest))
        return;
    scale = ldexp(1.0, -ilogb(largest));

    for (k = 0; k < m; k++)
    {
        deviation = (freqs[k] - centre) - rest;
        deviation_power = deviation;
        for (p = 1; p < power; p++)
            deviation_power *= deviation;
        product = deviation_power * amps[k];
        if (isfinite(product))
            scaled_sum += product * scale;
        else
            scaled_sum += deviation_power * (amps[k] * scale);
        scaled_total += amps[k] * scale;
    }
    if (isfinite(scaled_sum) && isfinite(scaled_total))
    {
        *sum = scaled_sum;
        *total = scaled_total;
    }
}

void xtract_centroid_sums(const double *amps, const double *freqs, const ptrdiff_t m, double *weighted, double *total)
{
    double FA = 0.0, A = 0.0;
#ifndef __APPLE__
    ptrdiff_t k;
#endif

#ifdef __APPLE__
    vDSP_dotprD(amps, 1, freqs, 1, &FA, m);
    vDSP_sveD(amps, 1, &A, m);
#else
#pragma omp simd reduction(+ : FA, A)
    for (k = 0; k < m; k++)
    {
        FA += freqs[k] * amps[k];
        A += amps[k];
    }
#endif

    if (!isfinite(FA) || !isfinite(A))
        xtract_scaled_moment_sums(amps, freqs, m, 0.0, 0.0, 1, &FA, &A);

    *weighted = FA;
    *total = A;
}

/* The first part is the quotient of xtract_centroid_sums(), which is rounded
 * at the size of the frequencies. The deviations of the frequencies from it
 * are not, and their amplitude-weighted mean, the second part, is the part
 * of the centroid that the rounding lost */
int xtract_centroid_in_two_parts(const double *amps, const double *freqs, const ptrdiff_t m, double *centroid, double *rest)
{
    double weighted, total, deviations = 0.0;
    ptrdiff_t k;

    xtract_centroid_sums(amps, freqs, m, &weighted, &total);
    if (total == 0.0)
        return 0;
    *centroid = weighted / total;

    total = 0.0;
#pragma omp simd reduction(+ : deviations, total)
    for (k = 0; k < m; k++)
    {
        deviations += (freqs[k] - *centroid) * amps[k];
        total += amps[k];
    }
    if (!isfinite(deviations) || !isfinite(total))
        xtract_scaled_moment_sums(amps, freqs, m, *centroid, 0.0, 1, &deviations, &total);
    *rest = deviations / total;

    return 1;
}
