/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <float.h>
#include <math.h>
#include <stdlib.h>
#include <string.h>

#include "xtract/libxtract.h"

#include "xtract_context_private.h"
#include "xtract_macros_private.h"
#include "xtract_matrix_private.h"
#include "xtract_sort_private.h"

/* The largest eigenvalues settle to rounding error within about ten cyclic
 * Jacobi sweeps. Later sweeps refine the smallest, and take longest for a
 * rank-deficient matrix or one whose rows differ in scale by many orders of
 * magnitude, which can reach the limit. It is the only exit for a matrix
 * holding NaN, whose off-diagonal values never reach zero. The
 * proof build in verify/ sets a lower limit, because the model checker's
 * formula grows with every sweep */
#ifndef XTRACT_JACOBI_MAX_SWEEPS
#define XTRACT_JACOBI_MAX_SWEEPS 30
#endif

/* The mean is taken from each element's offset from the first, so that a
 * constant series has a mean equal to its elements and deviations of exactly
 * zero whatever its value */
static double series_mean(const double *series, const ptrdiff_t M)
{
    double offset = 0.0;
    ptrdiff_t n;

    for (n = 1; n < M; n++)
        offset += series[n] - series[0];

    return series[0] + offset / M;
}

/* A power of two that brings a finite magnitude above 0 into [0.5, 1), or as
 * near to it as a double allows, and 1 for a magnitude of 0 */
static double scale_to_unit(const double magnitude)
{
    int exponent;

    (void)frexp(magnitude, &exponent);

    return ldexp(1.0, exponent < DBL_MIN_EXP ? -DBL_MIN_EXP : -exponent);
}

/* A power of two that brings the largest difference of an element from the
 * centre into [0.5, 1), or as near to it as a double allows: 0 when every
 * element is the centre, and 1 when a difference is not finite. A correlation is a ratio of a sum of products of the
 * differences of two series and the square roots of the sums of their
 * squares, so it is the same for the differences of a series times any
 * factor, and multiplying by a power of two is exact. With it every square
 * and sum of the differences stays in the range of a double. */
static double unit_scale(const double *series, const ptrdiff_t M, const double centre)
{
    double largest = 0.0;
    ptrdiff_t n;

    for (n = 0; n < M; n++)
    {
        const double magnitude = fabs(series[n] - centre);

        if (!isfinite(magnitude))
            return 1.0;
        largest = fmax(largest, magnitude);
    }

    if (largest == 0.0)
        return 0.0;

    return scale_to_unit(largest);
}

static double scaled_difference(const double value, const double mean, const double scale)
{
    return scale * (value - mean);
}

/* The mean of the series, the scale of its differences from it, and the sum
 * of the squares of those differences at that scale */
static void mean_scale_and_spread(const double *series, const ptrdiff_t M, double *mean, double *scale, double *spread)
{
    double squares = 0.0;
    ptrdiff_t n;

    *mean = series_mean(series, M);
    *scale = unit_scale(series, M, *mean);
    for (n = 0; n < M; n++)
        squares += XTRACT_SQ(scaled_difference(series[n], *mean, *scale));
    *spread = squares;
}

/* The number of rows of a square matrix of N elements, or 0 when N is not a
 * positive perfect square. The root is tested against the range of N before
 * its conversion to ptrdiff_t. C <= N / C holds for every root of N and keeps
 * C * C from overflowing, so the answer is exact whatever sqrt returns */
ptrdiff_t xtract_matrix_rows(const ptrdiff_t N)
{
    double root;
    ptrdiff_t C;

    if (N < 1)
        return 0;
    root = sqrt((double)N) + 0.5;
    if (!(root >= 1.0 && root < (double)N + 1.0))
        return 0;
    C = (ptrdiff_t)root;

    return C <= N / C && C * C == N ? C : 0;
}

/* Rounding can take a correlation coefficient just outside [-1, 1]. NaN is
 * kept */
static double limited_to_unit(const double coefficient)
{
    return isnan(coefficient) ? coefficient : fmin(1.0, fmax(-1.0, coefficient));
}

/* The sum of products of the two halves of data at each lag, the first
 * series shifted, divided by divisor. Each series has its mean taken off
 * first when the means are given, and is then multiplied by its scale */
