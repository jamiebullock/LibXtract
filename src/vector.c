/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2006 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

/* xtract_vector.c: defines functions that extract a feature as a single value from an input vector */

#include <float.h>
#include <math.h>
#include <string.h>
#include <stdlib.h>

#include "xtract/libxtract.h"
#include "xtract_context_private.h"
#include "xtract_cqt_private.h"
#include "xtract_dct_private.h"
#include "xtract_filterbank_private.h"
#include "xtract_macros_private.h"
#include "xtract_mean_private.h"
#include "xtract_segments_private.h"
#include "xtract_sort_private.h"
#include "xtract_window_private.h"

/* rdft leaves DC in fft[0], the Nyquist bin in fft[1] and bin n in the pair
 * from fft[2 * n], with the imaginary part as sum a[j] sin(2 pi j n / N): the
 * conjugate of the transform whose phases xtract_spectrum() gives */
static void transform_bin(const double *fft, const ptrdiff_t n, double *real, double *imag)
{
    *real = fft[n * 2];
    *imag = n == 0 ? 0.0 : -fft[n * 2 + 1];
}

/* The part of a - b that the double nearest it, difference, does not hold:
 * 0 when the subtraction is exact */
static double lost_by_difference(const double a, const double b, const double difference)
{
    const double part = difference - a;

    return (a - (difference - part)) - (b + part);
}

int xtract_spectrum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double scale;
    double real, imag;
    double mean, rest;
    int centred = 1;
    ptrdiff_t n;
    const ptrdiff_t M = N >> 1;
    double *fft;

    if (argv != NULL || N < 2 || !xtract_is_poweroftwo(N))
        return XTRACT_ARGUMENT_ERROR;
    scale = 1.0 / (double)N;

    fft = xtract_scratch_take(ctx, N, (size_t)N);
    if (fft == NULL)
        return XTRACT_BAD_STATE;

    /* The mean of the data is in bin 0 alone. Where taking it off every
     * element is exact, the transform is taken of those differences, and each
     * other bin rounds at their size. An element that would lose digits to
     * the subtraction leaves the transform to the data as they are */
    xtract_mean_in_two_parts(data, N, &mean, &rest);
    for (n = 0; n < N; n++)
    {
        fft[n] = data[n] - mean;
        if (lost_by_difference(data[n], mean, fft[n]) != 0.0)
            centred = 0;
    }
    if (!centred)
        memcpy(fft, data, N * sizeof(double));
    xtract_transform(ctx, N, 1, fft);

    for (n = 0; n < M; ++n)
    {
        transform_bin(fft, n, &real, &imag);
        result[n] = real * scale;
        result[M + n] = imag * scale;
    }
    if (centred)
        result[0] = mean + result[0];

    xtract_scratch_return(ctx, fft, (size_t)N);

    return XTRACT_SUCCESS;
}

/* The checks the features that take a complex spectrum share: N/2
 * bins of real parts then imaginary parts, and a bin spacing when the
 * spectrum has frequencies in its second half */
static int complex_spectrum_is_valid(const ptrdiff_t N, const void *argv, const int needs_spacing)
{
    double q;

    if (N < 2 || (N & 1))
        return 0;
    if (!needs_spacing)
        return 1;
    if (argv == NULL)
        return 0;
    q = *(const double *)argv;

    return isfinite(q) && q > 0.0;
}

int xtract_spectrum_with_nyquist(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t M = N >> 1;

    if (argv == NULL || !complex_spectrum_is_valid(N, NULL, 0))
        return XTRACT_ARGUMENT_ERROR;

    memcpy(result, data, (size_t)M * sizeof(double));
    result[M] = *(const double *)argv;
    memcpy(result + M + 1, data + M, (size_t)M * sizeof(double));
    result[N + 1] = 0.0;

    return XTRACT_SUCCESS;
}

int xtract_magnitude_spectrum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t M = N >> 1;
    double q;
    ptrdiff_t n;

    if (!complex_spectrum_is_valid(N, argv, 1))
        return XTRACT_ARGUMENT_ERROR;
    q = *(const double *)argv;

    for (n = 0; n < M; n++)
    {
        result[n] = sqrt(XTRACT_SQ(data[n]) + XTRACT_SQ(data[M + n]));
        result[M + n] = n * q;
    }

    return XTRACT_SUCCESS;
}

int xtract_power_spectrum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t M = N >> 1;
    double q;
    ptrdiff_t n;

    if (!complex_spectrum_is_valid(N, argv, 1))
        return XTRACT_ARGUMENT_ERROR;
    q = *(const double *)argv;

    for (n = 0; n < M; n++)
    {
        result[n] = XTRACT_SQ(data[n]) + XTRACT_SQ(data[M + n]);
        result[M + n] = n * q;
    }

    return XTRACT_SUCCESS;
}

int xtract_log_spectrum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    /* DBL_EPSILON is the step from 1 to the next double, so a magnitude
     * below it is lost beside a magnitude of 1. Its square is the power
     * that gives 0, and a power of 1 gives 1. */
    const double lowest = DBL_EPSILON * DBL_EPSILON;
    const double span = -log(lowest);
    const ptrdiff_t M = N >> 1;
    double q, power;
    ptrdiff_t n;

    if (!complex_spectrum_is_valid(N, argv, 1))
        return XTRACT_ARGUMENT_ERROR;
    q = *(const double *)argv;

    for (n = 0; n < M; n++)
    {
        power = XTRACT_SQ(data[n]) + XTRACT_SQ(data[M + n]);
        result[n] = power > lowest ? 1.0 + log(power) / span : 0.0;
        result[M + n] = n * q;
    }

    return XTRACT_SUCCESS;
}

int xtract_phase_spectrum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t M = N >> 1;
    double q;
    ptrdiff_t n;

    if (!complex_spectrum_is_valid(N, argv, 1))
        return XTRACT_ARGUMENT_ERROR;
    q = *(const double *)argv;

    for (n = 0; n < M; n++)
    {
        const double real = data[n];
        const double imag = data[M + n];

        /* atan2() gives pi or -pi for a real part of -0.0 with an imaginary part of 0 */
        result[n] = real == 0.0 && imag == 0.0 ? 0.0 : atan2(imag, real);
        result[M + n] = n * q;
    }

    return XTRACT_SUCCESS;
}

