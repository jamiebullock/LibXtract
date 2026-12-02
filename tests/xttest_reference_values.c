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

static const double series_harmonics_with_a_zero_prefix[7] = {
    6.0, 3.0, 0.0, 2.5, 1.5, 0.25, 2.75};

static const xttest_reference_series series_harmonics_with_a_zero = {.name = "harmonics_with_a_zero", .prefix = series_harmonics_with_a_zero_prefix, .prefix_count = 7, .cycle = NULL, .cycle_count = 0, .repeats = 0};

static const double series_falling_harmonics_cycle_cycle[8] = {
    0.90000000000000002, 0.69999999999999996, 0.5, 0.29999999999999999, 0.20000000000000001, 0.10000000000000001, 0.10000000000000001, 0.050000000000000003};

static const xttest_reference_series series_falling_harmonics_cycle = {.name = "falling_harmonics_cycle", .prefix = NULL, .prefix_count = 0, .cycle = series_falling_harmonics_cycle_cycle, .cycle_count = 8, .repeats = 125};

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

static const xttest_reference_record records_lean_spectral_moments[] = {
    {.feature = XTRACT_SPECTRAL_CENTROID, .series = &series_uneven_spectrum_with_a_zero, .arguments = NULL, .expected = expected_lean_spectral_moments_0, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_MEAN, .series = &series_uneven_spectrum_with_a_zero, .arguments = NULL, .expected = expected_lean_spectral_moments_1, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_VARIANCE, .series = &series_uneven_spectrum_with_a_zero, .arguments = arguments_lean_spectral_moments_2, .expected = expected_lean_spectral_moments_2, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPREAD, .series = &series_uneven_spectrum_with_a_zero, .arguments = arguments_lean_spectral_moments_3, .expected = expected_lean_spectral_moments_3, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_spectral_moments_4, .expected = expected_lean_spectral_moments_4, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_SPECTRAL_SKEWNESS, .series = &series_uneven_spectrum_with_a_zero, .arguments = arguments_lean_spectral_moments_5, .expected = expected_lean_spectral_moments_5, .expected_count = 1, .tolerance = 2.67e-15},
    {.feature = XTRACT_SPECTRAL_KURTOSIS, .series = &series_uneven_spectrum_with_a_zero, .arguments = arguments_lean_spectral_moments_6, .expected = expected_lean_spectral_moments_6, .expected_count = 1, .tolerance = 3.6700000000000001e-15},
    {.feature = XTRACT_SPECTRAL_CENTROID, .series = &series_decaying_spectrum_128_bins, .arguments = NULL, .expected = expected_lean_spectral_moments_7, .expected_count = 1, .tolerance = 2.8599999999999999e-14},
    {.feature = XTRACT_SPECTRAL_MEAN, .series = &series_decaying_spectrum_128_bins, .arguments = NULL, .expected = expected_lean_spectral_moments_8, .expected_count = 1, .tolerance = 2.8599999999999999e-14},
    {.feature = XTRACT_SPECTRAL_VARIANCE, .series = &series_decaying_spectrum_128_bins, .arguments = arguments_lean_spectral_moments_9, .expected = expected_lean_spectral_moments_9, .expected_count = 1, .tolerance = 2.8900000000000002e-14},
    {.feature = XTRACT_SPREAD, .series = &series_decaying_spectrum_128_bins, .arguments = arguments_lean_spectral_moments_10, .expected = expected_lean_spectral_moments_10, .expected_count = 1, .tolerance = 2.8900000000000002e-14},
    {.feature = XTRACT_SPECTRAL_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_spectral_moments_11, .expected = expected_lean_spectral_moments_11, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_SPECTRAL_SKEWNESS, .series = &series_decaying_spectrum_128_bins, .arguments = arguments_lean_spectral_moments_12, .expected = expected_lean_spectral_moments_12, .expected_count = 1, .tolerance = 3.24e-14},
    {.feature = XTRACT_SPECTRAL_KURTOSIS, .series = &series_decaying_spectrum_128_bins, .arguments = arguments_lean_spectral_moments_13, .expected = expected_lean_spectral_moments_13, .expected_count = 1, .tolerance = 8.0499999999999998e-14},
};

static const xttest_reference_source source_lean_spectral_moments = {.id = "lean_spectral_moments", .name = "Theorems about the definitions of the spectral moments, checked by Lean", .level = 3, .record_count = 14, .records = records_lean_spectral_moments};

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
static const double arguments_lean_spectral_shape_10[] = {172.265625, 71.875};
static const double expected_lean_spectral_shape_10[] = {516.796875};
static const double arguments_lean_spectral_shape_11[] = {24.0, 95.0};
static const double expected_lean_spectral_shape_11[] = {22728.0};
static const double expected_lean_spectral_shape_12[] = {0.00025000000000000001};
static const double expected_lean_spectral_shape_13[] = {-2.5277684622846678e-06};

