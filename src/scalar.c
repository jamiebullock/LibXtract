/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2006 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

/* scalar.c: defines functions that extract a feature as a single value from an input vector */

#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <math.h>
#include <limits.h>

#ifndef DBL_MAX
#include <float.h> /* on Linux DBL_MAX is in float.h */
#endif

#ifdef __APPLE__
#include <Accelerate/Accelerate.h>
#endif

#include "xtract/libxtract.h"
#include "xtract/xtract_helper.h"
#include "xtract_centroid_private.h"
#include "xtract_context_private.h"
#include "xtract_macros_private.h"
#include "xtract_mean_private.h"
#include "xtract_power_sum_private.h"
#include "xtract_sort_private.h"
#include "xtract_stateful_private.h"

int xtract_mean(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
#ifndef __APPLE__
    ptrdiff_t n;
    double sum = 0.0;
#endif
    double mean, rest;

    if (N < 1)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

#ifdef __APPLE__
    vDSP_meanvD(data, 1, result, N);
#else
#pragma omp simd reduction(+ : sum)
    for (n = 0; n < N; n++)
        sum += data[n];

    *result = sum / N;
#endif

    /* The sum of the elements can be above the largest double when their
     * mean is not. The mean in two parts is finite then. It is not when an
     * element is infinite or a NaN, where the mean from the sum stands */
    if (!isfinite(*result))
    {
        xtract_mean_in_two_parts(data, N, &mean, &rest);
        mean += rest;
        if (isfinite(mean))
            *result = mean;
    }

    return XTRACT_SUCCESS;
}

int xtract_variance(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n;
    double sum = 0.0;
    double mean, rest;

    if (N < 2)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    xtract_mean_in_two_parts(data, N, &mean, &rest);

#pragma omp simd reduction(+ : sum)
    for (n = 0; n < N; n++)
        sum += XTRACT_SQ((data[n] - mean) - rest);

    *result = sum / (N - 1);

    return XTRACT_SUCCESS;
}

int xtract_standard_deviation(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    if (argv == NULL || !(*(double *)argv >= 0.0))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    *result = sqrt(*(double *)argv);

    return XTRACT_SUCCESS;
}

int xtract_average_deviation(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n;
    double sum = 0.0;
    double mean, rest;

    if (N < 1)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    xtract_mean_in_two_parts(data, N, &mean, &rest);

#pragma omp simd reduction(+ : sum)
    for (n = 0; n < N; n++)
        sum += fabs((data[n] - mean) - rest);

    *result = sum / N;

    return XTRACT_SUCCESS;
}

int xtract_skewness(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n = N;
    double temp;
    double deviation, mean, rest;

    if (N < 1 || argv == NULL)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    deviation = *(double *)argv;

    *result = 0.0;

    if (!(deviation >= 0.0))
        return XTRACT_ARGUMENT_ERROR;

    if (deviation == 0)
    {
        return XTRACT_NO_RESULT;
    }

    xtract_mean_in_two_parts(data, N, &mean, &rest);

    while (n--)
    {
        temp = ((data[n] - mean) - rest) / deviation;
        *result += XTRACT_POW3(temp);
    }

    *result /= N;

    return XTRACT_SUCCESS;
}

int xtract_kurtosis(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n = N;
    double temp;
    double deviation, mean, rest;

    if (N < 1 || argv == NULL)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    deviation = *(double *)argv;

    if (!(deviation >= 0.0))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    if (deviation == 0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    xtract_mean_in_two_parts(data, N, &mean, &rest);

    *result = 0.0;

    while (n--)
    {
        temp = ((data[n] - mean) - rest) / deviation;
        *result += XTRACT_POW4(temp);
    }

    *result /= N;
    *result -= 3.0;

    return XTRACT_SUCCESS;
}

int xtract_spectral_centroid(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t n = (N >> 1);
    double FA, A;

    if (N < 2 || (N & 1) || !xtract_all_at_least_zero(data, n))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    xtract_centroid_sums(data, data + n, n, &FA, &A);

    if (A == 0.0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    *result = FA / A;

    return XTRACT_SUCCESS;
}

int xtract_spectral_variance(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t m = N >> 1;
    double A = 0.0;
    const double *amps = data;
    const double *freqs;
    double centroid, rest;
    ptrdiff_t mm;
    double sum = 0.0;

    if (N < 2 || (N & 1) || !xtract_all_at_least_zero(amps, m))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }
    freqs = data + m;

    if (!xtract_centroid_in_two_parts(amps, freqs, m, &centroid, &rest))
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

#pragma omp simd reduction(+ : A, sum)
    for (mm = 0; mm < m; mm++)
    {
        A += amps[mm];
        sum += XTRACT_SQ((freqs[mm] - centroid) - rest) * amps[mm];
    }
    if (!isfinite(sum) || !isfinite(A))
        xtract_scaled_moment_sums(amps, freqs, m, centroid, rest, 2, &sum, &A);

    *result = sum / A;

    return XTRACT_SUCCESS;
}

int xtract_spectral_standard_deviation(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    if (argv == NULL || !(*(double *)argv >= 0.0))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    *result = sqrt(*(double *)argv);

    return XTRACT_SUCCESS;
}

/* The sum over the total and over `power` factors of the deviation. Each of
 * the three is divided as a fraction with a magnitude from one half to 1,
 * and the quotient is then scaled by their powers of two together: the
 * quotient of the sum and the total, and a power of the deviation, can each
 * lie outside the range of a double when the sum and the result are in it. */
static double standardised_moment(const double sum, const double total, const double deviation, int power)
{
    int exponent, of_total, of_deviation;
    double quotient, fraction;

    /* The exponent that the C library gives for a value that is not finite
     * is unspecified */
    if (!isfinite(sum) || !isfinite(total) || !isfinite(deviation))
        return sum / total / deviation;

    quotient = frexp(sum, &exponent) / frexp(total, &of_total);
    fraction = frexp(deviation, &of_deviation);
    exponent -= of_total + power * of_deviation;
    while (power--)
        quotient /= fraction;

    return ldexp(quotient, exponent);
}

int xtract_spectral_skewness(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t m = N >> 1;
    const double *amps = data;
    const double *freqs;
    double deviation, centroid, rest;
    double sum_amps = 0.0;
    ptrdiff_t mm;
    double sum = 0.0;

    if (N < 2 || (N & 1) || argv == NULL)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }
    freqs = data + m;

    deviation = *(double *)argv;

    *result = 0.0;

    if (!(deviation >= 0.0) || !xtract_all_at_least_zero(amps, m))
        return XTRACT_ARGUMENT_ERROR;

    if (deviation == 0.0 || !xtract_centroid_in_two_parts(amps, freqs, m, &centroid, &rest))
        return XTRACT_NO_RESULT;

#pragma omp simd reduction(+ : sum, sum_amps)
    for (mm = 0; mm < m; mm++)
    {
        sum += XTRACT_POW3((freqs[mm] - centroid) - rest) * amps[mm];
        sum_amps += amps[mm];
    }
    if (!isfinite(sum) || !isfinite(sum_amps))
        xtract_scaled_moment_sums(amps, freqs, m, centroid, rest, 3, &sum, &sum_amps);

    *result = standardised_moment(sum, sum_amps, deviation, 3);

    return XTRACT_SUCCESS;
}

int xtract_spectral_kurtosis(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t m = N >> 1;
    const double *amps = data;
    const double *freqs;
    double deviation, centroid, rest;
    double sum_amps = 0.0;
    ptrdiff_t mm;
    double sum = 0.0;

    if (N < 2 || (N & 1) || argv == NULL)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }
    freqs = data + m;

    deviation = *(double *)argv;

    *result = 0.0;

    if (!(deviation >= 0.0) || !xtract_all_at_least_zero(amps, m))
        return XTRACT_ARGUMENT_ERROR;

    if (deviation == 0.0 || !xtract_centroid_in_two_parts(amps, freqs, m, &centroid, &rest))
        return XTRACT_NO_RESULT;

#pragma omp simd reduction(+ : sum, sum_amps)
    for (mm = 0; mm < m; mm++)
    {
        sum += XTRACT_POW4((freqs[mm] - centroid) - rest) * amps[mm];
        sum_amps += amps[mm];
    }
    if (!isfinite(sum) || !isfinite(sum_amps))
        xtract_scaled_moment_sums(amps, freqs, m, centroid, rest, 4, &sum, &sum_amps);

    *result = standardised_moment(sum, sum_amps, deviation, 4) - 3.0;

    return XTRACT_SUCCESS;
}