static void lagged_products(const double *data, const ptrdiff_t M, const double mean_x, const double mean_y, const double scale_x,
                            const double scale_y, const double divisor, double *result)
{
    const double *x = data;
    const double *y = data + M;
    ptrdiff_t lag, n;

    for (lag = -(M - 1); lag <= M - 1; lag++)
    {
        const ptrdiff_t first = lag < 0 ? -lag : 0;
        const ptrdiff_t last = lag < 0 ? M - 1 : M - 1 - lag;
        double sum = 0.0;

        for (n = first; n <= last; n++)
            sum += scaled_difference(x[n + lag], mean_x, scale_x) * scaled_difference(y[n], mean_y, scale_y);
        result[lag + M - 1] = sum / divisor;
    }
}

int xtract_cross_correlation(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t M = N >> 1;

    if (N < 2 || (N & 1))
        return XTRACT_ARGUMENT_ERROR;

    lagged_products(data, M, 0.0, 0.0, 1.0, 1.0, M, result);

    return XTRACT_SUCCESS;
}

int xtract_normalised_cross_correlation(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t M = N >> 1;
    double mean_x, mean_y, scale_x, scale_y, spread_x, spread_y;
    ptrdiff_t lag;

    if (N < 4 || (N & 1))
        return XTRACT_ARGUMENT_ERROR;

    mean_scale_and_spread(data, M, &mean_x, &scale_x, &spread_x);
    mean_scale_and_spread(data + M, M, &mean_y, &scale_y, &spread_y);
    if (scale_x == 0.0 || scale_y == 0.0)
    {
        memset(result, 0, (N - 1) * sizeof(double));
        return XTRACT_NO_RESULT;
    }
    lagged_products(data, M, mean_x, mean_y, scale_x, scale_y, sqrt(spread_x) * sqrt(spread_y), result);
    for (lag = 0; lag < N - 1; lag++)
        result[lag] = limited_to_unit(result[lag]);

    return XTRACT_SUCCESS;
}

int xtract_cross_correlation_lag(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double *correlation;
    ptrdiff_t M, distance, best;
    int rv;

    if (N < 4 || (N & 1))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    correlation = xtract_scratch_take(ctx, N, (size_t)(N - 1));
    if (correlation == NULL)
        return XTRACT_BAD_STATE;

    rv = xtract_normalised_cross_correlation(ctx, data, N, NULL, correlation);
    if (rv != XTRACT_SUCCESS)
    {
        *result = 0.0;
        xtract_scratch_return(ctx, correlation, (size_t)(N - 1));
        return rv;
    }

    M = N >> 1;
    best = M - 1;
    for (distance = 1; distance < M; distance++)
    {
        if (correlation[M - 1 - distance] > correlation[best])
            best = M - 1 - distance;
        if (correlation[M - 1 + distance] > correlation[best])
            best = M - 1 + distance;
    }

    *result = best - (M - 1);

    xtract_scratch_return(ctx, correlation, (size_t)(N - 1));

    return XTRACT_SUCCESS;
}

int xtract_pearson_correlation(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t M = N >> 1;
    const double *x = data;
    const double *y;
    double mean_x, mean_y, scale_x, scale_y, spread_x, spread_y, coefficient;
    double sum = 0.0;
    ptrdiff_t n;

    if (N < 4 || (N & 1))
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    y = data + M;
    mean_scale_and_spread(x, M, &mean_x, &scale_x, &spread_x);
    mean_scale_and_spread(y, M, &mean_y, &scale_y, &spread_y);
    if (scale_x == 0.0 || scale_y == 0.0)
    {
        *result = 0.0;
        return XTRACT_NO_RESULT;
    }

    for (n = 0; n < M; n++)
        sum += scaled_difference(x[n], mean_x, scale_x) * scaled_difference(y[n], mean_y, scale_y);
    coefficient = sum / (sqrt(spread_x) * sqrt(spread_y));

    if (coefficient > 1.0)
        coefficient = 1.0;
    else if (coefficient < -1.0)
        coefficient = -1.0;
    *result = coefficient;

    return XTRACT_SUCCESS;
}

