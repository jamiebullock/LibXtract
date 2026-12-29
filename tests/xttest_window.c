/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include "xtract/libxtract.h"
#include "xtract/xtract_helper.h"

#include "xttest_approx.h"

#include <math.h>
#include <string.h>

#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif

/*
 * Unit tests for the LibXtract windowing subsystem: xtract_init_window (and the
 * window-generation functions it dispatches to), xtract_free_window, and
 * xtract_windowed.
 *
 * Each window type is checked at N = 4, one period of the window, whose
 * centre is at index 2. Expected values are derived directly from the window
 * formulae (window.c). Every window satisfies w[1] == w[3] and reaches 1.0 at
 * the centre.
 */

static const double EPSILON = 1e-10;

UTEST(window, gauss)
{
    /* w[n] = exp(-0.5 * ((n - N/2) / (sd * N/2))^2), sd = 0.4, N = 4
     * so the denominator is sd * N/2 = 0.8 and w[2] = exp(0) = 1.0 */
    xtract_window *window = xtract_init_window(4, XTRACT_GAUSS);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_REL(w[0], exp(-3.125), EPSILON);   /* (-2/0.8)^2 = 6.25 */
    CHECK_REL(w[1], exp(-0.78125), EPSILON); /* (-1/0.8)^2 = 1.5625 */
    CHECK_REL(w[2], 1.0, EPSILON);
    CHECK_REL(w[3], w[1], EPSILON);
    xtract_free_window(window);
}

UTEST(window, hamming)
{
    /* w[n] = 0.54 - 0.46 * cos(2*pi*n/N) */
    xtract_window *window = xtract_init_window(4, XTRACT_HAMMING);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_REL(w[0], 0.08, EPSILON); /* 0.54 - 0.46 */
    CHECK_REL(w[1], 0.54, EPSILON); /* cos(pi/2) = 0 */
    CHECK_REL(w[2], 1.0, EPSILON);  /* cos(pi) = -1 */
    CHECK_REL(w[3], 0.54, EPSILON);
    xtract_free_window(window);
}

UTEST(window, hann)
{
    /* w[n] = 0.5 * (1 - cos(2*pi*n/N)) */
    xtract_window *window = xtract_init_window(4, XTRACT_HANN);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_NEAR(w[0], 0.0, EPSILON); /* cos(0) = 1 */
    CHECK_REL(w[1], 0.5, EPSILON);  /* cos(pi/2) = 0 */
    CHECK_REL(w[2], 1.0, EPSILON);  /* cos(pi) = -1 */
    CHECK_REL(w[3], 0.5, EPSILON);
    xtract_free_window(window);
}

UTEST(window, bartlett)
{
    /* w[n] = 2/N * (N/2 - |n - N/2|) = 0.5 * (2 - |n - 2|) */
    xtract_window *window = xtract_init_window(4, XTRACT_BARTLETT);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_NEAR(w[0], 0.0, EPSILON);
    CHECK_REL(w[1], 0.5, EPSILON);
    CHECK_REL(w[2], 1.0, EPSILON);
    CHECK_REL(w[3], 0.5, EPSILON);
    xtract_free_window(window);
}

UTEST(window, triangular)
{
    /* w[n] = 2/(N+1) * ((N+1)/2 - |n - N/2|) = 0.4 * (2.5 - |n - 2|); the
     * first value is 0.2 where the Bartlett window has 0 */
    xtract_window *window = xtract_init_window(4, XTRACT_TRIANGULAR);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_REL(w[0], 0.2, EPSILON);
    CHECK_REL(w[1], 0.6, EPSILON);
    CHECK_REL(w[2], 1.0, EPSILON);
    CHECK_REL(w[3], 0.6, EPSILON);
    xtract_free_window(window);
}

