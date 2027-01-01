/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include "xtract/xtract_multivariate.h"
#include "xtract/libxtract.h"

#include "xttest_approx.h"
#include "xttest_util.h"

#include <float.h>
#include <math.h>
#include <string.h>

#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif

static const double EPSILON = 1e-10;

UTEST(cross_correlation, biased_sum_of_products_at_every_lag)
{
    /* x = {1, 2, 3}, y = {1, 0, 0}: r(k) = x[k] for k >= 0 and 0 for k < 0,
     * divided by the series length 3 */
    double data[] = {1.0, 2.0, 3.0, 1.0, 0.0, 0.0};
    double result[5] = {-1.0, -1.0, -1.0, -1.0, -1.0};

    ASSERT_EQ(xtract_cross_correlation(NULL, data, 6, NULL, result), XTRACT_SUCCESS);
    CHECK_NEAR(result[0], 0.0, EPSILON);
    CHECK_NEAR(result[1], 0.0, EPSILON);
    CHECK_REL(result[2], 1.0 / 3.0, EPSILON);
    CHECK_REL(result[3], 2.0 / 3.0, EPSILON);
    CHECK_REL(result[4], 1.0, EPSILON);
}

UTEST(cross_correlation, biased_lag_zero_of_a_series_with_itself_matches_autocorrelation)
{
    double data[] = {3.0, -3.0, 3.0, -3.0, 3.0, -3.0, 3.0, -3.0};
    double result[7] = {0};

    ASSERT_EQ(xtract_cross_correlation(NULL, data, 8, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[3], 9.0, EPSILON);
    CHECK_REL(result[2], -27.0 / 4.0, EPSILON);
    CHECK_REL(result[4], -27.0 / 4.0, EPSILON);
}

UTEST(normalised_cross_correlation, a_delayed_first_series_peaks_at_a_positive_lag)
{
    /* The first series carries the impulse two elements after the second.
     * With the means removed, the six overlapping elements at lag 2 give
     * (7/8)^2 + 5 (1/8)^2 = 54/64 over a spread of 56/64 in each series */
    double data[] = {0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0};
    double result[15] = {0};
    int k, best = 0;

    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, data, 16, NULL, result), XTRACT_SUCCESS);
    for (k = 1; k < 15; k++)
        if (result[k] > result[best])
            best = k;
    ASSERT_EQ(best - 7, 2);
    CHECK_REL(result[best], 54.0 / 56.0, EPSILON);
}

UTEST(normalised_cross_correlation, is_one_for_identical_series_and_minus_one_for_opposite)
{
    double same[] = {1.0, 2.0, 4.0, 3.0, 1.0, 2.0, 4.0, 3.0};
    double opposite[] = {1.0, 2.0, 4.0, 3.0, -1.0, -2.0, -4.0, -3.0};
    double result[7] = {0};
    int k;

    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, same, 8, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[3], 1.0, EPSILON);
    for (k = 0; k < 7; k++)
        ASSERT_LE(fabs(result[k]), 1.0 + EPSILON);
    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, opposite, 8, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[3], -1.0, EPSILON);
}

UTEST(normalised_cross_correlation, stays_within_one_when_rounding_carries_a_value_past_it)
{
    /* The second series is twice the first, so lag 0 is exactly 1; rounded
     * sums of products divided by the norms give 1.0000000000000002 */
    double rising[] = {0.1, 0.3, 0.8, 0.2, 0.6, 1.6};
    double falling[] = {0.1, 0.3, 0.8, -0.2, -0.6, -1.6};
    double result[5];

    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, rising, 6, NULL, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[2], 1.0);
    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, falling, 6, NULL, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[2], -1.0);
}

UTEST(normalised_cross_correlation, ignores_offset_and_scale)
{
    double data[] = {1.0, 2.0, 4.0, 3.0, 0.0, 5.0, 1.0, 2.0};
    double shifted[] = {1.0, 2.0, 4.0, 3.0, 100.0, 125.0, 105.0, 110.0};
    double plain[7] = {0};
    double scaled[7] = {0};
    int k;

    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, data, 8, NULL, plain), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, shifted, 8, NULL, scaled), XTRACT_SUCCESS);
    for (k = 0; k < 7; k++)
        CHECK_NEAR(scaled[k], plain[k], EPSILON);
}

UTEST(normalised_cross_correlation, of_a_constant_series_has_no_result_and_cross_correlation_has_one)
{
    double data[] = {1.0, 2.0, 3.0, 5.0, 5.0, 5.0};
    double result[5] = {-1.0, -1.0, -1.0, -1.0, -1.0};
    int k;

    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, data, 6, NULL, result), XTRACT_NO_RESULT);
    for (k = 0; k < 5; k++)
        ASSERT_EQ(result[k], 0.0);
    ASSERT_EQ(xtract_cross_correlation(NULL, data, 6, NULL, result), XTRACT_SUCCESS);
}

UTEST(normalised_cross_correlation, of_a_constant_first_series_has_no_result)
{
    double data[] = {5.0, 5.0, 5.0, 1.0, 2.0, 3.0};
    double result[5] = {-1.0, -1.0, -1.0, -1.0, -1.0};
    int k;

    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, data, 6, NULL, result), XTRACT_NO_RESULT);
    for (k = 0; k < 5; k++)
        ASSERT_EQ(result[k], 0.0);
}

UTEST(normalised_cross_correlation, of_a_constant_series_whose_sum_is_inexact_has_no_result)
{
    double data[] = {1.0, 2.0, 3.0, 0.1, 0.1, 0.1};
    double result[5] = {-1.0, -1.0, -1.0, -1.0, -1.0};
    int k;

    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, data, 6, NULL, result), XTRACT_NO_RESULT);
    for (k = 0; k < 5; k++)
        ASSERT_EQ(result[k], 0.0);
}

/* Each element is a whole number above 2^50, where a double holds quarters,
 * and neither mean is a double: the first is 2^50 + 22 / 7. The deviations
 * are those of the same series without the 2^50 */
UTEST(normalised_cross_correlation, of_series_with_a_large_offset_is_that_of_their_deviations)
{
    const double deviations[] = {3.0, 1.0, 4.0, 1.0, 5.0, 2.0, 6.0, 2.0, 7.0, 1.0, 8.0, 2.0, 8.0, 3.0};
    double offset[14];
    double expected[13], result[13];
    int n;

    for (n = 0; n < 14; n++)
        offset[n] = 0x1p50 + deviations[n];

    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, deviations, 14, NULL, expected), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, offset, 14, NULL, result), XTRACT_SUCCESS);
    for (n = 0; n < 13; n++)
        CHECK_NEAR(result[n], expected[n], 8 * DBL_EPSILON);
}

UTEST(pearson_correlation, of_series_with_a_large_offset_is_that_of_their_deviations)
{
    const double deviations[] = {3.0, 1.0, 4.0, 1.0, 5.0, 2.0, 6.0, 2.0, 7.0, 1.0, 8.0, 2.0, 8.0, 3.0};
    double offset[14];
    double expected = -2.0, result = -2.0;
    int n;

    for (n = 0; n < 14; n++)
        offset[n] = 0x1p50 + deviations[n];

    ASSERT_EQ(xtract_pearson_correlation(NULL, deviations, 14, NULL, &expected), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_pearson_correlation(NULL, offset, 14, NULL, &result), XTRACT_SUCCESS);
    CHECK_NEAR(result, expected, 8 * DBL_EPSILON);
}

/* The first series has three offsets of 2^1023 from its first element, whose
 * sum is more than a double holds. A correlation is the same for a series
 * times any factor */
static const double WIDE[] = {-0x1p1023, 0.0, 0.0, 0.0, 0.125, 0.25, 0.5, 1.0};
static const double WIDE_OVER_2_TO_THE_1023[] = {-1.0, 0.0, 0.0, 0.0, 0.125, 0.25, 0.5, 1.0};

UTEST(normalised_cross_correlation, of_a_series_whose_offsets_from_its_first_element_overflow_is_that_of_the_series_at_a_smaller_scale)
{
    double expected[7], result[7];
    int n;

    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, WIDE_OVER_2_TO_THE_1023, 8, NULL, expected), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, WIDE, 8, NULL, result), XTRACT_SUCCESS);
    for (n = 0; n < 7; n++)
        CHECK_NEAR(result[n], expected[n], 8 * DBL_EPSILON);
}

UTEST(pearson_correlation, of_a_series_whose_offsets_from_its_first_element_overflow_is_that_of_the_series_at_a_smaller_scale)
{
    double expected = -2.0, result = -2.0;

    ASSERT_EQ(xtract_pearson_correlation(NULL, WIDE_OVER_2_TO_THE_1023, 8, NULL, &expected), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_pearson_correlation(NULL, WIDE, 8, NULL, &result), XTRACT_SUCCESS);
    CHECK_NEAR(result, expected, 8 * DBL_EPSILON);
}

