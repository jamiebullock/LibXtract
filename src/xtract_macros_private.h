/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2007 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

/** \file xtract_macros_private.h: defines useful internal macros */

#ifndef XTRACT_MACROS_PRIVATE_H
#define XTRACT_MACROS_PRIVATE_H

#include <float.h>
#include <math.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>

#define XTRACT_SQ(a) ((a) * (a))
#define XTRACT_POW3(a) ((a) * (a) * (a))
#define XTRACT_POW4(a) ((a) * (a) * (a) * (a))
#define XTRACT_MIN(a, b) ((a) < (b) ? (a) : (b))
#define XTRACT_MAX(a, b) ((a) > (b) ? (a) : (b))
#define XTRACT_VERY_SMALL_NUMBER 2e-42
#define XTRACT_LOG_LIMIT XTRACT_VERY_SMALL_NUMBER
#define XTRACT_VERY_BIG_NUMBER 2e42
#define XTRACT_LN_2 0.69314718055994531
#define XTRACT_SR_UPPER_LIMIT 192000.0
#define XTRACT_SR_LOWER_LIMIT 22050.0
#define XTRACT_SR_DEFAULT 44100.0
#define XTRACT_FUNDAMENTAL_DEFAULT 440.0

/* The critical bands of the Bark scale, which ends at 15500 Hz.
 * XTRACT_BARK_BANDS counts two more bands, above that */
#define XTRACT_CRITICAL_BANDS 24

/* Clipping thresholds for the xtract_f0 time-domain tracker, as fractions of
 * the block's peak amplitude. Centre clipping is meant to remove formant
 * structure while retaining the periodicity (Sondhi 1968, section V, with a
 * level of about 0.3); peak clipping caps large excursions. */
#define XTRACT_F0_PEAK_CLIP 0.8
#define XTRACT_F0_CENTRE_CLIP 0.3

#define XTRACT_IS_ODD(x) (x % 2 != 0 ? 1 : 0)
#define XTRACT_SR_LIMIT SR_UPPER_LIMIT
#define XTRACT_FFT_BANDS_MIN 16
#define XTRACT_FFT_BANDS_MAX 65536
#define XTRACT_FFT_BANDS_DEF 1024
#define XTRACT_SPEC_BW_MIN 0.168   /* Minimum spectral bandwidth \
                      (= SR_LOWER_LIMIT / FFT_BANDS_MAX*/
#define XTRACT_SPEC_BW_MAX 12000.0 /* SR_UPPER_LIMIT / FFT_BANDS_MIN */
#define XTRACT_SPEC_BW_DEF 43.066  /* SR_DEFAULT / FFT_BANDS_DEF */
#define XTRACT_ARRAY_ELEMENTS(_array) (sizeof(_array) / sizeof(_array[0]))
#define XTRACT_HPS_HARMONICS_MIN 2
#define XTRACT_HPS_HARMONICS_MAX 16
#define XTRACT_HPS_HARMONICS_DEF 3

#ifndef M_PI
#define M_PI 3.14159265358979323846264338327
#endif

static inline int xtract_is_empty_frequency(const double frequency)
{
    return frequency < 0.0;
}

/* Whether each of count values is at least 0, which a NaN is not */
static inline int xtract_all_at_least_zero(const double *values, const ptrdiff_t count)
{
    ptrdiff_t n;
    int outside = 0;

    for (n = 0; n < count; n++)
        outside |= !(values[n] >= 0.0);

    return !outside;
}

/* DCT-II basis, used by xtract_init_dct() and xtract_dct() when a precomputed
 * table is not passed as argv. */
static inline double xtract_dct_cosine(const ptrdiff_t n, const ptrdiff_t m, const ptrdiff_t N)
{
    return cos(M_PI * n * (m + 0.5) / N);
}

/* Whether value is a whole number that a ptrdiff_t holds, which is then
 * written to *whole. PTRDIFF_MIN is a power of two, so both bounds are exact
 * in double, and NaN fails the first test */
static inline int xtract_whole_length(const double value, ptrdiff_t *whole)
{
    if (!(value >= (double)PTRDIFF_MIN && value < -(double)PTRDIFF_MIN) || value != (double)(ptrdiff_t)value)
        return 0;
    *whole = (ptrdiff_t)value;

    return 1;
}

/* The spacing of the elements on the side of element n that a frequency
 * of `towards` lies on, or 0 when element n has no neighbour */
static inline double xtract_spacing_towards(const double *freqs, const ptrdiff_t n, const ptrdiff_t M, const double towards)
{
    if (M < 2)
        return 0.0;
    if ((towards < freqs[n] && n > 0) || n + 1 == M)
        return freqs[n] - freqs[n - 1];
    return freqs[n + 1] - freqs[n];
}

/* The log of a coefficient as a share of the largest coefficient of its
 * spectrum, where a share counts as no less than DBL_EPSILON, below which
 * a coefficient is lost beside the largest. Coefficients that count as the
 * same share have the same log exactly. With no coefficient above 0 the
 * division gives a NaN or minus infinity, which counts as DBL_EPSILON. */
static inline double xtract_log_of_counted_share(const double coefficient, const double largest)
{
    const double share = coefficient / largest;

    return log(share > DBL_EPSILON ? share : DBL_EPSILON);
}

/* Where the parabola through the logs of three neighbouring coefficients
 * has its vertex, in elements from the middle one, which is no smaller
 * than its neighbours. Each neighbour's log is at most the middle one's,
 * so the vertex is within half an element. Three equal logs have no
 * vertex. */
static inline double xtract_log_parabola_offset(const double below, const double middle, const double above, const double largest)
{
    const double log_middle = xtract_log_of_counted_share(middle, largest);
    const double log_below = xtract_log_of_counted_share(below, largest) - log_middle;
    const double log_above = xtract_log_of_counted_share(above, largest) - log_middle;
    const double denominator = log_below + log_above;

    return denominator != 0.0 ? .5 * (log_below - log_above) / denominator : 0.0;
}

/* Whether count spans of span elements fit in room elements, tested without
 * forming the product, which can overflow */
static inline int xtract_spans_fit(ptrdiff_t room, const ptrdiff_t span, size_t count)
{
    for (; count > 0; count--)
    {
        if (room < span)
            return 0;
        room -= span;
    }
    return 1;
}

#endif
