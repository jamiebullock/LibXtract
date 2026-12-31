/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2006 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

/** \file xtract_delta.h: declares functions that scalar or vector value from 2 or more input vectors */

#ifndef XTRACT_DELTA_H
#define XTRACT_DELTA_H

#include "xtract_context.h"

#ifdef __cplusplus
extern "C"
{
#endif

    /**
     * \defgroup delta Delta extraction functions
     *
     * Functions that extract a scalar or vector value from 2 or more input vectors
     *
     * @{
     */

    /** \brief Extract the spectral flux of two successive frames: the L-p norm of their difference. Over every bin, it is with order 1 the numerator of the spectral dissimilarity of Masri (1996, equation 5.10) and with order 2 the spectral flux of Scheirer and Slaney (1997, section 2). With order 1 and XTRACT_POSITIVE_SLOPE it is the spectral flux of Boeck, Krebs and Schedl (2012, equation 3), and of the results of xtract_log() their logarithmic spectral flux (equation 7)
     *
     * \param *ctx: a pointer to a context created for at least N elements
     * \param *data: a pointer to the first element in an array of doubles comprising two successive spectral frames: the current frame in the first N/2 elements, the previous frame in the second N/2 elements. Boeck, Krebs and Schedl sum over the bins from bin 1, so each frame is the magnitudes of a spectrum from bin 1 (e.g. the first half of the array pointed to by *result from xtract_magnitude_spectrum() without its first element), or the result of xtract_log() of them
     * \param N: the total number of elements in the array pointed to by *data (twice the frame size), at least 2 and even
     * \param *argv: a pointer to an array of two doubles as for xtract_lnorm(): the norm order and the filter type (enumeration xtract_lnorm_filter_types_). XTRACT_POSITIVE_SLOPE counts only the bins that rose from the previous frame, which is the half-wave rectified flux used for onset detection, and XTRACT_NEGATIVE_SLOPE only the bins that fell
     * \param *result: a pointer to a double representing the spectral flux: the L-p norm of the difference between the two frames, or 0 with no result when the filter type selects no bin
     */
    int xtract_flux(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the L-norm of a vector
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles representing the difference between two subsequent frames of output from a vector-based feature e.g. the *result from xtract_difference_vector()
     * \param N: the length of the array pointed to by *data, at least 1
     * \param *argv: a pointer to an array of two doubles: the "norm order", and the filter type determining what values we consider from the difference vector, one of the values of the enumeration xtract_lnorm_filter_types_ (libxtract.h). At an infinite order the norm is the largest magnitude of the values considered
     * \param *result: a pointer to a double representing the norm, in the unit of the elements of *data, or 0 with no result when the filter type selects no element
     *
     */
    int xtract_lnorm(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the attack time of an envelope: the time from the first element that reaches the start fraction of the maximum to the first element from there that reaches the stop fraction. Luce (1963, section 8.1) gives the time from the beginning of a note to 90% of the amplitude of its steady state. The log10 of the interval is the log-attack time of Krimphoff, McAdams and Winsberg (1994) and Peeters (2004); the fractions apply to the values passed, an amplitude or an energy envelope
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles representing an amplitude envelope or any segment with a single peak
     * \param N: the number of elements to be considered, at least 1
     * \param *argv: a pointer to an array of three doubles: the sample rate, finite and above 0; the start fraction of the maximum; and the stop fraction of the maximum, each from 0 to 1
     * \param *result: the attack time of N values from the array pointed to by *data in seconds, or 0 with no result when the maximum is not positive
     */
    int xtract_attack_time(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the decay time of an envelope: the time from its maximum to the first element from the maximum on that is at or below the threshold fraction of the maximum, or to the last element when none is
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles representing an amplitude envelope or any segment with a single peak
     * \param N: the number of elements to be considered, at least 1
     * \param *argv: a pointer to an array of two doubles: the sample rate, finite and above 0; and the threshold fraction of the maximum, from 0 to 1
     * \param *result: the decay time of N values from the array pointed to by *data in seconds, or 0 with no result when the maximum is not positive
     */
    int xtract_decay_time(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the difference between two vectors
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data a pointer to an array representing two distinct vectors, e.g. two successive magnitude spectra.
     * \param N the size of the array pointed to by *data, at least 2 and even
     * \param *argv a pointer to NULL
     * \param *result a pointer to an array of size N / 2 representing the difference between the two input vectors: the first vector minus the second
     *
     * */
    int xtract_difference_vector(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the Kullback-Leibler divergence of the current spectral frame from the previous one, each frame scaled to sum to 1: the directed divergence of the current distribution from the previous one
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles comprising two successive frames of non-negative coefficients, e.g. spectra: the current frame in the first N/2 elements, the previous frame in the second N/2 elements
     * \param N: the total number of elements in the array pointed to by *data (twice the frame size), at least 2 and even
     * \param *argv: not used
     * \param *result: the divergence in nats, at least 0 and 0 for frames that differ only by a gain. Elements that are not positive count as 0. The result is 0 with no result when the current frame has no positive element, or has a positive element where the previous frame has none
     */
    int xtract_kullback_leibler_divergence(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the Itakura-Saito divergence of the current spectral frame from the previous one
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles comprising two successive frames of coefficients of power spectra, each at least 0: the current frame in the first N/2 elements, the previous frame in the second N/2 elements
     * \param N: the total number of elements in the array pointed to by *data (twice the frame size), at least 2 and even
     * \param *argv: not used
     * \param *result: the divergence, summed over the elements, at least 0, 0 for identical frames and unchanged when both frames are scaled by the same gain, or 0 with no result when either frame has an element that is 0 or a NaN, since the divergence is defined on positive coefficients
     */
    int xtract_itakura_saito_divergence(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the modified Kullback-Leibler onset function in Brossier's form of Hainsworth and Macleod's measure: the sum over the frame of the logarithm of 1 plus the ratio of each element to its value in the previous frame, so that an element rising from near silence dominates, an element falling by a large factor adds almost nothing and a gain common to both frames leaves the result almost unchanged while the value in argv is small next to the elements of the previous frame
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles comprising two successive frames of non-negative coefficients, e.g. magnitude spectra: the current frame in the first N/2 elements, the previous frame in the second N/2 elements
     * \param N: the total number of elements in the array pointed to by *data (twice the frame size), at least 2 and even
     * \param *argv: a pointer to a double, the value added to every element of the previous frame before the ratio is taken, finite and at least 0; it bounds the contribution of an element that rises from 0. Brossier uses 1e-6; a suitable value depends on the level of the signal
     * \param *result: the onset function, at least 0 and 0 when the current frame has no positive element; an unchanged positive element adds the logarithm of 2 when the value in argv is 0, and less when it is positive. Elements that are not positive count as 0. The result is 0 with no result when the value in argv is 0 and an element rises from 0
     */
    int xtract_modified_kullback_leibler(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** @} */

#ifdef __cplusplus
}
#endif

#endif
