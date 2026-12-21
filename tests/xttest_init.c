/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include "xtract/libxtract.h"
#include "xtract/xtract_vector.h"

#include "xttest_approx.h"

#include <float.h>
#include <math.h>
#include <stdlib.h>
#include <string.h>

/* One configuration shared by the filterbank tests: 512-point frames at
 * 22.05 kHz, eight bands from 100 Hz to 8 kHz. */
#define FB_N 512
#define FB_M (FB_N / 2)
#define FB_BANDS 8
static const double FB_SR = 22050.0;
static const double FB_MIN = 100.0;
static const double FB_MAX = 8000.0;

/* Reads every gain of a filterbank through xtract_log_filterbank_energies(): a
 * spectrum that is 1 at one bin and 0 elsewhere gives the log of each
 * filter's gain at that bin. A gain below DBL_EPSILON of the largest at that
 * bin reads as the floor and is taken as 0, and a bin no filter passes gives
 * no result and a gain of 0 in every filter. */
static int fb_read(const xtract_filterbank *filterbank, double tables[FB_BANDS][FB_M])
{
    double spectrum[FB_M] = {0};
    double log_gains[FB_BANDS], floor_of_bin;
    int n, k, rv;

    for (k = 0; k < FB_M; k++)
    {
        spectrum[k] = 1.0;
        rv = xtract_log_filterbank_energies(NULL, spectrum, FB_M, filterbank, log_gains);
        spectrum[k] = 0.0;
        if (rv == XTRACT_NO_RESULT)
        {
            for (n = 0; n < FB_BANDS; n++)
                tables[n][k] = 0.0;
            continue;
        }
        if (rv != XTRACT_SUCCESS)
            return rv;
        floor_of_bin = log_gains[0];
        for (n = 1; n < FB_BANDS; n++)
        {
            if (log_gains[n] > floor_of_bin)
                floor_of_bin = log_gains[n];
        }
        floor_of_bin += log(DBL_EPSILON);
        for (n = 0; n < FB_BANDS; n++)
            tables[n][k] = log_gains[n] > floor_of_bin ? exp(log_gains[n]) : 0.0;
    }

    return XTRACT_SUCCESS;
}

static int builds(xtract_filterbank *filterbank)
{
    const int built = filterbank != NULL;

    xtract_free_filterbank(filterbank);

    return built;
}

static double mel_of(double hz)
{
    return 1127.0 * log(1.0 + hz / 700.0);
}

static double hz_of_mel(double mel)
{
    return 700.0 * (exp(mel / 1127.0) - 1.0);
}

/* The FB_BANDS + 2 points the filterbank is built on, equally spaced on the
 * mel scale from FB_MIN to FB_MAX. Filter n rises from point n, peaks at
 * point n + 1 and falls to point n + 2. */
static void mel_points(double *hz)
{
    const double step = (mel_of(FB_MAX) - mel_of(FB_MIN)) / (FB_BANDS + 1);
    int n;

    for (n = 0; n < FB_BANDS + 2; n++)
        hz[n] = n == 0 ? FB_MIN : n == FB_BANDS + 1 ? FB_MAX
                                                    : hz_of_mel(mel_of(FB_MIN) + n * step);
}

/* The unit triangle through lower, centre and upper, evaluated at a frequency in Hz. */
static double triangle(double lower, double centre, double upper, double hz)
{
    if (hz <= lower || hz >= upper)
        return 0.0;
    if (hz <= centre)
        return (hz - lower) / (centre - lower);
    return (upper - hz) / (upper - centre);
}

UTEST(init, mel_filterbank_gains_sample_each_triangle_at_the_bin_frequencies)
{
    /* The filterbank is a set of unit-height triangles on the linear
     * frequency scale; filter n has that triangle's value at every bin
     * frequency k * sr / N. */
    xtract_filterbank *filterbank = xtract_init_mel_filterbank(FB_N, FB_SR, XTRACT_EQUAL_GAIN, FB_MIN, FB_MAX, FB_BANDS);
    static double tables[FB_BANDS][FB_M];
    double hz[FB_BANDS + 2];
    int n, k;

    mel_points(hz);
    ASSERT_TRUE(filterbank != NULL);
    ASSERT_EQ(fb_read(filterbank, tables), XTRACT_SUCCESS);
    xtract_free_filterbank(filterbank);

    for (n = 0; n < FB_BANDS; n++)
    {
        for (k = 0; k < FB_M; k++)
            CHECK_NEAR(tables[n][k], triangle(hz[n], hz[n + 1], hz[n + 2], (double)k / FB_N * FB_SR), 1e-12);
    }
}