int xtract_covariance_matrix(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    size_t channels;
    ptrdiff_t C, M, i, j, n;

    if (N < 2 || argv == NULL)
        return XTRACT_ARGUMENT_ERROR;

    C = *(const ptrdiff_t *)argv;
    if (C < 1 || C > N / 2 || C > XTRACT_MAX_SIDE || N % C != 0)
        return XTRACT_ARGUMENT_ERROR;

    M = N / C;
    channels = (size_t)C;

    /* Each mean waits on the diagonal until its row is reached: row i reads
     * the means of series i and above, then replaces its own with the variance */
    for (i = 0; i < C; i++)
        result[i * channels + i] = series_mean(data + i * M, M);

    for (i = 0; i < C; i++)
    {
        const double *x = data + i * M;
        const double mean_x = result[i * channels + i];
        double squares = 0.0;

        for (j = i + 1; j < C; j++)
        {
            const double *y = data + j * M;
            const double mean_y = result[j * channels + j];
            double products = 0.0;

            for (n = 0; n < M; n++)
                products += (x[n] - mean_x) * (y[n] - mean_y);
            products /= M - 1;
            result[i * channels + j] = products;
            result[j * channels + i] = products;
        }

        for (n = 0; n < M; n++)
            squares += XTRACT_SQ(x[n] - mean_x);
        result[i * channels + i] = squares / (M - 1);
    }

    return XTRACT_SUCCESS;
}

int xtract_correlation_matrix(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t C = xtract_matrix_rows(N);
    const size_t rows = (size_t)C;
    size_t i, j;

    if (C == 0)
        return XTRACT_ARGUMENT_ERROR;

    /* Each standard deviation waits on the diagonal until every coefficient
     * that divides by it is written */
    for (i = 0; i < rows; i++)
    {
        const double variance = data[i * rows + i];

        if (variance <= 0.0)
        {
            memset(result, 0, (size_t)N * sizeof(double));
            return XTRACT_NO_RESULT;
        }
        result[i * rows + i] = sqrt(variance);
    }

    for (i = 0; i < rows; i++)
    {
        for (j = i + 1; j < rows; j++)
        {
            double coefficient = data[i * rows + j] / (result[i * rows + i] * result[j * rows + j]);

            if (coefficient > 1.0)
                coefficient = 1.0;
            else if (coefficient < -1.0)
                coefficient = -1.0;
            result[i * rows + j] = coefficient;
            result[j * rows + i] = coefficient;
        }
    }

    for (i = 0; i < rows; i++)
        result[i * rows + i] = 1.0;

    return XTRACT_SUCCESS;
}

int xtract_average_correlation(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t C = xtract_matrix_rows(N);
    const size_t rows = (size_t)C;
    double sum = 0.0;
    size_t i, j;

    if (C < 2)
    {
        *result = 0.0;
        return XTRACT_ARGUMENT_ERROR;
    }

    for (i = 0; i < rows; i++)
    {
        for (j = 0; j < rows; j++)
        {
            if (i != j)
                sum += data[i * rows + j];
        }
    }
    *result = sum / (double)(rows * (rows - 1));

    return XTRACT_SUCCESS;
}

static void reverse(double *values, const ptrdiff_t count)
{
    double swapped;
    ptrdiff_t low, high;

    for (low = 0, high = count - 1; low < high; low++, high--)
    {
        swapped = values[low];
        values[low] = values[high];
        values[high] = swapped;
    }
}

/* Only the diagonal and the values above it are kept up to date, so every
 * access to the element in row i and column j goes to whichever of the two
 * positions lies above the diagonal */
static double *upper_element(double *matrix, const size_t rows, const size_t i, const size_t j)
{
    return i < j ? &matrix[i * rows + j] : &matrix[j * rows + i];
}

/* A power of two that brings the largest element on or above the diagonal
 * into [0.5, 1), or 1 when every such element is 0 or one is infinite */
static double upper_scale(const double *matrix, const size_t rows)
{
    double largest = 0.0;
    size_t i, j;

    for (i = 0; i < rows; i++)
    {
        for (j = i; j < rows; j++)
            largest = fmax(largest, fabs(matrix[i * rows + j]));
    }

    return isfinite(largest) ? scale_to_unit(largest) : 1.0;
}

static double upper_magnitude(const double *matrix, const size_t rows)
{
    double sum = 0.0;
    size_t i, j;

    for (i = 0; i < rows; i++)
    {
        for (j = i + 1; j < rows; j++)
            sum += fabs(matrix[i * rows + j]);
    }

    return sum;
}

