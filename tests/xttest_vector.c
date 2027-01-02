/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include "xtract/xtract_scalar.h"
#include "xtract/xtract_vector.h"
#include "xtract/xtract_delta.h"
#include "xtract/libxtract.h"

#include "xttest_approx.h"
#include "xttest_util.h"

#include <float.h>
#include <limits.h>
#include <math.h>
#include <string.h>
#include <stdlib.h>

#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif

/*
 * Unit tests for LibXtract vector feature functions.
 *
 * All expected values are derived mathematically from the input data.
 */

static const double EPSILON = 1e-10;

/* ===== xtract_autocorrelation ===== */

UTEST(vector, autocorrelation_of_1_0_neg1_0)
{
    /* r[n] = (1/N) * sum_{i=0}^{N-1-n} x[i] * x[i+n]
     * r[0] = (1*1 + 0*0 + (-1)*(-1) + 0*0) / 4 = 2/4 = 0.5
     * r[1] = (1*0 + 0*(-1) + (-1)*0) / 4 = 0
     * r[2] = (1*(-1) + 0*0) / 4 = -1/4 = -0.25
     * r[3] = (1*0) / 4 = 0 */
    double result[4] = {0};
    double data[] = {1.0, 0.0, -1.0, 0.0};
    xtract_autocorrelation(NULL, data, 4, NULL, result);
    CHECK_REL(result[0], 0.5, EPSILON);
    CHECK_NEAR(result[1], 0.0, EPSILON);
    CHECK_REL(result[2], -0.25, EPSILON);
    CHECK_NEAR(result[3], 0.0, EPSILON);
}

UTEST(vector, autocorrelation_at_lag_0_equals_mean_power)
{
    /* r[0] = (1/N) * sum(x^2) */
    double result[4] = {0};
    double data[] = {3.0, -3.0, 3.0, -3.0};
    xtract_autocorrelation(NULL, data, 4, NULL, result);
    /* r[0] = (9+9+9+9)/4 = 9.0 */
    CHECK_REL(result[0], 9.0, EPSILON);
}

/* ===== xtract_autocorrelation_fft ===== */

UTEST(vector, autocorrelation_fft_does_not_write_past_result_buffer)
{
    const int N = 16;

    /* The input occupies the first half of a larger buffer with garbage in
     * the adjacent half, so any read past the input corrupts the result.
     * The result occupies the first half of a larger buffer with canary
     * values in the adjacent half, so any write past the result is caught. */
    double padded_input[2 * 16];
    double guarded_result[2 * 16];
    double reference[16];
    xtract_context *ctx = xtract_context_new(N);
    int n;

    for (n = 0; n < N; n++)
        padded_input[n] = sin(2.0 * M_PI * n / 8.0);
    for (n = N; n < 2 * N; n++)
        padded_input[n] = 1.0e6;

    for (n = 0; n < 2 * N; n++)
        guarded_result[n] = 12345.0;

    xtract_autocorrelation(NULL, padded_input, N, NULL, reference);
    xtract_autocorrelation_fft(ctx, padded_input, N, NULL, guarded_result);

    for (n = N; n < 2 * N; n++)
        ASSERT_EQ(guarded_result[n], 12345.0);
    xtract_context_delete(ctx);
}

UTEST(vector, autocorrelation_fft_matches_time_domain_regardless_of_adjacent_input)
{
    const int N = 16;

    double padded_input[2 * 16];
    double guarded_result[2 * 16];
    double reference[16];
    xtract_context *ctx = xtract_context_new(N);
    int n;

    for (n = 0; n < N; n++)
        padded_input[n] = sin(2.0 * M_PI * n / 8.0);
    for (n = N; n < 2 * N; n++)
        padded_input[n] = 1.0e6;

    for (n = 0; n < 2 * N; n++)
        guarded_result[n] = 12345.0;

    xtract_autocorrelation(NULL, padded_input, N, NULL, reference);
    xtract_autocorrelation_fft(ctx, padded_input, N, NULL, guarded_result);

    for (n = 0; n < N; n++)
        CHECK_NEAR(guarded_result[n], reference[n], 1e-9);
    xtract_context_delete(ctx);
}

/* ===== xtract_smoothed ===== */

UTEST(helper, smoothed_output_does_not_depend_on_prior_result_buffer)
{
    const int N = 8;
    double data[8] = {1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0};
    double gain = 0.5;
    double result[8];
    int n;

    /* Smoothing a constant signal must return the same constant in
     * every element regardless of what the caller's buffer held. */
    for (n = 0; n < N; n++)
        result[n] = 1.0e9;

    xtract_smoothed(NULL, data, N, &gain, result);

    for (n = 0; n < N; n++)
        CHECK_REL(result[n], 1.0, EPSILON);
}

UTEST(helper, smoothed_spreads_an_element_equally_to_both_sides)
{
    /* The weights of a gain of 0.5 are 1/3 at the element and half as much
     * at each place further from it */
    double data[7] = {0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0};
    double expected[7] = {1.0 / 24.0, 1.0 / 12.0, 1.0 / 6.0, 1.0 / 3.0, 1.0 / 6.0, 1.0 / 12.0, 1.0 / 24.0};
    double gain = 0.5;
    double result[7];
    int n;

    ASSERT_EQ(xtract_smoothed(NULL, data, 7, &gain, result), XTRACT_SUCCESS);
    for (n = 0; n < 7; n++)
        CHECK_REL(result[n], expected[n], 4.0 * DBL_EPSILON);
}

UTEST(helper, smoothed_weighs_an_element_by_its_distance_and_holds_the_ends)
{
    /* Each result from the weights themselves: (1 - gain)^k for an element
     * k places away, the first element again for every place before the
     * start and the last for every place after the end, which the sums of
     * the two geometric series give */
    double data[7] = {3.0, -1.0, 4.0, 2.0, -5.0, 0.5, 1.0};
    double gains[3] = {0.3, 0.5, 0.9};
    const double roundings_of_the_largest = 8.0 * 5.0 * DBL_EPSILON;
    double result[7];
    int g, n, k;

    for (g = 0; g < 3; g++)
    {
        const double gain = gains[g];
        const double rest = 1.0 - gain;

        ASSERT_EQ(xtract_smoothed(NULL, data, 7, &gain, result), XTRACT_SUCCESS);
        for (n = 0; n < 7; n++)
        {
            double sum = pow(rest, n + 1) * data[0] + pow(rest, 7 - n) * data[6];

            for (k = 0; k < 7; k++)
                sum += gain * pow(rest, abs(n - k)) * data[k];
            CHECK_NEAR(result[n], sum / (2.0 - gain), roundings_of_the_largest);
        }
    }
}

UTEST(helper, smoothed_of_a_reversed_vector_is_the_smoothed_vector_reversed)
{
    double data[7] = {3.0, -1.0, 4.0, 2.0, -5.0, 0.5, 1.0};
    double reversed[7];
    double result[7];
    double result_of_reversed[7];
    const double roundings_of_the_largest = 8.0 * 5.0 * DBL_EPSILON;
    double gain = 0.3;
    int n;

    for (n = 0; n < 7; n++)
        reversed[n] = data[6 - n];
    ASSERT_EQ(xtract_smoothed(NULL, data, 7, &gain, result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_smoothed(NULL, reversed, 7, &gain, result_of_reversed), XTRACT_SUCCESS);
    for (n = 0; n < 7; n++)
        CHECK_NEAR(result_of_reversed[n], result[6 - n], roundings_of_the_largest);
}

UTEST(helper, smoothed_at_gains_of_1_and_0)
{
    double data[4] = {3.0, -1.0, 4.0, 2.0};
    double result[4];
    double gain = 1.0;
    int n;

    ASSERT_EQ(xtract_smoothed(NULL, data, 4, &gain, result), XTRACT_SUCCESS);
    for (n = 0; n < 4; n++)
        ASSERT_EQ(result[n], data[n]);
    gain = 0.0;
    ASSERT_EQ(xtract_smoothed(NULL, data, 4, &gain, result), XTRACT_SUCCESS);
    for (n = 0; n < 4; n++)
        ASSERT_EQ(result[n], 2.5);
}

UTEST(helper, smoothed_in_place_matches_a_separate_result)
{
    double data[7] = {3.0, -1.0, 4.0, 2.0, -5.0, 0.5, 1.0};
    double separate[7];
    double gains[3] = {0.0, 0.3, 1.0};
    double in_place[7];
    int g, n;

    for (g = 0; g < 3; g++)
    {
        memcpy(in_place, data, sizeof(data));
        ASSERT_EQ(xtract_smoothed(NULL, data, 7, &gains[g], separate), XTRACT_SUCCESS);
        ASSERT_EQ(xtract_smoothed(NULL, in_place, 7, &gains[g], in_place), XTRACT_SUCCESS);
        for (n = 0; n < 7; n++)
            ASSERT_EQ(in_place[n], separate[n]);
    }
}

UTEST(helper, smoothed_of_one_element_is_that_element)
{
    double data[1] = {4.5};
    double result[1] = {0.0};
    double gain = 0.0;

    ASSERT_EQ(xtract_smoothed(NULL, data, 1, &gain, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 4.5);
}

UTEST(helper, smoothed_rejects_a_gain_outside_0_to_1)
{
    double data[4] = {3.0, -1.0, 4.0, 2.0};
    double result[4] = {7.0, 7.0, 7.0, 7.0};
    double gains[3] = {-0.1, 2.0, NAN};
    int g;

    for (g = 0; g < 3; g++)
        ASSERT_EQ(xtract_smoothed(NULL, data, 4, &gains[g], result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], 7.0);
}

/* ===== xtract_subbands ===== */

UTEST(vector, subbands_rejects_invalid_arguments)
{
    double data[8] = {1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0};
    double result[8] = {-1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0};
    ptrdiff_t argv[4];

    argv[0] = XTRACT_MEAN;
    argv[1] = 2;
    argv[2] = XTRACT_LINEAR_SUBBANDS;
    argv[3] = 0;

    ASSERT_EQ(xtract_subbands(NULL, data, 8, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_subbands(NULL, data, 0, argv, result), XTRACT_ARGUMENT_ERROR);

    argv[1] = 0; /* no bands */
    ASSERT_EQ(xtract_subbands(NULL, data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[1] = 9; /* more linear bands than bins */
    ASSERT_EQ(xtract_subbands(NULL, data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[1] = 2;

    argv[0] = -1;
    ASSERT_EQ(xtract_subbands(NULL, data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = XTRACT_FEATURES;
    ASSERT_EQ(xtract_subbands(NULL, data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = XTRACT_MEAN;

    argv[2] = 2; /* neither subband scale */
    ASSERT_EQ(xtract_subbands(NULL, data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[2] = XTRACT_OCTAVE_SUBBANDS;
    argv[3] = 0; /* octave bands double from the start bin, so 0 never grows */
    ASSERT_EQ(xtract_subbands(NULL, data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[2] = XTRACT_LINEAR_SUBBANDS;

    argv[3] = -1;
    ASSERT_EQ(xtract_subbands(NULL, data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[3] = 8;
    ASSERT_EQ(xtract_subbands(NULL, data, 8, argv, result), XTRACT_ARGUMENT_ERROR);

    CHECK_REL(result[0], -1.0, EPSILON);

    argv[3] = 0;
    ASSERT_EQ(xtract_subbands(NULL, data, 8, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 1.0, EPSILON);
    CHECK_REL(result[1], 1.0, EPSILON);
}

UTEST(vector, subbands_of_a_single_element_is_its_feature)
{
    const double data[1] = {3.5};
    double result[1] = {-1.0};
    const ptrdiff_t argv[4] = {XTRACT_MEAN, 1, XTRACT_LINEAR_SUBBANDS, 0};

    ASSERT_EQ(xtract_subbands(NULL, data, 1, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 3.5);
}

UTEST(vector, subbands_gives_the_highest_value_of_each_band)
{
    double data[8] = {1.0, 100.0, 1.0, 40.0, 1.0, 10.0, 100.0, 1000.0};
    double result[2] = {-1.0, -1.0};
    ptrdiff_t argv[4] = {XTRACT_HIGHEST_VALUE, 2, XTRACT_LINEAR_SUBBANDS, 0};

    ASSERT_EQ(xtract_subbands(NULL, data, 8, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 100.0);
    ASSERT_EQ(result[1], 1000.0);
}

UTEST(vector, subbands_has_no_result_and_zeroes_every_band_when_the_feature_has_none_for_one)
{
    double data[8] = {1.0, 100.0, 1.0, 40.0, NAN, NAN, NAN, NAN};
    double result[3] = {-1.0, -1.0, -1.0};
    ptrdiff_t argv[4] = {XTRACT_HIGHEST_VALUE, 2, XTRACT_LINEAR_SUBBANDS, 0};

    ASSERT_EQ(xtract_subbands(NULL, data, 8, argv, result), XTRACT_NO_RESULT);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], 0.0);
    ASSERT_EQ(result[2], -1.0);
}

UTEST(vector, subbands_whose_first_octave_band_passes_the_last_element_are_all_0)
{
    const double data[8] = {1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0};
    double result[2] = {-1.0, -1.0};
    const ptrdiff_t argv[4] = {XTRACT_SUM, 2, XTRACT_OCTAVE_SUBBANDS, 5};

    ASSERT_EQ(xtract_subbands(NULL, data, 8, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], 0.0);
}

UTEST(vector, subbands_last_band_computed_when_linear_bands_tile_exactly)
{
    const int N = 16;
    double data[16];
    double result[4] = {0};
    ptrdiff_t argv[4];
    int n;
    int i;

    for (n = 0; n < N; n++)
        data[n] = 1.0;

    argv[0] = XTRACT_MEAN;
    argv[1] = 4; /* 4 bands of 4 samples tiling N exactly */
    argv[2] = XTRACT_LINEAR_SUBBANDS;
    argv[3] = 0; /* start */

    xtract_subbands(NULL, data, N, argv, result);

    for (i = 0; i < 4; i++)
        CHECK_REL(result[i], 1.0, EPSILON);
}

UTEST(vector, subbands_final_octave_band_computed_when_it_ends_at_n)
{
    const int N = 16;
    double data[16];
    double result[3] = {0};
    ptrdiff_t argv[4];
    int n;
    int i;

    for (n = 0; n < N; n++)
        data[n] = 1.0;

    argv[0] = XTRACT_MEAN;
    argv[1] = 3; /* bands [2, 4), [4, 8), [8, 16) */
    argv[2] = XTRACT_OCTAVE_SUBBANDS;
    argv[3] = 2; /* start */

    xtract_subbands(NULL, data, N, argv, result);

    for (i = 0; i < 3; i++)
        CHECK_REL(result[i], 1.0, EPSILON);
}

UTEST(vector, subbands_refuses_a_feature_or_a_band_count_beyond_its_range)
{
    const double data[4] = {1.0, 2.0, 3.0, 4.0};
    double result[2] = {0};
    ptrdiff_t argv[4] = {XTRACT_MEAN, 2, XTRACT_LINEAR_SUBBANDS, 0};

    ASSERT_EQ(xtract_subbands(NULL, data, 4, argv, result), XTRACT_SUCCESS);
#if PTRDIFF_MAX > INT_MAX
    argv[0] = (ptrdiff_t)UINT_MAX + 1 + XTRACT_MEAN;
    ASSERT_EQ(xtract_subbands(NULL, data, 4, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = XTRACT_MEAN;
#endif
    argv[1] = XTRACT_MAX_LENGTH + 1;
    ASSERT_EQ(xtract_subbands(NULL, data, 4, argv, result), XTRACT_ARGUMENT_ERROR);
}

/* ===== xtract_spectral_subband_centroids ===== */

UTEST(vector, spectral_subband_centroids_single_partial_per_band)
{
    const int N = 16;
    const int M = N / 2;
    double data[16] = {0};
    double gains[2][8];
    xtract_filterbank *filterbank;
    double result[2] = {0};
    int n;

    data[2] = 3.0;
    data[5] = 2.0;
    for (n = 0; n < M; n++)
        data[M + n] = (n + 1) * 100.0;

    for (n = 0; n < M; n++)
    {
        gains[0][n] = n < 4 ? 1.0 : 0.0;
        gains[1][n] = n < 4 ? 0.0 : 1.0;
    }
    filterbank = xtract_init_filterbank(N, 2, gains[0]);
    ASSERT_TRUE(filterbank != NULL);

    ASSERT_EQ(xtract_spectral_subband_centroids(NULL, data, N, filterbank, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 300.0, EPSILON);
    CHECK_REL(result[1], 600.0, EPSILON);

    result[0] = -1.0;
    ASSERT_EQ(xtract_spectral_subband_centroids(NULL, data, N - 1, filterbank, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);
    xtract_free_filterbank(filterbank);
}

UTEST(vector, spectral_subband_centroids_refuse_a_coefficient_below_0_or_a_nan_and_take_any_frequency)
{
    const double outside[2] = {-0x1p-1074, NAN};
    const double gains[4] = {1.0, 0.5, 0.0, 1.0};
    xtract_filterbank *f = xtract_init_filterbank(4, 2, gains);
    int i, at;

    ASSERT_TRUE(f != NULL);
    for (at = 0; at < 2; at++)
        for (i = 0; i < 2; i++)
        {
            double data[6] = {1.0, 3.0, 100.0, 200.0, 0.0, 0.0};
            double result[2] = {-7.5, -7.5};

            data[at] = outside[i];
            ASSERT_EQ(xtract_spectral_subband_centroids(NULL, data, 4, f, result), XTRACT_ARGUMENT_ERROR);
            ASSERT_EQ(xtract_spectral_subband_centroids(NULL, data, 6, f, result), XTRACT_ARGUMENT_ERROR);
            ASSERT_EQ(result[0], -7.5);
            ASSERT_EQ(result[1], -7.5);
            data[at] = -0.0;
            data[2 + at] = -100.0;
            ASSERT_EQ(xtract_spectral_subband_centroids(NULL, data, 4, f, result), XTRACT_SUCCESS);
        }
    xtract_free_filterbank(f);
}

UTEST(vector, spectral_subband_centroids_mark_a_filter_that_passes_no_amplitude_empty)
{
    /* The first filter passes bin 0 alone, the second no bin, and the third
     * bin 1 alone, which has no amplitude */
    const double gains[6] = {1.0, 0.0, 0.0, 0.0, 0.0, 1.0};
    const double data[4] = {2.0, 0.0, 100.0, 200.0};
    double result[4] = {-7.5, -7.5, -7.5, -7.5};
    xtract_filterbank *f = xtract_init_filterbank(4, 3, gains);

    ASSERT_TRUE(f != NULL);
    ASSERT_EQ(xtract_spectral_subband_centroids(NULL, data, 4, f, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 100.0);
    ASSERT_EQ(result[1], XTRACT_EMPTY_FREQUENCY);
    ASSERT_EQ(result[2], XTRACT_EMPTY_FREQUENCY);
    ASSERT_EQ(result[3], -7.5);
    xtract_free_filterbank(f);
}

UTEST(vector, spectral_subband_centroids_have_no_result_when_no_filter_passes_an_amplitude)
{
    const double gains[6] = {1.0, 0.0, 0.0, 0.0, 0.0, 1.0};
    const double silent[4] = {0.0, 0.0, 100.0, 200.0};
    const double no_gain[4] = {0.0, 0.0, 0.0, 0.0};
    double data[4] = {3.0, 5.0, 100.0, 200.0};
    double result[4] = {-7.5, -7.5, -7.5, -7.5};
    xtract_filterbank *f = xtract_init_filterbank(4, 3, gains);
    xtract_filterbank *closed = xtract_init_filterbank(4, 2, no_gain);
    int n;

    ASSERT_TRUE(f != NULL);
    ASSERT_TRUE(closed != NULL);
    ASSERT_EQ(xtract_spectral_subband_centroids(NULL, silent, 4, f, result), XTRACT_NO_RESULT);
    for (n = 0; n < 3; n++)
        ASSERT_EQ(result[n], XTRACT_EMPTY_FREQUENCY);
    ASSERT_EQ(result[3], -7.5);

    result[0] = result[1] = -7.5;
    ASSERT_EQ(xtract_spectral_subband_centroids(NULL, data, 4, closed, result), XTRACT_NO_RESULT);
    ASSERT_EQ(result[0], XTRACT_EMPTY_FREQUENCY);
    ASSERT_EQ(result[1], XTRACT_EMPTY_FREQUENCY);
    xtract_free_filterbank(closed);
    xtract_free_filterbank(f);
}

/* ===== xtract_lpcc ===== */

UTEST(vector, lpcc_rejects_fewer_than_two_coefficients)
{
    double lpc[2] = {1.0, 0.5};
    double result[4] = {-1.0, -1.0, -1.0, -1.0};
    ptrdiff_t cep_length = 3;

    ASSERT_EQ(xtract_lpcc(NULL, lpc, 1, &cep_length, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_lpcc(NULL, lpc, 0, &cep_length, result), XTRACT_ARGUMENT_ERROR);
    CHECK_REL(result[0], -1.0, EPSILON);
    ASSERT_EQ(xtract_lpcc(NULL, lpc, 2, &cep_length, result), XTRACT_SUCCESS);
}

UTEST(vector, lpcc_rejects_a_cepstrum_length_out_of_range)
{
    double lpc[3] = {0.0, 0.5, 0.25};
    double result[4] = {0};
    ptrdiff_t cep_length = 0;

    ASSERT_EQ(xtract_lpcc(NULL, lpc, 3, &cep_length, result), XTRACT_ARGUMENT_ERROR);
    cep_length = XTRACT_MAX_LENGTH + 1;
    ASSERT_EQ(xtract_lpcc(NULL, lpc, 3, &cep_length, result), XTRACT_ARGUMENT_ERROR);
}

UTEST(vector, lpcc_computes_cepstral_recursion_for_int_argv)
{
    /* data[0] is unused (the recursion starts at data[1]):
     * c[1] = -a[1] = -0.5
     * c[2] = -a[2] - (1 * c[1] * a[1]) / 2 = -0.25 + 0.125 = -0.125 */
    double lpc[3] = {0.0, 0.5, 0.25};
    double result[2] = {0};
    ptrdiff_t cep_length = 2;

    ASSERT_EQ(xtract_lpcc(NULL, lpc, 3, &cep_length, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], -0.5, EPSILON);
    CHECK_REL(result[1], -0.125, EPSILON);
}

UTEST(vector, lpcc_of_lpc_is_the_cepstrum_of_the_all_pole_model)
{
    /* The autocorrelation of x[n] = 1.2 x[n-1] - 0.5 x[n-2] + e[n], scaled
     * to r[0] = 1, has the model 1 / (1 - 1.2 z^-1 + 0.5 z^-2), whose
     * cepstrum begins 1.2, 0.22, -0.024 */
    double autocorr[3] = {1.0, 0.8, 0.46};
    double lpc_result[4];
    double lpc[3];
    double result[3];
    ptrdiff_t cep_length = 3;

    ASSERT_EQ(xtract_lpc(NULL, autocorr, 3, NULL, lpc_result), XTRACT_SUCCESS);
    lpc[0] = 1.0;
    lpc[1] = lpc_result[2];
    lpc[2] = lpc_result[3];
    ASSERT_EQ(xtract_lpcc(NULL, lpc, 3, &cep_length, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 1.2, 1e-12);
    CHECK_REL(result[1], 0.22, 1e-12);
    CHECK_REL(result[2], -0.024, 1e-12);
}

UTEST(vector, lpcc_rejects_a_null_argv)
{
    double lpc[3] = {0.0, 0.5, 0.25};
    double result[2] = {-1.0, -1.0};

    ASSERT_EQ(xtract_lpcc(NULL, lpc, 3, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);
    ASSERT_EQ(result[1], -1.0);
}

UTEST(vector, lpcc_cepstrum_order_macro_rounds_three_halves_p)
{
    /* XTRACT_LPCC_CEPSTRUM_ORDER rounds (3/2)p and keeps Q > p. */
    ASSERT_EQ(XTRACT_LPCC_CEPSTRUM_ORDER(1), 2);
    ASSERT_EQ(XTRACT_LPCC_CEPSTRUM_ORDER(2), 3);
    ASSERT_EQ(XTRACT_LPCC_CEPSTRUM_ORDER(4), 6);
    ASSERT_EQ(XTRACT_LPCC_CEPSTRUM_ORDER(10), 15);
}

UTEST(vector, lpcc_extrapolates_past_the_lpc_order_by_the_rabiner_juang_recursion)
{
    /* Three LPC coefficients and a six-term cepstrum. The first three terms
     * follow c[n] = -a[n] - (1/n) sum_{k=1}^{n-1} k c[k] a[n-k]; the rest
     * have no a[n] and sum only over the last p terms. Both are recomputed
     * here from the coefficients. */
    const int p = 3, q = 6;
    double lpc[4] = {1.0, 0.5, -0.25, 0.125};
    double expected[6];
    double result[6];
    ptrdiff_t cep_length = q;
    int n, k;

    for (n = 1; n <= q; n++)
    {
        double sum = 0.0;

        for (k = (n <= p) ? 1 : n - p; k < n; k++)
            sum += k * expected[k - 1] * lpc[n - k];
        expected[n - 1] = -(n <= p ? lpc[n] : 0.0) - sum / n;
    }

    ASSERT_EQ(xtract_lpcc(NULL, lpc, p + 1, &cep_length, result), XTRACT_SUCCESS);
    for (n = 0; n < q; n++)
        CHECK_REL(result[n], expected[n], 1e-12);
}

UTEST(vector, lpcc_shorter_than_the_order_stops_at_the_requested_length)
{
    double lpc[4] = {1.0, 0.5, -0.25, 0.125};
    double result[3] = {-1.0, -1.0, -1.0};
    ptrdiff_t cep_length = 2;

    ASSERT_EQ(xtract_lpcc(NULL, lpc, 4, &cep_length, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], -0.5, 1e-12);
    CHECK_REL(result[1], 0.25 + 0.5 * 0.5 / 2.0, 1e-12);
    ASSERT_EQ(result[2], -1.0);
}

UTEST(vector, lpc_and_lpcc_give_the_same_result_whatever_the_result_array_held)
{
    /* The Levinson-Durbin recursion and the cepstral recursion of Atal,
     * worked in exact fractions */
    const double autocorrelation[4] = {1.0, 0.5, 0.2, 0.1};
    const double lpc[6] = {-1.0 / 2, 1.0 / 15, -1.0 / 28, -15.0 / 28, 3.0 / 35, -1.0 / 28};
    const double coefficients[4] = {1.0, 0.5, -0.25, 0.125};
    const double lpcc[8] = {-1.0 / 2, 3.0 / 8, -7.0 / 24, 11.0 / 64, -21.0 / 160, 13.0 / 128, -71.0 / 896, 131.0 / 2048};
    const ptrdiff_t cep_length = 8;
    double zeroed[8], filled[8];
    int n;

    for (n = 0; n < 8; n++)
    {
        zeroed[n] = 0.0;
        filled[n] = NAN;
    }
    ASSERT_EQ(xtract_lpc(NULL, autocorrelation, 4, NULL, zeroed), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_lpc(NULL, autocorrelation, 4, NULL, filled), XTRACT_SUCCESS);
    for (n = 0; n < 6; n++)
    {
        ASSERT_EQ(filled[n], zeroed[n]);
        CHECK_REL(zeroed[n], lpc[n], 1e-14);
    }

    for (n = 0; n < 8; n++)
    {
        zeroed[n] = 0.0;
        filled[n] = NAN;
    }
    ASSERT_EQ(xtract_lpcc(NULL, coefficients, 4, &cep_length, zeroed), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_lpcc(NULL, coefficients, 4, &cep_length, filled), XTRACT_SUCCESS);
    for (n = 0; n < 8; n++)
    {
        ASSERT_EQ(filled[n], zeroed[n]);
        CHECK_REL(zeroed[n], lpcc[n], 1e-14);
    }
}

/* ===== xtract_harmonic_spectrum ===== */

#define HS_M 16
#define HS_N (2 * HS_M)
static const double HS_Q = 10.0;

/* A spectrum of HS_M bins HS_Q Hz apart with the given coefficients */
static void hs_spectrum(const double *amps, double *data)
{
    int n;

    for (n = 0; n < HS_M; n++)
    {
        data[n] = amps[n];
        data[HS_M + n] = n * HS_Q;
    }
}

static void hs_fill(double *result)
{
    int n;

    for (n = 0; n < HS_N; n++)
        result[n] = 999.0;
}

static int hs_elements(const double *result)
{
    int n, count = 0;

    for (n = 0; n < HS_M; n++)
    {
        if (result[HS_M + n] != XTRACT_EMPTY_FREQUENCY)
            count++;
    }

    return count;
}

UTEST(vector, harmonic_spectrum_gives_each_harmonic_of_a_spectrum_one_element)
{
    /* f0 = 40 Hz, 4 bins. Harmonics 1 and 2 are local maxima at bins 4 and
     * 8 with equal neighbours, so they keep their bin values. Harmonic 3
     * has no local maximum and takes bin 12, the nearest to 120 Hz.
     * Harmonic 4 is at 160 Hz, beyond the last bin at 150 Hz. */
    const double amps[HS_M] = {0.9, 0.3, 0.1, 0.2, 1.0, 0.2, 0.1, 0.1,
                               0.5, 0.1, 0.05, 0.04, 0.03, 0.02, 0.01, 0.005};
    double data[HS_N], result[HS_N];
    double argv[2] = {40.0, 0.2};

    hs_spectrum(amps, data);
    hs_fill(result);

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, HS_N, argv, result), XTRACT_SUCCESS);

    ASSERT_EQ(hs_elements(result), 3);
    ASSERT_EQ(result[4], 1.0);
    ASSERT_EQ(result[HS_M + 4], 40.0);
    ASSERT_EQ(result[8], 0.5);
    ASSERT_EQ(result[HS_M + 8], 80.0);
    ASSERT_EQ(result[12], 0.03);
    ASSERT_EQ(result[HS_M + 12], 120.0);
}

UTEST(vector, harmonic_spectrum_gives_a_local_maximum_the_amplitude_and_frequency_of_xtract_peak_spectrum)
{
    const double amps[HS_M] = {0.9, 0.3, 0.1, 0.2, 1.0, 0.6, 0.1, 0.1,
                               0.5, 0.1, 0.05, 0.04, 0.03, 0.02, 0.01, 0.005};
    double data[HS_N], result[HS_N], peaks[HS_N];
    double argv[2] = {40.0, 0.2};
    double peak_argv[2] = {10.0, 0.0};

    hs_spectrum(amps, data);
    hs_fill(result);

    ASSERT_EQ(xtract_peak_spectrum(NULL, amps, HS_M, peak_argv, peaks), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, HS_N, argv, result), XTRACT_SUCCESS);

    ASSERT_GT(result[4], 1.0);
    ASSERT_GT(result[HS_M + 4], 40.0);
    ASSERT_LT(result[HS_M + 4], 45.0);
    CHECK_REL(result[4], peaks[4], EPSILON);
    CHECK_REL(result[HS_M + 4], peaks[HS_M + 4], EPSILON);
}

UTEST(vector, harmonic_spectrum_takes_a_local_maximum_below_the_harmonic_towards_the_larger_neighbour)
{
    /* The local maximum at bin 4 has the larger neighbour below it, so the
     * frequency moves down from 40 Hz by a fraction of the bin spacing. */
    const double amps[HS_M] = {0.9, 0.3, 0.1, 0.6, 1.0, 0.2, 0.1, 0.1,
                               0.5, 0.1, 0.05, 0.04, 0.03, 0.02, 0.01, 0.005};
    double data[HS_N], result[HS_N], peaks[HS_N];
    double argv[2] = {40.0, 0.2};
    double peak_argv[2] = {10.0, 0.0};

    hs_spectrum(amps, data);
    hs_fill(result);

    ASSERT_EQ(xtract_peak_spectrum(NULL, amps, HS_M, peak_argv, peaks), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, HS_N, argv, result), XTRACT_SUCCESS);

    ASSERT_LT(result[HS_M + 4], 40.0);
    ASSERT_GT(result[HS_M + 4], 35.0);
    CHECK_REL(result[4], peaks[4], EPSILON);
    CHECK_REL(result[HS_M + 4], peaks[HS_M + 4], EPSILON);
}

UTEST(vector, harmonic_spectrum_measures_the_frequency_of_a_local_maximum_in_the_spacing_of_its_own_elements)
{
    /* Bins at 0, 10, 20, 40 and 80 Hz. The logs of the neighbours of the
     * local maximum at 40 Hz are ln 4 and ln 2 below its own, so it leans
     * towards 80 Hz, 40 Hz away, by a sixth of that spacing. */
    double data[10] = {0.0, 0.0, 0.25, 1.0, 0.5, 0.0, 10.0, 20.0, 40.0, 80.0};
    double result[10];
    double argv[2] = {40.0, 0.5};

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 10, argv, result), XTRACT_SUCCESS);

    CHECK_REL(result[5 + 3], 40.0 + 40.0 / 6.0, EPSILON);
    CHECK_REL(result[3], 161.0 / 160.0, EPSILON);
    ASSERT_EQ(result[4], 0.5);
    ASSERT_EQ(result[5 + 4], 80.0);
}

UTEST(vector, harmonic_spectrum_measures_a_local_maximum_that_leans_down_in_the_spacing_below_it)
{
    /* Bins at 0, 10, 20, 40 and 80 Hz. The local maximum at 40 Hz leans
     * towards 20 Hz, 20 Hz away, by a sixth of that spacing. */
    double data[10] = {0.0, 0.0, 0.5, 1.0, 0.25, 0.0, 10.0, 20.0, 40.0, 80.0};
    double result[10];
    double argv[2] = {40.0, 0.5};

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 10, argv, result), XTRACT_SUCCESS);

    CHECK_REL(result[5 + 3], 40.0 - 20.0 / 6.0, EPSILON);
    CHECK_REL(result[3], 161.0 / 160.0, EPSILON);
}

UTEST(vector, harmonic_spectrum_counts_a_coefficient_as_no_less_than_dbl_epsilon_of_the_largest_coefficient)
{
    /* The empty element below the local maximum at 110 Hz counts as
     * DBL_EPSILON of the largest coefficient, 1. The first frequency, 100,
     * is above every coefficient and is not one of them. */
    const double data[8] = {0.0, 1.0, 0.5, 0.0, 100.0, 110.0, 120.0, 130.0};
    const double argv[2] = {110.0, 0.2};
    const double log_below = log(DBL_EPSILON), log_above = log(0.5);
    double result[8];

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 8, argv, result), XTRACT_SUCCESS);

    CHECK_REL(result[4 + 1], 110.0 + 10.0 * .5 * (log_below - log_above) / (log_below + log_above), EPSILON);
}

UTEST(vector, harmonic_spectrum_prefers_a_local_maximum_to_a_larger_element_that_is_not_one)
{
    /* f0 = 40 Hz with a threshold of 0.5: bins 2 to 5 are nearest to
     * harmonic 1. Bin 2 is the largest of them and lies on the slope of
     * the element below it; bin 4 is the only local maximum. */
    const double amps[HS_M] = {2.0, 1.5, 0.9, 0.3, 0.5, 0.2, 0.1, 0.09,
                               0.08, 0.07, 0.06, 0.05, 0.04, 0.03, 0.02, 0.01};
    double data[HS_N], result[HS_N];
    double argv[2] = {40.0, 0.5};

    hs_spectrum(amps, data);
    hs_fill(result);

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, HS_N, argv, result), XTRACT_SUCCESS);

    ASSERT_EQ(result[2], 0.0);
    ASSERT_EQ(result[HS_M + 2], XTRACT_EMPTY_FREQUENCY);
    ASSERT_GT(result[4], 0.5);
    ASSERT_EQ(result[8], 0.08);
    ASSERT_EQ(result[12], 0.04);
    ASSERT_EQ(hs_elements(result), 3);
}

UTEST(vector, harmonic_spectrum_takes_the_largest_local_maximum_within_the_threshold)
{
    /* Bins 3 and 5 are both local maxima within 0.5 of harmonic 1. */
    const double sizes[3][2] = {{0.6, 0.8}, {0.8, 0.6}, {0.7, 0.7}};
    const int kept[3] = {5, 3, 3};
    double amps[HS_M] = {0.0, 0.05, 0.1, 0.0, 0.2, 0.0, 0.1, 0.09,
                         0.08, 0.07, 0.06, 0.05, 0.04, 0.03, 0.02, 0.01};
    double data[HS_N], result[HS_N];
    double argv[2] = {40.0, 0.5};
    int i;

    for (i = 0; i < 3; i++)
    {
        amps[3] = sizes[i][0];
        amps[5] = sizes[i][1];
        hs_spectrum(amps, data);
        hs_fill(result);

        ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, HS_N, argv, result), XTRACT_SUCCESS);

        ASSERT_GT(result[kept[i]], 0.0);
        ASSERT_EQ(result[8 - kept[i]], 0.0);
        ASSERT_EQ(result[HS_M + 8 - kept[i]], XTRACT_EMPTY_FREQUENCY);
        ASSERT_EQ(hs_elements(result), 3);
    }
}

UTEST(vector, harmonic_spectrum_ranks_local_maxima_by_the_amplitude_of_their_peaks)
{
    /* Bins 3 and 5 are local maxima within 0.5 of harmonic 1. Bin 3 holds
     * the larger coefficient, 1. The peak at bin 5 lies between bins 5 and
     * 6 and its amplitude is 0.99 + 0.25 * 0.98 * 0.49 = 1.11005. The empty
     * bin 4 counts as DBL_EPSILON of the largest coefficient. */
    const double log_below = log(DBL_EPSILON) - log(0.99), log_above = log(0.98) - log(0.99);
    double amps[HS_M] = {0.0};
    double data[HS_N], result[HS_N];
    double argv[2] = {40.0, 0.5};

    amps[3] = 1.0;
    amps[5] = 0.99;
    amps[6] = 0.98;
    hs_spectrum(amps, data);
    hs_fill(result);

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, HS_N, argv, result), XTRACT_SUCCESS);

    ASSERT_EQ(result[3], 0.0);
    ASSERT_EQ(result[HS_M + 3], XTRACT_EMPTY_FREQUENCY);
    CHECK_REL(result[5], 1.11005, EPSILON);
    CHECK_REL(result[HS_M + 5], 50.0 + 10.0 * .5 * (log_below - log_above) / (log_below + log_above), EPSILON);
}

UTEST(vector, harmonic_spectrum_gives_no_element_to_a_local_maximum_of_a_harmonic_beyond_the_elements)
{
    /* The last bin is at 150 Hz. Bin 14, 140 Hz, is a local maximum
     * within 0.5 of harmonic 4, which is at 160 Hz, more than half a bin
     * beyond the last. Harmonics 1 to 3 take bins 4, 8 and 12. */
    double amps[HS_M] = {0.0};
    double data[HS_N], result[HS_N];
    double argv[2] = {40.0, 0.5};

    amps[14] = 1.0;
    hs_spectrum(amps, data);
    hs_fill(result);

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, HS_N, argv, result), XTRACT_SUCCESS);

    ASSERT_EQ(hs_elements(result), 3);
    ASSERT_EQ(result[14], 0.0);
    ASSERT_EQ(result[HS_M + 14], XTRACT_EMPTY_FREQUENCY);
    ASSERT_EQ(result[12], 0.0);
    ASSERT_EQ(result[HS_M + 12], 120.0);
}

UTEST(vector, harmonic_spectrum_measures_a_local_maximum_of_coefficients_near_the_largest_double)
{
    /* Twice the middle coefficient is beyond DBL_MAX. The peak is a sixth
     * of a bin above 20 Hz with an amplitude of 161/160 of 1e308. */
    double data[10] = {0.0, 2.5e307, 1e308, 5e307, 0.0, 0.0, 10.0, 20.0, 30.0, 40.0};
    double result[10];
    double argv[2] = {20.0, 0.2};

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 10, argv, result), XTRACT_SUCCESS);

    CHECK_REL(result[5 + 2], 20.0 + 10.0 / 6.0, EPSILON);
    CHECK_REL(result[2], 1e308 * (161.0 / 160.0), EPSILON);
}

UTEST(vector, harmonic_spectrum_passes_over_a_local_maximum_outside_the_threshold)
{
    /* The local maximum at bin 6, 60 Hz, is 0.5 of the fundamental from
     * harmonic 2 and the threshold is 0.2, so harmonic 2 takes bin 8, the
     * nearest to 80 Hz. */
    const double amps[HS_M] = {0.9, 0.3, 0.1, 0.2, 1.0, 0.2, 0.8, 0.3,
                               0.25, 0.2, 0.05, 0.04, 0.03, 0.02, 0.01, 0.005};
    double data[HS_N], result[HS_N];
    double argv[2] = {40.0, 0.2};

    hs_spectrum(amps, data);
    hs_fill(result);

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, HS_N, argv, result), XTRACT_SUCCESS);

    ASSERT_EQ(result[6], 0.0);
    ASSERT_EQ(result[HS_M + 6], XTRACT_EMPTY_FREQUENCY);
    ASSERT_EQ(result[8], 0.25);
    ASSERT_EQ(result[HS_M + 8], 80.0);
}

UTEST(vector, harmonic_spectrum_keeps_a_local_maximum_exactly_at_the_threshold)
{
    /* Bin 5, 50 Hz, is 0.25 of the fundamental above harmonic 1. */
    const double amps[HS_M] = {0.9, 0.3, 0.1, 0.1, 0.2, 1.0, 0.1, 0.1,
                               0.09, 0.08, 0.05, 0.04, 0.03, 0.02, 0.01, 0.005};
    double data[HS_N], result[HS_N];
    double argv[2] = {40.0, 0.25};

    hs_spectrum(amps, data);
    hs_fill(result);

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, HS_N, argv, result), XTRACT_SUCCESS);

    ASSERT_GT(result[5], 0.0);
    ASSERT_EQ(result[4], 0.0);
}

UTEST(vector, harmonic_spectrum_takes_the_nearest_element_when_the_threshold_is_narrower_than_the_bins)
{
    /* f0 = 43 Hz with a threshold of 0.01: no bin is within 0.43 Hz of 43,
     * 86 or 129 Hz, and the coefficients only fall, so each harmonic takes
     * the bin nearest to it: 40, 90 and 130 Hz. */
    double amps[HS_M], data[HS_N], result[HS_N];
    double argv[2] = {43.0, 0.01};
    int n;

    for (n = 0; n < HS_M; n++)
        amps[n] = 1.0 / (n + 1);
    hs_spectrum(amps, data);
    hs_fill(result);

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, HS_N, argv, result), XTRACT_SUCCESS);

    ASSERT_EQ(hs_elements(result), 3);
    ASSERT_EQ(result[4], amps[4]);
    ASSERT_EQ(result[HS_M + 4], 40.0);
    ASSERT_EQ(result[9], amps[9]);
    ASSERT_EQ(result[HS_M + 9], 90.0);
    ASSERT_EQ(result[13], amps[13]);
    ASSERT_EQ(result[HS_M + 13], 130.0);
}

UTEST(vector, harmonic_spectrum_of_two_elements_gives_each_the_harmonic_within_half_their_spacing)
{
    /* f0 = 98 Hz: harmonics 1 and 2 are 2 and 4 Hz from the elements at 100
     * and 200 Hz, within half the 100 Hz between them */
    const double data[4] = {1.0, 0.5, 100.0, 200.0};
    const double argv[2] = {98.0, 0.01};
    double result[4] = {-1.0, -1.0, -1.0, -1.0};

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 4, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 1.0);
    ASSERT_EQ(result[1], 0.5);
    ASSERT_EQ(result[2], 100.0);
    ASSERT_EQ(result[3], 200.0);
}

UTEST(vector, harmonic_spectrum_takes_the_lower_of_two_elements_equally_near_a_harmonic)
{
    /* f0 = 45 Hz: 40 and 50 Hz are both 5 Hz from harmonic 1. */
    double amps[HS_M], data[HS_N], result[HS_N];
    double argv[2] = {45.0, 0.01};
    int n;

    for (n = 0; n < HS_M; n++)
        amps[n] = 1.0 / (n + 1);
    hs_spectrum(amps, data);
    hs_fill(result);

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, HS_N, argv, result), XTRACT_SUCCESS);

    ASSERT_EQ(result[4], amps[4]);
    ASSERT_EQ(result[5], 0.0);
}

UTEST(vector, harmonic_spectrum_gives_a_harmonic_that_measures_0_an_element_the_tristimulus_counts)
{
    /* Harmonics 1 and 3 fall on bins that hold 0. The second tristimulus
     * is 1 only when harmonic 1 is counted. */
    double amps[HS_M] = {0.0};
    double data[HS_N], result[HS_N];
    double argv[2] = {40.0, 0.2};
    double share = -1.0;

    amps[8] = 0.5;
    hs_spectrum(amps, data);
    hs_fill(result);

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, HS_N, argv, result), XTRACT_SUCCESS);

    ASSERT_EQ(result[4], 0.0);
    ASSERT_EQ(result[HS_M + 4], 40.0);
    ASSERT_EQ(result[8], 0.5);
    ASSERT_EQ(result[12], 0.0);
    ASSERT_EQ(result[HS_M + 12], 120.0);
    ASSERT_EQ(hs_elements(result), 3);

    ASSERT_EQ(xtract_tristimulus_2(NULL, result, HS_N, NULL, &share), XTRACT_SUCCESS);
    ASSERT_EQ(share, 1.0);
}

UTEST(vector, harmonic_spectrum_never_gives_the_element_at_0_hz_to_a_harmonic)
{
    /* f0 = 10 Hz, one bin: bins 1 to 15 are harmonics 1 to 15. */
    double amps[HS_M], data[HS_N], result[HS_N];
    double argv[2] = {10.0, 0.2};
    int n;

    for (n = 0; n < HS_M; n++)
        amps[n] = 5.0 / (n + 1);
    hs_spectrum(amps, data);
    hs_fill(result);

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, HS_N, argv, result), XTRACT_SUCCESS);

    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[HS_M], XTRACT_EMPTY_FREQUENCY);
    for (n = 1; n < HS_M; n++)
    {
        ASSERT_EQ(result[n], amps[n]);
        ASSERT_EQ(result[HS_M + n], n * HS_Q);
    }
}

UTEST(vector, harmonic_spectrum_gives_no_result_when_a_harmonic_below_the_highest_has_no_element)
{
    /* At 4 Hz the first bin above 0 Hz is nearest to harmonic 3. At 8 Hz
     * bin 1 is nearest to harmonic 1 and bin 2 to harmonic 3. */
    const double fundamentals[2] = {4.0, 8.0};
    double amps[HS_M], data[HS_N], result[HS_N];
    double argv[2] = {0.0, 0.2};
    int n, i;

    for (n = 0; n < HS_M; n++)
        amps[n] = 1.0 / (n + 1);
    hs_spectrum(amps, data);

    for (i = 0; i < 2; i++)
    {
        argv[0] = fundamentals[i];
        hs_fill(result);

        ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, HS_N, argv, result), XTRACT_NO_RESULT);
        ASSERT_EQ(hs_elements(result), 0);
        for (n = 0; n < HS_M; n++)
            ASSERT_EQ(result[n], 0.0);
    }
}

UTEST(vector, harmonic_spectrum_gives_no_result_when_no_harmonic_lies_among_the_elements)
{
    /* The last bin is at 150 Hz. At 400 Hz every bin is nearest to
     * harmonic 0. At 158 Hz the last bin is nearest to harmonic 1 and
     * more than half a bin from it. */
    const double fundamentals[2] = {400.0, 158.0};
    double amps[HS_M], data[HS_N], result[HS_N];
    double argv[2] = {0.0, 0.2};
    int n, i;

    for (n = 0; n < HS_M; n++)
        amps[n] = 1.0 / (n + 1);
    hs_spectrum(amps, data);

    for (i = 0; i < 2; i++)
    {
        argv[0] = fundamentals[i];
        hs_fill(result);

        ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, HS_N, argv, result), XTRACT_NO_RESULT);
        ASSERT_EQ(hs_elements(result), 0);
        for (n = 0; n < HS_M; n++)
            ASSERT_EQ(result[n], 0.0);
    }
}

UTEST(vector, harmonic_spectrum_gives_the_highest_harmonic_an_element_half_a_bin_beyond_the_last)
{
    /* The last bin is at 150 Hz and the spacing is 10 Hz. A fundamental of
     * 155 Hz is half a bin above it and one of 156 Hz is further. */
    double amps[HS_M], data[HS_N], result[HS_N];
    double argv[2] = {155.0, 0.0};
    int n;

    for (n = 0; n < HS_M; n++)
        amps[n] = 1.0 / (n + 1);
    hs_spectrum(amps, data);
    hs_fill(result);

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, HS_N, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(hs_elements(result), 1);
    ASSERT_EQ(result[15], amps[15]);
    ASSERT_EQ(result[HS_M + 15], 150.0);

    argv[0] = 156.0;
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, HS_N, argv, result), XTRACT_NO_RESULT);
}

UTEST(vector, harmonic_spectrum_takes_a_spectrum_that_starts_above_0_hz)
{
    /* Bins at 100, 110 and 120 Hz and a fundamental of 104 Hz: the first
     * element is the nearest to harmonic 1, 4 Hz above it. With one of
     * 94 Hz it is 6 Hz below harmonic 1, more than half the spacing. */
    double data[6] = {0.3, 0.2, 0.1, 100.0, 110.0, 120.0};
    double result[6];
    double argv[2] = {104.0, 0.0};

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 6, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 0.3);
    ASSERT_EQ(result[3], 100.0);
    ASSERT_EQ(result[1], 0.0);
    ASSERT_EQ(result[2], 0.0);

    argv[0] = 94.0;
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 6, argv, result), XTRACT_NO_RESULT);
}

UTEST(vector, harmonic_spectrum_gives_no_result_when_a_harmonic_below_the_highest_does_not_lie_among_the_elements)
{
    /* Bins at 100, 110 and 120 Hz and a fundamental of 70 Hz: the first
     * element is the only one nearest to harmonic 1, 30 Hz above it, and
     * the other two are nearest to harmonic 2 */
    double data[6] = {0.3, 0.2, 0.1, 100.0, 110.0, 120.0};
    double result[6] = {9.0, 9.0, 9.0, 9.0, 9.0, 9.0};
    double argv[2] = {70.0, 0.0};
    int n;

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 6, argv, result), XTRACT_NO_RESULT);
    for (n = 0; n < 3; n++)
    {
        ASSERT_EQ(result[n], 0.0);
        ASSERT_EQ(result[3 + n], XTRACT_EMPTY_FREQUENCY);
    }
}

UTEST(vector, harmonic_spectrum_gives_no_result_and_empties_the_harmonics_it_wrote_before_a_gap)
{
    /* Harmonics 1 and 2 each have an element, and the next element is at
     * harmonic 4 */
    double data[6] = {0.3, 0.2, 0.1, 100.0, 200.0, 400.0};
    double result[6] = {9.0, 9.0, 9.0, 9.0, 9.0, 9.0};
    double argv[2] = {100.0, 0.2};
    int n;

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 6, argv, result), XTRACT_NO_RESULT);
    for (n = 0; n < 3; n++)
    {
        ASSERT_EQ(result[n], 0.0);
        ASSERT_EQ(result[3 + n], XTRACT_EMPTY_FREQUENCY);
    }
}

UTEST(vector, harmonic_spectrum_of_one_element_takes_it_only_at_its_own_frequency)
{
    double data[2] = {0.7, 100.0};
    double result[2] = {999.0, 999.0};
    double argv[2] = {100.0, 0.5};

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 2, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 0.7);
    ASSERT_EQ(result[1], 100.0);

    argv[0] = 101.0;
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 2, argv, result), XTRACT_NO_RESULT);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], XTRACT_EMPTY_FREQUENCY);
}

UTEST(vector, harmonic_spectrum_zero_fundamental_yields_no_result_and_empty_elements)
{
    double amps[HS_M], data[HS_N], result[HS_N];
    double argv[2] = {0.0, 0.25};
    int n;

    for (n = 0; n < HS_M; n++)
        amps[n] = 1.0 / (n + 1);
    hs_spectrum(amps, data);
    hs_fill(result);

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, HS_N, argv, result), XTRACT_NO_RESULT);

    ASSERT_EQ(hs_elements(result), 0);
    for (n = 0; n < HS_M; n++)
        ASSERT_EQ(result[n], 0.0);
}

UTEST(vector, harmonic_spectrum_refuses_a_coefficient_below_0_or_a_nan_and_leaves_the_result)
{
    const double outside[2] = {-0x1p-1074, NAN};
    double argv[2] = {100.0, 0.2};
    int i, at, n;

    for (at = 0; at < 3; at++)
        for (i = 0; i < 2; i++)
        {
            double data[6] = {0.5, 1.0, 0.5, 100.0, 200.0, 300.0};
            double result[6] = {999.0, 999.0, 999.0, 999.0, 999.0, 999.0};

            data[at] = outside[i];
            ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 6, argv, result), XTRACT_ARGUMENT_ERROR);
            for (n = 0; n < 6; n++)
                ASSERT_EQ(result[n], 999.0);
            data[at] = -0.0;
            ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 6, argv, result), XTRACT_SUCCESS);
            ASSERT_EQ(result[at], 0.0);
            ASSERT_EQ(result[3 + at], 100.0 * (at + 1));
        }
}

UTEST(vector, harmonic_spectrum_rejects_frequencies_that_do_not_ascend_from_0_or_more)
{
    double equal[6] = {0.5, 0.5, 0.5, 100.0, 100.0, 200.0};
    double descending[6] = {0.5, 0.5, 0.5, 100.0, 300.0, 200.0};
    double negative[6] = {0.5, 0.5, 0.5, -1.0, 100.0, 200.0};
    double not_a_number[6] = {0.5, 0.5, 0.5, 0.0, NAN, 200.0};
    double not_a_number_first[6] = {0.5, 0.5, 0.5, NAN, 100.0, 200.0};
    double infinite[6] = {0.5, 0.5, 0.5, 0.0, 100.0, INFINITY};
    double result[6] = {999.0, 999.0, 999.0, 999.0, 999.0, 999.0};
    double argv[2] = {100.0, 0.2};

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, equal, 6, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, descending, 6, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, negative, 6, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, not_a_number, 6, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, not_a_number_first, 6, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, infinite, 6, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], 999.0);
    ASSERT_EQ(result[5], 999.0);
}

UTEST(vector, harmonic_spectrum_of_a_windowed_square_wave_has_an_element_for_every_harmonic)
{
    /* Odd harmonics of a fundamental 20.3 bins wide. The last bin is 511,
     * so harmonics 1 to 25 lie among the bins, the even ones holding what
     * the window leaves of their neighbours. */
    enum
    {
        FRAME = 1024,
        BINS = FRAME / 2,
        HARMONICS = 25
    };
    const double q = 44100.0 / FRAME, f0 = 20.3 * q;
    xtract_context *ctx = xtract_context_new(FRAME);
    xtract_window *window = xtract_init_window(FRAME, XTRACT_HANN);
    double frame[FRAME], windowed[FRAME], spectrum[FRAME], harmonics[FRAME];
    double amplitude[BINS], frequency[BINS];
    double spectrum_argv[3] = {q, XTRACT_MAGNITUDE_SPECTRUM, 0.0};
    double argv[2] = {f0, 0.2};
    int n, k, count = 0;

    ASSERT_TRUE(ctx != NULL);
    ASSERT_TRUE(window != NULL);

    for (n = 0; n < FRAME; n++)
    {
        frame[n] = 0.0;
        for (k = 1; k <= 23; k += 2)
            frame[n] += sin(2.0 * M_PI * k * 20.3 * n / FRAME) / k;
    }

    ASSERT_EQ(xtract_windowed(NULL, frame, FRAME, window, windowed), XTRACT_SUCCESS);
    ASSERT_EQ(xttest_spectrum(ctx, windowed, FRAME, (int)spectrum_argv[1], spectrum_argv[0], spectrum), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, spectrum, FRAME, argv, harmonics), XTRACT_SUCCESS);
    for (n = 0; n < BINS; n++)
    {
        if (harmonics[BINS + n] == XTRACT_EMPTY_FREQUENCY)
            continue;
        amplitude[count] = harmonics[n];
        frequency[count] = harmonics[BINS + n];
        count++;
    }

    ASSERT_EQ(count, HARMONICS);
    for (k = 1; k <= 23; k += 2)
    {
        ASSERT_NEAR(frequency[k - 1], k * f0, 0.15 * q);
        ASSERT_GT(amplitude[k - 1], 100.0 * amplitude[k]);
    }
    CHECK_REL(amplitude[0] / amplitude[2], 3.0, 0.05);

    xtract_free_window(window);
    xtract_context_delete(ctx);
}

UTEST(vector, harmonic_spectrum_takes_an_element_level_with_a_neighbour_as_it_is)
{
    /* Elements 1 and 2 are level, so neither is a local maximum: the
     * harmonic at each takes the element's own amplitude and frequency */
    const double data[8] = {0.0, 1.0, 1.0, 0.0, 50.0, 100.0, 150.0, 200.0};
    double result[8];
    double argv[2] = {100.0, 0.1};

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 8, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[1], 1.0);
    ASSERT_EQ(result[5], 100.0);
    argv[0] = 150.0;
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 8, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[2], 1.0);
    ASSERT_EQ(result[6], 150.0);
}

UTEST(vector, harmonic_spectrum_measures_the_spacing_on_the_side_of_the_harmonic)
{
    /* The element at 95 is nearest to the first harmonic, 100. Its spacing
     * below is 5 and above is 105 or 45, and 100 lies above it, so the
     * distance of 5 is within half the spacing */
    const double three_harmonics[6] = {1.0, 2.0, 3.0, 90.0, 95.0, 200.0};
    const double one_harmonic[6] = {1.0, 2.0, 3.0, 90.0, 95.0, 140.0};
    const double argv[2] = {100.0, 0.1};
    double result[6];

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, three_harmonics, 6, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[1], 2.0);
    ASSERT_EQ(result[4], 95.0);
    ASSERT_EQ(result[2], 3.0);
    ASSERT_EQ(result[5], 200.0);
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, one_harmonic, 6, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[1], 2.0);
    ASSERT_EQ(result[4], 95.0);
    ASSERT_EQ(result[2], 0.0);
}

UTEST(vector, harmonic_spectrum_keeps_the_first_harmonic_when_the_second_lies_past_the_elements)
{
    /* The second harmonic, 200, is 40 above the last element and half the
     * spacing is 30, so the first harmonic is the highest */
    const double data[4] = {1.0, 2.0, 100.0, 160.0};
    const double argv[2] = {100.0, 0.1};
    double result[4];

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 4, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 1.0);
    ASSERT_EQ(result[2], 100.0);
    ASSERT_EQ(result[1], 0.0);
    ASSERT_EQ(result[3], XTRACT_EMPTY_FREQUENCY);
}

/* ===== xtract_amdf ===== */

UTEST(vector, amdf_of_constant_signal_is_0_at_all_lags)
{
    double result[4] = {0};
    double data[] = {5.0, 5.0, 5.0, 5.0};
    int i;
    xtract_amdf(NULL, data, 4, NULL, result);
    for (i = 0; i < 4; i++)
    {
        CHECK_NEAR(result[i], 0.0, EPSILON);
    }
}

UTEST(vector, amdf_at_lag_0_is_0)
{
    /* All differences x[i] - x[i+0] = 0 */
    double result[4] = {0};
    double data[] = {1.0, 2.0, 3.0, 4.0};
    xtract_amdf(NULL, data, 4, NULL, result);
    CHECK_NEAR(result[0], 0.0, EPSILON);
}

UTEST(vector, amdf_of_1_neg1_1_neg1_at_lag_1)
{
    /* lag 1: |1-(-1)| + |(-1)-1| + |1-(-1)| = 2+2+2 = 6, /4 = 1.5 */
    double result[4] = {0};
    double data[] = {1.0, -1.0, 1.0, -1.0};
    xtract_amdf(NULL, data, 4, NULL, result);
    CHECK_REL(result[1], 1.5, EPSILON);
}

/* ===== xtract_asdf ===== */

UTEST(vector, asdf_at_lag_0_is_0)
{
    double result[4] = {0};
    double data[] = {1.0, 2.0, 3.0, 4.0};
    xtract_asdf(NULL, data, 4, NULL, result);
    CHECK_NEAR(result[0], 0.0, EPSILON);
}

UTEST(vector, asdf_of_1_neg1_1_neg1_at_lag_1)
{
    /* lag 1: (1-(-1))^2 + ((-1)-1)^2 + (1-(-1))^2 = 4+4+4 = 12, /4 = 3.0 */
    double result[4] = {0};
    double data[] = {1.0, -1.0, 1.0, -1.0};
    xtract_asdf(NULL, data, 4, NULL, result);
    CHECK_REL(result[1], 3.0, EPSILON);
}

/* ===== xtract_dct ===== */

UTEST(vector, init_dct_table_holds_dct_ii_basis)
{
    /* The transform of the impulse at m is the basis evaluated at m */
    const int N = 4;
    xtract_dct_table *table = xtract_init_dct(N);
    double impulse[4], result[4];
    int n, m;

    ASSERT_TRUE(table != NULL);
    for (m = 0; m < N; ++m)
    {
        for (n = 0; n < N; ++n)
            impulse[n] = n == m ? 1.0 : 0.0;
        ASSERT_EQ(xtract_dct(NULL, impulse, N, table, result), XTRACT_SUCCESS);
        for (n = 0; n < N; ++n)
            CHECK_NEAR(result[n], cos(M_PI * n * (m + 0.5) / N), 1e-12);
    }
    xtract_free_dct(table);
}

UTEST(vector, dct_refuses_a_table_made_for_another_size)
{
    double data[8] = {1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0};
    double result[8] = {0};
    xtract_dct_table *table = xtract_init_dct(4);

    ASSERT_TRUE(table != NULL);
    ASSERT_EQ(xtract_dct(NULL, data, 3, table, result), XTRACT_BAD_STATE);
    ASSERT_EQ(xtract_dct(NULL, data, 8, table, result), XTRACT_BAD_STATE);
    ASSERT_EQ(result[0], 0.0);
    xtract_free_dct(table);
}

UTEST(vector, init_dct_rejects_non_positive_size)
{
    ASSERT_TRUE(xtract_init_dct(0) == NULL);
    ASSERT_TRUE(xtract_init_dct(-4) == NULL);
    xtract_free_dct(NULL);
}

UTEST(vector, init_dct_rejects_a_size_whose_table_cannot_be_addressed)
{
    ASSERT_TRUE(xtract_init_dct(XTRACT_MAX_LENGTH) == NULL);
}

UTEST(vector, dct_with_table_matches_dct_without_table)
{
    const int N = 8;
    double data[8];
    double with_table[8];
    double without_table[8];
    xtract_dct_table *table = xtract_init_dct(N);
    int n;

    ASSERT_TRUE(table != NULL);
    for (n = 0; n < N; ++n)
        data[n] = sin(0.7 * n) + 0.25 * n;

    xtract_dct(NULL, data, N, table, with_table);
    xtract_dct(NULL, data, N, NULL, without_table);

    for (n = 0; n < N; ++n)
        CHECK_NEAR(with_table[n], without_table[n], 1e-12);

    xtract_free_dct(table);
}

UTEST(vector, dct_alternates_between_two_table_sizes)
{
    double data4[] = {1.0, 0.0, 0.0, 0.0};
    double data8[] = {1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
    double first4[4], result8[8], second4[4];
    xtract_dct_table *table4 = xtract_init_dct(4);
    xtract_dct_table *table8 = xtract_init_dct(8);
    int n;

    ASSERT_TRUE(table4 != NULL);
    ASSERT_TRUE(table8 != NULL);

    xtract_dct(NULL, data4, 4, table4, first4);
    xtract_dct(NULL, data8, 8, table8, result8);
    xtract_dct(NULL, data4, 4, table4, second4);

    CHECK_REL(first4[1], cos(M_PI / 8.0), 1e-6);
    CHECK_REL(result8[1], cos(M_PI / 16.0), 1e-6);
    for (n = 0; n < 4; ++n)
        ASSERT_EQ(first4[n], second4[n]);

    xtract_free_dct(table4);
    xtract_free_dct(table8);
}

UTEST(vector, dct_of_impulse)
{
    /* DCT-II of impulse at index 0:
     * X[k] = sum_{n=0}^{N-1} x[n] * cos(pi * k * (n + 0.5) / N)
     * With x=[1,0,0,0], X[k] = cos(pi * k * 0.5 / 4) = cos(pi*k/8)
     * X[0] = cos(0) = 1
     * X[1] = cos(pi/8) ~= 0.9239
     * X[2] = cos(pi/4) ~= 0.7071
     * X[3] = cos(3pi/8) ~= 0.3827 */
    double data[] = {1.0, 0.0, 0.0, 0.0};
    double result[4] = {0};

    xtract_dct(NULL, data, 4, NULL, result);

    CHECK_REL(result[0], 1.0, 1e-6);
    CHECK_REL(result[1], cos(M_PI / 8.0), 1e-6);
    CHECK_REL(result[2], cos(M_PI / 4.0), 1e-6);
    CHECK_REL(result[3], cos(3.0 * M_PI / 8.0), 1e-6);
}

UTEST(vector, dct_of_constant_signal_energy_in_dc_only)
{
    /* DCT of [c, c, c, c]:
     * X[0] = sum cos(0) * c = 4c
     * X[k>0] = c * sum cos(pi*k*(n+0.5)/4) for n=0..3
     *        = 0 (cosines cancel for k>0 with constant input) */
    double data[] = {3.0, 3.0, 3.0, 3.0};
    double result[4] = {0};

    xtract_dct(NULL, data, 4, NULL, result);

    CHECK_REL(result[0], 12.0, 1e-6);
    CHECK_NEAR(result[1], 0.0, 1e-6);
    CHECK_NEAR(result[2], 0.0, 1e-6);
    CHECK_NEAR(result[3], 0.0, 1e-6);
}

/* ===== xtract_difference_vector ===== */

UTEST(vector, difference_of_two_frames)
{
    /* data = [frame1 | frame2], N = total length (must be even)
     * result[n] = frame1[n] - frame2[n] */
    double data[] = {5.0, 3.0, 1.0,  /* frame 1 */
                     2.0, 3.0, 4.0}; /* frame 2 */
    double result[3] = {0};
    xtract_difference_vector(NULL, data, 6, NULL, result);
    CHECK_REL(result[0], 3.0, EPSILON);
    CHECK_NEAR(result[1], 0.0, EPSILON);
    CHECK_REL(result[2], -3.0, EPSILON);
}

UTEST(vector, difference_identical_frames_produce_zero_vector)
{
    double data[] = {1.0, 2.0, 1.0, 2.0};
    double result[2] = {0};
    xtract_difference_vector(NULL, data, 4, NULL, result);
    CHECK_NEAR(result[0], 0.0, EPSILON);
    CHECK_NEAR(result[1], 0.0, EPSILON);
}

/* ===== xtract_lnorm ===== */

UTEST(vector, lnorm_l2_of_3_4_is_5)
{
    /* sqrt(9 + 16) = sqrt(25) = 5 */
    double result = 0.0;
    double data[] = {3.0, 4.0};
    double argv[] = {2.0, 0.0}; /* order=2, type=default */
    xtract_lnorm(NULL, data, 2, argv, &result);
    CHECK_REL(result, 5.0, 1e-6);
}

UTEST(vector, lnorm_l1_of_3_neg4_is_7)
{
    /* |3| + |-4| = 7, then pow(7, 1/1) = 7 */
    double result = 0.0;
    double data[] = {3.0, -4.0};
    double argv[] = {1.0, 0.0};
    xtract_lnorm(NULL, data, 2, argv, &result);
    CHECK_REL(result, 7.0, 1e-6);
}

/* ===== FFT-Dependent Features ===== */

/* A 32-sample signal whose DFT is known in closed form: a DC offset, a
 * cosine at bin 3, a sine at bin 6 and a Nyquist alternation. With the
 * library's |X| / N scaling the bin magnitudes are 0.3, 0.5, 0.25 and 0.2
 * and every other bin is zero. Coefficient m is bin m, so the result holds
 * the DC offset and has no coefficient for the Nyquist alternation. */
#define SPEC_N 32
#define SPEC_M (SPEC_N / 2)
static const double SPEC_Q = 1000.0;
static const double SPEC_DC = 0.3, SPEC_COS = 1.0, SPEC_SIN = 0.5, SPEC_NYQ = 0.2;
static const int SPEC_COS_BIN = 3, SPEC_SIN_BIN = 6;

static void spec_signal(double *data)
{
    int n;

    for (n = 0; n < SPEC_N; n++)
        data[n] = SPEC_DC + SPEC_COS * cos(2.0 * M_PI * SPEC_COS_BIN * n / SPEC_N) +
                  SPEC_SIN * sin(2.0 * M_PI * SPEC_SIN_BIN * n / SPEC_N) + SPEC_NYQ * cos(M_PI * n);
}

static double spec_bin_magnitude(const int bin)
{
    if (bin == 0)
        return SPEC_DC;
    if (bin == SPEC_COS_BIN)
        return SPEC_COS / 2.0;
    if (bin == SPEC_SIN_BIN)
        return SPEC_SIN / 2.0;
    return 0.0;
}

/* Gives the spectrum of the signal that feature derives from its complex
 * spectrum, with a sentinel-filled result so an unwritten slot is detected,
 * and returns its status. */
static int spec_run(const int feature, double *result)
{
    double data[SPEC_N];
    xtract_context *ctx = xtract_context_new(SPEC_N);
    int n, rv;

    spec_signal(data);
    for (n = 0; n < SPEC_N; n++)
        result[n] = 12345.0;
    rv = xttest_spectrum(ctx, data, SPEC_N, feature, SPEC_Q, result);
    xtract_context_delete(ctx);

    return rv;
}

UTEST(vector, spectrum_magnitude_and_power_match_the_dft_from_dc_to_the_bin_below_nyquist)
{
    double result[SPEC_N];
    int m;

    ASSERT_EQ(spec_run(XTRACT_MAGNITUDE_SPECTRUM, result), XTRACT_SUCCESS);
    for (m = 0; m < SPEC_M; m++)
    {
        CHECK_NEAR(result[m], spec_bin_magnitude(m), 1e-12);
        CHECK_NEAR(result[SPEC_M + m], m * SPEC_Q, 1e-9);
    }
    ASSERT_EQ(spec_run(XTRACT_POWER_SPECTRUM, result), XTRACT_SUCCESS);
    for (m = 0; m < SPEC_M; m++)
    {
        const double mag = spec_bin_magnitude(m);

        CHECK_NEAR(result[m], mag * mag, 1e-12);
        CHECK_NEAR(result[SPEC_M + m], m * SPEC_Q, 1e-9);
    }
}

/* The log coefficient of a magnitude: 1 at a magnitude of 1, falling by the
 * natural logarithm to 0 at DBL_EPSILON. */
static double spec_log_coefficient(const double magnitude)
{
    return 1.0 + log(magnitude) / -log(DBL_EPSILON);
}

/* The log spectrum of a constant signal, whose bin 0 has the magnitude of
 * the constant and whose other bins are empty. */
static double spec_log_of_constant(const double value)
{
    double data[SPEC_N];
    double result[SPEC_N];
    xtract_context *ctx = xtract_context_new(SPEC_N);
    int n;

    for (n = 0; n < SPEC_N; n++)
        data[n] = value;
    if (xttest_spectrum(ctx, data, SPEC_N, XTRACT_LOG_SPECTRUM, SPEC_Q, result) != XTRACT_SUCCESS)
        result[0] = -12345.0;
    xtract_context_delete(ctx);

    return result[0];
}

UTEST(vector, spectrum_log_coefficient_is_the_logarithm_of_the_magnitude_between_epsilon_and_1)
{
    /* The occupied bins have magnitudes 0.3, 0.5 and 0.25. The empty bins
     * hold rounding noise, which is at or just above the floor. */
    double result[SPEC_N];
    int m;

    ASSERT_EQ(spec_run(XTRACT_LOG_SPECTRUM, result), XTRACT_SUCCESS);
    for (m = 0; m < SPEC_M; m++)
    {
        const double mag = spec_bin_magnitude(m);

        if (mag > 0.0)
            CHECK_REL(result[m], spec_log_coefficient(mag), 1e-9);
        else
            ASSERT_TRUE(result[m] >= 0.0 && result[m] < 0.1);
        CHECK_NEAR(result[SPEC_M + m], m * SPEC_Q, 1e-9);
    }
}

UTEST(vector, spectrum_log_coefficient_is_1_for_a_magnitude_of_1_and_higher_above_it)
{
    CHECK_NEAR(spec_log_of_constant(1.0), 1.0, 1e-12);
    CHECK_REL(spec_log_of_constant(4.0), spec_log_coefficient(4.0), 1e-12);
    ASSERT_TRUE(spec_log_of_constant(4.0) > 1.0);
}

UTEST(vector, spectrum_log_coefficient_reaches_0_at_epsilon_and_is_never_negative)
{
    /* A magnitude just above the floor gives a small positive coefficient,
     * and the coefficient falls to 0 without passing below it. */
    const double above = spec_log_of_constant(2.0 * DBL_EPSILON);
    const double at = spec_log_of_constant(DBL_EPSILON);

    CHECK_REL(above, spec_log_coefficient(2.0 * DBL_EPSILON), 1e-9);
    ASSERT_TRUE(above > 0.0);
    ASSERT_TRUE(at >= 0.0 && at < 1e-12);
    ASSERT_EQ(spec_log_of_constant(0.5 * DBL_EPSILON), 0.0);
    ASSERT_EQ(spec_log_of_constant(1e-300), 0.0);
}

UTEST(vector, spectrum_log_coefficient_of_silence_is_exactly_0)
{
    double data[SPEC_N] = {0};
    double result[SPEC_N];
    xtract_context *ctx = xtract_context_new(SPEC_N);
    int m;

    ASSERT_EQ(xttest_spectrum(ctx, data, SPEC_N, XTRACT_LOG_SPECTRUM, 1000.0, result), XTRACT_SUCCESS);
    for (m = 0; m < SPEC_M; m++)
        ASSERT_EQ(result[m], 0.0);
    xtract_context_delete(ctx);
}

UTEST(vector, spectrum_gives_the_real_and_imaginary_parts_of_each_bin_divided_by_n)
{
    /* The cosine bin is real and the sine bin is imaginary and negative: a
     * unit cosine on a bin reads half its amplitude there, as its magnitude does */
    double result[SPEC_N];
    int m;

    ASSERT_EQ(spec_run(XTRACT_SPECTRUM, result), XTRACT_SUCCESS);
    for (m = 0; m < SPEC_M; m++)
    {
        const double magnitude = sqrt(result[m] * result[m] + result[SPEC_M + m] * result[SPEC_M + m]);

        CHECK_NEAR(magnitude, spec_bin_magnitude(m), 1e-12);
    }
    CHECK_NEAR(result[0], SPEC_DC, 1e-12);
    ASSERT_EQ(result[SPEC_M], 0.0);
    CHECK_NEAR(result[SPEC_COS_BIN], SPEC_COS / 2.0, 1e-12);
    CHECK_NEAR(result[SPEC_M + SPEC_COS_BIN], 0.0, 1e-12);
    CHECK_NEAR(result[SPEC_SIN_BIN], 0.0, 1e-12);
    CHECK_NEAR(result[SPEC_M + SPEC_SIN_BIN], -SPEC_SIN / 2.0, 1e-12);
}

UTEST(vector, phase_spectrum_reads_0_at_a_cosine_bin_and_minus_a_quarter_turn_at_a_sine_bin)
{
    double result[SPEC_N];
    int m;

    ASSERT_EQ(spec_run(XTRACT_PHASE_SPECTRUM, result), XTRACT_SUCCESS);
    CHECK_NEAR(result[SPEC_COS_BIN], 0.0, 1e-9);
    CHECK_NEAR(result[SPEC_SIN_BIN], -M_PI / 2.0, 1e-9);
    for (m = 0; m < SPEC_M; m++)
    {
        ASSERT_TRUE(result[m] >= -M_PI && result[m] <= M_PI);
        CHECK_NEAR(result[SPEC_M + m], m * SPEC_Q, 1e-9);
    }
}

UTEST(vector, phase_spectrum_of_a_bin_of_0_is_0_whatever_the_signs_of_its_zeros)
{
    const double data[8] = {0.0, 0.0, -0.0, -0.0, 0.0, -0.0, 0.0, -0.0};
    const double q = 1.0;
    double result[8];
    int m;

    ASSERT_EQ(xtract_phase_spectrum(NULL, data, 8, &q, result), XTRACT_SUCCESS);
    for (m = 0; m < 4; m++)
        ASSERT_EQ(result[m], 0.0);
}

UTEST(spectrum_with_nyquist, puts_the_coefficient_after_the_real_parts_and_zero_after_the_imaginary_parts)
{
    static const double expected[8] = {1.0, 2.0, 3.0, -7.5, 4.0, 5.0, 6.0, 0.0};
    const double data[6] = {1.0, 2.0, 3.0, 4.0, 5.0, 6.0};
    const double coefficient = -7.5;
    double result[9];
    int n;

    for (n = 0; n < 9; n++)
        result[n] = 12345.0;
    ASSERT_EQ(xtract_spectrum_with_nyquist(NULL, data, 6, &coefficient, result), XTRACT_SUCCESS);
    for (n = 0; n < 8; n++)
        ASSERT_EQ(result[n], expected[n]);
    ASSERT_FALSE(signbit(result[7]));
    ASSERT_EQ(result[8], 12345.0);
}

UTEST(spectrum_with_nyquist, of_one_bin_has_two)
{
    const double data[2] = {0.25, -0.5};
    const double coefficient = 0.75;
    double result[4] = {12345.0, 12345.0, 12345.0, 12345.0};

    ASSERT_EQ(xtract_spectrum_with_nyquist(NULL, data, 2, &coefficient, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 0.25);
    ASSERT_EQ(result[1], 0.75);
    ASSERT_EQ(result[2], -0.5);
    ASSERT_EQ(result[3], 0.0);
}

UTEST(spectrum_with_nyquist, takes_a_coefficient_that_is_not_finite_as_it_is)
{
    const double data[4] = {1.0, 2.0, 3.0, 4.0};
    const double coefficient = NAN;
    double result[6] = {0};

    ASSERT_EQ(xtract_spectrum_with_nyquist(NULL, data, 4, &coefficient, result), XTRACT_SUCCESS);
    ASSERT_TRUE(isnan(result[2]));
    ASSERT_EQ(result[1], 2.0);
    ASSERT_EQ(result[3], 3.0);
    ASSERT_EQ(result[5], 0.0);
}

UTEST(spectrum_with_nyquist, rejects_a_missing_coefficient_and_an_odd_or_short_spectrum_and_writes_nothing)
{
    static const ptrdiff_t refused[5] = {5, 1, 0, -2, PTRDIFF_MIN};
    const double data[6] = {1.0, 2.0, 3.0, 4.0, 5.0, 6.0};
    const double coefficient = -7.5;
    double result[8];
    int i, n;

    for (n = 0; n < 8; n++)
        result[n] = 12345.0;
    ASSERT_EQ(xtract_spectrum_with_nyquist(NULL, data, 6, NULL, result), XTRACT_ARGUMENT_ERROR);
    for (i = 0; i < 5; i++)
        ASSERT_EQ(xtract_spectrum_with_nyquist(NULL, data, refused[i], &coefficient, result), XTRACT_ARGUMENT_ERROR);
    for (n = 0; n < 8; n++)
        ASSERT_EQ(result[n], 12345.0);
    ASSERT_EQ(xtract_spectrum_with_nyquist(NULL, data, 2, &coefficient, result), XTRACT_SUCCESS);
}

/* Gives the spectrum that feature derives from the complex spectrum of the
 * signal times sign with its Nyquist bin: SPEC_M + 1 coefficients, then
 * their frequencies. The result is filled with a sentinel first, and the
 * status of the first call that fails is returned. */
static int spec_run_with_nyquist(const int feature, const double sign, double *result)
{
    double data[SPEC_N];
    double complex_spectrum[SPEC_N];
    double with_nyquist[SPEC_N + 2];
    double coefficient = 0.0;
    xtract_context *ctx = xtract_context_new(SPEC_N);
    int n, rv;

    spec_signal(data);
    for (n = 0; n < SPEC_N; n++)
        data[n] *= sign;
    for (n = 0; n < SPEC_N + 2; n++)
        result[n] = 12345.0;
    rv = xtract_spectrum(ctx, data, SPEC_N, NULL, complex_spectrum);
    xtract_context_delete(ctx);
    if (rv == XTRACT_SUCCESS)
        rv = xtract_nyquist_coefficient(NULL, data, SPEC_N, NULL, &coefficient);
    if (rv == XTRACT_SUCCESS)
        rv = xtract_spectrum_with_nyquist(NULL, complex_spectrum, SPEC_N, &coefficient, with_nyquist);
    if (rv == XTRACT_SUCCESS)
        rv = xtract[feature](NULL, with_nyquist, SPEC_N + 2, &SPEC_Q, result);

    return rv;
}

UTEST(spectrum_with_nyquist, its_magnitude_and_power_match_the_dft_from_dc_to_the_nyquist_bin)
{
    double result[SPEC_N + 2];
    int m;

    ASSERT_EQ(spec_run_with_nyquist(XTRACT_MAGNITUDE_SPECTRUM, 1.0, result), XTRACT_SUCCESS);
    for (m = 0; m <= SPEC_M; m++)
    {
        CHECK_NEAR(result[m], m == SPEC_M ? SPEC_NYQ : spec_bin_magnitude(m), 1e-12);
        CHECK_NEAR(result[SPEC_M + 1 + m], m * SPEC_Q, 1e-9);
    }
    ASSERT_EQ(spec_run_with_nyquist(XTRACT_POWER_SPECTRUM, 1.0, result), XTRACT_SUCCESS);
    for (m = 0; m <= SPEC_M; m++)
    {
        const double mag = m == SPEC_M ? SPEC_NYQ : spec_bin_magnitude(m);

        CHECK_NEAR(result[m], mag * mag, 1e-12);
        CHECK_NEAR(result[SPEC_M + 1 + m], m * SPEC_Q, 1e-9);
    }
}

UTEST(spectrum_with_nyquist, the_phase_of_its_nyquist_bin_is_0_for_a_positive_coefficient_and_pi_for_a_negative_one)
{
    double result[SPEC_N + 2];

    ASSERT_EQ(spec_run_with_nyquist(XTRACT_PHASE_SPECTRUM, 1.0, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[SPEC_M], 0.0);
    CHECK_NEAR(result[SPEC_COS_BIN], 0.0, 1e-9);
    CHECK_NEAR(result[2 * SPEC_M + 1], SPEC_M * SPEC_Q, 1e-9);
    ASSERT_EQ(spec_run_with_nyquist(XTRACT_PHASE_SPECTRUM, -1.0, result), XTRACT_SUCCESS);
    CHECK_NEAR(result[SPEC_M], M_PI, 1e-15);
}

UTEST(spectrum_with_nyquist, the_powers_of_its_bins_give_the_mean_square_of_the_vector)
{
    /* Bin 0 and the Nyquist bin hold the whole of their components, and
     * each bin between holds half of one */
    double data[SPEC_N];
    double result[SPEC_N + 2];
    double mean_square = 0.0, total;
    int n, m;

    spec_signal(data);
    for (n = 0; n < SPEC_N; n++)
        mean_square += data[n] * data[n] / SPEC_N;
    ASSERT_EQ(spec_run_with_nyquist(XTRACT_POWER_SPECTRUM, 1.0, result), XTRACT_SUCCESS);
    total = result[0] + result[SPEC_M];
    for (m = 1; m < SPEC_M; m++)
        total += 2.0 * result[m];
    CHECK_REL(total, mean_square, 1e-12);
}

UTEST(spectrum_with_nyquist, holds_the_transform_of_a_vector_at_every_bin_from_dc_to_the_nyquist_bin)
{
    enum
    {
        COUNT = 16,
        HALF = COUNT / 2
    };
    double data[COUNT];
    double complex_spectrum[COUNT];
    double result[COUNT + 2];
    double coefficient = 0.0;
    xtract_context *ctx = xtract_context_new(COUNT);
    int n, m;

    for (n = 0; n < COUNT; n++)
        data[n] = sin(0.7 * n) + 0.3 * cos(2.9 * n) - 0.2 + 0.05 * n;
    ASSERT_EQ(xtract_spectrum(ctx, data, COUNT, NULL, complex_spectrum), XTRACT_SUCCESS);
    xtract_context_delete(ctx);
    ASSERT_EQ(xtract_nyquist_coefficient(NULL, data, COUNT, NULL, &coefficient), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_spectrum_with_nyquist(NULL, complex_spectrum, COUNT, &coefficient, result), XTRACT_SUCCESS);
    for (m = 0; m <= HALF; m++)
    {
        double real = 0.0, imaginary = 0.0;

        for (n = 0; n < COUNT; n++)
        {
            real += data[n] * cos(2.0 * M_PI * m * n / COUNT) / COUNT;
            imaginary -= data[n] * sin(2.0 * M_PI * m * n / COUNT) / COUNT;
        }
        CHECK_NEAR(result[m], real, 1e-13);
        CHECK_NEAR(result[HALF + 1 + m], imaginary, 1e-13);
    }
}

enum
{
    HELD_N = 64,
    HELD_M = HELD_N / 2,
    HELD_FILTERS = 6
};
static const double HELD_SR = 1000.0;

/* Gives the complex spectrum of a vector of HELD_N elements that has an
 * alternation of amplitude 0.25, and that spectrum with its Nyquist bin.
 * Returns XTRACT_SUCCESS when every call does. */
static int held_spectra(double *complex_spectrum, double *with_nyquist)
{
    double data[HELD_N];
    double coefficient = 0.0;
    xtract_context *ctx = xtract_context_new(HELD_N);
    int n, rv;

    for (n = 0; n < HELD_N; n++)
        data[n] = 0.4 + sin(0.9 * n) + 0.5 * cos(2.3 * n + 0.3) + (n % 2 ? -0.25 : 0.25);
    rv = xtract_spectrum(ctx, data, HELD_N, NULL, complex_spectrum);
    xtract_context_delete(ctx);
    rv |= xtract_nyquist_coefficient(NULL, data, HELD_N, NULL, &coefficient);
    rv |= xtract_spectrum_with_nyquist(NULL, complex_spectrum, HELD_N, &coefficient, with_nyquist);

    return rv;
}

UTEST(spectrum_with_nyquist, its_power_bins_below_the_nyquist_bin_give_a_filterbank_what_the_spectrum_without_it_gives)
{
    static const int features[6] = {XTRACT_FILTERBANK_CEPSTRUM, XTRACT_LOG_FILTERBANK_ENERGIES, XTRACT_FILTERBANK_ENERGIES,
                                    XTRACT_FILTERBANK_CEPSTRUM, XTRACT_LOG_FILTERBANK_ENERGIES, XTRACT_FILTERBANK_ENERGIES};
    const double q = HELD_SR / HELD_N;
    double complex_spectrum[HELD_N], with_nyquist[HELD_N + 2];
    double powers[HELD_N], longer_powers[HELD_N + 2];
    double expected[HELD_FILTERS], result[HELD_FILTERS];
    xtract_filterbank *mel = xtract_init_mel_filterbank(HELD_N, HELD_SR, XTRACT_EQUAL_GAIN, 20.0, 480.0, HELD_FILTERS);
    xtract_filterbank *gammatone = xtract_init_gammatone_filterbank(HELD_N, HELD_SR, 20.0, 480.0, HELD_FILTERS);
    int i, k;

    ASSERT_TRUE(mel != NULL && gammatone != NULL);
    ASSERT_EQ(held_spectra(complex_spectrum, with_nyquist), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_power_spectrum(NULL, complex_spectrum, HELD_N, &q, powers), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_power_spectrum(NULL, with_nyquist, HELD_N + 2, &q, longer_powers), XTRACT_SUCCESS);
    ASSERT_TRUE(longer_powers[HELD_M] > 0.01);
    for (i = 0; i < 6; i++)
    {
        const xtract_filterbank *filterbank = i < 3 ? mel : gammatone;
        const char *name = xtract_descriptor(features[i])->name;

        ASSERT_EQ_MSG(xtract[features[i]](xttest_context(), powers, HELD_M, filterbank, expected), XTRACT_SUCCESS, name);
        ASSERT_EQ_MSG(xtract[features[i]](xttest_context(), longer_powers, HELD_M + 1, filterbank, result), XTRACT_BAD_STATE, name);
        ASSERT_EQ_MSG(xtract[features[i]](xttest_context(), longer_powers, HELD_M, filterbank, result), XTRACT_SUCCESS, name);
        for (k = 0; k < HELD_FILTERS; k++)
            ASSERT_EQ_MSG(result[k], expected[k], name);
    }
    xtract_free_filterbank(mel);
    xtract_free_filterbank(gammatone);
}

UTEST(spectrum_with_nyquist, is_refused_by_a_feature_whose_filterbank_or_kernel_was_built_for_the_spectrum_without_the_bin)
{
    const double q = HELD_SR / HELD_N;
    double complex_spectrum[HELD_N], with_nyquist[HELD_N + 2];
    double magnitudes[HELD_N], longer_magnitudes[HELD_N + 2];
    double result[HELD_FILTERS];
    xtract_filterbank *mel = xtract_init_mel_filterbank(HELD_N, HELD_SR, XTRACT_EQUAL_GAIN, 20.0, 480.0, HELD_FILTERS);
    xtract_cqt_kernel *kernel = xtract_init_cqt(HELD_N, HELD_SR, 100.0, 1, 2, 0.01);

    ASSERT_TRUE(mel != NULL && kernel != NULL);
    ASSERT_EQ(held_spectra(complex_spectrum, with_nyquist), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_magnitude_spectrum(NULL, complex_spectrum, HELD_N, &q, magnitudes), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_magnitude_spectrum(NULL, with_nyquist, HELD_N + 2, &q, longer_magnitudes), XTRACT_SUCCESS);

    ASSERT_EQ(xtract_filterbank_entropies(NULL, with_nyquist, HELD_N + 2, mel, result), XTRACT_BAD_STATE);
    ASSERT_EQ(xtract_filterbank_entropies(NULL, complex_spectrum, HELD_N, mel, result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_spectral_subband_centroids(NULL, longer_magnitudes, HELD_N + 2, mel, result), XTRACT_BAD_STATE);
    ASSERT_EQ(xtract_spectral_subband_centroids(NULL, magnitudes, HELD_N, mel, result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_cqt(xttest_context(), with_nyquist, HELD_N + 2, kernel, result), XTRACT_BAD_STATE);
    ASSERT_EQ(xtract_cqt(xttest_context(), complex_spectrum, HELD_N, kernel, result), XTRACT_SUCCESS);
    xtract_free_filterbank(mel);
    xtract_free_cqt(kernel);
}

UTEST(spectrum_with_nyquist, its_power_bins_give_the_last_bark_band_the_power_of_the_nyquist_bin_as_well)
{
    const double q = 44100.0 / HELD_N;
    double complex_spectrum[HELD_N], with_nyquist[HELD_N + 2];
    double powers[HELD_N], longer_powers[HELD_N + 2];
    double without[XTRACT_BARK_BANDS], with[XTRACT_BARK_BANDS];
    ptrdiff_t limits[XTRACT_BARK_BANDS];
    int band;

    ASSERT_EQ(xtract_init_bark(HELD_N, 44100.0, limits), XTRACT_SUCCESS);
    ASSERT_TRUE(limits[XTRACT_BARK_BANDS - 1] < HELD_M);
    ASSERT_EQ(held_spectra(complex_spectrum, with_nyquist), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_power_spectrum(NULL, complex_spectrum, HELD_N, &q, powers), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_power_spectrum(NULL, with_nyquist, HELD_N + 2, &q, longer_powers), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_bark_coefficients(NULL, powers, HELD_M, limits, without), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_bark_coefficients(NULL, longer_powers, HELD_M + 1, limits, with), XTRACT_SUCCESS);

    for (band = 0; band < XTRACT_BARK_BANDS - 1; band++)
        ASSERT_EQ(with[band], without[band]);
    ASSERT_EQ(with[XTRACT_BARK_BANDS - 1], without[XTRACT_BARK_BANDS - 1] + longer_powers[HELD_M]);
    ASSERT_TRUE(with[XTRACT_BARK_BANDS - 1] > without[XTRACT_BARK_BANDS - 1]);
}

enum
{
    TOP_N = 32,
    TOP_M = TOP_N / 2
};

/* Gives the magnitudes of the bins of a cosine of `amplitude` at `bin` plus
 * an alternation of `alternation`, without the Nyquist bin (TOP_M
 * magnitudes) and with it (TOP_M + 1). Returns XTRACT_SUCCESS when every
 * call does. */
static int top_magnitudes(const int bin, const double amplitude, const double alternation, double *without, double *with)
{
    const double q = 1.0;
    double data[TOP_N], complex_spectrum[TOP_N], with_nyquist[TOP_N + 2];
    double magnitudes[TOP_N + 2];
    double coefficient = 0.0;
    xtract_context *ctx = xtract_context_new(TOP_N);
    int n, rv;

    for (n = 0; n < TOP_N; n++)
        data[n] = amplitude * cos(2.0 * M_PI * bin * n / TOP_N) + (n % 2 ? -alternation : alternation);
    rv = xtract_spectrum(ctx, data, TOP_N, NULL, complex_spectrum);
    xtract_context_delete(ctx);
    rv |= xtract_nyquist_coefficient(NULL, data, TOP_N, NULL, &coefficient);
    rv |= xtract_spectrum_with_nyquist(NULL, complex_spectrum, TOP_N, &coefficient, with_nyquist);
    rv |= xtract_magnitude_spectrum(NULL, complex_spectrum, TOP_N, &q, magnitudes);
    memcpy(without, magnitudes, TOP_M * sizeof(double));
    rv |= xtract_magnitude_spectrum(NULL, with_nyquist, TOP_N + 2, &q, magnitudes);
    memcpy(with, magnitudes, (TOP_M + 1) * sizeof(double));

    return rv;
}

UTEST(spectrum_with_nyquist, its_magnitudes_give_the_peak_spectrum_a_peak_at_the_bin_below_the_nyquist_bin)
{
    const double argv[2] = {1000.0 / TOP_N, 10.0};
    double without[TOP_M], with[TOP_M + 1];
    double peaks[2 * TOP_M], longer_peaks[2 * (TOP_M + 1)];
    int n;

    ASSERT_EQ(top_magnitudes(TOP_M - 1, 1.0, 0.0, without, with), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_peak_spectrum(NULL, without, TOP_M, argv, peaks), XTRACT_NO_RESULT);
    ASSERT_EQ(xtract_peak_spectrum(NULL, with, TOP_M + 1, argv, longer_peaks), XTRACT_SUCCESS);

    for (n = 0; n < TOP_M; n++)
    {
        ASSERT_EQ(peaks[n], 0.0);
        ASSERT_EQ(peaks[TOP_M + n], XTRACT_EMPTY_FREQUENCY);
    }
    for (n = 0; n <= TOP_M; n++)
    {
        if (n == TOP_M - 1)
            continue;
        ASSERT_EQ(longer_peaks[n], 0.0);
        ASSERT_EQ(longer_peaks[TOP_M + 1 + n], XTRACT_EMPTY_FREQUENCY);
    }
    /* The neighbours of the peak hold the rounding of the transform, which
     * is above DBL_EPSILON of the peak, so their logs differ */
    CHECK_NEAR(longer_peaks[TOP_M - 1], 0.5, 1e-12);
    CHECK_NEAR(longer_peaks[TOP_M + 1 + TOP_M - 1], (TOP_M - 1) * argv[0], 0.05 * argv[0]);
}

UTEST(spectrum_with_nyquist, its_nyquist_bin_counts_in_the_largest_coefficient_of_the_peak_spectrum_and_is_no_peak)
{
    /* A magnitude of 0.1 at bin 5 is above half the largest coefficient
     * until the Nyquist bin, of magnitude 0.5, is among the coefficients */
    const double argv[2] = {1000.0 / TOP_N, 50.0};
    double without[TOP_M], with[TOP_M + 1];
    double peaks[2 * TOP_M], longer_peaks[2 * (TOP_M + 1)];
    int n;

    ASSERT_EQ(top_magnitudes(5, 0.2, 0.5, without, with), XTRACT_SUCCESS);
    CHECK_NEAR(with[TOP_M], 0.5, 1e-12);
    ASSERT_EQ(xtract_peak_spectrum(NULL, without, TOP_M, argv, peaks), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_peak_spectrum(NULL, with, TOP_M + 1, argv, longer_peaks), XTRACT_NO_RESULT);

    CHECK_NEAR(peaks[5], 0.1, 1e-12);
    CHECK_NEAR(peaks[TOP_M + 5], 5 * argv[0], 0.05 * argv[0]);
    for (n = 0; n <= TOP_M; n++)
    {
        ASSERT_EQ(longer_peaks[n], 0.0);
        ASSERT_EQ(longer_peaks[TOP_M + 1 + n], XTRACT_EMPTY_FREQUENCY);
    }
}

UTEST(vector, spectrum_of_a_constant_signal_has_its_power_in_bin_0)
{
    const int N = 8;
    double data[8] = {1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0};
    double result[8] = {0};
    double sr = 8000.0;
    double argv[] = {sr / N, (double)XTRACT_POWER_SPECTRUM, 0.0};
    xtract_context *ctx = xtract_context_new(N);

    ASSERT_EQ(xttest_spectrum(ctx, data, N, (int)argv[1], argv[0], result), XTRACT_SUCCESS);

    CHECK_REL(result[0], 1.0, 1e-12);
    CHECK_NEAR(result[1], 0.0, 1e-12);
    CHECK_NEAR(result[2], 0.0, 1e-12);
    CHECK_NEAR(result[3], 0.0, 1e-12);
    xtract_context_delete(ctx);
}

UTEST(vector, spectrum_of_data_with_a_large_mean_has_the_bins_of_its_deviations_and_the_mean_in_bin_0)
{
    /* Units in the last place of 2^40, with a mean of 4 */
    const double units[8] = {1.0, 5.0, 2.0, 7.0, 3.0, 4.0, 6.0, 4.0};
    double data[8], deviations[8], result[8], of_deviations[8];
    xtract_context *ctx = xtract_context_new(8);
    int n;

    for (n = 0; n < 8; n++)
    {
        data[n] = 0x1p40 + units[n] * 0x1p-12;
        deviations[n] = (units[n] - 4.0) * 0x1p-12;
    }

    ASSERT_EQ(xtract_spectrum(ctx, data, 8, NULL, result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_spectrum(ctx, deviations, 8, NULL, of_deviations), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 0x1p40 + 4.0 * 0x1p-12);
    ASSERT_EQ(of_deviations[0], 0.0);
    for (n = 1; n < 8; n++)
        ASSERT_EQ(result[n], of_deviations[n]);
    ASSERT_EQ(result[2], -0x1p-13);
    ASSERT_EQ(result[4 + 2], 0x1p-14);
    xtract_context_delete(ctx);
}

UTEST(vector, spectrum_of_a_constant_at_the_largest_double_has_it_in_bin_0_and_0_elsewhere)
{
    const double data[8] = {DBL_MAX, DBL_MAX, DBL_MAX, DBL_MAX, DBL_MAX, DBL_MAX, DBL_MAX, DBL_MAX};
    double result[8];
    xtract_context *ctx = xtract_context_new(8);
    int n;

    ASSERT_EQ(xtract_spectrum(ctx, data, 8, NULL, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], DBL_MAX);
    for (n = 1; n < 8; n++)
        ASSERT_EQ(result[n], 0.0);
    xtract_context_delete(ctx);
}

UTEST(vector, spectrum_bin_0_of_data_whose_mean_is_no_double_is_the_double_nearest_the_mean)
{
    /* Units in the last place of 2^40, with a mean of 4 and 3/8 */
    const double units[8] = {1.0, 5.0, 2.0, 7.0, 3.0, 4.0, 6.0, 7.0};
    double data[8], result[8];
    xtract_context *ctx = xtract_context_new(8);
    int n;

    for (n = 0; n < 8; n++)
        data[n] = 0x1p40 + units[n] * 0x1p-12;

    ASSERT_EQ(xtract_spectrum(ctx, data, 8, NULL, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 0x1p40 + 4.0 * 0x1p-12);
    xtract_context_delete(ctx);
}

UTEST(vector, spectrum_bin_0_is_the_double_nearest_the_mean_where_the_offsets_from_the_first_element_round_in_their_sum)
{
    const double data[8] = {0.75, 0.75, 1.5 + 0x1p-51, 1.5 + 0x1p-52, 1.5 + 0x1p-52, 1.5 + 0x1p-52, 0.75, 0.75};
    double result[8];
    xtract_context *ctx = xtract_context_new(8);

    ASSERT_EQ(xtract_spectrum(ctx, data, 8, NULL, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 1.125 + 0x1p-52);
    xtract_context_delete(ctx);
}

UTEST(vector, spectrum_of_data_with_an_element_that_taking_the_mean_off_would_round_is_that_of_the_data)
{
    const double data[4] = {0x1p56, 1.0, 0x1p56, 0.0};
    double result[4];
    xtract_context *ctx = xtract_context_new(4);

    ASSERT_EQ(xtract_spectrum(ctx, data, 4, NULL, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 0x1p55);
    ASSERT_EQ(result[1], 0.0);
    ASSERT_EQ(result[2 + 1], -0.25);
    xtract_context_delete(ctx);
}

UTEST(vector, spectrum_of_single_cosine_peaks_at_cosine_frequency)
{
    const int N = 8;
    double data[8];
    double result[8] = {0};
    double sr = 8000.0;
    double argv[] = {sr / N, (double)XTRACT_POWER_SPECTRUM, 0.0};
    xtract_context *ctx = xtract_context_new(N);
    int n;

    for (n = 0; n < N; n++)
        data[n] = cos(2.0 * M_PI * 1.0 * n / N);

    ASSERT_EQ(xttest_spectrum(ctx, data, N, (int)argv[1], argv[0], result), XTRACT_SUCCESS);

    /* A unit cosine on bin 1 has magnitude 0.5 there, so power 0.25 */
    CHECK_REL(result[1], 0.25, 1e-12);
    CHECK_NEAR(result[0], 0.0, 1e-12);
    CHECK_NEAR(result[2], 0.0, 1e-12);
    CHECK_NEAR(result[3], 0.0, 1e-12);
    CHECK_REL(result[N / 2 + 1], sr / N, 1e-12);
    xtract_context_delete(ctx);
}

/* ===== xtract_hps ===== */

static const double HPS_HARMONICS = 3.0;

UTEST(scalar, hps_finds_fundamental_of_harmonic_signal)
{
    /* Coefficient m is bin m at frequency m * freq_res, as xtract_spectrum
     * gives it, so a 1000 Hz tone and its second and third harmonics sit at
     * coefficients 10, 20 and 30. */
    const int N = 256;
    const int M = N / 2;
    double data[256];
    double result = 0.0;
    double freq_res = 100.0;
    int i;

    memset(data, 0, sizeof(data));
    data[10] = 1.0;
    data[20] = 0.8;
    data[30] = 0.5;

    for (i = 0; i < M; i++)
        data[M + i] = i * freq_res;

    ASSERT_EQ(xtract_hps(NULL, data, N, &HPS_HARMONICS, &result), XTRACT_SUCCESS);

    CHECK_REL(result, 10.0 * freq_res, 1e-3);
}

/* Bins 10 Hz apart. The partials of a 100 Hz tone at harmonics 1, 2, 3, 4
 * and 6 give bin 20 the largest product of three harmonics (1 * 0.8 * 0.8
 * against 0.9 * 1 * 0.5 for bin 10), so 100 Hz rests on the octave rule */
static void hps_octave_spectrum(double *data, const int N)
{
    const int M = N / 2;
    int i;

    for (i = 0; i < M; i++)
    {
        data[i] = 1e-3;
        data[M + i] = 10.0 * i;
    }
    data[10] = 0.9;
    data[20] = 1.0;
    data[30] = 0.5;
    data[40] = 0.8;
    data[60] = 0.8;
}

UTEST(scalar, hps_takes_the_peak_near_half_the_chosen_bin_as_the_fundamental)
{
    double data[128];
    double harmonics = 3.0;
    double result = 0.0;

    hps_octave_spectrum(data, 128);
    ASSERT_EQ(xtract_hps(NULL, data, 128, &harmonics, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 100.0, 1e-12);
}

UTEST(scalar, hps_octave_rule_holds_beside_a_wide_peak_and_a_large_bin_above_it)
{
    double data[128];
    double harmonics = 3.0;
    double result = 0.0;

    hps_octave_spectrum(data, 128);
    data[19] = 0.5;
    data[21] = 0.5;
    data[61] = 0.95;
    ASSERT_EQ(xtract_hps(NULL, data, 128, &harmonics, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 100.0, 1e-12);
}

UTEST(scalar, hps_keeps_the_chosen_bin_when_the_peak_below_is_weak)
{
    double data[128];
    double harmonics = 3.0;
    double result = 0.0;

    hps_octave_spectrum(data, 128);
    data[10] = 0.19;
    ASSERT_EQ(xtract_hps(NULL, data, 128, &harmonics, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 200.0, 1e-12);
}

/* Edits to the spectrum of hps_octave_spectrum, whose bin 20 has the largest
 * product and whose peak below it is 0.9 at bin 10, and the fundamental
 * found */
UTEST(scalar, hps_octave_rule_limits)
{
    struct
    {
        int bins[3];
        double magnitudes[3];
        double expected;
    } cases[] = {
        {{20, 10, -1}, {0.5, 0.1, 0.0}, 200.0},  /* exactly a fifth of the chosen bin */
        {{20, 10, -1}, {0.5, 0.15, 0.0}, 100.0}, /* three tenths of the chosen bin */
        {{10, 8, -1}, {1e-3, 0.9, 0.0}, 200.0},  /* a peak at exactly 0.4 of 200 Hz */
        {{10, 12, -1}, {1e-3, 0.9, 0.0}, 200.0}, /* a peak at exactly 0.6 of 200 Hz */
        {{5, -1, -1}, {0.9, 0.0, 0.0}, 200.0},   /* two equal peaks: the first, at 50 Hz */
        {{0, -1, -1}, {2.0, 0.0, 0.0}, 100.0},   /* a DC bin above every peak */
        {{9, -1, -1}, {0.9, 0.0, 0.0}, 95.0},    /* equal bins at 90 and 100 Hz */
        {{10, 11, 12}, {1e-3, 0.9, 0.9}, 200.0}, /* equal bins at 110 and 120 Hz */
    };
    double ramp[11] = {0.30, 0.29, 0.28, 0.27, 0.26, 0.25, 0.24, 0.23, 0.22, 0.20, 0.20};
    double data[128];
    double harmonics = 3.0;
    double result = 0.0;
    int c, e;

    for (c = 0; c < (int)(sizeof(cases) / sizeof(cases[0])); c++)
    {
        hps_octave_spectrum(data, 128);
        for (e = 0; e < 3 && cases[c].bins[e] >= 0; e++)
            data[cases[c].bins[e]] = cases[c].magnitudes[e];
        ASSERT_EQ(xtract_hps(NULL, data, 128, &harmonics, &result), XTRACT_SUCCESS);
        CHECK_REL(result, cases[c].expected, 1e-12);
    }

    /* A falling slope with two equal bins at 90 and 100 Hz has no peak */
    hps_octave_spectrum(data, 128);
    for (e = 0; e < 11; e++)
        data[e] = ramp[e];
    ASSERT_EQ(xtract_hps(NULL, data, 128, &harmonics, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 200.0, 1e-12);

    /* Equal bins from DC to 100 Hz have nothing below them */
    hps_octave_spectrum(data, 128);
    for (e = 0; e <= 10; e++)
        data[e] = 0.5;
    ASSERT_EQ(xtract_hps(NULL, data, 128, &harmonics, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 200.0, 1e-12);
}

UTEST(scalar, hps_floors_an_empty_bin_beside_a_subnormal_peak)
{
    /* DBL_EPSILON times the largest magnitude rounds to 0 here, so the floor
     * of an empty bin has to be finite without it */
    double data[16] = {0};
    const double harmonics = 3.0;
    double result = -1.0;
    int i;

    for (i = 0; i < 8; i++)
        data[8 + i] = i;
    data[2] = data[4] = data[6] = 0x1p-1023;
    ASSERT_EQ(xtract_hps(NULL, data, 16, &harmonics, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 2.0);
}

UTEST(scalar, hps_moves_half_a_bin_towards_an_equal_neighbour_when_the_logs_cross_a_power_of_two)
{
    /* Bin 3 is chosen and its upper neighbour equals it, so the vertex is
     * exactly half a bin above it. The log magnitudes of the two are just
     * above 512 and that of the lower neighbour just below it */
    const double peak = 0x1.9476504ba852fp+738;
    double data[16] = {0.0, 0.0, 0x1.9476504ba7e12p+738, peak, peak, 0.0, peak, 0.0, 0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0};
    const double harmonics = 2.0;
    double result = 0.0;

    ASSERT_EQ(xtract_hps(NULL, data, 16, &harmonics, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 3.5);
}

UTEST(scalar, hps_considers_the_highest_fundamental_whose_harmonics_fit)
{
    /* With 128 coefficients and three harmonics, bin 42 is the highest
     * fundamental whose third harmonic, bin 126, is in the spectrum */
    const int N = 256;
    const int M = N / 2;
    double data[256];
    double result = 0.0;
    int i;

    memset(data, 0, sizeof(data));
    data[42] = 1.0;
    data[84] = 0.8;
    data[126] = 0.5;
    for (i = 0; i < M; i++)
        data[M + i] = i * 100.0;

    ASSERT_EQ(xtract_hps(NULL, data, N, &HPS_HARMONICS, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 4200.0, 1e-3);
}

UTEST(scalar, hps_chooses_the_larger_of_two_products_that_differ_in_their_last_digits)
{
    /* With two harmonics the products of bins 1 and 2 share bin 2, and bin 4
     * is a few steps of a double above bin 1, so the product of bin 2 is the
     * larger by less than a part in 10^14. Bin 1 is below bin 2, so it is no
     * peak below the chosen bin */
    double data[12] = {0.0, 3.0, 4.0, 0.5, 3.0, 0.5, 0.0, 1.0, 2.0, 3.0, 4.0, 5.0};
    const double harmonics = 2.0;
    double result = 0.0;
    int step;

    for (step = 0; step < 6; step++)
        data[4] = nextafter(data[4], INFINITY);

    ASSERT_EQ(xtract_hps(NULL, data, 12, &harmonics, &result), XTRACT_SUCCESS);
    ASSERT_GT(result, 1.5);
    ASSERT_LT(result, 2.5);
}

UTEST(scalar, hps_does_not_consider_a_fundamental_whose_last_harmonic_is_past_the_spectrum)
{
    /* With 9 coefficients and three harmonics, bin 3 is not a candidate:
     * its third harmonic would be bin 9. Its first two harmonics, bins 3 and
     * 6, are the largest in the spectrum, and the product of each candidate
     * is smaller than theirs would be with an empty third harmonic */
    double data[18] = {0.0, 1e-9, 1e-9, 1.0, 0.0, 0.0, 0.8, 0.0, 0.0, 0.0, 100.0, 200.0, 300.0, 400.0, 500.0, 600.0, 700.0, 800.0};
    double result = 0.0;

    ASSERT_EQ(xtract_hps(NULL, data, 18, &HPS_HARMONICS, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 100.0, 1e-9);
}

UTEST(scalar, hps_refuses_a_spectrum_in_which_fewer_than_two_fundamentals_have_their_harmonics)
{
    /* With three harmonics, 2 coefficients fit no bin with its harmonics.
     * 4 coefficients fit bin 1 alone, with its
     * harmonics at bins 2 and 3, which leaves nothing to choose between.
     * 6 coefficients still fit bin 1 alone: the third harmonic of bin 2 would
     * be bin 6. 7 coefficients fit bins 1 and 2. */
    double two[4] = {0.0, 1.0, 0.0, 100.0};
    double four[8] = {0.0, 1.0, 0.8, 0.5, 0.0, 100.0, 200.0, 300.0};
    double six[12] = {0.0, 1.0, 0.8, 0.5, 0.1, 0.1, 0.0, 100.0, 200.0, 300.0, 400.0, 500.0};
    double seven[14] = {0.0, 0.1, 1.0, 0.1, 0.8, 0.0, 0.5, 0.0, 100.0, 200.0, 300.0, 400.0, 500.0, 600.0};
    double result = 999.0;

    ASSERT_EQ(xtract_hps(NULL, two, 4, &HPS_HARMONICS, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = 999.0;
    ASSERT_EQ(xtract_hps(NULL, four, 8, &HPS_HARMONICS, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = 999.0;
    ASSERT_EQ(xtract_hps(NULL, six, 12, &HPS_HARMONICS, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_hps(NULL, seven, 14, &HPS_HARMONICS, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 200.0, 1e-9);
}

UTEST(scalar, hps_has_no_result_when_the_fundamental_it_chooses_is_empty)
{
    /* With three harmonics, 7 coefficients fit bins 1 and 2, and bin 5 is a
     * harmonic of neither, so they score the same and bin 1 is chosen */
    double data[14] = {0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 100.0, 200.0, 300.0, 400.0, 500.0, 600.0};
    double result = 999.0;

    ASSERT_EQ(xtract_hps(NULL, data, 14, &HPS_HARMONICS, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, hps_through_xtract_spectrum_finds_the_correct_bin)
{
    /* A harmonic tone through xtract_spectrum. The fundamental is placed on
     * a bin centre so the answer is exact. */
    const int N = 512;
    const int M = N / 2;
    const double sr = 44100.0;
    const double q = sr / N;
    const double f0 = 20.0 * q;
    double signal[512], windowed[512], spectrum[512];
    xtract_window *window = xtract_init_window(N, XTRACT_HANN);
    xtract_context *ctx = xtract_context_new(N);
    double argv[3] = {q, XTRACT_MAGNITUDE_SPECTRUM, 0};
    double result = 0.0;
    int n, k, rv;

    ASSERT_TRUE(window != NULL);
    for (n = 0; n < N; n++)
    {
        signal[n] = 0.0;
        for (k = 1; k <= 4; k++)
            signal[n] += sin(2.0 * M_PI * k * f0 * n / sr + 0.3 * k) / k;
    }
    xtract_windowed(NULL, signal, N, window, windowed);
    xttest_spectrum(ctx, windowed, N, (int)argv[1], argv[0], spectrum);

    rv = xtract_hps(NULL, spectrum, N, &HPS_HARMONICS, &result);

    ASSERT_EQ(rv, XTRACT_SUCCESS);
    ASSERT_TRUE(fabs(result - f0) < 0.01 * q);
    (void)M;
    xtract_context_delete(ctx);
    xtract_free_window(window);
}

UTEST(scalar, hps_interpolates_a_fundamental_between_bins)
{
    /* The fundamental sits 0.3 of a bin above a bin centre. Without
     * interpolation the answer is the bin centre, 0.3 q away; with it the
     * error is a fraction of that. */
    const int N = 512;
    const double sr = 44100.0;
    const double q = sr / N;
    const double f0 = 20.3 * q;
    double signal[512], windowed[512], spectrum[512];
    xtract_window *window = xtract_init_window(N, XTRACT_HANN);
    xtract_context *ctx = xtract_context_new(N);
    double argv[3] = {q, XTRACT_MAGNITUDE_SPECTRUM, 0};
    double result = 0.0;
    int n, k, rv;

    ASSERT_TRUE(window != NULL);
    for (n = 0; n < N; n++)
    {
        signal[n] = 0.0;
        for (k = 1; k <= 4; k++)
            signal[n] += sin(2.0 * M_PI * k * f0 * n / sr + 0.7 * k) / k;
    }
    xtract_windowed(NULL, signal, N, window, windowed);
    xttest_spectrum(ctx, windowed, N, (int)argv[1], argv[0], spectrum);

    rv = xtract_hps(NULL, spectrum, N, &HPS_HARMONICS, &result);

    ASSERT_EQ(rv, XTRACT_SUCCESS);
    ASSERT_TRUE(fabs(result - f0) < 0.05 * q);
    xtract_context_delete(ctx);
    xtract_free_window(window);
}

UTEST(scalar, hps_interpolates_half_a_bin_towards_a_neighbour_level_with_the_fundamental)
{
    /* Bins 3, 6 and 9 hold 1 and so does bin 4, whose own harmonics are
     * empty. The parabola through the log magnitudes at bins 2 to 4 has its
     * vertex half way between bins 3 and 4 */
    double data[64] = {0};
    double result = 0.0;
    int i;

    for (i = 0; i < 32; i++)
        data[32 + i] = i;
    data[3] = data[4] = data[6] = data[9] = 1.0;
    ASSERT_EQ(xtract_hps(NULL, data, 64, &HPS_HARMONICS, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 3.5);
}

UTEST(scalar, hps_harmonic_count_recovers_a_tone_with_a_missing_second_harmonic)
{
    /* q = 100 Hz. A weak fundamental at 1000 Hz (coefficient 10) whose
     * second harmonic is only leakage, with the third to sixth
     * harmonics present. With three terms the octave at 2000 Hz has the
     * largest product, its own harmonics at 4000 and 6000 Hz being strong,
     * and the peak at 1000 Hz, half its frequency and fifty times its
     * magnitude, is taken as the fundamental; with five terms the octave's
     * fourth and fifth harmonics are empty and the true fundamental has the
     * largest product. */
    const int N = 512;
    const int M = N / 2;
    double data[512];
    double result = 0.0;
    double harmonics;
    int i;

    memset(data, 0, sizeof(data));
    data[10] = 0.05;
    data[20] = 1e-3;
    data[30] = 1.0;
    data[40] = 1.0;
    data[50] = 1.0;
    data[60] = 1.0;
    for (i = 0; i < M; i++)
        data[M + i] = i * 100.0;

    harmonics = 3.0;
    ASSERT_EQ(xtract_hps(NULL, data, N, &harmonics, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1000.0, 1e-3);

    harmonics = 5.0;
    ASSERT_EQ(xtract_hps(NULL, data, N, &harmonics, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1000.0, 1e-3);

    harmonics = 1.0;
    ASSERT_EQ(xtract_hps(NULL, data, N, &harmonics, &result), XTRACT_ARGUMENT_ERROR);
    harmonics = 17.0;
    ASSERT_EQ(xtract_hps(NULL, data, N, &harmonics, &result), XTRACT_ARGUMENT_ERROR);
}

UTEST(scalar, hps_rejects_a_non_uniform_frequency_grid)
{
    double data[64] = {0};
    double result = 999.0;

    data[5] = 1.0;
    /* freqs[1] <= freqs[0] cannot be a bin grid */
    data[32] = 100.0;
    data[33] = 100.0;

    ASSERT_EQ(xtract_hps(NULL, data, 64, &HPS_HARMONICS, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, hps_rejects_a_grid_of_zeros_and_one_off_its_steps_by_a_ten_thousandth)
{
    double data[64] = {0};
    double result = 999.0;
    int i;

    data[5] = 1.0;
    ASSERT_EQ(xtract_hps(NULL, data, 64, &HPS_HARMONICS, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    for (i = 0; i < 32; i++)
        data[32 + i] = 0.001 * i;
    data[42] += 1e-7;
    result = 999.0;
    ASSERT_EQ(xtract_hps(NULL, data, 64, &HPS_HARMONICS, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, hps_takes_a_frequency_a_billionth_of_a_step_from_its_place_and_rejects_one_further)
{
    /* A billionth of this step, 1e9 / 2^20 Hz, rounds to exactly 2^-20 */
    const double step = 1e9 / 1048576.0;
    double data[64] = {0};
    double result;
    int i;

    data[5] = 1.0;
    data[10] = 0.8;
    data[15] = 0.5;
    for (i = 0; i < 32; i++)
        data[32 + i] = i * step;
    data[34] += ldexp(1.0, -20);
    ASSERT_EQ(xtract_hps(NULL, data, 64, &HPS_HARMONICS, &result), XTRACT_SUCCESS);
    data[34] += ldexp(1.0, -20);
    ASSERT_EQ(xtract_hps(NULL, data, 64, &HPS_HARMONICS, &result), XTRACT_ARGUMENT_ERROR);
}

UTEST(scalar, hps_rejects_the_grid_of_a_silent_spectrum)
{
    double data[64] = {0};
    double result = 999.0;
    int i;

    for (i = 0; i < 32; i++)
        data[32 + i] = (i + 1) * 100.0;
    ASSERT_EQ(xtract_hps(NULL, data, 64, &HPS_HARMONICS, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, hps_rejects_a_grid_whose_step_is_infinite)
{
    double pair[4] = {1.0, 0.0, 0.0, INFINITY};
    double data[64] = {0};
    double result = 999.0;
    int i;

    ASSERT_EQ(xtract_hps(NULL, pair, 4, &HPS_HARMONICS, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);

    data[5] = 1.0;
    for (i = 2; i < 32; i++)
        data[32 + i] = i * 100.0;
    data[33] = INFINITY;
    result = 999.0;
    ASSERT_EQ(xtract_hps(NULL, data, 64, &HPS_HARMONICS, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, hps_rejects_a_grid_that_does_not_start_at_zero)
{
    static const int starts[] = {1, 2, -1};
    double data[64] = {0};
    double result;
    size_t s;
    int i;

    data[5] = 1.0;
    for (s = 0; s < sizeof(starts) / sizeof(starts[0]); s++)
    {
        for (i = 0; i < 32; i++)
            data[32 + i] = (i + starts[s]) * 100.0;
        result = 999.0;
        ASSERT_EQ(xtract_hps(NULL, data, 64, &HPS_HARMONICS, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
    }
}

UTEST(scalar, hps_rejects_a_grid_that_holds_nan)
{
    static const int places[] = {0, 1, 20};
    double data[64];
    double result;
    size_t p;
    int i;

    for (p = 0; p < sizeof(places) / sizeof(places[0]); p++)
    {
        memset(data, 0, sizeof(data));
        data[5] = 1.0;
        for (i = 0; i < 32; i++)
            data[32 + i] = i * 100.0;
        data[32 + places[p]] = NAN;
        result = 999.0;
        ASSERT_EQ(xtract_hps(NULL, data, 64, &HPS_HARMONICS, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
    }
}

UTEST(scalar, hps_rejects_a_grid_that_changes_spacing_after_the_first_two_bins)
{
    double data[64] = {0};
    double result = 999.0;
    int i;

    data[5] = 1.0;
    for (i = 0; i < 32; i++)
        data[32 + i] = i * 100.0;
    /* Valid so far; break the spacing further along */
    data[32 + 20] = 2150.0;

    ASSERT_EQ(xtract_hps(NULL, data, 64, &HPS_HARMONICS, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, hps_rejects_a_fractional_or_non_finite_harmonic_count)
{
    double data[64] = {0};
    double result = 999.0;
    double harmonics;
    int i;

    data[5] = 1.0;
    data[10] = 0.8;
    data[15] = 0.5;
    for (i = 0; i < 32; i++)
        data[32 + i] = i * 1000.0;

    harmonics = 2.9;
    ASSERT_EQ(xtract_hps(NULL, data, 64, &harmonics, &result), XTRACT_ARGUMENT_ERROR);
    harmonics = NAN;
    ASSERT_EQ(xtract_hps(NULL, data, 64, &harmonics, &result), XTRACT_ARGUMENT_ERROR);
    harmonics = INFINITY;
    ASSERT_EQ(xtract_hps(NULL, data, 64, &harmonics, &result), XTRACT_ARGUMENT_ERROR);
    harmonics = 3.0;
    ASSERT_EQ(xtract_hps(NULL, data, 64, &harmonics, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 5000.0, 1e-3);
}

UTEST(scalar, hps_refuses_a_magnitude_below_0_or_a_nan_in_any_bin)
{
    const double outside[2] = {-0x1p-1074, NAN};
    double harmonics = 2.0;
    int i, at, n;

    for (at = 0; at < 8; at++)
        for (i = 0; i < 2; i++)
        {
            double data[16] = {0.0, 1.0, 4.0, 1.0, 2.0, 1.0, 1.0, 1.0};
            double result = 1.0;

            for (n = 0; n < 8; n++)
                data[8 + n] = 10.0 * n;
            data[at] = outside[i];
            ASSERT_EQ(xtract_hps(NULL, data, 16, &harmonics, &result), XTRACT_ARGUMENT_ERROR);
            ASSERT_EQ(result, 0.0);
            data[at] = -0.0;
            ASSERT_EQ(xtract_hps(NULL, data, 16, &harmonics, &result), XTRACT_SUCCESS);
        }
}

UTEST(scalar, hps_rejects_a_null_argv)
{
    double data[64] = {0};
    double result = 999.0;
    int i;

    data[5] = 1.0;
    data[10] = 0.8;
    data[15] = 0.5;
    for (i = 0; i < 32; i++)
        data[32 + i] = i * 1000.0;

    ASSERT_EQ(xtract_hps(NULL, data, 64, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

/* ===== xtract_lpc known values ===== */

UTEST(vector, lpc_rejects_fewer_than_two_autocorrelation_values)
{
    double data[2] = {1.0, 0.5};
    double result[2] = {-1.0, -1.0};

    ASSERT_EQ(xtract_lpc(NULL, data, 0, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_lpc(NULL, data, 1, NULL, result), XTRACT_ARGUMENT_ERROR);
    CHECK_REL(result[0], -1.0, EPSILON);
    /* N = 2: one reflection coefficient, -r[1] / r[0] = -0.5 */
    ASSERT_EQ(xtract_lpc(NULL, data, 2, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], -0.5, EPSILON);
}

UTEST(vector, lpc_has_no_result_for_a_singular_autocorrelation)
{
    /* A constant series is predicted exactly after one coefficient: the
     * prediction error is 0 and the second coefficient is undefined */
    double singular[3] = {1.0, 1.0, 1.0};
    double silent[3] = {0.0, 0.0, 0.0};
    double result[4] = {-1.0, -1.0, -1.0, -1.0};
    int n;

    ASSERT_EQ(xtract_lpc(NULL, singular, 3, NULL, result), XTRACT_NO_RESULT);
    for (n = 0; n < 4; n++)
        ASSERT_EQ(result[n], 0.0);
    ASSERT_EQ(xtract_lpc(NULL, silent, 3, NULL, result), XTRACT_NO_RESULT);
}

UTEST(vector, lpc_has_no_result_when_the_prediction_error_turns_negative)
{
    /* No series has this autocorrelation: the fourth reflection coefficient
     * is about 1.39, so the prediction error after it is negative */
    double autocorr[6] = {1.0, 0.9, 0.7, 0.55, 0.4, 0.3};
    double result[10];

    ASSERT_EQ(xtract_lpc(NULL, autocorr, 6, NULL, result), XTRACT_NO_RESULT);
    ASSERT_EQ(result[0], 0.0);
}

UTEST(vector, lpc_with_an_exact_last_coefficient_succeeds)
{
    /* The prediction error reaches 0 only after the last coefficient */
    double data[2] = {1.0, 1.0};
    double result[2];

    ASSERT_EQ(xtract_lpc(NULL, data, 2, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], -1.0, 1e-12);
    CHECK_REL(result[1], -1.0, 1e-12);
}

UTEST(vector, lpc_of_simple_autocorrelation_sequence)
{
    /* For a first-order AR process with coefficient a = 0.5:
     * Autocorrelation: r[0] = 1, r[1] = 0.5
     * Levinson-Durbin: ref[0] = -r[1]/r[0] = -0.5
     * lpc[0] = -0.5
     * error = r[0] * (1 - ref[0]^2) = 1 * 0.75 = 0.75
     *
     * Input to xtract_lpc is the autocorrelation sequence.
     * N = number of autocorrelation values
     * Result = [N-1 reflection coefficients | N-1 LPC coefficients] */
    double autocorr[] = {1.0, 0.5};
    double result[2] = {0}; /* 1 reflection coefficient + 1 LPC coefficient */
    int rv;

    rv = xtract_lpc(NULL, autocorr, 2, NULL, result);
    ASSERT_EQ(rv, XTRACT_SUCCESS);

    /* ref[0] = -0.5 */
    CHECK_REL(result[0], -0.5, 1e-10);
    /* lpc[0] = -0.5 */
    CHECK_REL(result[1], -0.5, 1e-10);
}

UTEST(vector, lpc_of_2nd_order)
{
    /* Autocorrelation: r[0]=1, r[1]=0.5, r[2]=0.3
     * Iteration 0: ref[0] = -r[1]/r[0] = -0.5, lpc[0] = -0.5
     *   error = 1 * (1 - 0.25) = 0.75
     * Iteration 1: r = -r[2] - lpc[0]*r[1] = -0.3 + 0.25 = -0.05
     *   ref[1] = -0.05 / 0.75 = -1/15, lpc[1] = -1/15
     *   Inner loop: i/2=0, doesn't run
     *   i%2=1: lpc[0] += lpc[0]*r = -0.5 + (-0.5)*(-1/15) = -7/15
     * Note: the Levinson-Durbin bug (line 849) only manifests for order >= 3 */
    double autocorr[] = {1.0, 0.5, 0.3};
    double result[4] = {0}; /* 2 ref + 2 LPC */
    int rv;

    rv = xtract_lpc(NULL, autocorr, 3, NULL, result);
    ASSERT_EQ(rv, XTRACT_SUCCESS);

    /* ref[0] = -0.5, ref[1] = -1/15 */
    CHECK_REL(result[0], -0.5, 1e-10);
    CHECK_REL(result[1], -1.0 / 15.0, 1e-10);

    /* lpc[0] = -7/15, lpc[1] = -1/15 */
    CHECK_REL(result[2], -7.0 / 15.0, 1e-10);
    CHECK_REL(result[3], -1.0 / 15.0, 1e-10);
}

/* ===== xtract_lpc 3rd order Levinson-Durbin ===== */

UTEST(vector, lpc_3rd_order_coefficients_should_be_correct)
{
    /* Autocorrelation: r[0]=1, r[1]=0.9, r[2]=0.8, r[3]=0.7
     * The standard Levinson-Durbin recursion gives the prediction
     * coefficients [-0.944444, 0.0, 0.055556]. At iteration i=2 the inner
     * loop runs for j=0 and must add to lpc[0], keeping its previous value. */
    double autocorr[] = {1.0, 0.9, 0.8, 0.7};
    double result[6] = {0}; /* 3 ref + 3 LPC */
    int rv;

    rv = xtract_lpc(NULL, autocorr, 4, NULL, result);
    ASSERT_EQ(rv, XTRACT_SUCCESS);

    CHECK_REL(result[3], -0.9444444444, 1e-6);
    CHECK_NEAR(result[4], 0.0, 1e-6);
    CHECK_REL(result[5], 0.0555555556, 1e-6);
}

UTEST(vector, lpc_5th_order_matches_a_textbook_levinson_durbin_recursion)
{
    /* Five reflection and five prediction coefficients from six
     * autocorrelation lags, checked against the recursion written out in
     * its textbook form: at each order the reflection coefficient is
     * minus the prediction error of the previous coefficients on the new
     * lag over the residual energy, and the earlier coefficients are
     * updated pairwise. The pairwise update only involves two distinct
     * indices from the fourth order on, which is why a fifth-order case
     * is needed. */
    const int p = 5;
    double autocorr[6] = {1.0, 0.7, 0.3, -0.1, -0.3, -0.35};
    double a[6] = {0};
    double ref[5];
    double energy = autocorr[0];
    double result[10];
    int i, j;

    for (i = 1; i <= p; i++)
    {
        double acc = autocorr[i];
        double k;
        double updated[6];

        for (j = 1; j < i; j++)
            acc += a[j] * autocorr[i - j];
        k = -acc / energy;
        ref[i - 1] = k;
        for (j = 1; j < i; j++)
            updated[j] = a[j] + k * a[i - j];
        for (j = 1; j < i; j++)
            a[j] = updated[j];
        a[i] = k;
        energy *= 1.0 - k * k;
    }

    ASSERT_EQ(xtract_lpc(NULL, autocorr, p + 1, NULL, result), XTRACT_SUCCESS);
    for (i = 0; i < p; i++)
    {
        CHECK_NEAR(result[i], ref[i], 1e-12);
        CHECK_NEAR(result[p + i], a[i + 1], 1e-12);
    }
}

/* ===== xtract_init_bark ===== */

UTEST(vector, init_bark_starts_each_band_at_the_first_bin_at_or_above_its_edge)
{
    static const ptrdiff_t expected_1024_44100[XTRACT_BARK_BANDS] = {
        0, 3, 5, 7, 10, 12, 15, 18, 22, 26, 30, 35, 40, 47, 54,
        63, 74, 86, 103, 124, 149, 179, 221, 279, 360, 477};
    static const ptrdiff_t expected_2048_48000[XTRACT_BARK_BANDS] = {
        0, 5, 9, 13, 18, 22, 27, 33, 40, 47, 55, 64, 74, 86, 99,
        116, 135, 158, 188, 227, 274, 329, 406, 512, 662, 875};
    ptrdiff_t band_limits[XTRACT_BARK_BANDS];
    int i;

    xtract_init_bark(1024, 44100.0, band_limits);
    for (i = 0; i < XTRACT_BARK_BANDS; i++)
        ASSERT_EQ(band_limits[i], expected_1024_44100[i]);

    xtract_init_bark(2048, 48000.0, band_limits);
    for (i = 0; i < XTRACT_BARK_BANDS; i++)
        ASSERT_EQ(band_limits[i], expected_2048_48000[i]);
}

UTEST(vector, init_bark_starts_a_band_whose_edge_lies_on_a_bin_at_that_bin)
{
    ptrdiff_t band_limits[XTRACT_BARK_BANDS];

    ASSERT_EQ(xtract_init_bark(3000, 30000.0, band_limits), XTRACT_SUCCESS);
    ASSERT_EQ(band_limits[1], 10);
    ASSERT_EQ(band_limits[5], 51);
    ASSERT_EQ(band_limits[XTRACT_BARK_BANDS - 1], 2050);
    ASSERT_EQ(xtract_init_bark(3000, 7000.0, band_limits), XTRACT_SUCCESS);
    ASSERT_EQ(band_limits[6], 270);
    ASSERT_EQ(band_limits[7], 330);
    ASSERT_EQ(xtract_init_bark(480000, 48000.0, band_limits), XTRACT_SUCCESS);
    ASSERT_EQ(band_limits[1], 1000);
    ASSERT_EQ(band_limits[XTRACT_BARK_BANDS - 1], 205000);
}

UTEST(vector, init_bark_rejects_a_transform_size_below_2)
{
    ptrdiff_t band_limits[XTRACT_BARK_BANDS];

    band_limits[XTRACT_BARK_BANDS - 1] = -7;
    ASSERT_EQ(xtract_init_bark(1, 44100.0, band_limits), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_init_bark(0, 44100.0, band_limits), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_init_bark(-1024, 44100.0, band_limits), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(band_limits[XTRACT_BARK_BANDS - 1], -7);
    ASSERT_EQ(xtract_init_bark(2, 44100.0, band_limits), XTRACT_SUCCESS);
    ASSERT_EQ(band_limits[XTRACT_BARK_BANDS - 1], 1);
}

UTEST(vector, init_bark_rejects_a_sample_rate_that_is_not_finite_and_above_0)
{
    ptrdiff_t band_limits[XTRACT_BARK_BANDS];

    band_limits[0] = -7;
    band_limits[XTRACT_BARK_BANDS - 1] = -7;
    ASSERT_EQ(xtract_init_bark(1024, 0.0, band_limits), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_init_bark(1024, -0.0, band_limits), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_init_bark(1024, -44100.0, band_limits), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_init_bark(1024, NAN, band_limits), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_init_bark(1024, INFINITY, band_limits), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(band_limits[0], -7);
    ASSERT_EQ(band_limits[XTRACT_BARK_BANDS - 1], -7);
}

UTEST(vector, init_bark_rejects_a_sample_rate_too_low_for_the_highest_limit_to_be_a_length)
{
    /* The highest band starts at 20500 Hz, which is bin 20500 / sr * N. The
     * limit is compared with XTRACT_MAX_LENGTH as a double */
    const double largest = (double)XTRACT_MAX_LENGTH;
    const double rate_for_the_largest_bin = 2.0 * 20500.0 / largest;
    const double rate_for_twice_that_bin = 2.0 * 20500.0 / (2.0 * largest);
    ptrdiff_t band_limits[XTRACT_BARK_BANDS];

    band_limits[0] = -7;
    ASSERT_EQ(xtract_init_bark(2, rate_for_twice_that_bin, band_limits), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_init_bark(1024, DBL_MIN, band_limits), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(band_limits[0], -7);
    ASSERT_EQ(xtract_init_bark(2, rate_for_the_largest_bin, band_limits), XTRACT_SUCCESS);
    ASSERT_EQ(band_limits[0], 0);
    ASSERT_EQ(band_limits[XTRACT_BARK_BANDS - 1], XTRACT_MAX_LENGTH);
}

UTEST(vector, init_bark_accepts_the_largest_length)
{
    ptrdiff_t band_limits[XTRACT_BARK_BANDS];

    ASSERT_EQ(xtract_init_bark(XTRACT_MAX_LENGTH, 41000.0, band_limits), XTRACT_SUCCESS);
    ASSERT_EQ(band_limits[XTRACT_BARK_BANDS - 1], XTRACT_MAX_LENGTH / 2);
}

/* ===== xtract_bark_coefficients ===== */

/* A 1024-point block at 44.1 kHz carries a DC offset and five cosines placed
 * on exact bins, so the magnitude spectrum is zero except at bin 0 and those
 * bins, where it holds the offset and half of each amplitude. The bins
 * are chosen against the band limits pinned above: 2 is the last bin of band 0,
 * 5 the first of band 2, 11 lies inside band 4, 400 inside band 24 and 500 in
 * the last band, which runs to the end of the spectrum. */
#define BARK_N 1024
#define BARK_M (BARK_N / 2)
static const double BARK_SR = 44100.0;
static const double BARK_DC = 0.3;
static const int BARK_BIN[5] = {2, 5, 11, 400, 500};
static const double BARK_AMP[5] = {0.2, 0.4, 0.6, 0.8, 1.0};
static const int BARK_BAND[5] = {0, 2, 4, 24, 25};

UTEST(vector, bark_coefficients_sum_the_bins_of_a_spectrum)
{
    double signal[BARK_N];
    double spectrum[BARK_N];
    double argv[3];
    ptrdiff_t band_limits[XTRACT_BARK_BANDS];
    double result[XTRACT_BARK_BANDS];
    double expected[XTRACT_BARK_BANDS] = {0.0};
    xtract_context *ctx = xtract_context_new(BARK_N);
    int n, i;

    for (n = 0; n < BARK_N; n++)
    {
        signal[n] = BARK_DC;
        for (i = 0; i < 5; i++)
            signal[n] += BARK_AMP[i] * cos(2.0 * M_PI * BARK_BIN[i] * n / BARK_N);
    }
    expected[0] = BARK_DC;
    for (i = 0; i < 5; i++)
        expected[BARK_BAND[i]] += BARK_AMP[i] / 2.0;

    argv[0] = BARK_SR / BARK_N;
    argv[1] = XTRACT_MAGNITUDE_SPECTRUM;
    argv[2] = 0;
    ASSERT_EQ(xttest_spectrum(ctx, signal, BARK_N, (int)argv[1], argv[0], spectrum), XTRACT_SUCCESS);
    xtract_context_delete(ctx);

    ASSERT_EQ(xtract_init_bark(BARK_N, BARK_SR, band_limits), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_bark_coefficients(NULL, spectrum, BARK_M, band_limits, result), XTRACT_SUCCESS);

    for (i = 0; i < XTRACT_BARK_BANDS; i++)
        CHECK_NEAR(result[i], expected[i], 1e-9);
}

/* ===== xtract_loudness ===== */

UTEST(scalar, loudness_of_uniform_bark_coefficients)
{
    double result = 0.0;
    double data[XTRACT_BARK_BANDS];
    int i;
    for (i = 0; i < XTRACT_BARK_BANDS; i++)
        data[i] = 1.0;

    ASSERT_EQ(xtract_loudness(NULL, data, XTRACT_BARK_BANDS, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 24.0, 1e-6);
}

UTEST(scalar, loudness_sums_no_coefficient_after_the_first_n)
{
    double data[] = {1.0, 1.0, 1.0};
    double result = 0.0;

    ASSERT_EQ(xtract_loudness(NULL, data, 2, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 2.0);
}

UTEST(scalar, loudness_sums_no_band_after_the_24th)
{
    double data[XTRACT_BARK_BANDS] = {0};
    double result = 0.0;

    data[23] = 1.0;
    ASSERT_EQ(xtract_loudness(NULL, data, XTRACT_BARK_BANDS, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 1.0);

    data[24] = 3.0;
    data[25] = 5.0;
    ASSERT_EQ(xtract_loudness(NULL, data, XTRACT_BARK_BANDS, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 1.0);
    ASSERT_EQ(xtract_loudness(NULL, data, 25, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 1.0);

    data[23] = 0.0;
    ASSERT_EQ(xtract_loudness(NULL, data, XTRACT_BARK_BANDS, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, loudness_rejects_more_than_bark_bands_or_none_and_adds_nothing_for_a_coefficient_of_either_zero)
{
    double data[XTRACT_BARK_BANDS + 1];
    double result = 1.0;
    int i;

    for (i = 0; i <= XTRACT_BARK_BANDS; i++)
        data[i] = 1.0;

    ASSERT_EQ(xtract_loudness(NULL, data, XTRACT_BARK_BANDS + 1, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_loudness(NULL, data, 0, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);

    data[0] = -0.0;
    data[1] = 0.0;
    ASSERT_EQ(xtract_loudness(NULL, data, XTRACT_BARK_BANDS, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 22.0, 1e-6);
    ASSERT_EQ(xtract_loudness(NULL, data + 2, 1, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, 1e-6);
}

UTEST(scalar, loudness_and_sharpness_refuse_a_band_energy_below_0_or_a_nan_in_any_band)
{
    const double outside[2] = {-0x1p-1074, NAN};
    int i, at;

    for (at = 0; at < XTRACT_BARK_BANDS; at++)
        for (i = 0; i < 2; i++)
        {
            double data[XTRACT_BARK_BANDS] = {0.0};
            double result = 1.0;

            data[at] = outside[i];
            ASSERT_EQ(xtract_loudness(NULL, data, XTRACT_BARK_BANDS, NULL, &result), XTRACT_ARGUMENT_ERROR);
            ASSERT_EQ(result, 0.0);
            result = 1.0;
            ASSERT_EQ(xtract_sharpness(NULL, data, XTRACT_BARK_BANDS, NULL, &result), XTRACT_ARGUMENT_ERROR);
            ASSERT_EQ(result, 0.0);
        }
}

UTEST(scalar, sharpness_counts_a_band_of_either_zero_as_silent)
{
    double data[3] = {-0.0, 1.0, 0.0};
    double result = 0.0;

    ASSERT_EQ(xtract_sharpness(NULL, data, 3, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.22, 1e-12);
}

UTEST(vector, bark_coefficients_refuse_a_power_below_0_or_a_nan_in_any_bin_and_leave_the_result)
{
    const double outside[2] = {-0x1p-1074, NAN};
    ptrdiff_t limits[XTRACT_BARK_BANDS] = {0};
    int i, at, band;

    for (band = 1; band < XTRACT_BARK_BANDS; band++)
        limits[band] = 2;

    for (at = 0; at < 4; at++)
        for (i = 0; i < 2; i++)
        {
            double data[4] = {1.0, 2.0, 3.0, 4.0};
            double result[XTRACT_BARK_BANDS];

            for (band = 0; band < XTRACT_BARK_BANDS; band++)
                result[band] = -7.5;
            data[at] = outside[i];
            ASSERT_EQ(xtract_bark_coefficients(NULL, data, 4, limits, result), XTRACT_ARGUMENT_ERROR);
            for (band = 0; band < XTRACT_BARK_BANDS; band++)
                ASSERT_EQ(result[band], -7.5);
            data[at] = -0.0;
            ASSERT_EQ(xtract_bark_coefficients(NULL, data, 4, limits, result), XTRACT_SUCCESS);
        }
}

UTEST(scalar, loudness_of_silence_is_0)
{
    double result = 0.0;
    double data[XTRACT_BARK_BANDS] = {0};
    xtract_loudness(NULL, data, XTRACT_BARK_BANDS, NULL, &result);
    CHECK_NEAR(result, 0.0, 1e-10);
}

/* ===== xtract_spectral_standard_deviation ===== */

UTEST(scalar, spectral_standard_deviation_is_sqrt_variance)
{
    /* Reuse spectral_variance test: variance = 7500
     * stddev = sqrt(7500) ~= 86.6025 */
    double result = 0.0;
    double data[] = {1.0, 3.0, 100.0, 300.0};
    double argv[] = {7500.0}; /* spectral variance as input */
    xtract_spectral_standard_deviation(NULL, data, 4, argv, &result);
    CHECK_REL(result, sqrt(7500.0), 1e-6);
}

/* ===== xtract_sharpness ===== */

UTEST(scalar, sharpness_of_uniform_loudness_coefficients)
{
    /* sharpness is a weighted sum of specific loudness values.
     * With all-equal input, the result should be deterministic. */
    double result = 0.0;
    double data[XTRACT_BARK_BANDS];
    int i;
    for (i = 0; i < XTRACT_BARK_BANDS; i++)
        data[i] = 1.0;

    xtract_sharpness(NULL, data, XTRACT_BARK_BANDS, NULL, &result);
    ASSERT_GT(result, 0.0);
    ASSERT_TRUE(isfinite(result));
}

UTEST(scalar, sharpness_energy_in_single_low_band_gives_0_11_z)
{
    /* One non-zero band at index 4, i.e. Bark band z = 5 (bands are
     * numbered from 1). Specific loudness 1.0^0.23 = 1, total
     * loudness 1, g(z) = 1 below band 15, so per von Bismarck /
     * Peeters: sharpness = 0.11 * z * g(z) * N'(z) / N'_total
     *        = 0.11 * 5 = 0.55 */
    double result = 0.0;
    double data[XTRACT_BARK_BANDS] = {0};
    data[4] = 1.0;

    ASSERT_EQ(xtract_sharpness(NULL, data, XTRACT_BARK_BANDS, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.55, 1e-10);
}

UTEST(scalar, sharpness_counts_no_coefficient_after_the_first_n)
{
    double data[] = {1.0, 0.0, 1.0};
    double result = 0.0;

    ASSERT_EQ(xtract_sharpness(NULL, data, 2, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.11, 1e-12);
}

UTEST(scalar, sharpness_counts_no_band_after_the_24th)
{
    double data[XTRACT_BARK_BANDS] = {0};
    double result = 0.0, of_24_bands = 0.0;

    data[23] = 1.0;
    ASSERT_EQ(xtract_sharpness(NULL, data, XTRACT_BARK_BANDS, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.11 * 24.0 * 0.066 * exp(0.171 * 24.0), 1e-12);

    data[3] = 2.0;
    ASSERT_EQ(xtract_sharpness(NULL, data, 24, NULL, &of_24_bands), XTRACT_SUCCESS);
    data[24] = 3.0;
    data[25] = 5.0;
    ASSERT_EQ(xtract_sharpness(NULL, data, XTRACT_BARK_BANDS, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, of_24_bands);
    ASSERT_EQ(xtract_sharpness(NULL, data, 25, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, of_24_bands);

    data[3] = 0.0;
    data[23] = 0.0;
    result = 999.0;
    ASSERT_EQ(xtract_sharpness(NULL, data, XTRACT_BARK_BANDS, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, sharpness_is_invariant_to_overall_loudness_scaling)
{
    /* Sharpness is normalised by total loudness, so scaling every
     * band by the same factor must not change it. */
    double result = 0.0;
    double data[XTRACT_BARK_BANDS];
    double scaled[XTRACT_BARK_BANDS];
    double result_scaled = 0.0;
    int i;

    for (i = 0; i < XTRACT_BARK_BANDS; i++)
    {
        data[i] = 0.1 + 0.05 * i;
        scaled[i] = 16.0 * data[i];
    }

    xtract_sharpness(NULL, data, XTRACT_BARK_BANDS, NULL, &result);
    xtract_sharpness(NULL, scaled, XTRACT_BARK_BANDS, NULL, &result_scaled);
    CHECK_REL(result, result_scaled, 1e-10);
}

UTEST(scalar, sharpness_silent_input_yields_no_result)
{
    double result = 0.0;
    double data[XTRACT_BARK_BANDS] = {0};
    result = 999.0;

    ASSERT_EQ(xtract_sharpness(NULL, data, XTRACT_BARK_BANDS, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, sharpness_rejects_more_than_bark_bands_or_none)
{
    double data[XTRACT_BARK_BANDS + 1];
    double result = 1.0;
    int i;

    for (i = 0; i <= XTRACT_BARK_BANDS; i++)
        data[i] = 1.0;

    ASSERT_EQ(xtract_sharpness(NULL, data, XTRACT_BARK_BANDS + 1, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_sharpness(NULL, data, 0, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_sharpness(NULL, data, XTRACT_BARK_BANDS, NULL, &result), XTRACT_SUCCESS);
}

/* ===== Bug-specific tests ===== */

/* A four-bin spectrum and its moments computed the long way, so that the
 * skewness and kurtosis tests below do not share the library's arithmetic. */
static void four_bin_moments(double *data, double *spread, double *skew, double *kurt)
{
    const double amps[4] = {1.0, 3.0, 2.0, 0.5};
    const double freqs[4] = {100.0, 200.0, 300.0, 400.0};
    double sum = 0.0, m1 = 0.0, m2 = 0.0, m3 = 0.0, m4 = 0.0;
    double centroid;
    int n;

    for (n = 0; n < 4; n++)
    {
        data[n] = amps[n];
        data[4 + n] = freqs[n];
        sum += amps[n];
        m1 += freqs[n] * amps[n];
    }
    centroid = m1 / sum;
    for (n = 0; n < 4; n++)
    {
        const double d = freqs[n] - centroid;

        m2 += d * d * amps[n];
        m3 += d * d * d * amps[n];
        m4 += d * d * d * d * amps[n];
    }
    *spread = sqrt(m2 / sum);
    *skew = m3 / (sum * *spread * *spread * *spread);
    *kurt = m4 / (sum * *spread * *spread * *spread * *spread) - 3.0;
}

UTEST(scalar, spectral_skewness_and_kurtosis_match_the_standardised_moments)
{
    double data[8];
    double spread, skew, kurt, result;

    four_bin_moments(data, &spread, &skew, &kurt);

    ASSERT_EQ(xtract_spectral_skewness(NULL, data, 8, &spread, &result), XTRACT_SUCCESS);
    CHECK_REL(result, skew, 1e-12);
    ASSERT_EQ(xtract_spectral_kurtosis(NULL, data, 8, &spread, &result), XTRACT_SUCCESS);
    CHECK_REL(result, kurt, 1e-12);
}

UTEST(scalar, spectral_skewness_is_zero_for_a_symmetric_spectrum_and_signed_by_the_tail)
{
    double symmetric[8] = {1.0, 3.0, 3.0, 1.0, 100.0, 200.0, 300.0, 400.0};
    double right_tail[8] = {3.0, 1.0, 0.5, 0.25, 100.0, 200.0, 300.0, 400.0};
    double deviation;
    double result;

    deviation = sqrt((1.0 * 150.0 * 150.0 * 2 + 3.0 * 50.0 * 50.0 * 2) / 8.0);
    ASSERT_EQ(xtract_spectral_skewness(NULL, symmetric, 8, &deviation, &result), XTRACT_SUCCESS);
    CHECK_NEAR(result, 0.0, 1e-12);

    deviation = 80.0;
    ASSERT_EQ(xtract_spectral_skewness(NULL, right_tail, 8, &deviation, &result), XTRACT_SUCCESS);
    ASSERT_TRUE(result > 0.0);
}

UTEST(scalar, spectral_skewness_and_kurtosis_reject_a_negative_or_nan_deviation)
{
    double data[8] = {1.0, 3.0, 2.0, 0.5, 100.0, 200.0, 300.0, 400.0};
    double negative = -80.0;
    double nan = NAN;
    double result = 1.0;

    ASSERT_EQ(xtract_spectral_skewness(NULL, data, 8, &negative, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_spectral_skewness(NULL, data, 8, &nan, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_spectral_kurtosis(NULL, data, 8, &negative, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_spectral_kurtosis(NULL, data, 8, &nan, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_skewness_and_kurtosis_at_an_infinite_deviation_are_0_and_minus_3)
{
    /* The sum of the amplitudes times either weighted sum is above the
     * greatest double */
    double data[4] = {1e200, 2e200, 100.0, 200.0};
    double deviation = INFINITY;
    double result = 1.0;

    ASSERT_EQ(xtract_spectral_skewness(NULL, data, 4, &deviation, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_spectral_kurtosis(NULL, data, 4, &deviation, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, -3.0);
}

UTEST(scalar, spectral_moments_need_a_nonzero_spread_and_nonzero_amplitudes)
{
    double data[8] = {1.0, 3.0, 2.0, 0.5, 100.0, 200.0, 300.0, 400.0};
    double silent[8] = {0.0, 0.0, 0.0, 0.0, 100.0, 200.0, 300.0, 400.0};
    double zero_spread = 0.0;
    double spread = 80.0;
    double result = 1.0;

    ASSERT_EQ(xtract_spectral_skewness(NULL, data, 8, &zero_spread, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_spectral_kurtosis(NULL, data, 8, &zero_spread, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_spectral_skewness(NULL, silent, 8, &spread, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_spectral_kurtosis(NULL, silent, 8, &spread, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_skewness_result_should_not_scale_with_total_energy)
{
    /* Two spectra with identical shape but different total energy.
     * Spectral skewness is a shape measure, so scaling amplitudes
     * uniformly should not change the result. */
    double data1[] = {1.0, 2.0, 100.0, 200.0};
    double data2[] = {10.0, 20.0, 100.0, 200.0};
    double centroid = 500.0 / 3.0;
    double var1 = (1.0 * (100.0 - centroid) * (100.0 - centroid) +
                   2.0 * (200.0 - centroid) * (200.0 - centroid)) /
                  3.0;
    double stddev = sqrt(var1);
    double result1 = 0.0, result2 = 0.0;

    xtract_spectral_skewness(NULL, data1, 4, &stddev, &result1);
    xtract_spectral_skewness(NULL, data2, 4, &stddev, &result2);

    CHECK_REL(result1, result2, 1e-6);
}

UTEST(scalar, spectral_kurtosis_result_should_not_scale_with_total_energy)
{
    double data1[] = {1.0, 2.0, 100.0, 200.0};
    double data2[] = {10.0, 20.0, 100.0, 200.0};
    double centroid = 500.0 / 3.0;
    double var1 = (1.0 * (100.0 - centroid) * (100.0 - centroid) +
                   2.0 * (200.0 - centroid) * (200.0 - centroid)) /
                  3.0;
    double stddev = sqrt(var1);
    double result1 = 0.0, result2 = 0.0;

    xtract_spectral_kurtosis(NULL, data1, 4, &stddev, &result1);
    xtract_spectral_kurtosis(NULL, data2, 4, &stddev, &result2);

    CHECK_REL(result1, result2, 1e-6);
}

UTEST(scalar, hps_leaves_a_fundamental_of_dbl_epsilon_of_the_largest_magnitude_on_its_bin)
{
    /* The fundamental at bin 3 is DBL_EPSILON times its second harmonic at
     * bin 6, and the magnitude below it is the next double down. */
    const double harmonics = 2.0;
    double data[24] = {0.0}, result;
    int k, n;

    for (n = 0; n < 12; n++)
        data[12 + n] = n * 10.0;
    for (k = 0; k < 2048; k++)
    {
        data[6] = ldexp(1.0 + k / 2048.0, 100);
        data[3] = data[6] * DBL_EPSILON;
        data[2] = nextafter(data[3], 0.0);
        ASSERT_EQ(xtract_hps(NULL, data, 24, &harmonics, &result), XTRACT_SUCCESS);
        ASSERT_EQ(result, 30.0);
    }
}

UTEST(scalar, hps_all_zero_spectrum_yields_no_result_rather_than_nan)
{
    const int N = 256;
    double data[256] = {0};
    double result = 999.0;
    int rv, i;

    for (i = 0; i < N / 2; i++)
        data[N / 2 + i] = i * 100.0;
    rv = xtract_hps(NULL, data, N, &HPS_HARMONICS, &result);

    ASSERT_EQ(rv, XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, hps_second_loop_should_not_read_frequency_data_as_amplitudes)
{
    const int N = 64;
    const int M = N / 2;
    double data[64];
    double result = 0.0;
    double freq_res = 1000.0;
    int i;

    memset(data, 0, sizeof(data));
    /* 5000 Hz is coefficient 5, with harmonics at 10 and 15 */
    data[5] = 1.0;
    data[10] = 0.8;
    data[15] = 0.5;

    for (i = 0; i < M; i++)
        data[M + i] = i * freq_res;

    xtract_hps(NULL, data, N, &HPS_HARMONICS, &result);

    CHECK_REL(result, 5.0 * freq_res, 1e-3);
}

UTEST(scalar, flatness_of_sparse_constant_data_is_0)
{
    double result = -1.0;
    double data[] = {0.0, 0.0, 5.0, 5.0};
    ASSERT_EQ(xtract_flatness(NULL, data, 4, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(vector, peak_spectrum_measures_a_peak_of_coefficients_near_the_largest_double)
{
    /* Twice the middle coefficient is beyond DBL_MAX. The logs of its
     * neighbours are ln 4 and ln 2 below its own, so the peak is a sixth of
     * a bin above bin 2, and the parabola through the three coefficients
     * has a height of 161/160 of 1e308. */
    double data[5] = {0.0, 2.5e307, 1e308, 5e307, 0.0};
    double result[10];
    double argv[2] = {10.0, 0.0};

    ASSERT_EQ(xtract_peak_spectrum(NULL, data, 5, argv, result), XTRACT_SUCCESS);

    CHECK_REL(result[5 + 2], 20.0 + 10.0 / 6.0, EPSILON);
    CHECK_REL(result[2], 1e308 * (161.0 / 160.0), EPSILON);
}

UTEST(vector, peak_spectrum_small_peaks_below_threshold_excluded)
{
    const int N = 8;
    double data[] = {0.0, 0.0, 100.0, 0.0, 0.0, 1.0, 0.0, 0.0};
    double result[16] = {0};
    double argv[] = {100.0, 50.0}; /* freq_res, threshold=50% */

    xtract_peak_spectrum(NULL, data, N, argv, result);

    /* Bin 5 (amplitude 1.0) is below 50% of max (100).
     * With working threshold, it should be zeroed. */
    CHECK_NEAR(result[5], 0.0, EPSILON);
}

UTEST(vector, peak_spectrum_gives_each_peak_the_height_of_the_parabola_through_its_coefficients)
{
    /* Three points of a parabola y = h - k (x - d)^2 sampled at x = -1, 0, 1
     * around a bin interpolate exactly to height h. Element n is bin n at
     * frequency n q, the layout xtract_spectrum produces. Everything that
     * is not a peak must come back as an empty element. */
    const int N = 16;
    double data[16] = {0};
    double result[32];
    double argv[] = {100.0, 0.0};
    const double d1 = 0.3, h1 = 2.0, k1 = 0.5;
    const double d2 = -0.4, h2 = 1.5, k2 = 0.25;
    int n;

    for (n = 0; n < 2 * N; n++)
        result[n] = 12345.0;

    data[4] = h1 - k1 * (-1.0 - d1) * (-1.0 - d1);
    data[5] = h1 - k1 * d1 * d1;
    data[6] = h1 - k1 * (1.0 - d1) * (1.0 - d1);
    data[9] = h2 - k2 * (-1.0 - d2) * (-1.0 - d2);
    data[10] = h2 - k2 * d2 * d2;
    data[11] = h2 - k2 * (1.0 - d2) * (1.0 - d2);

    ASSERT_EQ(xtract_peak_spectrum(NULL, data, N, argv, result), XTRACT_SUCCESS);

    CHECK_REL(result[5], h1, 1e-12);
    CHECK_REL(result[10], h2, 1e-12);
    for (n = 0; n < N; n++)
    {
        if (n == 5 || n == 10)
            continue;
        ASSERT_EQ(result[n], 0.0);
        ASSERT_EQ(result[N + n], XTRACT_EMPTY_FREQUENCY);
    }
}

UTEST(vector, peak_spectrum_places_each_peak_at_the_vertex_of_the_parabola_through_the_logs_of_its_coefficients)
{
    /* Three coefficients whose logs are points of a parabola
     * h - k (x - d)^2 sampled at x = -1, 0, 1 around a bin give the bin
     * plus d */
    const int N = 16;
    const double q = 100.0;
    double data[16] = {0};
    double result[32];
    double argv[] = {100.0, 0.0};
    const double d1 = 0.3, h1 = 0.7, k1 = 0.5;
    const double d2 = -0.4, h2 = -2.0, k2 = 0.25;

    data[4] = exp(h1 - k1 * (-1.0 - d1) * (-1.0 - d1));
    data[5] = exp(h1 - k1 * d1 * d1);
    data[6] = exp(h1 - k1 * (1.0 - d1) * (1.0 - d1));
    data[9] = exp(h2 - k2 * (-1.0 - d2) * (-1.0 - d2));
    data[10] = exp(h2 - k2 * d2 * d2);
    data[11] = exp(h2 - k2 * (1.0 - d2) * (1.0 - d2));

    ASSERT_EQ(xtract_peak_spectrum(NULL, data, N, argv, result), XTRACT_SUCCESS);

    CHECK_REL(result[N + 5], q * (5 + d1), 1e-12);
    CHECK_REL(result[N + 10], q * (10 + d2), 1e-12);
}

UTEST(vector, peak_spectrum_counts_a_neighbour_as_no_less_than_dbl_epsilon_of_the_largest_coefficient)
{
    /* An empty neighbour and one of 1e-20 of the peak count alike. With a
     * coefficient of 4 at bin 0 the least that counts is four times
     * higher, and the peak is nearer its bin. */
    const double empty[5] = {0.0, 0.0, 1.0, 0.5, 0.0};
    const double small[5] = {0.0, 1e-20, 1.0, 0.5, 0.0};
    const double larger_first[5] = {4.0, 0.0, 1.0, 0.5, 0.0};
    const double argv[2] = {10.0, 0.0};
    const double log_below = log(DBL_EPSILON), log_above = log(0.5);
    const double offset = .5 * (log_below - log_above) / (log_below + log_above);
    const double offset_under_4 = .5 * (log_below + log(4.0) - log_above) / (log_below + log(4.0) + log_above);
    double result[10];

    ASSERT_EQ(xtract_peak_spectrum(NULL, empty, 5, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[5 + 2], 10.0 * (2 + offset), EPSILON);
    ASSERT_EQ(xtract_peak_spectrum(NULL, small, 5, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[5 + 2], 10.0 * (2 + offset), EPSILON);
    ASSERT_EQ(xtract_peak_spectrum(NULL, larger_first, 5, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[5 + 2], 10.0 * (2 + offset_under_4), EPSILON);
}

UTEST(vector, peak_spectrum_leaves_a_peak_on_its_bin_when_its_coefficients_count_alike)
{
    /* The peak of 1e-20 at bin 2 and its neighbours are below DBL_EPSILON
     * of the coefficient at bin 0. No coefficient of the second spectrum is
     * above 0, and its peak is the 0 at bin 2. */
    const double beside_a_large_one[5] = {1.0, 0.0, 1e-20, 5e-21, 0.0};
    const double none_above_zero[5] = {-1.0, -3.0, 0.0, -2.0, -1.0};
    const double argv[2] = {10.0, 0.0};
    double result[10];

    ASSERT_EQ(xtract_peak_spectrum(NULL, beside_a_large_one, 5, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[5 + 2], 20.0);
    ASSERT_GT(result[2], 1e-20);
    ASSERT_EQ(xtract_peak_spectrum(NULL, none_above_zero, 5, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[5 + 2], 20.0);
    CHECK_REL(result[2], 0.025, EPSILON);
}

UTEST(vector, peak_spectrum_leaves_a_peak_of_dbl_epsilon_of_the_largest_coefficient_on_its_bin)
{
    /* The peak at bin 2 is DBL_EPSILON times the coefficient at bin 0, and
     * the coefficient below it is the next double down. */
    const double argv[2] = {1.0, 0.0};
    double data[5] = {0.0, 0.0, 0.0, 0.0, 0.0}, result[10];
    int k;

    for (k = 0; k < 2048; k++)
    {
        data[0] = ldexp(1.0 + k / 2048.0, 100);
        data[2] = data[0] * DBL_EPSILON;
        data[1] = nextafter(data[2], 0.0);
        ASSERT_EQ(xtract_peak_spectrum(NULL, data, 5, argv, result), XTRACT_SUCCESS);
        ASSERT_EQ(result[5 + 2], 2.0);
    }
}

UTEST(vector, peak_spectrum_has_no_result_when_no_element_is_a_strict_interior_local_maximum)
{
    /* A plateau of two equal values, a rising edge into the last bin, and a
     * large first bin are not peaks: a peak must exceed both neighbours and
     * have both. */
    const int N = 8;
    double data[] = {9.0, 1.0, 5.0, 5.0, 1.0, 0.0, 2.0, 3.0};
    double result[16];
    double argv[] = {100.0, 0.0};
    int n;

    for (n = 0; n < 2 * N; n++)
        result[n] = 12345.0;

    ASSERT_EQ(xtract_peak_spectrum(NULL, data, N, argv, result), XTRACT_NO_RESULT);

    for (n = 0; n < N; n++)
    {
        ASSERT_EQ(result[n], 0.0);
        ASSERT_EQ(result[N + n], XTRACT_EMPTY_FREQUENCY);
    }
}

UTEST(vector, peak_spectrum_has_no_result_when_every_local_maximum_is_below_the_threshold)
{
    double data[] = {0.0, 1.0, 0.0, 0.0, 10.0};
    double result[10];
    double argv[] = {100.0, 50.0};
    int n;

    for (n = 0; n < 10; n++)
        result[n] = 12345.0;

    ASSERT_EQ(xtract_peak_spectrum(NULL, data, 5, argv, result), XTRACT_NO_RESULT);
    for (n = 0; n < 5; n++)
    {
        ASSERT_EQ(result[n], 0.0);
        ASSERT_EQ(result[5 + n], XTRACT_EMPTY_FREQUENCY);
    }

    argv[1] = 10.0;
    ASSERT_EQ(xtract_peak_spectrum(NULL, data, 5, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[1], 1.0);
}

UTEST(vector, peak_spectrum_has_no_result_for_fewer_than_the_three_coefficients_a_peak_needs)
{
    double data[] = {1.0, 3.0, 2.0};
    double result[6];
    double argv[] = {100.0, 0.0};
    int N, n;

    for (N = 1; N <= 2; N++)
    {
        for (n = 0; n < 6; n++)
            result[n] = 12345.0;
        ASSERT_EQ(xtract_peak_spectrum(NULL, data, N, argv, result), XTRACT_NO_RESULT);
        for (n = 0; n < N; n++)
        {
            ASSERT_EQ(result[n], 0.0);
            ASSERT_EQ(result[N + n], XTRACT_EMPTY_FREQUENCY);
        }
    }
    ASSERT_EQ(xtract_peak_spectrum(NULL, data, 3, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[1], 3.0 + 0.25 * 0.25 / 1.5);
}

UTEST(vector, peak_spectrum_finds_a_tone_on_bin_1_of_a_spectrum_and_never_reports_bin_0)
{
    /* Bin 1 has bin 0 as its lower neighbour, so a tone there is a peak. A
     * mean level is the largest coefficient of its frame, in bin 0, and is
     * not reported: bin 0 has no lower neighbour. */
    enum
    {
        N = 32,
        M = N / 2
    };
    const double q = 100.0;
    double signal[N], spectrum[N], peaks[N];
    double spectrum_argv[3] = {q, XTRACT_MAGNITUDE_SPECTRUM, 0.0};
    double peak_argv[2] = {q, 10.0};
    xtract_context *ctx = xtract_context_new(N);
    int n;

    for (n = 0; n < N; n++)
        signal[n] = cos(2.0 * M_PI * n / N);
    ASSERT_EQ(xttest_spectrum(ctx, signal, N, (int)spectrum_argv[1], spectrum_argv[0], spectrum), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_peak_spectrum(NULL, spectrum, M, peak_argv, peaks), XTRACT_SUCCESS);
    CHECK_REL(peaks[1], 0.5, 1e-9);
    CHECK_REL(peaks[M + 1], q, 1e-9);

    for (n = 0; n < N; n++)
        signal[n] = 2.0 + cos(2.0 * M_PI * 5.0 * n / N);
    ASSERT_EQ(xttest_spectrum(ctx, signal, N, (int)spectrum_argv[1], spectrum_argv[0], spectrum), XTRACT_SUCCESS);
    CHECK_REL(spectrum[0], 2.0, 1e-9);
    ASSERT_EQ(xtract_peak_spectrum(NULL, spectrum, M, peak_argv, peaks), XTRACT_SUCCESS);
    ASSERT_EQ(peaks[0], 0.0);
    ASSERT_EQ(peaks[M], XTRACT_EMPTY_FREQUENCY);
    CHECK_REL(peaks[5], 0.5, 1e-9);
    CHECK_REL(peaks[M + 5], 5.0 * q, 1e-9);
    xtract_context_delete(ctx);
}

UTEST(vector, peak_spectrum_keeps_a_peak_exactly_at_the_threshold)
{
    /* The threshold is a percentage of the largest magnitude; a peak equal
     * to it is kept, one just below is dropped. */
    const int N = 12;
    double data[12] = {0};
    double result[24] = {0};
    double argv[] = {100.0, 50.0};

    data[3] = 100.0;
    data[7] = 50.0;
    data[10] = 49.999;

    ASSERT_EQ(xtract_peak_spectrum(NULL, data, N, argv, result), XTRACT_SUCCESS);

    CHECK_REL(result[3], 100.0, 1e-12);
    CHECK_REL(result[7], 50.0, 1e-12);
    ASSERT_EQ(result[10], 0.0);
    ASSERT_EQ(result[N + 10], XTRACT_EMPTY_FREQUENCY);
}

UTEST(vector, peak_spectrum_threshold_range_is_0_to_100_inclusive)
{
    const int N = 12;
    double data[12] = {0};
    double result[24] = {0};
    double argv[] = {100.0, 0.0};

    data[3] = 100.0;
    data[7] = 50.0;

    argv[1] = 100.0;
    ASSERT_EQ(xtract_peak_spectrum(NULL, data, N, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[3], 100.0, 1e-12);
    ASSERT_EQ(result[7], 0.0);

    argv[1] = 0.0;
    ASSERT_EQ(xtract_peak_spectrum(NULL, data, N, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[7], 50.0, 1e-12);

    argv[1] = 100.0000001;
    result[7] = -1.0;
    ASSERT_EQ(xtract_peak_spectrum(NULL, data, N, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[7], -1.0);

    argv[1] = -0.0000001;
    ASSERT_EQ(xtract_peak_spectrum(NULL, data, N, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[1] = NAN;
    ASSERT_EQ(xtract_peak_spectrum(NULL, data, N, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[1] = 50.0;
    ASSERT_EQ(xtract_peak_spectrum(NULL, data, N, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_peak_spectrum(NULL, data, 0, argv, result), XTRACT_ARGUMENT_ERROR);
}

UTEST(vector, dct_changing_size_should_not_crash)
{
    double data4[] = {1.0, 0.0, 0.0, 0.0};
    double result4[4] = {0};
    double data8[] = {1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
    double result8[8] = {0};

    xtract_dct(NULL, data4, 4, NULL, result4);
    CHECK_REL(result4[0], 1.0, 1e-6);

    xtract_dct(NULL, data8, 8, NULL, result8);
    CHECK_REL(result8[0], 1.0, 1e-6);
}

UTEST(scalar, irregularity_j_all_zero_input_should_return_no_result)
{
    double result = 0.0;
    double data[] = {0.0, 0.0, 100.0, 200.0};
    int rv = xtract_irregularity_j(NULL, data, 4, NULL, &result);
    ASSERT_EQ(rv, XTRACT_NO_RESULT);
}

UTEST(scalar, crest_zero_mean_should_return_no_result)
{
    double result = 0.0;
    double data[] = {0.0, 0.0, 0.0, 0.0};
    double argv[] = {0.0, 0.0};
    int rv = xtract_crest(NULL, data, 4, argv, &result);
    ASSERT_EQ(rv, XTRACT_NO_RESULT);
}

/* ===== xtract_spectrum MAGNITUDE_SPECTRUM ===== */

UTEST(vector, spectrum_magnitude_magnitudes_first_half_frequencies_second_half)
{
    const int N = 64;
    const int M = N / 2;
    double data[64];
    double result[64] = {0};
    double sr = 8000.0;
    double argv[] = {sr / 64, (double)XTRACT_MAGNITUDE_SPECTRUM, 0.0};
    double peak_val = 0.0;
    xtract_context *ctx = xtract_context_new(N);
    int peak_idx = -1;
    int n;
    int i;

    /* Generate cos(2*pi*4*n/64), with energy at FFT bin 4 */
    for (n = 0; n < N; n++)
        data[n] = cos(2.0 * M_PI * 4.0 * n / N);

    xttest_spectrum(ctx, data, N, (int)argv[1], argv[0], result);

    /* result[0..M-1] should be scalar magnitudes (non-negative), with
     * coefficient i as bin i */
    for (i = 0; i < M; i++)
        ASSERT_GE(result[i], 0.0);

    for (i = 0; i < M; i++)
    {
        if (result[i] > peak_val)
        {
            peak_val = result[i];
            peak_idx = i;
        }
    }
    ASSERT_EQ(peak_idx, 4);
    ASSERT_GT(peak_val, 0.0);

    /* result[M..2M-1] should be frequencies in Hz */
    for (i = 0; i < M; i++)
        CHECK_NEAR(result[M + i], i * (sr / N), 1e-9);
    xtract_context_delete(ctx);
}

UTEST(vector, spectrum_magnitude_no_collision_between_magnitudes_and_frequencies)
{
    const int N = 64;
    const int M = N / 2;
    double data[64];
    double result[64] = {0};
    double sr = 8000.0;
    double argv[] = {sr / 64, (double)XTRACT_MAGNITUDE_SPECTRUM, 0.0};
    xtract_context *ctx = xtract_context_new(N);
    int n;
    int i;

    for (n = 0; n < N; n++)
        data[n] = cos(2.0 * M_PI * 4.0 * n / N);

    /* For larger N, the interleaved bug causes result[m*2] to
     * overwrite result[M+m] when m >= M/2. Verify that frequency
     * values in the second half are not corrupted. */
    xttest_spectrum(ctx, data, N, (int)argv[1], argv[0], result);

    /* Check frequencies in the upper half of the second region
     * (these are the ones corrupted by the interleaved bug) */
    for (i = M / 2; i < M; i++)
    {
        double expected_freq = i * (sr / N);
        CHECK_REL(result[M + i], expected_freq, 1e-6);
    }
    xtract_context_delete(ctx);
}

UTEST(vector, magnitude_power_log_and_phase_spectra_of_one_complex_spectrum_agree)
{
    const int N = 64;
    const int M = N / 2;
    const double q = 8000.0 / 64;
    double data[64];
    double complex_spectrum[64];
    double magnitude[64], power[64], log_coefficients[64], phase[64];
    xtract_context *ctx = xtract_context_new(N);
    int n, i, peak = 0;

    for (n = 0; n < N; n++)
        data[n] = cos(2.0 * M_PI * 4.0 * n / N + 0.3) + 0.25 * sin(2.0 * M_PI * 9.0 * n / N);

    /* The transform runs once and each spectrum is taken from its result */
    ASSERT_EQ(xtract_spectrum(ctx, data, N, NULL, complex_spectrum), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_magnitude_spectrum(NULL, complex_spectrum, N, &q, magnitude), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_power_spectrum(NULL, complex_spectrum, N, &q, power), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_log_spectrum(NULL, complex_spectrum, N, &q, log_coefficients), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_phase_spectrum(NULL, complex_spectrum, N, &q, phase), XTRACT_SUCCESS);

    for (i = 0; i < M; i++)
    {
        CHECK_NEAR(power[i], magnitude[i] * magnitude[i], 1e-12);
        CHECK_NEAR(magnitude[i] * cos(phase[i]), complex_spectrum[i], 1e-12);
        CHECK_NEAR(magnitude[i] * sin(phase[i]), complex_spectrum[M + i], 1e-12);
        if (magnitude[i] > DBL_EPSILON)
            CHECK_NEAR(log_coefficients[i], 1.0 + log(magnitude[i]) / -log(DBL_EPSILON), 1e-9);
        CHECK_NEAR(magnitude[M + i], i * q, 1e-9);
        CHECK_NEAR(power[M + i], i * q, 1e-9);
        CHECK_NEAR(log_coefficients[M + i], i * q, 1e-9);
        CHECK_NEAR(phase[M + i], i * q, 1e-9);
        if (magnitude[i] > magnitude[peak])
            peak = i;
    }
    /* A cosine at an exact bin, started 0.3 into its cycle, reads that phase there */
    ASSERT_EQ(peak, 4);
    CHECK_NEAR(phase[peak], 0.3, 1e-9);
    xtract_context_delete(ctx);
}

UTEST(vector, phase_spectrum_of_a_negated_spectrum_is_half_a_turn_away_at_each_bin_that_is_not_0)
{
    /* A bin in each quadrant, one on each half axis and one of 0 */
    const double data[18] = {0.6, -1.5, -0.8, 0.25, 0.0, 0.0, -2.5, 0.0, 1.25, 0.45, 0.5, -1.2, -1.75, 1.1, -0.3, 0.0, 0.0, 0.0};
    const double q = 0.375;
    double negated[18], before[18], after[18];
    int m;

    for (m = 0; m < 18; m++)
        negated[m] = -data[m];
    ASSERT_EQ(xtract_phase_spectrum(NULL, data, 18, &q, before), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_phase_spectrum(NULL, negated, 18, &q, after), XTRACT_SUCCESS);
    for (m = 0; m < 9; m++)
    {
        const int is_zero = data[m] == 0.0 && data[9 + m] == 0.0;

        CHECK_NEAR(fabs(after[m] - before[m]), is_zero ? 0.0 : M_PI, 1e-12);
        ASSERT_EQ(after[9 + m], before[9 + m]);
    }
}

UTEST(vector, spectrum_magnitude_unit_cosine_canonical_magnitude_0_5)
{
    const int N = 64;
    double data[64];
    double result[64] = {0};
    double sr = 8000.0;
    double argv[] = {sr / 64, (double)XTRACT_MAGNITUDE_SPECTRUM, 0.0};
    xtract_context *ctx = xtract_context_new(N);
    int n;

    for (n = 0; n < N; n++)
        data[n] = cos(2.0 * M_PI * 4.0 * n / N);

    /* The DFT of cos(2*pi*k*n/N) has |X[k]| = N/2, so the canonical
     * magnitude |X[k]| / N is 0.5 regardless of FFT backend. */
    xttest_spectrum(ctx, data, N, (int)argv[1], argv[0], result);

    CHECK_NEAR(result[4], 0.5, 1e-9);
    xtract_context_delete(ctx);
}

/* ===== xtract_log_filterbank_energies ===== */

UTEST(vector, filterbank_cepstrum_is_the_dct_of_the_log_energies_of_a_mel_filterbank)
{
    /* Generate a simple spectrum: single peak at bin 10 */
    const int N = 128;
    const int n_filters = 13;
    double data[128];
    double mel_result[13] = {0};
    double mel_cepstrum[13] = {0};
    xtract_filterbank *mel_filters = xtract_init_mel_filterbank(2 * N, 22050.0, XTRACT_EQUAL_GAIN, 20, 8000, n_filters);
    double max_energy;
    double dct_of_mel[13] = {0};
    int rv;
    int i;

    ASSERT_TRUE(mel_filters != NULL);
    memset(data, 0, sizeof(data));
    data[10] = 1.0;

    rv = xtract_log_filterbank_energies(NULL, data, N, mel_filters, mel_result);
    ASSERT_EQ(rv, XTRACT_SUCCESS);

    /* All values should be finite (log-scaled) */
    for (i = 0; i < n_filters; i++)
        ASSERT_TRUE(isfinite(mel_result[i]));

    /* At least one filter should have energy above the log limit floor */
    max_energy = mel_result[0];
    for (i = 1; i < n_filters; i++)
        if (mel_result[i] > max_energy)
            max_energy = mel_result[i];
    ASSERT_GT(max_energy, -96.0);

    xtract_dct(NULL, mel_result, n_filters, NULL, dct_of_mel);

    xtract_filterbank_cepstrum(xttest_context(), data, N, mel_filters, mel_cepstrum);

    for (i = 0; i < n_filters; i++)
        CHECK_NEAR(mel_cepstrum[i], dct_of_mel[i], 1e-10);

    xtract_free_filterbank(mel_filters);
}

UTEST(vector, filterbank_cepstrum_is_the_dct_of_the_log_energies_of_a_gammatone_filterbank)
{
    const int N = 128;
    const int n_filters = 13;
    double data[128];
    double gt_result[13] = {0};
    double gammatone_cepstrum[13] = {0};
    xtract_filterbank *gt_filters = xtract_init_gammatone_filterbank(2 * N, 22050.0, 20, 8000, n_filters);
    double max_energy;
    double dct_of_gt[13] = {0};
    int rv;
    int i;

    ASSERT_TRUE(gt_filters != NULL);
    memset(data, 0, sizeof(data));
    data[10] = 1.0;

    rv = xtract_log_filterbank_energies(NULL, data, N, gt_filters, gt_result);
    ASSERT_EQ(rv, XTRACT_SUCCESS);

    /* All values should be finite */
    for (i = 0; i < n_filters; i++)
        ASSERT_TRUE(isfinite(gt_result[i]));

    /* At least one filter should have energy above the log limit floor */
    max_energy = gt_result[0];
    for (i = 1; i < n_filters; i++)
        if (gt_result[i] > max_energy)
            max_energy = gt_result[i];
    ASSERT_GT(max_energy, -96.0);

    xtract_dct(NULL, gt_result, n_filters, NULL, dct_of_gt);

    xtract_filterbank_cepstrum(xttest_context(), data, N, gt_filters, gammatone_cepstrum);

    for (i = 0; i < n_filters; i++)
        CHECK_NEAR(gammatone_cepstrum[i], dct_of_gt[i], 1e-10);

    xtract_free_filterbank(gt_filters);
}

/* ===== xtract_filterbank_entropies =====
 *
 * The input is a complex spectrum: data is {real parts (M), imaginary parts (M)} with N = 2*M;
 * argv is an xtract_filterbank. Per band, the filter-weighted complex
 * coefficients are modelled as a zero-mean bivariate Gaussian and the result is its differential entropy
 *     H = ln(2*pi*e) + (1/2)ln(sigma_xx*sigma_yy - sigma_xy^2),
 * with ln(2*pi*e) = ln(2*pi) + 1 (Rincon et al. 2013, Eq. 5).
 */

UTEST(vector, filterbank_entropies_of_a_filterbank_that_passes_no_bin_are_zeroed_with_no_result)
{
    const int N = 4;
    double data[4] = {1.0, 1.0, 0.0, 0.0};
    const double filt[2] = {0.0, 0.0};
    xtract_filterbank *mf = xtract_init_filterbank(N, 1, filt);
    double result[1] = {-1.0};

    ASSERT_TRUE(mf != NULL);
    ASSERT_EQ(xtract_filterbank_entropies(NULL, data, N, mf, result), XTRACT_NO_RESULT);
    xtract_free_filterbank(mf);
    CHECK_NEAR(result[0], 0.0, EPSILON);
}

/* Two filters on a 3-bin spectrum: the first passes bins 0 and 1, which
 * give it a determinant of 0.25 from the coefficients (1, 0) and (0, 1), and
 * the second passes only bin 2 */
static const double filterbank_entropies_two_filters[6] = {1.0, 1.0, 0.0, 0.0, 0.0, 1.0};

UTEST(vector, filterbank_entropies_floor_a_rank_deficient_band_at_epsilon_of_the_largest_determinant)
{
    const double gaussian_term = log(2.0 * M_PI) + 1.0;
    const double floored = gaussian_term + 0.5 * (log(0.25) + log(DBL_EPSILON));
    double data[6] = {1.0, 0.0, 5.0, 0.0, 1.0, 0.0};
    double result[2] = {-1.0, -1.0};
    xtract_filterbank *mf = xtract_init_filterbank(6, 2, filterbank_entropies_two_filters);

    ASSERT_TRUE(mf != NULL);
    /* One bin, (5, 0), in the second band */
    ASSERT_EQ(xtract_filterbank_entropies(NULL, data, 6, mf, result), XTRACT_SUCCESS);
    ASSERT_TRUE(isfinite(result[0]) && isfinite(result[1]));
    CHECK_REL(result[0], gaussian_term + 0.5 * log(0.25), EPSILON);
    CHECK_REL(result[1], floored, EPSILON);
    xtract_free_filterbank(mf);
}

UTEST(vector, filterbank_entropies_count_coefficients_on_one_line_as_rank_deficient_whatever_the_rounding)
{
    /* The coefficients 1 + 1i and b + bi give rho a step or two below 1,
     * which leaves 1 - rho^2 a few DBL_EPSILON above 0 for some b */
    double data[4] = {1.0, 2.0, 1.0, 2.0};
    const double gains[2] = {1.0, 1.0};
    double result[1];
    xtract_filterbank *mf = xtract_init_filterbank(4, 1, gains);
    int b;

    ASSERT_TRUE(mf != NULL);
    for (b = 2; b <= 64; b++)
    {
        data[1] = b;
        data[3] = b;
        result[0] = -1.0;
        ASSERT_EQ(xtract_filterbank_entropies(NULL, data, 4, mf, result), XTRACT_NO_RESULT);
        ASSERT_EQ(result[0], 0.0);
    }
    xtract_free_filterbank(mf);
}

UTEST(vector, filterbank_energies_sums_the_power_each_filter_passes)
{
    const double gains[9] = {1.0, 0.5, 0.0, 0.0, 0.25, 2.0, 0.0, 0.0, 0.0};
    const double data[3] = {4.0, 8.0, 16.0};
    double result[3] = {-1.0, -1.0, -1.0};
    xtract_filterbank *f = xtract_init_filterbank(6, 3, gains);

    ASSERT_TRUE(f != NULL);
    ASSERT_EQ(xtract_filterbank_energies(NULL, data, 3, f, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 8.0);
    ASSERT_EQ(result[1], 34.0);
    ASSERT_EQ(result[2], 0.0);
    xtract_free_filterbank(f);
}

UTEST(vector, filterbank_energies_of_a_silent_spectrum_are_0)
{
    const double gains[4] = {1.0, 0.5, 0.0, 1.0};
    const double data[2] = {0.0, 0.0};
    double result[2] = {-1.0, -1.0};
    xtract_filterbank *f = xtract_init_filterbank(4, 2, gains);

    ASSERT_TRUE(f != NULL);
    ASSERT_EQ(xtract_filterbank_energies(NULL, data, 2, f, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], 0.0);
    xtract_free_filterbank(f);
}

UTEST(vector, filterbank_energies_leaves_out_a_bin_that_a_filter_does_not_pass)
{
    const double gains[4] = {1.0, 0.0, 0.0, 0.0};
    const double data[2] = {3.0, INFINITY};
    double result[2] = {-1.0, -1.0};
    xtract_filterbank *f = xtract_init_filterbank(4, 2, gains);

    ASSERT_TRUE(f != NULL);
    ASSERT_EQ(xtract_filterbank_energies(NULL, data, 2, f, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 3.0);
    ASSERT_EQ(result[1], 0.0);
    xtract_free_filterbank(f);
}

UTEST(vector, filterbank_energies_refuses_what_the_log_energies_refuse)
{
    const double gains[4] = {1.0, 0.5, 0.0, 1.0};
    const double data[3] = {1.0, 2.0, 3.0};
    double result[2] = {-1.0, -1.0};
    xtract_filterbank *f = xtract_init_filterbank(4, 2, gains);

    ASSERT_TRUE(f != NULL);
    ASSERT_EQ(xtract_filterbank_energies(NULL, data, 0, f, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_filterbank_energies(NULL, data, 2, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_filterbank_energies(NULL, data, 1, f, result), XTRACT_BAD_STATE);
    ASSERT_EQ(xtract_filterbank_energies(NULL, data, 3, f, result), XTRACT_BAD_STATE);
    ASSERT_EQ(result[0], -1.0);
    ASSERT_EQ(result[1], -1.0);
    xtract_free_filterbank(f);
}

UTEST(vector, the_filterbank_features_refuse_a_power_below_0_or_a_nan_before_the_size_of_the_filterbank_and_leave_the_result)
{
    int (*const features[3])(xtract_context *, const double *, const ptrdiff_t, const void *, double *) = {
        xtract_filterbank_energies, xtract_log_filterbank_energies, xtract_filterbank_cepstrum};
    const double outside[2] = {-0x1p-1074, NAN};
    const double gains[4] = {1.0, 0.5, 0.0, 1.0};
    xtract_filterbank *f = xtract_init_filterbank(4, 2, gains);
    int i, at, feature;

    ASSERT_TRUE(f != NULL);
    for (feature = 0; feature < 3; feature++)
        for (at = 0; at < 3; at++)
            for (i = 0; i < 2; i++)
            {
                double data[3] = {1.0, 3.0, 5.0};
                double result[2] = {-7.5, -7.5};

                data[at] = outside[i];
                ASSERT_EQ(features[feature](xttest_context(), data, 3, f, result), XTRACT_ARGUMENT_ERROR);
                ASSERT_EQ(features[feature](xttest_context(), data, 2, f, result), at < 2 ? XTRACT_ARGUMENT_ERROR : XTRACT_SUCCESS);
                result[0] = result[1] = -7.5;
                data[2] = outside[i];
                ASSERT_EQ(features[feature](xttest_context(), data, 3, f, result), XTRACT_ARGUMENT_ERROR);
                ASSERT_EQ(result[0], -7.5);
                ASSERT_EQ(result[1], -7.5);
                data[at] = -0.0;
                ASSERT_EQ(features[feature](xttest_context(), data, 2, f, result), XTRACT_SUCCESS);
            }
    xtract_free_filterbank(f);
}

UTEST(vector, the_log_energies_are_the_logs_of_the_filterbank_energies_above_the_floor)
{
    double data[256], energies[13], logs[13];
    xtract_filterbank *mel = xtract_init_mel_filterbank(512, 44100.0, XTRACT_EQUAL_GAIN, 20.0, 20000.0, 13);
    xtract_filterbank *gammatone = xtract_init_gammatone_filterbank(512, 44100.0, 20.0, 20000.0, 13);
    int n;

    ASSERT_TRUE(mel != NULL && gammatone != NULL);
    for (n = 0; n < 256; n++)
        data[n] = 0.25 + (double)((n * 13 + 4) % 19);
    ASSERT_EQ(xtract_filterbank_energies(NULL, data, 256, mel, energies), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_log_filterbank_energies(NULL, data, 256, mel, logs), XTRACT_SUCCESS);
    for (n = 0; n < 13; n++)
    {
        ASSERT_TRUE(energies[n] > 0.0);
        ASSERT_EQ(logs[n], log(energies[n]));
    }
    ASSERT_EQ(xtract_filterbank_energies(NULL, data, 256, gammatone, energies), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_log_filterbank_energies(NULL, data, 256, gammatone, logs), XTRACT_SUCCESS);
    for (n = 0; n < 13; n++)
    {
        ASSERT_TRUE(energies[n] > 0.0);
        ASSERT_EQ(logs[n], log(energies[n]));
    }
    xtract_free_filterbank(mel);
    xtract_free_filterbank(gammatone);
}

UTEST(vector, log_filterbank_energies_floor_an_empty_filter_beside_a_subnormal_energy)
{
    const double gains[4] = {1.0, 0.0, 0.0, 1.0};
    const double data[2] = {0x1p-1023, 0.0};
    double result[2];
    xtract_filterbank *f = xtract_init_filterbank(4, 2, gains);

    ASSERT_TRUE(f != NULL);
    ASSERT_EQ(xtract_log_filterbank_energies(NULL, data, 2, f, result), XTRACT_SUCCESS);
    ASSERT_TRUE(isfinite(result[0]) && isfinite(result[1]));
    CHECK_REL(result[0], -1023.0 * log(2.0), EPSILON);
    CHECK_REL(result[1], -1023.0 * log(2.0) + log(DBL_EPSILON), EPSILON);
    xtract_free_filterbank(f);
}

UTEST(vector, log_filterbank_energies_with_no_energy_above_0_are_zeroed_with_no_result)
{
    /* Negative gains give every filter an energy below 0 */
    const double gains[4] = {-1.0, -1.0, -2.0, 0.0};
    const double data[2] = {1.0, 3.0};
    double result[2] = {-1.0, -1.0};
    xtract_filterbank *f = xtract_init_filterbank(4, 2, gains);

    ASSERT_TRUE(f != NULL);
    ASSERT_EQ(xtract_log_filterbank_energies(NULL, data, 2, f, result), XTRACT_NO_RESULT);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], 0.0);
    xtract_free_filterbank(f);
}

UTEST(vector, filterbank_entropy_of_a_filter_that_passes_no_bin_is_0_beside_one_that_passes_bin_0)
{
    const double gaussian_term = log(2.0 * M_PI) + 1.0;
    const double gains[6] = {0.0, 0.0, 0.0, 1.0, 1.0, 0.0};
    const double data[6] = {1.0, 0.0, 0.0, 0.0, 1.0, 0.0};
    double result[2] = {-1.0, -1.0};
    xtract_filterbank *mf = xtract_init_filterbank(6, 2, gains);

    ASSERT_TRUE(mf != NULL);
    ASSERT_EQ(xtract_filterbank_entropies(NULL, data, 6, mf, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 0.0);
    CHECK_REL(result[1], gaussian_term + 0.5 * log(0.25), EPSILON);
    xtract_free_filterbank(mf);
}

UTEST(vector, filterbank_entropies_floor_collinear_bins_and_give_no_result_when_every_band_is_rank_deficient)
{
    const double gaussian_term = log(2.0 * M_PI) + 1.0;
    const double collinear[2] = {1.0, 1.0};
    double data[4] = {1.0, 2.0, 0.0, 0.0};
    double result[2] = {-1.0, -1.0};
    xtract_filterbank *mf = xtract_init_filterbank(4, 1, collinear);

    /* The bins (1, 0) and (2, 0) lie on one line, and with no other band
     * there is no determinant to floor them against */
    ASSERT_TRUE(mf != NULL);
    ASSERT_EQ(xtract_filterbank_entropies(NULL, data, 4, mf, result), XTRACT_NO_RESULT);
    ASSERT_EQ(result[0], 0.0);
    xtract_free_filterbank(mf);

    /* Beside a band with a determinant of 0.25 they take its floor */
    {
        double beside[8] = {1.0, 0.0, 1.0, 2.0, 0.0, 1.0, 0.0, 0.0};
        const double gains[8] = {1.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0};
        xtract_filterbank *two = xtract_init_filterbank(8, 2, gains);

        ASSERT_TRUE(two != NULL);
        ASSERT_EQ(xtract_filterbank_entropies(NULL, beside, 8, two, result), XTRACT_SUCCESS);
        ASSERT_TRUE(isfinite(result[0]) && isfinite(result[1]));
        CHECK_REL(result[0], gaussian_term + 0.5 * log(0.25), EPSILON);
        CHECK_REL(result[1], gaussian_term + 0.5 * (log(0.25) + log(DBL_EPSILON)), EPSILON);
        xtract_free_filterbank(two);
    }
}

UTEST(vector, filterbank_entropies_of_a_spectrum_at_any_level_differ_by_twice_the_log_of_the_level)
{
    const double level = ldexp(1.0, 500);
    double data[6] = {1.0, 0.0, 5.0, 0.0, 1.0, 0.0};
    double scaled[6];
    double result[2], scaled_result[2];
    xtract_filterbank *mf = xtract_init_filterbank(6, 2, filterbank_entropies_two_filters);
    int i, s;

    ASSERT_TRUE(mf != NULL);
    ASSERT_EQ(xtract_filterbank_entropies(NULL, data, 6, mf, result), XTRACT_SUCCESS);
    for (s = -1; s <= 1; s += 2)
    {
        for (i = 0; i < 6; i++)
            scaled[i] = s < 0 ? data[i] / level : data[i] * level;
        ASSERT_EQ(xtract_filterbank_entropies(NULL, scaled, 6, mf, scaled_result), XTRACT_SUCCESS);
        ASSERT_TRUE(isfinite(scaled_result[0]) && isfinite(scaled_result[1]));
        for (i = 0; i < 2; i++)
            CHECK_REL(scaled_result[i], result[i] + 2.0 * s * log(level), EPSILON);
    }
    xtract_free_filterbank(mf);
}

UTEST(vector, filterbank_entropies_two_orthogonal_bins_positive_determinant)
{
    /* Two passed bins (1, 0) and (0, 1). Zero-mean second moments:
     * sigma_xx = sigma_yy = 0.5, sigma_xy = 0, so the determinant is 0.25. */
    const int N = 4;
    double data[4] = {1.0, 0.0, 0.0, 1.0};
    const double filt[2] = {1.0, 1.0};
    xtract_filterbank *mf = xtract_init_filterbank(N, 1, filt);
    double result[1] = {-1.0};

    ASSERT_TRUE(mf != NULL);
    ASSERT_EQ(xtract_filterbank_entropies(NULL, data, N, mf, result), XTRACT_SUCCESS);
    xtract_free_filterbank(mf);
    CHECK_REL(result[0], (log(2.0 * M_PI) + 1.0) + 0.5 * log(0.25), EPSILON);
}

UTEST(vector, filterbank_entropies_three_bins_exercise_full_covariance_path)
{
    /* Three passed bins (1, 0), (0, 1) and (1, 1). Zero-mean second moments:
     * sigma_xx = sigma_yy = 2/3, sigma_xy = 1/3, so the determinant is
     * (2/3)(2/3) - (1/3)^2 = 1/3. */
    const int N = 6;
    double data[6] = {1.0, 0.0, 1.0, 0.0, 1.0, 1.0};
    const double filt[3] = {1.0, 1.0, 1.0};
    xtract_filterbank *mf = xtract_init_filterbank(N, 1, filt);
    double result[1] = {-1.0};
    double expected = (log(2.0 * M_PI) + 1.0) + 0.5 * log(1.0 / 3.0);

    ASSERT_TRUE(mf != NULL);
    ASSERT_EQ(xtract_filterbank_entropies(NULL, data, N, mf, result), XTRACT_SUCCESS);
    xtract_free_filterbank(mf);
    CHECK_REL(result[0], expected, EPSILON);
}

UTEST(vector, filterbank_cepstrum_is_the_dct_of_the_log_energy_each_filter_passes)
{
    /* The energies are accumulated here from the gains and the input, and
     * every filter passes energy so the log floor is never in play. The
     * expected coefficients are their DCT-II, and coefficient 0 is their sum,
     * which is what a basis of all ones at index 0 reduces to. */
    enum
    {
        BINS = 256,
        FILTERS = 13
    };
    double data[BINS];
    static double gains[FILTERS][BINS];
    double log_energies[FILTERS], expected[FILTERS], cepstrum[FILTERS];
    double expected_c0 = 0.0;
    xtract_filterbank *filterbank;
    int i, k;

    for (i = 0; i < BINS; i++)
        data[i] = 1.0 + 0.5 * sin(0.3 * i);
    for (k = 0; k < FILTERS; k++)
    {
        double energy = 0.0;

        for (i = 0; i < BINS; i++)
        {
            gains[k][i] = ((k + i) % 7 + 1) / 7.0;
            energy += data[i] * gains[k][i];
        }
        log_energies[k] = log(energy);
        expected_c0 += log_energies[k];
    }
    for (k = 0; k < FILTERS; k++)
    {
        expected[k] = 0.0;
        for (i = 0; i < FILTERS; i++)
            expected[k] += log_energies[i] * cos(M_PI * k * (i + 0.5) / FILTERS);
    }

    filterbank = xtract_init_filterbank(2 * BINS, FILTERS, gains[0]);
    ASSERT_TRUE(filterbank != NULL);
    ASSERT_EQ(xtract_filterbank_cepstrum(xttest_context(), data, BINS, filterbank, cepstrum), XTRACT_SUCCESS);
    xtract_free_filterbank(filterbank);

    for (k = 0; k < FILTERS; k++)
        CHECK_NEAR(cepstrum[k], expected[k], 1e-12);
    CHECK_REL(cepstrum[0], expected_c0, 1e-9);
}

/* ===== Argument contract ===== */

UTEST(vector, spectra_from_a_complex_spectrum_refuse_an_odd_or_short_one_and_a_missing_bin_spacing)
{
    static const int derived[] = {XTRACT_MAGNITUDE_SPECTRUM, XTRACT_POWER_SPECTRUM, XTRACT_LOG_SPECTRUM, XTRACT_PHASE_SPECTRUM};
    const double q = 1.0;
    double data[8] = {0.5, 0.25, 0.0, 0.0, 0.0, -0.25, 0.0, 0.0};
    double result[8];
    size_t f;
    int n;

    for (f = 0; f < sizeof(derived) / sizeof(derived[0]); f++)
    {
        for (n = 0; n < 8; n++)
            result[n] = -1.0;
        ASSERT_EQ(xtract[derived[f]](NULL, data, 8, NULL, result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(xtract[derived[f]](NULL, data, 7, &q, result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(xtract[derived[f]](NULL, data, 0, &q, result), XTRACT_ARGUMENT_ERROR);
        for (n = 0; n < 8; n++)
            ASSERT_EQ(result[n], -1.0);
        ASSERT_EQ(xtract[derived[f]](NULL, data, 8, &q, result), XTRACT_SUCCESS);
    }
}

UTEST(log, gives_the_logarithm_of_one_plus_lambda_times_each_element)
{
    const double data[4] = {0.0, 1.0, 0.5, 100.0};
    const double lambda = 2.0;
    double result[4];
    int n;

    ASSERT_EQ(xtract_log(NULL, data, 4, &lambda, result), XTRACT_SUCCESS);
    for (n = 0; n < 4; n++)
        CHECK_REL(result[n], log(1.0 + lambda * data[n]), EPSILON);
    ASSERT_EQ(result[0], 0.0);
}

UTEST(log, stays_finite_where_lambda_times_an_element_overflows)
{
    const double data[2] = {2.0, 1e300};
    const double lambda = DBL_MAX;
    double result[2];

    ASSERT_EQ(xtract_log(NULL, data, 2, &lambda, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], log(DBL_MAX) + log(2.0), EPSILON);
    CHECK_REL(result[1], log(DBL_MAX) + log(1e300), EPSILON);
}

UTEST(log, refuses_a_short_length_a_missing_or_invalid_lambda_and_a_negative_element)
{
    const double data[3] = {1.0, 2.0, 3.0};
    const double negative[3] = {1.0, -0.5, 3.0};
    const double not_a_number[3] = {1.0, NAN, 3.0};
    const double lambdas[4] = {0.0, -1.0, INFINITY, NAN};
    const double lambda = 1.0;
    double result[3] = {-7.0, -7.0, -7.0};
    int i;

    ASSERT_EQ(xtract_log(NULL, data, 0, &lambda, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_log(NULL, data, 3, NULL, result), XTRACT_ARGUMENT_ERROR);
    for (i = 0; i < 4; i++)
        ASSERT_EQ(xtract_log(NULL, data, 3, &lambdas[i], result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_log(NULL, negative, 3, &lambda, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_log(NULL, not_a_number, 3, &lambda, result), XTRACT_ARGUMENT_ERROR);
    for (i = 0; i < 3; i++)
        ASSERT_EQ(result[i], -7.0);
}

UTEST(spectrum, rejects_any_argv)
{
    /* An argv is what a call written for a spectrum that took a type
     * passes, and the result of this one is the complex spectrum */
    double data[8] = {3.0, 1.0, 3.0, 1.0, 3.0, 1.0, 3.0, 1.0};
    double result[8] = {-1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0};
    double argv[3] = {1.0, 0.0, 0.0};
    xtract_context *ctx = xtract_context_new(8);
    int n;

    ASSERT_EQ(xtract_spectrum(ctx, data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    for (n = 0; n < 8; n++)
        ASSERT_EQ(result[n], -1.0);
    ASSERT_EQ(xtract_spectrum(ctx, data, 8, NULL, result), XTRACT_SUCCESS);
    xtract_context_delete(ctx);
}

UTEST(spectrum, rejects_a_length_that_is_not_a_power_of_two_of_at_least_2)
{
    double data[8] = {3.0, 1.0, 3.0, 1.0, 3.0, 1.0, 3.0, 1.0};
    double result[8] = {-1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0};
    double argv[3] = {1.0, XTRACT_MAGNITUDE_SPECTRUM, 0.0};
    xtract_context *ctx = xtract_context_new(8);

    ASSERT_EQ(xtract_spectrum(ctx, data, 0, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_spectrum(ctx, data, 1, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_spectrum(ctx, data, 3, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_spectrum(ctx, data, 6, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);

    /* Two points have the one coefficient, bin 0: the mean of 3 and 1 */
    ASSERT_EQ(xtract_spectrum(ctx, data, 2, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 2.0, EPSILON);
    ASSERT_EQ(result[1], 0.0);
    xtract_context_delete(ctx);
}

UTEST(autocorrelation_fft, rejects_a_length_that_is_not_a_power_of_two_of_at_least_2)
{
    double data[8] = {1.0, -1.0, 1.0, -1.0, 1.0, -1.0, 1.0, -1.0};
    double result[8] = {-1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0};
    xtract_context *ctx = xtract_context_new(8);

    ASSERT_EQ(xtract_autocorrelation_fft(ctx, data, 0, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_autocorrelation_fft(ctx, data, 1, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_autocorrelation_fft(ctx, data, 3, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_autocorrelation_fft(ctx, data, 6, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);

    ASSERT_EQ(xtract_autocorrelation_fft(ctx, data, 2, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 1.0, EPSILON);
    CHECK_REL(result[1], -0.5, EPSILON);
    xtract_context_delete(ctx);
}

UTEST(autocorrelation_fft, matches_the_sums_over_every_lag_at_every_length_from_2_to_1024)
{
    enum
    {
        LONGEST = 1024
    };
    static double data[LONGEST], by_transform[LONGEST], by_sums[LONGEST];
    xtract_context *ctx = xtract_context_new(LONGEST);
    int N, n;

    ASSERT_TRUE(ctx != NULL);
    for (n = 0; n < LONGEST; n++)
        data[n] = sin(0.37 * n) + 0.25 * cos(1.9 * n) + 0.001 * n;

    for (N = 2; N <= LONGEST; N *= 2)
    {
        ASSERT_EQ(xtract_autocorrelation(NULL, data, N, NULL, by_sums), XTRACT_SUCCESS);
        ASSERT_EQ(xtract_autocorrelation_fft(ctx, data, N, NULL, by_transform), XTRACT_SUCCESS);
        for (n = 0; n < N; n++)
            CHECK_NEAR(by_transform[n], by_sums[n], 1e-12);
    }
    xtract_context_delete(ctx);
}

UTEST(spectrum, no_context_is_a_bad_state)
{
    double data[8] = {0};
    double result[8];
    double argv[3] = {1.0, XTRACT_MAGNITUDE_SPECTRUM, 0.0};
    int n;

    for (n = 0; n < 8; n++)
        result[n] = -1.0;
    ASSERT_EQ(xtract_spectrum(NULL, data, 8, NULL, result), XTRACT_BAD_STATE);
    for (n = 0; n < 8; n++)
        ASSERT_EQ(result[n], -1.0);
}

UTEST(spectrum, a_context_created_for_fewer_elements_is_a_bad_state)
{
    double data[8] = {0};
    double result[8];
    double argv[3] = {1.0, XTRACT_MAGNITUDE_SPECTRUM, 0.0};
    xtract_context *ctx = xtract_context_new(7);
    int n;

    for (n = 0; n < 8; n++)
        result[n] = -1.0;
    ASSERT_EQ(xtract_spectrum(ctx, data, 8, NULL, result), XTRACT_BAD_STATE);
    for (n = 0; n < 8; n++)
        ASSERT_EQ(result[n], -1.0);
    ASSERT_EQ(xtract_spectrum(ctx, data, 4, NULL, result), XTRACT_SUCCESS);
    xtract_context_delete(ctx);
}

/* The density of bin k from the definition, by the sum over every element
 * of every segment */
static double welch_from_definition(const double *data, const int N, const int L, const int k)
{
    double power = 0.0, window_squares = 0.0;
    int start, n, segments = 0;

    for (n = 0; n < L; n++)
        window_squares += pow(0.5 - 0.5 * cos(2.0 * M_PI * n / L), 2.0);

    for (start = 0; start + L <= N; start += L / 2)
    {
        double mean = 0.0, real = 0.0, imaginary = 0.0;

        for (n = 0; n < L; n++)
            mean += data[start + n] / L;
        for (n = 0; n < L; n++)
        {
            const double weighted = (0.5 - 0.5 * cos(2.0 * M_PI * n / L)) * (data[start + n] - mean);

            real += weighted * cos(2.0 * M_PI * k * n / L);
            imaginary -= weighted * sin(2.0 * M_PI * k * n / L);
        }
        power += real * real + imaginary * imaginary;
        segments++;
    }

    return power / (segments * window_squares);
}

UTEST(welch_spectrum, four_half_overlapping_segments_of_four_elements)
{
    /* With the Hann weights {0, 1/2, 1, 1/2} every sum is rational, and the
     * two densities worked in exact arithmetic are 19/8 and 331/96 */
    const double data[10] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 0.0, 2.0, 6.0, 3.0};
    const double length_and_rate[2] = {4.0, 8.0};
    double result[4] = {-1.0, -1.0, -1.0, -1.0};
    xtract_context *ctx = xtract_context_new(10);

    ASSERT_EQ(xtract_welch_spectrum(ctx, data, 10, length_and_rate, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 19.0 / 8.0, EPSILON);
    CHECK_REL(result[1], 331.0 / 96.0, EPSILON);
    ASSERT_EQ(result[2], 0.0);
    ASSERT_EQ(result[3], 2.0);
    xtract_context_delete(ctx);
}

UTEST(welch_spectrum, four_half_overlapping_segments_of_eight_elements)
{
    const double data[20] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 0.0, 2.0, 6.0, 3.0, 7.0, 1.0, 2.0, 8.0, 5.0, 4.0, 3.0, 6.0, 1.0, 2.0};
    const double length_and_rate[2] = {8.0, 44100.0};
    double result[8];
    xtract_context *ctx = xtract_context_new(20);
    int k;

    ASSERT_EQ(xtract_welch_spectrum(ctx, data, 20, length_and_rate, result), XTRACT_SUCCESS);
    for (k = 0; k < 4; k++)
    {
        CHECK_REL(result[k], welch_from_definition(data, 20, 8, k), EPSILON);
        ASSERT_EQ(result[4 + k], k * 44100.0 / 8.0);
    }
    xtract_context_delete(ctx);
}

UTEST(welch_spectrum, one_segment_when_the_series_has_the_segment_length)
{
    const double data[8] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 0.0, 2.0};
    const double length_and_rate[2] = {8.0, 1.0};
    double result[8];
    xtract_context *ctx = xtract_context_new(8);
    int k;

    ASSERT_EQ(xtract_welch_spectrum(ctx, data, 8, length_and_rate, result), XTRACT_SUCCESS);
    for (k = 0; k < 4; k++)
        CHECK_REL(result[k], welch_from_definition(data, 8, 8, k), EPSILON);
    xtract_context_delete(ctx);
}

/* The expected density of uncorrelated elements of variance 1 is the sum of
 * the densities of a 1 at each place of a segment among zeros. The mean
 * that is removed from a segment takes two thirds of it at the first
 * frequency and a sixth at the second */
UTEST(welch_spectrum, uncorrelated_elements_of_variance_one_have_an_expected_density_of_one_from_the_third_frequency)
{
    const double length_and_rate[2] = {16.0, 1.0};
    double data[16];
    double result[16];
    double expected[8] = {0};
    xtract_context *ctx = xtract_context_new(16);
    int place, k;

    for (place = 0; place < 16; place++)
    {
        memset(data, 0, sizeof(data));
        data[place] = 1.0;
        ASSERT_EQ(xtract_welch_spectrum(ctx, data, 16, length_and_rate, result), XTRACT_SUCCESS);
        for (k = 0; k < 8; k++)
            expected[k] += result[k];
    }
    CHECK_REL(expected[0], 1.0 / 3.0, EPSILON);
    CHECK_REL(expected[1], 5.0 / 6.0, EPSILON);
    for (k = 2; k < 8; k++)
        CHECK_REL(expected[k], 1.0, EPSILON);
    xtract_context_delete(ctx);
}

UTEST(welch_spectrum, a_sinusoid_on_a_frequency_has_a_sixth_of_its_squared_amplitude_times_the_segment_length_there)
{
    const double length_and_rate[2] = {64.0, 64.0};
    double data[160];
    double result[64];
    xtract_context *ctx = xtract_context_new(160);
    int n;

    for (n = 0; n < 160; n++)
        data[n] = 3.0 * cos(2.0 * M_PI * 5.0 * n / 64.0 + 0.4);
    ASSERT_EQ(xtract_welch_spectrum(ctx, data, 160, length_and_rate, result), XTRACT_SUCCESS);
    CHECK_REL(result[5], 9.0 * 64.0 / 6.0, 1e-12);
    CHECK_REL(result[4], 9.0 * 64.0 / 24.0, 1e-12);
    CHECK_REL(result[6], 9.0 * 64.0 / 24.0, 1e-12);
    ASSERT_LT(result[10], 1e-24);
    xtract_context_delete(ctx);
}

UTEST(welch_spectrum, elements_after_the_last_whole_segment_are_not_used)
{
    const double whole[6] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0};
    const double longer[7] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 1e300};
    const double length_and_rate[2] = {4.0, 1.0};
    double expected[4];
    double result[4];
    xtract_context *ctx = xtract_context_new(7);

    ASSERT_EQ(xtract_welch_spectrum(ctx, whole, 6, length_and_rate, expected), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_welch_spectrum(ctx, longer, 7, length_and_rate, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], expected[0]);
    ASSERT_EQ(result[1], expected[1]);
    xtract_context_delete(ctx);
}

UTEST(welch_spectrum, the_last_element_its_segments_read_is_used)
{
    const double data[6] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0};
    const double changed[6] = {1.0, 3.0, 2.0, 5.0, 4.0, 9.0};
    const double length_and_rate[2] = {4.0, 1.0};
    double unchanged[4];
    double result[4];
    xtract_context *ctx = xtract_context_new(6);

    ASSERT_EQ(xtract_welch_spectrum(ctx, data, 6, length_and_rate, unchanged), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_welch_spectrum(ctx, changed, 6, length_and_rate, result), XTRACT_SUCCESS);
    CHECK_REL(result[1], welch_from_definition(changed, 6, 4, 1), EPSILON);
    ASSERT_NE(result[1], unchanged[1]);
    xtract_context_delete(ctx);
}

UTEST(welch_spectrum, a_power_of_two_times_the_series_gives_its_square_times_the_densities)
{
    const double data[10] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 0.0, 2.0, 6.0, 3.0};
    const double length_and_rate[2] = {4.0, 1.0};
    const int exponents[4] = {500, 3, -400, -530};
    double scaled[10];
    double expected[4];
    double result[4];
    xtract_context *ctx = xtract_context_new(10);
    int e, n;

    ASSERT_EQ(xtract_welch_spectrum(ctx, data, 10, length_and_rate, expected), XTRACT_SUCCESS);
    for (e = 0; e < 4; e++)
    {
        for (n = 0; n < 10; n++)
            scaled[n] = ldexp(data[n], exponents[e]);
        ASSERT_EQ(xtract_welch_spectrum(ctx, scaled, 10, length_and_rate, result), XTRACT_SUCCESS);
        ASSERT_EQ(result[0], ldexp(expected[0], 2 * exponents[e]));
        ASSERT_EQ(result[1], ldexp(expected[1], 2 * exponents[e]));
    }
    xtract_context_delete(ctx);
}

/* The squared magnitude of the transform of the segment is 2^1030, and the
 * density is below 2^1022 */
UTEST(welch_spectrum, a_density_is_finite_where_the_squared_magnitude_of_a_transform_is_above_the_largest_double)
{
    const double length_and_rate[2] = {1024.0, 1.0};
    double data[1024];
    double result[1024];
    xtract_context *ctx = xtract_context_new(1024);
    int n;

    for (n = 0; n < 1024; n++)
        data[n] = ldexp(cos(2.0 * M_PI * 16.0 * n / 1024.0), 507);
    ASSERT_EQ(xtract_welch_spectrum(ctx, data, 1024, length_and_rate, result), XTRACT_SUCCESS);
    CHECK_REL(result[16], ldexp(1024.0 / 6.0, 1014), 1e-12);
    xtract_context_delete(ctx);
}

UTEST(welch_spectrum, zero_at_every_frequency_for_a_constant_series)
{
    const double data[10] = {7.5, 7.5, 7.5, 7.5, 7.5, 7.5, 7.5, 7.5, 7.5, 7.5};
    const double zeros[10] = {0};
    const double length_and_rate[2] = {4.0, 1.0};
    double result[4] = {-1.0, -1.0, -1.0, -1.0};
    xtract_context *ctx = xtract_context_new(10);

    ASSERT_EQ(xtract_welch_spectrum(ctx, data, 10, length_and_rate, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], 0.0);
    result[0] = result[1] = -1.0;
    ASSERT_EQ(xtract_welch_spectrum(ctx, zeros, 10, length_and_rate, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], 0.0);
    xtract_context_delete(ctx);
}

UTEST(welch_spectrum, of_a_series_with_an_offset_is_that_of_its_deviations)
{
    const double data[10] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 0.0, 2.0, 6.0, 3.0};
    const double length_and_rate[2] = {4.0, 1.0};
    double offset[10];
    double expected[4];
    double result[4];
    xtract_context *ctx = xtract_context_new(10);
    int n;

    for (n = 0; n < 10; n++)
        offset[n] = data[n] + 4096.0;
    ASSERT_EQ(xtract_welch_spectrum(ctx, data, 10, length_and_rate, expected), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_welch_spectrum(ctx, offset, 10, length_and_rate, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], expected[0], EPSILON);
    CHECK_REL(result[1], expected[1], EPSILON);
    xtract_context_delete(ctx);
}

UTEST(welch_spectrum, a_segment_of_two_elements_gives_the_square_of_half_their_difference)
{
    const double data[2] = {1.0, 4.0};
    const double length_and_rate[2] = {2.0, 10.0};
    double result[2] = {-1.0, -1.0};
    xtract_context *ctx = xtract_context_new(2);

    ASSERT_EQ(xtract_welch_spectrum(ctx, data, 2, length_and_rate, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 2.25);
    ASSERT_EQ(result[1], 0.0);
    xtract_context_delete(ctx);
}

UTEST(welch_spectrum, a_frequency_a_double_holds_is_given_when_the_sample_rate_over_the_segment_length_is_below_the_smallest_double)
{
    const double data[8] = {0};
    const double length_and_rate[2] = {8.0, 0x1p-1072};
    double result[8];
    xtract_context *ctx = xtract_context_new(8);

    ASSERT_EQ(xtract_welch_spectrum(ctx, data, 8, length_and_rate, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[4], 0.0);
    ASSERT_EQ(result[6], 0x1p-1074);
    xtract_context_delete(ctx);
}

UTEST(welch_spectrum, needs_a_segment_length_that_is_a_power_of_two_and_one_segment)
{
    const double data[8] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 0.0, 2.0};
    const double lengths[7] = {0.0, 1.0, 3.0, 6.0, 4.5, 16.0, -4.0};
    double length_and_rate[2] = {4.0, 1.0};
    double result[16];
    xtract_context *ctx = xtract_context_new(16);
    int i, n;

    for (n = 0; n < 16; n++)
        result[n] = -1.0;
    for (i = 0; i < 7; i++)
    {
        length_and_rate[0] = lengths[i];
        ASSERT_EQ(xtract_welch_spectrum(ctx, data, 8, length_and_rate, result), XTRACT_ARGUMENT_ERROR);
    }
    length_and_rate[0] = NAN;
    ASSERT_EQ(xtract_welch_spectrum(ctx, data, 8, length_and_rate, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_welch_spectrum(ctx, data, 8, NULL, result), XTRACT_ARGUMENT_ERROR);
    for (n = 0; n < 16; n++)
        ASSERT_EQ(result[n], -1.0);
    length_and_rate[0] = 8.0;
    ASSERT_EQ(xtract_welch_spectrum(ctx, data, 8, length_and_rate, result), XTRACT_SUCCESS);
    length_and_rate[0] = 2.0;
    ASSERT_EQ(xtract_welch_spectrum(ctx, data, 8, length_and_rate, result), XTRACT_SUCCESS);
    xtract_context_delete(ctx);
}

UTEST(welch_spectrum, needs_a_sample_rate_that_is_finite_and_above_zero)
{
    const double data[8] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 0.0, 2.0};
    const double rates[4] = {0.0, -1.0, INFINITY, NAN};
    double length_and_rate[2] = {4.0, 1.0};
    double result[4] = {-1.0, -1.0, -1.0, -1.0};
    xtract_context *ctx = xtract_context_new(8);
    int i;

    for (i = 0; i < 4; i++)
    {
        length_and_rate[1] = rates[i];
        ASSERT_EQ(xtract_welch_spectrum(ctx, data, 8, length_and_rate, result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result[0], -1.0);
    }
    length_and_rate[1] = DBL_MIN;
    ASSERT_EQ(xtract_welch_spectrum(ctx, data, 8, length_and_rate, result), XTRACT_SUCCESS);
    xtract_context_delete(ctx);
}

UTEST(autocorrelation_fft, no_context_is_a_bad_state)
{
    double data[8] = {0};
    double result[8];
    int n;

    for (n = 0; n < 8; n++)
        result[n] = -1.0;
    ASSERT_EQ(xtract_autocorrelation_fft(NULL, data, 8, NULL, result), XTRACT_BAD_STATE);
    for (n = 0; n < 8; n++)
        ASSERT_EQ(result[n], -1.0);
}

UTEST(autocorrelation_fft, a_context_created_for_fewer_elements_is_a_bad_state)
{
    double data[8] = {0};
    double result[8];
    xtract_context *ctx = xtract_context_new(7);
    int n;

    for (n = 0; n < 8; n++)
        result[n] = -1.0;
    ASSERT_EQ(xtract_autocorrelation_fft(ctx, data, 8, NULL, result), XTRACT_BAD_STATE);
    for (n = 0; n < 8; n++)
        ASSERT_EQ(result[n], -1.0);
    ASSERT_EQ(xtract_autocorrelation_fft(ctx, data, 4, NULL, result), XTRACT_SUCCESS);
    xtract_context_delete(ctx);
}

UTEST(spectrum, one_context_serves_spectra_of_two_different_sizes)
{
    /* The data is a cosine with one cycle in 8 elements, which is bin 1 of 8
     * points and bin 2 of 16, and coefficient m holds bin m */
    double data[16];
    double of_8[8], of_16[16], of_8_again[8];
    double argv[3] = {1.0, XTRACT_MAGNITUDE_SPECTRUM, 0.0};
    xtract_context *ctx = xtract_context_new(16);
    int n;

    for (n = 0; n < 16; n++)
        data[n] = cos(2.0 * M_PI * n / 8.0);

    ASSERT_EQ(xtract_spectrum(ctx, data, 8, NULL, of_8), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_spectrum(ctx, data, 16, NULL, of_16), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_spectrum(ctx, data, 8, NULL, of_8_again), XTRACT_SUCCESS);
    CHECK_NEAR(of_8[1], 0.5, 1e-12);
    CHECK_NEAR(of_16[2], 0.5, 1e-12);
    for (n = 0; n < 8; n++)
        ASSERT_EQ(of_8_again[n], of_8[n]);
    xtract_context_delete(ctx);
}

UTEST(autocorrelation_fft, shares_a_context_with_the_spectrum)
{
    double data[16];
    double spectrum[16], spectrum_again[16], autocorrelation[16], reference[16];
    double argv[3] = {1.0, XTRACT_MAGNITUDE_SPECTRUM, 0.0};
    xtract_context *ctx = xtract_context_new(16);
    int n;

    for (n = 0; n < 16; n++)
        data[n] = cos(2.0 * M_PI * n / 8.0);
    xtract_autocorrelation(NULL, data, 16, NULL, reference);

    ASSERT_EQ(xtract_spectrum(ctx, data, 16, NULL, spectrum), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_autocorrelation_fft(ctx, data, 16, NULL, autocorrelation), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_spectrum(ctx, data, 16, NULL, spectrum_again), XTRACT_SUCCESS);
    for (n = 0; n < 16; n++)
    {
        CHECK_NEAR(autocorrelation[n], reference[n], 1e-9);
        ASSERT_EQ(spectrum_again[n], spectrum[n]);
    }
    xtract_context_delete(ctx);
}

UTEST(vector, filterbank_features_reject_a_short_input_and_a_missing_filterbank)
{
    double data[4] = {1.0, 1.0, 0.0, 0.0};
    const double gains[2] = {1.0, 1.0};
    xtract_filterbank *f = xtract_init_filterbank(4, 1, gains);
    double result[2] = {-1.0, -1.0};

    ASSERT_TRUE(f != NULL);
    ASSERT_EQ(xtract_log_filterbank_energies(NULL, data, 0, f, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_filterbank_cepstrum(xttest_context(), data, 0, f, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_filterbank_entropies(NULL, data, 1, f, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_filterbank_entropies(NULL, data, 3, f, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_spectral_subband_centroids(NULL, data, 0, f, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_spectral_subband_centroids(NULL, data, 3, f, result), XTRACT_ARGUMENT_ERROR);

    ASSERT_EQ(xtract_log_filterbank_energies(NULL, data, 2, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_filterbank_cepstrum(xttest_context(), data, 2, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_filterbank_entropies(NULL, data, 4, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_spectral_subband_centroids(NULL, data, 4, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);

    ASSERT_EQ(xtract_log_filterbank_energies(NULL, data, 2, f, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], log(2.0), EPSILON);
    ASSERT_EQ(xtract_filterbank_cepstrum(xttest_context(), data, 2, f, result), XTRACT_SUCCESS);
    /* The real parts alone leave the covariance of the band of rank 1 */
    ASSERT_EQ(xtract_filterbank_entropies(NULL, data, 4, f, result), XTRACT_NO_RESULT);
    xtract_free_filterbank(f);
}

UTEST(vector, filterbank_features_have_no_result_and_a_zeroed_output_when_no_filter_passes_any_energy)
{
    /* The first filter passes bin 0 and the second passes neither bin */
    const double gains[4] = {1.0, 0.0, 0.0, 0.0};
    const double silent[2] = {0.0, 0.0};
    const double unpassed[2] = {0.0, 3.0};
    const double *inputs[2] = {silent, unpassed};
    xtract_filterbank *f = xtract_init_filterbank(4, 2, gains);
    double result[2];
    int i;

    ASSERT_TRUE(f != NULL);
    for (i = 0; i < 2; i++)
    {
        result[0] = result[1] = -1.0;
        ASSERT_EQ(xtract_log_filterbank_energies(NULL, inputs[i], 2, f, result), XTRACT_NO_RESULT);
        ASSERT_TRUE(result[0] == 0.0 && result[1] == 0.0);
        result[0] = result[1] = -1.0;
        ASSERT_EQ(xtract_filterbank_cepstrum(xttest_context(), inputs[i], 2, f, result), XTRACT_NO_RESULT);
        ASSERT_TRUE(result[0] == 0.0 && result[1] == 0.0);
    }
    xtract_free_filterbank(f);
}

UTEST(vector, filterbank_features_are_in_a_bad_state_with_a_filterbank_built_for_another_transform_size)
{
    /* A filterbank built for a transform of 4 points serves the 2
     * coefficients of that transform, or the 4 elements of a spectrum with
     * its frequencies or phases. */
    const double data[6] = {1.0, 1.0, 100.0, 200.0, 0.0, 0.0};
    const double gains[2] = {1.0, 1.0};
    xtract_filterbank *f = xtract_init_filterbank(4, 1, gains);
    const int coefficients[3] = {1, 3, 4};
    double result[1] = {-1.0};
    int i;

    ASSERT_TRUE(f != NULL);
    for (i = 0; i < 3; i++)
    {
        ASSERT_EQ(xtract_log_filterbank_energies(NULL, data, coefficients[i], f, result), XTRACT_BAD_STATE);
        ASSERT_EQ(xtract_filterbank_cepstrum(xttest_context(), data, coefficients[i], f, result), XTRACT_BAD_STATE);
    }
    ASSERT_EQ(xtract_filterbank_entropies(NULL, data, 2, f, result), XTRACT_BAD_STATE);
    ASSERT_EQ(xtract_filterbank_entropies(NULL, data, 6, f, result), XTRACT_BAD_STATE);
    ASSERT_EQ(xtract_spectral_subband_centroids(NULL, data, 2, f, result), XTRACT_BAD_STATE);
    ASSERT_EQ(xtract_spectral_subband_centroids(NULL, data, 6, f, result), XTRACT_BAD_STATE);
    ASSERT_EQ(result[0], -1.0);

    ASSERT_EQ(xtract_log_filterbank_energies(NULL, data, 2, f, result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_filterbank_cepstrum(xttest_context(), data, 2, f, result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_filterbank_entropies(NULL, data, 4, f, result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_spectral_subband_centroids(NULL, data, 4, f, result), XTRACT_SUCCESS);
    xtract_free_filterbank(f);
}

UTEST(vector, log_filterbank_energies_are_the_log_of_the_sum_each_filter_passes)
{
    const double data[4] = {1.0, 2.0, 3.0, 4.0};
    const double gains[4] = {0.5, 0.25, 2.0, 1.0};
    xtract_filterbank *f = xtract_init_filterbank(8, 1, gains);
    double result[1] = {0.0};

    ASSERT_TRUE(f != NULL);
    ASSERT_EQ(xtract_log_filterbank_energies(NULL, data, 4, f, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], log(11.0));
    xtract_free_filterbank(f);
}

UTEST(vector, time_domain_vector_features_reject_an_empty_input)
{
    double data[2] = {1.0, 2.0};
    double result[4] = {-1.0, -1.0, -1.0, -1.0};

    ASSERT_EQ(xtract_dct(NULL, data, 0, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_autocorrelation(NULL, data, 0, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_amdf(NULL, data, 0, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_asdf(NULL, data, 0, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);

    ASSERT_EQ(xtract_dct(NULL, data, 1, NULL, result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_autocorrelation(NULL, data, 1, NULL, result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_amdf(NULL, data, 1, NULL, result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_asdf(NULL, data, 1, NULL, result), XTRACT_SUCCESS);
}

UTEST(vector, bark_coefficients_reject_an_empty_input_and_negative_or_unordered_limits)
{
    double data[8] = {1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0};
    double result[XTRACT_BARK_BANDS];
    ptrdiff_t limits[XTRACT_BARK_BANDS];
    int i;

    for (i = 0; i < XTRACT_BARK_BANDS; i++)
        limits[i] = i;
    result[0] = -1.0;

    ASSERT_EQ(xtract_bark_coefficients(NULL, data, 0, limits, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_bark_coefficients(NULL, data, 8, NULL, result), XTRACT_ARGUMENT_ERROR);
    limits[0] = -1;
    ASSERT_EQ(xtract_bark_coefficients(NULL, data, 8, limits, result), XTRACT_ARGUMENT_ERROR);
    limits[0] = 0;
    limits[5] = 3;
    ASSERT_EQ(xtract_bark_coefficients(NULL, data, 8, limits, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);

    limits[5] = 5;
    ASSERT_EQ(xtract_bark_coefficients(NULL, data, 8, limits, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 1.0, EPSILON);
}

UTEST(vector, harmonic_spectrum_rejects_an_odd_or_short_input_a_null_argv_and_out_of_range_arguments)
{
    double data[4] = {1.0, 1.0, 100.0, 200.0};
    double result[4] = {-1.0, -1.0, -1.0, -1.0};
    double argv[2] = {100.0, 0.1};

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 3, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 0, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 4, NULL, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = -100.0;
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 4, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = INFINITY;
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 4, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = 100.0;
    argv[1] = 1.5;
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 4, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[1] = -0.1;
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 4, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);

    argv[1] = 0.1;
    ASSERT_EQ(xtract_harmonic_spectrum(NULL, data, 4, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 1.0, EPSILON);
    CHECK_REL(result[2], 100.0, EPSILON);
}

UTEST(vector, subbands_accepts_only_features_that_reduce_a_plain_vector_to_one_scalar_in_its_unit)
{
    static const int allowed[] = {XTRACT_MEAN, XTRACT_RMS_AMPLITUDE, XTRACT_HIGHEST_VALUE, XTRACT_SUM};
    static const int rejected[] = {
        XTRACT_VARIANCE, XTRACT_IRREGULARITY_K, XTRACT_SPECTRAL_CENTROID, XTRACT_SPECTRAL_SLOPE,
        XTRACT_SPECTRUM, XTRACT_DIFFERENCE_VECTOR, XTRACT_SUBBANDS, XTRACT_IRREGULARITY_J, XTRACT_SMOOTHNESS,
        XTRACT_ZCR, XTRACT_LOUDNESS, XTRACT_FLATNESS, XTRACT_SHARPNESS, XTRACT_NONZERO_COUNT};
    double data[8] = {1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0};
    double result[2] = {-1.0, -1.0};
    ptrdiff_t argv[4] = {XTRACT_MEAN, 2, XTRACT_LINEAR_SUBBANDS, 0};
    size_t i;

    for (i = 0; i < sizeof(allowed) / sizeof(allowed[0]); i++)
    {
        argv[0] = allowed[i];
        ASSERT_EQ(xtract_descriptor(allowed[i])->argc, 0);
        ASSERT_EQ(xtract_descriptor(allowed[i])->is_scalar, XTRACT_TRUE);
        ASSERT_EQ(xtract_descriptor(allowed[i])->result.scalar.unit, xtract_descriptor(allowed[i])->data.unit);
        ASSERT_NE(xtract_descriptor(allowed[i])->data.format, XTRACT_SPECTRAL);
        ASSERT_NE(xtract_descriptor(allowed[i])->data.format, XTRACT_NO_DATA);
        ASSERT_EQ(xtract_subbands(NULL, data, 8, argv, result), XTRACT_SUCCESS);
    }
    for (i = 0; i < sizeof(rejected) / sizeof(rejected[0]); i++)
    {
        argv[0] = rejected[i];
        result[0] = -1.0;
        ASSERT_EQ(xtract_subbands(NULL, data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result[0], -1.0);
    }
}

UTEST(vector, spectra_with_frequencies_and_peak_spectrum_reject_a_bin_spacing_that_is_not_finite_and_above_zero)
{
    static const int derived[] = {XTRACT_MAGNITUDE_SPECTRUM, XTRACT_POWER_SPECTRUM, XTRACT_LOG_SPECTRUM, XTRACT_PHASE_SPECTRUM};
    const double spacings[4] = {0.0, -1.0, NAN, INFINITY};
    double data[8] = {0.0, 1.0, 0.0, -1.0, 0.0, 1.0, 0.0, -1.0};
    double result[8];
    double peak_argv[2] = {1.0, 0.0};
    size_t f;
    int n, s;

    for (s = 0; s < 4; s++)
    {
        for (n = 0; n < 8; n++)
            result[n] = -1.0;
        peak_argv[0] = spacings[s];
        for (f = 0; f < sizeof(derived) / sizeof(derived[0]); f++)
            ASSERT_EQ(xtract[derived[f]](NULL, data, 8, &spacings[s], result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(xtract_peak_spectrum(NULL, data, 4, peak_argv, result), XTRACT_ARGUMENT_ERROR);
        for (n = 0; n < 8; n++)
            ASSERT_EQ(result[n], -1.0);
    }
}

/* ===== xtract_moving_sum / average / variance / standard_deviation ===== */

static void fill_sentinel(double *result, int n)
{
    int i;
    for (i = 0; i < n; i++)
        result[i] = -1.0;
}

UTEST(vector, moving_sum_of_1_to_5_over_a_window_of_2)
{
    double data[5] = {1.0, 2.0, 3.0, 4.0, 5.0};
    double result[4];
    ptrdiff_t window = 2;

    ASSERT_EQ(xtract_moving_sum(NULL, data, 5, &window, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 3.0, EPSILON);
    CHECK_REL(result[1], 5.0, EPSILON);
    CHECK_REL(result[2], 7.0, EPSILON);
    CHECK_REL(result[3], 9.0, EPSILON);
}

UTEST(vector, moving_sum_over_a_window_of_n_is_the_total)
{
    double data[5] = {1.0, 2.0, 3.0, 4.0, 5.0};
    double result[2] = {-1.0, -1.0};
    ptrdiff_t window = 5;

    ASSERT_EQ(xtract_moving_sum(NULL, data, 5, &window, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 15.0, EPSILON);
    ASSERT_EQ(result[1], -1.0);
}

UTEST(vector, moving_sum_over_a_window_of_1_copies_the_series)
{
    double data[4] = {0.5, -2.0, 3.25, 7.0};
    double result[4];
    ptrdiff_t window = 1;
    int i;

    ASSERT_EQ(xtract_moving_sum(NULL, data, 4, &window, result), XTRACT_SUCCESS);
    for (i = 0; i < 4; i++)
        ASSERT_EQ(result[i], data[i]);
}

UTEST(vector, moving_sum_rejects_a_missing_or_out_of_range_window_and_leaves_result_untouched)
{
    double data[4] = {1.0, 2.0, 3.0, 4.0};
    double result[4];
    ptrdiff_t window;

    fill_sentinel(result, 4);
    ASSERT_EQ(xtract_moving_sum(NULL, data, 4, NULL, result), XTRACT_ARGUMENT_ERROR);
    window = 0;
    ASSERT_EQ(xtract_moving_sum(NULL, data, 4, &window, result), XTRACT_ARGUMENT_ERROR);
    window = 5;
    ASSERT_EQ(xtract_moving_sum(NULL, data, 4, &window, result), XTRACT_ARGUMENT_ERROR);
    window = 1;
    ASSERT_EQ(xtract_moving_sum(NULL, data, 0, &window, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);
    ASSERT_EQ(result[3], -1.0);
}

UTEST(vector, moving_sum_matches_xtract_sum_on_every_window)
{
    double data[8] = {3.0, -1.5, 4.25, 0.0, 2.0, 9.5, -6.0, 1.0};
    double result[8];
    double sum;
    ptrdiff_t window;
    int i;

    for (window = 1; window <= 8; window++)
    {
        ASSERT_EQ(xtract_moving_sum(NULL, data, 8, &window, result), XTRACT_SUCCESS);
        for (i = 0; i <= 8 - window; i++)
        {
            ASSERT_EQ(xtract_sum(NULL, data + i, window, NULL, &sum), XTRACT_SUCCESS);
            ASSERT_EQ(result[i], sum);
        }
    }
}

UTEST(vector, moving_sum_after_a_large_value_leaves_the_window_is_that_of_the_window)
{
    double data[4] = {1.0e20, 1.0, 1.0, 1.0};
    double result[3];
    ptrdiff_t window = 2;

    ASSERT_EQ(xtract_moving_sum(NULL, data, 4, &window, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[1], 2.0);
    ASSERT_EQ(result[2], 2.0);
    ASSERT_EQ(xtract_moving_average(NULL, data, 4, &window, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[1], 1.0);
    ASSERT_EQ(result[2], 1.0);
}

UTEST(vector, moving_sum_of_a_window_of_1_holds_opposite_extremes)
{
    double data[3] = {-1.0e308, 1.0e308, 0.0};
    double result[3];
    ptrdiff_t window = 1;

    ASSERT_EQ(xtract_moving_sum(NULL, data, 3, &window, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], -1.0e308);
    ASSERT_EQ(result[1], 1.0e308);
    ASSERT_EQ(result[2], 0.0);
}

UTEST(vector, moving_average_of_1_to_5_over_a_window_of_2)
{
    double data[5] = {1.0, 2.0, 3.0, 4.0, 5.0};
    double result[4];
    ptrdiff_t window = 2;

    ASSERT_EQ(xtract_moving_average(NULL, data, 5, &window, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 1.5, EPSILON);
    CHECK_REL(result[1], 2.5, EPSILON);
    CHECK_REL(result[2], 3.5, EPSILON);
    CHECK_REL(result[3], 4.5, EPSILON);
}

UTEST(vector, moving_average_matches_xtract_mean_on_every_window)
{
    double data[8] = {3.0, -1.5, 4.25, 0.0, 2.0, 9.5, -6.0, 1.0};
    double result[8];
    double mean;
    ptrdiff_t window = 3;
    int i;

    ASSERT_EQ(xtract_moving_average(NULL, data, 8, &window, result), XTRACT_SUCCESS);
    for (i = 0; i <= 8 - window; i++)
    {
        ASSERT_EQ(xtract_mean(NULL, data + i, window, NULL, &mean), XTRACT_SUCCESS);
        ASSERT_EQ(result[i], mean);
    }
}

UTEST(vector, moving_average_rejects_a_missing_or_out_of_range_window_and_leaves_result_untouched)
{
    double data[4] = {1.0, 2.0, 3.0, 4.0};
    double result[4];
    ptrdiff_t window;

    fill_sentinel(result, 4);
    ASSERT_EQ(xtract_moving_average(NULL, data, 4, NULL, result), XTRACT_ARGUMENT_ERROR);
    window = 0;
    ASSERT_EQ(xtract_moving_average(NULL, data, 4, &window, result), XTRACT_ARGUMENT_ERROR);
    window = 5;
    ASSERT_EQ(xtract_moving_average(NULL, data, 4, &window, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);
}

UTEST(vector, moving_variance_matches_xtract_variance_on_every_window)
{
    double data[8] = {3.0, -1.5, 4.25, 0.0, 2.0, 9.5, -6.0, 1.0};
    double result[8];
    double variance;
    ptrdiff_t window;
    int i;

    for (window = 2; window <= 8; window++)
    {
        ASSERT_EQ(xtract_moving_variance(NULL, data, 8, &window, result), XTRACT_SUCCESS);
        for (i = 0; i <= 8 - window; i++)
        {
            ASSERT_EQ(xtract_variance(NULL, data + i, window, NULL, &variance), XTRACT_SUCCESS);
            ASSERT_EQ(result[i], variance);
        }
    }
}

UTEST(vector, moving_variance_of_1_to_5_over_a_window_of_3_is_1)
{
    double data[5] = {1.0, 2.0, 3.0, 4.0, 5.0};
    double result[3];
    ptrdiff_t window = 3;
    int i;

    ASSERT_EQ(xtract_moving_variance(NULL, data, 5, &window, result), XTRACT_SUCCESS);
    for (i = 0; i < 3; i++)
        CHECK_REL(result[i], 1.0, EPSILON);
}

UTEST(vector, moving_variance_of_a_constant_tail_after_a_large_spike_is_exactly_zero)
{
    double data[8] = {1000000.3, 1.1, 1.1, 1.1, 1.1, 1.1, 1.1, 1.1};
    double result[7];
    ptrdiff_t window = 2;
    int i;

    ASSERT_EQ(xtract_moving_variance(NULL, data, 8, &window, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], (1000000.3 - 1.1) * (1000000.3 - 1.1) / 2.0, 1e-9);
    for (i = 1; i < 7; i++)
        ASSERT_EQ(result[i], 0.0);
}

UTEST(vector, moving_variance_after_a_large_value_leaves_the_window_is_that_of_the_window)
{
    double spike[6] = {1.0e8, 1.0, 2.0, 3.0, 4.0, 5.0};
    double larger[6] = {1.0e9, 1.1, 2.2, 3.3, 4.4, 5.5};
    double result[4];
    ptrdiff_t window = 3;
    int i;

    ASSERT_EQ(xtract_moving_variance(NULL, spike, 6, &window, result), XTRACT_SUCCESS);
    for (i = 1; i < 4; i++)
        CHECK_REL(result[i], 1.0, 1e-12);
    ASSERT_EQ(xtract_moving_variance(NULL, larger, 6, &window, result), XTRACT_SUCCESS);
    for (i = 1; i < 4; i++)
        CHECK_REL(result[i], 1.21, 1e-12);
}

UTEST(vector, moving_variance_rejects_a_window_below_2_and_leaves_result_untouched)
{
    double data[4] = {1.0, 2.0, 3.0, 4.0};
    double result[4];
    ptrdiff_t window;

    fill_sentinel(result, 4);
    ASSERT_EQ(xtract_moving_variance(NULL, data, 4, NULL, result), XTRACT_ARGUMENT_ERROR);
    window = 1;
    ASSERT_EQ(xtract_moving_variance(NULL, data, 4, &window, result), XTRACT_ARGUMENT_ERROR);
    window = 5;
    ASSERT_EQ(xtract_moving_variance(NULL, data, 4, &window, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);
    window = 2;
    ASSERT_EQ(xtract_moving_variance(NULL, data, 4, &window, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 0.5, EPSILON);
    CHECK_REL(result[2], 0.5, EPSILON);
    ASSERT_EQ(result[3], -1.0);
}

UTEST(vector, moving_standard_deviation_is_the_square_root_of_the_moving_variance)
{
    double data[8] = {3.0, -1.5, 4.25, 0.0, 2.0, 9.5, -6.0, 1.0};
    double variance[6];
    double deviation[6];
    ptrdiff_t window = 3;
    int i;

    ASSERT_EQ(xtract_moving_variance(NULL, data, 8, &window, variance), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_moving_standard_deviation(NULL, data, 8, &window, deviation), XTRACT_SUCCESS);
    for (i = 0; i < 6; i++)
        CHECK_REL(deviation[i], sqrt(variance[i]), EPSILON);
    CHECK_REL(deviation[0], sqrt(9.145833333333334), EPSILON);
}

UTEST(vector, moving_standard_deviation_rejects_a_window_below_2_and_leaves_result_untouched)
{
    double data[4] = {1.0, 2.0, 3.0, 4.0};
    double result[4];
    ptrdiff_t window = 1;

    fill_sentinel(result, 4);
    ASSERT_EQ(xtract_moving_standard_deviation(NULL, data, 4, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_moving_standard_deviation(NULL, data, 4, &window, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);
}

/* ===== xtract_moving_max / moving_min ===== */

UTEST(vector, moving_max_and_min_of_a_mixed_series_over_a_window_of_3)
{
    double data[7] = {1.0, 3.0, 2.0, 5.0, 4.0, 0.0, 6.0};
    double expected_max[5] = {3.0, 5.0, 5.0, 5.0, 6.0};
    double expected_min[5] = {1.0, 2.0, 2.0, 0.0, 0.0};
    double result[5];
    ptrdiff_t window = 3;
    int i;

    ASSERT_EQ(xtract_moving_max(xttest_context(), data, 7, &window, result), XTRACT_SUCCESS);
    for (i = 0; i < 5; i++)
        ASSERT_EQ(result[i], expected_max[i]);
    ASSERT_EQ(xtract_moving_min(xttest_context(), data, 7, &window, result), XTRACT_SUCCESS);
    for (i = 0; i < 5; i++)
        ASSERT_EQ(result[i], expected_min[i]);
}

UTEST(vector, moving_max_and_min_leave_out_a_nan_wherever_it_stands)
{
    double after[3] = {1.0, NAN, 2.0};
    double before[3] = {NAN, 1.0, 2.0};
    double result[2];
    ptrdiff_t window = 2;

    ASSERT_EQ(xtract_moving_max(xttest_context(), after, 3, &window, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 1.0);
    ASSERT_EQ(result[1], 2.0);
    ASSERT_EQ(xtract_moving_max(xttest_context(), before, 3, &window, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 1.0);
    ASSERT_EQ(result[1], 2.0);
    ASSERT_EQ(xtract_moving_min(xttest_context(), after, 3, &window, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 1.0);
    ASSERT_EQ(result[1], 2.0);
    ASSERT_EQ(xtract_moving_min(xttest_context(), before, 3, &window, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 1.0);
    ASSERT_EQ(result[1], 1.0);
}

UTEST(vector, moving_max_and_min_of_a_window_of_only_nans_are_nan)
{
    double data[4] = {3.0, NAN, NAN, 1.0};
    double result[3];
    ptrdiff_t window = 2;

    ASSERT_EQ(xtract_moving_max(xttest_context(), data, 4, &window, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 3.0);
    ASSERT_TRUE(isnan(result[1]));
    ASSERT_EQ(result[2], 1.0);
    ASSERT_EQ(xtract_moving_min(xttest_context(), data, 4, &window, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 3.0);
    ASSERT_TRUE(isnan(result[1]));
    ASSERT_EQ(result[2], 1.0);
}

UTEST(vector, moving_max_of_a_falling_series_drops_each_value_as_it_leaves_the_window)
{
    double data[5] = {5.0, 4.0, 3.0, 2.0, 1.0};
    double result[4];
    ptrdiff_t window = 2;
    int i;

    ASSERT_EQ(xtract_moving_max(xttest_context(), data, 5, &window, result), XTRACT_SUCCESS);
    for (i = 0; i < 4; i++)
        ASSERT_EQ(result[i], data[i]);
    ASSERT_EQ(xtract_moving_min(xttest_context(), data, 5, &window, result), XTRACT_SUCCESS);
    for (i = 0; i < 4; i++)
        ASSERT_EQ(result[i], data[i + 1]);
}

UTEST(vector, moving_max_of_a_rising_series_follows_the_newest_value)
{
    double data[5] = {1.0, 2.0, 3.0, 4.0, 5.0};
    double result[3];
    ptrdiff_t window = 3;
    int i;

    ASSERT_EQ(xtract_moving_max(xttest_context(), data, 5, &window, result), XTRACT_SUCCESS);
    for (i = 0; i < 3; i++)
        ASSERT_EQ(result[i], data[i + 2]);
    ASSERT_EQ(xtract_moving_min(xttest_context(), data, 5, &window, result), XTRACT_SUCCESS);
    for (i = 0; i < 3; i++)
        ASSERT_EQ(result[i], data[i]);
}

UTEST(vector, moving_max_and_min_match_the_block_features_on_every_window)
{
    double data[12] = {3.0, -1.5, 4.25, 0.0, 2.0, 9.5, -6.0, 1.0, 1.0, 7.0, -2.5, 3.0};
    double result[12];
    double block;
    double below_all = -100.0;
    ptrdiff_t window;
    int i;

    for (window = 1; window <= 12; window++)
    {
        ASSERT_EQ(xtract_moving_max(xttest_context(), data, 12, &window, result), XTRACT_SUCCESS);
        for (i = 0; i <= 12 - window; i++)
        {
            ASSERT_EQ(xtract_highest_value(NULL, data + i, window, NULL, &block), XTRACT_SUCCESS);
            ASSERT_EQ(result[i], block);
        }
        ASSERT_EQ(xtract_moving_min(xttest_context(), data, 12, &window, result), XTRACT_SUCCESS);
        for (i = 0; i <= 12 - window; i++)
        {
            ASSERT_EQ(xtract_lowest_value(NULL, data + i, window, &below_all, &block), XTRACT_SUCCESS);
            ASSERT_EQ(result[i], block);
        }
    }
}

UTEST(vector, moving_max_over_a_window_of_n_is_the_overall_maximum)
{
    double data[5] = {1.0, 7.0, 3.0, 4.0, 5.0};
    double result[2] = {-1.0, -1.0};
    ptrdiff_t window = 5;

    ASSERT_EQ(xtract_moving_max(xttest_context(), data, 5, &window, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 7.0);
    ASSERT_EQ(result[1], -1.0);
    ASSERT_EQ(xtract_moving_min(xttest_context(), data, 5, &window, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 1.0);
    ASSERT_EQ(result[1], -1.0);
}

UTEST(vector, moving_max_of_one_element_leaves_out_each_nan)
{
    const double data[4] = {NAN, 2.0, NAN, 3.0};
    double result[4];
    const ptrdiff_t window = 1;
    xtract_context *ctx = xtract_context_new(4);

    ASSERT_TRUE(ctx != NULL);
    ASSERT_EQ(xtract_moving_max(ctx, data, 4, &window, result), XTRACT_SUCCESS);
    ASSERT_TRUE(isnan(result[0]));
    ASSERT_EQ(result[1], 2.0);
    ASSERT_TRUE(isnan(result[2]));
    ASSERT_EQ(result[3], 3.0);
    xtract_context_delete(ctx);
}

UTEST(vector, moving_max_and_min_reject_a_missing_or_out_of_range_window_and_leave_result_untouched)
{
    double data[4] = {1.0, 2.0, 3.0, 4.0};
    double result[4];
    ptrdiff_t window;

    fill_sentinel(result, 4);
    ASSERT_EQ(xtract_moving_max(xttest_context(), data, 4, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_moving_min(xttest_context(), data, 4, NULL, result), XTRACT_ARGUMENT_ERROR);
    window = 0;
    ASSERT_EQ(xtract_moving_max(xttest_context(), data, 4, &window, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_moving_min(xttest_context(), data, 4, &window, result), XTRACT_ARGUMENT_ERROR);
    window = 5;
    ASSERT_EQ(xtract_moving_max(xttest_context(), data, 4, &window, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_moving_min(xttest_context(), data, 4, &window, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);
    ASSERT_EQ(result[3], -1.0);
}

static void ewma_by_definition(const double *data, int t, double alpha, double *mean, double *variance)
{
    double weight;
    double total = 0.0;
    double sum = 0.0;
    int i;

    for (i = 0; i <= t; i++)
    {
        weight = i == 0 ? pow(1.0 - alpha, t) : alpha * pow(1.0 - alpha, t - i);
        total += weight;
        sum += weight * data[i];
    }
    *mean = sum / total;
    *variance = 0.0;
    for (i = 0; i <= t; i++)
    {
        weight = i == 0 ? pow(1.0 - alpha, t) : alpha * pow(1.0 - alpha, t - i);
        *variance += weight * (data[i] - *mean) * (data[i] - *mean) / total;
    }
}

UTEST(vector, ewma_average_of_1_to_5_with_an_alpha_of_a_half)
{
    double data[5] = {1.0, 2.0, 3.0, 4.0, 5.0};
    double result[5];
    double alpha = 0.5;

    ASSERT_EQ(xtract_ewma_average(NULL, data, 5, &alpha, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 1.0);
    ASSERT_EQ(result[1], 1.5);
    ASSERT_EQ(result[2], 2.25);
    ASSERT_EQ(result[3], 3.125);
    ASSERT_EQ(result[4], 4.0625);
}

UTEST(vector, ewma_average_with_an_alpha_of_1_copies_the_series)
{
    double data[4] = {3.0, -1.5, 4.25, 0.0};
    double result[4];
    double alpha = 1.0;
    int i;

    ASSERT_EQ(xtract_ewma_average(NULL, data, 4, &alpha, result), XTRACT_SUCCESS);
    for (i = 0; i < 4; i++)
        ASSERT_EQ(result[i], data[i]);
}

UTEST(vector, ewma_average_with_an_alpha_of_0_holds_the_first_value)
{
    double data[4] = {3.0, -1.5, 4.25, 0.0};
    double result[4];
    double alpha = 0.0;
    int i;

    ASSERT_EQ(xtract_ewma_average(NULL, data, 4, &alpha, result), XTRACT_SUCCESS);
    for (i = 0; i < 4; i++)
        ASSERT_EQ(result[i], 3.0);
}

UTEST(vector, ewma_average_and_variance_match_the_weighted_definitions_at_every_position)
{
    double data[8] = {3.0, -1.5, 4.25, 0.0, 2.0, 9.5, -6.0, 1.0};
    double average[8];
    double variance[8];
    double alphas[3] = {0.1, 0.5, 0.9};
    double mean, expected;
    int a, t;

    for (a = 0; a < 3; a++)
    {
        ASSERT_EQ(xtract_ewma_average(NULL, data, 8, &alphas[a], average), XTRACT_SUCCESS);
        ASSERT_EQ(xtract_ewma_variance(NULL, data, 8, &alphas[a], variance), XTRACT_SUCCESS);
        for (t = 0; t < 8; t++)
        {
            ewma_by_definition(data, t, alphas[a], &mean, &expected);
            CHECK_REL(average[t], mean, EPSILON);
            CHECK_NEAR(variance[t], expected, EPSILON);
        }
    }
}

UTEST(vector, ewma_variance_of_1_to_5_with_an_alpha_of_a_half)
{
    double data[5] = {1.0, 2.0, 3.0, 4.0, 5.0};
    double result[5];
    double alpha = 0.5;

    ASSERT_EQ(xtract_ewma_variance(NULL, data, 5, &alpha, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], 0.25);
    ASSERT_EQ(result[2], 0.6875);
    ASSERT_EQ(result[3], 1.109375);
    ASSERT_EQ(result[4], 1.43359375);
}

UTEST(vector, ewma_variance_of_a_constant_series_is_exactly_zero)
{
    double data[6] = {1.0e9, 1.0e9, 1.0e9, 1.0e9, 1.0e9, 1.0e9};
    double result[6];
    double alpha = 0.3;
    int i;

    ASSERT_EQ(xtract_ewma_variance(NULL, data, 6, &alpha, result), XTRACT_SUCCESS);
    for (i = 0; i < 6; i++)
        ASSERT_EQ(result[i], 0.0);
}

UTEST(vector, ewma_variance_of_a_series_with_a_large_offset_is_that_of_its_deviations)
{
    double deviations[32];
    double offset[32];
    double expected[32];
    double result[32];
    double alpha = 0.1;
    int i;

    for (i = 0; i < 32; i++)
    {
        deviations[i] = ((i * 7) % 11 - 5) / 8.0;
        offset[i] = 1.0e7 + deviations[i];
    }

    ASSERT_EQ(xtract_ewma_variance(NULL, deviations, 32, &alpha, expected), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_ewma_variance(NULL, offset, 32, &alpha, result), XTRACT_SUCCESS);
    for (i = 0; i < 32; i++)
        CHECK_REL(result[i], expected[i], 8 * DBL_EPSILON);
}

UTEST(vector, ewma_variance_after_a_distant_first_value_keeps_the_variation_of_the_rest)
{
    double distant[256];
    double near[256];
    double expected[256];
    double result[256];
    double alpha = 0.5;
    int i;

    distant[0] = 0x1p54;
    near[0] = 0.0;
    for (i = 1; i < 256; i++)
        distant[i] = near[i] = (double)((i - 1) % 2);

    ASSERT_EQ(xtract_ewma_variance(NULL, near, 256, &alpha, expected), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_ewma_variance(NULL, distant, 256, &alpha, result), XTRACT_SUCCESS);
    for (i = 224; i < 256; i++)
        CHECK_REL(result[i], expected[i], 8 * DBL_EPSILON);
}

UTEST(vector, ewma_variance_with_an_alpha_of_1_is_exactly_zero)
{
    double data[4] = {3.0, -1.5, 4.25, 0.0};
    double result[4];
    double alpha = 1.0;
    int i;

    ASSERT_EQ(xtract_ewma_variance(NULL, data, 4, &alpha, result), XTRACT_SUCCESS);
    for (i = 0; i < 4; i++)
        ASSERT_EQ(result[i], 0.0);
}

UTEST(vector, ewma_average_and_variance_reject_a_missing_or_out_of_range_alpha_and_leave_result_untouched)
{
    double data[4] = {1.0, 2.0, 3.0, 4.0};
    double result[4];
    double alpha;

    fill_sentinel(result, 4);
    ASSERT_EQ(xtract_ewma_average(NULL, data, 4, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_ewma_variance(NULL, data, 4, NULL, result), XTRACT_ARGUMENT_ERROR);
    alpha = -0.5;
    ASSERT_EQ(xtract_ewma_average(NULL, data, 4, &alpha, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_ewma_variance(NULL, data, 4, &alpha, result), XTRACT_ARGUMENT_ERROR);
    alpha = 1.5;
    ASSERT_EQ(xtract_ewma_average(NULL, data, 4, &alpha, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_ewma_variance(NULL, data, 4, &alpha, result), XTRACT_ARGUMENT_ERROR);
    alpha = NAN;
    ASSERT_EQ(xtract_ewma_average(NULL, data, 4, &alpha, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_ewma_variance(NULL, data, 4, &alpha, result), XTRACT_ARGUMENT_ERROR);
    alpha = 0.5;
    ASSERT_EQ(xtract_ewma_average(NULL, data, 0, &alpha, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_ewma_variance(NULL, data, 0, &alpha, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);
    ASSERT_EQ(result[3], -1.0);
}

/* ===== Spectral contrast ===== */

UTEST(spectral_contrast, log_ratio_of_the_top_and_bottom_fraction_of_each_band)
{
    double data[] = {1.0, 4.0, 2.0, 2.0, 8.0, 1.0, 1.0, 1.0,
                     50.0, 100.0, 150.0, 250.0, 300.0, 500.0, 600.0, 700.0};
    double argv[] = {2.0, 200.0, 0.5};
    double result[3] = {-1.0, -1.0, -1.0};
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 16, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], log(2.0), EPSILON);
    CHECK_REL(result[1], log(4.0), EPSILON);
    CHECK_NEAR(result[2], 0.0, EPSILON);
}

UTEST(spectral_contrast, a_quotient_above_the_largest_double_gives_the_logarithm_of_the_definition)
{
    double data[] = {1e-300, 1e10, 2.0, 6.0, 100.0, 150.0, 300.0, 400.0};
    double argv[] = {1.0, 200.0, 0.0};
    double result[2] = {-1.0, -1.0};
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_SUCCESS);
    ASSERT_TRUE(isfinite(result[0]));
    CHECK_REL(result[0], 310.0 * log(10.0), 1e-12);
    ASSERT_TRUE(isfinite(result[1]));
    CHECK_REL(result[1], log(3.0), EPSILON);
}

UTEST(spectral_contrast, a_mean_of_several_coefficients_near_the_largest_double_stays_finite)
{
    /* Half of the upper band is two bins, so its peak is the mean of two
     * coefficients of 0.3 DBL_MAX */
    double data[12] = {2.0, 6.0, 1.0, 1.0, 0.3 * DBL_MAX, 0.3 * DBL_MAX, 100.0, 150.0, 300.0, 400.0, 500.0, 600.0};
    double argv[] = {1.0, 200.0, 0.5};
    double result[2] = {-1.0, -1.0};

    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 12, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], log(3.0), EPSILON);
    CHECK_REL(result[1], log(0.3 * DBL_MAX), EPSILON);
}

UTEST(spectral_contrast, a_sum_of_coefficients_above_the_largest_double_leaves_the_mean_finite)
{
    /* The whole of the upper band is averaged at each end: four coefficients
     * of 0.3 DBL_MAX, whose sum is above DBL_MAX */
    double data[12] = {2.0, 6.0, 0.3 * DBL_MAX, 0.3 * DBL_MAX, 0.3 * DBL_MAX, 0.3 * DBL_MAX,
                       100.0, 150.0, 300.0, 400.0, 500.0, 600.0};
    double argv[] = {1.0, 200.0, 1.0};
    double result[2] = {-1.0, -1.0};

    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 12, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], 0.0);

    /* Half of it: the two largest are 0.6 and 0.9 DBL_MAX, with a mean of
     * 0.75 DBL_MAX, over the two smallest, with a mean of 0.2 DBL_MAX */
    data[2] = 0.1 * DBL_MAX;
    data[4] = 0.6 * DBL_MAX;
    data[5] = 0.9 * DBL_MAX;
    argv[2] = 0.5;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 12, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], log(3.0), EPSILON);
    CHECK_REL(result[1], log(3.75), EPSILON);

    /* Both halves: the two smallest are 0.6 and 0.7 DBL_MAX, with a mean of
     * 0.65 DBL_MAX, and the two largest have one of 0.85 DBL_MAX */
    data[2] = 0.7 * DBL_MAX;
    data[3] = 0.8 * DBL_MAX;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 12, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], log(3.0), EPSILON);
    CHECK_REL(result[1], log(0.85 / 0.65), EPSILON);
}

UTEST(spectral_contrast, a_spectrum_of_one_element_has_no_result)
{
    /* One element lies in only one of the two bands */
    const double data[2] = {1.0, 100.0};
    const double argv[] = {1.0, 200.0, 0.5};
    double result[2] = {-1.0, -1.0};

    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 2, argv, result), XTRACT_NO_RESULT);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], 0.0);
}

UTEST(spectral_contrast, a_contrast_near_zero_between_large_coefficients_keeps_its_relative_accuracy)
{
    double data[] = {0x1p996, 0x1p996 * (1.0 + 0x1p-45), 2.0, 6.0, 100.0, 150.0, 300.0, 400.0};
    double argv[] = {1.0, 200.0, 0.0};
    double result[2] = {-1.0, -1.0};
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_SUCCESS);
    ASSERT_TRUE(isfinite(result[0]));
    CHECK_REL(result[0], 0x1p-45, 1e-10);
}

UTEST(spectral_contrast, a_fraction_of_zero_still_averages_one_bin_at_each_end)
{
    double data[] = {3.0, 1.0, 6.0, 2.0, 100.0, 200.0, 300.0, 400.0};
    double argv[] = {1.0, 1000.0, 0.0};
    double result[2] = {-1.0, -1.0};
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_NO_RESULT);
    argv[1] = 250.0;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], log(3.0), EPSILON);
    CHECK_REL(result[1], log(3.0), EPSILON);
}

UTEST(spectral_contrast, a_fraction_of_one_gives_no_contrast)
{
    double data[] = {3.0, 1.0, 6.0, 2.0, 100.0, 200.0, 300.0, 400.0};
    double argv[] = {1.0, 250.0, 1.0};
    double result[2] = {-1.0, -1.0};
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_SUCCESS);
    CHECK_NEAR(result[0], 0.0, EPSILON);
    CHECK_NEAR(result[1], 0.0, EPSILON);
}

UTEST(spectral_contrast, the_first_band_lies_below_the_edge_and_the_last_runs_to_the_highest_bin)
{
    double data[] = {1.0, 3.0, 2.0, 10.0, 100.0, 500.0, 2000.0, 50000.0};
    double argv[] = {1.0, 1000.0, 0.0};
    double result[2] = {-1.0, -1.0};
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], log(3.0), EPSILON);
    CHECK_REL(result[1], log(5.0), EPSILON);
}

UTEST(spectral_contrast, the_bands_double_from_the_edge_and_a_bin_on_an_edge_joins_the_upper_band)
{
    double data[] = {1.0, 2.0, 4.0, 8.0, 100.0, 200.0, 400.0, 800.0};
    double argv[] = {2.0, 200.0, 0.0};
    double result[3] = {-1.0, -1.0, -1.0};
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_SUCCESS);
    CHECK_NEAR(result[0], 0.0, EPSILON);
    CHECK_NEAR(result[1], 0.0, EPSILON);
    CHECK_REL(result[2], log(2.0), EPSILON);
    data[6] = 399.0;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_SUCCESS);
    CHECK_NEAR(result[0], 0.0, EPSILON);
    CHECK_REL(result[1], log(2.0), EPSILON);
    CHECK_NEAR(result[2], 0.0, EPSILON);
}

UTEST(spectral_contrast, is_unchanged_by_a_common_gain)
{
    double data[] = {1.0, 4.0, 2.0, 2.0, 8.0, 1.0, 1.0, 1.0,
                     50.0, 100.0, 150.0, 250.0, 300.0, 500.0, 600.0, 700.0};
    double argv[] = {2.0, 200.0, 0.5};
    double a[3], b[3];
    int n;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 16, argv, a), XTRACT_SUCCESS);
    for (n = 0; n < 8; n++)
        data[n] *= 1e-3;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 16, argv, b), XTRACT_SUCCESS);
    for (n = 0; n < 3; n++)
        CHECK_NEAR(a[n], b[n], 1e-9);
}

UTEST(spectral_contrast, the_default_layout_fits_a_1024_point_spectrum_at_44100_hz)
{
    double data[1024];
    double argv[] = {6.0, 200.0, 0.02};
    double result[7];
    int n;
    for (n = 0; n < 512; n++)
    {
        data[n] = 1.0 + (n % 7 == 0 ? 9.0 : 0.0);
        data[512 + n] = (n + 1) * 44100.0 / 1024.0;
    }
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 1024, argv, result), XTRACT_SUCCESS);
    for (n = 0; n < 7; n++)
        CHECK_REL(result[n], log(10.0), EPSILON);
}

UTEST(spectral_contrast, a_band_with_no_bin_has_no_result_and_zeroes_the_output)
{
    double data[] = {1.0, 2.0, 3.0, 4.0, 100.0, 200.0, 300.0, 400.0};
    double argv[] = {3.0, 1000.0, 0.0};
    double result[4] = {-1.0, -1.0, -1.0, -1.0};
    int n;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_NO_RESULT);
    for (n = 0; n < 4; n++)
        ASSERT_EQ(result[n], 0.0);

    /* One bin, at 2 Hz, leaves every band above the first empty */
    for (n = 0; n < 4; n++)
        result[n] = -1.0;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 2, argv, result), XTRACT_NO_RESULT);
    for (n = 0; n < 4; n++)
        ASSERT_EQ(result[n], 0.0);
}

UTEST(spectral_contrast, a_valley_of_either_zero_has_no_result)
{
    double data[] = {0.0, 2.0, 3.0, 4.0, 100.0, 200.0, 300.0, 400.0};
    double argv[] = {1.0, 250.0, 0.0};
    double result[2] = {-1.0, -1.0};
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_NO_RESULT);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], 0.0);
    data[0] = -0.0;
    result[0] = result[1] = -1.0;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_NO_RESULT);
    ASSERT_EQ(result[0], 0.0);
}

UTEST(spectral_contrast, a_coefficient_below_0_or_a_nan_is_an_argument_error_whatever_its_frequency)
{
    const double outside[2] = {-0x1p-1074, NAN};
    double argv[] = {1.0, 250.0, 0.0};
    int i, at;

    for (at = 0; at < 4; at++)
        for (i = 0; i < 2; i++)
        {
            double data[] = {3.0, 5.0, 6.0, 2.0, 100.0, 200.0, 300.0, 400.0};
            double result[2] = {-1.0, -1.0};

            data[at] = outside[i];
            ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
            data[4 + at] = NAN;
            ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
            ASSERT_EQ(result[0], -1.0);
            ASSERT_EQ(result[1], -1.0);
        }
}

UTEST(spectral_contrast, rejects_bad_arguments)
{
    double data[] = {1.0, 2.0, 3.0, 4.0, 100.0, 200.0, 300.0, 400.0};
    double argv[] = {1.0, 250.0, 0.5};
    double result[2] = {-1.0, -1.0};
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 7, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 0, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, NULL, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = 0.0;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = 1.5;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = NAN;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = 2.0 * (double)XTRACT_MAX_LENGTH;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = 1.0;
    argv[1] = -1.0;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[1] = 0.0;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[1] = NAN;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[1] = INFINITY;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[1] = 250.0;
    argv[2] = -0.1;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[2] = 1.1;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[2] = NAN;
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);
    ASSERT_EQ(result[1], -1.0);
}

/* ===== Spectral valleys ===== */

UTEST(spectral_valleys, log_of_the_mean_of_the_bottom_fraction_of_each_band)
{
    /* Half of the three coefficients below 200 Hz is two of them, 1 and 2 */
    double data[] = {1.0, 4.0, 2.0, 2.0, 8.0, 1.0, 1.0, 1.0,
                     50.0, 100.0, 150.0, 250.0, 300.0, 500.0, 600.0, 700.0};
    double argv[] = {2.0, 200.0, 0.5};
    double result[3] = {-1.0, -1.0, -1.0};
    ASSERT_EQ(xtract_spectral_valleys(xttest_context(), data, 16, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], log(1.5), EPSILON);
    CHECK_REL(result[1], log(2.0), EPSILON);
    ASSERT_EQ(result[2], 0.0);
}

UTEST(spectral_valleys, the_contrast_of_a_band_plus_its_valley_is_the_log_of_the_mean_of_its_top_fraction)
{
    double data[] = {1.0, 4.0, 2.0, 2.0, 8.0, 1.0, 1.0, 1.0,
                     50.0, 100.0, 150.0, 250.0, 300.0, 500.0, 600.0, 700.0};
    double argv[] = {2.0, 200.0, 0.5};
    double valleys[3], contrasts[3];
    ASSERT_EQ(xtract_spectral_valleys(xttest_context(), data, 16, argv, valleys), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_spectral_contrast(xttest_context(), data, 16, argv, contrasts), XTRACT_SUCCESS);
    CHECK_REL(contrasts[0] + valleys[0], log(3.0), EPSILON);
    CHECK_REL(contrasts[1] + valleys[1], log(8.0), EPSILON);
    CHECK_NEAR(contrasts[2] + valleys[2], 0.0, EPSILON);
}

UTEST(spectral_valleys, grow_by_the_log_of_a_common_gain)
{
    double data[] = {1.0, 4.0, 2.0, 2.0, 8.0, 1.0, 1.0, 1.0,
                     50.0, 100.0, 150.0, 250.0, 300.0, 500.0, 600.0, 700.0};
    double argv[] = {2.0, 200.0, 0.5};
    double a[3], b[3];
    int n;
    ASSERT_EQ(xtract_spectral_valleys(xttest_context(), data, 16, argv, a), XTRACT_SUCCESS);
    for (n = 0; n < 8; n++)
        data[n] *= 1e-3;
    ASSERT_EQ(xtract_spectral_valleys(xttest_context(), data, 16, argv, b), XTRACT_SUCCESS);
    for (n = 0; n < 3; n++)
        CHECK_REL(b[n], a[n] + log(1e-3), EPSILON);
}

UTEST(spectral_valleys, the_valleys_at_the_ends_of_the_range_of_a_double_are_finite)
{
    /* The whole of the upper band is averaged: four coefficients of
     * 0.3 DBL_MAX, whose sum is above DBL_MAX */
    double data[12] = {0x1p-1074, 0x1p-1074, 0.3 * DBL_MAX, 0.3 * DBL_MAX, 0.3 * DBL_MAX, 0.3 * DBL_MAX,
                       100.0, 150.0, 300.0, 400.0, 500.0, 600.0};
    double argv[] = {1.0, 200.0, 1.0};
    double result[2] = {-1.0, -1.0};

    ASSERT_EQ(xtract_spectral_valleys(xttest_context(), data, 12, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], -1074.0 * log(2.0), EPSILON);
    CHECK_REL(result[1], log(0.3) + 1024.0 * log(2.0), EPSILON);
}

UTEST(spectral_valleys, a_fraction_of_zero_gives_the_log_of_the_smallest_coefficient_of_each_band)
{
    double data[] = {3.0, 1.0, 6.0, 2.0, 100.0, 200.0, 300.0, 400.0};
    double argv[] = {1.0, 250.0, 0.0};
    double result[2] = {-1.0, -1.0};
    ASSERT_EQ(xtract_spectral_valleys(xttest_context(), data, 8, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 0.0);
    CHECK_REL(result[1], log(2.0), EPSILON);
}

UTEST(spectral_valleys, a_band_with_no_bin_has_no_result_and_zeroes_the_output)
{
    double data[] = {1.0, 2.0, 3.0, 4.0, 100.0, 200.0, 300.0, 400.0};
    double argv[] = {3.0, 1000.0, 0.0};
    double result[4] = {-1.0, -1.0, -1.0, -1.0};
    int n;
    ASSERT_EQ(xtract_spectral_valleys(xttest_context(), data, 8, argv, result), XTRACT_NO_RESULT);
    for (n = 0; n < 4; n++)
        ASSERT_EQ(result[n], 0.0);
}

UTEST(spectral_valleys, a_mean_of_the_smallest_coefficients_of_either_zero_has_no_result)
{
    double data[] = {0.0, 2.0, 3.0, 4.0, 100.0, 200.0, 300.0, 400.0};
    double argv[] = {1.0, 250.0, 0.0};
    double result[2] = {-1.0, -1.0};
    ASSERT_EQ(xtract_spectral_valleys(xttest_context(), data, 8, argv, result), XTRACT_NO_RESULT);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], 0.0);
    data[0] = -0.0;
    result[0] = result[1] = -1.0;
    ASSERT_EQ(xtract_spectral_valleys(xttest_context(), data, 8, argv, result), XTRACT_NO_RESULT);
    ASSERT_EQ(result[0], 0.0);
}

UTEST(spectral_valleys, a_coefficient_below_0_or_a_nan_is_an_argument_error_whatever_its_frequency)
{
    const double outside[2] = {-0x1p-1074, NAN};
    double argv[] = {1.0, 250.0, 0.0};
    int i, at;

    for (at = 0; at < 4; at++)
        for (i = 0; i < 2; i++)
        {
            double data[] = {3.0, 5.0, 6.0, 2.0, 100.0, 200.0, 300.0, 400.0};
            double result[2] = {-1.0, -1.0};

            data[at] = outside[i];
            ASSERT_EQ(xtract_spectral_valleys(xttest_context(), data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
            data[4 + at] = NAN;
            ASSERT_EQ(xtract_spectral_valleys(xttest_context(), data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
            ASSERT_EQ(result[0], -1.0);
            ASSERT_EQ(result[1], -1.0);
        }
}

UTEST(spectral_valleys, rejects_the_arguments_that_the_contrast_rejects)
{
    double data[] = {1.0, 2.0, 3.0, 4.0, 100.0, 200.0, 300.0, 400.0};
    double argv[] = {1.0, 250.0, 0.5};
    double result[2] = {-1.0, -1.0};
    ASSERT_EQ(xtract_spectral_valleys(xttest_context(), data, 7, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_spectral_valleys(xttest_context(), data, 8, NULL, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = 0.0;
    ASSERT_EQ(xtract_spectral_valleys(xttest_context(), data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = 1.0;
    argv[1] = 0.0;
    ASSERT_EQ(xtract_spectral_valleys(xttest_context(), data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[1] = 250.0;
    argv[2] = 1.1;
    ASSERT_EQ(xtract_spectral_valleys(xttest_context(), data, 8, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);
    ASSERT_EQ(result[1], -1.0);
}

/* ===== Chroma ===== */

enum
{
    PC_C = 0,
    PC_D_SHARP = 3,
    PC_E = 4,
    PC_G = 7,
    PC_A = 9
};

UTEST(chroma, a_bin_at_the_reference_is_a_and_c_lies_three_semitones_above)
{
    double data[] = {1.0, 1.0, 440.0, 440.0 * pow(2.0, 3.0 / 12.0)};
    double argv[] = {440.0, 0.0, 0.0};
    double result[XTRACT_PITCH_CLASSES];
    int n;
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_SUCCESS);
    for (n = 0; n < XTRACT_PITCH_CLASSES; n++)
        CHECK_NEAR(result[n], n == PC_A || n == PC_C ? 1.0 : 0.0, EPSILON);
}

UTEST(chroma, a_coefficient_below_0_or_a_nan_is_an_argument_error_whatever_its_frequency)
{
    const double outside[2] = {-0x1p-1074, NAN};
    double argv[] = {440.0, 0.0, 0.0};
    int i, at, n;

    for (at = 0; at < 3; at++)
        for (i = 0; i < 2; i++)
        {
            double data[] = {1.0, 2.0, 3.0, 0.0, 440.0, 880.0};
            double result[XTRACT_PITCH_CLASSES];

            for (n = 0; n < XTRACT_PITCH_CLASSES; n++)
                result[n] = -7.5;
            data[at] = outside[i];
            ASSERT_EQ(xtract_chroma(NULL, data, 6, argv, result), XTRACT_ARGUMENT_ERROR);
            for (n = 0; n < XTRACT_PITCH_CLASSES; n++)
                ASSERT_EQ(result[n], -7.5);
            data[at] = -0.0;
            ASSERT_EQ(xtract_chroma(NULL, data, 6, argv, result), XTRACT_SUCCESS);
            ASSERT_EQ(result[PC_A], 1.0);
        }
}

UTEST(chroma, every_octave_of_a_pitch_folds_into_one_class_and_the_classes_sum)
{
    double data[] = {1.0, 2.0, 3.0, 0.5, 55.0, 110.0, 880.0, 7040.0};
    double argv[] = {440.0, 0.0, 0.0};
    double result[XTRACT_PITCH_CLASSES];
    int n;
    ASSERT_EQ(xtract_chroma(NULL, data, 8, argv, result), XTRACT_SUCCESS);
    for (n = 0; n < XTRACT_PITCH_CLASSES; n++)
        CHECK_NEAR(result[n], n == PC_A ? 1.0 : 0.0, EPSILON);
}

UTEST(chroma, a_bin_rounds_to_the_nearest_pitch_class_and_the_largest_class_is_one)
{
    double data[] = {2.0, 4.0, 440.0 * pow(2.0, 0.4 / 12.0), 440.0 * pow(2.0, 6.6 / 12.0)};
    double argv[] = {440.0, 0.0, 0.0};
    double result[XTRACT_PITCH_CLASSES];
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[PC_A], 0.5, EPSILON);
    CHECK_REL(result[PC_E], 1.0, EPSILON);
    CHECK_NEAR(result[PC_C], 0.0, EPSILON);
}

UTEST(chroma, the_reference_moves_every_class)
{
    double data[] = {1.0, 1.0, 440.0, 660.0};
    double argv[] = {440.0, 0.0, 0.0};
    double result[XTRACT_PITCH_CLASSES];
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[PC_A], 1.0, EPSILON);
    CHECK_REL(result[PC_E], 1.0, EPSILON);
    argv[0] = 660.0;
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[PC_A], 1.0, EPSILON);
    CHECK_NEAR(result[PC_E], 0.0, EPSILON);
    CHECK_REL(result[2], 1.0, EPSILON);
}

UTEST(chroma, a_reference_near_either_end_of_the_range_of_a_double_places_every_bin)
{
    /* Each reference is a power of two, which the first frequency is whole
     * octaves from, and the second frequency is three semitones above the
     * first */
    double data[] = {1.0, 0.5, 64.0, 76.10925536017415};
    double argv[] = {DBL_MIN, 0.0, 0.0};
    const double expected[XTRACT_PITCH_CLASSES] = {[PC_C] = 0.5, [PC_A] = 1.0};
    double result[XTRACT_PITCH_CLASSES];
    int n;
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_SUCCESS);
    for (n = 0; n < XTRACT_PITCH_CLASSES; n++)
        CHECK_NEAR(result[n], expected[n], EPSILON);
    argv[0] = 0x1p1023;
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_SUCCESS);
    for (n = 0; n < XTRACT_PITCH_CLASSES; n++)
        CHECK_NEAR(result[n], expected[n], EPSILON);
}

UTEST(chroma, bins_outside_the_frequency_range_are_left_out)
{
    double data[] = {1.0, 1.0, 1.0, 1.0, 0.0, 20.0, 440.0, 10000.0};
    double argv[] = {440.0, 40.0, 5000.0};
    double result[XTRACT_PITCH_CLASSES];
    int n;
    ASSERT_EQ(xtract_chroma(NULL, data, 8, argv, result), XTRACT_SUCCESS);
    for (n = 0; n < XTRACT_PITCH_CLASSES; n++)
        CHECK_NEAR(result[n], n == PC_A ? 1.0 : 0.0, EPSILON);
    argv[2] = 0.0;
    ASSERT_EQ(xtract_chroma(NULL, data, 8, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[PC_A], 1.0, EPSILON);
    CHECK_REL(result[PC_D_SHARP], 1.0, EPSILON);
}

UTEST(chroma, a_bin_at_zero_hertz_is_never_included)
{
    double data[] = {5.0, 1.0, 0.0, 440.0};
    double argv[] = {440.0, 0.0, 0.0};
    double result[XTRACT_PITCH_CLASSES];
    int n;
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_SUCCESS);
    for (n = 0; n < XTRACT_PITCH_CLASSES; n++)
        CHECK_NEAR(result[n], n == PC_A ? 1.0 : 0.0, EPSILON);
}

UTEST(chroma, a_bin_at_an_infinite_frequency_is_left_out)
{
    double data[] = {5.0, 1.0, INFINITY, 440.0};
    double argv[] = {440.0, 0.0, 0.0};
    double result[XTRACT_PITCH_CLASSES];
    int n;
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_SUCCESS);
    for (n = 0; n < XTRACT_PITCH_CLASSES; n++)
        CHECK_NEAR(result[n], n == PC_A ? 1.0 : 0.0, EPSILON);
}

UTEST(chroma, c_major_triad_from_a_4096_point_spectrum_at_44100_hz)
{
    double data[4096];
    double argv[] = {440.0, 40.0, 5000.0};
    double result[XTRACT_PITCH_CLASSES];
    int n;
    for (n = 0; n < 2048; n++)
    {
        data[n] = 0.0;
        data[2048 + n] = (n + 1) * 44100.0 / 4096.0;
    }
    data[(int)(261.63 * 4096.0 / 44100.0 + 0.5) - 1] = 4.0;
    data[(int)(329.63 * 4096.0 / 44100.0 + 0.5) - 1] = 2.0;
    data[(int)(392.0 * 4096.0 / 44100.0 + 0.5) - 1] = 1.0;
    ASSERT_EQ(xtract_chroma(NULL, data, 4096, argv, result), XTRACT_SUCCESS);
    CHECK_REL(result[PC_C], 1.0, EPSILON);
    CHECK_REL(result[PC_E], 0.5, EPSILON);
    CHECK_REL(result[PC_G], 0.25, EPSILON);
    CHECK_NEAR(result[PC_A], 0.0, EPSILON);
}

UTEST(chroma, nothing_positive_in_range_has_no_result_and_zeroes_the_output)
{
    double data[] = {1.0, 1.0, 20.0, 30.0};
    double argv[] = {440.0, 40.0, 5000.0};
    double result[XTRACT_PITCH_CLASSES];
    int n;
    for (n = 0; n < XTRACT_PITCH_CLASSES; n++)
        result[n] = -1.0;
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_NO_RESULT);
    for (n = 0; n < XTRACT_PITCH_CLASSES; n++)
        ASSERT_EQ(result[n], 0.0);
    data[2] = 440.0;
    data[0] = 0.0;
    result[PC_A] = -1.0;
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_NO_RESULT);
    ASSERT_EQ(result[PC_A], 0.0);
}

UTEST(chroma, rejects_bad_arguments)
{
    double data[] = {1.0, 1.0, 440.0, 880.0};
    double argv[] = {440.0, 40.0, 5000.0};
    double result[XTRACT_PITCH_CLASSES];
    result[0] = -1.0;
    ASSERT_EQ(xtract_chroma(NULL, data, 3, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_chroma(NULL, data, 0, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_chroma(NULL, data, 4, NULL, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = 0.0;
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = -1.0;
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = NAN;
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = INFINITY;
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = 440.0;
    argv[1] = -1.0;
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[1] = NAN;
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[1] = 40.0;
    argv[2] = -1.0;
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[2] = 40.0;
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[2] = 30.0;
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[2] = INFINITY;
    ASSERT_EQ(xtract_chroma(NULL, data, 4, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);
}

/* ===== xtract_cqt ===== */

enum
{
    CQT_N = 4096,
    CQT_BINS = 48
};

static const double CQT_SR = 44100.0;
static const double CQT_FMIN = 200.0;

static double cqt_quality(const int bins_per_octave)
{
    return 1.0 / (pow(2.0, 1.0 / bins_per_octave) - 1.0);
}

static double cqt_band_frequency(const double fmin, const int bins_per_octave, const int band)
{
    return fmin * pow(2.0, (double)band / bins_per_octave);
}

static int cqt_spectrum(const double *signal, const int n, double *spectrum)
{
    xtract_context *ctx = xtract_context_new(n);
    int rv;

    rv = xtract_spectrum(ctx, signal, n, NULL, spectrum);
    xtract_context_delete(ctx);

    return rv;
}

static void cqt_tone(double *signal, const int n, const double amplitude, const double frequency, const double phase)
{
    int i;

    for (i = 0; i < n; i++)
        signal[i] += amplitude * cos(2.0 * M_PI * frequency * i / CQT_SR + phase);
}

static double cqt_windowed_correlation(const double *signal, const int n, const double frequency, const double quality)
{
    const int length = (int)floor(quality * CQT_SR / frequency + 0.5);
    const int start = (n - length) / 2;
    double real = 0.0;
    double imag = 0.0;
    int m;

    for (m = 0; m < length; m++)
    {
        const double window = 25.0 / 46.0 - 21.0 / 46.0 * cos(2.0 * M_PI * m / length);
        const double angle = 2.0 * M_PI * frequency * m / CQT_SR;

        real += signal[start + m] * window * cos(angle);
        imag -= signal[start + m] * window * sin(angle);
    }

    return sqrt(real * real + imag * imag) / length;
}

UTEST(cqt, init_rejects_out_of_range_arguments)
{
    xtract_cqt_kernel *kernel = xtract_init_cqt(CQT_N, CQT_SR, CQT_FMIN, 12, CQT_BINS, 0.01);

    ASSERT_TRUE(kernel != NULL);
    xtract_free_cqt(kernel);
    xtract_free_cqt(NULL);
    ASSERT_TRUE(xtract_init_cqt(1, CQT_SR, CQT_FMIN, 12, CQT_BINS, 0.01) == NULL);
    ASSERT_TRUE(xtract_init_cqt(CQT_N + 1, CQT_SR, CQT_FMIN, 12, CQT_BINS, 0.01) == NULL);
    ASSERT_TRUE(xtract_init_cqt(CQT_N, 0.0, CQT_FMIN, 12, CQT_BINS, 0.01) == NULL);
    ASSERT_TRUE(xtract_init_cqt(CQT_N, -0.0, CQT_FMIN, 12, CQT_BINS, 0.01) == NULL);
    ASSERT_TRUE(xtract_init_cqt(CQT_N, -1.0, CQT_FMIN, 12, CQT_BINS, 0.01) == NULL);
    ASSERT_TRUE(xtract_init_cqt(CQT_N, NAN, CQT_FMIN, 12, CQT_BINS, 0.01) == NULL);
    ASSERT_TRUE(xtract_init_cqt(CQT_N, INFINITY, CQT_FMIN, 12, CQT_BINS, 0.01) == NULL);
    ASSERT_TRUE(xtract_init_cqt(CQT_N, CQT_SR, 0.0, 12, CQT_BINS, 0.01) == NULL);
    ASSERT_TRUE(xtract_init_cqt(CQT_N, CQT_SR, -0.0, 12, CQT_BINS, 0.01) == NULL);
    ASSERT_TRUE(xtract_init_cqt(CQT_N, CQT_SR, -200.0, 12, CQT_BINS, 0.01) == NULL);
    ASSERT_TRUE(xtract_init_cqt(CQT_N, CQT_SR, NAN, 12, CQT_BINS, 0.01) == NULL);
    ASSERT_TRUE(xtract_init_cqt(CQT_N, CQT_SR, INFINITY, 12, CQT_BINS, 0.01) == NULL);
    ASSERT_TRUE(xtract_init_cqt(CQT_N, CQT_SR, CQT_FMIN, 0, CQT_BINS, 0.01) == NULL);
    ASSERT_TRUE(xtract_init_cqt(CQT_N, CQT_SR, CQT_FMIN, 12, 0, 0.01) == NULL);
    ASSERT_TRUE(xtract_init_cqt(CQT_N, CQT_SR, CQT_FMIN, 12, CQT_BINS, -0.1) == NULL);
    ASSERT_TRUE(xtract_init_cqt(CQT_N, CQT_SR, CQT_FMIN, 12, CQT_BINS, 1.1) == NULL);
    ASSERT_TRUE(xtract_init_cqt(CQT_N, CQT_SR, CQT_FMIN, 12, CQT_BINS, NAN) == NULL);
}

UTEST(cqt, init_rejects_a_lowest_band_whose_window_is_longer_than_the_transform)
{
    xtract_cqt_kernel *kernel = xtract_init_cqt(CQT_N, CQT_SR, 190.0, 12, 1, 0.01);

    ASSERT_TRUE(kernel != NULL);
    xtract_free_cqt(kernel);
    ASSERT_TRUE(xtract_init_cqt(CQT_N, CQT_SR, 100.0, 12, 1, 0.01) == NULL);
    ASSERT_TRUE(xtract_init_cqt(CQT_N, CQT_SR, 180.0, 12, 1, 0.01) == NULL);
}

UTEST(cqt, init_rejects_a_window_that_rounds_to_one_more_than_the_transform)
{
    /* With one band per octave the quality is 1, and the window of the
     * lowest band is sr / fmin = N + 0.75 samples, which rounds to N + 1 */
    ASSERT_TRUE(xtract_init_cqt(CQT_N, CQT_SR, CQT_SR / (CQT_N + 0.75), 1, 1, 0.01) == NULL);
}

UTEST(cqt, init_rejects_a_highest_band_whose_passband_crosses_nyquist)
{
    xtract_cqt_kernel *kernel = xtract_init_cqt(CQT_N, CQT_SR, CQT_FMIN, 12, 81, 0.01);

    ASSERT_TRUE(kernel != NULL);
    xtract_free_cqt(kernel);
    ASSERT_TRUE(xtract_init_cqt(CQT_N, CQT_SR, CQT_FMIN, 12, 82, 0.01) == NULL);
}

UTEST(cqt, init_rejects_a_highest_band_whose_passband_ends_at_nyquist)
{
    /* One band per octave has quality 1, so the passband of the band at 1 Hz
     * ends at 1.5 Hz, the Nyquist frequency of a sample rate of 3 Hz */
    ASSERT_TRUE(xtract_init_cqt(4, 3.0, 1.0, 1, 1, 0.0) == NULL);
}

UTEST(cqt, kernel_with_a_threshold_of_1_keeps_only_the_largest_coefficient_of_each_band)
{
    /* A tone at a bin frequency has a spectrum of that bin alone, so a band
     * reads it through the one kernel coefficient at that bin, whose size
     * follows the windowed correlation of the tone with the band. The kept
     * coefficient is at the bin whose tone correlates most, and a tone at
     * any other bin is not read */
    xtract_cqt_kernel *kernel = xtract_init_cqt(CQT_N, CQT_SR, CQT_FMIN, 12, CQT_BINS, 1.0);
    static double signal[CQT_N], spectrum[CQT_N];
    double result[2 * CQT_BINS], correlation[5];
    const int band = 17;
    const int centre = (int)floor(cqt_band_frequency(CQT_FMIN, 12, band) * CQT_N / CQT_SR + 0.5);
    int k, kept = 0;

    ASSERT_TRUE(kernel != NULL);
    for (k = 0; k < 5; k++)
    {
        memset(signal, 0, sizeof(signal));
        cqt_tone(signal, CQT_N, 1.0, (centre - 2 + k) * CQT_SR / CQT_N, 0.0);
        correlation[k] = cqt_windowed_correlation(signal, CQT_N, cqt_band_frequency(CQT_FMIN, 12, band), cqt_quality(12));
        if (correlation[k] > correlation[kept])
            kept = k;
    }
    for (k = 0; k < 5; k++)
    {
        memset(signal, 0, sizeof(signal));
        cqt_tone(signal, CQT_N, 1.0, (centre - 2 + k) * CQT_SR / CQT_N, 0.0);
        ASSERT_EQ(cqt_spectrum(signal, CQT_N, spectrum), XTRACT_SUCCESS);
        ASSERT_EQ(xtract_cqt(xttest_context(), spectrum, CQT_N, kernel, result), XTRACT_SUCCESS);
        if (k == kept)
            CHECK_NEAR(result[band], correlation[k], 1e-3);
        else
        {
            ASSERT_GT(correlation[k], 0.01);
            ASSERT_LT(result[band], 1e-9);
        }
    }
    xtract_free_cqt(kernel);
}

UTEST(cqt, band_frequencies_step_by_the_bins_per_octave_from_the_lowest)
{
    xtract_cqt_kernel *twelve = xtract_init_cqt(CQT_N, CQT_SR, CQT_FMIN, 12, CQT_BINS, 0.01);
    xtract_cqt_kernel *three = xtract_init_cqt(CQT_N, CQT_SR, 500.0, 3, 9, 0.01);
    static double spectrum[CQT_N];
    double result[2 * CQT_BINS];
    int band;

    ASSERT_TRUE(twelve != NULL);
    ASSERT_TRUE(three != NULL);
    memset(spectrum, 0, sizeof(spectrum));
    ASSERT_EQ(xtract_cqt(xttest_context(), spectrum, CQT_N, twelve, result), XTRACT_SUCCESS);
    for (band = 0; band < CQT_BINS; band++)
        CHECK_REL(result[CQT_BINS + band], cqt_band_frequency(CQT_FMIN, 12, band), 1e-12);
    ASSERT_EQ(xtract_cqt(xttest_context(), spectrum, CQT_N, three, result), XTRACT_SUCCESS);
    for (band = 0; band < 9; band++)
        CHECK_REL(result[9 + band], cqt_band_frequency(500.0, 3, band), 1e-12);
    CHECK_REL(result[9 + 3], 1000.0, 1e-12);
    xtract_free_cqt(twelve);
    xtract_free_cqt(three);
}

UTEST(cqt, silence_gives_zero_in_every_band)
{
    xtract_cqt_kernel *kernel = xtract_init_cqt(CQT_N, CQT_SR, CQT_FMIN, 12, CQT_BINS, 0.01);
    static double spectrum[CQT_N];
    double result[2 * CQT_BINS];
    int band;

    ASSERT_TRUE(kernel != NULL);
    memset(spectrum, 0, sizeof(spectrum));
    ASSERT_EQ(xtract_cqt(xttest_context(), spectrum, CQT_N, kernel, result), XTRACT_SUCCESS);
    for (band = 0; band < CQT_BINS; band++)
        ASSERT_EQ(result[band], 0.0);
    xtract_free_cqt(kernel);
}

UTEST(cqt, tone_at_a_band_centre_reads_25_92_of_its_amplitude_and_the_band_below_21_184_of_it)
{
    xtract_cqt_kernel *kernel = xtract_init_cqt(CQT_N, CQT_SR, CQT_FMIN, 12, CQT_BINS, 0.01);
    static double signal[CQT_N], spectrum[CQT_N];
    double result[2 * CQT_BINS];
    const int band = 17;

    ASSERT_TRUE(kernel != NULL);
    memset(signal, 0, sizeof(signal));
    cqt_tone(signal, CQT_N, 0.8, cqt_band_frequency(CQT_FMIN, 12, band), 0.3);
    ASSERT_EQ(cqt_spectrum(signal, CQT_N, spectrum), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_cqt(xttest_context(), spectrum, CQT_N, kernel, result), XTRACT_SUCCESS);
    CHECK_NEAR(result[band], 0.8 * 25.0 / 92.0, 1e-3);
    CHECK_NEAR(result[band - 1], 0.8 * 21.0 / 184.0, 2e-3);
    ASSERT_LT(result[band - 2], 0.02);
    ASSERT_LT(result[band + 2], 0.02);
    ASSERT_LT(result[0], 1e-3);
    ASSERT_LT(result[CQT_BINS - 1], 1e-3);
    xtract_free_cqt(kernel);
}

UTEST(cqt, equals_the_windowed_correlation_of_the_signal_with_each_band)
{
    xtract_cqt_kernel *kernel = xtract_init_cqt(CQT_N, CQT_SR, CQT_FMIN, 12, CQT_BINS, 0.0);
    static double signal[CQT_N], spectrum[CQT_N];
    double result[2 * CQT_BINS];
    int band;

    ASSERT_TRUE(kernel != NULL);
    memset(signal, 0, sizeof(signal));
    cqt_tone(signal, CQT_N, 0.5, 311.1, 0.0);
    cqt_tone(signal, CQT_N, 0.3, 1234.5, 1.0);
    cqt_tone(signal, CQT_N, 0.2, 2222.2, 2.0);
    ASSERT_EQ(cqt_spectrum(signal, CQT_N, spectrum), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_cqt(xttest_context(), spectrum, CQT_N, kernel, result), XTRACT_SUCCESS);
    for (band = 0; band < CQT_BINS; band++)
        CHECK_NEAR(result[band], cqt_windowed_correlation(signal, CQT_N, cqt_band_frequency(CQT_FMIN, 12, band), cqt_quality(12)), 1e-3);
    xtract_free_cqt(kernel);
}

UTEST(cqt, leaving_out_the_coefficients_below_the_threshold_changes_little)
{
    xtract_cqt_kernel *dense = xtract_init_cqt(CQT_N, CQT_SR, CQT_FMIN, 12, CQT_BINS, 0.0);
    xtract_cqt_kernel *sparse = xtract_init_cqt(CQT_N, CQT_SR, CQT_FMIN, 12, CQT_BINS, 0.01);
    static double signal[CQT_N], spectrum[CQT_N];
    double full[2 * CQT_BINS], thinned[2 * CQT_BINS];
    int band;

    ASSERT_TRUE(dense != NULL);
    ASSERT_TRUE(sparse != NULL);
    memset(signal, 0, sizeof(signal));
    cqt_tone(signal, CQT_N, 0.5, 311.1, 0.0);
    cqt_tone(signal, CQT_N, 0.3, 1234.5, 1.0);
    ASSERT_EQ(cqt_spectrum(signal, CQT_N, spectrum), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_cqt(xttest_context(), spectrum, CQT_N, dense, full), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_cqt(xttest_context(), spectrum, CQT_N, sparse, thinned), XTRACT_SUCCESS);
    for (band = 0; band < CQT_BINS; band++)
    {
        CHECK_NEAR(thinned[band], full[band], 0.01);
        if (full[band] > 0.01)
            CHECK_REL(thinned[band], full[band], 0.02);
    }
    xtract_free_cqt(dense);
    xtract_free_cqt(sparse);
}

UTEST(cqt, result_is_a_spectrum_chroma_reads_pitch_classes_from)
{
    enum
    {
        CHROMA_N = 8192,
        CHROMA_BINS = 36,
        BAND_E4 = 16
    };
    const double c3 = 130.8128;
    xtract_cqt_kernel *kernel = xtract_init_cqt(CHROMA_N, CQT_SR, c3, 12, CHROMA_BINS, 0.01);
    static double signal[CHROMA_N], spectrum[CHROMA_N];
    double bands[2 * CHROMA_BINS];
    double argv[3] = {440.0, 0.0, 0.0};
    double chroma[XTRACT_PITCH_CLASSES];

    ASSERT_TRUE(kernel != NULL);
    memset(signal, 0, sizeof(signal));
    cqt_tone(signal, CHROMA_N, 0.6, cqt_band_frequency(c3, 12, BAND_E4), 0.0);
    ASSERT_EQ(cqt_spectrum(signal, CHROMA_N, spectrum), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_cqt(xttest_context(), spectrum, CHROMA_N, kernel, bands), XTRACT_SUCCESS);
    CHECK_NEAR(bands[BAND_E4], 0.6 * 25.0 / 92.0, 1e-3);
    ASSERT_EQ(xtract_chroma(NULL, bands, 2 * CHROMA_BINS, argv, chroma), XTRACT_SUCCESS);
    ASSERT_EQ(chroma[PC_E], 1.0);
    CHECK_NEAR(chroma[PC_D_SHARP], 21.0 / 50.0, 0.01);
    ASSERT_LT(chroma[PC_C], 0.05);
    ASSERT_LT(chroma[PC_G], 0.05);
    ASSERT_LT(chroma[PC_A], 0.05);
    xtract_free_cqt(kernel);
}

UTEST(cqt, rejects_a_missing_kernel_an_odd_length_and_a_length_below_2)
{
    xtract_cqt_kernel *kernel = xtract_init_cqt(16, 1000.0, 100.0, 1, 2, 0.01);
    double spectrum[16];
    double result[4];
    int n;

    ASSERT_TRUE(kernel != NULL);
    for (n = 0; n < 16; n++)
        spectrum[n] = 1.0;
    result[0] = -1.0;
    ASSERT_EQ(xtract_cqt(xttest_context(), spectrum, 16, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_cqt(xttest_context(), spectrum, 15, kernel, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_cqt(xttest_context(), spectrum, 0, kernel, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);
    ASSERT_EQ(xtract_cqt(xttest_context(), spectrum, 16, kernel, result), XTRACT_SUCCESS);
    xtract_free_cqt(kernel);
}

UTEST(cqt, is_in_a_bad_state_with_a_kernel_built_for_another_size)
{
    xtract_cqt_kernel *kernel = xtract_init_cqt(16, 1000.0, 100.0, 1, 2, 0.01);
    double spectrum[18];
    double result[4];
    int n;

    ASSERT_TRUE(kernel != NULL);
    for (n = 0; n < 18; n++)
        spectrum[n] = 1.0;
    result[0] = -1.0;
    ASSERT_EQ(xtract_cqt(xttest_context(), spectrum, 18, kernel, result), XTRACT_BAD_STATE);
    ASSERT_EQ(xtract_cqt(xttest_context(), spectrum, 14, kernel, result), XTRACT_BAD_STATE);
    ASSERT_EQ(xtract_cqt(xttest_context(), spectrum, 2, kernel, result), XTRACT_BAD_STATE);
    ASSERT_EQ(result[0], -1.0);
    ASSERT_EQ(xtract_cqt(xttest_context(), spectrum, 16, kernel, result), XTRACT_SUCCESS);
    xtract_free_cqt(kernel);
}

UTEST(quantise, four_levels_between_zero_and_eight)
{
    /* Each level is 2 wide: [0, 2) is level 0, [2, 4) level 1, [4, 6) level
     * 2 and [6, 8] level 3 */
    double data[] = {0.0, 1.9, 2.0, 3.5, 4.0, 5.99, 6.0, 8.0};
    double argv[] = {0.0, 8.0, 4.0};
    double expected[] = {0.0, 0.0, 1.0, 1.0, 2.0, 2.0, 3.0, 3.0};
    double result[8];
    int i;

    for (i = 0; i < 8; i++)
        result[i] = -1.0;
    ASSERT_EQ(xtract_quantise(NULL, data, 8, argv, result), XTRACT_SUCCESS);
    for (i = 0; i < 8; i++)
        ASSERT_EQ(result[i], expected[i]);
}

UTEST(quantise, bounds_from_the_lowest_and_highest_value_use_every_level)
{
    double data[] = {-3.0, 12.0, 4.5, 0.0, 7.0, -1.0, 9.5, 2.0};
    double argv[3];
    double threshold = -DBL_MAX;
    double result[8];
    int i, lowest_seen = 0, highest_seen = 0;

    ASSERT_EQ(xtract_lowest_value(NULL, data, 8, &threshold, &argv[0]), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_highest_value(NULL, data, 8, NULL, &argv[1]), XTRACT_SUCCESS);
    argv[2] = 5.0;
    ASSERT_EQ(xtract_quantise(NULL, data, 8, argv, result), XTRACT_SUCCESS);
    for (i = 0; i < 8; i++)
    {
        ASSERT_TRUE(result[i] >= 0.0 && result[i] <= 4.0);
        ASSERT_EQ(result[i], floor(result[i]));
        lowest_seen |= result[i] == 0.0;
        highest_seen |= result[i] == 4.0;
    }
    ASSERT_TRUE(lowest_seen);
    ASSERT_TRUE(highest_seen);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], 4.0);
}

UTEST(quantise, values_outside_the_bounds_take_the_end_levels)
{
    double data[] = {-100.0, -0.001, 10.001, 1e300, -INFINITY, INFINITY};
    double argv[] = {0.0, 10.0, 10.0};
    double result[6];

    ASSERT_EQ(xtract_quantise(NULL, data, 6, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], 0.0);
    ASSERT_EQ(result[2], 9.0);
    ASSERT_EQ(result[3], 9.0);
    ASSERT_EQ(result[4], 0.0);
    ASSERT_EQ(result[5], 9.0);
}

UTEST(quantise, nan_stays_nan)
{
    double data[] = {1.0, NAN, 3.0};
    double argv[] = {0.0, 4.0, 4.0};
    double result[3] = {0};

    ASSERT_EQ(xtract_quantise(NULL, data, 3, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 1.0);
    ASSERT_TRUE(isnan(result[1]));
    ASSERT_EQ(result[2], 3.0);
}

UTEST(quantise, one_level_puts_everything_at_zero)
{
    double data[] = {-5.0, 0.0, 2.5, 5.0, 50.0};
    double argv[] = {0.0, 5.0, 1.0};
    double result[5];
    int i;

    for (i = 0; i < 5; i++)
        result[i] = -1.0;
    ASSERT_EQ(xtract_quantise(NULL, data, 5, argv, result), XTRACT_SUCCESS);
    for (i = 0; i < 5; i++)
        ASSERT_EQ(result[i], 0.0);
}

UTEST(quantise, equal_bounds_split_the_values_at_the_bound)
{
    /* A constant series gives equal bounds from its lowest and highest
     * value, and sits at level 0 */
    double data[] = {2.0, 2.0, 1.0, 3.0};
    double argv[] = {2.0, 2.0, 4.0};
    double result[4];

    ASSERT_TRUE(xtract_arguments_are_accepted(XTRACT_QUANTISE, argv));
    ASSERT_EQ(xtract_quantise(NULL, data, 4, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], 0.0);
    ASSERT_EQ(result[2], 0.0);
    ASSERT_EQ(result[3], 3.0);
}

UTEST(quantise, bounds_at_the_ends_of_the_double_range)
{
    /* The difference of these bounds is beyond the range of a double */
    double data[] = {-DBL_MAX, -1e300, 1e300, DBL_MAX};
    double argv[] = {-DBL_MAX, DBL_MAX, 2.0};
    double result[4];

    ASSERT_EQ(xtract_quantise(NULL, data, 4, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], 0.0);
    ASSERT_EQ(result[2], 1.0);
    ASSERT_EQ(result[3], 1.0);
}

UTEST(quantise, bounds_one_step_either_side_of_zero)
{
    /* The smallest numbers above and below zero. Half of either is zero */
    double data[] = {-0x0.0000000000001p-1022, 0.0, 0x0.0000000000001p-1022};
    double argv[] = {-0x0.0000000000001p-1022, 0x0.0000000000001p-1022, 2.0};
    double result[3] = {-1.0, -1.0, -1.0};

    ASSERT_EQ(xtract_quantise(NULL, data, 3, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], 1.0);
    ASSERT_EQ(result[2], 1.0);
}

UTEST(quantise, a_value_below_the_upper_bound_whose_ratio_rounds_to_1_takes_the_top_level)
{
    /* 1 - 2^-53 less -1 rounds to 2, the whole range: the value is below
     * the upper bound and its ratio to the range is 1 */
    double data[] = {0x1.fffffffffffffp-1};
    double argv[] = {-1.0, 1.0, 4.0};
    double result[1] = {-1.0};

    ASSERT_EQ(xtract_quantise(NULL, data, 1, argv, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 3.0);
}

UTEST(quantise, rejects_bad_arguments)
{
    double data[] = {1.0, 2.0};
    double result[2] = {0};
    double argv[3];

    ASSERT_EQ(xtract_quantise(NULL, data, 2, NULL, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = 0.0;
    argv[1] = 1.0;
    argv[2] = 4.0;
    ASSERT_EQ(xtract_quantise(NULL, data, 0, argv, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_quantise(NULL, data, 2, argv, result), XTRACT_SUCCESS);
    argv[2] = 0.0;
    ASSERT_EQ(xtract_quantise(NULL, data, 2, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[2] = 2.5;
    ASSERT_EQ(xtract_quantise(NULL, data, 2, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[2] = 2147483648.0;
    ASSERT_EQ(xtract_quantise(NULL, data, 2, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[2] = NAN;
    ASSERT_EQ(xtract_quantise(NULL, data, 2, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[2] = 4.0;
    argv[0] = 2.0;
    ASSERT_EQ(xtract_quantise(NULL, data, 2, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = NAN;
    ASSERT_EQ(xtract_quantise(NULL, data, 2, argv, result), XTRACT_ARGUMENT_ERROR);
    argv[0] = 0.0;
    argv[1] = INFINITY;
    ASSERT_EQ(xtract_quantise(NULL, data, 2, argv, result), XTRACT_ARGUMENT_ERROR);
}

UTEST(histogram, fraction_of_the_elements_at_each_level)
{
    double data[] = {0.0, 2.0, 2.0, 3.0, 2.0, 0.0, 3.0, 2.0};
    ptrdiff_t levels = 5;
    double result[5];
    int i;

    for (i = 0; i < 5; i++)
        result[i] = -1.0;
    ASSERT_EQ(xtract_histogram(NULL, data, 8, &levels, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 2.0 / 8.0, EPSILON);
    ASSERT_EQ(result[1], 0.0);
    CHECK_REL(result[2], 4.0 / 8.0, EPSILON);
    CHECK_REL(result[3], 2.0 / 8.0, EPSILON);
    ASSERT_EQ(result[4], 0.0);
}

UTEST(histogram, of_a_quantised_vector_sums_to_one)
{
    double data[] = {0.3, 7.1, 2.2, 9.9, 4.4, 4.5, 0.0, 10.0, 6.6, 1.0};
    double bounds[] = {0.0, 10.0, 4.0};
    ptrdiff_t levels = 4;
    double quantised[10];
    double result[4] = {0};

    ASSERT_EQ(xtract_quantise(NULL, data, 10, bounds, quantised), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_histogram(NULL, quantised, 10, &levels, result), XTRACT_SUCCESS);
    /* [0, 2.5) holds 0.3, 2.2, 0.0 and 1.0; [2.5, 5) holds 4.4 and 4.5;
     * [5, 7.5) holds 7.1 and 6.6; [7.5, 10] holds 9.9 and 10.0 */
    CHECK_REL(result[0], 0.4, EPSILON);
    CHECK_REL(result[1], 0.2, EPSILON);
    CHECK_REL(result[2], 0.2, EPSILON);
    CHECK_REL(result[3], 0.2, EPSILON);
    CHECK_REL(result[0] + result[1] + result[2] + result[3], 1.0, EPSILON);
}

UTEST(histogram, with_spectral_entropy_gives_the_entropy_of_the_distribution)
{
    /* Four levels equally filled have the highest entropy, 1, and one level
     * alone the lowest, 0 */
    double even[] = {0.0, 1.0, 2.0, 3.0, 3.0, 2.0, 1.0, 0.0};
    double single[] = {2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0};
    ptrdiff_t levels = 4;
    double histogram[4] = {0};
    double entropy = -1.0;

    ASSERT_EQ(xtract_histogram(NULL, even, 8, &levels, histogram), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_spectral_entropy(NULL, histogram, 4, NULL, &entropy), XTRACT_SUCCESS);
    CHECK_REL(entropy, 1.0, EPSILON);
    ASSERT_EQ(xtract_histogram(NULL, single, 8, &levels, histogram), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_spectral_entropy(NULL, histogram, 4, NULL, &entropy), XTRACT_SUCCESS);
    CHECK_NEAR(entropy, 0.0, EPSILON);
}

UTEST(histogram, rejects_an_element_that_is_not_a_level_and_leaves_the_result)
{
    double data[] = {0.0, 1.0, 2.0, 1.0};
    ptrdiff_t levels = 3;
    double result[3] = {-1.0, -1.0, -1.0};
    double bad[] = {0.37, 3.0, -1.0, NAN, INFINITY, 1.5, 0x1p63, -0x1p63};
    int i;

    for (i = 0; i < (int)(sizeof bad / sizeof bad[0]); i++)
    {
        data[3] = bad[i];
        ASSERT_EQ(xtract_histogram(NULL, data, 4, &levels, result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result[0], -1.0);
        ASSERT_EQ(result[1], -1.0);
        ASSERT_EQ(result[2], -1.0);
    }
    data[3] = 2.0;
    ASSERT_EQ(xtract_histogram(NULL, data, 4, &levels, result), XTRACT_SUCCESS);
}

UTEST(histogram, rejects_bad_arguments)
{
    double data[] = {0.0, 0.0};
    double result[2] = {0};
    ptrdiff_t levels = 1;

    ASSERT_EQ(xtract_histogram(NULL, data, 2, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_histogram(NULL, data, 0, &levels, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_histogram(NULL, data, 2, &levels, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 1.0, EPSILON);
    levels = 0;
    ASSERT_EQ(xtract_histogram(NULL, data, 2, &levels, result), XTRACT_ARGUMENT_ERROR);
    levels = -3;
    ASSERT_EQ(xtract_histogram(NULL, data, 2, &levels, result), XTRACT_ARGUMENT_ERROR);
    levels = XTRACT_MAX_LENGTH + 1;
    ASSERT_EQ(xtract_histogram(NULL, data, 2, &levels, result), XTRACT_ARGUMENT_ERROR);
}

/* ===== scratch from the context ===== */

enum
{
    SCRATCH_N = 32,
    SCRATCH_BINS = 256,
    SCRATCH_FILTERS = 13,
    SCRATCH_RESULTS = 2 * CQT_BINS
};

struct scratch_case
{
    int (*call)(xtract_context *ctx, double *result);
    int N;
};

static void fill_spectrum(double *data, const int N)
{
    const int M = N / 2;
    int n;

    for (n = 0; n < M; n++)
    {
        data[n] = 1.0 + 0.5 * sin(0.3 * n);
        data[M + n] = 100.0 * n;
    }
}

static int call_moving_max(xtract_context *ctx, double *result)
{
    double data[SCRATCH_N];
    const ptrdiff_t window = 5;

    fill_spectrum(data, SCRATCH_N);

    return xtract_moving_max(ctx, data, SCRATCH_N, &window, result);
}

static int call_moving_min(xtract_context *ctx, double *result)
{
    double data[SCRATCH_N];
    const ptrdiff_t window = 5;

    fill_spectrum(data, SCRATCH_N);

    return xtract_moving_min(ctx, data, SCRATCH_N, &window, result);
}

static int call_spectral_contrast(xtract_context *ctx, double *result)
{
    double data[SCRATCH_N];
    const double bands_edge_fraction[3] = {2.0, 200.0, 0.2};

    fill_spectrum(data, SCRATCH_N);

    return xtract_spectral_contrast(ctx, data, SCRATCH_N, bands_edge_fraction, result);
}

static int call_welch_spectrum(xtract_context *ctx, double *result)
{
    double data[SCRATCH_N];
    const double length_and_rate[2] = {SCRATCH_N, 44100.0};

    fill_spectrum(data, SCRATCH_N);

    return xtract_welch_spectrum(ctx, data, SCRATCH_N, length_and_rate, result);
}

static int call_cepstrum(xtract_context *ctx, double *result, const int gammatone)
{
    double data[SCRATCH_BINS];
    xtract_filterbank *filterbank = gammatone ? xtract_init_gammatone_filterbank(2 * SCRATCH_BINS, 22050.0, 100, 8000, SCRATCH_FILTERS)
                                              : xtract_init_mel_filterbank(2 * SCRATCH_BINS, 22050.0, XTRACT_EQUAL_GAIN, 100, 8000, SCRATCH_FILTERS);
    int n, rv;

    for (n = 0; n < SCRATCH_BINS; n++)
        data[n] = 1.0 + 0.5 * sin(0.3 * n);
    rv = xtract_filterbank_cepstrum(ctx, data, SCRATCH_BINS, filterbank, result);
    xtract_free_filterbank(filterbank);

    return rv;
}

static int call_spectral_valleys(xtract_context *ctx, double *result)
{
    double data[SCRATCH_N];
    const double bands_edge_fraction[3] = {2.0, 200.0, 0.2};

    fill_spectrum(data, SCRATCH_N);

    return xtract_spectral_valleys(ctx, data, SCRATCH_N, bands_edge_fraction, result);
}

static int call_mel_cepstrum(xtract_context *ctx, double *result)
{
    return call_cepstrum(ctx, result, 0);
}

static int call_gammatone_cepstrum(xtract_context *ctx, double *result)
{
    return call_cepstrum(ctx, result, 1);
}

static const struct scratch_case SCRATCH_CASES[] = {{call_moving_max, SCRATCH_N}, {call_moving_min, SCRATCH_N}, {call_spectral_contrast, SCRATCH_N}, {call_spectral_valleys, SCRATCH_N}, {call_welch_spectrum, SCRATCH_N}, {call_mel_cepstrum, SCRATCH_BINS}, {call_gammatone_cepstrum, SCRATCH_BINS}};

enum
{
    SCRATCH_CASE_COUNT = sizeof(SCRATCH_CASES) / sizeof(SCRATCH_CASES[0])
};

UTEST(vector, a_feature_that_takes_scratch_is_in_a_bad_state_without_a_context_for_its_length)
{
    double result[SCRATCH_RESULTS];
    xtract_context *shorter;
    int c, r;

    for (c = 0; c < SCRATCH_CASE_COUNT; c++)
    {
        for (r = 0; r < SCRATCH_RESULTS; r++)
            result[r] = -1.0;
        shorter = xtract_context_new(SCRATCH_CASES[c].N - 1);
        ASSERT_TRUE(shorter != NULL);
        ASSERT_EQ(SCRATCH_CASES[c].call(NULL, result), XTRACT_BAD_STATE);
        ASSERT_EQ(SCRATCH_CASES[c].call(shorter, result), XTRACT_BAD_STATE);
        for (r = 0; r < SCRATCH_RESULTS; r++)
            ASSERT_EQ(result[r], -1.0);
        xtract_context_delete(shorter);
    }
}

UTEST(vector, a_context_created_for_exactly_the_length_serves_every_feature_that_takes_scratch)
{
    double exact_result[SCRATCH_RESULTS], shared_result[SCRATCH_RESULTS];
    xtract_context *exact;
    int c, r;

    for (c = 0; c < SCRATCH_CASE_COUNT; c++)
    {
        for (r = 0; r < SCRATCH_RESULTS; r++)
            exact_result[r] = shared_result[r] = -1.0;
        exact = xtract_context_new(SCRATCH_CASES[c].N);
        ASSERT_TRUE(exact != NULL);
        ASSERT_EQ(SCRATCH_CASES[c].call(exact, exact_result), XTRACT_SUCCESS);
        ASSERT_EQ(SCRATCH_CASES[c].call(xttest_context(), shared_result), XTRACT_SUCCESS);
        ASSERT_TRUE(exact_result[0] != -1.0);
        for (r = 0; r < SCRATCH_RESULTS; r++)
            ASSERT_EQ(exact_result[r], shared_result[r]);
        xtract_context_delete(exact);
    }
}

UTEST(vector, a_moving_extremum_over_the_whole_series_fits_a_context_of_its_length)
{
    double data[SCRATCH_N];
    double largest, smallest, expected_largest, expected_smallest;
    xtract_context *exact;
    ptrdiff_t N;
    int n;

    for (n = 0; n < SCRATCH_N; n++)
        data[n] = sin(0.9 * n);
    for (N = 1; N <= SCRATCH_N; N++)
    {
        expected_largest = expected_smallest = data[0];
        for (n = 1; n < N; n++)
        {
            if (data[n] > expected_largest)
                expected_largest = data[n];
            if (data[n] < expected_smallest)
                expected_smallest = data[n];
        }
        exact = xtract_context_new(N);
        ASSERT_TRUE(exact != NULL);
        ASSERT_EQ(xtract_moving_max(exact, data, N, &N, &largest), XTRACT_SUCCESS);
        ASSERT_EQ(xtract_moving_min(exact, data, N, &N, &smallest), XTRACT_SUCCESS);
        ASSERT_EQ(largest, expected_largest);
        ASSERT_EQ(smallest, expected_smallest);
        xtract_context_delete(exact);
    }
}

enum
{
    FEW_BINS = 4,
    MORE_FILTERS = 8
};

UTEST(vector, cepstral_coefficients_of_more_filters_than_bins_need_a_context_for_the_filter_count)
{
    const double data[FEW_BINS] = {1.0, 2.0, 3.0, 4.0};
    double gains[MORE_FILTERS][FEW_BINS];
    double result[MORE_FILTERS];
    xtract_filterbank *filterbank;
    xtract_context *for_the_bins = xtract_context_new(FEW_BINS);
    xtract_context *one_filter_short = xtract_context_new(MORE_FILTERS - 1);
    xtract_context *for_the_filters = xtract_context_new(MORE_FILTERS);
    int filter, bin;

    for (filter = 0; filter < MORE_FILTERS; filter++)
    {
        result[filter] = -1.0;
        for (bin = 0; bin < FEW_BINS; bin++)
            gains[filter][bin] = 0.25;
    }
    filterbank = xtract_init_filterbank(2 * FEW_BINS, MORE_FILTERS, gains[0]);
    ASSERT_TRUE(filterbank != NULL);

    ASSERT_EQ(xtract_filterbank_cepstrum(for_the_bins, data, FEW_BINS, filterbank, result), XTRACT_BAD_STATE);
    ASSERT_EQ(xtract_filterbank_cepstrum(one_filter_short, data, FEW_BINS, filterbank, result), XTRACT_BAD_STATE);
    for (filter = 0; filter < MORE_FILTERS; filter++)
        ASSERT_EQ(result[filter], -1.0);
    ASSERT_EQ(xtract_filterbank_cepstrum(for_the_filters, data, FEW_BINS, filterbank, result), XTRACT_SUCCESS);
    ASSERT_TRUE(result[0] != -1.0);

    xtract_free_filterbank(filterbank);
    xtract_context_delete(for_the_bins);
    xtract_context_delete(one_filter_short);
    xtract_context_delete(for_the_filters);
}
