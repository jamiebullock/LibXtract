/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include "xtract/libxtract.h"

#include "xtract_context_private.h"

#include "xttest_approx.h"
#include "xttest_driver.h"
#include "xttest_sanitizer.h"

#include <limits.h>
#include <math.h>
#include <string.h>

#ifdef XTTEST_ADDRESS_SANITIZER
#include <sanitizer/asan_interface.h>
#endif

#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif

UTEST(context, is_created_and_freed_at_any_size_from_zero)
{
    static const int sizes[] = {0, 1, 2, 3, 1000, 65536};
    xtract_context *ctx;
    size_t i;

    for (i = 0; i < sizeof(sizes) / sizeof(sizes[0]); i++)
    {
        ctx = xtract_context_new(sizes[i]);
        ASSERT_TRUE(ctx != NULL);
        xtract_context_delete(ctx);
    }
}

UTEST(context, is_not_created_for_a_size_out_of_range)
{
    ASSERT_TRUE(xtract_context_new(-1) == NULL);
    ASSERT_TRUE(xtract_context_new(PTRDIFF_MIN) == NULL);
    ASSERT_TRUE(xtract_context_new(XTRACT_MAX_LENGTH + 1) == NULL);
    ASSERT_TRUE(xtract_context_new(PTRDIFF_MAX) == NULL);
}

UTEST(context, deleting_no_context_does_nothing)
{
    xtract_context_delete(NULL);
}

UTEST(context, no_context_gives_no_scratch)
{
    ASSERT_TRUE(xtract_scratch_take(NULL, 1, 1) == NULL);
    ASSERT_TRUE(xtract_scratch_take_indices(NULL, 1, 1) == NULL);
}

UTEST(context, gives_no_scratch_to_a_call_longer_than_its_size)
{
    xtract_context *ctx = xtract_context_new(8);
    double *scratch;

    ASSERT_TRUE(xtract_scratch_take(ctx, 9, 1) == NULL);
    ASSERT_TRUE(xtract_scratch_take_indices(ctx, 9, 1) == NULL);
    scratch = xtract_scratch_take(ctx, 8, 1);
    ASSERT_TRUE(scratch != NULL);
    xtract_scratch_return(ctx, scratch, 1);
    xtract_context_delete(ctx);
}

UTEST(context, holds_three_doubles_of_scratch_for_each_element)
{
    xtract_context *ctx = xtract_context_new(10);
    double *all, *first, *second, *third;

    ASSERT_TRUE(xtract_scratch_take(ctx, 10, 31) == NULL);
    all = xtract_scratch_take(ctx, 10, 30);
    ASSERT_TRUE(all != NULL);
    ASSERT_TRUE(xtract_scratch_take(ctx, 10, 1) == NULL);
    xtract_scratch_return(ctx, all, 30);

    first = xtract_scratch_take(ctx, 10, 10);
    second = xtract_scratch_take(ctx, 10, 10);
    third = xtract_scratch_take(ctx, 10, 10);
    ASSERT_TRUE(first != NULL && second != NULL && third != NULL);
    ASSERT_TRUE(xtract_scratch_take(ctx, 10, 1) == NULL);
    xtract_scratch_return(ctx, third, 10);
    xtract_scratch_return(ctx, second, 10);
    xtract_scratch_return(ctx, first, 10);

    all = xtract_scratch_take(ctx, 10, 30);
    ASSERT_TRUE(all != NULL);
    xtract_scratch_return(ctx, all, 30);
    xtract_context_delete(ctx);
}

UTEST(context, a_later_take_leaves_an_earlier_one_alone)
{
    xtract_context *ctx = xtract_context_new(16);
    double *outer = xtract_scratch_take(ctx, 16, 32);
    double *inner;
    int n;

    ASSERT_TRUE(outer != NULL);
    for (n = 0; n < 32; n++)
        outer[n] = (double)n;

    inner = xtract_scratch_take(ctx, 16, 16);
    ASSERT_TRUE(inner != NULL);
    ASSERT_TRUE(inner == outer + 32);
    for (n = 0; n < 16; n++)
        inner[n] = -1.0;
    xtract_scratch_return(ctx, inner, 16);

    for (n = 0; n < 32; n++)
        ASSERT_EQ(outer[n], (double)n);
    xtract_scratch_return(ctx, outer, 32);
    xtract_context_delete(ctx);
}