UTEST(window, bartlett_hann)
{
    /* w[n] = 0.62 - 0.48*|n/N - 0.5| - 0.38*cos(2*pi*n/N) */
    xtract_window *window = xtract_init_window(4, XTRACT_BARTLETT_HANN);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_NEAR(w[0], 0.0, EPSILON); /* 0.62 - 0.24 - 0.38 */
    CHECK_REL(w[1], 0.5, EPSILON);  /* 0.62 - 0.12 - 0 */
    CHECK_REL(w[2], 1.0, EPSILON);  /* 0.62 - 0 + 0.38 */
    CHECK_REL(w[3], 0.5, EPSILON);
    xtract_free_window(window);
}

UTEST(window, blackman)
{
    /* w[n] = 0.42 - 0.5*cos(2*pi*n/N) + 0.08*cos(4*pi*n/N) */
    xtract_window *window = xtract_init_window(4, XTRACT_BLACKMAN);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_NEAR(w[0], 0.0, EPSILON); /* 0.42 - 0.5 + 0.08 */
    CHECK_REL(w[1], 0.34, EPSILON); /* 0.42 - 0 - 0.08 */
    CHECK_REL(w[2], 1.0, EPSILON);  /* 0.42 + 0.5 + 0.08 */
    CHECK_REL(w[3], 0.34, EPSILON);
    xtract_free_window(window);
}

UTEST(window, blackman_harris_92)
{
    /* w[n] = 0.35875 - 0.48829*cos(2*pi*n/N) + 0.14128*cos(4*pi*n/N)
     *        - 0.01168*cos(6*pi*n/N) */
    xtract_window *window = xtract_init_window(4, XTRACT_BLACKMAN_HARRIS_92);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    /* 0.35875 - 0.48829 + 0.14128 - 0.01168 = 0.00006 */
    CHECK_NEAR(w[0], 0.00006, EPSILON);
    /* cos(pi/2)=0, cos(pi)=-1, cos(3pi/2)=0: 0.35875 - 0.14128 = 0.21747 */
    CHECK_REL(w[1], 0.21747, EPSILON);
    /* cos(pi)=-1, cos(2pi)=1, cos(3pi)=-1: all terms add to 1.0 */
    CHECK_REL(w[2], 1.0, EPSILON);
    CHECK_REL(w[3], 0.21747, EPSILON);
    xtract_free_window(window);
}

UTEST(window, blackman_harris_67)
{
    /* w[n] = 0.42323 - 0.49755*cos(2*pi*n/N) + 0.07922*cos(4*pi*n/N) */
    xtract_window *window = xtract_init_window(4, XTRACT_BLACKMAN_HARRIS_67);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_REL(w[0], 0.0049, EPSILON);  /* 0.42323 - 0.49755 + 0.07922 */
    CHECK_REL(w[1], 0.34401, EPSILON); /* 0.42323 - 0 - 0.07922 */
    CHECK_REL(w[2], 1.0, EPSILON);     /* 0.42323 + 0.49755 + 0.07922 */
    CHECK_REL(w[3], 0.34401, EPSILON);
    xtract_free_window(window);
}

UTEST(window, blackman_harris_61)
{
    /* w[n] = 0.44959 - 0.49364*cos(2*pi*n/N) + 0.05677*cos(4*pi*n/N) */
    xtract_window *window = xtract_init_window(4, XTRACT_BLACKMAN_HARRIS_61);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_REL(w[0], 0.01272, EPSILON); /* 0.44959 - 0.49364 + 0.05677 */
    CHECK_REL(w[1], 0.39282, EPSILON); /* 0.44959 - 0 - 0.05677 */
    CHECK_REL(w[2], 1.0, EPSILON);     /* 0.44959 + 0.49364 + 0.05677 */
    CHECK_REL(w[3], 0.39282, EPSILON);
    xtract_free_window(window);
}