UTEST(init, mel_filterbank_peaks_fall_between_the_bins_that_bracket_each_centre)
{
    xtract_filterbank *filterbank = xtract_init_mel_filterbank(FB_N, FB_SR, XTRACT_EQUAL_GAIN, FB_MIN, FB_MAX, FB_BANDS);
    static double tables[FB_BANDS][FB_M];
    double hz[FB_BANDS + 2];
    int n, k;

    mel_points(hz);
    ASSERT_TRUE(filterbank != NULL);
    ASSERT_EQ(fb_read(filterbank, tables), XTRACT_SUCCESS);
    xtract_free_filterbank(filterbank);

    for (n = 0; n < FB_BANDS; n++)
    {
        const int below = (int)floor(hz[n + 1] / FB_SR * FB_N);
        int argmax = 0;

        for (k = 1; k < FB_M; k++)
        {
            if (tables[n][k] > tables[n][argmax])
                argmax = k;
        }
        ASSERT_TRUE(argmax == below || argmax == below + 1);
        ASSERT_TRUE(tables[n][argmax] > 0.0 && tables[n][argmax] <= 1.0);
    }
}

UTEST(init, mel_filterbank_equal_area_gives_every_filter_the_same_area)
{
    /* Under XTRACT_EQUAL_AREA filter n is the unit triangle scaled by the
     * ratio of the first filter's base to its own, point n to point n + 2
     * in Hz, so base times height is the same for every filter and the
     * first keeps a gain of 1. */
    xtract_filterbank *filterbank = xtract_init_mel_filterbank(FB_N, FB_SR, XTRACT_EQUAL_AREA, FB_MIN, FB_MAX, FB_BANDS);
    static double tables[FB_BANDS][FB_M];
    double hz[FB_BANDS + 2];
    int n, k;

    mel_points(hz);
    ASSERT_TRUE(filterbank != NULL);
    ASSERT_EQ(fb_read(filterbank, tables), XTRACT_SUCCESS);
    xtract_free_filterbank(filterbank);

    for (n = 0; n < FB_BANDS; n++)
    {
        const double height = (hz[2] - hz[0]) / (hz[n + 2] - hz[n]);

        for (k = 0; k < FB_M; k++)
            CHECK_NEAR(tables[n][k], height * triangle(hz[n], hz[n + 1], hz[n + 2], (double)k / FB_N * FB_SR), 1e-12);
    }
}

UTEST(init, mel_filterbank_last_filter_passes_nothing_at_the_highest_frequency)
{
    /* The highest frequency is a bin frequency each time. The last filter
     * ends there, and the mel scale and its inverse give that frequency
     * back only to within rounding, above it for about half the bins */
    double spectrum[FB_M] = {0};
    double log_gains[FB_BANDS];
    xtract_filterbank *filterbank;
    int k;

    for (k = 32; k < FB_M; k++)
    {
        filterbank = xtract_init_mel_filterbank(FB_N, FB_SR, XTRACT_EQUAL_GAIN, FB_MIN, k * FB_SR / FB_N, FB_BANDS);
        ASSERT_TRUE(filterbank != NULL);
        spectrum[k] = 1.0;
        ASSERT_EQ(xtract_log_filterbank_energies(NULL, spectrum, FB_M, filterbank, log_gains), XTRACT_NO_RESULT);
        spectrum[k] = 0.0;
        xtract_free_filterbank(filterbank);
    }
}

UTEST(init, mel_filterbank_needs_at_least_two_filters)
{
    ASSERT_FALSE(builds(xtract_init_mel_filterbank(FB_N, FB_SR, XTRACT_EQUAL_GAIN, FB_MIN, FB_MAX, 1)));
    ASSERT_TRUE(builds(xtract_init_mel_filterbank(FB_N, FB_SR, XTRACT_EQUAL_GAIN, FB_MIN, FB_MAX, 2)));
}