int xtract_log(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double lambda;
    ptrdiff_t n;

    if (N < 1 || argv == NULL)
        return XTRACT_ARGUMENT_ERROR;
    lambda = *(const double *)argv;
    if (!(isfinite(lambda) && lambda > 0.0))
        return XTRACT_ARGUMENT_ERROR;
    for (n = 0; n < N; n++)
    {
        if (!(data[n] >= 0.0))
            return XTRACT_ARGUMENT_ERROR;
    }

    for (n = 0; n < N; n++)
    {
        const double product = lambda * data[n];

        /* Where the product overflows, the 1 is below the precision of the
         * result */
        result[n] = isfinite(product) ? log1p(product) : log(lambda) + log(data[n]);
    }

    return XTRACT_SUCCESS;
}

/* The window and one segment of L doubles each, and the two parts of the L / 2
 * bins of a segment */
#define WELCH_SCRATCH_SEGMENTS 3

int xtract_welch_spectrum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double *work, *window, *segment, *real, *imaginary;
    double sample_rate, scale, window_squares = 0.0;
    ptrdiff_t L, bins, start, n, k, segments = 0;
    int exponent;

    if (argv == NULL)
        return XTRACT_ARGUMENT_ERROR;

    sample_rate = ((const double *)argv)[1];
    if (!xtract_whole_length(((const double *)argv)[0], &L) || L < 2 || !xtract_is_poweroftwo(L) || N < L ||
        !isfinite(sample_rate) || sample_rate <= 0.0)
        return XTRACT_ARGUMENT_ERROR;

    bins = L >> 1;

    work = xtract_scratch_take(ctx, N, WELCH_SCRATCH_SEGMENTS * (size_t)L);
    if (work == NULL)
        return XTRACT_BAD_STATE;
    window = work;
    segment = window + L;
    real = segment + L;
    imaginary = real + bins;

    hann(window, L);
    for (n = 0; n < L; n++)
        window_squares += XTRACT_SQ(window[n]);

    /* The series is taken at the power of two that brings the largest of the
     * elements its segments read into [0.5, 1), which is exact and keeps
     * every square and sum of its transforms in the range of a double. The
     * densities of the series are those of the series at that scale over the
     * square of the scale, a power of two again */
    scale = xtract_segments_scale(data, xtract_segments_read(N, L));
    (void)frexp(scale, &exponent);

    memset(result, 0, (size_t)bins * sizeof(double));
    for (start = 0; start + L <= N; start += bins)
    {
        xtract_segment_bins(ctx, data + start, scale, window, L, segment, real, imaginary);
        for (k = 0; k < bins; k++)
            result[k] += XTRACT_SQ(real[k]) + XTRACT_SQ(imaginary[k]);
        segments++;
    }

    /* k / L is exact, L being a power of two, so a frequency is rounded
     * once, which a sample rate over L below the smallest double needs */
    for (k = 0; k < bins; k++)
    {
        result[k] = ldexp(result[k] / (segments * window_squares), 2 * (1 - exponent));
        result[bins + k] = (double)k / L * sample_rate;
    }
    xtract_scratch_return(ctx, work, WELCH_SCRATCH_SEGMENTS * (size_t)L);

    return XTRACT_SUCCESS;
}

int xtract_autocorrelation_fft(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double *rfft;
    double nyquist;
    size_t taken;
    ptrdiff_t n;
    ptrdiff_t M;

    if (N < 2 || !xtract_is_poweroftwo(N))
        return XTRACT_ARGUMENT_ERROR;

    /* The transform has 2N values. The cosine transform that follows it has
     * N + 1 and work of N / 2 + 1, one more in all at N = 2 */
    taken = 2 * (size_t)N + 1;
    rfft = xtract_scratch_take(ctx, N, taken);
    if (rfft == NULL)
        return XTRACT_BAD_STATE;

    /* Zero pad the input vector */
    M = 2 * N;
    memcpy(rfft, data, N * sizeof(double));
    memset(rfft + N, 0, N * sizeof(double));

    xtract_transform(ctx, M, 1, rfft);

    /* The squared magnitudes are real and even, so the inverse transform of
     * the M of them is the cosine transform of bins 0 to N with the two end
     * bins at half weight, scaled as the inverse rdft() is */
    nyquist = 0.5 * XTRACT_SQ(rfft[1]);
    rfft[0] = 0.5 * XTRACT_SQ(rfft[0]);
    for (n = 1; n < N; n++)
        rfft[n] = XTRACT_SQ(rfft[2 * n]) + XTRACT_SQ(rfft[2 * n + 1]);
    rfft[N] = nyquist;

    xtract_cosine_transform(ctx, N, rfft, rfft + N + 1);

    /* rdft is unnormalised: a forward/inverse round trip scales by M / 2 = N,
     * and the conventional autocorrelation scaling contributes a further 1 / N,
     * giving a total divisor of N * N. This matches xtract_autocorrelation. */
    for (n = 0; n < N; n++)
        result[n] = rfft[n] / ((double)N * N);

    xtract_scratch_return(ctx, rfft, taken);

    return XTRACT_SUCCESS;
}

/* The sum each filter passes of data, which has an element for each bin the
 * filterbank has a gain for. */
static void filterbank_energies(const double *data, const xtract_filterbank *f, double *result)
{
    const ptrdiff_t bins = xtract_filterbank_bins(f);
    ptrdiff_t n, filter;

    for (filter = 0; filter < f->n_filters; filter++)
    {
        const double *gains = xtract_filter_gains(f, filter);

        result[filter] = 0.0;
        for (n = 0; n < bins; n++)
        {
            if (gains[n] != 0)
                result[filter] += data[n] * gains[n];
        }
    }
}

/* The log of the sum each filter passes of data, which has an element for
 * each bin the filterbank has a gain for. */
