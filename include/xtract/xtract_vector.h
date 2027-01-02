/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2006 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

/** \file xtract_vector.h: declares functions that extract a feature as a vector from an input vector */

#ifndef XTRACT_VECTOR_H
#define XTRACT_VECTOR_H

#include "xtract_context.h"

#ifdef __cplusplus
extern "C"
{
#endif

    /**
     * \defgroup vector Vector extraction functions
     *
     * Functions that extract a feature as a vector from an input vector
     *
     * @{
     */

    /** \brief Extract the complex spectrum of a vector: the discrete Fourier transform of its elements, divided by N
     *
     * \param *ctx: a pointer to a context created for at least N elements
     * \param *data: a pointer to the first element in an array of doubles representing an audio vector
     * \param N: the number of array elements to be considered, a power of two of at least 2
     * \param *argv: NULL. The kind of spectrum is the choice of the function that takes the complex spectrum: xtract_magnitude_spectrum(), xtract_power_spectrum(), xtract_log_spectrum() or xtract_phase_spectrum()
     * \param *result: a pointer to an array of N doubles: the real parts of the N/2 bins and then their imaginary parts. Bin m is from DC at m = 0 to the bin below the Nyquist bin, and its frequency is m * samplerate / N. The phase of a bin is in the convention where a cosine centred on it has phase 0 and a sine -pi/2, on every platform, and the imaginary part of the DC bin is 0
     *
     * The magnitude of a bin is that of the transform divided by N, so that for data from -1 to 1 it is from 0 to 1. xtract_magnitude_spectrum(), xtract_power_spectrum(), xtract_log_spectrum() and xtract_phase_spectrum() take this array, and the transform is computed once whichever of them a caller needs. xtract_nyquist_coefficient() gives the Nyquist bin, and xtract_spectrum_with_nyquist() puts it after the bins of this array.
     */
    int xtract_spectrum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the complex spectrum that holds the Nyquist bin: the bins of a complex spectrum, then the Nyquist bin
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of N doubles representing a complex spectrum, as the *result of xtract_spectrum() gives it
     * \param N: the number of elements of the complex spectrum, at least 2 and even
     * \param *argv: a pointer to a double representing the Nyquist coefficient of the vector that the spectrum is of, as xtract_nyquist_coefficient() gives it for the array that xtract_spectrum() was given
     * \param *result: a pointer to an array of N + 2 doubles: the real parts of N/2 + 1 bins and then their imaginary parts. The first N/2 bins are those of *data. The last is the Nyquist bin, at half the sample rate: its real part is the coefficient and its imaginary part is 0
     *
     * xtract_magnitude_spectrum(), xtract_power_spectrum(), xtract_log_spectrum() and xtract_phase_spectrum() take this array of N + 2 doubles with the bin spacing of the spectrum it was made from, and the last coefficient each gives is that of the Nyquist bin.
     */
    int xtract_spectrum_with_nyquist(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the magnitude spectrum from a complex spectrum
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of N doubles representing a complex spectrum, as the *result of xtract_spectrum() or of xtract_spectrum_with_nyquist() gives it
     * \param N: the number of elements of the complex spectrum, at least 2 and even
     * \param *argv: a pointer to a double representing the bin spacing in Hz, the sample rate divided by the size of the transform the spectrum is of, finite and above 0
     * \param *result: a pointer to an array of N doubles: the magnitudes of the N/2 bins, then the frequency of each, bin m at m times the bin spacing
     */
    int xtract_magnitude_spectrum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the power spectrum from a complex spectrum
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of N doubles representing a complex spectrum, as the *result of xtract_spectrum() or of xtract_spectrum_with_nyquist() gives it
     * \param N: the number of elements of the complex spectrum, at least 2 and even
     * \param *argv: a pointer to a double representing the bin spacing in Hz, the sample rate divided by the size of the transform the spectrum is of, finite and above 0
     * \param *result: a pointer to an array of N doubles: the squared magnitudes of the N/2 bins, then the frequency of each, bin m at m times the bin spacing
     */
    int xtract_power_spectrum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the log spectrum from a complex spectrum
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of N doubles representing a complex spectrum, as the *result of xtract_spectrum() or of xtract_spectrum_with_nyquist() gives it
     * \param N: the number of elements of the complex spectrum, at least 2 and even
     * \param *argv: a pointer to a double representing the bin spacing in Hz, the sample rate divided by the size of the transform the spectrum is of, finite and above 0
     * \param *result: a pointer to an array of N doubles: the log coefficients of the N/2 bins, then the frequency of each, bin m at m times the bin spacing
     *
     * A log coefficient is the natural logarithm of the magnitude of the bin on a scale where a magnitude of 1 gives 1 and a magnitude of DBL_EPSILON or less gives 0. It is never below 0, and is above 1 only for a magnitude above 1.
     */
    int xtract_log_spectrum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the phase spectrum from a complex spectrum
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of N doubles representing a complex spectrum, as the *result of xtract_spectrum() or of xtract_spectrum_with_nyquist() gives it
     * \param N: the number of elements of the complex spectrum, at least 2 and even
     * \param *argv: a pointer to a double representing the bin spacing in Hz, the sample rate divided by the size of the transform the spectrum is of, finite and above 0
     * \param *result: a pointer to an array of N doubles: the phases of the N/2 bins in radians, from -pi to pi and 0 for a bin whose two parts are each 0.0 or -0.0, then the frequency of each, bin m at m times the bin spacing
     */
    int xtract_phase_spectrum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the natural logarithm of each element of a vector, compressed by a factor: ln(1 + lambda * x) (Delboeuf 1873, page 35, equation B; Boeck, Krebs and Schedl 2012, equation 1)
     *
     * Taken of the magnitudes of a spectrum from bin 1, it gives the logarithmic spectral flux of Boeck, Krebs and Schedl (2012, equation 7) as the sum of the rises from one frame to the next: xtract_flux() of the two results with order 1 and XTRACT_POSITIVE_SLOPE
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles, each at least 0 (e.g. the first half of the array pointed to by *result from xtract_magnitude_spectrum() without its first element)
     * \param N: the number of elements to be considered, at least 1
     * \param *argv: a pointer to a double representing the compression factor lambda, finite and above 0
     * \param *result: a pointer to an array of N doubles: ln(1 + lambda * x) of each element x of *data
     */
    int xtract_log(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the Welch estimate of the power spectral density of a series: the mean of the periodograms of segments that overlap by half
     *
     * The estimate averages over segments of L elements that overlap by half, L being the length given in argv. Each segment has its mean removed and is weighted by a Hann window, as xtract_coherence() takes its segments. Elements after the last whole segment are not used. The periodogram of a segment is the squared magnitude of its transform over the sum of the squares of the window (Welch 1967), a density per cycle per sample. A series of uncorrelated elements of variance v has an expected value of v at each k from 2
     *
     * \param *ctx: a pointer to a context created for at least N elements
     * \param *data: a pointer to the first element in an array of doubles representing a series
     * \param N: the number of elements in the array pointed to by *data, at least L
     * \param *argv: a pointer to an array of two doubles: the segment length L, a whole number that is a power of two of at least 2; and the sample rate in Hz, finite and above 0
     * \param *result: a pointer to an array of L doubles: the densities at the L/2 frequencies k * samplerate / L for k from 0 to L/2 - 1, then those frequencies in Hz, the layout xtract_power_spectrum() gives for the spectrum of L elements. Each segment has its mean removed, so the value at k = 0 comes from what the window spreads there from k = 1
     */
    int xtract_welch_spectrum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract autocorrelation from time domain signal using FFT based method
     *
     * \param *ctx: a pointer to a context created for at least N elements
     * \param *data: a pointer to the first element in an array of doubles representing an audio vector
     * \param N: the number of array elements to be considered, a power of two of at least 2
     * \param *argv: a pointer to NULL
     * \param *result: a pointer to an array of N doubles: the autocorrelation of N values from the array pointed to by *data, as xtract_autocorrelation() gives it. Each lag is accurate relative to the value at lag 0, and a lag far smaller than that value may have no correct digit. xtract_autocorrelation() is accurate at each lag relative to the sum of the magnitudes of the products at that lag
     */
    int xtract_autocorrelation_fft(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the cepstrum of a power spectrum through a filterbank: the cosine transform of the natural log of the energy each filter passes
     *
     * Through a mel filterbank the coefficients are the mel frequency
     * cepstral coefficients (MFCC) of Davis and Mermelstein (1980). Through a
     * gammatone filterbank they are the gammatone cepstral coefficients
     * (GFCC) of Valero and Alias (2012), the scheme of the mel coefficients
     * with gammatone filters. Their transform has a scale factor, and the half
     * step on the index of the coefficient where this one has it on the index
     * of the filter.
     * The coefficients of Shao, Srinivasan and Wang (2007), which share the
     * name, take a cube root in place of the log.
     *
     * \param *ctx: a pointer to a context created for at least the larger of N and the filterbank's n_filters elements
     * \param *data: a pointer to the first element in an array of spectral coefficients, each at least 0, the first half of the array pointed to by *result from xtract_power_spectrum(), so that element k is bin k as the filterbank expects. Of a power spectrum that holds the Nyquist bin, pass the coefficients of the bins below it: the filterbank has a gain for bins 0 to N - 1. Davis and Mermelstein, and Rabiner and Juang, define the mel cepstrum on the power spectrum
     * \param N: the number of coefficients, at least 1 and equal to half the N the filterbank was built for
     * \param *argv: a pointer to an xtract_filterbank from xtract_init_mel_filterbank(), xtract_init_gammatone_filterbank() or xtract_init_filterbank(), built for the size of the transform that produced the spectrum
     * \param *result: a pointer to an array of n_filters doubles containing the coefficients c[0] to c[n_filters - 1]: c[i] is the sum over the filters m from 1 of the log energy of filter m, as xtract_log_filterbank_energies() gives it, times cos(pi i (m - 1/2) / n_filters), with no scale factor. c[0] is the sum of the log energies; Davis and Mermelstein's coefficients are c[1] onward. The array is zeroed with no result when no filter has an energy above 0
     */
    int xtract_filterbank_cepstrum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the energy each filter of a filterbank passes
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of spectral coefficients, each at least 0, the first half of the array pointed to by *result from xtract_power_spectrum(), so that element k is bin k as the filterbank expects. Of a power spectrum that holds the Nyquist bin, pass the coefficients of the bins below it: the filterbank has a gain for bins 0 to N - 1
     * \param N: the number of coefficients, at least 1 and equal to half the N the filterbank was built for
     * \param *argv: a pointer to an xtract_filterbank from xtract_init_mel_filterbank(), xtract_init_gammatone_filterbank() or xtract_init_filterbank(), built for the size of the transform that produced the spectrum
     * \param *result: a pointer to an array of n_filters doubles containing the energy of each filter: the sum over the bins at which the filter has a gain other than 0 of the gain times the coefficient of the bin, in the unit of the coefficients. A filter that passes no bin has an energy of 0
     */
    int xtract_filterbank_energies(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the natural log of the energy each filter of a filterbank passes, the step of xtract_filterbank_cepstrum() before the cosine transform
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of spectral coefficients, each at least 0, the first half of the array pointed to by *result from xtract_power_spectrum(), so that element k is bin k as the filterbank expects. Of a power spectrum that holds the Nyquist bin, pass the coefficients of the bins below it: the filterbank has a gain for bins 0 to N - 1
     * \param N: the number of coefficients, at least 1 and equal to half the N the filterbank was built for
     * \param *argv: a pointer to an xtract_filterbank from xtract_init_mel_filterbank(), xtract_init_gammatone_filterbank() or xtract_init_filterbank(), built for the size of the transform that produced the spectrum
     * \param *result: a pointer to an array of n_filters doubles containing the natural log of the energy of each filter, as xtract_filterbank_energies() gives it. An energy below DBL_EPSILON times the largest energy of the filters counts as that. The array is zeroed with no result when no filter has an energy above 0
     */
    int xtract_log_filterbank_energies(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the entropy of the complex bins each filter of a filterbank passes
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a complex spectrum, the *result of xtract_spectrum() itself, which has no Nyquist bin, so that element k is bin k as the filterbank expects: the first N/2 elements are the real parts of the bins from DC upward and the next N/2 their imaginary parts
     * \param N: the number of array elements to be considered (the whole complex spectrum; N/2 frequency bins are processed), at least 2 and even, and equal to the N the filterbank was built for
     * \param *argv: a pointer to an xtract_filterbank from xtract_init_mel_filterbank() or xtract_init_filterbank(), built for the size of the transform that produced the spectrum
     * \param *result: a pointer to an array of n_filters elements containing the entropy of each band. A determinant below DBL_EPSILON times the largest determinant of the bands counts as that, as does a band of a single bin or of bins on one line through 0, whose determinant is 0. A band that no bin passes is 0. The array is zeroed with no result when no band has a determinant above 0
     *
     * Each filter band's complex coefficients are modelled as a zero-mean bivariate (real, imaginary) Gaussian, as Camarena-Ibarrola and Chavez (2006) define the spectral entropy of a band, and the band's value is that distribution's differential entropy, H = ln(2*pi*e) + (1/2)ln(det of the 2x2 covariance). The covariance is taken over the bins the filter passes, each coefficient multiplied by the filter's gain at its bin, and divided by their number. Rincon et al. (2013) apply it to the bands of a mel filterbank and name the result MEL-MBSES
     */
    int xtract_filterbank_entropies(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the centroid of the band each filter of a filterbank passes
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles representing the spectrum of an audio vector: N/2 amplitudes, each at least 0, followed by N/2 frequencies, the array pointed to by *result from xtract_magnitude_spectrum() given the *result of xtract_spectrum() itself, so that element k is bin k as the filterbank expects
     * \param N: the size of the array pointed to by *data, at least 2 and even, and equal to the N the filterbank was built for
     * \param *argv: a pointer to an xtract_filterbank from xtract_init_mel_filterbank() or xtract_init_filterbank(), built for the size of the transform that produced the spectrum
     * \param *result: a pointer to an array of n_filters doubles containing the spectral band centroids, in the unit of the frequencies: for each filter, the mean of the frequencies weighted by the filter's gains times the amplitudes, or XTRACT_EMPTY_FREQUENCY for a filter that passes no amplitude. Every element is XTRACT_EMPTY_FREQUENCY with no result when no filter passes an amplitude. With magnitudes this is the centroid of Paliwal (1997) on the power spectrum raised to 0.5, and with powers raised to 1
     *
     * Note: the *result of xtract_peak_spectrum() or xtract_harmonic_spectrum() may be passed in for the interpolated peak frequencies.
     */
    int xtract_spectral_subband_centroids(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the discrete cosine transform of a time domain signal: the DCT-II, with no scale factor
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles representing an audio vector
     * \param N: the number of array elements to be considered, at least 1
     * \param *argv: a pointer to a cosine table from xtract_init_dct(), made for N, or NULL. Both give the same result but the table avoids the need to recompute the cosines on each call
     * \param *result: a pointer to an array of at least N doubles to receive the DCT coefficients
     */
    int xtract_dct(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract autocorrelation from time domain signal using time-domain autocorrelation technique
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles representing an audio vector
     * \param N: the number of array elements to be considered, at least 1
     * \param *argv: a pointer to NULL
     * \param *result: a pointer to an array of N doubles: the autocorrelation of N values from the array pointed to by *data, which is, for each lag from 0 to N - 1, the sum of the products of the elements that lag apart, divided by N. The mean is not removed
     */
    int xtract_autocorrelation(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract Average Magnitude Difference Function from time domain signal
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles representing an audio vector
     * \param N: the number of array elements to be considered, at least 1
     * \param *argv: a pointer to NULL
     * \param *result: the AMDF of N values from the array pointed to by *data: for each lag from 0 to N - 1, the sum of the magnitudes of the differences between the elements that lag apart, divided by N
     */
    int xtract_amdf(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract Average Squared Difference Function from time domain signal
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles representing an audio vector
     * \param N: the number of array elements to be considered, at least 1
     * \param *argv: a pointer to NULL
     * \param *result: the ASDF of N values from the array pointed to by *data: for each lag from 0 to N - 1, the sum of the squared differences between the elements that lag apart, divided by N
     */
    int xtract_asdf(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract Bark band coefficients: the sum of the spectral coefficients in each Bark band, which is the energy of the band when the coefficients are the power of each bin (Johnston 1988, section IV-A-1)
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles representing the power of each bin of a spectrum, at least 0 (e.g. the first half of the array pointed to by *result from xtract_power_spectrum()), element k being bin k as the band limits expect. Given magnitudes, each coefficient is the sum of the magnitudes in its band
     * \param N: the number of coefficients, at least 1: half the size of the transform the band limits were made for, or one more when the spectrum holds the Nyquist bin, which the last band then takes
     * \param *argv: a pointer to an array of XTRACT_BARK_BANDS ptrdiff_t representing the limits of each bark band, obtained by calling xtract_init_bark() with the transform size; each limit must be at least 0 and no lower than the one before it
     * \param *result: a pointer to an array of XTRACT_BARK_BANDS doubles containing the resultant bark coefficients, the sum of the coefficients in each band
     *
     * The limits array pointed to by *argv must be obtained by first calling xtract_init_bark
     *
     */
    int xtract_bark_coefficients(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the amplitude and frequency of spectral peaks from a magnitude spectrum
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to an array of size N containing N magnitude or power coefficients: the first half of the array pointed to by *result from xtract_magnitude_spectrum(), so that coefficient n is bin n and the reported frequencies follow that layout
     * \param N: the size of the input array, at least 1 (note: it is assumed that enough memory has been allocated for an output array twice the size)
     * \param *argv: a pointer to an array of doubles, the first representing the bin spacing in Hz, the sample rate divided by the size of the transform the spectrum is of, finite and above 0, the second representing the peak threshold as a percentage of the largest coefficient from bin 1, from 0 to 100
     * \param *result: a pointer to an array of size N * 2 containing N magnitude or power coefficients and N bin frequencies. A peak is an element from bin 1 to N - 2 above both its neighbours and at least the threshold. Its frequency is that of the vertex of the parabola through the logarithms of it and its neighbours (Smith and Serra 1987), where a coefficient below DBL_EPSILON times the largest coefficient counts as that, and its amplitude is that of the vertex of the parabola through the three coefficients. A peak that is itself no more than DBL_EPSILON times the largest coefficient has the frequency of its bin. Every other element is empty: its coefficient is 0 and its frequency is XTRACT_EMPTY_FREQUENCY. A spectrum with no peak has no result
     *
     */
    int xtract_peak_spectrum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the harmonic spectrum from a spectrum: one element for each harmonic of a fundamental. The harmonic number of an element is the whole number nearest to its frequency divided by the fundamental. A harmonic takes the largest local maximum among its elements whose quotient is within a threshold of the harmonic number, or the lowest in frequency of those that are equally large, with the amplitude and frequency xtract_peak_spectrum() gives a peak. A harmonic with no such local maximum takes the element nearest in frequency to the harmonic, or the lower of two that are equally near
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles representing the spectrum of an audio vector (e.g. *result from xtract_magnitude_spectrum()). It is expected that the first half of the array pointed to by *data will contain the coefficient of each bin, at least 0, and the second half will contain the respective frequencies. The first frequency must be at least 0, and every other frequency finite and greater than the one before it
     * \param N: the size of the array pointed to by *data, at least 2 and even
     * \param *argv: a pointer to an array containing the fundamental (f0) of the spectrum, finite and at least 0, and a threshold (t) where 0<=t<=1.0, and t determines the distance from the harmonic number within which a local maximum can be considered harmonic. A fundamental of 0 gives no result, as does one for which a harmonic below the highest has no element nearest to it (e.g. a fundamental lower than the spacing of the bins) or for which no harmonic lies among the elements
     * \param *result: a pointer to an array of size N containing N/2 magnitude coefficients and N/2 frequencies. A harmonic has the element it took in *data, and every other element is empty: its coefficient is 0 and its frequency is XTRACT_EMPTY_FREQUENCY, as every element is when there is no result. Every harmonic from the first to the highest that lies among the elements has one, the highest being the last whose frequency is no more than half the spacing of the elements above the last element
     */
    int xtract_harmonic_spectrum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the linear prediction coefficients of an autocorrelation by the Levinson-Durbin recursion: the coefficients a[1] to a[p] of the inverse filter A(z) = 1 + a[1] z^-1 + ... + a[p] z^-p, so that each value is predicted as minus the sum of a[k] times the value k steps before
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: N autocorrelation values from lag 0, e.g. the data pointed to by *result from xtract_autocorrelation()
     * \param N: the number of autocorrelation values to be considered, at least 2; the order p is N - 1
     * \param *argv: a pointer to NULL
     * \param *result: the p reflection coefficients followed by the p prediction coefficients a[1] to a[p]; the prediction error is not returned. All are 0 with no result when the prediction error is 0 or below before the last coefficient, as for a series that fewer coefficients predict exactly or a sequence that no series has as its autocorrelation
     *
     * An array of size 2 * (N - 1) must be allocated, and *result must point to its first element.
     */
    int xtract_lpc(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the cepstrum of an all-pole model 1 / A(z) from the coefficients of A(z) = 1 + a[1] z^-1 + ... + a[p] z^-p, as xtract_lpc() gives them
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to an array of N doubles: a gain term followed by the p LPC coefficients a[1] to a[p], e.g. one element followed by the second half of the array pointed to by *result from xtract_lpc(). The gain term is not read
     * \param N: the size of the array pointed to by *data, one more than the number of LPC coefficients p, at least 2
     * \param *argv: a pointer to a ptrdiff_t representing the order (Q) of the result vector, from 1 to XTRACT_MAX_LENGTH. According to Rabiner and Juang the recommended ratio is Q ~ (3/2)p where p is the number of LPC coefficients and Q > p; XTRACT_LPCC_CEPSTRUM_ORDER(p) computes this value.
     * \param *result: a pointer to an array containing the cepstral coefficients c[1] to c[Q]; c[0], the log of the gain, is not computed.
     *
     * An array of size Q must be allocated, and *result must point to its first element.
     *
     */
    int xtract_lpcc(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract subbands from a spectrum
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to an array of size N containing N magnitude, power or log coefficients. (e.g. the first half of the array pointed to by *result from xtract_magnitude_spectrum().
     * \param N: the number of elements from the array pointed to by *data to be considered, at least 1
     * \param *argv: A pointer to an array of four ptrdiff_t. The first represents the \a scalar extraction function to applied to each subband e.g. XTRACT_SUM or XTRACT_MEAN, one of the features listed below; the second represents the number of subbands required, from 1 to XTRACT_MAX_LENGTH; the third represents the frequency scale to be used for the subband bounds as defined in the enumeration xtract_subband_scales_ (libxtract.h). The fourth represents the start point of the subbands as a location in the input array as pointed to by *data (e.g. a value of 5 would start the subband extraction at bin 5), from 0 to N - 1. More linear bands than there are bins after the start, or an octave start of 0, gives a band of no bins and is an argument error
     * \param *result: A pointer to an array containing the resultant subband values. The calling function is responsible for allocating and freeing memory for *result. xtract_subbands() assumes that at least argv[1] * sizeof(double) bytes have been allocated. If the requested number of bands extends the subband range beyond N, then the remaining bands will be set to 0. When the feature has no result for a band, as XTRACT_HIGHEST_VALUE has none for a band of NaNs, there is no result and every band is 0. If the array pointed to by *result has more than argv[1] elements, the superfluous elements will be unchanged.
     *
     * xtract_subbands() divides a spectrum into subbands and applies the function given by argv[0] to the values in each subband to give a 'reduced' representation of the spectrum as *result
     *
     * Specifying XTRACT_OCTAVE_SUBBANDS will extract subbands at each octave from the start bin until argv[1] is reached or N is reached
     * Specifying XTRACT_LINEAR_SUBBANDS will extract argv[1] equal sized subbands from the start bin, each of (N - start) / argv[1] bins rounded down; the bins left over at the end are not used. An octave band that would extend past N is 0
     *
     *
     * argv[0] must be a feature that reduces a plain vector to one scalar in the unit of the vector with a NULL argv: XTRACT_MEAN, XTRACT_SUM, XTRACT_HIGHEST_VALUE or XTRACT_RMS_AMPLITUDE. Any other feature is an argument error. The feature is called on each band with a NULL argv, and its own argument checks apply to the band
     *
     */
    int xtract_subbands(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the sum of a series over a sliding window
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles
     * \param N: the number of elements in the array pointed to by *data, at least the window length
     * \param *argv: a pointer to a ptrdiff_t holding the window length, at least 1 and at most N
     * \param *result: a pointer to an array of N - window + 1 doubles, one sum per window position, as xtract_sum gives for that window, the first over the first window elements of *data
     */
    int xtract_moving_sum(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the mean of a series over a sliding window
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles
     * \param N: the number of elements in the array pointed to by *data, at least the window length
     * \param *argv: a pointer to a ptrdiff_t holding the window length, at least 1 and at most N
     * \param *result: a pointer to an array of N - window + 1 doubles, one mean per window position, as xtract_mean gives for that window, the first over the first window elements of *data
     */
    int xtract_moving_average(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the variance of a series over a sliding window
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles
     * \param N: the number of elements in the array pointed to by *data, at least the window length
     * \param *argv: a pointer to a ptrdiff_t holding the window length, at least 2 and at most N
     * \param *result: a pointer to an array of N - window + 1 doubles, one sample variance (with Bessel's correction) per window position, as xtract_variance gives for that window, the first over the first window elements of *data
     */
    int xtract_moving_variance(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the standard deviation of a series over a sliding window
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles
     * \param N: the number of elements in the array pointed to by *data, at least the window length
     * \param *argv: a pointer to a ptrdiff_t holding the window length, at least 2 and at most N
     * \param *result: a pointer to an array of N - window + 1 doubles, one sample standard deviation per window position, the square root of what xtract_moving_variance gives
     */
    int xtract_moving_standard_deviation(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the largest value of a series over a sliding window
     *
     * \param *ctx: a pointer to a context created for at least N elements
     * \param *data: a pointer to the first element in an array of doubles
     * \param N: the number of elements in the array pointed to by *data, at least the window length
     * \param *argv: a pointer to a ptrdiff_t holding the window length, at least 1 and at most N
     * \param *result: a pointer to an array of N - window + 1 doubles, one maximum per window position, the first over the first window elements of *data, every NaN left out, and NaN for a window of only NaNs
     */
    int xtract_moving_max(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the smallest value of a series over a sliding window
     *
     * \param *ctx: a pointer to a context created for at least N elements
     * \param *data: a pointer to the first element in an array of doubles
     * \param N: the number of elements in the array pointed to by *data, at least the window length
     * \param *argv: a pointer to a ptrdiff_t holding the window length, at least 1 and at most N
     * \param *result: a pointer to an array of N - window + 1 doubles, one minimum per window position, the first over the first window elements of *data, every NaN left out, and NaN for a window of only NaNs
     */
    int xtract_moving_min(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the exponentially weighted moving average of a series
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles
     * \param N: the number of elements in the array pointed to by *data, at least 1
     * \param *argv: a pointer to a double holding the smoothing factor, the weight given to each new element, between 0 and 1 inclusive; 0 keeps every average at the first element when every element differs from it by a finite amount
     * \param *result: a pointer to an array of N doubles, one average per element of *data, the first equal to the first element
     */
    int xtract_ewma_average(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the exponentially weighted moving variance of a series about its exponentially weighted moving average
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles
     * \param N: the number of elements in the array pointed to by *data, at least 1
     * \param *argv: a pointer to a double holding the smoothing factor, the weight given to each new element, between 0 and 1 inclusive
     * \param *result: a pointer to an array of N doubles, one variance per element of *data, the first being 0: the variance about the average with the exponential weights, which sum to 1, and no correction for bias
     */
    int xtract_ewma_variance(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the spectral contrast of a spectrum: in each of a set of octave bands, the natural log of the ratio of the mean of the band's largest coefficients to the mean of its smallest
     *
     * \param *ctx: a pointer to a context created for at least N elements
     * \param *data: a pointer to the first element in an array of doubles containing N/2 magnitude/power coefficients, each at least 0, followed by N/2 bin frequencies in Hz, e.g. the *result from xtract_magnitude_spectrum()
     * \param N: the size of the array pointed to by *data, at least 2 and even
     * \param *argv: a pointer to an array of three doubles: the number of octave bands, a whole number from 1 to XTRACT_MAX_LENGTH; the lower edge of the first octave band in Hz, finite and above 0; and the fraction of a band's bins averaged at each end, from 0 to 1, at least one bin being averaged whatever the fraction. Five octave bands from 200 Hz with a fraction of 0.02, the descriptor's defaults, give the six bands of Jiang et al. (2002) at a sample rate of 16 kHz; xtract_spectral_valleys() gives their valleys, the logs of the means of the smallest coefficients
     * \param *result: a pointer to an array of argv[0] + 1 doubles: the contrast of the bins below the first edge, then of each octave band from that edge, the last band running to the highest bin frequency. The array is zeroed with no result when a band contains no bin or the mean of its smallest coefficients is 0
     */
    int xtract_spectral_contrast(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the spectral valleys of a spectrum: in each of a set of octave bands, the natural log of the mean of the band's smallest coefficients
     *
     * \param *ctx: a pointer to a context created for at least N elements
     * \param *data: a pointer to the first element in an array of doubles containing N/2 magnitude/power coefficients, each at least 0, followed by N/2 bin frequencies in Hz, e.g. the *result from xtract_magnitude_spectrum()
     * \param N: the size of the array pointed to by *data, at least 2 and even
     * \param *argv: a pointer to an array of three doubles, as xtract_spectral_contrast() takes them: the number of octave bands, a whole number from 1 to XTRACT_MAX_LENGTH; the lower edge of the first octave band in Hz, finite and above 0; and the fraction of a band's bins averaged, from 0 to 1, at least one bin being averaged whatever the fraction. The contrasts of xtract_spectral_contrast() and these valleys are together the raw spectral contrast feature of Jiang et al. (2002), and the contrast of a band plus its valley is its peak, the log of the mean of its largest coefficients
     * \param *result: a pointer to an array of argv[0] + 1 doubles: the valley of the bins below the first edge, then of each octave band from that edge, the last band running to the highest bin frequency. The array is zeroed with no result when a band contains no bin or the mean of its smallest coefficients is 0
     */
    int xtract_spectral_valleys(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the chroma of a spectrum: the coefficients of the bins nearest each of the twelve pitch classes summed and scaled so that the largest class is 1
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles containing N/2 power coefficients, each at least 0, followed by N/2 bin frequencies in Hz, e.g. the *result from xtract_power_spectrum(), as Fujishima (1999) sums the energy in each class
     * \param N: the size of the array pointed to by *data, at least 2 and even
     * \param *argv: a pointer to an array of three finite doubles: the frequency of A4 in Hz, above 0; the lowest bin frequency included, at least 0, with 0 including every bin above 0 Hz; and the highest bin frequency included, with 0 including every bin above the lowest, and otherwise greater than the lowest. The 440 Hz, 0 and 0 the descriptor gives as defaults are applied only when passed
     * \param *result: a pointer to an array of XTRACT_PITCH_CLASSES doubles, the first for C and the last for B, each from the bins whose frequency rounds to that pitch class in any octave, scaled to a maximum of 1. The array is zeroed with no result when no included bin has a coefficient above 0; bins at or below 0 Hz and bins at an infinite frequency are never included
     *
     * \note For pitch classes from constant-Q bands, which resolve the semitones of the low octaves that the bins of xtract_spectrum() merge, pass the *result of xtract_cqt() with N twice its number of bands, its band magnitudes squared and its band frequencies kept
     */
    int xtract_chroma(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the constant-Q spectrum of a complex spectrum: the magnitude in each band of a kernel from xtract_init_cqt(), followed by the band centre frequencies
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a complex spectrum, the *result of xtract_spectrum() itself, which has no Nyquist bin: the first N/2 elements are the real parts of the bins from DC upward and the next N/2 their imaginary parts
     * \param N: the number of array elements to be considered, at least 2 and even, and equal to the N the kernel was built for
     * \param *argv: a pointer to an xtract_cqt_kernel from xtract_init_cqt()
     * \param *result: a pointer to an array of twice the kernel's n_bins doubles: the n_bins band magnitudes, on the scale of the magnitudes of the bins, followed by the band centre frequencies in Hz. This is the layout of the *result of xtract_magnitude_spectrum(), so it can be passed on to xtract_chroma(), xtract_spectral_contrast() and the other functions that take a spectrum with its frequencies
     */
    int xtract_cqt(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the level of each element of an input vector on a scale of equal steps between two bounds
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles
     * \param N: the number of elements to be considered, at least 1
     * \param *argv: a pointer to an array of three doubles: the lower bound and the upper bound, each finite and the upper not below the lower, such as the smallest and largest elements of the vector, which is where the descriptor of this feature takes them from xtract_lowest_value() and xtract_highest_value(); and the number of levels, a whole number from 1 to 2147483647
     * \param *result: a pointer to an array of N doubles: for each element the whole number of its level, from 0 to one less than the number of levels. The range between the bounds is divided into that many steps of equal width, and an element takes the number of the step it falls in, to within rounding at the edge of a step. An element at or below the lower bound is at level 0, and any other element at or above the upper bound is at the highest level, so an element equal to both of two equal bounds is at level 0. An element that is NaN gives NaN
     */
    int xtract_quantise(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief Extract the fraction of the elements of an input vector at each level
     *
     * \param *ctx: a pointer to a context, or NULL
     * \param *data: a pointer to the first element in an array of doubles, each a whole number from 0 to one less than the number of levels, as xtract_quantise() gives them
     * \param N: the number of elements to be considered, at least 1
     * \param *argv: a pointer to a ptrdiff_t, the number of levels, from 1 to XTRACT_MAX_LENGTH
     * \param *result: a pointer to an array of doubles, one per level: the number of elements at that level divided by N, so that the array sums to 1 within rounding. It is not written when an element is not a whole number or is outside the levels, which is an argument error
     */
    int xtract_histogram(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);
    /** @} */

#ifdef __cplusplus
}
#endif

#endif