#ifdef XTTEST_ADDRESS_SANITIZER
UTEST(context, scratch_that_no_call_holds_is_poisoned_for_the_address_sanitizer)
{
    xtract_context *ctx = xtract_context_new(4);
    double *taken;
    int n;

    ASSERT_TRUE(ctx != NULL);
    taken = xtract_scratch_take(ctx, 4, 4);
    ASSERT_TRUE(taken != NULL);
    for (n = 0; n < 4; n++)
        ASSERT_FALSE(__asan_address_is_poisoned(taken + n));
    for (n = 4; n < 12; n++)
        ASSERT_TRUE(__asan_address_is_poisoned(taken + n));

    xtract_scratch_return(ctx, taken, 4);
    for (n = 0; n < 12; n++)
        ASSERT_TRUE(__asan_address_is_poisoned(taken + n));
    xtract_context_delete(ctx);
}
#endif

UTEST(context, of_size_zero_holds_no_scratch)
{
    xtract_context *ctx = xtract_context_new(0);

    ASSERT_TRUE(xtract_scratch_take(ctx, 1, 1) == NULL);
    ASSERT_TRUE(xtract_scratch_take(ctx, 0, 1) == NULL);
    ASSERT_TRUE(xtract_scratch_take(ctx, 0, 0) != NULL);
    xtract_context_delete(ctx);
}

UTEST(context, indices_take_the_doubles_that_hold_them)
{
    /* A context for N holds 3 N doubles */
    const size_t doubles = 12;
    const size_t all = doubles * sizeof(double) / sizeof(ptrdiff_t);
    const size_t holding_3 = (3 * sizeof(ptrdiff_t) + sizeof(double) - 1) / sizeof(double);
    xtract_context *ctx = xtract_context_new(4);
    ptrdiff_t *indices;
    double *rest;
    size_t n;

    ASSERT_TRUE(xtract_scratch_take_indices(ctx, 4, all + 1) == NULL);
    indices = xtract_scratch_take_indices(ctx, 4, all);
    ASSERT_TRUE(indices != NULL);
    for (n = 0; n < all; n++)
        indices[n] = (ptrdiff_t)n;
    ASSERT_TRUE(xtract_scratch_take(ctx, 4, 1) == NULL);
    for (n = 0; n < all; n++)
        ASSERT_EQ(indices[n], (ptrdiff_t)n);
    xtract_scratch_return_indices(ctx, indices, all);

    indices = xtract_scratch_take_indices(ctx, 4, 3);
    ASSERT_TRUE(indices != NULL);
    ASSERT_TRUE(xtract_scratch_take(ctx, 4, doubles - holding_3 + 1) == NULL);
    rest = xtract_scratch_take(ctx, 4, doubles - holding_3);
    ASSERT_TRUE(rest != NULL);
    xtract_scratch_return(ctx, rest, doubles - holding_3);
    xtract_scratch_return_indices(ctx, indices, 3);
    xtract_context_delete(ctx);
}

UTEST(context, wavelet_f0_holds_no_scratch_after_a_caller_left_room_for_only_part_of_it)
{
    /* With 16 of the 24 doubles held, the 4 doubles of the first level of
     * approximation fit and the 24 ints of extrema, distances and their
     * counts do not */
    double data[8] = {0};
    double sample_rate = 44100.0;
    double result = -1.0;
    xtract_context *ctx = xtract_context_new(8);
    double *held, *rest;

    held = xtract_scratch_take(ctx, 8, 16);
    ASSERT_TRUE(held != NULL);

    ASSERT_EQ(xtract_wavelet_f0(ctx, data, 8, &sample_rate, &result), XTRACT_BAD_STATE);
    ASSERT_EQ(result, -1.0);
    rest = xtract_scratch_take(ctx, 8, 8);
    ASSERT_TRUE(rest != NULL);

    xtract_scratch_return(ctx, rest, 8);
    xtract_scratch_return(ctx, held, 16);
    xtract_context_delete(ctx);
}