static int log_filterbank_energies(const double *data, const xtract_filterbank *f, double *result)
{
    double largest = 0.0, log_lowest;
    ptrdiff_t filter;

    filterbank_energies(data, f, result);
    for (filter = 0; filter < f->n_filters; filter++)
    {
        if (result[filter] > largest)
            largest = result[filter];
    }
    if (!(largest > 0.0))
    {
        for (filter = 0; filter < f->n_filters; filter++)
            result[filter] = 0.0;
        return XTRACT_NO_RESULT;
    }

    /* An energy below DBL_EPSILON of the largest is lost beside it. The
     * floor is kept as a log because DBL_EPSILON times a subnormal energy
     * rounds to 0 */
    log_lowest = log(largest) + log(DBL_EPSILON);
    for (filter = 0; filter < f->n_filters; filter++)
    {
        const double logarithm = result[filter] > 0.0 ? log(result[filter]) : log_lowest;

        result[filter] = logarithm > log_lowest ? logarithm : log_lowest;
    }

    return XTRACT_SUCCESS;
}

int xtract_filterbank_energies(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const xtract_filterbank *f = (const xtract_filterbank *)argv;

    if (N < 1 || f == NULL || !xtract_all_at_least_zero(data, N))
        return XTRACT_ARGUMENT_ERROR;
    if (N != xtract_filterbank_bins(f))
        return XTRACT_BAD_STATE;

    filterbank_energies(data, f, result);

    return XTRACT_SUCCESS;
}

int xtract_log_filterbank_energies(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const xtract_filterbank *f = (const xtract_filterbank *)argv;

    if (N < 1 || f == NULL || !xtract_all_at_least_zero(data, N))
        return XTRACT_ARGUMENT_ERROR;
    if (N != xtract_filterbank_bins(f))
        return XTRACT_BAD_STATE;

    return log_filterbank_energies(data, f, result);
}

int xtract_filterbank_cepstrum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const xtract_filterbank *f = (const xtract_filterbank *)argv;
    double *temp;
    int rv;

    if (N < 1 || f == NULL || !xtract_all_at_least_zero(data, N))
        return XTRACT_ARGUMENT_ERROR;
    if (N != xtract_filterbank_bins(f))
        return XTRACT_BAD_STATE;

    temp = xtract_scratch_take(ctx, N > f->n_filters ? N : f->n_filters, (size_t)f->n_filters);
    if (temp == NULL)
        return XTRACT_BAD_STATE;

    rv = log_filterbank_energies(data, f, temp);
    if (rv == XTRACT_SUCCESS)
        rv = xtract_dct(ctx, temp, f->n_filters, f->dct_table, result);
    else
        memset(result, 0, (size_t)f->n_filters * sizeof(double));
    xtract_scratch_return(ctx, temp, (size_t)f->n_filters);

    return rv;
}

/* The log of the determinant of a 2x2 covariance of count coefficients, as
 * the sum of the logs of the two variances and of 1 - rho^2, so that the
 * determinant, a fourth power of the coefficients, is never formed.
 * -INFINITY for a covariance of rank below 2, such as that of a single bin or
 * of coefficients on one line through 0 */
static double log_covariance_determinant(const double sxx, const double syy, const double sxy, const ptrdiff_t count)
{
    double rho, one_minus_rho_squared;

    if (!(sxx > 0.0 && syy > 0.0))
        return -INFINITY;
    rho = sxy / sqrt(sxx) / sqrt(syy);
    one_minus_rho_squared = (1.0 - rho) * (1.0 + rho);
    /* Each sum of count terms rounds by up to count DBL_EPSILON of itself,
     * so coefficients on one line can leave 1 - rho^2 a few times that above
     * 0 */
    if (!(one_minus_rho_squared > 4.0 * (count + 2) * DBL_EPSILON))
        return -INFINITY;

    return log(sxx) + log(syy) + log(one_minus_rho_squared);
}

static int filter_passes_a_bin(const xtract_filterbank *f, const ptrdiff_t filter, const ptrdiff_t M)
{
    const double *gains = xtract_filter_gains(f, filter);
    ptrdiff_t n;

    for (n = 0; n < M; n++)
    {
        if (gains[n] != 0.0)
            return 1;
    }

    return 0;
}

int xtract_filterbank_entropies(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    /* data is a complex spectrum as xtract_spectrum() gives it: the first
     * M = N/2 elements are the real parts of the bins, the next M their
     * imaginary parts. Each filter band's complex
     * coefficients are modelled as a zero-mean bivariate (real, imaginary)
     * Gaussian, and the band's coefficient is that distribution's differential
     * entropy
     *     H = ln(2*pi*e) + (1/2) ln(sigma_xx * sigma_yy - sigma_xy^2),
     * i.e. the Gaussian constant plus half the log-determinant of the 2x2
     * covariance (Rincon et al. 2013, "A Context-Aware Baby Monitor for the
     * Automatic Selective Archiving of the Language of Infants", Eq. 5; after
     * Camarena-Ibarrola & Chavez). */
    const xtract_filterbank *f = (const xtract_filterbank *)argv;
    const ptrdiff_t M = N >> 1;
    /* ln(2*pi*e) = ln(2*pi) + 1, avoiding the non-portable M_E. */
    const double gaussian_term = log(2.0 * M_PI) + 1.0;
    double largest = -INFINITY, lowest;
    ptrdiff_t n, filter;

    if (N < 2 || (N & 1) || f == NULL)
        return XTRACT_ARGUMENT_ERROR;
    if (N != f->N)
        return XTRACT_BAD_STATE;

    for (filter = 0; filter < f->n_filters; filter++)
    {
        const double *gains = xtract_filter_gains(f, filter);
        ptrdiff_t count = 0;
        double sxx = 0.0, syy = 0.0, sxy = 0.0;

        /* Accumulate the zero-mean second moments of the filter-weighted
         * complex coefficients. */
        for (n = 0; n < M; n++)
        {
            double weight = gains[n];
            double re, im;

            if (weight == 0.0)
                continue;

            re = data[n] * weight;
            im = data[M + n] * weight;
            sxx += XTRACT_SQ(re);
            syy += XTRACT_SQ(im);
            sxy += re * im;
            count++;
        }

        result[filter] = count == 0 ? 0.0 : log_covariance_determinant(sxx / count, syy / count, sxy / count, count);
        if (count > 0 && result[filter] > largest)
            largest = result[filter];
    }
    if (largest == -INFINITY)
    {
        memset(result, 0, (size_t)f->n_filters * sizeof(double));
        return XTRACT_NO_RESULT;
    }

    /* A determinant below DBL_EPSILON of the largest is lost beside it */
    lowest = largest + log(DBL_EPSILON);
    for (filter = 0; filter < f->n_filters; filter++)
    {
        if (filter_passes_a_bin(f, filter, M))
            result[filter] = gaussian_term + 0.5 * (result[filter] < lowest ? lowest : result[filter]);
    }

    return XTRACT_SUCCESS;
}