static const xttest_reference_record records_lean_spectral_shape[] = {
    {.feature = XTRACT_TRISTIMULUS_1, .series = &series_harmonic_spectrum_with_a_zero, .arguments = NULL, .expected = expected_lean_spectral_shape_0, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_TRISTIMULUS_2, .series = &series_harmonic_spectrum_with_a_zero, .arguments = NULL, .expected = expected_lean_spectral_shape_1, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_TRISTIMULUS_3, .series = &series_harmonic_spectrum_with_a_zero, .arguments = NULL, .expected = expected_lean_spectral_shape_2, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ODD_EVEN_RATIO, .series = &series_harmonic_spectrum_with_a_zero, .arguments = NULL, .expected = expected_lean_spectral_shape_3, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_IRREGULARITY_J, .series = &series_harmonic_spectrum_with_a_zero, .arguments = NULL, .expected = expected_lean_spectral_shape_4, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_TRISTIMULUS_1, .series = &series_falling_harmonics_between_empty_bins, .arguments = NULL, .expected = expected_lean_spectral_shape_5, .expected_count = 1, .tolerance = 2.2400000000000001e-14},
    {.feature = XTRACT_TRISTIMULUS_2, .series = &series_falling_harmonics_between_empty_bins, .arguments = NULL, .expected = expected_lean_spectral_shape_6, .expected_count = 1, .tolerance = 2.26e-14},
    {.feature = XTRACT_TRISTIMULUS_3, .series = &series_falling_harmonics_between_empty_bins, .arguments = NULL, .expected = expected_lean_spectral_shape_7, .expected_count = 1, .tolerance = 4.4000000000000002e-14},
    {.feature = XTRACT_ODD_EVEN_RATIO, .series = &series_falling_harmonics_between_empty_bins, .arguments = NULL, .expected = expected_lean_spectral_shape_8, .expected_count = 1, .tolerance = 2.23e-14},
    {.feature = XTRACT_IRREGULARITY_J, .series = &series_falling_harmonics_between_empty_bins, .arguments = NULL, .expected = expected_lean_spectral_shape_9, .expected_count = 1, .tolerance = 4.4900000000000003e-14},
    {.feature = XTRACT_ROLLOFF, .series = &series_harmonics_with_a_zero, .arguments = arguments_lean_spectral_shape_10, .expected = expected_lean_spectral_shape_10, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ROLLOFF, .series = &series_falling_harmonics_cycle, .arguments = arguments_lean_spectral_shape_11, .expected = expected_lean_spectral_shape_11, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SPECTRAL_SLOPE, .series = &series_spectrum_with_an_empty_first_bin, .arguments = NULL, .expected = expected_lean_spectral_shape_12, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_SPECTRAL_SLOPE, .series = &series_falling_spectrum_64_bins, .arguments = NULL, .expected = expected_lean_spectral_shape_13, .expected_count = 1, .tolerance = 6.1799999999999999e-14},
};

static const xttest_reference_source source_lean_spectral_shape = {.id = "lean_spectral_shape", .name = "Theorems about the definitions of the features of the shape of a spectrum, checked by Lean", .level = 3, .record_count = 14, .records = records_lean_spectral_shape};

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

