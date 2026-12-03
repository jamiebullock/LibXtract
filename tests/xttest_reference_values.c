/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

/* The reference values that the tests check and a test for each of their sources, written from tests/reference by the build target "reference" */

#include <stddef.h>

#include "utest.h"

#include "xtract/libxtract.h"

#include "xttest_reference.h"

static const double series_twelve_quarters_in_five_bands_prefix[12] = {
    0.5, 2.25, 1.75, 3.5, 0.75, 4.0, 1.25, 2.0,
    0.25, 5.0, 1.5, 2.75};

static const xttest_reference_series series_twelve_quarters_in_five_bands = {.name = "twelve_quarters_in_five_bands", .prefix = series_twelve_quarters_in_five_bands_prefix, .prefix_count = 12, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_twelve_quarters_in_octaves_prefix[12] = {
    3.0, 0.75, 2.5, 1.0, 0.25, 4.5, 1.75, 2.0,
    6.0, 0.5, 3.25, 1.5};

static const xttest_reference_series series_twelve_quarters_in_octaves = {.name = "twelve_quarters_in_octaves", .prefix = series_twelve_quarters_in_octaves_prefix, .prefix_count = 12, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_tenths_in_octaves_cycle_cycle[8] = {
    0.29999999999999999, 0.80000000000000004, 0.10000000000000001, 0.5, 0.90000000000000002, 0.20000000000000001, 0.59999999999999998, 0.050000000000000003};

static const xttest_reference_series series_tenths_in_octaves_cycle = {.name = "tenths_in_octaves_cycle", .prefix = NULL, .prefix_count = 0, .cycle = series_tenths_in_octaves_cycle_cycle, .cycle_count = 8, .repeats = 125};

static const double series_tenths_in_four_bands_cycle_cycle[8] = {
    0.69999999999999996, 0.20000000000000001, 0.90000000000000002, 0.050000000000000003, 0.40000000000000002, 0.59999999999999998, 0.10000000000000001, 0.29999999999999999};

static const xttest_reference_series series_tenths_in_four_bands_cycle = {.name = "tenths_in_four_bands_cycle", .prefix = NULL, .prefix_count = 0, .cycle = series_tenths_in_four_bands_cycle_cycle, .cycle_count = 8, .repeats = 125};

static const double series_thirty_two_bins_at_44100_hz_prefix[32] = {
    0.59999999999999998, 1.8999999999999999, 0.25, 3.1000000000000001, 0.80000000000000004, 2.3999999999999999, 0.050000000000000003, 1.3,
    0.69999999999999996, 2.2000000000000002, 0.45000000000000001, 1.6000000000000001, 0.90000000000000002, 0.14999999999999999, 2.7999999999999998, 1.1000000000000001,
    0.34999999999999998, 1.7, 0.55000000000000004, 2.6000000000000001, 0.20000000000000001, 1.3999999999999999, 0.94999999999999996, 0.65000000000000002,
    3.2999999999999998, 0.40000000000000002, 1.2, 0.84999999999999998, 2.1000000000000001, 0.29999999999999999, 1.5, 0.75};

static const xttest_reference_series series_thirty_two_bins_at_44100_hz = {.name = "thirty_two_bins_at_44100_hz", .prefix = series_thirty_two_bins_at_44100_hz_prefix, .prefix_count = 32, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_thirty_two_bins_at_12800_hz_prefix[32] = {
    1.3999999999999999, 0.20000000000000001, 2.7000000000000002, 0.90000000000000002, 0.34999999999999998, 1.8, 0.59999999999999998, 3.2000000000000002,
    0.14999999999999999, 1.1000000000000001, 0.75, 2.2999999999999998, 0.5, 1.6000000000000001, 0.050000000000000003, 2.8999999999999999,
    0.84999999999999998, 1.3, 0.40000000000000002, 2.0, 0.65000000000000002, 1.7, 0.25, 3.3999999999999999,
    0.94999999999999996, 1.2, 0.55000000000000004, 2.5, 0.10000000000000001, 1.8999999999999999, 0.69999999999999996, 0.45000000000000001};

static const xttest_reference_series series_thirty_two_bins_at_12800_hz = {.name = "thirty_two_bins_at_12800_hz", .prefix = series_thirty_two_bins_at_12800_hz_prefix, .prefix_count = 32, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_bins_cycle_of_256_at_44100_hz_cycle[8] = {
    0.40000000000000002, 0.90000000000000002, 0.050000000000000003, 0.29999999999999999, 0.69999999999999996, 0.20000000000000001, 0.59999999999999998, 0.10000000000000001};

static const xttest_reference_series series_bins_cycle_of_256_at_44100_hz = {.name = "bins_cycle_of_256_at_44100_hz", .prefix = NULL, .prefix_count = 0, .cycle = series_bins_cycle_of_256_at_44100_hz_cycle, .cycle_count = 8, .repeats = 32};

static const double series_eight_bins_with_four_an_octave_apart_prefix[16] = {
    3.0, 0.5, 1.25, 2.0, 0.75, 1.0, 0.25, 5.0,
    0.0, 110.0, 220.0, 261.63, 329.63, 440.0, 880.0, 1760.0};

static const xttest_reference_series series_eight_bins_with_four_an_octave_apart = {.name = "eight_bins_with_four_an_octave_apart", .prefix = series_eight_bins_with_four_an_octave_apart_prefix, .prefix_count = 16, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_sixty_four_bins_from_0_hz_prefix[128] = {
    0.20000000000000001, 0.55000000000000004, 0.90000000000000002, 0.25, 0.59999999999999998, 0.94999999999999996, 0.29999999999999999, 0.65000000000000002,
    1.0, 0.34999999999999998, 0.69999999999999996, 0.050000000000000003, 0.40000000000000002, 0.75, 0.10000000000000001, 0.45000000000000001,
    0.80000000000000004, 0.14999999999999999, 0.5, 0.84999999999999998, 0.20000000000000001, 0.55000000000000004, 0.90000000000000002, 0.25,
    0.59999999999999998, 0.94999999999999996, 0.29999999999999999, 0.65000000000000002, 1.0, 0.34999999999999998, 0.69999999999999996, 0.050000000000000003,
    0.40000000000000002, 0.75, 0.10000000000000001, 0.45000000000000001, 0.80000000000000004, 0.14999999999999999, 0.5, 0.84999999999999998,
    0.20000000000000001, 0.55000000000000004, 0.90000000000000002, 0.25, 0.59999999999999998, 0.94999999999999996, 0.29999999999999999, 0.65000000000000002,
    1.0, 0.34999999999999998, 0.69999999999999996, 0.050000000000000003, 0.40000000000000002, 0.75, 0.10000000000000001, 0.45000000000000001,
    0.80000000000000004, 0.14999999999999999, 0.5, 0.84999999999999998, 0.20000000000000001, 0.55000000000000004, 0.90000000000000002, 0.25,
    0.0, 172.265625, 344.53125, 516.796875, 689.0625, 861.328125, 1033.59375, 1205.859375,
    1378.125, 1550.390625, 1722.65625, 1894.921875, 2067.1875, 2239.453125, 2411.71875, 2583.984375,
    2756.25, 2928.515625, 3100.78125, 3273.046875, 3445.3125, 3617.578125, 3789.84375, 3962.109375,
    4134.375, 4306.640625, 4478.90625, 4651.171875, 4823.4375, 4995.703125, 5167.96875, 5340.234375,
    5512.5, 5684.765625, 5857.03125, 6029.296875, 6201.5625, 6373.828125, 6546.09375, 6718.359375,
    6890.625, 7062.890625, 7235.15625, 7407.421875, 7579.6875, 7751.953125, 7924.21875, 8096.484375,
    8268.75, 8441.015625, 8613.28125, 8785.546875, 8957.8125, 9130.078125, 9302.34375, 9474.609375,
    9646.875, 9819.140625, 9991.40625, 10163.671875, 10335.9375, 10508.203125, 10680.46875, 10852.734375};

static const xttest_reference_series series_sixty_four_bins_from_0_hz = {.name = "sixty_four_bins_from_0_hz", .prefix = series_sixty_four_bins_from_0_hz_prefix, .prefix_count = 128, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_twelve_bins_100_hz_apart_prefix[24] = {
    0.90000000000000002, 0.40000000000000002, 1.6000000000000001, 0.69999999999999996, 2.5, 0.29999999999999999, 1.1000000000000001, 0.59999999999999998,
    3.2000000000000002, 0.80000000000000004, 1.8999999999999999, 0.5, 0.0, 100.0, 200.0, 300.0,
    400.0, 500.0, 600.0, 700.0, 800.0, 900.0, 1000.0, 1100.0};

static const xttest_reference_series series_twelve_bins_100_hz_apart = {.name = "twelve_bins_100_hz_apart", .prefix = series_twelve_bins_100_hz_apart_prefix, .prefix_count = 24, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_twenty_four_bins_after_an_empty_element_prefix[50] = {
    0.0, 0.69999999999999996, 1.3, 2.1000000000000001, 0.40000000000000002, 1.8, 0.90000000000000002, 3.2999999999999998,
    0.59999999999999998, 1.2, 2.7000000000000002, 0.5, 1.5, 0.80000000000000004, 2.2000000000000002, 0.34999999999999998,
    1.05, 2.8999999999999999, 0.65000000000000002, 1.45, 0.94999999999999996, 3.6000000000000001, 0.55000000000000004, 1.75,
    2.3999999999999999, -1.0, 0.0, 150.0, 300.0, 450.0, 600.0, 750.0,
    900.0, 1050.0, 1200.0, 1350.0, 1500.0, 1650.0, 1800.0, 1950.0,
    2100.0, 2250.0, 2400.0, 2550.0, 2700.0, 2850.0, 3000.0, 3150.0,
    3300.0, 3450.0};

static const xttest_reference_series series_twenty_four_bins_after_an_empty_element = {.name = "twenty_four_bins_after_an_empty_element", .prefix = series_twenty_four_bins_after_an_empty_element_prefix, .prefix_count = 50, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_matrix_of_3_rows_with_a_zero_prefix[9] = {
    4.0, 2.0, 0.0, 1.0, 3.0, 1.5, 2.5, 1.0,
    1.0};

static const xttest_reference_series series_matrix_of_3_rows_with_a_zero = {.name = "matrix_of_3_rows_with_a_zero", .prefix = series_matrix_of_3_rows_with_a_zero_prefix, .prefix_count = 9, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_matrix_of_32_rows_cycle_cycle[8] = {
    0.050000000000000003, 0.20000000000000001, 0.40000000000000002, 0.10000000000000001, 0.14999999999999999, 0.29999999999999999, 0.25, 0.34999999999999998};

static const xttest_reference_series series_matrix_of_32_rows_cycle = {.name = "matrix_of_32_rows_cycle", .prefix = NULL, .prefix_count = 0, .cycle = series_matrix_of_32_rows_cycle_cycle, .cycle_count = 8, .repeats = 128};

static const double series_matrix_of_32_rows_with_a_ridge_prefix[1] = {
    0.90000000000000002};

static const double series_matrix_of_32_rows_with_a_ridge_cycle[33] = {
    0.40000000000000002, 0.10000000000000001, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003,
    0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003,
    0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003,
    0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.10000000000000001, 0.40000000000000002,
    0.90000000000000002};

static const xttest_reference_series series_matrix_of_32_rows_with_a_ridge = {.name = "matrix_of_32_rows_with_a_ridge", .prefix = series_matrix_of_32_rows_with_a_ridge_prefix, .prefix_count = 1, .cycle = series_matrix_of_32_rows_with_a_ridge_cycle, .cycle_count = 33, .repeats = 31};

static const double series_levels_of_5_rows_of_5_prefix[25] = {
    0.0, 1.0, 1.0, 2.0, 0.0, 2.0, 2.0, 0.0,
    1.0, 1.0, 0.0, 0.0, 2.0, 1.0, 2.0, 1.0,
    2.0, 0.0, 0.0, 1.0, 2.0, 1.0, 1.0, 0.0,
    2.0};

static const xttest_reference_series series_levels_of_5_rows_of_5 = {.name = "levels_of_5_rows_of_5", .prefix = series_levels_of_5_rows_of_5_prefix, .prefix_count = 25, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_levels_of_30_rows_cycle_cycle[6] = {
    0.0, 1.0, 3.0, 2.0, 1.0, 1.0};

static const xttest_reference_series series_levels_of_30_rows_cycle = {.name = "levels_of_30_rows_cycle", .prefix = NULL, .prefix_count = 0, .cycle = series_levels_of_30_rows_cycle_cycle, .cycle_count = 6, .repeats = 160};

static const double series_two_frames_of_4_with_whole_means_prefix[8] = {
    1.0, 2.0, 3.0, 6.0, 2.5, 0.5, 1.0, 4.0};

static const xttest_reference_series series_two_frames_of_4_with_whole_means = {.name = "two_frames_of_4_with_whole_means", .prefix = series_two_frames_of_4_with_whole_means_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_two_frames_of_500_for_correlation_cycle[8] = {
    0.29999999999999999, 0.80000000000000004, 0.14999999999999999, 0.55000000000000004, 0.94999999999999996, 0.20000000000000001, 0.65000000000000002, 0.050000000000000003};

static const xttest_reference_series series_two_frames_of_500_for_correlation = {.name = "two_frames_of_500_for_correlation", .prefix = NULL, .prefix_count = 0, .cycle = series_two_frames_of_500_for_correlation_cycle, .cycle_count = 8, .repeats = 125};

static const double series_two_frames_of_20_for_correlation_cycle[8] = {
    0.29999999999999999, 0.80000000000000004, 0.14999999999999999, 0.55000000000000004, 0.94999999999999996, 0.20000000000000001, 0.65000000000000002, 0.050000000000000003};

static const xttest_reference_series series_two_frames_of_20_for_correlation = {.name = "two_frames_of_20_for_correlation", .prefix = NULL, .prefix_count = 0, .cycle = series_two_frames_of_20_for_correlation_cycle, .cycle_count = 8, .repeats = 5};

static const double series_two_frames_of_8_with_equal_lags_prefix[16] = {
    1.0, 3.0, 2.0, 0.0, 1.0, 3.0, 2.0, 0.0,
    2.0, 0.0, 1.0, 3.0, 2.0, 0.0, 1.0, 3.0};

static const xttest_reference_series series_two_frames_of_8_with_equal_lags = {.name = "two_frames_of_8_with_equal_lags", .prefix = series_two_frames_of_8_with_equal_lags_prefix, .prefix_count = 16, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_two_frames_of_52_three_apart_prefix[6] = {
    0.80000000000000004, 0.14999999999999999, 0.55000000000000004, 0.94999999999999996, 0.20000000000000001, 0.65000000000000002};

static const double series_two_frames_of_52_three_apart_cycle[7] = {
    0.29999999999999999, 0.80000000000000004, 0.14999999999999999, 0.55000000000000004, 0.94999999999999996, 0.20000000000000001, 0.65000000000000002};

static const xttest_reference_series series_two_frames_of_52_three_apart = {.name = "two_frames_of_52_three_apart", .prefix = series_two_frames_of_52_three_apart_prefix, .prefix_count = 6, .cycle = series_two_frames_of_52_three_apart_cycle, .cycle_count = 7, .repeats = 14};

static const double series_sixteen_complex_bins_for_the_constant_q_transform_prefix[32] = {
    -1.125, 0.625, -0.875, 0.875, -0.625, 1.125, -0.375, 1.375,
    -0.125, -1.625, 0.125, -1.375, 0.375, -1.125, 0.625, -0.875,
    -0.625, 0.625, -0.875, 0.375, -1.125, 0.125, -1.375, -0.125,
    1.125, -0.375, 0.875, -0.625, 0.625, -0.875, 0.375, -1.125};

static const xttest_reference_series series_sixteen_complex_bins_for_the_constant_q_transform = {.name = "sixteen_complex_bins_for_the_constant_q_transform", .prefix = series_sixteen_complex_bins_for_the_constant_q_transform_prefix, .prefix_count = 32, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_eight_quarters_for_the_cosine_transform_prefix[8] = {
    1.5, -0.75, 2.25, 0.5, -1.25, 1.0, -2.0, 0.25};

static const xttest_reference_series series_eight_quarters_for_the_cosine_transform = {.name = "eight_quarters_for_the_cosine_transform", .prefix = series_eight_quarters_for_the_cosine_transform_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_sixteen_hundredths_for_the_cosine_transform_prefix[16] = {
    -1.5, 0.80000000000000004, -1.0, 1.3, -0.5, 1.8, 0.0, -1.8,
    0.5, -1.3, 1.0, -0.80000000000000004, 1.5, -0.29999999999999999, 2.0, 0.20000000000000001};

static const xttest_reference_series series_sixteen_hundredths_for_the_cosine_transform = {.name = "sixteen_hundredths_for_the_cosine_transform", .prefix = series_sixteen_hundredths_for_the_cosine_transform_prefix, .prefix_count = 16, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_two_frames_of_8_with_a_rise_from_below_0_prefix[16] = {
    0.59999999999999998, -0.40000000000000002, 2.2999999999999998, 0.14999999999999999, 1.1000000000000001, 0.90000000000000002, 0.45000000000000001, 3.2000000000000002,
    0.5, 0.20000000000000001, -0.20000000000000001, 0.29999999999999999, 1.1000000000000001, 2.7000000000000002, 0.050000000000000003, 1.6000000000000001};

static const xttest_reference_series series_two_frames_of_8_with_a_rise_from_below_0 = {.name = "two_frames_of_8_with_a_rise_from_below_0", .prefix = series_two_frames_of_8_with_a_rise_from_below_0_prefix, .prefix_count = 16, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_two_frames_of_6_above_0_prefix[12] = {
    1.2, 0.40000000000000002, 2.5, 0.69999999999999996, 0.90000000000000002, 3.1000000000000001, 0.59999999999999998, 0.80000000000000004,
    2.5, 0.34999999999999998, 1.8, 0.20000000000000001};

static const xttest_reference_series series_two_frames_of_6_above_0 = {.name = "two_frames_of_6_above_0", .prefix = series_two_frames_of_6_above_0_prefix, .prefix_count = 12, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_two_frames_of_4_the_first_at_0_prefix[8] = {
    0.0, 0.0, 0.0, 0.0, 0.5, 1.2, 0.0, 0.29999999999999999};

static const xttest_reference_series series_two_frames_of_4_the_first_at_0 = {.name = "two_frames_of_4_the_first_at_0", .prefix = series_two_frames_of_4_the_first_at_0_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_two_equal_frames_of_4_prefix[8] = {
    0.69999999999999996, 1.8999999999999999, 0.25, 3.2000000000000002, 0.69999999999999996, 1.8999999999999999, 0.25, 3.2000000000000002};

static const xttest_reference_series series_two_equal_frames_of_4 = {.name = "two_equal_frames_of_4", .prefix = series_two_equal_frames_of_4_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_two_frames_of_6_with_empty_places_prefix[12] = {
    0.90000000000000002, 0.0, 1.6000000000000001, -0.29999999999999999, 2.3999999999999999, 0.5, 1.8, 0.69999999999999996,
    0.40000000000000002, 0.20000000000000001, 2.3999999999999999, 1.5};

static const xttest_reference_series series_two_frames_of_6_with_empty_places = {.name = "two_frames_of_6_with_empty_places", .prefix = series_two_frames_of_6_with_empty_places_prefix, .prefix_count = 12, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_covariances_of_2_series_in_quarters_prefix[4] = {
    2.5, 0.75, 0.75, 1.25};

static const xttest_reference_series series_covariances_of_2_series_in_quarters = {.name = "covariances_of_2_series_in_quarters", .prefix = series_covariances_of_2_series_in_quarters_prefix, .prefix_count = 4, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_covariances_of_3_series_in_tenths_prefix[9] = {
    4.0999999999999996, 1.3, 0.40000000000000002, 1.3, 2.8999999999999999, -0.59999999999999998, 0.40000000000000002, -0.59999999999999998,
    1.7};

static const xttest_reference_series series_covariances_of_3_series_in_tenths = {.name = "covariances_of_3_series_in_tenths", .prefix = series_covariances_of_3_series_in_tenths_prefix, .prefix_count = 9, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_twenty_tenths_for_templates_prefix[20] = {
    0.29999999999999999, 0.5, 0.90000000000000002, 0.40000000000000002, 0.59999999999999998, 1.0, 0.20000000000000001, 0.5,
    0.80000000000000004, 0.29999999999999999, 0.69999999999999996, 1.1000000000000001, 0.40000000000000002, 0.59999999999999998, 0.90000000000000002, 0.20000000000000001,
    0.5, 1.0, 0.29999999999999999, 0.59999999999999998};

static const xttest_reference_series series_twenty_tenths_for_templates = {.name = "twenty_tenths_for_templates", .prefix = series_twenty_tenths_for_templates_prefix, .prefix_count = 20, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_twelve_quarters_for_templates_prefix[12] = {
    1.25, 0.5, 2.0, 1.75, 0.75, 1.5, 2.25, 1.0,
    0.5, 1.75, 1.25, 2.0};

static const xttest_reference_series series_twelve_quarters_for_templates = {.name = "twelve_quarters_for_templates", .prefix = series_twelve_quarters_for_templates_prefix, .prefix_count = 12, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_six_rising_values_for_patterns_prefix[6] = {
    0.10000000000000001, 0.20000000000000001, 0.40000000000000002, 0.69999999999999996, 1.1000000000000001, 1.6000000000000001};

static const xttest_reference_series series_six_rising_values_for_patterns = {.name = "six_rising_values_for_patterns", .prefix = series_six_rising_values_for_patterns_prefix, .prefix_count = 6, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_eight_powers_two_of_0_prefix[8] = {
    0.59999999999999998, 0.0, 2.2999999999999998, 0.14999999999999999, 1.1000000000000001, 0.0, 0.45000000000000001, 3.2000000000000002};

static const xttest_reference_series series_eight_powers_two_of_0 = {.name = "eight_powers_two_of_0", .prefix = series_eight_powers_two_of_0_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_six_equal_powers_cycle[1] = {
    0.69999999999999996};

static const xttest_reference_series series_six_equal_powers = {.name = "six_equal_powers", .prefix = NULL, .prefix_count = 0, .cycle = series_six_equal_powers_cycle, .cycle_count = 1, .repeats = 6};

static const double series_eight_powers_one_above_0_prefix[8] = {
    0.0, 0.0, 2.0, 0.0, 0.0, 0.0, 0.0, 0.0};

static const xttest_reference_series series_eight_powers_one_above_0 = {.name = "eight_powers_one_above_0", .prefix = series_eight_powers_one_above_0_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_thirty_two_powers_for_the_mel_filterbank_prefix[32] = {
    0.90000000000000002, 3.7999999999999998, 3.0, 2.2000000000000002, 1.3999999999999999, 0.59999999999999998, 3.5, 2.7000000000000002,
    1.8999999999999999, 1.1000000000000001, 0.29999999999999999, 3.2000000000000002, 2.3999999999999999, 1.6000000000000001, 0.80000000000000004, 3.7000000000000002,
    2.8999999999999999, 2.1000000000000001, 1.3, 0.5, 3.3999999999999999, 2.6000000000000001, 1.8, 1.0,
    0.20000000000000001, 3.1000000000000001, 2.2999999999999998, 1.5, 0.69999999999999996, 3.6000000000000001, 2.7999999999999998, 2.0};

static const xttest_reference_series series_thirty_two_powers_for_the_mel_filterbank = {.name = "thirty_two_powers_for_the_mel_filterbank", .prefix = series_thirty_two_powers_for_the_mel_filterbank_prefix, .prefix_count = 32, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_thirty_two_amplitudes_and_bins_at_44100_hz_prefix[64] = {
    0.25, 0.90000000000000002, 0.59999999999999998, 0.29999999999999999, 0.94999999999999996, 0.65000000000000002, 0.34999999999999998, 0.050000000000000003,
    0.69999999999999996, 0.40000000000000002, 0.10000000000000001, 0.75, 0.45000000000000001, 0.14999999999999999, 0.80000000000000004, 0.5,
    0.20000000000000001, 0.84999999999999998, 0.55000000000000004, 0.25, 0.90000000000000002, 0.59999999999999998, 0.29999999999999999, 0.94999999999999996,
    0.65000000000000002, 0.34999999999999998, 0.050000000000000003, 0.69999999999999996, 0.40000000000000002, 0.10000000000000001, 0.75, 0.45000000000000001,
    0.0, 689.0625, 1378.125, 2067.1875, 2756.25, 3445.3125, 4134.375, 4823.4375,
    5512.5, 6201.5625, 6890.625, 7579.6875, 8268.75, 8957.8125, 9646.875, 10335.9375,
    11025.0, 11714.0625, 12403.125, 13092.1875, 13781.25, 14470.3125, 15159.375, 15848.4375,
    16537.5, 17226.5625, 17915.625, 18604.6875, 19293.75, 19982.8125, 20671.875, 21360.9375};

static const xttest_reference_series series_thirty_two_amplitudes_and_bins_at_44100_hz = {.name = "thirty_two_amplitudes_and_bins_at_44100_hz", .prefix = series_thirty_two_amplitudes_and_bins_at_44100_hz_prefix, .prefix_count = 64, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_thirty_two_amplitudes_and_bins_at_16000_hz_prefix[64] = {
    0.25, 0.90000000000000002, 0.59999999999999998, 0.29999999999999999, 0.94999999999999996, 0.65000000000000002, 0.34999999999999998, 0.050000000000000003,
    0.69999999999999996, 0.40000000000000002, 0.10000000000000001, 0.75, 0.45000000000000001, 0.14999999999999999, 0.80000000000000004, 0.5,
    0.20000000000000001, 0.84999999999999998, 0.55000000000000004, 0.25, 0.90000000000000002, 0.59999999999999998, 0.29999999999999999, 0.94999999999999996,
    0.65000000000000002, 0.34999999999999998, 0.050000000000000003, 0.69999999999999996, 0.40000000000000002, 0.10000000000000001, 0.75, 0.45000000000000001,
    0.0, 250.0, 500.0, 750.0, 1000.0, 1250.0, 1500.0, 1750.0,
    2000.0, 2250.0, 2500.0, 2750.0, 3000.0, 3250.0, 3500.0, 3750.0,
    4000.0, 4250.0, 4500.0, 4750.0, 5000.0, 5250.0, 5500.0, 5750.0,
    6000.0, 6250.0, 6500.0, 6750.0, 7000.0, 7250.0, 7500.0, 7750.0};

static const xttest_reference_series series_thirty_two_amplitudes_and_bins_at_16000_hz = {.name = "thirty_two_amplitudes_and_bins_at_16000_hz", .prefix = series_thirty_two_amplitudes_and_bins_at_16000_hz_prefix, .prefix_count = 64, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_thirty_two_complex_bins_for_the_mel_filterbank_prefix[64] = {
    -1.4375, -0.0625, 1.3125, -0.9375, 0.4375, -1.8125, -0.4375, 0.9375,
    -1.3125, 0.0625, 1.4375, -0.8125, 0.5625, -1.6875, -0.3125, 1.0625,
    -1.1875, 0.1875, 1.5625, -0.6875, 0.6875, -1.5625, -0.1875, 1.1875,
    -1.0625, 0.3125, 1.6875, -0.5625, 0.8125, -1.4375, -0.0625, 1.3125,
    -0.8125, 1.3125, -0.4375, 1.6875, -0.0625, -1.8125, 0.3125, -1.4375,
    0.6875, -1.0625, 1.0625, -0.6875, 1.4375, -0.3125, 1.8125, 0.0625,
    -1.6875, 0.4375, -1.3125, 0.8125, -0.9375, 1.1875, -0.5625, 1.5625,
    -0.1875, -1.9375, 0.1875, -1.5625, 0.5625, -1.1875, 0.9375, -0.8125};

static const xttest_reference_series series_thirty_two_complex_bins_for_the_mel_filterbank = {.name = "thirty_two_complex_bins_for_the_mel_filterbank", .prefix = series_thirty_two_complex_bins_for_the_mel_filterbank_prefix, .prefix_count = 64, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_eight_coefficients_about_1_prefix[8] = {
    0.40000000000000002, 1.8999999999999999, 0.75, 3.2000000000000002, 0.14999999999999999, 1.1000000000000001, 2.6000000000000001, 0.90000000000000002};

static const xttest_reference_series series_eight_coefficients_about_1 = {.name = "eight_coefficients_about_1", .prefix = series_eight_coefficients_about_1_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_eight_equal_coefficients_cycle[1] = {
    0.29999999999999999};

static const xttest_reference_series series_eight_equal_coefficients = {.name = "eight_equal_coefficients", .prefix = NULL, .prefix_count = 0, .cycle = series_eight_equal_coefficients_cycle, .cycle_count = 1, .repeats = 8};

static const double series_eight_coefficients_one_of_0_prefix[8] = {
    0.40000000000000002, 1.8999999999999999, 0.75, 0.0, 0.14999999999999999, 1.1000000000000001, 2.6000000000000001, 0.90000000000000002};

static const xttest_reference_series series_eight_coefficients_one_of_0 = {.name = "eight_coefficients_one_of_0", .prefix = series_eight_coefficients_one_of_0_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_coefficients_cycle_of_64_prefix[4] = {
    2.3999999999999999, 0.34999999999999998, 1.6000000000000001, 0.080000000000000002};

static const double series_coefficients_cycle_of_64_cycle[12] = {
    0.69999999999999996, 1.3, 0.25, 0.90000000000000002, 2.1000000000000001, 0.45000000000000001, 1.05, 0.59999999999999998,
    0.14999999999999999, 1.8, 0.55000000000000004, 0.29999999999999999};

static const xttest_reference_series series_coefficients_cycle_of_64 = {.name = "coefficients_cycle_of_64", .prefix = series_coefficients_cycle_of_64_prefix, .prefix_count = 4, .cycle = series_coefficients_cycle_of_64_cycle, .cycle_count = 12, .repeats = 5};

static const double series_eight_quarters_for_the_transform_prefix[8] = {
    0.5, 1.25, -0.75, 2.0, 0.0, -1.5, 0.25, 1.0};

static const xttest_reference_series series_eight_quarters_for_the_transform = {.name = "eight_quarters_for_the_transform", .prefix = series_eight_quarters_for_the_transform_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_thirty_two_hundredths_for_the_transform_prefix[32] = {
    0.37, -1.1200000000000001, 0.84999999999999998, 0.059999999999999998, -0.47999999999999998, 1.73, -0.91000000000000003, 0.23999999999999999,
    1.05, -0.33000000000000002, -1.6699999999999999, 0.57999999999999996, 0.19, -0.76000000000000001, 1.4099999999999999, -0.02,
    -0.64000000000000001, 0.93000000000000005, -1.28, 0.11, 0.77000000000000002, -0.45000000000000001, 1.3600000000000001, -1.8899999999999999,
    0.52000000000000002, 0.28999999999999998, -0.17000000000000001, 1.9399999999999999, -0.82999999999999996, 0.68000000000000005, -1.53, 0.40999999999999998};

static const xttest_reference_series series_thirty_two_hundredths_for_the_transform = {.name = "thirty_two_hundredths_for_the_transform", .prefix = series_thirty_two_hundredths_for_the_transform_prefix, .prefix_count = 32, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_two_frames_of_eight_for_coherence_prefix[16] = {
    0.5, -1.2, 0.80000000000000004, 1.6000000000000001, -0.40000000000000002, 0.90000000000000002, -1.5, 0.29999999999999999,
    0.69999999999999996, -0.59999999999999998, 1.1000000000000001, 0.20000000000000001, -1.3, 0.40000000000000002, 0.90000000000000002, -0.80000000000000004};

static const xttest_reference_series series_two_frames_of_eight_for_coherence = {.name = "two_frames_of_eight_for_coherence", .prefix = series_two_frames_of_eight_for_coherence_prefix, .prefix_count = 16, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_two_frames_of_thirty_two_for_coherence_prefix[64] = {
    -0.10000000000000001, -1.0, -1.8999999999999999, 1.3, 0.40000000000000002, -0.5, -1.3999999999999999, 1.8,
    0.90000000000000002, 0.0, -0.90000000000000002, -1.8, 1.3999999999999999, 0.5, -0.40000000000000002, -1.3,
    1.8999999999999999, 1.0, 0.10000000000000001, -0.80000000000000004, -1.7, 1.5, 0.59999999999999998, -0.29999999999999999,
    -1.2, 2.0, 1.1000000000000001, 0.20000000000000001, -0.69999999999999996, -1.6000000000000001, 1.6000000000000001, 0.69999999999999996,
    -1.1000000000000001, 1.8, 1.0, 0.20000000000000001, -0.59999999999999998, -1.3999999999999999, 1.5, 0.69999999999999996,
    -0.10000000000000001, -0.90000000000000002, -1.7, 1.2, 0.40000000000000002, -0.40000000000000002, -1.2, 1.7,
    0.90000000000000002, 0.10000000000000001, -0.69999999999999996, -1.5, 1.3999999999999999, 0.59999999999999998, -0.20000000000000001, -1.0,
    -1.8, 1.1000000000000001, 0.29999999999999999, -0.5, -1.3, 1.6000000000000001, 0.80000000000000004, 0.0};

static const xttest_reference_series series_two_frames_of_thirty_two_for_coherence = {.name = "two_frames_of_thirty_two_for_coherence", .prefix = series_two_frames_of_thirty_two_for_coherence_prefix, .prefix_count = 64, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_thirty_two_hundredths_of_period_24_6_prefix[32] = {
    0.27000000000000002, 0.67000000000000004, 0.88, 0.96999999999999997, 0.92000000000000004, 0.71999999999999997, 0.60999999999999999, 0.60999999999999999,
    0.58999999999999997, 0.59999999999999998, 0.53000000000000003, 0.23000000000000001, -0.16, -0.51000000000000001, -0.84999999999999998, -0.98999999999999999,
    -0.90000000000000002, -0.79000000000000004, -0.67000000000000004, -0.56000000000000005, -0.59999999999999998, -0.64000000000000001, -0.52000000000000002, -0.33000000000000002,
    -0.01, 0.45000000000000001, 0.78000000000000003, 0.92000000000000004, 0.96999999999999997, 0.84999999999999998, 0.65000000000000002, 0.60999999999999999};

static const xttest_reference_series series_thirty_two_hundredths_of_period_24_6 = {.name = "thirty_two_hundredths_of_period_24_6", .prefix = series_thirty_two_hundredths_of_period_24_6_prefix, .prefix_count = 32, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_thirty_two_hundredths_of_period_5_3_prefix[32] = {
    0.0, 0.81999999999999995, 0.72999999999999998, -0.27000000000000002, -0.84999999999999998, -0.32000000000000001, 0.62, 0.79000000000000004,
    -0.070000000000000007, -0.88, -0.53000000000000003, 0.42999999999999999, 0.89000000000000001, 0.16, -0.75, -0.70999999999999996,
    0.23999999999999999, 0.88, 0.34999999999999998, -0.59999999999999998, -0.80000000000000004, 0.040000000000000001, 0.85999999999999999, 0.55000000000000004,
    -0.40000000000000002, -0.88, -0.19, 0.72999999999999998, 0.71999999999999997, -0.20999999999999999, -0.88, -0.37};

static const xttest_reference_series series_thirty_two_hundredths_of_period_5_3 = {.name = "thirty_two_hundredths_of_period_5_3", .prefix = series_thirty_two_hundredths_of_period_5_3_prefix, .prefix_count = 32, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_sixteen_values_with_a_level_step_prefix[16] = {
    0.40000000000000002, 1.3, 0.90000000000000002, 0.90000000000000002, 2.1000000000000001, 1.6000000000000001, 2.3999999999999999, 3.2000000000000002,
    2.7999999999999998, 1.1000000000000001, 1.5, 0.20000000000000001, 0.69999999999999996, 1.8999999999999999, 1.3999999999999999, 2.6000000000000001};

static const xttest_reference_series series_sixteen_values_with_a_level_step = {.name = "sixteen_values_with_a_level_step", .prefix = series_sixteen_values_with_a_level_step_prefix, .prefix_count = 16, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_eight_rising_values_prefix[8] = {
    -1.5, -0.29999999999999999, 0.10000000000000001, 0.80000000000000004, 2.2000000000000002, 2.8999999999999999, 4.0999999999999996, 4.5999999999999996};

static const xttest_reference_series series_eight_rising_values = {.name = "eight_rising_values", .prefix = series_eight_rising_values_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_tenths_with_turns_cycle_of_120_cycle[12] = {
    0.29999999999999999, 0.80000000000000004, 1.3999999999999999, 0.90000000000000002, 0.20000000000000001, 0.59999999999999998, 1.7, 1.2,
    1.1000000000000001, 0.5, 0.69999999999999996, 1.0};

static const xttest_reference_series series_tenths_with_turns_cycle_of_120 = {.name = "tenths_with_turns_cycle_of_120", .prefix = NULL, .prefix_count = 0, .cycle = series_tenths_with_turns_cycle_of_120_cycle, .cycle_count = 12, .repeats = 10};

static const double series_grid_of_3_rows_of_4_prefix[12] = {
    1.0, 0.0, 2.5, 0.5, 3.0, 1.5, 0.0, 2.0,
    0.25, 4.0, 1.0, 0.25};

static const xttest_reference_series series_grid_of_3_rows_of_4 = {.name = "grid_of_3_rows_of_4", .prefix = series_grid_of_3_rows_of_4_prefix, .prefix_count = 12, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_grid_of_30_rows_cycle_cycle[6] = {
    0.5, 0.050000000000000003, 0.80000000000000004, 0.20000000000000001, 0.90000000000000002, 0.29999999999999999};

static const xttest_reference_series series_grid_of_30_rows_cycle = {.name = "grid_of_30_rows_cycle", .prefix = NULL, .prefix_count = 0, .cycle = series_grid_of_30_rows_cycle_cycle, .cycle_count = 6, .repeats = 160};

static const double series_central_moments_of_a_sum_of_16_prefix[8] = {
    16.0, 17.5, -1.75, 9.25, 5.5, 0.0, 1.25, -1.0};

static const xttest_reference_series series_central_moments_of_a_sum_of_16 = {.name = "central_moments_of_a_sum_of_16", .prefix = series_central_moments_of_a_sum_of_16_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_central_moments_in_decimal_prefix[8] = {
    440.0, 37500.5, -812.25, 32950.099999999999, 1200.75, -640.29999999999995, 310.89999999999998, -95.599999999999994};

static const xttest_reference_series series_central_moments_in_decimal = {.name = "central_moments_in_decimal", .prefix = series_central_moments_in_decimal_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_moments_in_powers_of_two_prefix[7] = {
    0.5, 0.125, 0.25, 0.25, -0.125, 0.0625, -0.375};

static const xttest_reference_series series_moments_in_powers_of_two = {.name = "moments_in_powers_of_two", .prefix = series_moments_in_powers_of_two_prefix, .prefix_count = 7, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_moments_in_decimal_prefix[7] = {
    0.19, 0.012999999999999999, 0.11, 0.041000000000000002, -0.023, 0.017000000000000001, -0.035999999999999997};

static const xttest_reference_series series_moments_in_decimal = {.name = "moments_in_decimal", .prefix = series_moments_in_decimal_prefix, .prefix_count = 7, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_peaks_at_bins_4_8_and_12_prefix[64] = {
    0.01, 0.050000000000000003, 0.02, 0.29999999999999999, 1.0, 0.5, 0.040000000000000001, 0.25,
    0.69999999999999996, 0.20000000000000001, 0.029999999999999999, 0.10000000000000001, 0.5, 0.14999999999999999, 0.012, 0.017999999999999999,
    0.010999999999999999, 0.016, 0.012999999999999999, 0.019, 0.014, 0.017000000000000001, 0.0115, 0.018499999999999999,
    0.012500000000000001, 0.017500000000000002, 0.0135, 0.016500000000000001, 0.014500000000000001, 0.0155, 0.010500000000000001, 0.0195,
    0.0, 43.06640625, 86.1328125, 129.19921875, 172.265625, 215.33203125, 258.3984375, 301.46484375,
    344.53125, 387.59765625, 430.6640625, 473.73046875, 516.796875, 559.86328125, 602.9296875, 645.99609375,
    689.0625, 732.12890625, 775.1953125, 818.26171875, 861.328125, 904.39453125, 947.4609375, 990.52734375,
    1033.59375, 1076.66015625, 1119.7265625, 1162.79296875, 1205.859375, 1248.92578125, 1291.9921875, 1335.05859375};

static const xttest_reference_series series_peaks_at_bins_4_8_and_12 = {.name = "peaks_at_bins_4_8_and_12", .prefix = series_peaks_at_bins_4_8_and_12_prefix, .prefix_count = 64, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_a_peak_at_half_the_chosen_bin_prefix[64] = {
    0.01, 0.012, 0.02, 0.10000000000000001, 0.29999999999999999, 0.14999999999999999, 0.029999999999999999, 0.40000000000000002,
    1.0, 0.59999999999999998, 0.025000000000000001, 0.010999999999999999, 0.019, 0.012999999999999999, 0.017000000000000001, 0.29999999999999999,
    0.80000000000000004, 0.34999999999999998, 0.014, 0.016, 0.0115, 0.018499999999999999, 0.012500000000000001, 0.017500000000000002,
    0.0135, 0.016500000000000001, 0.014500000000000001, 0.0155, 0.010500000000000001, 0.0195, 0.0112, 0.018800000000000001,
    0.0, 43.06640625, 86.1328125, 129.19921875, 172.265625, 215.33203125, 258.3984375, 301.46484375,
    344.53125, 387.59765625, 430.6640625, 473.73046875, 516.796875, 559.86328125, 602.9296875, 645.99609375,
    689.0625, 732.12890625, 775.1953125, 818.26171875, 861.328125, 904.39453125, 947.4609375, 990.52734375,
    1033.59375, 1076.66015625, 1119.7265625, 1162.79296875, 1205.859375, 1248.92578125, 1291.9921875, 1335.05859375};

static const xttest_reference_series series_a_peak_at_half_the_chosen_bin = {.name = "a_peak_at_half_the_chosen_bin", .prefix = series_a_peak_at_half_the_chosen_bin_prefix, .prefix_count = 64, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_eight_bins_falling_from_bin_1_prefix[16] = {
    0.10000000000000001, 1.0, 0.80000000000000004, 0.59999999999999998, 0.050000000000000003, 0.050000000000000003, 0.0, 0.01,
    0.0, 43.06640625, 86.1328125, 129.19921875, 172.265625, 215.33203125, 258.3984375, 301.46484375};

static const xttest_reference_series series_eight_bins_falling_from_bin_1 = {.name = "eight_bins_falling_from_bin_1", .prefix = series_eight_bins_falling_from_bin_1_prefix, .prefix_count = 16, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_a_peak_with_equal_neighbours_prefix[16] = {
    0.10000000000000001, 0.050000000000000003, 0.5, 1.0, 0.5, 0.050000000000000003, 0.90000000000000002, 0.050000000000000003,
    0.0, 43.06640625, 86.1328125, 129.19921875, 172.265625, 215.33203125, 258.3984375, 301.46484375};

static const xttest_reference_series series_a_peak_with_equal_neighbours = {.name = "a_peak_with_equal_neighbours", .prefix = series_a_peak_with_equal_neighbours_prefix, .prefix_count = 16, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_peaks_about_100_hz_prefix[16] = {
    1.0, 0.5, 0.0, 0.0, 2.0, 0.5, 1.0, 0.25,
    30.0, 100.0, 150.0, -1.0, 210.0, 250.0, 290.0, 410.0};

static const xttest_reference_series series_peaks_about_100_hz = {.name = "peaks_about_100_hz", .prefix = series_peaks_about_100_hz_prefix, .prefix_count = 16, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_stretched_partials_of_110_hz_prefix[200] = {
    1.0, 0.5, 0.33329999999999999, 0.25, 0.20000000000000001, 0.1666, 0.14280000000000001, 0.125,
    0.1111, 0.10000000000000001, 0.090899999999999995, 0.083299999999999999, 0.076899999999999996, 0.071400000000000005, 0.066600000000000006, 0.0625,
    0.058799999999999998, 0.055500000000000001, 0.052600000000000001, 0.050000000000000003, 0.047600000000000003, 0.045400000000000003, 0.043400000000000001, 0.041599999999999998,
    0.040000000000000001, 0.038399999999999997, 0.036999999999999998, 0.035700000000000003, 0.0344, 0.033300000000000003, 0.032199999999999999, 0.031199999999999999,
    0.030300000000000001, 0.029399999999999999, 0.028500000000000001, 0.027699999999999999, 0.027, 0.0263, 0.025600000000000001, 0.025000000000000001,
    0.024299999999999999, 0.023800000000000002, 0.023199999999999998, 0.022700000000000001, 0.022200000000000001, 0.021700000000000001, 0.0212, 0.020799999999999999,
    0.020400000000000001, 0.02, 0.019599999999999999, 0.019199999999999998, 0.018800000000000001, 0.018499999999999999, 0.018100000000000002, 0.0178,
    0.017500000000000002, 0.0172, 0.016899999999999998, 0.0166, 0.016299999999999999, 0.0161, 0.015800000000000002, 0.015599999999999999,
    0.015299999999999999, 0.015100000000000001, 0.0149, 0.0147, 0.0144, 0.014200000000000001, 0.014, 0.0138,
    0.013599999999999999, 0.0135, 0.013299999999999999, 0.013100000000000001, 0.0129, 0.012800000000000001, 0.0126, 0.012500000000000001,
    0.0123, 0.0121, 0.012, 0.011900000000000001, 0.0117, 0.011599999999999999, 0.0114, 0.011299999999999999,
    0.0112, 0.0111, 0.0109, 0.010800000000000001, 0.010699999999999999, 0.0106, 0.010500000000000001, 0.0104,
    0.0103, 0.010200000000000001, 0.0101, 0.01, 110.37, 221.47999999999999, 333.32999999999998, 445.92000000000002,
    559.25, 673.32000000000005, 788.13, 903.67999999999995, 1019.97, 1137.0, 1254.77, 1373.28,
    1492.53, 1612.52, 1733.25, 1854.72, 1976.9300000000001, 2099.8800000000001, 2223.5700000000002, 2348.0,
    2473.1700000000001, 2599.0799999999999, 2725.73, 2853.1199999999999, 2981.25, 3110.1199999999999, 3239.73, 3370.0799999999999,
    3501.1700000000001, 3633.0, 3765.5700000000002, 3898.8800000000001, 4032.9299999999998, 4167.7200000000003, 4303.25, 4439.5200000000004,
    4576.5299999999997, 4714.2799999999997, 4852.7700000000004, 4992.0, 5131.9700000000003, 5272.6800000000003, 5414.1300000000001, 5556.3199999999997,
    5699.25, 5842.9200000000001, 5987.3299999999999, 6132.4799999999996, 6278.3699999999999, 6425.0, 6572.3699999999999, 6720.4799999999996,
    6869.3299999999999, 7018.9200000000001, 7169.25, 7320.3199999999997, 7472.1300000000001, 7624.6800000000003, 7777.9700000000003, 7932.0,
    8086.7700000000004, 8242.2800000000007, 8398.5300000000007, 8555.5200000000004, 8713.25, 8871.7199999999993, 9030.9300000000003, 9190.8799999999992,
    9351.5699999999997, 9513.0, 9675.1700000000001, 9838.0799999999999, 10001.73, 10166.120000000001, 10331.25, 10497.120000000001,
    10663.73, 10831.08, 10999.17, 11168.0, 11337.57, 11507.879999999999, 11678.93, 11850.719999999999,
    12023.25, 12196.52, 12370.530000000001, 12545.280000000001, 12720.77, 12897.0, 13073.969999999999, 13251.68,
    13430.129999999999, 13609.32, 13789.25, 13969.92, 14151.33, 14333.48, 14516.370000000001, 14700.0};

static const xttest_reference_series series_stretched_partials_of_110_hz = {.name = "stretched_partials_of_110_hz", .prefix = series_stretched_partials_of_110_hz_prefix, .prefix_count = 200, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_peaks_two_to_a_harmonic_prefix[16] = {
    1.0, 0.5, 2.0, 1.0, 8.0, 0.5, 0.25, 4.0,
    30.0, 100.0, 190.0, 210.0, -1.0, 250.0, 290.0, 310.0};

static const xttest_reference_series series_peaks_two_to_a_harmonic = {.name = "peaks_two_to_a_harmonic", .prefix = series_peaks_two_to_a_harmonic_prefix, .prefix_count = 16, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_eight_elements_100_apart_prefix[16] = {
    0.5, 1.0, 4.0, 3.0, 2.0, 2.0, 0.0, 1.0,
    0.0, 100.0, 200.0, 300.0, 400.0, 500.0, 600.0, 700.0};

static const xttest_reference_series series_eight_elements_100_apart = {.name = "eight_elements_100_apart", .prefix = series_eight_elements_100_apart_prefix, .prefix_count = 16, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_twenty_elements_in_decimal_prefix[40] = {
    0.29999999999999999, 0.80000000000000004, 0.10000000000000001, 0.5, 0.94999999999999996, 0.20000000000000001, 0.59999999999999998, 0.050000000000000003,
    0.29999999999999999, 0.80000000000000004, 0.10000000000000001, 0.5, 0.94999999999999996, 0.20000000000000001, 0.59999999999999998, 0.050000000000000003,
    0.29999999999999999, 0.80000000000000004, 0.10000000000000001, 0.5, 0.0, 0.050000000000000003, 0.10000000000000001, 0.14999999999999999,
    0.20000000000000001, 0.25, 0.29999999999999999, 0.34999999999999998, 0.40000000000000002, 0.45000000000000001, 0.5, 0.55000000000000004,
    0.59999999999999998, 0.65000000000000002, 0.69999999999999996, 0.75, 0.80000000000000004, 0.84999999999999998, 0.90000000000000002, 0.94999999999999996};

static const xttest_reference_series series_twenty_elements_in_decimal = {.name = "twenty_elements_in_decimal", .prefix = series_twenty_elements_in_decimal_prefix, .prefix_count = 40, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_running_means_in_binary_prefix[8] = {
    1.0, 3.0, -1.0, 5.0, -3.0, 7.0, 2.0, 4.0};

static const xttest_reference_series series_running_means_in_binary = {.name = "running_means_in_binary", .prefix = series_running_means_in_binary_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_tenths_cycle_for_hjorth_cycle[8] = {
    0.34999999999999998, 0.80000000000000004, 0.14999999999999999, 0.5, 0.94999999999999996, 0.25, 0.59999999999999998, 0.050000000000000003};

static const xttest_reference_series series_tenths_cycle_for_hjorth = {.name = "tenths_cycle_for_hjorth", .prefix = NULL, .prefix_count = 0, .cycle = series_tenths_cycle_for_hjorth_cycle, .cycle_count = 8, .repeats = 125};

static const double series_eight_quarters_of_both_signs_prefix[8] = {
    1.0, -2.0, 0.5, 0.0, 3.0, -1.25, 2.0, -0.75};

static const xttest_reference_series series_eight_quarters_of_both_signs = {.name = "eight_quarters_of_both_signs", .prefix = series_eight_quarters_of_both_signs_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_sixty_four_tenths_of_both_signs_cycle[8] = {
    0.59999999999999998, -0.10000000000000001, 0.90000000000000002, -0.29999999999999999, 0.050000000000000003, -0.69999999999999996, 0.20000000000000001, -0.80000000000000004};

static const xttest_reference_series series_sixty_four_tenths_of_both_signs = {.name = "sixty_four_tenths_of_both_signs", .prefix = NULL, .prefix_count = 0, .cycle = series_sixty_four_tenths_of_both_signs_cycle, .cycle_count = 8, .repeats = 8};

static const double series_tenths_of_both_signs_cycle_cycle[8] = {
    0.59999999999999998, -0.10000000000000001, 0.90000000000000002, -0.29999999999999999, 0.050000000000000003, -0.69999999999999996, 0.20000000000000001, -0.80000000000000004};

static const xttest_reference_series series_tenths_of_both_signs_cycle = {.name = "tenths_of_both_signs_cycle", .prefix = NULL, .prefix_count = 0, .cycle = series_tenths_of_both_signs_cycle_cycle, .cycle_count = 8, .repeats = 5};

static const double series_sixteen_values_three_at_the_threshold_prefix[16] = {
    0.29999999999999999, 1.2, 0.75, 2.6000000000000001, 1.8999999999999999, 1.2, 3.1000000000000001, 0.40000000000000002,
    1.05, 1.25, 0.59999999999999998, 1.2, 0.90000000000000002, 2.2000000000000002, 0.14999999999999999, 1.7};

static const xttest_reference_series series_sixteen_values_three_at_the_threshold = {.name = "sixteen_values_three_at_the_threshold", .prefix = series_sixteen_values_three_at_the_threshold_prefix, .prefix_count = 16, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_eight_values_below_the_threshold_prefix[8] = {
    0.20000000000000001, 1.3999999999999999, 0.65000000000000002, 1.1000000000000001, 0.90000000000000002, 0.34999999999999998, 1.45, 0.80000000000000004};

static const xttest_reference_series series_eight_values_below_the_threshold = {.name = "eight_values_below_the_threshold", .prefix = series_eight_values_below_the_threshold_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_tenths_about_a_half_cycle_of_64_prefix[10] = {
    0.69999999999999996, 0.20000000000000001, 0.90000000000000002, 0.59999999999999998, 0.10000000000000001, 0.40000000000000002, 0.80000000000000004, 0.29999999999999999,
    0.5, 0.94999999999999996};

static const double series_tenths_about_a_half_cycle_of_64_cycle[6] = {
    0.40000000000000002, 0.59999999999999998, 0.90000000000000002, 0.10000000000000001, 0.69999999999999996, 0.20000000000000001};

static const xttest_reference_series series_tenths_about_a_half_cycle_of_64 = {.name = "tenths_about_a_half_cycle_of_64", .prefix = series_tenths_about_a_half_cycle_of_64_prefix, .prefix_count = 10, .cycle = series_tenths_about_a_half_cycle_of_64_cycle, .cycle_count = 6, .repeats = 9};

static const double series_twenty_values_of_both_signs_prefix[20] = {
    -0.40000000000000002, 1.3, 0.69999999999999996, -2.1000000000000001, -0.59999999999999998, 0.25, 1.8, -0.90000000000000002,
    0.050000000000000003, -1.3999999999999999, 2.2000000000000002, -0.29999999999999999, -0.75, 0.59999999999999998, 1.1000000000000001, -1.7,
    0.45000000000000001, -0.20000000000000001, 0.90000000000000002, -1.05};

static const xttest_reference_series series_twenty_values_of_both_signs = {.name = "twenty_values_of_both_signs", .prefix = series_twenty_values_of_both_signs_prefix, .prefix_count = 20, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_halves_on_level_edges_prefix[8] = {
    0.0, 1.0, 2.5, 4.0, 3.0, 0.5, 2.0, 1.0};

static const xttest_reference_series series_halves_on_level_edges = {.name = "halves_on_level_edges", .prefix = series_halves_on_level_edges_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_tenths_to_quantise_cycle_cycle[8] = {
    0.34999999999999998, 0.90000000000000002, 0.050000000000000003, 0.59999999999999998, 0.14999999999999999, 0.80000000000000004, 0.45000000000000001, 0.25};

static const xttest_reference_series series_tenths_to_quantise_cycle = {.name = "tenths_to_quantise_cycle", .prefix = NULL, .prefix_count = 0, .cycle = series_tenths_to_quantise_cycle_cycle, .cycle_count = 8, .repeats = 5};

static const double series_eight_levels_below_4_prefix[8] = {
    2.0, 0.0, 3.0, 3.0, 1.0, 3.0, 0.0, 2.0};

static const xttest_reference_series series_eight_levels_below_4 = {.name = "eight_levels_below_4", .prefix = series_eight_levels_below_4_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_levels_below_8_cycle_prefix[1] = {
    2.0};

static const double series_levels_below_8_cycle_cycle[8] = {
    0.0, 3.0, 3.0, 7.0, 1.0, 3.0, 0.0, 5.0};

static const xttest_reference_series series_levels_below_8_cycle = {.name = "levels_below_8_cycle", .prefix = series_levels_below_8_cycle_prefix, .prefix_count = 1, .cycle = series_levels_below_8_cycle_cycle, .cycle_count = 8, .repeats = 125};

static const double series_four_values_from_zero_prefix[4] = {
    0.0, 0.5, 1.8999999999999999, 3.25};

static const xttest_reference_series series_four_values_from_zero = {.name = "four_values_from_zero", .prefix = series_four_values_from_zero_prefix, .prefix_count = 4, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_three_large_values_prefix[3] = {
    3.0000000000000001e+150, 9.9999999999999997e+199, 3.9999999999999999e+107};

static const xttest_reference_series series_three_large_values = {.name = "three_large_values", .prefix = series_three_large_values_prefix, .prefix_count = 3, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_nine_band_energies_two_not_above_0_prefix[9] = {
    0.80000000000000004, 2.5, 0.0, 0.029999999999999999, 14.0, -0.59999999999999998, 1.0, 0.00069999999999999999,
    310.0};

static const xttest_reference_series series_nine_band_energies_two_not_above_0 = {.name = "nine_band_energies_two_not_above_0", .prefix = series_nine_band_energies_two_not_above_0_prefix, .prefix_count = 9, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_twenty_six_band_energies_prefix[26] = {
    1.9999999999999999e-07, 3.0000000000000001e-05, 0.0044999999999999997, 0.12, 3.7000000000000002, 58.0, 900.0, 410.0,
    96.0, 22.5, 7.25, 2.1000000000000001, 0.64000000000000001, 0.19, 0.051999999999999998, 0.017000000000000001,
    0.0061000000000000004, 0.0023, 0.00088000000000000003, 0.00031, 0.00012, 4.6999999999999997e-05, 1.9000000000000001e-05, 7.3000000000000004e-06,
    2.6000000000000001e-06, 9.4e-07};

static const xttest_reference_series series_twenty_six_band_energies = {.name = "twenty_six_band_energies", .prefix = series_twenty_six_band_energies_prefix, .prefix_count = 26, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_forty_eight_hundredths_of_periods_7_3_and_14_6_prefix[48] = {
    0.23000000000000001, 0.96999999999999997, 1.26, 0.96999999999999997, 0.29999999999999999, -0.31, -0.53000000000000003, -0.34000000000000002,
    0.01, 0.14999999999999999, -0.089999999999999997, -0.57999999999999996, -0.94999999999999996, -0.85999999999999999, -0.26000000000000001, 0.56000000000000005,
    1.1599999999999999, 1.21, 0.71999999999999997, 0.029999999999999999, -0.46000000000000002, -0.5, -0.20000000000000001, 0.11,
    0.10000000000000001, -0.27000000000000002, -0.76000000000000001, -0.97999999999999998, -0.67000000000000004, 0.070000000000000007, 0.84999999999999998, 1.25,
    1.0700000000000001, 0.45000000000000001, -0.20999999999999999, -0.53000000000000003, -0.40000000000000002, -0.050000000000000003, 0.14999999999999999, -0.01,
    -0.47999999999999998, -0.90000000000000002, -0.92000000000000004, -0.40999999999999998, 0.40000000000000002, 1.0800000000000001, 1.25, 0.84999999999999998};

static const xttest_reference_series series_forty_eight_hundredths_of_periods_7_3_and_14_6 = {.name = "forty_eight_hundredths_of_periods_7_3_and_14_6", .prefix = series_forty_eight_hundredths_of_periods_7_3_and_14_6_prefix, .prefix_count = 48, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_forty_eight_hundredths_of_periods_9_3_and_18_6_prefix[48] = {
    0.19, 0.88, 1.27, 1.1899999999999999, 0.68999999999999995, -0.029999999999999999, -0.67000000000000004, -0.97999999999999998,
    -0.84999999999999998, -0.37, 0.20999999999999999, 0.63, 0.67000000000000004, 0.32000000000000001, -0.26000000000000001, -0.80000000000000004,
    -1.04, -0.82999999999999996, -0.25, 0.48999999999999999, 1.0900000000000001, 1.3, 1.04, 0.40999999999999998,
    -0.31, -0.83999999999999997, -0.97999999999999998, -0.68999999999999995, -0.13, 0.40999999999999998, 0.68999999999999995, 0.56999999999999995,
    0.10000000000000001, -0.5, -0.93999999999999995, -1.01, -0.64000000000000001, 0.040000000000000001, 0.76000000000000001, 1.23,
    1.25, 0.81999999999999995, 0.12, -0.56000000000000005, -0.94999999999999996, -0.91000000000000003, -0.47999999999999998, 0.10000000000000001};

static const xttest_reference_series series_forty_eight_hundredths_of_periods_9_3_and_18_6 = {.name = "forty_eight_hundredths_of_periods_9_3_and_18_6", .prefix = series_forty_eight_hundredths_of_periods_9_3_and_18_6_prefix, .prefix_count = 48, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_ones_and_zeros_of_period_4_cycle[4] = {
    1.0, 0.0, -1.0, 0.0};

static const xttest_reference_series series_ones_and_zeros_of_period_4 = {.name = "ones_and_zeros_of_period_4", .prefix = NULL, .prefix_count = 0, .cycle = series_ones_and_zeros_of_period_4_cycle, .cycle_count = 4, .repeats = 8};

static const double series_forty_one_tenths_of_period_10_7_prefix[41] = {
    0.10000000000000001, 0.69999999999999996, 0.69999999999999996, 0.80000000000000004, 0.80000000000000004, 0.20000000000000001, -0.5, -0.69999999999999996,
    -0.69999999999999996, -0.90000000000000002, -0.5, 0.29999999999999999, 0.69999999999999996, 0.69999999999999996, 0.80000000000000004, 0.69999999999999996,
    -0.10000000000000001, -0.59999999999999998, -0.69999999999999996, -0.80000000000000004, -0.80000000000000004, -0.29999999999999999, 0.5, 0.69999999999999996,
    0.69999999999999996, 0.90000000000000002, 0.5, -0.29999999999999999, -0.69999999999999996, -0.69999999999999996, -0.80000000000000004, -0.69999999999999996,
    0.0, 0.59999999999999998, 0.69999999999999996, 0.80000000000000004, 0.90000000000000002, 0.29999999999999999, -0.5, -0.69999999999999996,
    -0.69999999999999996};

static const xttest_reference_series series_forty_one_tenths_of_period_10_7 = {.name = "forty_one_tenths_of_period_10_7", .prefix = series_forty_one_tenths_of_period_10_7_prefix, .prefix_count = 41, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_quarters_of_both_signs_prefix[9] = {
    1.0, 3.0, -2.0, 0.0, 4.5, 2.0, -1.0, 0.5,
    6.0};

static const xttest_reference_series series_quarters_of_both_signs = {.name = "quarters_of_both_signs", .prefix = series_quarters_of_both_signs_prefix, .prefix_count = 9, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_tenths_cycle_of_40_cycle[8] = {
    0.29999999999999999, 0.80000000000000004, 0.10000000000000001, 0.5, 0.94999999999999996, 0.20000000000000001, 0.59999999999999998, 0.050000000000000003};

static const xttest_reference_series series_tenths_cycle_of_40 = {.name = "tenths_cycle_of_40", .prefix = NULL, .prefix_count = 0, .cycle = series_tenths_cycle_of_40_cycle, .cycle_count = 8, .repeats = 5};

static const double series_tenths_cycle_of_1000_cycle[8] = {
    0.40000000000000002, 0.90000000000000002, 0.050000000000000003, 0.29999999999999999, 0.69999999999999996, 0.20000000000000001, 0.59999999999999998, 0.10000000000000001};

static const xttest_reference_series series_tenths_cycle_of_1000 = {.name = "tenths_cycle_of_1000", .prefix = NULL, .prefix_count = 0, .cycle = series_tenths_cycle_of_1000_cycle, .cycle_count = 8, .repeats = 125};

static const double series_two_series_of_4_prefix[8] = {
    1.0, 3.5, -0.5, 2.0, 0.25, -1.0, 2.75, 1.0};

static const xttest_reference_series series_two_series_of_4 = {.name = "two_series_of_4", .prefix = series_two_series_of_4_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_three_series_of_325_cycle_prefix[7] = {
    0.14999999999999999, 0.90000000000000002, 0.29999999999999999, 0.050000000000000003, 0.75, 0.45000000000000001, 0.20000000000000001};

static const double series_three_series_of_325_cycle_cycle[8] = {
    0.59999999999999998, 0.14999999999999999, 0.90000000000000002, 0.29999999999999999, 0.050000000000000003, 0.75, 0.45000000000000001, 0.20000000000000001};

static const xttest_reference_series series_three_series_of_325_cycle = {.name = "three_series_of_325_cycle", .prefix = series_three_series_of_325_cycle_prefix, .prefix_count = 7, .cycle = series_three_series_of_325_cycle_cycle, .cycle_count = 8, .repeats = 121};

static const double series_correlations_of_3_series_prefix[9] = {
    1.0, 0.5, -0.25, 0.5, 1.0, 0.75, -0.25, 0.75,
    1.0};

static const xttest_reference_series series_correlations_of_3_series = {.name = "correlations_of_3_series", .prefix = series_correlations_of_3_series_prefix, .prefix_count = 9, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_matrix_of_32_rows_of_both_signs_cycle[8] = {
    1.0, 0.40000000000000002, -0.29999999999999999, 0.80000000000000004, -0.59999999999999998, 0.10000000000000001, 0.90000000000000002, -0.20000000000000001};

static const xttest_reference_series series_matrix_of_32_rows_of_both_signs = {.name = "matrix_of_32_rows_of_both_signs", .prefix = NULL, .prefix_count = 0, .cycle = series_matrix_of_32_rows_of_both_signs_cycle, .cycle_count = 8, .repeats = 128};

static const double series_covariances_of_3_series_prefix[9] = {
    4.0, 2.0, -1.5, 9.0, 1.0, 0.75, 9.0, 9.0,
    2.25};

static const xttest_reference_series series_covariances_of_3_series = {.name = "covariances_of_3_series", .prefix = series_covariances_of_3_series_prefix, .prefix_count = 9, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_covariances_of_6_series_prefix[36] = {
    1.3, 0.10000000000000001, -0.29999999999999999, 0.20000000000000001, -0.20000000000000001, 0.29999999999999999, 0.050000000000000003, 0.80000000000000004,
    0.0, -0.40000000000000002, 0.10000000000000001, -0.29999999999999999, 0.10000000000000001, 0.14999999999999999, 2.1000000000000001, -0.10000000000000001,
    0.40000000000000002, 0.0, 0.14999999999999999, 0.20000000000000001, 0.25, 0.55000000000000004, -0.20000000000000001, 0.29999999999999999,
    0.20000000000000001, 0.25, 0.29999999999999999, 0.34999999999999998, 1.7, -0.29999999999999999, 0.25, 0.29999999999999999,
    0.34999999999999998, 0.40000000000000002, 0.45000000000000001, 0.94999999999999996};

static const xttest_reference_series series_covariances_of_6_series = {.name = "covariances_of_6_series", .prefix = series_covariances_of_6_series_prefix, .prefix_count = 36, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_squares_that_sum_to_25_prefix[5] = {
    2.0, -1.0, 0.0, 4.0, -2.0};

static const xttest_reference_series series_squares_that_sum_to_25 = {.name = "squares_that_sum_to_25", .prefix = series_squares_that_sum_to_25_prefix, .prefix_count = 5, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_squares_above_zero_that_sum_to_25_prefix[7] = {
    1.5, -2.0, 0.0, 4.5, -0.5, 1.5, 0.5};

static const xttest_reference_series series_squares_above_zero_that_sum_to_25 = {.name = "squares_above_zero_that_sum_to_25", .prefix = series_squares_above_zero_that_sum_to_25_prefix, .prefix_count = 7, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_tenths_of_both_signs_for_the_norm_cycle[8] = {
    0.40000000000000002, -0.90000000000000002, 0.050000000000000003, -0.29999999999999999, 0.69999999999999996, -0.20000000000000001, 0.59999999999999998, -0.10000000000000001};

static const xttest_reference_series series_tenths_of_both_signs_for_the_norm = {.name = "tenths_of_both_signs_for_the_norm", .prefix = NULL, .prefix_count = 0, .cycle = series_tenths_of_both_signs_for_the_norm_cycle, .cycle_count = 8, .repeats = 125};

static const double series_frames_whose_differences_have_squares_that_sum_to_25_prefix[10] = {
    3.0, 0.5, 1.0, 4.5, -1.0, 1.0, 1.5, 1.0,
    0.5, 1.0};

static const xttest_reference_series series_frames_whose_differences_have_squares_that_sum_to_25 = {.name = "frames_whose_differences_have_squares_that_sum_to_25", .prefix = series_frames_whose_differences_have_squares_that_sum_to_25_prefix, .prefix_count = 10, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_two_frames_of_500_tenths_cycle[8] = {
    0.69999999999999996, 0.20000000000000001, 0.90000000000000002, 0.050000000000000003, 0.40000000000000002, 0.59999999999999998, 0.10000000000000001, 0.29999999999999999};

static const xttest_reference_series series_two_frames_of_500_tenths = {.name = "two_frames_of_500_tenths", .prefix = NULL, .prefix_count = 0, .cycle = series_two_frames_of_500_tenths_cycle, .cycle_count = 8, .repeats = 125};

static const double series_grid_of_4_rows_of_6_prefix[24] = {
    2.5, 2.0, 0.5, 2.25, 2.5, 2.25, 1.25, 0.5,
    1.0, 2.25, 3.75, 1.25, 0.25, 0.5, 3.0, 0.25,
    1.75, 2.75, 2.0, 3.5, 3.25, 1.0, 0.25, 0.25};

static const xttest_reference_series series_grid_of_4_rows_of_6 = {.name = "grid_of_4_rows_of_6", .prefix = series_grid_of_4_rows_of_6_prefix, .prefix_count = 24, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_grid_of_30_rows_of_32_cycle_prefix[3] = {
    0.34999999999999998, 0.59999999999999998, 0.14999999999999999};

static const double series_grid_of_30_rows_of_32_cycle_cycle[11] = {
    0.29999999999999999, 0.80000000000000004, 0.10000000000000001, 0.5, 0.94999999999999996, 0.20000000000000001, 0.59999999999999998, 0.050000000000000003,
    0.69999999999999996, 0.40000000000000002, 0.84999999999999998};

static const xttest_reference_series series_grid_of_30_rows_of_32_cycle = {.name = "grid_of_30_rows_of_32_cycle", .prefix = series_grid_of_30_rows_of_32_cycle_prefix, .prefix_count = 3, .cycle = series_grid_of_30_rows_of_32_cycle_cycle, .cycle_count = 11, .repeats = 87};

static const double series_twelve_coefficients_with_peaks_prefix[12] = {
    5.0, 2.0, 4.0, 2.0, 0.5, 1.0, 0.5, 0.75,
    0.5, 1.0, 4.0, 3.0};

static const xttest_reference_series series_twelve_coefficients_with_peaks = {.name = "twelve_coefficients_with_peaks", .prefix = series_twelve_coefficients_with_peaks_prefix, .prefix_count = 12, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_forty_coefficients_cycle_cycle[8] = {
    0.29999999999999999, 0.80000000000000004, 0.10000000000000001, 0.5, 0.94999999999999996, 0.20000000000000001, 0.59999999999999998, 0.050000000000000003};

static const xttest_reference_series series_forty_coefficients_cycle = {.name = "forty_coefficients_cycle", .prefix = NULL, .prefix_count = 0, .cycle = series_forty_coefficients_cycle_cycle, .cycle_count = 8, .repeats = 5};

static const double series_sixteen_whole_numbers_of_period_5_prefix[16] = {
    6.0, -5.0, -10.0, -4.0, 2.0, 6.0, -5.0, -9.0,
    -4.0, 2.0, 5.0, -5.0, -9.0, -4.0, 2.0, 6.0};

static const xttest_reference_series series_sixteen_whole_numbers_of_period_5 = {.name = "sixteen_whole_numbers_of_period_5", .prefix = series_sixteen_whole_numbers_of_period_5_prefix, .prefix_count = 16, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_tenths_of_period_11_cycle_prefix[10] = {
    0.29999999999999999, -0.20000000000000001, 0.5, 0.10000000000000001, 0.69999999999999996, -0.40000000000000002, 0.20000000000000001, 0.59999999999999998,
    -0.10000000000000001, 0.40000000000000002};

static const double series_tenths_of_period_11_cycle_cycle[11] = {
    0.10000000000000001, 0.55000000000000004, 0.90000000000000002, 0.65000000000000002, 0.29999999999999999, -0.20000000000000001, -0.69999999999999996, -0.94999999999999996,
    -0.59999999999999998, -0.25, 0.050000000000000003};

static const xttest_reference_series series_tenths_of_period_11_cycle = {.name = "tenths_of_period_11_cycle", .prefix = series_tenths_of_period_11_cycle_prefix, .prefix_count = 10, .cycle = series_tenths_of_period_11_cycle_cycle, .cycle_count = 11, .repeats = 90};

static const double series_four_lags_in_binary_prefix[4] = {
    4.0, 2.0, 2.5, 1.0625};

static const xttest_reference_series series_four_lags_in_binary = {.name = "four_lags_in_binary", .prefix = series_four_lags_in_binary_prefix, .prefix_count = 4, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_eight_lags_in_decimal_prefix[8] = {
    1.0, 0.45000000000000001, 0.29999999999999999, -0.10000000000000001, 0.14999999999999999, -0.20000000000000001, 0.050000000000000003, 0.10000000000000001};

static const xttest_reference_series series_eight_lags_in_decimal = {.name = "eight_lags_in_decimal", .prefix = series_eight_lags_in_decimal_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_predictor_of_3_in_binary_prefix[4] = {
    3.0, -1.5, 0.5, 0.25};

static const xttest_reference_series series_predictor_of_3_in_binary = {.name = "predictor_of_3_in_binary", .prefix = series_predictor_of_3_in_binary_prefix, .prefix_count = 4, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_predictor_of_7_in_decimal_prefix[8] = {
    1.0, -0.90000000000000002, 0.64000000000000001, -0.31, 0.22, -0.12, 0.050000000000000003, 0.02};

static const xttest_reference_series series_predictor_of_7_in_decimal = {.name = "predictor_of_7_in_decimal", .prefix = series_predictor_of_7_in_decimal_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_quarters_to_smooth_prefix[9] = {
    2.0, -1.0, 0.0, 3.5, 1.0, -2.5, 4.0, 0.5,
    1.5};

static const xttest_reference_series series_quarters_to_smooth = {.name = "quarters_to_smooth", .prefix = series_quarters_to_smooth_prefix, .prefix_count = 9, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_tenths_to_smooth_cycle_cycle[8] = {
    0.59999999999999998, 0.10000000000000001, 0.90000000000000002, 0.29999999999999999, 0.050000000000000003, 0.69999999999999996, 0.20000000000000001, 0.80000000000000004};

static const xttest_reference_series series_tenths_to_smooth_cycle = {.name = "tenths_to_smooth_cycle", .prefix = NULL, .prefix_count = 0, .cycle = series_tenths_to_smooth_cycle_cycle, .cycle_count = 8, .repeats = 5};

static const double series_five_partials_among_eight_elements_prefix[16] = {
    0.0, 0.80000000000000004, 2.8999999999999999, 9.0, 1.7, 0.0, 4.5999999999999996, 3.5,
    -1.0, 110.0, 220.0, -1.0, 330.0, -1.0, 440.0, 550.0};

static const xttest_reference_series series_five_partials_among_eight_elements = {.name = "five_partials_among_eight_elements", .prefix = series_five_partials_among_eight_elements_prefix, .prefix_count = 16, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_six_partials_two_at_the_floor_prefix[12] = {
    0.5, 0.0, 1.2, 0.69999999999999996, 1.0000000000000001e-17, 0.90000000000000002, 100.0, 200.0,
    300.0, 400.0, 500.0, 600.0};

static const xttest_reference_series series_six_partials_two_at_the_floor = {.name = "six_partials_two_at_the_floor", .prefix = series_six_partials_two_at_the_floor_prefix, .prefix_count = 12, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_sixteen_partials_prefix[32] = {
    1.3999999999999999, 0.29999999999999999, 2.2000000000000002, 0.65000000000000002, 0.90000000000000002, 1.8, 0.25, 3.1000000000000001,
    0.69999999999999996, 1.1499999999999999, 0.90000000000000002, 1.8, 0.25, 3.1000000000000001, 0.69999999999999996, 1.1499999999999999,
    100.0, 200.0, 300.0, 400.0, 500.0, 600.0, 700.0, 800.0,
    900.0, 1000.0, 1100.0, 1200.0, 1300.0, 1400.0, 1500.0, 1600.0};

static const xttest_reference_series series_sixteen_partials = {.name = "sixteen_partials", .prefix = series_sixteen_partials_prefix, .prefix_count = 32, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_four_complex_bins_prefix[8] = {
    3.0, -1.5, 0.0, 0.25, -2.0, 0.5, 0.0, 1.75};

static const xttest_reference_series series_four_complex_bins = {.name = "four_complex_bins", .prefix = series_four_complex_bins_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_twenty_complex_bins_cycle_cycle[8] = {
    0.59999999999999998, -0.10000000000000001, 0.90000000000000002, -0.29999999999999999, 0.050000000000000003, -0.69999999999999996, 0.20000000000000001, -0.80000000000000004};

static const xttest_reference_series series_twenty_complex_bins_cycle = {.name = "twenty_complex_bins_cycle", .prefix = NULL, .prefix_count = 0, .cycle = series_twenty_complex_bins_cycle_cycle, .cycle_count = 8, .repeats = 5};

static const double series_nine_complex_bins_every_quadrant_prefix[18] = {
    0.59999999999999998, -1.5, -0.80000000000000004, 0.25, 0.0, 0.0, -2.5, 0.0,
    1.25, 0.45000000000000001, 0.5, -1.2, -1.75, 1.1000000000000001, -0.29999999999999999, 0.0,
    0.0, 0.0};

static const xttest_reference_series series_nine_complex_bins_every_quadrant = {.name = "nine_complex_bins_every_quadrant", .prefix = series_nine_complex_bins_every_quadrant_prefix, .prefix_count = 18, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_six_complex_bins_two_below_the_floor_prefix[12] = {
    0.59999999999999998, 0.0, 1.5, -0.20000000000000001, 1.0000000000000001e-17, 2.3999999999999999, 0.80000000000000004, 0.0,
    -0.69999999999999996, 0.050000000000000003, 0.0, 1.0};

static const xttest_reference_series series_six_complex_bins_two_below_the_floor = {.name = "six_complex_bins_two_below_the_floor", .prefix = series_six_complex_bins_two_below_the_floor_prefix, .prefix_count = 12, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_eight_complex_bins_cycle_cycle[4] = {
    0.90000000000000002, -0.34999999999999998, 0.050000000000000003, 1.7};

static const xttest_reference_series series_eight_complex_bins_cycle = {.name = "eight_complex_bins_cycle", .prefix = NULL, .prefix_count = 0, .cycle = series_eight_complex_bins_cycle_cycle, .cycle_count = 4, .repeats = 4};

static const double series_uneven_spectrum_with_a_zero_prefix[14] = {
    4.0, 2.0, 0.0, 1.0, 0.5, 0.25, 0.25, 100.0,
    250.0, 300.0, 450.0, 800.0, 1600.0, 3200.0};

static const xttest_reference_series series_uneven_spectrum_with_a_zero = {.name = "uneven_spectrum_with_a_zero", .prefix = series_uneven_spectrum_with_a_zero_prefix, .prefix_count = 14, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_decaying_spectrum_128_bins_prefix[256] = {
    1.0, 0.5, 0.33329999999999999, 0.25, 0.20000000000000001, 0.1666, 0.14280000000000001, 0.125,
    0.1111, 0.10000000000000001, 0.090899999999999995, 0.083299999999999999, 0.076899999999999996, 0.071400000000000005, 0.066600000000000006, 0.0625,
    0.058799999999999998, 0.055500000000000001, 0.052600000000000001, 0.050000000000000003, 0.047600000000000003, 0.045400000000000003, 0.043400000000000001, 0.041599999999999998,
    0.040000000000000001, 0.038399999999999997, 0.036999999999999998, 0.035700000000000003, 0.0344, 0.033300000000000003, 0.032199999999999999, 0.031199999999999999,
    0.030300000000000001, 0.029399999999999999, 0.028500000000000001, 0.027699999999999999, 0.027, 0.0263, 0.025600000000000001, 0.025000000000000001,
    0.024299999999999999, 0.023800000000000002, 0.023199999999999998, 0.022700000000000001, 0.022200000000000001, 0.021700000000000001, 0.0212, 0.020799999999999999,
    0.020400000000000001, 0.02, 0.019599999999999999, 0.019199999999999998, 0.018800000000000001, 0.018499999999999999, 0.018100000000000002, 0.0178,
    0.017500000000000002, 0.0172, 0.016899999999999998, 0.0166, 0.016299999999999999, 0.0161, 0.015800000000000002, 0.015599999999999999,
    0.015299999999999999, 0.015100000000000001, 0.0149, 0.0147, 0.0144, 0.014200000000000001, 0.014, 0.0138,
    0.013599999999999999, 0.0135, 0.013299999999999999, 0.013100000000000001, 0.0129, 0.012800000000000001, 0.0126, 0.012500000000000001,
    0.0123, 0.0121, 0.012, 0.011900000000000001, 0.0117, 0.011599999999999999, 0.0114, 0.011299999999999999,
    0.0112, 0.0111, 0.0109, 0.010800000000000001, 0.010699999999999999, 0.0106, 0.010500000000000001, 0.0104,
    0.0103, 0.010200000000000001, 0.0101, 0.01, 0.0099000000000000008, 0.0097999999999999997, 0.0097000000000000003, 0.0095999999999999992,
    0.0094999999999999998, 0.0094000000000000004, 0.0092999999999999992, 0.0091999999999999998, 0.0091000000000000004, 0.0089999999999999993, 0.0089999999999999993, 0.0088999999999999999,
    0.0088000000000000005, 0.0086999999999999994, 0.0086, 0.0086, 0.0085000000000000006, 0.0083999999999999995, 0.0083999999999999995, 0.0083000000000000001,
    0.0082000000000000007, 0.0080999999999999996, 0.0080999999999999996, 0.0080000000000000002, 0.0080000000000000002, 0.0079000000000000008, 0.0077999999999999996, 0.0077999999999999996,
    0.0, 172.265625, 344.53125, 516.796875, 689.0625, 861.328125, 1033.59375, 1205.859375,
    1378.125, 1550.390625, 1722.65625, 1894.921875, 2067.1875, 2239.453125, 2411.71875, 2583.984375,
    2756.25, 2928.515625, 3100.78125, 3273.046875, 3445.3125, 3617.578125, 3789.84375, 3962.109375,
    4134.375, 4306.640625, 4478.90625, 4651.171875, 4823.4375, 4995.703125, 5167.96875, 5340.234375,
    5512.5, 5684.765625, 5857.03125, 6029.296875, 6201.5625, 6373.828125, 6546.09375, 6718.359375,
    6890.625, 7062.890625, 7235.15625, 7407.421875, 7579.6875, 7751.953125, 7924.21875, 8096.484375,
    8268.75, 8441.015625, 8613.28125, 8785.546875, 8957.8125, 9130.078125, 9302.34375, 9474.609375,
    9646.875, 9819.140625, 9991.40625, 10163.671875, 10335.9375, 10508.203125, 10680.46875, 10852.734375,
    11025.0, 11197.265625, 11369.53125, 11541.796875, 11714.0625, 11886.328125, 12058.59375, 12230.859375,
    12403.125, 12575.390625, 12747.65625, 12919.921875, 13092.1875, 13264.453125, 13436.71875, 13608.984375,
    13781.25, 13953.515625, 14125.78125, 14298.046875, 14470.3125, 14642.578125, 14814.84375, 14987.109375,
    15159.375, 15331.640625, 15503.90625, 15676.171875, 15848.4375, 16020.703125, 16192.96875, 16365.234375,
    16537.5, 16709.765625, 16882.03125, 17054.296875, 17226.5625, 17398.828125, 17571.09375, 17743.359375,
    17915.625, 18087.890625, 18260.15625, 18432.421875, 18604.6875, 18776.953125, 18949.21875, 19121.484375,
    19293.75, 19466.015625, 19638.28125, 19810.546875, 19982.8125, 20155.078125, 20327.34375, 20499.609375,
    20671.875, 20844.140625, 21016.40625, 21188.671875, 21360.9375, 21533.203125, 21705.46875, 21877.734375};

static const xttest_reference_series series_decaying_spectrum_128_bins = {.name = "decaying_spectrum_128_bins", .prefix = series_decaying_spectrum_128_bins_prefix, .prefix_count = 256, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_spectrum_512_bins_seed_4_prefix[1024] = {
    4.5800000000000001, 7.3200000000000003, 7.7699999999999996, 3.2799999999999998, 0.31, 3.2000000000000002, 9.7799999999999994, 1.9399999999999999,
    9.0999999999999996, 4.54, 0.83999999999999997, 0.47999999999999998, 9.8800000000000008, 9.7599999999999998, 2.3500000000000001, 4.0700000000000003,
    1.5900000000000001, 3.6499999999999999, 8.5099999999999998, 5.8200000000000003, 4.1299999999999999, 6.71, 5.8799999999999999, 9.1799999999999997,
    0.94999999999999996, 7.9299999999999997, 8.2899999999999991, 9.1500000000000004, 6.3200000000000003, 7.46, 2.5800000000000001, 4.0099999999999998,
    3.0299999999999998, 6.5199999999999996, 1.3600000000000001, 8.1300000000000008, 1.21, 0.98999999999999999, 5.4800000000000004, 8.4299999999999997,
    6.5800000000000001, 4.1799999999999997, 3.1899999999999999, 0.59999999999999998, 7.8700000000000001, 4.7400000000000002, 3.7200000000000002, 7.4000000000000004,
    8.8100000000000005, 6.6600000000000001, 4.3700000000000001, 1.78, 6.4900000000000002, 1.1399999999999999, 0.20000000000000001, 5.2000000000000002,
    2.0699999999999998, 2.6499999999999999, 7.29, 9.1600000000000001, 0.98999999999999999, 0.78000000000000003, 9.1500000000000004, 6.4000000000000004,
    5.4400000000000004, 7.2999999999999998, 4.6699999999999999, 6.1799999999999997, 5.0, 8.1300000000000008, 8.6899999999999995, 2.5899999999999999,
    8.3300000000000001, 8.0199999999999996, 0.029999999999999999, 6.2400000000000002, 4.5599999999999996, 9.4700000000000006, 8.3800000000000008, 3.3300000000000001,
    7.71, 0.76000000000000001, 0.12, 9.9800000000000004, 0.37, 9.9000000000000004, 6.79, 3.75,
    9.6099999999999994, 4.5300000000000002, 1.3400000000000001, 7.9500000000000002, 7.7000000000000002, 8.3499999999999996, 7.9000000000000004, 1.74,
    7.9000000000000004, 0.17000000000000001, 4.3700000000000001, 9.7599999999999998, 5.2400000000000002, 0.5, 4.6200000000000001, 5.0800000000000001,
    3.2000000000000002, 7.46, 2.4300000000000002, 8.1600000000000001, 4.1399999999999997, 5.6500000000000004, 5.7000000000000002, 1.0600000000000001,
    7.4100000000000001, 9.8200000000000003, 3.0899999999999999, 3.79, 3.6400000000000001, 5.1399999999999997, 6.5800000000000001, 6.3099999999999996,
    5.1799999999999997, 2.8799999999999999, 2.5800000000000001, 3.8599999999999999, 9.7400000000000002, 0.19, 3.7799999999999998, 5.2300000000000004,
    8.3000000000000007, 2.6899999999999999, 7.2199999999999998, 5.3499999999999996, 8.3800000000000008, 5.7000000000000002, 7.5599999999999996, 5.5,
    7.1100000000000003, 4.4900000000000002, 3.0, 8.2699999999999996, 2.6699999999999999, 6.96, 1.1899999999999999, 3.8599999999999999,
    4.6200000000000001, 8.1099999999999994, 1.52, 4.8399999999999999, 9.5899999999999999, 0.48999999999999999, 3.0499999999999998, 3.4199999999999999,
    8.9299999999999997, 8.5700000000000003, 6.5999999999999996, 9.8000000000000007, 9.7300000000000004, 6.04, 8.6500000000000004, 8.5899999999999999,
    8.3100000000000005, 0.12, 8.9700000000000006, 7.3600000000000003, 7.5499999999999998, 0.48999999999999999, 2.5099999999999998, 0.46000000000000002,
    0.67000000000000004, 3.5800000000000001, 9.7300000000000004, 0.98999999999999999, 6.04, 0.69999999999999996, 0.17000000000000001, 1.8,
    2.8999999999999999, 9.5399999999999991, 3.8100000000000001, 7.8300000000000001, 7.9299999999999997, 7.1699999999999999, 4.0199999999999996, 5.8399999999999999,
    5.1600000000000001, 7.3300000000000001, 0.11, 1.51, 7.25, 6.9199999999999999, 2.4399999999999999, 8.8599999999999994,
    1.1599999999999999, 5.9199999999999999, 3.5299999999999998, 2.1499999999999999, 4.25, 0.17000000000000001, 4.1799999999999997, 2.48,
    3.6000000000000001, 1.4199999999999999, 7.3700000000000001, 2.0800000000000001, 3.5800000000000001, 8.3499999999999996, 5.04, 3.79,
    2.5699999999999998, 9.4100000000000001, 2.75, 6.6100000000000003, 4.79, 2.1299999999999999, 0.93000000000000005, 6.2199999999999998,
    0.39000000000000001, 6.1500000000000004, 1.8200000000000001, 0.93000000000000005, 0.73999999999999999, 0.85999999999999999, 6.6600000000000001, 0.45000000000000001,
    3.48, 4.1699999999999999, 5.1399999999999997, 1.72, 3.3799999999999999, 9.8399999999999999, 8.2200000000000006, 4.1699999999999999,
    1.1899999999999999, 0.29999999999999999, 4.4000000000000004, 1.6599999999999999, 4.3600000000000003, 0.14999999999999999, 2.9399999999999999, 2.3300000000000001,
    9.1899999999999995, 3.6299999999999999, 3.1600000000000001, 6.4100000000000001, 8.7300000000000004, 9.0700000000000003, 0.62, 9.4100000000000001,
    3.8199999999999998, 3.8999999999999999, 1.97, 0.10000000000000001, 0.44, 3.21, 2.0099999999999998, 2.8599999999999999,
    4.0, 0.81000000000000005, 5.2699999999999996, 8.5399999999999991, 0.41999999999999998, 3.1800000000000002, 2.7599999999999998, 6.1200000000000001,
    2.1400000000000001, 0.73999999999999999, 5.6399999999999997, 6.7000000000000002, 2.5600000000000001, 3.0899999999999999, 2.5299999999999998, 9.0399999999999991,
    3.71, 3.6499999999999999, 5.2999999999999998, 1.49, 3.5499999999999998, 7.4000000000000004, 4.3099999999999996, 6.46,
    5.2300000000000004, 4.9299999999999997, 2.5899999999999999, 2.1000000000000001, 8.2599999999999998, 5.2000000000000002, 8.3399999999999999, 4.9699999999999998,
    7.71, 2.5800000000000001, 5.5599999999999996, 0.48999999999999999, 4.0, 6.9000000000000004, 4.0499999999999998, 6.7300000000000004,
    4.1699999999999999, 4.25, 3.1400000000000001, 2.6200000000000001, 7.8499999999999996, 4.21, 1.55, 1.0700000000000001,
    3.6400000000000001, 5.4900000000000002, 2.6899999999999999, 8.8000000000000007, 4.4900000000000002, 4.5099999999999998, 9.1699999999999999, 0.38,
    2.3700000000000001, 8.1400000000000006, 9.5099999999999998, 3.3300000000000001, 1.28, 3.7999999999999998, 4.8300000000000001, 1.22,
    1.3500000000000001, 0.25, 9.8499999999999996, 9.4700000000000006, 3.9199999999999999, 8.0800000000000001, 6.2800000000000002, 8.6099999999999994,
    0.44, 9.3599999999999994, 2.0800000000000001, 4.4699999999999998, 8.5399999999999991, 7.7999999999999998, 1.02, 5.8799999999999999,
    2.8399999999999999, 6.7800000000000002, 9.0999999999999996, 5.5999999999999996, 0.75, 3.6899999999999999, 9.9100000000000001, 1.3,
    7.8899999999999997, 4.0099999999999998, 6.5999999999999996, 5.2999999999999998, 7.5199999999999996, 1.8799999999999999, 7.1200000000000001, 6.3700000000000001,
    4.2699999999999996, 6.7999999999999998, 0.47999999999999998, 7.5899999999999999, 0.94999999999999996, 5.6799999999999997, 3.04, 8.3800000000000008,
    9.0299999999999994, 1.9399999999999999, 3.77, 5.0199999999999996, 7.3799999999999999, 9.8399999999999999, 7.4000000000000004, 6.3399999999999999,
    6.0899999999999999, 8.3000000000000007, 8.4399999999999995, 2.2000000000000002, 5.3499999999999996, 3.0, 0.98999999999999999, 3.9399999999999999,
    5.3300000000000001, 8.4600000000000009, 3.6099999999999999, 4.1399999999999997, 5.9699999999999998, 9.8900000000000006, 0.13, 2.1800000000000002,
    8.5800000000000001, 1.75, 7.9000000000000004, 1.1899999999999999, 4.2300000000000004, 9.4800000000000004, 7.1799999999999997, 5.7300000000000004,
    7.4400000000000004, 5.5099999999999998, 4.4500000000000002, 0.58999999999999997, 4.1200000000000001, 2.73, 0.90000000000000002, 7.9000000000000004,
    4.9400000000000004, 4.8700000000000001, 9.8000000000000007, 1.3400000000000001, 2.5099999999999998, 9.6699999999999999, 5.0300000000000002, 2.3399999999999999,
    3.79, 5.0, 1.4099999999999999, 2.6200000000000001, 7.0800000000000001, 8.3499999999999996, 6.8700000000000001, 3.0499999999999998,
    3.1299999999999999, 9.1400000000000006, 7.9800000000000004, 6.4699999999999998, 1.1799999999999999, 6.5899999999999999, 5.8399999999999999, 2.3799999999999999,
    5.2199999999999998, 7.7800000000000002, 6.3499999999999996, 4.6200000000000001, 3.8999999999999999, 0.01, 5.8499999999999996, 6.4900000000000002,
    3.0600000000000001, 5.1500000000000004, 1.3400000000000001, 1.21, 2.8300000000000001, 0.089999999999999997, 8.1600000000000001, 4.96,
    3.3900000000000001, 5.1900000000000004, 1.6000000000000001, 1.78, 5.8600000000000003, 5.1699999999999999, 7.8600000000000003, 7.4299999999999997,
    8.1099999999999994, 0.01, 6.9299999999999997, 9.2799999999999994, 6.0899999999999999, 9.4100000000000001, 8.6799999999999997, 2.77,
    0.51000000000000001, 6.5700000000000003, 6.5199999999999996, 5.1100000000000003, 6.6799999999999997, 3.5299999999999998, 8.5500000000000007, 8.5099999999999998,
    1.6599999999999999, 0.95999999999999996, 7.9299999999999997, 1.9399999999999999, 8.6999999999999993, 7.0599999999999996, 0.63, 7.3300000000000001,
    6.0999999999999996, 2.9100000000000001, 2.5099999999999998, 8.4299999999999997, 6.6200000000000001, 2.71, 9.8900000000000006, 7.2400000000000002,
    0.40000000000000002, 8.6400000000000006, 2.0899999999999999, 7.0099999999999998, 6.0199999999999996, 8.9900000000000002, 0.34999999999999998, 6.0099999999999998,
    9.5899999999999999, 1.4299999999999999, 9.4100000000000001, 3.6899999999999999, 0.85999999999999999, 4.3300000000000001, 8.3100000000000005, 3.1099999999999999,
    0.01, 3.8900000000000001, 1.1699999999999999, 3.5600000000000001, 4.8700000000000001, 4.5999999999999996, 8.9299999999999997, 0.46000000000000002,
    1.03, 8.6999999999999993, 9.0299999999999994, 9.8200000000000003, 6.46, 6.3300000000000001, 9.7400000000000002, 0.27000000000000002,
    0.0, 43.06640625, 86.1328125, 129.19921875, 172.265625, 215.33203125, 258.3984375, 301.46484375,
    344.53125, 387.59765625, 430.6640625, 473.73046875, 516.796875, 559.86328125, 602.9296875, 645.99609375,
    689.0625, 732.12890625, 775.1953125, 818.26171875, 861.328125, 904.39453125, 947.4609375, 990.52734375,
    1033.59375, 1076.66015625, 1119.7265625, 1162.79296875, 1205.859375, 1248.92578125, 1291.9921875, 1335.05859375,
    1378.125, 1421.19140625, 1464.2578125, 1507.32421875, 1550.390625, 1593.45703125, 1636.5234375, 1679.58984375,
    1722.65625, 1765.72265625, 1808.7890625, 1851.85546875, 1894.921875, 1937.98828125, 1981.0546875, 2024.12109375,
    2067.1875, 2110.25390625, 2153.3203125, 2196.38671875, 2239.453125, 2282.51953125, 2325.5859375, 2368.65234375,
    2411.71875, 2454.78515625, 2497.8515625, 2540.91796875, 2583.984375, 2627.05078125, 2670.1171875, 2713.18359375,
    2756.25, 2799.31640625, 2842.3828125, 2885.44921875, 2928.515625, 2971.58203125, 3014.6484375, 3057.71484375,
    3100.78125, 3143.84765625, 3186.9140625, 3229.98046875, 3273.046875, 3316.11328125, 3359.1796875, 3402.24609375,
    3445.3125, 3488.37890625, 3531.4453125, 3574.51171875, 3617.578125, 3660.64453125, 3703.7109375, 3746.77734375,
    3789.84375, 3832.91015625, 3875.9765625, 3919.04296875, 3962.109375, 4005.17578125, 4048.2421875, 4091.30859375,
    4134.375, 4177.44140625, 4220.5078125, 4263.57421875, 4306.640625, 4349.70703125, 4392.7734375, 4435.83984375,
    4478.90625, 4521.97265625, 4565.0390625, 4608.10546875, 4651.171875, 4694.23828125, 4737.3046875, 4780.37109375,
    4823.4375, 4866.50390625, 4909.5703125, 4952.63671875, 4995.703125, 5038.76953125, 5081.8359375, 5124.90234375,
    5167.96875, 5211.03515625, 5254.1015625, 5297.16796875, 5340.234375, 5383.30078125, 5426.3671875, 5469.43359375,
    5512.5, 5555.56640625, 5598.6328125, 5641.69921875, 5684.765625, 5727.83203125, 5770.8984375, 5813.96484375,
    5857.03125, 5900.09765625, 5943.1640625, 5986.23046875, 6029.296875, 6072.36328125, 6115.4296875, 6158.49609375,
    6201.5625, 6244.62890625, 6287.6953125, 6330.76171875, 6373.828125, 6416.89453125, 6459.9609375, 6503.02734375,
    6546.09375, 6589.16015625, 6632.2265625, 6675.29296875, 6718.359375, 6761.42578125, 6804.4921875, 6847.55859375,
    6890.625, 6933.69140625, 6976.7578125, 7019.82421875, 7062.890625, 7105.95703125, 7149.0234375, 7192.08984375,
    7235.15625, 7278.22265625, 7321.2890625, 7364.35546875, 7407.421875, 7450.48828125, 7493.5546875, 7536.62109375,
    7579.6875, 7622.75390625, 7665.8203125, 7708.88671875, 7751.953125, 7795.01953125, 7838.0859375, 7881.15234375,
    7924.21875, 7967.28515625, 8010.3515625, 8053.41796875, 8096.484375, 8139.55078125, 8182.6171875, 8225.68359375,
    8268.75, 8311.81640625, 8354.8828125, 8397.94921875, 8441.015625, 8484.08203125, 8527.1484375, 8570.21484375,
    8613.28125, 8656.34765625, 8699.4140625, 8742.48046875, 8785.546875, 8828.61328125, 8871.6796875, 8914.74609375,
    8957.8125, 9000.87890625, 9043.9453125, 9087.01171875, 9130.078125, 9173.14453125, 9216.2109375, 9259.27734375,
    9302.34375, 9345.41015625, 9388.4765625, 9431.54296875, 9474.609375, 9517.67578125, 9560.7421875, 9603.80859375,
    9646.875, 9689.94140625, 9733.0078125, 9776.07421875, 9819.140625, 9862.20703125, 9905.2734375, 9948.33984375,
    9991.40625, 10034.47265625, 10077.5390625, 10120.60546875, 10163.671875, 10206.73828125, 10249.8046875, 10292.87109375,
    10335.9375, 10379.00390625, 10422.0703125, 10465.13671875, 10508.203125, 10551.26953125, 10594.3359375, 10637.40234375,
    10680.46875, 10723.53515625, 10766.6015625, 10809.66796875, 10852.734375, 10895.80078125, 10938.8671875, 10981.93359375,
    11025.0, 11068.06640625, 11111.1328125, 11154.19921875, 11197.265625, 11240.33203125, 11283.3984375, 11326.46484375,
    11369.53125, 11412.59765625, 11455.6640625, 11498.73046875, 11541.796875, 11584.86328125, 11627.9296875, 11670.99609375,
    11714.0625, 11757.12890625, 11800.1953125, 11843.26171875, 11886.328125, 11929.39453125, 11972.4609375, 12015.52734375,
    12058.59375, 12101.66015625, 12144.7265625, 12187.79296875, 12230.859375, 12273.92578125, 12316.9921875, 12360.05859375,
    12403.125, 12446.19140625, 12489.2578125, 12532.32421875, 12575.390625, 12618.45703125, 12661.5234375, 12704.58984375,
    12747.65625, 12790.72265625, 12833.7890625, 12876.85546875, 12919.921875, 12962.98828125, 13006.0546875, 13049.12109375,
    13092.1875, 13135.25390625, 13178.3203125, 13221.38671875, 13264.453125, 13307.51953125, 13350.5859375, 13393.65234375,
    13436.71875, 13479.78515625, 13522.8515625, 13565.91796875, 13608.984375, 13652.05078125, 13695.1171875, 13738.18359375,
    13781.25, 13824.31640625, 13867.3828125, 13910.44921875, 13953.515625, 13996.58203125, 14039.6484375, 14082.71484375,
    14125.78125, 14168.84765625, 14211.9140625, 14254.98046875, 14298.046875, 14341.11328125, 14384.1796875, 14427.24609375,
    14470.3125, 14513.37890625, 14556.4453125, 14599.51171875, 14642.578125, 14685.64453125, 14728.7109375, 14771.77734375,
    14814.84375, 14857.91015625, 14900.9765625, 14944.04296875, 14987.109375, 15030.17578125, 15073.2421875, 15116.30859375,
    15159.375, 15202.44140625, 15245.5078125, 15288.57421875, 15331.640625, 15374.70703125, 15417.7734375, 15460.83984375,
    15503.90625, 15546.97265625, 15590.0390625, 15633.10546875, 15676.171875, 15719.23828125, 15762.3046875, 15805.37109375,
    15848.4375, 15891.50390625, 15934.5703125, 15977.63671875, 16020.703125, 16063.76953125, 16106.8359375, 16149.90234375,
    16192.96875, 16236.03515625, 16279.1015625, 16322.16796875, 16365.234375, 16408.30078125, 16451.3671875, 16494.43359375,
    16537.5, 16580.56640625, 16623.6328125, 16666.69921875, 16709.765625, 16752.83203125, 16795.8984375, 16838.96484375,
    16882.03125, 16925.09765625, 16968.1640625, 17011.23046875, 17054.296875, 17097.36328125, 17140.4296875, 17183.49609375,
    17226.5625, 17269.62890625, 17312.6953125, 17355.76171875, 17398.828125, 17441.89453125, 17484.9609375, 17528.02734375,
    17571.09375, 17614.16015625, 17657.2265625, 17700.29296875, 17743.359375, 17786.42578125, 17829.4921875, 17872.55859375,
    17915.625, 17958.69140625, 18001.7578125, 18044.82421875, 18087.890625, 18130.95703125, 18174.0234375, 18217.08984375,
    18260.15625, 18303.22265625, 18346.2890625, 18389.35546875, 18432.421875, 18475.48828125, 18518.5546875, 18561.62109375,
    18604.6875, 18647.75390625, 18690.8203125, 18733.88671875, 18776.953125, 18820.01953125, 18863.0859375, 18906.15234375,
    18949.21875, 18992.28515625, 19035.3515625, 19078.41796875, 19121.484375, 19164.55078125, 19207.6171875, 19250.68359375,
    19293.75, 19336.81640625, 19379.8828125, 19422.94921875, 19466.015625, 19509.08203125, 19552.1484375, 19595.21484375,
    19638.28125, 19681.34765625, 19724.4140625, 19767.48046875, 19810.546875, 19853.61328125, 19896.6796875, 19939.74609375,
    19982.8125, 20025.87890625, 20068.9453125, 20112.01171875, 20155.078125, 20198.14453125, 20241.2109375, 20284.27734375,
    20327.34375, 20370.41015625, 20413.4765625, 20456.54296875, 20499.609375, 20542.67578125, 20585.7421875, 20628.80859375,
    20671.875, 20714.94140625, 20758.0078125, 20801.07421875, 20844.140625, 20887.20703125, 20930.2734375, 20973.33984375,
    21016.40625, 21059.47265625, 21102.5390625, 21145.60546875, 21188.671875, 21231.73828125, 21274.8046875, 21317.87109375,
    21360.9375, 21404.00390625, 21447.0703125, 21490.13671875, 21533.203125, 21576.26953125, 21619.3359375, 21662.40234375,
    21705.46875, 21748.53515625, 21791.6015625, 21834.66796875, 21877.734375, 21920.80078125, 21963.8671875, 22006.93359375};

static const xttest_reference_series series_spectrum_512_bins_seed_4 = {.name = "spectrum_512_bins_seed_4", .prefix = series_spectrum_512_bins_seed_4_prefix, .prefix_count = 1024, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_flat_spectrum_512_bins_prefix[1024] = {
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75, 2.75,
    0.0, 43.06640625, 86.1328125, 129.19921875, 172.265625, 215.33203125, 258.3984375, 301.46484375,
    344.53125, 387.59765625, 430.6640625, 473.73046875, 516.796875, 559.86328125, 602.9296875, 645.99609375,
    689.0625, 732.12890625, 775.1953125, 818.26171875, 861.328125, 904.39453125, 947.4609375, 990.52734375,
    1033.59375, 1076.66015625, 1119.7265625, 1162.79296875, 1205.859375, 1248.92578125, 1291.9921875, 1335.05859375,
    1378.125, 1421.19140625, 1464.2578125, 1507.32421875, 1550.390625, 1593.45703125, 1636.5234375, 1679.58984375,
    1722.65625, 1765.72265625, 1808.7890625, 1851.85546875, 1894.921875, 1937.98828125, 1981.0546875, 2024.12109375,
    2067.1875, 2110.25390625, 2153.3203125, 2196.38671875, 2239.453125, 2282.51953125, 2325.5859375, 2368.65234375,
    2411.71875, 2454.78515625, 2497.8515625, 2540.91796875, 2583.984375, 2627.05078125, 2670.1171875, 2713.18359375,
    2756.25, 2799.31640625, 2842.3828125, 2885.44921875, 2928.515625, 2971.58203125, 3014.6484375, 3057.71484375,
    3100.78125, 3143.84765625, 3186.9140625, 3229.98046875, 3273.046875, 3316.11328125, 3359.1796875, 3402.24609375,
    3445.3125, 3488.37890625, 3531.4453125, 3574.51171875, 3617.578125, 3660.64453125, 3703.7109375, 3746.77734375,
    3789.84375, 3832.91015625, 3875.9765625, 3919.04296875, 3962.109375, 4005.17578125, 4048.2421875, 4091.30859375,
    4134.375, 4177.44140625, 4220.5078125, 4263.57421875, 4306.640625, 4349.70703125, 4392.7734375, 4435.83984375,
    4478.90625, 4521.97265625, 4565.0390625, 4608.10546875, 4651.171875, 4694.23828125, 4737.3046875, 4780.37109375,
    4823.4375, 4866.50390625, 4909.5703125, 4952.63671875, 4995.703125, 5038.76953125, 5081.8359375, 5124.90234375,
    5167.96875, 5211.03515625, 5254.1015625, 5297.16796875, 5340.234375, 5383.30078125, 5426.3671875, 5469.43359375,
    5512.5, 5555.56640625, 5598.6328125, 5641.69921875, 5684.765625, 5727.83203125, 5770.8984375, 5813.96484375,
    5857.03125, 5900.09765625, 5943.1640625, 5986.23046875, 6029.296875, 6072.36328125, 6115.4296875, 6158.49609375,
    6201.5625, 6244.62890625, 6287.6953125, 6330.76171875, 6373.828125, 6416.89453125, 6459.9609375, 6503.02734375,
    6546.09375, 6589.16015625, 6632.2265625, 6675.29296875, 6718.359375, 6761.42578125, 6804.4921875, 6847.55859375,
    6890.625, 6933.69140625, 6976.7578125, 7019.82421875, 7062.890625, 7105.95703125, 7149.0234375, 7192.08984375,
    7235.15625, 7278.22265625, 7321.2890625, 7364.35546875, 7407.421875, 7450.48828125, 7493.5546875, 7536.62109375,
    7579.6875, 7622.75390625, 7665.8203125, 7708.88671875, 7751.953125, 7795.01953125, 7838.0859375, 7881.15234375,
    7924.21875, 7967.28515625, 8010.3515625, 8053.41796875, 8096.484375, 8139.55078125, 8182.6171875, 8225.68359375,
    8268.75, 8311.81640625, 8354.8828125, 8397.94921875, 8441.015625, 8484.08203125, 8527.1484375, 8570.21484375,
    8613.28125, 8656.34765625, 8699.4140625, 8742.48046875, 8785.546875, 8828.61328125, 8871.6796875, 8914.74609375,
    8957.8125, 9000.87890625, 9043.9453125, 9087.01171875, 9130.078125, 9173.14453125, 9216.2109375, 9259.27734375,
    9302.34375, 9345.41015625, 9388.4765625, 9431.54296875, 9474.609375, 9517.67578125, 9560.7421875, 9603.80859375,
    9646.875, 9689.94140625, 9733.0078125, 9776.07421875, 9819.140625, 9862.20703125, 9905.2734375, 9948.33984375,
    9991.40625, 10034.47265625, 10077.5390625, 10120.60546875, 10163.671875, 10206.73828125, 10249.8046875, 10292.87109375,
    10335.9375, 10379.00390625, 10422.0703125, 10465.13671875, 10508.203125, 10551.26953125, 10594.3359375, 10637.40234375,
    10680.46875, 10723.53515625, 10766.6015625, 10809.66796875, 10852.734375, 10895.80078125, 10938.8671875, 10981.93359375,
    11025.0, 11068.06640625, 11111.1328125, 11154.19921875, 11197.265625, 11240.33203125, 11283.3984375, 11326.46484375,
    11369.53125, 11412.59765625, 11455.6640625, 11498.73046875, 11541.796875, 11584.86328125, 11627.9296875, 11670.99609375,
    11714.0625, 11757.12890625, 11800.1953125, 11843.26171875, 11886.328125, 11929.39453125, 11972.4609375, 12015.52734375,
    12058.59375, 12101.66015625, 12144.7265625, 12187.79296875, 12230.859375, 12273.92578125, 12316.9921875, 12360.05859375,
    12403.125, 12446.19140625, 12489.2578125, 12532.32421875, 12575.390625, 12618.45703125, 12661.5234375, 12704.58984375,
    12747.65625, 12790.72265625, 12833.7890625, 12876.85546875, 12919.921875, 12962.98828125, 13006.0546875, 13049.12109375,
    13092.1875, 13135.25390625, 13178.3203125, 13221.38671875, 13264.453125, 13307.51953125, 13350.5859375, 13393.65234375,
    13436.71875, 13479.78515625, 13522.8515625, 13565.91796875, 13608.984375, 13652.05078125, 13695.1171875, 13738.18359375,
    13781.25, 13824.31640625, 13867.3828125, 13910.44921875, 13953.515625, 13996.58203125, 14039.6484375, 14082.71484375,
    14125.78125, 14168.84765625, 14211.9140625, 14254.98046875, 14298.046875, 14341.11328125, 14384.1796875, 14427.24609375,
    14470.3125, 14513.37890625, 14556.4453125, 14599.51171875, 14642.578125, 14685.64453125, 14728.7109375, 14771.77734375,
    14814.84375, 14857.91015625, 14900.9765625, 14944.04296875, 14987.109375, 15030.17578125, 15073.2421875, 15116.30859375,
    15159.375, 15202.44140625, 15245.5078125, 15288.57421875, 15331.640625, 15374.70703125, 15417.7734375, 15460.83984375,
    15503.90625, 15546.97265625, 15590.0390625, 15633.10546875, 15676.171875, 15719.23828125, 15762.3046875, 15805.37109375,
    15848.4375, 15891.50390625, 15934.5703125, 15977.63671875, 16020.703125, 16063.76953125, 16106.8359375, 16149.90234375,
    16192.96875, 16236.03515625, 16279.1015625, 16322.16796875, 16365.234375, 16408.30078125, 16451.3671875, 16494.43359375,
    16537.5, 16580.56640625, 16623.6328125, 16666.69921875, 16709.765625, 16752.83203125, 16795.8984375, 16838.96484375,
    16882.03125, 16925.09765625, 16968.1640625, 17011.23046875, 17054.296875, 17097.36328125, 17140.4296875, 17183.49609375,
    17226.5625, 17269.62890625, 17312.6953125, 17355.76171875, 17398.828125, 17441.89453125, 17484.9609375, 17528.02734375,
    17571.09375, 17614.16015625, 17657.2265625, 17700.29296875, 17743.359375, 17786.42578125, 17829.4921875, 17872.55859375,
    17915.625, 17958.69140625, 18001.7578125, 18044.82421875, 18087.890625, 18130.95703125, 18174.0234375, 18217.08984375,
    18260.15625, 18303.22265625, 18346.2890625, 18389.35546875, 18432.421875, 18475.48828125, 18518.5546875, 18561.62109375,
    18604.6875, 18647.75390625, 18690.8203125, 18733.88671875, 18776.953125, 18820.01953125, 18863.0859375, 18906.15234375,
    18949.21875, 18992.28515625, 19035.3515625, 19078.41796875, 19121.484375, 19164.55078125, 19207.6171875, 19250.68359375,
    19293.75, 19336.81640625, 19379.8828125, 19422.94921875, 19466.015625, 19509.08203125, 19552.1484375, 19595.21484375,
    19638.28125, 19681.34765625, 19724.4140625, 19767.48046875, 19810.546875, 19853.61328125, 19896.6796875, 19939.74609375,
    19982.8125, 20025.87890625, 20068.9453125, 20112.01171875, 20155.078125, 20198.14453125, 20241.2109375, 20284.27734375,
    20327.34375, 20370.41015625, 20413.4765625, 20456.54296875, 20499.609375, 20542.67578125, 20585.7421875, 20628.80859375,
    20671.875, 20714.94140625, 20758.0078125, 20801.07421875, 20844.140625, 20887.20703125, 20930.2734375, 20973.33984375,
    21016.40625, 21059.47265625, 21102.5390625, 21145.60546875, 21188.671875, 21231.73828125, 21274.8046875, 21317.87109375,
    21360.9375, 21404.00390625, 21447.0703125, 21490.13671875, 21533.203125, 21576.26953125, 21619.3359375, 21662.40234375,
    21705.46875, 21748.53515625, 21791.6015625, 21834.66796875, 21877.734375, 21920.80078125, 21963.8671875, 22006.93359375};

static const xttest_reference_series series_flat_spectrum_512_bins = {.name = "flat_spectrum_512_bins", .prefix = series_flat_spectrum_512_bins_prefix, .prefix_count = 1024, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_spectrum_512_bins_seed_4_times_65536_prefix[1024] = {
    300154.88, 479723.52000000002, 509214.71999999997, 214958.07999999999, 20316.16, 209715.20000000001, 640942.07999999996, 127139.84,
    596377.59999999998, 297533.44, 55050.239999999998, 31457.279999999999, 647495.68000000005, 639631.35999999999, 154009.60000000001, 266731.52000000002,
    104202.24000000001, 239206.39999999999, 557711.35999999999, 381419.52000000002, 270663.67999999999, 439746.56, 385351.67999999999, 601620.47999999998,
    62259.199999999997, 519700.47999999998, 543293.43999999994, 599654.40000000002, 414187.52000000002, 488898.56, 169082.88, 262799.35999999999,
    198574.07999999999, 427294.71999999997, 89128.960000000006, 532807.68000000005, 79298.559999999998, 64880.639999999999, 359137.28000000003, 552468.47999999998,
    431226.88, 273940.47999999998, 209059.84, 39321.599999999999, 515768.32000000001, 310640.64000000001, 243793.92000000001, 484966.40000000002,
    577372.16000000003, 436469.76000000001, 286392.32000000001, 116654.08, 425328.64000000001, 74711.039999999994, 13107.200000000001, 340787.20000000001,
    135659.51999999999, 173670.39999999999, 477757.44, 600309.76000000001, 64880.639999999999, 51118.080000000002, 599654.40000000002, 419430.40000000002,
    356515.84000000003, 478412.79999999999, 306053.12, 405012.47999999998, 327680.0, 532807.68000000005, 569507.83999999997, 169738.23999999999,
    545914.88, 525598.71999999997, 1966.0799999999999, 408944.64000000001, 298844.15999999997, 620625.92000000004, 549191.68000000005, 218234.88,
    505282.56, 49807.360000000001, 7864.3199999999997, 654049.28000000003, 24248.32, 648806.40000000002, 444989.44, 245760.0,
    629800.95999999996, 296878.08000000002, 87818.240000000005, 521011.20000000001, 504627.20000000001, 547225.59999999998, 517734.40000000002, 114032.64,
    517734.40000000002, 11141.120000000001, 286392.32000000001, 639631.35999999999, 343408.64000000001, 32768.0, 302776.32000000001, 332922.88,
    209715.20000000001, 488898.56, 159252.48000000001, 534773.76000000001, 271319.03999999998, 370278.40000000002, 373555.20000000001, 69468.160000000003,
    485621.76000000001, 643563.52000000002, 202506.23999999999, 248381.44, 238551.04000000001, 336855.03999999998, 431226.88, 413532.15999999997,
    339476.47999999998, 188743.67999999999, 169082.88, 252968.95999999999, 638320.64000000001, 12451.84, 247726.07999999999, 342753.28000000003,
    543948.80000000005, 176291.84, 473169.91999999998, 350617.59999999998, 549191.68000000005, 373555.20000000001, 495452.15999999997, 360448.0,
    465960.96000000002, 294256.64000000001, 196608.0, 541982.71999999997, 174981.12, 456130.56, 77987.839999999997, 252968.95999999999,
    302776.32000000001, 531496.95999999996, 99614.720000000001, 317194.23999999999, 628490.23999999999, 32112.639999999999, 199884.79999999999, 224133.12,
    585236.47999999998, 561643.52000000002, 432537.59999999998, 642252.80000000005, 637665.28000000003, 395837.44, 566886.40000000002, 562954.23999999999,
    544604.16000000003, 7864.3199999999997, 587857.92000000004, 482344.96000000002, 494796.79999999999, 32112.639999999999, 164495.35999999999, 30146.560000000001,
    43909.120000000003, 234618.88, 637665.28000000003, 64880.639999999999, 395837.44, 45875.199999999997, 11141.120000000001, 117964.8,
    190054.39999999999, 625213.43999999994, 249692.16, 513146.88, 519700.47999999998, 469893.12, 263454.71999999997, 382730.23999999999,
    338165.76000000001, 480378.88, 7208.96, 98959.360000000001, 475136.0, 453509.12, 159907.84, 580648.95999999996,
    76021.759999999995, 387973.12, 231342.07999999999, 140902.39999999999, 278528.0, 11141.120000000001, 273940.47999999998, 162529.28,
    235929.60000000001, 93061.119999999995, 483000.32000000001, 136314.88, 234618.88, 547225.59999999998, 330301.44, 248381.44,
    168427.51999999999, 616693.76000000001, 180224.0, 433192.96000000002, 313917.44, 139591.67999999999, 60948.480000000003, 407633.91999999998,
    25559.040000000001, 403046.40000000002, 119275.52, 60948.480000000003, 48496.639999999999, 56360.959999999999, 436469.76000000001, 29491.200000000001,
    228065.28, 273285.12, 336855.03999999998, 112721.92, 221511.67999999999, 644874.23999999999, 538705.92000000004, 273285.12,
    77987.839999999997, 19660.799999999999, 288358.40000000002, 108789.75999999999, 285736.96000000002, 9830.3999999999996, 192675.84, 152698.88,
    602275.83999999997, 237895.67999999999, 207093.76000000001, 420085.76000000001, 572129.28000000003, 594411.52000000002, 40632.32, 616693.76000000001,
    250347.51999999999, 255590.39999999999, 129105.92, 6553.6000000000004, 28835.84, 210370.56, 131727.35999999999, 187432.95999999999,
    262144.0, 53084.160000000003, 345374.71999999997, 559677.43999999994, 27525.119999999999, 208404.48000000001, 180879.35999999999, 401080.32000000001,
    140247.04000000001, 48496.639999999999, 369623.03999999998, 439091.20000000001, 167772.16, 202506.23999999999, 165806.07999999999, 592445.43999999994,
    243138.56, 239206.39999999999, 347340.79999999999, 97648.639999999999, 232652.79999999999, 484966.40000000002, 282460.15999999997, 423362.56,
    342753.28000000003, 323092.47999999998, 169738.23999999999, 137625.60000000001, 541327.35999999999, 340787.20000000001, 546570.23999999999, 325713.91999999998,
    505282.56, 169082.88, 364380.15999999997, 32112.639999999999, 262144.0, 452198.40000000002, 265420.79999999999, 441057.28000000003,
    273285.12, 278528.0, 205783.04000000001, 171704.32000000001, 514457.59999999998, 275906.56, 101580.8, 70123.520000000004,
    238551.04000000001, 359792.64000000001, 176291.84, 576716.80000000005, 294256.64000000001, 295567.35999999999, 600965.12, 24903.68,
    155320.32000000001, 533463.04000000004, 623247.35999999999, 218234.88, 83886.080000000002, 249036.79999999999, 316538.88, 79953.919999999998,
    88473.600000000006, 16384.0, 645529.59999999998, 620625.92000000004, 256901.12, 529530.88, 411566.08000000002, 564264.95999999996,
    28835.84, 613416.95999999996, 136314.88, 292945.91999999998, 559677.43999999994, 511180.79999999999, 66846.720000000001, 385351.67999999999,
    186122.23999999999, 444334.08000000002, 596377.59999999998, 367001.59999999998, 49152.0, 241827.84, 649461.76000000001, 85196.800000000003,
    517079.03999999998, 262799.35999999999, 432537.59999999998, 347340.79999999999, 492830.71999999997, 123207.67999999999, 466616.32000000001, 417464.32000000001,
    279838.71999999997, 445644.79999999999, 31457.279999999999, 497418.23999999999, 62259.199999999997, 372244.47999999998, 199229.44, 549191.68000000005,
    591790.07999999996, 127139.84, 247070.72, 328990.71999999997, 483655.67999999999, 644874.23999999999, 484966.40000000002, 415498.23999999999,
    399114.23999999999, 543948.80000000005, 553123.83999999997, 144179.20000000001, 350617.59999999998, 196608.0, 64880.639999999999, 258211.84,
    349306.88, 554434.56000000006, 236584.95999999999, 271319.03999999998, 391249.91999999998, 648151.04000000004, 8519.6800000000003, 142868.48000000001,
    562298.88, 114688.0, 517734.40000000002, 77987.839999999997, 277217.28000000003, 621281.28000000003, 470548.47999999998, 375521.28000000003,
    487587.84000000003, 361103.35999999999, 291635.20000000001, 38666.239999999998, 270008.32000000001, 178913.28, 58982.400000000001, 517734.40000000002,
    323747.84000000003, 319160.32000000001, 642252.80000000005, 87818.240000000005, 164495.35999999999, 633733.12, 329646.08000000002, 153354.23999999999,
    248381.44, 327680.0, 92405.759999999995, 171704.32000000001, 463994.88, 547225.59999999998, 450232.32000000001, 199884.79999999999,
    205127.67999999999, 598999.04000000004, 522977.28000000003, 424017.91999999998, 77332.479999999996, 431882.23999999999, 382730.23999999999, 155975.67999999999,
    342097.91999999998, 509870.08000000002, 416153.59999999998, 302776.32000000001, 255590.39999999999, 655.36000000000001, 383385.59999999998, 425328.64000000001,
    200540.16, 337510.40000000002, 87818.240000000005, 79298.559999999998, 185466.88, 5898.2399999999998, 534773.76000000001, 325058.56,
    222167.04000000001, 340131.84000000003, 104857.60000000001, 116654.08, 384040.96000000002, 338821.12, 515112.96000000002, 486932.47999999998,
    531496.95999999996, 655.36000000000001, 454164.47999999998, 608174.07999999996, 399114.23999999999, 616693.76000000001, 568852.47999999998, 181534.72,
    33423.360000000001, 430571.52000000002, 427294.71999999997, 334888.96000000002, 437780.47999999998, 231342.07999999999, 560332.80000000005, 557711.35999999999,
    108789.75999999999, 62914.559999999998, 519700.47999999998, 127139.84, 570163.19999999995, 462684.15999999997, 41287.68, 480378.88,
    399769.59999999998, 190709.76000000001, 164495.35999999999, 552468.47999999998, 433848.32000000001, 177602.56, 648151.04000000004, 474480.64000000001,
    26214.400000000001, 566231.04000000004, 136970.23999999999, 459407.35999999999, 394526.71999999997, 589168.64000000001, 22937.599999999999, 393871.35999999999,
    628490.23999999999, 93716.479999999996, 616693.76000000001, 241827.84, 56360.959999999999, 283770.88, 544604.16000000003, 203816.95999999999,
    655.36000000000001, 254935.04000000001, 76677.119999999995, 233308.16, 319160.32000000001, 301465.59999999998, 585236.47999999998, 30146.560000000001,
    67502.080000000002, 570163.19999999995, 591790.07999999996, 643563.52000000002, 423362.56, 414842.88, 638320.64000000001, 17694.720000000001,
    0.0, 43.06640625, 86.1328125, 129.19921875, 172.265625, 215.33203125, 258.3984375, 301.46484375,
    344.53125, 387.59765625, 430.6640625, 473.73046875, 516.796875, 559.86328125, 602.9296875, 645.99609375,
    689.0625, 732.12890625, 775.1953125, 818.26171875, 861.328125, 904.39453125, 947.4609375, 990.52734375,
    1033.59375, 1076.66015625, 1119.7265625, 1162.79296875, 1205.859375, 1248.92578125, 1291.9921875, 1335.05859375,
    1378.125, 1421.19140625, 1464.2578125, 1507.32421875, 1550.390625, 1593.45703125, 1636.5234375, 1679.58984375,
    1722.65625, 1765.72265625, 1808.7890625, 1851.85546875, 1894.921875, 1937.98828125, 1981.0546875, 2024.12109375,
    2067.1875, 2110.25390625, 2153.3203125, 2196.38671875, 2239.453125, 2282.51953125, 2325.5859375, 2368.65234375,
    2411.71875, 2454.78515625, 2497.8515625, 2540.91796875, 2583.984375, 2627.05078125, 2670.1171875, 2713.18359375,
    2756.25, 2799.31640625, 2842.3828125, 2885.44921875, 2928.515625, 2971.58203125, 3014.6484375, 3057.71484375,
    3100.78125, 3143.84765625, 3186.9140625, 3229.98046875, 3273.046875, 3316.11328125, 3359.1796875, 3402.24609375,
    3445.3125, 3488.37890625, 3531.4453125, 3574.51171875, 3617.578125, 3660.64453125, 3703.7109375, 3746.77734375,
    3789.84375, 3832.91015625, 3875.9765625, 3919.04296875, 3962.109375, 4005.17578125, 4048.2421875, 4091.30859375,
    4134.375, 4177.44140625, 4220.5078125, 4263.57421875, 4306.640625, 4349.70703125, 4392.7734375, 4435.83984375,
    4478.90625, 4521.97265625, 4565.0390625, 4608.10546875, 4651.171875, 4694.23828125, 4737.3046875, 4780.37109375,
    4823.4375, 4866.50390625, 4909.5703125, 4952.63671875, 4995.703125, 5038.76953125, 5081.8359375, 5124.90234375,
    5167.96875, 5211.03515625, 5254.1015625, 5297.16796875, 5340.234375, 5383.30078125, 5426.3671875, 5469.43359375,
    5512.5, 5555.56640625, 5598.6328125, 5641.69921875, 5684.765625, 5727.83203125, 5770.8984375, 5813.96484375,
    5857.03125, 5900.09765625, 5943.1640625, 5986.23046875, 6029.296875, 6072.36328125, 6115.4296875, 6158.49609375,
    6201.5625, 6244.62890625, 6287.6953125, 6330.76171875, 6373.828125, 6416.89453125, 6459.9609375, 6503.02734375,
    6546.09375, 6589.16015625, 6632.2265625, 6675.29296875, 6718.359375, 6761.42578125, 6804.4921875, 6847.55859375,
    6890.625, 6933.69140625, 6976.7578125, 7019.82421875, 7062.890625, 7105.95703125, 7149.0234375, 7192.08984375,
    7235.15625, 7278.22265625, 7321.2890625, 7364.35546875, 7407.421875, 7450.48828125, 7493.5546875, 7536.62109375,
    7579.6875, 7622.75390625, 7665.8203125, 7708.88671875, 7751.953125, 7795.01953125, 7838.0859375, 7881.15234375,
    7924.21875, 7967.28515625, 8010.3515625, 8053.41796875, 8096.484375, 8139.55078125, 8182.6171875, 8225.68359375,
    8268.75, 8311.81640625, 8354.8828125, 8397.94921875, 8441.015625, 8484.08203125, 8527.1484375, 8570.21484375,
    8613.28125, 8656.34765625, 8699.4140625, 8742.48046875, 8785.546875, 8828.61328125, 8871.6796875, 8914.74609375,
    8957.8125, 9000.87890625, 9043.9453125, 9087.01171875, 9130.078125, 9173.14453125, 9216.2109375, 9259.27734375,
    9302.34375, 9345.41015625, 9388.4765625, 9431.54296875, 9474.609375, 9517.67578125, 9560.7421875, 9603.80859375,
    9646.875, 9689.94140625, 9733.0078125, 9776.07421875, 9819.140625, 9862.20703125, 9905.2734375, 9948.33984375,
    9991.40625, 10034.47265625, 10077.5390625, 10120.60546875, 10163.671875, 10206.73828125, 10249.8046875, 10292.87109375,
    10335.9375, 10379.00390625, 10422.0703125, 10465.13671875, 10508.203125, 10551.26953125, 10594.3359375, 10637.40234375,
    10680.46875, 10723.53515625, 10766.6015625, 10809.66796875, 10852.734375, 10895.80078125, 10938.8671875, 10981.93359375,
    11025.0, 11068.06640625, 11111.1328125, 11154.19921875, 11197.265625, 11240.33203125, 11283.3984375, 11326.46484375,
    11369.53125, 11412.59765625, 11455.6640625, 11498.73046875, 11541.796875, 11584.86328125, 11627.9296875, 11670.99609375,
    11714.0625, 11757.12890625, 11800.1953125, 11843.26171875, 11886.328125, 11929.39453125, 11972.4609375, 12015.52734375,
    12058.59375, 12101.66015625, 12144.7265625, 12187.79296875, 12230.859375, 12273.92578125, 12316.9921875, 12360.05859375,
    12403.125, 12446.19140625, 12489.2578125, 12532.32421875, 12575.390625, 12618.45703125, 12661.5234375, 12704.58984375,
    12747.65625, 12790.72265625, 12833.7890625, 12876.85546875, 12919.921875, 12962.98828125, 13006.0546875, 13049.12109375,
    13092.1875, 13135.25390625, 13178.3203125, 13221.38671875, 13264.453125, 13307.51953125, 13350.5859375, 13393.65234375,
    13436.71875, 13479.78515625, 13522.8515625, 13565.91796875, 13608.984375, 13652.05078125, 13695.1171875, 13738.18359375,
    13781.25, 13824.31640625, 13867.3828125, 13910.44921875, 13953.515625, 13996.58203125, 14039.6484375, 14082.71484375,
    14125.78125, 14168.84765625, 14211.9140625, 14254.98046875, 14298.046875, 14341.11328125, 14384.1796875, 14427.24609375,
    14470.3125, 14513.37890625, 14556.4453125, 14599.51171875, 14642.578125, 14685.64453125, 14728.7109375, 14771.77734375,
    14814.84375, 14857.91015625, 14900.9765625, 14944.04296875, 14987.109375, 15030.17578125, 15073.2421875, 15116.30859375,
    15159.375, 15202.44140625, 15245.5078125, 15288.57421875, 15331.640625, 15374.70703125, 15417.7734375, 15460.83984375,
    15503.90625, 15546.97265625, 15590.0390625, 15633.10546875, 15676.171875, 15719.23828125, 15762.3046875, 15805.37109375,
    15848.4375, 15891.50390625, 15934.5703125, 15977.63671875, 16020.703125, 16063.76953125, 16106.8359375, 16149.90234375,
    16192.96875, 16236.03515625, 16279.1015625, 16322.16796875, 16365.234375, 16408.30078125, 16451.3671875, 16494.43359375,
    16537.5, 16580.56640625, 16623.6328125, 16666.69921875, 16709.765625, 16752.83203125, 16795.8984375, 16838.96484375,
    16882.03125, 16925.09765625, 16968.1640625, 17011.23046875, 17054.296875, 17097.36328125, 17140.4296875, 17183.49609375,
    17226.5625, 17269.62890625, 17312.6953125, 17355.76171875, 17398.828125, 17441.89453125, 17484.9609375, 17528.02734375,
    17571.09375, 17614.16015625, 17657.2265625, 17700.29296875, 17743.359375, 17786.42578125, 17829.4921875, 17872.55859375,
    17915.625, 17958.69140625, 18001.7578125, 18044.82421875, 18087.890625, 18130.95703125, 18174.0234375, 18217.08984375,
    18260.15625, 18303.22265625, 18346.2890625, 18389.35546875, 18432.421875, 18475.48828125, 18518.5546875, 18561.62109375,
    18604.6875, 18647.75390625, 18690.8203125, 18733.88671875, 18776.953125, 18820.01953125, 18863.0859375, 18906.15234375,
    18949.21875, 18992.28515625, 19035.3515625, 19078.41796875, 19121.484375, 19164.55078125, 19207.6171875, 19250.68359375,
    19293.75, 19336.81640625, 19379.8828125, 19422.94921875, 19466.015625, 19509.08203125, 19552.1484375, 19595.21484375,
    19638.28125, 19681.34765625, 19724.4140625, 19767.48046875, 19810.546875, 19853.61328125, 19896.6796875, 19939.74609375,
    19982.8125, 20025.87890625, 20068.9453125, 20112.01171875, 20155.078125, 20198.14453125, 20241.2109375, 20284.27734375,
    20327.34375, 20370.41015625, 20413.4765625, 20456.54296875, 20499.609375, 20542.67578125, 20585.7421875, 20628.80859375,
    20671.875, 20714.94140625, 20758.0078125, 20801.07421875, 20844.140625, 20887.20703125, 20930.2734375, 20973.33984375,
    21016.40625, 21059.47265625, 21102.5390625, 21145.60546875, 21188.671875, 21231.73828125, 21274.8046875, 21317.87109375,
    21360.9375, 21404.00390625, 21447.0703125, 21490.13671875, 21533.203125, 21576.26953125, 21619.3359375, 21662.40234375,
    21705.46875, 21748.53515625, 21791.6015625, 21834.66796875, 21877.734375, 21920.80078125, 21963.8671875, 22006.93359375};

static const xttest_reference_series series_spectrum_512_bins_seed_4_times_65536 = {.name = "spectrum_512_bins_seed_4_times_65536", .prefix = series_spectrum_512_bins_seed_4_times_65536_prefix, .prefix_count = 1024, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_spectrum_512_bins_seed_4_over_65536_prefix[1024] = {
    6.9885253906250001e-05, 0.0001116943359375, 0.00011856079101562499, 5.0048828124999997e-05, 4.730224609375e-06, 4.8828125000000003e-05, 0.00014923095703124999, 2.9602050781249999e-05,
    0.00013885498046874999, 6.9274902343750001e-05, 1.28173828125e-05, 7.3242187499999997e-06, 0.00015075683593750001, 0.00014892578125, 3.5858154296875001e-05, 6.2103271484375004e-05,
    2.4261474609375001e-05, 5.5694580078124999e-05, 0.000129852294921875, 8.8806152343750004e-05, 6.3018798828124998e-05, 0.000102386474609375, 8.9721679687499998e-05, 0.00014007568359375,
    1.4495849609374999e-05, 0.000121002197265625, 0.00012649536132812499, 0.00013961791992187501, 9.6435546875000004e-05, 0.00011383056640625, 3.9367675781250001e-05, 6.1187744140624997e-05,
    4.6234130859374997e-05, 9.9487304687499993e-05, 2.0751953125000001e-05, 0.00012405395507812501, 1.8463134765624999e-05, 1.5106201171875e-05, 8.3618164062500007e-05, 0.000128631591796875,
    0.00010040283203125, 6.3781738281249996e-05, 4.8675537109374999e-05, 9.1552734374999997e-06, 0.000120086669921875, 7.2326660156250003e-05, 5.6762695312500003e-05, 0.00011291503906250001,
    0.00013442993164062501, 0.00010162353515625, 6.6680908203125002e-05, 2.716064453125e-05, 9.9029541015625003e-05, 1.7395019531249999e-05, 3.0517578125000002e-06, 7.9345703125000003e-05,
    3.1585693359374998e-05, 4.0435791015624999e-05, 0.000111236572265625, 0.0001397705078125, 1.5106201171875e-05, 1.190185546875e-05, 0.00013961791992187501, 9.7656250000000005e-05,
    8.3007812500000006e-05, 0.00011138916015625, 7.1258544921874999e-05, 9.4299316406249996e-05, 7.62939453125e-05, 0.00012405395507812501, 0.00013259887695312499, 3.9520263671874998e-05,
    0.000127105712890625, 0.00012237548828124999, 4.5776367187499998e-07, 9.5214843750000003e-05, 6.9580078124999994e-05, 0.00014450073242187501, 0.00012786865234375001, 5.0811767578125001e-05,
    0.000117645263671875, 1.15966796875e-05, 1.8310546874999999e-06, 0.00015228271484375001, 5.6457519531249999e-06, 0.00015106201171875001, 0.000103607177734375, 5.7220458984375e-05,
    0.00014663696289062499, 6.9122314453125004e-05, 2.0446777343750001e-05, 0.000121307373046875, 0.00011749267578125, 0.00012741088867187499, 0.00012054443359375001, 2.655029296875e-05,
    0.00012054443359375001, 2.5939941406250002e-06, 6.6680908203125002e-05, 0.00014892578125, 7.9956054687500003e-05, 7.62939453125e-06, 7.0495605468750002e-05, 7.7514648437500001e-05,
    4.8828125000000003e-05, 0.00011383056640625, 3.7078857421875002e-05, 0.00012451171875, 6.3171386718749995e-05, 8.6212158203125005e-05, 8.6975097656250003e-05, 1.6174316406250001e-05,
    0.000113067626953125, 0.00014984130859375, 4.7149658203124998e-05, 5.7830810546875001e-05, 5.5541992187500002e-05, 7.8430175781249995e-05, 0.00010040283203125, 9.6282958984374994e-05,
    7.9040527343749996e-05, 4.3945312499999998e-05, 3.9367675781250001e-05, 5.8898925781249998e-05, 0.00014862060546875, 2.899169921875e-06, 5.7678222656249997e-05, 7.9803466796875007e-05,
    0.00012664794921875001, 4.1046142578124999e-05, 0.00011016845703125, 8.1634521484374995e-05, 0.00012786865234375001, 8.6975097656250003e-05, 0.00011535644531249999, 8.392333984375e-05,
    0.000108489990234375, 6.8511962890625003e-05, 4.57763671875e-05, 0.00012619018554687499, 4.0740966796874999e-05, 0.000106201171875, 1.8157958984374999e-05, 5.8898925781249998e-05,
    7.0495605468750002e-05, 0.00012374877929687499, 2.3193359375e-05, 7.3852539062499998e-05, 0.000146331787109375, 7.4768066406249999e-06, 4.6539306640624997e-05, 5.2185058593749999e-05,
    0.000136260986328125, 0.000130767822265625, 0.00010070800781249999, 0.00014953613281250001, 0.00014846801757812501, 9.2163085937500001e-05, 0.00013198852539062501, 0.000131072998046875,
    0.00012680053710937501, 1.8310546874999999e-06, 0.00013687133789062501, 0.0001123046875, 0.000115203857421875, 7.4768066406249999e-06, 3.8299560546874997e-05, 7.0190429687500003e-06,
    1.0223388671875001e-05, 5.4626464843750001e-05, 0.00014846801757812501, 1.5106201171875e-05, 9.2163085937500001e-05, 1.0681152343749999e-05, 2.5939941406250002e-06, 2.7465820312500001e-05,
    4.4250488281249999e-05, 0.00014556884765624999, 5.8135986328125001e-05, 0.000119476318359375, 0.000121002197265625, 0.000109405517578125, 6.1340332031249993e-05, 8.9111328124999998e-05,
    7.8735351562500002e-05, 0.000111846923828125, 1.678466796875e-06, 2.3040771484375e-05, 0.000110626220703125, 0.0001055908203125, 3.7231445312499999e-05, 0.00013519287109374999,
    1.7700195312499999e-05, 9.0332031249999999e-05, 5.3863525390624997e-05, 3.2806396484374999e-05, 6.4849853515625e-05, 2.5939941406250002e-06, 6.3781738281249996e-05, 3.7841796875e-05,
    5.4931640625000001e-05, 2.1667480468749999e-05, 0.000112457275390625, 3.1738281250000001e-05, 5.4626464843750001e-05, 0.00012741088867187499, 7.6904296875000001e-05, 5.7830810546875001e-05,
    3.9215087890624998e-05, 0.000143585205078125, 4.1961669921875e-05, 0.000100860595703125, 7.3089599609375001e-05, 3.2501220703124998e-05, 1.4190673828125001e-05, 9.4909667968749996e-05,
    5.9509277343750002e-06, 9.3841552734375005e-05, 2.7770996093750001e-05, 1.4190673828125001e-05, 1.129150390625e-05, 1.312255859375e-05, 0.00010162353515625, 6.8664550781250002e-06,
    5.31005859375e-05, 6.3629150390624999e-05, 7.8430175781249995e-05, 2.62451171875e-05, 5.1574707031249998e-05, 0.000150146484375, 0.00012542724609375001, 6.3629150390624999e-05,
    1.8157958984374999e-05, 4.5776367187499998e-06, 6.7138671875000005e-05, 2.5329589843749999e-05, 6.6528320312500005e-05, 2.2888183593749999e-06, 4.4860839843749999e-05, 3.5552978515625001e-05,
    0.00014022827148437499, 5.5389404296874998e-05, 4.8217773437500002e-05, 9.7808837890625002e-05, 0.00013320922851562501, 0.000138397216796875, 9.4604492187499999e-06, 0.000143585205078125,
    5.8288574218749998e-05, 5.9509277343749999e-05, 3.0059814453125e-05, 1.5258789062500001e-06, 6.7138671875e-06, 4.8980712890624999e-05, 3.0670166015624997e-05, 4.3640136718749998e-05,
    6.103515625e-05, 1.2359619140625001e-05, 8.0413818359374993e-05, 0.00013031005859374999, 6.4086914062499998e-06, 4.8522949218750002e-05, 4.2114257812499997e-05, 9.3383789062500002e-05,
    3.2653808593750002e-05, 1.129150390625e-05, 8.6059570312499995e-05, 0.00010223388671875, 3.9062500000000001e-05, 4.7149658203124998e-05, 3.8604736328124997e-05, 0.00013793945312499999,
    5.6610107421874999e-05, 5.5694580078124999e-05, 8.0871582031249997e-05, 2.2735595703125e-05, 5.4168701171874997e-05, 0.00011291503906250001, 6.5765380859374994e-05, 9.8571777343749999e-05,
    7.9803466796875007e-05, 7.5225830078124996e-05, 3.9520263671874998e-05, 3.2043457031250001e-05, 0.00012603759765625, 7.9345703125000003e-05, 0.00012725830078125, 7.5836181640624996e-05,
    0.000117645263671875, 3.9367675781250001e-05, 8.4838867187499994e-05, 7.4768066406249999e-06, 6.103515625e-05, 0.00010528564453125001, 6.1798095703124997e-05, 0.00010269165039062501,
    6.3629150390624999e-05, 6.4849853515625e-05, 4.7912597656250002e-05, 3.9978027343750002e-05, 0.00011978149414062499, 6.4239501953124999e-05, 2.3651123046875001e-05, 1.6326904296875001e-05,
    5.5541992187500002e-05, 8.3770751953125003e-05, 4.1046142578124999e-05, 0.00013427734375000001, 6.8511962890625003e-05, 6.8817138671874997e-05, 0.000139923095703125, 5.7983398437500001e-06,
    3.6163330078125002e-05, 0.00012420654296875001, 0.000145111083984375, 5.0811767578125001e-05, 1.953125e-05, 5.7983398437499997e-05, 7.3699951171875001e-05, 1.861572265625e-05,
    2.0599365234375001e-05, 3.814697265625e-06, 0.00015029907226562499, 0.00014450073242187501, 5.9814453124999999e-05, 0.000123291015625, 9.5825195312500004e-05, 0.00013137817382812499,
    6.7138671875e-06, 0.00014282226562499999, 3.1738281250000001e-05, 6.8206787109374996e-05, 0.00013031005859374999, 0.0001190185546875, 1.556396484375e-05, 8.9721679687499998e-05,
    4.3334960937499998e-05, 0.00010345458984375, 0.00013885498046874999, 8.5449218749999995e-05, 1.1444091796875e-05, 5.6304931640624999e-05, 0.000151214599609375, 1.9836425781250001e-05,
    0.000120391845703125, 6.1187744140624997e-05, 0.00010070800781249999, 8.0871582031249997e-05, 0.00011474609374999999, 2.8686523437499998e-05, 0.000108642578125, 9.7198486328125002e-05,
    6.5155029296874993e-05, 0.000103759765625, 7.3242187499999997e-06, 0.000115814208984375, 1.4495849609374999e-05, 8.6669921874999996e-05, 4.6386718750000001e-05, 0.00012786865234375001,
    0.00013778686523437499, 2.9602050781249999e-05, 5.7525634765625e-05, 7.6599121093749993e-05, 0.00011260986328125, 0.000150146484375, 0.00011291503906250001, 9.6740722656249998e-05,
    9.2926025390624998e-05, 0.00012664794921875001, 0.00012878417968749999, 3.3569335937500003e-05, 8.1634521484374995e-05, 4.57763671875e-05, 1.5106201171875e-05, 6.0119628906249999e-05,
    8.1329345703125001e-05, 0.00012908935546875001, 5.5084228515624998e-05, 6.3171386718749995e-05, 9.1094970703124996e-05, 0.00015090942382812501, 1.9836425781250001e-06, 3.3264160156250002e-05,
    0.00013092041015625, 2.6702880859375e-05, 0.00012054443359375001, 1.8157958984374999e-05, 6.4544677734375007e-05, 0.00014465332031250001, 0.00010955810546875, 8.7432861328125007e-05,
    0.00011352539062500001, 8.4075927734374997e-05, 6.7901611328125003e-05, 9.0026855468749995e-06, 6.2866210937500002e-05, 4.1656494140625e-05, 1.373291015625e-05, 0.00012054443359375001,
    7.5378417968750006e-05, 7.4310302734375002e-05, 0.00014953613281250001, 2.0446777343750001e-05, 3.8299560546874997e-05, 0.000147552490234375, 7.6751708984375004e-05, 3.5705566406249998e-05,
    5.7830810546875001e-05, 7.62939453125e-05, 2.1514892578124999e-05, 3.9978027343750002e-05, 0.0001080322265625, 0.00012741088867187499, 0.000104827880859375, 4.6539306640624997e-05,
    4.7760009765624998e-05, 0.00013946533203125001, 0.00012176513671875001, 9.8724365234374996e-05, 1.8005371093749999e-05, 0.000100555419921875, 8.9111328124999998e-05, 3.6315917968749998e-05,
    7.9650878906249996e-05, 0.00011871337890625, 9.6893310546874995e-05, 7.0495605468750002e-05, 5.9509277343749999e-05, 1.52587890625e-07, 8.9263916015624995e-05, 9.9029541015625003e-05,
    4.6691894531250001e-05, 7.8582763671875005e-05, 2.0446777343750001e-05, 1.8463134765624999e-05, 4.3182373046875001e-05, 1.3732910156249999e-06, 0.00012451171875, 7.5683593749999999e-05,
    5.1727294921875002e-05, 7.9193115234375006e-05, 2.4414062500000001e-05, 2.716064453125e-05, 8.9416503906250005e-05, 7.8887939453124999e-05, 0.00011993408203125, 0.000113372802734375,
    0.00012374877929687499, 1.52587890625e-07, 0.000105743408203125, 0.00014160156249999999, 9.2926025390624998e-05, 0.000143585205078125, 0.0001324462890625, 4.2266845703125e-05,
    7.7819824218750001e-06, 0.000100250244140625, 9.9487304687499993e-05, 7.7972412109375005e-05, 0.0001019287109375, 5.3863525390624997e-05, 0.00013046264648437501, 0.000129852294921875,
    2.5329589843749999e-05, 1.4648437499999999e-05, 0.000121002197265625, 2.9602050781249999e-05, 0.00013275146484374999, 0.00010772705078124999, 9.6130371093750001e-06, 0.000111846923828125,
    9.3078613281249995e-05, 4.4403076171875002e-05, 3.8299560546874997e-05, 0.000128631591796875, 0.00010101318359375, 4.1351318359374999e-05, 0.00015090942382812501, 0.0001104736328125,
    6.1035156250000003e-06, 0.00013183593750000001, 3.1890869140624998e-05, 0.000106964111328125, 9.1857910156249993e-05, 0.000137176513671875, 5.3405761718749997e-06, 9.1705322265624997e-05,
    0.000146331787109375, 2.1820068359374999e-05, 0.000143585205078125, 5.6304931640624999e-05, 1.312255859375e-05, 6.6070556640625001e-05, 0.00012680053710937501, 4.7454833984374998e-05,
    1.52587890625e-07, 5.9356689453125002e-05, 1.7852783203124999e-05, 5.4321289062500001e-05, 7.4310302734375002e-05, 7.0190429687499995e-05, 0.000136260986328125, 7.0190429687500003e-06,
    1.5716552734375e-05, 0.00013275146484374999, 0.00013778686523437499, 0.00014984130859375, 9.8571777343749999e-05, 9.6588134765625001e-05, 0.00014862060546875, 4.1198730468750003e-06,
    0.0, 43.06640625, 86.1328125, 129.19921875, 172.265625, 215.33203125, 258.3984375, 301.46484375,
    344.53125, 387.59765625, 430.6640625, 473.73046875, 516.796875, 559.86328125, 602.9296875, 645.99609375,
    689.0625, 732.12890625, 775.1953125, 818.26171875, 861.328125, 904.39453125, 947.4609375, 990.52734375,
    1033.59375, 1076.66015625, 1119.7265625, 1162.79296875, 1205.859375, 1248.92578125, 1291.9921875, 1335.05859375,
    1378.125, 1421.19140625, 1464.2578125, 1507.32421875, 1550.390625, 1593.45703125, 1636.5234375, 1679.58984375,
    1722.65625, 1765.72265625, 1808.7890625, 1851.85546875, 1894.921875, 1937.98828125, 1981.0546875, 2024.12109375,
    2067.1875, 2110.25390625, 2153.3203125, 2196.38671875, 2239.453125, 2282.51953125, 2325.5859375, 2368.65234375,
    2411.71875, 2454.78515625, 2497.8515625, 2540.91796875, 2583.984375, 2627.05078125, 2670.1171875, 2713.18359375,
    2756.25, 2799.31640625, 2842.3828125, 2885.44921875, 2928.515625, 2971.58203125, 3014.6484375, 3057.71484375,
    3100.78125, 3143.84765625, 3186.9140625, 3229.98046875, 3273.046875, 3316.11328125, 3359.1796875, 3402.24609375,
    3445.3125, 3488.37890625, 3531.4453125, 3574.51171875, 3617.578125, 3660.64453125, 3703.7109375, 3746.77734375,
    3789.84375, 3832.91015625, 3875.9765625, 3919.04296875, 3962.109375, 4005.17578125, 4048.2421875, 4091.30859375,
    4134.375, 4177.44140625, 4220.5078125, 4263.57421875, 4306.640625, 4349.70703125, 4392.7734375, 4435.83984375,
    4478.90625, 4521.97265625, 4565.0390625, 4608.10546875, 4651.171875, 4694.23828125, 4737.3046875, 4780.37109375,
    4823.4375, 4866.50390625, 4909.5703125, 4952.63671875, 4995.703125, 5038.76953125, 5081.8359375, 5124.90234375,
    5167.96875, 5211.03515625, 5254.1015625, 5297.16796875, 5340.234375, 5383.30078125, 5426.3671875, 5469.43359375,
    5512.5, 5555.56640625, 5598.6328125, 5641.69921875, 5684.765625, 5727.83203125, 5770.8984375, 5813.96484375,
    5857.03125, 5900.09765625, 5943.1640625, 5986.23046875, 6029.296875, 6072.36328125, 6115.4296875, 6158.49609375,
    6201.5625, 6244.62890625, 6287.6953125, 6330.76171875, 6373.828125, 6416.89453125, 6459.9609375, 6503.02734375,
    6546.09375, 6589.16015625, 6632.2265625, 6675.29296875, 6718.359375, 6761.42578125, 6804.4921875, 6847.55859375,
    6890.625, 6933.69140625, 6976.7578125, 7019.82421875, 7062.890625, 7105.95703125, 7149.0234375, 7192.08984375,
    7235.15625, 7278.22265625, 7321.2890625, 7364.35546875, 7407.421875, 7450.48828125, 7493.5546875, 7536.62109375,
    7579.6875, 7622.75390625, 7665.8203125, 7708.88671875, 7751.953125, 7795.01953125, 7838.0859375, 7881.15234375,
    7924.21875, 7967.28515625, 8010.3515625, 8053.41796875, 8096.484375, 8139.55078125, 8182.6171875, 8225.68359375,
    8268.75, 8311.81640625, 8354.8828125, 8397.94921875, 8441.015625, 8484.08203125, 8527.1484375, 8570.21484375,
    8613.28125, 8656.34765625, 8699.4140625, 8742.48046875, 8785.546875, 8828.61328125, 8871.6796875, 8914.74609375,
    8957.8125, 9000.87890625, 9043.9453125, 9087.01171875, 9130.078125, 9173.14453125, 9216.2109375, 9259.27734375,
    9302.34375, 9345.41015625, 9388.4765625, 9431.54296875, 9474.609375, 9517.67578125, 9560.7421875, 9603.80859375,
    9646.875, 9689.94140625, 9733.0078125, 9776.07421875, 9819.140625, 9862.20703125, 9905.2734375, 9948.33984375,
    9991.40625, 10034.47265625, 10077.5390625, 10120.60546875, 10163.671875, 10206.73828125, 10249.8046875, 10292.87109375,
    10335.9375, 10379.00390625, 10422.0703125, 10465.13671875, 10508.203125, 10551.26953125, 10594.3359375, 10637.40234375,
    10680.46875, 10723.53515625, 10766.6015625, 10809.66796875, 10852.734375, 10895.80078125, 10938.8671875, 10981.93359375,
    11025.0, 11068.06640625, 11111.1328125, 11154.19921875, 11197.265625, 11240.33203125, 11283.3984375, 11326.46484375,
    11369.53125, 11412.59765625, 11455.6640625, 11498.73046875, 11541.796875, 11584.86328125, 11627.9296875, 11670.99609375,
    11714.0625, 11757.12890625, 11800.1953125, 11843.26171875, 11886.328125, 11929.39453125, 11972.4609375, 12015.52734375,
    12058.59375, 12101.66015625, 12144.7265625, 12187.79296875, 12230.859375, 12273.92578125, 12316.9921875, 12360.05859375,
    12403.125, 12446.19140625, 12489.2578125, 12532.32421875, 12575.390625, 12618.45703125, 12661.5234375, 12704.58984375,
    12747.65625, 12790.72265625, 12833.7890625, 12876.85546875, 12919.921875, 12962.98828125, 13006.0546875, 13049.12109375,
    13092.1875, 13135.25390625, 13178.3203125, 13221.38671875, 13264.453125, 13307.51953125, 13350.5859375, 13393.65234375,
    13436.71875, 13479.78515625, 13522.8515625, 13565.91796875, 13608.984375, 13652.05078125, 13695.1171875, 13738.18359375,
    13781.25, 13824.31640625, 13867.3828125, 13910.44921875, 13953.515625, 13996.58203125, 14039.6484375, 14082.71484375,
    14125.78125, 14168.84765625, 14211.9140625, 14254.98046875, 14298.046875, 14341.11328125, 14384.1796875, 14427.24609375,
    14470.3125, 14513.37890625, 14556.4453125, 14599.51171875, 14642.578125, 14685.64453125, 14728.7109375, 14771.77734375,
    14814.84375, 14857.91015625, 14900.9765625, 14944.04296875, 14987.109375, 15030.17578125, 15073.2421875, 15116.30859375,
    15159.375, 15202.44140625, 15245.5078125, 15288.57421875, 15331.640625, 15374.70703125, 15417.7734375, 15460.83984375,
    15503.90625, 15546.97265625, 15590.0390625, 15633.10546875, 15676.171875, 15719.23828125, 15762.3046875, 15805.37109375,
    15848.4375, 15891.50390625, 15934.5703125, 15977.63671875, 16020.703125, 16063.76953125, 16106.8359375, 16149.90234375,
    16192.96875, 16236.03515625, 16279.1015625, 16322.16796875, 16365.234375, 16408.30078125, 16451.3671875, 16494.43359375,
    16537.5, 16580.56640625, 16623.6328125, 16666.69921875, 16709.765625, 16752.83203125, 16795.8984375, 16838.96484375,
    16882.03125, 16925.09765625, 16968.1640625, 17011.23046875, 17054.296875, 17097.36328125, 17140.4296875, 17183.49609375,
    17226.5625, 17269.62890625, 17312.6953125, 17355.76171875, 17398.828125, 17441.89453125, 17484.9609375, 17528.02734375,
    17571.09375, 17614.16015625, 17657.2265625, 17700.29296875, 17743.359375, 17786.42578125, 17829.4921875, 17872.55859375,
    17915.625, 17958.69140625, 18001.7578125, 18044.82421875, 18087.890625, 18130.95703125, 18174.0234375, 18217.08984375,
    18260.15625, 18303.22265625, 18346.2890625, 18389.35546875, 18432.421875, 18475.48828125, 18518.5546875, 18561.62109375,
    18604.6875, 18647.75390625, 18690.8203125, 18733.88671875, 18776.953125, 18820.01953125, 18863.0859375, 18906.15234375,
    18949.21875, 18992.28515625, 19035.3515625, 19078.41796875, 19121.484375, 19164.55078125, 19207.6171875, 19250.68359375,
    19293.75, 19336.81640625, 19379.8828125, 19422.94921875, 19466.015625, 19509.08203125, 19552.1484375, 19595.21484375,
    19638.28125, 19681.34765625, 19724.4140625, 19767.48046875, 19810.546875, 19853.61328125, 19896.6796875, 19939.74609375,
    19982.8125, 20025.87890625, 20068.9453125, 20112.01171875, 20155.078125, 20198.14453125, 20241.2109375, 20284.27734375,
    20327.34375, 20370.41015625, 20413.4765625, 20456.54296875, 20499.609375, 20542.67578125, 20585.7421875, 20628.80859375,
    20671.875, 20714.94140625, 20758.0078125, 20801.07421875, 20844.140625, 20887.20703125, 20930.2734375, 20973.33984375,
    21016.40625, 21059.47265625, 21102.5390625, 21145.60546875, 21188.671875, 21231.73828125, 21274.8046875, 21317.87109375,
    21360.9375, 21404.00390625, 21447.0703125, 21490.13671875, 21533.203125, 21576.26953125, 21619.3359375, 21662.40234375,
    21705.46875, 21748.53515625, 21791.6015625, 21834.66796875, 21877.734375, 21920.80078125, 21963.8671875, 22006.93359375};

static const xttest_reference_series series_spectrum_512_bins_seed_4_over_65536 = {.name = "spectrum_512_bins_seed_4_over_65536", .prefix = series_spectrum_512_bins_seed_4_over_65536_prefix, .prefix_count = 1024, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_spectrum_2048_bins_seed_5_prefix[4096] = {
    8.0299999999999994, 1.4099999999999999, 8.1999999999999993, 3.1000000000000001, 4.4299999999999997, 2.5899999999999999, 4.5300000000000002, 9.0299999999999994,
    2.6800000000000002, 2.0600000000000001, 1.96, 2.1800000000000002, 7.2400000000000002, 1.96, 5.6600000000000001, 9.5800000000000001,
    0.69999999999999996, 9.6099999999999994, 2.6200000000000001, 3.75, 5.9500000000000002, 9.0099999999999998, 2.6800000000000002, 3.5099999999999998,
    9.9700000000000006, 1.29, 2.4300000000000002, 5.3600000000000003, 5.21, 0.33000000000000002, 2.4900000000000002, 9.8800000000000008,
    9.6300000000000008, 0.20999999999999999, 0.02, 3.3500000000000001, 2.2799999999999998, 7.3700000000000001, 0.57999999999999996, 0.23000000000000001,
    8.0299999999999994, 0.11, 0.96999999999999997, 2.9300000000000002, 8.5500000000000007, 5.3600000000000003, 7.6699999999999999, 8.0,
    8.3800000000000008, 4.9400000000000004, 0.96999999999999997, 4.75, 3.2000000000000002, 1.51, 4.9299999999999997, 7.0099999999999998,
    1.5700000000000001, 0.41999999999999998, 0.28000000000000003, 5.3099999999999996, 3.71, 8.9100000000000001, 8.0899999999999999, 9.0600000000000005,
    1.73, 6.0999999999999996, 1.1299999999999999, 4.1600000000000001, 3.6200000000000001, 3.7599999999999998, 6.5800000000000001, 2.75,
    9.9600000000000009, 4.0999999999999996, 4.0800000000000001, 5.1100000000000003, 2.6299999999999999, 8.0800000000000001, 2.4700000000000002, 5.8600000000000003,
    8.6999999999999993, 4.0099999999999998, 8.6899999999999995, 6.3899999999999997, 0.029999999999999999, 9.0099999999999998, 0.17000000000000001, 4.9400000000000004,
    5.8600000000000003, 0.90000000000000002, 2.8599999999999999, 7.1200000000000001, 7.2599999999999998, 4.9500000000000002, 8.2200000000000006, 7.25,
    2.6600000000000001, 7.3499999999999996, 6.8099999999999996, 4.8300000000000001, 5.0999999999999996, 3.3399999999999999, 7.0899999999999999, 3.4700000000000002,
    3.5299999999999998, 4.4500000000000002, 8.5399999999999991, 9.9000000000000004, 4.4699999999999998, 6.5700000000000003, 0.27000000000000002, 8.5399999999999991,
    0.72999999999999998, 3.4199999999999999, 3.1800000000000002, 3.6299999999999999, 6.9500000000000002, 3.79, 5.8600000000000003, 6.3600000000000003,
    1.5700000000000001, 0.040000000000000001, 1.1100000000000001, 3.79, 7.4199999999999999, 1.6599999999999999, 4.2699999999999996, 0.60999999999999999,
    0.55000000000000004, 9.0600000000000005, 0.11, 8.5099999999999998, 9.2599999999999998, 1.77, 1.55, 4.4699999999999998,
    1.9299999999999999, 9.5700000000000003, 4.7699999999999996, 9.6500000000000004, 4.8200000000000003, 8.3800000000000008, 7.0, 1.6499999999999999,
    4.3799999999999999, 7.0899999999999999, 3.46, 2.8100000000000001, 0.46000000000000002, 2.4199999999999999, 8.1600000000000001, 6.9100000000000001,
    4.5899999999999999, 0.20000000000000001, 8.9700000000000006, 4.9699999999999998, 5.6299999999999999, 0.059999999999999998, 6.0099999999999998, 0.64000000000000001,
    9.8100000000000005, 6.2999999999999998, 7.3499999999999996, 1.95, 6.0300000000000002, 8.4399999999999995, 7.0099999999999998, 6.2599999999999998,
    0.029999999999999999, 5.4699999999999998, 5.0899999999999999, 9.1300000000000008, 3.0800000000000001, 7.4800000000000004, 7.9199999999999999, 4.9000000000000004,
    1.22, 4.5099999999999998, 6.21, 8.9399999999999995, 0.5, 8.8100000000000005, 3.7599999999999998, 9.4299999999999997,
    3.71, 8.2100000000000009, 0.089999999999999997, 8.2599999999999998, 3.3500000000000001, 5.0300000000000002, 8.3100000000000005, 1.3999999999999999,
    6.4900000000000002, 2.4700000000000002, 5.5099999999999998, 8.5299999999999994, 5.7999999999999998, 4.0899999999999999, 0.92000000000000004, 3.8700000000000001,
    3.2799999999999998, 2.9900000000000002, 8.3900000000000006, 1.73, 9.1500000000000004, 8.6300000000000008, 3.25, 1.8,
    9.4900000000000002, 0.75, 9.4299999999999997, 5.75, 3.8900000000000001, 0.42999999999999999, 3.3999999999999999, 8.3599999999999994,
    3.5, 0.60999999999999999, 9.4199999999999999, 7.5800000000000001, 3.1800000000000002, 4.5599999999999996, 3.0299999999999998, 0.97999999999999998,
    8.5500000000000007, 1.2, 7.6600000000000001, 9.8599999999999994, 4.4100000000000001, 6.0899999999999999, 5.96, 8.9900000000000002,
    2.7400000000000002, 8.4299999999999997, 5.5899999999999999, 3.0699999999999998, 8.3699999999999992, 3.25, 9.6300000000000008, 6.9800000000000004,
    5.9800000000000004, 7.0599999999999996, 6.29, 2.0299999999999998, 5.5999999999999996, 8.75, 6.8700000000000001, 3.0499999999999998,
    9.5700000000000003, 4.2199999999999998, 0.58999999999999997, 8.8900000000000006, 8.0399999999999991, 0.93000000000000005, 9.2799999999999994, 2.9399999999999999,
    1.53, 1.8200000000000001, 8.8900000000000006, 0.31, 0.72999999999999998, 9.5700000000000003, 3.9300000000000002, 3.6400000000000001,
    6.8600000000000003, 1.01, 6.1399999999999997, 2.54, 5.8099999999999996, 7.7199999999999998, 9.3399999999999999, 8.5199999999999996,
    4.0300000000000002, 3.8399999999999999, 5.2599999999999998, 3.46, 4.2699999999999996, 4.4199999999999999, 1.75, 3.4199999999999999,
    4.3799999999999999, 9.5999999999999996, 2.0899999999999999, 6.4800000000000004, 1.03, 2.25, 1.9199999999999999, 4.3099999999999996,
    9.5500000000000007, 1.5700000000000001, 7.1200000000000001, 0.96999999999999997, 5.0300000000000002, 1.8899999999999999, 5.1299999999999999, 4.4000000000000004,
    7.6900000000000004, 8.7699999999999996, 6.6200000000000001, 1.8899999999999999, 5.4500000000000002, 5.0499999999999998, 3.5499999999999998, 8.9800000000000004,
    0.53000000000000003, 0.96999999999999997, 3.1899999999999999, 5.4800000000000004, 8.4399999999999995, 7.3099999999999996, 6.3099999999999996, 1.04,
    1.97, 3.6099999999999999, 5.8099999999999996, 7.9199999999999999, 0.31, 3.1299999999999999, 0.26000000000000001, 9.0,
    8.7100000000000009, 2.3999999999999999, 1.3700000000000001, 1.05, 9.7699999999999996, 9.1099999999999994, 6.9400000000000004, 1.75,
    1.98, 4.6500000000000004, 0.070000000000000007, 0.32000000000000001, 4.2599999999999998, 1.8799999999999999, 6.7599999999999998, 6.8899999999999997,
    4.04, 6.29, 4.1299999999999999, 1.02, 6.7000000000000002, 3.6200000000000001, 2.27, 8.7699999999999996,
    5.8799999999999999, 8.2400000000000002, 5.6600000000000001, 1.3200000000000001, 1.79, 5.1600000000000001, 7.9699999999999998, 8.8599999999999994,
    1.8799999999999999, 5.9000000000000004, 4.8600000000000003, 8.6600000000000001, 3.77, 5.2300000000000004, 7.9199999999999999, 4.8099999999999996,
    6.9000000000000004, 5.0999999999999996, 8.1999999999999993, 7.0, 2.7400000000000002, 5.5, 6.3700000000000001, 9.2200000000000006,
    2.02, 8.8499999999999996, 9.7400000000000002, 5.9400000000000004, 7.3099999999999996, 4.6600000000000001, 3.4700000000000002, 4.6399999999999997,
    7.0099999999999998, 4.1900000000000004, 6.7199999999999998, 5.54, 6.1699999999999999, 0.91000000000000003, 0.45000000000000001, 9.3100000000000005,
    3.1800000000000002, 6.5599999999999996, 1.0600000000000001, 7.96, 6.9400000000000004, 7.9100000000000001, 2.71, 9.5600000000000005,
    5.4699999999999998, 6.4299999999999997, 8.6899999999999995, 4.3899999999999997, 0.73999999999999999, 9.0, 4.5, 6.1299999999999999,
    7.1299999999999999, 1.28, 5.7599999999999998, 5.7599999999999998, 2.5, 5.9400000000000004, 4.2800000000000002, 8.1199999999999992,
    6.3499999999999996, 0.55000000000000004, 3.0600000000000001, 2.6699999999999999, 8.1400000000000006, 9.3599999999999994, 6.4900000000000002, 2.6400000000000001,
    5.6200000000000001, 2.1600000000000001, 7.7699999999999996, 5.21, 4.9400000000000004, 9.7799999999999994, 8.7799999999999994, 7.4100000000000001,
    8.5500000000000007, 6.8600000000000003, 5.6799999999999997, 9.7699999999999996, 1.2, 7.6399999999999997, 8.5700000000000003, 0.34999999999999998,
    0.87, 4.5899999999999999, 4.3600000000000003, 8.6199999999999992, 7.3099999999999996, 0.66000000000000003, 4.6399999999999997, 2.1200000000000001,
    2.8799999999999999, 6.4100000000000001, 6.5199999999999996, 1.1200000000000001, 1.8999999999999999, 6.5700000000000003, 9.6899999999999995, 8.75,
    6.2599999999999998, 9.3900000000000006, 7.9100000000000001, 4.3700000000000001, 1.1399999999999999, 9.4299999999999997, 7.3200000000000003, 0.72999999999999998,
    8.1199999999999992, 7.7999999999999998, 4.21, 7.7999999999999998, 4.5300000000000002, 5.8899999999999997, 3.04, 6.7199999999999998,
    7.0999999999999996, 8.6600000000000001, 3.79, 2.8999999999999999, 4.9500000000000002, 7.79, 8.7400000000000002, 8.7100000000000009,
    7.54, 5.2699999999999996, 9.4800000000000004, 8.8599999999999994, 0.37, 1.6100000000000001, 7.8099999999999996, 2.3399999999999999,
    1.54, 3.52, 4.9299999999999997, 0.72999999999999998, 8.3399999999999999, 4.0499999999999998, 8.4700000000000006, 3.54,
    0.81999999999999995, 3.3399999999999999, 7.8399999999999999, 2.6899999999999999, 2.2200000000000002, 1.72, 6.25, 1.48,
    9.2899999999999991, 2.9900000000000002, 4.1500000000000004, 1.45, 7.8399999999999999, 3.25, 9.9700000000000006, 4.4000000000000004,
    1.78, 9.9399999999999995, 1.27, 8.1400000000000006, 5.1100000000000003, 6.5099999999999998, 9.0500000000000007, 4.2400000000000002,
    8.6699999999999999, 2.6400000000000001, 6.9500000000000002, 1.47, 3.5699999999999998, 3.5, 5.4900000000000002, 7.9500000000000002,
    1.1599999999999999, 4.4000000000000004, 3.6699999999999999, 7.0800000000000001, 1.1699999999999999, 3.7200000000000002, 4.8799999999999999, 5.9100000000000001,
    1.5, 5.0599999999999996, 2.3100000000000001, 0.71999999999999997, 8.1600000000000001, 0.93999999999999995, 7.3200000000000003, 8.1999999999999993,
    2.3700000000000001, 3.5499999999999998, 0.90000000000000002, 6.4800000000000004, 9.0600000000000005, 7.8200000000000003, 0.17999999999999999, 6.7000000000000002,
    9.7699999999999996, 0.92000000000000004, 5.5, 2.9399999999999999, 6.0300000000000002, 5.6900000000000004, 2.4300000000000002, 0.46999999999999997,
    0.41999999999999998, 2.75, 9.9499999999999993, 2.98, 8.6899999999999995, 6.29, 2.71, 5.96,
    7.1399999999999997, 7.2400000000000002, 9.0999999999999996, 8.9800000000000004, 1.4399999999999999, 1.4299999999999999, 6.6900000000000004, 5.6500000000000004,
    4.7300000000000004, 1.29, 8.2200000000000006, 3.1000000000000001, 6.4500000000000002, 8.0, 4.0700000000000003, 3.5099999999999998,
    0.98999999999999999, 8.9600000000000009, 3.27, 6.6500000000000004, 2.3300000000000001, 3.52, 6.7999999999999998, 7.6500000000000004,
    0.32000000000000001, 9.3100000000000005, 9.2100000000000009, 0.40999999999999998, 3.1499999999999999, 9.5299999999999994, 1.1399999999999999, 6.8600000000000003,
    8.7699999999999996, 8.5199999999999996, 8.3300000000000001, 6.4800000000000004, 3.6600000000000001, 6.9800000000000004, 5.3399999999999999, 2.0699999999999998,
    2.02, 8.1199999999999992, 0.89000000000000001, 6.0, 2.1299999999999999, 6.9000000000000004, 3.0699999999999998, 0.080000000000000002,
    2.3500000000000001, 5.5300000000000002, 9.75, 9.9100000000000001, 2.0600000000000001, 6.0899999999999999, 1.4299999999999999, 6.8099999999999996,
    9.6300000000000008, 2.8799999999999999, 3.0299999999999998, 1.26, 6.3300000000000001, 2.75, 5.7199999999999998, 1.1799999999999999,
    7.5599999999999996, 3.46, 0.040000000000000001, 8.9900000000000002, 4.96, 4.5800000000000001, 8.8800000000000008, 0.76000000000000001,
    0.66000000000000003, 9.1600000000000001, 6.4100000000000001, 1.5700000000000001, 7.0499999999999998, 6.4000000000000004, 9.5099999999999998, 2.9700000000000002,
    2.2999999999999998, 1.8300000000000001, 4.6100000000000003, 1.6799999999999999, 3.46, 0.40000000000000002, 8.7200000000000006, 4.5199999999999996,
    7.3700000000000001, 7.0700000000000003, 4.8099999999999996, 7.7800000000000002, 1.54, 4.1900000000000004, 6.4400000000000004, 8.8100000000000005,
    3.8799999999999999, 8.4100000000000001, 9.0500000000000007, 7.3700000000000001, 2.02, 2.7200000000000002, 7.0800000000000001, 4.4900000000000002,
    0.60999999999999999, 2.3799999999999999, 6.6600000000000001, 7.2000000000000002, 7.0499999999999998, 5.6600000000000001, 6.1900000000000004, 4.3399999999999999,
    6.3200000000000003, 7.5899999999999999, 5.4299999999999997, 0.19, 0.27000000000000002, 3.6299999999999999, 6.29, 5.1200000000000001,
    7.9299999999999997, 7.2199999999999998, 2.9900000000000002, 9.8300000000000001, 4.3600000000000003, 4.7999999999999998, 8.5, 9.1699999999999999,
    7.8300000000000001, 4.0800000000000001, 5.5800000000000001, 6.7400000000000002, 6.6100000000000003, 2.7000000000000002, 8.6500000000000004, 3.48,
    4.1900000000000004, 7.4699999999999998, 6.2800000000000002, 6.9900000000000002, 9.1199999999999992, 0.059999999999999998, 6.9400000000000004, 3.96,
    0.38, 7.9100000000000001, 0.20000000000000001, 6.6600000000000001, 0.029999999999999999, 3.1400000000000001, 3.98, 0.95999999999999996,
    1.4199999999999999, 3.54, 9.3499999999999996, 9.4700000000000006, 3.9199999999999999, 9.4299999999999997, 6.3399999999999999, 8.4900000000000002,
    3.75, 3.2400000000000002, 5.4699999999999998, 2.6400000000000001, 9.25, 1.9099999999999999, 4.5999999999999996, 8.1300000000000008,
    7.8499999999999996, 0.17999999999999999, 7.1299999999999999, 0.87, 2.3300000000000001, 3.5600000000000001, 1.5600000000000001, 0.02,
    7.3899999999999997, 0.089999999999999997, 4.1100000000000003, 7.5899999999999999, 8.1099999999999994, 7.1600000000000001, 0.68000000000000005, 7.4299999999999997,
    6.6900000000000004, 2.96, 5.9199999999999999, 8.4399999999999995, 7.79, 7.0300000000000002, 5.4100000000000001, 9.4299999999999997,
    2.9900000000000002, 4.1100000000000003, 5.9900000000000002, 4.8899999999999997, 4.7400000000000002, 4.2400000000000002, 5.9000000000000004, 2.3399999999999999,
    8.9100000000000001, 7.7300000000000004, 7.6299999999999999, 0.28000000000000003, 9.8599999999999994, 2.5, 8.9499999999999993, 9.4299999999999997,
    9.1699999999999999, 2.2599999999999998, 6.3799999999999999, 8.1400000000000006, 3.27, 8.6300000000000008, 3.02, 8.5999999999999996,
    4.9299999999999997, 9.25, 8.7599999999999998, 1.4199999999999999, 7.0099999999999998, 9.4900000000000002, 4.4199999999999999, 5.29,
    6.5999999999999996, 2.1800000000000002, 6.5300000000000002, 6.2699999999999996, 0.20000000000000001, 1.6100000000000001, 3.4700000000000002, 0.73999999999999999,
    2.7000000000000002, 9.5199999999999996, 8.7400000000000002, 6.2699999999999996, 4.5, 7.9000000000000004, 9.0700000000000003, 9.6199999999999992,
    5.8700000000000001, 8.3100000000000005, 4.6399999999999997, 0.38, 6.9000000000000004, 3.4100000000000001, 8.8100000000000005, 2.6400000000000001,
    8.3800000000000008, 9.7599999999999998, 8.1600000000000001, 7.0199999999999996, 5.5899999999999999, 9.0299999999999994, 5.3099999999999996, 7.7800000000000002,
    2.5299999999999998, 7.3200000000000003, 4.1500000000000004, 9.1400000000000006, 6.9400000000000004, 1.1599999999999999, 6.6600000000000001, 3.02,
    5.3200000000000003, 5.5099999999999998, 7.8499999999999996, 0.60999999999999999, 1.23, 4.1200000000000001, 6.5899999999999999, 5.4699999999999998,
    1.9399999999999999, 8.2699999999999996, 2.8300000000000001, 2.1699999999999999, 2.6000000000000001, 5.6100000000000003, 4.2699999999999996, 1.6499999999999999,
    1.8799999999999999, 6.5199999999999996, 1.9399999999999999, 8.5899999999999999, 4.5899999999999999, 5.0999999999999996, 8.5299999999999994, 5.3399999999999999,
    1.6699999999999999, 8.0899999999999999, 0.10000000000000001, 1.4199999999999999, 3.52, 3.7799999999999998, 1.75, 8.8699999999999992,
    3.54, 6.0700000000000003, 7.1299999999999999, 6.2300000000000004, 9.3699999999999992, 3.2799999999999998, 7.9500000000000002, 9.1400000000000006,
    9.6799999999999997, 9.0899999999999999, 3.3900000000000001, 6.5599999999999996, 1.2, 4.4000000000000004, 7.2699999999999996, 6.4100000000000001,
    3.6600000000000001, 0.87, 2.5299999999999998, 8.2200000000000006, 1.5600000000000001, 4.2599999999999998, 8.6799999999999997, 7.5300000000000002,
    2.7799999999999998, 1.29, 6.3600000000000003, 2.5699999999999998, 0.42999999999999999, 2.7999999999999998, 2.2200000000000002, 9.1600000000000001,
    5.2599999999999998, 8.0, 4.7199999999999998, 0.68000000000000005, 0.46999999999999997, 8.2100000000000009, 8.7200000000000006, 4.7199999999999998,
    0.87, 7.5800000000000001, 4.8600000000000003, 5.75, 3.3100000000000001, 0.37, 7.8399999999999999, 4.3499999999999996,
    7.9100000000000001, 2.8500000000000001, 8.0700000000000003, 0.28999999999999998, 3.7799999999999998, 0.080000000000000002, 8.1899999999999995, 2.0699999999999998,
    8.1099999999999994, 2.6099999999999999, 9.9900000000000002, 0.68999999999999995, 5.8399999999999999, 5.1799999999999997, 0.48999999999999999, 1.8300000000000001,
    2.98, 4.6500000000000004, 5.2699999999999996, 3.9100000000000001, 8.8800000000000008, 0.83999999999999997, 9.3200000000000003, 5.7300000000000004,
    1.48, 5.6100000000000003, 3.4900000000000002, 0.48999999999999999, 2.8700000000000001, 3.8900000000000001, 2.46, 7.4699999999999998,
    2.6499999999999999, 0.13, 4.2199999999999998, 4.4299999999999997, 7.5700000000000003, 5.1600000000000001, 6.4699999999999998, 1.8999999999999999,
    0.27000000000000002, 3.1400000000000001, 8.4700000000000006, 3.4700000000000002, 7.1799999999999997, 3.2599999999999998, 3.8199999999999998, 5.71,
    7.1299999999999999, 2.2200000000000002, 0.55000000000000004, 1.9299999999999999, 9.2200000000000006, 8.2699999999999996, 4.71, 1.02,
    6.5499999999999998, 7.0099999999999998, 0.68999999999999995, 2.6000000000000001, 3.9199999999999999, 4.0999999999999996, 0.39000000000000001, 7.4400000000000004,
    4.8799999999999999, 5.9299999999999997, 5.2999999999999998, 3.2999999999999998, 5.6399999999999997, 3.4700000000000002, 7.6299999999999999, 3.2400000000000002,
    4.6900000000000004, 6.1200000000000001, 0.55000000000000004, 8.7899999999999991, 4.4800000000000004, 1.3, 6.9900000000000002, 0.92000000000000004,
    7.5999999999999996, 9.5800000000000001, 1.0800000000000001, 8.3300000000000001, 7.29, 6.1699999999999999, 7.5499999999999998, 2.3399999999999999,
    9.3499999999999996, 6.4699999999999998, 7.5800000000000001, 7.2599999999999998, 7.5899999999999999, 3.8599999999999999, 8.0600000000000005, 5.9100000000000001,
    8.9800000000000004, 1.8, 2.7999999999999998, 6.7599999999999998, 0.95999999999999996, 8.6099999999999994, 1.55, 8.9299999999999997,
    3.7000000000000002, 0.33000000000000002, 4.8600000000000003, 5.04, 9.8699999999999992, 8.8800000000000008, 0.40999999999999998, 1.21,
    8.5800000000000001, 5.8200000000000003, 7.1900000000000004, 7.6299999999999999, 1.02, 6.5099999999999998, 4.3799999999999999, 7.4000000000000004,
    3.0800000000000001, 2.5699999999999998, 4.0899999999999999, 1.3500000000000001, 6.9000000000000004, 4.6399999999999997, 1.8, 0.68999999999999995,
    4.6699999999999999, 7.7800000000000002, 3.1499999999999999, 1.74, 7.9100000000000001, 2.48, 1.51, 7.2699999999999996,
    4.1299999999999999, 8.4000000000000004, 2.6299999999999999, 6.5800000000000001, 1.04, 2.3700000000000001, 4.3799999999999999, 2.23,
    5.9699999999999998, 7.2199999999999998, 0.14000000000000001, 7.8799999999999999, 3.1699999999999999, 6.5, 0.41999999999999998, 2.5600000000000001,
    3.4500000000000002, 0.25, 1.4399999999999999, 5.1100000000000003, 4.1900000000000004, 5.0499999999999998, 9.1600000000000001, 2.4700000000000002,
    7.7599999999999998, 1.6799999999999999, 8.8800000000000008, 6.0599999999999996, 0.34000000000000002, 8.3200000000000003, 5.9900000000000002, 2.8300000000000001,
    4.7800000000000002, 2.9399999999999999, 0.68999999999999995, 6.6500000000000004, 6.9500000000000002, 5.4800000000000004, 8.9800000000000004, 8.5399999999999991,
    6.0099999999999998, 5.21, 3.6200000000000001, 4.6100000000000003, 9.7300000000000004, 5.7300000000000004, 1.5900000000000001, 1.71,
    7.0800000000000001, 2.8199999999999998, 6.25, 7.4000000000000004, 9.7799999999999994, 7.2199999999999998, 6.4699999999999998, 1.4199999999999999,
    9.6899999999999995, 8.2899999999999991, 3.7599999999999998, 4.6900000000000004, 0.83999999999999997, 4.0199999999999996, 2.7000000000000002, 3.6099999999999999,
    8.5700000000000003, 7.5599999999999996, 7.8700000000000001, 7.8399999999999999, 0.85999999999999999, 2.1600000000000001, 3.4500000000000002, 3.21,
    0.050000000000000003, 6.3099999999999996, 1.7, 3.4399999999999999, 5.6900000000000004, 0.77000000000000002, 0.71999999999999997, 1.4099999999999999,
    2.6899999999999999, 8.8300000000000001, 7.9000000000000004, 7.4199999999999999, 9.5600000000000005, 7.5899999999999999, 2.0699999999999998, 9.4299999999999997,
    1.0800000000000001, 1.1399999999999999, 6.7599999999999998, 8.1099999999999994, 7.2000000000000002, 3.1099999999999999, 0.040000000000000001, 7.9500000000000002,
    0.64000000000000001, 7.04, 0.28999999999999998, 9.6500000000000004, 8.0399999999999991, 6.96, 0.14999999999999999, 5.5499999999999998,
    2.6000000000000001, 7.7999999999999998, 0.37, 6.5499999999999998, 4.29, 9.0500000000000007, 0.20000000000000001, 6.9699999999999998,
    1.6699999999999999, 6.4400000000000004, 2.5, 1.55, 5.4299999999999997, 2.1600000000000001, 4.7599999999999998, 1.3200000000000001,
    9.9900000000000002, 0.75, 9.3399999999999999, 5.3799999999999999, 9.1300000000000008, 5.2699999999999996, 4.3600000000000003, 5.0599999999999996,
    5.2400000000000002, 8.0199999999999996, 9.9499999999999993, 2.9500000000000002, 5.1799999999999997, 2.6800000000000002, 5.4900000000000002, 5.7999999999999998,
    8.4100000000000001, 4.6100000000000003, 8.4800000000000004, 5.7000000000000002, 6.9000000000000004, 8.5299999999999994, 4.5499999999999998, 0.10000000000000001,
    9.1199999999999992, 6.04, 3.4900000000000002, 9.4399999999999995, 4.7800000000000002, 0.54000000000000004, 1.76, 6.9100000000000001,
    7.2699999999999996, 7.9699999999999998, 6.6799999999999997, 8.2599999999999998, 2.1899999999999999, 2.8500000000000001, 0.76000000000000001, 4.3700000000000001,
    2.9399999999999999, 0.46000000000000002, 6.7400000000000002, 3.0099999999999998, 3.0, 9.9600000000000009, 3.4399999999999999, 9.6899999999999995,
    9.1899999999999995, 8.1600000000000001, 7.9400000000000004, 4.4800000000000004, 6.7400000000000002, 5.0599999999999996, 4.0199999999999996, 5.9199999999999999,
    8.3900000000000006, 1.3300000000000001, 2.3199999999999998, 1.28, 3.25, 9.2200000000000006, 2.3199999999999998, 6.1699999999999999,
    9.2699999999999996, 4.5899999999999999, 5.8899999999999997, 8.0, 5.7699999999999996, 5.9100000000000001, 0.58999999999999997, 1.98,
    3.5099999999999998, 0.39000000000000001, 4.5, 5.8300000000000001, 6.0700000000000003, 0.31, 7.0899999999999999, 1.8600000000000001,
    1.49, 2.48, 3.3300000000000001, 3.3199999999999998, 3.4399999999999999, 6.0999999999999996, 3.8599999999999999, 5.7599999999999998,
    9.1199999999999992, 9.75, 2.1899999999999999, 6.3499999999999996, 9.9900000000000002, 1.73, 0.92000000000000004, 0.46999999999999997,
    2.4700000000000002, 0.47999999999999998, 3.0600000000000001, 2.71, 8.3900000000000006, 6.0099999999999998, 1.45, 6.3499999999999996,
    1.51, 5.5899999999999999, 0.65000000000000002, 6.3899999999999997, 0.67000000000000004, 1.2, 9.9399999999999995, 3.5099999999999998,
    4.75, 9.9199999999999999, 8.2300000000000004, 2.3700000000000001, 4.29, 7.71, 4.4400000000000004, 1.6000000000000001,
    3.3199999999999998, 5.1900000000000004, 3.7400000000000002, 3.21, 5.4500000000000002, 1.24, 8.0999999999999996, 5.9699999999999998,
    4.8300000000000001, 3.0, 5.5099999999999998, 0.96999999999999997, 5.7599999999999998, 7.5599999999999996, 2.71, 0.92000000000000004,
    7.5599999999999996, 8.6899999999999995, 1.73, 3.3300000000000001, 6.1900000000000004, 1.75, 0.40000000000000002, 8.3800000000000008,
    2.0299999999999998, 6.8099999999999996, 8.4000000000000004, 1.25, 4.1600000000000001, 0.82999999999999996, 3.2000000000000002, 9.0999999999999996,
    3.7200000000000002, 8.9700000000000006, 3.6499999999999999, 2.7200000000000002, 8.6600000000000001, 1.49, 7.46, 8.5700000000000003,
    5.6900000000000004, 3.5899999999999999, 7.2199999999999998, 6.3899999999999997, 5.8700000000000001, 5.3300000000000001, 4.79, 7.5300000000000002,
    2.6200000000000001, 5.6600000000000001, 8.2699999999999996, 1.04, 5.8099999999999996, 6.9199999999999999, 1.8300000000000001, 9.8699999999999992,
    5.6399999999999997, 8.0899999999999999, 0.98999999999999999, 8.6400000000000006, 7.25, 3.3999999999999999, 2.1600000000000001, 8.5199999999999996,
    5.21, 9.8300000000000001, 5.2999999999999998, 7.4900000000000002, 4.9400000000000004, 2.0499999999999998, 3.6600000000000001, 5.0099999999999998,
    8.6300000000000008, 5.5300000000000002, 2.4300000000000002, 7.6200000000000001, 0.67000000000000004, 8.0999999999999996, 0.78000000000000003, 2.9500000000000002,
    1.0, 3.0899999999999999, 8.3100000000000005, 8.2100000000000009, 8.1500000000000004, 0.10000000000000001, 5.0499999999999998, 3.2799999999999998,
    6.1900000000000004, 1.0, 5.0099999999999998, 1.05, 2.5099999999999998, 7.0899999999999999, 3.6699999999999999, 5.8200000000000003,
    2.5800000000000001, 9.0800000000000001, 5.46, 5.1799999999999997, 3.8599999999999999, 6.6100000000000003, 9.5399999999999991, 0.94999999999999996,
    1.05, 8.6600000000000001, 6.0800000000000001, 0.080000000000000002, 4.3700000000000001, 0.84999999999999998, 5.6500000000000004, 9.1500000000000004,
    4.6500000000000004, 3.8500000000000001, 1.8500000000000001, 1.1100000000000001, 5.2999999999999998, 6.5800000000000001, 1.26, 8.8499999999999996,
    5.5800000000000001, 8.8000000000000007, 9.5700000000000003, 6.4199999999999999, 8.5299999999999994, 9.7899999999999991, 1.8999999999999999, 1.47,
    7.04, 4.1200000000000001, 1.6100000000000001, 7.4699999999999998, 3.9300000000000002, 6.1600000000000001, 9.2799999999999994, 4.3399999999999999,
    9.7100000000000009, 8.4199999999999999, 0.17000000000000001, 8.2699999999999996, 6.9100000000000001, 1.24, 2.25, 9.0299999999999994,
    2.3500000000000001, 8.2799999999999994, 7.4299999999999997, 0.19, 0.76000000000000001, 4.4900000000000002, 0.32000000000000001, 4.3200000000000003,
    3.3700000000000001, 9.2699999999999996, 4.5899999999999999, 7.4800000000000004, 4.7199999999999998, 9.9100000000000001, 8.8399999999999999, 0.050000000000000003,
    8.6799999999999997, 1.8500000000000001, 1.6100000000000001, 3.1299999999999999, 2.1000000000000001, 3.3100000000000001, 9.8699999999999992, 1.29,
    3.2000000000000002, 0.62, 0.23999999999999999, 1.3100000000000001, 3.6899999999999999, 1.72, 1.6799999999999999, 0.20999999999999999,
    6.3200000000000003, 6.9199999999999999, 7.2800000000000002, 0.78000000000000003, 6.7999999999999998, 4.79, 3.4399999999999999, 0.23999999999999999,
    0.44, 5.9299999999999997, 3.0, 8.1600000000000001, 1.72, 3.79, 1.5600000000000001, 1.1499999999999999,
    3.8100000000000001, 2.8999999999999999, 0.91000000000000003, 0.60999999999999999, 4.9000000000000004, 0.34000000000000002, 5.0700000000000003, 1.3200000000000001,
    9.9100000000000001, 7.75, 9.7799999999999994, 9.5800000000000001, 3.6800000000000002, 4.0700000000000003, 2.27, 2.7599999999999998,
    2.9500000000000002, 0.92000000000000004, 8.6799999999999997, 1.01, 1.8100000000000001, 8.7200000000000006, 8.3100000000000005, 6.8600000000000003,
    5.21, 6.2199999999999998, 3.98, 8.2599999999999998, 7.9800000000000004, 4.4699999999999998, 0.48999999999999999, 0.37,
    3.3500000000000001, 8.2300000000000004, 1.8100000000000001, 4.3799999999999999, 2.5099999999999998, 0.35999999999999999, 3.4900000000000002, 0.54000000000000004,
    4.7999999999999998, 9.0299999999999994, 7.96, 6.9100000000000001, 3.5899999999999999, 1.0, 2.6000000000000001, 0.81000000000000005,
    5.1799999999999997, 7.6100000000000003, 7.2599999999999998, 4.8099999999999996, 6.2300000000000004, 8.6300000000000008, 1.1299999999999999, 8.3499999999999996,
    4.7400000000000002, 6.8399999999999999, 3.3700000000000001, 2.7799999999999998, 8.1400000000000006, 7.9800000000000004, 9.5199999999999996, 8.9700000000000006,
    2.7400000000000002, 1.77, 5.4500000000000002, 8.9100000000000001, 8.0600000000000005, 9.2899999999999991, 7.0199999999999996, 3.6000000000000001,
    8.1999999999999993, 3.1699999999999999, 1.6499999999999999, 0.10000000000000001, 8.4399999999999995, 8.1999999999999993, 2.6600000000000001, 2.8500000000000001,
    1.1399999999999999, 1.22, 1.76, 3.0699999999999998, 9.7300000000000004, 7.0999999999999996, 2.2200000000000002, 8.1199999999999992,
    6.8600000000000003, 4.7800000000000002, 0.63, 6.1100000000000003, 4.54, 2.75, 4.1299999999999999, 1.8100000000000001,
    3.6299999999999999, 5.6900000000000004, 8.8800000000000008, 5.5999999999999996, 1.6899999999999999, 6.3200000000000003, 5.5999999999999996, 8.9499999999999993,
    6.9299999999999997, 1.99, 3.5800000000000001, 6.8200000000000003, 7.7000000000000002, 9.8399999999999999, 1.3, 2.7200000000000002,
    6.6699999999999999, 2.5600000000000001, 9.6799999999999997, 2.8799999999999999, 2.3100000000000001, 9.7200000000000006, 0.32000000000000001, 8.4499999999999993,
    9.0500000000000007, 1.54, 0.80000000000000004, 5.6799999999999997, 5.3600000000000003, 8.1899999999999995, 6.7000000000000002, 5.0899999999999999,
    4.0599999999999996, 0.029999999999999999, 8.2899999999999991, 9.8300000000000001, 1.8999999999999999, 0.90000000000000002, 1.52, 7.21,
    0.71999999999999997, 2.21, 5.8200000000000003, 2.98, 0.95999999999999996, 1.9399999999999999, 9.0999999999999996, 0.67000000000000004,
    9.2699999999999996, 6.8899999999999997, 0.47999999999999998, 2.6499999999999999, 8.8200000000000003, 8.1300000000000008, 5.1900000000000004, 8.4800000000000004,
    5.9900000000000002, 8.4100000000000001, 5.7000000000000002, 5.1500000000000004, 0.68000000000000005, 0.52000000000000002, 7.1900000000000004, 9.3100000000000005,
    6.7000000000000002, 3.02, 3.8100000000000001, 9.5299999999999994, 7.1699999999999999, 6.9699999999999998, 8.8900000000000006, 8.3200000000000003,
    6.25, 4.1500000000000004, 1.6399999999999999, 1.76, 8.3399999999999999, 0.35999999999999999, 2.52, 3.1400000000000001,
    6.2800000000000002, 4.8700000000000001, 4.5099999999999998, 0.31, 9.1799999999999997, 2.8300000000000001, 9.6400000000000006, 6.0899999999999999,
    0.070000000000000007, 2.5, 9.9499999999999993, 4.9699999999999998, 2.0299999999999998, 6.5, 1.8899999999999999, 6.9900000000000002,
    3.2200000000000002, 6.6600000000000001, 2.1699999999999999, 0.93000000000000005, 5.8099999999999996, 8.0700000000000003, 3.29, 1.1499999999999999,
    6.5499999999999998, 8.0899999999999999, 8.3699999999999992, 9.8100000000000005, 8.6999999999999993, 4.0099999999999998, 8.4100000000000001, 0.17000000000000001,
    2.4399999999999999, 9.8699999999999992, 6.25, 1.98, 5.1799999999999997, 9.1699999999999999, 8.7699999999999996, 2.6600000000000001,
    7.4800000000000004, 5.8700000000000001, 5.8700000000000001, 5.6699999999999999, 1.99, 0.75, 4.6200000000000001, 1.2,
    8.2699999999999996, 9.25, 0.64000000000000001, 3.6000000000000001, 4.8099999999999996, 1.75, 1.72, 7.5300000000000002,
    5.04, 2.9199999999999999, 0.46000000000000002, 9.5199999999999996, 1.5700000000000001, 8.4700000000000006, 7.4299999999999997, 0.89000000000000001,
    0.19, 3.1699999999999999, 4.2000000000000002, 0.60999999999999999, 0.71999999999999997, 5.4100000000000001, 8.0999999999999996, 3.96,
    7.6699999999999999, 4.5599999999999996, 5.25, 9.1899999999999995, 6.8200000000000003, 7.0899999999999999, 2.23, 7.7999999999999998,
    7.8899999999999997, 6.7400000000000002, 9.0299999999999994, 4.2300000000000004, 6.7000000000000002, 7.6100000000000003, 4.9199999999999999, 3.0499999999999998,
    1.6899999999999999, 5.9299999999999997, 3.75, 1.4299999999999999, 9.6699999999999999, 1.75, 0.56999999999999995, 0.52000000000000002,
    0.34000000000000002, 8.7799999999999994, 2.3999999999999999, 6.6399999999999997, 3.2400000000000002, 7.6699999999999999, 1.8400000000000001, 6.1500000000000004,
    4.5599999999999996, 9.3100000000000005, 6.7000000000000002, 4.4000000000000004, 8.4600000000000009, 1.8500000000000001, 9.9299999999999997, 2.8999999999999999,
    4.6299999999999999, 5.0700000000000003, 5.8700000000000001, 7.0300000000000002, 7.9199999999999999, 0.47999999999999998, 1.5900000000000001, 7.8300000000000001,
    2.71, 9.2400000000000002, 1.3400000000000001, 7.6500000000000004, 4.5800000000000001, 1.1299999999999999, 4.8099999999999996, 6.1200000000000001,
    1.8999999999999999, 1.3600000000000001, 5.46, 7.4100000000000001, 2.3100000000000001, 5.1299999999999999, 8.4900000000000002, 2.52,
    5.75, 6.9800000000000004, 3.9300000000000002, 4.7000000000000002, 1.45, 4.6100000000000003, 2.25, 6.5,
    5.6600000000000001, 8.0, 1.1499999999999999, 8.5999999999999996, 3.3500000000000001, 8.2599999999999998, 8.4700000000000006, 3.54,
    5.8600000000000003, 5.2000000000000002, 5.5300000000000002, 4.5999999999999996, 0.44, 8.8399999999999999, 2.3799999999999999, 3.9300000000000002,
    6.3499999999999996, 2.5699999999999998, 3.4399999999999999, 7.1200000000000001, 5.0700000000000003, 7.1500000000000004, 3.4500000000000002, 4.9800000000000004,
    9.0700000000000003, 8.9199999999999999, 3.3500000000000001, 9.2100000000000009, 5.96, 1.6200000000000001, 1.48, 4.6900000000000004,
    0.45000000000000001, 7.6900000000000004, 9.5399999999999991, 6.2699999999999996, 8.6099999999999994, 4.1699999999999999, 0.53000000000000003, 6.0499999999999998,
    9.8900000000000006, 1.73, 2.1800000000000002, 1.99, 9.8000000000000007, 4.1600000000000001, 2.0899999999999999, 7.4699999999999998,
    5.3700000000000001, 5.7400000000000002, 2.73, 6.1299999999999999, 8.8200000000000003, 4.5099999999999998, 6.3399999999999999, 3.7599999999999998,
    5.9199999999999999, 2.2599999999999998, 8.8100000000000005, 3.3399999999999999, 0.17000000000000001, 7.1600000000000001, 8.1199999999999992, 4.4000000000000004,
    0.5, 0.14999999999999999, 7.04, 1.0900000000000001, 5.3700000000000001, 3.2599999999999998, 1.8899999999999999, 8.6799999999999997,
    9.8399999999999999, 8.5, 0.66000000000000003, 5.7999999999999998, 0.35999999999999999, 0.67000000000000004, 2.3399999999999999, 3.6800000000000002,
    0.23999999999999999, 3.4300000000000002, 5.8899999999999997, 6.2699999999999996, 7.21, 8.5999999999999996, 6.0099999999999998, 8.8900000000000006,
    6.6699999999999999, 0.10000000000000001, 6.5599999999999996, 0.45000000000000001, 2.7000000000000002, 0.53000000000000003, 6.8200000000000003, 8.6699999999999999,
    6.7999999999999998, 3.1800000000000002, 7.6100000000000003, 0.51000000000000001, 4.1799999999999997, 6.0499999999999998, 1.48, 6.9000000000000004,
    8.8800000000000008, 5.7199999999999998, 6.6299999999999999, 3.8799999999999999, 2.4500000000000002, 0.089999999999999997, 2.0099999999999998, 2.9700000000000002,
    6.96, 8.75, 5.9800000000000004, 8.0700000000000003, 9.5999999999999996, 4.7699999999999996, 6.79, 9.7400000000000002,
    6.0899999999999999, 8.5600000000000005, 5.3300000000000001, 3.3799999999999999, 1.1100000000000001, 8.7300000000000004, 5.8700000000000001, 4.79,
    9.1199999999999992, 1.5, 8.3499999999999996, 0.38, 5.8200000000000003, 4.5999999999999996, 5.8499999999999996, 3.02,
    3.02, 9.4199999999999999, 4.4900000000000002, 5.5499999999999998, 5.04, 7.3899999999999997, 8.6600000000000001, 0.10000000000000001,
    3.2799999999999998, 9.3599999999999994, 9.5500000000000007, 6.3600000000000003, 2.1200000000000001, 0.35999999999999999, 6.9699999999999998, 1.1699999999999999,
    4.7999999999999998, 1.1899999999999999, 4.7699999999999996, 2.8500000000000001, 2.1000000000000001, 0.040000000000000001, 0.23999999999999999, 3.5299999999999998,
    6.6200000000000001, 1.8600000000000001, 7.7800000000000002, 2.1899999999999999, 3.7599999999999998, 1.72, 7.5999999999999996, 8.0,
    6.46, 1.2, 2.6000000000000001, 0.84999999999999998, 1.24, 7.2699999999999996, 3.1600000000000001, 3.54,
    1.7, 1.1299999999999999, 8.4100000000000001, 2.2200000000000002, 3.9199999999999999, 3.1200000000000001, 3.98, 9.9399999999999995,
    8.0600000000000005, 5.6200000000000001, 9.2799999999999994, 9.2300000000000004, 6.6500000000000004, 8.1600000000000001, 5.0599999999999996, 5.3899999999999997,
    0.47999999999999998, 0.46999999999999997, 5.8700000000000001, 8.6300000000000008, 8.9900000000000002, 9.3399999999999999, 8.9600000000000009, 7.96,
    3.6299999999999999, 4.46, 6.79, 9.6699999999999999, 4.6699999999999999, 7.7400000000000002, 4.9900000000000002, 4.5099999999999998,
    7.54, 9.4199999999999999, 0.85999999999999999, 2.5499999999999998, 4.25, 2.04, 0.32000000000000001, 0.26000000000000001,
    4.04, 2.8399999999999999, 5.0999999999999996, 5.1500000000000004, 5.8799999999999999, 4.6799999999999997, 0.91000000000000003, 7.5599999999999996,
    7.0700000000000003, 5.8099999999999996, 3.5699999999999998, 9.5500000000000007, 3.3199999999999998, 9.5800000000000001, 8.3900000000000006, 3.4199999999999999,
    7.75, 5.7800000000000002, 6.29, 8.0800000000000001, 3.9700000000000002, 4.6100000000000003, 5.1100000000000003, 0.51000000000000001,
    1.47, 6.5599999999999996, 1.49, 2.5, 3.1000000000000001, 0.55000000000000004, 0.52000000000000002, 4.1900000000000004,
    0.87, 5.7699999999999996, 5.1100000000000003, 8.1699999999999999, 3.1800000000000002, 4.4199999999999999, 1.5900000000000001, 5.4400000000000004,
    0.0, 10.7666015625, 21.533203125, 32.2998046875, 43.06640625, 53.8330078125, 64.599609375, 75.3662109375,
    86.1328125, 96.8994140625, 107.666015625, 118.4326171875, 129.19921875, 139.9658203125, 150.732421875, 161.4990234375,
    172.265625, 183.0322265625, 193.798828125, 204.5654296875, 215.33203125, 226.0986328125, 236.865234375, 247.6318359375,
    258.3984375, 269.1650390625, 279.931640625, 290.6982421875, 301.46484375, 312.2314453125, 322.998046875, 333.7646484375,
    344.53125, 355.2978515625, 366.064453125, 376.8310546875, 387.59765625, 398.3642578125, 409.130859375, 419.8974609375,
    430.6640625, 441.4306640625, 452.197265625, 462.9638671875, 473.73046875, 484.4970703125, 495.263671875, 506.0302734375,
    516.796875, 527.5634765625, 538.330078125, 549.0966796875, 559.86328125, 570.6298828125, 581.396484375, 592.1630859375,
    602.9296875, 613.6962890625, 624.462890625, 635.2294921875, 645.99609375, 656.7626953125, 667.529296875, 678.2958984375,
    689.0625, 699.8291015625, 710.595703125, 721.3623046875, 732.12890625, 742.8955078125, 753.662109375, 764.4287109375,
    775.1953125, 785.9619140625, 796.728515625, 807.4951171875, 818.26171875, 829.0283203125, 839.794921875, 850.5615234375,
    861.328125, 872.0947265625, 882.861328125, 893.6279296875, 904.39453125, 915.1611328125, 925.927734375, 936.6943359375,
    947.4609375, 958.2275390625, 968.994140625, 979.7607421875, 990.52734375, 1001.2939453125, 1012.060546875, 1022.8271484375,
    1033.59375, 1044.3603515625, 1055.126953125, 1065.8935546875, 1076.66015625, 1087.4267578125, 1098.193359375, 1108.9599609375,
    1119.7265625, 1130.4931640625, 1141.259765625, 1152.0263671875, 1162.79296875, 1173.5595703125, 1184.326171875, 1195.0927734375,
    1205.859375, 1216.6259765625, 1227.392578125, 1238.1591796875, 1248.92578125, 1259.6923828125, 1270.458984375, 1281.2255859375,
    1291.9921875, 1302.7587890625, 1313.525390625, 1324.2919921875, 1335.05859375, 1345.8251953125, 1356.591796875, 1367.3583984375,
    1378.125, 1388.8916015625, 1399.658203125, 1410.4248046875, 1421.19140625, 1431.9580078125, 1442.724609375, 1453.4912109375,
    1464.2578125, 1475.0244140625, 1485.791015625, 1496.5576171875, 1507.32421875, 1518.0908203125, 1528.857421875, 1539.6240234375,
    1550.390625, 1561.1572265625, 1571.923828125, 1582.6904296875, 1593.45703125, 1604.2236328125, 1614.990234375, 1625.7568359375,
    1636.5234375, 1647.2900390625, 1658.056640625, 1668.8232421875, 1679.58984375, 1690.3564453125, 1701.123046875, 1711.8896484375,
    1722.65625, 1733.4228515625, 1744.189453125, 1754.9560546875, 1765.72265625, 1776.4892578125, 1787.255859375, 1798.0224609375,
    1808.7890625, 1819.5556640625, 1830.322265625, 1841.0888671875, 1851.85546875, 1862.6220703125, 1873.388671875, 1884.1552734375,
    1894.921875, 1905.6884765625, 1916.455078125, 1927.2216796875, 1937.98828125, 1948.7548828125, 1959.521484375, 1970.2880859375,
    1981.0546875, 1991.8212890625, 2002.587890625, 2013.3544921875, 2024.12109375, 2034.8876953125, 2045.654296875, 2056.4208984375,
    2067.1875, 2077.9541015625, 2088.720703125, 2099.4873046875, 2110.25390625, 2121.0205078125, 2131.787109375, 2142.5537109375,
    2153.3203125, 2164.0869140625, 2174.853515625, 2185.6201171875, 2196.38671875, 2207.1533203125, 2217.919921875, 2228.6865234375,
    2239.453125, 2250.2197265625, 2260.986328125, 2271.7529296875, 2282.51953125, 2293.2861328125, 2304.052734375, 2314.8193359375,
    2325.5859375, 2336.3525390625, 2347.119140625, 2357.8857421875, 2368.65234375, 2379.4189453125, 2390.185546875, 2400.9521484375,
    2411.71875, 2422.4853515625, 2433.251953125, 2444.0185546875, 2454.78515625, 2465.5517578125, 2476.318359375, 2487.0849609375,
    2497.8515625, 2508.6181640625, 2519.384765625, 2530.1513671875, 2540.91796875, 2551.6845703125, 2562.451171875, 2573.2177734375,
    2583.984375, 2594.7509765625, 2605.517578125, 2616.2841796875, 2627.05078125, 2637.8173828125, 2648.583984375, 2659.3505859375,
    2670.1171875, 2680.8837890625, 2691.650390625, 2702.4169921875, 2713.18359375, 2723.9501953125, 2734.716796875, 2745.4833984375,
    2756.25, 2767.0166015625, 2777.783203125, 2788.5498046875, 2799.31640625, 2810.0830078125, 2820.849609375, 2831.6162109375,
    2842.3828125, 2853.1494140625, 2863.916015625, 2874.6826171875, 2885.44921875, 2896.2158203125, 2906.982421875, 2917.7490234375,
    2928.515625, 2939.2822265625, 2950.048828125, 2960.8154296875, 2971.58203125, 2982.3486328125, 2993.115234375, 3003.8818359375,
    3014.6484375, 3025.4150390625, 3036.181640625, 3046.9482421875, 3057.71484375, 3068.4814453125, 3079.248046875, 3090.0146484375,
    3100.78125, 3111.5478515625, 3122.314453125, 3133.0810546875, 3143.84765625, 3154.6142578125, 3165.380859375, 3176.1474609375,
    3186.9140625, 3197.6806640625, 3208.447265625, 3219.2138671875, 3229.98046875, 3240.7470703125, 3251.513671875, 3262.2802734375,
    3273.046875, 3283.8134765625, 3294.580078125, 3305.3466796875, 3316.11328125, 3326.8798828125, 3337.646484375, 3348.4130859375,
    3359.1796875, 3369.9462890625, 3380.712890625, 3391.4794921875, 3402.24609375, 3413.0126953125, 3423.779296875, 3434.5458984375,
    3445.3125, 3456.0791015625, 3466.845703125, 3477.6123046875, 3488.37890625, 3499.1455078125, 3509.912109375, 3520.6787109375,
    3531.4453125, 3542.2119140625, 3552.978515625, 3563.7451171875, 3574.51171875, 3585.2783203125, 3596.044921875, 3606.8115234375,
    3617.578125, 3628.3447265625, 3639.111328125, 3649.8779296875, 3660.64453125, 3671.4111328125, 3682.177734375, 3692.9443359375,
    3703.7109375, 3714.4775390625, 3725.244140625, 3736.0107421875, 3746.77734375, 3757.5439453125, 3768.310546875, 3779.0771484375,
    3789.84375, 3800.6103515625, 3811.376953125, 3822.1435546875, 3832.91015625, 3843.6767578125, 3854.443359375, 3865.2099609375,
    3875.9765625, 3886.7431640625, 3897.509765625, 3908.2763671875, 3919.04296875, 3929.8095703125, 3940.576171875, 3951.3427734375,
    3962.109375, 3972.8759765625, 3983.642578125, 3994.4091796875, 4005.17578125, 4015.9423828125, 4026.708984375, 4037.4755859375,
    4048.2421875, 4059.0087890625, 4069.775390625, 4080.5419921875, 4091.30859375, 4102.0751953125, 4112.841796875, 4123.6083984375,
    4134.375, 4145.1416015625, 4155.908203125, 4166.6748046875, 4177.44140625, 4188.2080078125, 4198.974609375, 4209.7412109375,
    4220.5078125, 4231.2744140625, 4242.041015625, 4252.8076171875, 4263.57421875, 4274.3408203125, 4285.107421875, 4295.8740234375,
    4306.640625, 4317.4072265625, 4328.173828125, 4338.9404296875, 4349.70703125, 4360.4736328125, 4371.240234375, 4382.0068359375,
    4392.7734375, 4403.5400390625, 4414.306640625, 4425.0732421875, 4435.83984375, 4446.6064453125, 4457.373046875, 4468.1396484375,
    4478.90625, 4489.6728515625, 4500.439453125, 4511.2060546875, 4521.97265625, 4532.7392578125, 4543.505859375, 4554.2724609375,
    4565.0390625, 4575.8056640625, 4586.572265625, 4597.3388671875, 4608.10546875, 4618.8720703125, 4629.638671875, 4640.4052734375,
    4651.171875, 4661.9384765625, 4672.705078125, 4683.4716796875, 4694.23828125, 4705.0048828125, 4715.771484375, 4726.5380859375,
    4737.3046875, 4748.0712890625, 4758.837890625, 4769.6044921875, 4780.37109375, 4791.1376953125, 4801.904296875, 4812.6708984375,
    4823.4375, 4834.2041015625, 4844.970703125, 4855.7373046875, 4866.50390625, 4877.2705078125, 4888.037109375, 4898.8037109375,
    4909.5703125, 4920.3369140625, 4931.103515625, 4941.8701171875, 4952.63671875, 4963.4033203125, 4974.169921875, 4984.9365234375,
    4995.703125, 5006.4697265625, 5017.236328125, 5028.0029296875, 5038.76953125, 5049.5361328125, 5060.302734375, 5071.0693359375,
    5081.8359375, 5092.6025390625, 5103.369140625, 5114.1357421875, 5124.90234375, 5135.6689453125, 5146.435546875, 5157.2021484375,
    5167.96875, 5178.7353515625, 5189.501953125, 5200.2685546875, 5211.03515625, 5221.8017578125, 5232.568359375, 5243.3349609375,
    5254.1015625, 5264.8681640625, 5275.634765625, 5286.4013671875, 5297.16796875, 5307.9345703125, 5318.701171875, 5329.4677734375,
    5340.234375, 5351.0009765625, 5361.767578125, 5372.5341796875, 5383.30078125, 5394.0673828125, 5404.833984375, 5415.6005859375,
    5426.3671875, 5437.1337890625, 5447.900390625, 5458.6669921875, 5469.43359375, 5480.2001953125, 5490.966796875, 5501.7333984375,
    5512.5, 5523.2666015625, 5534.033203125, 5544.7998046875, 5555.56640625, 5566.3330078125, 5577.099609375, 5587.8662109375,
    5598.6328125, 5609.3994140625, 5620.166015625, 5630.9326171875, 5641.69921875, 5652.4658203125, 5663.232421875, 5673.9990234375,
    5684.765625, 5695.5322265625, 5706.298828125, 5717.0654296875, 5727.83203125, 5738.5986328125, 5749.365234375, 5760.1318359375,
    5770.8984375, 5781.6650390625, 5792.431640625, 5803.1982421875, 5813.96484375, 5824.7314453125, 5835.498046875, 5846.2646484375,
    5857.03125, 5867.7978515625, 5878.564453125, 5889.3310546875, 5900.09765625, 5910.8642578125, 5921.630859375, 5932.3974609375,
    5943.1640625, 5953.9306640625, 5964.697265625, 5975.4638671875, 5986.23046875, 5996.9970703125, 6007.763671875, 6018.5302734375,
    6029.296875, 6040.0634765625, 6050.830078125, 6061.5966796875, 6072.36328125, 6083.1298828125, 6093.896484375, 6104.6630859375,
    6115.4296875, 6126.1962890625, 6136.962890625, 6147.7294921875, 6158.49609375, 6169.2626953125, 6180.029296875, 6190.7958984375,
    6201.5625, 6212.3291015625, 6223.095703125, 6233.8623046875, 6244.62890625, 6255.3955078125, 6266.162109375, 6276.9287109375,
    6287.6953125, 6298.4619140625, 6309.228515625, 6319.9951171875, 6330.76171875, 6341.5283203125, 6352.294921875, 6363.0615234375,
    6373.828125, 6384.5947265625, 6395.361328125, 6406.1279296875, 6416.89453125, 6427.6611328125, 6438.427734375, 6449.1943359375,
    6459.9609375, 6470.7275390625, 6481.494140625, 6492.2607421875, 6503.02734375, 6513.7939453125, 6524.560546875, 6535.3271484375,
    6546.09375, 6556.8603515625, 6567.626953125, 6578.3935546875, 6589.16015625, 6599.9267578125, 6610.693359375, 6621.4599609375,
    6632.2265625, 6642.9931640625, 6653.759765625, 6664.5263671875, 6675.29296875, 6686.0595703125, 6696.826171875, 6707.5927734375,
    6718.359375, 6729.1259765625, 6739.892578125, 6750.6591796875, 6761.42578125, 6772.1923828125, 6782.958984375, 6793.7255859375,
    6804.4921875, 6815.2587890625, 6826.025390625, 6836.7919921875, 6847.55859375, 6858.3251953125, 6869.091796875, 6879.8583984375,
    6890.625, 6901.3916015625, 6912.158203125, 6922.9248046875, 6933.69140625, 6944.4580078125, 6955.224609375, 6965.9912109375,
    6976.7578125, 6987.5244140625, 6998.291015625, 7009.0576171875, 7019.82421875, 7030.5908203125, 7041.357421875, 7052.1240234375,
    7062.890625, 7073.6572265625, 7084.423828125, 7095.1904296875, 7105.95703125, 7116.7236328125, 7127.490234375, 7138.2568359375,
    7149.0234375, 7159.7900390625, 7170.556640625, 7181.3232421875, 7192.08984375, 7202.8564453125, 7213.623046875, 7224.3896484375,
    7235.15625, 7245.9228515625, 7256.689453125, 7267.4560546875, 7278.22265625, 7288.9892578125, 7299.755859375, 7310.5224609375,
    7321.2890625, 7332.0556640625, 7342.822265625, 7353.5888671875, 7364.35546875, 7375.1220703125, 7385.888671875, 7396.6552734375,
    7407.421875, 7418.1884765625, 7428.955078125, 7439.7216796875, 7450.48828125, 7461.2548828125, 7472.021484375, 7482.7880859375,
    7493.5546875, 7504.3212890625, 7515.087890625, 7525.8544921875, 7536.62109375, 7547.3876953125, 7558.154296875, 7568.9208984375,
    7579.6875, 7590.4541015625, 7601.220703125, 7611.9873046875, 7622.75390625, 7633.5205078125, 7644.287109375, 7655.0537109375,
    7665.8203125, 7676.5869140625, 7687.353515625, 7698.1201171875, 7708.88671875, 7719.6533203125, 7730.419921875, 7741.1865234375,
    7751.953125, 7762.7197265625, 7773.486328125, 7784.2529296875, 7795.01953125, 7805.7861328125, 7816.552734375, 7827.3193359375,
    7838.0859375, 7848.8525390625, 7859.619140625, 7870.3857421875, 7881.15234375, 7891.9189453125, 7902.685546875, 7913.4521484375,
    7924.21875, 7934.9853515625, 7945.751953125, 7956.5185546875, 7967.28515625, 7978.0517578125, 7988.818359375, 7999.5849609375,
    8010.3515625, 8021.1181640625, 8031.884765625, 8042.6513671875, 8053.41796875, 8064.1845703125, 8074.951171875, 8085.7177734375,
    8096.484375, 8107.2509765625, 8118.017578125, 8128.7841796875, 8139.55078125, 8150.3173828125, 8161.083984375, 8171.8505859375,
    8182.6171875, 8193.3837890625, 8204.150390625, 8214.9169921875, 8225.68359375, 8236.4501953125, 8247.216796875, 8257.9833984375,
    8268.75, 8279.5166015625, 8290.283203125, 8301.0498046875, 8311.81640625, 8322.5830078125, 8333.349609375, 8344.1162109375,
    8354.8828125, 8365.6494140625, 8376.416015625, 8387.1826171875, 8397.94921875, 8408.7158203125, 8419.482421875, 8430.2490234375,
    8441.015625, 8451.7822265625, 8462.548828125, 8473.3154296875, 8484.08203125, 8494.8486328125, 8505.615234375, 8516.3818359375,
    8527.1484375, 8537.9150390625, 8548.681640625, 8559.4482421875, 8570.21484375, 8580.9814453125, 8591.748046875, 8602.5146484375,
    8613.28125, 8624.0478515625, 8634.814453125, 8645.5810546875, 8656.34765625, 8667.1142578125, 8677.880859375, 8688.6474609375,
    8699.4140625, 8710.1806640625, 8720.947265625, 8731.7138671875, 8742.48046875, 8753.2470703125, 8764.013671875, 8774.7802734375,
    8785.546875, 8796.3134765625, 8807.080078125, 8817.8466796875, 8828.61328125, 8839.3798828125, 8850.146484375, 8860.9130859375,
    8871.6796875, 8882.4462890625, 8893.212890625, 8903.9794921875, 8914.74609375, 8925.5126953125, 8936.279296875, 8947.0458984375,
    8957.8125, 8968.5791015625, 8979.345703125, 8990.1123046875, 9000.87890625, 9011.6455078125, 9022.412109375, 9033.1787109375,
    9043.9453125, 9054.7119140625, 9065.478515625, 9076.2451171875, 9087.01171875, 9097.7783203125, 9108.544921875, 9119.3115234375,
    9130.078125, 9140.8447265625, 9151.611328125, 9162.3779296875, 9173.14453125, 9183.9111328125, 9194.677734375, 9205.4443359375,
    9216.2109375, 9226.9775390625, 9237.744140625, 9248.5107421875, 9259.27734375, 9270.0439453125, 9280.810546875, 9291.5771484375,
    9302.34375, 9313.1103515625, 9323.876953125, 9334.6435546875, 9345.41015625, 9356.1767578125, 9366.943359375, 9377.7099609375,
    9388.4765625, 9399.2431640625, 9410.009765625, 9420.7763671875, 9431.54296875, 9442.3095703125, 9453.076171875, 9463.8427734375,
    9474.609375, 9485.3759765625, 9496.142578125, 9506.9091796875, 9517.67578125, 9528.4423828125, 9539.208984375, 9549.9755859375,
    9560.7421875, 9571.5087890625, 9582.275390625, 9593.0419921875, 9603.80859375, 9614.5751953125, 9625.341796875, 9636.1083984375,
    9646.875, 9657.6416015625, 9668.408203125, 9679.1748046875, 9689.94140625, 9700.7080078125, 9711.474609375, 9722.2412109375,
    9733.0078125, 9743.7744140625, 9754.541015625, 9765.3076171875, 9776.07421875, 9786.8408203125, 9797.607421875, 9808.3740234375,
    9819.140625, 9829.9072265625, 9840.673828125, 9851.4404296875, 9862.20703125, 9872.9736328125, 9883.740234375, 9894.5068359375,
    9905.2734375, 9916.0400390625, 9926.806640625, 9937.5732421875, 9948.33984375, 9959.1064453125, 9969.873046875, 9980.6396484375,
    9991.40625, 10002.1728515625, 10012.939453125, 10023.7060546875, 10034.47265625, 10045.2392578125, 10056.005859375, 10066.7724609375,
    10077.5390625, 10088.3056640625, 10099.072265625, 10109.8388671875, 10120.60546875, 10131.3720703125, 10142.138671875, 10152.9052734375,
    10163.671875, 10174.4384765625, 10185.205078125, 10195.9716796875, 10206.73828125, 10217.5048828125, 10228.271484375, 10239.0380859375,
    10249.8046875, 10260.5712890625, 10271.337890625, 10282.1044921875, 10292.87109375, 10303.6376953125, 10314.404296875, 10325.1708984375,
    10335.9375, 10346.7041015625, 10357.470703125, 10368.2373046875, 10379.00390625, 10389.7705078125, 10400.537109375, 10411.3037109375,
    10422.0703125, 10432.8369140625, 10443.603515625, 10454.3701171875, 10465.13671875, 10475.9033203125, 10486.669921875, 10497.4365234375,
    10508.203125, 10518.9697265625, 10529.736328125, 10540.5029296875, 10551.26953125, 10562.0361328125, 10572.802734375, 10583.5693359375,
    10594.3359375, 10605.1025390625, 10615.869140625, 10626.6357421875, 10637.40234375, 10648.1689453125, 10658.935546875, 10669.7021484375,
    10680.46875, 10691.2353515625, 10702.001953125, 10712.7685546875, 10723.53515625, 10734.3017578125, 10745.068359375, 10755.8349609375,
    10766.6015625, 10777.3681640625, 10788.134765625, 10798.9013671875, 10809.66796875, 10820.4345703125, 10831.201171875, 10841.9677734375,
    10852.734375, 10863.5009765625, 10874.267578125, 10885.0341796875, 10895.80078125, 10906.5673828125, 10917.333984375, 10928.1005859375,
    10938.8671875, 10949.6337890625, 10960.400390625, 10971.1669921875, 10981.93359375, 10992.7001953125, 11003.466796875, 11014.2333984375,
    11025.0, 11035.7666015625, 11046.533203125, 11057.2998046875, 11068.06640625, 11078.8330078125, 11089.599609375, 11100.3662109375,
    11111.1328125, 11121.8994140625, 11132.666015625, 11143.4326171875, 11154.19921875, 11164.9658203125, 11175.732421875, 11186.4990234375,
    11197.265625, 11208.0322265625, 11218.798828125, 11229.5654296875, 11240.33203125, 11251.0986328125, 11261.865234375, 11272.6318359375,
    11283.3984375, 11294.1650390625, 11304.931640625, 11315.6982421875, 11326.46484375, 11337.2314453125, 11347.998046875, 11358.7646484375,
    11369.53125, 11380.2978515625, 11391.064453125, 11401.8310546875, 11412.59765625, 11423.3642578125, 11434.130859375, 11444.8974609375,
    11455.6640625, 11466.4306640625, 11477.197265625, 11487.9638671875, 11498.73046875, 11509.4970703125, 11520.263671875, 11531.0302734375,
    11541.796875, 11552.5634765625, 11563.330078125, 11574.0966796875, 11584.86328125, 11595.6298828125, 11606.396484375, 11617.1630859375,
    11627.9296875, 11638.6962890625, 11649.462890625, 11660.2294921875, 11670.99609375, 11681.7626953125, 11692.529296875, 11703.2958984375,
    11714.0625, 11724.8291015625, 11735.595703125, 11746.3623046875, 11757.12890625, 11767.8955078125, 11778.662109375, 11789.4287109375,
    11800.1953125, 11810.9619140625, 11821.728515625, 11832.4951171875, 11843.26171875, 11854.0283203125, 11864.794921875, 11875.5615234375,
    11886.328125, 11897.0947265625, 11907.861328125, 11918.6279296875, 11929.39453125, 11940.1611328125, 11950.927734375, 11961.6943359375,
    11972.4609375, 11983.2275390625, 11993.994140625, 12004.7607421875, 12015.52734375, 12026.2939453125, 12037.060546875, 12047.8271484375,
    12058.59375, 12069.3603515625, 12080.126953125, 12090.8935546875, 12101.66015625, 12112.4267578125, 12123.193359375, 12133.9599609375,
    12144.7265625, 12155.4931640625, 12166.259765625, 12177.0263671875, 12187.79296875, 12198.5595703125, 12209.326171875, 12220.0927734375,
    12230.859375, 12241.6259765625, 12252.392578125, 12263.1591796875, 12273.92578125, 12284.6923828125, 12295.458984375, 12306.2255859375,
    12316.9921875, 12327.7587890625, 12338.525390625, 12349.2919921875, 12360.05859375, 12370.8251953125, 12381.591796875, 12392.3583984375,
    12403.125, 12413.8916015625, 12424.658203125, 12435.4248046875, 12446.19140625, 12456.9580078125, 12467.724609375, 12478.4912109375,
    12489.2578125, 12500.0244140625, 12510.791015625, 12521.5576171875, 12532.32421875, 12543.0908203125, 12553.857421875, 12564.6240234375,
    12575.390625, 12586.1572265625, 12596.923828125, 12607.6904296875, 12618.45703125, 12629.2236328125, 12639.990234375, 12650.7568359375,
    12661.5234375, 12672.2900390625, 12683.056640625, 12693.8232421875, 12704.58984375, 12715.3564453125, 12726.123046875, 12736.8896484375,
    12747.65625, 12758.4228515625, 12769.189453125, 12779.9560546875, 12790.72265625, 12801.4892578125, 12812.255859375, 12823.0224609375,
    12833.7890625, 12844.5556640625, 12855.322265625, 12866.0888671875, 12876.85546875, 12887.6220703125, 12898.388671875, 12909.1552734375,
    12919.921875, 12930.6884765625, 12941.455078125, 12952.2216796875, 12962.98828125, 12973.7548828125, 12984.521484375, 12995.2880859375,
    13006.0546875, 13016.8212890625, 13027.587890625, 13038.3544921875, 13049.12109375, 13059.8876953125, 13070.654296875, 13081.4208984375,
    13092.1875, 13102.9541015625, 13113.720703125, 13124.4873046875, 13135.25390625, 13146.0205078125, 13156.787109375, 13167.5537109375,
    13178.3203125, 13189.0869140625, 13199.853515625, 13210.6201171875, 13221.38671875, 13232.1533203125, 13242.919921875, 13253.6865234375,
    13264.453125, 13275.2197265625, 13285.986328125, 13296.7529296875, 13307.51953125, 13318.2861328125, 13329.052734375, 13339.8193359375,
    13350.5859375, 13361.3525390625, 13372.119140625, 13382.8857421875, 13393.65234375, 13404.4189453125, 13415.185546875, 13425.9521484375,
    13436.71875, 13447.4853515625, 13458.251953125, 13469.0185546875, 13479.78515625, 13490.5517578125, 13501.318359375, 13512.0849609375,
    13522.8515625, 13533.6181640625, 13544.384765625, 13555.1513671875, 13565.91796875, 13576.6845703125, 13587.451171875, 13598.2177734375,
    13608.984375, 13619.7509765625, 13630.517578125, 13641.2841796875, 13652.05078125, 13662.8173828125, 13673.583984375, 13684.3505859375,
    13695.1171875, 13705.8837890625, 13716.650390625, 13727.4169921875, 13738.18359375, 13748.9501953125, 13759.716796875, 13770.4833984375,
    13781.25, 13792.0166015625, 13802.783203125, 13813.5498046875, 13824.31640625, 13835.0830078125, 13845.849609375, 13856.6162109375,
    13867.3828125, 13878.1494140625, 13888.916015625, 13899.6826171875, 13910.44921875, 13921.2158203125, 13931.982421875, 13942.7490234375,
    13953.515625, 13964.2822265625, 13975.048828125, 13985.8154296875, 13996.58203125, 14007.3486328125, 14018.115234375, 14028.8818359375,
    14039.6484375, 14050.4150390625, 14061.181640625, 14071.9482421875, 14082.71484375, 14093.4814453125, 14104.248046875, 14115.0146484375,
    14125.78125, 14136.5478515625, 14147.314453125, 14158.0810546875, 14168.84765625, 14179.6142578125, 14190.380859375, 14201.1474609375,
    14211.9140625, 14222.6806640625, 14233.447265625, 14244.2138671875, 14254.98046875, 14265.7470703125, 14276.513671875, 14287.2802734375,
    14298.046875, 14308.8134765625, 14319.580078125, 14330.3466796875, 14341.11328125, 14351.8798828125, 14362.646484375, 14373.4130859375,
    14384.1796875, 14394.9462890625, 14405.712890625, 14416.4794921875, 14427.24609375, 14438.0126953125, 14448.779296875, 14459.5458984375,
    14470.3125, 14481.0791015625, 14491.845703125, 14502.6123046875, 14513.37890625, 14524.1455078125, 14534.912109375, 14545.6787109375,
    14556.4453125, 14567.2119140625, 14577.978515625, 14588.7451171875, 14599.51171875, 14610.2783203125, 14621.044921875, 14631.8115234375,
    14642.578125, 14653.3447265625, 14664.111328125, 14674.8779296875, 14685.64453125, 14696.4111328125, 14707.177734375, 14717.9443359375,
    14728.7109375, 14739.4775390625, 14750.244140625, 14761.0107421875, 14771.77734375, 14782.5439453125, 14793.310546875, 14804.0771484375,
    14814.84375, 14825.6103515625, 14836.376953125, 14847.1435546875, 14857.91015625, 14868.6767578125, 14879.443359375, 14890.2099609375,
    14900.9765625, 14911.7431640625, 14922.509765625, 14933.2763671875, 14944.04296875, 14954.8095703125, 14965.576171875, 14976.3427734375,
    14987.109375, 14997.8759765625, 15008.642578125, 15019.4091796875, 15030.17578125, 15040.9423828125, 15051.708984375, 15062.4755859375,
    15073.2421875, 15084.0087890625, 15094.775390625, 15105.5419921875, 15116.30859375, 15127.0751953125, 15137.841796875, 15148.6083984375,
    15159.375, 15170.1416015625, 15180.908203125, 15191.6748046875, 15202.44140625, 15213.2080078125, 15223.974609375, 15234.7412109375,
    15245.5078125, 15256.2744140625, 15267.041015625, 15277.8076171875, 15288.57421875, 15299.3408203125, 15310.107421875, 15320.8740234375,
    15331.640625, 15342.4072265625, 15353.173828125, 15363.9404296875, 15374.70703125, 15385.4736328125, 15396.240234375, 15407.0068359375,
    15417.7734375, 15428.5400390625, 15439.306640625, 15450.0732421875, 15460.83984375, 15471.6064453125, 15482.373046875, 15493.1396484375,
    15503.90625, 15514.6728515625, 15525.439453125, 15536.2060546875, 15546.97265625, 15557.7392578125, 15568.505859375, 15579.2724609375,
    15590.0390625, 15600.8056640625, 15611.572265625, 15622.3388671875, 15633.10546875, 15643.8720703125, 15654.638671875, 15665.4052734375,
    15676.171875, 15686.9384765625, 15697.705078125, 15708.4716796875, 15719.23828125, 15730.0048828125, 15740.771484375, 15751.5380859375,
    15762.3046875, 15773.0712890625, 15783.837890625, 15794.6044921875, 15805.37109375, 15816.1376953125, 15826.904296875, 15837.6708984375,
    15848.4375, 15859.2041015625, 15869.970703125, 15880.7373046875, 15891.50390625, 15902.2705078125, 15913.037109375, 15923.8037109375,
    15934.5703125, 15945.3369140625, 15956.103515625, 15966.8701171875, 15977.63671875, 15988.4033203125, 15999.169921875, 16009.9365234375,
    16020.703125, 16031.4697265625, 16042.236328125, 16053.0029296875, 16063.76953125, 16074.5361328125, 16085.302734375, 16096.0693359375,
    16106.8359375, 16117.6025390625, 16128.369140625, 16139.1357421875, 16149.90234375, 16160.6689453125, 16171.435546875, 16182.2021484375,
    16192.96875, 16203.7353515625, 16214.501953125, 16225.2685546875, 16236.03515625, 16246.8017578125, 16257.568359375, 16268.3349609375,
    16279.1015625, 16289.8681640625, 16300.634765625, 16311.4013671875, 16322.16796875, 16332.9345703125, 16343.701171875, 16354.4677734375,
    16365.234375, 16376.0009765625, 16386.767578125, 16397.5341796875, 16408.30078125, 16419.0673828125, 16429.833984375, 16440.6005859375,
    16451.3671875, 16462.1337890625, 16472.900390625, 16483.6669921875, 16494.43359375, 16505.2001953125, 16515.966796875, 16526.7333984375,
    16537.5, 16548.2666015625, 16559.033203125, 16569.7998046875, 16580.56640625, 16591.3330078125, 16602.099609375, 16612.8662109375,
    16623.6328125, 16634.3994140625, 16645.166015625, 16655.9326171875, 16666.69921875, 16677.4658203125, 16688.232421875, 16698.9990234375,
    16709.765625, 16720.5322265625, 16731.298828125, 16742.0654296875, 16752.83203125, 16763.5986328125, 16774.365234375, 16785.1318359375,
    16795.8984375, 16806.6650390625, 16817.431640625, 16828.1982421875, 16838.96484375, 16849.7314453125, 16860.498046875, 16871.2646484375,
    16882.03125, 16892.7978515625, 16903.564453125, 16914.3310546875, 16925.09765625, 16935.8642578125, 16946.630859375, 16957.3974609375,
    16968.1640625, 16978.9306640625, 16989.697265625, 17000.4638671875, 17011.23046875, 17021.9970703125, 17032.763671875, 17043.5302734375,
    17054.296875, 17065.0634765625, 17075.830078125, 17086.5966796875, 17097.36328125, 17108.1298828125, 17118.896484375, 17129.6630859375,
    17140.4296875, 17151.1962890625, 17161.962890625, 17172.7294921875, 17183.49609375, 17194.2626953125, 17205.029296875, 17215.7958984375,
    17226.5625, 17237.3291015625, 17248.095703125, 17258.8623046875, 17269.62890625, 17280.3955078125, 17291.162109375, 17301.9287109375,
    17312.6953125, 17323.4619140625, 17334.228515625, 17344.9951171875, 17355.76171875, 17366.5283203125, 17377.294921875, 17388.0615234375,
    17398.828125, 17409.5947265625, 17420.361328125, 17431.1279296875, 17441.89453125, 17452.6611328125, 17463.427734375, 17474.1943359375,
    17484.9609375, 17495.7275390625, 17506.494140625, 17517.2607421875, 17528.02734375, 17538.7939453125, 17549.560546875, 17560.3271484375,
    17571.09375, 17581.8603515625, 17592.626953125, 17603.3935546875, 17614.16015625, 17624.9267578125, 17635.693359375, 17646.4599609375,
    17657.2265625, 17667.9931640625, 17678.759765625, 17689.5263671875, 17700.29296875, 17711.0595703125, 17721.826171875, 17732.5927734375,
    17743.359375, 17754.1259765625, 17764.892578125, 17775.6591796875, 17786.42578125, 17797.1923828125, 17807.958984375, 17818.7255859375,
    17829.4921875, 17840.2587890625, 17851.025390625, 17861.7919921875, 17872.55859375, 17883.3251953125, 17894.091796875, 17904.8583984375,
    17915.625, 17926.3916015625, 17937.158203125, 17947.9248046875, 17958.69140625, 17969.4580078125, 17980.224609375, 17990.9912109375,
    18001.7578125, 18012.5244140625, 18023.291015625, 18034.0576171875, 18044.82421875, 18055.5908203125, 18066.357421875, 18077.1240234375,
    18087.890625, 18098.6572265625, 18109.423828125, 18120.1904296875, 18130.95703125, 18141.7236328125, 18152.490234375, 18163.2568359375,
    18174.0234375, 18184.7900390625, 18195.556640625, 18206.3232421875, 18217.08984375, 18227.8564453125, 18238.623046875, 18249.3896484375,
    18260.15625, 18270.9228515625, 18281.689453125, 18292.4560546875, 18303.22265625, 18313.9892578125, 18324.755859375, 18335.5224609375,
    18346.2890625, 18357.0556640625, 18367.822265625, 18378.5888671875, 18389.35546875, 18400.1220703125, 18410.888671875, 18421.6552734375,
    18432.421875, 18443.1884765625, 18453.955078125, 18464.7216796875, 18475.48828125, 18486.2548828125, 18497.021484375, 18507.7880859375,
    18518.5546875, 18529.3212890625, 18540.087890625, 18550.8544921875, 18561.62109375, 18572.3876953125, 18583.154296875, 18593.9208984375,
    18604.6875, 18615.4541015625, 18626.220703125, 18636.9873046875, 18647.75390625, 18658.5205078125, 18669.287109375, 18680.0537109375,
    18690.8203125, 18701.5869140625, 18712.353515625, 18723.1201171875, 18733.88671875, 18744.6533203125, 18755.419921875, 18766.1865234375,
    18776.953125, 18787.7197265625, 18798.486328125, 18809.2529296875, 18820.01953125, 18830.7861328125, 18841.552734375, 18852.3193359375,
    18863.0859375, 18873.8525390625, 18884.619140625, 18895.3857421875, 18906.15234375, 18916.9189453125, 18927.685546875, 18938.4521484375,
    18949.21875, 18959.9853515625, 18970.751953125, 18981.5185546875, 18992.28515625, 19003.0517578125, 19013.818359375, 19024.5849609375,
    19035.3515625, 19046.1181640625, 19056.884765625, 19067.6513671875, 19078.41796875, 19089.1845703125, 19099.951171875, 19110.7177734375,
    19121.484375, 19132.2509765625, 19143.017578125, 19153.7841796875, 19164.55078125, 19175.3173828125, 19186.083984375, 19196.8505859375,
    19207.6171875, 19218.3837890625, 19229.150390625, 19239.9169921875, 19250.68359375, 19261.4501953125, 19272.216796875, 19282.9833984375,
    19293.75, 19304.5166015625, 19315.283203125, 19326.0498046875, 19336.81640625, 19347.5830078125, 19358.349609375, 19369.1162109375,
    19379.8828125, 19390.6494140625, 19401.416015625, 19412.1826171875, 19422.94921875, 19433.7158203125, 19444.482421875, 19455.2490234375,
    19466.015625, 19476.7822265625, 19487.548828125, 19498.3154296875, 19509.08203125, 19519.8486328125, 19530.615234375, 19541.3818359375,
    19552.1484375, 19562.9150390625, 19573.681640625, 19584.4482421875, 19595.21484375, 19605.9814453125, 19616.748046875, 19627.5146484375,
    19638.28125, 19649.0478515625, 19659.814453125, 19670.5810546875, 19681.34765625, 19692.1142578125, 19702.880859375, 19713.6474609375,
    19724.4140625, 19735.1806640625, 19745.947265625, 19756.7138671875, 19767.48046875, 19778.2470703125, 19789.013671875, 19799.7802734375,
    19810.546875, 19821.3134765625, 19832.080078125, 19842.8466796875, 19853.61328125, 19864.3798828125, 19875.146484375, 19885.9130859375,
    19896.6796875, 19907.4462890625, 19918.212890625, 19928.9794921875, 19939.74609375, 19950.5126953125, 19961.279296875, 19972.0458984375,
    19982.8125, 19993.5791015625, 20004.345703125, 20015.1123046875, 20025.87890625, 20036.6455078125, 20047.412109375, 20058.1787109375,
    20068.9453125, 20079.7119140625, 20090.478515625, 20101.2451171875, 20112.01171875, 20122.7783203125, 20133.544921875, 20144.3115234375,
    20155.078125, 20165.8447265625, 20176.611328125, 20187.3779296875, 20198.14453125, 20208.9111328125, 20219.677734375, 20230.4443359375,
    20241.2109375, 20251.9775390625, 20262.744140625, 20273.5107421875, 20284.27734375, 20295.0439453125, 20305.810546875, 20316.5771484375,
    20327.34375, 20338.1103515625, 20348.876953125, 20359.6435546875, 20370.41015625, 20381.1767578125, 20391.943359375, 20402.7099609375,
    20413.4765625, 20424.2431640625, 20435.009765625, 20445.7763671875, 20456.54296875, 20467.3095703125, 20478.076171875, 20488.8427734375,
    20499.609375, 20510.3759765625, 20521.142578125, 20531.9091796875, 20542.67578125, 20553.4423828125, 20564.208984375, 20574.9755859375,
    20585.7421875, 20596.5087890625, 20607.275390625, 20618.0419921875, 20628.80859375, 20639.5751953125, 20650.341796875, 20661.1083984375,
    20671.875, 20682.6416015625, 20693.408203125, 20704.1748046875, 20714.94140625, 20725.7080078125, 20736.474609375, 20747.2412109375,
    20758.0078125, 20768.7744140625, 20779.541015625, 20790.3076171875, 20801.07421875, 20811.8408203125, 20822.607421875, 20833.3740234375,
    20844.140625, 20854.9072265625, 20865.673828125, 20876.4404296875, 20887.20703125, 20897.9736328125, 20908.740234375, 20919.5068359375,
    20930.2734375, 20941.0400390625, 20951.806640625, 20962.5732421875, 20973.33984375, 20984.1064453125, 20994.873046875, 21005.6396484375,
    21016.40625, 21027.1728515625, 21037.939453125, 21048.7060546875, 21059.47265625, 21070.2392578125, 21081.005859375, 21091.7724609375,
    21102.5390625, 21113.3056640625, 21124.072265625, 21134.8388671875, 21145.60546875, 21156.3720703125, 21167.138671875, 21177.9052734375,
    21188.671875, 21199.4384765625, 21210.205078125, 21220.9716796875, 21231.73828125, 21242.5048828125, 21253.271484375, 21264.0380859375,
    21274.8046875, 21285.5712890625, 21296.337890625, 21307.1044921875, 21317.87109375, 21328.6376953125, 21339.404296875, 21350.1708984375,
    21360.9375, 21371.7041015625, 21382.470703125, 21393.2373046875, 21404.00390625, 21414.7705078125, 21425.537109375, 21436.3037109375,
    21447.0703125, 21457.8369140625, 21468.603515625, 21479.3701171875, 21490.13671875, 21500.9033203125, 21511.669921875, 21522.4365234375,
    21533.203125, 21543.9697265625, 21554.736328125, 21565.5029296875, 21576.26953125, 21587.0361328125, 21597.802734375, 21608.5693359375,
    21619.3359375, 21630.1025390625, 21640.869140625, 21651.6357421875, 21662.40234375, 21673.1689453125, 21683.935546875, 21694.7021484375,
    21705.46875, 21716.2353515625, 21727.001953125, 21737.7685546875, 21748.53515625, 21759.3017578125, 21770.068359375, 21780.8349609375,
    21791.6015625, 21802.3681640625, 21813.134765625, 21823.9013671875, 21834.66796875, 21845.4345703125, 21856.201171875, 21866.9677734375,
    21877.734375, 21888.5009765625, 21899.267578125, 21910.0341796875, 21920.80078125, 21931.5673828125, 21942.333984375, 21953.1005859375,
    21963.8671875, 21974.6337890625, 21985.400390625, 21996.1669921875, 22006.93359375, 22017.7001953125, 22028.466796875, 22039.2333984375};

static const xttest_reference_series series_spectrum_2048_bins_seed_5 = {.name = "spectrum_2048_bins_seed_5", .prefix = series_spectrum_2048_bins_seed_5_prefix, .prefix_count = 4096, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_spectrum_of_one_bin_prefix[2] = {
    1.25, 100.0};

static const xttest_reference_series series_spectrum_of_one_bin = {.name = "spectrum_of_one_bin", .prefix = series_spectrum_of_one_bin_prefix, .prefix_count = 2, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_spectrum_with_the_least_amplitude_sum_prefix[4] = {
    2.2250738585072014e-308, 0.0, 100.0, 200.0};

static const xttest_reference_series series_spectrum_with_the_least_amplitude_sum = {.name = "spectrum_with_the_least_amplitude_sum", .prefix = series_spectrum_with_the_least_amplitude_sum_prefix, .prefix_count = 4, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_spectrum_with_a_small_standard_deviation_prefix[4] = {
    1.0, 1.7290327071306454e-223, 100.0, 228.0};

static const xttest_reference_series series_spectrum_with_a_small_standard_deviation = {.name = "spectrum_with_a_small_standard_deviation", .prefix = series_spectrum_with_a_small_standard_deviation_prefix, .prefix_count = 4, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_spectrum_with_small_third_and_fourth_moments_prefix[4] = {
    1.7668470647783843e+72, 5.6597994242666952e-73, 0.0, 6.2230152778611417e-61};

static const xttest_reference_series series_spectrum_with_small_third_and_fourth_moments = {.name = "spectrum_with_small_third_and_fourth_moments", .prefix = series_spectrum_with_small_third_and_fourth_moments_prefix, .prefix_count = 4, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_harmonic_spectrum_with_a_zero_prefix[32] = {
    0.0, 0.0, 6.0, 0.0, 3.0, 0.0, 0.0, 1.0,
    2.5, 0.0, 1.5, 0.0, 0.25, 0.0, 2.75, 0.0,
    -1.0, -1.0, 100.0, -1.0, 200.0, -1.0, 300.0, -1.0,
    400.0, -1.0, 500.0, -1.0, 600.0, -1.0, 700.0, -1.0};

static const xttest_reference_series series_harmonic_spectrum_with_a_zero = {.name = "harmonic_spectrum_with_a_zero", .prefix = series_harmonic_spectrum_with_a_zero_prefix, .prefix_count = 32, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_falling_harmonics_between_empty_bins_prefix[802] = {
    0.0, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, 0.0, 0.90000000000000002, 0.0, 0.69999999999999996, 0.0, 0.5, 0.0,
    0.29999999999999999, 0.0, 0.20000000000000001, 0.0, 0.10000000000000001, 0.0, 0.10000000000000001, 0.0,
    0.050000000000000003, -1.0, -1.0, 110.0, -1.0, 220.0, -1.0, 330.0,
    -1.0, 440.0, -1.0, 550.0, -1.0, 660.0, -1.0, 770.0,
    -1.0, 880.0, -1.0, 990.0, -1.0, 1100.0, -1.0, 1210.0,
    -1.0, 1320.0, -1.0, 1430.0, -1.0, 1540.0, -1.0, 1650.0,
    -1.0, 1760.0, -1.0, 1870.0, -1.0, 1980.0, -1.0, 2090.0,
    -1.0, 2200.0, -1.0, 2310.0, -1.0, 2420.0, -1.0, 2530.0,
    -1.0, 2640.0, -1.0, 2750.0, -1.0, 2860.0, -1.0, 2970.0,
    -1.0, 3080.0, -1.0, 3190.0, -1.0, 3300.0, -1.0, 3410.0,
    -1.0, 3520.0, -1.0, 3630.0, -1.0, 3740.0, -1.0, 3850.0,
    -1.0, 3960.0, -1.0, 4070.0, -1.0, 4180.0, -1.0, 4290.0,
    -1.0, 4400.0, -1.0, 4510.0, -1.0, 4620.0, -1.0, 4730.0,
    -1.0, 4840.0, -1.0, 4950.0, -1.0, 5060.0, -1.0, 5170.0,
    -1.0, 5280.0, -1.0, 5390.0, -1.0, 5500.0, -1.0, 5610.0,
    -1.0, 5720.0, -1.0, 5830.0, -1.0, 5940.0, -1.0, 6050.0,
    -1.0, 6160.0, -1.0, 6270.0, -1.0, 6380.0, -1.0, 6490.0,
    -1.0, 6600.0, -1.0, 6710.0, -1.0, 6820.0, -1.0, 6930.0,
    -1.0, 7040.0, -1.0, 7150.0, -1.0, 7260.0, -1.0, 7370.0,
    -1.0, 7480.0, -1.0, 7590.0, -1.0, 7700.0, -1.0, 7810.0,
    -1.0, 7920.0, -1.0, 8030.0, -1.0, 8140.0, -1.0, 8250.0,
    -1.0, 8360.0, -1.0, 8470.0, -1.0, 8580.0, -1.0, 8690.0,
    -1.0, 8800.0, -1.0, 8910.0, -1.0, 9020.0, -1.0, 9130.0,
    -1.0, 9240.0, -1.0, 9350.0, -1.0, 9460.0, -1.0, 9570.0,
    -1.0, 9680.0, -1.0, 9790.0, -1.0, 9900.0, -1.0, 10010.0,
    -1.0, 10120.0, -1.0, 10230.0, -1.0, 10340.0, -1.0, 10450.0,
    -1.0, 10560.0, -1.0, 10670.0, -1.0, 10780.0, -1.0, 10890.0,
    -1.0, 11000.0, -1.0, 11110.0, -1.0, 11220.0, -1.0, 11330.0,
    -1.0, 11440.0, -1.0, 11550.0, -1.0, 11660.0, -1.0, 11770.0,
    -1.0, 11880.0, -1.0, 11990.0, -1.0, 12100.0, -1.0, 12210.0,
    -1.0, 12320.0, -1.0, 12430.0, -1.0, 12540.0, -1.0, 12650.0,
    -1.0, 12760.0, -1.0, 12870.0, -1.0, 12980.0, -1.0, 13090.0,
    -1.0, 13200.0, -1.0, 13310.0, -1.0, 13420.0, -1.0, 13530.0,
    -1.0, 13640.0, -1.0, 13750.0, -1.0, 13860.0, -1.0, 13970.0,
    -1.0, 14080.0, -1.0, 14190.0, -1.0, 14300.0, -1.0, 14410.0,
    -1.0, 14520.0, -1.0, 14630.0, -1.0, 14740.0, -1.0, 14850.0,
    -1.0, 14960.0, -1.0, 15070.0, -1.0, 15180.0, -1.0, 15290.0,
    -1.0, 15400.0, -1.0, 15510.0, -1.0, 15620.0, -1.0, 15730.0,
    -1.0, 15840.0, -1.0, 15950.0, -1.0, 16060.0, -1.0, 16170.0,
    -1.0, 16280.0, -1.0, 16390.0, -1.0, 16500.0, -1.0, 16610.0,
    -1.0, 16720.0, -1.0, 16830.0, -1.0, 16940.0, -1.0, 17050.0,
    -1.0, 17160.0, -1.0, 17270.0, -1.0, 17380.0, -1.0, 17490.0,
    -1.0, 17600.0, -1.0, 17710.0, -1.0, 17820.0, -1.0, 17930.0,
    -1.0, 18040.0, -1.0, 18150.0, -1.0, 18260.0, -1.0, 18370.0,
    -1.0, 18480.0, -1.0, 18590.0, -1.0, 18700.0, -1.0, 18810.0,
    -1.0, 18920.0, -1.0, 19030.0, -1.0, 19140.0, -1.0, 19250.0,
    -1.0, 19360.0, -1.0, 19470.0, -1.0, 19580.0, -1.0, 19690.0,
    -1.0, 19800.0, -1.0, 19910.0, -1.0, 20020.0, -1.0, 20130.0,
    -1.0, 20240.0, -1.0, 20350.0, -1.0, 20460.0, -1.0, 20570.0,
    -1.0, 20680.0, -1.0, 20790.0, -1.0, 20900.0, -1.0, 21010.0,
    -1.0, 21120.0, -1.0, 21230.0, -1.0, 21340.0, -1.0, 21450.0,
    -1.0, 21560.0, -1.0, 21670.0, -1.0, 21780.0, -1.0, 21890.0,
    -1.0, 22000.0};

static const xttest_reference_series series_falling_harmonics_between_empty_bins = {.name = "falling_harmonics_between_empty_bins", .prefix = series_falling_harmonics_between_empty_bins_prefix, .prefix_count = 802, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_harmonics_among_512_bins_seed_6_prefix[1024] = {
    0.0, 0.0, 0.0, 0.0, 1.49, 0.0, 0.0, 0.0,
    5.4800000000000004, 0.0, 0.0, 0.0, 8.6300000000000008, 0.0, 0.0, 0.0,
    2.9100000000000001, 0.0, 0.0, 0.0, 8.5399999999999991, 0.0, 0.0, 0.0,
    1.99, 0.0, 0.0, 0.0, 9.2799999999999994, 0.0, 0.0, 0.0,
    6.1299999999999999, 0.0, 0.0, 0.0, 6.2400000000000002, 0.0, 0.0, 0.0,
    9.5700000000000003, 0.0, 0.0, 0.0, 3.0800000000000001, 0.0, 0.0, 0.0,
    3.8900000000000001, 0.0, 0.0, 0.0, 4.5899999999999999, 0.0, 0.0, 0.0,
    4.1600000000000001, 0.0, 0.0, 0.0, 8.9600000000000009, 0.0, 0.0, 0.0,
    5.1100000000000003, 0.0, 0.0, 0.0, 9.8100000000000005, 0.0, 0.0, 0.0,
    5.5899999999999999, 0.0, 0.0, 0.0, 6.71, 0.0, 0.0, 0.0,
    1.6699999999999999, 0.0, 0.0, 0.0, 7.7699999999999996, 0.0, 0.0, 0.0,
    1.3200000000000001, 0.0, 0.0, 0.0, 9.4700000000000006, 0.0, 0.0, 0.0,
    7.8300000000000001, 0.0, 0.0, 0.0, 8.9900000000000002, 0.0, 0.0, 0.0,
    4.6399999999999997, 0.0, 0.0, 0.0, 6.5599999999999996, 0.0, 0.0, 0.0,
    1.5600000000000001, 0.0, 0.0, 0.0, 4.0999999999999996, 0.0, 0.0, 0.0,
    3.1899999999999999, 0.0, 0.0, 0.0, 2.4100000000000001, 0.0, 0.0, 0.0,
    5.75, 0.0, 0.0, 0.0, 6.25, 0.0, 0.0, 0.0,
    3.8799999999999999, 0.0, 0.0, 0.0, 8.6699999999999999, 0.0, 0.0, 0.0,
    8.5600000000000005, 0.0, 0.0, 0.0, 3.3500000000000001, 0.0, 0.0, 0.0,
    3.7599999999999998, 0.0, 0.0, 0.0, 5.6799999999999997, 0.0, 0.0, 0.0,
    2.0099999999999998, 0.0, 0.0, 0.0, 9.4700000000000006, 0.0, 0.0, 0.0,
    6.04, 0.0, 0.0, 0.0, 8.7400000000000002, 0.0, 0.0, 0.0,
    5.2699999999999996, 0.0, 0.0, 0.0, 9.2400000000000002, 0.0, 0.0, 0.0,
    5.9800000000000004, 0.0, 0.0, 0.0, 1.6299999999999999, 0.0, 0.0, 0.0,
    8.5999999999999996, 0.0, 0.0, 0.0, 7.9400000000000004, 0.0, 0.0, 0.0,
    3.2200000000000002, 0.0, 0.0, 0.0, 7.5599999999999996, 0.0, 0.0, 0.0,
    7.71, 0.0, 0.0, 0.0, 9.9100000000000001, 0.0, 0.0, 0.0,
    1.8799999999999999, 0.0, 0.0, 0.0, 9.6699999999999999, 0.0, 0.0, 0.0,
    8.8300000000000001, 0.0, 0.0, 0.0, 1.0800000000000001, 0.0, 0.0, 0.0,
    8.1699999999999999, 0.0, 0.0, 0.0, 3.2599999999999998, 0.0, 0.0, 0.0,
    1.46, 0.0, 0.0, 0.0, 6.4299999999999997, 0.0, 0.0, 0.0,
    7.0499999999999998, 0.0, 0.0, 0.0, 7.0199999999999996, 0.0, 0.0, 0.0,
    1.73, 0.0, 0.0, 0.0, 8.0, 0.0, 0.0, 0.0,
    4.9000000000000004, 0.0, 0.0, 0.0, 7.5800000000000001, 0.0, 0.0, 0.0,
    2.1400000000000001, 0.0, 0.0, 0.0, 2.25, 0.0, 0.0, 0.0,
    9.3900000000000006, 0.0, 0.0, 0.0, 4.4800000000000004, 0.0, 0.0, 0.0,
    2.9100000000000001, 0.0, 0.0, 0.0, 1.6000000000000001, 0.0, 0.0, 0.0,
    0.17000000000000001, 0.0, 0.0, 0.0, 8.1300000000000008, 0.0, 0.0, 0.0,
    3.98, 0.0, 0.0, 0.0, 0.68999999999999995, 0.0, 0.0, 0.0,
    6.6900000000000004, 0.0, 0.0, 0.0, 6.5499999999999998, 0.0, 0.0, 0.0,
    8.4000000000000004, 0.0, 0.0, 0.0, 9.6799999999999997, 0.0, 0.0, 0.0,
    7.2599999999999998, 0.0, 0.0, 0.0, 7.2599999999999998, 0.0, 0.0, 0.0,
    2.7999999999999998, 0.0, 0.0, 0.0, 9.6799999999999997, 0.0, 0.0, 0.0,
    8.1199999999999992, 0.0, 0.0, 0.0, 3.54, 0.0, 0.0, 0.0,
    6.1200000000000001, 0.0, 0.0, 0.0, 2.1099999999999999, 0.0, 0.0, 0.0,
    7.2599999999999998, 0.0, 0.0, 0.0, 4.3799999999999999, 0.0, 0.0, 0.0,
    6.2999999999999998, 0.0, 0.0, 0.0, 6.8300000000000001, 0.0, 0.0, 0.0,
    1.55, 0.0, 0.0, 0.0, 8.5399999999999991, 0.0, 0.0, 0.0,
    2.7599999999999998, 0.0, 0.0, 0.0, 7.4000000000000004, 0.0, 0.0, 0.0,
    4.54, 0.0, 0.0, 0.0, 9.2599999999999998, 0.0, 0.0, 0.0,
    9.8900000000000006, 0.0, 0.0, 0.0, 4.96, 0.0, 0.0, 0.0,
    6.1699999999999999, 0.0, 0.0, 0.0, 9.5700000000000003, 0.0, 0.0, 0.0,
    1.8500000000000001, 0.0, 0.0, 0.0, 3.8599999999999999, 0.0, 0.0, 0.0,
    1.45, 0.0, 0.0, 0.0, 4.6600000000000001, 0.0, 0.0, 0.0,
    1.6499999999999999, 0.0, 0.0, 0.0, 4.79, 0.0, 0.0, 0.0,
    7.4800000000000004, 0.0, 0.0, 0.0, 4.8300000000000001, 0.0, 0.0, 0.0,
    6.04, 0.0, 0.0, 0.0, 4.04, 0.0, 0.0, 0.0,
    7.0199999999999996, 0.0, 0.0, 0.0, 3.27, 0.0, 0.0, 0.0,
    3.46, 0.0, 0.0, 0.0, 0.27000000000000002, 0.0, 0.0, 0.0,
    2.4500000000000002, 0.0, 0.0, 0.0, 5.1500000000000004, 0.0, 0.0, 0.0,
    6.4100000000000001, 0.0, 0.0, 0.0, 7.9500000000000002, 0.0, 0.0, 0.0,
    7.1799999999999997, 0.0, 0.0, 0.0, 9.6300000000000008, 0.0, 0.0, 0.0,
    3.7200000000000002, 0.0, 0.0, 0.0, 5.0999999999999996, 0.0, 0.0, 0.0,
    3.1400000000000001, 0.0, 0.0, 0.0, 4.7599999999999998, 0.0, 0.0, 0.0,
    -1.0, -1.0, -1.0, -1.0, 172.265625, -1.0, -1.0, -1.0,
    344.53125, -1.0, -1.0, -1.0, 516.796875, -1.0, -1.0, -1.0,
    689.0625, -1.0, -1.0, -1.0, 861.328125, -1.0, -1.0, -1.0,
    1033.59375, -1.0, -1.0, -1.0, 1205.859375, -1.0, -1.0, -1.0,
    1378.125, -1.0, -1.0, -1.0, 1550.390625, -1.0, -1.0, -1.0,
    1722.65625, -1.0, -1.0, -1.0, 1894.921875, -1.0, -1.0, -1.0,
    2067.1875, -1.0, -1.0, -1.0, 2239.453125, -1.0, -1.0, -1.0,
    2411.71875, -1.0, -1.0, -1.0, 2583.984375, -1.0, -1.0, -1.0,
    2756.25, -1.0, -1.0, -1.0, 2928.515625, -1.0, -1.0, -1.0,
    3100.78125, -1.0, -1.0, -1.0, 3273.046875, -1.0, -1.0, -1.0,
    3445.3125, -1.0, -1.0, -1.0, 3617.578125, -1.0, -1.0, -1.0,
    3789.84375, -1.0, -1.0, -1.0, 3962.109375, -1.0, -1.0, -1.0,
    4134.375, -1.0, -1.0, -1.0, 4306.640625, -1.0, -1.0, -1.0,
    4478.90625, -1.0, -1.0, -1.0, 4651.171875, -1.0, -1.0, -1.0,
    4823.4375, -1.0, -1.0, -1.0, 4995.703125, -1.0, -1.0, -1.0,
    5167.96875, -1.0, -1.0, -1.0, 5340.234375, -1.0, -1.0, -1.0,
    5512.5, -1.0, -1.0, -1.0, 5684.765625, -1.0, -1.0, -1.0,
    5857.03125, -1.0, -1.0, -1.0, 6029.296875, -1.0, -1.0, -1.0,
    6201.5625, -1.0, -1.0, -1.0, 6373.828125, -1.0, -1.0, -1.0,
    6546.09375, -1.0, -1.0, -1.0, 6718.359375, -1.0, -1.0, -1.0,
    6890.625, -1.0, -1.0, -1.0, 7062.890625, -1.0, -1.0, -1.0,
    7235.15625, -1.0, -1.0, -1.0, 7407.421875, -1.0, -1.0, -1.0,
    7579.6875, -1.0, -1.0, -1.0, 7751.953125, -1.0, -1.0, -1.0,
    7924.21875, -1.0, -1.0, -1.0, 8096.484375, -1.0, -1.0, -1.0,
    8268.75, -1.0, -1.0, -1.0, 8441.015625, -1.0, -1.0, -1.0,
    8613.28125, -1.0, -1.0, -1.0, 8785.546875, -1.0, -1.0, -1.0,
    8957.8125, -1.0, -1.0, -1.0, 9130.078125, -1.0, -1.0, -1.0,
    9302.34375, -1.0, -1.0, -1.0, 9474.609375, -1.0, -1.0, -1.0,
    9646.875, -1.0, -1.0, -1.0, 9819.140625, -1.0, -1.0, -1.0,
    9991.40625, -1.0, -1.0, -1.0, 10163.671875, -1.0, -1.0, -1.0,
    10335.9375, -1.0, -1.0, -1.0, 10508.203125, -1.0, -1.0, -1.0,
    10680.46875, -1.0, -1.0, -1.0, 10852.734375, -1.0, -1.0, -1.0,
    11025.0, -1.0, -1.0, -1.0, 11197.265625, -1.0, -1.0, -1.0,
    11369.53125, -1.0, -1.0, -1.0, 11541.796875, -1.0, -1.0, -1.0,
    11714.0625, -1.0, -1.0, -1.0, 11886.328125, -1.0, -1.0, -1.0,
    12058.59375, -1.0, -1.0, -1.0, 12230.859375, -1.0, -1.0, -1.0,
    12403.125, -1.0, -1.0, -1.0, 12575.390625, -1.0, -1.0, -1.0,
    12747.65625, -1.0, -1.0, -1.0, 12919.921875, -1.0, -1.0, -1.0,
    13092.1875, -1.0, -1.0, -1.0, 13264.453125, -1.0, -1.0, -1.0,
    13436.71875, -1.0, -1.0, -1.0, 13608.984375, -1.0, -1.0, -1.0,
    13781.25, -1.0, -1.0, -1.0, 13953.515625, -1.0, -1.0, -1.0,
    14125.78125, -1.0, -1.0, -1.0, 14298.046875, -1.0, -1.0, -1.0,
    14470.3125, -1.0, -1.0, -1.0, 14642.578125, -1.0, -1.0, -1.0,
    14814.84375, -1.0, -1.0, -1.0, 14987.109375, -1.0, -1.0, -1.0,
    15159.375, -1.0, -1.0, -1.0, 15331.640625, -1.0, -1.0, -1.0,
    15503.90625, -1.0, -1.0, -1.0, 15676.171875, -1.0, -1.0, -1.0,
    15848.4375, -1.0, -1.0, -1.0, 16020.703125, -1.0, -1.0, -1.0,
    16192.96875, -1.0, -1.0, -1.0, 16365.234375, -1.0, -1.0, -1.0,
    16537.5, -1.0, -1.0, -1.0, 16709.765625, -1.0, -1.0, -1.0,
    16882.03125, -1.0, -1.0, -1.0, 17054.296875, -1.0, -1.0, -1.0,
    17226.5625, -1.0, -1.0, -1.0, 17398.828125, -1.0, -1.0, -1.0,
    17571.09375, -1.0, -1.0, -1.0, 17743.359375, -1.0, -1.0, -1.0,
    17915.625, -1.0, -1.0, -1.0, 18087.890625, -1.0, -1.0, -1.0,
    18260.15625, -1.0, -1.0, -1.0, 18432.421875, -1.0, -1.0, -1.0,
    18604.6875, -1.0, -1.0, -1.0, 18776.953125, -1.0, -1.0, -1.0,
    18949.21875, -1.0, -1.0, -1.0, 19121.484375, -1.0, -1.0, -1.0,
    19293.75, -1.0, -1.0, -1.0, 19466.015625, -1.0, -1.0, -1.0,
    19638.28125, -1.0, -1.0, -1.0, 19810.546875, -1.0, -1.0, -1.0,
    19982.8125, -1.0, -1.0, -1.0, 20155.078125, -1.0, -1.0, -1.0,
    20327.34375, -1.0, -1.0, -1.0, 20499.609375, -1.0, -1.0, -1.0,
    20671.875, -1.0, -1.0, -1.0, 20844.140625, -1.0, -1.0, -1.0,
    21016.40625, -1.0, -1.0, -1.0, 21188.671875, -1.0, -1.0, -1.0,
    21360.9375, -1.0, -1.0, -1.0, 21533.203125, -1.0, -1.0, -1.0,
    21705.46875, -1.0, -1.0, -1.0, 21877.734375, -1.0, -1.0, -1.0};

static const xttest_reference_series series_harmonics_among_512_bins_seed_6 = {.name = "harmonics_among_512_bins_seed_6", .prefix = series_harmonics_among_512_bins_seed_6_prefix, .prefix_count = 1024, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_flat_harmonics_among_512_bins_prefix[1024] = {
    0.0, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    2.75, 0.0, 0.0, 0.0, 2.75, 0.0, 0.0, 0.0,
    -1.0, -1.0, -1.0, -1.0, 172.265625, -1.0, -1.0, -1.0,
    344.53125, -1.0, -1.0, -1.0, 516.796875, -1.0, -1.0, -1.0,
    689.0625, -1.0, -1.0, -1.0, 861.328125, -1.0, -1.0, -1.0,
    1033.59375, -1.0, -1.0, -1.0, 1205.859375, -1.0, -1.0, -1.0,
    1378.125, -1.0, -1.0, -1.0, 1550.390625, -1.0, -1.0, -1.0,
    1722.65625, -1.0, -1.0, -1.0, 1894.921875, -1.0, -1.0, -1.0,
    2067.1875, -1.0, -1.0, -1.0, 2239.453125, -1.0, -1.0, -1.0,
    2411.71875, -1.0, -1.0, -1.0, 2583.984375, -1.0, -1.0, -1.0,
    2756.25, -1.0, -1.0, -1.0, 2928.515625, -1.0, -1.0, -1.0,
    3100.78125, -1.0, -1.0, -1.0, 3273.046875, -1.0, -1.0, -1.0,
    3445.3125, -1.0, -1.0, -1.0, 3617.578125, -1.0, -1.0, -1.0,
    3789.84375, -1.0, -1.0, -1.0, 3962.109375, -1.0, -1.0, -1.0,
    4134.375, -1.0, -1.0, -1.0, 4306.640625, -1.0, -1.0, -1.0,
    4478.90625, -1.0, -1.0, -1.0, 4651.171875, -1.0, -1.0, -1.0,
    4823.4375, -1.0, -1.0, -1.0, 4995.703125, -1.0, -1.0, -1.0,
    5167.96875, -1.0, -1.0, -1.0, 5340.234375, -1.0, -1.0, -1.0,
    5512.5, -1.0, -1.0, -1.0, 5684.765625, -1.0, -1.0, -1.0,
    5857.03125, -1.0, -1.0, -1.0, 6029.296875, -1.0, -1.0, -1.0,
    6201.5625, -1.0, -1.0, -1.0, 6373.828125, -1.0, -1.0, -1.0,
    6546.09375, -1.0, -1.0, -1.0, 6718.359375, -1.0, -1.0, -1.0,
    6890.625, -1.0, -1.0, -1.0, 7062.890625, -1.0, -1.0, -1.0,
    7235.15625, -1.0, -1.0, -1.0, 7407.421875, -1.0, -1.0, -1.0,
    7579.6875, -1.0, -1.0, -1.0, 7751.953125, -1.0, -1.0, -1.0,
    7924.21875, -1.0, -1.0, -1.0, 8096.484375, -1.0, -1.0, -1.0,
    8268.75, -1.0, -1.0, -1.0, 8441.015625, -1.0, -1.0, -1.0,
    8613.28125, -1.0, -1.0, -1.0, 8785.546875, -1.0, -1.0, -1.0,
    8957.8125, -1.0, -1.0, -1.0, 9130.078125, -1.0, -1.0, -1.0,
    9302.34375, -1.0, -1.0, -1.0, 9474.609375, -1.0, -1.0, -1.0,
    9646.875, -1.0, -1.0, -1.0, 9819.140625, -1.0, -1.0, -1.0,
    9991.40625, -1.0, -1.0, -1.0, 10163.671875, -1.0, -1.0, -1.0,
    10335.9375, -1.0, -1.0, -1.0, 10508.203125, -1.0, -1.0, -1.0,
    10680.46875, -1.0, -1.0, -1.0, 10852.734375, -1.0, -1.0, -1.0,
    11025.0, -1.0, -1.0, -1.0, 11197.265625, -1.0, -1.0, -1.0,
    11369.53125, -1.0, -1.0, -1.0, 11541.796875, -1.0, -1.0, -1.0,
    11714.0625, -1.0, -1.0, -1.0, 11886.328125, -1.0, -1.0, -1.0,
    12058.59375, -1.0, -1.0, -1.0, 12230.859375, -1.0, -1.0, -1.0,
    12403.125, -1.0, -1.0, -1.0, 12575.390625, -1.0, -1.0, -1.0,
    12747.65625, -1.0, -1.0, -1.0, 12919.921875, -1.0, -1.0, -1.0,
    13092.1875, -1.0, -1.0, -1.0, 13264.453125, -1.0, -1.0, -1.0,
    13436.71875, -1.0, -1.0, -1.0, 13608.984375, -1.0, -1.0, -1.0,
    13781.25, -1.0, -1.0, -1.0, 13953.515625, -1.0, -1.0, -1.0,
    14125.78125, -1.0, -1.0, -1.0, 14298.046875, -1.0, -1.0, -1.0,
    14470.3125, -1.0, -1.0, -1.0, 14642.578125, -1.0, -1.0, -1.0,
    14814.84375, -1.0, -1.0, -1.0, 14987.109375, -1.0, -1.0, -1.0,
    15159.375, -1.0, -1.0, -1.0, 15331.640625, -1.0, -1.0, -1.0,
    15503.90625, -1.0, -1.0, -1.0, 15676.171875, -1.0, -1.0, -1.0,
    15848.4375, -1.0, -1.0, -1.0, 16020.703125, -1.0, -1.0, -1.0,
    16192.96875, -1.0, -1.0, -1.0, 16365.234375, -1.0, -1.0, -1.0,
    16537.5, -1.0, -1.0, -1.0, 16709.765625, -1.0, -1.0, -1.0,
    16882.03125, -1.0, -1.0, -1.0, 17054.296875, -1.0, -1.0, -1.0,
    17226.5625, -1.0, -1.0, -1.0, 17398.828125, -1.0, -1.0, -1.0,
    17571.09375, -1.0, -1.0, -1.0, 17743.359375, -1.0, -1.0, -1.0,
    17915.625, -1.0, -1.0, -1.0, 18087.890625, -1.0, -1.0, -1.0,
    18260.15625, -1.0, -1.0, -1.0, 18432.421875, -1.0, -1.0, -1.0,
    18604.6875, -1.0, -1.0, -1.0, 18776.953125, -1.0, -1.0, -1.0,
    18949.21875, -1.0, -1.0, -1.0, 19121.484375, -1.0, -1.0, -1.0,
    19293.75, -1.0, -1.0, -1.0, 19466.015625, -1.0, -1.0, -1.0,
    19638.28125, -1.0, -1.0, -1.0, 19810.546875, -1.0, -1.0, -1.0,
    19982.8125, -1.0, -1.0, -1.0, 20155.078125, -1.0, -1.0, -1.0,
    20327.34375, -1.0, -1.0, -1.0, 20499.609375, -1.0, -1.0, -1.0,
    20671.875, -1.0, -1.0, -1.0, 20844.140625, -1.0, -1.0, -1.0,
    21016.40625, -1.0, -1.0, -1.0, 21188.671875, -1.0, -1.0, -1.0,
    21360.9375, -1.0, -1.0, -1.0, 21533.203125, -1.0, -1.0, -1.0,
    21705.46875, -1.0, -1.0, -1.0, 21877.734375, -1.0, -1.0, -1.0};

static const xttest_reference_series series_flat_harmonics_among_512_bins = {.name = "flat_harmonics_among_512_bins", .prefix = series_flat_harmonics_among_512_bins_prefix, .prefix_count = 1024, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_harmonics_among_512_bins_seed_6_times_65536_prefix[1024] = {
    0.0, 0.0, 0.0, 0.0, 97648.639999999999, 0.0, 0.0, 0.0,
    359137.28000000003, 0.0, 0.0, 0.0, 565575.68000000005, 0.0, 0.0, 0.0,
    190709.76000000001, 0.0, 0.0, 0.0, 559677.43999999994, 0.0, 0.0, 0.0,
    130416.64, 0.0, 0.0, 0.0, 608174.07999999996, 0.0, 0.0, 0.0,
    401735.67999999999, 0.0, 0.0, 0.0, 408944.64000000001, 0.0, 0.0, 0.0,
    627179.52000000002, 0.0, 0.0, 0.0, 201850.88, 0.0, 0.0, 0.0,
    254935.04000000001, 0.0, 0.0, 0.0, 300810.23999999999, 0.0, 0.0, 0.0,
    272629.76000000001, 0.0, 0.0, 0.0, 587202.56000000006, 0.0, 0.0, 0.0,
    334888.96000000002, 0.0, 0.0, 0.0, 642908.16000000003, 0.0, 0.0, 0.0,
    366346.23999999999, 0.0, 0.0, 0.0, 439746.56, 0.0, 0.0, 0.0,
    109445.12, 0.0, 0.0, 0.0, 509214.71999999997, 0.0, 0.0, 0.0,
    86507.520000000004, 0.0, 0.0, 0.0, 620625.92000000004, 0.0, 0.0, 0.0,
    513146.88, 0.0, 0.0, 0.0, 589168.64000000001, 0.0, 0.0, 0.0,
    304087.03999999998, 0.0, 0.0, 0.0, 429916.15999999997, 0.0, 0.0, 0.0,
    102236.16, 0.0, 0.0, 0.0, 268697.59999999998, 0.0, 0.0, 0.0,
    209059.84, 0.0, 0.0, 0.0, 157941.76000000001, 0.0, 0.0, 0.0,
    376832.0, 0.0, 0.0, 0.0, 409600.0, 0.0, 0.0, 0.0,
    254279.67999999999, 0.0, 0.0, 0.0, 568197.12, 0.0, 0.0, 0.0,
    560988.16000000003, 0.0, 0.0, 0.0, 219545.60000000001, 0.0, 0.0, 0.0,
    246415.35999999999, 0.0, 0.0, 0.0, 372244.47999999998, 0.0, 0.0, 0.0,
    131727.35999999999, 0.0, 0.0, 0.0, 620625.92000000004, 0.0, 0.0, 0.0,
    395837.44, 0.0, 0.0, 0.0, 572784.64000000001, 0.0, 0.0, 0.0,
    345374.71999999997, 0.0, 0.0, 0.0, 605552.64000000001, 0.0, 0.0, 0.0,
    391905.28000000003, 0.0, 0.0, 0.0, 106823.67999999999, 0.0, 0.0, 0.0,
    563609.59999999998, 0.0, 0.0, 0.0, 520355.84000000003, 0.0, 0.0, 0.0,
    211025.92000000001, 0.0, 0.0, 0.0, 495452.15999999997, 0.0, 0.0, 0.0,
    505282.56, 0.0, 0.0, 0.0, 649461.76000000001, 0.0, 0.0, 0.0,
    123207.67999999999, 0.0, 0.0, 0.0, 633733.12, 0.0, 0.0, 0.0,
    578682.88, 0.0, 0.0, 0.0, 70778.880000000005, 0.0, 0.0, 0.0,
    535429.12, 0.0, 0.0, 0.0, 213647.35999999999, 0.0, 0.0, 0.0,
    95682.559999999998, 0.0, 0.0, 0.0, 421396.47999999998, 0.0, 0.0, 0.0,
    462028.79999999999, 0.0, 0.0, 0.0, 460062.71999999997, 0.0, 0.0, 0.0,
    113377.28, 0.0, 0.0, 0.0, 524288.0, 0.0, 0.0, 0.0,
    321126.40000000002, 0.0, 0.0, 0.0, 496762.88, 0.0, 0.0, 0.0,
    140247.04000000001, 0.0, 0.0, 0.0, 147456.0, 0.0, 0.0, 0.0,
    615383.04000000004, 0.0, 0.0, 0.0, 293601.28000000003, 0.0, 0.0, 0.0,
    190709.76000000001, 0.0, 0.0, 0.0, 104857.60000000001, 0.0, 0.0, 0.0,
    11141.120000000001, 0.0, 0.0, 0.0, 532807.68000000005, 0.0, 0.0, 0.0,
    260833.28, 0.0, 0.0, 0.0, 45219.839999999997, 0.0, 0.0, 0.0,
    438435.84000000003, 0.0, 0.0, 0.0, 429260.79999999999, 0.0, 0.0, 0.0,
    550502.40000000002, 0.0, 0.0, 0.0, 634388.47999999998, 0.0, 0.0, 0.0,
    475791.35999999999, 0.0, 0.0, 0.0, 475791.35999999999, 0.0, 0.0, 0.0,
    183500.79999999999, 0.0, 0.0, 0.0, 634388.47999999998, 0.0, 0.0, 0.0,
    532152.31999999995, 0.0, 0.0, 0.0, 231997.44, 0.0, 0.0, 0.0,
    401080.32000000001, 0.0, 0.0, 0.0, 138280.95999999999, 0.0, 0.0, 0.0,
    475791.35999999999, 0.0, 0.0, 0.0, 287047.67999999999, 0.0, 0.0, 0.0,
    412876.79999999999, 0.0, 0.0, 0.0, 447610.88, 0.0, 0.0, 0.0,
    101580.8, 0.0, 0.0, 0.0, 559677.43999999994, 0.0, 0.0, 0.0,
    180879.35999999999, 0.0, 0.0, 0.0, 484966.40000000002, 0.0, 0.0, 0.0,
    297533.44, 0.0, 0.0, 0.0, 606863.35999999999, 0.0, 0.0, 0.0,
    648151.04000000004, 0.0, 0.0, 0.0, 325058.56, 0.0, 0.0, 0.0,
    404357.12, 0.0, 0.0, 0.0, 627179.52000000002, 0.0, 0.0, 0.0,
    121241.60000000001, 0.0, 0.0, 0.0, 252968.95999999999, 0.0, 0.0, 0.0,
    95027.199999999997, 0.0, 0.0, 0.0, 305397.76000000001, 0.0, 0.0, 0.0,
    108134.39999999999, 0.0, 0.0, 0.0, 313917.44, 0.0, 0.0, 0.0,
    490209.28000000003, 0.0, 0.0, 0.0, 316538.88, 0.0, 0.0, 0.0,
    395837.44, 0.0, 0.0, 0.0, 264765.44, 0.0, 0.0, 0.0,
    460062.71999999997, 0.0, 0.0, 0.0, 214302.72, 0.0, 0.0, 0.0,
    226754.56, 0.0, 0.0, 0.0, 17694.720000000001, 0.0, 0.0, 0.0,
    160563.20000000001, 0.0, 0.0, 0.0, 337510.40000000002, 0.0, 0.0, 0.0,
    420085.76000000001, 0.0, 0.0, 0.0, 521011.20000000001, 0.0, 0.0, 0.0,
    470548.47999999998, 0.0, 0.0, 0.0, 631111.68000000005, 0.0, 0.0, 0.0,
    243793.92000000001, 0.0, 0.0, 0.0, 334233.59999999998, 0.0, 0.0, 0.0,
    205783.04000000001, 0.0, 0.0, 0.0, 311951.35999999999, 0.0, 0.0, 0.0,
    -1.0, -1.0, -1.0, -1.0, 172.265625, -1.0, -1.0, -1.0,
    344.53125, -1.0, -1.0, -1.0, 516.796875, -1.0, -1.0, -1.0,
    689.0625, -1.0, -1.0, -1.0, 861.328125, -1.0, -1.0, -1.0,
    1033.59375, -1.0, -1.0, -1.0, 1205.859375, -1.0, -1.0, -1.0,
    1378.125, -1.0, -1.0, -1.0, 1550.390625, -1.0, -1.0, -1.0,
    1722.65625, -1.0, -1.0, -1.0, 1894.921875, -1.0, -1.0, -1.0,
    2067.1875, -1.0, -1.0, -1.0, 2239.453125, -1.0, -1.0, -1.0,
    2411.71875, -1.0, -1.0, -1.0, 2583.984375, -1.0, -1.0, -1.0,
    2756.25, -1.0, -1.0, -1.0, 2928.515625, -1.0, -1.0, -1.0,
    3100.78125, -1.0, -1.0, -1.0, 3273.046875, -1.0, -1.0, -1.0,
    3445.3125, -1.0, -1.0, -1.0, 3617.578125, -1.0, -1.0, -1.0,
    3789.84375, -1.0, -1.0, -1.0, 3962.109375, -1.0, -1.0, -1.0,
    4134.375, -1.0, -1.0, -1.0, 4306.640625, -1.0, -1.0, -1.0,
    4478.90625, -1.0, -1.0, -1.0, 4651.171875, -1.0, -1.0, -1.0,
    4823.4375, -1.0, -1.0, -1.0, 4995.703125, -1.0, -1.0, -1.0,
    5167.96875, -1.0, -1.0, -1.0, 5340.234375, -1.0, -1.0, -1.0,
    5512.5, -1.0, -1.0, -1.0, 5684.765625, -1.0, -1.0, -1.0,
    5857.03125, -1.0, -1.0, -1.0, 6029.296875, -1.0, -1.0, -1.0,
    6201.5625, -1.0, -1.0, -1.0, 6373.828125, -1.0, -1.0, -1.0,
    6546.09375, -1.0, -1.0, -1.0, 6718.359375, -1.0, -1.0, -1.0,
    6890.625, -1.0, -1.0, -1.0, 7062.890625, -1.0, -1.0, -1.0,
    7235.15625, -1.0, -1.0, -1.0, 7407.421875, -1.0, -1.0, -1.0,
    7579.6875, -1.0, -1.0, -1.0, 7751.953125, -1.0, -1.0, -1.0,
    7924.21875, -1.0, -1.0, -1.0, 8096.484375, -1.0, -1.0, -1.0,
    8268.75, -1.0, -1.0, -1.0, 8441.015625, -1.0, -1.0, -1.0,
    8613.28125, -1.0, -1.0, -1.0, 8785.546875, -1.0, -1.0, -1.0,
    8957.8125, -1.0, -1.0, -1.0, 9130.078125, -1.0, -1.0, -1.0,
    9302.34375, -1.0, -1.0, -1.0, 9474.609375, -1.0, -1.0, -1.0,
    9646.875, -1.0, -1.0, -1.0, 9819.140625, -1.0, -1.0, -1.0,
    9991.40625, -1.0, -1.0, -1.0, 10163.671875, -1.0, -1.0, -1.0,
    10335.9375, -1.0, -1.0, -1.0, 10508.203125, -1.0, -1.0, -1.0,
    10680.46875, -1.0, -1.0, -1.0, 10852.734375, -1.0, -1.0, -1.0,
    11025.0, -1.0, -1.0, -1.0, 11197.265625, -1.0, -1.0, -1.0,
    11369.53125, -1.0, -1.0, -1.0, 11541.796875, -1.0, -1.0, -1.0,
    11714.0625, -1.0, -1.0, -1.0, 11886.328125, -1.0, -1.0, -1.0,
    12058.59375, -1.0, -1.0, -1.0, 12230.859375, -1.0, -1.0, -1.0,
    12403.125, -1.0, -1.0, -1.0, 12575.390625, -1.0, -1.0, -1.0,
    12747.65625, -1.0, -1.0, -1.0, 12919.921875, -1.0, -1.0, -1.0,
    13092.1875, -1.0, -1.0, -1.0, 13264.453125, -1.0, -1.0, -1.0,
    13436.71875, -1.0, -1.0, -1.0, 13608.984375, -1.0, -1.0, -1.0,
    13781.25, -1.0, -1.0, -1.0, 13953.515625, -1.0, -1.0, -1.0,
    14125.78125, -1.0, -1.0, -1.0, 14298.046875, -1.0, -1.0, -1.0,
    14470.3125, -1.0, -1.0, -1.0, 14642.578125, -1.0, -1.0, -1.0,
    14814.84375, -1.0, -1.0, -1.0, 14987.109375, -1.0, -1.0, -1.0,
    15159.375, -1.0, -1.0, -1.0, 15331.640625, -1.0, -1.0, -1.0,
    15503.90625, -1.0, -1.0, -1.0, 15676.171875, -1.0, -1.0, -1.0,
    15848.4375, -1.0, -1.0, -1.0, 16020.703125, -1.0, -1.0, -1.0,
    16192.96875, -1.0, -1.0, -1.0, 16365.234375, -1.0, -1.0, -1.0,
    16537.5, -1.0, -1.0, -1.0, 16709.765625, -1.0, -1.0, -1.0,
    16882.03125, -1.0, -1.0, -1.0, 17054.296875, -1.0, -1.0, -1.0,
    17226.5625, -1.0, -1.0, -1.0, 17398.828125, -1.0, -1.0, -1.0,
    17571.09375, -1.0, -1.0, -1.0, 17743.359375, -1.0, -1.0, -1.0,
    17915.625, -1.0, -1.0, -1.0, 18087.890625, -1.0, -1.0, -1.0,
    18260.15625, -1.0, -1.0, -1.0, 18432.421875, -1.0, -1.0, -1.0,
    18604.6875, -1.0, -1.0, -1.0, 18776.953125, -1.0, -1.0, -1.0,
    18949.21875, -1.0, -1.0, -1.0, 19121.484375, -1.0, -1.0, -1.0,
    19293.75, -1.0, -1.0, -1.0, 19466.015625, -1.0, -1.0, -1.0,
    19638.28125, -1.0, -1.0, -1.0, 19810.546875, -1.0, -1.0, -1.0,
    19982.8125, -1.0, -1.0, -1.0, 20155.078125, -1.0, -1.0, -1.0,
    20327.34375, -1.0, -1.0, -1.0, 20499.609375, -1.0, -1.0, -1.0,
    20671.875, -1.0, -1.0, -1.0, 20844.140625, -1.0, -1.0, -1.0,
    21016.40625, -1.0, -1.0, -1.0, 21188.671875, -1.0, -1.0, -1.0,
    21360.9375, -1.0, -1.0, -1.0, 21533.203125, -1.0, -1.0, -1.0,
    21705.46875, -1.0, -1.0, -1.0, 21877.734375, -1.0, -1.0, -1.0};

static const xttest_reference_series series_harmonics_among_512_bins_seed_6_times_65536 = {.name = "harmonics_among_512_bins_seed_6_times_65536", .prefix = series_harmonics_among_512_bins_seed_6_times_65536_prefix, .prefix_count = 1024, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_harmonics_among_512_bins_seed_6_over_65536_prefix[1024] = {
    0.0, 0.0, 0.0, 0.0, 2.2735595703125e-05, 0.0, 0.0, 0.0,
    8.3618164062500007e-05, 0.0, 0.0, 0.0, 0.00013168334960937501, 0.0, 0.0, 0.0,
    4.4403076171875002e-05, 0.0, 0.0, 0.0, 0.00013031005859374999, 0.0, 0.0, 0.0,
    3.0364990234375e-05, 0.0, 0.0, 0.0, 0.00014160156249999999, 0.0, 0.0, 0.0,
    9.3536376953124998e-05, 0.0, 0.0, 0.0, 9.5214843750000003e-05, 0.0, 0.0, 0.0,
    0.000146026611328125, 0.0, 0.0, 0.0, 4.6997070312500001e-05, 0.0, 0.0, 0.0,
    5.9356689453125002e-05, 0.0, 0.0, 0.0, 7.0037841796874998e-05, 0.0, 0.0, 0.0,
    6.3476562500000002e-05, 0.0, 0.0, 0.0, 0.00013671875000000001, 0.0, 0.0, 0.0,
    7.7972412109375005e-05, 0.0, 0.0, 0.0, 0.00014968872070312501, 0.0, 0.0, 0.0,
    8.5296630859374998e-05, 0.0, 0.0, 0.0, 0.000102386474609375, 0.0, 0.0, 0.0,
    2.5482177734374999e-05, 0.0, 0.0, 0.0, 0.00011856079101562499, 0.0, 0.0, 0.0,
    2.0141601562500001e-05, 0.0, 0.0, 0.0, 0.00014450073242187501, 0.0, 0.0, 0.0,
    0.000119476318359375, 0.0, 0.0, 0.0, 0.000137176513671875, 0.0, 0.0, 0.0,
    7.0800781249999995e-05, 0.0, 0.0, 0.0, 0.00010009765624999999, 0.0, 0.0, 0.0,
    2.3803710937500001e-05, 0.0, 0.0, 0.0, 6.2561035156249995e-05, 0.0, 0.0, 0.0,
    4.8675537109374999e-05, 0.0, 0.0, 0.0, 3.6773681640625002e-05, 0.0, 0.0, 0.0,
    8.7738037109375e-05, 0.0, 0.0, 0.0, 9.5367431640625e-05, 0.0, 0.0, 0.0,
    5.9204101562499998e-05, 0.0, 0.0, 0.0, 0.000132293701171875, 0.0, 0.0, 0.0,
    0.00013061523437500001, 0.0, 0.0, 0.0, 5.1116943359375001e-05, 0.0, 0.0, 0.0,
    5.7373046874999997e-05, 0.0, 0.0, 0.0, 8.6669921874999996e-05, 0.0, 0.0, 0.0,
    3.0670166015624997e-05, 0.0, 0.0, 0.0, 0.00014450073242187501, 0.0, 0.0, 0.0,
    9.2163085937500001e-05, 0.0, 0.0, 0.0, 0.00013336181640625, 0.0, 0.0, 0.0,
    8.0413818359374993e-05, 0.0, 0.0, 0.0, 0.0001409912109375, 0.0, 0.0, 0.0,
    9.1247558593750007e-05, 0.0, 0.0, 0.0, 2.4871826171874998e-05, 0.0, 0.0, 0.0,
    0.00013122558593749999, 0.0, 0.0, 0.0, 0.00012115478515625001, 0.0, 0.0, 0.0,
    4.9133300781250003e-05, 0.0, 0.0, 0.0, 0.00011535644531249999, 0.0, 0.0, 0.0,
    0.000117645263671875, 0.0, 0.0, 0.0, 0.000151214599609375, 0.0, 0.0, 0.0,
    2.8686523437499998e-05, 0.0, 0.0, 0.0, 0.000147552490234375, 0.0, 0.0, 0.0,
    0.000134735107421875, 0.0, 0.0, 0.0, 1.6479492187500001e-05, 0.0, 0.0, 0.0,
    0.000124664306640625, 0.0, 0.0, 0.0, 4.9743652343749997e-05, 0.0, 0.0, 0.0,
    2.2277832031249999e-05, 0.0, 0.0, 0.0, 9.8114013671874996e-05, 0.0, 0.0, 0.0,
    0.000107574462890625, 0.0, 0.0, 0.0, 0.00010711669921874999, 0.0, 0.0, 0.0,
    2.6397705078125e-05, 0.0, 0.0, 0.0, 0.0001220703125, 0.0, 0.0, 0.0,
    7.4768066406250005e-05, 0.0, 0.0, 0.0, 0.00011566162109375, 0.0, 0.0, 0.0,
    3.2653808593750002e-05, 0.0, 0.0, 0.0, 3.4332275390625e-05, 0.0, 0.0, 0.0,
    0.00014328002929687501, 0.0, 0.0, 0.0, 6.8359375000000007e-05, 0.0, 0.0, 0.0,
    4.4403076171875002e-05, 0.0, 0.0, 0.0, 2.4414062500000001e-05, 0.0, 0.0, 0.0,
    2.5939941406250002e-06, 0.0, 0.0, 0.0, 0.00012405395507812501, 0.0, 0.0, 0.0,
    6.072998046875e-05, 0.0, 0.0, 0.0, 1.0528564453124999e-05, 0.0, 0.0, 0.0,
    0.00010208129882812501, 0.0, 0.0, 0.0, 9.9945068359374997e-05, 0.0, 0.0, 0.0,
    0.00012817382812500001, 0.0, 0.0, 0.0, 0.000147705078125, 0.0, 0.0, 0.0,
    0.00011077880859375, 0.0, 0.0, 0.0, 0.00011077880859375, 0.0, 0.0, 0.0,
    4.2724609374999997e-05, 0.0, 0.0, 0.0, 0.000147705078125, 0.0, 0.0, 0.0,
    0.00012390136718749999, 0.0, 0.0, 0.0, 5.4016113281250001e-05, 0.0, 0.0, 0.0,
    9.3383789062500002e-05, 0.0, 0.0, 0.0, 3.2196044921874998e-05, 0.0, 0.0, 0.0,
    0.00011077880859375, 0.0, 0.0, 0.0, 6.6833496093749998e-05, 0.0, 0.0, 0.0,
    9.6130371093749997e-05, 0.0, 0.0, 0.0, 0.000104217529296875, 0.0, 0.0, 0.0,
    2.3651123046875001e-05, 0.0, 0.0, 0.0, 0.00013031005859374999, 0.0, 0.0, 0.0,
    4.2114257812499997e-05, 0.0, 0.0, 0.0, 0.00011291503906250001, 0.0, 0.0, 0.0,
    6.9274902343750001e-05, 0.0, 0.0, 0.0, 0.00014129638671875, 0.0, 0.0, 0.0,
    0.00015090942382812501, 0.0, 0.0, 0.0, 7.5683593749999999e-05, 0.0, 0.0, 0.0,
    9.4146728515624999e-05, 0.0, 0.0, 0.0, 0.000146026611328125, 0.0, 0.0, 0.0,
    2.8228759765625001e-05, 0.0, 0.0, 0.0, 5.8898925781249998e-05, 0.0, 0.0, 0.0,
    2.2125244140624999e-05, 0.0, 0.0, 0.0, 7.1105957031250002e-05, 0.0, 0.0, 0.0,
    2.5177001953124999e-05, 0.0, 0.0, 0.0, 7.3089599609375001e-05, 0.0, 0.0, 0.0,
    0.00011413574218750001, 0.0, 0.0, 0.0, 7.3699951171875001e-05, 0.0, 0.0, 0.0,
    9.2163085937500001e-05, 0.0, 0.0, 0.0, 6.1645507812500001e-05, 0.0, 0.0, 0.0,
    0.00010711669921874999, 0.0, 0.0, 0.0, 4.9896240234375e-05, 0.0, 0.0, 0.0,
    5.2795410156249999e-05, 0.0, 0.0, 0.0, 4.1198730468750003e-06, 0.0, 0.0, 0.0,
    3.7384033203125003e-05, 0.0, 0.0, 0.0, 7.8582763671875005e-05, 0.0, 0.0, 0.0,
    9.7808837890625002e-05, 0.0, 0.0, 0.0, 0.000121307373046875, 0.0, 0.0, 0.0,
    0.00010955810546875, 0.0, 0.0, 0.0, 0.00014694213867187501, 0.0, 0.0, 0.0,
    5.6762695312500003e-05, 0.0, 0.0, 0.0, 7.7819824218749995e-05, 0.0, 0.0, 0.0,
    4.7912597656250002e-05, 0.0, 0.0, 0.0, 7.2631835937499997e-05, 0.0, 0.0, 0.0,
    -1.0, -1.0, -1.0, -1.0, 172.265625, -1.0, -1.0, -1.0,
    344.53125, -1.0, -1.0, -1.0, 516.796875, -1.0, -1.0, -1.0,
    689.0625, -1.0, -1.0, -1.0, 861.328125, -1.0, -1.0, -1.0,
    1033.59375, -1.0, -1.0, -1.0, 1205.859375, -1.0, -1.0, -1.0,
    1378.125, -1.0, -1.0, -1.0, 1550.390625, -1.0, -1.0, -1.0,
    1722.65625, -1.0, -1.0, -1.0, 1894.921875, -1.0, -1.0, -1.0,
    2067.1875, -1.0, -1.0, -1.0, 2239.453125, -1.0, -1.0, -1.0,
    2411.71875, -1.0, -1.0, -1.0, 2583.984375, -1.0, -1.0, -1.0,
    2756.25, -1.0, -1.0, -1.0, 2928.515625, -1.0, -1.0, -1.0,
    3100.78125, -1.0, -1.0, -1.0, 3273.046875, -1.0, -1.0, -1.0,
    3445.3125, -1.0, -1.0, -1.0, 3617.578125, -1.0, -1.0, -1.0,
    3789.84375, -1.0, -1.0, -1.0, 3962.109375, -1.0, -1.0, -1.0,
    4134.375, -1.0, -1.0, -1.0, 4306.640625, -1.0, -1.0, -1.0,
    4478.90625, -1.0, -1.0, -1.0, 4651.171875, -1.0, -1.0, -1.0,
    4823.4375, -1.0, -1.0, -1.0, 4995.703125, -1.0, -1.0, -1.0,
    5167.96875, -1.0, -1.0, -1.0, 5340.234375, -1.0, -1.0, -1.0,
    5512.5, -1.0, -1.0, -1.0, 5684.765625, -1.0, -1.0, -1.0,
    5857.03125, -1.0, -1.0, -1.0, 6029.296875, -1.0, -1.0, -1.0,
    6201.5625, -1.0, -1.0, -1.0, 6373.828125, -1.0, -1.0, -1.0,
    6546.09375, -1.0, -1.0, -1.0, 6718.359375, -1.0, -1.0, -1.0,
    6890.625, -1.0, -1.0, -1.0, 7062.890625, -1.0, -1.0, -1.0,
    7235.15625, -1.0, -1.0, -1.0, 7407.421875, -1.0, -1.0, -1.0,
    7579.6875, -1.0, -1.0, -1.0, 7751.953125, -1.0, -1.0, -1.0,
    7924.21875, -1.0, -1.0, -1.0, 8096.484375, -1.0, -1.0, -1.0,
    8268.75, -1.0, -1.0, -1.0, 8441.015625, -1.0, -1.0, -1.0,
    8613.28125, -1.0, -1.0, -1.0, 8785.546875, -1.0, -1.0, -1.0,
    8957.8125, -1.0, -1.0, -1.0, 9130.078125, -1.0, -1.0, -1.0,
    9302.34375, -1.0, -1.0, -1.0, 9474.609375, -1.0, -1.0, -1.0,
    9646.875, -1.0, -1.0, -1.0, 9819.140625, -1.0, -1.0, -1.0,
    9991.40625, -1.0, -1.0, -1.0, 10163.671875, -1.0, -1.0, -1.0,
    10335.9375, -1.0, -1.0, -1.0, 10508.203125, -1.0, -1.0, -1.0,
    10680.46875, -1.0, -1.0, -1.0, 10852.734375, -1.0, -1.0, -1.0,
    11025.0, -1.0, -1.0, -1.0, 11197.265625, -1.0, -1.0, -1.0,
    11369.53125, -1.0, -1.0, -1.0, 11541.796875, -1.0, -1.0, -1.0,
    11714.0625, -1.0, -1.0, -1.0, 11886.328125, -1.0, -1.0, -1.0,
    12058.59375, -1.0, -1.0, -1.0, 12230.859375, -1.0, -1.0, -1.0,
    12403.125, -1.0, -1.0, -1.0, 12575.390625, -1.0, -1.0, -1.0,
    12747.65625, -1.0, -1.0, -1.0, 12919.921875, -1.0, -1.0, -1.0,
    13092.1875, -1.0, -1.0, -1.0, 13264.453125, -1.0, -1.0, -1.0,
    13436.71875, -1.0, -1.0, -1.0, 13608.984375, -1.0, -1.0, -1.0,
    13781.25, -1.0, -1.0, -1.0, 13953.515625, -1.0, -1.0, -1.0,
    14125.78125, -1.0, -1.0, -1.0, 14298.046875, -1.0, -1.0, -1.0,
    14470.3125, -1.0, -1.0, -1.0, 14642.578125, -1.0, -1.0, -1.0,
    14814.84375, -1.0, -1.0, -1.0, 14987.109375, -1.0, -1.0, -1.0,
    15159.375, -1.0, -1.0, -1.0, 15331.640625, -1.0, -1.0, -1.0,
    15503.90625, -1.0, -1.0, -1.0, 15676.171875, -1.0, -1.0, -1.0,
    15848.4375, -1.0, -1.0, -1.0, 16020.703125, -1.0, -1.0, -1.0,
    16192.96875, -1.0, -1.0, -1.0, 16365.234375, -1.0, -1.0, -1.0,
    16537.5, -1.0, -1.0, -1.0, 16709.765625, -1.0, -1.0, -1.0,
    16882.03125, -1.0, -1.0, -1.0, 17054.296875, -1.0, -1.0, -1.0,
    17226.5625, -1.0, -1.0, -1.0, 17398.828125, -1.0, -1.0, -1.0,
    17571.09375, -1.0, -1.0, -1.0, 17743.359375, -1.0, -1.0, -1.0,
    17915.625, -1.0, -1.0, -1.0, 18087.890625, -1.0, -1.0, -1.0,
    18260.15625, -1.0, -1.0, -1.0, 18432.421875, -1.0, -1.0, -1.0,
    18604.6875, -1.0, -1.0, -1.0, 18776.953125, -1.0, -1.0, -1.0,
    18949.21875, -1.0, -1.0, -1.0, 19121.484375, -1.0, -1.0, -1.0,
    19293.75, -1.0, -1.0, -1.0, 19466.015625, -1.0, -1.0, -1.0,
    19638.28125, -1.0, -1.0, -1.0, 19810.546875, -1.0, -1.0, -1.0,
    19982.8125, -1.0, -1.0, -1.0, 20155.078125, -1.0, -1.0, -1.0,
    20327.34375, -1.0, -1.0, -1.0, 20499.609375, -1.0, -1.0, -1.0,
    20671.875, -1.0, -1.0, -1.0, 20844.140625, -1.0, -1.0, -1.0,
    21016.40625, -1.0, -1.0, -1.0, 21188.671875, -1.0, -1.0, -1.0,
    21360.9375, -1.0, -1.0, -1.0, 21533.203125, -1.0, -1.0, -1.0,
    21705.46875, -1.0, -1.0, -1.0, 21877.734375, -1.0, -1.0, -1.0};

static const xttest_reference_series series_harmonics_among_512_bins_seed_6_over_65536 = {.name = "harmonics_among_512_bins_seed_6_over_65536", .prefix = series_harmonics_among_512_bins_seed_6_over_65536_prefix, .prefix_count = 1024, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_harmonics_among_2048_bins_seed_7_prefix[4096] = {
    0.0, 0.0, 0.0, 0.0, 4.9299999999999997, 0.0, 0.0, 0.0,
    9.5500000000000007, 0.0, 0.0, 0.0, 9.0600000000000005, 0.0, 0.0, 0.0,
    2.73, 0.0, 0.0, 0.0, 2.6699999999999999, 0.0, 0.0, 0.0,
    1.3899999999999999, 0.0, 0.0, 0.0, 4.0300000000000002, 0.0, 0.0, 0.0,
    3.2200000000000002, 0.0, 0.0, 0.0, 9.8100000000000005, 0.0, 0.0, 0.0,
    7.0899999999999999, 0.0, 0.0, 0.0, 4.21, 0.0, 0.0, 0.0,
    5.5899999999999999, 0.0, 0.0, 0.0, 1.9399999999999999, 0.0, 0.0, 0.0,
    6.3499999999999996, 0.0, 0.0, 0.0, 2.27, 0.0, 0.0, 0.0,
    0.64000000000000001, 0.0, 0.0, 0.0, 8.9199999999999999, 0.0, 0.0, 0.0,
    1.5700000000000001, 0.0, 0.0, 0.0, 0.81000000000000005, 0.0, 0.0, 0.0,
    9.5899999999999999, 0.0, 0.0, 0.0, 9.5999999999999996, 0.0, 0.0, 0.0,
    3.6299999999999999, 0.0, 0.0, 0.0, 6.2699999999999996, 0.0, 0.0, 0.0,
    2.1600000000000001, 0.0, 0.0, 0.0, 8.0199999999999996, 0.0, 0.0, 0.0,
    7.9800000000000004, 0.0, 0.0, 0.0, 0.69999999999999996, 0.0, 0.0, 0.0,
    7.7599999999999998, 0.0, 0.0, 0.0, 2.9900000000000002, 0.0, 0.0, 0.0,
    6.04, 0.0, 0.0, 0.0, 2.3199999999999998, 0.0, 0.0, 0.0,
    1.6299999999999999, 0.0, 0.0, 0.0, 2.8599999999999999, 0.0, 0.0, 0.0,
    7.5599999999999996, 0.0, 0.0, 0.0, 7.3200000000000003, 0.0, 0.0, 0.0,
    3.7799999999999998, 0.0, 0.0, 0.0, 4.4100000000000001, 0.0, 0.0, 0.0,
    0.14000000000000001, 0.0, 0.0, 0.0, 0.79000000000000004, 0.0, 0.0, 0.0,
    3.7999999999999998, 0.0, 0.0, 0.0, 0.93000000000000005, 0.0, 0.0, 0.0,
    1.98, 0.0, 0.0, 0.0, 6.5199999999999996, 0.0, 0.0, 0.0,
    7.5999999999999996, 0.0, 0.0, 0.0, 9.9199999999999999, 0.0, 0.0, 0.0,
    6.5999999999999996, 0.0, 0.0, 0.0, 5.5800000000000001, 0.0, 0.0, 0.0,
    9.1999999999999993, 0.0, 0.0, 0.0, 7.5, 0.0, 0.0, 0.0,
    1.5, 0.0, 0.0, 0.0, 4.1600000000000001, 0.0, 0.0, 0.0,
    0.68000000000000005, 0.0, 0.0, 0.0, 6.6299999999999999, 0.0, 0.0, 0.0,
    2.2400000000000002, 0.0, 0.0, 0.0, 4.4100000000000001, 0.0, 0.0, 0.0,
    0.66000000000000003, 0.0, 0.0, 0.0, 0.57999999999999996, 0.0, 0.0, 0.0,
    5.9299999999999997, 0.0, 0.0, 0.0, 6.2300000000000004, 0.0, 0.0, 0.0,
    7.5999999999999996, 0.0, 0.0, 0.0, 9.1500000000000004, 0.0, 0.0, 0.0,
    5.1900000000000004, 0.0, 0.0, 0.0, 5.9500000000000002, 0.0, 0.0, 0.0,
    4.3899999999999997, 0.0, 0.0, 0.0, 4.29, 0.0, 0.0, 0.0,
    3.71, 0.0, 0.0, 0.0, 4.0300000000000002, 0.0, 0.0, 0.0,
    0.12, 0.0, 0.0, 0.0, 0.87, 0.0, 0.0, 0.0,
    5.0199999999999996, 0.0, 0.0, 0.0, 2.3700000000000001, 0.0, 0.0, 0.0,
    3.0699999999999998, 0.0, 0.0, 0.0, 3.2200000000000002, 0.0, 0.0, 0.0,
    6.2400000000000002, 0.0, 0.0, 0.0, 2.1800000000000002, 0.0, 0.0, 0.0,
    2.8500000000000001, 0.0, 0.0, 0.0, 8.75, 0.0, 0.0, 0.0,
    5.2999999999999998, 0.0, 0.0, 0.0, 0.64000000000000001, 0.0, 0.0, 0.0,
    0.93999999999999995, 0.0, 0.0, 0.0, 0.68000000000000005, 0.0, 0.0, 0.0,
    0.53000000000000003, 0.0, 0.0, 0.0, 5.8399999999999999, 0.0, 0.0, 0.0,
    9.2100000000000009, 0.0, 0.0, 0.0, 9.3399999999999999, 0.0, 0.0, 0.0,
    7.2199999999999998, 0.0, 0.0, 0.0, 6.9199999999999999, 0.0, 0.0, 0.0,
    7.3099999999999996, 0.0, 0.0, 0.0, 8.3499999999999996, 0.0, 0.0, 0.0,
    3.6299999999999999, 0.0, 0.0, 0.0, 5.8899999999999997, 0.0, 0.0, 0.0,
    5.4699999999999998, 0.0, 0.0, 0.0, 6.3899999999999997, 0.0, 0.0, 0.0,
    8.1400000000000006, 0.0, 0.0, 0.0, 8.8599999999999994, 0.0, 0.0, 0.0,
    8.2699999999999996, 0.0, 0.0, 0.0, 2.1600000000000001, 0.0, 0.0, 0.0,
    1.73, 0.0, 0.0, 0.0, 1.71, 0.0, 0.0, 0.0,
    4.9699999999999998, 0.0, 0.0, 0.0, 4.8300000000000001, 0.0, 0.0, 0.0,
    9.0099999999999998, 0.0, 0.0, 0.0, 2.0499999999999998, 0.0, 0.0, 0.0,
    0.23999999999999999, 0.0, 0.0, 0.0, 4.1900000000000004, 0.0, 0.0, 0.0,
    8.4299999999999997, 0.0, 0.0, 0.0, 0.78000000000000003, 0.0, 0.0, 0.0,
    3.3799999999999999, 0.0, 0.0, 0.0, 5.1200000000000001, 0.0, 0.0, 0.0,
    8.4000000000000004, 0.0, 0.0, 0.0, 9.3900000000000006, 0.0, 0.0, 0.0,
    3.5299999999999998, 0.0, 0.0, 0.0, 7.3499999999999996, 0.0, 0.0, 0.0,
    0.63, 0.0, 0.0, 0.0, 3.3599999999999999, 0.0, 0.0, 0.0,
    3.2999999999999998, 0.0, 0.0, 0.0, 3.5800000000000001, 0.0, 0.0, 0.0,
    1.1100000000000001, 0.0, 0.0, 0.0, 4.4299999999999997, 0.0, 0.0, 0.0,
    6.4500000000000002, 0.0, 0.0, 0.0, 4.3399999999999999, 0.0, 0.0, 0.0,
    4.3300000000000001, 0.0, 0.0, 0.0, 8.1699999999999999, 0.0, 0.0, 0.0,
    3.6499999999999999, 0.0, 0.0, 0.0, 2.7799999999999998, 0.0, 0.0, 0.0,
    4.6200000000000001, 0.0, 0.0, 0.0, 5.25, 0.0, 0.0, 0.0,
    1.3500000000000001, 0.0, 0.0, 0.0, 5.0199999999999996, 0.0, 0.0, 0.0,
    1.8200000000000001, 0.0, 0.0, 0.0, 5.8899999999999997, 0.0, 0.0, 0.0,
    4.8399999999999999, 0.0, 0.0, 0.0, 1.03, 0.0, 0.0, 0.0,
    3.8999999999999999, 0.0, 0.0, 0.0, 9.5, 0.0, 0.0, 0.0,
    2.4300000000000002, 0.0, 0.0, 0.0, 1.5700000000000001, 0.0, 0.0, 0.0,
    9.7400000000000002, 0.0, 0.0, 0.0, 8.3100000000000005, 0.0, 0.0, 0.0,
    2.4100000000000001, 0.0, 0.0, 0.0, 9.1199999999999992, 0.0, 0.0, 0.0,
    1.23, 0.0, 0.0, 0.0, 8.6400000000000006, 0.0, 0.0, 0.0,
    7.2300000000000004, 0.0, 0.0, 0.0, 3.8799999999999999, 0.0, 0.0, 0.0,
    5.04, 0.0, 0.0, 0.0, 7.3499999999999996, 0.0, 0.0, 0.0,
    8.7200000000000006, 0.0, 0.0, 0.0, 2.1699999999999999, 0.0, 0.0, 0.0,
    6.2800000000000002, 0.0, 0.0, 0.0, 8.3900000000000006, 0.0, 0.0, 0.0,
    3.8799999999999999, 0.0, 0.0, 0.0, 5.9100000000000001, 0.0, 0.0, 0.0,
    3.4399999999999999, 0.0, 0.0, 0.0, 3.71, 0.0, 0.0, 0.0,
    5.2999999999999998, 0.0, 0.0, 0.0, 7.4000000000000004, 0.0, 0.0, 0.0,
    8.0899999999999999, 0.0, 0.0, 0.0, 0.70999999999999996, 0.0, 0.0, 0.0,
    4.71, 0.0, 0.0, 0.0, 2.8199999999999998, 0.0, 0.0, 0.0,
    8.6699999999999999, 0.0, 0.0, 0.0, 4.1100000000000003, 0.0, 0.0, 0.0,
    1.1000000000000001, 0.0, 0.0, 0.0, 2.9700000000000002, 0.0, 0.0, 0.0,
    4.3600000000000003, 0.0, 0.0, 0.0, 6.0300000000000002, 0.0, 0.0, 0.0,
    7.8700000000000001, 0.0, 0.0, 0.0, 8.7400000000000002, 0.0, 0.0, 0.0,
    9.2599999999999998, 0.0, 0.0, 0.0, 5.7999999999999998, 0.0, 0.0, 0.0,
    5.4100000000000001, 0.0, 0.0, 0.0, 7.1299999999999999, 0.0, 0.0, 0.0,
    1.0800000000000001, 0.0, 0.0, 0.0, 3.4399999999999999, 0.0, 0.0, 0.0,
    1.1200000000000001, 0.0, 0.0, 0.0, 7.8399999999999999, 0.0, 0.0, 0.0,
    4.46, 0.0, 0.0, 0.0, 1.02, 0.0, 0.0, 0.0,
    1.1799999999999999, 0.0, 0.0, 0.0, 5.6200000000000001, 0.0, 0.0, 0.0,
    2.0899999999999999, 0.0, 0.0, 0.0, 3.2400000000000002, 0.0, 0.0, 0.0,
    6.6100000000000003, 0.0, 0.0, 0.0, 0.81999999999999995, 0.0, 0.0, 0.0,
    9.9600000000000009, 0.0, 0.0, 0.0, 0.050000000000000003, 0.0, 0.0, 0.0,
    1.77, 0.0, 0.0, 0.0, 5.54, 0.0, 0.0, 0.0,
    1.24, 0.0, 0.0, 0.0, 0.080000000000000002, 0.0, 0.0, 0.0,
    6.46, 0.0, 0.0, 0.0, 7.1500000000000004, 0.0, 0.0, 0.0,
    5.5499999999999998, 0.0, 0.0, 0.0, 9.4800000000000004, 0.0, 0.0, 0.0,
    1.3200000000000001, 0.0, 0.0, 0.0, 8.9000000000000004, 0.0, 0.0, 0.0,
    1.9399999999999999, 0.0, 0.0, 0.0, 4.3899999999999997, 0.0, 0.0, 0.0,
    6.6500000000000004, 0.0, 0.0, 0.0, 2.6200000000000001, 0.0, 0.0, 0.0,
    6.1299999999999999, 0.0, 0.0, 0.0, 0.41999999999999998, 0.0, 0.0, 0.0,
    1.03, 0.0, 0.0, 0.0, 0.31, 0.0, 0.0, 0.0,
    9.1999999999999993, 0.0, 0.0, 0.0, 9.6699999999999999, 0.0, 0.0, 0.0,
    7.8200000000000003, 0.0, 0.0, 0.0, 3.3500000000000001, 0.0, 0.0, 0.0,
    3.3999999999999999, 0.0, 0.0, 0.0, 2.79, 0.0, 0.0, 0.0,
    4.0300000000000002, 0.0, 0.0, 0.0, 2.1000000000000001, 0.0, 0.0, 0.0,
    7.0099999999999998, 0.0, 0.0, 0.0, 8.3200000000000003, 0.0, 0.0, 0.0,
    2.6600000000000001, 0.0, 0.0, 0.0, 9.7300000000000004, 0.0, 0.0, 0.0,
    9.5099999999999998, 0.0, 0.0, 0.0, 4.6500000000000004, 0.0, 0.0, 0.0,
    0.92000000000000004, 0.0, 0.0, 0.0, 8.0700000000000003, 0.0, 0.0, 0.0,
    1.96, 0.0, 0.0, 0.0, 5.7699999999999996, 0.0, 0.0, 0.0,
    2.0499999999999998, 0.0, 0.0, 0.0, 8.7100000000000009, 0.0, 0.0, 0.0,
    5.2599999999999998, 0.0, 0.0, 0.0, 2.6899999999999999, 0.0, 0.0, 0.0,
    6.1399999999999997, 0.0, 0.0, 0.0, 6.4699999999999998, 0.0, 0.0, 0.0,
    8.5899999999999999, 0.0, 0.0, 0.0, 1.4299999999999999, 0.0, 0.0, 0.0,
    8.6400000000000006, 0.0, 0.0, 0.0, 5.8399999999999999, 0.0, 0.0, 0.0,
    4.7000000000000002, 0.0, 0.0, 0.0, 7.96, 0.0, 0.0, 0.0,
    5.8899999999999997, 0.0, 0.0, 0.0, 6.4000000000000004, 0.0, 0.0, 0.0,
    9.4499999999999993, 0.0, 0.0, 0.0, 3.04, 0.0, 0.0, 0.0,
    6.29, 0.0, 0.0, 0.0, 9.5600000000000005, 0.0, 0.0, 0.0,
    3.9300000000000002, 0.0, 0.0, 0.0, 2.5600000000000001, 0.0, 0.0, 0.0,
    3.25, 0.0, 0.0, 0.0, 9.3499999999999996, 0.0, 0.0, 0.0,
    8.0999999999999996, 0.0, 0.0, 0.0, 9.3800000000000008, 0.0, 0.0, 0.0,
    0.29999999999999999, 0.0, 0.0, 0.0, 1.1000000000000001, 0.0, 0.0, 0.0,
    4.8799999999999999, 0.0, 0.0, 0.0, 7.7999999999999998, 0.0, 0.0, 0.0,
    6.4900000000000002, 0.0, 0.0, 0.0, 3.27, 0.0, 0.0, 0.0,
    6.3700000000000001, 0.0, 0.0, 0.0, 3.8300000000000001, 0.0, 0.0, 0.0,
    3.1000000000000001, 0.0, 0.0, 0.0, 6.5899999999999999, 0.0, 0.0, 0.0,
    3.8500000000000001, 0.0, 0.0, 0.0, 6.1299999999999999, 0.0, 0.0, 0.0,
    3.8300000000000001, 0.0, 0.0, 0.0, 1.3600000000000001, 0.0, 0.0, 0.0,
    2.3799999999999999, 0.0, 0.0, 0.0, 6.2800000000000002, 0.0, 0.0, 0.0,
    8.6799999999999997, 0.0, 0.0, 0.0, 6.3099999999999996, 0.0, 0.0, 0.0,
    1.5600000000000001, 0.0, 0.0, 0.0, 7.1299999999999999, 0.0, 0.0, 0.0,
    4.2300000000000004, 0.0, 0.0, 0.0, 2.3300000000000001, 0.0, 0.0, 0.0,
    6.9800000000000004, 0.0, 0.0, 0.0, 2.9900000000000002, 0.0, 0.0, 0.0,
    7.4800000000000004, 0.0, 0.0, 0.0, 4.6699999999999999, 0.0, 0.0, 0.0,
    4.2199999999999998, 0.0, 0.0, 0.0, 5.1799999999999997, 0.0, 0.0, 0.0,
    7.3799999999999999, 0.0, 0.0, 0.0, 5.6900000000000004, 0.0, 0.0, 0.0,
    8.4499999999999993, 0.0, 0.0, 0.0, 6.6299999999999999, 0.0, 0.0, 0.0,
    7.3200000000000003, 0.0, 0.0, 0.0, 2.6899999999999999, 0.0, 0.0, 0.0,
    8.9499999999999993, 0.0, 0.0, 0.0, 1.0900000000000001, 0.0, 0.0, 0.0,
    5.25, 0.0, 0.0, 0.0, 6.54, 0.0, 0.0, 0.0,
    6.3399999999999999, 0.0, 0.0, 0.0, 9.0700000000000003, 0.0, 0.0, 0.0,
    3.0099999999999998, 0.0, 0.0, 0.0, 3.23, 0.0, 0.0, 0.0,
    9.5399999999999991, 0.0, 0.0, 0.0, 0.23999999999999999, 0.0, 0.0, 0.0,
    1.9299999999999999, 0.0, 0.0, 0.0, 7.0999999999999996, 0.0, 0.0, 0.0,
    1.8700000000000001, 0.0, 0.0, 0.0, 7.2800000000000002, 0.0, 0.0, 0.0,
    9.7100000000000009, 0.0, 0.0, 0.0, 4.7400000000000002, 0.0, 0.0, 0.0,
    7.8200000000000003, 0.0, 0.0, 0.0, 3.5699999999999998, 0.0, 0.0, 0.0,
    0.40999999999999998, 0.0, 0.0, 0.0, 0.64000000000000001, 0.0, 0.0, 0.0,
    6.7199999999999998, 0.0, 0.0, 0.0, 7.5499999999999998, 0.0, 0.0, 0.0,
    4.8300000000000001, 0.0, 0.0, 0.0, 4.3099999999999996, 0.0, 0.0, 0.0,
    1.9199999999999999, 0.0, 0.0, 0.0, 4.1799999999999997, 0.0, 0.0, 0.0,
    8.8300000000000001, 0.0, 0.0, 0.0, 6.3399999999999999, 0.0, 0.0, 0.0,
    2.8999999999999999, 0.0, 0.0, 0.0, 0.56999999999999995, 0.0, 0.0, 0.0,
    2.3599999999999999, 0.0, 0.0, 0.0, 1.1699999999999999, 0.0, 0.0, 0.0,
    4.5499999999999998, 0.0, 0.0, 0.0, 8.4100000000000001, 0.0, 0.0, 0.0,
    7.1200000000000001, 0.0, 0.0, 0.0, 8.3499999999999996, 0.0, 0.0, 0.0,
    1.79, 0.0, 0.0, 0.0, 1.0900000000000001, 0.0, 0.0, 0.0,
    4.5800000000000001, 0.0, 0.0, 0.0, 3.4500000000000002, 0.0, 0.0, 0.0,
    6.7199999999999998, 0.0, 0.0, 0.0, 4.3899999999999997, 0.0, 0.0, 0.0,
    4.1699999999999999, 0.0, 0.0, 0.0, 1.5, 0.0, 0.0, 0.0,
    1.2, 0.0, 0.0, 0.0, 8.2699999999999996, 0.0, 0.0, 0.0,
    8.0, 0.0, 0.0, 0.0, 5.0599999999999996, 0.0, 0.0, 0.0,
    5.2199999999999998, 0.0, 0.0, 0.0, 6.0300000000000002, 0.0, 0.0, 0.0,
    2.0099999999999998, 0.0, 0.0, 0.0, 5.6799999999999997, 0.0, 0.0, 0.0,
    0.029999999999999999, 0.0, 0.0, 0.0, 8.2300000000000004, 0.0, 0.0, 0.0,
    8.9100000000000001, 0.0, 0.0, 0.0, 6.4299999999999997, 0.0, 0.0, 0.0,
    5.3099999999999996, 0.0, 0.0, 0.0, 4.1600000000000001, 0.0, 0.0, 0.0,
    1.8600000000000001, 0.0, 0.0, 0.0, 8.5999999999999996, 0.0, 0.0, 0.0,
    3.4900000000000002, 0.0, 0.0, 0.0, 6.9699999999999998, 0.0, 0.0, 0.0,
    3.73, 0.0, 0.0, 0.0, 1.8700000000000001, 0.0, 0.0, 0.0,
    6.7199999999999998, 0.0, 0.0, 0.0, 3.77, 0.0, 0.0, 0.0,
    3.3700000000000001, 0.0, 0.0, 0.0, 0.29999999999999999, 0.0, 0.0, 0.0,
    1.73, 0.0, 0.0, 0.0, 9.6799999999999997, 0.0, 0.0, 0.0,
    3.8300000000000001, 0.0, 0.0, 0.0, 7.0800000000000001, 0.0, 0.0, 0.0,
    4.1100000000000003, 0.0, 0.0, 0.0, 3.6200000000000001, 0.0, 0.0, 0.0,
    0.81000000000000005, 0.0, 0.0, 0.0, 9.4000000000000004, 0.0, 0.0, 0.0,
    4.3300000000000001, 0.0, 0.0, 0.0, 7.6799999999999997, 0.0, 0.0, 0.0,
    7.6500000000000004, 0.0, 0.0, 0.0, 2.6299999999999999, 0.0, 0.0, 0.0,
    1.4399999999999999, 0.0, 0.0, 0.0, 7.0599999999999996, 0.0, 0.0, 0.0,
    0.96999999999999997, 0.0, 0.0, 0.0, 3.46, 0.0, 0.0, 0.0,
    6.8099999999999996, 0.0, 0.0, 0.0, 4.3099999999999996, 0.0, 0.0, 0.0,
    4.9800000000000004, 0.0, 0.0, 0.0, 3.8799999999999999, 0.0, 0.0, 0.0,
    9.9399999999999995, 0.0, 0.0, 0.0, 2.3399999999999999, 0.0, 0.0, 0.0,
    3.4300000000000002, 0.0, 0.0, 0.0, 1.24, 0.0, 0.0, 0.0,
    7.9800000000000004, 0.0, 0.0, 0.0, 8.4199999999999999, 0.0, 0.0, 0.0,
    6.0300000000000002, 0.0, 0.0, 0.0, 0.39000000000000001, 0.0, 0.0, 0.0,
    5.6500000000000004, 0.0, 0.0, 0.0, 2.9300000000000002, 0.0, 0.0, 0.0,
    8.3300000000000001, 0.0, 0.0, 0.0, 6.5499999999999998, 0.0, 0.0, 0.0,
    2.9399999999999999, 0.0, 0.0, 0.0, 1.1100000000000001, 0.0, 0.0, 0.0,
    3.6000000000000001, 0.0, 0.0, 0.0, 2.3799999999999999, 0.0, 0.0, 0.0,
    6.1699999999999999, 0.0, 0.0, 0.0, 7.3499999999999996, 0.0, 0.0, 0.0,
    1.5, 0.0, 0.0, 0.0, 2.3500000000000001, 0.0, 0.0, 0.0,
    4.7699999999999996, 0.0, 0.0, 0.0, 3.75, 0.0, 0.0, 0.0,
    7.2199999999999998, 0.0, 0.0, 0.0, 1.55, 0.0, 0.0, 0.0,
    8.2699999999999996, 0.0, 0.0, 0.0, 7.1799999999999997, 0.0, 0.0, 0.0,
    1.99, 0.0, 0.0, 0.0, 3.96, 0.0, 0.0, 0.0,
    1.55, 0.0, 0.0, 0.0, 1.6899999999999999, 0.0, 0.0, 0.0,
    2.6099999999999999, 0.0, 0.0, 0.0, 1.53, 0.0, 0.0, 0.0,
    4.0899999999999999, 0.0, 0.0, 0.0, 7.6699999999999999, 0.0, 0.0, 0.0,
    4.5999999999999996, 0.0, 0.0, 0.0, 2.48, 0.0, 0.0, 0.0,
    8.4600000000000009, 0.0, 0.0, 0.0, 2.7799999999999998, 0.0, 0.0, 0.0,
    9.6799999999999997, 0.0, 0.0, 0.0, 1.48, 0.0, 0.0, 0.0,
    1.6599999999999999, 0.0, 0.0, 0.0, 6.3700000000000001, 0.0, 0.0, 0.0,
    2.7599999999999998, 0.0, 0.0, 0.0, 0.28999999999999998, 0.0, 0.0, 0.0,
    1.3999999999999999, 0.0, 0.0, 0.0, 5.7400000000000002, 0.0, 0.0, 0.0,
    1.8100000000000001, 0.0, 0.0, 0.0, 0.59999999999999998, 0.0, 0.0, 0.0,
    8.1600000000000001, 0.0, 0.0, 0.0, 7.3300000000000001, 0.0, 0.0, 0.0,
    2.6800000000000002, 0.0, 0.0, 0.0, 2.48, 0.0, 0.0, 0.0,
    6.1600000000000001, 0.0, 0.0, 0.0, 4.6699999999999999, 0.0, 0.0, 0.0,
    7.4900000000000002, 0.0, 0.0, 0.0, 5.2400000000000002, 0.0, 0.0, 0.0,
    5.0099999999999998, 0.0, 0.0, 0.0, 4.3600000000000003, 0.0, 0.0, 0.0,
    0.10000000000000001, 0.0, 0.0, 0.0, 5.8099999999999996, 0.0, 0.0, 0.0,
    2.9199999999999999, 0.0, 0.0, 0.0, 4.0199999999999996, 0.0, 0.0, 0.0,
    8.0500000000000007, 0.0, 0.0, 0.0, 6.4800000000000004, 0.0, 0.0, 0.0,
    3.4700000000000002, 0.0, 0.0, 0.0, 0.40999999999999998, 0.0, 0.0, 0.0,
    3.48, 0.0, 0.0, 0.0, 6.2999999999999998, 0.0, 0.0, 0.0,
    1.79, 0.0, 0.0, 0.0, 7.6100000000000003, 0.0, 0.0, 0.0,
    6.4500000000000002, 0.0, 0.0, 0.0, 1.8500000000000001, 0.0, 0.0, 0.0,
    8.8499999999999996, 0.0, 0.0, 0.0, 6.3600000000000003, 0.0, 0.0, 0.0,
    9.8000000000000007, 0.0, 0.0, 0.0, 3.9700000000000002, 0.0, 0.0, 0.0,
    9.3699999999999992, 0.0, 0.0, 0.0, 3.3700000000000001, 0.0, 0.0, 0.0,
    1.4099999999999999, 0.0, 0.0, 0.0, 2.5699999999999998, 0.0, 0.0, 0.0,
    8.1899999999999995, 0.0, 0.0, 0.0, 9.8499999999999996, 0.0, 0.0, 0.0,
    4.54, 0.0, 0.0, 0.0, 1.23, 0.0, 0.0, 0.0,
    9.4800000000000004, 0.0, 0.0, 0.0, 4.6200000000000001, 0.0, 0.0, 0.0,
    6.6299999999999999, 0.0, 0.0, 0.0, 3.3700000000000001, 0.0, 0.0, 0.0,
    0.27000000000000002, 0.0, 0.0, 0.0, 9.5800000000000001, 0.0, 0.0, 0.0,
    3.1800000000000002, 0.0, 0.0, 0.0, 0.23999999999999999, 0.0, 0.0, 0.0,
    0.62, 0.0, 0.0, 0.0, 2.02, 0.0, 0.0, 0.0,
    3.1299999999999999, 0.0, 0.0, 0.0, 7.9900000000000002, 0.0, 0.0, 0.0,
    4.0700000000000003, 0.0, 0.0, 0.0, 5.5, 0.0, 0.0, 0.0,
    4.8300000000000001, 0.0, 0.0, 0.0, 7.4500000000000002, 0.0, 0.0, 0.0,
    9.2599999999999998, 0.0, 0.0, 0.0, 4.9699999999999998, 0.0, 0.0, 0.0,
    1.47, 0.0, 0.0, 0.0, 0.45000000000000001, 0.0, 0.0, 0.0,
    9.9900000000000002, 0.0, 0.0, 0.0, 3.4399999999999999, 0.0, 0.0, 0.0,
    9.7200000000000006, 0.0, 0.0, 0.0, 7.8499999999999996, 0.0, 0.0, 0.0,
    9.4100000000000001, 0.0, 0.0, 0.0, 3.6600000000000001, 0.0, 0.0, 0.0,
    2.5099999999999998, 0.0, 0.0, 0.0, 3.8100000000000001, 0.0, 0.0, 0.0,
    3.27, 0.0, 0.0, 0.0, 0.64000000000000001, 0.0, 0.0, 0.0,
    8.1400000000000006, 0.0, 0.0, 0.0, 2.9900000000000002, 0.0, 0.0, 0.0,
    4.1500000000000004, 0.0, 0.0, 0.0, 4.7400000000000002, 0.0, 0.0, 0.0,
    8.5999999999999996, 0.0, 0.0, 0.0, 3.2799999999999998, 0.0, 0.0, 0.0,
    7.1500000000000004, 0.0, 0.0, 0.0, 4.71, 0.0, 0.0, 0.0,
    0.68000000000000005, 0.0, 0.0, 0.0, 4.9199999999999999, 0.0, 0.0, 0.0,
    6.4900000000000002, 0.0, 0.0, 0.0, 2.1299999999999999, 0.0, 0.0, 0.0,
    8.1999999999999993, 0.0, 0.0, 0.0, 7.8600000000000003, 0.0, 0.0, 0.0,
    1.2, 0.0, 0.0, 0.0, 0.11, 0.0, 0.0, 0.0,
    7.2400000000000002, 0.0, 0.0, 0.0, 3.79, 0.0, 0.0, 0.0,
    0.56000000000000005, 0.0, 0.0, 0.0, 2.04, 0.0, 0.0, 0.0,
    2.27, 0.0, 0.0, 0.0, 3.2799999999999998, 0.0, 0.0, 0.0,
    2.4399999999999999, 0.0, 0.0, 0.0, 5.75, 0.0, 0.0, 0.0,
    4.7800000000000002, 0.0, 0.0, 0.0, 2.3999999999999999, 0.0, 0.0, 0.0,
    6.8799999999999999, 0.0, 0.0, 0.0, 7.6600000000000001, 0.0, 0.0, 0.0,
    -1.0, -1.0, -1.0, -1.0, 43.06640625, -1.0, -1.0, -1.0,
    86.1328125, -1.0, -1.0, -1.0, 129.19921875, -1.0, -1.0, -1.0,
    172.265625, -1.0, -1.0, -1.0, 215.33203125, -1.0, -1.0, -1.0,
    258.3984375, -1.0, -1.0, -1.0, 301.46484375, -1.0, -1.0, -1.0,
    344.53125, -1.0, -1.0, -1.0, 387.59765625, -1.0, -1.0, -1.0,
    430.6640625, -1.0, -1.0, -1.0, 473.73046875, -1.0, -1.0, -1.0,
    516.796875, -1.0, -1.0, -1.0, 559.86328125, -1.0, -1.0, -1.0,
    602.9296875, -1.0, -1.0, -1.0, 645.99609375, -1.0, -1.0, -1.0,
    689.0625, -1.0, -1.0, -1.0, 732.12890625, -1.0, -1.0, -1.0,
    775.1953125, -1.0, -1.0, -1.0, 818.26171875, -1.0, -1.0, -1.0,
    861.328125, -1.0, -1.0, -1.0, 904.39453125, -1.0, -1.0, -1.0,
    947.4609375, -1.0, -1.0, -1.0, 990.52734375, -1.0, -1.0, -1.0,
    1033.59375, -1.0, -1.0, -1.0, 1076.66015625, -1.0, -1.0, -1.0,
    1119.7265625, -1.0, -1.0, -1.0, 1162.79296875, -1.0, -1.0, -1.0,
    1205.859375, -1.0, -1.0, -1.0, 1248.92578125, -1.0, -1.0, -1.0,
    1291.9921875, -1.0, -1.0, -1.0, 1335.05859375, -1.0, -1.0, -1.0,
    1378.125, -1.0, -1.0, -1.0, 1421.19140625, -1.0, -1.0, -1.0,
    1464.2578125, -1.0, -1.0, -1.0, 1507.32421875, -1.0, -1.0, -1.0,
    1550.390625, -1.0, -1.0, -1.0, 1593.45703125, -1.0, -1.0, -1.0,
    1636.5234375, -1.0, -1.0, -1.0, 1679.58984375, -1.0, -1.0, -1.0,
    1722.65625, -1.0, -1.0, -1.0, 1765.72265625, -1.0, -1.0, -1.0,
    1808.7890625, -1.0, -1.0, -1.0, 1851.85546875, -1.0, -1.0, -1.0,
    1894.921875, -1.0, -1.0, -1.0, 1937.98828125, -1.0, -1.0, -1.0,
    1981.0546875, -1.0, -1.0, -1.0, 2024.12109375, -1.0, -1.0, -1.0,
    2067.1875, -1.0, -1.0, -1.0, 2110.25390625, -1.0, -1.0, -1.0,
    2153.3203125, -1.0, -1.0, -1.0, 2196.38671875, -1.0, -1.0, -1.0,
    2239.453125, -1.0, -1.0, -1.0, 2282.51953125, -1.0, -1.0, -1.0,
    2325.5859375, -1.0, -1.0, -1.0, 2368.65234375, -1.0, -1.0, -1.0,
    2411.71875, -1.0, -1.0, -1.0, 2454.78515625, -1.0, -1.0, -1.0,
    2497.8515625, -1.0, -1.0, -1.0, 2540.91796875, -1.0, -1.0, -1.0,
    2583.984375, -1.0, -1.0, -1.0, 2627.05078125, -1.0, -1.0, -1.0,
    2670.1171875, -1.0, -1.0, -1.0, 2713.18359375, -1.0, -1.0, -1.0,
    2756.25, -1.0, -1.0, -1.0, 2799.31640625, -1.0, -1.0, -1.0,
    2842.3828125, -1.0, -1.0, -1.0, 2885.44921875, -1.0, -1.0, -1.0,
    2928.515625, -1.0, -1.0, -1.0, 2971.58203125, -1.0, -1.0, -1.0,
    3014.6484375, -1.0, -1.0, -1.0, 3057.71484375, -1.0, -1.0, -1.0,
    3100.78125, -1.0, -1.0, -1.0, 3143.84765625, -1.0, -1.0, -1.0,
    3186.9140625, -1.0, -1.0, -1.0, 3229.98046875, -1.0, -1.0, -1.0,
    3273.046875, -1.0, -1.0, -1.0, 3316.11328125, -1.0, -1.0, -1.0,
    3359.1796875, -1.0, -1.0, -1.0, 3402.24609375, -1.0, -1.0, -1.0,
    3445.3125, -1.0, -1.0, -1.0, 3488.37890625, -1.0, -1.0, -1.0,
    3531.4453125, -1.0, -1.0, -1.0, 3574.51171875, -1.0, -1.0, -1.0,
    3617.578125, -1.0, -1.0, -1.0, 3660.64453125, -1.0, -1.0, -1.0,
    3703.7109375, -1.0, -1.0, -1.0, 3746.77734375, -1.0, -1.0, -1.0,
    3789.84375, -1.0, -1.0, -1.0, 3832.91015625, -1.0, -1.0, -1.0,
    3875.9765625, -1.0, -1.0, -1.0, 3919.04296875, -1.0, -1.0, -1.0,
    3962.109375, -1.0, -1.0, -1.0, 4005.17578125, -1.0, -1.0, -1.0,
    4048.2421875, -1.0, -1.0, -1.0, 4091.30859375, -1.0, -1.0, -1.0,
    4134.375, -1.0, -1.0, -1.0, 4177.44140625, -1.0, -1.0, -1.0,
    4220.5078125, -1.0, -1.0, -1.0, 4263.57421875, -1.0, -1.0, -1.0,
    4306.640625, -1.0, -1.0, -1.0, 4349.70703125, -1.0, -1.0, -1.0,
    4392.7734375, -1.0, -1.0, -1.0, 4435.83984375, -1.0, -1.0, -1.0,
    4478.90625, -1.0, -1.0, -1.0, 4521.97265625, -1.0, -1.0, -1.0,
    4565.0390625, -1.0, -1.0, -1.0, 4608.10546875, -1.0, -1.0, -1.0,
    4651.171875, -1.0, -1.0, -1.0, 4694.23828125, -1.0, -1.0, -1.0,
    4737.3046875, -1.0, -1.0, -1.0, 4780.37109375, -1.0, -1.0, -1.0,
    4823.4375, -1.0, -1.0, -1.0, 4866.50390625, -1.0, -1.0, -1.0,
    4909.5703125, -1.0, -1.0, -1.0, 4952.63671875, -1.0, -1.0, -1.0,
    4995.703125, -1.0, -1.0, -1.0, 5038.76953125, -1.0, -1.0, -1.0,
    5081.8359375, -1.0, -1.0, -1.0, 5124.90234375, -1.0, -1.0, -1.0,
    5167.96875, -1.0, -1.0, -1.0, 5211.03515625, -1.0, -1.0, -1.0,
    5254.1015625, -1.0, -1.0, -1.0, 5297.16796875, -1.0, -1.0, -1.0,
    5340.234375, -1.0, -1.0, -1.0, 5383.30078125, -1.0, -1.0, -1.0,
    5426.3671875, -1.0, -1.0, -1.0, 5469.43359375, -1.0, -1.0, -1.0,
    5512.5, -1.0, -1.0, -1.0, 5555.56640625, -1.0, -1.0, -1.0,
    5598.6328125, -1.0, -1.0, -1.0, 5641.69921875, -1.0, -1.0, -1.0,
    5684.765625, -1.0, -1.0, -1.0, 5727.83203125, -1.0, -1.0, -1.0,
    5770.8984375, -1.0, -1.0, -1.0, 5813.96484375, -1.0, -1.0, -1.0,
    5857.03125, -1.0, -1.0, -1.0, 5900.09765625, -1.0, -1.0, -1.0,
    5943.1640625, -1.0, -1.0, -1.0, 5986.23046875, -1.0, -1.0, -1.0,
    6029.296875, -1.0, -1.0, -1.0, 6072.36328125, -1.0, -1.0, -1.0,
    6115.4296875, -1.0, -1.0, -1.0, 6158.49609375, -1.0, -1.0, -1.0,
    6201.5625, -1.0, -1.0, -1.0, 6244.62890625, -1.0, -1.0, -1.0,
    6287.6953125, -1.0, -1.0, -1.0, 6330.76171875, -1.0, -1.0, -1.0,
    6373.828125, -1.0, -1.0, -1.0, 6416.89453125, -1.0, -1.0, -1.0,
    6459.9609375, -1.0, -1.0, -1.0, 6503.02734375, -1.0, -1.0, -1.0,
    6546.09375, -1.0, -1.0, -1.0, 6589.16015625, -1.0, -1.0, -1.0,
    6632.2265625, -1.0, -1.0, -1.0, 6675.29296875, -1.0, -1.0, -1.0,
    6718.359375, -1.0, -1.0, -1.0, 6761.42578125, -1.0, -1.0, -1.0,
    6804.4921875, -1.0, -1.0, -1.0, 6847.55859375, -1.0, -1.0, -1.0,
    6890.625, -1.0, -1.0, -1.0, 6933.69140625, -1.0, -1.0, -1.0,
    6976.7578125, -1.0, -1.0, -1.0, 7019.82421875, -1.0, -1.0, -1.0,
    7062.890625, -1.0, -1.0, -1.0, 7105.95703125, -1.0, -1.0, -1.0,
    7149.0234375, -1.0, -1.0, -1.0, 7192.08984375, -1.0, -1.0, -1.0,
    7235.15625, -1.0, -1.0, -1.0, 7278.22265625, -1.0, -1.0, -1.0,
    7321.2890625, -1.0, -1.0, -1.0, 7364.35546875, -1.0, -1.0, -1.0,
    7407.421875, -1.0, -1.0, -1.0, 7450.48828125, -1.0, -1.0, -1.0,
    7493.5546875, -1.0, -1.0, -1.0, 7536.62109375, -1.0, -1.0, -1.0,
    7579.6875, -1.0, -1.0, -1.0, 7622.75390625, -1.0, -1.0, -1.0,
    7665.8203125, -1.0, -1.0, -1.0, 7708.88671875, -1.0, -1.0, -1.0,
    7751.953125, -1.0, -1.0, -1.0, 7795.01953125, -1.0, -1.0, -1.0,
    7838.0859375, -1.0, -1.0, -1.0, 7881.15234375, -1.0, -1.0, -1.0,
    7924.21875, -1.0, -1.0, -1.0, 7967.28515625, -1.0, -1.0, -1.0,
    8010.3515625, -1.0, -1.0, -1.0, 8053.41796875, -1.0, -1.0, -1.0,
    8096.484375, -1.0, -1.0, -1.0, 8139.55078125, -1.0, -1.0, -1.0,
    8182.6171875, -1.0, -1.0, -1.0, 8225.68359375, -1.0, -1.0, -1.0,
    8268.75, -1.0, -1.0, -1.0, 8311.81640625, -1.0, -1.0, -1.0,
    8354.8828125, -1.0, -1.0, -1.0, 8397.94921875, -1.0, -1.0, -1.0,
    8441.015625, -1.0, -1.0, -1.0, 8484.08203125, -1.0, -1.0, -1.0,
    8527.1484375, -1.0, -1.0, -1.0, 8570.21484375, -1.0, -1.0, -1.0,
    8613.28125, -1.0, -1.0, -1.0, 8656.34765625, -1.0, -1.0, -1.0,
    8699.4140625, -1.0, -1.0, -1.0, 8742.48046875, -1.0, -1.0, -1.0,
    8785.546875, -1.0, -1.0, -1.0, 8828.61328125, -1.0, -1.0, -1.0,
    8871.6796875, -1.0, -1.0, -1.0, 8914.74609375, -1.0, -1.0, -1.0,
    8957.8125, -1.0, -1.0, -1.0, 9000.87890625, -1.0, -1.0, -1.0,
    9043.9453125, -1.0, -1.0, -1.0, 9087.01171875, -1.0, -1.0, -1.0,
    9130.078125, -1.0, -1.0, -1.0, 9173.14453125, -1.0, -1.0, -1.0,
    9216.2109375, -1.0, -1.0, -1.0, 9259.27734375, -1.0, -1.0, -1.0,
    9302.34375, -1.0, -1.0, -1.0, 9345.41015625, -1.0, -1.0, -1.0,
    9388.4765625, -1.0, -1.0, -1.0, 9431.54296875, -1.0, -1.0, -1.0,
    9474.609375, -1.0, -1.0, -1.0, 9517.67578125, -1.0, -1.0, -1.0,
    9560.7421875, -1.0, -1.0, -1.0, 9603.80859375, -1.0, -1.0, -1.0,
    9646.875, -1.0, -1.0, -1.0, 9689.94140625, -1.0, -1.0, -1.0,
    9733.0078125, -1.0, -1.0, -1.0, 9776.07421875, -1.0, -1.0, -1.0,
    9819.140625, -1.0, -1.0, -1.0, 9862.20703125, -1.0, -1.0, -1.0,
    9905.2734375, -1.0, -1.0, -1.0, 9948.33984375, -1.0, -1.0, -1.0,
    9991.40625, -1.0, -1.0, -1.0, 10034.47265625, -1.0, -1.0, -1.0,
    10077.5390625, -1.0, -1.0, -1.0, 10120.60546875, -1.0, -1.0, -1.0,
    10163.671875, -1.0, -1.0, -1.0, 10206.73828125, -1.0, -1.0, -1.0,
    10249.8046875, -1.0, -1.0, -1.0, 10292.87109375, -1.0, -1.0, -1.0,
    10335.9375, -1.0, -1.0, -1.0, 10379.00390625, -1.0, -1.0, -1.0,
    10422.0703125, -1.0, -1.0, -1.0, 10465.13671875, -1.0, -1.0, -1.0,
    10508.203125, -1.0, -1.0, -1.0, 10551.26953125, -1.0, -1.0, -1.0,
    10594.3359375, -1.0, -1.0, -1.0, 10637.40234375, -1.0, -1.0, -1.0,
    10680.46875, -1.0, -1.0, -1.0, 10723.53515625, -1.0, -1.0, -1.0,
    10766.6015625, -1.0, -1.0, -1.0, 10809.66796875, -1.0, -1.0, -1.0,
    10852.734375, -1.0, -1.0, -1.0, 10895.80078125, -1.0, -1.0, -1.0,
    10938.8671875, -1.0, -1.0, -1.0, 10981.93359375, -1.0, -1.0, -1.0,
    11025.0, -1.0, -1.0, -1.0, 11068.06640625, -1.0, -1.0, -1.0,
    11111.1328125, -1.0, -1.0, -1.0, 11154.19921875, -1.0, -1.0, -1.0,
    11197.265625, -1.0, -1.0, -1.0, 11240.33203125, -1.0, -1.0, -1.0,
    11283.3984375, -1.0, -1.0, -1.0, 11326.46484375, -1.0, -1.0, -1.0,
    11369.53125, -1.0, -1.0, -1.0, 11412.59765625, -1.0, -1.0, -1.0,
    11455.6640625, -1.0, -1.0, -1.0, 11498.73046875, -1.0, -1.0, -1.0,
    11541.796875, -1.0, -1.0, -1.0, 11584.86328125, -1.0, -1.0, -1.0,
    11627.9296875, -1.0, -1.0, -1.0, 11670.99609375, -1.0, -1.0, -1.0,
    11714.0625, -1.0, -1.0, -1.0, 11757.12890625, -1.0, -1.0, -1.0,
    11800.1953125, -1.0, -1.0, -1.0, 11843.26171875, -1.0, -1.0, -1.0,
    11886.328125, -1.0, -1.0, -1.0, 11929.39453125, -1.0, -1.0, -1.0,
    11972.4609375, -1.0, -1.0, -1.0, 12015.52734375, -1.0, -1.0, -1.0,
    12058.59375, -1.0, -1.0, -1.0, 12101.66015625, -1.0, -1.0, -1.0,
    12144.7265625, -1.0, -1.0, -1.0, 12187.79296875, -1.0, -1.0, -1.0,
    12230.859375, -1.0, -1.0, -1.0, 12273.92578125, -1.0, -1.0, -1.0,
    12316.9921875, -1.0, -1.0, -1.0, 12360.05859375, -1.0, -1.0, -1.0,
    12403.125, -1.0, -1.0, -1.0, 12446.19140625, -1.0, -1.0, -1.0,
    12489.2578125, -1.0, -1.0, -1.0, 12532.32421875, -1.0, -1.0, -1.0,
    12575.390625, -1.0, -1.0, -1.0, 12618.45703125, -1.0, -1.0, -1.0,
    12661.5234375, -1.0, -1.0, -1.0, 12704.58984375, -1.0, -1.0, -1.0,
    12747.65625, -1.0, -1.0, -1.0, 12790.72265625, -1.0, -1.0, -1.0,
    12833.7890625, -1.0, -1.0, -1.0, 12876.85546875, -1.0, -1.0, -1.0,
    12919.921875, -1.0, -1.0, -1.0, 12962.98828125, -1.0, -1.0, -1.0,
    13006.0546875, -1.0, -1.0, -1.0, 13049.12109375, -1.0, -1.0, -1.0,
    13092.1875, -1.0, -1.0, -1.0, 13135.25390625, -1.0, -1.0, -1.0,
    13178.3203125, -1.0, -1.0, -1.0, 13221.38671875, -1.0, -1.0, -1.0,
    13264.453125, -1.0, -1.0, -1.0, 13307.51953125, -1.0, -1.0, -1.0,
    13350.5859375, -1.0, -1.0, -1.0, 13393.65234375, -1.0, -1.0, -1.0,
    13436.71875, -1.0, -1.0, -1.0, 13479.78515625, -1.0, -1.0, -1.0,
    13522.8515625, -1.0, -1.0, -1.0, 13565.91796875, -1.0, -1.0, -1.0,
    13608.984375, -1.0, -1.0, -1.0, 13652.05078125, -1.0, -1.0, -1.0,
    13695.1171875, -1.0, -1.0, -1.0, 13738.18359375, -1.0, -1.0, -1.0,
    13781.25, -1.0, -1.0, -1.0, 13824.31640625, -1.0, -1.0, -1.0,
    13867.3828125, -1.0, -1.0, -1.0, 13910.44921875, -1.0, -1.0, -1.0,
    13953.515625, -1.0, -1.0, -1.0, 13996.58203125, -1.0, -1.0, -1.0,
    14039.6484375, -1.0, -1.0, -1.0, 14082.71484375, -1.0, -1.0, -1.0,
    14125.78125, -1.0, -1.0, -1.0, 14168.84765625, -1.0, -1.0, -1.0,
    14211.9140625, -1.0, -1.0, -1.0, 14254.98046875, -1.0, -1.0, -1.0,
    14298.046875, -1.0, -1.0, -1.0, 14341.11328125, -1.0, -1.0, -1.0,
    14384.1796875, -1.0, -1.0, -1.0, 14427.24609375, -1.0, -1.0, -1.0,
    14470.3125, -1.0, -1.0, -1.0, 14513.37890625, -1.0, -1.0, -1.0,
    14556.4453125, -1.0, -1.0, -1.0, 14599.51171875, -1.0, -1.0, -1.0,
    14642.578125, -1.0, -1.0, -1.0, 14685.64453125, -1.0, -1.0, -1.0,
    14728.7109375, -1.0, -1.0, -1.0, 14771.77734375, -1.0, -1.0, -1.0,
    14814.84375, -1.0, -1.0, -1.0, 14857.91015625, -1.0, -1.0, -1.0,
    14900.9765625, -1.0, -1.0, -1.0, 14944.04296875, -1.0, -1.0, -1.0,
    14987.109375, -1.0, -1.0, -1.0, 15030.17578125, -1.0, -1.0, -1.0,
    15073.2421875, -1.0, -1.0, -1.0, 15116.30859375, -1.0, -1.0, -1.0,
    15159.375, -1.0, -1.0, -1.0, 15202.44140625, -1.0, -1.0, -1.0,
    15245.5078125, -1.0, -1.0, -1.0, 15288.57421875, -1.0, -1.0, -1.0,
    15331.640625, -1.0, -1.0, -1.0, 15374.70703125, -1.0, -1.0, -1.0,
    15417.7734375, -1.0, -1.0, -1.0, 15460.83984375, -1.0, -1.0, -1.0,
    15503.90625, -1.0, -1.0, -1.0, 15546.97265625, -1.0, -1.0, -1.0,
    15590.0390625, -1.0, -1.0, -1.0, 15633.10546875, -1.0, -1.0, -1.0,
    15676.171875, -1.0, -1.0, -1.0, 15719.23828125, -1.0, -1.0, -1.0,
    15762.3046875, -1.0, -1.0, -1.0, 15805.37109375, -1.0, -1.0, -1.0,
    15848.4375, -1.0, -1.0, -1.0, 15891.50390625, -1.0, -1.0, -1.0,
    15934.5703125, -1.0, -1.0, -1.0, 15977.63671875, -1.0, -1.0, -1.0,
    16020.703125, -1.0, -1.0, -1.0, 16063.76953125, -1.0, -1.0, -1.0,
    16106.8359375, -1.0, -1.0, -1.0, 16149.90234375, -1.0, -1.0, -1.0,
    16192.96875, -1.0, -1.0, -1.0, 16236.03515625, -1.0, -1.0, -1.0,
    16279.1015625, -1.0, -1.0, -1.0, 16322.16796875, -1.0, -1.0, -1.0,
    16365.234375, -1.0, -1.0, -1.0, 16408.30078125, -1.0, -1.0, -1.0,
    16451.3671875, -1.0, -1.0, -1.0, 16494.43359375, -1.0, -1.0, -1.0,
    16537.5, -1.0, -1.0, -1.0, 16580.56640625, -1.0, -1.0, -1.0,
    16623.6328125, -1.0, -1.0, -1.0, 16666.69921875, -1.0, -1.0, -1.0,
    16709.765625, -1.0, -1.0, -1.0, 16752.83203125, -1.0, -1.0, -1.0,
    16795.8984375, -1.0, -1.0, -1.0, 16838.96484375, -1.0, -1.0, -1.0,
    16882.03125, -1.0, -1.0, -1.0, 16925.09765625, -1.0, -1.0, -1.0,
    16968.1640625, -1.0, -1.0, -1.0, 17011.23046875, -1.0, -1.0, -1.0,
    17054.296875, -1.0, -1.0, -1.0, 17097.36328125, -1.0, -1.0, -1.0,
    17140.4296875, -1.0, -1.0, -1.0, 17183.49609375, -1.0, -1.0, -1.0,
    17226.5625, -1.0, -1.0, -1.0, 17269.62890625, -1.0, -1.0, -1.0,
    17312.6953125, -1.0, -1.0, -1.0, 17355.76171875, -1.0, -1.0, -1.0,
    17398.828125, -1.0, -1.0, -1.0, 17441.89453125, -1.0, -1.0, -1.0,
    17484.9609375, -1.0, -1.0, -1.0, 17528.02734375, -1.0, -1.0, -1.0,
    17571.09375, -1.0, -1.0, -1.0, 17614.16015625, -1.0, -1.0, -1.0,
    17657.2265625, -1.0, -1.0, -1.0, 17700.29296875, -1.0, -1.0, -1.0,
    17743.359375, -1.0, -1.0, -1.0, 17786.42578125, -1.0, -1.0, -1.0,
    17829.4921875, -1.0, -1.0, -1.0, 17872.55859375, -1.0, -1.0, -1.0,
    17915.625, -1.0, -1.0, -1.0, 17958.69140625, -1.0, -1.0, -1.0,
    18001.7578125, -1.0, -1.0, -1.0, 18044.82421875, -1.0, -1.0, -1.0,
    18087.890625, -1.0, -1.0, -1.0, 18130.95703125, -1.0, -1.0, -1.0,
    18174.0234375, -1.0, -1.0, -1.0, 18217.08984375, -1.0, -1.0, -1.0,
    18260.15625, -1.0, -1.0, -1.0, 18303.22265625, -1.0, -1.0, -1.0,
    18346.2890625, -1.0, -1.0, -1.0, 18389.35546875, -1.0, -1.0, -1.0,
    18432.421875, -1.0, -1.0, -1.0, 18475.48828125, -1.0, -1.0, -1.0,
    18518.5546875, -1.0, -1.0, -1.0, 18561.62109375, -1.0, -1.0, -1.0,
    18604.6875, -1.0, -1.0, -1.0, 18647.75390625, -1.0, -1.0, -1.0,
    18690.8203125, -1.0, -1.0, -1.0, 18733.88671875, -1.0, -1.0, -1.0,
    18776.953125, -1.0, -1.0, -1.0, 18820.01953125, -1.0, -1.0, -1.0,
    18863.0859375, -1.0, -1.0, -1.0, 18906.15234375, -1.0, -1.0, -1.0,
    18949.21875, -1.0, -1.0, -1.0, 18992.28515625, -1.0, -1.0, -1.0,
    19035.3515625, -1.0, -1.0, -1.0, 19078.41796875, -1.0, -1.0, -1.0,
    19121.484375, -1.0, -1.0, -1.0, 19164.55078125, -1.0, -1.0, -1.0,
    19207.6171875, -1.0, -1.0, -1.0, 19250.68359375, -1.0, -1.0, -1.0,
    19293.75, -1.0, -1.0, -1.0, 19336.81640625, -1.0, -1.0, -1.0,
    19379.8828125, -1.0, -1.0, -1.0, 19422.94921875, -1.0, -1.0, -1.0,
    19466.015625, -1.0, -1.0, -1.0, 19509.08203125, -1.0, -1.0, -1.0,
    19552.1484375, -1.0, -1.0, -1.0, 19595.21484375, -1.0, -1.0, -1.0,
    19638.28125, -1.0, -1.0, -1.0, 19681.34765625, -1.0, -1.0, -1.0,
    19724.4140625, -1.0, -1.0, -1.0, 19767.48046875, -1.0, -1.0, -1.0,
    19810.546875, -1.0, -1.0, -1.0, 19853.61328125, -1.0, -1.0, -1.0,
    19896.6796875, -1.0, -1.0, -1.0, 19939.74609375, -1.0, -1.0, -1.0,
    19982.8125, -1.0, -1.0, -1.0, 20025.87890625, -1.0, -1.0, -1.0,
    20068.9453125, -1.0, -1.0, -1.0, 20112.01171875, -1.0, -1.0, -1.0,
    20155.078125, -1.0, -1.0, -1.0, 20198.14453125, -1.0, -1.0, -1.0,
    20241.2109375, -1.0, -1.0, -1.0, 20284.27734375, -1.0, -1.0, -1.0,
    20327.34375, -1.0, -1.0, -1.0, 20370.41015625, -1.0, -1.0, -1.0,
    20413.4765625, -1.0, -1.0, -1.0, 20456.54296875, -1.0, -1.0, -1.0,
    20499.609375, -1.0, -1.0, -1.0, 20542.67578125, -1.0, -1.0, -1.0,
    20585.7421875, -1.0, -1.0, -1.0, 20628.80859375, -1.0, -1.0, -1.0,
    20671.875, -1.0, -1.0, -1.0, 20714.94140625, -1.0, -1.0, -1.0,
    20758.0078125, -1.0, -1.0, -1.0, 20801.07421875, -1.0, -1.0, -1.0,
    20844.140625, -1.0, -1.0, -1.0, 20887.20703125, -1.0, -1.0, -1.0,
    20930.2734375, -1.0, -1.0, -1.0, 20973.33984375, -1.0, -1.0, -1.0,
    21016.40625, -1.0, -1.0, -1.0, 21059.47265625, -1.0, -1.0, -1.0,
    21102.5390625, -1.0, -1.0, -1.0, 21145.60546875, -1.0, -1.0, -1.0,
    21188.671875, -1.0, -1.0, -1.0, 21231.73828125, -1.0, -1.0, -1.0,
    21274.8046875, -1.0, -1.0, -1.0, 21317.87109375, -1.0, -1.0, -1.0,
    21360.9375, -1.0, -1.0, -1.0, 21404.00390625, -1.0, -1.0, -1.0,
    21447.0703125, -1.0, -1.0, -1.0, 21490.13671875, -1.0, -1.0, -1.0,
    21533.203125, -1.0, -1.0, -1.0, 21576.26953125, -1.0, -1.0, -1.0,
    21619.3359375, -1.0, -1.0, -1.0, 21662.40234375, -1.0, -1.0, -1.0,
    21705.46875, -1.0, -1.0, -1.0, 21748.53515625, -1.0, -1.0, -1.0,
    21791.6015625, -1.0, -1.0, -1.0, 21834.66796875, -1.0, -1.0, -1.0,
    21877.734375, -1.0, -1.0, -1.0, 21920.80078125, -1.0, -1.0, -1.0,
    21963.8671875, -1.0, -1.0, -1.0, 22006.93359375, -1.0, -1.0, -1.0};

static const xttest_reference_series series_harmonics_among_2048_bins_seed_7 = {.name = "harmonics_among_2048_bins_seed_7", .prefix = series_harmonics_among_2048_bins_seed_7_prefix, .prefix_count = 4096, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_harmonics_with_the_least_amplitudes_prefix[10] = {
    2.2250738585072014e-308, 2.2250738585072014e-308, 0.0, 0.0, 2.2250738585072014e-308, 100.0, 200.0, 300.0,
    400.0, 500.0};

static const xttest_reference_series series_harmonics_with_the_least_amplitudes = {.name = "harmonics_with_the_least_amplitudes", .prefix = series_harmonics_with_the_least_amplitudes_prefix, .prefix_count = 10, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_harmonic_with_the_least_square_prefix[2] = {
    2.2227587494850775e-162, 100.0};

static const xttest_reference_series series_harmonic_with_the_least_square = {.name = "harmonic_with_the_least_square", .prefix = series_harmonic_with_the_least_square_prefix, .prefix_count = 2, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_harmonics_with_a_zero_prefix[7] = {
    6.0, 3.0, 0.0, 2.5, 1.5, 0.25, 2.75};

static const xttest_reference_series series_harmonics_with_a_zero = {.name = "harmonics_with_a_zero", .prefix = series_harmonics_with_a_zero_prefix, .prefix_count = 7, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_falling_harmonics_cycle_cycle[8] = {
    0.90000000000000002, 0.69999999999999996, 0.5, 0.29999999999999999, 0.20000000000000001, 0.10000000000000001, 0.10000000000000001, 0.050000000000000003};

static const xttest_reference_series series_falling_harmonics_cycle = {.name = "falling_harmonics_cycle", .prefix = NULL, .prefix_count = 0, .cycle = series_falling_harmonics_cycle_cycle, .cycle_count = 8, .repeats = 125};

static const double series_positive_1024_seed_1_prefix[1024] = {
    4.2300000000000004, 5.0899999999999999, 6.4800000000000004, 3.8300000000000001, 7.9500000000000002, 5.0099999999999998, 5.54, 0.66000000000000003,
    8.3900000000000006, 1.99, 7.46, 5.3600000000000003, 7.8300000000000001, 3.1699999999999999, 2.4399999999999999, 7.5,
    4.25, 5.7199999999999998, 6.2300000000000004, 2.04, 8.6600000000000001, 9.7899999999999991, 5.5, 6.21,
    3.8700000000000001, 7.8799999999999999, 5.9000000000000004, 0.55000000000000004, 9.6400000000000006, 8.8800000000000008, 2.8300000000000001, 6.4000000000000004,
    3.21, 5.4699999999999998, 5.3899999999999997, 2.4900000000000002, 8.0, 1.8400000000000001, 0.17999999999999999, 3.0600000000000001,
    2.25, 6.3799999999999999, 9.8599999999999994, 3.5899999999999999, 5.8200000000000003, 2.8799999999999999, 1.8600000000000001, 5.5999999999999996,
    0.14000000000000001, 1.8300000000000001, 4.5899999999999999, 2.8799999999999999, 6.3499999999999996, 0.040000000000000001, 5.9699999999999998, 9.7300000000000004,
    3.5600000000000001, 9.3699999999999992, 8.3599999999999994, 0.73999999999999999, 2.8199999999999998, 6.3600000000000003, 2.3700000000000001, 8.4100000000000001,
    6.5899999999999999, 0.89000000000000001, 5.3200000000000003, 2.2400000000000002, 9.1300000000000008, 1.25, 5.0099999999999998, 2.1099999999999999,
    3.4500000000000002, 9.8000000000000007, 7.8700000000000001, 9.6199999999999992, 0.38, 3.6600000000000001, 6.1200000000000001, 5.71,
    4.75, 0.98999999999999999, 4.3899999999999997, 0.76000000000000001, 1.3999999999999999, 2.5899999999999999, 6.6600000000000001, 0.19,
    0.87, 5.4400000000000004, 6.79, 0.42999999999999999, 9.0199999999999996, 8.5500000000000007, 6.9299999999999997, 5.2000000000000002,
    3.6400000000000001, 8.5899999999999999, 7.0300000000000002, 4.5599999999999996, 5.6500000000000004, 1.99, 7.1900000000000004, 9.9199999999999999,
    2.21, 6.4900000000000002, 4.0700000000000003, 2.9500000000000002, 3.1699999999999999, 2.8999999999999999, 2.0099999999999998, 8.5700000000000003,
    7.4699999999999998, 9.0099999999999998, 2.8100000000000001, 4.2800000000000002, 3.7000000000000002, 9.1600000000000001, 8.7300000000000004, 6.1699999999999999,
    6.0199999999999996, 1.4399999999999999, 6.9800000000000004, 4.0700000000000003, 6.71, 5.7400000000000002, 2.3100000000000001, 9.1199999999999992,
    1.5900000000000001, 3.5600000000000001, 8.5399999999999991, 5.8700000000000001, 5.75, 7.5, 5.6200000000000001, 8.5600000000000005,
    2.6499999999999999, 9.2200000000000006, 7.6699999999999999, 4.1299999999999999, 6.21, 2.7000000000000002, 3.73, 0.5,
    5.3700000000000001, 1.1899999999999999, 5.6900000000000004, 0.95999999999999996, 7.0300000000000002, 4.7000000000000002, 7.7000000000000002, 2.96,
    1.95, 3.71, 9.4800000000000004, 4.3099999999999996, 2.0699999999999998, 3.98, 6.5999999999999996, 2.4900000000000002,
    3.8199999999999998, 1.5600000000000001, 3.8399999999999999, 3.6299999999999999, 2.1499999999999999, 6.5999999999999996, 8.9700000000000006, 3.04,
    2.5899999999999999, 7.8899999999999997, 3.6699999999999999, 6.5599999999999996, 4.96, 0.31, 6.8899999999999997, 2.48,
    7.96, 4.6299999999999999, 6.5899999999999999, 4.4800000000000004, 0.25, 2.2599999999999998, 4.8099999999999996, 5.0599999999999996,
    9.5, 4.71, 0.17000000000000001, 1.26, 8.9600000000000009, 2.6200000000000001, 4.7999999999999998, 1.27,
    5.1699999999999999, 6.2800000000000002, 7.5700000000000003, 2.98, 9.5800000000000001, 8.3900000000000006, 3.98, 8.3000000000000007,
    4.5899999999999999, 6.6900000000000004, 4.3399999999999999, 3.1400000000000001, 6.8600000000000003, 7.5, 0.40000000000000002, 9.7400000000000002,
    1.79, 5.4299999999999997, 2.7200000000000002, 9.1899999999999995, 7.4900000000000002, 7.2400000000000002, 3.54, 9.7799999999999994,
    1.04, 2.79, 8.9900000000000002, 0.93000000000000005, 3.3999999999999999, 9.75, 7.5599999999999996, 8.8399999999999999,
    8.2300000000000004, 3.0800000000000001, 7.5899999999999999, 7.2999999999999998, 0.28999999999999998, 1.1100000000000001, 5.0199999999999996, 9.6899999999999995,
    6.5199999999999996, 5.9000000000000004, 0.84999999999999998, 7.4299999999999997, 2.3199999999999998, 0.82999999999999996, 2.8399999999999999, 8.3599999999999994,
    8.8300000000000001, 3.3300000000000001, 3.7599999999999998, 9.5800000000000001, 8.0999999999999996, 0.040000000000000001, 1.8400000000000001, 8.5399999999999991,
    6.54, 2.9199999999999999, 6.1299999999999999, 3.6899999999999999, 7.5999999999999996, 0.040000000000000001, 0.19, 2.6200000000000001,
    1.3999999999999999, 7.75, 4.4100000000000001, 3.25, 9.4600000000000009, 3.98, 9.2300000000000004, 3.5600000000000001,
    7.9500000000000002, 9.9100000000000001, 4.1500000000000004, 9.1699999999999999, 2.79, 9.1899999999999995, 2.0699999999999998, 0.59999999999999998,
    2.7599999999999998, 3.0800000000000001, 5.4299999999999997, 5.5999999999999996, 1.4199999999999999, 6.3600000000000003, 1.99, 5.5899999999999999,
    7.7599999999999998, 0.91000000000000003, 4.0899999999999999, 8.9399999999999995, 9.9700000000000006, 4.0599999999999996, 7.6200000000000001, 6.9199999999999999,
    2.1899999999999999, 5.5999999999999996, 0.89000000000000001, 9.0399999999999991, 0.91000000000000003, 1.95, 0.81999999999999995, 3.7599999999999998,
    3.5899999999999999, 0.68000000000000005, 2.7200000000000002, 4.8300000000000001, 5.0700000000000003, 1.7, 5.5499999999999998, 7.29,
    2.96, 9.0700000000000003, 1.2, 8.7799999999999994, 2.6400000000000001, 6.1299999999999999, 7.79, 8.4000000000000004,
    3.5600000000000001, 1.74, 0.62, 9.5299999999999994, 4.21, 5.8099999999999996, 8.5700000000000003, 7.8499999999999996,
    9.25, 3.77, 5.3300000000000001, 4.7800000000000002, 6.3399999999999999, 4.9699999999999998, 4.29, 9.2200000000000006,
    5.8200000000000003, 3.5099999999999998, 8.1199999999999992, 6.9199999999999999, 1.4199999999999999, 5.5899999999999999, 3.7999999999999998, 2.8500000000000001,
    9.2400000000000002, 8.2599999999999998, 4.0499999999999998, 9.3300000000000001, 2.8900000000000001, 3.8799999999999999, 2.8599999999999999, 8.8599999999999994,
    3.9300000000000002, 1.3, 9.4399999999999995, 7.2199999999999998, 4.7599999999999998, 2.0299999999999998, 4.5599999999999996, 8.9100000000000001,
    1.45, 9.4900000000000002, 7.3200000000000003, 4.3799999999999999, 2.4900000000000002, 7.0199999999999996, 8.3900000000000006, 9.1199999999999992,
    5.4400000000000004, 2.4300000000000002, 0.46999999999999997, 9.0700000000000003, 1.3, 2.8900000000000001, 0.5, 7.7000000000000002,
    8.2899999999999991, 6.6600000000000001, 4.5499999999999998, 0.97999999999999998, 9.4700000000000006, 8.0099999999999998, 3.5499999999999998, 1.8500000000000001,
    0.28000000000000003, 1.28, 4.2999999999999998, 9.9399999999999995, 5.4000000000000004, 6.8499999999999996, 9.1400000000000006, 0.76000000000000001,
    4.7800000000000002, 7.3200000000000003, 8.4499999999999993, 0.88, 6.1100000000000003, 4.1900000000000004, 0.63, 4.2400000000000002,
    3.3300000000000001, 2.7400000000000002, 1.72, 9.1799999999999997, 4.2800000000000002, 3.9199999999999999, 0.12, 3.1899999999999999,
    8.3599999999999994, 5.6500000000000004, 1.9399999999999999, 8.0700000000000003, 2.54, 0.90000000000000002, 7.2699999999999996, 5.0,
    6.0899999999999999, 8.3300000000000001, 6.4299999999999997, 2.4900000000000002, 3.8799999999999999, 5.2999999999999998, 8.0, 4.29,
    5.6699999999999999, 0.13, 8.6300000000000008, 0.28000000000000003, 9.8699999999999992, 7.0199999999999996, 7.0099999999999998, 7.2699999999999996,
    5.1900000000000004, 0.56000000000000005, 8.3399999999999999, 9.1400000000000006, 1.99, 7.0899999999999999, 7.6799999999999997, 4.9299999999999997,
    9.6300000000000008, 6.8300000000000001, 2.2599999999999998, 8.9299999999999997, 9.3499999999999996, 8.3800000000000008, 8.6999999999999993, 3.46,
    4.9299999999999997, 1.53, 6.8300000000000001, 3.75, 7.75, 0.97999999999999998, 2.3500000000000001, 3.46,
    3.6499999999999999, 1.8200000000000001, 4.0199999999999996, 4.0199999999999996, 0.94999999999999996, 9.3399999999999999, 2.75, 8.9000000000000004,
    7.6399999999999997, 2.8799999999999999, 3.4700000000000002, 7.0499999999999998, 3.1299999999999999, 6.4400000000000004, 5.0899999999999999, 3.8999999999999999,
    5.3099999999999996, 7.8499999999999996, 0.37, 9.0299999999999994, 9.9499999999999993, 4.8499999999999996, 6.2800000000000002, 3.2000000000000002,
    1.76, 5.8300000000000001, 1.5900000000000001, 7.1299999999999999, 5.3899999999999997, 6.0099999999999998, 6.1200000000000001, 1.99,
    6.9800000000000004, 4.0099999999999998, 3.5299999999999998, 5.8700000000000001, 9.0500000000000007, 3.8399999999999999, 5.9400000000000004, 3.4199999999999999,
    5.9100000000000001, 5.7000000000000002, 4.1200000000000001, 6.7000000000000002, 6.7999999999999998, 2.1800000000000002, 4.5, 8.0,
    2.1600000000000001, 6.5800000000000001, 2.23, 9.8599999999999994, 5.9500000000000002, 8.6400000000000006, 5.8300000000000001, 8.6500000000000004,
    8.7599999999999998, 4.9800000000000004, 2.3100000000000001, 4.8700000000000001, 0.53000000000000003, 5.7800000000000002, 1.8300000000000001, 8.3599999999999994,
    1.6799999999999999, 4.5499999999999998, 8.8300000000000001, 6.21, 2.46, 4.25, 0.62, 4.1799999999999997,
    1.9399999999999999, 4.2199999999999998, 0.93000000000000005, 9.1699999999999999, 7.5499999999999998, 3.8999999999999999, 1.99, 2.1000000000000001,
    9.0399999999999991, 7.1200000000000001, 9.7300000000000004, 1.8500000000000001, 8.7699999999999996, 2.96, 0.22, 3.3599999999999999,
    8.6799999999999997, 3.23, 3.3599999999999999, 2.8100000000000001, 0.17999999999999999, 5.9900000000000002, 0.10000000000000001, 3.8900000000000001,
    7.4500000000000002, 2.1600000000000001, 6.1799999999999997, 5.46, 7.6399999999999997, 4.6699999999999999, 4.2199999999999998, 8.5099999999999998,
    6.1600000000000001, 5.8200000000000003, 5.3799999999999999, 2.4199999999999999, 9.6899999999999995, 2.6299999999999999, 2.7999999999999998, 1.1299999999999999,
    8.6899999999999995, 8.6600000000000001, 1.8300000000000001, 3.6000000000000001, 4.3799999999999999, 8.6400000000000006, 1.04, 6.2300000000000004,
    5.8200000000000003, 3.4300000000000002, 3.3500000000000001, 8.9499999999999993, 2.9199999999999999, 6.5700000000000003, 5.2999999999999998, 0.53000000000000003,
    3.3700000000000001, 0.32000000000000001, 8.7400000000000002, 7.6900000000000004, 2.5499999999999998, 8.5500000000000007, 0.96999999999999997, 1.1899999999999999,
    7.5199999999999996, 5.1399999999999997, 3.8700000000000001, 7.4199999999999999, 8.8499999999999996, 4.6299999999999999, 5.0199999999999996, 8.3200000000000003,
    9.6699999999999999, 6.8200000000000003, 4.2400000000000002, 5.5999999999999996, 8.6199999999999992, 7.5499999999999998, 2.9700000000000002, 1.96,
    9.7699999999999996, 7.8600000000000003, 1.0700000000000001, 7.4000000000000004, 7.8899999999999997, 4.6100000000000003, 1.95, 8.9700000000000006,
    1.8100000000000001, 1.8600000000000001, 4.2599999999999998, 6.6799999999999997, 3.23, 2.8999999999999999, 4.4400000000000004, 6.5,
    2.8300000000000001, 0.089999999999999997, 8.0999999999999996, 3.3100000000000001, 5.4500000000000002, 8.8399999999999999, 9.0399999999999991, 9.6300000000000008,
    5.0499999999999998, 6.9800000000000004, 4.5300000000000002, 2.3500000000000001, 0.5, 9.6199999999999992, 0.98999999999999999, 0.46000000000000002,
    6.4699999999999998, 8.3499999999999996, 3.8500000000000001, 8.4100000000000001, 5.1799999999999997, 7.9100000000000001, 6.4400000000000004, 1.4399999999999999,
    0.94999999999999996, 7.1799999999999997, 5.4299999999999997, 8.6699999999999999, 0.28999999999999998, 8.1600000000000001, 0.96999999999999997, 1.9199999999999999,
    0.67000000000000004, 8.4100000000000001, 8.0999999999999996, 8.5500000000000007, 7.6799999999999997, 9.4199999999999999, 8.1500000000000004, 5.5700000000000003,
    8.5, 0.48999999999999999, 9.4199999999999999, 5.3700000000000001, 0.10000000000000001, 1.27, 7.54, 8.4100000000000001,
    8.0600000000000005, 3.8999999999999999, 1.9199999999999999, 6.1399999999999997, 3.6499999999999999, 0.79000000000000004, 3.9399999999999999, 9.8399999999999999,
    4.1399999999999997, 0.14999999999999999, 9.25, 9.8399999999999999, 3.9500000000000002, 9.3100000000000005, 0.23999999999999999, 9.1999999999999993,
    4.1699999999999999, 6.8799999999999999, 6.9100000000000001, 1.9399999999999999, 0.83999999999999997, 5.7300000000000004, 8.6500000000000004, 3.04,
    0.42999999999999999, 6.8099999999999996, 8.9800000000000004, 8.3100000000000005, 3.8999999999999999, 9.3499999999999996, 9.3000000000000007, 5.2300000000000004,
    5.79, 6.6200000000000001, 2.4399999999999999, 7.6299999999999999, 5.2999999999999998, 5.8200000000000003, 1.8999999999999999, 6.9100000000000001,
    9.0700000000000003, 9.1500000000000004, 6.5499999999999998, 0.76000000000000001, 5.5899999999999999, 1.3400000000000001, 0.080000000000000002, 4.3399999999999999,
    3.2200000000000002, 8.0700000000000003, 5.0899999999999999, 4.3600000000000003, 5.21, 4.8099999999999996, 8.4100000000000001, 2.5499999999999998,
    3.6499999999999999, 8.6099999999999994, 4.71, 5.6299999999999999, 1.95, 2.6600000000000001, 2.0699999999999998, 5.96,
    9.1899999999999995, 0.95999999999999996, 4.7699999999999996, 9.3499999999999996, 3.2400000000000002, 7.7400000000000002, 0.02, 5.9400000000000004,
    9.9000000000000004, 5.0499999999999998, 4.2300000000000004, 6.4699999999999998, 8.6300000000000008, 9.8499999999999996, 9.6300000000000008, 3.2599999999999998,
    8.5, 4.6600000000000001, 8.6099999999999994, 1.1399999999999999, 6.46, 4.4500000000000002, 8.2699999999999996, 9.9700000000000006,
    2.2799999999999998, 1.47, 8.5899999999999999, 8.0399999999999991, 9.6699999999999999, 1.3100000000000001, 7.5899999999999999, 5.7699999999999996,
    0.029999999999999999, 6.0700000000000003, 1.75, 2.3700000000000001, 5.46, 0.19, 0.41999999999999998, 4.8399999999999999,
    2.6499999999999999, 3.0600000000000001, 0.46000000000000002, 7.7699999999999996, 3.1200000000000001, 7.7000000000000002, 8.5199999999999996, 7.9699999999999998,
    8.7100000000000009, 7.04, 5.3700000000000001, 4.9400000000000004, 0.40000000000000002, 9.9700000000000006, 3.71, 7.21,
    7.1299999999999999, 6.2599999999999998, 5.3799999999999999, 0.81999999999999995, 1.8500000000000001, 5.0199999999999996, 7.7199999999999998, 3.46,
    1.0600000000000001, 8.2899999999999991, 1.54, 2.6699999999999999, 7.6100000000000003, 1.0900000000000001, 2.4700000000000002, 0.34999999999999998,
    7.0899999999999999, 2.9199999999999999, 6.5300000000000002, 7.8200000000000003, 5.8799999999999999, 8.4299999999999997, 8.8699999999999992, 6.3300000000000001,
    6.2199999999999998, 6.8499999999999996, 3.1400000000000001, 0.14999999999999999, 8.0800000000000001, 3.9199999999999999, 2.2599999999999998, 2.5699999999999998,
    7.54, 9.6099999999999994, 2.6200000000000001, 4.7599999999999998, 6.5899999999999999, 2.1400000000000001, 8.7200000000000006, 5.3600000000000003,
    7.46, 7.7400000000000002, 0.52000000000000002, 0.050000000000000003, 5.2400000000000002, 9.4000000000000004, 3.4700000000000002, 0.88,
    7.8300000000000001, 9.1300000000000008, 9.4900000000000002, 7.8300000000000001, 2.1200000000000001, 0.14999999999999999, 3.3500000000000001, 8.1500000000000004,
    8.0299999999999994, 7.8499999999999996, 6.29, 2.4300000000000002, 8.0299999999999994, 4.8899999999999997, 7.6100000000000003, 9.3399999999999999,
    1.4199999999999999, 6.5999999999999996, 0.96999999999999997, 5.4699999999999998, 4.6200000000000001, 4.1200000000000001, 2.6299999999999999, 7.2300000000000004,
    2.8399999999999999, 2.52, 0.070000000000000007, 7.21, 9.5500000000000007, 3.6400000000000001, 9.3599999999999994, 9.3900000000000006,
    2.75, 2.9199999999999999, 5.6900000000000004, 6.6399999999999997, 4.2999999999999998, 5.9400000000000004, 4.0099999999999998, 2.1800000000000002,
    5.6799999999999997, 4.7000000000000002, 8.6999999999999993, 0.85999999999999999, 8.3300000000000001, 0.65000000000000002, 2.0, 0.01,
    4.7699999999999996, 9.5299999999999994, 1.76, 2.6299999999999999, 2.0499999999999998, 4.0700000000000003, 2.9700000000000002, 7.5499999999999998,
    1.8400000000000001, 4.2000000000000002, 8.5399999999999991, 0.040000000000000001, 0.64000000000000001, 1.79, 9.0099999999999998, 2.4100000000000001,
    8.8399999999999999, 7.6900000000000004, 8.1099999999999994, 1.1299999999999999, 0.66000000000000003, 1.8700000000000001, 5.3799999999999999, 9.9000000000000004,
    1.1699999999999999, 1.5800000000000001, 6.8899999999999997, 4.9000000000000004, 5.1600000000000001, 9.8900000000000006, 6.0999999999999996, 3.3700000000000001,
    6.2199999999999998, 8.2899999999999991, 9.5600000000000005, 9.1699999999999999, 4.5300000000000002, 2.6499999999999999, 8.2200000000000006, 4.3600000000000003,
    8.1899999999999995, 9.4399999999999995, 4.29, 0.46999999999999997, 7.9900000000000002, 2.7200000000000002, 0.88, 6.9299999999999997,
    3.77, 2.0, 9.0500000000000007, 7.75, 8.3599999999999994, 9.0399999999999991, 9.7200000000000006, 6.7000000000000002,
    5.75, 4.1900000000000004, 0.38, 5.0099999999999998, 2.7200000000000002, 8.6999999999999993, 9.4000000000000004, 3.9700000000000002,
    3.8500000000000001, 9.6500000000000004, 4.2199999999999998, 9.2100000000000009, 6.4299999999999997, 1.5800000000000001, 9.4299999999999997, 6.5499999999999998,
    9.5800000000000001, 5.79, 6.8200000000000003, 5.75, 0.70999999999999996, 0.80000000000000004, 3.02, 4.1900000000000004,
    5.4800000000000004, 6.5, 4.8399999999999999, 0.45000000000000001, 4.9500000000000002, 3.4100000000000001, 3.02, 4.8300000000000001,
    4.3600000000000003, 2.4900000000000002, 5.4500000000000002, 2.8399999999999999, 5.6100000000000003, 9.4000000000000004, 3.6400000000000001, 5.0,
    8.6600000000000001, 7.0199999999999996, 0.20000000000000001, 3.7599999999999998, 0.52000000000000002, 1.96, 7.1900000000000004, 1.3500000000000001,
    9.8200000000000003, 3.3300000000000001, 0.37, 0.47999999999999998, 8.0700000000000003, 8.1999999999999993, 5.0599999999999996, 7.5099999999999998,
    3.1099999999999999, 6.4500000000000002, 0.39000000000000001, 5.7999999999999998, 7.1299999999999999, 4.8700000000000001, 7.75, 9.5700000000000003,
    0.34000000000000002, 5.8499999999999996, 3.5699999999999998, 6.0599999999999996, 5.8499999999999996, 3.48, 8.1699999999999999, 0.62,
    3.0600000000000001, 6.8399999999999999, 0.40999999999999998, 5.0499999999999998, 2.0699999999999998, 3.9300000000000002, 8.3499999999999996, 0.94999999999999996,
    4.2000000000000002, 9.2699999999999996, 7.4199999999999999, 2.4399999999999999, 6.2000000000000002, 3.7000000000000002, 5.2999999999999998, 0.82999999999999996};

static const xttest_reference_series series_positive_1024_seed_1 = {.name = "positive_1024_seed_1", .prefix = series_positive_1024_seed_1_prefix, .prefix_count = 1024, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_constant_1024_cycle[1] = {
    2.75};

static const xttest_reference_series series_constant_1024 = {.name = "constant_1024", .prefix = NULL, .prefix_count = 0, .cycle = series_constant_1024_cycle, .cycle_count = 1, .repeats = 1024};

static const double series_positive_1024_seed_1_times_65536_prefix[1024] = {
    277217.28000000003, 333578.23999999999, 424673.28000000003, 251002.88, 521011.20000000001, 328335.35999999999, 363069.44, 43253.760000000002,
    549847.04000000004, 130416.64, 488898.56, 351272.96000000002, 513146.88, 207749.12, 159907.84, 491520.0,
    278528.0, 374865.91999999998, 408289.28000000003, 133693.44, 567541.76000000001, 641597.43999999994, 360448.0, 406978.56,
    253624.32000000001, 516423.67999999999, 386662.40000000002, 36044.800000000003, 631767.04000000004, 581959.68000000005, 185466.88, 419430.40000000002,
    210370.56, 358481.91999999998, 353239.03999999998, 163184.64000000001, 524288.0, 120586.24000000001, 11796.48, 200540.16,
    147456.0, 418119.67999999999, 646184.95999999996, 235274.23999999999, 381419.52000000002, 188743.67999999999, 121896.96000000001, 367001.59999999998,
    9175.0400000000009, 119930.88, 300810.23999999999, 188743.67999999999, 416153.59999999998, 2621.4400000000001, 391249.91999999998, 637665.28000000003,
    233308.16, 614072.31999999995, 547880.95999999996, 48496.639999999999, 184811.51999999999, 416808.96000000002, 155320.32000000001, 551157.76000000001,
    431882.23999999999, 58327.040000000001, 348651.52000000002, 146800.64000000001, 598343.68000000005, 81920.0, 328335.35999999999, 138280.95999999999,
    226099.20000000001, 642252.80000000005, 515768.32000000001, 630456.31999999995, 24903.68, 239861.76000000001, 401080.32000000001, 374210.56,
    311296.0, 64880.639999999999, 287703.03999999998, 49807.360000000001, 91750.399999999994, 169738.23999999999, 436469.76000000001, 12451.84,
    57016.32, 356515.84000000003, 444989.44, 28180.48, 591134.71999999997, 560332.80000000005, 454164.47999999998, 340787.20000000001,
    238551.04000000001, 562954.23999999999, 460718.08000000002, 298844.15999999997, 370278.40000000002, 130416.64, 471203.84000000003, 650117.12,
    144834.56, 425328.64000000001, 266731.52000000002, 193331.20000000001, 207749.12, 190054.39999999999, 131727.35999999999, 561643.52000000002,
    489553.91999999998, 590479.35999999999, 184156.16, 280494.08000000002, 242483.20000000001, 600309.76000000001, 572129.28000000003, 404357.12,
    394526.71999999997, 94371.839999999997, 457441.28000000003, 266731.52000000002, 439746.56, 376176.64000000001, 151388.16, 597688.31999999995,
    104202.24000000001, 233308.16, 559677.43999999994, 384696.32000000001, 376832.0, 491520.0, 368312.32000000001, 560988.16000000003,
    173670.39999999999, 604241.92000000004, 502661.12, 270663.67999999999, 406978.56, 176947.20000000001, 244449.28, 32768.0,
    351928.32000000001, 77987.839999999997, 372899.84000000003, 62914.559999999998, 460718.08000000002, 308019.20000000001, 504627.20000000001, 193986.56,
    127795.2, 243138.56, 621281.28000000003, 282460.15999999997, 135659.51999999999, 260833.28, 432537.59999999998, 163184.64000000001,
    250347.51999999999, 102236.16, 251658.23999999999, 237895.67999999999, 140902.39999999999, 432537.59999999998, 587857.92000000004, 199229.44,
    169738.23999999999, 517079.03999999998, 240517.12, 429916.15999999997, 325058.56, 20316.16, 451543.03999999998, 162529.28,
    521666.56, 303431.67999999999, 431882.23999999999, 293601.28000000003, 16384.0, 148111.35999999999, 315228.15999999997, 331612.15999999997,
    622592.0, 308674.56, 11141.120000000001, 82575.360000000001, 587202.56000000006, 171704.32000000001, 314572.79999999999, 83230.720000000001,
    338821.12, 411566.08000000002, 496107.52000000002, 195297.28, 627834.88, 549847.04000000004, 260833.28, 543948.80000000005,
    300810.23999999999, 438435.84000000003, 284426.23999999999, 205783.04000000001, 449576.96000000002, 491520.0, 26214.400000000001, 638320.64000000001,
    117309.44, 355860.47999999998, 178257.92000000001, 602275.83999999997, 490864.64000000001, 474480.64000000001, 231997.44, 640942.07999999996,
    68157.440000000002, 182845.44, 589168.64000000001, 60948.480000000003, 222822.39999999999, 638976.0, 495452.15999999997, 579338.23999999999,
    539361.28000000003, 201850.88, 497418.23999999999, 478412.79999999999, 19005.439999999999, 72744.960000000006, 328990.71999999997, 635043.83999999997,
    427294.71999999997, 386662.40000000002, 55705.599999999999, 486932.47999999998, 152043.51999999999, 54394.879999999997, 186122.23999999999, 547880.95999999996,
    578682.88, 218234.88, 246415.35999999999, 627834.88, 530841.59999999998, 2621.4400000000001, 120586.24000000001, 559677.43999999994,
    428605.44, 191365.12, 401735.67999999999, 241827.84, 498073.59999999998, 2621.4400000000001, 12451.84, 171704.32000000001,
    91750.399999999994, 507904.0, 289013.76000000001, 212992.0, 619970.56000000006, 260833.28, 604897.28000000003, 233308.16,
    521011.20000000001, 649461.76000000001, 271974.40000000002, 600965.12, 182845.44, 602275.83999999997, 135659.51999999999, 39321.599999999999,
    180879.35999999999, 201850.88, 355860.47999999998, 367001.59999999998, 93061.119999999995, 416808.96000000002, 130416.64, 366346.23999999999,
    508559.35999999999, 59637.760000000002, 268042.23999999999, 585891.83999999997, 653393.92000000004, 266076.15999999997, 499384.32000000001, 453509.12,
    143523.84, 367001.59999999998, 58327.040000000001, 592445.43999999994, 59637.760000000002, 127795.2, 53739.519999999997, 246415.35999999999,
    235274.23999999999, 44564.480000000003, 178257.92000000001, 316538.88, 332267.52000000002, 111411.2, 363724.79999999999, 477757.44,
    193986.56, 594411.52000000002, 78643.199999999997, 575406.07999999996, 173015.04000000001, 401735.67999999999, 510525.44, 550502.40000000002,
    233308.16, 114032.64, 40632.32, 624558.07999999996, 275906.56, 380764.15999999997, 561643.52000000002, 514457.59999999998,
    606208.0, 247070.72, 349306.88, 313262.08000000002, 415498.23999999999, 325713.91999999998, 281149.44, 604241.92000000004,
    381419.52000000002, 230031.35999999999, 532152.31999999995, 453509.12, 93061.119999999995, 366346.23999999999, 249036.79999999999, 186777.60000000001,
    605552.64000000001, 541327.35999999999, 265420.79999999999, 611450.88, 189399.04000000001, 254279.67999999999, 187432.95999999999, 580648.95999999996,
    257556.48000000001, 85196.800000000003, 618659.83999999997, 473169.91999999998, 311951.35999999999, 133038.07999999999, 298844.15999999997, 583925.76000000001,
    95027.199999999997, 621936.64000000001, 479723.52000000002, 287047.67999999999, 163184.64000000001, 460062.71999999997, 549847.04000000004, 597688.31999999995,
    356515.84000000003, 159252.48000000001, 30801.919999999998, 594411.52000000002, 85196.800000000003, 189399.04000000001, 32768.0, 504627.20000000001,
    543293.43999999994, 436469.76000000001, 298188.79999999999, 64225.279999999999, 620625.92000000004, 524943.35999999999, 232652.79999999999, 121241.60000000001,
    18350.080000000002, 83886.080000000002, 281804.79999999999, 651427.83999999997, 353894.40000000002, 448921.59999999998, 598999.04000000004, 49807.360000000001,
    313262.08000000002, 479723.52000000002, 553779.19999999995, 57671.68, 400424.96000000002, 274595.84000000003, 41287.68, 277872.64000000001,
    218234.88, 179568.64000000001, 112721.92, 601620.47999999998, 280494.08000000002, 256901.12, 7864.3199999999997, 209059.84,
    547880.95999999996, 370278.40000000002, 127139.84, 528875.52000000002, 166461.44, 58982.400000000001, 476446.71999999997, 327680.0,
    399114.23999999999, 545914.88, 421396.47999999998, 163184.64000000001, 254279.67999999999, 347340.79999999999, 524288.0, 281149.44,
    371589.12, 8519.6800000000003, 565575.68000000005, 18350.080000000002, 646840.31999999995, 460062.71999999997, 459407.35999999999, 476446.71999999997,
    340131.84000000003, 36700.160000000003, 546570.23999999999, 598999.04000000004, 130416.64, 464650.23999999999, 503316.47999999998, 323092.47999999998,
    631111.68000000005, 447610.88, 148111.35999999999, 585236.47999999998, 612761.59999999998, 549191.68000000005, 570163.19999999995, 226754.56,
    323092.47999999998, 100270.08, 447610.88, 245760.0, 507904.0, 64225.279999999999, 154009.60000000001, 226754.56,
    239206.39999999999, 119275.52, 263454.71999999997, 263454.71999999997, 62259.199999999997, 612106.23999999999, 180224.0, 583270.40000000002,
    500695.03999999998, 188743.67999999999, 227409.92000000001, 462028.79999999999, 205127.67999999999, 422051.84000000003, 333578.23999999999, 255590.39999999999,
    347996.15999999997, 514457.59999999998, 24248.32, 591790.07999999996, 652083.19999999995, 317849.59999999998, 411566.08000000002, 209715.20000000001,
    115343.36, 382074.88, 104202.24000000001, 467271.67999999999, 353239.03999999998, 393871.35999999999, 401080.32000000001, 130416.64,
    457441.28000000003, 262799.35999999999, 231342.07999999999, 384696.32000000001, 593100.80000000005, 251658.23999999999, 389283.84000000003, 224133.12,
    387317.76000000001, 373555.20000000001, 270008.32000000001, 439091.20000000001, 445644.79999999999, 142868.48000000001, 294912.0, 524288.0,
    141557.76000000001, 431226.88, 146145.28, 646184.95999999996, 389939.20000000001, 566231.04000000004, 382074.88, 566886.40000000002,
    574095.35999999999, 326369.28000000003, 151388.16, 319160.32000000001, 34734.080000000002, 378798.08000000002, 119930.88, 547880.95999999996,
    110100.48, 298188.79999999999, 578682.88, 406978.56, 161218.56, 278528.0, 40632.32, 273940.47999999998,
    127139.84, 276561.91999999998, 60948.480000000003, 600965.12, 494796.79999999999, 255590.39999999999, 130416.64, 137625.60000000001,
    592445.43999999994, 466616.32000000001, 637665.28000000003, 121241.60000000001, 574750.71999999997, 193986.56, 14417.92, 220200.95999999999,
    568852.47999999998, 211681.28, 220200.95999999999, 184156.16, 11796.48, 392560.64000000001, 6553.6000000000004, 254935.04000000001,
    488243.20000000001, 141557.76000000001, 405012.47999999998, 357826.56, 500695.03999999998, 306053.12, 276561.91999999998, 557711.35999999999,
    403701.76000000001, 381419.52000000002, 352583.67999999999, 158597.12, 635043.83999999997, 172359.67999999999, 183500.79999999999, 74055.679999999993,
    569507.83999999997, 567541.76000000001, 119930.88, 235929.60000000001, 287047.67999999999, 566231.04000000004, 68157.440000000002, 408289.28000000003,
    381419.52000000002, 224788.48000000001, 219545.60000000001, 586547.19999999995, 191365.12, 430571.52000000002, 347340.79999999999, 34734.080000000002,
    220856.32000000001, 20971.52, 572784.64000000001, 503971.84000000003, 167116.79999999999, 560332.80000000005, 63569.919999999998, 77987.839999999997,
    492830.71999999997, 336855.03999999998, 253624.32000000001, 486277.12, 579993.59999999998, 303431.67999999999, 328990.71999999997, 545259.52000000002,
    633733.12, 446955.52000000002, 277872.64000000001, 367001.59999999998, 564920.31999999995, 494796.79999999999, 194641.92000000001, 128450.56,
    640286.71999999997, 515112.96000000002, 70123.520000000004, 484966.40000000002, 517079.03999999998, 302120.96000000002, 127795.2, 587857.92000000004,
    118620.16, 121896.96000000001, 279183.35999999999, 437780.47999999998, 211681.28, 190054.39999999999, 290979.84000000003, 425984.0,
    185466.88, 5898.2399999999998, 530841.59999999998, 216924.16, 357171.20000000001, 579338.23999999999, 592445.43999999994, 631111.68000000005,
    330956.79999999999, 457441.28000000003, 296878.08000000002, 154009.60000000001, 32768.0, 630456.31999999995, 64880.639999999999, 30146.560000000001,
    424017.91999999998, 547225.59999999998, 252313.60000000001, 551157.76000000001, 339476.47999999998, 518389.76000000001, 422051.84000000003, 94371.839999999997,
    62259.199999999997, 470548.47999999998, 355860.47999999998, 568197.12, 19005.439999999999, 534773.76000000001, 63569.919999999998, 125829.12,
    43909.120000000003, 551157.76000000001, 530841.59999999998, 560332.80000000005, 503316.47999999998, 617349.12, 534118.40000000002, 365035.52000000002,
    557056.0, 32112.639999999999, 617349.12, 351928.32000000001, 6553.6000000000004, 83230.720000000001, 494141.44, 551157.76000000001,
    528220.16000000003, 255590.39999999999, 125829.12, 402391.03999999998, 239206.39999999999, 51773.440000000002, 258211.84, 644874.23999999999,
    271319.03999999998, 9830.3999999999996, 606208.0, 644874.23999999999, 258867.20000000001, 610140.16000000003, 15728.639999999999, 602931.19999999995,
    273285.12, 450887.67999999999, 452853.76000000001, 127139.84, 55050.239999999998, 375521.28000000003, 566886.40000000002, 199229.44,
    28180.48, 446300.15999999997, 588513.28000000003, 544604.16000000003, 255590.39999999999, 612761.59999999998, 609484.80000000005, 342753.28000000003,
    379453.44, 433848.32000000001, 159907.84, 500039.67999999999, 347340.79999999999, 381419.52000000002, 124518.39999999999, 452853.76000000001,
    594411.52000000002, 599654.40000000002, 429260.79999999999, 49807.360000000001, 366346.23999999999, 87818.240000000005, 5242.8800000000001, 284426.23999999999,
    211025.92000000001, 528875.52000000002, 333578.23999999999, 285736.96000000002, 341442.56, 315228.15999999997, 551157.76000000001, 167116.79999999999,
    239206.39999999999, 564264.95999999996, 308674.56, 368967.67999999999, 127795.2, 174325.76000000001, 135659.51999999999, 390594.56,
    602275.83999999997, 62914.559999999998, 312606.71999999997, 612761.59999999998, 212336.64000000001, 507248.64000000001, 1310.72, 389283.84000000003,
    648806.40000000002, 330956.79999999999, 277217.28000000003, 424017.91999999998, 565575.68000000005, 645529.59999999998, 631111.68000000005, 213647.35999999999,
    557056.0, 305397.76000000001, 564264.95999999996, 74711.039999999994, 423362.56, 291635.20000000001, 541982.71999999997, 653393.92000000004,
    149422.07999999999, 96337.919999999998, 562954.23999999999, 526909.43999999994, 633733.12, 85852.160000000003, 497418.23999999999, 378142.71999999997,
    1966.0799999999999, 397803.52000000002, 114688.0, 155320.32000000001, 357826.56, 12451.84, 27525.119999999999, 317194.23999999999,
    173670.39999999999, 200540.16, 30146.560000000001, 509214.71999999997, 204472.32000000001, 504627.20000000001, 558366.71999999997, 522321.91999999998,
    570818.56000000006, 461373.44, 351928.32000000001, 323747.84000000003, 26214.400000000001, 653393.92000000004, 243138.56, 472514.56,
    467271.67999999999, 410255.35999999999, 352583.67999999999, 53739.519999999997, 121241.60000000001, 328990.71999999997, 505937.91999999998, 226754.56,
    69468.160000000003, 543293.43999999994, 100925.44, 174981.12, 498728.96000000002, 71434.240000000005, 161873.92000000001, 22937.599999999999,
    464650.23999999999, 191365.12, 427950.08000000002, 512491.52000000002, 385351.67999999999, 552468.47999999998, 581304.31999999995, 414842.88,
    407633.91999999998, 448921.59999999998, 205783.04000000001, 9830.3999999999996, 529530.88, 256901.12, 148111.35999999999, 168427.51999999999,
    494141.44, 629800.95999999996, 171704.32000000001, 311951.35999999999, 431882.23999999999, 140247.04000000001, 571473.92000000004, 351272.96000000002,
    488898.56, 507248.64000000001, 34078.720000000001, 3276.8000000000002, 343408.64000000001, 616038.40000000002, 227409.92000000001, 57671.68,
    513146.88, 598343.68000000005, 621936.64000000001, 513146.88, 138936.32000000001, 9830.3999999999996, 219545.60000000001, 534118.40000000002,
    526254.07999999996, 514457.59999999998, 412221.44, 159252.48000000001, 526254.07999999996, 320471.03999999998, 498728.96000000002, 612106.23999999999,
    93061.119999999995, 432537.59999999998, 63569.919999999998, 358481.91999999998, 302776.32000000001, 270008.32000000001, 172359.67999999999, 473825.28000000003,
    186122.23999999999, 165150.72, 4587.5200000000004, 472514.56, 625868.80000000005, 238551.04000000001, 613416.95999999996, 615383.04000000004,
    180224.0, 191365.12, 372899.84000000003, 435159.03999999998, 281804.79999999999, 389283.84000000003, 262799.35999999999, 142868.48000000001,
    372244.47999999998, 308019.20000000001, 570163.19999999995, 56360.959999999999, 545914.88, 42598.400000000001, 131072.0, 655.36000000000001,
    312606.71999999997, 624558.07999999996, 115343.36, 172359.67999999999, 134348.79999999999, 266731.52000000002, 194641.92000000001, 494796.79999999999,
    120586.24000000001, 275251.20000000001, 559677.43999999994, 2621.4400000000001, 41943.040000000001, 117309.44, 590479.35999999999, 157941.76000000001,
    579338.23999999999, 503971.84000000003, 531496.95999999996, 74055.679999999993, 43253.760000000002, 122552.32000000001, 352583.67999999999, 648806.40000000002,
    76677.119999999995, 103546.88, 451543.03999999998, 321126.40000000002, 338165.76000000001, 648151.04000000004, 399769.59999999998, 220856.32000000001,
    407633.91999999998, 543293.43999999994, 626524.16000000003, 600965.12, 296878.08000000002, 173670.39999999999, 538705.92000000004, 285736.96000000002,
    536739.83999999997, 618659.83999999997, 281149.44, 30801.919999999998, 523632.64000000001, 178257.92000000001, 57671.68, 454164.47999999998,
    247070.72, 131072.0, 593100.80000000005, 507904.0, 547880.95999999996, 592445.43999999994, 637009.92000000004, 439091.20000000001,
    376832.0, 274595.84000000003, 24903.68, 328335.35999999999, 178257.92000000001, 570163.19999999995, 616038.40000000002, 260177.92000000001,
    252313.60000000001, 632422.40000000002, 276561.91999999998, 603586.56000000006, 421396.47999999998, 103546.88, 618004.47999999998, 429260.79999999999,
    627834.88, 379453.44, 446955.52000000002, 376832.0, 46530.559999999998, 52428.800000000003, 197918.72, 274595.84000000003,
    359137.28000000003, 425984.0, 317194.23999999999, 29491.200000000001, 324403.20000000001, 223477.76000000001, 197918.72, 316538.88,
    285736.96000000002, 163184.64000000001, 357171.20000000001, 186122.23999999999, 367656.96000000002, 616038.40000000002, 238551.04000000001, 327680.0,
    567541.76000000001, 460062.71999999997, 13107.200000000001, 246415.35999999999, 34078.720000000001, 128450.56, 471203.84000000003, 88473.600000000006,
    643563.52000000002, 218234.88, 24248.32, 31457.279999999999, 528875.52000000002, 537395.19999999995, 331612.15999999997, 492175.35999999999,
    203816.95999999999, 422707.20000000001, 25559.040000000001, 380108.79999999999, 467271.67999999999, 319160.32000000001, 507904.0, 627179.52000000002,
    22282.240000000002, 383385.59999999998, 233963.51999999999, 397148.15999999997, 383385.59999999998, 228065.28, 535429.12, 40632.32,
    200540.16, 448266.23999999999, 26869.759999999998, 330956.79999999999, 135659.51999999999, 257556.48000000001, 547225.59999999998, 62259.199999999997,
    275251.20000000001, 607518.71999999997, 486277.12, 159907.84, 406323.20000000001, 242483.20000000001, 347340.79999999999, 54394.879999999997};

static const xttest_reference_series series_positive_1024_seed_1_times_65536 = {.name = "positive_1024_seed_1_times_65536", .prefix = series_positive_1024_seed_1_times_65536_prefix, .prefix_count = 1024, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_positive_1024_seed_1_over_65536_prefix[1024] = {
    6.4544677734375007e-05, 7.7667236328124998e-05, 9.8876953125000007e-05, 5.8441162109375001e-05, 0.000121307373046875, 7.6446533203124997e-05, 8.4533691406250001e-05, 1.007080078125e-05,
    0.00012802124023437501, 3.0364990234375e-05, 0.00011383056640625, 8.1787109375000005e-05, 0.000119476318359375, 4.8370361328124999e-05, 3.7231445312499999e-05, 0.00011444091796875,
    6.4849853515625e-05, 8.7280273437499996e-05, 9.5062255859375007e-05, 3.1127929687500001e-05, 0.00013214111328125, 0.00014938354492187499, 8.392333984375e-05, 9.4757080078124999e-05,
    5.9051513671875002e-05, 0.0001202392578125, 9.0026855468750005e-05, 8.3923339843750007e-06, 0.00014709472656250001, 0.00013549804687500001, 4.3182373046875001e-05, 9.7656250000000005e-05,
    4.8980712890624999e-05, 8.3465576171874996e-05, 8.2244873046874995e-05, 3.7994384765625003e-05, 0.0001220703125, 2.8076171875000001e-05, 2.7465820312499999e-06, 4.6691894531250001e-05,
    3.4332275390625e-05, 9.7351074218749998e-05, 0.00015045166015624999, 5.4779052734374998e-05, 8.8806152343750004e-05, 4.3945312499999998e-05, 2.8381347656250001e-05, 8.5449218749999995e-05,
    2.1362304687500002e-06, 2.7923583984375001e-05, 7.0037841796874998e-05, 4.3945312499999998e-05, 9.6893310546874995e-05, 6.1035156250000001e-07, 9.1094970703124996e-05, 0.00014846801757812501,
    5.4321289062500001e-05, 0.00014297485351562499, 0.00012756347656249999, 1.129150390625e-05, 4.3029785156249998e-05, 9.7045898437500005e-05, 3.6163330078125002e-05, 0.000128326416015625,
    0.000100555419921875, 1.3580322265625e-05, 8.1176757812500004e-05, 3.4179687500000003e-05, 0.00013931274414062501, 1.9073486328125e-05, 7.6446533203124997e-05, 3.2196044921874998e-05,
    5.2642822265625003e-05, 0.00014953613281250001, 0.000120086669921875, 0.00014678955078124999, 5.7983398437500001e-06, 5.5847167968750002e-05, 9.3383789062500002e-05, 8.7127685546874999e-05,
    7.2479248046875e-05, 1.5106201171875e-05, 6.6986083984374995e-05, 1.15966796875e-05, 2.1362304687499999e-05, 3.9520263671874998e-05, 0.00010162353515625, 2.899169921875e-06,
    1.3275146484375e-05, 8.3007812500000006e-05, 0.000103607177734375, 6.5612792968749999e-06, 0.00013763427734374999, 0.00013046264648437501, 0.000105743408203125, 7.9345703125000003e-05,
    5.5541992187500002e-05, 0.000131072998046875, 0.000107269287109375, 6.9580078124999994e-05, 8.6212158203125005e-05, 3.0364990234375e-05, 0.00010971069335937501, 0.0001513671875,
    3.3721923828124999e-05, 9.9029541015625003e-05, 6.2103271484375004e-05, 4.5013427734375003e-05, 4.8370361328124999e-05, 4.4250488281249999e-05, 3.0670166015624997e-05, 0.000130767822265625,
    0.000113983154296875, 0.000137481689453125, 4.2877197265625001e-05, 6.5307617187500004e-05, 5.6457519531250003e-05, 0.0001397705078125, 0.00013320922851562501, 9.4146728515624999e-05,
    9.1857910156249993e-05, 2.1972656249999999e-05, 0.00010650634765625001, 6.2103271484375004e-05, 0.000102386474609375, 8.7585449218750003e-05, 3.5247802734375001e-05, 0.00013916015624999999,
    2.4261474609375001e-05, 5.4321289062500001e-05, 0.00013031005859374999, 8.9569091796875002e-05, 8.7738037109375e-05, 0.00011444091796875, 8.5754394531250002e-05, 0.00013061523437500001,
    4.0435791015624999e-05, 0.00014068603515625001, 0.000117034912109375, 6.3018798828124998e-05, 9.4757080078124999e-05, 4.1198730468750003e-05, 5.6915283203125e-05, 7.62939453125e-06,
    8.1939697265625002e-05, 1.8157958984374999e-05, 8.6822509765625006e-05, 1.4648437499999999e-05, 0.000107269287109375, 7.1716308593750003e-05, 0.00011749267578125, 4.5166015624999999e-05,
    2.9754638671874999e-05, 5.6610107421874999e-05, 0.00014465332031250001, 6.5765380859374994e-05, 3.1585693359374998e-05, 6.072998046875e-05, 0.00010070800781249999, 3.7994384765625003e-05,
    5.8288574218749998e-05, 2.3803710937500001e-05, 5.8593749999999998e-05, 5.5389404296874998e-05, 3.2806396484374999e-05, 0.00010070800781249999, 0.00013687133789062501, 4.6386718750000001e-05,
    3.9520263671874998e-05, 0.000120391845703125, 5.5999755859374999e-05, 0.00010009765624999999, 7.5683593749999999e-05, 4.730224609375e-06, 0.000105133056640625, 3.7841796875e-05,
    0.0001214599609375, 7.0648193359374998e-05, 0.000100555419921875, 6.8359375000000007e-05, 3.814697265625e-06, 3.4484863281249997e-05, 7.3394775390624994e-05, 7.7209472656249994e-05,
    0.00014495849609375, 7.1868896484374999e-05, 2.5939941406250002e-06, 1.922607421875e-05, 0.00013671875000000001, 3.9978027343750002e-05, 7.3242187499999997e-05, 1.9378662109375e-05,
    7.8887939453124999e-05, 9.5825195312500004e-05, 0.000115509033203125, 4.547119140625e-05, 0.00014617919921875, 0.00012802124023437501, 6.072998046875e-05, 0.00012664794921875001,
    7.0037841796874998e-05, 0.00010208129882812501, 6.6223144531249998e-05, 4.7912597656250002e-05, 0.00010467529296875, 0.00011444091796875, 6.1035156250000003e-06, 0.00014862060546875,
    2.7313232421875001e-05, 8.2855224609374996e-05, 4.1503906250000003e-05, 0.00014022827148437499, 0.000114288330078125, 0.0001104736328125, 5.4016113281250001e-05, 0.00014923095703124999,
    1.5869140625000001e-05, 4.2572021484375001e-05, 0.000137176513671875, 1.4190673828125001e-05, 5.1879882812499999e-05, 0.000148773193359375, 0.00011535644531249999, 0.0001348876953125,
    0.00012557983398437501, 4.6997070312500001e-05, 0.000115814208984375, 0.00011138916015625, 4.4250488281249997e-06, 1.6937255859375001e-05, 7.6599121093749993e-05, 0.00014785766601562499,
    9.9487304687499993e-05, 9.0026855468750005e-05, 1.2969970703125e-05, 0.000113372802734375, 3.5400390624999998e-05, 1.2664794921874999e-05, 4.3334960937499998e-05, 0.00012756347656249999,
    0.000134735107421875, 5.0811767578125001e-05, 5.7373046874999997e-05, 0.00014617919921875, 0.00012359619140624999, 6.1035156250000001e-07, 2.8076171875000001e-05, 0.00013031005859374999,
    9.9792480468750001e-05, 4.4555664062499999e-05, 9.3536376953124998e-05, 5.6304931640624999e-05, 0.00011596679687499999, 6.1035156250000001e-07, 2.899169921875e-06, 3.9978027343750002e-05,
    2.1362304687499999e-05, 0.000118255615234375, 6.7291259765625002e-05, 4.9591064453125e-05, 0.00014434814453125001, 6.072998046875e-05, 0.00014083862304687501, 5.4321289062500001e-05,
    0.000121307373046875, 0.000151214599609375, 6.3323974609375005e-05, 0.000139923095703125, 4.2572021484375001e-05, 0.00014022827148437499, 3.1585693359374998e-05, 9.1552734374999997e-06,
    4.2114257812499997e-05, 4.6997070312500001e-05, 8.2855224609374996e-05, 8.5449218749999995e-05, 2.1667480468749999e-05, 9.7045898437500005e-05, 3.0364990234375e-05, 8.5296630859374998e-05,
    0.000118408203125, 1.3885498046875e-05, 6.2408447265624998e-05, 0.00013641357421874999, 0.00015213012695312501, 6.1950683593749994e-05, 0.00011627197265625, 0.0001055908203125,
    3.3416748046874999e-05, 8.5449218749999995e-05, 1.3580322265625e-05, 0.00013793945312499999, 1.3885498046875e-05, 2.9754638671874999e-05, 1.2512207031249999e-05, 5.7373046874999997e-05,
    5.4779052734374998e-05, 1.0375976562500001e-05, 4.1503906250000003e-05, 7.3699951171875001e-05, 7.7362060546875004e-05, 2.5939941406249999e-05, 8.4686279296874997e-05, 0.000111236572265625,
    4.5166015624999999e-05, 0.000138397216796875, 1.8310546874999999e-05, 0.00013397216796874999, 4.0283203125000002e-05, 9.3536376953124998e-05, 0.000118865966796875, 0.00012817382812500001,
    5.4321289062500001e-05, 2.655029296875e-05, 9.4604492187499999e-06, 0.00014541625976562499, 6.4239501953124999e-05, 8.8653564453124994e-05, 0.000130767822265625, 0.00011978149414062499,
    0.000141143798828125, 5.7525634765625e-05, 8.1329345703125001e-05, 7.2937011718750004e-05, 9.6740722656249998e-05, 7.5836181640624996e-05, 6.5460205078125001e-05, 0.00014068603515625001,
    8.8806152343750004e-05, 5.3558349609374997e-05, 0.00012390136718749999, 0.0001055908203125, 2.1667480468749999e-05, 8.5296630859374998e-05, 5.7983398437499997e-05, 4.3487548828125001e-05,
    0.0001409912109375, 0.00012603759765625, 6.1798095703124997e-05, 0.000142364501953125, 4.4097900390625002e-05, 5.9204101562499998e-05, 4.3640136718749998e-05, 0.00013519287109374999,
    5.9967041015625002e-05, 1.9836425781250001e-05, 0.00014404296874999999, 0.00011016845703125, 7.2631835937499997e-05, 3.0975341796874997e-05, 6.9580078124999994e-05, 0.000135955810546875,
    2.2125244140624999e-05, 0.000144805908203125, 0.0001116943359375, 6.6833496093749998e-05, 3.7994384765625003e-05, 0.00010711669921874999, 0.00012802124023437501, 0.00013916015624999999,
    8.3007812500000006e-05, 3.7078857421875002e-05, 7.1716308593749996e-06, 0.000138397216796875, 1.9836425781250001e-05, 4.4097900390625002e-05, 7.62939453125e-06, 0.00011749267578125,
    0.00012649536132812499, 0.00010162353515625, 6.9427490234374997e-05, 1.495361328125e-05, 0.00014450073242187501, 0.000122222900390625, 5.4168701171874997e-05, 2.8228759765625001e-05,
    4.2724609375000004e-06, 1.953125e-05, 6.5612792968749997e-05, 0.00015167236328124999, 8.2397460937500005e-05, 0.00010452270507812499, 0.00013946533203125001, 1.15966796875e-05,
    7.2937011718750004e-05, 0.0001116943359375, 0.00012893676757812499, 1.3427734375e-05, 9.3231201171875005e-05, 6.3934326171875006e-05, 9.6130371093750001e-06, 6.4697265625000003e-05,
    5.0811767578125001e-05, 4.1809082031250003e-05, 2.62451171875e-05, 0.00014007568359375, 6.5307617187500004e-05, 5.9814453124999999e-05, 1.8310546874999999e-06, 4.8675537109374999e-05,
    0.00012756347656249999, 8.6212158203125005e-05, 2.9602050781249999e-05, 0.000123138427734375, 3.8757324218750001e-05, 1.373291015625e-05, 0.00011093139648437499, 7.62939453125e-05,
    9.2926025390624998e-05, 0.000127105712890625, 9.8114013671874996e-05, 3.7994384765625003e-05, 5.9204101562499998e-05, 8.0871582031249997e-05, 0.0001220703125, 6.5460205078125001e-05,
    8.6517333984374999e-05, 1.9836425781250001e-06, 0.00013168334960937501, 4.2724609375000004e-06, 0.00015060424804687499, 0.00010711669921874999, 0.000106964111328125, 0.00011093139648437499,
    7.9193115234375006e-05, 8.5449218750000008e-06, 0.00012725830078125, 0.00013946533203125001, 3.0364990234375e-05, 0.000108184814453125, 0.0001171875, 7.5225830078124996e-05,
    0.00014694213867187501, 0.000104217529296875, 3.4484863281249997e-05, 0.000136260986328125, 0.00014266967773437499, 0.00012786865234375001, 0.00013275146484374999, 5.2795410156249999e-05,
    7.5225830078124996e-05, 2.3345947265625e-05, 0.000104217529296875, 5.7220458984375e-05, 0.000118255615234375, 1.495361328125e-05, 3.5858154296875001e-05, 5.2795410156249999e-05,
    5.5694580078124999e-05, 2.7770996093750001e-05, 6.1340332031249993e-05, 6.1340332031249993e-05, 1.4495849609374999e-05, 0.00014251708984375, 4.1961669921875e-05, 0.00013580322265625001,
    0.0001165771484375, 4.3945312499999998e-05, 5.2947998046875003e-05, 0.000107574462890625, 4.7760009765624998e-05, 9.8266601562500006e-05, 7.7667236328124998e-05, 5.9509277343749999e-05,
    8.1024169921874994e-05, 0.00011978149414062499, 5.6457519531249999e-06, 0.00013778686523437499, 0.00015182495117187499, 7.4005126953124995e-05, 9.5825195312500004e-05, 4.8828125000000003e-05,
    2.685546875e-05, 8.8958740234375001e-05, 2.4261474609375001e-05, 0.000108795166015625, 8.2244873046874995e-05, 9.1705322265624997e-05, 9.3383789062500002e-05, 3.0364990234375e-05,
    0.00010650634765625001, 6.1187744140624997e-05, 5.3863525390624997e-05, 8.9569091796875002e-05, 0.00013809204101562501, 5.8593749999999998e-05, 9.0637207031250006e-05, 5.2185058593749999e-05,
    9.0179443359375002e-05, 8.6975097656250003e-05, 6.2866210937500002e-05, 0.00010223388671875, 0.000103759765625, 3.3264160156250002e-05, 6.866455078125e-05, 0.0001220703125,
    3.2958984375000002e-05, 0.00010040283203125, 3.4027099609375e-05, 0.00015045166015624999, 9.0789794921875003e-05, 0.00013183593750000001, 8.8958740234375001e-05, 0.00013198852539062501,
    0.0001336669921875, 7.5988769531250007e-05, 3.5247802734375001e-05, 7.4310302734375002e-05, 8.0871582031250004e-06, 8.8195800781250004e-05, 2.7923583984375001e-05, 0.00012756347656249999,
    2.5634765624999999e-05, 6.9427490234374997e-05, 0.000134735107421875, 9.4757080078124999e-05, 3.7536621093749999e-05, 6.4849853515625e-05, 9.4604492187499999e-06, 6.3781738281249996e-05,
    2.9602050781249999e-05, 6.4392089843749996e-05, 1.4190673828125001e-05, 0.000139923095703125, 0.000115203857421875, 5.9509277343749999e-05, 3.0364990234375e-05, 3.2043457031250001e-05,
    0.00013793945312499999, 0.000108642578125, 0.00014846801757812501, 2.8228759765625001e-05, 0.00013381958007812499, 4.5166015624999999e-05, 3.35693359375e-06, 5.1269531249999998e-05,
    0.0001324462890625, 4.9285888671875e-05, 5.1269531249999998e-05, 4.2877197265625001e-05, 2.7465820312499999e-06, 9.1400146484375003e-05, 1.5258789062500001e-06, 5.9356689453125002e-05,
    0.000113677978515625, 3.2958984375000002e-05, 9.4299316406249996e-05, 8.3312988281249999e-05, 0.0001165771484375, 7.1258544921874999e-05, 6.4392089843749996e-05, 0.000129852294921875,
    9.3994140625000002e-05, 8.8806152343750004e-05, 8.2092285156249998e-05, 3.6926269531249999e-05, 0.00014785766601562499, 4.0130615234374998e-05, 4.2724609374999997e-05, 1.7242431640624998e-05,
    0.00013259887695312499, 0.00013214111328125, 2.7923583984375001e-05, 5.4931640625000001e-05, 6.6833496093749998e-05, 0.00013183593750000001, 1.5869140625000001e-05, 9.5062255859375007e-05,
    8.8806152343750004e-05, 5.2337646484375002e-05, 5.1116943359375001e-05, 0.00013656616210937499, 4.4555664062499999e-05, 0.000100250244140625, 8.0871582031249997e-05, 8.0871582031250004e-06,
    5.1422119140625002e-05, 4.8828125000000001e-06, 0.00013336181640625, 0.00011734008789062501, 3.8909912109374997e-05, 0.00013046264648437501, 1.4801025390625e-05, 1.8157958984374999e-05,
    0.00011474609374999999, 7.8430175781249995e-05, 5.9051513671875002e-05, 0.00011322021484375, 0.00013504028320312499, 7.0648193359374998e-05, 7.6599121093749993e-05, 0.000126953125,
    0.000147552490234375, 0.00010406494140625, 6.4697265625000003e-05, 8.5449218749999995e-05, 0.00013153076171874999, 0.000115203857421875, 4.5318603515625003e-05, 2.9907226562499999e-05,
    0.00014907836914062499, 0.00011993408203125, 1.6326904296875001e-05, 0.00011291503906250001, 0.000120391845703125, 7.0343017578125005e-05, 2.9754638671874999e-05, 0.00013687133789062501,
    2.7618408203125001e-05, 2.8381347656250001e-05, 6.5002441406249997e-05, 0.0001019287109375, 4.9285888671875e-05, 4.4250488281249999e-05, 6.7749023437500006e-05, 9.918212890625e-05,
    4.3182373046875001e-05, 1.3732910156249999e-06, 0.00012359619140624999, 5.0506591796875001e-05, 8.3160400390625003e-05, 0.0001348876953125, 0.00013793945312499999, 0.00014694213867187501,
    7.7056884765624997e-05, 0.00010650634765625001, 6.9122314453125004e-05, 3.5858154296875001e-05, 7.62939453125e-06, 0.00014678955078124999, 1.5106201171875e-05, 7.0190429687500003e-06,
    9.8724365234374996e-05, 0.00012741088867187499, 5.8746337890625001e-05, 0.000128326416015625, 7.9040527343749996e-05, 0.000120697021484375, 9.8266601562500006e-05, 2.1972656249999999e-05,
    1.4495849609374999e-05, 0.00010955810546875, 8.2855224609374996e-05, 0.000132293701171875, 4.4250488281249997e-06, 0.00012451171875, 1.4801025390625e-05, 2.9296874999999999e-05,
    1.0223388671875001e-05, 0.000128326416015625, 0.00012359619140624999, 0.00013046264648437501, 0.0001171875, 0.00014373779296875, 0.00012435913085937501, 8.4991455078125004e-05,
    0.00012969970703125, 7.4768066406249999e-06, 0.00014373779296875, 8.1939697265625002e-05, 1.5258789062500001e-06, 1.9378662109375e-05, 0.00011505126953125, 0.000128326416015625,
    0.00012298583984375001, 5.9509277343749999e-05, 2.9296874999999999e-05, 9.3688964843749995e-05, 5.5694580078124999e-05, 1.2054443359375001e-05, 6.0119628906249999e-05, 0.000150146484375,
    6.3171386718749995e-05, 2.2888183593749999e-06, 0.000141143798828125, 0.000150146484375, 6.0272216796875003e-05, 0.00014205932617187501, 3.6621093749999999e-06, 0.00014038085937499999,
    6.3629150390624999e-05, 0.00010498046875, 0.000105438232421875, 2.9602050781249999e-05, 1.28173828125e-05, 8.7432861328125007e-05, 0.00013198852539062501, 4.6386718750000001e-05,
    6.5612792968749999e-06, 0.00010391235351562499, 0.00013702392578125001, 0.00012680053710937501, 5.9509277343749999e-05, 0.00014266967773437499, 0.00014190673828125001, 7.9803466796875007e-05,
    8.8348388671875001e-05, 0.00010101318359375, 3.7231445312499999e-05, 0.000116424560546875, 8.0871582031249997e-05, 8.8806152343750004e-05, 2.8991699218749999e-05, 0.000105438232421875,
    0.000138397216796875, 0.00013961791992187501, 9.9945068359374997e-05, 1.15966796875e-05, 8.5296630859374998e-05, 2.0446777343750001e-05, 1.220703125e-06, 6.6223144531249998e-05,
    4.9133300781250003e-05, 0.000123138427734375, 7.7667236328124998e-05, 6.6528320312500005e-05, 7.9498291015624999e-05, 7.3394775390624994e-05, 0.000128326416015625, 3.8909912109374997e-05,
    5.5694580078124999e-05, 0.00013137817382812499, 7.1868896484374999e-05, 8.5906982421874998e-05, 2.9754638671874999e-05, 4.0588378906250002e-05, 3.1585693359374998e-05, 9.0942382812499999e-05,
    0.00014022827148437499, 1.4648437499999999e-05, 7.2784423828124993e-05, 0.00014266967773437499, 4.9438476562500003e-05, 0.00011810302734375, 3.0517578125000001e-07, 9.0637207031250006e-05,
    0.00015106201171875001, 7.7056884765624997e-05, 6.4544677734375007e-05, 9.8724365234374996e-05, 0.00013168334960937501, 0.00015029907226562499, 0.00014694213867187501, 4.9743652343749997e-05,
    0.00012969970703125, 7.1105957031250002e-05, 0.00013137817382812499, 1.7395019531249999e-05, 9.8571777343749999e-05, 6.7901611328125003e-05, 0.00012619018554687499, 0.00015213012695312501,
    3.4790039062499997e-05, 2.2430419921875e-05, 0.000131072998046875, 0.00012268066406249999, 0.000147552490234375, 1.9989013671875001e-05, 0.000115814208984375, 8.8043212890624993e-05,
    4.5776367187499998e-07, 9.2620849609375004e-05, 2.6702880859375e-05, 3.6163330078125002e-05, 8.3312988281249999e-05, 2.899169921875e-06, 6.4086914062499998e-06, 7.3852539062499998e-05,
    4.0435791015624999e-05, 4.6691894531250001e-05, 7.0190429687500003e-06, 0.00011856079101562499, 4.7607421875000002e-05, 0.00011749267578125, 0.00013000488281249999, 0.000121612548828125,
    0.00013290405273437501, 0.000107421875, 8.1939697265625002e-05, 7.5378417968750006e-05, 6.1035156250000003e-06, 0.00015213012695312501, 5.6610107421874999e-05, 0.000110015869140625,
    0.000108795166015625, 9.5520019531249997e-05, 8.2092285156249998e-05, 1.2512207031249999e-05, 2.8228759765625001e-05, 7.6599121093749993e-05, 0.0001177978515625, 5.2795410156249999e-05,
    1.6174316406250001e-05, 0.00012649536132812499, 2.3498535156250001e-05, 4.0740966796874999e-05, 0.000116119384765625, 1.6632080078125001e-05, 3.7689208984375003e-05, 5.3405761718749997e-06,
    0.000108184814453125, 4.4555664062499999e-05, 9.9639892578125004e-05, 0.00011932373046875, 8.9721679687499998e-05, 0.000128631591796875, 0.00013534545898437499, 9.6588134765625001e-05,
    9.4909667968749996e-05, 0.00010452270507812499, 4.7912597656250002e-05, 2.2888183593749999e-06, 0.000123291015625, 5.9814453124999999e-05, 3.4484863281249997e-05, 3.9215087890624998e-05,
    0.00011505126953125, 0.00014663696289062499, 3.9978027343750002e-05, 7.2631835937499997e-05, 0.000100555419921875, 3.2653808593750002e-05, 0.00013305664062500001, 8.1787109375000005e-05,
    0.00011383056640625, 0.00011810302734375, 7.9345703125000003e-06, 7.6293945312500004e-07, 7.9956054687500003e-05, 0.00014343261718750001, 5.2947998046875003e-05, 1.3427734375e-05,
    0.000119476318359375, 0.00013931274414062501, 0.000144805908203125, 0.000119476318359375, 3.2348632812500002e-05, 2.2888183593749999e-06, 5.1116943359375001e-05, 0.00012435913085937501,
    0.00012252807617187499, 0.00011978149414062499, 9.5977783203125001e-05, 3.7078857421875002e-05, 0.00012252807617187499, 7.4615478515624995e-05, 0.000116119384765625, 0.00014251708984375,
    2.1667480468749999e-05, 0.00010070800781249999, 1.4801025390625e-05, 8.3465576171874996e-05, 7.0495605468750002e-05, 6.2866210937500002e-05, 4.0130615234374998e-05, 0.00011032104492187501,
    4.3334960937499998e-05, 3.84521484375e-05, 1.0681152343750001e-06, 0.000110015869140625, 0.00014572143554687501, 5.5541992187500002e-05, 0.00014282226562499999, 0.00014328002929687501,
    4.1961669921875e-05, 4.4555664062499999e-05, 8.6822509765625006e-05, 0.000101318359375, 6.5612792968749997e-05, 9.0637207031250006e-05, 6.1187744140624997e-05, 3.3264160156250002e-05,
    8.6669921874999996e-05, 7.1716308593750003e-05, 0.00013275146484374999, 1.312255859375e-05, 0.000127105712890625, 9.9182128906250003e-06, 3.0517578125e-05, 1.52587890625e-07,
    7.2784423828124993e-05, 0.00014541625976562499, 2.685546875e-05, 4.0130615234374998e-05, 3.1280517578124997e-05, 6.2103271484375004e-05, 4.5318603515625003e-05, 0.000115203857421875,
    2.8076171875000001e-05, 6.4086914062500003e-05, 0.00013031005859374999, 6.1035156250000001e-07, 9.7656250000000002e-06, 2.7313232421875001e-05, 0.000137481689453125, 3.6773681640625002e-05,
    0.0001348876953125, 0.00011734008789062501, 0.00012374877929687499, 1.7242431640624998e-05, 1.007080078125e-05, 2.8533935546875002e-05, 8.2092285156249998e-05, 0.00015106201171875001,
    1.7852783203124999e-05, 2.4108886718750001e-05, 0.000105133056640625, 7.4768066406250005e-05, 7.8735351562500002e-05, 0.00015090942382812501, 9.3078613281249995e-05, 5.1422119140625002e-05,
    9.4909667968749996e-05, 0.00012649536132812499, 0.00014587402343750001, 0.000139923095703125, 6.9122314453125004e-05, 4.0435791015624999e-05, 0.00012542724609375001, 6.6528320312500005e-05,
    0.00012496948242187499, 0.00014404296874999999, 6.5460205078125001e-05, 7.1716308593749996e-06, 0.000121917724609375, 4.1503906250000003e-05, 1.3427734375e-05, 0.000105743408203125,
    5.7525634765625e-05, 3.0517578125e-05, 0.00013809204101562501, 0.000118255615234375, 0.00012756347656249999, 0.00013793945312499999, 0.00014831542968750001, 0.00010223388671875,
    8.7738037109375e-05, 6.3934326171875006e-05, 5.7983398437500001e-06, 7.6446533203124997e-05, 4.1503906250000003e-05, 0.00013275146484374999, 0.00014343261718750001, 6.0577392578125003e-05,
    5.8746337890625001e-05, 0.00014724731445312501, 6.4392089843749996e-05, 0.00014053344726562501, 9.8114013671874996e-05, 2.4108886718750001e-05, 0.000143890380859375, 9.9945068359374997e-05,
    0.00014617919921875, 8.8348388671875001e-05, 0.00010406494140625, 8.7738037109375e-05, 1.0833740234374999e-05, 1.2207031250000001e-05, 4.608154296875e-05, 6.3934326171875006e-05,
    8.3618164062500007e-05, 9.918212890625e-05, 7.3852539062499998e-05, 6.8664550781250002e-06, 7.5531005859375003e-05, 5.2032470703125002e-05, 4.608154296875e-05, 7.3699951171875001e-05,
    6.6528320312500005e-05, 3.7994384765625003e-05, 8.3160400390625003e-05, 4.3334960937499998e-05, 8.5601806640625005e-05, 0.00014343261718750001, 5.5541992187500002e-05, 7.62939453125e-05,
    0.00013214111328125, 0.00010711669921874999, 3.0517578125000002e-06, 5.7373046874999997e-05, 7.9345703125000003e-06, 2.9907226562499999e-05, 0.00010971069335937501, 2.0599365234375001e-05,
    0.00014984130859375, 5.0811767578125001e-05, 5.6457519531249999e-06, 7.3242187499999997e-06, 0.000123138427734375, 0.00012512207031249999, 7.7209472656249994e-05, 0.000114593505859375,
    4.7454833984374998e-05, 9.8419189453125003e-05, 5.9509277343750002e-06, 8.8500976562499997e-05, 0.000108795166015625, 7.4310302734375002e-05, 0.000118255615234375, 0.000146026611328125,
    5.1879882812500004e-06, 8.9263916015624995e-05, 5.4473876953124998e-05, 9.2468261718749994e-05, 8.9263916015624995e-05, 5.31005859375e-05, 0.000124664306640625, 9.4604492187499999e-06,
    4.6691894531250001e-05, 0.0001043701171875, 6.2561035156249996e-06, 7.7056884765624997e-05, 3.1585693359374998e-05, 5.9967041015625002e-05, 0.00012741088867187499, 1.4495849609374999e-05,
    6.4086914062500003e-05, 0.00014144897460937499, 0.00011322021484375, 3.7231445312499999e-05, 9.4604492187500003e-05, 5.6457519531250003e-05, 8.0871582031249997e-05, 1.2664794921874999e-05};

static const xttest_reference_series series_positive_1024_seed_1_over_65536 = {.name = "positive_1024_seed_1_over_65536", .prefix = series_positive_1024_seed_1_over_65536_prefix, .prefix_count = 1024, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_positive_4096_seed_3_prefix[4096] = {
    1.1399999999999999, 3.25, 7.3399999999999999, 3.46, 6.1900000000000004, 3.7999999999999998, 5.04, 4.8399999999999999,
    5.54, 7.0199999999999996, 9.6999999999999993, 8.7699999999999996, 2.54, 7.5599999999999996, 9.0399999999999991, 8.5399999999999991,
    2.4700000000000002, 7.6699999999999999, 4.4199999999999999, 7.8899999999999997, 2.3100000000000001, 4.4100000000000001, 9.0800000000000001, 4.8600000000000003,
    1.9199999999999999, 4.5800000000000001, 4.1600000000000001, 2.96, 7.4299999999999997, 4.5999999999999996, 2.6600000000000001, 8.1400000000000006,
    6.4199999999999999, 2.8399999999999999, 2.71, 2.9199999999999999, 0.14000000000000001, 4.5999999999999996, 0.38, 6.6399999999999997,
    5.1399999999999997, 8.2400000000000002, 5.4199999999999999, 8.2599999999999998, 7.1799999999999997, 4.1200000000000001, 9.7599999999999998, 6.7999999999999998,
    9.25, 8.3800000000000008, 7.7699999999999996, 8.8100000000000005, 9.7699999999999996, 0.77000000000000002, 5.4500000000000002, 3.3799999999999999,
    2.5699999999999998, 4.8899999999999997, 4.3200000000000003, 3.02, 8.2599999999999998, 2.6400000000000001, 0.23000000000000001, 3.7400000000000002,
    9.1500000000000004, 8.4900000000000002, 8.2200000000000006, 8.1899999999999995, 6.3799999999999999, 2.5, 0.80000000000000004, 2.4300000000000002,
    6.7000000000000002, 1.95, 5.9699999999999998, 7.3600000000000003, 6.5, 0.87, 4.29, 0.79000000000000004,
    6.7199999999999998, 7.5, 1.54, 3.5699999999999998, 0.70999999999999996, 0.80000000000000004, 3.4199999999999999, 2.5600000000000001,
    3.3700000000000001, 8.1699999999999999, 9.8200000000000003, 8.7699999999999996, 8.1400000000000006, 1.76, 7.5800000000000001, 6.2199999999999998,
    3.1499999999999999, 2.98, 1.9299999999999999, 4.7000000000000002, 5.3799999999999999, 7.6600000000000001, 2.1400000000000001, 6.6900000000000004,
    2.8700000000000001, 0.47999999999999998, 6.3099999999999996, 6.4299999999999997, 3.8199999999999998, 4.7400000000000002, 1.1399999999999999, 3.5600000000000001,
    4.0999999999999996, 6.2199999999999998, 2.9900000000000002, 3.96, 0.33000000000000002, 6.4800000000000004, 7.2999999999999998, 6.2699999999999996,
    8.7899999999999991, 5.7300000000000004, 4.04, 3.9300000000000002, 2.0699999999999998, 8.6999999999999993, 3.29, 9.8599999999999994,
    6.0599999999999996, 6.3099999999999996, 4.3300000000000001, 2.2000000000000002, 7.5099999999999998, 9.6300000000000008, 3.5899999999999999, 6.5199999999999996,
    2.29, 9.4000000000000004, 1.22, 6.8899999999999997, 0.52000000000000002, 5.54, 5.3700000000000001, 6.0700000000000003,
    4.8700000000000001, 9.1400000000000006, 9.5700000000000003, 6.8799999999999999, 8.7400000000000002, 8.5500000000000007, 7.9299999999999997, 9.9299999999999997,
    3.27, 6.9500000000000002, 4.2300000000000004, 4.6399999999999997, 3.8500000000000001, 2.02, 1.3100000000000001, 6.5599999999999996,
    6.8099999999999996, 3.9300000000000002, 0.59999999999999998, 2.79, 9.0800000000000001, 2.52, 7.9900000000000002, 4.6500000000000004,
    1.3100000000000001, 1.6899999999999999, 4.3799999999999999, 2.8500000000000001, 9.0099999999999998, 3.8999999999999999, 2.4100000000000001, 8.6899999999999995,
    4.5899999999999999, 4.5700000000000003, 1.4099999999999999, 6.71, 5.3700000000000001, 5.5300000000000002, 4.2800000000000002, 2.25,
    6.6100000000000003, 6.46, 0.13, 4.7599999999999998, 1.1599999999999999, 8.8200000000000003, 6.5499999999999998, 6.3300000000000001,
    5.8300000000000001, 9.3699999999999992, 1.55, 5.75, 2.6899999999999999, 6.2400000000000002, 7.4500000000000002, 1.0900000000000001,
    3.9300000000000002, 9.8399999999999999, 6.3600000000000003, 2.4399999999999999, 8.0, 8.0600000000000005, 6.8200000000000003, 5.7699999999999996,
    5.6399999999999997, 8.0899999999999999, 6.0700000000000003, 7.4699999999999998, 5.6900000000000004, 3.8300000000000001, 8.4600000000000009, 4.0800000000000001,
    7.2699999999999996, 1.7, 4.21, 4.2599999999999998, 8.2799999999999994, 7.1500000000000004, 0.29999999999999999, 9.9100000000000001,
    8.3900000000000006, 7.1299999999999999, 2.6299999999999999, 3.5800000000000001, 2.3500000000000001, 3.6000000000000001, 0.5, 9.3399999999999999,
    9.6300000000000008, 2.1699999999999999, 3.2200000000000002, 0.26000000000000001, 0.34999999999999998, 7.04, 6.2400000000000002, 7.6699999999999999,
    2.4100000000000001, 0.20000000000000001, 0.029999999999999999, 0.81000000000000005, 1.8600000000000001, 9.3900000000000006, 4.3600000000000003, 5.79,
    8.0500000000000007, 3.5699999999999998, 3.3599999999999999, 1.29, 2.8199999999999998, 5.4800000000000004, 4.7300000000000004, 2.7799999999999998,
    6.46, 9.7799999999999994, 1.6499999999999999, 6.7800000000000002, 0.10000000000000001, 6.7800000000000002, 1.5800000000000001, 8.5899999999999999,
    7.4000000000000004, 0.46999999999999997, 5.1399999999999997, 0.85999999999999999, 9.2899999999999991, 8.4499999999999993, 5.71, 9.5600000000000005,
    3.3999999999999999, 3.46, 5.3399999999999999, 9.5199999999999996, 2.8399999999999999, 0.40000000000000002, 6.8600000000000003, 9.5,
    6.0700000000000003, 0.26000000000000001, 3.0899999999999999, 7.71, 5.5, 8.1500000000000004, 4.7699999999999996, 5.6200000000000001,
    5.8700000000000001, 3.5800000000000001, 4.0, 0.01, 2.9700000000000002, 1.9199999999999999, 2.9700000000000002, 9.0700000000000003,
    0.64000000000000001, 9.7200000000000006, 9.6600000000000001, 3.3599999999999999, 0.27000000000000002, 3.3700000000000001, 9.5500000000000007, 3.1400000000000001,
    6.7400000000000002, 0.029999999999999999, 2.1899999999999999, 2.1299999999999999, 0.55000000000000004, 1.72, 2.0499999999999998, 9.7100000000000009,
    2.7599999999999998, 2.6699999999999999, 3.2200000000000002, 8.7300000000000004, 2.2599999999999998, 4.4699999999999998, 9.4100000000000001, 3.4300000000000002,
    3.9900000000000002, 8.0800000000000001, 8.3399999999999999, 7.9100000000000001, 8.0600000000000005, 7.04, 5.6200000000000001, 5.4900000000000002,
    8.9000000000000004, 4.0800000000000001, 4.0999999999999996, 8.6199999999999992, 2.8399999999999999, 3.73, 5.2800000000000002, 4.8700000000000001,
    1.6399999999999999, 7.2699999999999996, 4.0899999999999999, 0.17999999999999999, 4.79, 3.75, 7.5599999999999996, 3.8199999999999998,
    9.9000000000000004, 9.7699999999999996, 7.5499999999999998, 9.2699999999999996, 3.27, 8.5899999999999999, 6.2699999999999996, 3.8900000000000001,
    6.6600000000000001, 7.7000000000000002, 6.0899999999999999, 6.5199999999999996, 8.1199999999999992, 6.1200000000000001, 8.1600000000000001, 1.97,
    1.1799999999999999, 8.7599999999999998, 9.3300000000000001, 3.04, 2.02, 4.2000000000000002, 8.4299999999999997, 3.4700000000000002,
    0.16, 7.75, 7.1399999999999997, 8.4499999999999993, 3.3900000000000001, 1.3400000000000001, 8.5099999999999998, 3.2400000000000002,
    3.6499999999999999, 2.7400000000000002, 0.51000000000000001, 2.7400000000000002, 5.7800000000000002, 8.8699999999999992, 9.7899999999999991, 5.0300000000000002,
    3.98, 6.9400000000000004, 4.75, 4.4199999999999999, 1.53, 1.0600000000000001, 1.6699999999999999, 1.9099999999999999,
    9.4000000000000004, 4.5800000000000001, 0.20999999999999999, 6.7800000000000002, 7.5, 6.46, 7.2999999999999998, 9.6600000000000001,
    2.75, 8.4600000000000009, 3.8500000000000001, 6.9100000000000001, 2.52, 3.4199999999999999, 5.7800000000000002, 6.5599999999999996,
    1.23, 9.4399999999999995, 9.7400000000000002, 2.5800000000000001, 6.0099999999999998, 7.3300000000000001, 7.25, 3.4700000000000002,
    0.65000000000000002, 6.1399999999999997, 8.1999999999999993, 7.7400000000000002, 7.4100000000000001, 3.3999999999999999, 2.8999999999999999, 7.3399999999999999,
    1.8799999999999999, 8.7100000000000009, 7.0099999999999998, 9.4600000000000009, 6.5899999999999999, 2.3700000000000001, 3.1299999999999999, 2.6400000000000001,
    5.25, 5.71, 8.3100000000000005, 3.7799999999999998, 8.3300000000000001, 9.5099999999999998, 1.6799999999999999, 7.79,
    3.9100000000000001, 3.9700000000000002, 6.6799999999999997, 2.4399999999999999, 9.8200000000000003, 3.77, 6.0199999999999996, 6.1100000000000003,
    9.9499999999999993, 0.60999999999999999, 5.96, 4.2000000000000002, 1.04, 9.3800000000000008, 0.040000000000000001, 4.8200000000000003,
    2.8799999999999999, 5.3399999999999999, 8.8399999999999999, 2.4300000000000002, 8.8200000000000003, 1.1699999999999999, 4.0700000000000003, 0.31,
    6.21, 3.2599999999999998, 2.0800000000000001, 0.96999999999999997, 2.4500000000000002, 6.3200000000000003, 2.5099999999999998, 5.9500000000000002,
    4.6500000000000004, 0.56000000000000005, 5.54, 8.0, 2.8799999999999999, 3.8100000000000001, 1.97, 2.1600000000000001,
    9.25, 3.77, 9.2300000000000004, 3.2999999999999998, 3.7000000000000002, 3.9399999999999999, 2.21, 8.4800000000000004,
    8.3599999999999994, 9.5199999999999996, 0.98999999999999999, 4.6900000000000004, 9.5, 6.9400000000000004, 0.38, 4.7400000000000002,
    0.72999999999999998, 4.79, 8.1899999999999995, 5.6600000000000001, 1.8999999999999999, 5.9400000000000004, 7.9000000000000004, 6.5199999999999996,
    0.28000000000000003, 7.46, 6.79, 1.51, 7.8099999999999996, 6.1500000000000004, 0.44, 6.2999999999999998,
    0.17999999999999999, 3.5899999999999999, 2.8999999999999999, 3.8399999999999999, 8.0099999999999998, 3.8700000000000001, 8.0500000000000007, 6.0599999999999996,
    6.54, 9.3100000000000005, 7.29, 8.1300000000000008, 4.3600000000000003, 3.8100000000000001, 3.4300000000000002, 9.0,
    0.27000000000000002, 6.0899999999999999, 6.0199999999999996, 6.2800000000000002, 8.4600000000000009, 6.9500000000000002, 3.77, 0.79000000000000004,
    5.5300000000000002, 3.3900000000000001, 2.1299999999999999, 9.6400000000000006, 9.6099999999999994, 1.9099999999999999, 0.14000000000000001, 0.29999999999999999,
    8.6099999999999994, 1.54, 0.84999999999999998, 4.2000000000000002, 1.8400000000000001, 5.1799999999999997, 8.3200000000000003, 9.4800000000000004,
    8.2799999999999994, 4.2800000000000002, 2.6699999999999999, 7.6900000000000004, 9.1899999999999995, 9.4499999999999993, 2.7599999999999998, 8.5399999999999991,
    7.9199999999999999, 7.9500000000000002, 0.46999999999999997, 6.29, 2.9100000000000001, 0.040000000000000001, 8.8599999999999994, 5.9400000000000004,
    0.28000000000000003, 7.3600000000000003, 5.79, 6.0300000000000002, 9.6799999999999997, 7.2800000000000002, 4.6900000000000004, 7.0199999999999996,
    7.1799999999999997, 4.6399999999999997, 6.0099999999999998, 7.1699999999999999, 2.4399999999999999, 6.0300000000000002, 3.8900000000000001, 9.4199999999999999,
    3.9199999999999999, 2.23, 1.54, 3.9199999999999999, 6.0, 2.0800000000000001, 3.0800000000000001, 7.5899999999999999,
    4.2300000000000004, 7.6699999999999999, 6.29, 6.04, 6.1399999999999997, 2.27, 4.1600000000000001, 7.0099999999999998,
    0.90000000000000002, 3.0, 0.97999999999999998, 1.71, 5.0099999999999998, 0.76000000000000001, 7.5099999999999998, 9.5199999999999996,
    7.0800000000000001, 3.6899999999999999, 7.0, 8.3000000000000007, 7.6399999999999997, 4.5, 2.9300000000000002, 1.6599999999999999,
    1.23, 1.49, 5.5599999999999996, 7.2800000000000002, 0.90000000000000002, 0.80000000000000004, 7.3799999999999999, 0.40999999999999998,
    1.3100000000000001, 5.2199999999999998, 2.29, 0.68000000000000005, 2.73, 7.0999999999999996, 9.9299999999999997, 0.60999999999999999,
    3.5600000000000001, 8.75, 0.14000000000000001, 9.9800000000000004, 1.1200000000000001, 7.1500000000000004, 2.98, 7.2000000000000002,
    6.6200000000000001, 4.5, 0.029999999999999999, 5.1799999999999997, 1.8700000000000001, 9.2699999999999996, 9.8399999999999999, 3.2200000000000002,
    4.0199999999999996, 2.7400000000000002, 6.46, 8.1600000000000001, 9.5999999999999996, 6.7999999999999998, 2.2999999999999998, 7.1900000000000004,
    1.2, 9.4499999999999993, 9.2300000000000004, 1.3700000000000001, 1.0600000000000001, 2.0, 7.3099999999999996, 1.46,
    9.3300000000000001, 8.1300000000000008, 4.29, 6.6699999999999999, 5.3499999999999996, 3.23, 0.070000000000000007, 2.1000000000000001,
    0.23999999999999999, 3.8700000000000001, 7.3399999999999999, 5.0199999999999996, 2.1099999999999999, 1.47, 3.27, 7.1600000000000001,
    1.0600000000000001, 2.0600000000000001, 9.9499999999999993, 0.89000000000000001, 2.6000000000000001, 0.27000000000000002, 8.5800000000000001, 6.0999999999999996,
    9.1300000000000008, 0.45000000000000001, 2.2799999999999998, 7.5300000000000002, 0.26000000000000001, 1.03, 8.9800000000000004, 4.3600000000000003,
    9.9800000000000004, 7.0499999999999998, 9.3599999999999994, 2.3100000000000001, 2.21, 2.9399999999999999, 4.4199999999999999, 0.44,
    4.7199999999999998, 8.5299999999999994, 3.3700000000000001, 8.7100000000000009, 2.8100000000000001, 7.2300000000000004, 2.0299999999999998, 7.6500000000000004,
    2.3199999999999998, 5.7999999999999998, 2.2200000000000002, 6.9199999999999999, 4.5599999999999996, 7.1200000000000001, 2.3799999999999999, 5.5199999999999996,
    3.7000000000000002, 5.9199999999999999, 0.10000000000000001, 9.1300000000000008, 5.5999999999999996, 7.2800000000000002, 8.3300000000000001, 7.04,
    8.5199999999999996, 0.56999999999999995, 5.9500000000000002, 0.11, 2.7799999999999998, 5.6500000000000004, 0.79000000000000004, 7.9699999999999998,
    8.6500000000000004, 2.5699999999999998, 4.1699999999999999, 2.0299999999999998, 8.3699999999999992, 3.5099999999999998, 5.1500000000000004, 0.34999999999999998,
    2.6000000000000001, 8.8000000000000007, 2.27, 9.7899999999999991, 2.1299999999999999, 0.75, 1.8400000000000001, 4.71,
    2.6299999999999999, 2.79, 2.2999999999999998, 1.47, 2.21, 7.7699999999999996, 6.7400000000000002, 4.0599999999999996,
    9.4700000000000006, 6.9000000000000004, 4.6900000000000004, 1.3300000000000001, 7.6600000000000001, 6.3399999999999999, 9.6799999999999997, 2.1400000000000001,
    5.9100000000000001, 7.6600000000000001, 8.4199999999999999, 7.96, 8.1899999999999995, 3.1699999999999999, 5.7699999999999996, 8.2799999999999994,
    1.8200000000000001, 8.1400000000000006, 2.0699999999999998, 3.1800000000000002, 8.6999999999999993, 4.7400000000000002, 9.0600000000000005, 6.25,
    6.8700000000000001, 9.2100000000000009, 0.95999999999999996, 8.5399999999999991, 1.03, 3.3199999999999998, 5.5899999999999999, 7.0899999999999999,
    1.8799999999999999, 3.9100000000000001, 0.14000000000000001, 9.4600000000000009, 6.0599999999999996, 4.5, 0.78000000000000003, 9.9800000000000004,
    6.4800000000000004, 0.62, 5.5800000000000001, 9.0899999999999999, 1.3999999999999999, 0.93000000000000005, 8.8399999999999999, 9.4800000000000004,
    7.2999999999999998, 8.3100000000000005, 0.65000000000000002, 3.5899999999999999, 6.8300000000000001, 6.4699999999999998, 8.7799999999999994, 0.17999999999999999,
    5.0300000000000002, 8.4700000000000006, 3.3900000000000001, 6.9500000000000002, 1.77, 6.6399999999999997, 2.6899999999999999, 4.1900000000000004,
    1.3999999999999999, 1.6299999999999999, 4.1799999999999997, 5.3200000000000003, 3.2400000000000002, 6.7599999999999998, 0.029999999999999999, 8.1699999999999999,
    4.8799999999999999, 3.71, 1.1599999999999999, 5.0, 7.3600000000000003, 7.8799999999999999, 8.8100000000000005, 9.8900000000000006,
    4.9500000000000002, 7.1799999999999997, 9.1099999999999994, 0.51000000000000001, 6.3099999999999996, 5.0, 3.0699999999999998, 7.3399999999999999,
    6.54, 2.3500000000000001, 0.54000000000000004, 8.4399999999999995, 4.0700000000000003, 3.9500000000000002, 2.1899999999999999, 8.0500000000000007,
    8.1899999999999995, 4.2999999999999998, 3.6000000000000001, 6.7199999999999998, 4.4699999999999998, 8.4600000000000009, 8.6500000000000004, 9.2599999999999998,
    1.22, 6.0, 9.5299999999999994, 6.5999999999999996, 2.75, 0.17999999999999999, 5.6399999999999997, 4.2999999999999998,
    4.6699999999999999, 7.7800000000000002, 0.62, 9.5299999999999994, 9.9399999999999995, 2.4500000000000002, 5.3399999999999999, 8.7699999999999996,
    3.77, 0.40999999999999998, 9.0600000000000005, 7.5899999999999999, 1.24, 8.4299999999999997, 2.5899999999999999, 3.3599999999999999,
    3.5499999999999998, 6.0999999999999996, 6.6299999999999999, 0.35999999999999999, 5.5499999999999998, 9.9900000000000002, 8.8599999999999994, 8.5600000000000005,
    9.8499999999999996, 7.6399999999999997, 1.49, 8.4399999999999995, 6.9800000000000004, 6.1100000000000003, 6.6100000000000003, 7.1299999999999999,
    9.5399999999999991, 7.21, 2.4900000000000002, 7.5899999999999999, 9.4700000000000006, 4.9800000000000004, 7.1399999999999997, 7.7199999999999998,
    2.1699999999999999, 0.45000000000000001, 4.7800000000000002, 9.9199999999999999, 0.19, 8.9100000000000001, 9.3499999999999996, 3.0899999999999999,
    0.58999999999999997, 7.04, 9.7799999999999994, 7.1799999999999997, 8.4299999999999997, 6.7800000000000002, 5.0999999999999996, 6.3300000000000001,
    7.6200000000000001, 3.7999999999999998, 6.2699999999999996, 9.1199999999999992, 5.6100000000000003, 6.46, 6.0899999999999999, 7.0800000000000001,
    9.1999999999999993, 2.1600000000000001, 7.2999999999999998, 4.7199999999999998, 0.14999999999999999, 6.9299999999999997, 7.9400000000000004, 2.9300000000000002,
    2.0600000000000001, 6.3899999999999997, 1.3500000000000001, 6.3399999999999999, 6.8099999999999996, 2.4199999999999999, 6.6299999999999999, 6.1299999999999999,
    3.3599999999999999, 9.0, 8.6799999999999997, 8.8399999999999999, 4.9699999999999998, 4.54, 8.8599999999999994, 2.6099999999999999,
    6.0099999999999998, 1.76, 7.7599999999999998, 1.52, 4.4299999999999997, 3.75, 6.7000000000000002, 1.1399999999999999,
    4.6200000000000001, 9.1999999999999993, 5.3799999999999999, 3.0699999999999998, 5.6299999999999999, 1.4399999999999999, 0.64000000000000001, 4.1200000000000001,
    6.6699999999999999, 1.5800000000000001, 0.37, 1.28, 7.4900000000000002, 6.6200000000000001, 7.0899999999999999, 1.1399999999999999,
    3.7200000000000002, 6.46, 5.7199999999999998, 9.4000000000000004, 2.6899999999999999, 7.1799999999999997, 1.3100000000000001, 4.9299999999999997,
    1.24, 1.47, 8.9800000000000004, 6.5300000000000002, 7.3600000000000003, 9.3599999999999994, 2.9100000000000001, 7.7400000000000002,
    4.6600000000000001, 8.8200000000000003, 3.1800000000000002, 1.4199999999999999, 3.3999999999999999, 1.05, 4.8600000000000003, 4.7699999999999996,
    8.3699999999999992, 8.5800000000000001, 7.6299999999999999, 5.04, 5.9699999999999998, 6.4100000000000001, 9.3699999999999992, 6.0800000000000001,
    6.3899999999999997, 2.5499999999999998, 2.3100000000000001, 5.0300000000000002, 3.6099999999999999, 0.11, 9.8399999999999999, 4.1100000000000003,
    1.0800000000000001, 9.3000000000000007, 1.72, 7.5700000000000003, 7.0599999999999996, 0.91000000000000003, 1.5800000000000001, 3.73,
    4.3300000000000001, 3.0600000000000001, 0.38, 2.2599999999999998, 6.5099999999999998, 3.6600000000000001, 5.1100000000000003, 2.6499999999999999,
    8.3300000000000001, 1.22, 5.04, 4.79, 8.4100000000000001, 8.1899999999999995, 9.4299999999999997, 8.5700000000000003,
    0.57999999999999996, 8.1699999999999999, 4.9800000000000004, 3.4500000000000002, 0.34000000000000002, 9.3399999999999999, 3.3399999999999999, 8.9800000000000004,
    9.4199999999999999, 4.3099999999999996, 5.1600000000000001, 7.96, 9.6799999999999997, 7.6500000000000004, 4.2699999999999996, 5.5499999999999998,
    0.26000000000000001, 0.22, 2.8500000000000001, 8.7799999999999994, 8.4900000000000002, 1.99, 2.5699999999999998, 4.79,
    4.9000000000000004, 9.6999999999999993, 8.8000000000000007, 4.0700000000000003, 0.70999999999999996, 6.71, 5.3600000000000003, 8.5700000000000003,
    9.9000000000000004, 0.40999999999999998, 2.1899999999999999, 6.0700000000000003, 3.29, 5.6200000000000001, 5.46, 8.0999999999999996,
    6.9299999999999997, 7.6100000000000003, 2.4100000000000001, 9.3000000000000007, 3.8500000000000001, 8.1699999999999999, 1.96, 3.1099999999999999,
    0.68000000000000005, 3.6000000000000001, 9.5999999999999996, 0.14999999999999999, 6.3799999999999999, 9.25, 6.9500000000000002, 1.6699999999999999,
    1.6699999999999999, 7.2300000000000004, 1.8300000000000001, 7.5199999999999996, 8.3100000000000005, 0.67000000000000004, 4.4100000000000001, 3.3900000000000001,
    2.7799999999999998, 6.0199999999999996, 2.52, 7.4100000000000001, 8.9000000000000004, 2.1299999999999999, 6.1500000000000004, 4.96,
    0.41999999999999998, 8.3800000000000008, 3.4300000000000002, 6.1200000000000001, 8.8100000000000005, 2.0299999999999998, 5.6500000000000004, 2.98,
    5.79, 6.75, 8.6500000000000004, 6.2800000000000002, 0.44, 8.8399999999999999, 9.1899999999999995, 3.9500000000000002,
    8.5099999999999998, 3.9700000000000002, 1.8, 5.2699999999999996, 2.0800000000000001, 7.2800000000000002, 6.6100000000000003, 4.2300000000000004,
    1.46, 7.1299999999999999, 5.1200000000000001, 9.6099999999999994, 0.44, 6.0, 8.8699999999999992, 2.6299999999999999,
    4.25, 3.1699999999999999, 0.34000000000000002, 0.79000000000000004, 7.9199999999999999, 6.1299999999999999, 4.8799999999999999, 7.7400000000000002,
    8.3100000000000005, 4.2999999999999998, 0.02, 7.2000000000000002, 9.6400000000000006, 2.8999999999999999, 5.4400000000000004, 5.7699999999999996,
    7.5099999999999998, 4.2400000000000002, 6.2400000000000002, 0.46999999999999997, 3.0600000000000001, 0.050000000000000003, 1.3200000000000001, 3.77,
    0.66000000000000003, 7.8399999999999999, 9.7300000000000004, 4.5899999999999999, 1.5900000000000001, 5.6699999999999999, 4.1900000000000004, 4.7699999999999996,
    3.1600000000000001, 0.60999999999999999, 3.3700000000000001, 2.29, 0.78000000000000003, 6.9000000000000004, 0.97999999999999998, 9.4499999999999993,
    5.0899999999999999, 5.2699999999999996, 3.7599999999999998, 6.7599999999999998, 8.1400000000000006, 2.4100000000000001, 0.01, 9.8000000000000007,
    0.31, 2.9300000000000002, 1.9299999999999999, 4.2000000000000002, 4.2599999999999998, 9.9100000000000001, 0.88, 6.46,
    5.2999999999999998, 4.6200000000000001, 5.9500000000000002, 1.7, 7.6600000000000001, 0.25, 0.40999999999999998, 2.0699999999999998,
    9.0800000000000001, 9.8300000000000001, 5.3899999999999997, 3.6000000000000001, 1.3600000000000001, 0.34000000000000002, 3.6099999999999999, 7.5199999999999996,
    7.2599999999999998, 4.8099999999999996, 6.4400000000000004, 7.4000000000000004, 0.92000000000000004, 0.79000000000000004, 7.3099999999999996, 2.2799999999999998,
    4.25, 9.2799999999999994, 8.3000000000000007, 3.2999999999999998, 9.6899999999999995, 7.2000000000000002, 0.29999999999999999, 6.04,
    2.2000000000000002, 7.2599999999999998, 0.64000000000000001, 6.0899999999999999, 9.6699999999999999, 1.4399999999999999, 7.4100000000000001, 6.5499999999999998,
    3.6600000000000001, 8.3100000000000005, 8.0800000000000001, 4.5700000000000003, 9.0600000000000005, 4.9900000000000002, 6.04, 5.2199999999999998,
    9.9600000000000009, 0.54000000000000004, 1.5600000000000001, 9.7599999999999998, 5.54, 3.23, 1.9299999999999999, 9.7100000000000009,
    2.3900000000000001, 9.3800000000000008, 3.1499999999999999, 9.6799999999999997, 8.6099999999999994, 9.6999999999999993, 1.98, 9.0700000000000003,
    1.5600000000000001, 4.0300000000000002, 7.2599999999999998, 0.93000000000000005, 4.1900000000000004, 5.0800000000000001, 2.46, 0.56000000000000005,
    3.29, 3.5299999999999998, 4.6900000000000004, 0.94999999999999996, 5.8200000000000003, 6.9800000000000004, 8.6699999999999999, 3.6400000000000001,
    1.6499999999999999, 1.45, 7.71, 0.059999999999999998, 2.52, 6.21, 1.3, 5.0899999999999999,
    5.2699999999999996, 2.7599999999999998, 3.6099999999999999, 4.04, 7.2400000000000002, 2.1200000000000001, 1.8200000000000001, 9.0800000000000001,
    1.96, 0.85999999999999999, 2.3700000000000001, 6.2199999999999998, 4.6399999999999997, 6.3300000000000001, 4.5800000000000001, 3.6200000000000001,
    5.4800000000000004, 3.1499999999999999, 2.0800000000000001, 4.5800000000000001, 4.8799999999999999, 0.77000000000000002, 0.20000000000000001, 8.3599999999999994,
    8.9900000000000002, 9.9199999999999999, 2.8599999999999999, 8.0199999999999996, 7.5300000000000002, 4.0300000000000002, 7.0199999999999996, 6.8399999999999999,
    2.79, 4.5599999999999996, 6.6299999999999999, 1.73, 1.03, 2.6499999999999999, 5.8499999999999996, 2.3700000000000001,
    5.9800000000000004, 3.73, 2.1899999999999999, 7.6100000000000003, 9.7899999999999991, 1.51, 9.5800000000000001, 6.9000000000000004,
    2.79, 9.4900000000000002, 9.1600000000000001, 6.3399999999999999, 5.4299999999999997, 6.4400000000000004, 2.0499999999999998, 1.45,
    5.2999999999999998, 1.72, 3.46, 9.8100000000000005, 7.4199999999999999, 3.8399999999999999, 8.5700000000000003, 2.4500000000000002,
    9.8399999999999999, 1.3100000000000001, 0.28000000000000003, 5.9699999999999998, 6.8200000000000003, 4.6799999999999997, 5.96, 4.8499999999999996,
    4.0800000000000001, 2.6600000000000001, 5.9100000000000001, 0.63, 0.67000000000000004, 9.0899999999999999, 7.7400000000000002, 3.8300000000000001,
    5.04, 6.4000000000000004, 9.1500000000000004, 0.22, 2.23, 1.5800000000000001, 4.1399999999999997, 0.029999999999999999,
    8.2400000000000002, 3.7999999999999998, 4.8499999999999996, 2.5800000000000001, 4.9100000000000001, 5.9299999999999997, 7.1100000000000003, 7.0999999999999996,
    2.2200000000000002, 6.5300000000000002, 0.87, 0.87, 7.8499999999999996, 4.7400000000000002, 8.8599999999999994, 8.6400000000000006,
    0.22, 6.4900000000000002, 2.6699999999999999, 8.8800000000000008, 9.3000000000000007, 3.8399999999999999, 4.1299999999999999, 4.7300000000000004,
    0.64000000000000001, 0.78000000000000003, 9.6699999999999999, 5.5899999999999999, 0.38, 4.6799999999999997, 8.8100000000000005, 2.6600000000000001,
    7.5099999999999998, 6.8600000000000003, 1.8, 1.4199999999999999, 7.7999999999999998, 2.9700000000000002, 7.6799999999999997, 8.1300000000000008,
    7.2300000000000004, 1.9399999999999999, 0.93999999999999995, 6.0, 3.1000000000000001, 2.46, 4.3499999999999996, 7.2599999999999998,
    5.5899999999999999, 0.55000000000000004, 5.4000000000000004, 9.3699999999999992, 1.1599999999999999, 9.9399999999999995, 4.6100000000000003, 4.4699999999999998,
    4.5999999999999996, 5.7199999999999998, 7.8700000000000001, 4.7800000000000002, 2.9500000000000002, 7.5499999999999998, 4.6799999999999997, 5.9400000000000004,
    3.4300000000000002, 6.7699999999999996, 8.25, 4.5099999999999998, 4.7400000000000002, 9.4900000000000002, 4.2000000000000002, 7.6100000000000003,
    8.6600000000000001, 0.37, 8.5700000000000003, 5.0, 8.8200000000000003, 4.1699999999999999, 6.9500000000000002, 0.69999999999999996,
    5.4299999999999997, 1.75, 7.4699999999999998, 3.54, 7.5099999999999998, 3.2400000000000002, 0.14000000000000001, 4.0199999999999996,
    3.7000000000000002, 8.6699999999999999, 6.7199999999999998, 3.5800000000000001, 2.71, 5.0999999999999996, 3.3700000000000001, 6.1399999999999997,
    4.5499999999999998, 8.6500000000000004, 0.69999999999999996, 8.5199999999999996, 1.98, 2.6000000000000001, 4.8300000000000001, 7.9800000000000004,
    6.4100000000000001, 8.8100000000000005, 1.6799999999999999, 1.8400000000000001, 1.21, 8.5199999999999996, 9.4000000000000004, 4.1900000000000004,
    9.0, 1.3899999999999999, 6.7999999999999998, 9.9499999999999993, 4.9800000000000004, 6.7400000000000002, 8.0099999999999998, 0.25,
    8.2100000000000009, 5.3600000000000003, 4.3399999999999999, 4.9699999999999998, 9.1099999999999994, 4.0300000000000002, 9.6899999999999995, 4.3899999999999997,
    5.4299999999999997, 7.3200000000000003, 1.6599999999999999, 3.8399999999999999, 5.2400000000000002, 5.0, 4.04, 9.8399999999999999,
    8.4199999999999999, 2.6899999999999999, 8.6199999999999992, 1.6899999999999999, 7.3499999999999996, 1.2, 7.0199999999999996, 9.0700000000000003,
    4.1799999999999997, 0.98999999999999999, 7.3499999999999996, 2.5299999999999998, 6.4500000000000002, 0.5, 1.1000000000000001, 3.0,
    5.04, 9.0299999999999994, 9.5099999999999998, 9.8300000000000001, 7.8600000000000003, 5.5499999999999998, 9.4100000000000001, 8.8200000000000003,
    5.3200000000000003, 9.4600000000000009, 8.1699999999999999, 8.3699999999999992, 5.1100000000000003, 3.4100000000000001, 3.1499999999999999, 6.0800000000000001,
    6.1900000000000004, 7.0499999999999998, 2.0499999999999998, 7.2400000000000002, 6.2400000000000002, 4.9400000000000004, 8.8200000000000003, 9.6300000000000008,
    5.4900000000000002, 4.3700000000000001, 9.2799999999999994, 7.5300000000000002, 1.01, 3.6099999999999999, 3.8199999999999998, 4.25,
    8.9199999999999999, 4.8499999999999996, 4.8899999999999997, 2.98, 2.7799999999999998, 2.5499999999999998, 8.7100000000000009, 3.4700000000000002,
    3.7999999999999998, 6.0099999999999998, 4.4699999999999998, 8.4000000000000004, 6.7000000000000002, 8.1999999999999993, 2.5499999999999998, 3.0800000000000001,
    4.5800000000000001, 6.2699999999999996, 3.3900000000000001, 6.9100000000000001, 1.4099999999999999, 2.2799999999999998, 4.4199999999999999, 6.5999999999999996,
    8.3900000000000006, 7.1200000000000001, 6.6100000000000003, 3.8399999999999999, 9.8800000000000008, 5.1399999999999997, 9.25, 1.3500000000000001,
    5.8600000000000003, 0.040000000000000001, 3.3199999999999998, 9.0999999999999996, 8.2400000000000002, 8.0399999999999991, 5.8200000000000003, 0.66000000000000003,
    1.9399999999999999, 6.7000000000000002, 8.9399999999999995, 6.3899999999999997, 1.3600000000000001, 4.5499999999999998, 6.7599999999999998, 7.5199999999999996,
    2.9399999999999999, 0.059999999999999998, 3.02, 7.6600000000000001, 4.4000000000000004, 9.9700000000000006, 5.0599999999999996, 5.9400000000000004,
    2.5800000000000001, 4.6900000000000004, 5.1100000000000003, 2.1800000000000002, 1.76, 0.41999999999999998, 1.6899999999999999, 4.5199999999999996,
    7.29, 3.25, 3.29, 0.40999999999999998, 5.5599999999999996, 9.2899999999999991, 7.5999999999999996, 3.0099999999999998,
    5.0800000000000001, 4.7400000000000002, 2.3999999999999999, 8.4299999999999997, 2.4900000000000002, 0.64000000000000001, 7.2300000000000004, 6.2999999999999998,
    6.54, 2.5, 4.6299999999999999, 3.6499999999999999, 0.47999999999999998, 7.9299999999999997, 2.6299999999999999, 1.24,
    3.3500000000000001, 0.98999999999999999, 3.4199999999999999, 2.8599999999999999, 1.98, 0.40000000000000002, 6.8700000000000001, 8.8300000000000001,
    3.9199999999999999, 0.38, 6.0599999999999996, 6.0999999999999996, 7.5, 1.1599999999999999, 2.6899999999999999, 0.40999999999999998,
    8.2799999999999994, 5.6100000000000003, 7.9199999999999999, 7.5499999999999998, 7.8200000000000003, 5.3600000000000003, 8.3499999999999996, 7.1100000000000003,
    5.96, 9.6099999999999994, 2.1000000000000001, 0.5, 7.8399999999999999, 9.4800000000000004, 2.5299999999999998, 8.0099999999999998,
    2.71, 1.79, 6.4699999999999998, 5.71, 9.6099999999999994, 3.8599999999999999, 5.0999999999999996, 1.1799999999999999,
    4.4100000000000001, 8.7899999999999991, 0.16, 4.0899999999999999, 2.96, 2.02, 7.75, 8.9800000000000004,
    5.6900000000000004, 2.1400000000000001, 2.0699999999999998, 4.5300000000000002, 6.5800000000000001, 5.9199999999999999, 8.5, 9.1999999999999993,
    6.7400000000000002, 1.97, 3.2799999999999998, 5.7400000000000002, 6.8200000000000003, 5.9900000000000002, 4.2000000000000002, 0.55000000000000004,
    0.55000000000000004, 0.62, 3.3100000000000001, 1.6899999999999999, 9.9700000000000006, 6.3099999999999996, 2.29, 5.3499999999999996,
    7.5099999999999998, 8.5399999999999991, 7.9000000000000004, 5.6100000000000003, 6.8600000000000003, 7.4400000000000004, 4.5599999999999996, 1.28,
    2.5299999999999998, 6.79, 3.0899999999999999, 3.7400000000000002, 3.0499999999999998, 4.79, 0.93999999999999995, 5.9400000000000004,
    2.6299999999999999, 0.38, 7.3899999999999997, 7.3700000000000001, 7.4299999999999997, 5.6399999999999997, 7.5199999999999996, 4.5599999999999996,
    1.54, 9.3000000000000007, 9.9100000000000001, 2.6299999999999999, 1.5, 3.6499999999999999, 9.8100000000000005, 1.5800000000000001,
    4.75, 6.3200000000000003, 4.2699999999999996, 6.5300000000000002, 1.02, 9.1400000000000006, 3.1699999999999999, 0.66000000000000003,
    1.0700000000000001, 2.8399999999999999, 3.5099999999999998, 9.7599999999999998, 6.8200000000000003, 6.2000000000000002, 7.9500000000000002, 5.4100000000000001,
    2.9300000000000002, 6.3499999999999996, 1.3400000000000001, 5.7199999999999998, 1.54, 4.6500000000000004, 4.0099999999999998, 3.7599999999999998,
    4.3099999999999996, 1.72, 2.9700000000000002, 3.7200000000000002, 2.98, 5.46, 6.25, 1.21,
    6.6799999999999997, 6.9400000000000004, 9.9100000000000001, 2.0, 6.9900000000000002, 0.79000000000000004, 0.20000000000000001, 7.7999999999999998,
    1.71, 7.1299999999999999, 3.0499999999999998, 8.7300000000000004, 5.3099999999999996, 3.8999999999999999, 7.6500000000000004, 0.13,
    8.1099999999999994, 2.8399999999999999, 4.9100000000000001, 7.5800000000000001, 0.39000000000000001, 8.5399999999999991, 8.3000000000000007, 3.2200000000000002,
    7.4000000000000004, 6.0599999999999996, 1.8999999999999999, 2.8900000000000001, 0.29999999999999999, 9.5700000000000003, 2.4500000000000002, 3.6299999999999999,
    6.8600000000000003, 7.0300000000000002, 8.2300000000000004, 6.1200000000000001, 5.1100000000000003, 7.3399999999999999, 0.97999999999999998, 3.3700000000000001,
    5.8600000000000003, 0.54000000000000004, 2.1200000000000001, 8.75, 5.3200000000000003, 5.0, 3.5099999999999998, 3.5099999999999998,
    7.25, 6.7199999999999998, 6.25, 7.1600000000000001, 8.5199999999999996, 2.1299999999999999, 8.8100000000000005, 0.059999999999999998,
    0.01, 9.7100000000000009, 3.9399999999999999, 1.9099999999999999, 1.4099999999999999, 8.4800000000000004, 6.1500000000000004, 9.0399999999999991,
    5.9699999999999998, 6.75, 0.48999999999999999, 4.5599999999999996, 1.9299999999999999, 1.27, 0.92000000000000004, 8.3200000000000003,
    9.1799999999999997, 5.6699999999999999, 6.8799999999999999, 5.2400000000000002, 8.6199999999999992, 8.8900000000000006, 5.2800000000000002, 8.7200000000000006,
    7.2300000000000004, 1.52, 5.7800000000000002, 5.1399999999999997, 2.02, 8.6799999999999997, 5.6200000000000001, 9.4800000000000004,
    5.7199999999999998, 0.22, 1.1599999999999999, 5.9900000000000002, 4.2699999999999996, 7.9199999999999999, 3.0899999999999999, 9.6500000000000004,
    2.2599999999999998, 8.1199999999999992, 3.4199999999999999, 4.7400000000000002, 3.5499999999999998, 6.0700000000000003, 3.5699999999999998, 2.23,
    2.0099999999999998, 7.4800000000000004, 4.0700000000000003, 9.1500000000000004, 9.9700000000000006, 5.6600000000000001, 3.5, 4.1200000000000001,
    5.6399999999999997, 6.3700000000000001, 0.83999999999999997, 4.8300000000000001, 1.99, 2.1800000000000002, 9.2699999999999996, 3.6800000000000002,
    3.7999999999999998, 7.0099999999999998, 8.2200000000000006, 1.9199999999999999, 4.46, 9.0299999999999994, 8.8100000000000005, 0.92000000000000004,
    5.2000000000000002, 2.1400000000000001, 0.60999999999999999, 7.4800000000000004, 3.4900000000000002, 7.2999999999999998, 1.76, 9.3900000000000006,
    8.1999999999999993, 8.0600000000000005, 6.6799999999999997, 0.45000000000000001, 6.5300000000000002, 5.29, 0.11, 0.11,
    7.8700000000000001, 7.5300000000000002, 2.7599999999999998, 3.6299999999999999, 3.4900000000000002, 0.97999999999999998, 6.04, 1.6200000000000001,
    4.8300000000000001, 0.82999999999999996, 6.2400000000000002, 9.0700000000000003, 7.4199999999999999, 7.96, 8.8300000000000001, 5.8499999999999996,
    5.5, 1.8, 1.52, 3.0299999999999998, 0.71999999999999997, 0.46999999999999997, 3.1400000000000001, 4.54,
    4.2199999999999998, 5.5999999999999996, 1.53, 3.6899999999999999, 3.8700000000000001, 6.7800000000000002, 4.5499999999999998, 3.5699999999999998,
    3.5699999999999998, 8.4399999999999995, 4.2999999999999998, 8.5899999999999999, 5.5899999999999999, 7.2400000000000002, 3.3199999999999998, 9.6999999999999993,
    6.7699999999999996, 0.73999999999999999, 0.52000000000000002, 3.73, 5.0599999999999996, 0.22, 4.4299999999999997, 7.04,
    7.7400000000000002, 4.7400000000000002, 1.7, 6.0300000000000002, 7.6399999999999997, 7.6100000000000003, 2.5800000000000001, 1.3300000000000001,
    7.3399999999999999, 6.0899999999999999, 5.1600000000000001, 9.5399999999999991, 6.71, 5.6600000000000001, 7.0999999999999996, 8.6999999999999993,
    8.6999999999999993, 7.0199999999999996, 7.7300000000000004, 6.1299999999999999, 9.9700000000000006, 3.1899999999999999, 3.1000000000000001, 6.1100000000000003,
    2.0800000000000001, 4.0099999999999998, 9.0999999999999996, 3.5800000000000001, 7.0800000000000001, 2.04, 7.0999999999999996, 4.9000000000000004,
    0.93999999999999995, 6.1799999999999997, 2.6600000000000001, 5.9000000000000004, 7.4699999999999998, 6.0999999999999996, 1.6200000000000001, 1.4099999999999999,
    4.9000000000000004, 6.6100000000000003, 6.6200000000000001, 3.0699999999999998, 1.3, 8.6600000000000001, 0.46999999999999997, 7.3099999999999996,
    6.7000000000000002, 1.3500000000000001, 2.29, 9.25, 3.7400000000000002, 3.7200000000000002, 2.1200000000000001, 6.0800000000000001,
    8.2899999999999991, 9.5500000000000007, 3.9700000000000002, 7.8700000000000001, 4.6100000000000003, 7.2199999999999998, 7.2199999999999998, 4.75,
    7.6600000000000001, 2.1499999999999999, 2.0699999999999998, 2.7000000000000002, 6.3600000000000003, 7.8700000000000001, 8.3499999999999996, 6.4000000000000004,
    6.04, 1.0700000000000001, 3.9700000000000002, 8.8200000000000003, 1.45, 6.3600000000000003, 5.9299999999999997, 6.5099999999999998,
    5.5800000000000001, 9.8499999999999996, 4.5700000000000003, 9.6300000000000008, 5.9400000000000004, 4.6100000000000003, 4.0700000000000003, 1.0,
    1.51, 3.0099999999999998, 8.0600000000000005, 8.1099999999999994, 6.9699999999999998, 4.9800000000000004, 0.46999999999999997, 1.6899999999999999,
    3.96, 2.7000000000000002, 2.3999999999999999, 3.4700000000000002, 8.6099999999999994, 1.9099999999999999, 1.8799999999999999, 1.0600000000000001,
    3.0299999999999998, 1.46, 5.7999999999999998, 2.8199999999999998, 2.1699999999999999, 7.2199999999999998, 1.8, 8.75,
    7.6100000000000003, 7.2999999999999998, 6.6500000000000004, 7.0800000000000001, 8.2799999999999994, 5.9199999999999999, 2.4900000000000002, 0.66000000000000003,
    6.5199999999999996, 0.040000000000000001, 9.25, 4.71, 2.0699999999999998, 3.21, 0.48999999999999999, 9.0500000000000007,
    0.23000000000000001, 6.0800000000000001, 0.73999999999999999, 9.8300000000000001, 1.29, 9.5500000000000007, 0.73999999999999999, 3.8599999999999999,
    1.0800000000000001, 2.3799999999999999, 9.9399999999999995, 2.6200000000000001, 1.8899999999999999, 0.95999999999999996, 9.6799999999999997, 6.2699999999999996,
    4.3799999999999999, 5.0300000000000002, 3.8599999999999999, 6.0700000000000003, 7.0199999999999996, 2.73, 2.0800000000000001, 6.7199999999999998,
    7.0700000000000003, 4.1200000000000001, 5.8700000000000001, 7.0999999999999996, 6.6200000000000001, 1.3600000000000001, 7.1100000000000003, 4.6299999999999999,
    7.2599999999999998, 7.4000000000000004, 2.6200000000000001, 5.1200000000000001, 9.9100000000000001, 9.8300000000000001, 8.2100000000000009, 9.5199999999999996,
    3.96, 1.46, 8.2599999999999998, 9.5199999999999996, 8.7300000000000004, 4.5, 8.3800000000000008, 1.6200000000000001,
    1.97, 1.9199999999999999, 7.6600000000000001, 6.3799999999999999, 5.9900000000000002, 8.1699999999999999, 1.99, 3.9100000000000001,
    5.9900000000000002, 5.8200000000000003, 8.7899999999999991, 8.1199999999999992, 4.6100000000000003, 8.0500000000000007, 6.5800000000000001, 8.5700000000000003,
    2.1499999999999999, 9.1400000000000006, 9.6500000000000004, 7.6500000000000004, 7.9000000000000004, 0.73999999999999999, 5.1699999999999999, 8.1099999999999994,
    7.0099999999999998, 5.0499999999999998, 9.9399999999999995, 0.80000000000000004, 6.3700000000000001, 0.57999999999999996, 4.9299999999999997, 5.6600000000000001,
    9.6899999999999995, 2.02, 9.1500000000000004, 4.4299999999999997, 0.28000000000000003, 8.6999999999999993, 6.3799999999999999, 6.7400000000000002,
    7.79, 3.1400000000000001, 1.3500000000000001, 7.7400000000000002, 0.64000000000000001, 1.3, 3.5499999999999998, 7.6900000000000004,
    5.0599999999999996, 5.7800000000000002, 3.52, 6.79, 9.7100000000000009, 2.6000000000000001, 6.8399999999999999, 6.3399999999999999,
    9.6199999999999992, 6.4299999999999997, 5.1699999999999999, 4.4199999999999999, 1.1699999999999999, 7.0199999999999996, 9.6300000000000008, 6.4199999999999999,
    0.47999999999999998, 5.2400000000000002, 4.5199999999999996, 1.99, 5.1600000000000001, 6.9000000000000004, 5.5700000000000003, 1.04,
    4.9100000000000001, 5.46, 0.94999999999999996, 7.0, 9.4399999999999995, 2.1499999999999999, 4.5999999999999996, 2.98,
    1.1499999999999999, 0.97999999999999998, 8.0500000000000007, 9.0399999999999991, 1.46, 1.5700000000000001, 0.59999999999999998, 9.4700000000000006,
    6.71, 2.75, 6.6100000000000003, 6.0999999999999996, 5.5599999999999996, 3.9100000000000001, 3.9700000000000002, 4.3899999999999997,
    2.0, 9.7200000000000006, 6.1699999999999999, 1.03, 7.1600000000000001, 4.5499999999999998, 5.6900000000000004, 2.4900000000000002,
    3.6000000000000001, 9.0199999999999996, 5.3200000000000003, 0.13, 3.6800000000000002, 8.3499999999999996, 8.5299999999999994, 0.53000000000000003,
    0.69999999999999996, 3.6099999999999999, 6.8200000000000003, 4.25, 2.5699999999999998, 2.9500000000000002, 9.6500000000000004, 5.54,
    1.24, 7.2199999999999998, 8.4199999999999999, 4.8300000000000001, 1.04, 6.29, 9.7100000000000009, 4.3300000000000001,
    4.8799999999999999, 7.1500000000000004, 1.9399999999999999, 5.7199999999999998, 1.6899999999999999, 6.79, 4.9800000000000004, 9.1600000000000001,
    7.46, 6.8700000000000001, 1.1100000000000001, 0.75, 9.0700000000000003, 9.75, 1.0800000000000001, 0.80000000000000004,
    6.0599999999999996, 7.2800000000000002, 5.0, 5.0, 8.2599999999999998, 9.0700000000000003, 1.1000000000000001, 8.7100000000000009,
    9.8300000000000001, 4.9100000000000001, 0.54000000000000004, 2.98, 9.6400000000000006, 2.1499999999999999, 2.8900000000000001, 8.6400000000000006,
    7.8600000000000003, 7.1900000000000004, 9.3699999999999992, 7.5, 6.1299999999999999, 7.6299999999999999, 2.1499999999999999, 9.9800000000000004,
    3.3199999999999998, 4.4199999999999999, 4.2999999999999998, 7.79, 9.5800000000000001, 5.2199999999999998, 0.080000000000000002, 6.75,
    5.5099999999999998, 8.2799999999999994, 2.4199999999999999, 7.4000000000000004, 4.8600000000000003, 0.87, 6.7400000000000002, 4.8799999999999999,
    8.8399999999999999, 2.8199999999999998, 0.55000000000000004, 6.46, 4.2300000000000004, 7.6200000000000001, 7.3799999999999999, 3.8599999999999999,
    9.3000000000000007, 2.4900000000000002, 3.4100000000000001, 3.8500000000000001, 7.9699999999999998, 8.1600000000000001, 4.8300000000000001, 8.3100000000000005,
    8.5500000000000007, 9.3499999999999996, 9.3000000000000007, 7.3499999999999996, 4.5, 9.1699999999999999, 1.6899999999999999, 8.8699999999999992,
    2.1000000000000001, 7.9699999999999998, 8.9000000000000004, 7.3099999999999996, 8.7599999999999998, 8.8699999999999992, 1.4399999999999999, 9.7400000000000002,
    0.25, 9.5, 6.3600000000000003, 2.1299999999999999, 5.4400000000000004, 6.6200000000000001, 1.3200000000000001, 9.6500000000000004,
    0.78000000000000003, 2.6400000000000001, 2.73, 8.5299999999999994, 4.0499999999999998, 0.56000000000000005, 6.0199999999999996, 7.7999999999999998,
    8.7799999999999994, 4.9500000000000002, 7.54, 8.5800000000000001, 5.4800000000000004, 5.6900000000000004, 9.3800000000000008, 3.02,
    9.5299999999999994, 8.3000000000000007, 3.3799999999999999, 3.4399999999999999, 4.8600000000000003, 7.3300000000000001, 6.0499999999999998, 8.6099999999999994,
    4.96, 4.5999999999999996, 9.5800000000000001, 1.95, 7.3200000000000003, 6.54, 2.7799999999999998, 8.6899999999999995,
    0.38, 3.8399999999999999, 4.1600000000000001, 8.7400000000000002, 9.9800000000000004, 4.4900000000000002, 1.55, 6.8300000000000001,
    1.1899999999999999, 6.3099999999999996, 6.4199999999999999, 5.1699999999999999, 3.5899999999999999, 9.25, 4.1900000000000004, 7.1600000000000001,
    7.7000000000000002, 2.77, 4.9100000000000001, 7.1600000000000001, 0.89000000000000001, 3.6499999999999999, 0.92000000000000004, 6.8799999999999999,
    5.6200000000000001, 5.04, 3.0899999999999999, 7.5800000000000001, 3.7200000000000002, 9.2699999999999996, 2.3599999999999999, 5.8899999999999997,
    2.1099999999999999, 0.080000000000000002, 3.7200000000000002, 3.8100000000000001, 8.5600000000000005, 6.9299999999999997, 3.6600000000000001, 8.5,
    1.1899999999999999, 1.73, 6.0499999999999998, 8.1899999999999995, 4.3899999999999997, 3.7200000000000002, 8.5600000000000005, 3.5600000000000001,
    6.8300000000000001, 0.27000000000000002, 6.8099999999999996, 8.8300000000000001, 2.29, 5.6699999999999999, 0.68000000000000005, 1.47,
    1.46, 2.8700000000000001, 5.5, 3.75, 4.0, 4.1299999999999999, 5.8399999999999999, 7.1799999999999997,
    2.27, 2.4199999999999999, 9.3499999999999996, 0.46000000000000002, 0.77000000000000002, 2.23, 4.0499999999999998, 5.0300000000000002,
    9.1699999999999999, 4.2800000000000002, 3.6299999999999999, 1.97, 4.3799999999999999, 4.3399999999999999, 5.5599999999999996, 5.1100000000000003,
    2.2799999999999998, 5.3099999999999996, 4.1299999999999999, 1.21, 5.0899999999999999, 0.93000000000000005, 2.48, 5.75,
    4.8099999999999996, 8.4399999999999995, 1.3100000000000001, 5.5099999999999998, 9.4100000000000001, 8.8599999999999994, 3.8100000000000001, 0.65000000000000002,
    4.8300000000000001, 5.0999999999999996, 2.6899999999999999, 1.3899999999999999, 5.3899999999999997, 6.2400000000000002, 3.6699999999999999, 8.2899999999999991,
    8.8499999999999996, 4.0499999999999998, 4.2000000000000002, 1.3400000000000001, 2.1499999999999999, 2.98, 1.02, 8.1500000000000004,
    1.03, 6.0, 0.34000000000000002, 2.9900000000000002, 4.7300000000000004, 4.3499999999999996, 7.1200000000000001, 4.4400000000000004,
    2.1000000000000001, 3.1600000000000001, 7.0300000000000002, 1.76, 0.40000000000000002, 5.3099999999999996, 3.5600000000000001, 6.71,
    5.1299999999999999, 9.7799999999999994, 5.46, 6.6600000000000001, 0.91000000000000003, 6.9699999999999998, 7.4400000000000004, 2.6899999999999999,
    0.20999999999999999, 6.6900000000000004, 2.0, 7.4100000000000001, 5.29, 2.3700000000000001, 8.6400000000000006, 8.4800000000000004,
    6.3799999999999999, 9.4000000000000004, 0.54000000000000004, 9.0800000000000001, 4.6600000000000001, 4.9699999999999998, 6.4400000000000004, 9.5199999999999996,
    1.46, 7.4199999999999999, 2.52, 6.4000000000000004, 0.089999999999999997, 7.9699999999999998, 3.9900000000000002, 9.5800000000000001,
    4.4900000000000002, 4.0700000000000003, 1.4299999999999999, 1.8200000000000001, 7.7000000000000002, 3.0699999999999998, 9.0299999999999994, 2.0800000000000001,
    7.5300000000000002, 1.8200000000000001, 7.29, 7.6399999999999997, 7.1299999999999999, 2.7799999999999998, 6.2699999999999996, 3.1299999999999999,
    8.8000000000000007, 4.4199999999999999, 6.6799999999999997, 8.6600000000000001, 0.93000000000000005, 7.4199999999999999, 0.02, 4.9100000000000001,
    4.8399999999999999, 2.48, 0.42999999999999999, 8.6300000000000008, 1.1599999999999999, 6.6200000000000001, 5.9800000000000004, 8.4700000000000006,
    8.1400000000000006, 6.0300000000000002, 5.3700000000000001, 1.5900000000000001, 9.1099999999999994, 2.9700000000000002, 3.4500000000000002, 9.0800000000000001,
    6.9100000000000001, 2.8300000000000001, 2.0499999999999998, 7.5099999999999998, 6.9800000000000004, 3.1899999999999999, 6.1600000000000001, 7.8200000000000003,
    8.8200000000000003, 3.29, 4.3700000000000001, 8.6300000000000008, 7.6699999999999999, 0.28000000000000003, 0.84999999999999998, 4.3700000000000001,
    4.4199999999999999, 8.6799999999999997, 8.2899999999999991, 4.9500000000000002, 0.44, 8.75, 8.25, 4.8200000000000003,
    5.1100000000000003, 3.1299999999999999, 8.0999999999999996, 5.2800000000000002, 6.7800000000000002, 9.0899999999999999, 5.0800000000000001, 3.6499999999999999,
    7.3200000000000003, 9.4600000000000009, 1.02, 2.4199999999999999, 3.5800000000000001, 8.6199999999999992, 3.2999999999999998, 8.1500000000000004,
    2.1099999999999999, 5.3600000000000003, 1.1499999999999999, 6.75, 3.4399999999999999, 1.0700000000000001, 1.6699999999999999, 6.6399999999999997,
    1.23, 8.0800000000000001, 4.0499999999999998, 8.4199999999999999, 9.9399999999999995, 2.4100000000000001, 2.8599999999999999, 0.91000000000000003,
    0.48999999999999999, 2.1800000000000002, 0.34999999999999998, 7.3600000000000003, 8.4100000000000001, 5.0599999999999996, 4.0599999999999996, 6.3499999999999996,
    6.1799999999999997, 5.4800000000000004, 5.1699999999999999, 2.1899999999999999, 3.1000000000000001, 6.6799999999999997, 2.5, 2.27,
    7.0, 0.59999999999999998, 3.1499999999999999, 7.8399999999999999, 9.0600000000000005, 6.6299999999999999, 2.7999999999999998, 0.88,
    8.3900000000000006, 5.9900000000000002, 9.4399999999999995, 4.3200000000000003, 3.0899999999999999, 7.4900000000000002, 4.71, 5.3200000000000003,
    9.4299999999999997, 6.5599999999999996, 7.5099999999999998, 6.0800000000000001, 5.8099999999999996, 8.1099999999999994, 5.8600000000000003, 3.1699999999999999,
    2.4399999999999999, 6.0499999999999998, 1.03, 4.46, 2.0699999999999998, 8.4700000000000006, 8.9399999999999995, 3.7000000000000002,
    1.5700000000000001, 5.3200000000000003, 9.5500000000000007, 5.7199999999999998, 5.6200000000000001, 7.71, 6.9400000000000004, 7.3700000000000001,
    2.1299999999999999, 3.75, 5.2800000000000002, 6.3300000000000001, 1.21, 0.94999999999999996, 6.1100000000000003, 2.3700000000000001,
    6.6299999999999999, 7.1699999999999999, 4.1600000000000001, 3.5, 6.1100000000000003, 5.1500000000000004, 6.9800000000000004, 9.75,
    9.1600000000000001, 2.6800000000000002, 1.53, 9.5500000000000007, 9.3699999999999992, 2.8700000000000001, 6.0199999999999996, 5.0899999999999999,
    9.9499999999999993, 8.8599999999999994, 3.8900000000000001, 4.9199999999999999, 4.3600000000000003, 8.0899999999999999, 7.7800000000000002, 0.42999999999999999,
    0.34000000000000002, 4.1699999999999999, 7.9000000000000004, 4.0899999999999999, 8.4700000000000006, 0.82999999999999996, 0.050000000000000003, 5.1399999999999997,
    6.21, 5.8099999999999996, 8.6500000000000004, 1.6699999999999999, 1.21, 7.3799999999999999, 4.0800000000000001, 6.6100000000000003,
    2.7799999999999998, 8.4199999999999999, 3.5099999999999998, 5.7999999999999998, 2.9500000000000002, 7.8399999999999999, 0.56000000000000005, 6.8300000000000001,
    7.0199999999999996, 7.2800000000000002, 6.2800000000000002, 8.3000000000000007, 0.41999999999999998, 1.1599999999999999, 6.7999999999999998, 4.3499999999999996,
    2.02, 1.3500000000000001, 8.7200000000000006, 0.14999999999999999, 1.99, 4.5999999999999996, 4.9400000000000004, 6.1200000000000001,
    4.1900000000000004, 2.5499999999999998, 7.5700000000000003, 2.8300000000000001, 8.1999999999999993, 7.2400000000000002, 4.3700000000000001, 0.68000000000000005,
    7.1799999999999997, 2.0299999999999998, 1.6100000000000001, 3.0, 3.4900000000000002, 8.5800000000000001, 7.46, 9.6099999999999994,
    5.7000000000000002, 9.3000000000000007, 2.71, 0.37, 8.5, 0.88, 6.2300000000000004, 8.0800000000000001,
    0.14999999999999999, 8.1500000000000004, 6.5499999999999998, 3.4399999999999999, 9.0800000000000001, 8.8300000000000001, 8.9800000000000004, 4.1299999999999999,
    9.0299999999999994, 3.4399999999999999, 3.7799999999999998, 5.6299999999999999, 8.2300000000000004, 0.59999999999999998, 2.04, 4.4699999999999998,
    8.6400000000000006, 6.7599999999999998, 0.01, 0.78000000000000003, 1.1200000000000001, 9.8100000000000005, 4.4800000000000004, 5.1100000000000003,
    2.75, 9.3100000000000005, 5.0899999999999999, 0.59999999999999998, 0.81000000000000005, 9.0600000000000005, 6.0499999999999998, 0.60999999999999999,
    6.1200000000000001, 7.5800000000000001, 7.0599999999999996, 6.3799999999999999, 5.5499999999999998, 0.28000000000000003, 3.6000000000000001, 3.4100000000000001,
    5.6500000000000004, 9.9000000000000004, 3.6200000000000001, 4.5999999999999996, 1.0900000000000001, 7.9699999999999998, 8.5, 0.85999999999999999,
    1.25, 8.1600000000000001, 0.87, 9.6500000000000004, 0.11, 7.8499999999999996, 2.0299999999999998, 6.8799999999999999,
    7.04, 3.7200000000000002, 0.44, 7.5199999999999996, 6.1799999999999997, 7.5700000000000003, 9.4900000000000002, 6.1200000000000001,
    6.1299999999999999, 8.1199999999999992, 4.6699999999999999, 4.0599999999999996, 5.8499999999999996, 2.7200000000000002, 3.3700000000000001, 7.8399999999999999,
    4.2300000000000004, 8.7400000000000002, 5.6100000000000003, 6.8799999999999999, 0.38, 0.83999999999999997, 3.6600000000000001, 9.2799999999999994,
    2.5, 4.7699999999999996, 2.46, 4.2400000000000002, 3.1899999999999999, 8.2200000000000006, 4.46, 1.3400000000000001,
    8.0, 9.4299999999999997, 7.3600000000000003, 1.23, 4.6399999999999997, 1.3799999999999999, 3.48, 7.3700000000000001,
    7.6100000000000003, 8.6400000000000006, 8.6600000000000001, 6.5199999999999996, 0.67000000000000004, 9.3800000000000008, 3.9399999999999999, 2.6600000000000001,
    7.3399999999999999, 9.3300000000000001, 6.7300000000000004, 8.2400000000000002, 6.4900000000000002, 1.98, 0.83999999999999997, 8.8800000000000008,
    5.1900000000000004, 6.5999999999999996, 9.6799999999999997, 1.49, 8.3900000000000006, 5.5599999999999996, 5.7800000000000002, 8.6500000000000004,
    2.6000000000000001, 7.0899999999999999, 5.4400000000000004, 0.48999999999999999, 2.23, 7.6299999999999999, 9.4600000000000009, 4.7199999999999998,
    8.6999999999999993, 4.9199999999999999, 9.2699999999999996, 9.1999999999999993, 7.0300000000000002, 7.3799999999999999, 9.3699999999999992, 6.1600000000000001,
    7.5199999999999996, 4.0800000000000001, 2.2599999999999998, 9.2699999999999996, 4.2400000000000002, 3.77, 0.17000000000000001, 4.3399999999999999,
    4.1299999999999999, 8.6300000000000008, 6.6699999999999999, 1.29, 0.28999999999999998, 4.8300000000000001, 6.6399999999999997, 4.0499999999999998,
    5.79, 6.3200000000000003, 5.3300000000000001, 0.88, 8.5600000000000005, 5.96, 5.1900000000000004, 0.33000000000000002,
    4.1600000000000001, 7.7699999999999996, 8.2799999999999994, 1.3100000000000001, 3.1600000000000001, 8.7200000000000006, 7.4800000000000004, 5.3700000000000001,
    1.9099999999999999, 9.0999999999999996, 1.1699999999999999, 3.2999999999999998, 7.4100000000000001, 3.79, 3.0099999999999998, 2.1600000000000001,
    5.0499999999999998, 9.6799999999999997, 3.0600000000000001, 2.3500000000000001, 1.6399999999999999, 6.6200000000000001, 8.9600000000000009, 2.2599999999999998,
    2.1200000000000001, 7.0599999999999996, 7.1900000000000004, 0.75, 3.5099999999999998, 6.5, 8.7699999999999996, 8.8900000000000006,
    7.9199999999999999, 1.6799999999999999, 4.9400000000000004, 8.4700000000000006, 2.21, 1.6200000000000001, 3.75, 2.3799999999999999,
    1.8899999999999999, 3.5299999999999998, 1.24, 9.0299999999999994, 4.2400000000000002, 4.3600000000000003, 4.4299999999999997, 8.0700000000000003,
    8.1300000000000008, 2.02, 5.0999999999999996, 3.3300000000000001, 2.5299999999999998, 4.0599999999999996, 0.20000000000000001, 1.23,
    5.2800000000000002, 8.1999999999999993, 0.080000000000000002, 4.5999999999999996, 8.6199999999999992, 5.04, 4.1900000000000004, 0.14000000000000001,
    6.0800000000000001, 3.3399999999999999, 9.8200000000000003, 3.7799999999999998, 8.8000000000000007, 6.2599999999999998, 4.2800000000000002, 2.0800000000000001,
    2.6499999999999999, 9.4000000000000004, 6.8700000000000001, 4.0800000000000001, 5.8899999999999997, 0.75, 1.46, 0.63,
    9.9399999999999995, 2.8700000000000001, 7.3099999999999996, 7.4000000000000004, 1.1499999999999999, 5.0899999999999999, 1.8899999999999999, 5.7300000000000004,
    7.9699999999999998, 3.4900000000000002, 6.8099999999999996, 6.6200000000000001, 5.8200000000000003, 8.4100000000000001, 1.1499999999999999, 3.3199999999999998,
    3.1600000000000001, 0.88, 7.3799999999999999, 9.6600000000000001, 6.8700000000000001, 1.0800000000000001, 2.7200000000000002, 7.2800000000000002,
    1.2, 8.1799999999999997, 7.2000000000000002, 9.2599999999999998, 4.21, 2.5699999999999998, 1.5800000000000001, 1.55,
    4.9800000000000004, 6.2800000000000002, 2.25, 7.8799999999999999, 3.4700000000000002, 0.93000000000000005, 5.2199999999999998, 7.3799999999999999,
    5.7699999999999996, 4.8200000000000003, 6.7699999999999996, 2.3300000000000001, 7.5999999999999996, 8.6099999999999994, 1.8200000000000001, 9.9900000000000002,
    0.27000000000000002, 7.5999999999999996, 2.71, 3.71, 9.0099999999999998, 8.2799999999999994, 8.2799999999999994, 3.7200000000000002,
    0.96999999999999997, 5.7599999999999998, 3.2000000000000002, 9.5899999999999999, 5.6200000000000001, 3.4300000000000002, 9.0199999999999996, 0.34999999999999998,
    1.9299999999999999, 2.0299999999999998, 3.1600000000000001, 3.27, 9.0299999999999994, 0.56999999999999995, 0.93000000000000005, 4.8600000000000003,
    6.7699999999999996, 4.4299999999999997, 3.2000000000000002, 1.6899999999999999, 2.1400000000000001, 0.20999999999999999, 3.6499999999999999, 8.9600000000000009,
    5.7800000000000002, 7.9100000000000001, 8.5399999999999991, 2.2999999999999998, 5.29, 1.9299999999999999, 9.3499999999999996, 4.9800000000000004,
    7.3099999999999996, 4.5800000000000001, 9.9199999999999999, 3.73, 4.8499999999999996, 6.04, 5.8399999999999999, 8.5199999999999996,
    9.7400000000000002, 8.2100000000000009, 8.5299999999999994, 1.96, 5.5099999999999998, 0.66000000000000003, 2.0800000000000001, 6.3099999999999996,
    2.75, 9.4800000000000004, 2.0099999999999998, 5.0899999999999999, 1.3300000000000001, 3.7000000000000002, 9.4900000000000002, 5.5999999999999996,
    7.2699999999999996, 8.5999999999999996, 5.6900000000000004, 9.1699999999999999, 3.3799999999999999, 7.04, 1.4099999999999999, 6.7800000000000002,
    0.35999999999999999, 9.8000000000000007, 3.46, 2.3399999999999999, 4.8899999999999997, 3.3100000000000001, 0.20999999999999999, 8.1899999999999995,
    5.0499999999999998, 5.0099999999999998, 7.4299999999999997, 0.22, 7.0700000000000003, 1.3200000000000001, 5.21, 5.5599999999999996,
    8.0299999999999994, 6.9500000000000002, 5.9299999999999997, 1.3400000000000001, 0.87, 6.1200000000000001, 5.3899999999999997, 8.2899999999999991,
    7.8399999999999999, 5.1299999999999999, 3.2799999999999998, 9.1999999999999993, 1.8799999999999999, 5.2699999999999996, 8.0999999999999996, 9.9000000000000004,
    0.029999999999999999, 5.5099999999999998, 1.8899999999999999, 4.4199999999999999, 9.3000000000000007, 0.48999999999999999, 6.3399999999999999, 0.48999999999999999,
    4.6500000000000004, 9.2899999999999991, 0.95999999999999996, 1.3300000000000001, 9.6799999999999997, 0.93000000000000005, 8.6799999999999997, 4.7699999999999996,
    8.8800000000000008, 1.28, 0.60999999999999999, 7.1799999999999997, 9.1999999999999993, 0.34999999999999998, 1.0600000000000001, 5.2400000000000002,
    0.71999999999999997, 0.40000000000000002, 4.6299999999999999, 3.1899999999999999, 5.6500000000000004, 0.22, 1.1699999999999999, 2.7000000000000002,
    3.0699999999999998, 7.9800000000000004, 6.0099999999999998, 1.3600000000000001, 8.1699999999999999, 9.0999999999999996, 8.6300000000000008, 0.82999999999999996,
    6.1699999999999999, 3.1099999999999999, 7.9100000000000001, 9.7200000000000006, 1.3300000000000001, 6.3200000000000003, 6.8899999999999997, 8.0800000000000001,
    8.9100000000000001, 3.6699999999999999, 8.4600000000000009, 8.6799999999999997, 5.4000000000000004, 6.0999999999999996, 9.4600000000000009, 7.9000000000000004,
    2.8100000000000001, 2.6099999999999999, 0.48999999999999999, 5.7199999999999998, 3.98, 5.1900000000000004, 7.2300000000000004, 6.9699999999999998,
    2.5699999999999998, 4.7300000000000004, 7.2800000000000002, 9.8900000000000006, 0.88, 0.68000000000000005, 6.5800000000000001, 1.22,
    4.4400000000000004, 3.98, 1.3899999999999999, 0.57999999999999996, 5.5999999999999996, 9.8699999999999992, 4.9299999999999997, 4.3700000000000001,
    5.4299999999999997, 9.4800000000000004, 1.8, 6.8700000000000001, 6.2199999999999998, 8.2899999999999991, 9.2599999999999998, 0.5,
    1.26, 9.1199999999999992, 3.1800000000000002, 5.71, 2.1200000000000001, 6.2699999999999996, 8.9399999999999995, 4.75,
    8.0199999999999996, 0.95999999999999996, 9.6999999999999993, 8.2799999999999994, 6.8399999999999999, 6.2599999999999998, 8.1300000000000008, 4.1600000000000001,
    2.77, 0.76000000000000001, 8.3900000000000006, 3.8799999999999999, 4.6399999999999997, 0.85999999999999999, 0.12, 1.6799999999999999,
    6.7300000000000004, 8.7699999999999996, 7.9000000000000004, 3.9399999999999999, 8.6300000000000008, 2.2400000000000002, 7.7599999999999998, 0.40999999999999998,
    6.2999999999999998, 4.6200000000000001, 3.6899999999999999, 7.9299999999999997, 1.26, 5.5800000000000001, 2.9399999999999999, 9.0899999999999999,
    7.1900000000000004, 9.9499999999999993, 6.5499999999999998, 4.0199999999999996, 9.8800000000000008, 7.6299999999999999, 5.5599999999999996, 8.1199999999999992,
    5.96, 5.9699999999999998, 5.7800000000000002, 1.3200000000000001, 0.17000000000000001, 6.0099999999999998, 5.8099999999999996, 1.8600000000000001,
    2.0, 5.1399999999999997, 7.2599999999999998, 0.91000000000000003, 6.4900000000000002, 0.29999999999999999, 1.8, 0.19,
    9.4399999999999995, 5.1200000000000001, 7.8399999999999999, 4.2699999999999996, 3.9700000000000002, 2.29, 8.7599999999999998, 8.0199999999999996,
    0.96999999999999997, 9.1600000000000001, 4.3200000000000003, 6.7699999999999996, 1.96, 6.4500000000000002, 1.27, 1.54,
    5.21, 4.0800000000000001, 3.52, 4.8700000000000001, 1.6699999999999999, 2.7400000000000002, 6.8099999999999996, 1.0800000000000001,
    3.5800000000000001, 9.4100000000000001, 9.9399999999999995, 3.46, 8.6600000000000001, 1.23, 0.35999999999999999, 9.3599999999999994,
    7.9199999999999999, 2.9399999999999999, 9.0199999999999996, 4.4000000000000004, 9.5199999999999996, 3.6099999999999999, 0.79000000000000004, 9.1099999999999994,
    8.2799999999999994, 0.55000000000000004, 3.4500000000000002, 7.0499999999999998, 9.0299999999999994, 0.16, 0.23999999999999999, 0.089999999999999997,
    5.7400000000000002, 4.8099999999999996, 0.17999999999999999, 8.3399999999999999, 5.7599999999999998, 8.2100000000000009, 7.4100000000000001, 0.16,
    5.0899999999999999, 6.8799999999999999, 5.7199999999999998, 0.46000000000000002, 0.83999999999999997, 0.96999999999999997, 5.1500000000000004, 3.0600000000000001,
    4.6500000000000004, 3.5, 1.3300000000000001, 8.4700000000000006, 7.6299999999999999, 3.02, 8.7200000000000006, 0.58999999999999997,
    0.48999999999999999, 2.5, 8.9000000000000004, 8.8599999999999994, 5.0999999999999996, 6.21, 1.4099999999999999, 1.73,
    3.75, 1.55, 5.5499999999999998, 5.8499999999999996, 3.6699999999999999, 8.8200000000000003, 9.5299999999999994, 8.4000000000000004,
    9.5700000000000003, 0.96999999999999997, 0.11, 7.54, 4.4299999999999997, 2.3999999999999999, 4.0099999999999998, 4.0999999999999996,
    7.0800000000000001, 1.03, 0.65000000000000002, 8.0199999999999996, 9.2400000000000002, 9.9199999999999999, 3.3399999999999999, 5.4500000000000002,
    2.8599999999999999, 9.1400000000000006, 3.6299999999999999, 3.73, 8.9800000000000004, 1.1699999999999999, 2.0600000000000001, 3.9399999999999999,
    2.0600000000000001, 7.0599999999999996, 1.8700000000000001, 6.1200000000000001, 1.45, 6.7300000000000004, 2.3500000000000001, 5.3099999999999996,
    8.3599999999999994, 0.91000000000000003, 1.6699999999999999, 8.5800000000000001, 3.2599999999999998, 2.2000000000000002, 7.04, 6.9000000000000004,
    9.3499999999999996, 8.4199999999999999, 0.68000000000000005, 6.5, 9.6400000000000006, 3.0099999999999998, 9.8599999999999994, 6.5700000000000003,
    6.0, 4.3700000000000001, 3.71, 4.04, 4.9000000000000004, 6.71, 7.5, 0.10000000000000001,
    2.8300000000000001, 2.3799999999999999, 7.5599999999999996, 6.8399999999999999, 2.5800000000000001, 3.8700000000000001, 4.2199999999999998, 6.9500000000000002,
    4.0, 7.3399999999999999, 4.8300000000000001, 8.3000000000000007, 2.4700000000000002, 3.8700000000000001, 6.71, 3.27,
    8.7799999999999994, 5.29, 6.29, 7.2199999999999998, 1.55, 8.4800000000000004, 4.6299999999999999, 3.29,
    0.57999999999999996, 8.9499999999999993, 6.8099999999999996, 5.2300000000000004, 8.6500000000000004, 1.8700000000000001, 2.6200000000000001, 4.3200000000000003,
    0.22, 9.0199999999999996, 6.4100000000000001, 0.54000000000000004, 3.1000000000000001, 8.6199999999999992, 3.6699999999999999, 6.75,
    0.12, 7.4299999999999997, 8.0500000000000007, 2.0099999999999998, 3.9300000000000002, 8.8699999999999992, 0.38, 4.5300000000000002,
    1.03, 8.6300000000000008, 9.1600000000000001, 3.9399999999999999, 5.1299999999999999, 5.3899999999999997, 9.7100000000000009, 4.1799999999999997,
    6.1299999999999999, 3.1499999999999999, 3.5499999999999998, 9.0800000000000001, 0.22, 8.8300000000000001, 2.4399999999999999, 8.9499999999999993,
    7.79, 1.1000000000000001, 0.19, 1.5600000000000001, 6.7199999999999998, 6.4800000000000004, 8.2899999999999991, 5.5,
    6.0099999999999998, 9.6099999999999994, 8.8499999999999996, 1.6200000000000001, 8.5700000000000003, 1.8799999999999999, 7.6399999999999997, 8.8699999999999992,
    7.6900000000000004, 2.3500000000000001, 8.3100000000000005, 8.2599999999999998, 6.9699999999999998, 1.1200000000000001, 5.1399999999999997, 5.8799999999999999,
    8.3300000000000001, 0.70999999999999996, 6.5700000000000003, 4.79, 6.9699999999999998, 9.4800000000000004, 5.8200000000000003, 4.1100000000000003,
    2.5899999999999999, 0.68999999999999995, 4.0099999999999998, 3.0699999999999998, 0.70999999999999996, 3.4100000000000001, 9.0700000000000003, 0.90000000000000002,
    5.7800000000000002, 8.1899999999999995, 5.2599999999999998, 2.27, 8.5299999999999994, 1.01, 4.7300000000000004, 9.3000000000000007,
    5.8899999999999997, 4.2300000000000004, 3.2799999999999998, 8.1199999999999992, 1.3, 4.1900000000000004, 0.25, 4.3600000000000003,
    8.6899999999999995, 6.4100000000000001, 3.2000000000000002, 9.7599999999999998, 2.8999999999999999, 0.42999999999999999, 9.1500000000000004, 5.5,
    1.6799999999999999, 8.6600000000000001, 1.54, 4.0, 2.5800000000000001, 9.0899999999999999, 1.8899999999999999, 4.3200000000000003,
    9.1699999999999999, 9.3300000000000001, 7.0999999999999996, 9.4199999999999999, 0.46999999999999997, 0.53000000000000003, 4.54, 4.7300000000000004,
    0.92000000000000004, 3.5600000000000001, 7.7199999999999998, 2.8900000000000001, 4.8200000000000003, 4.6799999999999997, 3.2599999999999998, 2.6400000000000001,
    6.5499999999999998, 6.0800000000000001, 4.5599999999999996, 8.7200000000000006, 5.5300000000000002, 6.3700000000000001, 6.8700000000000001, 5.1200000000000001,
    7.2199999999999998, 2.48, 0.90000000000000002, 7.46, 4.0199999999999996, 7.3399999999999999, 9.3000000000000007, 0.67000000000000004,
    6.0700000000000003, 2.4700000000000002, 1.4199999999999999, 4.0199999999999996, 6.5300000000000002, 1.1699999999999999, 3.1699999999999999, 5.7000000000000002,
    1.73, 7.4199999999999999, 8.9700000000000006, 3.2599999999999998, 0.16, 8.9000000000000004, 2.3599999999999999, 8.2300000000000004,
    5.7999999999999998, 5.7400000000000002, 7.8799999999999999, 7.5499999999999998, 5.6500000000000004, 5.04, 0.51000000000000001, 8.25,
    2.1600000000000001, 3.6600000000000001, 2.21, 5.7400000000000002, 9.9800000000000004, 1.74, 2.6000000000000001, 6.9199999999999999,
    6.3300000000000001, 4.7199999999999998, 2.6200000000000001, 1.5, 0.38, 2.0, 2.79, 6.0099999999999998,
    3.1200000000000001, 0.69999999999999996, 1.6299999999999999, 7.9900000000000002, 3.29, 1.04, 1.6399999999999999, 3.5099999999999998,
    6.9900000000000002, 6.6200000000000001, 8.5600000000000005, 7.6900000000000004, 3.8100000000000001, 1.29, 0.38, 1.21,
    1.3, 9.7300000000000004, 4.2599999999999998, 1.1000000000000001, 9.6699999999999999, 7.21, 7.4500000000000002, 5.8600000000000003,
    3.5499999999999998, 1.3400000000000001, 1.22, 0.48999999999999999, 3.2400000000000002, 8.0999999999999996, 5.3700000000000001, 2.6200000000000001,
    9.1300000000000008, 2.2400000000000002, 3.3799999999999999, 4.46, 6.7800000000000002, 2.98, 1.9399999999999999, 3.9199999999999999,
    0.089999999999999997, 2.6899999999999999, 4.2400000000000002, 7.0300000000000002, 3.3599999999999999, 3.9100000000000001, 1.9099999999999999, 5.6100000000000003,
    1.3300000000000001, 9.0899999999999999, 0.22, 7.5999999999999996, 0.32000000000000001, 1.7, 6.6100000000000003, 3.4500000000000002,
    4.2800000000000002, 0.94999999999999996, 3.8900000000000001, 7.8399999999999999, 8.5, 9.6300000000000008, 3.29, 8.8900000000000006,
    9.4600000000000009, 9.1300000000000008, 6.5599999999999996, 6.5800000000000001, 3.2400000000000002, 2.4500000000000002, 9.5199999999999996, 1.5600000000000001,
    4.6299999999999999, 9.8599999999999994, 6.0099999999999998, 5.0, 1.5800000000000001, 5.6900000000000004, 2.7599999999999998, 8.6099999999999994,
    8.4499999999999993, 1.45, 1.3400000000000001, 5.9800000000000004, 5.9299999999999997, 6.9500000000000002, 8.2799999999999994, 1.8899999999999999,
    3.1099999999999999, 2.3599999999999999, 3.3700000000000001, 8.9299999999999997, 3.2599999999999998, 0.48999999999999999, 0.080000000000000002, 9.7200000000000006,
    3.27, 0.87, 1.1699999999999999, 1.05, 2.4300000000000002, 0.080000000000000002, 4.2800000000000002, 5.8600000000000003,
    0.69999999999999996, 8.6400000000000006, 9.9299999999999997, 2.54, 8.1500000000000004, 5.5099999999999998, 7.9400000000000004, 2.1899999999999999,
    3.3999999999999999, 3.0899999999999999, 2.6699999999999999, 1.8, 9.8000000000000007, 3.6099999999999999, 1.6599999999999999, 4.7699999999999996,
    9.5800000000000001, 8.0099999999999998, 7.96, 5.9400000000000004, 1.3700000000000001, 8.8100000000000005, 8.4299999999999997, 1.9299999999999999,
    4.8099999999999996, 7.29, 3.1800000000000002, 1.75, 0.87, 7.9100000000000001, 4.4900000000000002, 7.9900000000000002,
    8.0299999999999994, 6.8200000000000003, 7.2400000000000002, 1.6499999999999999, 5.0199999999999996, 0.80000000000000004, 6.4800000000000004, 0.58999999999999997,
    1.3500000000000001, 2.9900000000000002, 6.1200000000000001, 6.6799999999999997, 3.2999999999999998, 3.0499999999999998, 9.1400000000000006, 6.9299999999999997,
    4.3700000000000001, 9.6099999999999994, 8.9399999999999995, 1.1599999999999999, 5.1500000000000004, 6.7699999999999996, 2.5699999999999998, 9.8300000000000001,
    0.58999999999999997, 6.5700000000000003, 6.8399999999999999, 2.2799999999999998, 3.7200000000000002, 4.7400000000000002, 7.0800000000000001, 2.4199999999999999,
    0.089999999999999997, 4.0700000000000003, 2.3399999999999999, 4.6299999999999999, 1.54, 9.5899999999999999, 6.7000000000000002, 1.6899999999999999,
    8.0, 4.1500000000000004, 3.96, 3.1200000000000001, 2.6800000000000002, 7.1600000000000001, 9.4100000000000001, 8.3399999999999999,
    0.11, 2.2400000000000002, 7.71, 8.9499999999999993, 1.03, 3.0800000000000001, 8.1199999999999992, 3.0899999999999999,
    9.7200000000000006, 3.79, 9.6999999999999993, 7.8799999999999999, 7.0800000000000001, 7.8600000000000003, 9.5, 6.7000000000000002,
    5.9299999999999997, 7.4699999999999998, 5.3600000000000003, 0.050000000000000003, 6.2300000000000004, 3.3199999999999998, 6.1799999999999997, 6.0999999999999996,
    3.1499999999999999, 4.7699999999999996, 9.5500000000000007, 5.0999999999999996, 1.9399999999999999, 6.96, 6.6399999999999997, 0.059999999999999998,
    6.3600000000000003, 6.2699999999999996, 5.4699999999999998, 6.7199999999999998, 9.9499999999999993, 0.070000000000000007, 5.3899999999999997, 2.4199999999999999,
    7.5700000000000003, 5.9900000000000002, 7.0300000000000002, 0.70999999999999996, 2.21, 6.3499999999999996, 3.8500000000000001, 9.5700000000000003,
    5.2000000000000002, 4.9900000000000002, 9.3000000000000007, 9.6999999999999993, 9.0899999999999999, 4.79, 8.3000000000000007, 7.0300000000000002,
    9.1300000000000008, 4.1900000000000004, 2.48, 0.38, 1.27, 2.0800000000000001, 8.0399999999999991, 9.7300000000000004,
    8.5899999999999999, 9.7899999999999991, 4.6600000000000001, 4.0700000000000003, 4.0099999999999998, 5.3700000000000001, 0.34999999999999998, 9.3000000000000007,
    6.7800000000000002, 6.0599999999999996, 4.6200000000000001, 5.8600000000000003, 3.79, 7.7599999999999998, 3.9700000000000002, 7.5300000000000002,
    9.5299999999999994, 3.3199999999999998, 1.8300000000000001, 1.05, 7.6699999999999999, 0.46999999999999997, 9.1400000000000006, 4.8099999999999996,
    4.6299999999999999, 1.1499999999999999, 1.3600000000000001, 4.3600000000000003, 9.4399999999999995, 5.6100000000000003, 5.6200000000000001, 5.1200000000000001,
    7.4299999999999997, 9.4100000000000001, 4.3300000000000001, 9.1699999999999999, 8.3399999999999999, 8.9000000000000004, 2.9199999999999999, 6.25,
    0.95999999999999996, 5.6900000000000004, 9.2100000000000009, 1.46, 0.66000000000000003, 7.9299999999999997, 2.7200000000000002, 1.8100000000000001,
    9.0500000000000007, 7.1500000000000004, 7.5899999999999999, 8.6600000000000001, 5.8799999999999999, 1.79, 6.2000000000000002, 1.28,
    2.4399999999999999, 5.1600000000000001, 0.39000000000000001, 1.48, 2.8199999999999998, 2.3500000000000001, 7.4199999999999999, 5.9400000000000004,
    7.7599999999999998, 3.4900000000000002, 0.88, 2.1600000000000001, 1.1499999999999999, 6.9199999999999999, 3.0699999999999998, 7.2699999999999996,
    2.73, 6.7699999999999996, 1.1200000000000001, 1.3700000000000001, 9.9900000000000002, 3.1099999999999999, 9.5999999999999996, 0.28999999999999998,
    3.0099999999999998, 8.8800000000000008, 9.7100000000000009, 1.28, 6.0800000000000001, 7.3600000000000003, 5.3600000000000003, 2.9199999999999999,
    5.46, 6.6699999999999999, 4.5599999999999996, 6.7400000000000002, 4.5999999999999996, 3.1400000000000001, 9.5800000000000001, 8.2100000000000009,
    5.8499999999999996, 9.5500000000000007, 1.1399999999999999, 7.75, 4.0700000000000003, 7.9000000000000004, 2.9900000000000002, 1.3899999999999999,
    1.4199999999999999, 0.70999999999999996, 5.6799999999999997, 7.6600000000000001, 5.2300000000000004, 3.7400000000000002, 7.7599999999999998, 2.8199999999999998,
    1.3100000000000001, 0.75, 6.96, 2.7599999999999998, 3.04, 6.3099999999999996, 2.6899999999999999, 5.2800000000000002,
    5.9699999999999998, 7.3099999999999996, 3.5899999999999999, 8.5399999999999991, 4.9400000000000004, 4.5099999999999998, 2.6800000000000002, 9.3499999999999996};

static const xttest_reference_series series_positive_4096_seed_3 = {.name = "positive_4096_seed_3", .prefix = series_positive_4096_seed_3_prefix, .prefix_count = 4096, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_one_value_prefix[1] = {
    1.25};

static const xttest_reference_series series_one_value = {.name = "one_value", .prefix = series_one_value_prefix, .prefix_count = 1, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_spectrum_with_an_empty_first_bin_prefix[10] = {
    0.0, 0.0, 4.0, 3.0, 1.0, -1.0, 0.0, 100.0,
    200.0, 300.0};

static const xttest_reference_series series_spectrum_with_an_empty_first_bin = {.name = "spectrum_with_an_empty_first_bin", .prefix = series_spectrum_with_an_empty_first_bin_prefix, .prefix_count = 10, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_falling_spectrum_64_bins_prefix[128] = {
    1.0, 0.5, 0.33329999999999999, 0.25, 0.20000000000000001, 0.1666, 0.14280000000000001, 0.125,
    0.1111, 0.10000000000000001, 0.090899999999999995, 0.083299999999999999, 0.076899999999999996, 0.071400000000000005, 0.066600000000000006, 0.0625,
    0.058799999999999998, 0.055500000000000001, 0.052600000000000001, 0.050000000000000003, 0.047600000000000003, 0.045400000000000003, 0.043400000000000001, 0.041599999999999998,
    0.040000000000000001, 0.038399999999999997, 0.036999999999999998, 0.035700000000000003, 0.0344, 0.033300000000000003, 0.032199999999999999, 0.031199999999999999,
    0.030300000000000001, 0.029399999999999999, 0.028500000000000001, 0.027699999999999999, 0.027, 0.0263, 0.025600000000000001, 0.025000000000000001,
    0.024299999999999999, 0.023800000000000002, 0.023199999999999998, 0.022700000000000001, 0.022200000000000001, 0.021700000000000001, 0.0212, 0.020799999999999999,
    0.020400000000000001, 0.02, 0.019599999999999999, 0.019199999999999998, 0.018800000000000001, 0.018499999999999999, 0.018100000000000002, 0.0178,
    0.017500000000000002, 0.0172, 0.016899999999999998, 0.0166, 0.016299999999999999, 0.0161, 0.015800000000000002, 0.015599999999999999,
    0.0, 344.53125, 689.0625, 1033.59375, 1378.125, 1722.65625, 2067.1875, 2411.71875,
    2756.25, 3100.78125, 3445.3125, 3789.84375, 4134.375, 4478.90625, 4823.4375, 5167.96875,
    5512.5, 5857.03125, 6201.5625, 6546.09375, 6890.625, 7235.15625, 7579.6875, 7924.21875,
    8268.75, 8613.28125, 8957.8125, 9302.34375, 9646.875, 9991.40625, 10335.9375, 10680.46875,
    11025.0, 11369.53125, 11714.0625, 12058.59375, 12403.125, 12747.65625, 13092.1875, 13436.71875,
    13781.25, 14125.78125, 14470.3125, 14814.84375, 15159.375, 15503.90625, 15848.4375, 16192.96875,
    16537.5, 16882.03125, 17226.5625, 17571.09375, 17915.625, 18260.15625, 18604.6875, 18949.21875,
    19293.75, 19638.28125, 19982.8125, 20327.34375, 20671.875, 21016.40625, 21360.9375, 21705.46875};

static const xttest_reference_series series_falling_spectrum_64_bins = {.name = "falling_spectrum_64_bins", .prefix = series_falling_spectrum_64_bins_prefix, .prefix_count = 128, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_spectrum_with_the_least_frequency_spread_prefix[4] = {
    1.0, 3.0, 0.0, 4.445517498970155e-162};

static const xttest_reference_series series_spectrum_with_the_least_frequency_spread = {.name = "spectrum_with_the_least_frequency_spread", .prefix = series_spectrum_with_the_least_frequency_spread_prefix, .prefix_count = 4, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_spectrum_of_two_bins_at_adjacent_frequencies_prefix[4] = {
    1.0, 3.0, 100.0, 100.00000000000001};

static const xttest_reference_series series_spectrum_of_two_bins_at_adjacent_frequencies = {.name = "spectrum_of_two_bins_at_adjacent_frequencies", .prefix = series_spectrum_of_two_bins_at_adjacent_frequencies_prefix, .prefix_count = 4, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_offset_1e7_integers_prefix[3] = {
    10000001.0, 10000003.0, 10000002.0};

static const xttest_reference_series series_offset_1e7_integers = {.name = "offset_1e7_integers", .prefix = series_offset_1e7_integers_prefix, .prefix_count = 3, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_offset_1_tenths_prefix[1] = {
    1.2};

static const double series_offset_1_tenths_cycle[2] = {
    1.1000000000000001, 1.3};

static const xttest_reference_series series_offset_1_tenths = {.name = "offset_1_tenths", .prefix = series_offset_1_tenths_prefix, .prefix_count = 1, .cycle = series_offset_1_tenths_cycle, .cycle_count = 2, .repeats = 500};

static const double series_offset_1e6_tenths_prefix[1] = {
    1000000.2};

static const double series_offset_1e6_tenths_cycle[2] = {
    1000000.1, 1000000.3};

static const xttest_reference_series series_offset_1e6_tenths = {.name = "offset_1e6_tenths", .prefix = series_offset_1e6_tenths_prefix, .prefix_count = 1, .cycle = series_offset_1e6_tenths_cycle, .cycle_count = 2, .repeats = 500};

static const double series_offset_1e7_tenths_prefix[1] = {
    10000000.199999999};

static const double series_offset_1e7_tenths_cycle[2] = {
    10000000.1, 10000000.300000001};

static const xttest_reference_series series_offset_1e7_tenths = {.name = "offset_1e7_tenths", .prefix = series_offset_1e7_tenths_prefix, .prefix_count = 1, .cycle = series_offset_1e7_tenths_cycle, .cycle_count = 2, .repeats = 500};

static const double series_quarters_with_a_zero_prefix[8] = {
    3.0, -1.5, 4.25, 0.0, 2.0, 9.5, -6.0, 1.0};

static const xttest_reference_series series_quarters_with_a_zero = {.name = "quarters_with_a_zero", .prefix = series_quarters_with_a_zero_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_powers_of_two_cycle_cycle[8] = {
    0.25, 0.5, 1.0, 2.0, 4.0, 8.0, 16.0, 32.0};

static const xttest_reference_series series_powers_of_two_cycle = {.name = "powers_of_two_cycle", .prefix = NULL, .prefix_count = 0, .cycle = series_powers_of_two_cycle_cycle, .cycle_count = 8, .repeats = 125};

static const double series_signs_cycle_cycle[8] = {
    1.0, -0.5, 0.0, 0.25, -2.0, -4.0, 0.5, 8.0};

static const xttest_reference_series series_signs_cycle = {.name = "signs_cycle", .prefix = NULL, .prefix_count = 0, .cycle = series_signs_cycle_cycle, .cycle_count = 8, .repeats = 125};

static const double series_signed_1024_seed_2_prefix[1024] = {
    5.3600000000000003, 8.3399999999999999, 3.8300000000000001, -2.71, -5.8499999999999996, -1.2, -9.4199999999999999, 5.4900000000000002,
    -6.0599999999999996, 9.0, 7.1600000000000001, 4.1200000000000001, 0.37, 0.73999999999999999, 1.48, -3.96,
    -3.2799999999999998, -6.6100000000000003, -9.3499999999999996, 9.9199999999999999, -9.0299999999999994, -5.79, -5.4100000000000001, -8.9199999999999999,
    -4.2000000000000002, -7.5300000000000002, -9.9399999999999995, 3.5, 7.0700000000000003, -6.5199999999999996, -4.5, -5.4500000000000002,
    9.6300000000000008, 8.3000000000000007, -1.8999999999999999, 5.3899999999999997, 8.1400000000000006, 6.4400000000000004, 0.55000000000000004, -0.29999999999999999,
    -2.6099999999999999, -5.3799999999999999, 5.2800000000000002, 1.8500000000000001, 3.0, -3.0, 1.6299999999999999, 2.3900000000000001,
    9.3800000000000008, -9.7899999999999991, -7.6299999999999999, 1.6899999999999999, -3.8700000000000001, -9.1899999999999995, -8.5800000000000001, -6.8799999999999999,
    -3.8700000000000001, 4.2599999999999998, -7.3200000000000003, 3.75, 1.0800000000000001, -1.0, -7.4000000000000004, -7.8499999999999996,
    -4.25, 9.3800000000000008, -6.46, -9.5600000000000005, 5.5099999999999998, 3.7400000000000002, -4.1900000000000004, -5.4699999999999998,
    0.14999999999999999, 1.75, -6.1500000000000004, 6.9900000000000002, 6.8700000000000001, -5.4699999999999998, -9.5800000000000001, 6.5,
    1.47, -1.51, -4.0700000000000003, 4.3200000000000003, -7.8899999999999997, -6.6200000000000001, -9.9100000000000001, -7.25,
    4.2300000000000004, -6.3899999999999997, 6.6100000000000003, 9.1999999999999993, 7.1600000000000001, 0.31, 4.5099999999999998, -8.5700000000000003,
    6.7800000000000002, 1.5700000000000001, 8.9499999999999993, 9.25, 1.02, -0.35999999999999999, 9.3200000000000003, 6.6200000000000001,
    -4.9299999999999997, -3.0299999999999998, -9.6099999999999994, -0.62, -3.0099999999999998, -2.3599999999999999, 3.1499999999999999, 2.1299999999999999,
    -8.4299999999999997, -4.7599999999999998, -4.2000000000000002, -1.76, 4.0300000000000002, 5.6399999999999997, 6.0300000000000002, 2.4399999999999999,
    -5.1900000000000004, 7.1600000000000001, 1.02, -2.0, -1.23, 4.4400000000000004, -4.4000000000000004, -1.02,
    -2.3500000000000001, 9.8599999999999994, -7.1200000000000001, 8.0700000000000003, 3.2599999999999998, -2.8599999999999999, 9.1999999999999993, 5.0899999999999999,
    4.9299999999999997, -1.3700000000000001, 8.8900000000000006, 1.02, 6.7300000000000004, -1.75, 9.0999999999999996, 6.5599999999999996,
    0.23999999999999999, -9.6699999999999999, 5.2599999999999998, 7.8399999999999999, 5.7699999999999996, 3.25, -4.3600000000000003, 2.8900000000000001,
    5.2199999999999998, 0.66000000000000003, -6.2800000000000002, 8.9499999999999993, 5.9100000000000001, 6.0, -2.0899999999999999, -0.95999999999999996,
    0.63, 5.4800000000000004, -5.5700000000000003, 6.4199999999999999, -8.7599999999999998, -0.87, -3.02, 7.6799999999999997,
    -6.1100000000000003, 9.5700000000000003, 8.0399999999999991, -0.58999999999999997, -6.0199999999999996, 4.1900000000000004, -0.70999999999999996, 1.1699999999999999,
    2.5499999999999998, 9.1999999999999993, 7.9900000000000002, 1.1899999999999999, -4.3899999999999997, -2.21, -0.91000000000000003, 7.2999999999999998,
    6.1100000000000003, 1.1599999999999999, -9.7100000000000009, 6.0099999999999998, 0.12, -8.5600000000000005, -8.6400000000000006, -2.4100000000000001,
    -9.0, -4.3399999999999999, 9.1199999999999992, 8.7300000000000004, -7.7199999999999998, -5.3700000000000001, -8.5700000000000003, 9.3900000000000006,
    -1.48, 6.5300000000000002, 0.70999999999999996, -4.4299999999999997, -5.1299999999999999, 5.5599999999999996, 7.21, 5.5199999999999996,
    7.4199999999999999, 3.52, 8.7899999999999991, 6.6600000000000001, 3.1800000000000002, 1.0800000000000001, 2.0, -6.1299999999999999,
    -1.7, 4.4900000000000002, 3.2000000000000002, 5.1799999999999997, 1.6799999999999999, -3.0899999999999999, -2.1400000000000001, 8.75,
    -3.3700000000000001, -9.7799999999999994, -9.7699999999999996, 0.88, -7.3600000000000003, 4.7000000000000002, -4.4800000000000004, -0.95999999999999996,
    6.1500000000000004, -1.9399999999999999, -5.9400000000000004, 7.6799999999999997, 2.6699999999999999, -2.1299999999999999, 9.0700000000000003, -3.9700000000000002,
    1.24, 3.52, 3.7799999999999998, 0.39000000000000001, -0.040000000000000001, 9.4199999999999999, 6.1900000000000004, -5.6600000000000001,
    -5.4000000000000004, -3.5099999999999998, -0.51000000000000001, -5.0199999999999996, 0.41999999999999998, 5.5099999999999998, 4.9199999999999999, -4.5999999999999996,
    7.8499999999999996, 7.54, 6.0499999999999998, 0.029999999999999999, 9.5600000000000005, -9.2400000000000002, -9.1799999999999997, -7.8399999999999999,
    -4.6399999999999997, -9.6199999999999992, -0.70999999999999996, 0.029999999999999999, 2.0800000000000001, -2.3500000000000001, 7.7699999999999996, -9.8399999999999999,
    -3.8500000000000001, -3.4500000000000002, 0.77000000000000002, 5.1200000000000001, -5.75, -3.25, 8.8499999999999996, -4.9000000000000004,
    3.8300000000000001, 1.1499999999999999, -2.8199999999999998, -3.3500000000000001, -4.5300000000000002, -7.7800000000000002, -7.5999999999999996, 2.54,
    -1.9399999999999999, -0.81000000000000005, -5.1100000000000003, 9.0399999999999991, -6.1200000000000001, 3.8599999999999999, -6.2199999999999998, -7.1699999999999999,
    4.2300000000000004, 0.40999999999999998, 2.3799999999999999, -1.8100000000000001, -4.6600000000000001, -4.9299999999999997, 5.0999999999999996, 0.44,
    9.6999999999999993, -0.90000000000000002, -6.6200000000000001, 0.91000000000000003, 3.1800000000000002, 7.8399999999999999, -0.14999999999999999, 8.1099999999999994,
    -3.6800000000000002, 4.4000000000000004, 3.8300000000000001, -1.73, -3.5299999999999998, 0.28000000000000003, -2.0099999999999998, 1.29,
    3.2400000000000002, 1.8500000000000001, 3.6800000000000002, 2.6899999999999999, -5.5999999999999996, 2.0099999999999998, -0.10000000000000001, -5.2800000000000002,
    4.7199999999999998, 7.5800000000000001, 2.2200000000000002, -4.4500000000000002, 4.25, 9.3100000000000005, 9.0700000000000003, -2.29,
    -9.1099999999999994, 5.5300000000000002, 8.1300000000000008, -0.47999999999999998, 7.6699999999999999, -2.3700000000000001, 0.40999999999999998, 2.6800000000000002,
    -6.1600000000000001, 1.0700000000000001, 6.9900000000000002, -3.5, 8.0199999999999996, 0.63, 0.81999999999999995, -7.1900000000000004,
    8.1099999999999994, 7.1799999999999997, -6.5800000000000001, 0.90000000000000002, 0.62, 3.1499999999999999, -3.4399999999999999, 1.0800000000000001,
    -3.3799999999999999, 1.2, -0.20000000000000001, -7.8799999999999999, 3.3199999999999998, 7.0800000000000001, 8.9199999999999999, -8.8300000000000001,
    -1.55, 4.4100000000000001, 1.6899999999999999, -0.56999999999999995, -7.1299999999999999, 9.3399999999999999, 2.0600000000000001, -4.9199999999999999,
    -6.0700000000000003, 4.0099999999999998, 4.7999999999999998, -7.3200000000000003, 1.1899999999999999, 5.7300000000000004, 8.9299999999999997, 5.7800000000000002,
    8.7599999999999998, -5.7300000000000004, -6.79, 5.29, 7.6299999999999999, -4.7599999999999998, 2.29, 6.1399999999999997,
    -7.2599999999999998, -2.6800000000000002, 1.9199999999999999, -4.0199999999999996, -8.2200000000000006, -9.6099999999999994, -2.5800000000000001, -7.1500000000000004,
    -8.8900000000000006, -5.8799999999999999, 5.7800000000000002, -5.0099999999999998, -4.9400000000000004, 4.3099999999999996, 3.0499999999999998, -8.4399999999999995,
    7.3099999999999996, -2.2200000000000002, 6.1799999999999997, -4.9400000000000004, -0.11, 2.6400000000000001, 5.25, -2.2400000000000002,
    6.3099999999999996, -3.73, 6.8300000000000001, 8.0099999999999998, -2.71, -9.5700000000000003, 9.9100000000000001, -5.3899999999999997,
    7.0599999999999996, 9.2699999999999996, 5.3499999999999996, -1.3899999999999999, 8.5700000000000003, -0.54000000000000004, -9.1799999999999997, 7.5599999999999996,
    4.8700000000000001, 2.5499999999999998, 0.56999999999999995, 2.7200000000000002, -2.3100000000000001, 7.9000000000000004, 0.38, -8.75,
    -1.1599999999999999, -4.5, -6.4800000000000004, -3.8199999999999998, -2.4199999999999999, -5.25, -1.6299999999999999, -0.42999999999999999,
    -6.3899999999999997, -7.5800000000000001, -0.02, 8.2100000000000009, 1.98, 8.7200000000000006, -7.21, 3.7200000000000002,
    0.52000000000000002, -1.77, -7.6900000000000004, 9.4700000000000006, -8.0399999999999991, 7.6100000000000003, 9.1500000000000004, -5.79,
    -8.4700000000000006, 1.1100000000000001, 2.4399999999999999, -9.9900000000000002, 2.3999999999999999, 1.1799999999999999, -1.21, -0.84999999999999998,
    -3.6000000000000001, 6.3799999999999999, 7.1200000000000001, 5.1299999999999999, 8.2699999999999996, -0.19, -1.8999999999999999, 4.1399999999999997,
    6.2300000000000004, 7.7800000000000002, 2.7599999999999998, 9.1600000000000001, -7.25, 7.7800000000000002, -1.8500000000000001, -8.0899999999999999,
    4.2800000000000002, 5.2199999999999998, -4.9000000000000004, 1.3899999999999999, 6.2999999999999998, 9.1199999999999992, -5.1200000000000001, 2.7400000000000002,
    -7.1200000000000001, 1.3700000000000001, 0.41999999999999998, 5.5300000000000002, 7.8499999999999996, 4.5800000000000001, 3.7400000000000002, -4.8200000000000003,
    9.0299999999999994, 2.4399999999999999, -0.90000000000000002, -3.6099999999999999, 8.3300000000000001, 1.9199999999999999, -7.7400000000000002, -5.3399999999999999,
    1.8600000000000001, 8.1300000000000008, -8.2599999999999998, 0.040000000000000001, -9.5299999999999994, -1.8799999999999999, -1.3300000000000001, -9.75,
    8.4700000000000006, -6.46, -1.78, -2.6899999999999999, 1.9099999999999999, -2.29, 5.4100000000000001, 1.1000000000000001,
    9.3100000000000005, -6.79, 5.7599999999999998, -1.8700000000000001, -2.7599999999999998, 9.9100000000000001, -6.0099999999999998, -5.8600000000000003,
    -5.79, 6.6100000000000003, -4.5199999999999996, -7.5499999999999998, -0.20999999999999999, -2.1000000000000001, 0.23000000000000001, -5.8200000000000003,
    6.0599999999999996, -6.2999999999999998, 7.0300000000000002, 9.6500000000000004, -0.52000000000000002, -0.14000000000000001, 2.5299999999999998, -1.99,
    -5.5499999999999998, -9.8900000000000006, -1.96, 0.11, -1.1100000000000001, 2.0899999999999999, -4.4400000000000004, 9.6600000000000001,
    6.6100000000000003, 6.6100000000000003, -7.71, 9.8900000000000006, 7.2800000000000002, -1.3200000000000001, -0.10000000000000001, -7.8200000000000003,
    -3.9100000000000001, -9.1999999999999993, -0.85999999999999999, 4.9800000000000004, 2.5899999999999999, -6.1399999999999997, -0.01, -2.4500000000000002,
    0.54000000000000004, 4.9500000000000002, -5.25, -5.1299999999999999, 4.9800000000000004, 4.5800000000000001, -5.1500000000000004, 0.60999999999999999,
    1.4399999999999999, 7.3700000000000001, -4.5899999999999999, -8.6600000000000001, -5.1399999999999997, 6.71, 8.0899999999999999, -4.0899999999999999,
    -6.0899999999999999, -5.5, 0.53000000000000003, 1.6499999999999999, 4.7599999999999998, -0.17999999999999999, 7.1200000000000001, 8.9700000000000006,
    0.66000000000000003, -9.1300000000000008, 2.04, -0.89000000000000001, 2.9100000000000001, -4.6299999999999999, 9.4499999999999993, -1.5,
    8.8800000000000008, -4.4500000000000002, 1.27, -5.0199999999999996, 0.87, 7.4000000000000004, -2.6299999999999999, -1.8400000000000001,
    -5.9400000000000004, -8.4299999999999997, -6.3300000000000001, 0.58999999999999997, 6.3399999999999999, -0.35999999999999999, -3.5699999999999998, -9.9600000000000009,
    -3.6400000000000001, 2.21, -3.1800000000000002, -6.9800000000000004, -6.7800000000000002, 6.7300000000000004, 0.92000000000000004, 1.05,
    0.029999999999999999, -2.8799999999999999, -6.0199999999999996, -1.6000000000000001, 6.2999999999999998, -4.9299999999999997, 9.4199999999999999, 8.6400000000000006,
    -2.4300000000000002, 1.6799999999999999, 5.4500000000000002, 3.8500000000000001, 2.1499999999999999, 7.4299999999999997, -9.1799999999999997, -4.8700000000000001,
    -5.3200000000000003, 1.1499999999999999, -5.4400000000000004, -3.2799999999999998, 7.2800000000000002, -3.77, -9.5399999999999991, 2.7599999999999998,
    -0.29999999999999999, 9.9299999999999997, -1.3400000000000001, -3.2599999999999998, -8.8499999999999996, -6.7300000000000004, 4.8499999999999996, -0.13,
    7.3899999999999997, 2.0299999999999998, -3.7799999999999998, -7.1900000000000004, 8.9900000000000002, -5.9800000000000004, 4.0, 1.9399999999999999,
    -5.6299999999999999, 4.0099999999999998, -3.3999999999999999, 4.8600000000000003, 6.0499999999999998, 0.78000000000000003, 3.5, -3.6400000000000001,
    5.2199999999999998, 8.9299999999999997, 6.8700000000000001, -7.1699999999999999, 3.4300000000000002, 5.9900000000000002, 7.2300000000000004, -0.85999999999999999,
    -0.44, 7.25, 1.26, -4.1500000000000004, 4.1600000000000001, 0.38, 8.2799999999999994, -0.40999999999999998,
    -4.2199999999999998, 3.6699999999999999, -8.1899999999999995, 9.9399999999999995, 7.5, -1.24, 6.3099999999999996, 7.3399999999999999,
    -6.2000000000000002, -2.3100000000000001, 9.9199999999999999, -0.53000000000000003, -1.6000000000000001, 8.5600000000000005, -7.9000000000000004, 1.99,
    5.5300000000000002, 3.8700000000000001, 7.3099999999999996, -8.7200000000000006, -0.23000000000000001, 1.9299999999999999, 0.79000000000000004, 8.0600000000000005,
    7.3499999999999996, 4.5300000000000002, 4.7999999999999998, -5.2300000000000004, -2.4399999999999999, 9.9399999999999995, 0.40000000000000002, 3.0,
    7.71, -8.4800000000000004, -9.2699999999999996, -0.54000000000000004, -3.98, -6.5999999999999996, -9.1899999999999995, -6.0800000000000001,
    8.5500000000000007, -2.3799999999999999, -1.6000000000000001, -1.5, -2.9900000000000002, -6.6399999999999997, 4.7800000000000002, -6.4000000000000004,
    1.1000000000000001, 3.4700000000000002, 0.88, 0.93000000000000005, -1.3999999999999999, -4.7999999999999998, 0.12, 4.6799999999999997,
    4.9000000000000004, 4.2599999999999998, -9.0999999999999996, 9.5099999999999998, 1.8899999999999999, -0.92000000000000004, -5.6600000000000001, 9.8300000000000001,
    -0.5, 2.9700000000000002, -3.5600000000000001, 3.6899999999999999, -6.8799999999999999, -3.4700000000000002, -9.8900000000000006, 6.9699999999999998,
    -1.4399999999999999, -9.2699999999999996, 8.8800000000000008, -4.2699999999999996, 1.3100000000000001, 0.85999999999999999, 4.29, -3.7400000000000002,
    0.53000000000000003, -4.8099999999999996, -2.5600000000000001, -1.8799999999999999, 9.0899999999999999, -5.2800000000000002, 2.77, -6.5300000000000002,
    4.0, 5.4699999999999998, 6.3399999999999999, 9.3499999999999996, -7.1299999999999999, -1.6599999999999999, -6.6799999999999997, 0.55000000000000004,
    2.9300000000000002, -7.79, -8.3200000000000003, 2.1299999999999999, -6.3300000000000001, -4.4100000000000001, -6.7599999999999998, 0.33000000000000002,
    3.5699999999999998, 3.5299999999999998, 2.1200000000000001, 6.9100000000000001, -2.73, -0.65000000000000002, -2.2799999999999998, 5.8099999999999996,
    -6.4800000000000004, 5.1600000000000001, -6.2199999999999998, -6.2699999999999996, -5.0800000000000001, 0.39000000000000001, -8.9600000000000009, 2.7400000000000002,
    -7.4199999999999999, -1.9099999999999999, 6.0, 1.71, -1.6499999999999999, -1.22, 1.4099999999999999, 9.5399999999999991,
    8.8499999999999996, -0.64000000000000001, -5.2999999999999998, 5.3600000000000003, -1.52, 6.1699999999999999, 3.4900000000000002, 9.0399999999999991,
    2.7200000000000002, 2.8399999999999999, -9.3399999999999999, -7.1699999999999999, 9.4700000000000006, -1.97, -7.8300000000000001, 8.0500000000000007,
    -7.0099999999999998, 5.0300000000000002, 5.4000000000000004, -7.0599999999999996, -5.6600000000000001, -0.11, 0.68000000000000005, -3.2999999999999998,
    -2.0299999999999998, -1.05, 1.49, 3.9100000000000001, -1.3100000000000001, 8.0700000000000003, -5.1799999999999997, -4.71,
    1.03, 6.8099999999999996, -6.3300000000000001, -6.0599999999999996, -5.9699999999999998, -7.9000000000000004, -1.97, -1.3400000000000001,
    3.96, 8.9100000000000001, 5.2300000000000004, -6.75, -2.96, 6.1100000000000003, 9.6400000000000006, 6.4699999999999998,
    0.34999999999999998, -7.5099999999999998, 9.3200000000000003, -9.6099999999999994, -1.72, -6.9000000000000004, -2.6600000000000001, -1.22,
    8.5299999999999994, 9.9299999999999997, 0.81999999999999995, -9.7799999999999994, 3.2799999999999998, 2.5, 5.5499999999999998, 0.91000000000000003,
    -4.6100000000000003, 0.29999999999999999, 5.1799999999999997, -9.5999999999999996, -3.8100000000000001, 1.78, -2.1200000000000001, -9.0199999999999996,
    8.6899999999999995, -4.6699999999999999, -0.40999999999999998, -0.42999999999999999, -2.3599999999999999, 7.9699999999999998, -8.0099999999999998, -2.96,
    -9.2899999999999991, -1.21, -0.63, -7.5, 4.6299999999999999, -5.1200000000000001, 3.2400000000000002, 1.0900000000000001,
    8.3800000000000008, -1.26, 4.3499999999999996, -0.90000000000000002, 4.7199999999999998, 1.5600000000000001, 7.5700000000000003, -2.5499999999999998,
    8.7699999999999996, -3.5099999999999998, 4.0700000000000003, -2.3500000000000001, -3.5699999999999998, 9.4900000000000002, 5.9699999999999998, 3.2599999999999998,
    1.3799999999999999, -4.2000000000000002, 5.3300000000000001, 6.8700000000000001, -6.0199999999999996, -4.5, 5.8099999999999996, 3.79,
    -5.04, 6.3399999999999999, -2.3199999999999998, -0.27000000000000002, 2.8700000000000001, 5.6399999999999997, 7.3399999999999999, 6.9000000000000004,
    -4.0899999999999999, -3.9500000000000002, 5.5700000000000003, -4.4400000000000004, -6.7599999999999998, 3.9900000000000002, -3.9300000000000002, -7.3099999999999996,
    -7.0499999999999998, -5.2000000000000002, -4.4900000000000002, -5.4000000000000004, -4.3200000000000003, -4.6600000000000001, 1.8700000000000001, 6.79,
    1.49, -1.74, -7.4000000000000004, -8.0299999999999994, 9.3800000000000008, -2.8399999999999999, -0.28000000000000003, -4.04,
    -1.03, 1.6899999999999999, -9.1699999999999999, -4.0899999999999999, 1.24, -9.1600000000000001, 4.2699999999999996, -0.87,
    -4.6600000000000001, 8.5999999999999996, -9.4399999999999995, 5.04, -1.98, 8.5800000000000001, -5.7000000000000002, -7.5099999999999998,
    3.54, -0.20999999999999999, 6.0899999999999999, 9.8800000000000008, 0.75, -4.6200000000000001, -3.6200000000000001, -7.5499999999999998,
    4.3399999999999999, -2.0800000000000001, -0.63, 2.3300000000000001, -5.5099999999999998, -5.7599999999999998, -9.3399999999999999, 7.3099999999999996,
    4.9800000000000004, 4.6699999999999999, 6.7400000000000002, -2.52, 9.25, -5.4800000000000004, 3.0299999999999998, 5.3799999999999999,
    -8.5700000000000003, 5.4199999999999999, -1.97, -9.9100000000000001, 8.0399999999999991, 0.34000000000000002, 7.7199999999999998, -2.9700000000000002,
    -9.4000000000000004, 1.8200000000000001, -0.27000000000000002, -2.5299999999999998, 9.8100000000000005, 3.8100000000000001, 5.1399999999999997, 4.9299999999999997};

static const xttest_reference_series series_signed_1024_seed_2 = {.name = "signed_1024_seed_2", .prefix = series_signed_1024_seed_2_prefix, .prefix_count = 1024, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_two_values_prefix[2] = {
    1.25, -0.5};

static const xttest_reference_series series_two_values = {.name = "two_values", .prefix = series_two_values_prefix, .prefix_count = 2, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_stream_of_3_values_prefix[3] = {
    2.5, -1.0, 0.10000000000000001};

static const xttest_reference_series series_stream_of_3_values = {.name = "stream_of_3_values", .prefix = series_stream_of_3_values_prefix, .prefix_count = 3, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_stream_of_11_values_prefix[11] = {
    0.29999999999999999, -0.69999999999999996, 1.5, 0.0, -2.25, 0.90000000000000002, 4.0, -0.050000000000000003,
    0.59999999999999998, -3.0, 0.20000000000000001};

static const xttest_reference_series series_stream_of_11_values = {.name = "stream_of_11_values", .prefix = series_stream_of_11_values_prefix, .prefix_count = 11, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_stream_of_2_values_prefix[2] = {
    0.69999999999999996, -0.40000000000000002};

static const xttest_reference_series series_stream_of_2_values = {.name = "stream_of_2_values", .prefix = series_stream_of_2_values_prefix, .prefix_count = 2, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_two_frames_of_quarters_prefix[8] = {
    2.0, -1.5, 0.25, 3.0, 0.5, -1.5, 1.0, -2.25};

static const xttest_reference_series series_two_frames_of_quarters = {.name = "two_frames_of_quarters", .prefix = series_two_frames_of_quarters_prefix, .prefix_count = 8, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_two_frames_of_tenths_cycle_cycle[8] = {
    0.69999999999999996, 0.20000000000000001, 0.90000000000000002, 0.050000000000000003, 0.40000000000000002, 0.59999999999999998, 0.10000000000000001, 0.29999999999999999};

static const xttest_reference_series series_two_frames_of_tenths_cycle = {.name = "two_frames_of_tenths_cycle", .prefix = NULL, .prefix_count = 0, .cycle = series_two_frames_of_tenths_cycle_cycle, .cycle_count = 8, .repeats = 5};

static const double series_rise_and_fall_with_ties_prefix[9] = {
    1.0, 0.25, 2.0, 4.0, 4.0, 2.0, 0.25, 1.5,
    1.0};

static const xttest_reference_series series_rise_and_fall_with_ties = {.name = "rise_and_fall_with_ties", .prefix = series_rise_and_fall_with_ties_prefix, .prefix_count = 9, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_tenths_with_ties_cycle_cycle[8] = {
    0.29999999999999999, 0.10000000000000001, 0.69999999999999996, 0.90000000000000002, 0.90000000000000002, 0.20000000000000001, 0.10000000000000001, 0.59999999999999998};

static const xttest_reference_series series_tenths_with_ties_cycle = {.name = "tenths_with_ties_cycle", .prefix = NULL, .prefix_count = 0, .cycle = series_tenths_with_ties_cycle_cycle, .cycle_count = 8, .repeats = 125};

static const double series_quarters_ending_at_a_tied_peak_prefix[6] = {
    1.0, 0.25, 3.0, 0.5, 2.0, 3.0};

static const xttest_reference_series series_quarters_ending_at_a_tied_peak = {.name = "quarters_ending_at_a_tied_peak", .prefix = series_quarters_ending_at_a_tied_peak_prefix, .prefix_count = 6, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_tenths_cycle_ending_at_its_peak_cycle[8] = {
    0.29999999999999999, 0.20000000000000001, 0.69999999999999996, 0.10000000000000001, 0.59999999999999998, 0.40000000000000002, 0.5, 0.94999999999999996};

static const xttest_reference_series series_tenths_cycle_ending_at_its_peak = {.name = "tenths_cycle_ending_at_its_peak", .prefix = NULL, .prefix_count = 0, .cycle = series_tenths_cycle_ending_at_its_peak_cycle, .cycle_count = 8, .repeats = 125};

static const double series_envelope_of_12_with_a_bump_prefix[12] = {
    0.20000000000000001, 0.90000000000000002, 2.5, 2.0, 1.6000000000000001, 0.59999999999999998, 1.3, 1.1000000000000001,
    0.84999999999999998, 0.69999999999999996, 0.5, 0.20000000000000001};

static const xttest_reference_series series_envelope_of_12_with_a_bump = {.name = "envelope_of_12_with_a_bump", .prefix = series_envelope_of_12_with_a_bump_prefix, .prefix_count = 12, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_seven_values_of_both_signs_prefix[7] = {
    0.80000000000000004, -1.3, 2.5, 0.45000000000000001, -0.69999999999999996, 1.8999999999999999, -2.2000000000000002};

static const xttest_reference_series series_seven_values_of_both_signs = {.name = "seven_values_of_both_signs", .prefix = series_seven_values_of_both_signs_prefix, .prefix_count = 7, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_ten_values_of_both_signs_prefix[10] = {
    1.7, -0.40000000000000002, 0.94999999999999996, 2.2999999999999998, -1.6000000000000001, 0.20000000000000001, -2.7999999999999998, 1.1000000000000001,
    0.65000000000000002, -0.90000000000000002};

static const xttest_reference_series series_ten_values_of_both_signs = {.name = "ten_values_of_both_signs", .prefix = series_ten_values_of_both_signs_prefix, .prefix_count = 10, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const int arguments_lean_bands_0[] = {0, 5, 1, 1};
static const double expected_lean_bands_0[] = {2.0, 2.125, 2.625, 1.125, 3.25};
static const int arguments_lean_bands_1[] = {33, 4, 0, 1};
static const double expected_lean_bands_1[] = {0.75, 2.5, 4.5, 0.0};
static const int arguments_lean_bands_2[] = {34, 9, 0, 3};
static const double expected_lean_bands_2[] = {1.6000000000000001, 2.3500000000000001, 5.2000000000000002, 10.35, 20.699999999999999, 41.399999999999999, 82.799999999999997, 165.59999999999999, 0.0};
static const int arguments_lean_bands_3[] = {27, 4, 1, 1};
static const double expected_lean_bands_3[] = {0.49445722950244031, 0.49757443793380357, 0.49430491540909277, 0.49494431961390595};

static const xttest_reference_record records_lean_bands[] = {
    {.feature = XTRACT_SUBBANDS, .series = &series_twelve_quarters_in_five_bands, .arguments = arguments_lean_bands_0, .expected = expected_lean_bands_0, .expected_count = 5, .tolerance = 0.0},
    {.feature = XTRACT_SUBBANDS, .series = &series_twelve_quarters_in_octaves, .arguments = arguments_lean_bands_1, .expected = expected_lean_bands_1, .expected_count = 4, .tolerance = 0.0},
    {.feature = XTRACT_SUBBANDS, .series = &series_tenths_in_octaves_cycle, .arguments = arguments_lean_bands_2, .expected = expected_lean_bands_2, .expected_count = 9, .tolerance = 4.2699999999999997e-14},
    {.feature = XTRACT_SUBBANDS, .series = &series_tenths_in_four_bands_cycle, .arguments = arguments_lean_bands_3, .expected = expected_lean_bands_3, .expected_count = 4, .tolerance = 2.8000000000000001e-14},
};

static const xttest_reference_source source_lean_bands = {.id = "lean_bands", .name = "Theorems about the definitions of the features of the bands of a series, checked by Lean", .level = 3, .record_count = 4, .records = records_lean_bands};

static const double parameters_lean_bark_0[] = {64, 44100.0};
static const double expected_lean_bark_0[] = {0.0, 0.0, 0.0, 0.59999999999999998, 0.0, 0.0, 0.0, 0.0, 1.8999999999999999, 0.0, 0.0, 0.0, 0.25, 0.0, 3.1000000000000001, 0.80000000000000004, 0.0, 2.3999999999999999, 1.3500000000000001, 0.69999999999999996, 2.6500000000000004, 2.6499999999999999, 4.25, 6.4500000000000002, 9.75, 2.25};
static const double parameters_lean_bark_1[] = {64, 12800.0};
static const double expected_lean_bark_1[] = {1.3999999999999999, 0.0, 0.20000000000000001, 0.0, 2.7000000000000002, 0.0, 0.90000000000000002, 0.34999999999999998, 0.0, 1.8, 0.59999999999999998, 3.3500000000000001, 1.1000000000000001, 3.0499999999999998, 2.1000000000000001, 2.9499999999999997, 2.5499999999999998, 4.3499999999999996, 6.3499999999999996, 5.6499999999999995, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
static const double parameters_lean_bark_2[] = {512, 44100.0};
static const double expected_lean_bark_2[] = {0.40000000000000002, 0.90000000000000002, 0.050000000000000003, 1.0, 0.20000000000000001, 0.59999999999999998, 0.5, 0.95000000000000007, 1.0, 0.80000000000000004, 0.5, 1.25, 1.5, 1.45, 1.7999999999999998, 2.4500000000000002, 2.25, 3.25, 4.4500000000000002, 5.25, 5.5999999999999996, 8.6500000000000004, 11.800000000000001, 16.550000000000001, 23.649999999999999, 7.2000000000000002};

static const xttest_reference_record records_lean_bark[] = {
    {.feature = XTRACT_BARK_COEFFICIENTS, .series = &series_thirty_two_bins_at_44100_hz, .arguments = NULL, .parameters = parameters_lean_bark_0, .expected = expected_lean_bark_0, .expected_count = 26, .tolerance = 8.8900000000000005e-16},
    {.feature = XTRACT_BARK_COEFFICIENTS, .series = &series_thirty_two_bins_at_12800_hz, .arguments = NULL, .parameters = parameters_lean_bark_1, .expected = expected_lean_bark_1, .expected_count = 26, .tolerance = 5.5599999999999996e-16},
    {.feature = XTRACT_BARK_COEFFICIENTS, .series = &series_bins_cycle_of_256_at_44100_hz, .arguments = NULL, .parameters = parameters_lean_bark_2, .expected = expected_lean_bark_2, .expected_count = 26, .tolerance = 6.4399999999999997e-15},
};

static const xttest_reference_source source_lean_bark = {.id = "lean_bark", .name = "Theorems about the definitions of the Bark coefficients of a spectrum, checked by Lean", .level = 3, .record_count = 3, .records = records_lean_bark};

static const double arguments_lean_chroma_0[] = {440, 110, 880};
static const double expected_lean_chroma_0[] = {0.66666666666666663, 0.0, 0.0, 0.0, 0.25, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0};
static const double arguments_lean_chroma_1[] = {442, 0, 0};
static const double expected_lean_chroma_1[] = {0.90999999999999992, 0.45000000000000001, 0.75, 0.37, 0.62, 1.0, 0.13999999999999999, 0.35999999999999999, 0.44, 0.80999999999999994, 0.35999999999999999, 0.42999999999999999};

static const xttest_reference_record records_lean_chroma[] = {
    {.feature = XTRACT_CHROMA, .series = &series_eight_bins_with_four_an_octave_apart, .arguments = arguments_lean_chroma_0, .expected = expected_lean_chroma_0, .expected_count = 12, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_CHROMA, .series = &series_sixty_four_bins_from_0_hz, .arguments = arguments_lean_chroma_1, .expected = expected_lean_chroma_1, .expected_count = 12, .tolerance = 1.5599999999999999e-15},
};

static const xttest_reference_source source_lean_chroma = {.id = "lean_chroma", .name = "Theorems about the definitions of the chroma of a spectrum, checked by Lean", .level = 3, .record_count = 2, .records = records_lean_chroma};

static const double arguments_lean_contrast_0[] = {2.0, 200.0, 0.29999999999999999};
static const double expected_lean_contrast_0[] = {0.81093021621632877, 0.82667857318446802, 1.9636097261547143};
static const double arguments_lean_contrast_1[] = {5.0, 200.0, 0.02};
static const double expected_lean_contrast_1[] = {0.61903920840622351, 0.0, 1.5040773967762739, 1.8870696490323797, 2.3307559699607423, 0.31585294941847719};

static const xttest_reference_record records_lean_contrast[] = {
    {.feature = XTRACT_SPECTRAL_CONTRAST, .series = &series_twelve_bins_100_hz_apart, .arguments = arguments_lean_contrast_0, .expected = expected_lean_contrast_0, .expected_count = 3, .tolerance = 7.7800000000000002e-16},
    {.feature = XTRACT_SPECTRAL_CONTRAST, .series = &series_twenty_four_bins_after_an_empty_element, .arguments = arguments_lean_contrast_1, .expected = expected_lean_contrast_1, .expected_count = 6, .tolerance = 6.6699999999999999e-16},
};

static const xttest_reference_source source_lean_contrast = {.id = "lean_contrast", .name = "Theorems about the definitions of the contrast of a spectrum, checked by Lean", .level = 3, .record_count = 2, .records = records_lean_contrast};

static const double expected_lean_cooccurrence_0[] = {0.96875};
static const double expected_lean_cooccurrence_1[] = {0.158203125};
static const double expected_lean_cooccurrence_2[] = {0.703125};
static const double expected_lean_cooccurrence_3[] = {170.44444444444446};
static const double expected_lean_cooccurrence_4[] = {0.0012297453703703704};
static const double expected_lean_cooccurrence_5[] = {0.090093552361121543};
static const double expected_lean_cooccurrence_6[] = {0.21726496913195636};
static const double expected_lean_cooccurrence_7[] = {0.48947768762677485};
static const int arguments_lean_cooccurrence_8[] = {5, 3, -1, 1, 0};
static const double expected_lean_cooccurrence_8[] = {0.0625, 0.25, 0.0, 0.125, 0.0625, 0.1875, 0.1875, 0.0, 0.125};
static const int arguments_lean_cooccurrence_9[] = {32, 4, 2, 1, 1};
static const double expected_lean_cooccurrence_9[] = {0.0, 0.083333333333333329, 0.0, 0.083333333333333329, 0.083333333333333329, 0.16666666666666666, 0.16666666666666666, 0.083333333333333329, 0.0, 0.16666666666666666, 0.0, 0.0, 0.083333333333333329, 0.083333333333333329, 0.0, 0.0};

static const xttest_reference_record records_lean_cooccurrence[] = {
    {.feature = XTRACT_COOCCURRENCE_CONTRAST, .series = &series_matrix_of_3_rows_with_a_zero, .arguments = NULL, .expected = expected_lean_cooccurrence_0, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ANGULAR_SECOND_MOMENT, .series = &series_matrix_of_3_rows_with_a_zero, .arguments = NULL, .expected = expected_lean_cooccurrence_1, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_INVERSE_DIFFERENCE_MOMENT, .series = &series_matrix_of_3_rows_with_a_zero, .arguments = NULL, .expected = expected_lean_cooccurrence_2, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_COOCCURRENCE_CONTRAST, .series = &series_matrix_of_32_rows_cycle, .arguments = NULL, .expected = expected_lean_cooccurrence_3, .expected_count = 1, .tolerance = 2.2799999999999999e-13},
    {.feature = XTRACT_ANGULAR_SECOND_MOMENT, .series = &series_matrix_of_32_rows_cycle, .arguments = NULL, .expected = expected_lean_cooccurrence_4, .expected_count = 1, .tolerance = 3.4200000000000001e-13},
    {.feature = XTRACT_INVERSE_DIFFERENCE_MOMENT, .series = &series_matrix_of_32_rows_cycle, .arguments = NULL, .expected = expected_lean_cooccurrence_5, .expected_count = 1, .tolerance = 2.2799999999999999e-13},
    {.feature = XTRACT_COOCCURRENCE_CORRELATION, .series = &series_matrix_of_3_rows_with_a_zero, .arguments = NULL, .expected = expected_lean_cooccurrence_6, .expected_count = 1, .tolerance = 5.5599999999999996e-16},
    {.feature = XTRACT_COOCCURRENCE_CORRELATION, .series = &series_matrix_of_32_rows_with_a_ridge, .arguments = NULL, .expected = expected_lean_cooccurrence_7, .expected_count = 1, .tolerance = 1.57e-12},
    {.feature = XTRACT_COOCCURRENCE_MATRIX, .series = &series_levels_of_5_rows_of_5, .arguments = arguments_lean_cooccurrence_8, .expected = expected_lean_cooccurrence_8, .expected_count = 9, .tolerance = 0.0},
    {.feature = XTRACT_COOCCURRENCE_MATRIX, .series = &series_levels_of_30_rows_cycle, .arguments = arguments_lean_cooccurrence_9, .expected = expected_lean_cooccurrence_9, .expected_count = 16, .tolerance = 2.2300000000000002e-16},
};

static const xttest_reference_source source_lean_cooccurrence = {.id = "lean_cooccurrence", .name = "Theorems about the definitions of a co-occurrence matrix and the statistics of one, checked by Lean", .level = 3, .record_count = 10, .records = records_lean_cooccurrence};

static const double expected_lean_correlation_0[] = {0.63433504741654656};
static const double expected_lean_correlation_1[] = {-0.6937708059228459};
static const double expected_lean_correlation_2[] = {-0.39036002917941326, 0.0, 0.39036002917941326, 0.63433504741654656, -0.34156502553198659, -0.43915503282683993, 0.14638501094227999};
static const double expected_lean_correlation_3[] = {0.033450665792557184, -0.090256555989654583, 0.12213167092952452, -0.13907215257669528, 0.026843944149776255, 0.055131039920921478, -0.210044760524846, 0.40099755189359954, -0.142812430861436, -0.12485247513311468, 0.2715706833184392, -0.41728265734574499, 0.17628295653869094, 0.020535120777461394, -0.38630785717883914, 0.80199510378719907, -0.31907552751542917, -0.15944839427657476, 0.42100969570735386, -0.69549316211479473, 0.44014138463284175, -0.16169918120898508, -0.32774767716677489, 0.80199510378719907, -0.37677511252392476, 0.023911301176076889, 0.15801186261677172, -0.41728265734574499, 0.29070237224392709, -0.127103262065525, -0.15148458051278169, 0.40099755189359954, -0.20051201586993161, 0.058507220319536972, 0.0085728502278570422, -0.13907215257669528, 0.1412633598550124, -0.092507342922064917, 0.02477851614121147};
static const double expected_lean_correlation_4[] = {-2.0};
static const double expected_lean_correlation_5[] = {3.0};

static const xttest_reference_record records_lean_correlation[] = {
    {.feature = XTRACT_PEARSON_CORRELATION, .series = &series_two_frames_of_4_with_whole_means, .arguments = NULL, .expected = expected_lean_correlation_0, .expected_count = 1, .tolerance = 5.5599999999999996e-16},
    {.feature = XTRACT_PEARSON_CORRELATION, .series = &series_two_frames_of_500_for_correlation, .arguments = NULL, .expected = expected_lean_correlation_1, .expected_count = 1, .tolerance = 2.73e-13},
    {.feature = XTRACT_NORMALISED_CROSS_CORRELATION, .series = &series_two_frames_of_4_with_whole_means, .arguments = NULL, .expected = expected_lean_correlation_2, .expected_count = 7, .tolerance = 5.5599999999999996e-16},
    {.feature = XTRACT_NORMALISED_CROSS_CORRELATION, .series = &series_two_frames_of_20_for_correlation, .arguments = NULL, .expected = expected_lean_correlation_3, .expected_count = 39, .tolerance = 1.38e-14},
    {.feature = XTRACT_CROSS_CORRELATION_LAG, .series = &series_two_frames_of_8_with_equal_lags, .arguments = NULL, .expected = expected_lean_correlation_4, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_CROSS_CORRELATION_LAG, .series = &series_two_frames_of_52_three_apart, .arguments = NULL, .expected = expected_lean_correlation_5, .expected_count = 1, .tolerance = 0.0},
};

static const xttest_reference_source source_lean_correlation = {.id = "lean_correlation", .name = "Theorems about the definitions of the correlation of two frames, checked by Lean", .level = 3, .record_count = 6, .records = records_lean_correlation};

static const double parameters_lean_cqt_0[] = {32, 32.0, 1.0, 1, 4, 0.0};
static const double expected_lean_cqt_0[] = {2.2037056897779257, 4.3336294909202486, 5.6557685668979651, 4.3238721007277858, 1.0, 2.0, 4.0, 8.0};
static const double parameters_lean_cqt_1[] = {32, 32.0, 1.0, 1, 4, 0.01};
static const double expected_lean_cqt_1[] = {2.208825237063194, 4.3310019316305928, 5.6600824214124881, 4.3238721007277858, 1.0, 2.0, 4.0, 8.0};

static const xttest_reference_record records_lean_cqt[] = {
    {.feature = XTRACT_CQT, .series = &series_sixteen_complex_bins_for_the_constant_q_transform, .arguments = NULL, .parameters = parameters_lean_cqt_0, .expected = expected_lean_cqt_0, .expected_count = 8, .tolerance = 1.96e-13},
    {.feature = XTRACT_CQT, .series = &series_sixteen_complex_bins_for_the_constant_q_transform, .arguments = NULL, .parameters = parameters_lean_cqt_1, .expected = expected_lean_cqt_1, .expected_count = 8, .tolerance = 1.96e-13},
};

static const xttest_reference_source source_lean_cqt = {.id = "lean_cqt", .name = "Theorems about the definitions of the constant-Q transform, checked by Lean", .level = 3, .record_count = 2, .records = records_lean_cqt};

static const double parameters_lean_dct_0[] = {8};
static const double expected_lean_dct_0[] = {1.5, 3.3011894706849469, 0.01359823708767826, -1.4027553954303207, 0.35355339059327379, 1.1674159148200791, 6.4999857759804449, -1.1276371140818142};
static const double expected_lean_dct_1[] = {1.5, 3.3011894706849469, 0.01359823708767826, -1.4027553954303207, 0.35355339059327379, 1.1674159148200791, 6.4999857759804449, -1.1276371140818142};
static const double parameters_lean_dct_2[] = {16};
static const double expected_lean_dct_2[] = {1.8999999999999999, -2.8927233815550775, 1.9310577753261924, -3.7603861549351811, -3.7879060832962756, -0.25443445915867957, 0.94351137400674978, 0.74520319014993053, -2.8991378028648449, -1.9760664326616204, -1.4120645594789352, 2.3778824374371683, -1.5690020726968681, -2.8919577713835403, -9.7080830154740489, 3.0379268475276939};

static const xttest_reference_record records_lean_dct[] = {
    {.feature = XTRACT_DCT, .series = &series_eight_quarters_for_the_cosine_transform, .arguments = NULL, .parameters = parameters_lean_dct_0, .expected = expected_lean_dct_0, .expected_count = 8, .tolerance = 7.4399999999999994e-15},
    {.feature = XTRACT_DCT, .series = &series_eight_quarters_for_the_cosine_transform, .arguments = NULL, .expected = expected_lean_dct_1, .expected_count = 8, .tolerance = 7.4399999999999994e-15},
    {.feature = XTRACT_DCT, .series = &series_sixteen_hundredths_for_the_cosine_transform, .arguments = NULL, .parameters = parameters_lean_dct_2, .expected = expected_lean_dct_2, .expected_count = 16, .tolerance = 1.81e-14},
};

static const xttest_reference_source source_lean_dct = {.id = "lean_dct", .name = "Theorems about the definitions of the cosine transform, checked by Lean", .level = 3, .record_count = 3, .records = records_lean_dct};

static const double arguments_lean_divergence_0[] = {9.9999999999999995e-07};
static const double expected_lean_divergence_0[] = {20.224348053206477};
static const double arguments_lean_divergence_1[] = {0.0};
static const double expected_lean_divergence_1[] = {6.5046623550190281};
static const double expected_lean_divergence_2[] = {12.759159976074798};
static const double expected_lean_divergence_3[] = {0.67061296754870503};
static const double arguments_lean_divergence_4[] = {0.0};
static const double expected_lean_divergence_4[] = {0.0};
static const double expected_lean_divergence_5[] = {0.0};
static const double expected_lean_divergence_6[] = {0.0};
static const double expected_lean_divergence_7[] = {0.45301719010616226};

static const xttest_reference_record records_lean_divergence[] = {
    {.feature = XTRACT_MODIFIED_KULLBACK_LEIBLER, .series = &series_two_frames_of_8_with_a_rise_from_below_0, .arguments = arguments_lean_divergence_0, .expected = expected_lean_divergence_0, .expected_count = 1, .tolerance = 1.2300000000000001e-15},
    {.feature = XTRACT_MODIFIED_KULLBACK_LEIBLER, .series = &series_two_frames_of_6_above_0, .arguments = arguments_lean_divergence_1, .expected = expected_lean_divergence_1, .expected_count = 1, .tolerance = 1.0000000000000001e-15},
    {.feature = XTRACT_ITAKURA_SAITO_DIVERGENCE, .series = &series_two_frames_of_6_above_0, .arguments = NULL, .expected = expected_lean_divergence_2, .expected_count = 1, .tolerance = 8.8900000000000005e-16},
    {.feature = XTRACT_KULLBACK_LEIBLER_DIVERGENCE, .series = &series_two_frames_of_6_above_0, .arguments = NULL, .expected = expected_lean_divergence_3, .expected_count = 1, .tolerance = 3.6700000000000001e-15},
    {.feature = XTRACT_MODIFIED_KULLBACK_LEIBLER, .series = &series_two_frames_of_4_the_first_at_0, .arguments = arguments_lean_divergence_4, .expected = expected_lean_divergence_4, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ITAKURA_SAITO_DIVERGENCE, .series = &series_two_equal_frames_of_4, .arguments = NULL, .expected = expected_lean_divergence_5, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_KULLBACK_LEIBLER_DIVERGENCE, .series = &series_two_equal_frames_of_4, .arguments = NULL, .expected = expected_lean_divergence_6, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_KULLBACK_LEIBLER_DIVERGENCE, .series = &series_two_frames_of_6_with_empty_places, .arguments = NULL, .expected = expected_lean_divergence_7, .expected_count = 1, .tolerance = 3.2199999999999999e-15},
};

static const xttest_reference_source source_lean_divergence = {.id = "lean_divergence", .name = "Theorems about the definitions of the modified Kullback-Leibler, the Itakura-Saito and the Kullback-Leibler divergence of two frames, checked by Lean", .level = 3, .record_count = 8, .records = records_lean_divergence};

static const double expected_lean_eigenvalues_0[] = {2.8512812094883317, 0.89871879051166825};
static const double expected_lean_eigenvalues_1[] = {4.9318424049386813, 2.628197290191435, 1.139960304869883};

static const xttest_reference_record records_lean_eigenvalues[] = {
    {.feature = XTRACT_PRINCIPAL_VARIANCES, .series = &series_covariances_of_2_series_in_quarters, .arguments = NULL, .expected = expected_lean_eigenvalues_0, .expected_count = 2, .tolerance = 7.7800000000000002e-16},
    {.feature = XTRACT_PRINCIPAL_VARIANCES, .series = &series_covariances_of_3_series_in_tenths, .arguments = NULL, .expected = expected_lean_eigenvalues_1, .expected_count = 3, .tolerance = 2.9999999999999998e-15},
};

static const xttest_reference_source source_lean_eigenvalues = {.id = "lean_eigenvalues", .name = "Theorems about the definitions of the principal variances of a matrix, checked by Lean", .level = 3, .record_count = 2, .records = records_lean_eigenvalues};

static const double arguments_lean_entropy_0[] = {2.0, 0.25};
static const double expected_lean_entropy_0[] = {0.11247798342669028};
static const double arguments_lean_entropy_1[] = {2.0, 0.25};
static const double expected_lean_entropy_1[] = {0.098475814283788446};
static const int arguments_lean_entropy_2[] = {3, 1};
static const double expected_lean_entropy_2[] = {0.61314719276545837};
static const double arguments_lean_entropy_3[] = {1.0, 0.5};
static const double expected_lean_entropy_3[] = {0.81093021621632877};
static const double arguments_lean_entropy_4[] = {1.0, 0.5};
static const double expected_lean_entropy_4[] = {0.59222472789705072};
static const int arguments_lean_entropy_5[] = {4, 2};
static const double expected_lean_entropy_5[] = {0.5637914160289369};
static const int arguments_lean_entropy_6[] = {3, 1};
static const double expected_lean_entropy_6[] = {0.0};
static const double expected_lean_entropy_7[] = {0.69236674792749886};
static const double expected_lean_entropy_8[] = {1.0};
static const double expected_lean_entropy_9[] = {0.0};

static const xttest_reference_record records_lean_entropy[] = {
    {.feature = XTRACT_SAMPLE_ENTROPY, .series = &series_twenty_tenths_for_templates, .arguments = arguments_lean_entropy_0, .expected = expected_lean_entropy_0, .expected_count = 1, .tolerance = 1.5599999999999999e-15},
    {.feature = XTRACT_APPROXIMATE_ENTROPY, .series = &series_twenty_tenths_for_templates, .arguments = arguments_lean_entropy_1, .expected = expected_lean_entropy_1, .expected_count = 1, .tolerance = 3.9400000000000001e-14},
    {.feature = XTRACT_PERMUTATION_ENTROPY, .series = &series_twenty_tenths_for_templates, .arguments = arguments_lean_entropy_2, .expected = expected_lean_entropy_2, .expected_count = 1, .tolerance = 1.6699999999999999e-15},
    {.feature = XTRACT_SAMPLE_ENTROPY, .series = &series_twelve_quarters_for_templates, .arguments = arguments_lean_entropy_3, .expected = expected_lean_entropy_3, .expected_count = 1, .tolerance = 7.7800000000000002e-16},
    {.feature = XTRACT_APPROXIMATE_ENTROPY, .series = &series_twelve_quarters_for_templates, .arguments = arguments_lean_entropy_4, .expected = expected_lean_entropy_4, .expected_count = 1, .tolerance = 4.6699999999999998e-15},
    {.feature = XTRACT_PERMUTATION_ENTROPY, .series = &series_twelve_quarters_for_templates, .arguments = arguments_lean_entropy_5, .expected = expected_lean_entropy_5, .expected_count = 1, .tolerance = 1.8899999999999999e-15},
    {.feature = XTRACT_PERMUTATION_ENTROPY, .series = &series_six_rising_values_for_patterns, .arguments = arguments_lean_entropy_6, .expected = expected_lean_entropy_6, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_ENTROPY, .series = &series_eight_powers_two_of_0, .arguments = NULL, .expected = expected_lean_entropy_7, .expected_count = 1, .tolerance = 2.3400000000000002e-15},
    {.feature = XTRACT_SPECTRAL_ENTROPY, .series = &series_six_equal_powers, .arguments = NULL, .expected = expected_lean_entropy_8, .expected_count = 1, .tolerance = 1.6699999999999999e-15},
    {.feature = XTRACT_SPECTRAL_ENTROPY, .series = &series_eight_powers_one_above_0, .arguments = NULL, .expected = expected_lean_entropy_9, .expected_count = 1, .tolerance = 0.0},
};

static const xttest_reference_source source_lean_entropy = {.id = "lean_entropy", .name = "Theorems about the definitions of the sample entropy, the approximate entropy, the spectral entropy and the permutation entropy, checked by Lean", .level = 3, .record_count = 10, .records = records_lean_entropy};

static const double parameters_lean_filterbank_0[] = {64, 44100.0, 0, 20.0, 20000.0, 13};
static const double expected_lean_filterbank_0[] = {-33.745016605574854, 0.077563065464305095, 1.0003927406767119, 0.60534834109011204, 0.73469540524485688, 0.678378285477098, 0.33153562042813012, 1.5902815111084903, 1.3461522583731327, 1.5896667928903041, 2.0219649640586286, 2.2285191444045278, 2.2986367835423032};
static const double parameters_lean_filterbank_1[] = {64, 44100.0, 1, 20.0, 20000.0, 13};
static const double expected_lean_filterbank_1[] = {-35.523066043760927, -0.16233963219593486, 0.52058734535623197, -0.11435975189060786, -0.22491538539610301, -0.52113520282410175, -1.1078805655333097, -0.089037372513189481, -0.57306932290878698, -0.56945748605185553, -0.3770620125437712, -0.41041052985811194, -0.58019558838057617};
static const double parameters_lean_filterbank_2[] = {64, 16000.0, 1, 0.0, 8000.0, 6};
static const double expected_lean_filterbank_2[] = {1.5633616734053457, 1.1292608409970732, 1.0966886798039601, 0.96843366992958146, 1.1301807127128149, 1.0313573777344864};
static const double parameters_lean_filterbank_3[] = {64, 44100.0, 0, 20.0, 20000.0, 13};
static const double expected_lean_filterbank_3[] = {-19.241881692816253, -39.787885665966293, -31.521705188982903, -32.434741721222771, -31.077515692216867, -28.935143540885132, -25.330369370685361, -21.817843333760472, -19.825236172145569, -15.70679781276935, -10.38958943470654, -7.256944666441167, -4.562989750821397};
static const double parameters_lean_filterbank_4[] = {64, 16000.0, 1, 0.0, 8000.0, 6};
static const double expected_lean_filterbank_4[] = {6.9192829545832621, 0.54642108054248684, 0.45864419717828958, 0.28614430541393965, 0.070479146726798655, 0.2622281177126155};
static const double parameters_lean_filterbank_5[] = {64, 44100.0, 0, 20.0, 20000.0, 13};
static const double expected_lean_filterbank_5[] = {0.0, 689.0625, 689.0625, 1378.125, 1618.3142055020737, 2568.2711375295662, 3122.8206719495174, 3977.6514242037829, 5696.5486039855969, 7516.7279697917074, 9619.2941426126454, 12411.909613851449, 15703.652130215887};
static const double parameters_lean_filterbank_6[] = {64, 16000.0, 1, 0.0, 8000.0, 6};
static const double expected_lean_filterbank_6[] = {326.74773444978274, 853.74598274116374, 1343.5218308757312, 2406.2610287191833, 3781.3244752504461, 5547.146759777801};
static const double parameters_lean_filterbank_7[] = {64, 44100.0, 0, 20.0, 20000.0, 13};
static const double expected_lean_filterbank_7[] = {0.0, -15.987828725554367, -15.987828725554367, -15.987828725554367, 0.9164999904086939, 0.50826899229964262, 0.66868030473548479, 1.145634682948214, 1.6086378086584474, 1.2208155211271521, 2.0339979690042114, 1.7284502399239265, 1.8439176096430487};
static const double parameters_lean_filterbank_8[] = {64, 16000.0, 1, 0.0, 8000.0, 6};
static const double expected_lean_filterbank_8[] = {1.8771144559052682, 0.95403376348824309, 0.32990993024626736, -0.46090698372603772, -0.890620264433719, -1.6779376380512672};
static const double parameters_lean_filterbank_9[] = {64, 44100.0, 20.0, 20000.0, 13};
static const double expected_lean_filterbank_9[] = {-1.8168682814211832, -9.9999074685429399, -12.96075889643371, -5.3472571342020316, -2.8148151196407243, 0.74734473847300142, 0.61225611698980054, -1.228823273288113, 0.4059732837786012, -0.26052133966227387, 0.7204378318078597, 1.664521225098138, 1.9844707378755713};
static const double parameters_lean_filterbank_10[] = {64, 16000.0, 0.0, 8000.0, 6};
static const double expected_lean_filterbank_10[] = {-0.10536047271489168, 1.1764216690416587, 0.65200187020319689, 1.0471457845915404, 1.6546341191989473, 1.0882507390121585};
static const double parameters_lean_filterbank_11[] = {64, 44100.0, 20.0, 20000.0, 13};
static const double expected_lean_filterbank_11[] = {-28.293947579168002, -30.336434246255383, -8.5584785470508837, 0.37224558723132878, 14.943455541787966, 15.320380635439518, 10.817146142890609, 5.9481264968644583, 4.333569971763203, 4.1610083117521697, -1.9413018734995506, -4.4862943656348744, -0.83302124119328924};
static const double parameters_lean_filterbank_12[] = {64, 16000.0, 0.0, 8000.0, 6};
static const double expected_lean_filterbank_12[] = {5.51309370933261, -1.5933579329094629, -0.62029709408710931, -0.22645437414984215, -1.4900368276946039, -0.35246175969746274};

static const xttest_reference_record records_lean_filterbank[] = {
    {.feature = XTRACT_MEL_SPECTROGRAM, .series = &series_thirty_two_powers_for_the_mel_filterbank, .arguments = NULL, .parameters = parameters_lean_filterbank_0, .expected = expected_lean_filterbank_0, .expected_count = 13, .tolerance = 2.45e-15},
    {.feature = XTRACT_MEL_SPECTROGRAM, .series = &series_thirty_two_powers_for_the_mel_filterbank, .arguments = NULL, .parameters = parameters_lean_filterbank_1, .expected = expected_lean_filterbank_1, .expected_count = 13, .tolerance = 2.89e-15},
    {.feature = XTRACT_MEL_SPECTROGRAM, .series = &series_thirty_two_powers_for_the_mel_filterbank, .arguments = NULL, .parameters = parameters_lean_filterbank_2, .expected = expected_lean_filterbank_2, .expected_count = 6, .tolerance = 2.9899999999999998e-14},
    {.feature = XTRACT_MFCC, .series = &series_thirty_two_powers_for_the_mel_filterbank, .arguments = NULL, .parameters = parameters_lean_filterbank_3, .expected = expected_lean_filterbank_3, .expected_count = 13, .tolerance = 1.8399999999999999e-14},
    {.feature = XTRACT_MFCC, .series = &series_thirty_two_powers_for_the_mel_filterbank, .arguments = NULL, .parameters = parameters_lean_filterbank_4, .expected = expected_lean_filterbank_4, .expected_count = 6, .tolerance = 2.79e-14},
    {.feature = XTRACT_SPECTRAL_SUBBAND_CENTROIDS, .series = &series_thirty_two_amplitudes_and_bins_at_44100_hz, .arguments = NULL, .parameters = parameters_lean_filterbank_5, .expected = expected_lean_filterbank_5, .expected_count = 13, .tolerance = 1.18e-13},
    {.feature = XTRACT_SPECTRAL_SUBBAND_CENTROIDS, .series = &series_thirty_two_amplitudes_and_bins_at_16000_hz, .arguments = NULL, .parameters = parameters_lean_filterbank_6, .expected = expected_lean_filterbank_6, .expected_count = 6, .tolerance = 6.4199999999999994e-14},
    {.feature = XTRACT_MMBSES, .series = &series_thirty_two_complex_bins_for_the_mel_filterbank, .arguments = NULL, .parameters = parameters_lean_filterbank_7, .expected = expected_lean_filterbank_7, .expected_count = 13, .tolerance = 3.07e-13},
    {.feature = XTRACT_MMBSES, .series = &series_thirty_two_complex_bins_for_the_mel_filterbank, .arguments = NULL, .parameters = parameters_lean_filterbank_8, .expected = expected_lean_filterbank_8, .expected_count = 6, .tolerance = 1.4399999999999999e-13},
    {.feature = XTRACT_GAMMATONE_SPECTROGRAM, .series = &series_thirty_two_powers_for_the_mel_filterbank, .arguments = NULL, .parameters = parameters_lean_filterbank_9, .expected = expected_lean_filterbank_9, .expected_count = 13, .tolerance = 1.1400000000000001e-14},
    {.feature = XTRACT_GAMMATONE_SPECTROGRAM, .series = &series_thirty_two_powers_for_the_mel_filterbank, .arguments = NULL, .parameters = parameters_lean_filterbank_10, .expected = expected_lean_filterbank_10, .expected_count = 6, .tolerance = 7.2899999999999997e-14},
    {.feature = XTRACT_GFCC, .series = &series_thirty_two_powers_for_the_mel_filterbank, .arguments = NULL, .parameters = parameters_lean_filterbank_11, .expected = expected_lean_filterbank_11, .expected_count = 13, .tolerance = 3.8399999999999999e-14},
    {.feature = XTRACT_GFCC, .series = &series_thirty_two_powers_for_the_mel_filterbank, .arguments = NULL, .parameters = parameters_lean_filterbank_12, .expected = expected_lean_filterbank_12, .expected_count = 6, .tolerance = 4.8999999999999999e-14},
};

static const xttest_reference_source source_lean_filterbank = {.id = "lean_filterbank", .name = "Theorems about the definitions of the features of a filterbank, checked by Lean", .level = 3, .record_count = 13, .records = records_lean_filterbank};

static const double expected_lean_flatness_0[] = {0.69608597141635797};
static const double expected_lean_flatness_1[] = {1.0};
static const double expected_lean_flatness_2[] = {0.0};
static const double expected_lean_flatness_3[] = {0.74524656533050049};
static const double arguments_lean_flatness_4[] = {0.37};
static const double expected_lean_flatness_4[] = {-4.3179827593300502};
static const double arguments_lean_flatness_5[] = {0.0};
static const double expected_lean_flatness_5[] = {-416.98970004336019};
static const double arguments_lean_flatness_6[] = {-7.2999999999999998};
static const double expected_lean_flatness_6[] = {0.12166666666666666};
static const double arguments_lean_flatness_7[] = {-75.0};
static const double expected_lean_flatness_7[] = {1.0};

static const xttest_reference_record records_lean_flatness[] = {
    {.feature = XTRACT_FLATNESS, .series = &series_eight_coefficients_about_1, .arguments = NULL, .expected = expected_lean_flatness_0, .expected_count = 1, .tolerance = 2.67e-15},
    {.feature = XTRACT_FLATNESS, .series = &series_eight_equal_coefficients, .arguments = NULL, .expected = expected_lean_flatness_1, .expected_count = 1, .tolerance = 3.11e-15},
    {.feature = XTRACT_FLATNESS, .series = &series_eight_coefficients_one_of_0, .arguments = NULL, .expected = expected_lean_flatness_2, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_FLATNESS, .series = &series_coefficients_cycle_of_64, .arguments = NULL, .expected = expected_lean_flatness_3, .expected_count = 1, .tolerance = 1.3499999999999999e-14},
    {.feature = XTRACT_FLATNESS_DB, .series = NULL, .arguments = arguments_lean_flatness_4, .expected = expected_lean_flatness_4, .expected_count = 1, .tolerance = 6.6699999999999999e-16},
    {.feature = XTRACT_FLATNESS_DB, .series = NULL, .arguments = arguments_lean_flatness_5, .expected = expected_lean_flatness_5, .expected_count = 1, .tolerance = 7.7800000000000002e-16},
    {.feature = XTRACT_TONALITY, .series = NULL, .arguments = arguments_lean_flatness_6, .expected = expected_lean_flatness_6, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_TONALITY, .series = NULL, .arguments = arguments_lean_flatness_7, .expected = expected_lean_flatness_7, .expected_count = 1, .tolerance = 0.0},
};

static const xttest_reference_source source_lean_flatness = {.id = "lean_flatness", .name = "Theorems about the definitions of the flatness in decibels and the tonality of a spectrum, checked by Lean", .level = 3, .record_count = 8, .records = records_lean_flatness};

static const double expected_lean_fourier_0[] = {0.34375, 0.21717960838455727, 0.125, -0.092179608384557271, 0.0, -0.20645630368119416, 0.40625, -0.45645630368119416};
static const double expected_lean_fourier_1[] = {0.044062499999999998, 0.013498329991635147, -0.02873917254473286, -0.11254400937038914, -0.067319827586988304, 0.091486393437260685, 0.053652970518443546, -0.012317805254982809, 0.090312500000000004, 0.04031007219009522, -0.20577607653073729, 0.04687102740495773, 0.17044482758698831, 0.30107813768985359, -0.04913772144297341, -0.11588214608843042, 0.0, 0.010134005795365388, -0.018042311646363867, -0.046856934811333163, 0.025565340981559388, -0.14066744478550391, 0.036699004731528588, 0.091958213876285597, 0.014375000000000002, -0.027428428361441909, 0.066078468903363843, 0.285546325809591, -0.1369346590184406, 0.2927775158246485, 0.1275871525254714, -0.063331956401475362};
static const int arguments_lean_fourier_2[] = {4};
static const double expected_lean_fourier_2[] = {0.011410197270235813, 0.05984624291557792};
static const int arguments_lean_fourier_3[] = {8};
static const double expected_lean_fourier_3[] = {0.0058130315276948659, 0.55992489884204855, 0.70237183770604894, 0.24105257493798343};
static const double arguments_lean_fourier_4[] = {8000};
static const double expected_lean_fourier_4[] = {245.00456469120894};
static const double arguments_lean_fourier_5[] = {44100};
static const double expected_lean_fourier_5[] = {8474.6653231610762};

static const xttest_reference_record records_lean_fourier[] = {
    {.feature = XTRACT_SPECTRUM, .series = &series_eight_quarters_for_the_transform, .arguments = NULL, .expected = expected_lean_fourier_0, .expected_count = 8, .tolerance = 1.8899999999999999e-15},
    {.feature = XTRACT_SPECTRUM, .series = &series_thirty_two_hundredths_for_the_transform, .arguments = NULL, .expected = expected_lean_fourier_1, .expected_count = 32, .tolerance = 4.8900000000000002e-15},
    {.feature = XTRACT_COHERENCE, .series = &series_two_frames_of_eight_for_coherence, .arguments = arguments_lean_fourier_2, .expected = expected_lean_fourier_2, .expected_count = 2, .tolerance = 5.1999999999999999e-14},
    {.feature = XTRACT_COHERENCE, .series = &series_two_frames_of_thirty_two_for_coherence, .arguments = arguments_lean_fourier_3, .expected = expected_lean_fourier_3, .expected_count = 4, .tolerance = 9.2800000000000006e-14},
    {.feature = XTRACT_FAILSAFE_F0, .series = &series_thirty_two_hundredths_of_period_24_6, .arguments = arguments_lean_fourier_4, .expected = expected_lean_fourier_4, .expected_count = 1, .tolerance = 2.11e-15},
    {.feature = XTRACT_FAILSAFE_F0, .series = &series_thirty_two_hundredths_of_period_5_3, .arguments = arguments_lean_fourier_5, .expected = expected_lean_fourier_5, .expected_count = 1, .tolerance = 5.5599999999999996e-16},
};

static const xttest_reference_source source_lean_fourier = {.id = "lean_fourier", .name = "Theorems about the definitions of the spectrum, the coherence and the fallback fundamental frequency of a series, checked by Lean", .level = 3, .record_count = 6, .records = records_lean_fourier};

static const double expected_lean_fractal_0[] = {1.0875263190042239};
static const double expected_lean_fractal_1[] = {2.133045059294751};
static const int arguments_lean_fractal_2[] = {3};
static const double expected_lean_fractal_2[] = {1.6402172266128812};
static const double expected_lean_fractal_3[] = {1.0};
static const double expected_lean_fractal_4[] = {1.0};
static const double expected_lean_fractal_5[] = {1.0383345112830644};
static const double expected_lean_fractal_6[] = {4.7800035549070783};
static const int arguments_lean_fractal_7[] = {10};
static const double expected_lean_fractal_7[] = {2.0216470548611531};

static const xttest_reference_record records_lean_fractal[] = {
    {.feature = XTRACT_PETROSIAN_FRACTAL_DIMENSION, .series = &series_sixteen_values_with_a_level_step, .arguments = NULL, .expected = expected_lean_fractal_0, .expected_count = 1, .tolerance = 1.4500000000000001e-15},
    {.feature = XTRACT_KATZ_FRACTAL_DIMENSION, .series = &series_sixteen_values_with_a_level_step, .arguments = NULL, .expected = expected_lean_fractal_1, .expected_count = 1, .tolerance = 2.11e-15},
    {.feature = XTRACT_HIGUCHI_FRACTAL_DIMENSION, .series = &series_sixteen_values_with_a_level_step, .arguments = arguments_lean_fractal_2, .expected = expected_lean_fractal_2, .expected_count = 1, .tolerance = 1.5299999999999999e-14},
    {.feature = XTRACT_PETROSIAN_FRACTAL_DIMENSION, .series = &series_eight_rising_values, .arguments = NULL, .expected = expected_lean_fractal_3, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_KATZ_FRACTAL_DIMENSION, .series = &series_eight_rising_values, .arguments = NULL, .expected = expected_lean_fractal_4, .expected_count = 1, .tolerance = 1.4500000000000001e-15},
    {.feature = XTRACT_PETROSIAN_FRACTAL_DIMENSION, .series = &series_tenths_with_turns_cycle_of_120, .arguments = NULL, .expected = expected_lean_fractal_5, .expected_count = 1, .tolerance = 1.3400000000000001e-15},
    {.feature = XTRACT_KATZ_FRACTAL_DIMENSION, .series = &series_tenths_with_turns_cycle_of_120, .arguments = NULL, .expected = expected_lean_fractal_6, .expected_count = 1, .tolerance = 8.3299999999999993e-15},
    {.feature = XTRACT_HIGUCHI_FRACTAL_DIMENSION, .series = &series_tenths_with_turns_cycle_of_120, .arguments = arguments_lean_fractal_7, .expected = expected_lean_fractal_7, .expected_count = 1, .tolerance = 3.17e-14},
};

static const xttest_reference_source source_lean_fractal = {.id = "lean_fractal", .name = "Theorems about the definitions of the Petrosian, the Katz and the Higuchi fractal dimension, checked by Lean", .level = 3, .record_count = 8, .records = records_lean_fractal};

static const int arguments_lean_grid_0[] = {4};
static const double expected_lean_grid_0[] = {16.0, 20.75, 17.5, 44.25, 21.0, 28.5, 107.75, 40.0, 34.5, 50.5};
static const int arguments_lean_grid_1[] = {4};
static const double expected_lean_grid_1[] = {16.0, 17.33984375, -1.6953125, 9.359375, 5.3880615234375, -4.001220703125, 1.24755859375, -1.1455078125};
static const int arguments_lean_grid_2[] = {32};
static const double expected_lean_grid_2[] = {440.0, 6688.0, 6386.5, 139128.0, 97088.5, 125661.0, 3253888.0, 2020998.5, 1910477.0, 2780818.0};
static const int arguments_lean_grid_3[] = {32};
static const double expected_lean_grid_3[] = {440.0, 37470.400000000001, 13.700000000000005, 32962.403977272726, 42.240000000000002, 1170.72, 32.095227272727271, -6.4602311466942153};
static const double expected_lean_grid_4[] = {0.068359375, -0.0068359375, 0.0361328125, 0.00537109375, 0.0, 0.001220703125, -0.0009765625};
static const double expected_lean_grid_5[] = {0.19370092975206613, -0.0041955061983471077, 0.17019679752066114, 0.00029567928823260459, -0.00015767099584038035, 7.6557727013547161e-05, -2.3541070127034768e-05};
static const double expected_lean_grid_6[] = {0.75, 0.125, 0.00390625, 0.34765625, -0.0127410888671875, -0.1162109375, 0.0013427734375};
static const double expected_lean_grid_7[] = {0.29999999999999999, 0.0070759999999999998, 0.0011890000000000002, 0.0068450000000000004, 1.6977437000000002e-05, -0.00018730399999999993, 9.6487159999999967e-06};

static const xttest_reference_record records_lean_grid[] = {
    {.feature = XTRACT_GRID_MOMENTS, .series = &series_grid_of_3_rows_of_4, .arguments = arguments_lean_grid_0, .expected = expected_lean_grid_0, .expected_count = 10, .tolerance = 0.0},
    {.feature = XTRACT_GRID_CENTRAL_MOMENTS, .series = &series_grid_of_3_rows_of_4, .arguments = arguments_lean_grid_1, .expected = expected_lean_grid_1, .expected_count = 8, .tolerance = 0.0},
    {.feature = XTRACT_GRID_MOMENTS, .series = &series_grid_of_30_rows_cycle, .arguments = arguments_lean_grid_2, .expected = expected_lean_grid_2, .expected_count = 10, .tolerance = 7.4399999999999994e-15},
    {.feature = XTRACT_GRID_CENTRAL_MOMENTS, .series = &series_grid_of_30_rows_cycle, .arguments = arguments_lean_grid_3, .expected = expected_lean_grid_3, .expected_count = 8, .tolerance = 7.1599999999999998e-13},
    {.feature = XTRACT_NORMALISED_MOMENTS, .series = &series_central_moments_of_a_sum_of_16, .arguments = NULL, .expected = expected_lean_grid_4, .expected_count = 7, .tolerance = 0.0},
    {.feature = XTRACT_NORMALISED_MOMENTS, .series = &series_central_moments_in_decimal, .arguments = NULL, .expected = expected_lean_grid_5, .expected_count = 7, .tolerance = 3.34e-16},
    {.feature = XTRACT_HU_MOMENTS, .series = &series_moments_in_powers_of_two, .arguments = NULL, .expected = expected_lean_grid_6, .expected_count = 7, .tolerance = 0.0},
    {.feature = XTRACT_HU_MOMENTS, .series = &series_moments_in_decimal, .arguments = NULL, .expected = expected_lean_grid_7, .expected_count = 7, .tolerance = 2.2300000000000002e-16},
};

static const xttest_reference_source source_lean_grid = {.id = "lean_grid", .name = "Theorems about the definitions of the moments of a grid and the invariants of Hu, checked by Lean", .level = 3, .record_count = 8, .records = records_lean_grid};

static const double arguments_lean_harmonic_product_0[] = {3.0};
static const double expected_lean_harmonic_product_0[] = {178.06373582358589};
static const double arguments_lean_harmonic_product_1[] = {2.0};
static const double expected_lean_harmonic_product_1[] = {177.13846796968429};
static const double arguments_lean_harmonic_product_2[] = {3.0};
static const double expected_lean_harmonic_product_2[] = {43.06640625};
static const double arguments_lean_harmonic_product_3[] = {2.0};
static const double expected_lean_harmonic_product_3[] = {129.19921875};

static const xttest_reference_record records_lean_harmonic_product[] = {
    {.feature = XTRACT_HPS, .series = &series_peaks_at_bins_4_8_and_12, .arguments = arguments_lean_harmonic_product_0, .expected = expected_lean_harmonic_product_0, .expected_count = 1, .tolerance = 3.34e-16},
    {.feature = XTRACT_HPS, .series = &series_a_peak_at_half_the_chosen_bin, .arguments = arguments_lean_harmonic_product_1, .expected = expected_lean_harmonic_product_1, .expected_count = 1, .tolerance = 4.4500000000000003e-16},
    {.feature = XTRACT_HPS, .series = &series_eight_bins_falling_from_bin_1, .arguments = arguments_lean_harmonic_product_2, .expected = expected_lean_harmonic_product_2, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_HPS, .series = &series_a_peak_with_equal_neighbours, .arguments = arguments_lean_harmonic_product_3, .expected = expected_lean_harmonic_product_3, .expected_count = 1, .tolerance = 0.0},
};

static const xttest_reference_source source_lean_harmonic_product = {.id = "lean_harmonic_product", .name = "Theorems about the definitions of the fundamental of a spectrum by its harmonic product, checked by Lean", .level = 3, .record_count = 4, .records = records_lean_harmonic_product};

static const double arguments_lean_harmonicity_0[] = {100.0};
static const double expected_lean_harmonicity_0[] = {0.22696629213483147};
static const double arguments_lean_harmonicity_1[] = {110.0};
static const double expected_lean_harmonicity_1[] = {0.071219088861877958};
static const double arguments_lean_harmonicity_2[] = {100.0, 0.14999999999999999};
static const double expected_lean_harmonicity_2[] = {0.29729729729729731};
static const double arguments_lean_harmonicity_3[] = {110.0, 0.10000000000000001};
static const double expected_lean_harmonicity_3[] = {0.47524790677933404};

static const xttest_reference_record records_lean_harmonicity[] = {
    {.feature = XTRACT_SPECTRAL_INHARMONICITY, .series = &series_peaks_about_100_hz, .arguments = arguments_lean_harmonicity_0, .expected = expected_lean_harmonicity_0, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_SPECTRAL_INHARMONICITY, .series = &series_stretched_partials_of_110_hz, .arguments = arguments_lean_harmonicity_1, .expected = expected_lean_harmonicity_1, .expected_count = 1, .tolerance = 3.3400000000000002e-14},
    {.feature = XTRACT_NOISINESS, .series = &series_peaks_two_to_a_harmonic, .arguments = arguments_lean_harmonicity_2, .expected = expected_lean_harmonicity_2, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_NOISINESS, .series = &series_stretched_partials_of_110_hz, .arguments = arguments_lean_harmonicity_3, .expected = expected_lean_harmonicity_3, .expected_count = 1, .tolerance = 2.23e-14},
};

static const xttest_reference_source source_lean_harmonicity = {.id = "lean_harmonicity", .name = "Theorems about the definitions of the features that measure partials against a fundamental, checked by Lean", .level = 3, .record_count = 4, .records = records_lean_harmonicity};

static const double arguments_lean_harmonics_0[] = {200.0, 0.20000000000000001};
static const double expected_lean_harmonics_0[] = {0.0, 0.0, 4.125, 0.0, 2.0, 0.0, 0.0, 0.0, -1.0, -1.0, 225.0, -1.0, 400.0, -1.0, 600.0, -1.0};
static const double arguments_lean_harmonics_1[] = {0.26300000000000001, 0.25};
static const double expected_lean_harmonics_1[] = {0.0, 0.0, 0.0, 0.0, 0.95937499999999998, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.0, 0.0, 0.0, 0.0, 0.0, 0.8041666666666667, 0.0, 0.0, -1.0, -1.0, -1.0, -1.0, 0.19375000000000001, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, 0.55000000000000004, -1.0, -1.0, -1.0, -1.0, -1.0, 0.84583333333333333, -1.0, -1.0};

static const xttest_reference_record records_lean_harmonics[] = {
    {.feature = XTRACT_HARMONIC_SPECTRUM, .series = &series_eight_elements_100_apart, .arguments = arguments_lean_harmonics_0, .expected = expected_lean_harmonics_0, .expected_count = 16, .tolerance = 0.0},
    {.feature = XTRACT_HARMONIC_SPECTRUM, .series = &series_twenty_elements_in_decimal, .arguments = arguments_lean_harmonics_1, .expected = expected_lean_harmonics_1, .expected_count = 40, .tolerance = 2.2300000000000002e-16},
};

static const xttest_reference_source source_lean_harmonics = {.id = "lean_harmonics", .name = "Theorems about the definitions of the harmonics of a spectrum, checked by Lean", .level = 3, .record_count = 2, .records = records_lean_harmonics};

static const double expected_lean_hjorth_0[] = {9.1875};
static const double expected_lean_hjorth_1[] = {1.9625820865585808};
static const double expected_lean_hjorth_2[] = {1.066378823230508};
static const double expected_lean_hjorth_3[] = {0.087148437499999995};
static const double expected_lean_hjorth_4[] = {1.6750808495966272};
static const double expected_lean_hjorth_5[] = {1.0633472396422055};

static const xttest_reference_record records_lean_hjorth[] = {
    {.feature = XTRACT_HJORTH_ACTIVITY, .series = &series_running_means_in_binary, .arguments = NULL, .expected = expected_lean_hjorth_0, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_HJORTH_MOBILITY, .series = &series_running_means_in_binary, .arguments = NULL, .expected = expected_lean_hjorth_1, .expected_count = 1, .tolerance = 1.5599999999999999e-15},
    {.feature = XTRACT_HJORTH_COMPLEXITY, .series = &series_running_means_in_binary, .arguments = NULL, .expected = expected_lean_hjorth_2, .expected_count = 1, .tolerance = 4.0000000000000003e-15},
    {.feature = XTRACT_HJORTH_ACTIVITY, .series = &series_tenths_cycle_for_hjorth, .arguments = NULL, .expected = expected_lean_hjorth_3, .expected_count = 1, .tolerance = 9.6500000000000003e-13},
    {.feature = XTRACT_HJORTH_MOBILITY, .series = &series_tenths_cycle_for_hjorth, .arguments = NULL, .expected = expected_lean_hjorth_4, .expected_count = 1, .tolerance = 1.24e-12},
    {.feature = XTRACT_HJORTH_COMPLEXITY, .series = &series_tenths_cycle_for_hjorth, .arguments = NULL, .expected = expected_lean_hjorth_5, .expected_count = 1, .tolerance = 2.0900000000000002e-12},
};

static const xttest_reference_source source_lean_hjorth = {.id = "lean_hjorth", .name = "Theorems about the definitions of the parameters of Hjorth, checked by Lean", .level = 3, .record_count = 6, .records = records_lean_hjorth};

static const double expected_lean_lags_0[] = {2.546875, -1.34375, 1.1171875, -1.109375, 0.8125, -0.703125, 0.4375, -0.09375};
static const double expected_lean_lags_1[] = {0.30531249999999999, -0.14874999999999999, 0.19625000000000001, -0.24124999999999999, 0.12187500000000001, -0.24507812500000001, 0.177578125, -0.14421875000000001, 0.2671484375, -0.12921874999999999, 0.171328125, -0.208828125, 0.10562500000000001, -0.21265624999999999, 0.15265624999999999, -0.12468750000000001, 0.22898437499999999, -0.10968750000000001, 0.14640624999999999, -0.17640624999999999, 0.08937500000000001, -0.180234375, 0.12773437500000001, -0.10515625000000001, 0.19082031250000001, -0.090156250000000007, 0.12148437499999999, -0.143984375, 0.073125000000000009, -0.14781249999999999, 0.1028125, -0.085625000000000007, 0.15265624999999999, -0.070625000000000007, 0.096562499999999996, -0.1115625, 0.056875000000000002, -0.115390625, 0.077890625000000005, -0.066093750000000007, 0.1144921875, -0.05109375, 0.071640624999999999, -0.079140624999999992, 0.040625000000000001, -0.082968749999999994, 0.052968750000000002, -0.0465625, 0.076328124999999997, -0.0315625, 0.046718749999999996, -0.046718749999999996, 0.024375000000000001, -0.050546874999999998, 0.028046874999999999, -0.02703125, 0.038164062499999998, -0.01203125, 0.021796875, -0.014296874999999999, 0.0081250000000000003, -0.018124999999999999, 0.0031250000000000002, -0.0074999999999999997};
static const double expected_lean_lags_2[] = {2.546875, -1.34375, 1.1171875, -1.109375, 0.8125, -0.703125, 0.4375, -0.09375};
static const double expected_lean_lags_3[] = {0.0, 2.40625, 0.96875, 1.6875, 0.625, 0.9375, 0.28125, 0.21875};
static const double expected_lean_lags_4[] = {0.0, 7.5859375, 1.6640625, 5.890625, 0.921875, 2.828125, 0.3203125, 0.3828125};
static const double expected_lean_lags_5[] = {0.30531249999999999, -0.14425000000000002, 0.19437499999999999, -0.230375, 0.11700000000000001, -0.23649999999999999, 0.16450000000000001, -0.13700000000000001, 0.24424999999999999, -0.113, 0.1545, -0.17849999999999999, 0.090999999999999998, -0.18462500000000001, 0.124625, -0.10575, 0.1831875, -0.081750000000000003, 0.114625, -0.12662499999999999, 0.065000000000000002, -0.13275000000000001, 0.084750000000000006, -0.074499999999999997, 0.122125, -0.050500000000000003, 0.074749999999999997, -0.074749999999999997, 0.039, -0.080875000000000002, 0.044874999999999998, -0.043250000000000004, 0.061062499999999999, -0.01925, 0.034874999999999996, -0.022875, 0.013000000000000001, -0.029000000000000001, 0.0050000000000000001, -0.012};
static const double expected_lean_lags_6[] = {0.0, 0.87749999999999995, 0.35999999999999999, 0.82999999999999996, 0.52875000000000005, 0.8125, 0.33750000000000002, 0.76500000000000001, 0.0, 0.69499999999999995, 0.28250000000000003, 0.64749999999999996, 0.41125, 0.63, 0.26000000000000001, 0.58250000000000002, 0.0, 0.51249999999999996, 0.20500000000000002, 0.46500000000000002, 0.29375000000000001, 0.44750000000000001, 0.1825, 0.40000000000000002, 0.0, 0.33000000000000002, 0.1275, 0.28249999999999997, 0.17624999999999999, 0.26500000000000001, 0.10500000000000001, 0.2175, 0.0, 0.14749999999999999, 0.050000000000000003, 0.10000000000000001, 0.058749999999999997, 0.082500000000000004, 0.0275, 0.035000000000000003};
static const double expected_lean_lags_7[] = {0.0, 0.87412500000000004, 0.19562500000000002, 1.0126250000000001, 0.31556250000000002, 1.0202500000000001, 0.18575, 0.78749999999999998, 0.0, 0.6895, 0.15325, 0.78674999999999995, 0.2454375, 0.79437500000000005, 0.143375, 0.60287500000000005, 0.0, 0.50487499999999996, 0.110875, 0.56087500000000001, 0.17531250000000001, 0.56850000000000001, 0.10100000000000001, 0.41825000000000001, 0.0, 0.32024999999999998, 0.068500000000000005, 0.33500000000000002, 0.1051875, 0.34262500000000001, 0.058625000000000003, 0.233625, 0.0, 0.135625, 0.026125000000000002, 0.109125, 0.035062499999999996, 0.11675000000000001, 0.016250000000000001, 0.049000000000000002};

static const xttest_reference_record records_lean_lags[] = {
    {.feature = XTRACT_AUTOCORRELATION_FFT, .series = &series_eight_quarters_of_both_signs, .arguments = NULL, .expected = expected_lean_lags_0, .expected_count = 8, .tolerance = 4.0000000000000003e-15},
    {.feature = XTRACT_AUTOCORRELATION_FFT, .series = &series_sixty_four_tenths_of_both_signs, .arguments = NULL, .expected = expected_lean_lags_1, .expected_count = 64, .tolerance = 6.6100000000000004e-14},
    {.feature = XTRACT_AUTOCORRELATION, .series = &series_eight_quarters_of_both_signs, .arguments = NULL, .expected = expected_lean_lags_2, .expected_count = 8, .tolerance = 0.0},
    {.feature = XTRACT_AMDF, .series = &series_eight_quarters_of_both_signs, .arguments = NULL, .expected = expected_lean_lags_3, .expected_count = 8, .tolerance = 0.0},
    {.feature = XTRACT_ASDF, .series = &series_eight_quarters_of_both_signs, .arguments = NULL, .expected = expected_lean_lags_4, .expected_count = 8, .tolerance = 0.0},
    {.feature = XTRACT_AUTOCORRELATION, .series = &series_tenths_of_both_signs_cycle, .arguments = NULL, .expected = expected_lean_lags_5, .expected_count = 40, .tolerance = 4.6699999999999998e-15},
    {.feature = XTRACT_AMDF, .series = &series_tenths_of_both_signs_cycle, .arguments = NULL, .expected = expected_lean_lags_6, .expected_count = 40, .tolerance = 4.6699999999999998e-15},
    {.feature = XTRACT_ASDF, .series = &series_tenths_of_both_signs_cycle, .arguments = NULL, .expected = expected_lean_lags_7, .expected_count = 40, .tolerance = 4.8900000000000002e-15},
};

static const xttest_reference_source source_lean_lags = {.id = "lean_lags", .name = "Theorems about the definitions of the features of a series against itself at every lag, checked by Lean", .level = 3, .record_count = 8, .records = records_lean_lags};

static const double arguments_lean_lempel_ziv_0[] = {1.2};
static const double expected_lean_lempel_ziv_0[] = {1.5};
static const double arguments_lean_lempel_ziv_1[] = {1.5};
static const double expected_lean_lempel_ziv_1[] = {0.75};
static const double arguments_lean_lempel_ziv_2[] = {0.5};
static const double expected_lean_lempel_ziv_2[] = {0.65625};
static const double arguments_lean_lempel_ziv_3[] = {0.0};
static const double expected_lean_lempel_ziv_3[] = {1.2965784284662087};

static const xttest_reference_record records_lean_lempel_ziv[] = {
    {.feature = XTRACT_LEMPEL_ZIV_COMPLEXITY, .series = &series_sixteen_values_three_at_the_threshold, .arguments = arguments_lean_lempel_ziv_0, .expected = expected_lean_lempel_ziv_0, .expected_count = 1, .tolerance = 7.7800000000000002e-16},
    {.feature = XTRACT_LEMPEL_ZIV_COMPLEXITY, .series = &series_eight_values_below_the_threshold, .arguments = arguments_lean_lempel_ziv_1, .expected = expected_lean_lempel_ziv_1, .expected_count = 1, .tolerance = 6.6699999999999999e-16},
    {.feature = XTRACT_LEMPEL_ZIV_COMPLEXITY, .series = &series_tenths_about_a_half_cycle_of_64, .arguments = arguments_lean_lempel_ziv_2, .expected = expected_lean_lempel_ziv_2, .expected_count = 1, .tolerance = 7.7800000000000002e-16},
    {.feature = XTRACT_LEMPEL_ZIV_COMPLEXITY, .series = &series_twenty_values_of_both_signs, .arguments = arguments_lean_lempel_ziv_3, .expected = expected_lean_lempel_ziv_3, .expected_count = 1, .tolerance = 1.0000000000000001e-15},
};

static const xttest_reference_source source_lean_lempel_ziv = {.id = "lean_lempel_ziv", .name = "Theorems about the definitions of the Lempel-Ziv complexity, checked by Lean", .level = 3, .record_count = 4, .records = records_lean_lempel_ziv};

static const double arguments_lean_levels_0[] = {0.0, 4.0, 4.0};
static const double expected_lean_levels_0[] = {0.0, 1.0, 2.0, 3.0, 3.0, 0.0, 2.0, 1.0};
static const double arguments_lean_levels_1[] = {0.050000000000000003, 0.90000000000000002, 256.0};
static const double expected_lean_levels_1[] = {90.0, 255.0, 0.0, 165.0, 30.0, 225.0, 120.0, 60.0, 90.0, 255.0, 0.0, 165.0, 30.0, 225.0, 120.0, 60.0, 90.0, 255.0, 0.0, 165.0, 30.0, 225.0, 120.0, 60.0, 90.0, 255.0, 0.0, 165.0, 30.0, 225.0, 120.0, 60.0, 90.0, 255.0, 0.0, 165.0, 30.0, 225.0, 120.0, 60.0};
static const int arguments_lean_levels_2[] = {5};
static const double expected_lean_levels_2[] = {0.25, 0.125, 0.25, 0.375, 0.0};
static const int arguments_lean_levels_3[] = {8};
static const double expected_lean_levels_3[] = {0.24975024975024976, 0.12487512487512488, 0.000999000999000999, 0.37462537462537465, 0.0, 0.12487512487512488, 0.0, 0.12487512487512488};

static const xttest_reference_record records_lean_levels[] = {
    {.feature = XTRACT_QUANTISE, .series = &series_halves_on_level_edges, .arguments = arguments_lean_levels_0, .expected = expected_lean_levels_0, .expected_count = 8, .tolerance = 0.0},
    {.feature = XTRACT_QUANTISE, .series = &series_tenths_to_quantise_cycle, .arguments = arguments_lean_levels_1, .expected = expected_lean_levels_1, .expected_count = 40, .tolerance = 0.0},
    {.feature = XTRACT_HISTOGRAM, .series = &series_eight_levels_below_4, .arguments = arguments_lean_levels_2, .expected = expected_lean_levels_2, .expected_count = 5, .tolerance = 0.0},
    {.feature = XTRACT_HISTOGRAM, .series = &series_levels_below_8_cycle, .arguments = arguments_lean_levels_3, .expected = expected_lean_levels_3, .expected_count = 8, .tolerance = 2.2300000000000002e-16},
};

static const xttest_reference_source source_lean_levels = {.id = "lean_levels", .name = "Theorems about the definitions of the levels of a series, checked by Lean", .level = 3, .record_count = 4, .records = records_lean_levels};

static const double arguments_lean_logarithm_0[] = {1.0};
static const double expected_lean_logarithm_0[] = {0.0, 0.40546510810816438, 1.0647107369924282, 1.4469189829363254};
static const double arguments_lean_logarithm_1[] = {20.0};
static const double expected_lean_logarithm_1[] = {0.0, 2.3978952727983707, 3.6635616461296463, 4.1896547420264252};
static const double arguments_lean_logarithm_2[] = {9.9999999999999997e+199};
static const double expected_lean_logarithm_2[] = {807.00339483658411, 921.03403719761832, 708.27991791029194};

static const xttest_reference_record records_lean_logarithm[] = {
    {.feature = XTRACT_LOG, .series = &series_four_values_from_zero, .arguments = arguments_lean_logarithm_0, .expected = expected_lean_logarithm_0, .expected_count = 4, .tolerance = 5.5599999999999996e-16},
    {.feature = XTRACT_LOG, .series = &series_four_values_from_zero, .arguments = arguments_lean_logarithm_1, .expected = expected_lean_logarithm_1, .expected_count = 4, .tolerance = 6.6699999999999999e-16},
    {.feature = XTRACT_LOG, .series = &series_three_large_values, .arguments = arguments_lean_logarithm_2, .expected = expected_lean_logarithm_2, .expected_count = 3, .tolerance = 6.6699999999999999e-16},
};

static const xttest_reference_source source_lean_logarithm = {.id = "lean_logarithm", .name = "Theorems about the definitions of the logarithm of each value of a series, checked by Lean", .level = 3, .record_count = 3, .records = records_lean_logarithm};

static const double expected_lean_loudness_0[] = {9.3951856399044864};
static const double expected_lean_loudness_1[] = {0.66215278123411492};
static const double expected_lean_loudness_2[] = {25.216751078726148};
static const double expected_lean_loudness_3[] = {1.1594185304343116};

static const xttest_reference_record records_lean_loudness[] = {
    {.feature = XTRACT_LOUDNESS, .series = &series_nine_band_energies_two_not_above_0, .arguments = NULL, .expected = expected_lean_loudness_0, .expected_count = 1, .tolerance = 1.1200000000000001e-15},
    {.feature = XTRACT_SHARPNESS, .series = &series_nine_band_energies_two_not_above_0, .arguments = NULL, .expected = expected_lean_loudness_1, .expected_count = 1, .tolerance = 2.5600000000000002e-15},
    {.feature = XTRACT_LOUDNESS, .series = &series_twenty_six_band_energies, .arguments = NULL, .expected = expected_lean_loudness_2, .expected_count = 1, .tolerance = 1.6699999999999999e-15},
    {.feature = XTRACT_SHARPNESS, .series = &series_twenty_six_band_energies, .arguments = NULL, .expected = expected_lean_loudness_3, .expected_count = 1, .tolerance = 4.2199999999999999e-15},
};

static const xttest_reference_source source_lean_loudness = {.id = "lean_loudness", .name = "Theorems about the definitions of the loudness and the sharpness of the Bark bands of a spectrum, checked by Lean", .level = 3, .record_count = 4, .records = records_lean_loudness};

static const double expected_lean_mcleod_0[] = {0.99205590241022168};
static const double expected_lean_mcleod_1[] = {0.99205590241022168};
static const double arguments_lean_mcleod_2[] = {48000};
static const double expected_lean_mcleod_2[] = {3282.4634012674032};
static const double expected_lean_mcleod_3[] = {0.99343823378261398};
static const double expected_lean_mcleod_4[] = {0.82623507957961706};
static const double arguments_lean_mcleod_5[] = {22050};
static const double expected_lean_mcleod_5[] = {2361.6777227006578};
static const double expected_lean_mcleod_6[] = {1.0};
static const double expected_lean_mcleod_7[] = {1.0};
static const double arguments_lean_mcleod_8[] = {8000};
static const double expected_lean_mcleod_8[] = {2000.0};
static const double expected_lean_mcleod_9[] = {0.99222987670368845};
static const double expected_lean_mcleod_10[] = {0.99222987670368845};
static const double arguments_lean_mcleod_11[] = {44100};
static const double expected_lean_mcleod_11[] = {4109.1179633778747};

static const xttest_reference_record records_lean_mcleod[] = {
    {.feature = XTRACT_PERIODICITY, .series = &series_forty_eight_hundredths_of_periods_7_3_and_14_6, .arguments = NULL, .expected = expected_lean_mcleod_0, .expected_count = 1, .tolerance = 9.0899999999999996e-14},
    {.feature = XTRACT_SIGNAL_CONFIDENCE, .series = &series_forty_eight_hundredths_of_periods_7_3_and_14_6, .arguments = NULL, .expected = expected_lean_mcleod_1, .expected_count = 1, .tolerance = 8.1699999999999995e-14},
    {.feature = XTRACT_MCLEOD_F0, .series = &series_forty_eight_hundredths_of_periods_7_3_and_14_6, .arguments = arguments_lean_mcleod_2, .expected = expected_lean_mcleod_2, .expected_count = 1, .tolerance = 1.7599999999999999e-14},
    {.feature = XTRACT_PERIODICITY, .series = &series_forty_eight_hundredths_of_periods_9_3_and_18_6, .arguments = NULL, .expected = expected_lean_mcleod_3, .expected_count = 1, .tolerance = 1.25e-13},
    {.feature = XTRACT_SIGNAL_CONFIDENCE, .series = &series_forty_eight_hundredths_of_periods_9_3_and_18_6, .arguments = NULL, .expected = expected_lean_mcleod_4, .expected_count = 1, .tolerance = 1.4999999999999999e-13},
    {.feature = XTRACT_MCLEOD_F0, .series = &series_forty_eight_hundredths_of_periods_9_3_and_18_6, .arguments = arguments_lean_mcleod_5, .expected = expected_lean_mcleod_5, .expected_count = 1, .tolerance = 4.15e-14},
    {.feature = XTRACT_PERIODICITY, .series = &series_ones_and_zeros_of_period_4, .arguments = NULL, .expected = expected_lean_mcleod_6, .expected_count = 1, .tolerance = 1.8399999999999999e-14},
    {.feature = XTRACT_SIGNAL_CONFIDENCE, .series = &series_ones_and_zeros_of_period_4, .arguments = NULL, .expected = expected_lean_mcleod_7, .expected_count = 1, .tolerance = 1.43e-14},
    {.feature = XTRACT_MCLEOD_F0, .series = &series_ones_and_zeros_of_period_4, .arguments = arguments_lean_mcleod_8, .expected = expected_lean_mcleod_8, .expected_count = 1, .tolerance = 3.34e-16},
    {.feature = XTRACT_PERIODICITY, .series = &series_forty_one_tenths_of_period_10_7, .arguments = NULL, .expected = expected_lean_mcleod_9, .expected_count = 1, .tolerance = 5.1700000000000003e-14},
    {.feature = XTRACT_SIGNAL_CONFIDENCE, .series = &series_forty_one_tenths_of_period_10_7, .arguments = NULL, .expected = expected_lean_mcleod_10, .expected_count = 1, .tolerance = 5.1700000000000003e-14},
    {.feature = XTRACT_MCLEOD_F0, .series = &series_forty_one_tenths_of_period_10_7, .arguments = arguments_lean_mcleod_11, .expected = expected_lean_mcleod_11, .expected_count = 1, .tolerance = 1.55e-14},
};

static const xttest_reference_source source_lean_mcleod = {.id = "lean_mcleod", .name = "Theorems about the definitions of the period of a series by its normalised square difference, checked by Lean", .level = 3, .record_count = 12, .records = records_lean_mcleod};

static const int arguments_lean_moving_0[] = {4};
static const double expected_lean_moving_0[] = {3.0, 4.5, 4.5, 4.5, 4.5, 6.0};
static const int arguments_lean_moving_1[] = {4};
static const double expected_lean_moving_1[] = {-2.0, -2.0, -2.0, -1.0, -1.0, -1.0};
static const int arguments_lean_moving_2[] = {3};
static const double expected_lean_moving_2[] = {0.80000000000000004, 0.80000000000000004, 0.94999999999999996, 0.94999999999999996, 0.94999999999999996, 0.59999999999999998, 0.59999999999999998, 0.80000000000000004, 0.80000000000000004, 0.80000000000000004, 0.94999999999999996, 0.94999999999999996, 0.94999999999999996, 0.59999999999999998, 0.59999999999999998, 0.80000000000000004, 0.80000000000000004, 0.80000000000000004, 0.94999999999999996, 0.94999999999999996, 0.94999999999999996, 0.59999999999999998, 0.59999999999999998, 0.80000000000000004, 0.80000000000000004, 0.80000000000000004, 0.94999999999999996, 0.94999999999999996, 0.94999999999999996, 0.59999999999999998, 0.59999999999999998, 0.80000000000000004, 0.80000000000000004, 0.80000000000000004, 0.94999999999999996, 0.94999999999999996, 0.94999999999999996, 0.59999999999999998};
static const int arguments_lean_moving_3[] = {3};
static const double expected_lean_moving_3[] = {0.10000000000000001, 0.10000000000000001, 0.10000000000000001, 0.20000000000000001, 0.20000000000000001, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.10000000000000001, 0.10000000000000001, 0.10000000000000001, 0.20000000000000001, 0.20000000000000001, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.10000000000000001, 0.10000000000000001, 0.10000000000000001, 0.20000000000000001, 0.20000000000000001, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.10000000000000001, 0.10000000000000001, 0.10000000000000001, 0.20000000000000001, 0.20000000000000001, 0.050000000000000003, 0.050000000000000003, 0.050000000000000003, 0.10000000000000001, 0.10000000000000001, 0.10000000000000001, 0.20000000000000001, 0.20000000000000001, 0.050000000000000003};
static const int arguments_lean_moving_4[] = {4};
static const double expected_lean_moving_4[] = {2.0, 5.5, 4.5, 5.5, 6.0, 7.5};
static const int arguments_lean_moving_5[] = {4};
static const double expected_lean_moving_5[] = {0.5, 1.375, 1.125, 1.375, 1.5, 1.875};
static const int arguments_lean_moving_6[] = {4};
static const double expected_lean_moving_6[] = {4.333333333333333, 8.5625, 7.729166666666667, 5.895833333333333, 5.5, 9.0625};
static const int arguments_lean_moving_7[] = {4};
static const double expected_lean_moving_7[] = {2.0816659994661326, 2.9261749776799064, 2.7801378862687129, 2.4281337140555777, 2.3452078799117149, 3.0103986446980739};
static const int arguments_lean_moving_8[] = {993};
static const double expected_lean_moving_8[] = {403.39999999999998, 403.89999999999998, 403.05000000000001, 403.30000000000001, 403.69999999999999, 403.19999999999999, 403.60000000000002, 403.10000000000002};
static const int arguments_lean_moving_9[] = {993};
static const double expected_lean_moving_9[] = {0.40624370594159115, 0.40674723061430013, 0.40589123867069488, 0.40614300100704936, 0.4065458207452165, 0.40604229607250752, 0.40644511581067472, 0.40594159113796574};
static const int arguments_lean_moving_10[] = {993};
static const double expected_lean_moving_10[] = {0.080273476837865052, 0.080518945115810675, 0.080401246223564954, 0.080284806143001, 0.080360334843907352, 0.080316276435045311, 0.080311241188318228, 0.080367887713997985};
static const int arguments_lean_moving_11[] = {993};
static const double expected_lean_moving_11[] = {0.28332574333770849, 0.2837586035978657, 0.28355113511246072, 0.28334573605932561, 0.28347898483645545, 0.28340126399690829, 0.2833923802580412, 0.28349230626949645};

static const xttest_reference_record records_lean_moving[] = {
    {.feature = XTRACT_MOVING_MAX, .series = &series_quarters_of_both_signs, .arguments = arguments_lean_moving_0, .expected = expected_lean_moving_0, .expected_count = 6, .tolerance = 0.0},
    {.feature = XTRACT_MOVING_MIN, .series = &series_quarters_of_both_signs, .arguments = arguments_lean_moving_1, .expected = expected_lean_moving_1, .expected_count = 6, .tolerance = 0.0},
    {.feature = XTRACT_MOVING_MAX, .series = &series_tenths_cycle_of_40, .arguments = arguments_lean_moving_2, .expected = expected_lean_moving_2, .expected_count = 38, .tolerance = 0.0},
    {.feature = XTRACT_MOVING_MIN, .series = &series_tenths_cycle_of_40, .arguments = arguments_lean_moving_3, .expected = expected_lean_moving_3, .expected_count = 38, .tolerance = 0.0},
    {.feature = XTRACT_MOVING_SUM, .series = &series_quarters_of_both_signs, .arguments = arguments_lean_moving_4, .expected = expected_lean_moving_4, .expected_count = 6, .tolerance = 0.0},
    {.feature = XTRACT_MOVING_AVERAGE, .series = &series_quarters_of_both_signs, .arguments = arguments_lean_moving_5, .expected = expected_lean_moving_5, .expected_count = 6, .tolerance = 0.0},
    {.feature = XTRACT_MOVING_VARIANCE, .series = &series_quarters_of_both_signs, .arguments = arguments_lean_moving_6, .expected = expected_lean_moving_6, .expected_count = 6, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_MOVING_STANDARD_DEVIATION, .series = &series_quarters_of_both_signs, .arguments = arguments_lean_moving_7, .expected = expected_lean_moving_7, .expected_count = 6, .tolerance = 3.34e-16},
    {.feature = XTRACT_MOVING_SUM, .series = &series_tenths_cycle_of_1000, .arguments = arguments_lean_moving_8, .expected = expected_lean_moving_8, .expected_count = 8, .tolerance = 1.1099999999999999e-13},
    {.feature = XTRACT_MOVING_AVERAGE, .series = &series_tenths_cycle_of_1000, .arguments = arguments_lean_moving_9, .expected = expected_lean_moving_9, .expected_count = 8, .tolerance = 1.1099999999999999e-13},
    {.feature = XTRACT_MOVING_VARIANCE, .series = &series_tenths_cycle_of_1000, .arguments = arguments_lean_moving_10, .expected = expected_lean_moving_10, .expected_count = 8, .tolerance = 1.1099999999999999e-13},
    {.feature = XTRACT_MOVING_STANDARD_DEVIATION, .series = &series_tenths_cycle_of_1000, .arguments = arguments_lean_moving_11, .expected = expected_lean_moving_11, .expected_count = 8, .tolerance = 1.1099999999999999e-13},
};

static const xttest_reference_source source_lean_moving = {.id = "lean_moving", .name = "Theorems about the definitions of the statistics of a moving window, checked by Lean", .level = 3, .record_count = 12, .records = records_lean_moving};

static const int arguments_lean_multivariate_0[] = {2};
static const double expected_lean_multivariate_0[] = {2.8333333333333335, -2.375, -2.375, 2.4583333333333335};
static const int arguments_lean_multivariate_1[] = {3};
static const double expected_lean_multivariate_1[] = {0.081367663817663818, 0.032474881291547956, -0.015329772079772081, 0.032474881291547956, 0.080811823361823368, 0.032174620132953469, -0.015329772079772081, 0.032174620132953469, 0.080594729344729346};
static const double expected_lean_multivariate_2[] = {0.33333333333333331};
static const double expected_lean_multivariate_3[] = {0.26250000000000001};
static const double expected_lean_multivariate_4[] = {1.0, 1.0, -0.5, 1.0, 1.0, 0.5, -0.5, 0.5, 1.0};
static const double expected_lean_multivariate_5[] = {1.0, 0.098058067569092022, -0.1815682598006407, 0.23652495839563303, -0.13453455879926249, 0.26995276239950849, 0.098058067569092022, 1.0, 0.0, -0.60302268915552726, 0.085749292571254424, -0.34412360080584264, -0.1815682598006407, 0.0, 1.0, -0.09304842103984709, 0.21170244960998527, 0.0, 0.23652495839563303, -0.60302268915552726, -0.09304842103984709, 1.0, -0.20683507599800766, 0.41502867831964479, -0.13453455879926249, 0.085749292571254424, 0.21170244960998527, -0.20683507599800766, 1.0, -0.23606684260939012, 0.26995276239950849, -0.34412360080584264, 0.0, 0.41502867831964479, -0.23606684260939012, 1.0};

static const xttest_reference_record records_lean_multivariate[] = {
    {.feature = XTRACT_COVARIANCE_MATRIX, .series = &series_two_series_of_4, .arguments = arguments_lean_multivariate_0, .expected = expected_lean_multivariate_0, .expected_count = 4, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_COVARIANCE_MATRIX, .series = &series_three_series_of_325_cycle, .arguments = arguments_lean_multivariate_1, .expected = expected_lean_multivariate_1, .expected_count = 9, .tolerance = 3.6699999999999998e-14},
    {.feature = XTRACT_AVERAGE_CORRELATION, .series = &series_correlations_of_3_series, .arguments = NULL, .expected = expected_lean_multivariate_2, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_AVERAGE_CORRELATION, .series = &series_matrix_of_32_rows_of_both_signs, .arguments = NULL, .expected = expected_lean_multivariate_3, .expected_count = 1, .tolerance = 2.26e-13},
    {.feature = XTRACT_CORRELATION_MATRIX, .series = &series_covariances_of_3_series, .arguments = NULL, .expected = expected_lean_multivariate_4, .expected_count = 9, .tolerance = 0.0},
    {.feature = XTRACT_CORRELATION_MATRIX, .series = &series_covariances_of_6_series, .arguments = NULL, .expected = expected_lean_multivariate_5, .expected_count = 36, .tolerance = 5.5599999999999996e-16},
};

static const xttest_reference_source source_lean_multivariate = {.id = "lean_multivariate", .name = "Theorems about the definitions of the statistics of several series, checked by Lean", .level = 3, .record_count = 6, .records = records_lean_multivariate};

static const double arguments_lean_norms_0[] = {2.0, 0};
static const double expected_lean_norms_0[] = {5.0};
static const double arguments_lean_norms_1[] = {2.0, 1};
static const double expected_lean_norms_1[] = {5.0};
static const double arguments_lean_norms_2[] = {2.0, 2};
static const double expected_lean_norms_2[] = {10.897247358851684};
static const double arguments_lean_norms_3[] = {2.0, 0};
static const double expected_lean_norms_3[] = {5.0};
static const double arguments_lean_norms_4[] = {2.0, 1};
static const double expected_lean_norms_4[] = {7.7320760472204357};

static const xttest_reference_record records_lean_norms[] = {
    {.feature = XTRACT_LNORM, .series = &series_squares_that_sum_to_25, .arguments = arguments_lean_norms_0, .expected = expected_lean_norms_0, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_LNORM, .series = &series_squares_above_zero_that_sum_to_25, .arguments = arguments_lean_norms_1, .expected = expected_lean_norms_1, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_LNORM, .series = &series_tenths_of_both_signs_for_the_norm, .arguments = arguments_lean_norms_2, .expected = expected_lean_norms_2, .expected_count = 1, .tolerance = 5.58e-14},
    {.feature = XTRACT_FLUX, .series = &series_frames_whose_differences_have_squares_that_sum_to_25, .arguments = arguments_lean_norms_3, .expected = expected_lean_norms_3, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_FLUX, .series = &series_two_frames_of_500_tenths, .arguments = arguments_lean_norms_4, .expected = expected_lean_norms_4, .expected_count = 1, .tolerance = 2.8199999999999999e-14},
};

static const xttest_reference_source source_lean_norms = {.id = "lean_norms", .name = "Theorems about the definitions of the norm of a series and the flux of two frames, checked by Lean", .level = 3, .record_count = 5, .records = records_lean_norms};

static const int arguments_lean_patterns_0[] = {6};
static const double expected_lean_patterns_0[] = {0.125, 0.125, 0.0, 0.125, 0.125, 0.0, 0.0, 0.125, 0.25, 0.125};
static const int arguments_lean_patterns_1[] = {32};
static const double expected_lean_patterns_1[] = {0.36547619047619045, 0.090476190476190474, 0.0, 0.0, 0.0, 0.089285714285714288, 0.0, 0.09166666666666666, 0.3619047619047619, 0.0011904761904761906};

static const xttest_reference_record records_lean_patterns[] = {
    {.feature = XTRACT_LOCAL_BINARY_PATTERNS, .series = &series_grid_of_4_rows_of_6, .arguments = arguments_lean_patterns_0, .expected = expected_lean_patterns_0, .expected_count = 10, .tolerance = 0.0},
    {.feature = XTRACT_LOCAL_BINARY_PATTERNS, .series = &series_grid_of_30_rows_of_32_cycle, .arguments = arguments_lean_patterns_1, .expected = expected_lean_patterns_1, .expected_count = 10, .tolerance = 2.2300000000000002e-16},
};

static const xttest_reference_source source_lean_patterns = {.id = "lean_patterns", .name = "Theorems about the definitions of the local binary patterns of a grid, checked by Lean", .level = 3, .record_count = 2, .records = records_lean_patterns};

static const double arguments_lean_peaks_0[] = {172.265625, 25.0};
static const double expected_lean_peaks_0[] = {0.0, 0.0, 4.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 4.125, 0.0, -1.0, -1.0, 344.53125, -1.0, -1.0, 861.328125, -1.0, -1.0, -1.0, -1.0, 1765.72265625, -1.0};
static const double arguments_lean_peaks_1[] = {0.025000000000000001, 70.0};
static const double expected_lean_peaks_1[] = {0.0, 0.8041666666666667, 0.0, 0.0, 0.95937499999999998, 0.0, 0.0, 0.0, 0.0, 0.8041666666666667, 0.0, 0.0, 0.95937499999999998, 0.0, 0.0, 0.0, 0.0, 0.8041666666666667, 0.0, 0.0, 0.95937499999999998, 0.0, 0.0, 0.0, 0.0, 0.8041666666666667, 0.0, 0.0, 0.95937499999999998, 0.0, 0.0, 0.0, 0.0, 0.8041666666666667, 0.0, 0.0, 0.95937499999999998, 0.0, 0.0, 0.0, -1.0, 0.022916666666666669, -1.0, -1.0, 0.096875000000000003, -1.0, -1.0, -1.0, -1.0, 0.22291666666666668, -1.0, -1.0, 0.296875, -1.0, -1.0, -1.0, -1.0, 0.42291666666666666, -1.0, -1.0, 0.49687500000000001, -1.0, -1.0, -1.0, -1.0, 0.62291666666666667, -1.0, -1.0, 0.69687500000000002, -1.0, -1.0, -1.0, -1.0, 0.82291666666666674, -1.0, -1.0, 0.89687500000000009, -1.0, -1.0, -1.0};

static const xttest_reference_record records_lean_peaks[] = {
    {.feature = XTRACT_PEAK_SPECTRUM, .series = &series_twelve_coefficients_with_peaks, .arguments = arguments_lean_peaks_0, .expected = expected_lean_peaks_0, .expected_count = 24, .tolerance = 0.0},
    {.feature = XTRACT_PEAK_SPECTRUM, .series = &series_forty_coefficients_cycle, .arguments = arguments_lean_peaks_1, .expected = expected_lean_peaks_1, .expected_count = 80, .tolerance = 3.34e-16},
};

static const xttest_reference_source source_lean_peaks = {.id = "lean_peaks", .name = "Theorems about the definitions of the peaks of a spectrum, checked by Lean", .level = 3, .record_count = 2, .records = records_lean_peaks};

static const double arguments_lean_pitch_0[] = {8000};
static const double expected_lean_pitch_0[] = {1623.1884057971015};
static const double arguments_lean_pitch_1[] = {44100};
static const double expected_lean_pitch_1[] = {3997.3356306210462};
static const double arguments_lean_pitch_2[] = {1000.0};
static const double expected_lean_pitch_2[] = {8321.0};
static const double arguments_lean_pitch_3[] = {8.1750000000000007};
static const double expected_lean_pitch_3[] = {0.0};

static const xttest_reference_record records_lean_pitch[] = {
    {.feature = XTRACT_F0, .series = &series_sixteen_whole_numbers_of_period_5, .arguments = arguments_lean_pitch_0, .expected = expected_lean_pitch_0, .expected_count = 1, .tolerance = 4.4500000000000003e-16},
    {.feature = XTRACT_F0, .series = &series_tenths_of_period_11_cycle, .arguments = arguments_lean_pitch_1, .expected = expected_lean_pitch_1, .expected_count = 1, .tolerance = 6.6699999999999999e-16},
    {.feature = XTRACT_MIDICENT, .series = NULL, .arguments = arguments_lean_pitch_2, .expected = expected_lean_pitch_2, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MIDICENT, .series = NULL, .arguments = arguments_lean_pitch_3, .expected = expected_lean_pitch_3, .expected_count = 1, .tolerance = 0.0},
};

static const xttest_reference_source source_lean_pitch = {.id = "lean_pitch", .name = "Theorems about the definitions of the fundamental frequency of a series and the pitch of a frequency, checked by Lean", .level = 3, .record_count = 4, .records = records_lean_pitch};

static const double expected_lean_prediction_0[] = {-0.5, -0.5, 0.25, -0.375, -0.5625, 0.25};
static const double expected_lean_prediction_1[] = {-0.45000000000000001, -0.12225705329153602, 0.34816440542697524, -0.39471972948367801, 0.5008368480953338, -0.44991515374550228, -0.37169539088745512, -0.83077012398354078, 0.095414632905290245, 0.51428910183324328, -0.81971495348517487, 0.69578376375495166, -0.078962591293998366, -0.37169539088745512};
static const int arguments_lean_prediction_2[] = {4};
static const double expected_lean_prediction_2[] = {1.5, 0.625, 0.125, -0.109375};
static const int arguments_lean_prediction_3[] = {12};
static const double expected_lean_prediction_3[] = {0.90000000000000002, -0.23499999999999999, -0.02300000000000001, -0.090575000000000003, -0.0051220000000000076, 0.016472166666666659, -0.033313271428571434, -0.025517478749999999, -0.0032039956666666666, 0.0027085867300000008, 0.0046579860281818191, 0.0026948436080833338};

static const xttest_reference_record records_lean_prediction[] = {
    {.feature = XTRACT_LPC, .series = &series_four_lags_in_binary, .arguments = NULL, .expected = expected_lean_prediction_0, .expected_count = 6, .tolerance = 0.0},
    {.feature = XTRACT_LPC, .series = &series_eight_lags_in_decimal, .arguments = NULL, .expected = expected_lean_prediction_1, .expected_count = 14, .tolerance = 7.5499999999999994e-14},
    {.feature = XTRACT_LPCC, .series = &series_predictor_of_3_in_binary, .arguments = arguments_lean_prediction_2, .expected = expected_lean_prediction_2, .expected_count = 4, .tolerance = 0.0},
    {.feature = XTRACT_LPCC, .series = &series_predictor_of_7_in_decimal, .arguments = arguments_lean_prediction_3, .expected = expected_lean_prediction_3, .expected_count = 12, .tolerance = 4.2199999999999999e-15},
};

static const xttest_reference_source source_lean_prediction = {.id = "lean_prediction", .name = "Theorems about the definitions of the coefficients of linear prediction and their cepstrum, checked by Lean", .level = 3, .record_count = 4, .records = records_lean_prediction};

static const double arguments_lean_smoothing_0[] = {0.25};
static const double expected_lean_smoothing_0[] = {2.0, 1.25, 0.9375, 1.578125, 1.43359375, 0.4501953125, 1.337646484375, 1.12823486328125, 1.2211761474609375};
static const double arguments_lean_smoothing_1[] = {0.25};
static const double expected_lean_smoothing_1[] = {0.0, 1.6875, 1.55859375, 2.400146484375, 1.8627777099609375, 4.2983007431030273, 5.5864343047142029, 4.3213854096829891, 3.2669533041771501};
static const double arguments_lean_smoothing_2[] = {0.25};
static const double expected_lean_smoothing_2[] = {-0.25, -0.25, 0.46875, 0.7578125, 0.162109375, 0.71533203125, 0.8802490234375, 0.972686767578125, 1.1045150756835938};
static const double arguments_lean_smoothing_3[] = {0.10000000000000001};
static const double expected_lean_smoothing_3[] = {0.59999999999999998, 0.54999999999999993, 0.58499999999999996, 0.55649999999999999, 0.50585000000000002, 0.52526499999999998, 0.49273849999999997, 0.52346464999999998, 0.53111818499999996, 0.48800636650000001, 0.52920572985000003, 0.50628515686499997, 0.46065664117849997, 0.48459097706064996, 0.45613187935458499, 0.49051869141912652, 0.50146682227721384, 0.46132014004949246, 0.50518812604454322, 0.4846693134400889, 0.44120238209607998, 0.46708214388647201, 0.44037392949782478, 0.47633653654804231, 0.4887028828932381, 0.44983259460391428, 0.49484933514352286, 0.4753644016291706, 0.43282796146625352, 0.45954516531962813, 0.43359064878766534, 0.4702315839088988, 0.48320842551800891, 0.44488758296620806, 0.49039882466958723, 0.47135894220262853, 0.42922304798236566, 0.45630074318412911, 0.4306706688657162, 0.46760360197914458};
static const double arguments_lean_smoothing_4[] = {0.10000000000000001};
static const double expected_lean_smoothing_4[] = {0.0, 0.022499999999999999, 0.031275000000000004, 0.035457750000000003, 0.0550007775, 0.052893179775, 0.057125620617749999, 0.059909925200377502, 0.054446122062305778, 0.065729169905467677, 0.074432740778928821, 0.071717640694682352, 0.083283529618992699, 0.080110848564169584, 0.079389045887942808, 0.082092216894807404, 0.074961749328898902, 0.081971379241051773, 0.09109384307430432, 0.085773653803144306, 0.094200655507012926, 0.090808448589258531, 0.088147562172802146, 0.090972587908157126, 0.083251667814705443, 0.088524594838491191, 0.097910697713936026, 0.091536591649070978, 0.098667071159764683, 0.095224644879473214, 0.091764912747197266, 0.094671444611503508, 0.086719885913684541, 0.091264280087235319, 0.10077931017096239, 0.093964033273066586, 0.10054653218143055, 0.097090693160243907, 0.093293730230325833, 0.09624073114254203};
static const double arguments_lean_smoothing_5[] = {0.29999999999999999};
static const double expected_lean_smoothing_5[] = {0.25, 0.373, 0.40510000000000002, 0.32107000000000002, 0.376249, 0.36837429999999999, 0.44386201000000003, 0.50870340700000005, 0.43109238490000001, 0.49976466943000003, 0.49383526860100002, 0.38318468802069999, 0.41972928161448997, 0.39881049713014299, 0.4651673479911001, 0.5236171435937701, 0.44153200051563907, 0.50707240036094736, 0.49895068025266315, 0.38676547617686419, 0.42223583332380493, 0.40056508332666346, 0.46639555832866442, 0.5244768908300651, 0.44213382358104558, 0.50749367650673194, 0.49924557355471233, 0.38697190148829863, 0.42238033104180905, 0.4006662317292663, 0.46646636221048643, 0.52452645354734051, 0.44216851748313835, 0.5075179622381969, 0.49926257356673781, 0.38698380149671646, 0.42238866104770151, 0.40067206273339107, 0.46647044391337372, 0.56652931073936164};

static const xttest_reference_record records_lean_smoothing[] = {
    {.feature = XTRACT_EWMA_AVERAGE, .series = &series_quarters_to_smooth, .arguments = arguments_lean_smoothing_0, .expected = expected_lean_smoothing_0, .expected_count = 9, .tolerance = 0.0},
    {.feature = XTRACT_EWMA_VARIANCE, .series = &series_quarters_to_smooth, .arguments = arguments_lean_smoothing_1, .expected = expected_lean_smoothing_1, .expected_count = 9, .tolerance = 0.0},
    {.feature = XTRACT_SMOOTHED, .series = &series_quarters_to_smooth, .arguments = arguments_lean_smoothing_2, .expected = expected_lean_smoothing_2, .expected_count = 9, .tolerance = 0.0},
    {.feature = XTRACT_EWMA_AVERAGE, .series = &series_tenths_to_smooth_cycle, .arguments = arguments_lean_smoothing_3, .expected = expected_lean_smoothing_3, .expected_count = 40, .tolerance = 1.1200000000000001e-15},
    {.feature = XTRACT_EWMA_VARIANCE, .series = &series_tenths_to_smooth_cycle, .arguments = arguments_lean_smoothing_4, .expected = expected_lean_smoothing_4, .expected_count = 40, .tolerance = 6.6699999999999999e-15},
    {.feature = XTRACT_SMOOTHED, .series = &series_tenths_to_smooth_cycle, .arguments = arguments_lean_smoothing_5, .expected = expected_lean_smoothing_5, .expected_count = 40, .tolerance = 1.2300000000000001e-15},
};

static const xttest_reference_source source_lean_smoothing = {.id = "lean_smoothing", .name = "Theorems about the definitions of the features that smooth a series by a weighted recursion, checked by Lean", .level = 3, .record_count = 6, .records = records_lean_smoothing};

static const double expected_lean_smoothness_0[] = {13.376758479241836};
static const double expected_lean_smoothness_1[] = {619.65361504516989};
static const double expected_lean_smoothness_2[] = {106.07019779119337};
static const double arguments_lean_smoothness_3[] = {11.48};
static const double expected_lean_smoothness_3[] = {1.0599418880619547};
static const double arguments_lean_smoothness_4[] = {0.29999999999999999};
static const double expected_lean_smoothness_4[] = {-0.52287874528033762};

static const xttest_reference_record records_lean_smoothness[] = {
    {.feature = XTRACT_SMOOTHNESS, .series = &series_five_partials_among_eight_elements, .arguments = NULL, .expected = expected_lean_smoothness_0, .expected_count = 1, .tolerance = 3.11e-15},
    {.feature = XTRACT_SMOOTHNESS, .series = &series_six_partials_two_at_the_floor, .arguments = NULL, .expected = expected_lean_smoothness_1, .expected_count = 1, .tolerance = 1.8899999999999999e-15},
    {.feature = XTRACT_SMOOTHNESS, .series = &series_sixteen_partials, .arguments = NULL, .expected = expected_lean_smoothness_2, .expected_count = 1, .tolerance = 2.0000000000000002e-15},
    {.feature = XTRACT_IRREGULARITY_K, .series = NULL, .arguments = arguments_lean_smoothness_3, .expected = expected_lean_smoothness_3, .expected_count = 1, .tolerance = 5.5599999999999996e-16},
    {.feature = XTRACT_IRREGULARITY_K, .series = NULL, .arguments = arguments_lean_smoothness_4, .expected = expected_lean_smoothness_4, .expected_count = 1, .tolerance = 5.5599999999999996e-16},
};

static const xttest_reference_source source_lean_smoothness = {.id = "lean_smoothness", .name = "Theorems about the definitions of the smoothness of a spectrum and its irregularity, checked by Lean", .level = 3, .record_count = 5, .records = records_lean_smoothness};

static const double arguments_lean_spectra_0[] = {172.265625};
static const double expected_lean_spectra_0[] = {13.0, 2.5, 0.0, 3.125, 0.0, 172.265625, 344.53125, 516.796875};
static const double arguments_lean_spectra_1[] = {0.125};
static const double expected_lean_spectra_1[] = {3.6055512754639891, 1.5811388300841898, 0.0, 1.7677669529663689, 0.0, 0.125, 0.25, 0.375};
static const double arguments_lean_spectra_2[] = {1102.5};
static const double expected_lean_spectra_2[] = {0.36249999999999999, 0.49999999999999994, 0.85000000000000009, 0.73000000000000009, 0.36249999999999999, 0.49999999999999994, 0.85000000000000009, 0.73000000000000009, 0.36249999999999999, 0.49999999999999994, 0.85000000000000009, 0.73000000000000009, 0.36249999999999999, 0.49999999999999994, 0.85000000000000009, 0.73000000000000009, 0.36249999999999999, 0.49999999999999994, 0.85000000000000009, 0.73000000000000009, 0.0, 1102.5, 2205.0, 3307.5, 4410.0, 5512.5, 6615.0, 7717.5, 8820.0, 9922.5, 11025.0, 12127.5, 13230.0, 14332.5, 15435.0, 16537.5, 17640.0, 18742.5, 19845.0, 20947.5};
static const double arguments_lean_spectra_3[] = {0.025000000000000001};
static const double expected_lean_spectra_3[] = {0.6020797289396147, 0.70710678118654746, 0.92195444572928875, 0.8544003745317531, 0.6020797289396147, 0.70710678118654746, 0.92195444572928875, 0.8544003745317531, 0.6020797289396147, 0.70710678118654746, 0.92195444572928875, 0.8544003745317531, 0.6020797289396147, 0.70710678118654746, 0.92195444572928875, 0.8544003745317531, 0.6020797289396147, 0.70710678118654746, 0.92195444572928875, 0.8544003745317531, 0.0, 0.025000000000000001, 0.050000000000000003, 0.075000000000000011, 0.10000000000000001, 0.125, 0.15000000000000002, 0.17500000000000002, 0.20000000000000001, 0.22500000000000001, 0.25, 0.27500000000000002, 0.30000000000000004, 0.32500000000000001, 0.35000000000000003, 0.375, 0.40000000000000002, 0.42500000000000004, 0.45000000000000001, 0.47500000000000003};
static const double arguments_lean_spectra_4[] = {0.375};
static const double expected_lean_spectra_4[] = {0.64350110879328437, 2.819842099193151, -2.1587989303424644, -1.4288992721907328, 1.5707963267948966, -1.5707963267948966, 3.1415926535897931, 0.0, 0.0, 0.0, 0.375, 0.75, 1.125, 1.5, 1.875, 2.25, 2.625, 3.0};
static const double arguments_lean_spectra_5[] = {0.125};
static const double expected_lean_spectra_5[] = {0.083141231888441233, -1.7126933813990606, 0.21866894587394198, -1.9295669970654687, 1.4876550949064553, -2.9996955989856291, 1.3521273809209546, -2.7828219833192209, 0.083141231888441233, -1.7126933813990606, 0.21866894587394198, -1.9295669970654687, 1.4876550949064553, -2.9996955989856291, 1.3521273809209546, -2.7828219833192209, 0.083141231888441233, -1.7126933813990606, 0.21866894587394198, -1.9295669970654687, 0.0, 0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875, 1.0, 1.125, 1.25, 1.375, 1.5, 1.625, 1.75, 1.875, 2.0, 2.125, 2.25, 2.375};
static const double arguments_lean_spectra_6[] = {0.25};
static const double expected_lean_spectra_6[] = {1.0, 0.0, 1.0139824605114018, 0.95618852549495781, 0.0, 1.0265098389087255, 0.0, 0.25, 0.5, 0.75, 1.0, 1.25};
static const double arguments_lean_spectra_7[] = {0.125};
static const double expected_lean_spectra_7[] = {1.0066922482029799, 0.98048897744558161, 0.92650138279062766, 1.0243372066608265, 1.0066922482029799, 0.98048897744558161, 0.92650138279062766, 1.0243372066608265, 0.0, 0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875};

static const xttest_reference_record records_lean_spectra[] = {
    {.feature = XTRACT_POWER_SPECTRUM, .series = &series_four_complex_bins, .arguments = arguments_lean_spectra_0, .expected = expected_lean_spectra_0, .expected_count = 8, .tolerance = 0.0},
    {.feature = XTRACT_MAGNITUDE_SPECTRUM, .series = &series_four_complex_bins, .arguments = arguments_lean_spectra_1, .expected = expected_lean_spectra_1, .expected_count = 8, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_POWER_SPECTRUM, .series = &series_twenty_complex_bins_cycle, .arguments = arguments_lean_spectra_2, .expected = expected_lean_spectra_2, .expected_count = 40, .tolerance = 4.4500000000000003e-16},
    {.feature = XTRACT_MAGNITUDE_SPECTRUM, .series = &series_twenty_complex_bins_cycle, .arguments = arguments_lean_spectra_3, .expected = expected_lean_spectra_3, .expected_count = 40, .tolerance = 5.5599999999999996e-16},
    {.feature = XTRACT_PHASE_SPECTRUM, .series = &series_nine_complex_bins_every_quadrant, .arguments = arguments_lean_spectra_4, .expected = expected_lean_spectra_4, .expected_count = 18, .tolerance = 6.6699999999999999e-16},
    {.feature = XTRACT_PHASE_SPECTRUM, .series = &series_twenty_complex_bins_cycle, .arguments = arguments_lean_spectra_5, .expected = expected_lean_spectra_5, .expected_count = 40, .tolerance = 6.6699999999999999e-16},
    {.feature = XTRACT_LOG_SPECTRUM, .series = &series_six_complex_bins_two_below_the_floor, .arguments = arguments_lean_spectra_6, .expected = expected_lean_spectra_6, .expected_count = 12, .tolerance = 3.34e-16},
    {.feature = XTRACT_LOG_SPECTRUM, .series = &series_eight_complex_bins_cycle, .arguments = arguments_lean_spectra_7, .expected = expected_lean_spectra_7, .expected_count = 16, .tolerance = 3.34e-16},
};

static const xttest_reference_source source_lean_spectra = {.id = "lean_spectra", .name = "Theorems about the definitions of the spectra made from a complex spectrum, checked by Lean", .level = 3, .record_count = 8, .records = records_lean_spectra};

static const double expected_lean_spectral_moments_0[] = {368.75};
static const double expected_lean_spectral_moments_1[] = {368.75};
static const double arguments_lean_spectral_moments_2[] = {368.75};
static const double expected_lean_spectral_moments_2[] = {349960.9375};
static const double arguments_lean_spectral_moments_3[] = {368.75};
static const double expected_lean_spectral_moments_3[] = {349960.9375};
static const double arguments_lean_spectral_moments_4[] = {349960.9375};
static const double expected_lean_spectral_moments_4[] = {591.57496355068986};
static const double arguments_lean_spectral_moments_5[] = {368.75, 591.57496355068986};
static const double expected_lean_spectral_moments_5[] = {3.6831286391858105};
static const double arguments_lean_spectral_moments_6[] = {368.75, 591.57496355068986};
static const double expected_lean_spectral_moments_6[] = {14.021266455496848};
static const double expected_lean_spectral_moments_7[] = {3878.7535046863486};
static const double expected_lean_spectral_moments_8[] = {3878.7535046863486};
static const double arguments_lean_spectral_moments_9[] = {3878.7535046863486};
static const double expected_lean_spectral_moments_9[] = {28559494.573890924};
static const double arguments_lean_spectral_moments_10[] = {3878.7535046863486};
static const double expected_lean_spectral_moments_10[] = {28559494.573890924};
static const double arguments_lean_spectral_moments_11[] = {28559494.573890924};
static const double expected_lean_spectral_moments_11[] = {5344.1083984038842};
static const double arguments_lean_spectral_moments_12[] = {3878.7535046863486, 5344.1083984038842};
static const double expected_lean_spectral_moments_12[] = {1.6366275047795322};
static const double arguments_lean_spectral_moments_13[] = {3878.7535046863486, 5344.1083984038842};
static const double expected_lean_spectral_moments_13[] = {1.7582761902403139};
static const double expected_lean_spectral_moments_14[] = {10988.862800994606};
static const double expected_lean_spectral_moments_15[] = {10988.862800994606};
static const double arguments_lean_spectral_moments_16[] = {10988.862800994606};
static const double expected_lean_spectral_moments_16[] = {42446787.46707546};
static const double arguments_lean_spectral_moments_17[] = {10988.862800994606};
static const double expected_lean_spectral_moments_17[] = {42446787.46707546};
static const double arguments_lean_spectral_moments_18[] = {42446787.46707546};
static const double expected_lean_spectral_moments_18[] = {6515.1199119490857};
static const double arguments_lean_spectral_moments_19[] = {10988.862800994606, 6515.1199119490857};
static const double expected_lean_spectral_moments_19[] = {0.0011668283193139112};
static const double arguments_lean_spectral_moments_20[] = {10988.862800994606, 6515.1199119490857};
static const double expected_lean_spectral_moments_20[] = {-1.2780145766260447};
static const double expected_lean_spectral_moments_21[] = {11003.466796875};
static const double expected_lean_spectral_moments_22[] = {11003.466796875};
static const double arguments_lean_spectral_moments_23[] = {11003.466796875};
static const double expected_lean_spectral_moments_23[] = {40516720.440387726};
static const double arguments_lean_spectral_moments_24[] = {11003.466796875};
static const double expected_lean_spectral_moments_24[] = {40516720.440387726};
static const double arguments_lean_spectral_moments_25[] = {40516720.440387726};
static const double expected_lean_spectral_moments_25[] = {6365.2745769831272};
static const double arguments_lean_spectral_moments_26[] = {11003.466796875, 6365.2745769831272};
static const double expected_lean_spectral_moments_26[] = {-1.2000091553083625};
static const double expected_lean_spectral_moments_27[] = {10988.862800994606};
static const double expected_lean_spectral_moments_28[] = {10988.862800994606};
static const double arguments_lean_spectral_moments_29[] = {10988.862800994606};
static const double expected_lean_spectral_moments_29[] = {42446787.46707546};
static const double arguments_lean_spectral_moments_30[] = {10988.862800994606};
static const double expected_lean_spectral_moments_30[] = {42446787.46707546};
static const double arguments_lean_spectral_moments_31[] = {10988.862800994606, 6515.1199119490857};
static const double expected_lean_spectral_moments_31[] = {0.0011668283193139112};
static const double arguments_lean_spectral_moments_32[] = {10988.862800994606, 6515.1199119490857};
static const double expected_lean_spectral_moments_32[] = {-1.2780145766260447};
static const double expected_lean_spectral_moments_33[] = {10988.862800994606};
static const double expected_lean_spectral_moments_34[] = {10988.862800994606};
static const double arguments_lean_spectral_moments_35[] = {10988.862800994606};
static const double expected_lean_spectral_moments_35[] = {42446787.46707546};
static const double arguments_lean_spectral_moments_36[] = {10988.862800994606};
static const double expected_lean_spectral_moments_36[] = {42446787.46707546};
static const double arguments_lean_spectral_moments_37[] = {10988.862800994606, 6515.1199119490857};
static const double expected_lean_spectral_moments_37[] = {0.0011668283193139112};
static const double arguments_lean_spectral_moments_38[] = {10988.862800994606, 6515.1199119490857};
static const double expected_lean_spectral_moments_38[] = {-1.2780145766260447};
static const double expected_lean_spectral_moments_39[] = {10950.941781582855};
static const double expected_lean_spectral_moments_40[] = {10950.941781582855};
static const double arguments_lean_spectral_moments_41[] = {10950.941781582855};
static const double expected_lean_spectral_moments_41[] = {40281662.654957525};
static const double arguments_lean_spectral_moments_42[] = {10950.941781582855};
static const double expected_lean_spectral_moments_42[] = {40281662.654957525};
static const double arguments_lean_spectral_moments_43[] = {40281662.654957525};
static const double expected_lean_spectral_moments_43[] = {6346.7836464588527};
static const double arguments_lean_spectral_moments_44[] = {10950.941781582855, 6346.7836464588527};
static const double expected_lean_spectral_moments_44[] = {0.029544595688568147};
static const double arguments_lean_spectral_moments_45[] = {10950.941781582855, 6346.7836464588527};
static const double expected_lean_spectral_moments_45[] = {-1.2065115132535575};
static const double expected_lean_spectral_moments_46[] = {100.0};
static const double expected_lean_spectral_moments_47[] = {100.0};
static const double arguments_lean_spectral_moments_48[] = {100.0};
static const double expected_lean_spectral_moments_48[] = {0.0};
static const double arguments_lean_spectral_moments_49[] = {100.0};
static const double expected_lean_spectral_moments_49[] = {0.0};
static const double arguments_lean_spectral_moments_50[] = {0.0};
static const double expected_lean_spectral_moments_50[] = {0.0};
static const double arguments_lean_spectral_moments_51[] = {99.0, 1.0};
static const double expected_lean_spectral_moments_51[] = {1.0};
static const double arguments_lean_spectral_moments_52[] = {99.0, 1.0};
static const double expected_lean_spectral_moments_52[] = {-2.0};
static const double expected_lean_spectral_moments_53[] = {100.0};
static const double expected_lean_spectral_moments_54[] = {100.0};
static const double arguments_lean_spectral_moments_55[] = {100.0};
static const double expected_lean_spectral_moments_55[] = {0.0};
static const double arguments_lean_spectral_moments_56[] = {100.0};
static const double expected_lean_spectral_moments_56[] = {0.0};
static const double arguments_lean_spectral_moments_57[] = {99.0, 1.0};
static const double expected_lean_spectral_moments_57[] = {1.0};
static const double arguments_lean_spectral_moments_58[] = {99.0, 1.0};
static const double expected_lean_spectral_moments_58[] = {-2.0};
static const double expected_lean_spectral_moments_59[] = {100.0};
static const double expected_lean_spectral_moments_60[] = {100.0};
static const double arguments_lean_spectral_moments_61[] = {100.0};
static const double expected_lean_spectral_moments_61[] = {2.8328471873628494e-219};
static const double arguments_lean_spectral_moments_62[] = {100.0};
static const double expected_lean_spectral_moments_62[] = {2.8328471873628494e-219};
static const double arguments_lean_spectral_moments_63[] = {2.8328471873628494e-219};
static const double expected_lean_spectral_moments_63[] = {5.3224498000101884e-110};
static const double arguments_lean_spectral_moments_64[] = {100.0, 5.3224498000101884e-110};
static const double expected_lean_spectral_moments_64[] = {2.4049076047604052e+111};
static const double arguments_lean_spectral_moments_65[] = {100.0, 5.3224498000101884e-110};
static const double expected_lean_spectral_moments_65[] = {5.7835805874344294e+222};
static const double arguments_lean_spectral_moments_66[] = {100.0, 2.2250738585072014e-308};
static const double expected_lean_spectral_moments_66[] = {0.0};
static const double arguments_lean_spectral_moments_67[] = {100.0, 2.2250738585072014e-308};
static const double expected_lean_spectral_moments_67[] = {-3.0};
static const double arguments_lean_spectral_moments_68[] = {0.0, 3.5221018286841338e-133};
static const double expected_lean_spectral_moments_68[] = {1.7668470647783843e+72};
static const double arguments_lean_spectral_moments_69[] = {0.0, 3.5221018286841338e-133};
static const double expected_lean_spectral_moments_69[] = {3.1217485503159922e+144};

static const xttest_reference_record records_lean_spectral_moments[] = {
    {.feature = XTRACT_SPECTRAL_CENTROID, .series = &series_uneven_spectrum_with_a_zero, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_moments_0, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_MEAN, .series = &series_uneven_spectrum_with_a_zero, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_moments_1, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_VARIANCE, .series = &series_uneven_spectrum_with_a_zero, .arguments = arguments_lean_spectral_moments_2, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_moments_2, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPREAD, .series = &series_uneven_spectrum_with_a_zero, .arguments = arguments_lean_spectral_moments_3, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_moments_3, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_spectral_moments_4, .expected = expected_lean_spectral_moments_4, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_SPECTRAL_SKEWNESS, .series = &series_uneven_spectrum_with_a_zero, .arguments = arguments_lean_spectral_moments_5, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_moments_5, .expected_count = 1, .tolerance = 2.67e-15},
    {.feature = XTRACT_SPECTRAL_KURTOSIS, .series = &series_uneven_spectrum_with_a_zero, .arguments = arguments_lean_spectral_moments_6, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_moments_6, .expected_count = 1, .tolerance = 3.6700000000000001e-15},
    {.feature = XTRACT_SPECTRAL_CENTROID, .series = &series_decaying_spectrum_128_bins, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_moments_7, .expected_count = 1, .tolerance = 2.8599999999999999e-14},
    {.feature = XTRACT_SPECTRAL_MEAN, .series = &series_decaying_spectrum_128_bins, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_moments_8, .expected_count = 1, .tolerance = 2.8599999999999999e-14},
    {.feature = XTRACT_SPECTRAL_VARIANCE, .series = &series_decaying_spectrum_128_bins, .arguments = arguments_lean_spectral_moments_9, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_moments_9, .expected_count = 1, .tolerance = 2.8900000000000002e-14},
    {.feature = XTRACT_SPREAD, .series = &series_decaying_spectrum_128_bins, .arguments = arguments_lean_spectral_moments_10, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_moments_10, .expected_count = 1, .tolerance = 2.8900000000000002e-14},
    {.feature = XTRACT_SPECTRAL_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_spectral_moments_11, .expected = expected_lean_spectral_moments_11, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_SPECTRAL_SKEWNESS, .series = &series_decaying_spectrum_128_bins, .arguments = arguments_lean_spectral_moments_12, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_moments_12, .expected_count = 1, .tolerance = 3.24e-14},
    {.feature = XTRACT_SPECTRAL_KURTOSIS, .series = &series_decaying_spectrum_128_bins, .arguments = arguments_lean_spectral_moments_13, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_moments_13, .expected_count = 1, .tolerance = 8.0499999999999998e-14},
    {.feature = XTRACT_SPECTRAL_CENTROID, .series = &series_spectrum_512_bins_seed_4, .arguments = NULL, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_spectral_moments_14, .expected_count = 1, .tolerance = 1.1399999999999999e-13},
    {.feature = XTRACT_SPECTRAL_MEAN, .series = &series_spectrum_512_bins_seed_4, .arguments = NULL, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_spectral_moments_15, .expected_count = 1, .tolerance = 1.1399999999999999e-13},
    {.feature = XTRACT_SPECTRAL_VARIANCE, .series = &series_spectrum_512_bins_seed_4, .arguments = arguments_lean_spectral_moments_16, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_spectral_moments_16, .expected_count = 1, .tolerance = 1.1499999999999999e-13},
    {.feature = XTRACT_SPREAD, .series = &series_spectrum_512_bins_seed_4, .arguments = arguments_lean_spectral_moments_17, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_spectral_moments_17, .expected_count = 1, .tolerance = 1.1499999999999999e-13},
    {.feature = XTRACT_SPECTRAL_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_spectral_moments_18, .expected = expected_lean_spectral_moments_18, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_SPECTRAL_SKEWNESS, .series = &series_spectrum_512_bins_seed_4, .arguments = arguments_lean_spectral_moments_19, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_spectral_moments_19, .expected_count = 1, .tolerance = 6.2599999999999996e-11},
    {.feature = XTRACT_SPECTRAL_KURTOSIS, .series = &series_spectrum_512_bins_seed_4, .arguments = arguments_lean_spectral_moments_20, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_spectral_moments_20, .expected_count = 1, .tolerance = 1.5599999999999999e-13},
    {.feature = XTRACT_SPECTRAL_CENTROID, .series = &series_flat_spectrum_512_bins, .arguments = NULL, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_spectral_moments_21, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_MEAN, .series = &series_flat_spectrum_512_bins, .arguments = NULL, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_spectral_moments_22, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_VARIANCE, .series = &series_flat_spectrum_512_bins, .arguments = arguments_lean_spectral_moments_23, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_spectral_moments_23, .expected_count = 1, .tolerance = 1.1499999999999999e-13},
    {.feature = XTRACT_SPREAD, .series = &series_flat_spectrum_512_bins, .arguments = arguments_lean_spectral_moments_24, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_spectral_moments_24, .expected_count = 1, .tolerance = 1.1499999999999999e-13},
    {.feature = XTRACT_SPECTRAL_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_spectral_moments_25, .expected = expected_lean_spectral_moments_25, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_SPECTRAL_KURTOSIS, .series = &series_flat_spectrum_512_bins, .arguments = arguments_lean_spectral_moments_26, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_spectral_moments_26, .expected_count = 1, .tolerance = 1.7299999999999999e-13},
    {.feature = XTRACT_SPECTRAL_CENTROID, .series = &series_spectrum_512_bins_seed_4_times_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_spectral_moments_27, .expected_count = 1, .tolerance = 1.1399999999999999e-13},
    {.feature = XTRACT_SPECTRAL_MEAN, .series = &series_spectrum_512_bins_seed_4_times_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_spectral_moments_28, .expected_count = 1, .tolerance = 1.1399999999999999e-13},
    {.feature = XTRACT_SPECTRAL_VARIANCE, .series = &series_spectrum_512_bins_seed_4_times_65536, .arguments = arguments_lean_spectral_moments_29, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_spectral_moments_29, .expected_count = 1, .tolerance = 1.1499999999999999e-13},
    {.feature = XTRACT_SPREAD, .series = &series_spectrum_512_bins_seed_4_times_65536, .arguments = arguments_lean_spectral_moments_30, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_spectral_moments_30, .expected_count = 1, .tolerance = 1.1499999999999999e-13},
    {.feature = XTRACT_SPECTRAL_SKEWNESS, .series = &series_spectrum_512_bins_seed_4_times_65536, .arguments = arguments_lean_spectral_moments_31, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_spectral_moments_31, .expected_count = 1, .tolerance = 6.2599999999999996e-11},
    {.feature = XTRACT_SPECTRAL_KURTOSIS, .series = &series_spectrum_512_bins_seed_4_times_65536, .arguments = arguments_lean_spectral_moments_32, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_spectral_moments_32, .expected_count = 1, .tolerance = 1.5599999999999999e-13},
    {.feature = XTRACT_SPECTRAL_CENTROID, .series = &series_spectrum_512_bins_seed_4_over_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_spectral_moments_33, .expected_count = 1, .tolerance = 1.1399999999999999e-13},
    {.feature = XTRACT_SPECTRAL_MEAN, .series = &series_spectrum_512_bins_seed_4_over_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_spectral_moments_34, .expected_count = 1, .tolerance = 1.1399999999999999e-13},
    {.feature = XTRACT_SPECTRAL_VARIANCE, .series = &series_spectrum_512_bins_seed_4_over_65536, .arguments = arguments_lean_spectral_moments_35, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_spectral_moments_35, .expected_count = 1, .tolerance = 1.1499999999999999e-13},
    {.feature = XTRACT_SPREAD, .series = &series_spectrum_512_bins_seed_4_over_65536, .arguments = arguments_lean_spectral_moments_36, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_spectral_moments_36, .expected_count = 1, .tolerance = 1.1499999999999999e-13},
    {.feature = XTRACT_SPECTRAL_SKEWNESS, .series = &series_spectrum_512_bins_seed_4_over_65536, .arguments = arguments_lean_spectral_moments_37, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_spectral_moments_37, .expected_count = 1, .tolerance = 6.2599999999999996e-11},
    {.feature = XTRACT_SPECTRAL_KURTOSIS, .series = &series_spectrum_512_bins_seed_4_over_65536, .arguments = arguments_lean_spectral_moments_38, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_spectral_moments_38, .expected_count = 1, .tolerance = 1.5599999999999999e-13},
    {.feature = XTRACT_SPECTRAL_CENTROID, .series = &series_spectrum_2048_bins_seed_5, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_spectral_moments_39, .expected_count = 1, .tolerance = 4.5499999999999998e-13},
    {.feature = XTRACT_SPECTRAL_MEAN, .series = &series_spectrum_2048_bins_seed_5, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_spectral_moments_40, .expected_count = 1, .tolerance = 4.5499999999999998e-13},
    {.feature = XTRACT_SPECTRAL_VARIANCE, .series = &series_spectrum_2048_bins_seed_5, .arguments = arguments_lean_spectral_moments_41, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_spectral_moments_41, .expected_count = 1, .tolerance = 4.5599999999999998e-13},
    {.feature = XTRACT_SPREAD, .series = &series_spectrum_2048_bins_seed_5, .arguments = arguments_lean_spectral_moments_42, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_spectral_moments_42, .expected_count = 1, .tolerance = 4.5599999999999998e-13},
    {.feature = XTRACT_SPECTRAL_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_spectral_moments_43, .expected = expected_lean_spectral_moments_43, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_SPECTRAL_SKEWNESS, .series = &series_spectrum_2048_bins_seed_5, .arguments = arguments_lean_spectral_moments_44, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_spectral_moments_44, .expected_count = 1, .tolerance = 1.0299999999999999e-11},
    {.feature = XTRACT_SPECTRAL_KURTOSIS, .series = &series_spectrum_2048_bins_seed_5, .arguments = arguments_lean_spectral_moments_45, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_spectral_moments_45, .expected_count = 1, .tolerance = 6.7900000000000004e-13},
    {.feature = XTRACT_SPECTRAL_CENTROID, .series = &series_spectrum_of_one_bin, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_spectral_moments_46, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_MEAN, .series = &series_spectrum_of_one_bin, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_spectral_moments_47, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_VARIANCE, .series = &series_spectrum_of_one_bin, .arguments = arguments_lean_spectral_moments_48, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_spectral_moments_48, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPREAD, .series = &series_spectrum_of_one_bin, .arguments = arguments_lean_spectral_moments_49, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_spectral_moments_49, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_spectral_moments_50, .expected = expected_lean_spectral_moments_50, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_SKEWNESS, .series = &series_spectrum_of_one_bin, .arguments = arguments_lean_spectral_moments_51, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_spectral_moments_51, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_KURTOSIS, .series = &series_spectrum_of_one_bin, .arguments = arguments_lean_spectral_moments_52, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_spectral_moments_52, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_CENTROID, .series = &series_spectrum_with_the_least_amplitude_sum, .arguments = NULL, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_moments_53, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_MEAN, .series = &series_spectrum_with_the_least_amplitude_sum, .arguments = NULL, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_moments_54, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_VARIANCE, .series = &series_spectrum_with_the_least_amplitude_sum, .arguments = arguments_lean_spectral_moments_55, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_moments_55, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPREAD, .series = &series_spectrum_with_the_least_amplitude_sum, .arguments = arguments_lean_spectral_moments_56, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_moments_56, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_SKEWNESS, .series = &series_spectrum_with_the_least_amplitude_sum, .arguments = arguments_lean_spectral_moments_57, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_moments_57, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_KURTOSIS, .series = &series_spectrum_with_the_least_amplitude_sum, .arguments = arguments_lean_spectral_moments_58, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_moments_58, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_CENTROID, .series = &series_spectrum_with_a_small_standard_deviation, .arguments = NULL, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_moments_59, .expected_count = 1, .tolerance = 5.5599999999999996e-16},
    {.feature = XTRACT_SPECTRAL_MEAN, .series = &series_spectrum_with_a_small_standard_deviation, .arguments = NULL, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_moments_60, .expected_count = 1, .tolerance = 5.5599999999999996e-16},
    {.feature = XTRACT_SPECTRAL_VARIANCE, .series = &series_spectrum_with_a_small_standard_deviation, .arguments = arguments_lean_spectral_moments_61, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_moments_61, .expected_count = 1, .tolerance = 8.8900000000000005e-16},
    {.feature = XTRACT_SPREAD, .series = &series_spectrum_with_a_small_standard_deviation, .arguments = arguments_lean_spectral_moments_62, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_moments_62, .expected_count = 1, .tolerance = 8.8900000000000005e-16},
    {.feature = XTRACT_SPECTRAL_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_spectral_moments_63, .expected = expected_lean_spectral_moments_63, .expected_count = 1, .tolerance = 1.12e-16},
    {.feature = XTRACT_SPECTRAL_SKEWNESS, .series = &series_spectrum_with_a_small_standard_deviation, .arguments = arguments_lean_spectral_moments_64, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_moments_64, .expected_count = 1, .tolerance = 1.4500000000000001e-15},
    {.feature = XTRACT_SPECTRAL_KURTOSIS, .series = &series_spectrum_with_a_small_standard_deviation, .arguments = arguments_lean_spectral_moments_65, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_moments_65, .expected_count = 1, .tolerance = 2.0000000000000002e-15},
    {.feature = XTRACT_SPECTRAL_SKEWNESS, .series = &series_spectrum_of_one_bin, .arguments = arguments_lean_spectral_moments_66, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_moments_66, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_KURTOSIS, .series = &series_spectrum_of_one_bin, .arguments = arguments_lean_spectral_moments_67, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_moments_67, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_SKEWNESS, .series = &series_spectrum_with_small_third_and_fourth_moments, .arguments = arguments_lean_spectral_moments_68, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_moments_68, .expected_count = 1, .tolerance = 1.4500000000000001e-15},
    {.feature = XTRACT_SPECTRAL_KURTOSIS, .series = &series_spectrum_with_small_third_and_fourth_moments, .arguments = arguments_lean_spectral_moments_69, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_moments_69, .expected_count = 1, .tolerance = 2.0000000000000002e-15},
};

static const xttest_reference_source source_lean_spectral_moments = {.id = "lean_spectral_moments", .name = "Theorems about the definitions of the spectral moments, checked by Lean", .level = 3, .record_count = 70, .records = records_lean_spectral_moments};

static const double expected_lean_spectral_shape_0[] = {0.375};
static const double expected_lean_spectral_shape_1[] = {0.34375};
static const double expected_lean_spectral_shape_2[] = {0.28125};
static const double expected_lean_spectral_shape_3[] = {1.7826086956521738};
static const double expected_lean_spectral_shape_4[] = {0.66462167689161555};
static const double expected_lean_spectral_shape_5[] = {0.012631578947368421};
static const double expected_lean_spectral_shape_6[] = {0.021052631578947368};
static const double expected_lean_spectral_shape_7[] = {0.96631578947368424};
static const double expected_lean_spectral_shape_8[] = {1.4782608695652175};
static const double expected_lean_spectral_shape_9[] = {0.49116005873715129};
static const double expected_lean_spectral_shape_10[] = {0.0021241107959000384};
static const double expected_lean_spectral_shape_11[] = {0.024263332715582991};
static const double expected_lean_spectral_shape_12[] = {0.97361255648851697};
static const double expected_lean_spectral_shape_13[] = {1.2764652430713312};
static const double expected_lean_spectral_shape_14[] = {0.43330984263754718};
static const double expected_lean_spectral_shape_15[] = {0.007874015748031496};
static const double expected_lean_spectral_shape_16[] = {0.023622047244094488};
static const double expected_lean_spectral_shape_17[] = {0.96850393700787396};
static const double expected_lean_spectral_shape_18[] = {1.0158730158730158};
static const double expected_lean_spectral_shape_19[] = {0.007874015748031496};
static const double expected_lean_spectral_shape_20[] = {0.0021241107959000384};
static const double expected_lean_spectral_shape_21[] = {0.024263332715582991};
static const double expected_lean_spectral_shape_22[] = {0.97361255648851697};
static const double expected_lean_spectral_shape_23[] = {1.2764652430713312};
static const double expected_lean_spectral_shape_24[] = {0.43330984263754718};
static const double expected_lean_spectral_shape_25[] = {0.0021241107959000384};
static const double expected_lean_spectral_shape_26[] = {0.024263332715582991};
static const double expected_lean_spectral_shape_27[] = {0.97361255648851697};
static const double expected_lean_spectral_shape_28[] = {1.2764652430713312};
static const double expected_lean_spectral_shape_29[] = {0.43330984263754718};
static const double expected_lean_spectral_shape_30[] = {0.0020220083095108215};
static const double expected_lean_spectral_shape_31[] = {0.0087524659888358891};
static const double expected_lean_spectral_shape_32[] = {0.98922552570165334};
static const double expected_lean_spectral_shape_33[] = {0.98651577369312993};
static const double expected_lean_spectral_shape_34[] = {0.49614844457122115};
static const double expected_lean_spectral_shape_35[] = {1.0};
static const double expected_lean_spectral_shape_36[] = {1.0};
static const double expected_lean_spectral_shape_37[] = {0.33333333333333331};
static const double expected_lean_spectral_shape_38[] = {0.33333333333333331};
static const double expected_lean_spectral_shape_39[] = {0.33333333333333331};
static const double expected_lean_spectral_shape_40[] = {2.0};
static const double expected_lean_spectral_shape_41[] = {1.0};
static const double arguments_lean_spectral_shape_42[] = {172.265625, 71.875};
static const double expected_lean_spectral_shape_42[] = {516.796875};
static const double arguments_lean_spectral_shape_43[] = {24.0, 95.0};
static const double expected_lean_spectral_shape_43[] = {22728.0};
static const double arguments_lean_spectral_shape_44[] = {21.533203125, 95.0};
static const double expected_lean_spectral_shape_44[] = {20844.140625};
static const double arguments_lean_spectral_shape_45[] = {21.533203125, 95.0};
static const double expected_lean_spectral_shape_45[] = {20930.2734375};
static const double arguments_lean_spectral_shape_46[] = {21.533203125, 95.0};
static const double expected_lean_spectral_shape_46[] = {20844.140625};
static const double arguments_lean_spectral_shape_47[] = {21.533203125, 95.0};
static const double expected_lean_spectral_shape_47[] = {20844.140625};
static const double arguments_lean_spectral_shape_48[] = {5.38330078125, 95.0};
static const double expected_lean_spectral_shape_48[] = {20989.48974609375};
static const double arguments_lean_spectral_shape_49[] = {22050.0, 95.0};
static const double expected_lean_spectral_shape_49[] = {0.0};
static const double arguments_lean_spectral_shape_50[] = {21.533203125, 0.0};
static const double expected_lean_spectral_shape_50[] = {0.0};
static const double arguments_lean_spectral_shape_51[] = {21.533203125, 100.0};
static const double expected_lean_spectral_shape_51[] = {22028.466796875};
static const double expected_lean_spectral_shape_52[] = {0.00025000000000000001};
static const double expected_lean_spectral_shape_53[] = {-2.5277684622846678e-06};
static const double expected_lean_spectral_shape_54[] = {-7.0399156555279178e-10};
static const double expected_lean_spectral_shape_55[] = {0.0};
static const double expected_lean_spectral_shape_56[] = {-7.0399156555279178e-10};
static const double expected_lean_spectral_shape_57[] = {-7.0399156555279178e-10};
static const double expected_lean_spectral_shape_58[] = {-8.2762262937890845e-10};
static const double expected_lean_spectral_shape_59[] = {-0.01};
static const double expected_lean_spectral_shape_60[] = {1.1247284486357991e+161};
static const double expected_lean_spectral_shape_61[] = {35184372088832.0};

static const xttest_reference_record records_lean_spectral_shape[] = {
    {.feature = XTRACT_TRISTIMULUS_1, .series = &series_harmonic_spectrum_with_a_zero, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_shape_0, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_TRISTIMULUS_2, .series = &series_harmonic_spectrum_with_a_zero, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_shape_1, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_TRISTIMULUS_3, .series = &series_harmonic_spectrum_with_a_zero, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_shape_2, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ODD_EVEN_RATIO, .series = &series_harmonic_spectrum_with_a_zero, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_shape_3, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_IRREGULARITY_J, .series = &series_harmonic_spectrum_with_a_zero, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_shape_4, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_TRISTIMULUS_1, .series = &series_falling_harmonics_between_empty_bins, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_shape_5, .expected_count = 1, .tolerance = 2.2400000000000001e-14},
    {.feature = XTRACT_TRISTIMULUS_2, .series = &series_falling_harmonics_between_empty_bins, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_shape_6, .expected_count = 1, .tolerance = 2.26e-14},
    {.feature = XTRACT_TRISTIMULUS_3, .series = &series_falling_harmonics_between_empty_bins, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_shape_7, .expected_count = 1, .tolerance = 4.4000000000000002e-14},
    {.feature = XTRACT_ODD_EVEN_RATIO, .series = &series_falling_harmonics_between_empty_bins, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_shape_8, .expected_count = 1, .tolerance = 2.23e-14},
    {.feature = XTRACT_IRREGULARITY_J, .series = &series_falling_harmonics_between_empty_bins, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_shape_9, .expected_count = 1, .tolerance = 4.4900000000000003e-14},
    {.feature = XTRACT_TRISTIMULUS_1, .series = &series_harmonics_among_512_bins_seed_6, .arguments = NULL, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_spectral_shape_10, .expected_count = 1, .tolerance = 1.43e-14},
    {.feature = XTRACT_TRISTIMULUS_2, .series = &series_harmonics_among_512_bins_seed_6, .arguments = NULL, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_spectral_shape_11, .expected_count = 1, .tolerance = 1.4500000000000001e-14},
    {.feature = XTRACT_TRISTIMULUS_3, .series = &series_harmonics_among_512_bins_seed_6, .arguments = NULL, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_spectral_shape_12, .expected_count = 1, .tolerance = 2.7799999999999999e-14},
    {.feature = XTRACT_ODD_EVEN_RATIO, .series = &series_harmonics_among_512_bins_seed_6, .arguments = NULL, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_spectral_shape_13, .expected_count = 1, .tolerance = 1.41e-14},
    {.feature = XTRACT_IRREGULARITY_J, .series = &series_harmonics_among_512_bins_seed_6, .arguments = NULL, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_spectral_shape_14, .expected_count = 1, .tolerance = 2.87e-14},
    {.feature = XTRACT_TRISTIMULUS_1, .series = &series_flat_harmonics_among_512_bins, .arguments = NULL, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_spectral_shape_15, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_TRISTIMULUS_2, .series = &series_flat_harmonics_among_512_bins, .arguments = NULL, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_spectral_shape_16, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_TRISTIMULUS_3, .series = &series_flat_harmonics_among_512_bins, .arguments = NULL, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_spectral_shape_17, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_ODD_EVEN_RATIO, .series = &series_flat_harmonics_among_512_bins, .arguments = NULL, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_spectral_shape_18, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_IRREGULARITY_J, .series = &series_flat_harmonics_among_512_bins, .arguments = NULL, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_spectral_shape_19, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_TRISTIMULUS_1, .series = &series_harmonics_among_512_bins_seed_6_times_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_spectral_shape_20, .expected_count = 1, .tolerance = 1.43e-14},
    {.feature = XTRACT_TRISTIMULUS_2, .series = &series_harmonics_among_512_bins_seed_6_times_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_spectral_shape_21, .expected_count = 1, .tolerance = 1.4500000000000001e-14},
    {.feature = XTRACT_TRISTIMULUS_3, .series = &series_harmonics_among_512_bins_seed_6_times_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_spectral_shape_22, .expected_count = 1, .tolerance = 2.7799999999999999e-14},
    {.feature = XTRACT_ODD_EVEN_RATIO, .series = &series_harmonics_among_512_bins_seed_6_times_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_spectral_shape_23, .expected_count = 1, .tolerance = 1.41e-14},
    {.feature = XTRACT_IRREGULARITY_J, .series = &series_harmonics_among_512_bins_seed_6_times_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_spectral_shape_24, .expected_count = 1, .tolerance = 2.87e-14},
    {.feature = XTRACT_TRISTIMULUS_1, .series = &series_harmonics_among_512_bins_seed_6_over_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_spectral_shape_25, .expected_count = 1, .tolerance = 1.43e-14},
    {.feature = XTRACT_TRISTIMULUS_2, .series = &series_harmonics_among_512_bins_seed_6_over_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_spectral_shape_26, .expected_count = 1, .tolerance = 1.4500000000000001e-14},
    {.feature = XTRACT_TRISTIMULUS_3, .series = &series_harmonics_among_512_bins_seed_6_over_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_spectral_shape_27, .expected_count = 1, .tolerance = 2.7799999999999999e-14},
    {.feature = XTRACT_ODD_EVEN_RATIO, .series = &series_harmonics_among_512_bins_seed_6_over_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_spectral_shape_28, .expected_count = 1, .tolerance = 1.41e-14},
    {.feature = XTRACT_IRREGULARITY_J, .series = &series_harmonics_among_512_bins_seed_6_over_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_spectral_shape_29, .expected_count = 1, .tolerance = 2.87e-14},
    {.feature = XTRACT_TRISTIMULUS_1, .series = &series_harmonics_among_2048_bins_seed_7, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_spectral_shape_30, .expected_count = 1, .tolerance = 5.6900000000000002e-14},
    {.feature = XTRACT_TRISTIMULUS_2, .series = &series_harmonics_among_2048_bins_seed_7, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_spectral_shape_31, .expected_count = 1, .tolerance = 5.7100000000000004e-14},
    {.feature = XTRACT_TRISTIMULUS_3, .series = &series_harmonics_among_2048_bins_seed_7, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_spectral_shape_32, .expected_count = 1, .tolerance = 1.1399999999999999e-13},
    {.feature = XTRACT_ODD_EVEN_RATIO, .series = &series_harmonics_among_2048_bins_seed_7, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_spectral_shape_33, .expected_count = 1, .tolerance = 5.6800000000000002e-14},
    {.feature = XTRACT_IRREGULARITY_J, .series = &series_harmonics_among_2048_bins_seed_7, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_spectral_shape_34, .expected_count = 1, .tolerance = 1.1399999999999999e-13},
    {.feature = XTRACT_TRISTIMULUS_1, .series = &series_spectrum_of_one_bin, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_spectral_shape_35, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_IRREGULARITY_J, .series = &series_spectrum_of_one_bin, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_spectral_shape_36, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_TRISTIMULUS_1, .series = &series_harmonics_with_the_least_amplitudes, .arguments = NULL, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_shape_37, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_TRISTIMULUS_2, .series = &series_harmonics_with_the_least_amplitudes, .arguments = NULL, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_shape_38, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_TRISTIMULUS_3, .series = &series_harmonics_with_the_least_amplitudes, .arguments = NULL, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_shape_39, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_ODD_EVEN_RATIO, .series = &series_harmonics_with_the_least_amplitudes, .arguments = NULL, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_shape_40, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_IRREGULARITY_J, .series = &series_harmonic_with_the_least_square, .arguments = NULL, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_shape_41, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ROLLOFF, .series = &series_harmonics_with_a_zero, .arguments = arguments_lean_spectral_shape_42, .varies = XTTEST_VARIES_SETTING, .setting = 1, .expected = expected_lean_spectral_shape_42, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ROLLOFF, .series = &series_falling_harmonics_cycle, .arguments = arguments_lean_spectral_shape_43, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_shape_43, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ROLLOFF, .series = &series_positive_1024_seed_1, .arguments = arguments_lean_spectral_shape_44, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_spectral_shape_44, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ROLLOFF, .series = &series_constant_1024, .arguments = arguments_lean_spectral_shape_45, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_spectral_shape_45, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ROLLOFF, .series = &series_positive_1024_seed_1_times_65536, .arguments = arguments_lean_spectral_shape_46, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_spectral_shape_46, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ROLLOFF, .series = &series_positive_1024_seed_1_over_65536, .arguments = arguments_lean_spectral_shape_47, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_spectral_shape_47, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ROLLOFF, .series = &series_positive_4096_seed_3, .arguments = arguments_lean_spectral_shape_48, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_spectral_shape_48, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ROLLOFF, .series = &series_one_value, .arguments = arguments_lean_spectral_shape_49, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_spectral_shape_49, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ROLLOFF, .series = &series_positive_1024_seed_1, .arguments = arguments_lean_spectral_shape_50, .varies = XTTEST_VARIES_SETTING, .setting = 1, .expected = expected_lean_spectral_shape_50, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ROLLOFF, .series = &series_positive_1024_seed_1, .arguments = arguments_lean_spectral_shape_51, .varies = XTTEST_VARIES_SETTING, .setting = 1, .expected = expected_lean_spectral_shape_51, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_SLOPE, .series = &series_spectrum_with_an_empty_first_bin, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_shape_52, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_SPECTRAL_SLOPE, .series = &series_falling_spectrum_64_bins, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_shape_53, .expected_count = 1, .tolerance = 6.1799999999999999e-14},
    {.feature = XTRACT_SPECTRAL_SLOPE, .series = &series_spectrum_512_bins_seed_4, .arguments = NULL, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_spectral_shape_54, .expected_count = 1, .tolerance = 5.5399999999999997e-11},
    {.feature = XTRACT_SPECTRAL_SLOPE, .series = &series_flat_spectrum_512_bins, .arguments = NULL, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_spectral_shape_55, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_SLOPE, .series = &series_spectrum_512_bins_seed_4_times_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_spectral_shape_56, .expected_count = 1, .tolerance = 5.5399999999999997e-11},
    {.feature = XTRACT_SPECTRAL_SLOPE, .series = &series_spectrum_512_bins_seed_4_over_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_spectral_shape_57, .expected_count = 1, .tolerance = 5.5399999999999997e-11},
    {.feature = XTRACT_SPECTRAL_SLOPE, .series = &series_spectrum_2048_bins_seed_5, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_spectral_shape_58, .expected_count = 1, .tolerance = 4.7600000000000002e-11},
    {.feature = XTRACT_SPECTRAL_SLOPE, .series = &series_spectrum_with_the_least_amplitude_sum, .arguments = NULL, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_shape_59, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_SPECTRAL_SLOPE, .series = &series_spectrum_with_the_least_frequency_spread, .arguments = NULL, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_spectral_shape_60, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_SLOPE, .series = &series_spectrum_of_two_bins_at_adjacent_frequencies, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_spectral_shape_61, .expected_count = 1, .tolerance = 0.0},
};

static const xttest_reference_source source_lean_spectral_shape = {.id = "lean_spectral_shape", .name = "Theorems about the definitions of the features of the shape of a spectrum, checked by Lean", .level = 3, .record_count = 62, .records = records_lean_spectral_shape};

static const double expected_lean_statistics_0[] = {10000002.0};
static const double arguments_lean_statistics_1[] = {10000002.0};
static const double expected_lean_statistics_1[] = {1.0};
static const double arguments_lean_statistics_2[] = {1.0};
static const double expected_lean_statistics_2[] = {1.0};
static const double expected_lean_statistics_3[] = {1.2};
static const double arguments_lean_statistics_4[] = {1.2};
static const double expected_lean_statistics_4[] = {0.009999999999999995};
static const double arguments_lean_statistics_5[] = {0.009999999999999995};
static const double expected_lean_statistics_5[] = {0.099999999999999978};
static const double expected_lean_statistics_6[] = {1000000.2};
static const double arguments_lean_statistics_7[] = {1000000.2};
static const double expected_lean_statistics_7[] = {0.01000000000698492};
static const double arguments_lean_statistics_8[] = {0.01000000000698492};
static const double expected_lean_statistics_8[] = {0.1000000000349246};
static const double expected_lean_statistics_9[] = {10000000.199999999};
static const double arguments_lean_statistics_10[] = {10000000.199999999};
static const double expected_lean_statistics_10[] = {0.01000000011175871};
static const double arguments_lean_statistics_11[] = {0.01000000011175871};
static const double expected_lean_statistics_11[] = {0.10000000055879354};
static const double expected_lean_statistics_12[] = {12.25};
static const double arguments_lean_statistics_13[] = {1.53125};
static const double expected_lean_statistics_13[] = {3.15625};
static const double expected_lean_statistics_14[] = {4.4799902343643563};
static const double expected_lean_statistics_15[] = {9.5};
static const double arguments_lean_statistics_16[] = {0.0};
static const double expected_lean_statistics_16[] = {1.0};
static const double expected_lean_statistics_17[] = {7.0};
static const double expected_lean_statistics_18[] = {1201.2};
static const double arguments_lean_statistics_19[] = {1.2};
static const double expected_lean_statistics_19[] = {0.099900099900099876};
static const double expected_lean_statistics_20[] = {1.2041553097462179};
static const double expected_lean_statistics_21[] = {1.3};
static const double arguments_lean_statistics_22[] = {1.1000000000000001};
static const double expected_lean_statistics_22[] = {1.2};
static const double expected_lean_statistics_23[] = {1001.0};
static const double arguments_lean_statistics_24[] = {1.53125, 4.5008679718472084};
static const double expected_lean_statistics_24[] = {0.096826596359780123};
static const double arguments_lean_statistics_25[] = {1.53125, 4.5008679718472084};
static const double expected_lean_statistics_25[] = {-0.74633778427086317};
static const double arguments_lean_statistics_26[] = {7.96875, 10.357140353099103};
static const double expected_lean_statistics_26[] = {1.4520532150546244};
static const double arguments_lean_statistics_27[] = {7.96875, 10.357140353099103};
static const double expected_lean_statistics_27[] = {0.7825555422584759};
static const double expected_lean_statistics_28[] = {1.5};
static const double expected_lean_statistics_29[] = {1.2};
static const double expected_lean_statistics_30[] = {0.125};
static const double arguments_lean_statistics_31[] = {1.5};
static const double expected_lean_statistics_31[] = {2.125};
static const double arguments_lean_statistics_32[] = {1.2};
static const double expected_lean_statistics_32[] = {0.099999999999999867};
static const double arguments_lean_statistics_33[] = {0.125};
static const double expected_lean_statistics_33[] = {0.75};
static const double expected_lean_statistics_34[] = {0.5};
static const double expected_lean_statistics_35[] = {0.5};
static const double arguments_lean_statistics_36[] = {9.5, 1.53125};
static const double expected_lean_statistics_36[] = {6.204081632653061};
static const double arguments_lean_statistics_37[] = {1.3, 1.2};
static const double expected_lean_statistics_37[] = {1.0833333333333335};
static const double arguments_lean_statistics_38[] = {-1.7976931348623157e+308};
static const double expected_lean_statistics_38[] = {-6.0};
static const double arguments_lean_statistics_39[] = {9.4999999999999982};
static const double expected_lean_statistics_39[] = {9.5};
static const double arguments_lean_statistics_40[] = {6.6752215755216041e-308, 2.2250738585072014e-308};
static const double expected_lean_statistics_40[] = {3.0};
static const double expected_lean_statistics_41[] = {5.0619238281249999};
static const double arguments_lean_statistics_42[] = {5.0619238281249999};
static const double expected_lean_statistics_42[] = {8.3446089052381165};
static const double arguments_lean_statistics_43[] = {8.3446089052381165};
static const double expected_lean_statistics_43[] = {2.8887036721059007};
static const double arguments_lean_statistics_44[] = {5.0619238281249999};
static const double expected_lean_statistics_44[] = {2.4991105842590331};
static const double arguments_lean_statistics_45[] = {5.0619238281249999, 2.8887036721059007};
static const double expected_lean_statistics_45[] = {-0.023111309774942728};
static const double arguments_lean_statistics_46[] = {5.0619238281249999, 2.8887036721059007};
static const double expected_lean_statistics_46[] = {-1.1987161666823305};
static const double expected_lean_statistics_47[] = {5183.4099999999999};
static const double expected_lean_statistics_48[] = {5.8274808206328528};
static const double expected_lean_statistics_49[] = {9.9700000000000006};
static const double arguments_lean_statistics_50[] = {-1.7976931348623157e+308};
static const double expected_lean_statistics_50[] = {0.01};
static const double expected_lean_statistics_51[] = {1024.0};
static const double expected_lean_statistics_52[] = {5.0350000000000001};
static const double arguments_lean_statistics_53[] = {5.0350000000000001};
static const double expected_lean_statistics_53[] = {2.5149999999999997};
static const double expected_lean_statistics_54[] = {0.0};
static const double arguments_lean_statistics_55[] = {9.9700000000000006, 5.0619238281249999};
static const double expected_lean_statistics_55[] = {1.9696068804127014};
static const double expected_lean_statistics_56[] = {0.17554687500000002};
static const double arguments_lean_statistics_57[] = {0.17554687500000002};
static const double expected_lean_statistics_57[] = {31.417547110215054};
static const double arguments_lean_statistics_58[] = {31.417547110215054};
static const double expected_lean_statistics_58[] = {5.6051357798197055};
static const double arguments_lean_statistics_59[] = {0.17554687500000002};
static const double expected_lean_statistics_59[] = {4.7984982299804688};
static const double arguments_lean_statistics_60[] = {0.17554687500000002, 5.6051357798197055};
static const double expected_lean_statistics_60[] = {0.0072192032686140993};
static const double arguments_lean_statistics_61[] = {0.17554687500000002, 5.6051357798197055};
static const double expected_lean_statistics_61[] = {-1.1284734862197907};
static const double expected_lean_statistics_62[] = {179.76000000000002};
static const double expected_lean_statistics_63[] = {5.6051478675577773};
static const double expected_lean_statistics_64[] = {9.9399999999999995};
static const double arguments_lean_statistics_65[] = {-1.7976931348623157e+308};
static const double expected_lean_statistics_65[] = {-9.9900000000000002};
static const double expected_lean_statistics_66[] = {1024.0};
static const double expected_lean_statistics_67[] = {0.12};
static const double arguments_lean_statistics_68[] = {0.12};
static const double expected_lean_statistics_68[] = {4.8049999999999997};
static const double expected_lean_statistics_69[] = {0.486328125};
static const double arguments_lean_statistics_70[] = {9.9399999999999995, 0.17554687500000002};
static const double expected_lean_statistics_70[] = {56.62305295950155};
static const double expected_lean_statistics_71[] = {2.75};
static const double arguments_lean_statistics_72[] = {2.75};
static const double expected_lean_statistics_72[] = {0.0};
static const double arguments_lean_statistics_73[] = {0.0};
static const double expected_lean_statistics_73[] = {0.0};
static const double arguments_lean_statistics_74[] = {2.75};
static const double expected_lean_statistics_74[] = {0.0};
static const double arguments_lean_statistics_75[] = {2.75, 2.2250738585072014e-308};
static const double expected_lean_statistics_75[] = {0.0};
static const double arguments_lean_statistics_76[] = {2.75, 2.2250738585072014e-308};
static const double expected_lean_statistics_76[] = {-3.0};
static const double expected_lean_statistics_77[] = {2816.0};
static const double expected_lean_statistics_78[] = {2.75};
static const double expected_lean_statistics_79[] = {2.75};
static const double arguments_lean_statistics_80[] = {-1.7976931348623157e+308};
static const double expected_lean_statistics_80[] = {2.75};
static const double expected_lean_statistics_81[] = {1024.0};
static const double expected_lean_statistics_82[] = {2.75};
static const double arguments_lean_statistics_83[] = {2.75};
static const double expected_lean_statistics_83[] = {0.0};
static const double expected_lean_statistics_84[] = {0.0};
static const double arguments_lean_statistics_85[] = {2.75, 2.75};
static const double expected_lean_statistics_85[] = {1.0};
static const double expected_lean_statistics_86[] = {331738.23999999999};
static const double arguments_lean_statistics_87[] = {331738.23999999999};
static const double expected_lean_statistics_87[] = {35839822345.908073};
static const double arguments_lean_statistics_88[] = {35839822345.908073};
static const double expected_lean_statistics_88[] = {189314.08385513231};
static const double arguments_lean_statistics_89[] = {331738.23999999999};
static const double expected_lean_statistics_89[] = {163781.71124999999};
static const double arguments_lean_statistics_90[] = {331738.23999999999, 189314.08385513231};
static const double expected_lean_statistics_90[] = {-0.023111309774942728};
static const double arguments_lean_statistics_91[] = {331738.23999999999, 189314.08385513231};
static const double expected_lean_statistics_91[] = {-1.1987161666823305};
static const double expected_lean_statistics_92[] = {339699957.75999999};
static const double expected_lean_statistics_93[] = {381909.78306099464};
static const double expected_lean_statistics_94[] = {653393.92000000004};
static const double arguments_lean_statistics_95[] = {-1.7976931348623157e+308};
static const double expected_lean_statistics_95[] = {655.36000000000001};
static const double expected_lean_statistics_96[] = {1024.0};
static const double expected_lean_statistics_97[] = {329973.76000000001};
static const double arguments_lean_statistics_98[] = {329973.76000000001};
static const double expected_lean_statistics_98[] = {164823.03999999998};
static const double expected_lean_statistics_99[] = {0.0};
static const double arguments_lean_statistics_100[] = {653393.92000000004, 331738.23999999999};
static const double expected_lean_statistics_100[] = {1.9696068804127014};
static const double expected_lean_statistics_101[] = {7.7238827943801878e-05};
static const double arguments_lean_statistics_102[] = {7.7238827943801878e-05};
static const double expected_lean_statistics_102[] = {1.9428806624464031e-09};
static const double arguments_lean_statistics_103[] = {1.9428806624464031e-09};
static const double expected_lean_statistics_103[] = {4.4078119996733104e-05};
static const double arguments_lean_statistics_104[] = {7.7238827943801878e-05};
static const double expected_lean_statistics_104[] = {3.8133401249069719e-05};
static const double arguments_lean_statistics_105[] = {7.7238827943801878e-05, 4.4078119996733104e-05};
static const double expected_lean_statistics_105[] = {-0.023111309774942728};
static const double arguments_lean_statistics_106[] = {7.7238827943801878e-05, 4.4078119996733104e-05};
static const double expected_lean_statistics_106[] = {-1.1987161666823305};
static const double expected_lean_statistics_107[] = {0.079092559814453123};
static const double expected_lean_statistics_108[] = {8.8920300607801098e-05};
static const double expected_lean_statistics_109[] = {0.00015213012695312501};
static const double arguments_lean_statistics_110[] = {-1.7976931348623157e+308};
static const double expected_lean_statistics_110[] = {1.52587890625e-07};
static const double expected_lean_statistics_111[] = {1024.0};
static const double expected_lean_statistics_112[] = {7.6828002929687502e-05};
static const double arguments_lean_statistics_113[] = {7.6828002929687502e-05};
static const double expected_lean_statistics_113[] = {3.8375854492187495e-05};
static const double expected_lean_statistics_114[] = {0.0};
static const double arguments_lean_statistics_115[] = {0.00015213012695312501, 7.7238827943801878e-05};
static const double expected_lean_statistics_115[] = {1.9696068804127014};
static const double expected_lean_statistics_116[] = {5.0296264648437496};
static const double arguments_lean_statistics_117[] = {5.0296264648437496};
static const double expected_lean_statistics_117[] = {8.2918773940149482};
static const double arguments_lean_statistics_118[] = {8.2918773940149482};
static const double expected_lean_statistics_118[] = {2.8795620142679597};
static const double arguments_lean_statistics_119[] = {5.0296264648437496};
static const double expected_lean_statistics_119[] = {2.4983983671665193};
static const double arguments_lean_statistics_120[] = {5.0296264648437496, 2.8795620142679597};
static const double expected_lean_statistics_120[] = {-0.027111732998932409};
static const double arguments_lean_statistics_121[] = {5.0296264648437496, 2.8795620142679597};
static const double expected_lean_statistics_121[] = {-1.2030113900205701};
static const double expected_lean_statistics_122[] = {20601.349999999999};
static const double expected_lean_statistics_123[] = {5.7954288353617276};
static const double expected_lean_statistics_124[] = {9.9900000000000002};
static const double arguments_lean_statistics_125[] = {-1.7976931348623157e+308};
static const double expected_lean_statistics_125[] = {0.01};
static const double expected_lean_statistics_126[] = {4096.0};
static const double expected_lean_statistics_127[] = {5.0449999999999999};
static const double arguments_lean_statistics_128[] = {5.0449999999999999};
static const double expected_lean_statistics_128[] = {2.4649999999999999};
static const double expected_lean_statistics_129[] = {0.0};
static const double arguments_lean_statistics_130[] = {9.9900000000000002, 5.0296264648437496};
static const double expected_lean_statistics_130[] = {1.9862309994247951};
static const double expected_lean_statistics_131[] = {1.25};
static const double arguments_lean_statistics_132[] = {1.25};
static const double expected_lean_statistics_132[] = {0.0};
static const double arguments_lean_statistics_133[] = {0.5, 0.25};
static const double expected_lean_statistics_133[] = {27.0};
static const double arguments_lean_statistics_134[] = {0.5, 0.25};
static const double expected_lean_statistics_134[] = {78.0};
static const double expected_lean_statistics_135[] = {1.25};
static const double expected_lean_statistics_136[] = {1.25};
static const double expected_lean_statistics_137[] = {1.25};
static const double arguments_lean_statistics_138[] = {-1.7976931348623157e+308};
static const double expected_lean_statistics_138[] = {1.25};
static const double expected_lean_statistics_139[] = {1.0};
static const double expected_lean_statistics_140[] = {1.25};
static const double arguments_lean_statistics_141[] = {1.25};
static const double expected_lean_statistics_141[] = {0.0};
static const double expected_lean_statistics_142[] = {0.0};
static const double arguments_lean_statistics_143[] = {1.25, 1.25};
static const double expected_lean_statistics_143[] = {1.0};
static const double expected_lean_statistics_144[] = {0.375};
static const double arguments_lean_statistics_145[] = {0.375};
static const double expected_lean_statistics_145[] = {1.53125};
static const double arguments_lean_statistics_146[] = {1.53125};
static const double expected_lean_statistics_146[] = {1.2374368670764582};

static const xttest_reference_record records_lean_statistics[] = {
    {.feature = XTRACT_MEAN, .series = &series_offset_1e7_integers, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_0, .expected_count = 1, .tolerance = 4.4500000000000003e-16},
    {.feature = XTRACT_VARIANCE, .series = &series_offset_1e7_integers, .arguments = arguments_lean_statistics_1, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_1, .expected_count = 1, .tolerance = 6.6699999999999999e-16},
    {.feature = XTRACT_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_statistics_2, .expected = expected_lean_statistics_2, .expected_count = 1, .tolerance = 1.12e-16},
    {.feature = XTRACT_MEAN, .series = &series_offset_1_tenths, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_3, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_VARIANCE, .series = &series_offset_1_tenths, .arguments = arguments_lean_statistics_4, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_4, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_statistics_5, .expected = expected_lean_statistics_5, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_MEAN, .series = &series_offset_1e6_tenths, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_6, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_VARIANCE, .series = &series_offset_1e6_tenths, .arguments = arguments_lean_statistics_7, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_7, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_statistics_8, .expected = expected_lean_statistics_8, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_MEAN, .series = &series_offset_1e7_tenths, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_9, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_VARIANCE, .series = &series_offset_1e7_tenths, .arguments = arguments_lean_statistics_10, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_10, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_statistics_11, .expected = expected_lean_statistics_11, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_SUM, .series = &series_quarters_with_a_zero, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_12, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_AVERAGE_DEVIATION, .series = &series_quarters_with_a_zero, .arguments = arguments_lean_statistics_13, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_13, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_RMS_AMPLITUDE, .series = &series_quarters_with_a_zero, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_14, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_HIGHEST_VALUE, .series = &series_quarters_with_a_zero, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_15, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_LOWEST_VALUE, .series = &series_quarters_with_a_zero, .arguments = arguments_lean_statistics_16, .varies = XTTEST_VARIES_SETTING, .setting = 0, .expected = expected_lean_statistics_16, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_NONZERO_COUNT, .series = &series_quarters_with_a_zero, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_17, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SUM, .series = &series_offset_1_tenths, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_18, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_AVERAGE_DEVIATION, .series = &series_offset_1_tenths, .arguments = arguments_lean_statistics_19, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_19, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_RMS_AMPLITUDE, .series = &series_offset_1_tenths, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_20, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_HIGHEST_VALUE, .series = &series_offset_1_tenths, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_21, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_LOWEST_VALUE, .series = &series_offset_1_tenths, .arguments = arguments_lean_statistics_22, .varies = XTTEST_VARIES_SETTING, .setting = 0, .expected = expected_lean_statistics_22, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_NONZERO_COUNT, .series = &series_offset_1_tenths, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_23, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SKEWNESS, .series = &series_quarters_with_a_zero, .arguments = arguments_lean_statistics_24, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_24, .expected_count = 1, .tolerance = 2.3599999999999999e-14},
    {.feature = XTRACT_KURTOSIS, .series = &series_quarters_with_a_zero, .arguments = arguments_lean_statistics_25, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_25, .expected_count = 1, .tolerance = 6.6699999999999999e-15},
    {.feature = XTRACT_SKEWNESS, .series = &series_powers_of_two_cycle, .arguments = arguments_lean_statistics_26, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_26, .expected_count = 1, .tolerance = 1.3799999999999999e-13},
    {.feature = XTRACT_KURTOSIS, .series = &series_powers_of_two_cycle, .arguments = arguments_lean_statistics_27, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_27, .expected_count = 1, .tolerance = 5.4300000000000001e-13},
    {.feature = XTRACT_MEDIAN, .series = &series_quarters_with_a_zero, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_28, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN, .series = &series_offset_1_tenths, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_29, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN, .series = &series_signs_cycle, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_30, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN_ABSOLUTE_DEVIATION, .series = &series_quarters_with_a_zero, .arguments = arguments_lean_statistics_31, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_31, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN_ABSOLUTE_DEVIATION, .series = &series_offset_1_tenths, .arguments = arguments_lean_statistics_32, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_32, .expected_count = 1, .tolerance = 1.12e-16},
    {.feature = XTRACT_MEDIAN_ABSOLUTE_DEVIATION, .series = &series_signs_cycle, .arguments = arguments_lean_statistics_33, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_33, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ZCR, .series = &series_quarters_with_a_zero, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_34, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ZCR, .series = &series_signs_cycle, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_35, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_CREST, .series = NULL, .arguments = arguments_lean_statistics_36, .expected = expected_lean_statistics_36, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_CREST, .series = NULL, .arguments = arguments_lean_statistics_37, .expected = expected_lean_statistics_37, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_LOWEST_VALUE, .series = &series_quarters_with_a_zero, .arguments = arguments_lean_statistics_38, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_38, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_LOWEST_VALUE, .series = &series_quarters_with_a_zero, .arguments = arguments_lean_statistics_39, .varies = XTTEST_VARIES_SETTING, .setting = 0, .expected = expected_lean_statistics_39, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_CREST, .series = NULL, .arguments = arguments_lean_statistics_40, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_statistics_40, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEAN, .series = &series_positive_1024_seed_1, .arguments = NULL, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_statistics_41, .expected_count = 1, .tolerance = 1.1399999999999999e-13},
    {.feature = XTRACT_VARIANCE, .series = &series_positive_1024_seed_1, .arguments = arguments_lean_statistics_42, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_statistics_42, .expected_count = 1, .tolerance = 1.1499999999999999e-13},
    {.feature = XTRACT_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_statistics_43, .expected = expected_lean_statistics_43, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_AVERAGE_DEVIATION, .series = &series_positive_1024_seed_1, .arguments = arguments_lean_statistics_44, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_statistics_44, .expected_count = 1, .tolerance = 1.1399999999999999e-13},
    {.feature = XTRACT_SKEWNESS, .series = &series_positive_1024_seed_1, .arguments = arguments_lean_statistics_45, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_statistics_45, .expected_count = 1, .tolerance = 6.44e-12},
    {.feature = XTRACT_KURTOSIS, .series = &series_positive_1024_seed_1, .arguments = arguments_lean_statistics_46, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_statistics_46, .expected_count = 1, .tolerance = 1.7299999999999999e-13},
    {.feature = XTRACT_SUM, .series = &series_positive_1024_seed_1, .arguments = NULL, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_statistics_47, .expected_count = 1, .tolerance = 1.1399999999999999e-13},
    {.feature = XTRACT_RMS_AMPLITUDE, .series = &series_positive_1024_seed_1, .arguments = NULL, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_statistics_48, .expected_count = 1, .tolerance = 1.1499999999999999e-13},
    {.feature = XTRACT_HIGHEST_VALUE, .series = &series_positive_1024_seed_1, .arguments = NULL, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_statistics_49, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_LOWEST_VALUE, .series = &series_positive_1024_seed_1, .arguments = arguments_lean_statistics_50, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_statistics_50, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_NONZERO_COUNT, .series = &series_positive_1024_seed_1, .arguments = NULL, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_statistics_51, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN, .series = &series_positive_1024_seed_1, .arguments = NULL, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_statistics_52, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_MEDIAN_ABSOLUTE_DEVIATION, .series = &series_positive_1024_seed_1, .arguments = arguments_lean_statistics_53, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_statistics_53, .expected_count = 1, .tolerance = 3.34e-16},
    {.feature = XTRACT_ZCR, .series = &series_positive_1024_seed_1, .arguments = NULL, .varies = XTTEST_VARIES_NOTHING, .expected = expected_lean_statistics_54, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_CREST, .series = NULL, .arguments = arguments_lean_statistics_55, .expected = expected_lean_statistics_55, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_MEAN, .series = &series_signed_1024_seed_2, .arguments = NULL, .varies = XTTEST_VARIES_SIGN, .expected = expected_lean_statistics_56, .expected_count = 1, .tolerance = 3.1099999999999999e-12},
    {.feature = XTRACT_VARIANCE, .series = &series_signed_1024_seed_2, .arguments = arguments_lean_statistics_57, .varies = XTTEST_VARIES_SIGN, .expected = expected_lean_statistics_57, .expected_count = 1, .tolerance = 1.1499999999999999e-13},
    {.feature = XTRACT_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_statistics_58, .expected = expected_lean_statistics_58, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_AVERAGE_DEVIATION, .series = &series_signed_1024_seed_2, .arguments = arguments_lean_statistics_59, .varies = XTTEST_VARIES_SIGN, .expected = expected_lean_statistics_59, .expected_count = 1, .tolerance = 1.1399999999999999e-13},
    {.feature = XTRACT_SKEWNESS, .series = &series_signed_1024_seed_2, .arguments = arguments_lean_statistics_60, .varies = XTTEST_VARIES_SIGN, .expected = expected_lean_statistics_60, .expected_count = 1, .tolerance = 2.0999999999999999e-11},
    {.feature = XTRACT_KURTOSIS, .series = &series_signed_1024_seed_2, .arguments = arguments_lean_statistics_61, .varies = XTTEST_VARIES_SIGN, .expected = expected_lean_statistics_61, .expected_count = 1, .tolerance = 1.9099999999999999e-13},
    {.feature = XTRACT_SUM, .series = &series_signed_1024_seed_2, .arguments = NULL, .varies = XTTEST_VARIES_SIGN, .expected = expected_lean_statistics_62, .expected_count = 1, .tolerance = 3.1099999999999999e-12},
    {.feature = XTRACT_RMS_AMPLITUDE, .series = &series_signed_1024_seed_2, .arguments = NULL, .varies = XTTEST_VARIES_SIGN, .expected = expected_lean_statistics_63, .expected_count = 1, .tolerance = 1.1499999999999999e-13},
    {.feature = XTRACT_HIGHEST_VALUE, .series = &series_signed_1024_seed_2, .arguments = NULL, .varies = XTTEST_VARIES_SIGN, .expected = expected_lean_statistics_64, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_LOWEST_VALUE, .series = &series_signed_1024_seed_2, .arguments = arguments_lean_statistics_65, .varies = XTTEST_VARIES_SIGN, .expected = expected_lean_statistics_65, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_NONZERO_COUNT, .series = &series_signed_1024_seed_2, .arguments = NULL, .varies = XTTEST_VARIES_SIGN, .expected = expected_lean_statistics_66, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN, .series = &series_signed_1024_seed_2, .arguments = NULL, .varies = XTTEST_VARIES_SIGN, .expected = expected_lean_statistics_67, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN_ABSOLUTE_DEVIATION, .series = &series_signed_1024_seed_2, .arguments = arguments_lean_statistics_68, .varies = XTTEST_VARIES_SIGN, .expected = expected_lean_statistics_68, .expected_count = 1, .tolerance = 3.34e-16},
    {.feature = XTRACT_ZCR, .series = &series_signed_1024_seed_2, .arguments = NULL, .varies = XTTEST_VARIES_SIGN, .expected = expected_lean_statistics_69, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_CREST, .series = NULL, .arguments = arguments_lean_statistics_70, .expected = expected_lean_statistics_70, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_MEAN, .series = &series_constant_1024, .arguments = NULL, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_statistics_71, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_VARIANCE, .series = &series_constant_1024, .arguments = arguments_lean_statistics_72, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_statistics_72, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_statistics_73, .expected = expected_lean_statistics_73, .expected_count = 1, .tolerance = 1.12e-16},
    {.feature = XTRACT_AVERAGE_DEVIATION, .series = &series_constant_1024, .arguments = arguments_lean_statistics_74, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_statistics_74, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SKEWNESS, .series = &series_constant_1024, .arguments = arguments_lean_statistics_75, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_statistics_75, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_KURTOSIS, .series = &series_constant_1024, .arguments = arguments_lean_statistics_76, .varies = XTTEST_VARIES_THRESHOLD, .expected = expected_lean_statistics_76, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SUM, .series = &series_constant_1024, .arguments = NULL, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_statistics_77, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_RMS_AMPLITUDE, .series = &series_constant_1024, .arguments = NULL, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_statistics_78, .expected_count = 1, .tolerance = 1.12e-16},
    {.feature = XTRACT_HIGHEST_VALUE, .series = &series_constant_1024, .arguments = NULL, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_statistics_79, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_LOWEST_VALUE, .series = &series_constant_1024, .arguments = arguments_lean_statistics_80, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_statistics_80, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_NONZERO_COUNT, .series = &series_constant_1024, .arguments = NULL, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_statistics_81, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN, .series = &series_constant_1024, .arguments = NULL, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_statistics_82, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN_ABSOLUTE_DEVIATION, .series = &series_constant_1024, .arguments = arguments_lean_statistics_83, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_statistics_83, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ZCR, .series = &series_constant_1024, .arguments = NULL, .varies = XTTEST_VARIES_CONSTANT, .expected = expected_lean_statistics_84, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_CREST, .series = NULL, .arguments = arguments_lean_statistics_85, .expected = expected_lean_statistics_85, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEAN, .series = &series_positive_1024_seed_1_times_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_statistics_86, .expected_count = 1, .tolerance = 1.1399999999999999e-13},
    {.feature = XTRACT_VARIANCE, .series = &series_positive_1024_seed_1_times_65536, .arguments = arguments_lean_statistics_87, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_statistics_87, .expected_count = 1, .tolerance = 1.1499999999999999e-13},
    {.feature = XTRACT_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_statistics_88, .expected = expected_lean_statistics_88, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_AVERAGE_DEVIATION, .series = &series_positive_1024_seed_1_times_65536, .arguments = arguments_lean_statistics_89, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_statistics_89, .expected_count = 1, .tolerance = 1.1399999999999999e-13},
    {.feature = XTRACT_SKEWNESS, .series = &series_positive_1024_seed_1_times_65536, .arguments = arguments_lean_statistics_90, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_statistics_90, .expected_count = 1, .tolerance = 6.44e-12},
    {.feature = XTRACT_KURTOSIS, .series = &series_positive_1024_seed_1_times_65536, .arguments = arguments_lean_statistics_91, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_statistics_91, .expected_count = 1, .tolerance = 1.7299999999999999e-13},
    {.feature = XTRACT_SUM, .series = &series_positive_1024_seed_1_times_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_statistics_92, .expected_count = 1, .tolerance = 1.1399999999999999e-13},
    {.feature = XTRACT_RMS_AMPLITUDE, .series = &series_positive_1024_seed_1_times_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_statistics_93, .expected_count = 1, .tolerance = 1.1499999999999999e-13},
    {.feature = XTRACT_HIGHEST_VALUE, .series = &series_positive_1024_seed_1_times_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_statistics_94, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_LOWEST_VALUE, .series = &series_positive_1024_seed_1_times_65536, .arguments = arguments_lean_statistics_95, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_statistics_95, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_NONZERO_COUNT, .series = &series_positive_1024_seed_1_times_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_statistics_96, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN, .series = &series_positive_1024_seed_1_times_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_statistics_97, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_MEDIAN_ABSOLUTE_DEVIATION, .series = &series_positive_1024_seed_1_times_65536, .arguments = arguments_lean_statistics_98, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_statistics_98, .expected_count = 1, .tolerance = 3.34e-16},
    {.feature = XTRACT_ZCR, .series = &series_positive_1024_seed_1_times_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_UP, .expected = expected_lean_statistics_99, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_CREST, .series = NULL, .arguments = arguments_lean_statistics_100, .expected = expected_lean_statistics_100, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_MEAN, .series = &series_positive_1024_seed_1_over_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_statistics_101, .expected_count = 1, .tolerance = 1.1399999999999999e-13},
    {.feature = XTRACT_VARIANCE, .series = &series_positive_1024_seed_1_over_65536, .arguments = arguments_lean_statistics_102, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_statistics_102, .expected_count = 1, .tolerance = 1.1499999999999999e-13},
    {.feature = XTRACT_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_statistics_103, .expected = expected_lean_statistics_103, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_AVERAGE_DEVIATION, .series = &series_positive_1024_seed_1_over_65536, .arguments = arguments_lean_statistics_104, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_statistics_104, .expected_count = 1, .tolerance = 1.1399999999999999e-13},
    {.feature = XTRACT_SKEWNESS, .series = &series_positive_1024_seed_1_over_65536, .arguments = arguments_lean_statistics_105, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_statistics_105, .expected_count = 1, .tolerance = 6.44e-12},
    {.feature = XTRACT_KURTOSIS, .series = &series_positive_1024_seed_1_over_65536, .arguments = arguments_lean_statistics_106, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_statistics_106, .expected_count = 1, .tolerance = 1.7299999999999999e-13},
    {.feature = XTRACT_SUM, .series = &series_positive_1024_seed_1_over_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_statistics_107, .expected_count = 1, .tolerance = 1.1399999999999999e-13},
    {.feature = XTRACT_RMS_AMPLITUDE, .series = &series_positive_1024_seed_1_over_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_statistics_108, .expected_count = 1, .tolerance = 1.1499999999999999e-13},
    {.feature = XTRACT_HIGHEST_VALUE, .series = &series_positive_1024_seed_1_over_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_statistics_109, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_LOWEST_VALUE, .series = &series_positive_1024_seed_1_over_65536, .arguments = arguments_lean_statistics_110, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_statistics_110, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_NONZERO_COUNT, .series = &series_positive_1024_seed_1_over_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_statistics_111, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN, .series = &series_positive_1024_seed_1_over_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_statistics_112, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_MEDIAN_ABSOLUTE_DEVIATION, .series = &series_positive_1024_seed_1_over_65536, .arguments = arguments_lean_statistics_113, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_statistics_113, .expected_count = 1, .tolerance = 3.34e-16},
    {.feature = XTRACT_ZCR, .series = &series_positive_1024_seed_1_over_65536, .arguments = NULL, .varies = XTTEST_VARIES_LEVEL_DOWN, .expected = expected_lean_statistics_114, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_CREST, .series = NULL, .arguments = arguments_lean_statistics_115, .expected = expected_lean_statistics_115, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_MEAN, .series = &series_positive_4096_seed_3, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_statistics_116, .expected_count = 1, .tolerance = 4.5499999999999998e-13},
    {.feature = XTRACT_VARIANCE, .series = &series_positive_4096_seed_3, .arguments = arguments_lean_statistics_117, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_statistics_117, .expected_count = 1, .tolerance = 4.5599999999999998e-13},
    {.feature = XTRACT_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_statistics_118, .expected = expected_lean_statistics_118, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_AVERAGE_DEVIATION, .series = &series_positive_4096_seed_3, .arguments = arguments_lean_statistics_119, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_statistics_119, .expected_count = 1, .tolerance = 4.5499999999999998e-13},
    {.feature = XTRACT_SKEWNESS, .series = &series_positive_4096_seed_3, .arguments = arguments_lean_statistics_120, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_statistics_120, .expected_count = 1, .tolerance = 2.1799999999999998e-11},
    {.feature = XTRACT_KURTOSIS, .series = &series_positive_4096_seed_3, .arguments = arguments_lean_statistics_121, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_statistics_121, .expected_count = 1, .tolerance = 6.8200000000000002e-13},
    {.feature = XTRACT_SUM, .series = &series_positive_4096_seed_3, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_statistics_122, .expected_count = 1, .tolerance = 4.5499999999999998e-13},
    {.feature = XTRACT_RMS_AMPLITUDE, .series = &series_positive_4096_seed_3, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_statistics_123, .expected_count = 1, .tolerance = 4.5599999999999998e-13},
    {.feature = XTRACT_HIGHEST_VALUE, .series = &series_positive_4096_seed_3, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_statistics_124, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_LOWEST_VALUE, .series = &series_positive_4096_seed_3, .arguments = arguments_lean_statistics_125, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_statistics_125, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_NONZERO_COUNT, .series = &series_positive_4096_seed_3, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_statistics_126, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN, .series = &series_positive_4096_seed_3, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_statistics_127, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN_ABSOLUTE_DEVIATION, .series = &series_positive_4096_seed_3, .arguments = arguments_lean_statistics_128, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_statistics_128, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ZCR, .series = &series_positive_4096_seed_3, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LARGE, .expected = expected_lean_statistics_129, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_CREST, .series = NULL, .arguments = arguments_lean_statistics_130, .expected = expected_lean_statistics_130, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_MEAN, .series = &series_one_value, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_statistics_131, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_AVERAGE_DEVIATION, .series = &series_one_value, .arguments = arguments_lean_statistics_132, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_statistics_132, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SKEWNESS, .series = &series_one_value, .arguments = arguments_lean_statistics_133, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_statistics_133, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_KURTOSIS, .series = &series_one_value, .arguments = arguments_lean_statistics_134, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_statistics_134, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SUM, .series = &series_one_value, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_statistics_135, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_RMS_AMPLITUDE, .series = &series_one_value, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_statistics_136, .expected_count = 1, .tolerance = 1.12e-16},
    {.feature = XTRACT_HIGHEST_VALUE, .series = &series_one_value, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_statistics_137, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_LOWEST_VALUE, .series = &series_one_value, .arguments = arguments_lean_statistics_138, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_statistics_138, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_NONZERO_COUNT, .series = &series_one_value, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_statistics_139, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN, .series = &series_one_value, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_statistics_140, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN_ABSOLUTE_DEVIATION, .series = &series_one_value, .arguments = arguments_lean_statistics_141, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_statistics_141, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ZCR, .series = &series_one_value, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_statistics_142, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_CREST, .series = NULL, .arguments = arguments_lean_statistics_143, .expected = expected_lean_statistics_143, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEAN, .series = &series_two_values, .arguments = NULL, .varies = XTTEST_VARIES_COUNT_SMALL, .expected = expected_lean_statistics_144, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_VARIANCE, .series = &series_two_values, .arguments = arguments_lean_statistics_145, .varies = XTTEST_VARIES_COUNT_LEAST, .expected = expected_lean_statistics_145, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_statistics_146, .expected = expected_lean_statistics_146, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
};

static const xttest_reference_source source_lean_statistics = {.id = "lean_statistics", .name = "Theorems about the definitions of the statistics, checked by Lean", .level = 3, .record_count = 147, .records = records_lean_statistics};

static const double parameters_lean_stream_0[] = {5};
static const double expected_lean_stream_0[] = {0.0, 0.0, 2.5, -1.0, 0.10000000000000001};
static const double parameters_lean_stream_1[] = {4};
static const double expected_lean_stream_1[] = {-0.050000000000000003, 0.59999999999999998, -3.0, 0.20000000000000001};
static const double parameters_lean_stream_2[] = {1};
static const double expected_lean_stream_2[] = {-0.40000000000000002};

static const xttest_reference_record records_lean_stream[] = {
    {.feature = XTRACT_LAST_N, .series = &series_stream_of_3_values, .arguments = NULL, .parameters = parameters_lean_stream_0, .expected = expected_lean_stream_0, .expected_count = 5, .tolerance = 0.0},
    {.feature = XTRACT_LAST_N, .series = &series_stream_of_11_values, .arguments = NULL, .parameters = parameters_lean_stream_1, .expected = expected_lean_stream_1, .expected_count = 4, .tolerance = 0.0},
    {.feature = XTRACT_LAST_N, .series = &series_stream_of_2_values, .arguments = NULL, .parameters = parameters_lean_stream_2, .expected = expected_lean_stream_2, .expected_count = 1, .tolerance = 0.0},
};

static const xttest_reference_source source_lean_stream = {.id = "lean_stream", .name = "Theorems about the definitions of the last values of a stream, checked by Lean", .level = 3, .record_count = 3, .records = records_lean_stream};

static const double expected_lean_subframes_0[] = {1.5, 0.0, -0.75, 5.25};
static const double expected_lean_subframes_1[] = {-1.125, 1.34375, -1.265625, -0.8125, 0.46875, -1.09375, 0.375};
static const double expected_lean_subframes_2[] = {0.29999999999999993, -0.39999999999999997, 0.80000000000000004, -0.25, -0.29999999999999993, 0.39999999999999997, -0.80000000000000004, 0.25, 0.29999999999999993, -0.39999999999999997, 0.80000000000000004, -0.25, -0.29999999999999993, 0.39999999999999997, -0.80000000000000004, 0.25, 0.29999999999999993, -0.39999999999999997, 0.80000000000000004, -0.25};
static const double expected_lean_subframes_3[] = {0.010499999999999999, 0.0064999999999999997, 0.035499999999999997, 0.025250000000000002, 0.039, 0.0625, 0.035750000000000004, 0.098125000000000004, 0.056750000000000002, 0.075499999999999998, 0.11, 0.075749999999999998, 0.1135, 0.13150000000000001, 0.082000000000000003, 0.19625000000000001, 0.10299999999999999, 0.14449999999999999, 0.1845, 0.12625, 0.18024999999999999, 0.1575, 0.0935, 0.19625000000000001, 0.091499999999999998, 0.11849999999999999, 0.11774999999999999, 0.075749999999999998, 0.10575, 0.088499999999999995, 0.04725, 0.098125000000000004, 0.045249999999999999, 0.049499999999999995, 0.043249999999999997, 0.025250000000000002, 0.03125, 0.0195, 0.001};

static const xttest_reference_record records_lean_subframes[] = {
    {.feature = XTRACT_DIFFERENCE_VECTOR, .series = &series_two_frames_of_quarters, .arguments = NULL, .expected = expected_lean_subframes_0, .expected_count = 4, .tolerance = 0.0},
    {.feature = XTRACT_CROSS_CORRELATION, .series = &series_two_frames_of_quarters, .arguments = NULL, .expected = expected_lean_subframes_1, .expected_count = 7, .tolerance = 0.0},
    {.feature = XTRACT_DIFFERENCE_VECTOR, .series = &series_two_frames_of_tenths_cycle, .arguments = NULL, .expected = expected_lean_subframes_2, .expected_count = 20, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_CROSS_CORRELATION, .series = &series_two_frames_of_tenths_cycle, .arguments = NULL, .expected = expected_lean_subframes_3, .expected_count = 39, .tolerance = 2.45e-15},
};

static const xttest_reference_source source_lean_subframes = {.id = "lean_subframes", .name = "Theorems about the definitions of the features of two frames, checked by Lean", .level = 3, .record_count = 4, .records = records_lean_subframes};

static const double expected_lean_temporal_0[] = {0.486328125};
static const double expected_lean_temporal_1[] = {0.375};
static const double expected_lean_temporal_2[] = {0.125};
static const double expected_lean_temporal_3[] = {1.8664688427299703};
static const int arguments_lean_temporal_4[] = {1};
static const double expected_lean_temporal_4[] = {-0.05859375};
static const double arguments_lean_temporal_5[] = {16.0, 0.25, 1.0};
static const double expected_lean_temporal_5[] = {0.1875};
static const double arguments_lean_temporal_6[] = {16.0, 0.5};
static const double expected_lean_temporal_6[] = {0.125};
static const double expected_lean_temporal_7[] = {0.50007902639481583};
static const double expected_lean_temporal_8[] = {0.003003003003003003};
static const double expected_lean_temporal_9[] = {0.001001001001001001};
static const double expected_lean_temporal_10[] = {233.50714285714287};
static const int arguments_lean_temporal_11[] = {3};
static const double expected_lean_temporal_11[] = {-0.0028064192577733228};
static const double arguments_lean_temporal_12[] = {44100.0, 0.20000000000000001, 0.90000000000000002};
static const double expected_lean_temporal_12[] = {6.802721088435374e-05};
static const double arguments_lean_temporal_13[] = {44100.0, 0.40000000000000002};
static const double expected_lean_temporal_13[] = {4.5351473922902495e-05};
static const double arguments_lean_temporal_14[] = {1.375};
static const double expected_lean_temporal_14[] = {3.0};
static const double arguments_lean_temporal_15[] = {0.25};
static const double expected_lean_temporal_15[] = {0.94999999999999996};
static const double arguments_lean_temporal_16[] = {8.0, 0.25};
static const double expected_lean_temporal_16[] = {-1.3736105022789593};
static const double arguments_lean_temporal_17[] = {44100.0, 0.40000000000000002};
static const double expected_lean_temporal_17[] = {-6896.8194355835058};

static const xttest_reference_record records_lean_temporal[] = {
    {.feature = XTRACT_TEMPORAL_CENTROID, .series = &series_rise_and_fall_with_ties, .arguments = NULL, .expected = expected_lean_temporal_0, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MAX_POSITION, .series = &series_rise_and_fall_with_ties, .arguments = NULL, .expected = expected_lean_temporal_1, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MIN_POSITION, .series = &series_rise_and_fall_with_ties, .arguments = NULL, .expected = expected_lean_temporal_2, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_PEAK_ASYMMETRY, .series = &series_rise_and_fall_with_ties, .arguments = NULL, .expected = expected_lean_temporal_3, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_TIME_REVERSAL_ASYMMETRY, .series = &series_rise_and_fall_with_ties, .arguments = arguments_lean_temporal_4, .expected = expected_lean_temporal_4, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ATTACK_TIME, .series = &series_rise_and_fall_with_ties, .arguments = arguments_lean_temporal_5, .expected = expected_lean_temporal_5, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_DECAY_TIME, .series = &series_rise_and_fall_with_ties, .arguments = arguments_lean_temporal_6, .expected = expected_lean_temporal_6, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_TEMPORAL_CENTROID, .series = &series_tenths_with_ties_cycle, .arguments = NULL, .expected = expected_lean_temporal_7, .expected_count = 1, .tolerance = 2.2300000000000001e-13},
    {.feature = XTRACT_MAX_POSITION, .series = &series_tenths_with_ties_cycle, .arguments = NULL, .expected = expected_lean_temporal_8, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_MIN_POSITION, .series = &series_tenths_with_ties_cycle, .arguments = NULL, .expected = expected_lean_temporal_9, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_PEAK_ASYMMETRY, .series = &series_tenths_with_ties_cycle, .arguments = NULL, .expected = expected_lean_temporal_10, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_TIME_REVERSAL_ASYMMETRY, .series = &series_tenths_with_ties_cycle, .arguments = arguments_lean_temporal_11, .expected = expected_lean_temporal_11, .expected_count = 1, .tolerance = 2.9099999999999999e-12},
    {.feature = XTRACT_ATTACK_TIME, .series = &series_tenths_with_ties_cycle, .arguments = arguments_lean_temporal_12, .expected = expected_lean_temporal_12, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_DECAY_TIME, .series = &series_tenths_with_ties_cycle, .arguments = arguments_lean_temporal_13, .expected = expected_lean_temporal_13, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_PEAK, .series = &series_quarters_ending_at_a_tied_peak, .arguments = arguments_lean_temporal_14, .expected = expected_lean_temporal_14, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_PEAK, .series = &series_tenths_cycle_ending_at_its_peak, .arguments = arguments_lean_temporal_15, .expected = expected_lean_temporal_15, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_DECAY_RATE, .series = &series_envelope_of_12_with_a_bump, .arguments = arguments_lean_temporal_16, .expected = expected_lean_temporal_16, .expected_count = 1, .tolerance = 3.8899999999999997e-15},
    {.feature = XTRACT_DECAY_RATE, .series = &series_envelope_of_12_with_a_bump, .arguments = arguments_lean_temporal_17, .expected = expected_lean_temporal_17, .expected_count = 1, .tolerance = 7.55e-15},
};

static const xttest_reference_source source_lean_temporal = {.id = "lean_temporal", .name = "Theorems about the definitions of the features of the shape of a series over time, checked by Lean", .level = 3, .record_count = 18, .records = records_lean_temporal};

static const double parameters_lean_window_0[] = {7, 1};
static const double expected_lean_window_0[] = {0.064000000000000001, -0.40300000000000002, 1.925, 0.45000000000000001, -0.53899999999999992, 0.58899999999999997, -0.17600000000000002};
static const double parameters_lean_window_1[] = {7, 2};
static const double expected_lean_window_1[] = {0.0, -0.32500000000000001, 1.875, 0.45000000000000001, -0.52499999999999991, 0.47499999999999998, 0.0};
static const double parameters_lean_window_2[] = {7, 3};
static const double expected_lean_window_2[] = {0.0, -0.43333333333333335, 1.6666666666666667, 0.45000000000000001, -0.46666666666666662, 0.6333333333333333, 0.0};
static const double parameters_lean_window_3[] = {7, 4};
static const double expected_lean_window_3[] = {0.1142857142857143, -0.55714285714285716, 1.7857142857142858, 0.45000000000000001, -0.49999999999999994, 0.81428571428571428, -0.31428571428571433};
static const double parameters_lean_window_4[] = {7, 5};
static const double expected_lean_window_4[] = {0.0, -0.35100000000000003, 1.825, 0.45000000000000001, -0.51100000000000001, 0.51300000000000001, 0.0};
static const double parameters_lean_window_5[] = {7, 6};
static const double expected_lean_window_5[] = {0.0, -0.16900000000000001, 1.575, 0.45000000000000001, -0.44099999999999995, 0.247, 0.0};
static const double parameters_lean_window_6[] = {7, 8};
static const double expected_lean_window_6[] = {4.8000000000000001e-05, -0.0723385, 1.3014375, 0.45000000000000001, -0.36440249999999996, 0.1057255, -0.00013200000000000001};
static const double parameters_lean_window_7[] = {10, 3};
static const double expected_lean_window_7[] = {0.0, -0.088888888888888892, 0.42222222222222222, 1.5333333333333332, -1.4222222222222223, 0.17777777777777778, -1.8666666666666665, 0.48888888888888893, 0.14444444444444446, 0.0};
static const double parameters_lean_window_8[] = {10, 4};
static const double expected_lean_window_8[] = {0.16999999999999998, -0.12000000000000001, 0.47499999999999998, 1.6099999999999999, -1.4400000000000002, 0.18000000000000002, -1.96, 0.55000000000000004, 0.19500000000000001, -0.089999999999999997};

static const xttest_reference_record records_lean_window[] = {
    {.feature = XTRACT_WINDOWED, .series = &series_seven_values_of_both_signs, .arguments = NULL, .parameters = parameters_lean_window_0, .expected = expected_lean_window_0, .expected_count = 7, .tolerance = 1.6699999999999999e-15},
    {.feature = XTRACT_WINDOWED, .series = &series_seven_values_of_both_signs, .arguments = NULL, .parameters = parameters_lean_window_1, .expected = expected_lean_window_1, .expected_count = 7, .tolerance = 1.6699999999999999e-15},
    {.feature = XTRACT_WINDOWED, .series = &series_seven_values_of_both_signs, .arguments = NULL, .parameters = parameters_lean_window_2, .expected = expected_lean_window_2, .expected_count = 7, .tolerance = 5.5599999999999996e-16},
    {.feature = XTRACT_WINDOWED, .series = &series_seven_values_of_both_signs, .arguments = NULL, .parameters = parameters_lean_window_3, .expected = expected_lean_window_3, .expected_count = 7, .tolerance = 4.4500000000000003e-16},
    {.feature = XTRACT_WINDOWED, .series = &series_seven_values_of_both_signs, .arguments = NULL, .parameters = parameters_lean_window_4, .expected = expected_lean_window_4, .expected_count = 7, .tolerance = 1.4500000000000001e-15},
    {.feature = XTRACT_WINDOWED, .series = &series_seven_values_of_both_signs, .arguments = NULL, .parameters = parameters_lean_window_5, .expected = expected_lean_window_5, .expected_count = 7, .tolerance = 2.5600000000000002e-15},
    {.feature = XTRACT_WINDOWED, .series = &series_seven_values_of_both_signs, .arguments = NULL, .parameters = parameters_lean_window_6, .expected = expected_lean_window_6, .expected_count = 7, .tolerance = 3.7799999999999999e-15},
    {.feature = XTRACT_WINDOWED, .series = &series_ten_values_of_both_signs, .arguments = NULL, .parameters = parameters_lean_window_7, .expected = expected_lean_window_7, .expected_count = 10, .tolerance = 5.5599999999999996e-16},
    {.feature = XTRACT_WINDOWED, .series = &series_ten_values_of_both_signs, .arguments = NULL, .parameters = parameters_lean_window_8, .expected = expected_lean_window_8, .expected_count = 10, .tolerance = 4.4500000000000003e-16},
};

static const xttest_reference_source source_lean_window = {.id = "lean_window", .name = "Theorems about the definitions of a windowed frame, checked by Lean", .level = 3, .record_count = 9, .records = records_lean_window};

const xttest_reference_source *const xttest_reference_sources[] = {&source_lean_bands, &source_lean_bark, &source_lean_chroma, &source_lean_contrast, &source_lean_cooccurrence, &source_lean_correlation, &source_lean_cqt, &source_lean_dct, &source_lean_divergence, &source_lean_eigenvalues, &source_lean_entropy, &source_lean_filterbank, &source_lean_flatness, &source_lean_fourier, &source_lean_fractal, &source_lean_grid, &source_lean_harmonic_product, &source_lean_harmonicity, &source_lean_harmonics, &source_lean_hjorth, &source_lean_lags, &source_lean_lempel_ziv, &source_lean_levels, &source_lean_logarithm, &source_lean_loudness, &source_lean_mcleod, &source_lean_moving, &source_lean_multivariate, &source_lean_norms, &source_lean_patterns, &source_lean_peaks, &source_lean_pitch, &source_lean_prediction, &source_lean_smoothing, &source_lean_smoothness, &source_lean_spectra, &source_lean_spectral_moments, &source_lean_spectral_shape, &source_lean_statistics, &source_lean_stream, &source_lean_subframes, &source_lean_temporal, &source_lean_window};

const int xttest_reference_source_count = 43;

UTEST(reference, results_agree_with_lean_bands)
{
    xttest_reference_check(&source_lean_bands, utest_result);
}

UTEST(reference, results_agree_with_lean_bark)
{
    xttest_reference_check(&source_lean_bark, utest_result);
}

UTEST(reference, results_agree_with_lean_chroma)
{
    xttest_reference_check(&source_lean_chroma, utest_result);
}

UTEST(reference, results_agree_with_lean_contrast)
{
    xttest_reference_check(&source_lean_contrast, utest_result);
}

UTEST(reference, results_agree_with_lean_cooccurrence)
{
    xttest_reference_check(&source_lean_cooccurrence, utest_result);
}

UTEST(reference, results_agree_with_lean_correlation)
{
    xttest_reference_check(&source_lean_correlation, utest_result);
}

UTEST(reference, results_agree_with_lean_cqt)
{
    xttest_reference_check(&source_lean_cqt, utest_result);
}

UTEST(reference, results_agree_with_lean_dct)
{
    xttest_reference_check(&source_lean_dct, utest_result);
}

UTEST(reference, results_agree_with_lean_divergence)
{
    xttest_reference_check(&source_lean_divergence, utest_result);
}

UTEST(reference, results_agree_with_lean_eigenvalues)
{
    xttest_reference_check(&source_lean_eigenvalues, utest_result);
}

UTEST(reference, results_agree_with_lean_entropy)
{
    xttest_reference_check(&source_lean_entropy, utest_result);
}

UTEST(reference, results_agree_with_lean_filterbank)
{
    xttest_reference_check(&source_lean_filterbank, utest_result);
}

UTEST(reference, results_agree_with_lean_flatness)
{
    xttest_reference_check(&source_lean_flatness, utest_result);
}

UTEST(reference, results_agree_with_lean_fourier)
{
    xttest_reference_check(&source_lean_fourier, utest_result);
}

UTEST(reference, results_agree_with_lean_fractal)
{
    xttest_reference_check(&source_lean_fractal, utest_result);
}

UTEST(reference, results_agree_with_lean_grid)
{
    xttest_reference_check(&source_lean_grid, utest_result);
}

UTEST(reference, results_agree_with_lean_harmonic_product)
{
    xttest_reference_check(&source_lean_harmonic_product, utest_result);
}

UTEST(reference, results_agree_with_lean_harmonicity)
{
    xttest_reference_check(&source_lean_harmonicity, utest_result);
}

UTEST(reference, results_agree_with_lean_harmonics)
{
    xttest_reference_check(&source_lean_harmonics, utest_result);
}

UTEST(reference, results_agree_with_lean_hjorth)
{
    xttest_reference_check(&source_lean_hjorth, utest_result);
}

UTEST(reference, results_agree_with_lean_lags)
{
    xttest_reference_check(&source_lean_lags, utest_result);
}

UTEST(reference, results_agree_with_lean_lempel_ziv)
{
    xttest_reference_check(&source_lean_lempel_ziv, utest_result);
}

UTEST(reference, results_agree_with_lean_levels)
{
    xttest_reference_check(&source_lean_levels, utest_result);
}

UTEST(reference, results_agree_with_lean_logarithm)
{
    xttest_reference_check(&source_lean_logarithm, utest_result);
}

UTEST(reference, results_agree_with_lean_loudness)
{
    xttest_reference_check(&source_lean_loudness, utest_result);
}

UTEST(reference, results_agree_with_lean_mcleod)
{
    xttest_reference_check(&source_lean_mcleod, utest_result);
}

UTEST(reference, results_agree_with_lean_moving)
{
    xttest_reference_check(&source_lean_moving, utest_result);
}

UTEST(reference, results_agree_with_lean_multivariate)
{
    xttest_reference_check(&source_lean_multivariate, utest_result);
}

UTEST(reference, results_agree_with_lean_norms)
{
    xttest_reference_check(&source_lean_norms, utest_result);
}

UTEST(reference, results_agree_with_lean_patterns)
{
    xttest_reference_check(&source_lean_patterns, utest_result);
}

UTEST(reference, results_agree_with_lean_peaks)
{
    xttest_reference_check(&source_lean_peaks, utest_result);
}

UTEST(reference, results_agree_with_lean_pitch)
{
    xttest_reference_check(&source_lean_pitch, utest_result);
}

UTEST(reference, results_agree_with_lean_prediction)
{
    xttest_reference_check(&source_lean_prediction, utest_result);
}

UTEST(reference, results_agree_with_lean_smoothing)
{
    xttest_reference_check(&source_lean_smoothing, utest_result);
}

UTEST(reference, results_agree_with_lean_smoothness)
{
    xttest_reference_check(&source_lean_smoothness, utest_result);
}

UTEST(reference, results_agree_with_lean_spectra)
{
    xttest_reference_check(&source_lean_spectra, utest_result);
}

UTEST(reference, results_agree_with_lean_spectral_moments)
{
    xttest_reference_check(&source_lean_spectral_moments, utest_result);
}

UTEST(reference, results_agree_with_lean_spectral_shape)
{
    xttest_reference_check(&source_lean_spectral_shape, utest_result);
}

UTEST(reference, results_agree_with_lean_statistics)
{
    xttest_reference_check(&source_lean_statistics, utest_result);
}

UTEST(reference, results_agree_with_lean_stream)
{
    xttest_reference_check(&source_lean_stream, utest_result);
}

UTEST(reference, results_agree_with_lean_subframes)
{
    xttest_reference_check(&source_lean_subframes, utest_result);
}

UTEST(reference, results_agree_with_lean_temporal)
{
    xttest_reference_check(&source_lean_temporal, utest_result);
}

UTEST(reference, results_agree_with_lean_window)
{
    xttest_reference_check(&source_lean_window, utest_result);
}