int xtract_spectral_subband_centroids(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const xtract_filterbank *f = (const xtract_filterbank *)argv;
    ptrdiff_t n, filter;
    ptrdiff_t empty = 0;
    const ptrdiff_t M = N >> 1;
    const double *amps = data;
    const double *freqs;

    if (N < 2 || (N & 1) || f == NULL || !xtract_all_at_least_zero(amps, M))
        return XTRACT_ARGUMENT_ERROR;
    if (N != f->N)
        return XTRACT_BAD_STATE;
    freqs = data + M;

    for (filter = 0; filter < f->n_filters; filter++)
    {
        const double *gains = xtract_filter_gains(f, filter);
        double FA = 0.0, A = 0.0;

        for (n = 0; n < M; n++)
        {
            double weighted_amp = amps[n] * gains[n];

            FA += freqs[n] * weighted_amp;
            A += weighted_amp;
        }
        if (A == 0.0)
        {
            result[filter] = XTRACT_EMPTY_FREQUENCY;
            empty++;
        }
        else
            result[filter] = FA / A;
    }

    return empty == f->n_filters ? XTRACT_NO_RESULT : XTRACT_SUCCESS;
}

int xtract_dct(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const xtract_dct_table *table = (const xtract_dct_table *)argv;
    ptrdiff_t n, m;

    if (N < 1)
        return XTRACT_ARGUMENT_ERROR;
    if (table != NULL && table->N != N)
        return XTRACT_BAD_STATE;

    for (n = 0; n < N; ++n)
    {
        double acc = 0.0;

        if (table != NULL)
        {
            const double *row = table->cosines + (size_t)n * (size_t)N;

            for (m = 0; m < N; ++m)
                acc += data[m] * row[m];
        }
        else
        {
            for (m = 0; m < N; ++m)
                acc += data[m] * xtract_dct_cosine(n, m, N);
        }
        result[n] = acc;
    }

    return XTRACT_SUCCESS;
}

int xtract_autocorrelation(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    /* Naive time domain implementation  */

    ptrdiff_t n = N, i;

    double corr;

    if (N < 1)
        return XTRACT_ARGUMENT_ERROR;

    while (n--)
    {
        corr = 0;
        for (i = 0; i < N - n; i++)
        {
            corr += data[i] * data[i + n];
        }
        result[n] = corr / N;
    }

    return XTRACT_SUCCESS;
}

int xtract_amdf(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n = N, i;

    double md, temp;

    if (N < 1)
        return XTRACT_ARGUMENT_ERROR;

    while (n--)
    {
        md = 0.0;
        for (i = 0; i < N - n; i++)
        {
            temp = data[i] - data[i + n];
            temp = (temp < 0 ? -temp : temp);
            md += temp;
        }
        result[n] = md / (double)N;
    }

    return XTRACT_SUCCESS;
}

int xtract_asdf(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n = N, i;

    double sd;

    if (N < 1)
        return XTRACT_ARGUMENT_ERROR;

    while (n--)
    {
        sd = 0.0;
        for (i = 0; i < N - n; i++)
        {
            /*sd = 1;*/
            sd += XTRACT_SQ(data[i] - data[i + n]);
        }
        result[n] = sd / (double)N;
    }

    return XTRACT_SUCCESS;
}

int xtract_bark_coefficients(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t *limits;
    ptrdiff_t n;
    int band;

    if (N < 1 || argv == NULL || !xtract_all_at_least_zero(data, N))
        return XTRACT_ARGUMENT_ERROR;

    limits = (const ptrdiff_t *)argv;

    if (limits[0] < 0)
        return XTRACT_ARGUMENT_ERROR;
    for (band = 1; band < XTRACT_BARK_BANDS; band++)
    {
        if (limits[band] < limits[band - 1])
            return XTRACT_ARGUMENT_ERROR;
    }

    for (band = 0; band < XTRACT_BARK_BANDS - 1; band++)
    {
        result[band] = 0.0;
        for (n = limits[band]; n < limits[band + 1] && n < N; n++)
            result[band] += data[n];
    }

    /* Last band: sum from limits[XTRACT_BARK_BANDS - 1] to N */
    result[band] = 0.0;
    for (n = limits[band]; n < N; n++)
        result[band] += data[n];

    return XTRACT_SUCCESS;
}

/* Where the parabola through three neighbouring coefficients has its
 * vertex, in elements from the middle one, which is the largest. The
 * halves keep the sums of coefficients near DBL_MAX in range. */
static double parabola_offset(const double below, const double middle, const double above)
{
    const double half_below = .5 * below, half_above = .5 * above;

    return .5 * (half_below - half_above) / (half_below - middle + half_above);
}