/* The Jacobi rotation of rows and columns p and q that makes the element in
 * row p and column q zero and leaves the eigenvalues as they were */
static void jacobi_rotate(double *matrix, const size_t rows, const size_t p, const size_t q)
{
    const double pivot = matrix[p * rows + q];
    double theta, magnitude, tangent, cosine, sine, tau;
    size_t k;

    if (pivot == 0.0)
        return;

    /* Halving each diagonal value before the subtraction, and working from
     * the reciprocal of a theta above 1, keep every step finite for values
     * whose difference, square or double is not */
    theta = (0.5 * matrix[q * rows + q] - 0.5 * matrix[p * rows + p]) / pivot;
    magnitude = fabs(theta);
    if (magnitude > 1.0)
    {
        const double reciprocal = 1.0 / magnitude;

        tangent = reciprocal / (1.0 + sqrt(reciprocal * reciprocal + 1.0));
    }
    else
        tangent = 1.0 / (magnitude + sqrt(magnitude * magnitude + 1.0));
    if (theta < 0.0)
        tangent = -tangent;
    cosine = 1.0 / sqrt(tangent * tangent + 1.0);
    sine = tangent * cosine;
    tau = sine / (1.0 + cosine);

    matrix[p * rows + p] -= tangent * pivot;
    matrix[q * rows + q] += tangent * pivot;
    matrix[p * rows + q] = 0.0;

    for (k = 0; k < rows; k++)
    {
        double *in_p, *in_q;
        double g, h;

        if (k == p || k == q)
            continue;
        in_p = upper_element(matrix, rows, k, p);
        in_q = upper_element(matrix, rows, k, q);
        g = *in_p;
        h = *in_q;
        *in_p = g - sine * (h + g * tau);
        *in_q = h + sine * (g - h * tau);
    }
}

int xtract_principal_variances(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t C = xtract_matrix_rows(N);
    const size_t rows = (size_t)C;
    double *matrix;
    double scale;
    size_t p, q;
    int sweep;

    if (C == 0)
        return XTRACT_ARGUMENT_ERROR;

    matrix = xtract_scratch_take(ctx, N, (size_t)N);
    if (matrix == NULL)
        return XTRACT_BAD_STATE;
    memcpy(matrix, data, (size_t)N * sizeof(double));

    /* Multiplying the matrix by a power of two multiplies its eigenvalues by
     * the same power, and with every element below 1 no rotation leaves the
     * range of a double */
    scale = upper_scale(matrix, rows);
    for (p = 0; p < rows; p++)
    {
        for (q = p; q < rows; q++)
            matrix[p * rows + q] *= scale;
    }

    for (sweep = 0; sweep < XTRACT_JACOBI_MAX_SWEEPS && upper_magnitude(matrix, rows) != 0.0; sweep++)
    {
        for (p = 0; p < rows; p++)
        {
            for (q = p + 1; q < rows; q++)
                jacobi_rotate(matrix, rows, p, q);
        }
    }

    for (p = 0; p < rows; p++)
        result[p] = matrix[p * rows + p] / scale;
    xtract_scratch_return(ctx, matrix, (size_t)N);
    xtract_sort_ascending(result, C);
    reverse(result, C);

    return XTRACT_SUCCESS;
}

/* Scratch in segment lengths: the window, a segment and eight arrays of half
 * a segment */
#define COHERENCE_SCRATCH_SEGMENTS 6

/* Bins 0 to L / 2 - 1 of the transform of one segment of L elements, which
 * is overwritten */
static void segment_bins(xtract_context *ctx, double *segment, const ptrdiff_t L, double *real, double *imaginary)
{
    const ptrdiff_t bins = L >> 1;
    ptrdiff_t k;

    xtract_transform(ctx, L, 1, segment);
    real[0] = segment[0];
    for (k = 1; k < bins; k++)
    {
        real[k] = segment[2 * k];
        imaginary[k] = segment[2 * k + 1];
    }
    imaginary[0] = 0.0;
}

