/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include "xtract/libxtract.h"
#include "xtract/xtract_helper.h"

#include "xttest_approx.h"

#include <math.h>

/*
 * Unit tests for the LibXtract windowing subsystem: xtract_init_window (and the
 * window-generation functions it dispatches to), xtract_free_window, and
 * xtract_windowed.
 *
 * Each window type is checked at N = 5, so M = N - 1 = 4 and the window has an
 * exact centre at index 2. Expected values are derived directly from the window
 * formulae (window.c). Symmetric windows satisfy w[0] == w[4] and w[1] == w[3],
 * and all of the windows defined here reach 1.0 at the centre.
 */

static const double EPSILON = 1e-10;

UTEST(window, gauss)
{
    /* w[n] = exp(-0.5 * ((n - M/2) / (sd * M/2))^2), sd = 0.4, M = 4
     * so the denominator is sd * M/2 = 0.8 and w[2] = exp(0) = 1.0 */
    xtract_window *window = xtract_init_window(5, XTRACT_GAUSS);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_REL(w[0], exp(-3.125), EPSILON);   /* (-2/0.8)^2 = 6.25 */
    CHECK_REL(w[1], exp(-0.78125), EPSILON); /* (-1/0.8)^2 = 1.5625 */
    CHECK_REL(w[2], 1.0, EPSILON);
    CHECK_REL(w[3], w[1], EPSILON); /* symmetric */
    CHECK_REL(w[4], w[0], EPSILON);
    xtract_free_window(window);
}

UTEST(window, hamming)
{
    /* w[n] = 0.54 - 0.46 * cos(2*pi*n/M) */
    xtract_window *window = xtract_init_window(5, XTRACT_HAMMING);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_REL(w[0], 0.08, EPSILON); /* 0.54 - 0.46 */
    CHECK_REL(w[1], 0.54, EPSILON); /* cos(pi/2) = 0 */
    CHECK_REL(w[2], 1.0, EPSILON);  /* cos(pi) = -1 */
    CHECK_REL(w[3], 0.54, EPSILON);
    CHECK_REL(w[4], 0.08, EPSILON);
    xtract_free_window(window);
}

UTEST(window, hann)
{
    /* w[n] = 0.5 * (1 - cos(2*pi*n/M)) */
    xtract_window *window = xtract_init_window(5, XTRACT_HANN);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_NEAR(w[0], 0.0, EPSILON); /* cos(0) = 1 */
    CHECK_REL(w[1], 0.5, EPSILON);  /* cos(pi/2) = 0 */
    CHECK_REL(w[2], 1.0, EPSILON);  /* cos(pi) = -1 */
    CHECK_REL(w[3], 0.5, EPSILON);
    CHECK_NEAR(w[4], 0.0, EPSILON);
    xtract_free_window(window);
}

UTEST(window, bartlett)
{
    /* w[n] = 2/M * (M/2 - |n - M/2|) = 0.5 * (2 - |n - 2|) */
    xtract_window *window = xtract_init_window(5, XTRACT_BARTLETT);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_NEAR(w[0], 0.0, EPSILON);
    CHECK_REL(w[1], 0.5, EPSILON);
    CHECK_REL(w[2], 1.0, EPSILON);
    CHECK_REL(w[3], 0.5, EPSILON);
    CHECK_NEAR(w[4], 0.0, EPSILON);
    xtract_free_window(window);
}

UTEST(window, triangular)
{
    /* w[n] = 2/N * (N/2 - |n - M/2|) = 0.4 * (2.5 - |n - 2|); note the
     * endpoints are non-zero (0.2), which distinguishes it from Bartlett */
    xtract_window *window = xtract_init_window(5, XTRACT_TRIANGULAR);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_REL(w[0], 0.2, EPSILON);
    CHECK_REL(w[1], 0.6, EPSILON);
    CHECK_REL(w[2], 1.0, EPSILON);
    CHECK_REL(w[3], 0.6, EPSILON);
    CHECK_REL(w[4], 0.2, EPSILON);
    xtract_free_window(window);
}