UTEST(window, the_highest_sidelobe_of_each_blackman_harris_window_of_256_values)
{
    enum
    {
        N = 256,
        PADDED = 64 * N,
        TYPES = 3
    };
    static const int types[TYPES] = {XTRACT_BLACKMAN_HARRIS_92, XTRACT_BLACKMAN_HARRIS_67, XTRACT_BLACKMAN_HARRIS_61};
    static const double decibels_below_the_main_lobe[TYPES] = {92.0, 70.8, 62.0};
    static double padded[PADDED], spectrum[PADDED];
    xtract_context *ctx = xtract_context_new(PADDED);
    int t;

    ASSERT_TRUE(ctx != NULL);
    for (t = 0; t < TYPES; t++)
    {
        xtract_window *window = xtract_init_window(N, types[t]);
        double highest = 0.0;
        int k;

        ASSERT_TRUE(window != NULL);
        memset(padded, 0, sizeof(padded));
        memcpy(padded, xtract_window_values(window), N * sizeof(double));
        ASSERT_EQ(xtract_spectrum(ctx, padded, PADDED, NULL, spectrum), XTRACT_SUCCESS);
        for (k = 0; k < PADDED / 2; k++)
            spectrum[k] = hypot(spectrum[k], spectrum[PADDED / 2 + k]);
        for (k = 1; spectrum[k] < spectrum[k - 1]; k++)
            ;
        for (; k < PADDED / 2; k++)
            if (spectrum[k] > highest)
                highest = spectrum[k];
        CHECK_NEAR(20.0 * log10(spectrum[0] / highest), decibels_below_the_main_lobe[t], 0.1);
        xtract_free_window(window);
    }
    xtract_context_delete(ctx);
}

UTEST(window, kaiser)
{
    /* w[n] = I0(alpha * sqrt(1 - (2n/N - 1)^2)) / I0(alpha), alpha = 3*pi.
     * At the centre the argument of the outer I0 equals alpha, so w[2] = 1.0.
     * At the first value 2n/N - 1 = -1, so the sqrt is 0 and I0(0) = 1, giving
     * w[0] = 1 / I0(alpha): a small positive value. The window rises
     * monotonically to the centre. */
    xtract_window *window = xtract_init_window(4, XTRACT_KAISER);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_REL(w[2], 1.0, EPSILON);
    CHECK_REL(w[1], w[3], EPSILON);
    ASSERT_TRUE(w[0] > 0.0);
    ASSERT_TRUE(w[0] < 0.01); /* 1 / I0(3*pi) is tiny */
    ASSERT_GT(w[1], w[0]);    /* rises to centre */
    ASSERT_GT(w[2], w[1]);
    xtract_free_window(window);
}

UTEST(window, kaiser_values_are_ratios_of_bessel_i0)
{
    /* I0(3 pi) = 1633.0905220588254 and I0(3 pi sqrt(3) / 2) / I0(3 pi) =
     * 0.30470320894584039, from the power series in 50-digit arithmetic */
    xtract_window *window = xtract_init_window(4, XTRACT_KAISER);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_REL(w[0], 1.0 / 1633.0905220588254, 1e-14);
    CHECK_REL(w[1], 0.30470320894584039, 1e-14);
    xtract_free_window(window);
}

UTEST(window, every_window_is_one_period_that_reads_the_same_either_way_from_its_centre)
{
    enum
    {
        N = 16
    };
    int type;

    for (type = XTRACT_GAUSS; type <= XTRACT_BLACKMAN_HARRIS_61; type++)
    {
        xtract_window *window = xtract_init_window(N, type);
        const double *w;
        int n;

        ASSERT_TRUE(window != NULL);
        w = xtract_window_values(window);
        CHECK_REL(w[N / 2], 1.0, EPSILON);
        for (n = 1; n < N / 2; n++)
        {
            CHECK_REL(w[N - n], w[n], EPSILON);
            ASSERT_GT(w[n], w[n - 1]);
        }
        xtract_free_window(window);
    }
}