UTEST(context, every_feature_gives_back_all_the_scratch_it_takes)
{
    const size_t capacity = 3 * (size_t)XTTEST_DRIVER_LIMIT;
    xtract_context *ctx = xtract_context_new(XTTEST_DRIVER_LIMIT);
    xttest_call call;
    double *all;
    int f, b;

    ASSERT_TRUE(ctx != NULL);
    for (f = 0, b = 0; f < XTRACT_FEATURES; xttest_next_call(&f, &b))
    {
        ASSERT_TRUE_MSG(xttest_call_reach(&call, f, b, ctx, 1.0), xtract_descriptor(f)->name);
        xttest_call_run(&call, ctx);
        all = xtract_scratch_take(ctx, 1, capacity);
        ASSERT_TRUE_MSG(all != NULL, xtract_descriptor(f)->name);
        xtract_scratch_return(ctx, all, capacity);
        xttest_call_free(&call);
    }
    xtract_context_delete(ctx);
}

UTEST(context, a_feature_with_no_result_gives_back_its_scratch)
{
    /* The second series of the lag is constant, and the contrast's bands
     * above the first edge have no bin */
    const double series[6] = {1.0, 2.0, 3.0, 4.0, 4.0, 4.0};
    const double spectrum[8] = {1.0, 2.0, 3.0, 4.0, 100.0, 200.0, 300.0, 400.0};
    const double contrast[3] = {3.0, 1000.0, 0.0};
    double result[4];
    xtract_context *ctx = xtract_context_new(8);
    double *all;

    ASSERT_TRUE(ctx != NULL);
    ASSERT_EQ(xtract_cross_correlation_lag(ctx, series, 6, NULL, result), XTRACT_NO_RESULT);
    all = xtract_scratch_take(ctx, 8, 24);
    ASSERT_TRUE(all != NULL);
    xtract_scratch_return(ctx, all, 24);
    ASSERT_EQ(xtract_spectral_contrast(ctx, spectrum, 8, contrast, result), XTRACT_NO_RESULT);
    all = xtract_scratch_take(ctx, 8, 24);
    ASSERT_TRUE(all != NULL);
    xtract_scratch_return(ctx, all, 24);
    xtract_context_delete(ctx);
}

UTEST(context, serves_transforms_up_to_the_power_of_two_at_or_above_twice_its_size)
{
    static const ptrdiff_t sizes[] = {0, 1, 2, 3, 4, 5, 7, 8, 9, 1000, 1024, 1025};
    static const ptrdiff_t limits[] = {0, 0, 4, 8, 8, 16, 16, 16, 32, 2048, 2048, 4096};
    xtract_context *ctx;
    size_t i;

    for (i = 0; i < sizeof(sizes) / sizeof(sizes[0]); i++)
    {
        ctx = xtract_context_new(sizes[i]);
        ASSERT_TRUE(ctx != NULL);
        ASSERT_EQ(xtract_transform_limit(ctx), limits[i]);
        xtract_context_delete(ctx);
    }
}

UTEST(context, gives_the_shortest_transform_from_a_least_length_that_holds_n_values_up_to_its_limit)
{
    static const ptrdiff_t n[] = {1, 8, 9, 3, 16, 17, 1};
    static const ptrdiff_t least[] = {8, 8, 8, 2, 2, 2, 32};
    static const ptrdiff_t lengths[] = {8, 8, 16, 4, 16, 0, 0};
    xtract_context *ctx = xtract_context_new(8);
    size_t i;

    ASSERT_TRUE(ctx != NULL);
    ASSERT_EQ(xtract_transform_limit(ctx), 16);
    for (i = 0; i < sizeof(n) / sizeof(n[0]); i++)
        ASSERT_EQ(xtract_transform_length(ctx, n[i], least[i]), lengths[i]);
    ASSERT_EQ(xtract_transform_length(NULL, 1, 2), 0);
    xtract_context_delete(ctx);
}

enum
{
    LONGEST = 2048
};

static void fill_signal(double *values, const int n)
{
    int i;

    for (i = 0; i < n; i++)
        values[i] = sin(0.37 * i) + 0.25 * cos(1.9 * i) + 0.001 * i;
}

static void transform_of_signal(xtract_context *ctx, const int n, double *values)
{
    fill_signal(values, n);
    xtract_transform(ctx, n, 1, values);
}