int xtract_peak_spectrum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double threshold, max, largest, y, y2, y3, q;
    ptrdiff_t n;
    int has_peak = 0;

    if (N < 1 || argv == NULL)
        return XTRACT_ARGUMENT_ERROR;

    q = ((double *)argv)[0];
    threshold = ((double *)argv)[1];
    if (!isfinite(q) || q <= 0.0 || !(threshold >= 0.0 && threshold <= 100.0))
        return XTRACT_ARGUMENT_ERROR;

    max = 0.0;

    /* Find max amplitude for threshold calculation */
    for (n = 1; n < N; n++)
    {
        if (data[n] > max)
            max = data[n];
    }

    threshold *= .01 * max;
    largest = data[0] > max ? data[0] : max;

    for (n = 0; n < N; n++)
    {
        if (n >= 1 && n + 1 < N && data[n] >= threshold && data[n] > data[n - 1] && data[n] > data[n + 1])
        {
            y = data[n - 1];
            y2 = data[n];
            y3 = data[n + 1];
            result[N + n] = q * (n + xtract_log_parabola_offset(y, y2, y3, largest));
            result[n] = y2 - .25 * (y - y3) * parabola_offset(y, y2, y3);
            has_peak = 1;
        }
        else
        {
            result[n] = 0.0;
            result[N + n] = XTRACT_EMPTY_FREQUENCY;
        }
    }

    return has_peak ? XTRACT_SUCCESS : XTRACT_NO_RESULT;
}

static void write_empty_elements(double *result, const ptrdiff_t M)
{
    ptrdiff_t n;

    for (n = 0; n < M; n++)
    {
        result[n] = 0.0;
        result[M + n] = XTRACT_EMPTY_FREQUENCY;
    }
}

static int is_local_maximum(const double *amps, const ptrdiff_t n, const ptrdiff_t M)
{
    return n >= 1 && n + 1 < M && amps[n] > amps[n - 1] && amps[n] > amps[n + 1];
}

/* The amplitude element n stands for: that of the vertex of the parabola
 * through it and its neighbours when it is a local maximum, as
 * xtract_peak_spectrum() gives a peak, and its own otherwise */
static double element_amplitude(const double *amps, const ptrdiff_t M, const ptrdiff_t n)
{
    if (!is_local_maximum(amps, n, M))
        return amps[n];

    return amps[n] - .25 * (amps[n - 1] - amps[n + 1]) * parabola_offset(amps[n - 1], amps[n], amps[n + 1]);
}

/* The frequency element n stands for: when it is a local maximum, its own
 * moved by the vertex offset that xtract_peak_spectrum() gives a peak,
 * times the spacing of the elements on the side of the vertex, and its own
 * otherwise */
static double element_frequency(const double *data, const ptrdiff_t M, const ptrdiff_t n, const double largest)
{
    const double *amps = data, *freqs = data + M;
    double p;

    if (!is_local_maximum(amps, n, M))
        return freqs[n];

    p = xtract_log_parabola_offset(amps[n - 1], amps[n], amps[n + 1], largest);

    return freqs[n] + p * xtract_spacing_towards(freqs, n, M, p < 0.0 ? freqs[n - 1] : freqs[n + 1]);
}

/* Gives a harmonic whose frequency lies among the elements its element:
 * the local maximum found for it, or the element nearest to its frequency.
 * Returns whether one was written. */
static int write_harmonic(const double *data, const ptrdiff_t M, const ptrdiff_t peak, const ptrdiff_t nearest, const double nearest_distance, const double harmonic_frequency, const double largest, double *result)
{
    const ptrdiff_t chosen = peak >= 0 ? peak : nearest;

    if (nearest_distance > xtract_spacing_towards(data + M, nearest, M, harmonic_frequency) / 2.0)
        return 0;

    result[chosen] = element_amplitude(data, M, chosen);
    result[M + chosen] = element_frequency(data, M, chosen, largest);

    return 1;
}

int xtract_harmonic_spectrum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t M = N >> 1;
    const double *freqs, *amps;
    double f0, threshold, ratio, harmonic, current, distance, nearest_distance;
    double amplitude, peak_amplitude, largest;
    ptrdiff_t n, peak, nearest, written;

    if (N < 2 || (N & 1) || argv == NULL)
        return XTRACT_ARGUMENT_ERROR;

    amps = data;
    freqs = data + M;
    f0 = *((double *)argv);
    threshold = *((double *)argv + 1);

    if (!isfinite(f0) || f0 < 0.0 || !(threshold >= 0.0 && threshold <= 1.0) || !xtract_all_at_least_zero(amps, M))
        return XTRACT_ARGUMENT_ERROR;

    if (!(freqs[0] >= 0.0) || !isfinite(freqs[M - 1]))
        return XTRACT_ARGUMENT_ERROR;
    for (n = 1; n < M; n++)
    {
        if (!(freqs[n] > freqs[n - 1]))
            return XTRACT_ARGUMENT_ERROR;
    }

    write_empty_elements(result, M);

    if (f0 == 0.0)
        return XTRACT_NO_RESULT;

    largest = 0.0;
    for (n = 0; n < M; n++)
    {
        if (amps[n] > largest)
            largest = amps[n];
    }

    /* The frequencies ascend, so the elements nearest to one harmonic
     * number follow one another. `current` is the number being gathered,
     * `peak` its largest local maximum within the threshold and `nearest`
     * the element closest to the harmonic's own frequency. */
    current = 0.0;
    peak = nearest = -1;
    nearest_distance = peak_amplitude = 0.0;
    written = 0;

    for (n = 0; n < M; n++)
    {
        ratio = freqs[n] / f0;
        harmonic = round(ratio);
        if (harmonic < 1.0)
            continue;

        if (harmonic != current)
        {
            /* Every harmonic below the highest needs an element of its own */
            if (harmonic != current + 1.0)
                break;
            if (current >= 1.0 && !write_harmonic(data, M, peak, nearest, nearest_distance, current * f0, largest, result))
                break;

            written = current >= 1.0;
            current = harmonic;
            peak = nearest = -1;
        }

        if (fabs(harmonic - ratio) <= threshold && is_local_maximum(amps, n, M))
        {
            amplitude = element_amplitude(amps, M, n);
            if (peak < 0 || amplitude > peak_amplitude)
            {
                peak = n;
                peak_amplitude = amplitude;
            }
        }

        distance = fabs(freqs[n] - harmonic * f0);
        if (nearest < 0 || distance < nearest_distance)
        {
            nearest = n;
            nearest_distance = distance;
        }
    }

    if (n == M && current >= 1.0 && write_harmonic(data, M, peak, nearest, nearest_distance, current * f0, largest, result))
        written = 1;

    if (n < M || !written)
    {
        write_empty_elements(result, M);
        return XTRACT_NO_RESULT;
    }

    return XTRACT_SUCCESS;
}