UTEST(init, mel_filterbank_rejects_a_style_outside_the_enumeration)
{
    ASSERT_FALSE(builds(xtract_init_mel_filterbank(FB_N, FB_SR, XTRACT_EQUAL_GAIN - 1, FB_MIN, FB_MAX, FB_BANDS)));
    ASSERT_FALSE(builds(xtract_init_mel_filterbank(FB_N, FB_SR, XTRACT_EQUAL_AREA + 1, FB_MIN, FB_MAX, FB_BANDS)));
}

/* Glasberg and Moore ERB-rate scale: ln(1 + 4.37 f / 1000), with bandwidth
 * 24.7 (4.37 f / 1000 + 1). Centre frequencies are spaced equally on this
 * scale from FB_MIN to FB_MAX inclusive. */
static double erb_of(double hz)
{
    return log(1.0 + 4.37 * hz / 1000.0);
}

static double hz_of_erb(double erb)
{
    return (exp(erb) - 1.0) * 1000.0 / 4.37;
}

static double erb_bandwidth(double hz)
{
    return 24.7 * (4.37 * hz / 1000.0 + 1.0);
}

UTEST(init, gammatone_filterbank_gains_match_the_fourth_order_gammatone_formula)
{
    xtract_filterbank *filterbank = xtract_init_gammatone_filterbank(FB_N, FB_SR, FB_MIN, FB_MAX, FB_BANDS);
    static double tables[FB_BANDS][FB_M];
    const double step = (erb_of(FB_MAX) - erb_of(FB_MIN)) / (FB_BANDS - 1);
    int n, k;

    ASSERT_TRUE(filterbank != NULL);
    ASSERT_EQ(fb_read(filterbank, tables), XTRACT_SUCCESS);
    xtract_free_filterbank(filterbank);

    for (k = 0; k < FB_M; k++)
    {
        const double hz = (double)k / FB_N * FB_SR;
        double expected[FB_BANDS];
        double largest = 0.0;

        for (n = 0; n < FB_BANDS; n++)
        {
            const double centre = hz_of_erb(erb_of(FB_MIN) + n * step);
            const double ratio = (hz - centre) / (1.019 * erb_bandwidth(centre));

            expected[n] = pow(1.0 + ratio * ratio, -4.0);
            if (expected[n] > largest)
                largest = expected[n];
        }
        /* fb_read reads a gain below DBL_EPSILON times the largest at its
         * bin as 0 */
        for (n = 0; n < FB_BANDS; n++)
        {
            if (tables[n][k] == 0.0)
                ASSERT_LT(expected[n], 2.0 * DBL_EPSILON * largest);
            else
                CHECK_REL(tables[n][k], expected[n], 1e-12);
        }
    }
}

UTEST(init, gammatone_filterbank_filters_pass_one_erb_of_power)
{
    xtract_filterbank *filterbank = xtract_init_gammatone_filterbank(FB_N, FB_SR, FB_MIN, FB_MAX, FB_BANDS);
    static double tables[FB_BANDS][FB_M];
    const double step = (erb_of(FB_MAX) - erb_of(FB_MIN)) / (FB_BANDS - 1);
    const double spacing = FB_SR / FB_N;
    int n, k;

    ASSERT_TRUE(filterbank != NULL);
    ASSERT_EQ(fb_read(filterbank, tables), XTRACT_SUCCESS);
    xtract_free_filterbank(filterbank);

    for (n = 0; n < FB_BANDS; n++)
    {
        const double centre = hz_of_erb(erb_of(FB_MIN) + n * step);
        double area = 0.0;

        if (centre < 2000.0)
            continue;
        for (k = 0; k < FB_M; k++)
            area += tables[n][k] * spacing;
        CHECK_REL(area, erb_bandwidth(centre), 0.01);
    }
}