/* rdft() leaves the real part of bin k at 2k and the sum of the input times sin(2 pi j k / n) at 2k + 1, with the bin at half the sample rate at 1 */
UTEST(context, the_transform_is_the_discrete_fourier_transform)
{
    enum
    {
        N = 16
    };
    xtract_context *ctx = xtract_context_new(N);
    double signal[N], values[N];
    double real, imaginary;
    int j, k;

    fill_signal(signal, N);
    transform_of_signal(ctx, N, values);
    for (k = 0; k <= N / 2; k++)
    {
        real = 0.0;
        imaginary = 0.0;
        for (j = 0; j < N; j++)
        {
            real += signal[j] * cos(2.0 * M_PI * j * k / N);
            imaginary += signal[j] * sin(2.0 * M_PI * j * k / N);
        }
        CHECK_NEAR(values[k == N / 2 ? 1 : 2 * k], real, 1e-12);
        if (k > 0 && k < N / 2)
            CHECK_NEAR(values[2 * k + 1], imaginary, 1e-12);
    }
    xtract_context_delete(ctx);
}

UTEST(context, a_transform_shorter_than_the_limit_matches_one_from_a_context_of_that_length)
{
    xtract_context *longest = xtract_context_new(LONGEST / 2);
    xtract_context *exact;
    double from_longest[LONGEST], from_exact[LONGEST];
    int n;

    for (n = 2; n <= LONGEST; n *= 2)
    {
        exact = xtract_context_new(n > 2 ? n / 2 : 2);
        ASSERT_TRUE(exact != NULL);
        transform_of_signal(longest, n, from_longest);
        transform_of_signal(exact, n, from_exact);
        ASSERT_EQ(memcmp(from_longest, from_exact, (size_t)n * sizeof(double)), 0);
        xtract_context_delete(exact);
    }
    xtract_context_delete(longest);
}

/* dfct() leaves the sum of the n + 1 values times cos(pi j k / n) at k */
UTEST(context, the_cosine_transform_is_the_sum_of_cosines_at_every_length_the_context_serves)
{
    xtract_context *ctx = xtract_context_new(LONGEST / 2);
    static double signal[LONGEST / 2 + 1], values[LONGEST / 2 + 1], work[LONGEST / 4 + 1];
    double expected;
    int n, j, k;

    ASSERT_TRUE(ctx != NULL);
    for (n = 2; n <= LONGEST / 2; n *= 2)
    {
        fill_signal(signal, n + 1);
        memcpy(values, signal, ((size_t)n + 1) * sizeof(double));
        xtract_cosine_transform(ctx, n, values, work);
        for (k = 0; k <= n; k++)
        {
            expected = 0.0;
            for (j = 0; j <= n; j++)
                expected += signal[j] * cos(M_PI * j * k / n);
            CHECK_NEAR(values[k], expected, 1e-10);
        }
    }
    xtract_context_delete(ctx);
}

UTEST(context, transforms_of_different_lengths_can_alternate)
{
    xtract_context *ctx = xtract_context_new(LONGEST / 2);
    double first[LONGEST], again[LONGEST], other[LONGEST];

    transform_of_signal(ctx, 64, first);
    transform_of_signal(ctx, LONGEST, other);
    transform_of_signal(ctx, 64, again);
    ASSERT_EQ(memcmp(first, again, 64 * sizeof(double)), 0);
    xtract_context_delete(ctx);
}

/* xtract_periodicity(), xtract_signal_confidence() and xtract_mcleod_f0()
 * compute one function of the lags by a transform, and by sums over every
 * lag when the context has too little scratch free for the transform. The
 * second call of each pair below is made while all but the scratch the sums
 * need is held, so it takes that route. */
enum
{
    LAGS_LONGEST = 1500
};

static void lags_signal(const int kind, const int N, double *data)
{
    unsigned long long state = 88172645463325252ULL + (unsigned)kind;
    int n;

    for (n = 0; n < N; n++)
    {
        state ^= state << 13;
        state ^= state >> 7;
        state ^= state << 17;
        data[n] = (double)(state >> 11) / 9007199254740992.0 - 0.5;
        if (kind == 1)
            data[n] = sin(2.0 * M_PI * n / 37.3);
        if (kind == 2)
            data[n] = sin(2.0 * M_PI * n / 50.0) + 0.4 * sin(2.0 * M_PI * n / 12.5) + 0.1 * data[n];
    }
}