int xtract_lpc(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t i, j, M, L;
    double r, error;

    double *ref = NULL,
           *lpc = NULL;

    /* One coefficient needs the zero-lag term and one further lag */
    if (N < 2)
        return XTRACT_ARGUMENT_ERROR;

    error = data[0];
    L = N - 1; /* The number of LPC coefficients */
    M = L * 2; /* The length of *result */
    ref = result;
    lpc = result + L;

    for (i = 0; i < L; i++)
    {
        /* A prediction error of 0 means the autocorrelation is singular: the
         * coefficients from here on are undefined */
        if (!(error > 0.0))
        {
            memset(result, 0, M * sizeof(double));
            return XTRACT_NO_RESULT;
        }

        /* Sum up this iteration's reflection coefficient. */
        r = -data[i + 1];
        for (j = 0; j < i; j++)
            r -= lpc[j] * data[i - j];
        ref[i] = r /= error;

        /* Update LPC coefficients and total error. */
        lpc[i] = r;
        for (j = 0; j < i / 2; j++)
        {
            double tmp = lpc[j];
            lpc[j] += r * lpc[i - 1 - j];
            lpc[i - 1 - j] += r * tmp;
        }
        if (i % 2)
            lpc[j] += lpc[j] * r;

        error *= 1 - r * r;
    }

    return XTRACT_SUCCESS;
}

int xtract_lpcc(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n, k;
    double sum;
    ptrdiff_t order; /* LPC order p (data[0] is the gain term) */
    ptrdiff_t cep_length;

    if (N < 2 || argv == NULL)
        return XTRACT_ARGUMENT_ERROR;

    order = N - 1;
    cep_length = *(const ptrdiff_t *)argv;
    if (cep_length < 1 || cep_length > XTRACT_MAX_LENGTH)
        return XTRACT_ARGUMENT_ERROR;

    for (n = 1; n <= order && n <= cep_length; n++)
    {
        sum = 0.0;
        for (k = 1; k < n; k++)
            sum += k * result[k - 1] * data[n - k];
        result[n - 1] = -data[n] - sum / n;
    }

    /* Beyond the LPC order there is no a[n] term and the sum runs over the
     * last p cepstral terms, k = n - p to n - 1 */
    for (n = order + 1; n <= cep_length; n++)
    {
        sum = 0.0;
        for (k = n - order; k < n; k++)
            sum += k * result[k - 1] * data[n - k];
        result[n - 1] = -sum / n;
    }

    return XTRACT_SUCCESS;
}

/* The features a band may be reduced with: each reads a plain vector with a
 * NULL argv and writes one scalar, so the dispatch below cannot overrun the
 * result or dereference the NULL argv */
static const int subband_features[] = {
    XTRACT_MEAN, XTRACT_RMS_AMPLITUDE, XTRACT_HIGHEST_VALUE, XTRACT_SUM};

static int is_subband_feature(const ptrdiff_t feature)
{
    size_t i;

    for (i = 0; i < sizeof(subband_features) / sizeof(subband_features[0]); i++)
    {
        if (subband_features[i] == feature)
            return 1;
    }

    return 0;
}

int xtract_subbands(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t n, bw, nbands, scale, start, lower;
    int xtract_func, rv;
    const ptrdiff_t *args;

    if (argv == NULL || N < 1)
        return XTRACT_ARGUMENT_ERROR;

    args = (const ptrdiff_t *)argv;
    nbands = args[1];
    scale = args[2];
    start = args[3];

    if (!is_subband_feature(args[0]) || nbands < 1 || nbands > XTRACT_MAX_LENGTH || start < 0 || start >= N)
        return XTRACT_ARGUMENT_ERROR;
    xtract_func = (int)args[0];

    if (scale == XTRACT_LINEAR_SUBBANDS)
        bw = (N - start) / nbands;
    else if (scale == XTRACT_OCTAVE_SUBBANDS)
        bw = start;
    else
        return XTRACT_ARGUMENT_ERROR;

    /* Linear: more bands than remaining bins; octave: a start of 0 */
    if (bw < 1)
        return XTRACT_ARGUMENT_ERROR;

    lower = start;
    rv = XTRACT_SUCCESS;

    for (n = 0; n < nbands; n++)
    {
        /* Bounds sanity check: a band may end exactly at N */
        if (lower >= N || bw > N - lower)
        {
            result[n] = 0.0;
            continue;
        }

        rv = xtract[xtract_func](ctx, data + lower, bw, NULL, &result[n]);

        if (rv != XTRACT_SUCCESS)
        {
            memset(result, 0, (size_t)nbands * sizeof(double));
            return rv;
        }

        switch (scale)
        {
        case XTRACT_OCTAVE_SUBBANDS:
            lower += bw;
            bw = lower;
            break;
        case XTRACT_LINEAR_SUBBANDS:
            lower += bw;
            break;
        }
    }

    return rv;
}

static ptrdiff_t moving_window(const ptrdiff_t N, const void *argv, const int min_window)
{
    ptrdiff_t window;

    if (argv == NULL)
        return 0;

    window = *(const ptrdiff_t *)argv;

    if (window < min_window || window > N)
        return 0;

    return window;
}

int xtract_moving_sum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t window = moving_window(N, argv, 1);
    ptrdiff_t n;

    if (window == 0)
        return XTRACT_ARGUMENT_ERROR;

    for (n = 0; n <= N - window; n++)
        xtract_sum(ctx, data + n, window, NULL, result + n);

    return XTRACT_SUCCESS;
}

int xtract_moving_average(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t window = moving_window(N, argv, 1);
    ptrdiff_t n;

    if (window == 0)
        return XTRACT_ARGUMENT_ERROR;

    for (n = 0; n <= N - window; n++)
        xtract_mean(ctx, data + n, window, NULL, result + n);

    return XTRACT_SUCCESS;
}