UTEST(init, gammatone_filterbank_centres_span_min_to_max_and_peak_at_the_nearest_bin)
{
    xtract_filterbank *filterbank = xtract_init_gammatone_filterbank(FB_N, FB_SR, FB_MIN, FB_MAX, FB_BANDS);
    static double tables[FB_BANDS][FB_M];
    const double step = (erb_of(FB_MAX) - erb_of(FB_MIN)) / (FB_BANDS - 1);
    int n, k;

    CHECK_REL(hz_of_erb(erb_of(FB_MIN)), FB_MIN, 1e-12);
    CHECK_REL(hz_of_erb(erb_of(FB_MIN) + (FB_BANDS - 1) * step), FB_MAX, 1e-12);

    ASSERT_TRUE(filterbank != NULL);
    ASSERT_EQ(fb_read(filterbank, tables), XTRACT_SUCCESS);
    xtract_free_filterbank(filterbank);

    for (n = 0; n < FB_BANDS; n++)
    {
        const double centre = hz_of_erb(erb_of(FB_MIN) + n * step);
        const int nearest = (int)floor(centre / FB_SR * FB_N + 0.5);
        int argmax = 0;

        for (k = 1; k < FB_M; k++)
        {
            if (tables[n][k] > tables[n][argmax])
                argmax = k;
        }
        ASSERT_EQ(argmax, nearest);
    }
}

UTEST(init, gammatone_filterbank_gains_are_at_most_1_and_every_bin_passes_a_filter)
{
    xtract_filterbank *filterbank = xtract_init_gammatone_filterbank(FB_N, FB_SR, FB_MIN, FB_MAX, FB_BANDS);
    static double tables[FB_BANDS][FB_M];
    int n, k;

    ASSERT_TRUE(filterbank != NULL);
    ASSERT_EQ(fb_read(filterbank, tables), XTRACT_SUCCESS);
    xtract_free_filterbank(filterbank);

    for (k = 0; k < FB_M; k++)
    {
        double largest = 0.0;

        for (n = 0; n < FB_BANDS; n++)
        {
            ASSERT_LE(tables[n][k], 1.0);
            if (tables[n][k] > largest)
                largest = tables[n][k];
        }
        ASSERT_GT(largest, 0.0);
    }
}

UTEST(init, gammatone_filterbank_needs_at_least_two_filters)
{
    ASSERT_FALSE(builds(xtract_init_gammatone_filterbank(FB_N, FB_SR, FB_MIN, FB_MAX, 1)));
    ASSERT_TRUE(builds(xtract_init_gammatone_filterbank(FB_N, FB_SR, FB_MIN, FB_MAX, 2)));
}

/* The power response of a gammatone filter at the frequency, by the ERB at
 * its centre */
static double gammatone_gain(double hz, double centre, double erb)
{
    const double ratio = (hz - centre) / (1.019 * erb);

    return pow(1.0 + ratio * ratio, -4.0);
}

UTEST(init, gammatone_filterbank_gains_follow_the_formula_up_to_a_highest_frequency_of_dbl_max)
{
    xtract_filterbank *filterbank = xtract_init_gammatone_filterbank(FB_N, FB_SR, FB_MIN, DBL_MAX, FB_BANDS);
    const int bin = (int)floor(FB_MIN / FB_SR * FB_N + 0.5);
    const double hz = (double)bin / FB_N * FB_SR;
    double spectrum[FB_M] = {0};
    double log_gains[FB_BANDS];
    int n, rv;

    ASSERT_TRUE(filterbank != NULL);
    spectrum[bin] = 1.0;
    rv = xtract_log_filterbank_energies(NULL, spectrum, FB_M, filterbank, log_gains);
    xtract_free_filterbank(filterbank);

    ASSERT_EQ(rv, XTRACT_SUCCESS);
    for (n = 0; n < FB_BANDS; n++)
        ASSERT_TRUE(isfinite(log_gains[n]));
    CHECK_NEAR(log_gains[0], log(gammatone_gain(hz, FB_MIN, erb_bandwidth(FB_MIN))), 1e-9);
    /* The ERB at DBL_MAX, 24.7 (4.37 f / 1000 + 1), with f / 1000 taken first */
    CHECK_NEAR(log_gains[FB_BANDS - 1], log(gammatone_gain(hz, DBL_MAX, 24.7 * (4.37 * (DBL_MAX / 1000.0) + 1.0))), 1e-9);
}