UTEST(context, the_transform_and_the_sums_over_every_lag_give_one_periodicity_confidence_and_pitch)
{
    static const int sizes[] = {2, 3, 5, 64, 1000, 1024, 1366, 1367, LAGS_LONGEST};
    static double data[LAGS_LONGEST];
    int (*const features[3])(xtract_context *, const double *, const ptrdiff_t, const void *, double *) = {
        xtract_periodicity, xtract_signal_confidence, xtract_mcleod_f0};
    double sample_rate = 44100.0;
    size_t i;
    int kind, f;

    for (i = 0; i < sizeof(sizes) / sizeof(sizes[0]); i++)
    {
        const int N = sizes[i];
        const size_t lags_and_one = (size_t)(N / 2 + 1 < N - 1 ? N / 2 + 1 : N - 1) + 1;
        const size_t rest = 3 * (size_t)N - lags_and_one;
        xtract_context *ctx = xtract_context_new(N);

        ASSERT_TRUE(ctx != NULL);
        for (kind = 0; kind < 3; kind++)
        {
            lags_signal(kind, N, data);
            for (f = 0; f < 3; f++)
            {
                double by_transform = -1.0, by_sums = -2.0;
                double *held;
                int rv_transform, rv_sums;

                rv_transform = features[f](ctx, data, N, &sample_rate, &by_transform);

                held = xtract_scratch_take(ctx, N, rest);
                ASSERT_TRUE(held != NULL);
                rv_sums = features[f](ctx, data, N, &sample_rate, &by_sums);
                xtract_scratch_return(ctx, held, rest);

                ASSERT_EQ(rv_transform, rv_sums);
                CHECK_NEAR(by_transform, by_sums, 1e-9 * fmax(1.0, fabs(by_sums)));
            }
        }
        xtract_context_delete(ctx);
    }
}

/* The periodicity of a series by the transform and by the sums over every
 * lag, the second taken while the context has no scratch free for the
 * transform */
static void periodicity_by_both_routes(const double *data, const int N, double *by_transform, double *by_sums, int *rv_transform, int *rv_sums)
{
    xtract_context *ctx = xtract_context_new(N);
    const size_t rest = 3 * (size_t)N - (size_t)(N / 2 + 2);
    double *held;

    *rv_transform = xtract_periodicity(ctx, data, N, NULL, by_transform);

    held = xtract_scratch_take(ctx, N, rest);
    *rv_sums = held != NULL ? xtract_periodicity(ctx, data, N, NULL, by_sums) : XTRACT_BAD_STATE;
    xtract_scratch_return(ctx, held, rest);

    xtract_context_delete(ctx);
}

UTEST(context, the_lags_take_elements_whose_squares_are_near_the_largest_double_or_beyond_it)
{
    /* At 1e153 the sum of the 32 squares is in range and the square of
     * the sum of the 32 elements is not. At 1e200 no square is. The
     * series repeats every four elements either way. */
    enum
    {
        N = 64
    };
    static const double sizes[2] = {1e153, 1e200};
    double data[N];
    double by_transform, by_sums;
    int rv_transform, rv_sums, n, i;

    for (i = 0; i < 2; i++)
    {
        for (n = 0; n < N; n++)
            data[n] = (n & 1) ? 0.0 : ((n & 2) ? -sizes[i] : sizes[i]);
        by_transform = by_sums = 0.0;

        periodicity_by_both_routes(data, N, &by_transform, &by_sums, &rv_transform, &rv_sums);

        ASSERT_EQ(rv_transform, XTRACT_SUCCESS);
        ASSERT_EQ(rv_sums, XTRACT_SUCCESS);
        CHECK_NEAR(by_sums, 1.0, 1e-9);
        CHECK_NEAR(by_transform, 1.0, 1e-9);
    }
}