/* The second series is the first, one element later and at half a unit */
UTEST(cross_correlation_lag, of_a_series_whose_offsets_from_its_first_element_overflow_is_found)
{
    const double data[] = {-0x1p1023, 0.0, 0.0, 0.0, 0.0, -0.5, 0.0, 0.0};
    double result = -99.0;

    ASSERT_EQ(xtract_cross_correlation_lag(xttest_context(), data, 8, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, -29.0 / 28.0, EPSILON);
}

UTEST(cross_correlation, both_reject_an_odd_or_short_input)
{
    double data[] = {1.0, 2.0, 3.0, 4.0};
    double result[3] = {-1.0, -1.0, -1.0};

    ASSERT_EQ(xtract_cross_correlation(NULL, data, 3, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_cross_correlation(NULL, data, 0, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, data, 3, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, data, 0, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, data, 2, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);
    ASSERT_EQ(xtract_cross_correlation(NULL, data, 2, NULL, result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_cross_correlation(NULL, data, 4, NULL, result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, data, 4, NULL, result), XTRACT_SUCCESS);
}

/* ===== Cross-correlation lag ===== */

UTEST(cross_correlation_lag, sign_follows_which_series_is_delayed)
{
    double first_delayed[] = {0.0, 0.0, 0.0, -1.0, 2.0, -1.0, 0.0, 0.0, 0.0, -1.0, 2.0, -1.0, 0.0, 0.0, 0.0, 0.0};
    double second_delayed[] = {0.0, -1.0, 2.0, -1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, -1.0, 2.0, -1.0, 0.0, 0.0};
    double result = -1.0;

    ASSERT_EQ(xtract_cross_correlation_lag(xttest_context(), first_delayed, 16, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 2.0);
    ASSERT_EQ(xtract_cross_correlation_lag(xttest_context(), second_delayed, 16, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, -2.0);
}

UTEST(cross_correlation_lag, of_a_delay_between_elements_is_a_fraction)
{
    /* The sums of the products at lags 0 to 3, or 0 to -3, are -3, 2, 2 and -3 */
    double first_delayed[] = {0.0, 0.0, -1.0, 1.0, 1.0, -1.0, 0.0, 0.0, 0.0, -1.0, 2.0, -1.0, 0.0, 0.0, 0.0, 0.0};
    double second_delayed[] = {0.0, -1.0, 2.0, -1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, -1.0, 1.0, 1.0, -1.0, 0.0, 0.0};
    double result = 0.0;

    ASSERT_EQ(xtract_cross_correlation_lag(xttest_context(), first_delayed, 16, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.5, EPSILON);
    ASSERT_EQ(xtract_cross_correlation_lag(xttest_context(), second_delayed, 16, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, -1.5, EPSILON);
}

UTEST(cross_correlation_lag, at_either_end_is_whole)
{
    double lowest[] = {0.0, 1.0, 1.0, 0.0};
    double highest[] = {0.0, 0.0, 1.0, 1.0, 0.0, 0.0};
    double result = 0.0;

    ASSERT_EQ(xtract_cross_correlation_lag(xttest_context(), lowest, 4, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, -1.0);
    ASSERT_EQ(xtract_cross_correlation_lag(xttest_context(), highest, 6, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 2.0);
}

UTEST(cross_correlation_lag, amid_three_equal_coefficients_is_whole)
{
    /* The sums of the products at lags -1, 0 and 1 are all 4, the largest */
    double data[] = {-2.0, -2.0, 2.0, 2.0, -2.0, 1.0, -1.0, 2.0};
    double result = -1.0;

    ASSERT_EQ(xtract_cross_correlation_lag(xttest_context(), data, 8, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(cross_correlation_lag, nearest_zero_wins_a_tie)
{
    /* The impulse of the first series meets the two impulses of the second at lags 1 and -5 with equal coefficients */
    double data[] = {0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0};
    double result = -1.0;

    ASSERT_EQ(xtract_cross_correlation_lag(xttest_context(), data, 16, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 57.0 / 52.0, EPSILON);
}

UTEST(cross_correlation_lag, negative_lag_wins_a_tie_at_equal_distance)
{
    /* An alternating series and its negation have equal largest coefficients at lags -1 and 1 */
    double data[] = {1.0, -1.0, 1.0, -1.0, 1.0, -1.0, -1.0, 1.0, -1.0, 1.0, -1.0, 1.0};
    double result = 0.0;

    ASSERT_EQ(xtract_cross_correlation_lag(xttest_context(), data, 12, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, -21.0 / 20.0, EPSILON);
}

UTEST(cross_correlation_lag, no_result_for_a_constant_series)
{
    double data[] = {1.0, 2.0, 3.0, 4.0, 4.0, 4.0};
    double result = -1.0;

    ASSERT_EQ(xtract_cross_correlation_lag(xttest_context(), data, 6, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(cross_correlation_lag, rejects_bad_arguments)
{
    double data[] = {1.0, 2.0, 3.0};
    double result = -1.0;

    ASSERT_EQ(xtract_cross_correlation_lag(xttest_context(), data, 3, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_cross_correlation_lag(xttest_context(), data, 0, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_cross_correlation_lag(xttest_context(), data, 2, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

/* ===== Pearson correlation ===== */

UTEST(pearson_correlation, coefficient_of_a_worked_example)
{
    /* Both means are 3. The deviations {-2, -1, 0, 1, 2} and {-1, -2, 1, 0, 2}
     * have a sum of products of 8 and a sum of squares of 10 each */
    double data[] = {1.0, 2.0, 3.0, 4.0, 5.0, 2.0, 1.0, 4.0, 3.0, 5.0};
    double result = -2.0;

    ASSERT_EQ(xtract_pearson_correlation(NULL, data, 10, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.8, EPSILON);
}

UTEST(pearson_correlation, one_for_a_scaled_and_offset_copy_and_minus_one_for_its_negation)
{
    double same[] = {1.0, 2.0, 4.0, 3.0, 12.0, 14.0, 18.0, 16.0};
    double opposite[] = {1.0, 2.0, 4.0, 3.0, -12.0, -14.0, -18.0, -16.0};
    double result = 0.0;

    ASSERT_EQ(xtract_pearson_correlation(NULL, same, 8, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, EPSILON);
    ASSERT_EQ(xtract_pearson_correlation(NULL, opposite, 8, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, -1.0, EPSILON);
}

UTEST(pearson_correlation, zero_for_uncorrelated_series)
{
    double data[] = {1.0, -1.0, 1.0, -1.0, 1.0, 1.0, -1.0, -1.0};
    double result = -2.0;

    ASSERT_EQ(xtract_pearson_correlation(NULL, data, 8, NULL, &result), XTRACT_SUCCESS);
    CHECK_NEAR(result, 0.0, EPSILON);
}

UTEST(pearson_correlation, shortest_series_has_two_elements)
{
    double rising[] = {1.0, 2.0, 3.0, 5.0};
    double falling[] = {1.0, 2.0, 5.0, 3.0};
    double result = 0.0;

    ASSERT_EQ(xtract_pearson_correlation(NULL, rising, 4, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, EPSILON);
    ASSERT_EQ(xtract_pearson_correlation(NULL, falling, 4, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, -1.0, EPSILON);
}

UTEST(pearson_correlation, matches_normalised_cross_correlation_at_lag_zero)
{
    double data[] = {1.0, 2.0, 4.0, 3.0, 0.0, 5.0, 1.0, 2.0};
    double lags[7] = {0};
    double result = -2.0;

    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, data, 8, NULL, lags), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_pearson_correlation(NULL, data, 8, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, lags[3]);
}

UTEST(pearson_correlation, stays_within_one_when_rounding_carries_the_quotient_past_it)
{
    /* In double arithmetic the sum of products of these deviations exceeds
     * the product of the two norms */
    double same[] = {0.1, 0.3, 0.8, 0.2, 0.6, 1.6};
    double opposite[] = {0.1, 0.3, 0.8, -0.2, -0.6, -1.6};
    double result = 0.0;

    ASSERT_EQ(xtract_pearson_correlation(NULL, same, 6, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 1.0);
    ASSERT_EQ(xtract_pearson_correlation(NULL, opposite, 6, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, -1.0);
}

/* Below a level of 2^-538 and above one of 2^512 the square of a deviation
 * of a series of small whole numbers is outside the range of a double. At
 * 2^-1074 the series is of subnormal numbers */
static const int correlation_levels[] = {-1074, -1000, -540, 520, 1000};

/* The eight elements with the first four, or all of them, times 2^level */
static void at_level(const double *data, const int level, const int both, double *scaled)
{
    int n;

    for (n = 0; n < 8; n++)
        scaled[n] = n < 4 || both ? ldexp(data[n], level) : data[n];
}

UTEST(pearson_correlation, is_the_same_at_any_level_of_a_series_that_a_double_holds)
{
    const double data[] = {1.0, 2.0, 3.0, 6.0, 5.0, 1.0, 2.0, 8.0};
    double scaled[8];
    double expected = -2.0, result;
    size_t i;
    int both;

    ASSERT_EQ(xtract_pearson_correlation(NULL, data, 8, NULL, &expected), XTRACT_SUCCESS);
    for (i = 0; i < sizeof correlation_levels / sizeof correlation_levels[0]; i++)
    {
        for (both = 0; both < 2; both++)
        {
            at_level(data, correlation_levels[i], both, scaled);
            result = -2.0;
            ASSERT_EQ(xtract_pearson_correlation(NULL, scaled, 8, NULL, &result), XTRACT_SUCCESS);
            EXPECT_EQ(result, expected);
        }
    }
}

UTEST(normalised_cross_correlation, is_the_same_at_any_level_of_a_series_that_a_double_holds)
{
    const double data[] = {1.0, 2.0, 3.0, 6.0, 5.0, 1.0, 2.0, 8.0};
    double scaled[8];
    double expected[7], result[7];
    size_t i;
    int both, lag;

    ASSERT_EQ(xtract_normalised_cross_correlation(NULL, data, 8, NULL, expected), XTRACT_SUCCESS);
    for (i = 0; i < sizeof correlation_levels / sizeof correlation_levels[0]; i++)
    {
        for (both = 0; both < 2; both++)
        {
            at_level(data, correlation_levels[i], both, scaled);
            ASSERT_EQ(xtract_normalised_cross_correlation(NULL, scaled, 8, NULL, result), XTRACT_SUCCESS);
            for (lag = 0; lag < 7; lag++)
                EXPECT_EQ(result[lag], expected[lag]);
        }
    }
}

UTEST(pearson_correlation, of_a_series_with_an_element_that_is_not_finite_is_not_a_number)
{
    double data[] = {1.0, 2.0, 3.0, 6.0, 5.0, 1.0, 2.0, 8.0};
    double result = -2.0;

    data[1] = INFINITY;
    ASSERT_EQ(xtract_pearson_correlation(NULL, data, 8, NULL, &result), XTRACT_SUCCESS);
    EXPECT_TRUE(isnan(result));
    data[1] = NAN;
    result = -2.0;
    ASSERT_EQ(xtract_pearson_correlation(NULL, data, 8, NULL, &result), XTRACT_SUCCESS);
    EXPECT_TRUE(isnan(result));
}

UTEST(pearson_correlation, no_result_when_either_series_is_constant)
{
    double first_constant[] = {4.0, 4.0, 4.0, 1.0, 2.0, 3.0};
    double second_constant[] = {1.0, 2.0, 3.0, 4.0, 4.0, 4.0};
    double result = -2.0;

    ASSERT_EQ(xtract_pearson_correlation(NULL, first_constant, 6, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = -2.0;
    ASSERT_EQ(xtract_pearson_correlation(NULL, second_constant, 6, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(pearson_correlation, no_result_for_a_constant_series_whose_sum_is_inexact)
{
    /* Three times 0.1 is not a double, so the sum of either series divided
     * by its length differs from 0.1 */
    double data[] = {0.1, 0.1, 0.1, 0.1, 0.1, 0.1};
    double result = -2.0;

    ASSERT_EQ(xtract_pearson_correlation(NULL, data, 6, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(pearson_correlation, rejects_bad_arguments)
{
    double data[] = {1.0, 2.0, 3.0, 5.0, 4.0};
    double result = -2.0;

    ASSERT_EQ(xtract_pearson_correlation(NULL, data, 5, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = -2.0;
    ASSERT_EQ(xtract_pearson_correlation(NULL, data, 2, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = -2.0;
    ASSERT_EQ(xtract_pearson_correlation(NULL, data, 0, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

/* ===== Covariance matrix ===== */

UTEST(covariance_matrix, three_series_of_four_elements)
{
    /* Deviations from the means 2.5, 5 and 1: {-1.5, -0.5, 0.5, 1.5},
     * {-3, -1, 1, 3} and {0, -1, -1, 2}. Their sums of squares are 5, 20 and
     * 6 and their sums of products 10, 3 and 6, each divided by 3 */
    double data[] = {1.0, 2.0, 3.0, 4.0, 2.0, 4.0, 6.0, 8.0, 1.0, 0.0, 0.0, 3.0};
    ptrdiff_t channels = 3;
    double result[9] = {0};

    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 12, &channels, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 5.0 / 3.0, EPSILON);
    CHECK_REL(result[1], 10.0 / 3.0, EPSILON);
    CHECK_REL(result[2], 1.0, EPSILON);
    CHECK_REL(result[4], 20.0 / 3.0, EPSILON);
    CHECK_REL(result[5], 2.0, EPSILON);
    CHECK_REL(result[8], 2.0, EPSILON);
    ASSERT_EQ(result[3], result[1]);
    ASSERT_EQ(result[6], result[2]);
    ASSERT_EQ(result[7], result[5]);
}

UTEST(covariance_matrix, does_not_change_when_1e12_is_added_to_a_series)
{
    /* The elements of the first series and their mean, 1e12 + 2.5, are
     * exact, so each deviation is the same as without the 1e12 */
    double data[] = {1.0, 2.0, 3.0, 4.0, 0.1, 0.2, 0.4, 0.8};
    ptrdiff_t channels = 2;
    double result[4] = {0}, shifted[4] = {0};
    int n;

    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 8, &channels, result), XTRACT_SUCCESS);
    for (n = 0; n < 4; n++)
        data[n] += 1e12;
    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 8, &channels, shifted), XTRACT_SUCCESS);
    for (n = 0; n < 4; n++)
        CHECK_REL(shifted[n], result[n], EPSILON);
}

/* The series are whole numbers above 2^50, 2^51 and 2^52, and no mean is a
 * double: each has its own part that its rounding lost. The result has one
 * element more than the matrix, which the call leaves as it was */
/* The variance of the first series is more than a double holds, and its
 * covariance with the second is not */
UTEST(covariance_matrix, of_a_series_whose_offsets_from_its_first_element_overflow_is_that_of_the_series_at_a_smaller_scale)
{
    const ptrdiff_t channels = 2;
    double expected[4], result[4];

    ASSERT_EQ(xtract_covariance_matrix(NULL, WIDE_OVER_2_TO_THE_1023, 8, &channels, expected), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_covariance_matrix(NULL, WIDE, 8, &channels, result), XTRACT_SUCCESS);
    ASSERT_TRUE(isinf(result[0]) && result[0] > 0.0);
    CHECK_REL(result[1], ldexp(expected[1], 1023), 8 * DBL_EPSILON);
    CHECK_REL(result[2], ldexp(expected[2], 1023), 8 * DBL_EPSILON);
    CHECK_REL(result[3], expected[3], 8 * DBL_EPSILON);
}

UTEST(covariance_matrix, of_series_with_large_offsets_is_that_of_their_deviations)
{
    const double deviations[] = {3.0, 1.0, 4.0, 1.0, 5.0, 9.0, 2.0, 6.0, 5.0, 3.0, 2.0, 7.0, 1.0, 8.0, 3.0};
    const double offsets[] = {0x1p50, 0x1p51, 0x1p52};
    double offset[15];
    double expected[9], result[10];
    ptrdiff_t channels;
    int n;

    for (n = 0; n < 15; n++)
        offset[n] = offsets[n / 5] + deviations[n];

    for (channels = 1; channels <= 3; channels += 2)
    {
        const int values = channels == 1 ? 5 : 15;
        const int cells = (int)(channels * channels);

        for (n = 0; n < 10; n++)
            result[n] = 0x1p80;
        ASSERT_EQ(xtract_covariance_matrix(NULL, deviations, values, &channels, expected), XTRACT_SUCCESS);
        ASSERT_EQ(xtract_covariance_matrix(NULL, offset, values, &channels, result), XTRACT_SUCCESS);
        for (n = 0; n < cells; n++)
            CHECK_REL(result[n], expected[n], 8 * DBL_EPSILON);
        ASSERT_EQ(result[cells], 0x1p80);
    }
}

UTEST(covariance_matrix, diagonal_matches_variance)
{
    double data[] = {1.0, 5.0, 2.0, 8.0, 3.0, 7.0, 0.5, 0.25, 4.0, 1.0};
    ptrdiff_t channels = 2;
    double result[4] = {0};
    double variance = 0.0;
    int i;

    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 10, &channels, result), XTRACT_SUCCESS);
    for (i = 0; i < 2; i++)
    {
        ASSERT_EQ(xtract_variance(NULL, data + i * 5, 5, NULL, &variance), XTRACT_SUCCESS);
        CHECK_REL(result[i * 2 + i], variance, EPSILON);
    }
}

UTEST(covariance_matrix, off_diagonal_over_the_two_deviations_is_the_pearson_correlation)
{
    double data[] = {1.0, 2.0, 4.0, 3.0, 0.0, 5.0, 1.0, 2.0};
    ptrdiff_t channels = 2;
    double result[4] = {0};
    double correlation = 0.0;

    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 8, &channels, result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_pearson_correlation(NULL, data, 8, NULL, &correlation), XTRACT_SUCCESS);
    CHECK_REL(result[1] / sqrt(result[0] * result[3]), correlation, EPSILON);
}

UTEST(covariance_matrix, one_series_gives_its_variance)
{
    double data[] = {1.0, 2.0, 3.0, 4.0};
    ptrdiff_t channels = 1;
    double result = 0.0;

    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 4, &channels, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 5.0 / 3.0, EPSILON);
}

UTEST(covariance_matrix, shortest_series_has_two_elements)
{
    double data[] = {1.0, 2.0, 3.0, 5.0, 4.0, 1.0};
    ptrdiff_t channels = 3;
    double result[9] = {0};

    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 6, &channels, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 0.5, EPSILON);
    CHECK_REL(result[1], 1.0, EPSILON);
    CHECK_REL(result[2], -1.5, EPSILON);
    CHECK_REL(result[4], 2.0, EPSILON);
    CHECK_REL(result[5], -3.0, EPSILON);
    CHECK_REL(result[8], 4.5, EPSILON);
}

UTEST(covariance_matrix, constant_series_has_a_zero_row_and_column)
{
    double data[] = {1.0, 2.0, 4.0, 0.1, 0.1, 0.1, 3.0, 1.0, 2.0};
    ptrdiff_t channels = 3;
    double result[9] = {-1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0};
    int k;

    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 9, &channels, result), XTRACT_SUCCESS);
    for (k = 0; k < 3; k++)
    {
        ASSERT_EQ(result[3 + k], 0.0);
        ASSERT_EQ(result[k * 3 + 1], 0.0);
    }
    CHECK_REL(result[0], 7.0 / 3.0, EPSILON);
    CHECK_REL(result[2], -0.5, EPSILON);
    CHECK_REL(result[8], 1.0, EPSILON);
}

UTEST(covariance_matrix, rejects_bad_arguments_and_leaves_the_result)
{
    double data[] = {1.0, 2.0, 3.0, 5.0, 4.0, 1.0, 7.0, 2.0};
    ptrdiff_t channels = 2;
    double result[4] = {-1.0, -1.0, -1.0, -1.0};
    int k;

    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 8, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 1, &channels, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 0, &channels, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 7, &channels, result), XTRACT_ARGUMENT_ERROR);
    channels = 0;
    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 8, &channels, result), XTRACT_ARGUMENT_ERROR);
    channels = -2;
    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 8, &channels, result), XTRACT_ARGUMENT_ERROR);
    channels = 8;
    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 8, &channels, result), XTRACT_ARGUMENT_ERROR);
    channels = 3;
    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 8, &channels, result), XTRACT_ARGUMENT_ERROR);
    channels = PTRDIFF_MIN;
    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 8, &channels, result), XTRACT_ARGUMENT_ERROR);
    channels = XTRACT_MAX_SIDE + 1;
    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 2 * channels, &channels, result), XTRACT_ARGUMENT_ERROR);
    for (k = 0; k < 4; k++)
        ASSERT_EQ(result[k], -1.0);
}

/* ===== Correlation matrix ===== */

UTEST(correlation_matrix, covariance_over_the_two_standard_deviations)
{
    /* Standard deviations 1, 2 and 3 */
    double covariance[] = {1.0, 1.0, -1.5, 1.0, 4.0, 4.5, -1.5, 4.5, 9.0};
    double result[9] = {0};

    ASSERT_EQ(xtract_correlation_matrix(NULL, covariance, 9, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[1], 0.5, EPSILON);
    CHECK_REL(result[2], -0.5, EPSILON);
    CHECK_REL(result[5], 0.75, EPSILON);
    ASSERT_EQ(result[0], 1.0);
    ASSERT_EQ(result[4], 1.0);
    ASSERT_EQ(result[8], 1.0);
    ASSERT_EQ(result[3], result[1]);
    ASSERT_EQ(result[6], result[2]);
    ASSERT_EQ(result[7], result[5]);
}

UTEST(correlation_matrix, reads_the_values_above_the_diagonal)
{
    double covariance[] = {4.0, 3.0, 100.0, 9.0};
    double result[4] = {0};

    ASSERT_EQ(xtract_correlation_matrix(NULL, covariance, 4, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[1], 0.5, EPSILON);
    ASSERT_EQ(result[2], result[1]);
}

UTEST(correlation_matrix, matches_the_pearson_correlation_of_the_two_series)
{
    double data[] = {1.0, 2.0, 4.0, 3.0, 0.0, 5.0, 1.0, 2.0};
    ptrdiff_t channels = 2;
    double covariance[4] = {0};
    double result[4] = {0};
    double correlation = 0.0;

    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 8, &channels, covariance), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_correlation_matrix(NULL, covariance, 4, NULL, result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_pearson_correlation(NULL, data, 8, NULL, &correlation), XTRACT_SUCCESS);
    CHECK_REL(result[1], correlation, EPSILON);
}

UTEST(correlation_matrix, one_series_gives_one)
{
    double covariance = 5.0;
    double result = 0.0;

    ASSERT_EQ(xtract_correlation_matrix(NULL, &covariance, 1, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 1.0);
}

UTEST(correlation_matrix, coefficients_stay_within_one)
{
    double above[] = {1.0, 2.0, 2.0, 1.0};
    double below[] = {1.0, -2.0, -2.0, 1.0};
    double result[4] = {0};

    ASSERT_EQ(xtract_correlation_matrix(NULL, above, 4, NULL, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[1], 1.0);
    ASSERT_EQ(result[2], 1.0);
    ASSERT_EQ(xtract_correlation_matrix(NULL, below, 4, NULL, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[1], -1.0);
    ASSERT_EQ(result[2], -1.0);
}

UTEST(correlation_matrix, no_result_for_a_variance_that_is_not_positive)
{
    double zero_last[] = {4.0, 1.0, 0.0, 1.0, 9.0, 0.0, 0.0, 0.0, 0.0};
    double negative_first[] = {-4.0, 1.0, 1.0, 9.0};
    double result[9] = {-1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0};
    int k;

    ASSERT_EQ(xtract_correlation_matrix(NULL, zero_last, 9, NULL, result), XTRACT_NO_RESULT);
    for (k = 0; k < 9; k++)
        ASSERT_EQ(result[k], 0.0);
    for (k = 0; k < 4; k++)
        result[k] = -1.0;
    ASSERT_EQ(xtract_correlation_matrix(NULL, negative_first, 4, NULL, result), XTRACT_NO_RESULT);
    for (k = 0; k < 4; k++)
        ASSERT_EQ(result[k], 0.0);
}

UTEST(correlation_matrix, rejects_a_length_that_is_not_a_square_and_leaves_the_result)
{
    double covariance[] = {4.0, 1.0, 1.0, 9.0, 1.0, 1.0, 1.0, 1.0};
    double result[8] = {-1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0, -1.0};
    int k;

    ASSERT_EQ(xtract_correlation_matrix(NULL, covariance, 0, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_correlation_matrix(NULL, covariance, -4, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_correlation_matrix(NULL, covariance, 2, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_correlation_matrix(NULL, covariance, 3, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_correlation_matrix(NULL, covariance, 5, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_correlation_matrix(NULL, covariance, 8, NULL, result), XTRACT_ARGUMENT_ERROR);
    for (k = 0; k < 8; k++)
        ASSERT_EQ(result[k], -1.0);
}

/* ===== Average correlation ===== */

UTEST(average_correlation, mean_of_a_correlation_matrix_off_its_diagonal)
{
    double correlation[] = {1.0, 0.5, -0.5, 0.5, 1.0, 0.75, -0.5, 0.75, 1.0};
    double result = -2.0;

    ASSERT_EQ(xtract_average_correlation(NULL, correlation, 9, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.25, EPSILON);
}

UTEST(average_correlation, counts_every_value_off_the_diagonal_once)
{
    double three[] = {9.0, 1.0, 2.0, 3.0, 9.0, 4.0, 5.0, 6.0, 9.0};
    double four[] = {100.0, 2.0, 2.0, 2.0, 2.0, 100.0, 2.0, 2.0, 2.0, 2.0, 100.0, 2.0, 2.0, 2.0, 2.0, 100.0};
    double result = 0.0;

    ASSERT_EQ(xtract_average_correlation(NULL, three, 9, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 3.5, EPSILON);
    ASSERT_EQ(xtract_average_correlation(NULL, four, 16, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 2.0, EPSILON);
}

UTEST(average_correlation, two_series_give_their_coefficient)
{
    double data[] = {1.0, 2.0, 4.0, 3.0, 0.0, 5.0, 1.0, 2.0};
    ptrdiff_t channels = 2;
    double covariance[4] = {0};
    double correlation[4] = {0};
    double pearson = 0.0;
    double result = -2.0;

    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 8, &channels, covariance), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_correlation_matrix(NULL, covariance, 4, NULL, correlation), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_average_correlation(NULL, correlation, 4, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_pearson_correlation(NULL, data, 8, NULL, &pearson), XTRACT_SUCCESS);
    CHECK_REL(result, pearson, EPSILON);
}

UTEST(average_correlation, rejects_one_series_and_a_length_that_is_not_a_square)
{
    static const int bad[] = {-4, 0, 1, 2, 3, 5, 8};
    double correlation[] = {1.0, 0.5, 0.5, 1.0, 1.0, 1.0, 1.0, 1.0};
    double result;
    size_t k;

    for (k = 0; k < sizeof(bad) / sizeof(bad[0]); k++)
    {
        result = -2.0;
        ASSERT_EQ(xtract_average_correlation(NULL, correlation, bad[k], NULL, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
    }
}

/* ===== Principal variances ===== */

UTEST(principal_variances, eigenvalues_of_a_two_by_two_matrix)
{
    double equal_diagonal[] = {2.0, 1.0, 1.0, 2.0};
    double negative_off_diagonal[] = {1.0, -0.9, -0.9, 1.0};
    /* Trace 7 and determinant 6 */
    double unequal_diagonal[] = {5.0, 2.0, 2.0, 2.0};
    double result[2] = {0};

    ASSERT_EQ(xtract_principal_variances(xttest_context(), equal_diagonal, 4, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 3.0, EPSILON);
    CHECK_REL(result[1], 1.0, EPSILON);
    ASSERT_EQ(xtract_principal_variances(xttest_context(), negative_off_diagonal, 4, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 1.9, EPSILON);
    CHECK_REL(result[1], 0.1, EPSILON);
    ASSERT_EQ(xtract_principal_variances(xttest_context(), unequal_diagonal, 4, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 6.0, EPSILON);
    CHECK_REL(result[1], 1.0, EPSILON);
}

UTEST(principal_variances, eigenvalues_of_a_matrix_with_a_zero_diagonal_and_one_pair_off_it)
{
    /* The eigenvalues are 1, 0 and -1, and the pair is in the first row
     * between two columns whose diagonal elements are 0 */
    double matrix[] = {0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0};
    double result[3] = {0};

    ASSERT_EQ(xtract_principal_variances(xttest_context(), matrix, 9, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 1.0, EPSILON);
    CHECK_NEAR(result[1], 0.0, EPSILON);
    CHECK_REL(result[2], -1.0, EPSILON);
}

UTEST(principal_variances, eigenvalues_of_a_matrix_whose_rotations_would_pass_the_largest_double)
{
    /* The first row is 0, and the rest is 1e306 times {0, 7, 70; 7, 0, 155;
     * 70, 155, 0}, whose eigenvalues are the roots of x^3 - 28974 x - 151900.
     * Only the diagonal and the elements above it are given */
    double matrix[] = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 7e306, 7e307, 0.0, 0.0, 0.0, 1.55e308, 0.0, 0.0, 0.0, 0.0};
    double result[4] = {0};

    ASSERT_EQ(xtract_principal_variances(xttest_context(), matrix, 16, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 1.7278063961332562e308, EPSILON);
    ASSERT_EQ(result[1], 0.0);
    CHECK_REL(result[2], -5.2476187725736876e306, EPSILON);
    CHECK_REL(result[3], -1.6753302084075194e308, EPSILON);
}

UTEST(principal_variances, eigenvalues_of_a_matrix_of_subnormal_elements_are_those_of_the_matrix_scaled_into_the_normal_range)
{
    double unit[] = {3.0, 1.0, 1.0, 5.0};
    double subnormal[4];
    double expected[2] = {0}, result[2] = {0};
    int n;

    for (n = 0; n < 4; n++)
        subnormal[n] = ldexp(unit[n], -1072);

    ASSERT_EQ(xtract_principal_variances(xttest_context(), unit, 4, NULL, expected), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_principal_variances(xttest_context(), subnormal, 4, NULL, result), XTRACT_SUCCESS);
    for (n = 0; n < 2; n++)
    {
        ASSERT_GT(result[n], 0.0);
        ASSERT_EQ(result[n], ldexp(expected[n], -1072));
    }
}

UTEST(principal_variances, eigenvalues_near_the_largest_double_stay_finite)
{
    /* The eigenvalues of {0, 1, 1, 1} are (1 - sqrt(5)) / 2 and (1 + sqrt(5)) / 2 */
    double matrix[] = {0.0, 1e308, 1e308, 1e308};
    double result[2] = {0};

    ASSERT_EQ(xtract_principal_variances(xttest_context(), matrix, 4, NULL, result), XTRACT_SUCCESS);
    ASSERT_TRUE(isfinite(result[0]) && isfinite(result[1]));
    CHECK_REL(result[0] / 1e308, (1.0 + sqrt(5.0)) / 2.0, EPSILON);
    CHECK_REL(result[1] / 1e308, (1.0 - sqrt(5.0)) / 2.0, EPSILON);
}

UTEST(principal_variances, a_diagonal_difference_beyond_the_largest_double_stays_finite)
{
    /* The eigenvalues of {-1, 1, 1, 1} are sqrt(2) and -sqrt(2) */
    double matrix[] = {-1e308, 1e308, 1e308, 1e308};
    double result[2] = {0};

    ASSERT_EQ(xtract_principal_variances(xttest_context(), matrix, 4, NULL, result), XTRACT_SUCCESS);
    ASSERT_TRUE(isfinite(result[0]) && isfinite(result[1]));
    CHECK_REL(result[0] / 1e308, sqrt(2.0), EPSILON);
    CHECK_REL(result[1] / 1e308, -sqrt(2.0), EPSILON);
}

UTEST(principal_variances, a_rank_one_matrix_of_widely_spaced_scales_has_a_zero_eigenvalue)
{
    /* The outer products of {2^510, 2^-10} and of {2^511.5, 2^-512.5} with
     * themselves */
    double matrix[4];
    double result[2] = {-1.0, -1.0};

    matrix[0] = ldexp(1.0, 1020);
    matrix[1] = ldexp(1.0, 500);
    matrix[2] = ldexp(1.0, 500);
    matrix[3] = ldexp(1.0, -20);
    ASSERT_EQ(xtract_principal_variances(xttest_context(), matrix, 4, NULL, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], ldexp(1.0, 1020));
    ASSERT_EQ(result[1], 0.0);

    matrix[0] = ldexp(1.0, 1023);
    matrix[1] = 0.5;
    matrix[2] = 0.5;
    matrix[3] = ldexp(1.0, -1025);
    result[1] = -1.0;
    ASSERT_EQ(xtract_principal_variances(xttest_context(), matrix, 4, NULL, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], ldexp(1.0, 1023));
    ASSERT_EQ(result[1], 0.0);
}

UTEST(principal_variances, eigenvalues_of_a_tridiagonal_matrix)
{
    /* The eigenvalues of this matrix are 2 - sqrt(2), 2 and 2 + sqrt(2) */
    double matrix[] = {2.0, -1.0, 0.0, -1.0, 2.0, -1.0, 0.0, -1.0, 2.0};
    double result[3] = {0};

    ASSERT_EQ(xtract_principal_variances(xttest_context(), matrix, 9, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 2.0 + sqrt(2.0), EPSILON);
    CHECK_REL(result[1], 2.0, EPSILON);
    CHECK_REL(result[2], 2.0 - sqrt(2.0), EPSILON);
}

UTEST(principal_variances, eigenvalues_of_a_matrix_whose_first_row_is_already_diagonal)
{
    /* The first row and column are 5 and zeros; the other two rows are
     * {2, 1} and {1, 2}, whose eigenvalues are 3 and 1 */
    double matrix[] = {5.0, 0.0, 0.0, 0.0, 2.0, 1.0, 0.0, 1.0, 2.0};
    double result[3] = {0};

    ASSERT_EQ(xtract_principal_variances(xttest_context(), matrix, 9, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 5.0, EPSILON);
    CHECK_REL(result[1], 3.0, EPSILON);
    CHECK_REL(result[2], 1.0, EPSILON);
}

UTEST(principal_variances, eigenvalues_of_a_dense_matrix_of_four_rows)
{
    /* Three times the identity plus a matrix of ones, whose eigenvalues are 4
     * and three zeros */
    double matrix[] = {4.0, 1.0, 1.0, 1.0, 1.0, 4.0, 1.0, 1.0, 1.0, 1.0, 4.0, 1.0, 1.0, 1.0, 1.0, 4.0};
    double result[4] = {0};

    ASSERT_EQ(xtract_principal_variances(xttest_context(), matrix, 16, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 7.0, EPSILON);
    CHECK_REL(result[1], 3.0, EPSILON);
    CHECK_REL(result[2], 3.0, EPSILON);
    CHECK_REL(result[3], 3.0, EPSILON);
}

UTEST(principal_variances, a_diagonal_matrix_gives_its_diagonal_in_descending_order)
{
    double matrix[] = {1.0, 0.0, 0.0, 0.0, 3.0, 0.0, 0.0, 0.0, 2.0};
    double result[3] = {0};

    ASSERT_EQ(xtract_principal_variances(xttest_context(), matrix, 9, NULL, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], 3.0);
    ASSERT_EQ(result[1], 2.0);
    ASSERT_EQ(result[2], 1.0);
}

static double pseudo_random(unsigned int *state)
{
    *state = *state * 1664525u + 1013904223u;

    return (double)(*state >> 8) / 16777216.0;
}

enum
{
    SHUFFLED,
    ASCENDING,
    DESCENDING,
    FEW_DISTINCT,
    CONSTANT,
    ORDERS
};

static void fill_in_order(double *values, const int count, const int order)
{
    unsigned int state = 12345u + (unsigned int)count;
    int n;

    for (n = 0; n < count; n++)
    {
        if (order == SHUFFLED)
            values[n] = pseudo_random(&state) - 0.5;
        else if (order == ASCENDING)
            values[n] = (double)n;
        else if (order == DESCENDING)
            values[n] = (double)(count - n);
        else if (order == FEW_DISTINCT)
            values[n] = floor(4.0 * pseudo_random(&state));
        else
            values[n] = 2.5;
    }
}

static int count_of(const double *values, const int count, const double value)
{
    int found = 0;
    int n;

    for (n = 0; n < count; n++)
    {
        if (values[n] == value)
            found++;
    }

    return found;
}

/* No rotation is applied to a diagonal matrix, so the result is its diagonal after the sort */
UTEST(principal_variances, a_diagonal_of_any_length_and_order_comes_back_sorted)
{
    enum
    {
        MAX_ROWS = 40
    };
    static double matrix[MAX_ROWS * MAX_ROWS];
    double diagonal[MAX_ROWS];
    double result[MAX_ROWS];
    int rows, order, n;

    for (order = 0; order < ORDERS; order++)
    {
        for (rows = 1; rows <= MAX_ROWS; rows++)
        {
            fill_in_order(diagonal, rows, order);
            memset(matrix, 0, sizeof(matrix));
            for (n = 0; n < rows; n++)
                matrix[n * rows + n] = diagonal[n];

            ASSERT_EQ(xtract_principal_variances(xttest_context(), matrix, rows * rows, NULL, result), XTRACT_SUCCESS);
            for (n = 1; n < rows; n++)
                ASSERT_GE(result[n - 1], result[n]);
            for (n = 0; n < rows; n++)
                ASSERT_EQ(count_of(result, rows, diagonal[n]), count_of(diagonal, rows, diagonal[n]));
        }
    }
}

UTEST(principal_variances, reads_the_values_above_the_diagonal)
{
    double matrix[] = {2.0, 1.0, 100.0, 2.0};
    double result[2] = {0};

    ASSERT_EQ(xtract_principal_variances(xttest_context(), matrix, 4, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 3.0, EPSILON);
    CHECK_REL(result[1], 1.0, EPSILON);
}

UTEST(principal_variances, identical_series_leave_one_component)
{
    double matrix[] = {2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0};
    double result[3] = {-1.0, -1.0, -1.0};

    ASSERT_EQ(xtract_principal_variances(xttest_context(), matrix, 9, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 6.0, EPSILON);
    CHECK_NEAR(result[1], 0.0, EPSILON);
    CHECK_NEAR(result[2], 0.0, EPSILON);
}

UTEST(principal_variances, sum_to_the_total_variance_of_the_series)
{
    double data[] = {1.0, 5.0, 2.0, 8.0, 3.0, 7.0, 0.5, 0.25, 4.0, 1.0, 2.0, 2.5, 9.0, 1.0, 6.0};
    ptrdiff_t channels = 3;
    double covariance[9] = {0};
    double result[3] = {0};

    ASSERT_EQ(xtract_covariance_matrix(NULL, data, 15, &channels, covariance), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_principal_variances(xttest_context(), covariance, 9, NULL, result), XTRACT_SUCCESS);
    CHECK_REL(result[0] + result[1] + result[2], covariance[0] + covariance[4] + covariance[8], EPSILON);
    ASSERT_GE(result[0], result[1]);
    ASSERT_GE(result[1], result[2]);
    ASSERT_GE(result[2], -EPSILON);
}

UTEST(principal_variances, one_series_gives_its_variance)
{
    double matrix = 5.0;
    double result = 0.0;

    ASSERT_EQ(xtract_principal_variances(xttest_context(), &matrix, 1, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 5.0);
}

UTEST(principal_variances, a_matrix_holding_nan_returns)
{
    double matrix[] = {1.0, NAN, NAN, 1.0};
    double result[2] = {0};

    ASSERT_EQ(xtract_principal_variances(xttest_context(), matrix, 4, NULL, result), XTRACT_SUCCESS);
}

UTEST(principal_variances, a_matrix_of_three_rows_holding_nan_returns)
{
    /* Each rotation spreads the NaN to the other values above the diagonal,
     * so they never all reach 0 */
    double matrix[] = {1.0, NAN, 0.5, NAN, 1.0, 0.5, 0.5, 0.5, 1.0};
    double result[3] = {0};

    ASSERT_EQ(xtract_principal_variances(xttest_context(), matrix, 9, NULL, result), XTRACT_SUCCESS);
}

UTEST(principal_variances, rejects_a_length_that_is_not_a_square_and_leaves_the_result)
{
    static const int bad[] = {-4, 0, 2, 3, 5, 8};
    double matrix[] = {2.0, 1.0, 1.0, 2.0, 1.0, 1.0, 1.0, 1.0};
    double result[2] = {-1.0, -1.0};
    size_t k;

    for (k = 0; k < sizeof(bad) / sizeof(bad[0]); k++)
        ASSERT_EQ(xtract_principal_variances(xttest_context(), matrix, bad[k], NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);
    ASSERT_EQ(result[1], -1.0);
}

/* ===== Coherence ===== */

/* The coherence at bin k of two series of M elements from its definition:
 * a direct Fourier sum over every segment of L elements, each with its mean
 * removed and weighted by the Hann window, the segments overlapping by half */
static double coherence_from_definition(const double *x, const double *y, int M, int L, int k)
{
    double power_x = 0.0, power_y = 0.0, cross_real = 0.0, cross_imaginary = 0.0;
    int start, n;

    for (start = 0; start + L <= M; start += L / 2)
    {
        double mean_x = 0.0, mean_y = 0.0;
        double real_x = 0.0, imaginary_x = 0.0, real_y = 0.0, imaginary_y = 0.0;

        for (n = 0; n < L; n++)
        {
            mean_x += x[start + n] / L;
            mean_y += y[start + n] / L;
        }
        for (n = 0; n < L; n++)
        {
            const double weight = 0.5 - 0.5 * cos(2.0 * M_PI * n / L);
            const double angle = 2.0 * M_PI * k * n / L;

            real_x += (x[start + n] - mean_x) * weight * cos(angle);
            imaginary_x -= (x[start + n] - mean_x) * weight * sin(angle);
            real_y += (y[start + n] - mean_y) * weight * cos(angle);
            imaginary_y -= (y[start + n] - mean_y) * weight * sin(angle);
        }
        power_x += real_x * real_x + imaginary_x * imaginary_x;
        power_y += real_y * real_y + imaginary_y * imaginary_y;
        cross_real += real_x * real_y + imaginary_x * imaginary_y;
        cross_imaginary += imaginary_x * real_y - real_x * imaginary_y;
    }

    return (cross_real * cross_real + cross_imaginary * cross_imaginary) / (power_x * power_y);
}

UTEST(coherence, four_half_overlapping_segments_of_four_elements)
{
    /* With the Hann weights {0, 1/2, 1, 1/2} every sum is rational, and the
     * two values worked in exact arithmetic are 76/111 at bin 0 and
     * 54596/94997 at bin 1 */
    double data[] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 0.0, 2.0, 6.0, 3.0, 2.0, 1.0, 4.0, 3.0, 6.0, 2.0, 1.0, 0.0, 3.0, 5.0};
    double result[2] = {-1.0, -1.0};
    ptrdiff_t L = 4;
    xtract_context *ctx = xtract_context_new(20);

    ASSERT_EQ(xtract_coherence(ctx, data, 20, &L, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 76.0 / 111.0, EPSILON);
    CHECK_REL(result[1], 54596.0 / 94997.0, EPSILON);
    xtract_context_delete(ctx);
}

UTEST(coherence, four_half_overlapping_segments_of_eight_elements)
{
    double data[] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 0.0, 2.0, 6.0, 3.0, 7.0, 1.0, 2.0, 8.0, 5.0, 4.0, 3.0, 6.0, 1.0, 2.0,
                     2.0, 1.0, 4.0, 3.0, 6.0, 2.0, 1.0, 0.0, 3.0, 5.0, 1.0, 7.0, 6.0, 2.0, 4.0, 8.0, 0.0, 3.0, 5.0, 1.0};
    double result[4] = {-1.0, -1.0, -1.0, -1.0};
    ptrdiff_t L = 8;
    xtract_context *ctx = xtract_context_new(40);
    int k;

    ASSERT_EQ(xtract_coherence(ctx, data, 40, &L, result), XTRACT_SUCCESS);
    for (k = 0; k < 4; k++)
        CHECK_REL(result[k], coherence_from_definition(data, data + 20, 20, (int)L, k), EPSILON);
    xtract_context_delete(ctx);
}

UTEST(coherence, a_small_coherence_between_series_of_distant_scales_is_not_zero)
{
    /* With segments of two elements the only bin is bin 0, which is half
     * the difference of each pair of neighbours once the mean is removed and
     * the window applied, so the powers are (2e300 + 1e20) / 4 and
     * 1e-100 / 4 and the cross spectrum is 1e-40 / 4 */
    double data[] = {0.0, 1e150, 1e150, 0.0, 0.0, 1e10, 0.0, 0.0, 0.0, 0.0, 0.0, 1e-50};
    double result = -1.0;
    ptrdiff_t L = 2;
    xtract_context *ctx = xtract_context_new(12);

    ASSERT_EQ(xtract_coherence(ctx, data, 12, &L, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1e20 / (2e300 + 1e20), EPSILON);
    xtract_context_delete(ctx);
}

UTEST(coherence, one_at_every_frequency_for_a_scaled_and_offset_copy)
{
    double data[] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 0.0, 2.0, 6.0, 3.0, 8.0, 14.0, 11.0, 20.0, 17.0, 8.0, 5.0, 11.0, 23.0, 14.0};
    double result[2] = {0};
    ptrdiff_t L = 4;
    xtract_context *ctx = xtract_context_new(20);

    ASSERT_EQ(xtract_coherence(ctx, data, 20, &L, result), XTRACT_SUCCESS);
    CHECK_REL(result[0], 1.0, EPSILON);
    CHECK_REL(result[1], 1.0, EPSILON);
    ASSERT_LE(result[0], 1.0);
    ASSERT_LE(result[1], 1.0);
    xtract_context_delete(ctx);
}

UTEST(coherence, of_series_with_a_large_offset_is_that_of_their_deviations)
{
    double offset[64];
    double deviations[64];
    double expected[8];
    double result[8];
    ptrdiff_t L = 16;
    xtract_context *ctx = xtract_context_new(64);
    int i;

    for (i = 0; i < 64; i++)
    {
        offset[i] = 1.0e7 + ((i * 7) % 11 - 5) / 3.0;
        deviations[i] = offset[i] - 1.0e7;
    }

    ASSERT_EQ(xtract_coherence(ctx, deviations, 64, &L, expected), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_coherence(ctx, offset, 64, &L, result), XTRACT_SUCCESS);
    for (i = 0; i < 8; i++)
        CHECK_REL(result[i], expected[i], 64 * DBL_EPSILON);
    xtract_context_delete(ctx);
}

UTEST(coherence, elements_after_the_last_whole_segment_are_not_used)
{
    double whole[] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 2.0, 1.0, 4.0, 3.0, 6.0, 2.0};
    double longer[] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 99.0, 2.0, 1.0, 4.0, 3.0, 6.0, 2.0, -99.0};
    double expected[2] = {0};
    double result[2] = {0};
    ptrdiff_t L = 4;
    xtract_context *ctx = xtract_context_new(14);

    ASSERT_EQ(xtract_coherence(ctx, whole, 12, &L, expected), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_coherence(ctx, longer, 14, &L, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], expected[0]);
    ASSERT_EQ(result[1], expected[1]);
    xtract_context_delete(ctx);
}

UTEST(coherence, the_same_at_every_power_of_two_a_double_allows)
{
    const double data[20] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 0.0, 2.0, 6.0, 3.0, 2.0, 1.0, 4.0, 3.0, 6.0, 2.0, 1.0, 0.0, 3.0, 5.0};
    const int exponents[4] = {1000, 600, -600, -1070};
    double scaled[20];
    double expected[2] = {0};
    double result[2] = {0};
    ptrdiff_t L = 4;
    xtract_context *ctx = xtract_context_new(20);
    int k, n;

    ASSERT_EQ(xtract_coherence(ctx, data, 20, &L, expected), XTRACT_SUCCESS);
    for (k = 0; k < 4; k++)
    {
        for (n = 0; n < 20; n++)
            scaled[n] = ldexp(data[n], exponents[k]);
        ASSERT_EQ(xtract_coherence(ctx, scaled, 20, &L, result), XTRACT_SUCCESS);
        ASSERT_EQ(result[0], expected[0]);
        ASSERT_EQ(result[1], expected[1]);
    }
    xtract_context_delete(ctx);
}

/* The offsets of a segment's elements from its first add up to more than a
 * double holds: each series is brought into [0.5, 1) before its segments are
 * centred */
UTEST(coherence, the_same_for_series_of_both_signs_at_the_top_of_the_range)
{
    const double data[20] = {-2.0, 0.0, -1.0, 2.0, 1.0, -2.0, -3.0, -1.0, 3.0, 0.0, -1.0, -2.0, 1.0, 0.0, 3.0, -1.0, -2.0, -3.0, 0.0, 2.0};
    double scaled[20];
    double expected[2] = {0};
    double result[2] = {0};
    ptrdiff_t L = 4;
    xtract_context *ctx = xtract_context_new(20);
    int n;

    for (n = 0; n < 20; n++)
        scaled[n] = ldexp(data[n], 1022);
    ASSERT_EQ(xtract_coherence(ctx, data, 20, &L, expected), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_coherence(ctx, scaled, 20, &L, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], expected[0]);
    ASSERT_EQ(result[1], expected[1]);
    xtract_context_delete(ctx);
}

UTEST(coherence, the_same_with_each_series_at_a_power_of_two_of_its_own)
{
    const double data[20] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 0.0, 2.0, 6.0, 3.0, 2.0, 1.0, 4.0, 3.0, 6.0, 2.0, 1.0, 0.0, 3.0, 5.0};
    double scaled[20];
    double expected[2] = {0};
    double result[2] = {0};
    ptrdiff_t L = 4;
    xtract_context *ctx = xtract_context_new(20);
    int n;

    for (n = 0; n < 20; n++)
        scaled[n] = ldexp(data[n], n < 10 ? -1070 : 1000);
    ASSERT_EQ(xtract_coherence(ctx, data, 20, &L, expected), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_coherence(ctx, scaled, 20, &L, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], expected[0]);
    ASSERT_EQ(result[1], expected[1]);
    xtract_context_delete(ctx);
}

UTEST(coherence, the_scale_of_a_series_is_that_of_the_largest_element_its_segments_read)
{
    /* The first five elements of the first series are 2^-770 times those
     * that follow them, and the squares of the larger elements are out of
     * the range of a double at the scale of the smaller ones */
    double data[20] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 0.0, 2.0, 6.0, 3.0, 2.0, 1.0, 4.0, 3.0, 6.0, 2.0, 1.0, 0.0, 3.0, 5.0};
    double scaled[20];
    double expected[2] = {0};
    double result[2] = {0};
    ptrdiff_t L = 4;
    xtract_context *ctx = xtract_context_new(20);
    int n;

    for (n = 0; n < 5; n++)
        data[n] = ldexp(data[n], -770);
    for (n = 0; n < 20; n++)
        scaled[n] = ldexp(data[n], -300);
    ASSERT_EQ(xtract_coherence(ctx, data, 20, &L, expected), XTRACT_SUCCESS);
    ASSERT_GT(expected[0], 0.0);
    ASSERT_LE(expected[0], 1.0);
    ASSERT_EQ(xtract_coherence(ctx, scaled, 20, &L, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], expected[0]);
    ASSERT_EQ(result[1], expected[1]);
    xtract_context_delete(ctx);
}

UTEST(coherence, the_last_elements_its_segments_read_set_the_scale_of_a_series)
{
    /* Segments of four elements a hop of two apart read the first six of
     * the seven elements of each series. The sixth element of the first is
     * 2^600 times the others, and its square is out of the range of a
     * double at their scale */
    double data[14] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 2.0, 1.0, 4.0, 3.0, 6.0, 2.0, 1.0, 3.0};
    double scaled[14];
    double expected[2] = {0};
    double result[2] = {0};
    ptrdiff_t L = 4;
    xtract_context *ctx = xtract_context_new(14);
    int n;

    data[5] = ldexp(data[5], 600);
    for (n = 0; n < 14; n++)
        scaled[n] = n < 7 ? ldexp(data[n], -600) : data[n];
    ASSERT_EQ(xtract_coherence(ctx, scaled, 14, &L, expected), XTRACT_SUCCESS);
    ASSERT_GT(expected[0], 0.0);
    ASSERT_LE(expected[0], 1.0);
    ASSERT_GT(expected[1], 0.0);
    ASSERT_LE(expected[1], 1.0);
    ASSERT_EQ(xtract_coherence(ctx, data, 14, &L, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], expected[0]);
    ASSERT_EQ(result[1], expected[1]);
    xtract_context_delete(ctx);
}

UTEST(coherence, elements_after_the_last_whole_segment_do_not_set_the_scale)
{
    const double whole[12] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 2.0, 1.0, 4.0, 3.0, 6.0, 2.0};
    double longer[14];
    double expected[2] = {0};
    double result[2] = {0};
    ptrdiff_t L = 4;
    xtract_context *ctx = xtract_context_new(14);
    int n;

    for (n = 0; n < 6; n++)
    {
        longer[n] = ldexp(whole[n], -1070);
        longer[7 + n] = ldexp(whole[6 + n], -1070);
    }
    longer[6] = DBL_MAX;
    longer[13] = -DBL_MAX;
    ASSERT_EQ(xtract_coherence(ctx, whole, 12, &L, expected), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_coherence(ctx, longer, 14, &L, result), XTRACT_SUCCESS);
    ASSERT_EQ(result[0], expected[0]);
    ASSERT_EQ(result[1], expected[1]);
    xtract_context_delete(ctx);
}

UTEST(coherence, segment_length_is_given_in_argv)
{
    double data[] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 2.0, 1.0, 4.0, 3.0, 6.0, 2.0};
    double result[2] = {-1.0, -1.0};
    ptrdiff_t L = 2;
    xtract_context *ctx = xtract_context_new(12);

    ASSERT_EQ(xtract_coherence(ctx, data, 12, &L, result), XTRACT_SUCCESS);
    ASSERT_GE(result[0], 0.0);
    ASSERT_LE(result[0], 1.0);
    ASSERT_EQ(result[1], -1.0);
    L = 4;
    ASSERT_EQ(xtract_coherence(ctx, data, 12, &L, result), XTRACT_SUCCESS);
    ASSERT_NE(result[1], -1.0);
    xtract_context_delete(ctx);
}

UTEST(coherence, no_result_when_either_series_is_constant)
{
    double second_constant[] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1};
    double first_constant[] = {0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 1.0, 3.0, 2.0, 5.0, 4.0, 1.0};
    double result[2] = {-1.0, -1.0};
    ptrdiff_t L = 4;
    xtract_context *ctx = xtract_context_new(12);

    ASSERT_EQ(xtract_coherence(ctx, second_constant, 12, &L, result), XTRACT_NO_RESULT);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], 0.0);
    result[0] = result[1] = -1.0;
    ASSERT_EQ(xtract_coherence(ctx, first_constant, 12, &L, result), XTRACT_NO_RESULT);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(result[1], 0.0);
    xtract_context_delete(ctx);
}

UTEST(coherence, needs_a_segment_length_that_is_a_power_of_two_and_two_segments)
{
    double data[] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 2.0, 1.0, 4.0, 3.0, 6.0, 2.0};
    double result[2] = {-1.0, -1.0};
    ptrdiff_t L = 4;
    xtract_context *ctx = xtract_context_new(12);

    ASSERT_EQ(xtract_coherence(ctx, data, 12, NULL, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_coherence(ctx, data, 0, &L, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(xtract_coherence(ctx, data, 10, &L, result), XTRACT_ARGUMENT_ERROR);
    L = 3;
    ASSERT_EQ(xtract_coherence(ctx, data, 12, &L, result), XTRACT_ARGUMENT_ERROR);
    L = 1;
    ASSERT_EQ(xtract_coherence(ctx, data, 12, &L, result), XTRACT_ARGUMENT_ERROR);
    L = 0;
    ASSERT_EQ(xtract_coherence(ctx, data, 12, &L, result), XTRACT_ARGUMENT_ERROR);
    L = 2;
    ASSERT_EQ(xtract_coherence(ctx, data, 11, &L, result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result[0], -1.0);
    ASSERT_EQ(result[1], -1.0);
    L = 4;
    ASSERT_EQ(xtract_coherence(ctx, data, 12, &L, result), XTRACT_SUCCESS);
    xtract_context_delete(ctx);
}

UTEST(coherence, no_context_is_a_bad_state)
{
    double data[] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 2.0, 1.0, 4.0, 3.0, 6.0, 2.0};
    double result[2] = {-1.0, -1.0};
    ptrdiff_t L = 4;

    ASSERT_EQ(xtract_coherence(NULL, data, 12, &L, result), XTRACT_BAD_STATE);
    ASSERT_EQ(result[0], -1.0);
    ASSERT_EQ(result[1], -1.0);
}

UTEST(coherence, a_context_created_for_fewer_elements_is_a_bad_state)
{
    double data[] = {1.0, 3.0, 2.0, 5.0, 4.0, 1.0, 2.0, 1.0, 4.0, 3.0, 6.0, 2.0};
    double result[2] = {-1.0, -1.0};
    ptrdiff_t L = 2;
    xtract_context *ctx = xtract_context_new(11);

    ASSERT_EQ(xtract_coherence(ctx, data, 12, &L, result), XTRACT_BAD_STATE);
    ASSERT_EQ(result[0], -1.0);
    ASSERT_EQ(result[1], -1.0);
    ASSERT_EQ(xtract_coherence(ctx, data, 10, &L, result), XTRACT_SUCCESS);
    xtract_context_delete(ctx);
}

UTEST(cross_correlation_lag, is_in_a_bad_state_without_a_context_for_its_length)
{
    const double data[8] = {0.0, 1.0, 0.0, -1.0, 1.0, 0.0, -1.0, 0.0};
    double result = -1.0;
    xtract_context *shorter = xtract_context_new(7);

    ASSERT_EQ(xtract_cross_correlation_lag(NULL, data, 8, NULL, &result), XTRACT_BAD_STATE);
    ASSERT_EQ(xtract_cross_correlation_lag(shorter, data, 8, NULL, &result), XTRACT_BAD_STATE);
    ASSERT_EQ(result, -1.0);
    xtract_context_delete(shorter);
}

UTEST(cross_correlation_lag, takes_a_context_created_for_exactly_its_length)
{
    double data[64];
    double exact_result, shared_result;
    xtract_context *exact;
    int N, n;

    for (n = 0; n < 64; n++)
        data[n] = sin(0.7 * n) + 0.3 * sin(2.1 * n);
    for (N = 2; N <= 64; N += 2)
    {
        exact = xtract_context_new(N);
        ASSERT_TRUE(exact != NULL);
        exact_result = shared_result = -100.0;
        ASSERT_EQ(xtract_cross_correlation_lag(exact, data, N, NULL, &exact_result),
                  xtract_cross_correlation_lag(xttest_context(), data, N, NULL, &shared_result));
        ASSERT_TRUE(exact_result != -100.0);
        ASSERT_EQ(exact_result, shared_result);
        xtract_context_delete(exact);
    }
}

UTEST(principal_variances, is_in_a_bad_state_without_a_context_for_its_length)
{
    const double matrix[9] = {4.0, 1.0, 0.5, 1.0, 3.0, 0.2, 0.5, 0.2, 2.0};
    double result[3] = {-1.0, -1.0, -1.0};
    xtract_context *shorter = xtract_context_new(8);

    ASSERT_EQ(xtract_principal_variances(NULL, matrix, 9, NULL, result), XTRACT_BAD_STATE);
    ASSERT_EQ(xtract_principal_variances(shorter, matrix, 9, NULL, result), XTRACT_BAD_STATE);
    ASSERT_EQ(result[0], -1.0);
    ASSERT_EQ(result[1], -1.0);
    ASSERT_EQ(result[2], -1.0);
    xtract_context_delete(shorter);
}

UTEST(principal_variances, takes_a_context_created_for_exactly_its_length)
{
    const double matrix[9] = {4.0, 1.0, 0.5, 1.0, 3.0, 0.2, 0.5, 0.2, 2.0};
    double exact_result[3], shared_result[3];
    xtract_context *exact = xtract_context_new(9);
    int c;

    ASSERT_EQ(xtract_principal_variances(exact, matrix, 9, NULL, exact_result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_principal_variances(xttest_context(), matrix, 9, NULL, shared_result), XTRACT_SUCCESS);
    for (c = 0; c < 3; c++)
        ASSERT_EQ(exact_result[c], shared_result[c]);
    CHECK_REL(exact_result[0] + exact_result[1] + exact_result[2], 9.0, EPSILON);
    xtract_context_delete(exact);
}