UTEST(init, mel_and_gammatone_filterbanks_need_a_transform_size_that_is_even_and_at_least_2)
{
    ASSERT_FALSE(builds(xtract_init_mel_filterbank(0, FB_SR, XTRACT_EQUAL_GAIN, FB_MIN, FB_MAX, FB_BANDS)));
    ASSERT_FALSE(builds(xtract_init_mel_filterbank(-FB_N, FB_SR, XTRACT_EQUAL_GAIN, FB_MIN, FB_MAX, FB_BANDS)));
    ASSERT_FALSE(builds(xtract_init_mel_filterbank(FB_N + 1, FB_SR, XTRACT_EQUAL_GAIN, FB_MIN, FB_MAX, FB_BANDS)));
    ASSERT_TRUE(builds(xtract_init_mel_filterbank(2, FB_SR, XTRACT_EQUAL_GAIN, FB_MIN, FB_MAX, FB_BANDS)));

    ASSERT_FALSE(builds(xtract_init_gammatone_filterbank(0, FB_SR, FB_MIN, FB_MAX, FB_BANDS)));
    ASSERT_FALSE(builds(xtract_init_gammatone_filterbank(-FB_N, FB_SR, FB_MIN, FB_MAX, FB_BANDS)));
    ASSERT_FALSE(builds(xtract_init_gammatone_filterbank(FB_N + 1, FB_SR, FB_MIN, FB_MAX, FB_BANDS)));
    ASSERT_TRUE(builds(xtract_init_gammatone_filterbank(2, FB_SR, FB_MIN, FB_MAX, FB_BANDS)));
}

UTEST(init, mel_and_gammatone_filterbanks_need_a_sample_rate_that_is_finite_and_above_0)
{
    const double rejected[] = {0.0, -FB_SR, NAN, INFINITY};
    int i;

    for (i = 0; i < 4; i++)
    {
        ASSERT_FALSE(builds(xtract_init_mel_filterbank(FB_N, rejected[i], XTRACT_EQUAL_GAIN, FB_MIN, FB_MAX, FB_BANDS)));
        ASSERT_FALSE(builds(xtract_init_gammatone_filterbank(FB_N, rejected[i], FB_MIN, FB_MAX, FB_BANDS)));
    }
}

UTEST(init, mel_and_gammatone_filterbanks_need_a_finite_frequency_range_that_starts_at_0_or_above_and_rises)
{
    const double rejected_min[] = {-1.0, NAN, INFINITY};
    const double rejected_max[] = {FB_MIN, FB_MIN - 1.0, NAN, INFINITY};
    int i;

    for (i = 0; i < 3; i++)
    {
        ASSERT_FALSE(builds(xtract_init_mel_filterbank(FB_N, FB_SR, XTRACT_EQUAL_GAIN, rejected_min[i], FB_MAX, FB_BANDS)));
        ASSERT_FALSE(builds(xtract_init_gammatone_filterbank(FB_N, FB_SR, rejected_min[i], FB_MAX, FB_BANDS)));
    }
    for (i = 0; i < 4; i++)
    {
        ASSERT_FALSE(builds(xtract_init_mel_filterbank(FB_N, FB_SR, XTRACT_EQUAL_GAIN, FB_MIN, rejected_max[i], FB_BANDS)));
        ASSERT_FALSE(builds(xtract_init_gammatone_filterbank(FB_N, FB_SR, FB_MIN, rejected_max[i], FB_BANDS)));
    }
    ASSERT_TRUE(builds(xtract_init_mel_filterbank(FB_N, FB_SR, XTRACT_EQUAL_GAIN, 0.0, FB_MAX, FB_BANDS)));
    ASSERT_TRUE(builds(xtract_init_gammatone_filterbank(FB_N, FB_SR, 0.0, FB_MAX, FB_BANDS)));
}

