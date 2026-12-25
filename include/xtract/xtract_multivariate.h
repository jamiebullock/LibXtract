/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

/** \file xtract_multivariate.h: declares functions that extract a scalar, a vector or a matrix from two or more series */

#ifndef XTRACT_MULTIVARIATE_H
#define XTRACT_MULTIVARIATE_H

#include "xtract_context.h"

#ifdef __cplusplus
extern "C"
{
#endif

    /**
     * \defgroup multivariate Multivariate extraction functions
     *
     * Functions that extract a scalar, a vector or a matrix from two or more series, or from a matrix derived from them
     *
     * @{
     */

    /** \brief Extract the cross-correlation of two series at every lag: the sum of products at each lag divided by the series length, as xtract_autocorrelation() scales its result
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles comprising two series of equal length: the first series in the first N/2 elements, the second in the second N/2 elements
     * \param N: the total number of elements in the array pointed to by *data (twice the series length), at least 2 and even
     * \param *argv: not used
     * \param *result: a pointer to an array of N - 1 doubles, one per lag from -(N/2 - 1) to N/2 - 1 in order, lag 0 at index N/2 - 1. The value at lag k pairs element n + k of the first series with element n of the second, so a peak at a positive lag means the first series is delayed by that many elements relative to the second
     */
    int xtract_cross_correlation(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the normalised cross-correlation of two series at every lag: the correlation coefficient at each lag
     *
     * Each series has its mean removed, and the sum of products at every lag is divided by the product of the Euclidean norms of the two resulting series, so that the value at lag 0 is the Pearson correlation coefficient of the two series. A value that rounding takes past -1 or 1 is given as -1 or 1
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles comprising two series of equal length: the first series in the first N/2 elements, the second in the second N/2 elements
     * \param N: the total number of elements in the array pointed to by *data (twice the series length), at least 4 and even
     * \param *argv: not used
     * \param *result: a pointer to an array of N - 1 doubles, one per lag in the order xtract_cross_correlation() gives them, each from -1 to 1, zeroed with no result when either series is constant
     */
    int xtract_normalised_cross_correlation(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the lag at which two series are most correlated: the lag of the largest correlation coefficient from xtract_normalised_cross_correlation(), taking the one nearest zero on a tie and the negative one before the positive, moved to the vertex of the parabola through that coefficient and the ones either side of it
     *
     * \param *ctx: a pointer to a context created for at least N elements
     * \param *data: a pointer to the first element in an array of doubles comprising two series of equal length: the first series in the first N/2 elements, the second in the second N/2 elements
     * \param N: the total number of elements in the array pointed to by *data (twice the series length), at least 4 and even
     * \param *argv: not used
     * \param *result: the lag in elements, from -(N/2 - 1) to N/2 - 1 and in general not a whole number, positive when the first series is delayed relative to the second, or 0 with no result when either series is constant. Swapping the two series negates the lag except where the tie rule chooses between two lags of equal correlation
     */
    int xtract_cross_correlation_lag(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the Pearson correlation coefficient of two series
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles comprising two series of equal length: the first series in the first N/2 elements, the second in the second N/2 elements
     * \param N: the total number of elements in the array pointed to by *data (twice the series length), at least 4 and even
     * \param *argv: not used
     * \param *result: the coefficient, from -1 to 1: 1 when the second series is the first scaled by a positive factor and offset, -1 when the factor is negative, or 0 with no result when either series is constant. It is the value xtract_normalised_cross_correlation() gives at lag 0
     */
    int xtract_pearson_correlation(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the covariance matrix of a set of series
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles comprising C series of equal length, one after another: series i in the N/C elements from index i * N/C
     * \param N: the total number of elements in the array pointed to by *data, at least 2 and a multiple of C
     * \param *argv: a pointer to a ptrdiff_t, the number of series C, from 1 to N/2, so that every series has at least two elements, and at most XTRACT_MAX_SIDE
     * \param *result: a pointer to an array of C * C doubles: the covariance of series i and series j at index i * C + j, and at index i * C + i the variance of series i as xtract_variance() gives it. Every sum of products is divided by one less than the series length. The values at i * C + j and j * C + i are equal, and a constant series has zeros throughout its row and column
     */
    int xtract_covariance_matrix(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the correlation matrix of a set of series from their covariance matrix
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles comprising the C * C values of a covariance matrix as xtract_covariance_matrix() gives it. The diagonal and the values above it, at index i * C + j with j greater than i, are read
     * \param N: the number of elements in the array pointed to by *data, a perfect square of at least 1
     * \param *argv: not used
     * \param *result: a pointer to an array of N doubles: the Pearson correlation coefficient of series i and series j, from -1 to 1, at index i * C + j and at index j * C + i, and 1 at index i * C + i. The array is zeroed with no result when a value on the diagonal of the covariance matrix is zero or negative, as it is for a constant series
     */
    int xtract_correlation_matrix(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the average correlation of a set of series: the mean of the correlation coefficients of every pair, from their correlation matrix
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles comprising the C * C values of a correlation matrix as xtract_correlation_matrix() gives it
     * \param N: the number of elements in the array pointed to by *data, a perfect square of at least 4
     * \param *argv: not used
     * \param *result: the mean of the values off the diagonal of the matrix, from -1 to 1 for a correlation matrix
     */
    int xtract_average_correlation(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the variances of the principal components of a set of series: the eigenvalues of their covariance matrix, largest first
     *
     * \param *ctx: a pointer to a context created for at least N elements
     * \param *data: a pointer to the first element in an array of doubles comprising the C * C values of a symmetric matrix: a covariance matrix as xtract_covariance_matrix() gives it, a correlation matrix as xtract_correlation_matrix() gives it for the principal components of the standardised series, or any other symmetric matrix, whose eigenvalues may be below 0. The diagonal and the values above it, at index i * C + j with j greater than i, are read
     * \param N: the number of elements in the array pointed to by *data, a perfect square of at least 1
     * \param *argv: not used
     * \param *result: a pointer to an array of C doubles: the eigenvalues of the matrix in descending order. Their sum is the sum of the diagonal of the matrix to within rounding, so for a covariance or correlation matrix whose diagonal sums to more than 0, the first divided by xtract_sum() of the array is the share of the total variance that the first principal component explains
     */
    int xtract_principal_variances(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the magnitude-squared coherence of two series: how far each frequency of one is a linear function of the same frequency of the other, from 0 to 1
     *
     * The estimate averages over segments of L elements that overlap by half, L being the length given in argv. Each segment has its mean removed and is weighted by a Hann window. Elements after the last whole segment are not used. The spectrum of a segment is accurate relative to the largest deviation of an element of the segment from the segment's mean, where that deviation is above about 1e-308 times the largest magnitude of an element of the series. A smaller one may lose digits or be taken as 0. Where one element of a segment is far from the others, the coherence has fewer correct digits: its error grows in proportion to the deviation of that element divided by the deviations of the others. The estimate is biased upward, most where the true coherence is 0, and less with more segments (Carter, Knapp and Nuttall 1973)
     *
     * \param *ctx: a pointer to a context created for at least N elements
     * \param *data: a pointer to the first element in an array of doubles comprising two series of equal length: the first series in the first N/2 elements, the second in the second N/2 elements
     * \param N: the total number of elements in the array pointed to by *data (twice the series length), even and at least 3 * L, so that each series holds two segments
     * \param *argv: a pointer to a ptrdiff_t: the segment length L, a power of two of at least 2
     * \param *result: a pointer to an array of L/2 doubles: the coherence at the frequencies k * samplerate / L for k from 0 to L/2 - 1, the frequencies of the coefficients xtract_magnitude_spectrum() gives for the spectrum of L elements. Each segment has its mean removed, so the value at k = 0 comes from what the window spreads there from k = 1. A frequency at which either series has no power is 0, and when that is so at every frequency there is no result
     */
    int xtract_coherence(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** @} */

#ifdef __cplusplus
}
#endif

#endif