static const xttest_reference_record records_lean_statistics[] = {
    {.feature = XTRACT_MEAN, .series = &series_offset_1e7_integers, .arguments = NULL, .expected = expected_lean_statistics_0, .expected_count = 1, .tolerance = 4.4500000000000003e-16},
    {.feature = XTRACT_VARIANCE, .series = &series_offset_1e7_integers, .arguments = arguments_lean_statistics_1, .expected = expected_lean_statistics_1, .expected_count = 1, .tolerance = 6.6699999999999999e-16},
    {.feature = XTRACT_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_statistics_2, .expected = expected_lean_statistics_2, .expected_count = 1, .tolerance = 1.12e-16},
    {.feature = XTRACT_MEAN, .series = &series_offset_1_tenths, .arguments = NULL, .expected = expected_lean_statistics_3, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_VARIANCE, .series = &series_offset_1_tenths, .arguments = arguments_lean_statistics_4, .expected = expected_lean_statistics_4, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_statistics_5, .expected = expected_lean_statistics_5, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_MEAN, .series = &series_offset_1e6_tenths, .arguments = NULL, .expected = expected_lean_statistics_6, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_VARIANCE, .series = &series_offset_1e6_tenths, .arguments = arguments_lean_statistics_7, .expected = expected_lean_statistics_7, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_statistics_8, .expected = expected_lean_statistics_8, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_MEAN, .series = &series_offset_1e7_tenths, .arguments = NULL, .expected = expected_lean_statistics_9, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_VARIANCE, .series = &series_offset_1e7_tenths, .arguments = arguments_lean_statistics_10, .expected = expected_lean_statistics_10, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_STANDARD_DEVIATION, .series = NULL, .arguments = arguments_lean_statistics_11, .expected = expected_lean_statistics_11, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_SUM, .series = &series_quarters_with_a_zero, .arguments = NULL, .expected = expected_lean_statistics_12, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_AVERAGE_DEVIATION, .series = &series_quarters_with_a_zero, .arguments = arguments_lean_statistics_13, .expected = expected_lean_statistics_13, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_RMS_AMPLITUDE, .series = &series_quarters_with_a_zero, .arguments = NULL, .expected = expected_lean_statistics_14, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_HIGHEST_VALUE, .series = &series_quarters_with_a_zero, .arguments = NULL, .expected = expected_lean_statistics_15, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_LOWEST_VALUE, .series = &series_quarters_with_a_zero, .arguments = arguments_lean_statistics_16, .expected = expected_lean_statistics_16, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_NONZERO_COUNT, .series = &series_quarters_with_a_zero, .arguments = NULL, .expected = expected_lean_statistics_17, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SUM, .series = &series_offset_1_tenths, .arguments = NULL, .expected = expected_lean_statistics_18, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_AVERAGE_DEVIATION, .series = &series_offset_1_tenths, .arguments = arguments_lean_statistics_19, .expected = expected_lean_statistics_19, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_RMS_AMPLITUDE, .series = &series_offset_1_tenths, .arguments = NULL, .expected = expected_lean_statistics_20, .expected_count = 1, .tolerance = 1.12e-13},
    {.feature = XTRACT_HIGHEST_VALUE, .series = &series_offset_1_tenths, .arguments = NULL, .expected = expected_lean_statistics_21, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_LOWEST_VALUE, .series = &series_offset_1_tenths, .arguments = arguments_lean_statistics_22, .expected = expected_lean_statistics_22, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_NONZERO_COUNT, .series = &series_offset_1_tenths, .arguments = NULL, .expected = expected_lean_statistics_23, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_SKEWNESS, .series = &series_quarters_with_a_zero, .arguments = arguments_lean_statistics_24, .expected = expected_lean_statistics_24, .expected_count = 1, .tolerance = 2.3599999999999999e-14},
    {.feature = XTRACT_KURTOSIS, .series = &series_quarters_with_a_zero, .arguments = arguments_lean_statistics_25, .expected = expected_lean_statistics_25, .expected_count = 1, .tolerance = 6.6699999999999999e-15},
    {.feature = XTRACT_SKEWNESS, .series = &series_powers_of_two_cycle, .arguments = arguments_lean_statistics_26, .expected = expected_lean_statistics_26, .expected_count = 1, .tolerance = 1.3799999999999999e-13},
    {.feature = XTRACT_KURTOSIS, .series = &series_powers_of_two_cycle, .arguments = arguments_lean_statistics_27, .expected = expected_lean_statistics_27, .expected_count = 1, .tolerance = 5.4300000000000001e-13},
    {.feature = XTRACT_MEDIAN, .series = &series_quarters_with_a_zero, .arguments = NULL, .expected = expected_lean_statistics_28, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN, .series = &series_offset_1_tenths, .arguments = NULL, .expected = expected_lean_statistics_29, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN, .series = &series_signs_cycle, .arguments = NULL, .expected = expected_lean_statistics_30, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN_ABSOLUTE_DEVIATION, .series = &series_quarters_with_a_zero, .arguments = arguments_lean_statistics_31, .expected = expected_lean_statistics_31, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_MEDIAN_ABSOLUTE_DEVIATION, .series = &series_offset_1_tenths, .arguments = arguments_lean_statistics_32, .expected = expected_lean_statistics_32, .expected_count = 1, .tolerance = 1.12e-16},
    {.feature = XTRACT_MEDIAN_ABSOLUTE_DEVIATION, .series = &series_signs_cycle, .arguments = arguments_lean_statistics_33, .expected = expected_lean_statistics_33, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ZCR, .series = &series_quarters_with_a_zero, .arguments = NULL, .expected = expected_lean_statistics_34, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_ZCR, .series = &series_signs_cycle, .arguments = NULL, .expected = expected_lean_statistics_35, .expected_count = 1, .tolerance = 0.0},
    {.feature = XTRACT_CREST, .series = NULL, .arguments = arguments_lean_statistics_36, .expected = expected_lean_statistics_36, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
    {.feature = XTRACT_CREST, .series = NULL, .arguments = arguments_lean_statistics_37, .expected = expected_lean_statistics_37, .expected_count = 1, .tolerance = 2.2300000000000002e-16},
};

static const xttest_reference_source source_lean_statistics = {.id = "lean_statistics", .name = "Theorems about the definitions of the statistics, checked by Lean", .level = 3, .record_count = 38, .records = records_lean_statistics};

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