int xtract_moving_variance(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t window = moving_window(N, argv, 2);
    ptrdiff_t n;

    if (window == 0)
        return XTRACT_ARGUMENT_ERROR;

    for (n = 0; n <= N - window; n++)
        xtract_variance(ctx, data + n, window, NULL, result + n);

    return XTRACT_SUCCESS;
}

int xtract_moving_standard_deviation(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const int rv = xtract_moving_variance(ctx, data, N, argv, result);
    ptrdiff_t window, n;

    if (rv != XTRACT_SUCCESS)
        return rv;

    window = *(const ptrdiff_t *)argv;

    for (n = 0; n <= N - window; n++)
        result[n] = sqrt(result[n]);

    return XTRACT_SUCCESS;
}

static int moving_extremum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result, const int largest)
{
    const ptrdiff_t window = moving_window(N, argv, 1);
    ptrdiff_t *deque;
    ptrdiff_t head = 0;
    ptrdiff_t count = 0;
    ptrdiff_t n, back;

    if (window == 0)
        return XTRACT_ARGUMENT_ERROR;

    deque = xtract_scratch_take_indices(ctx, N, (size_t)window);
    if (deque == NULL)
        return XTRACT_BAD_STATE;

    for (n = 0; n < N; n++)
    {
        if (count > 0 && deque[head] == n - window)
        {
            head = (head + 1) % window;
            count--;
        }

        if (!isnan(data[n]))
        {
            while (count > 0)
            {
                back = deque[(head + count - 1) % window];

                if (largest ? data[back] > data[n] : data[back] < data[n])
                    break;

                count--;
            }

            deque[(head + count) % window] = n;
            count++;
        }

        if (n >= window - 1)
            result[n - window + 1] = count > 0 ? data[deque[head]] : NAN;
    }

    xtract_scratch_return_indices(ctx, deque, (size_t)window);

    return XTRACT_SUCCESS;
}

int xtract_moving_max(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    return moving_extremum(ctx, data, N, argv, result, 1);
}

int xtract_moving_min(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    return moving_extremum(ctx, data, N, argv, result, 0);
}

static int ewma_alpha(const void *argv, double *alpha)
{
    if (argv == NULL)
        return 0;
    *alpha = *(const double *)argv;
    return *alpha >= 0.0 && *alpha <= 1.0;
}

int xtract_ewma_average(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double alpha;
    ptrdiff_t n;

    if (N < 1 || !ewma_alpha(argv, &alpha))
        return XTRACT_ARGUMENT_ERROR;

    result[0] = data[0];
    for (n = 1; n < N; n++)
        result[n] = result[n - 1] + alpha * (data[n] - result[n - 1]);

    return XTRACT_SUCCESS;
}

int xtract_ewma_variance(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double alpha, mean, delta, step, sum, added;
    double mean_error = 0.0;
    ptrdiff_t n;

    if (N < 1 || !ewma_alpha(argv, &alpha))
        return XTRACT_ARGUMENT_ERROR;

    /* The average is the unevaluated sum mean + mean_error, the second part
     * holding what the first lost to rounding, so that each difference from
     * it is accurate at the size of the difference, however large the values.
     * The sum with each step is split again by an error-free addition */
    mean = data[0];
    result[0] = 0.0;
    for (n = 1; n < N; n++)
    {
        delta = (data[n] - mean) - mean_error;
        step = alpha * delta;
        sum = mean + step;
        added = sum - mean;
        mean_error += (mean - (sum - added)) + (step - added);
        mean = sum + mean_error;
        mean_error -= mean - sum;
        result[n] = (1.0 - alpha) * (result[n - 1] + alpha * delta * delta);
    }

    return XTRACT_SUCCESS;
}

static int bands_no_result(xtract_context *ctx, double *sorted, const ptrdiff_t M, double *result, const ptrdiff_t bands)
{
    xtract_scratch_return(ctx, sorted, (size_t)M);
    memset(result, 0, ((size_t)bands + 1) * sizeof(double));
    return XTRACT_NO_RESULT;
}

/* The log of the mean of the smallest coefficients of each band, its valley,
 * or the contrast of each band: the log of the mean of its largest
 * coefficients less its valley */
static int band_valleys_or_contrasts(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result, const int valleys)
{
    ptrdiff_t bands, band, n, M, count, averaged;
    double lowest, fraction, low, high, valley, peak, quotient;
    const double *amps = data;
    const double *freqs;
    double *sorted;

    if (N < 2 || (N & 1) || argv == NULL)
        return XTRACT_ARGUMENT_ERROR;

    lowest = ((const double *)argv)[1];
    fraction = ((const double *)argv)[2];
    if (!xtract_whole_length(((const double *)argv)[0], &bands) || bands < 1 || bands > XTRACT_MAX_LENGTH ||
        !isfinite(lowest) || lowest <= 0.0 || !(fraction >= 0.0 && fraction <= 1.0))
        return XTRACT_ARGUMENT_ERROR;

    M = N >> 1;
    if (!xtract_all_at_least_zero(amps, M))
        return XTRACT_ARGUMENT_ERROR;
    freqs = data + M;

    sorted = xtract_scratch_take(ctx, N, (size_t)M);
    if (sorted == NULL)
        return XTRACT_BAD_STATE;

    low = 0.0;
    high = lowest;
    for (band = 0; band <= bands; band++)
    {
        count = 0;
        for (n = 0; n < M; n++)
        {
            if (freqs[n] >= low && (band == bands || freqs[n] < high))
                sorted[count++] = amps[n];
        }

        if (count == 0)
            return bands_no_result(ctx, sorted, M, result, bands);

        xtract_sort_ascending(sorted, count);
        averaged = (ptrdiff_t)(fraction * count + 0.5);
        if (averaged < 1)
            averaged = 1;
        xtract_mean(ctx, sorted, averaged, NULL, &valley);
        if (valley <= 0.0)
            return bands_no_result(ctx, sorted, M, result, bands);

        if (valleys)
            result[band] = log(valley);
        else
        {
            xtract_mean(ctx, sorted + count - averaged, averaged, NULL, &peak);
            quotient = peak / valley;
            result[band] = isfinite(quotient) ? log(quotient) : log(peak) - log(valley);
        }
        low = high;
        high *= 2.0;
    }

    xtract_scratch_return(ctx, sorted, (size_t)M);

    return XTRACT_SUCCESS;
}