UTEST(window, bartlett_hann)
{
    /* w[n] = 0.62 - 0.48*|n/M - 0.5| - 0.38*cos(2*pi*n/M) */
    xtract_window *window = xtract_init_window(5, XTRACT_BARTLETT_HANN);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_NEAR(w[0], 0.0, EPSILON); /* 0.62 - 0.24 - 0.38 */
    CHECK_REL(w[1], 0.5, EPSILON);  /* 0.62 - 0.12 - 0 */
    CHECK_REL(w[2], 1.0, EPSILON);  /* 0.62 - 0 + 0.38 */
    CHECK_REL(w[3], 0.5, EPSILON);
    CHECK_NEAR(w[4], 0.0, EPSILON);
    xtract_free_window(window);
}

UTEST(window, blackman)
{
    /* w[n] = 0.42 - 0.5*cos(2*pi*n/M) + 0.08*cos(4*pi*n/M) */
    xtract_window *window = xtract_init_window(5, XTRACT_BLACKMAN);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_NEAR(w[0], 0.0, EPSILON); /* 0.42 - 0.5 + 0.08 */
    CHECK_REL(w[1], 0.34, EPSILON); /* 0.42 - 0 - 0.08 */
    CHECK_REL(w[2], 1.0, EPSILON);  /* 0.42 + 0.5 + 0.08 */
    CHECK_REL(w[3], 0.34, EPSILON);
    CHECK_NEAR(w[4], 0.0, EPSILON);
    xtract_free_window(window);
}

UTEST(window, blackman_harris)
{
    /* w[n] = 0.35875 - 0.48829*cos(2*pi*n/M) + 0.14128*cos(4*pi*n/M)
     *        - 0.01168*cos(6*pi*n/M) */
    xtract_window *window = xtract_init_window(5, XTRACT_BLACKMAN_HARRIS);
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
    CHECK_NEAR(w[4], 0.00006, EPSILON);
    xtract_free_window(window);
}

UTEST(window, kaiser)
{
    /* w[n] = I0(alpha * sqrt(1 - (2n/M - 1)^2)) / I0(alpha), alpha = 3*pi.
     * At the centre the argument of the outer I0 equals alpha, so w[2] = 1.0.
     * At the endpoints 2n/M - 1 = +/-1, so the sqrt is 0 and I0(0) = 1, giving
     * w[0] = w[4] = 1 / I0(alpha): a small positive value. The window is
     * symmetric and rises monotonically to the centre. */
    xtract_window *window = xtract_init_window(5, XTRACT_KAISER);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_REL(w[2], 1.0, EPSILON);
    CHECK_REL(w[0], w[4], EPSILON); /* symmetric endpoints */
    CHECK_REL(w[1], w[3], EPSILON); /* symmetric */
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
    xtract_window *window = xtract_init_window(5, XTRACT_KAISER);
    const double *w;

    ASSERT_TRUE(window != NULL);
    w = xtract_window_values(window);
    CHECK_REL(w[0], 1.0 / 1633.0905220588254, 1e-14);
    CHECK_REL(w[1], 0.30470320894584039, 1e-14);
    xtract_free_window(window);
}

UTEST(window, init_window_rejects_a_type_outside_the_enumeration)
{
    ASSERT_TRUE(xtract_init_window(5, XTRACT_GAUSS - 1) == NULL);
    ASSERT_TRUE(xtract_init_window(5, XTRACT_BLACKMAN_HARRIS + 1) == NULL);
}

UTEST(window, init_window_rejects_a_size_below_2_for_every_type)
{
    int type;

    for (type = XTRACT_GAUSS; type <= XTRACT_BLACKMAN_HARRIS; type++)
    {
        ASSERT_TRUE(xtract_init_window(1, type) == NULL);
        ASSERT_TRUE(xtract_init_window(0, type) == NULL);
        ASSERT_TRUE(xtract_init_window(-5, type) == NULL);
    }
}

UTEST(window, init_window_gives_finite_values_at_a_size_of_2_for_every_type)
{
    int type;

    for (type = XTRACT_GAUSS; type <= XTRACT_BLACKMAN_HARRIS; type++)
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