UTEST(init, mel_and_gammatone_filterbanks_serve_the_bins_of_the_transform_size_they_were_built_for)
{
    static double spectrum[FB_M + 1];
    double result[FB_BANDS];
    int k;
    xtract_filterbank *mel = xtract_init_mel_filterbank(FB_N, FB_SR, XTRACT_EQUAL_GAIN, FB_MIN, FB_MAX, FB_BANDS);
    xtract_filterbank *gammatone = xtract_init_gammatone_filterbank(FB_N, FB_SR, FB_MIN, FB_MAX, FB_BANDS);

    ASSERT_TRUE(mel != NULL);
    ASSERT_TRUE(gammatone != NULL);
    for (k = 0; k <= FB_M; k++)
        spectrum[k] = 1.0;
    ASSERT_EQ(xtract_log_filterbank_energies(NULL, spectrum, FB_M, mel, result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_log_filterbank_energies(NULL, spectrum, FB_M - 1, mel, result), XTRACT_BAD_STATE);
    ASSERT_EQ(xtract_log_filterbank_energies(NULL, spectrum, FB_M + 1, mel, result), XTRACT_BAD_STATE);
    ASSERT_EQ(xtract_log_filterbank_energies(NULL, spectrum, FB_M, gammatone, result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_log_filterbank_energies(NULL, spectrum, FB_M - 1, gammatone, result), XTRACT_BAD_STATE);
    ASSERT_EQ(xtract_log_filterbank_energies(NULL, spectrum, FB_M + 1, gammatone, result), XTRACT_BAD_STATE);
    xtract_free_filterbank(mel);
    xtract_free_filterbank(gammatone);
}

UTEST(init, filterbank_holds_a_copy_of_the_gains_of_each_filter_in_turn)
{
    double gains[2][2] = {{0.5, 0.25}, {2.0, 4.0}};
    const double spectrum[2] = {1.0, 1.0};
    double result[2];
    xtract_filterbank *filterbank = xtract_init_filterbank(4, 2, gains[0]);

    ASSERT_TRUE(filterbank != NULL);
    gains[0][0] = gains[0][1] = gains[1][0] = gains[1][1] = 100.0;
    ASSERT_EQ(xtract_log_filterbank_energies(NULL, spectrum, 2, filterbank, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], log(0.75));
    ASSERT_EQ(result[1], log(6.0));
    xtract_free_filterbank(filterbank);
}

UTEST(init, filterbank_needs_an_even_transform_size_of_at_least_2_a_filter_and_its_gains)
{
    const double gains[4] = {1.0, 1.0, 1.0, 1.0};

    ASSERT_FALSE(builds(xtract_init_filterbank(0, 1, gains)));
    ASSERT_FALSE(builds(xtract_init_filterbank(-4, 1, gains)));
    ASSERT_FALSE(builds(xtract_init_filterbank(3, 1, gains)));
    ASSERT_FALSE(builds(xtract_init_filterbank(4, 0, gains)));
    ASSERT_FALSE(builds(xtract_init_filterbank(4, -1, gains)));
    ASSERT_FALSE(builds(xtract_init_filterbank(4, 1, NULL)));
    ASSERT_TRUE(builds(xtract_init_filterbank(2, 1, gains)));
    ASSERT_TRUE(builds(xtract_init_filterbank(4, 2, gains)));
}

UTEST(init, filterbank_whose_gains_would_need_more_than_size_max_bytes_is_not_built)
{
    const double gains[4] = {1.0, 1.0, 1.0, 1.0};

    ASSERT_TRUE(xtract_init_filterbank(XTRACT_MAX_LENGTH, XTRACT_MAX_LENGTH, gains) == NULL);
}

UTEST(init, free_filterbank_accepts_null)
{
    xtract_free_filterbank(NULL);
}

UTEST(init, an_object_too_large_to_allocate_is_not_built)
{
    const double gains[4] = {1.0, 1.0, 1.0, 1.0};
    const ptrdiff_t square_too_large = (ptrdiff_t)1 << 30;

    ASSERT_TRUE(xtract_context_new(XTRACT_MAX_LENGTH) == NULL);
    ASSERT_TRUE(xtract_init_filterbank(4, XTRACT_MAX_LENGTH, gains) == NULL);
    ASSERT_TRUE(xtract_init_window(XTRACT_MAX_LENGTH, XTRACT_HANN) == NULL);
    ASSERT_TRUE(xtract_init_dct(square_too_large) == NULL);
    ASSERT_TRUE(xtract_init_cqt(XTRACT_MAX_LENGTH, 44100.0, 100.0, 12, 12, 0.0) == NULL);
    ASSERT_TRUE(xtract_last_n_state_new(XTRACT_MAX_LENGTH) == NULL);
}