static void windowed_segment(const double *series, const double scale, const double *window, const ptrdiff_t L, double *segment)
{
    double sum = 0.0, sum_error = 0.0, total, added, mean, mean_error;
    ptrdiff_t n;

    /* The total is kept in two parts, sum + sum_error, the second holding
     * what the error-free addition of each value finds the first lost to
     * rounding, so that each difference from the mean is accurate at the
     * size of the difference, however large the values. L is a power of two,
     * so each part divides by it exactly */
    for (n = 0; n < L; n++)
    {
        segment[n] = scale * series[n];
        total = sum + segment[n];
        added = total - sum;
        sum_error += (sum - (total - added)) + (segment[n] - added);
        sum = total;
    }
    mean = sum / L;
    mean_error = sum_error / L;
    for (n = 0; n < L; n++)
        segment[n] = ((segment[n] - mean) - mean_error) * window[n];
}

int xtract_coherence(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t M = N >> 1;
    double *work, *window, *segment, *real_x, *imaginary_x, *real_y, *imaginary_y;
    double *power_x, *power_y, *cross_real, *cross_imaginary;
    double scale_x, scale_y;
    ptrdiff_t L, bins, hop, read, start, n, k;
    int any_power = 0;

    if ((N & 1) || argv == NULL)
        return XTRACT_ARGUMENT_ERROR;

    L = *(const ptrdiff_t *)argv;
    if (L < 2 || !xtract_is_poweroftwo(L) || N / 3 < L)
        return XTRACT_ARGUMENT_ERROR;

    bins = L >> 1;
    hop = bins;

    work = xtract_scratch_take(ctx, N, COHERENCE_SCRATCH_SEGMENTS * (size_t)L);
    if (work == NULL)
        return XTRACT_BAD_STATE;
    memset(work, 0, COHERENCE_SCRATCH_SEGMENTS * (size_t)L * sizeof(double));
    window = work;
    segment = window + L;
    real_x = segment + L;
    imaginary_x = real_x + bins;
    real_y = imaginary_x + bins;
    imaginary_y = real_y + bins;
    power_x = imaginary_y + bins;
    power_y = power_x + bins;
    cross_real = power_y + bins;
    cross_imaginary = cross_real + bins;

    for (n = 0; n < L; n++)
        window[n] = 0.5 - 0.5 * cos(2.0 * M_PI * n / L);

    /* The coherence is the same for either series times any factor. Each is
     * taken at the power of two that brings the largest of the elements its
     * segments read into [0.5, 1), which is exact and keeps every square and
     * sum of its transforms in the range of a double */
    read = ((M - L) & ~(hop - 1)) + L;
    scale_x = unit_scale(data, read, 0.0);
    scale_y = unit_scale(data + M, read, 0.0);

    for (start = 0; start + L <= M; start += hop)
    {
        windowed_segment(data + start, scale_x, window, L, segment);
        segment_bins(ctx, segment, L, real_x, imaginary_x);
        windowed_segment(data + M + start, scale_y, window, L, segment);
        segment_bins(ctx, segment, L, real_y, imaginary_y);

        for (k = 0; k < bins; k++)
        {
            power_x[k] += XTRACT_SQ(real_x[k]) + XTRACT_SQ(imaginary_x[k]);
            power_y[k] += XTRACT_SQ(real_y[k]) + XTRACT_SQ(imaginary_y[k]);
            cross_real[k] += real_x[k] * real_y[k] + imaginary_x[k] * imaginary_y[k];
            cross_imaginary[k] += imaginary_x[k] * real_y[k] - real_x[k] * imaginary_y[k];
        }
    }

    for (k = 0; k < bins; k++)
    {
        double norm_x, norm_y, coherence;

        if (power_x[k] == 0.0 || power_y[k] == 0.0)
        {
            result[k] = 0.0;
            continue;
        }
        norm_x = sqrt(power_x[k]);
        norm_y = sqrt(power_y[k]);
        coherence = XTRACT_SQ(cross_real[k] / norm_x / norm_y) + XTRACT_SQ(cross_imaginary[k] / norm_x / norm_y);
        result[k] = coherence > 1.0 ? 1.0 : coherence;
        any_power = 1;
    }
    xtract_scratch_return(ctx, work, COHERENCE_SCRATCH_SEGMENTS * (size_t)L);

    return any_power ? XTRACT_SUCCESS : XTRACT_NO_RESULT;
}