int xtract_irregularity_k(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double smoothness;

    if (argv == NULL)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    smoothness = *(const double *)argv;
    if (!isfinite(smoothness) || smoothness < 0.0)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    if (smoothness == 0.0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    *result = log10(smoothness);

    return XTRACT_SUCCESS;
}

int xtract_irregularity_j(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t M = N >> 1;
    const double *freqs;
    double num = 0.0, den = 0.0, previous = 0.0;
    ptrdiff_t n, present = 0;

    if (N < 2 || (N & 1) || !xtract_all_at_least_zero(data, M))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    freqs = data + M;
    for (n = 0; n < M; n++)
    {
        if (xtract_is_empty_frequency(freqs[n]))
            continue;
        if (present > 0)
            num += XTRACT_SQ(previous - data[n]);
        den += XTRACT_SQ(data[n]);
        previous = data[n];
        present++;
    }
    num += XTRACT_SQ(previous);

    if (den == 0.0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    *result = num / den;

    return XTRACT_SUCCESS;
}

/* The sum of the harmonics numbered from `first` to `last` as a part of the
 * sum of all of them, the elements present numbered from 1 in their order */
static int tristimulus(const double *data, const ptrdiff_t N, const ptrdiff_t first, const ptrdiff_t last, double *result)
{
    const ptrdiff_t M = N >> 1;
    const double *freqs;
    double den = 0.0, num = 0.0;
    ptrdiff_t n, harmonic = 0;

    *result = 0.0;

    if (N < 2 || (N & 1) || !xtract_all_at_least_zero(data, M))
        return XTRACT_ARGUMENT_ERROR;

    freqs = data + M;
    for (n = 0; n < M; n++)
    {
        if (xtract_is_empty_frequency(freqs[n]))
            continue;
        harmonic++;
        den += data[n];
        if (harmonic >= first && harmonic <= last)
            num += data[n];
    }

    if (den == 0.0)
        return XTRACT_NO_RESULT;

    *result = num / den;

    return XTRACT_SUCCESS;
}

int xtract_tristimulus_1(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    return tristimulus(data, N, 1, 1, result);
}

int xtract_tristimulus_2(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    return tristimulus(data, N, 2, 4, result);
}

int xtract_tristimulus_3(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    return tristimulus(data, N, 5, N >> 1, result);
}

static double level_no_lower_than(const double lowest, const double amplitude)
{
    double level;

    if (amplitude == 0.0)
        return lowest;

    level = 20.0 * log10(amplitude);

    return level < lowest ? lowest : level;
}

/* The index of the first element at or after `from` that is not empty, or M */
static ptrdiff_t next_present(const double *freqs, const ptrdiff_t M, ptrdiff_t from)
{
    while (from < M && xtract_is_empty_frequency(freqs[from]))
        from++;

    return from;
}

int xtract_smoothness(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t M = N >> 1;
    const double *amps, *freqs;
    double largest, lowest, previous, current, next, sum;
    ptrdiff_t n, first, present;

    if (N < 6 || (N & 1) || !xtract_all_at_least_zero(data, M))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    amps = data;
    freqs = data + M;

    first = next_present(freqs, M, 0);
    if (first == M)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    present = 1;
    largest = amps[first];
    for (n = next_present(freqs, M, first + 1); n < M; n = next_present(freqs, M, n + 1))
    {
        if (amps[n] > largest)
            largest = amps[n];
        present++;
    }

    if (present < 3 || largest == 0.0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    lowest = 20.0 * log10(largest) + 20.0 * log10(DBL_EPSILON);
    previous = level_no_lower_than(lowest, amps[first]);
    n = next_present(freqs, M, first + 1);
    current = level_no_lower_than(lowest, amps[n]);
    sum = 0.0;

    for (n = next_present(freqs, M, n + 1); n < M; n = next_present(freqs, M, n + 1))
    {
        next = level_no_lower_than(lowest, amps[n]);
        sum += fabs(current - (previous + current + next) / 3.0);
        previous = current;
        current = next;
    }

    *result = sum;

    return XTRACT_SUCCESS;
}

int xtract_zcr(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n = 0;
    ptrdiff_t count = 0;
    int negative;

    if (N < 1)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    while (n < N && !(data[n] > 0.0 || data[n] < 0.0))
        n++;

    if (n < N)
    {
        negative = signbit(data[n]) != 0;
        for (n++; n < N; n++)
        {
            if ((negative && data[n] > 0.0) || (!negative && data[n] < 0.0))
            {
                count++;
                negative = !negative;
            }
        }
    }

    *result = (double)count / N;

    return XTRACT_SUCCESS;
}

int xtract_rolloff(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n;
    ptrdiff_t bin = 0;
    double pivot, temp, percentile, q;

    pivot = 0.0;

    if (N < 1 || argv == NULL)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    q = ((double *)argv)[0];
    percentile = ((double *)argv)[1];
    if (!isfinite(q) || q < 0.0 || !(percentile >= 0.0 && percentile <= 100.0) || !xtract_all_at_least_zero(data, N))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    /* The total is summed in the order of the running sum, so that 100
     * percent of it is reached at the last coefficient that adds to it */
    for (n = 0; n < N; n++)
        pivot += data[n];

    pivot *= percentile / 100.0;

    temp = data[0];
    while (temp < pivot && bin + 1 < N)
        temp += data[++bin];

    *result = bin * q;

    return XTRACT_SUCCESS;
}

int xtract_loudness(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n;

    *result = 0.0;

    if (N < 1 || N > XTRACT_BARK_BANDS || !xtract_all_at_least_zero(data, N))
        return XTRACT_ARGUMENT_ERROR;

    for (n = 0; n < N && n < XTRACT_CRITICAL_BANDS; n++)
        *result += pow(data[n], 0.23);

    return XTRACT_SUCCESS;
}

int xtract_flatness(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n, count;
    int has_empty = 0;
    double geometric, den, mean, largest, over_largest;

    den = 0.0;
    count = 0;

    if (N < 1 || !xtract_all_at_least_zero(data, N))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    for (n = 0; n < N; n++)
    {
        if (data[n] > 0.0)
        {
            den += data[n];
            count++;
        }
        else
            has_empty = 1;
    }

    if (!count)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    if (has_empty)
    {
        *result = 0.0;
        return XTRACT_SUCCESS;
    }

    mean = den / (double)count;
    if (!isfinite(mean))
    {
        /* The sum of the coefficients is above the largest double, and the
         * sum of each over the largest of them is at most their count */
        xtract_power_sum_over_largest(data, N, 1, 1.0, &largest, &over_largest);
        mean = largest * (over_largest / (double)count);
    }

    xtract_geometric_mean(data, N, &geometric);
    *result = geometric / mean;

    /* The ratio is at most 1 by the AM-GM inequality; rounding can push it
     * just above */
    if (*result > 1.0)
        *result = 1.0;

    return XTRACT_SUCCESS;
}

int xtract_flatness_db(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double flatness;

    if (argv == NULL)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    flatness = *(double *)argv;
    if (!(flatness >= 0.0 && flatness <= 1.0))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }
    if (flatness <= 0)
        flatness = XTRACT_LOG_LIMIT;

    *result = 10 * log10(flatness);

    return XTRACT_SUCCESS;
}

int xtract_tonality(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double sfmdb;

    if (argv == NULL)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    sfmdb = *(double *)argv;
    if (!(sfmdb <= 0.0))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }
    *result = XTRACT_MIN(sfmdb / -60.0, 1);

    return XTRACT_SUCCESS;
}

int xtract_crest(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double max, mean;

    if (argv == NULL)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    max = *(double *)argv;
    mean = *((double *)argv + 1);

    if (!(max >= 0.0 && mean >= 0.0))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    if (mean == 0.0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    *result = max / mean;

    /* The largest of a set of values is at least their mean, and the
     * rounding of the mean of equal values can put it just above them */
    if (!(*result >= 1.0))
        *result = 1.0;

    return XTRACT_SUCCESS;
}

/* The noise of a spectrum summed as far as its last dip. The peak regions
 * that no dip has followed yet span the elements from run_from up to
 * run_end, and `below` is the mean power of the dip below them when
 * has_below. */
typedef struct noise_sum_
{
    double noise, below;
    ptrdiff_t run_from, run_end;
    int has_below;
} noise_sum;

/* Adds the noise in the dip that spans the elements from the last peak
 * region up to `to`, and in the peak regions below that dip, each element
 * of which counts the mean of the means of the dips on either side of it */
static void add_dip(noise_sum *sum, const double *powers, const ptrdiff_t to)
{
    const ptrdiff_t count = to - sum->run_end, regions = sum->run_end - sum->run_from;
    double dip = 0.0, mean;
    ptrdiff_t n;

    for (n = sum->run_end; n < to; n++)
        dip += powers[n];

    mean = dip / count;
    sum->noise += dip + regions * (sum->has_below ? (sum->below + mean) / 2.0 : mean);
    sum->below = mean;
    sum->has_below = 1;
}

/* Adds the peak region of a harmonic that lies among the elements: the
 * elements within `width` of its peak, which is the largest element found
 * for it within the threshold, or with none the element nearest to its
 * frequency. The peaks ascend, so a region either joins the regions before
 * it or leaves a dip between. */
static void add_peak_region(noise_sum *sum, const double *data, const ptrdiff_t M, const ptrdiff_t width, const ptrdiff_t peak, const ptrdiff_t nearest, const double nearest_distance, const double harmonic_frequency)
{
    const ptrdiff_t chosen = peak >= 0 ? peak : nearest;
    const ptrdiff_t from = chosen > width ? chosen - width : 0;

    if (nearest_distance > xtract_spacing_towards(data + M, nearest, M, harmonic_frequency) / 2.0)
        return;

    if (from > sum->run_end)
    {
        add_dip(sum, data, from);
        sum->run_from = from;
    }
    sum->run_end = width < M - chosen ? chosen + width + 1 : M;
}

int xtract_noisiness(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t M = N >> 1;
    const double *powers, *freqs;
    double f0, threshold, total, ratio, harmonic, current, distance, nearest_distance;
    ptrdiff_t n, width, peak, nearest;
    noise_sum sum = {0.0, 0.0, 0, 0, 0};

    *result = 0.0;

    if (N < 2 || (N & 1) || argv == NULL)
        return XTRACT_ARGUMENT_ERROR;

    powers = data;
    freqs = data + M;
    f0 = *(const double *)argv;
    threshold = *((const double *)argv + 1);

    if (!isfinite(f0) || f0 < 0.0 || !(threshold >= 0.0 && threshold <= 1.0) ||
        !xtract_whole_length(*((const double *)argv + 2), &width) || width < 0 || width > XTRACT_MAX_LENGTH ||
        !xtract_all_at_least_zero(powers, M))
        return XTRACT_ARGUMENT_ERROR;

    if (!(freqs[0] >= 0.0) || !isfinite(freqs[M - 1]))
        return XTRACT_ARGUMENT_ERROR;
    for (n = 1; n < M; n++)
    {
        if (!(freqs[n] > freqs[n - 1]))
            return XTRACT_ARGUMENT_ERROR;
    }

    if (f0 == 0.0)
        return XTRACT_NO_RESULT;

    total = 0.0;
    for (n = 0; n < M; n++)
        total += powers[n];

    if (total == 0.0)
        return XTRACT_NO_RESULT;

    /* The frequencies ascend, so the elements nearest to one harmonic
     * number follow one another. `current` is the number being gathered,
     * `peak` its largest element within the threshold and `nearest` the
     * element closest to the harmonic's own frequency. */
    current = 0.0;
    peak = nearest = -1;
    nearest_distance = 0.0;

    for (n = 0; n < M; n++)
    {
        ratio = freqs[n] / f0;
        harmonic = round(ratio);
        if (harmonic < 1.0)
            continue;

        if (harmonic != current)
        {
            if (current >= 1.0)
                add_peak_region(&sum, data, M, width, peak, nearest, nearest_distance, current * f0);
            current = harmonic;
            peak = nearest = -1;
        }

        if (fabs(harmonic - ratio) <= threshold && (peak < 0 || powers[n] > powers[peak]))
            peak = n;

        distance = fabs(freqs[n] - harmonic * f0);
        if (nearest < 0 || distance < nearest_distance)
        {
            nearest = n;
            nearest_distance = distance;
        }
    }

    if (current >= 1.0)
        add_peak_region(&sum, data, M, width, peak, nearest, nearest_distance, current * f0);

    if (sum.run_end < M)
        add_dip(&sum, powers, M);
    else if (sum.has_below)
        sum.noise += (sum.run_end - sum.run_from) * sum.below;
    else
        return XTRACT_NO_RESULT;

    *result = sum.noise / total;

    return XTRACT_SUCCESS;
}

int xtract_rms_amplitude(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double unit, squares;
#ifndef __APPLE__
    ptrdiff_t n;
    double sum = 0.0;
#endif

    if (N < 1)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

#ifdef __APPLE__
    vDSP_rmsqvD(data, 1, result, N);
#else
#pragma omp simd reduction(+ : sum)
    for (n = 0; n < N; n++)
        sum += XTRACT_SQ(data[n]);

    *result = sqrt(sum / (double)N);
#endif

    if (xtract_mean_power_holds(*result * *result))
        return XTRACT_SUCCESS;

    xtract_power_sum_over_largest(data, N, 0, 2.0, &unit, &squares);
    *result = unit * sqrt(squares / (double)N);

    return XTRACT_SUCCESS;
}

/* The power mean of the elements above 0 from their geometric mean: the
 * mean of expm1() of the order times the logarithm of each over that mean is
 * the mean power less 1, which holds the digits that the mean power loses
 * beside 1 at an order near 0 */
/* The logarithm of a value over the geometric mean of its series. Where the
 * two are further apart than the range of a double their ratio is not a
 * normal double, and there the difference of the logarithms is rounded at
 * the size of the result */
static double log_over(const double value, const double geometric)
{
    const double ratio = value / geometric;

    if (ratio >= DBL_MIN && isfinite(ratio))
        return log(ratio);

    return log(value) - log(geometric);
}

static double power_mean_about_geometric(const double *data, const ptrdiff_t N, const double order)
{
    ptrdiff_t n, positive;
    double geometric, sum = 0.0;

    positive = xtract_geometric_mean(data, N, &geometric);
    for (n = 0; n < N; n++)
    {
        if (data[n] > 0.0)
            sum += expm1(order * log_over(data[n], geometric));
    }

    return geometric * exp(log1p(sum / (double)positive) / order);
}

int xtract_power_mean(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n, positive = 0;
    double order, unit, sum, of_positive, half_root, smallest = INFINITY, largest = 0.0;

    *result = 0.0;

    if (N < 1 || argv == NULL)
        return XTRACT_ARGUMENT_ERROR;

    order = *(const double *)argv;
    if (isnan(order))
        return XTRACT_ARGUMENT_ERROR;

    for (n = 0; n < N; n++)
    {
        if (!(data[n] >= 0.0))
            return XTRACT_ARGUMENT_ERROR;
        if (data[n] > 0.0)
        {
            positive++;
            if (data[n] < smallest)
                smallest = data[n];
            if (data[n] > largest)
                largest = data[n];
        }
    }

    if (positive == 0 || (positive < N && order <= 0.0))
        return XTRACT_SUCCESS;

    if (isinf(order))
        *result = order > 0.0 ? largest : smallest;
    else if (order == 1.0)
        return xtract_mean(ctx, data, N, NULL, result);
    else if (order == 2.0)
        return xtract_rms_amplitude(ctx, data, N, NULL, result);
    else if (order == 0.0)
        xtract_geometric_mean(data, N, result);
    else
    {
        /* Where the order times the logarithm of the largest element over
         * the smallest is at most 4, the mean about the geometric mean is
         * the more accurate of the two, and each of its terms is at most
         * expm1(4) */
        if (fabs(order) * (log(largest) - log(smallest)) <= 4.0)
            of_positive = power_mean_about_geometric(data, N, order);
        else
        {
            xtract_power_sum(data, N, 1, order, &unit, &sum);
            of_positive = unit * xtract_power_root(sum / (double)positive, order);
        }

        /* An element of 0 adds nothing to the sum of the powers, so the mean
         * power over every element is that over those above 0 times their
         * share of the count. The root of the share can be below the
         * smallest double where the mean is not, and its square root is a
         * double wherever the mean is one */
        half_root = xtract_power_root((double)positive / (double)N, 2.0 * order);
        *result = isinf(of_positive) ? of_positive : of_positive * half_root * half_root;
    }

    return XTRACT_SUCCESS;
}

int xtract_spectral_inharmonicity(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t M = N >> 1;
    double num = 0.0, den = 0.0, fund, frequency, distance, multiple, magnitude;
    double kept_multiple, kept_distance, kept_magnitude;
    const double *freqs, *amps;
    ptrdiff_t n;

    *result = 0.0;

    if (N < 2 || (N & 1) || argv == NULL)
        return XTRACT_ARGUMENT_ERROR;

    fund = *(double *)argv;
    amps = data;
    freqs = data + M;

    if (!isfinite(fund) || fund < 0.0 || !xtract_all_at_least_zero(amps, M))
        return XTRACT_ARGUMENT_ERROR;

    frequency = 0.0;
    for (n = 0; n < M; n++)
    {
        if (!xtract_is_empty_frequency(freqs[n]))
        {
            if (!(freqs[n] >= frequency))
                return XTRACT_ARGUMENT_ERROR;
            frequency = freqs[n];
        }
    }

    if (fund == 0.0)
        return XTRACT_NO_RESULT;

    /* The frequencies do not descend, so the peaks nearest to one multiple
     * of the fundamental follow one another. The largest of them so far is
     * kept, at the least distance of those that are as large. No peak that
     * counts is nearest to the multiple 0. */
    kept_multiple = kept_distance = kept_magnitude = 0.0;

    for (n = 0; n < M; n++)
    {
        if (amps[n] == 0.0 || freqs[n] < 0.5 * fund)
            continue;

        distance = remainder(freqs[n], fund);
        /* A peak half way between two multiples belongs to the upper one */
        multiple = distance == 0.5 * fund ? freqs[n] + distance : freqs[n] - distance;
        magnitude = amps[n];

        if (multiple != kept_multiple)
        {
            num += kept_distance * XTRACT_SQ(kept_magnitude);
            den += XTRACT_SQ(kept_magnitude);
            kept_multiple = multiple;
            kept_distance = fabs(distance);
            kept_magnitude = magnitude;
        }
        else if (magnitude > kept_magnitude)
        {
            kept_distance = fabs(distance);
            kept_magnitude = magnitude;
        }
        else if (magnitude == kept_magnitude)
            kept_distance = fmin(kept_distance, fabs(distance));
    }

    num += kept_distance * XTRACT_SQ(kept_magnitude);
    den += XTRACT_SQ(kept_magnitude);

    if (den == 0)
        return XTRACT_NO_RESULT;

    *result = (2 * num) / (fund * den);

    return XTRACT_SUCCESS;
}

int xtract_odd_even_ratio(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t M = N >> 1;
    const double *freqs;
    double odd = 0.0, even = 0.0;
    ptrdiff_t n, harmonic = 0;

    *result = 0.0;

    if (N < 2 || (N & 1) || !xtract_all_at_least_zero(data, M))
        return XTRACT_ARGUMENT_ERROR;

    freqs = data + M;
    for (n = 0; n < M; n++)
    {
        if (xtract_is_empty_frequency(freqs[n]))
            continue;
        harmonic++;
        if (harmonic & 1)
            odd += data[n];
        else
            even += data[n];
    }

    if (even == 0.0)
        return XTRACT_NO_RESULT;

    *result = odd / even;

    return XTRACT_SUCCESS;
}

int xtract_sharpness(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n, z;
    double sl, g; /* specific loudness and its weighting */
    double temp, total_loudness;

    temp = 0.0;
    total_loudness = 0.0;

    if (N < 1 || N > XTRACT_BARK_BANDS || !xtract_all_at_least_zero(data, N))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    for (n = 0; n < N && n < XTRACT_CRITICAL_BANDS; n++)
    {
        /* Bark bands are numbered from z = 1 (von Bismarck 1974,
         * Peeters 2004) */
        z = n + 1;
        sl = pow(data[n], 0.23);
        g = (z < 15 ? 1.0 : 0.066 * exp(0.171 * z));
        temp += z * g * sl;
        total_loudness += sl;
    }

    if (total_loudness == 0.0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    /* Sharpness is the g-weighted centroid of specific loudness,
     * normalised by the total loudness */
    *result = 0.11 * temp / total_loudness;

    return XTRACT_SUCCESS;
}

int xtract_spectral_slope(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t M = N >> 1;
    const double *freqs, *amps;
    double points, mean_offset, mean_amp, deviation;
    double F, A;           /* sums of the frequency offsets and of the coefficients */
    double FA, FXTRACT_SQ; /* sums of the products of the deviations and of the squared frequency deviations */
    ptrdiff_t n, first;

    F = A = FA = FXTRACT_SQ = points = 0.0;

    if (N < 2 || (N & 1) || !xtract_all_at_least_zero(data, M))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    amps = data;
    freqs = data + M;

    first = 0;
    while (first < M && xtract_is_empty_frequency(freqs[first]))
        first++;
    if (first == M)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    /* The line is fitted to deviations from the two means, and the
     * frequencies are first taken as offsets from the first that an element
     * has. Sums of the frequencies or of their squares lose the spread of
     * frequencies that are large beside it, and a rounded mean of equal
     * frequencies can differ from them. */
    for (n = first; n < M; n++)
    {
        if (xtract_is_empty_frequency(freqs[n]))
            continue;

        points += 1.0;
        F += freqs[n] - freqs[first];
        A += amps[n];
    }

    /* Each mean is one double. The deviations of a series from its exact
     * mean add up to 0, which leaves the rounding of the two means in the sum
     * of products only as the count times the product of the two rounding
     * errors, and in the sum of squares as the count times the square of
     * one. The offsets keep the rounding of their mean small beside their
     * spread */
    mean_offset = F / points;
    mean_amp = A / points;

    for (n = first; n < M; n++)
    {
        if (xtract_is_empty_frequency(freqs[n]))
            continue;

        deviation = (freqs[n] - freqs[first]) - mean_offset;
        FA += deviation * (amps[n] - mean_amp);
        FXTRACT_SQ += deviation * deviation;
    }

    if (A == 0 || FXTRACT_SQ == 0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    *result = (1.0 / A) * FA / FXTRACT_SQ;

    return XTRACT_SUCCESS;
}

int xtract_lowest_value(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n = 0;
    double threshold;
    double lowest;

    if (N < 1 || argv == NULL)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    threshold = *(double *)argv;

    while (n < N && !(data[n] > threshold))
        n++;

    if (n == N)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    lowest = data[n];
    for (n++; n < N; n++)
    {
        if (data[n] > threshold && data[n] < lowest)
            lowest = data[n];
    }

    *result = lowest;

    return XTRACT_SUCCESS;
}

int xtract_highest_value(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n = 0;
    double highest;

    if (N < 1)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    while (n < N && isnan(data[n]))
        n++;

    if (n == N)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    highest = data[n];
    for (n++; n < N; n++)
    {
        if (data[n] > highest)
            highest = data[n];
    }

    *result = highest;

    return XTRACT_SUCCESS;
}

int xtract_sum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
#ifndef __APPLE__
    ptrdiff_t n;
    double sum = 0.0;
#endif

    if (N < 1)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

#ifdef __APPLE__
    vDSP_sveD(data, 1, result, N);
#else
#pragma omp simd reduction(+ : sum)
    for (n = 0; n < N; n++)
        sum += data[n];

    *result = sum;
#endif

    return XTRACT_SUCCESS;
}

int xtract_nonzero_count(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n = N;

    if (N < 1)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    *result = 0.0;

    while (n--)
        *result += (*data++ ? 1 : 0);

    return XTRACT_SUCCESS;
}

/* The log of a magnitude, or log_lowest when that is larger, so that an
 * empty bin counts by a finite amount. The floor is kept as a log because
 * DBL_EPSILON times a subnormal magnitude rounds to 0 */
static double log_no_lower_than(const double log_lowest, const double magnitude)
{
    const double logarithm = magnitude > 0.0 ? log(magnitude) : log_lowest;

    return logarithm > log_lowest ? logarithm : log_lowest;
}

/* Sum of log magnitudes over the first R harmonics of coefficient i */
static double hps_score(const double *data, const ptrdiff_t i, const ptrdiff_t R, const double log_lowest)
{
    double score = 0.0;
    ptrdiff_t r, harmonic;

    for (r = 1, harmonic = i; r <= R; ++r, harmonic += i)
        score += log_no_lower_than(log_lowest, data[harmonic]);

    return score;
}

int xtract_hps(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    /* Coefficient i is bin i, as xtract_spectrum() gives it, so harmonic r of
     * coefficient i is coefficient r * i. Bin 0 is never a candidate. */
    const ptrdiff_t M = N / 2;
    const ptrdiff_t first = 1;
    const double *freqs;
    ptrdiff_t R, i, peak_index, lower_peak, run_start;
    double harmonics, q, score, peak, largest, log_lowest, below, above;

    if ((N & 1) || argv == NULL)
    {
        *result = 0;
        return XTRACT_ARGUMENT_ERROR;
    }
    harmonics = *(const double *)argv;

    /* The comparisons are false for NaN, and a fractional count has no
     * meaning, so both are rejected here */
    if (!(harmonics >= XTRACT_HPS_HARMONICS_MIN && harmonics <= XTRACT_HPS_HARMONICS_MAX) ||
        harmonics != floor(harmonics))
    {
        *result = 0;
        return XTRACT_ARGUMENT_ERROR;
    }
    R = (ptrdiff_t)harmonics;

    /* Candidates are the coefficients whose harmonic R, coefficient R * i,
     * is still in range. One candidate leaves nothing to choose between: the
     * answer would be its frequency whatever the spectrum held */
    if (R * (first + 1) >= M || !xtract_all_at_least_zero(data, M))
    {
        *result = 0;
        return XTRACT_ARGUMENT_ERROR;
    }
    freqs = data + M;

    /* Harmonic indexing and interpolation both assume coefficient i is at
     * i * q. The comparisons are false for NaN, so a grid holding one is
     * rejected with the rest. */
    q = freqs[1];
    if (!(freqs[0] == 0.0 && q > 0.0 && isfinite(q)))
    {
        *result = 0;
        return XTRACT_ARGUMENT_ERROR;
    }
    for (i = 2; i < M; ++i)
    {
        if (!(fabs(freqs[i] - i * q) <= 1e-9 * q))
        {
            *result = 0;
            return XTRACT_ARGUMENT_ERROR;
        }
    }

    largest = 0.0;
    for (i = 0; i < M; ++i)
    {
        if (data[i] > largest)
            largest = data[i];
    }
    if (largest == 0.0)
    {
        *result = 0;
        return XTRACT_NO_RESULT;
    }
    /* A magnitude below DBL_EPSILON of the largest is lost beside it */
    /* cppcheck-suppress invalidFunctionArg */
    log_lowest = log(largest) + log(DBL_EPSILON);

    peak_index = first;
    peak = hps_score(data, first, R, log_lowest);
    for (i = first + 1; R * i < M; ++i)
    {
        score = hps_score(data, i, R, log_lowest);
        if (score > peak)
        {
            peak = score;
            peak_index = i;
        }
    }

    if (data[peak_index] <= 0.0)
    {
        /* Every candidate's fundamental is empty: nothing to report, and
         * the ratio below would divide by zero. */
        *result = 0;
        return XTRACT_NO_RESULT;
    }

    /* The largest peak below the chosen coefficient, near half its frequency
     * and above a fifth of its magnitude, is the fundamental of which the
     * chosen coefficient is the second harmonic (de la Cuadra, Master and
     * Sapp 2001, section 2.1). A peak is the last coefficient of a run of
     * equal values above the coefficients either side of the run, a run
     * from DC having none below it, and the first of equal peaks is kept.
     * 0 when there is no peak below */
    lower_peak = 0;
    run_start = first;
    for (i = first; i < peak_index; ++i)
    {
        if (data[i] != data[i - 1])
            run_start = i;
        if (data[run_start - 1] < data[i] && data[i] > data[i + 1] && (lower_peak == 0 || data[i] > data[lower_peak]))
            lower_peak = i;
    }

    if (lower_peak > peak_index * 0.4 && lower_peak < peak_index * 0.6 && data[lower_peak] > 0.2 * data[peak_index])
        peak_index = lower_peak;

    /* Parabolic interpolation over the log magnitude of the chosen
     * coefficient and its neighbours. The interpolation is over the peak of
     * the fundamental. The terms of the score sit at different fractional
     * offsets and do not share one vertex. The chosen coefficient is a
     * candidate or a peak below one, and every candidate is below M / R, at
     * most half the bins, so the coefficient above it is a bin. */
    *result = freqs[peak_index];
    if (peak_index > first)
    {
        below = data[peak_index - 1];
        above = data[peak_index + 1];
        if (data[peak_index] >= below && data[peak_index] >= above)
            *result += xtract_log_parabola_offset(below, data[peak_index], above, largest) * q;
    }

    return XTRACT_SUCCESS;
}

static int is_sample_rate(const double value)
{
    return isfinite(value) && value > 0.0;
}

int xtract_f0(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t M, tau, n;
    double sr;
    double f0, err_tau_1, err_tau_x, array_max,
        threshold_peak, threshold_centre,
        *input;

    if (N < 1 || argv == NULL)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    sr = *(double *)argv;
    if (!is_sample_rate(sr))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    input = xtract_scratch_take(ctx, N, (size_t)N);
    if (input == NULL)
        return XTRACT_BAD_STATE;
    memcpy(input, data, (size_t)N * sizeof(double));

    threshold_peak = XTRACT_F0_PEAK_CLIP;
    threshold_centre = XTRACT_F0_CENTRE_CLIP;
    M = N >> 1;
    err_tau_1 = 0;
    array_max = 0;

    for (n = 0; n < N; n++)
    {
        if (fabs(input[n]) > array_max)
            array_max = fabs(input[n]);
    }

    threshold_peak *= array_max;

    /* peak clip */
    for (n = 0; n < N; n++)
    {
        if (input[n] > threshold_peak)
            input[n] = threshold_peak;
        else if (input[n] < -threshold_peak)
            input[n] = -threshold_peak;
    }

    threshold_centre *= array_max;

    /* Symmetric centre clip (Sondhi 1968) */
    for (n = 0; n < N; n++)
    {
        if (input[n] > threshold_centre)
            input[n] -= threshold_centre;
        else if (input[n] < -threshold_centre)
            input[n] += threshold_centre;
        else
            input[n] = 0;
    }

    for (n = 0; n < M; n++)
        err_tau_1 = err_tau_1 + fabs(input[n] - input[n + 1]);
    for (tau = 2; tau < M; tau++)
    {
        err_tau_x = 0;
        for (n = 0; n < M; n++)
        {
            err_tau_x = err_tau_x + fabs(input[n] - input[n + tau]);
        }
        if (err_tau_x < err_tau_1)
        {
            f0 = sr / (tau + (err_tau_x / err_tau_1));
            *result = f0;
            xtract_scratch_return(ctx, input, (size_t)N);
            return XTRACT_SUCCESS;
        }
    }
    *result = 0.0;
    xtract_scratch_return(ctx, input, (size_t)N);
    return XTRACT_NO_RESULT;
}

int xtract_failsafe_f0(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double *spectrum, *magnitudes, argf[2], sr, f0;
    int rv;

    if (N < 2 || !xtract_is_poweroftwo(N))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    rv = xtract_f0(ctx, data, N, argv, &f0);
    if (rv == XTRACT_SUCCESS || rv == XTRACT_ARGUMENT_ERROR)
        *result = f0;
    if (rv != XTRACT_NO_RESULT)
        return rv;

    /* xtract_f0() has refused an argv whose sample rate is not finite and
     * above 0 */
    sr = *(double *)argv;

    /* The complex spectrum, then its magnitudes, then the peaks of those
     * magnitudes written over the complex spectrum, which they follow */
    spectrum = xtract_scratch_take(ctx, N, 2 * (size_t)N);
    if (spectrum == NULL)
        return XTRACT_BAD_STATE;
    magnitudes = spectrum + N;

    argf[0] = sr / N;
    rv = xtract_spectrum(ctx, data, N, NULL, spectrum);
    if (rv == XTRACT_SUCCESS)
        rv = xtract_magnitude_spectrum(ctx, spectrum, N, argf, magnitudes);
    if (rv == XTRACT_SUCCESS)
    {
        argf[1] = 10.0;
        rv = xtract_peak_spectrum(ctx, magnitudes, N >> 1, argf, spectrum);
    }
    if (rv == XTRACT_SUCCESS)
    {
        argf[0] = 0.0;
        rv = xtract_lowest_value(ctx, spectrum + (N >> 1), N >> 1, argf, result);
    }

    xtract_scratch_return(ctx, spectrum, 2 * (size_t)N);

    if (rv != XTRACT_SUCCESS)
        *result = 0.0;

    return rv;
}

/* The constants of Larson and Maddox (2005), table I: the highest frequency
 * detected, the fraction of the way from the mean to the extremes an
 * extremum must reach, the number of extrema each distance spans at most,
 * and the number of levels, the signal being the first */
#define WAVELET_F0_HIGHEST 3000.0
#define WAVELET_F0_THRESHOLD 0.75
#define WAVELET_F0_SPANS 3
#define WAVELET_F0_LEVELS 6

/* The extrema of one level of approximation: the first maximum at or above
 * the upper threshold and the first minimum at or below the lower one after
 * each crossing of the mean, none within spacing elements of the extremum
 * before it. Returns the count of each through the pointers. */
static void wavelet_extrema(const double *x, const ptrdiff_t width, const double mean, const double upper, const double lower,
                            const ptrdiff_t spacing, ptrdiff_t *maxima, ptrdiff_t *n_maxima, ptrdiff_t *minima, ptrdiff_t *n_minima)
{
    ptrdiff_t j, too_close = 0;
    int climber, can_record = 1;

    *n_maxima = *n_minima = 0;
    climber = x[1] - x[0] > 0.0 ? 1 : -1;
    for (j = 1; j < width - 1; j++)
    {
        const double rise = x[j] - x[j - 1];

        if (climber >= 0 && rise < 0.0)
        {
            if (x[j - 1] >= upper && can_record && !too_close)
            {
                maxima[(*n_maxima)++] = j - 1;
                can_record = 0;
                too_close = spacing;
            }
            climber = -1;
        }
        else if (climber <= 0 && rise > 0.0)
        {
            if (x[j - 1] <= lower && can_record && !too_close)
            {
                minima[(*n_minima)++] = j - 1;
                can_record = 0;
                too_close = spacing;
            }
            climber = 1;
        }
        if ((x[j] <= mean && x[j - 1] > mean) || (x[j] >= mean && x[j - 1] < mean))
            can_record = 1;
        if (too_close)
            too_close--;
    }
}

/* A level's distances run from each extremum to the next WAVELET_F0_SPANS
 * of its kind: for each span from 1, from each maximum, then from each
 * minimum */
static ptrdiff_t wavelet_pairs(const ptrdiff_t n_extrema, const ptrdiff_t span)
{
    return n_extrema > span ? n_extrema - span : 0;
}

static ptrdiff_t wavelet_distance_count(const ptrdiff_t n_maxima, const ptrdiff_t n_minima)
{
    ptrdiff_t span, count = 0;

    for (span = 1; span <= WAVELET_F0_SPANS; span++)
        count += wavelet_pairs(n_maxima, span) + wavelet_pairs(n_minima, span);

    return count;
}

static ptrdiff_t wavelet_distance(const ptrdiff_t *maxima, const ptrdiff_t n_maxima, const ptrdiff_t *minima, const ptrdiff_t n_minima, ptrdiff_t index)
{
    ptrdiff_t run;

    for (run = 0;; run++)
    {
        const ptrdiff_t span = run / 2 + 1;
        const ptrdiff_t *extrema = run % 2 ? minima : maxima;
        const ptrdiff_t pairs = wavelet_pairs(run % 2 ? n_minima : n_maxima, span);

        if (index < pairs)
            return extrema[index + span] - extrema[index];
        index -= pairs;
    }
}

/* The modal distance of a level: the distance with the most others within
 * spacing of it, more than a quarter of the periods of that length the
 * level holds; on a tie, one close to twice the mode so far replaces it.
 * Returned as the mean of the distances within spacing of it, or 0 when no
 * distance qualifies. Every distance is between 1 and width - 1, and
 * at_most[d] counts the distances of d or less, so the number within
 * spacing of a distance is the difference of two of its elements. */
static double wavelet_mode(const ptrdiff_t *maxima, const ptrdiff_t n_maxima, const ptrdiff_t *minima, const ptrdiff_t n_minima, const ptrdiff_t width,
                           const ptrdiff_t spacing, ptrdiff_t *at_most)
{
    const ptrdiff_t count = wavelet_distance_count(n_maxima, n_minima);
    ptrdiff_t j, k, d, support, best_support = 1;
    double mode = 0.0, sum = 0.0;
    ptrdiff_t near = 0;

    memset(at_most, 0, (size_t)width * sizeof(*at_most));
    for (k = 0; k < count; k++)
        at_most[wavelet_distance(maxima, n_maxima, minima, n_minima, k)]++;
    for (d = 1; d < width; d++)
        at_most[d] += at_most[d - 1];

    for (j = 0; j < count; j++)
    {
        const ptrdiff_t distance = wavelet_distance(maxima, n_maxima, minima, n_minima, j);
        const ptrdiff_t highest = distance + spacing < width ? distance + spacing : width - 1;
        const ptrdiff_t below = distance - spacing - 1;

        support = at_most[highest] - (below > 0 ? at_most[below] : 0);
        if (support >= best_support && support > (width / distance) / 4.0)
        {
            if (support == best_support)
            {
                if (distance > 1.95 * mode && distance < 2.05 * mode)
                    mode = distance;
            }
            else
            {
                best_support = support;
                mode = distance;
            }
        }
    }
    if (mode == 0.0)
        return 0.0;

    for (k = 0; k < count; k++)
    {
        const ptrdiff_t distance = wavelet_distance(maxima, n_maxima, minima, n_minima, k);

        if (fabs(mode - distance) <= spacing)
        {
            sum += distance;
            near++;
        }
    }

    return sum / near;
}

int xtract_wavelet_f0(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double sample_rate, mean, highest, lowest, upper, lower, mode, previous_mode = 0.0;
    double *approximation;
    ptrdiff_t *maxima, *minima, *at_most;
    ptrdiff_t n, width, spacing, n_maxima, n_minima;
    int level, previous_has_extrema = 0, rv = XTRACT_NO_RESULT;
    const ptrdiff_t half = N / 2;

    if (N < 1 || argv == NULL || !isfinite(*(const double *)argv) || !(*(const double *)argv > 0.0))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }
    sample_rate = *(const double *)argv;

    approximation = xtract_scratch_take(ctx, N, (size_t)half);
    if (approximation == NULL)
        return XTRACT_BAD_STATE;
    maxima = xtract_scratch_take_indices(ctx, N, 3 * (size_t)half);
    if (maxima == NULL)
    {
        xtract_scratch_return(ctx, approximation, (size_t)half);
        return XTRACT_BAD_STATE;
    }
    minima = maxima + half;
    at_most = minima + half;
    *result = 0.0;

    mean = 0.0;
    highest = lowest = data[0];
    for (n = 0; n < N; n++)
    {
        mean += data[n];
        highest = fmax(highest, data[n]);
        lowest = fmin(lowest, data[n]);
    }
    mean /= N;
    upper = WAVELET_F0_THRESHOLD * (highest - mean) + mean;
    lower = WAVELET_F0_THRESHOLD * (lowest - mean) + mean;

    width = N;
    for (level = 1; level < WAVELET_F0_LEVELS; level++)
    {
        const double *source = level == 1 ? data : approximation;

        width /= 2;
        if (width < 3)
            break;
        for (n = 0; n < width; n++)
            approximation[n] = (source[2 * n] + source[2 * n + 1]) / 2.0;

        /* No two extrema of a level are further apart than its width, so a
         * larger spacing has the same effect */
        spacing = (ptrdiff_t)fmin(fmax(floor(sample_rate / WAVELET_F0_HIGHEST / (double)(1 << level)), 1.0), (double)width);
        wavelet_extrema(approximation, width, mean, upper, lower, spacing, maxima, &n_maxima, minima, &n_minima);
        if (n_maxima < 2 || n_minima < 2)
        {
            previous_has_extrema = 0;
            continue;
        }

        mode = wavelet_mode(maxima, n_maxima, minima, n_minima, width, spacing, at_most);
        if (previous_has_extrema && previous_mode != 0.0 && fabs(previous_mode - 2.0 * mode) <= spacing)
        {
            *result = sample_rate / previous_mode / (double)(1 << (level - 1));
            rv = XTRACT_SUCCESS;
            break;
        }
        previous_mode = mode;
        previous_has_extrema = 1;
    }

    xtract_scratch_return_indices(ctx, maxima, 3 * (size_t)half);
    xtract_scratch_return(ctx, approximation, (size_t)half);

    return rv;
}

/* The parabola through (tau-1, tau, tau+1) locates an NSDF key maximum at
 * sub-sample accuracy (McLeod and Wyvill 2005): its vertex lies at tau plus
 * the offset, at the height. The NSDF never exceeds 1, so the height is
 * clamped there. */
static void mcleod_interpolate(const double *nsdf, const ptrdiff_t tau, double *offset, double *height)
{
    const double a = nsdf[tau - 1];
    const double b = nsdf[tau];
    const double c = nsdf[tau + 1];
    const double denom = a - 2.0 * b + c;

    if (denom == 0.0)
    {
        *offset = 0.0;
        *height = b;
        return;
    }

    *offset = 0.5 * (a - c) / denom;
    *height = XTRACT_MIN(b - 0.125 * (a - c) * (a - c) / denom, 1.0);
}

static double mcleod_peak_height(const double *nsdf, const ptrdiff_t tau)
{
    double offset, height;

    mcleod_interpolate(nsdf, tau, &offset, &height);

    return height;
}

/* The key maximum scan covers lags 1 to half the window: beyond it too few
 * samples overlap for the NSDF to mean anything. The lag after the last one
 * scanned is computed as well, so the parabola through a maximum on the last
 * lag has its upper neighbour, which is why the count stays below N - 1. */
static ptrdiff_t mcleod_lags(const ptrdiff_t N)
{
    return XTRACT_MIN(N / 2 + 1, N - 1);
}

/* The exponent of the power of two that brings the largest element of data
 * into [0.5, 1), or as near to it as a double allows. Multiplying by a power
 * of two is exact, and with it every product and sum of the elements stays
 * in the range of a double. */
static int unit_exponent(const double *data, const ptrdiff_t N)
{
    double largest = 0.0;
    ptrdiff_t n;
    int exponent;

    for (n = 0; n < N; n++)
    {
        if (fabs(data[n]) > largest)
            largest = fabs(data[n]);
    }

    if (largest == 0.0 || !isfinite(largest))
        return 0;

    (void)frexp(largest, &exponent);

    return exponent < DBL_MIN_EXP ? -DBL_MIN_EXP : -exponent;
}

/* The size at or below which the cross term of a lag counts as 0: 4 N
 * DBL_EPSILON of the sum of the squares of the elements. A cross term that
 * is 0 comes out of a transform, which is of fewer than 4 N elements, with
 * a rounding residue of either sign well within that, and a lobe of the
 * NSDF made of such residues is no period of the input. */
static double mcleod_rounding(const double *data, const ptrdiff_t N, const double unit)
{
    double energy = 0.0;
    ptrdiff_t n;

    for (n = 0; n < N; n++)
        energy += XTRACT_SQ(unit * data[n]);

    return 4.0 * N * DBL_EPSILON * energy;
}

static double mcleod_nsdf_of(const double r, const double m, const double rounding)
{
    return (m > 0.0 && !(fabs(r) <= rounding)) ? 2.0 * r / m : 0.0;
}

static void mcleod_nsdf(const double *data, const ptrdiff_t N, const ptrdiff_t lags, const double unit, double *nsdf)
{
    const double rounding = mcleod_rounding(data, N, unit);
    ptrdiff_t tau, n;

    for (tau = 0; tau <= lags; tau++)
    {
        double r_tau = 0.0;
        double m_tau = 0.0;

        for (n = 0; n < N - tau; n++)
        {
            const double a = unit * data[n], b = unit * data[n + tau];

            r_tau += a * b;
            m_tau += a * a + b * b;
        }
        nsdf[tau] = mcleod_nsdf_of(r_tau, m_tau, rounding);
    }
}

/* The NSDF by one transform of `length` elements, a power of two of at least
 * N + lags and of at least 8, in work of that many doubles. The
 * autocorrelation of the input padded with zeros to that length holds r for
 * every lag, and m for a lag is the sum of the squares of the first N - tau
 * elements and of the last N - tau. The NSDF takes the place of the
 * autocorrelation from the last lag down, each element being written after
 * the ones that hold what it is made from have been read. */
static void mcleod_nsdf_by_transform(xtract_context *ctx, const double *data, const ptrdiff_t N, const ptrdiff_t lags, const double unit, const ptrdiff_t length, double *work)
{
    const double rounding = mcleod_rounding(data, N, unit);
    const ptrdiff_t half = length / 2;
    double first = 0.0, last = 0.0, scale, r, nyquist;
    ptrdiff_t tau, n;

    for (n = 0; n < N; n++)
        work[n] = unit * data[n];
    memset(work + N, 0, (size_t)(length - N) * sizeof(double));
    xtract_transform(ctx, length, 1, work);

    /* The squared magnitudes are real and even, so their inverse transform
     * is the cosine transform of bins 0 to length / 2 with the two end bins
     * at half weight, scaled as the inverse rdft() is */
    nyquist = 0.5 * XTRACT_SQ(work[1]);
    work[0] = 0.5 * XTRACT_SQ(work[0]);
    for (n = 1; n < half; n++)
        work[n] = XTRACT_SQ(work[2 * n]) + XTRACT_SQ(work[2 * n + 1]);
    work[half] = nyquist;

    xtract_cosine_transform(ctx, half, work, work + half + 1);

    /* A forward and an inverse rdft() together scale by length / 2 */
    scale = 2.0 / length;

    for (n = 0; n < N - lags; n++)
        first += XTRACT_SQ(unit * data[n]);
    for (n = lags; n < N; n++)
        last += XTRACT_SQ(unit * data[n]);

    for (tau = lags; tau >= 0; tau--)
    {
        if (tau < lags)
        {
            first += XTRACT_SQ(unit * data[N - tau - 1]);
            last += XTRACT_SQ(unit * data[tau]);
        }

        r = scale * work[tau];
        work[tau] = mcleod_nsdf_of(r, first + last, rounding);
    }
}

/* Takes scratch that holds the NSDF of data at lags 0 to `lags` in its
 * first elements, and gives the number of doubles taken in *taken. The
 * transform is used when the context serves its length and has that much
 * scratch free, and the sums over every lag otherwise. A transform has at
 * least 8 elements: its bins then leave room in the scratch for the work of
 * the cosine transform. */
static double *mcleod_nsdf_take(xtract_context *ctx, const double *data, const ptrdiff_t N, const ptrdiff_t lags, size_t *taken)
{
    const ptrdiff_t length = xtract_transform_length(ctx, N + lags, 8);
    /* The NSDF is a ratio of sums of products of two elements, so it is the
     * same for the elements times any factor */
    const double unit = ldexp(1.0, unit_exponent(data, N));
    double *nsdf;

    if (length > 0)
    {
        *taken = (size_t)length;
        nsdf = xtract_scratch_take(ctx, N, *taken);
        if (nsdf != NULL)
        {
            mcleod_nsdf_by_transform(ctx, data, N, lags, unit, length, nsdf);
            return nsdf;
        }
    }

    *taken = (size_t)lags + 1;
    nsdf = xtract_scratch_take(ctx, N, *taken);
    if (nsdf != NULL)
        mcleod_nsdf(data, N, lags, unit, nsdf);

    return nsdf;
}

/* Key maxima (McLeod and Wyvill 2005): each positive region of the NSDF,
 * from a positively sloped zero crossing to the next negatively sloped one,
 * contributes its highest sample. The lag at tau = 0 lies before the first
 * crossing, so its lobe never forms a region. The final region may be cut
 * off by the last lag scanned; it still counts unless the NSDF is still
 * rising there, since then the lag beyond the scan is higher and the region
 * has no maximum of its own. */
static int mcleod_next_key_maximum(const double *nsdf, const ptrdiff_t lags, ptrdiff_t *scan, ptrdiff_t *peak)
{
    ptrdiff_t tau = *scan;

    while (tau < lags && !(nsdf[tau] > 0.0 && nsdf[tau - 1] <= 0.0))
        tau++;

    if (tau >= lags)
        return 0;

    *peak = tau;
    while (++tau < lags && nsdf[tau] > 0.0)
    {
        if (nsdf[tau] > nsdf[*peak])
            *peak = tau;
    }
    *scan = tau;

    return !(*peak == lags - 1 && nsdf[lags] > nsdf[*peak]);
}

static int mcleod_highest_key_maximum(const double *nsdf, const ptrdiff_t lags, double *highest)
{
    ptrdiff_t scan = 1, peak;
    int found = 0;

    *highest = 0.0;
    while (mcleod_next_key_maximum(nsdf, lags, &scan, &peak))
    {
        *highest = XTRACT_MAX(*highest, mcleod_peak_height(nsdf, peak));
        found = 1;
    }

    return found;
}

static int mcleod_pitch_peak(const double *nsdf, const ptrdiff_t lags, ptrdiff_t *peak)
{
    const double threshold = 0.8;
    double highest, cutoff;
    ptrdiff_t scan = 1;

    if (!mcleod_highest_key_maximum(nsdf, lags, &highest) || highest < 0.01)
        return 0;

    cutoff = threshold * highest;
    while (mcleod_next_key_maximum(nsdf, lags, &scan, peak))
    {
        if (mcleod_peak_height(nsdf, *peak) >= cutoff)
            return 1;
    }

    return 0;
}

int xtract_mcleod_f0(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double sr;
    double *nsdf;
    size_t taken;
    ptrdiff_t lags, best_tau;
    double offset, height;

    if (N < 1 || argv == NULL)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    sr = *(double *)argv;
    if (!is_sample_rate(sr))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    lags = mcleod_lags(N);
    nsdf = mcleod_nsdf_take(ctx, data, N, lags, &taken);
    if (nsdf == NULL)
        return XTRACT_BAD_STATE;

    if (!mcleod_pitch_peak(nsdf, lags, &best_tau))
    {
        *result = 0.0;
        xtract_scratch_return(ctx, nsdf, taken);
        return XTRACT_NO_RESULT;
    }

    mcleod_interpolate(nsdf, best_tau, &offset, &height);

    *result = sr / (best_tau + offset);

    xtract_scratch_return(ctx, nsdf, taken);

    return XTRACT_SUCCESS;
}

int xtract_midicent(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double f0;
    double note;

    if (argv == NULL)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    f0 = *(double *)argv;

    if (!(f0 >= 0.0))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }
    if (f0 == 0.0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    note = round(6900.0 + 1200.0 * log(f0 / 440.0) / log(2.0));

    if (!(note >= 0.0 && note <= 12799.0))
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    /* A pitch just below 0 cents rounds to -0 */
    *result = fabs(note);

    return XTRACT_SUCCESS;
}

int xtract_peak(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double threshold;
    double current;
    double average = 0.0;
    double maximum = -DBL_MAX;
    ptrdiff_t n;

    if (N < 1 || argv == NULL)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    threshold = *(double *)argv;
    current = data[N - 1];

    for (n = 0; n < N; ++n)
    {
        average += data[n];
        if (data[n] > maximum)
        {
            maximum = data[n];
        }
    }

    average /= (double)N;

    if (current != maximum || current < average + threshold)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    *result = current;

    return XTRACT_SUCCESS;
}

static int is_nan(const double x)
{
    return x != x;
}

static double middle_of_sorted(const double *sorted, const ptrdiff_t N)
{
    if (N & 1)
        return sorted[N / 2];
    return 0.5 * sorted[N / 2 - 1] + 0.5 * sorted[N / 2];
}

static double median_of_values(double *values, const ptrdiff_t N)
{
    ptrdiff_t numbers = 0;
    ptrdiff_t n;

    for (n = 0; n < N; n++)
    {
        if (!is_nan(values[n]))
            values[numbers++] = values[n];
    }
    for (n = numbers; n < N; n++)
        values[n] = NAN;
    xtract_sort_ascending(values, numbers);

    return middle_of_sorted(values, N);
}

int xtract_median(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double *sorted;

    if (N < 1)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    sorted = xtract_scratch_take(ctx, N, (size_t)N);
    if (sorted == NULL)
        return XTRACT_BAD_STATE;

    memcpy(sorted, data, (size_t)N * sizeof(double));
    *result = median_of_values(sorted, N);
    xtract_scratch_return(ctx, sorted, (size_t)N);

    return XTRACT_SUCCESS;
}

int xtract_median_absolute_deviation(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double *deviations;
    double median;
    ptrdiff_t n;

    if (N < 1 || argv == NULL)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    median = *(const double *)argv;
    deviations = xtract_scratch_take(ctx, N, (size_t)N);
    if (deviations == NULL)
        return XTRACT_BAD_STATE;

    for (n = 0; n < N; n++)
        deviations[n] = fabs(data[n] - median);
    *result = median_of_values(deviations, N);
    xtract_scratch_return(ctx, deviations, (size_t)N);

    return XTRACT_SUCCESS;
}

static double difference_of_order(const double *data, const ptrdiff_t n, const ptrdiff_t order, const double unit)
{
    if (order == 0)
        return unit * data[n];
    if (order == 1)
        return unit * data[n + 1] - unit * data[n];
    return (unit * data[n + 2] - unit * data[n + 1]) - (unit * data[n + 1] - unit * data[n]);
}

/* The population variance of the differences of the given order of the
 * elements times unit. The mean is in two parts: a double from the offsets
 * of the differences to the first, and the mean of their deviations from
 * that double, which is the part that its rounding lost. Equal differences
 * have a first part equal to each of them and a variance of exactly 0
 * however their sum rounds. */
static double population_variance_of_difference(const double *data, const ptrdiff_t N, const ptrdiff_t order, const double unit)
{
    const ptrdiff_t count = N - order;
    const double first = difference_of_order(data, 0, order, unit);
    double offsets = 0.0;
    double deviations = 0.0;
    double squares = 0.0;
    double mean, rest;
    ptrdiff_t n;

    for (n = 1; n < count; n++)
        offsets += difference_of_order(data, n, order, unit) - first;
    mean = first + offsets / count;

    for (n = 0; n < count; n++)
        deviations += difference_of_order(data, n, order, unit) - mean;
    rest = deviations / count;

    for (n = 0; n < count; n++)
        squares += XTRACT_SQ((difference_of_order(data, n, order, unit) - mean) - rest);

    return squares / count;
}

int xtract_hjorth_activity(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    int exponent;

    if (N < 1)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    exponent = unit_exponent(data, N);
    *result = ldexp(population_variance_of_difference(data, N, 0, ldexp(1.0, exponent)), -2 * exponent);

    return XTRACT_SUCCESS;
}

int xtract_hjorth_mobility(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double unit, activity;

    if (N < 2)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    unit = ldexp(1.0, unit_exponent(data, N));
    activity = population_variance_of_difference(data, N, 0, unit);
    if (activity == 0.0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    *result = sqrt(population_variance_of_difference(data, N, 1, unit) / activity);

    return XTRACT_SUCCESS;
}

int xtract_hjorth_complexity(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double unit, activity, first;

    if (N < 3)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    unit = ldexp(1.0, unit_exponent(data, N));
    activity = population_variance_of_difference(data, N, 0, unit);
    first = population_variance_of_difference(data, N, 1, unit);
    if (activity == 0.0 || first == 0.0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    *result = sqrt(population_variance_of_difference(data, N, 2, unit) / first) * sqrt(activity / first);

    return XTRACT_SUCCESS;
}

int xtract_time_reversal_asymmetry(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t lag, t;
    double sum = 0.0;
    double difference;

    if (argv == NULL)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    lag = *(const ptrdiff_t *)argv;
    if (lag < 1 || lag >= N)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    /* Equal values add nothing, and their product could overflow. For any
     * other pair the product overflows only when the term does */
    for (t = lag; t < N; t++)
    {
        difference = data[t] - data[t - lag];
        if (difference != 0.0)
            sum += data[t] * data[t - lag] * difference;
    }

    *result = sum / (N - lag);

    return XTRACT_SUCCESS;
}

/* The entropy is taken relative to the largest value m: with q_k = x_k / m
 * for the bins above 0 but one bin of m, r = sum q_k and t = sum q_k ln q_k,
 * it is ln(1 + r) - t / (1 + r). Both terms are at least 0, so neither
 * cancels the other when one bin holds nearly all the power, and no sum can
 * overflow */
int xtract_spectral_entropy(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n;
    double largest = 0.0;
    double rest = 0.0;
    double weighted_log = 0.0;
    double share;
    int reference_skipped = 0;

    if (N < 2 || !xtract_all_at_least_zero(data, N))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    for (n = 0; n < N; n++)
        largest = fmax(largest, data[n]);

    if (!(largest > 0.0))
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    /* A bin of 0, and one whose share underflows to 0, adds nothing: 0 ln 0
     * is NaN */
    for (n = 0; n < N; n++)
    {
        if (data[n] == largest && !reference_skipped)
        {
            reference_skipped = 1;
            continue;
        }
        share = data[n] / largest;
        if (share > 0.0)
        {
            rest += share;
            weighted_log += share * log(share);
        }
    }

    *result = (log1p(rest) - weighted_log / (1.0 + rest)) / log((double)N);
    if (*result > 1.0)
        *result = 1.0;

    return XTRACT_SUCCESS;
}

int xtract_petrosian_fractal_dimension(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n;
    ptrdiff_t sign_changes = 0;
    double previous, current, log_n;

    if (N < 2)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    previous = data[1] - data[0];
    for (n = 2; n < N; n++)
    {
        current = data[n] - data[n - 1];
        if ((current < 0.0) != (previous < 0.0))
            sign_changes++;
        previous = current;
    }

    log_n = log10((double)N);
    *result = log_n / (log_n + log10((double)N / (N + 0.4 * sign_changes)));

    return XTRACT_SUCCESS;
}

int xtract_katz_fractal_dimension(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n;
    double length = 0.0;
    double diameter = 0.0;
    double step, mean_step, log_ratio;

    if (N < 2)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    for (n = 1; n < N; n++)
    {
        length += fabs(data[n] - data[n - 1]);
        step = fabs(data[n] - data[0]);
        if (step > diameter)
            diameter = step;
    }

    mean_step = length / (N - 1);
    if (!(diameter > mean_step))
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }
    log_ratio = log10(diameter / mean_step);

    /* The greatest distance is at most the path length, so the exact value is
       at least 1; rounding can put a series that only rises just below it */
    *result = fmax(log10((double)(N - 1)) / log_ratio, 1.0);

    return XTRACT_SUCCESS;
}

int xtract_higuchi_fractal_dimension(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t k_max, k, m, j, segments;
    double curve_length, mean_length, log_scale, log_length;
    double sum_x = 0.0;
    double sum_y = 0.0;
    double sum_xx = 0.0;
    double sum_xy = 0.0;

    if (argv == NULL)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    k_max = *(const ptrdiff_t *)argv;
    if (k_max < 2 || k_max > N / 2)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    for (k = 1; k <= k_max; k++)
    {
        mean_length = 0.0;
        for (m = 0; m < k; m++)
        {
            curve_length = 0.0;
            segments = 0;
            /* j + k < N, tested without forming j + k, which can overflow */
            for (j = m; N - j > k; j += k)
            {
                curve_length += fabs(data[j + k] - data[j]);
                segments++;
            }
            mean_length += curve_length * (N - 1) / ((double)segments * k * k);
        }
        mean_length /= k;
        if (mean_length == 0.0)
        {
            *result = 0.0;
            return XTRACT_NO_RESULT;
        }
        log_scale = -log((double)k);
        log_length = log(mean_length);
        sum_x += log_scale;
        sum_y += log_length;
        sum_xx += log_scale * log_scale;
        sum_xy += log_scale * log_length;
    }

    *result = (k_max * sum_xy - sum_x * sum_y) / (k_max * sum_xx - sum_x * sum_x);

    return XTRACT_SUCCESS;
}

static ptrdiff_t ordinal_pattern(const double *window, const ptrdiff_t order, const ptrdiff_t delay)
{
    double values[8];
    ptrdiff_t ranks[8];
    ptrdiff_t i, j, at, smaller, weight, code;

    values[0] = window[0];
    for (i = 1, at = 0; i < order; i++)
    {
        at += delay;
        values[i] = window[at];
    }
    for (i = 0; i < order; i++)
    {
        ranks[i] = i;
        for (j = i; j > 0 && values[ranks[j]] < values[ranks[j - 1]]; j--)
        {
            smaller = ranks[j];
            ranks[j] = ranks[j - 1];
            ranks[j - 1] = smaller;
        }
    }

    code = 0;
    weight = 1;
    for (i = order - 1; i >= 0; i--)
    {
        smaller = 0;
        for (j = i + 1; j < order; j++)
        {
            if (ranks[j] < ranks[i])
                smaller++;
        }
        code += smaller * weight;
        weight *= order - i;
    }

    return code;
}

/* Each run of equal codes is one pattern, and its length is the number of
 * windows that have it */
static double entropy_of_sorted_codes(const double *codes, const ptrdiff_t windows)
{
    double entropy = 0.0;
    double share;
    ptrdiff_t run = 1;
    ptrdiff_t n;

    for (n = 1; n <= windows; n++)
    {
        if (n < windows && codes[n] == codes[n - 1])
        {
            run++;
            continue;
        }
        share = (double)run / windows;
        entropy -= share * log(share);
        run = 1;
    }

    return entropy;
}

int xtract_permutation_entropy(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t *args;
    ptrdiff_t order, delay, windows, patterns, n, i;
    double *codes;

    if (argv == NULL)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    args = (const ptrdiff_t *)argv;
    order = args[0];
    delay = args[1];
    if (order < 2 || order > 8 || delay < 1 || N < 1 || !xtract_spans_fit(N - 1, delay, (size_t)(order - 1)))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    patterns = 1;
    for (i = 2; i <= order; i++)
        patterns *= i;

    /* A code is a whole number below 8!, which a double holds exactly, so
     * the codes are kept as doubles for the library's one sort */
    windows = N - (order - 1) * delay;
    codes = xtract_scratch_take(ctx, N, (size_t)windows);
    if (codes == NULL)
        return XTRACT_BAD_STATE;

    for (n = 0; n < windows; n++)
        codes[n] = ordinal_pattern(data + n, order, delay);
    xtract_sort_ascending(codes, windows);
    *result = entropy_of_sorted_codes(codes, windows) / log((double)patterns);
    xtract_scratch_return(ctx, codes, (size_t)windows);

    if (*result > 1.0)
        *result = 1.0;

    return XTRACT_SUCCESS;
}

static int above_threshold(const double *data, const ptrdiff_t n, const double threshold)
{
    return data[n] > threshold;
}

int xtract_lempel_ziv_complexity(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double threshold;
    ptrdiff_t phrases = 0;
    ptrdiff_t start = 0;
    ptrdiff_t longest, candidate, length;

    if (argv == NULL || N < 2)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    threshold = *(const double *)argv;
    while (start < N)
    {
        longest = 0;
        for (candidate = 0; candidate < start; candidate++)
        {
            length = 0;
            while (start + length < N &&
                   above_threshold(data, candidate + length, threshold) == above_threshold(data, start + length, threshold))
                length++;
            if (length > longest)
                longest = length;
            if (start + longest == N)
                break;
        }
        phrases++;
        start += longest + 1;
    }

    *result = phrases * log((double)N) / (XTRACT_LN_2 * N);

    return XTRACT_SUCCESS;
}

static int templates_match(const double *data, const ptrdiff_t i, const ptrdiff_t j, const ptrdiff_t length, const double tolerance)
{
    ptrdiff_t k;

    for (k = 0; k < length; k++)
    {
        if (fabs(data[i + k] - data[j + k]) > tolerance)
            return 0;
    }

    return 1;
}

static int entropy_arguments(const ptrdiff_t N, const void *argv, ptrdiff_t *length, double *tolerance)
{
    const double *args;
    double length_arg;

    if (argv == NULL)
        return 0;
    args = (const double *)argv;
    length_arg = args[0];
    *tolerance = args[1];
    if (!(length_arg >= 1.0 && length_arg <= N - 2.0) || length_arg != floor(length_arg) || !(*tolerance >= 0.0))
        return 0;
    *length = (ptrdiff_t)length_arg;

    return 1;
}

int xtract_sample_entropy(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t length, templates, i, j;
    double shorter_matches = 0.0;
    double longer_matches = 0.0;
    double tolerance;

    if (!entropy_arguments(N, argv, &length, &tolerance))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    templates = N - length;
    for (i = 0; i < templates; i++)
    {
        for (j = i + 1; j < templates; j++)
        {
            if (templates_match(data, i, j, length, tolerance))
            {
                shorter_matches += 1.0;
                if (fabs(data[i + length] - data[j + length]) <= tolerance)
                    longer_matches += 1.0;
            }
        }
    }

    if (shorter_matches == 0.0 || longer_matches == 0.0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    *result = -log(longer_matches / shorter_matches);

    return XTRACT_SUCCESS;
}

static double mean_log_match_fraction(const double *data, const ptrdiff_t N, const ptrdiff_t length, const double tolerance)
{
    const ptrdiff_t templates = N - length + 1;
    ptrdiff_t i, j, matches;
    double sum = 0.0;

    for (i = 0; i < templates; i++)
    {
        matches = 0;
        for (j = 0; j < templates; j++)
            matches += templates_match(data, i, j, length, tolerance);
        sum += log((double)matches / templates);
    }

    return sum / templates;
}

int xtract_approximate_entropy(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t length;
    double tolerance;

    if (!entropy_arguments(N, argv, &length, &tolerance))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    *result = mean_log_match_fraction(data, N, length, tolerance) - mean_log_match_fraction(data, N, length + 1, tolerance);

    return XTRACT_SUCCESS;
}

int xtract_periodicity(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double *nsdf;
    double highest;
    size_t taken;
    ptrdiff_t lags, found;

    if (N < 1)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    lags = mcleod_lags(N);
    nsdf = mcleod_nsdf_take(ctx, data, N, lags, &taken);
    if (nsdf == NULL)
        return XTRACT_BAD_STATE;
    found = mcleod_highest_key_maximum(nsdf, lags, &highest);
    xtract_scratch_return(ctx, nsdf, taken);

    if (!found)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    *result = highest;

    return XTRACT_SUCCESS;
}

int xtract_signal_confidence(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double *nsdf;
    double height;
    size_t taken;
    ptrdiff_t lags, peak;
    int found;

    if (N < 1)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    lags = mcleod_lags(N);
    nsdf = mcleod_nsdf_take(ctx, data, N, lags, &taken);
    if (nsdf == NULL)
        return XTRACT_BAD_STATE;
    found = mcleod_pitch_peak(nsdf, lags, &peak);
    height = found ? mcleod_peak_height(nsdf, peak) : 0.0;
    xtract_scratch_return(ctx, nsdf, taken);

    if (!found)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    *result = height;

    return XTRACT_SUCCESS;
}

static ptrdiff_t index_of_maximum(const double *data, const ptrdiff_t N)
{
    ptrdiff_t n, peak = 0;

    for (n = 1; n < N; n++)
    {
        if (data[n] > data[peak])
            peak = n;
    }

    return peak;
}

static ptrdiff_t index_of_minimum(const double *data, const ptrdiff_t N)
{
    ptrdiff_t n, trough = 0;

    for (n = 1; n < N; n++)
    {
        if (data[n] < data[trough])
            trough = n;
    }

    return trough;
}

static int is_fraction(const double value)
{
    return value >= 0.0 && value <= 1.0;
}

int xtract_attack_time(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const double *args = (const double *)argv;
    double sr, peak;
    ptrdiff_t start, stop;

    if (N < 1 || argv == NULL || !is_sample_rate(args[0]) || !is_fraction(args[1]) || !is_fraction(args[2]) ||
        !xtract_all_at_least_zero(data, N))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }
    sr = args[0];

    peak = data[index_of_maximum(data, N)];
    if (peak <= 0.0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    for (start = 0; start < N - 1 && data[start] < args[1] * peak; start++)
        ;
    for (stop = start; stop < N - 1 && data[stop] < args[2] * peak; stop++)
        ;

    *result = (stop - start) / sr;

    return XTRACT_SUCCESS;
}

int xtract_decay_time(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const double *args = (const double *)argv;
    double sr, peak;
    ptrdiff_t peak_index, end;

    if (N < 1 || argv == NULL || !is_sample_rate(args[0]) || !is_fraction(args[1]) || !xtract_all_at_least_zero(data, N))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }
    sr = args[0];

    peak_index = index_of_maximum(data, N);
    peak = data[peak_index];
    if (peak <= 0.0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    for (end = peak_index; end < N - 1 && data[end] > args[1] * peak; end++)
        ;

    *result = (end - peak_index) / sr;

    return XTRACT_SUCCESS;
}

int xtract_decay_rate(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const double *args = (const double *)argv;
    double sr, peak, floor_value, mean_time, mean_log, covariance, variance;
    ptrdiff_t peak_index, n, count;

    if (N < 1 || argv == NULL || !is_sample_rate(args[0]) || !(args[1] >= 0.0 && args[1] < 1.0) ||
        !xtract_all_at_least_zero(data, N))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }
    sr = args[0];

    peak_index = index_of_maximum(data, N);
    peak = data[peak_index];
    if (peak <= 0.0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    floor_value = args[1] * peak;
    count = 0;
    mean_time = 0.0;
    mean_log = 0.0;
    for (n = peak_index; n < N; n++)
    {
        if (data[n] > floor_value)
        {
            count++;
            mean_time += n / sr;
            mean_log += log(data[n]);
        }
    }

    if (count < 2)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    /* Each mean is one double. The deviations of a series from its exact
     * mean add up to 0, which leaves the rounding of the two means in the
     * covariance only as the count times the product of the two rounding
     * errors, and in the variance as the count times the square of one. A
     * time is at most N / sr and a logarithm at most 745 in magnitude, which
     * bounds both errors */
    mean_time /= count;
    mean_log /= count;
    covariance = 0.0;
    variance = 0.0;
    for (n = peak_index; n < N; n++)
    {
        if (data[n] > floor_value)
        {
            const double time_offset = n / sr - mean_time;

            covariance += time_offset * (log(data[n]) - mean_log);
            variance += time_offset * time_offset;
        }
    }

    *result = covariance / variance;

    return XTRACT_SUCCESS;
}

int xtract_temporal_centroid(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double weight = 0.0, moment = 0.0;
    ptrdiff_t n;

    if (N < 2 || !xtract_all_at_least_zero(data, N))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    for (n = 0; n < N; n++)
    {
        weight += data[n];
        moment += n * data[n];
    }

    if (weight <= 0.0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    *result = moment / weight / (N - 1);

    return XTRACT_SUCCESS;
}

int xtract_max_position(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    if (N < 2)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    *result = index_of_maximum(data, N) / (double)(N - 1);

    return XTRACT_SUCCESS;
}

int xtract_min_position(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    if (N < 2)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    *result = index_of_minimum(data, N) / (double)(N - 1);

    return XTRACT_SUCCESS;
}

int xtract_peak_asymmetry(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double before = 0.0, after = 0.0;
    double unit;
    ptrdiff_t peak, n;

    if (N < 1 || !xtract_all_at_least_zero(data, N))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    /* The maximum is the largest element of both sums, so at its scale
     * every square of either is in the range of a double */
    peak = index_of_maximum(data, N);
    unit = ldexp(1.0, unit_exponent(data + peak, 1));
    for (n = 0; n <= peak; n++)
        before += XTRACT_SQ(unit * data[n]);
    for (n = peak; n < N; n++)
        after += XTRACT_SQ(unit * data[n]);

    if (before == 0.0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    *result = after / before;

    return XTRACT_SUCCESS;
}

/* The sum, over each successive pair of elements, of the first less the
 * second, each element times `scale`, a power of two */
static double sum_of_pair_differences_at(const double scale, const double *data, const ptrdiff_t N)
{
    double sum = 0.0;
    ptrdiff_t n;

    for (n = 0; n < N; n += 2)
        sum += data[n] * scale - data[n + 1] * scale;

    return sum;
}

int xtract_nyquist_coefficient(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double scale;

    if (N < 2 || N % 2 != 0)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    /* The alternating sum is taken as the differences of pairs, so that an
     * offset the elements share is gone before anything is summed and equal
     * elements give exactly zero */
    *result = sum_of_pair_differences_at(1.0, data, N) / N;

    /* A difference or a sum that overflows leaves a result that is not
     * finite. At a scale below 1 / (4 N) every difference is below
     * DBL_MAX / (2 N), so the sum of the N / 2 of them does not reach
     * DBL_MAX / 4 before rounding. The largest such power of two keeps the
     * most of an element far smaller than the rest. N times the scale is
     * exact, and one division by it keeps a sum that a division by N would
     * take below DBL_MIN */
    if (!isfinite(*result))
    {
        scale = ldexp(0.125, -ilogb((double)N));
        *result = sum_of_pair_differences_at(scale, data, N) / (N * scale);
    }

    return XTRACT_SUCCESS;
}