UTEST(context, the_lags_take_elements_whose_squares_are_near_the_smallest_double_or_below_it)
{
    /* Two equal elements half the series apart. At 2^-511 their squares
     * are the smallest normal doubles, and at 1e-200 they are 0. */
    enum
    {
        N = 64
    };
    double sizes[2];
    double data[N] = {0.0};
    double by_transform, by_sums;
    int rv_transform, rv_sums, i;

    sizes[0] = ldexp(1.0 + ldexp(1.0, -23), -511);
    sizes[1] = 1e-200;

    for (i = 0; i < 2; i++)
    {
        data[0] = data[N / 2] = sizes[i];
        by_transform = by_sums = 0.0;

        periodicity_by_both_routes(data, N, &by_transform, &by_sums, &rv_transform, &rv_sums);

        ASSERT_EQ(rv_transform, XTRACT_SUCCESS);
        ASSERT_EQ(rv_sums, XTRACT_SUCCESS);
        CHECK_NEAR(by_sums, 1.0, 1e-12);
        CHECK_NEAR(by_transform, 1.0, 1e-12);
    }
}

UTEST(context, the_lags_of_a_series_of_subnormal_elements_or_with_one_that_is_not_finite_are_the_same_by_both_routes)
{
    enum
    {
        N = 64
    };
    double data[N];
    double by_transform, by_sums;
    int rv_transform, rv_sums, n;

    for (n = 0; n < N; n++)
        data[n] = (n & 1) ? 0.0 : ((n & 2) ? -4e-320 : 4e-320);
    by_transform = by_sums = 0.0;
    periodicity_by_both_routes(data, N, &by_transform, &by_sums, &rv_transform, &rv_sums);
    ASSERT_EQ(rv_transform, XTRACT_SUCCESS);
    ASSERT_EQ(rv_sums, XTRACT_SUCCESS);
    CHECK_NEAR(by_sums, 1.0, 1e-9);
    CHECK_NEAR(by_transform, 1.0, 1e-9);

    data[5] = INFINITY;
    periodicity_by_both_routes(data, N, &by_transform, &by_sums, &rv_transform, &rv_sums);
    ASSERT_EQ(rv_transform, rv_sums);
}

UTEST(context, a_series_with_no_product_of_two_elements_at_any_lag_has_no_periodicity_by_both_routes)
{
    /* One element; two further apart than the last lag; three of one sign
     * at the start, whose lags fall to 0 and never rise again. */
    static const int sizes[] = {8, 64, 100, 1000, 1024};
    double data[1024];
    double by_transform, by_sums;
    int rv_transform, rv_sums, kind;
    size_t i;

    for (i = 0; i < sizeof(sizes) / sizeof(sizes[0]); i++)
    {
        const int N = sizes[i];

        for (kind = 0; kind < 3; kind++)
        {
            memset(data, 0, sizeof(data));
            if (kind == 0)
                data[N / 3] = 0.7;
            else if (kind == 1)
            {
                data[1] = 0.37;
                data[N - 2] = -0.91;
            }
            else
            {
                data[0] = 0.1;
                data[1] = 0.4;
                data[2] = 0.7;
            }
            by_transform = by_sums = 1.0;

            periodicity_by_both_routes(data, N, &by_transform, &by_sums, &rv_transform, &rv_sums);

            ASSERT_EQ(rv_transform, XTRACT_NO_RESULT);
            ASSERT_EQ(rv_sums, XTRACT_NO_RESULT);
            ASSERT_EQ(by_transform, 0.0);
            ASSERT_EQ(by_sums, 0.0);
        }
    }
}

UTEST(context, the_lags_of_a_length_that_is_no_power_of_two_are_served_by_its_own_context)
{
    /* 1367 elements and 684 lags need a transform of 4096, four times the
     * largest power of two below 1367. The call is made while 5 of the
     * 4101 doubles of scratch are held, which leaves the 4096 the
     * transform works in. */
    enum
    {
        N = 1367
    };
    static double data[N];
    xtract_context *ctx = xtract_context_new(N);
    double result = 0.0;
    double *held;

    ASSERT_TRUE(ctx != NULL);
    ASSERT_EQ(xtract_transform_limit(ctx), 4096);

    lags_signal(1, N, data);
    held = xtract_scratch_take(ctx, N, 3 * (size_t)N - 4096);
    ASSERT_TRUE(held != NULL);
    ASSERT_EQ(xtract_periodicity(ctx, data, N, NULL, &result), XTRACT_SUCCESS);
    CHECK_NEAR(result, 1.0, 1e-3);
    xtract_scratch_return(ctx, held, 3 * (size_t)N - 4096);

    xtract_context_delete(ctx);
}