UTEST(window, a_tone_on_a_bin_under_the_hann_window_has_three_coefficients)
{
    enum
    {
        N = 64,
        BIN = 5
    };
    double data[N], windowed[N], spectrum[N];
    xtract_window *window = xtract_init_window(N, XTRACT_HANN);
    xtract_context *ctx = xtract_context_new(N);
    int n, k;

    ASSERT_TRUE(window != NULL && ctx != NULL);
    for (n = 0; n < N; n++)
        data[n] = cos(2.0 * M_PI * BIN * n / N + 0.3);
    ASSERT_EQ(xtract_windowed(NULL, data, N, window, windowed), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_spectrum(ctx, windowed, N, NULL, spectrum), XTRACT_SUCCESS);
    for (k = 1; k < N / 2; k++)
    {
        const double magnitude = hypot(spectrum[k], spectrum[N / 2 + k]);

        if (k == BIN)
            CHECK_REL(magnitude, 0.25, EPSILON);
        else if (k == BIN - 1 || k == BIN + 1)
            CHECK_REL(magnitude, 0.125, EPSILON);
        else
            CHECK_NEAR(magnitude, 0.0, EPSILON);
    }
    xtract_context_delete(ctx);
    xtract_free_window(window);
}

UTEST(window, init_window_rejects_a_type_outside_the_enumeration)
{
    ASSERT_TRUE(xtract_init_window(4, XTRACT_GAUSS - 1) == NULL);
    ASSERT_TRUE(xtract_init_window(4, XTRACT_BLACKMAN_HARRIS_61 + 1) == NULL);
}

UTEST(window, init_window_rejects_a_size_below_2_for_every_type)
{
    int type;

    for (type = XTRACT_GAUSS; type <= XTRACT_BLACKMAN_HARRIS_61; type++)
    {
        ASSERT_TRUE(xtract_init_window(1, type) == NULL);
        ASSERT_TRUE(xtract_init_window(0, type) == NULL);
        ASSERT_TRUE(xtract_init_window(-5, type) == NULL);
    }
}

UTEST(window, init_window_gives_finite_values_at_a_size_of_2_for_every_type)
{
    int type;

    for (type = XTRACT_GAUSS; type <= XTRACT_BLACKMAN_HARRIS_61; type++)
    {
        xtract_window *window = xtract_init_window(2, type);

        const double *w;

        ASSERT_TRUE(window != NULL);

        w = xtract_window_values(window);
        ASSERT_TRUE(isfinite(w[0]) && isfinite(w[1]));
        xtract_free_window(window);
    }
}

UTEST(window, free_window_accepts_null)
{
    xtract_free_window(NULL);
}

UTEST(window, windowed_applies_element_wise)
{
    /* result[n] = data[n] * window[n] */
    const double data[] = {1.0, 2.0, 3.0, 4.0};
    xtract_window *window = xtract_init_window(4, XTRACT_HANN);
    const double *w;
    double result[4] = {0};
    int n, rv;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    rv = xtract_windowed(NULL, data, 4, window, result);
    ASSERT_EQ(rv, XTRACT_SUCCESS);
    for (n = 0; n < 4; n++)
        ASSERT_EQ(result[n], data[n] * w[n]);
    xtract_free_window(window);
}

UTEST(window, a_window_has_the_length_it_was_made_for)
{
    xtract_window *window = xtract_init_window(7, XTRACT_BLACKMAN);

    ASSERT_TRUE(window != NULL);
    ASSERT_EQ(xtract_window_length(window), 7);
    xtract_free_window(window);
}

UTEST(window, windowed_refuses_a_frame_of_another_length_than_its_window)
{
    const double data[] = {1.0, 2.0, 3.0, 4.0, 5.0};
    xtract_window *window = xtract_init_window(4, XTRACT_HANN);
    double result[5] = {0};

    ASSERT_TRUE(window != NULL);
    ASSERT_EQ(xtract_windowed(NULL, data, 1, window, result), XTRACT_BAD_STATE);
    ASSERT_EQ(xtract_windowed(NULL, data, 3, window, result), XTRACT_BAD_STATE);
    ASSERT_EQ(xtract_windowed(NULL, data, 5, window, result), XTRACT_BAD_STATE);
    ASSERT_EQ(result[0], 0.0);
    ASSERT_EQ(xtract_windowed(NULL, data, 4, NULL, result), XTRACT_ARGUMENT_ERROR);
    xtract_free_window(window);
}
