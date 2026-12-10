/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2007 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

/** \file xtract_macros_private.h: defines useful internal macros */

#ifndef XTRACT_MACROS_PRIVATE_H
#define XTRACT_MACROS_PRIVATE_H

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

/* DCT-II basis, used by xtract_init_dct() and xtract_dct() when a precomputed
 * table is not passed as argv. */
static inline double xtract_dct_cosine(const ptrdiff_t n, const ptrdiff_t m, const ptrdiff_t N)
{
    return cos(M_PI * n * (m + 0.5) / N);
}

/* Safe double->int conversion: out-of-range and NaN inputs yield 0, where a
 * direct cast is undefined behaviour (the >= / < comparisons are both
 * false for NaN). Used for argv fields and computed harmonic numbers that an
 * adversarial input could push outside int's range. */
static inline int xtract_argv_int(double v)
{
    return (v >= -2147483648.0 && v < 2147483648.0) ? (int)v : 0;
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

/* Whether value is from least to most. Every range of a whole-number argument
 * or size is tested with it, so that a test at either end of any range
 * reaches the one comparison */
static inline int xtract_is_in_range(const ptrdiff_t value, const ptrdiff_t least, const ptrdiff_t most)
{
    return value >= least && value <= most;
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