int xtract_spectral_contrast(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    return band_valleys_or_contrasts(ctx, data, N, argv, result, 0);
}

int xtract_spectral_valleys(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    return band_valleys_or_contrasts(ctx, data, N, argv, result, 1);
}

int xtract_chroma(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const double semitones_per_log_unit = 12.0 / log(2.0);
    ptrdiff_t n, M;
    int pitch_class;
    double reference, lowest, highest, largest, position, log_reference;
    const double *amps = data;
    const double *freqs;

    if (N < 2 || (N & 1) || argv == NULL)
        return XTRACT_ARGUMENT_ERROR;

    reference = ((const double *)argv)[0];
    lowest = ((const double *)argv)[1];
    highest = ((const double *)argv)[2];
    if (!isfinite(reference) || reference <= 0.0 || !isfinite(lowest) || lowest < 0.0 ||
        !isfinite(highest) || highest < 0.0 || (highest > 0.0 && highest <= lowest))
        return XTRACT_ARGUMENT_ERROR;

    M = N >> 1;
    if (!xtract_all_at_least_zero(amps, M))
        return XTRACT_ARGUMENT_ERROR;
    freqs = data + M;
    log_reference = log(reference);

    memset(result, 0, XTRACT_PITCH_CLASSES * sizeof(double));

    for (n = 0; n < M; n++)
    {
        if (!(freqs[n] > 0.0) || isinf(freqs[n]) || freqs[n] < lowest || (highest > 0.0 && freqs[n] > highest))
            continue;
        /* The quotient of a frequency and the reference can lie outside the
         * range of a double, and the difference of their logarithms cannot */
        position = floor((log(freqs[n]) - log_reference) * semitones_per_log_unit + 0.5) - 3.0;
        pitch_class = (int)position % XTRACT_PITCH_CLASSES;
        if (pitch_class < 0)
            pitch_class += XTRACT_PITCH_CLASSES;
        result[pitch_class] += amps[n];
    }

    largest = result[0];
    for (n = 1; n < XTRACT_PITCH_CLASSES; n++)
        if (result[n] > largest)
            largest = result[n];
    if (!(largest > 0.0))
    {
        memset(result, 0, XTRACT_PITCH_CLASSES * sizeof(double));
        return XTRACT_NO_RESULT;
    }

    for (n = 0; n < XTRACT_PITCH_CLASSES; n++)
        result[n] /= largest;

    return XTRACT_SUCCESS;
}

int xtract_cqt(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const xtract_cqt_kernel *kernel = (const xtract_cqt_kernel *)argv;
    const double *real = data;
    const double *imag;
    ptrdiff_t band, e;

    if (N < 2 || (N & 1) || kernel == NULL)
        return XTRACT_ARGUMENT_ERROR;
    if (kernel->N != N)
        return XTRACT_BAD_STATE;
    imag = data + (N >> 1);

    for (band = 0; band < kernel->n_bins; band++)
    {
        double sum_real = 0.0;
        double sum_imag = 0.0;

        for (e = kernel->first[band]; e < kernel->first[band + 1]; e++)
        {
            const ptrdiff_t j = kernel->bin[e];

            sum_real += real[j] * kernel->real[e] + imag[j] * kernel->imag[e];
            sum_imag += imag[j] * kernel->real[e] - real[j] * kernel->imag[e];
        }
        result[band] = hypot(sum_real, sum_imag);
        result[kernel->n_bins + band] = kernel->frequencies[band];
    }

    return XTRACT_SUCCESS;
}

int xtract_quantise(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double lower, upper, levels, top, range;
    double scale = 1.0;
    ptrdiff_t n;

    if (N < 1 || argv == NULL)
        return XTRACT_ARGUMENT_ERROR;

    lower = ((const double *)argv)[0];
    upper = ((const double *)argv)[1];
    levels = ((const double *)argv)[2];
    if (!isfinite(lower) || !isfinite(upper) || upper < lower ||
        !(levels >= 1.0 && levels <= 2147483647.0) || levels != floor(levels))
        return XTRACT_ARGUMENT_ERROR;

    top = levels - 1.0;
    range = upper - lower;
    if (isinf(range))
    {
        /* Bounds of opposite sign near the largest double: half of each
         * keeps the range finite */
        scale = 0.5;
        range = 0.5 * upper - 0.5 * lower;
    }

    for (n = 0; n < N; n++)
    {
        const double value = data[n];
        double level;

        if (value <= lower)
            level = 0.0;
        else if (value >= upper)
            level = top;
        else
        {
            level = floor((scale * value - scale * lower) / range * levels);
            if (level > top)
                level = top;
        }
        result[n] = level;
    }

    return XTRACT_SUCCESS;
}

int xtract_histogram(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    ptrdiff_t levels, n;

    if (N < 1 || argv == NULL)
        return XTRACT_ARGUMENT_ERROR;

    levels = *(const ptrdiff_t *)argv;
    if (levels < 1 || levels > XTRACT_MAX_LENGTH)
        return XTRACT_ARGUMENT_ERROR;

    for (n = 0; n < N; n++)
    {
        if (!(fabs(data[n]) < (double)PTRDIFF_MAX) || data[n] != floor(data[n]) || (ptrdiff_t)data[n] < 0 || (ptrdiff_t)data[n] >= levels)
            return XTRACT_ARGUMENT_ERROR;
    }

    memset(result, 0, (size_t)levels * sizeof(double));
    for (n = 0; n < N; n++)
        result[(ptrdiff_t)data[n]] += 1.0;
    for (n = 0; n < levels; n++)
        result[n] /= N;

    return XTRACT_SUCCESS;
}
