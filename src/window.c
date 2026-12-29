/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2007 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <float.h>
#include <math.h>

#ifndef M_PI
#define M_PI 3.14159265358979323846264338327
#endif

#include "xtract_window_private.h"

void gauss(double *window, const ptrdiff_t N, const double sd)
{
    ptrdiff_t n;
    double num,
        den,
        exponent;

    for (n = 0; n < N; n++)
    {
        num = n - N / 2.0;
        den = sd * N / 2.0;

        exponent = -0.5 * pow(num / den, 2);

        window[n] = exp(exponent);
    }
}

void hamming(double *window, const ptrdiff_t N)
{
    ptrdiff_t n;

    for (n = 0; n < N; n++)
        window[n] = 0.54 - 0.46 * cos(2.0 * M_PI * (double)n / N);
}

void hann(double *window, const ptrdiff_t N)
{
    ptrdiff_t n;

    for (n = 0; n < N; n++)
        window[n] = 0.5 * (1.0 - cos(2.0 * M_PI * (double)n / N));
}

void bartlett(double *window, const ptrdiff_t N)
{
    ptrdiff_t n;

    for (n = 0; n < N; n++)
        window[n] = 2.0 / N * (N / 2.0 - fabs(n - N / 2.0));
}

void triangular(double *window, const ptrdiff_t N)
{
    ptrdiff_t n;
    const double base = N + 1;

    for (n = 0; n < N; n++)
        window[n] = 2.0 / base * (base / 2.0 - fabs(n - N / 2.0));
}

void bartlett_hann(double *window, const ptrdiff_t N)
{
    ptrdiff_t n;

    for (n = 0; n < N; n++)
        window[n] = 0.62 - 0.48 * fabs((double)n / N - 0.5) - 0.38 * cos(2.0 * M_PI * (double)n / N);
}

static void three_cosine_terms(double *window, const ptrdiff_t N, const double a0, const double a1, const double a2)
{
    ptrdiff_t n;
    double term1, term2;

    for (n = 0; n < N; n++)
    {
        term1 = a1 * cos(2.0 * M_PI * (double)n / N);
        term2 = a2 * cos(4.0 * M_PI * (double)n / N);

        window[n] = a0 - term1 + term2;
    }
}

void blackman(double *window, const ptrdiff_t N)
{
    three_cosine_terms(window, N, 0.42, 0.5, 0.08);
}

void blackman_harris_67(double *window, const ptrdiff_t N)
{
    three_cosine_terms(window, N, 0.42323, 0.49755, 0.07922);
}

void blackman_harris_61(double *window, const ptrdiff_t N)
{
    three_cosine_terms(window, N, 0.44959, 0.49364, 0.05677);
}

/* The modified Bessel function of the first kind and order 0, from its power
 * series: the sum over k of ((x / 2)^k / k!)^2 */
static double bessel_i0(const double x)
{
    const double quarter_square = x * x / 4.0;
    double term = 1.0;
    double sum = 1.0;
    int k;

    for (k = 1; term > DBL_EPSILON * sum; k++)
    {
        term *= quarter_square / ((double)k * k);
        sum += term;
    }

    return sum;
}

void kaiser(double *window, const ptrdiff_t N, const double alpha)
{
    ptrdiff_t n;
    double num;

    for (n = 0; n < N; n++)
    {
        num = bessel_i0(alpha * sqrt(1.0 - pow((2.0 * n / N - 1), 2)));
        window[n] = num / bessel_i0(alpha);
    }
}

void blackman_harris_92(double *window, const ptrdiff_t N)
{
    ptrdiff_t n;
    const double a0 = 0.35875,
                 a1 = 0.48829,
                 a2 = 0.14128,
                 a3 = 0.01168;
    double term1, term2, term3;

    for (n = 0; n < N; n++)
    {
        term1 = a1 * cos(2.0 * M_PI * n / N);
        term2 = a2 * cos(4.0 * M_PI * n / N);
        term3 = a3 * cos(6.0 * M_PI * n / N);

        window[n] = a0 - term1 + term2 - term3;
    }
}
