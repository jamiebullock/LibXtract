/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <stdlib.h>

#include "xtract/libxtract.h"
#include "xtract/xtract_scalar.h"

#include "verify.h"

#define SCALAR_HARNESS(feature, length)                                    \
    void verify_##feature(void)                                            \
    {                                                                      \
        const ptrdiff_t N = length;                                        \
        double *data = nondet_doubles(N);                                  \
        double *argv = nondet_doubles(XTRACT_MAXARGS);                     \
        double result;                                                     \
                                                                           \
        (void)xtract_##feature(NULL, data, N, nondet_argv(argv), &result); \
        free(data);                                                        \
        free(argv);                                                        \
    }

SCALAR_HARNESS(mean, nondet_length())
SCALAR_HARNESS(variance, nondet_length())
SCALAR_HARNESS(standard_deviation, nondet_length())
SCALAR_HARNESS(average_deviation, nondet_length())
SCALAR_HARNESS(median, nondet_length())
SCALAR_HARNESS(median_absolute_deviation, nondet_length())
SCALAR_HARNESS(hjorth_activity, nondet_length())
SCALAR_HARNESS(hjorth_mobility, nondet_length())
SCALAR_HARNESS(hjorth_complexity, nondet_length())
SCALAR_HARNESS(time_reversal_asymmetry, nondet_length())
SCALAR_HARNESS(spectral_entropy, nondet_length())
SCALAR_HARNESS(petrosian_fractal_dimension, nondet_length())
SCALAR_HARNESS(katz_fractal_dimension, nondet_length())
SCALAR_HARNESS(higuchi_fractal_dimension, nondet_length())
SCALAR_HARNESS(permutation_entropy, nondet_small_length())
SCALAR_HARNESS(lempel_ziv_complexity, nondet_small_length())
SCALAR_HARNESS(sample_entropy, nondet_small_length())
SCALAR_HARNESS(approximate_entropy, nondet_small_length())
SCALAR_HARNESS(periodicity, nondet_small_length())
SCALAR_HARNESS(signal_confidence, nondet_small_length())
SCALAR_HARNESS(decay_rate, nondet_length())
SCALAR_HARNESS(temporal_centroid, nondet_length())
SCALAR_HARNESS(max_position, nondet_length())
SCALAR_HARNESS(min_position, nondet_length())
SCALAR_HARNESS(peak_asymmetry, nondet_length())
SCALAR_HARNESS(nyquist_coefficient, nondet_length())
SCALAR_HARNESS(skewness, nondet_length())
SCALAR_HARNESS(kurtosis, nondet_length())
SCALAR_HARNESS(spectral_variance, nondet_length())
SCALAR_HARNESS(spectral_standard_deviation, nondet_length())
SCALAR_HARNESS(spectral_skewness, nondet_length())
SCALAR_HARNESS(spectral_kurtosis, nondet_length())
SCALAR_HARNESS(spectral_centroid, nondet_length())
SCALAR_HARNESS(irregularity_k, nondet_length())
SCALAR_HARNESS(irregularity_j, nondet_length())
SCALAR_HARNESS(tristimulus_1, nondet_small_length())
SCALAR_HARNESS(tristimulus_2, nondet_small_length())
SCALAR_HARNESS(tristimulus_3, nondet_small_length())
SCALAR_HARNESS(smoothness, nondet_length())
SCALAR_HARNESS(zcr, nondet_length())
SCALAR_HARNESS(rolloff, nondet_length())
SCALAR_HARNESS(loudness, nondet_length())
SCALAR_HARNESS(flatness, nondet_length())
SCALAR_HARNESS(flatness_db, nondet_length())
SCALAR_HARNESS(tonality, nondet_length())
SCALAR_HARNESS(crest, nondet_length())
SCALAR_HARNESS(rms_amplitude, nondet_length())
SCALAR_HARNESS(power_mean, nondet_length())
SCALAR_HARNESS(spectral_inharmonicity, nondet_length())
SCALAR_HARNESS(odd_even_ratio, nondet_length())
SCALAR_HARNESS(sharpness, nondet_small_length())
SCALAR_HARNESS(spectral_slope, nondet_length())
SCALAR_HARNESS(lowest_value, nondet_length())
SCALAR_HARNESS(highest_value, nondet_length())
SCALAR_HARNESS(sum, nondet_length())
SCALAR_HARNESS(nonzero_count, nondet_length())
SCALAR_HARNESS(hps, nondet_small_length())
SCALAR_HARNESS(f0, nondet_length())
SCALAR_HARNESS(mcleod_f0, nondet_small_length())
SCALAR_HARNESS(wavelet_f0, nondet_small_length())
SCALAR_HARNESS(midicent, nondet_length())
SCALAR_HARNESS(peak, nondet_length())

void verify_noisiness(void)
{
    const ptrdiff_t N = nondet_length();
    double *data = nondet_doubles(N);
    double *argv = nondet_doubles(XTRACT_MAXARGS);
    double result;

    /* CBMC's conversion check refuses a double of exactly PTRDIFF_MIN, which
     * ptrdiff_t holds */
    __CPROVER_assume(argv[2] != (double)PTRDIFF_MIN);
    (void)xtract_noisiness(NULL, data, N, nondet_argv(argv), &result);
    free(data);
    free(argv);
}

void verify_failsafe_f0(void)
{
    const ptrdiff_t N = nondet_length();
    double *data = nondet_doubles(N);
    double *argv = nondet_doubles(XTRACT_MAXARGS);
    double result;

    stub_any_sqrt = 1;
    (void)xtract_failsafe_f0(NULL, data, N, nondet_argv(argv), &result);
    free(data);
    free(argv);
}
