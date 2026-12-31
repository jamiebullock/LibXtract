/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

/* The dispatch table and the descriptor table, written from src/features.json by the build target "features" */

#include <limits.h>
#include <math.h>
#include <stddef.h>
#include <stdint.h>

#include "xtract/libxtract.h"

#include "xtract_descriptors_private.h"
#include "xtract_macros_private.h"

int (*xtract[])(xtract_context *, const double *, const ptrdiff_t, const void *, double *) =
    {
        xtract_mean,
        xtract_variance,
        xtract_standard_deviation,
        xtract_average_deviation,
        xtract_skewness,
        xtract_kurtosis,
        xtract_spectral_variance,
        xtract_spectral_standard_deviation,
        xtract_spectral_skewness,
        xtract_spectral_kurtosis,
        xtract_spectral_centroid,
        xtract_irregularity_k,
        xtract_irregularity_j,
        xtract_tristimulus_1,
        xtract_tristimulus_2,
        xtract_tristimulus_3,
        xtract_smoothness,
        xtract_zcr,
        xtract_rolloff,
        xtract_loudness,
        xtract_flatness,
        xtract_flatness_db,
        xtract_tonality,
        xtract_crest,
        xtract_noisiness,
        xtract_rms_amplitude,
        xtract_spectral_inharmonicity,
        xtract_odd_even_ratio,
        xtract_sharpness,
        xtract_spectral_slope,
        xtract_lowest_value,
        xtract_highest_value,
        xtract_sum,
        xtract_nonzero_count,
        xtract_hps,
        xtract_f0,
        xtract_failsafe_f0,
        xtract_wavelet_f0,
        xtract_mcleod_f0,
        xtract_midicent,
        xtract_lnorm,
        xtract_flux,
        xtract_attack_time,
        xtract_decay_time,
        xtract_difference_vector,
        xtract_autocorrelation,
        xtract_amdf,
        xtract_asdf,
        xtract_bark_coefficients,
        xtract_peak_spectrum,
        xtract_spectrum,
        xtract_autocorrelation_fft,
        xtract_filterbank_cepstrum,
        xtract_dct,
        xtract_harmonic_spectrum,
        xtract_lpc,
        xtract_lpcc,
        xtract_subbands,
        xtract_log_filterbank_energies,
        xtract_windowed,
        xtract_smoothed,
        xtract_peak,
        xtract_filterbank_entropies,
        xtract_spectral_subband_centroids,
        xtract_moving_sum,
        xtract_moving_average,
        xtract_moving_variance,
        xtract_moving_standard_deviation,
        xtract_moving_max,
        xtract_moving_min,
        xtract_ewma_average,
        xtract_ewma_variance,
        xtract_median,
        xtract_median_absolute_deviation,
        xtract_hjorth_activity,
        xtract_hjorth_mobility,
        xtract_hjorth_complexity,
        xtract_time_reversal_asymmetry,
        xtract_spectral_entropy,
        xtract_petrosian_fractal_dimension,
        xtract_katz_fractal_dimension,
        xtract_higuchi_fractal_dimension,
        xtract_permutation_entropy,
        xtract_lempel_ziv_complexity,
        xtract_sample_entropy,
        xtract_approximate_entropy,
        xtract_periodicity,
        xtract_signal_confidence,
        xtract_decay_rate,
        xtract_temporal_centroid,
        xtract_max_position,
        xtract_min_position,
        xtract_peak_asymmetry,
        xtract_cross_correlation,
        xtract_cross_correlation_lag,
        xtract_kullback_leibler_divergence,
        xtract_itakura_saito_divergence,
        xtract_modified_kullback_leibler,
        xtract_spectral_contrast,
        xtract_chroma,
        xtract_cqt,
        xtract_pearson_correlation,
        xtract_covariance_matrix,
        xtract_correlation_matrix,
        xtract_average_correlation,
        xtract_principal_variances,
        xtract_coherence,
        xtract_grid_moments,
        xtract_grid_central_moments,
        xtract_normalised_moments,
        xtract_hu_moments,
        xtract_quantise,
        xtract_histogram,
        xtract_cooccurrence_matrix,
        xtract_cooccurrence_contrast,
        xtract_cooccurrence_correlation,
        xtract_angular_second_moment,
        xtract_inverse_difference_moment,
        xtract_local_binary_patterns,
        xtract_last_n,
        xtract_magnitude_spectrum,
        xtract_power_spectrum,
        xtract_log_spectrum,
        xtract_phase_spectrum,
        xtract_log,
        xtract_normalised_cross_correlation,
        xtract_nyquist_coefficient,
        xtract_spectrum_with_nyquist,
        xtract_filterbank_energies,
        xtract_spectral_valleys,
        xtract_welch_spectrum,
        xtract_power_mean,
};

static const char *const authors_init_mel_filterbank_style_equal_area_0[] = {"Slaney"};
static const char *const authors_init_mel_filterbank_style_equal_area_1[] = {"Ganchev", "Fakotakis", "Kokkinakis"};
static const xtract_source_t sources_init_mel_filterbank_style_equal_area[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_init_mel_filterbank_style_equal_area_0, 1998, "Auditory Toolbox: A MATLAB Toolbox for Auditory Modeling Work, Version 2", "Interval Research Corporation Technical Report 1998-010", "page 29, the figure of the filters", "https://engineering.purdue.edu/~malcolm/interval/1998-010/AuditoryToolboxTechReport.pdf"},
    {XTRACT_SOURCE_FORMULATION, 3, authors_init_mel_filterbank_style_equal_area_1, 2005, "Comparative evaluation of various MFCC implementations on the speaker verification task", "Proceedings of SPECOM 2005, volume 1, pages 191-194", "section 2.3, equations 17 and 18, here scaled to a peak gain of 1 for the first filter", NULL},
};
static const xtract_named_value_t values_0[] = {
    {"equal_gain", 0, NULL},
    {"equal_area", 2, sources_init_mel_filterbank_style_equal_area},
};
static const char *const authors_init_window_type_gauss_0[] = {"Gabor"};
static const char *const authors_init_window_type_gauss_1[] = {"Harris"};
static const xtract_source_t sources_init_window_type_gauss[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_init_window_type_gauss_0, 1946, "Theory of communication. Part 3: Frequency compression and expansion", "Journal of the Institution of Electrical Engineers - Part III 93(26)", "page 446, the transmission of the window", "doi:10.1049/ji-3-2.1946.0076"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_init_window_type_gauss_1, 1978, "On the use of windows for harmonic analysis with the discrete Fourier transform", "Proceedings of the IEEE 66(1)", "equation 44a, with an alpha of 2.5", "doi:10.1109/PROC.1978.10837"},
};
static const char *const authors_init_window_type_hamming_0[] = {"Tukey"};
static const char *const authors_init_window_type_hamming_1[] = {"Blackman", "Tukey"};
static const xtract_source_t sources_init_window_type_hamming[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_init_window_type_hamming_0, 1950, "The Sampling Theory of Power Spectrum Estimates", "Symposium on Applications of Autocorrelation Analysis to Physical Problems, Woods Hole, Massachusetts, 13-14 June 1949, Office of Naval Research", "equation 3, page 55, the weights 0.23, 0.54 and 0.23", "https://books.google.com/books\?id=-3O4AAAAIAAJ"},
    {XTRACT_SOURCE_FORMULATION, 2, authors_init_window_type_hamming_1, 1958, "The Measurement of Power Spectra from the Point of View of Communications Engineering - Part II", "The Bell System Technical Journal 37(2)", "section B.5, page 502, the third pair", "doi:10.1002/j.1538-7305.1958.tb01530.x"},
};
static const char *const authors_init_window_type_hann_0[] = {"Blackman", "Tukey"};
static const xtract_source_t sources_init_window_type_hann[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_init_window_type_hann_0, 1958, "The Measurement of Power Spectra from the Point of View of Communications Engineering - Part II", "The Bell System Technical Journal 37(2)", "section B.5, page 502, the second pair", "doi:10.1002/j.1538-7305.1958.tb01530.x"},
};
static const char *const authors_init_window_type_bartlett_0[] = {"Bartlett"};
static const xtract_source_t sources_init_window_type_bartlett[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_init_window_type_bartlett_0, 1948, "Smoothing Periodograms from Time-Series with Continuous Spectra", "Nature 161(4096)", "equation 5, the weight 1 - |s|/n", "doi:10.1038/161686a0"},
};
static const char *const authors_init_window_type_triangular_0[] = {"Bartlett"};
static const xtract_source_t sources_init_window_type_triangular[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_init_window_type_triangular_0, 1948, "Smoothing Periodograms from Time-Series with Continuous Spectra", "Nature 161(4096)", "equation 5, the weight 1 - |s|/n, for a triangle whose base is one interval longer than the window", "doi:10.1038/161686a0"},
};
static const char *const authors_init_window_type_bartlett_hann_0[] = {"Ha", "Pearce"};
static const xtract_source_t sources_init_window_type_bartlett_hann[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_init_window_type_bartlett_hann_0, 1989, "A new window and comparison to standard windows", "IEEE Transactions on Acoustics, Speech, and Signal Processing 37(2)", "equation 6", "doi:10.1109/29.21693"},
};
static const char *const authors_init_window_type_blackman_0[] = {"Blackman", "Tukey"};
static const xtract_source_t sources_init_window_type_blackman[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_init_window_type_blackman_0, 1958, "The Measurement of Power Spectra from the Point of View of Communications Engineering - Part II", "The Bell System Technical Journal 37(2)", "section B.5, page 502, the fourth pair", "doi:10.1002/j.1538-7305.1958.tb01530.x"},
};
static const char *const authors_init_window_type_kaiser_0[] = {"Kaiser"};
static const xtract_source_t sources_init_window_type_kaiser[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_init_window_type_kaiser_0, 1963, "Design methods for sampled-data filters", "Proceedings First Allerton Conference on Circuit and System Theory, pages 221-236, as cited in Kaiser (1966), \"Digital Filters\", in Kuo and Kaiser, System Analysis by Digital Computer, equation 7.18, with a parameter of 3 pi", NULL, NULL},
};
static const char *const authors_init_window_type_blackman_harris_92_0[] = {"Harris"};
static const xtract_source_t sources_init_window_type_blackman_harris_92[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_init_window_type_blackman_harris_92_0, 1978, "On the use of windows for harmonic analysis with the discrete Fourier transform", "Proceedings of the IEEE 66(1)", "equation 33 and the coefficients of the 4-term window of -92 dB on page 65", "doi:10.1109/PROC.1978.10837"},
};
static const char *const authors_init_window_type_blackman_harris_67_0[] = {"Harris"};
static const xtract_source_t sources_init_window_type_blackman_harris_67[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_init_window_type_blackman_harris_67_0, 1978, "On the use of windows for harmonic analysis with the discrete Fourier transform", "Proceedings of the IEEE 66(1)", "equation 33 and the coefficients of the 3-term window of -67 dB on page 65", "doi:10.1109/PROC.1978.10837"},
};
static const char *const authors_init_window_type_blackman_harris_61_0[] = {"Harris"};
static const xtract_source_t sources_init_window_type_blackman_harris_61[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_init_window_type_blackman_harris_61_0, 1978, "On the use of windows for harmonic analysis with the discrete Fourier transform", "Proceedings of the IEEE 66(1)", "equation 33 and the coefficients of the 3-term window of -61 dB on page 65", "doi:10.1109/PROC.1978.10837"},
};
static const xtract_named_value_t values_1[] = {
    {"gauss", 2, sources_init_window_type_gauss},
    {"hamming", 2, sources_init_window_type_hamming},
    {"hann", 1, sources_init_window_type_hann},
    {"bartlett", 1, sources_init_window_type_bartlett},
    {"triangular", 1, sources_init_window_type_triangular},
    {"bartlett_hann", 1, sources_init_window_type_bartlett_hann},
    {"blackman", 1, sources_init_window_type_blackman},
    {"kaiser", 1, sources_init_window_type_kaiser},
    {"blackman_harris_92", 1, sources_init_window_type_blackman_harris_92},
    {"blackman_harris_67", 1, sources_init_window_type_blackman_harris_67},
    {"blackman_harris_61", 1, sources_init_window_type_blackman_harris_61},
};
static const xtract_named_value_t values_2[] = {
    {"none", 0, NULL},
    {"positive_slope", 0, NULL},
    {"negative_slope", 0, NULL},
};
static const xtract_named_value_t values_3[XTRACT_FEATURES] = {
    [XTRACT_MEAN] = {"mean", 0, NULL},
    [XTRACT_RMS_AMPLITUDE] = {"rms_amplitude", 0, NULL},
    [XTRACT_HIGHEST_VALUE] = {"highest_value", 0, NULL},
    [XTRACT_SUM] = {"sum", 0, NULL},
};
static const xtract_named_value_t values_4[] = {
    {"octave", 0, NULL},
    {"linear", 0, NULL},
};
static const xtract_named_value_t values_5[] = {
    {"off", 0, NULL},
    {"on", 0, NULL},
};

static const char *const authors_init_mel_filterbank_0[] = {"Davis", "Mermelstein"};
static const char *const authors_init_mel_filterbank_1[] = {"Makhoul", "Cosell"};
static const char *const authors_init_mel_filterbank_2[] = {"Rabiner", "Juang"};
static const char *const authors_init_mel_filterbank_3[] = {"Young", "Evermann", "Gales", "Hain", "Kershaw", "Liu", "Moore", "Odell", "Ollason", "Povey", "Valtchev", "Woodland"};
static const xtract_source_t sources_init_mel_filterbank[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_init_mel_filterbank_0, 1980, "Comparison of parametric representations for monosyllabic word recognition in continuously spoken sentences", "IEEE Transactions on Acoustics, Speech, and Signal Processing 28(4)", "figure 1", "doi:10.1109/TASSP.1980.1163420"},
    {XTRACT_SOURCE_FORMULATION, 2, authors_init_mel_filterbank_1, 1976, "LPCW: An LPC vocoder with linear predictive spectral warping", "Proceedings of ICASSP 1976, volume 1", "equation 3, page 467, the mel scale, printed as 2595 times the logarithm to base 10", "doi:10.1109/ICASSP.1976.1170013"},
    {XTRACT_SOURCE_FORMULATION, 2, authors_init_mel_filterbank_2, 1993, "Fundamentals of speech recognition", "PTR Prentice Hall", "section 4.5.6, page 189 and figure 4.31, a spacing and a width that are each a constant interval in mels", NULL},
    {XTRACT_SOURCE_FORMULATION, 12, authors_init_mel_filterbank_3, 2009, "The HTK book, for HTK version 3.4", "Cambridge University Engineering Department", "section 5.4, the lowest and highest frequencies as the edges of the first and last filters", NULL},
};
static const xtract_argument_descriptor_t parameters_init_mel_filterbank[] = {
    {.name = "transform_size", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 2, .max = (double)XTRACT_MAX_LENGTH, .data_property = XTRACT_PROPERTY_TRANSFORM_SIZE},
    {.name = "sample_rate", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .data_property = XTRACT_PROPERTY_SAMPLE_RATE},
    {.name = "style", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 1, .value_count = 2, .values = values_0, .default_value = 0, .is_whole = XTRACT_TRUE},
    {.name = "freq_min", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .default_value = 20},
    {.name = "freq_max", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .default_value = 20000},
    {.name = "n_filters", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 2, .max = (double)XTRACT_MAX_LENGTH, .default_value = 13, .is_whole = XTRACT_TRUE},
};
static const xtract_builder_descriptor_t builder_init_mel_filterbank = {
    .name = "init_mel_filterbank",
    .title = "Mel Filterbank",
    .description = "Build a filterbank of triangular filters equally spaced on the mel scale",
    .source_count = 4,
    .sources = sources_init_mel_filterbank,
    .tags = XTRACT_TAG_SOUND,
    .type = XTRACT_FILTERBANK,
    .is_per_stream = XTRACT_FALSE,
    .argc = 6,
    .argv = parameters_init_mel_filterbank,
    .relation = "sample_rate > 0.0 && transform_size % 2 == 0 && freq_max > freq_min",
    .build = xtract_build_init_mel_filterbank,
    .release = xtract_release_init_mel_filterbank,
};

static const char *const authors_init_gammatone_filterbank_0[] = {"Patterson", "Nimmo-Smith", "Holdsworth", "Rice"};
static const char *const authors_init_gammatone_filterbank_1[] = {"Holdsworth", "Nimmo-Smith", "Patterson", "Rice"};
static const char *const authors_init_gammatone_filterbank_2[] = {"Glasberg", "Moore"};
static const xtract_source_t sources_init_gammatone_filterbank[] = {
    {XTRACT_SOURCE_ORIGIN, 4, authors_init_gammatone_filterbank_0, 1987, "An Efficient Auditory Filterbank Based on the Gammatone Function", "Annex B of the SVOS Final Report, MRC Applied Psychology Unit and Cambridge Electronic Design", "equation 1", "https://www.pdn.cam.ac.uk/system/files/documents/SVOSAnnexB1988.pdf"},
    {XTRACT_SOURCE_FORMULATION, 4, authors_init_gammatone_filterbank_1, 1988, "Implementing a GammaTone Filter Bank", "Annex C of the SVOS Final Report, Cambridge Electronic Design and MRC Applied Psychology Unit", "equation 3, the response at order 4, here the square of its modulus, and table 1, the bandwidth parameter of 1.019 ERB", "https://www.pdn.cam.ac.uk/system/files/documents/SVOSAnnexC1988.pdf"},
    {XTRACT_SOURCE_FORMULATION, 2, authors_init_gammatone_filterbank_2, 1990, "Derivation of auditory filter shapes from notched-noise data", "Hearing Research 47(1-2)", "equations 3 and 4, the ERB and the scale on which the centres are equally spaced", "doi:10.1016/0378-5955(90)90170-T"},
};
static const xtract_argument_descriptor_t parameters_init_gammatone_filterbank[] = {
    {.name = "transform_size", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 2, .max = (double)XTRACT_MAX_LENGTH, .data_property = XTRACT_PROPERTY_TRANSFORM_SIZE},
    {.name = "sample_rate", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .data_property = XTRACT_PROPERTY_SAMPLE_RATE},
    {.name = "freq_min", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .default_value = 20},
    {.name = "freq_max", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .default_value = 20000},
    {.name = "n_filters", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 2, .max = (double)XTRACT_MAX_LENGTH, .default_value = 13, .is_whole = XTRACT_TRUE},
};
static const xtract_builder_descriptor_t builder_init_gammatone_filterbank = {
    .name = "init_gammatone_filterbank",
    .title = "Gammatone Filterbank",
    .description = "Build a filterbank of gammatone filters equally spaced on the ERB-rate scale",
    .source_count = 3,
    .sources = sources_init_gammatone_filterbank,
    .tags = XTRACT_TAG_SOUND,
    .type = XTRACT_FILTERBANK,
    .is_per_stream = XTRACT_FALSE,
    .argc = 5,
    .argv = parameters_init_gammatone_filterbank,
    .relation = "sample_rate > 0.0 && transform_size % 2 == 0 && freq_max > freq_min",
    .build = xtract_build_init_gammatone_filterbank,
    .release = xtract_release_init_gammatone_filterbank,
};

static const char *const authors_init_bark_0[] = {"Zwicker"};
static const char *const authors_init_bark_1[] = {"Smith", "Abel"};
static const xtract_source_t sources_init_bark[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_init_bark_0, 1961, "Subdivision of the audible frequency range into critical bands (Frequenzgruppen)", "Journal of the Acoustical Society of America 33(2)", "table I", "doi:10.1121/1.1908630"},
    {XTRACT_SOURCE_FORMULATION, 2, authors_init_bark_1, 1999, "Bark and ERB bilinear transforms", "IEEE Transactions on Speech and Audio Processing 7(6)", "section II, page 699, the lowest edge at 0 Hz and the added edge at 20500 Hz", "doi:10.1109/89.799695"},
};
static const xtract_argument_descriptor_t parameters_init_bark[] = {
    {.name = "transform_size", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 2, .max = (double)XTRACT_MAX_LENGTH, .data_property = XTRACT_PROPERTY_TRANSFORM_SIZE},
    {.name = "sample_rate", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .data_property = XTRACT_PROPERTY_SAMPLE_RATE},
};
static const xtract_builder_descriptor_t builder_init_bark = {
    .name = "init_bark",
    .title = "Bark Band Limits",
    .description = "Find the bin of a transform at which each Bark band starts",
    .source_count = 2,
    .sources = sources_init_bark,
    .tags = XTRACT_TAG_SOUND,
    .type = XTRACT_INTARRAY,
    .is_per_stream = XTRACT_FALSE,
    .argc = 2,
    .argv = parameters_init_bark,
    .relation = "sample_rate > 0.0 && 20500.0 * real(transform_size) / sample_rate <= real(XTRACT_MAX_LENGTH)",
    .build = xtract_build_init_bark,
    .release = xtract_release_init_bark,
};

static const xtract_argument_descriptor_t parameters_init_window[] = {
    {.name = "length", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 2, .max = (double)XTRACT_MAX_LENGTH, .data_property = XTRACT_PROPERTY_LENGTH},
    {.name = "type", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 10, .value_count = 11, .values = values_1, .default_value = 2, .is_whole = XTRACT_TRUE},
};
static const xtract_builder_descriptor_t builder_init_window = {
    .name = "init_window",
    .title = "Window",
    .description = "Build a window of one of eleven types",
    .source_count = 0,
    .sources = NULL,
    .tags = 0,
    .type = XTRACT_WINDOW,
    .is_per_stream = XTRACT_FALSE,
    .argc = 2,
    .argv = parameters_init_window,
    .relation = NULL,
    .build = xtract_build_init_window,
    .release = xtract_release_init_window,
};

static const xtract_argument_descriptor_t parameters_init_dct[] = {
    {.name = "length", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .data_property = XTRACT_PROPERTY_LENGTH},
};
static const xtract_builder_descriptor_t builder_init_dct = {
    .name = "init_dct",
    .title = "Cosine Table",
    .description = "Build the cosine table of a discrete cosine transform",
    .source_count = 0,
    .sources = NULL,
    .tags = 0,
    .type = XTRACT_DCT_TABLE,
    .is_per_stream = XTRACT_FALSE,
    .argc = 1,
    .argv = parameters_init_dct,
    .relation = NULL,
    .build = xtract_build_init_dct,
    .release = xtract_release_init_dct,
};

static const char *const authors_init_cqt_0[] = {"Brown", "Puckette"};
static const xtract_source_t sources_init_cqt[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_init_cqt_0, 1992, "An efficient algorithm for the calculation of a constant Q transform", "Journal of the Acoustical Society of America 92(5)", "equations 2, 4, 6 and 7, the window and the cut-off of small values, pages 2698-2700, there with the phase counted from the middle of the transform, which leaves the magnitudes as they are, and with a value for the cut-off, here a fraction of the largest coefficient of the band", "doi:10.1121/1.404385"},
};
static const xtract_argument_descriptor_t parameters_init_cqt[] = {
    {.name = "transform_size", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 2, .max = (double)XTRACT_MAX_LENGTH, .data_property = XTRACT_PROPERTY_TRANSFORM_SIZE},
    {.name = "sample_rate", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .data_property = XTRACT_PROPERTY_SAMPLE_RATE},
    {.name = "fmin", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .default_value = 32.700000000000003},
    {.name = "bins_per_octave", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .default_value = 12, .is_whole = XTRACT_TRUE},
    {.name = "n_bins", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .default_value = 84, .is_whole = XTRACT_TRUE},
    {.name = "threshold", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 1, .default_value = 0.01},
};
static const xtract_builder_descriptor_t builder_init_cqt = {
    .name = "init_cqt",
    .title = "Constant-Q Kernel",
    .description = "Build the spectral kernel of a constant-Q transform",
    .source_count = 1,
    .sources = sources_init_cqt,
    .tags = 0,
    .type = XTRACT_CQT_KERNEL,
    .is_per_stream = XTRACT_FALSE,
    .argc = 6,
    .argv = parameters_init_cqt,
    .relation = "sample_rate > 0.0 && fmin > 0.0 && transform_size % 2 == 0 && fmin * pow(2.0, real(n_bins - 1) / real(bins_per_octave)) * (1.0 + 0.5 / (1.0 / (pow(2.0, 1.0 / real(bins_per_octave)) - 1.0))) < 0.5 * sample_rate && floor(1.0 / (pow(2.0, 1.0 / real(bins_per_octave)) - 1.0) * sample_rate / fmin + 0.5) <= real(transform_size)",
    .build = xtract_build_init_cqt,
    .release = xtract_release_init_cqt,
};

static const xtract_argument_descriptor_t parameters_last_n_state_new[] = {
    {.name = "capacity", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .data_property = XTRACT_PROPERTY_LENGTH},
};
static const xtract_builder_descriptor_t builder_last_n_state_new = {
    .name = "last_n_state_new",
    .title = "Last N State",
    .description = "Create the state of one stream for the last N values",
    .source_count = 0,
    .sources = NULL,
    .tags = 0,
    .type = XTRACT_LAST_N_STATE,
    .is_per_stream = XTRACT_TRUE,
    .argc = 1,
    .argv = parameters_last_n_state_new,
    .relation = NULL,
    .build = xtract_build_last_n_state_new,
    .release = xtract_release_last_n_state_new,
};

static const xtract_builder_descriptor_t *const built_by_init_bark[] = {&builder_init_bark};
static const xtract_builder_descriptor_t *const built_by_init_mel_filterbank_or_init_gammatone_filterbank[] = {&builder_init_mel_filterbank, &builder_init_gammatone_filterbank};
static const xtract_builder_descriptor_t *const built_by_init_dct[] = {&builder_init_dct};
static const xtract_builder_descriptor_t *const built_by_init_window[] = {&builder_init_window};
static const xtract_builder_descriptor_t *const built_by_init_mel_filterbank[] = {&builder_init_mel_filterbank};
static const xtract_builder_descriptor_t *const built_by_init_cqt[] = {&builder_init_cqt};
static const xtract_builder_descriptor_t *const built_by_last_n_state_new[] = {&builder_last_n_state_new};

static const xtract_provider_t providers_power_spectrum[] = {
    {XTRACT_POWER_SPECTRUM, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_power_spectrum = {"power_spectrum", XTRACT_FALSE, XTRACT_SPECTRAL, 1, providers_power_spectrum};

static const xtract_provider_t providers_magnitude_bins_from_one[] = {
    {XTRACT_MAGNITUDE_SPECTRUM, XTRACT_PART_FIRST_HALF_FROM_ONE, NULL},
};
static const xtract_quantity_t quantity_magnitude_bins_from_one = {"magnitude_bins_from_one", XTRACT_FALSE, XTRACT_SPECTRAL_MAGNITUDES, 1, providers_magnitude_bins_from_one};

static const xtract_provider_t providers_variance[] = {
    {XTRACT_VARIANCE, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_variance = {"variance", XTRACT_TRUE, XTRACT_ARBITRARY_SERIES, 1, providers_variance};

static const xtract_provider_t providers_standard_deviation[] = {
    {XTRACT_STANDARD_DEVIATION, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_standard_deviation = {"standard_deviation", XTRACT_TRUE, XTRACT_ARBITRARY_SERIES, 1, providers_standard_deviation};

static const xtract_provider_t providers_magnitude_spectrum[] = {
    {XTRACT_MAGNITUDE_SPECTRUM, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_magnitude_spectrum = {"magnitude_spectrum", XTRACT_FALSE, XTRACT_SPECTRAL, 1, providers_magnitude_spectrum};

static const xtract_provider_t providers_spectral_variance[] = {
    {XTRACT_SPECTRAL_VARIANCE, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_spectral_variance = {"spectral_variance", XTRACT_TRUE, XTRACT_ARBITRARY_SERIES, 1, providers_spectral_variance};

static const xtract_provider_t providers_spectral_standard_deviation[] = {
    {XTRACT_SPECTRAL_STANDARD_DEVIATION, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_spectral_standard_deviation = {"spectral_standard_deviation", XTRACT_TRUE, XTRACT_ARBITRARY_SERIES, 1, providers_spectral_standard_deviation};

static const xtract_provider_t providers_smoothness[] = {
    {XTRACT_SMOOTHNESS, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_smoothness = {"smoothness", XTRACT_TRUE, XTRACT_ARBITRARY_SERIES, 1, providers_smoothness};

static const xtract_provider_t providers_peak_spectrum[] = {
    {XTRACT_PEAK_SPECTRUM, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_peak_spectrum = {"peak_spectrum", XTRACT_FALSE, XTRACT_SPECTRAL, 1, providers_peak_spectrum};

static const xtract_provider_t providers_harmonic_spectrum[] = {
    {XTRACT_HARMONIC_SPECTRUM, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_harmonic_spectrum = {"harmonic_spectrum", XTRACT_FALSE, XTRACT_SPECTRAL, 1, providers_harmonic_spectrum};

static const xtract_provider_t providers_power_bins[] = {
    {XTRACT_POWER_SPECTRUM, XTRACT_PART_FIRST_HALF, NULL},
    {XTRACT_WELCH_SPECTRUM, XTRACT_PART_FIRST_HALF, NULL},
};
static const xtract_quantity_t quantity_power_bins = {"power_bins", XTRACT_FALSE, XTRACT_SPECTRAL_MAGNITUDES, 2, providers_power_bins};

static const xtract_provider_t providers_bark_coefficients[] = {
    {XTRACT_BARK_COEFFICIENTS, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_bark_coefficients = {"bark_coefficients", XTRACT_FALSE, XTRACT_BARK_COEFFS, 1, providers_bark_coefficients};

static const xtract_provider_t providers_flatness[] = {
    {XTRACT_FLATNESS, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_flatness = {"flatness", XTRACT_TRUE, XTRACT_ARBITRARY_SERIES, 1, providers_flatness};

static const xtract_provider_t providers_flatness_db[] = {
    {XTRACT_FLATNESS_DB, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_flatness_db = {"flatness_db", XTRACT_TRUE, XTRACT_ARBITRARY_SERIES, 1, providers_flatness_db};

static const xtract_provider_t providers_highest_value[] = {
    {XTRACT_HIGHEST_VALUE, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_highest_value = {"highest_value", XTRACT_TRUE, XTRACT_ARBITRARY_SERIES, 1, providers_highest_value};

static const xtract_provider_t providers_mean[] = {
    {XTRACT_MEAN, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_mean = {"mean", XTRACT_TRUE, XTRACT_ARBITRARY_SERIES, 1, providers_mean};

static const xtract_provider_t providers_fundamental[] = {
    {XTRACT_FAILSAFE_F0, XTRACT_PART_WHOLE, NULL},
    {XTRACT_HPS, XTRACT_PART_WHOLE, NULL},
    {XTRACT_F0, XTRACT_PART_WHOLE, NULL},
    {XTRACT_WAVELET_F0, XTRACT_PART_WHOLE, NULL},
    {XTRACT_MCLEOD_F0, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_fundamental = {"fundamental", XTRACT_TRUE, XTRACT_ARBITRARY_SERIES, 5, providers_fundamental};

static const xtract_provider_t providers_power_harmonics[] = {
    {XTRACT_HARMONIC_SPECTRUM, XTRACT_PART_WHOLE, &quantity_power_spectrum},
};
static const xtract_quantity_t quantity_power_harmonics = {"power_harmonics", XTRACT_FALSE, XTRACT_SPECTRAL, 1, providers_power_harmonics};

static const xtract_provider_t providers_difference_vector[] = {
    {XTRACT_DIFFERENCE_VECTOR, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_difference_vector = {"difference_vector", XTRACT_FALSE, XTRACT_ARBITRARY_SERIES, 1, providers_difference_vector};

static const xtract_provider_t providers_log_bins_from_one[] = {
    {XTRACT_LOG, XTRACT_PART_WHOLE, &quantity_magnitude_bins_from_one},
};
static const xtract_quantity_t quantity_log_bins_from_one = {"log_bins_from_one", XTRACT_FALSE, XTRACT_ARBITRARY_SERIES, 1, providers_log_bins_from_one};

static const xtract_provider_t providers_bins[] = {
    {XTRACT_MAGNITUDE_SPECTRUM, XTRACT_PART_FIRST_HALF, NULL},
    {XTRACT_POWER_SPECTRUM, XTRACT_PART_FIRST_HALF, NULL},
    {XTRACT_LOG_SPECTRUM, XTRACT_PART_FIRST_HALF, NULL},
    {XTRACT_WELCH_SPECTRUM, XTRACT_PART_FIRST_HALF, NULL},
};
static const xtract_quantity_t quantity_bins = {"bins", XTRACT_FALSE, XTRACT_SPECTRAL_MAGNITUDES, 4, providers_bins};

static const xtract_provider_t providers_autocorrelation[] = {
    {XTRACT_AUTOCORRELATION, XTRACT_PART_WHOLE, NULL},
    {XTRACT_AUTOCORRELATION_FFT, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_autocorrelation = {"autocorrelation", XTRACT_FALSE, XTRACT_ARBITRARY_SERIES, 2, providers_autocorrelation};

static const xtract_provider_t providers_lpc_coefficients[] = {
    {XTRACT_LPC, XTRACT_PART_FROM_ONE_BEFORE_THE_SECOND_HALF, NULL},
};
static const xtract_quantity_t quantity_lpc_coefficients = {"lpc_coefficients", XTRACT_FALSE, XTRACT_LPC_COEFFS, 1, providers_lpc_coefficients};

static const xtract_provider_t providers_last_n[] = {
    {XTRACT_LAST_N, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_last_n = {"last_n", XTRACT_FALSE, XTRACT_ARBITRARY_SERIES, 1, providers_last_n};

static const xtract_provider_t providers_spectrum[] = {
    {XTRACT_SPECTRUM, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_spectrum = {"spectrum", XTRACT_FALSE, XTRACT_SPECTRAL_COMPLEX, 1, providers_spectrum};

static const xtract_provider_t providers_median[] = {
    {XTRACT_MEDIAN, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_median = {"median", XTRACT_TRUE, XTRACT_ARBITRARY_SERIES, 1, providers_median};

static const xtract_provider_t providers_magnitude_bins[] = {
    {XTRACT_MAGNITUDE_SPECTRUM, XTRACT_PART_FIRST_HALF, NULL},
};
static const xtract_quantity_t quantity_magnitude_bins = {"magnitude_bins", XTRACT_FALSE, XTRACT_SPECTRAL_MAGNITUDES, 1, providers_magnitude_bins};

static const xtract_provider_t providers_covariance_matrix[] = {
    {XTRACT_COVARIANCE_MATRIX, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_covariance_matrix = {"covariance_matrix", XTRACT_FALSE, XTRACT_SQUARE_MATRIX, 1, providers_covariance_matrix};

static const xtract_provider_t providers_correlation_matrix[] = {
    {XTRACT_CORRELATION_MATRIX, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_correlation_matrix = {"correlation_matrix", XTRACT_FALSE, XTRACT_SQUARE_MATRIX, 1, providers_correlation_matrix};

static const xtract_provider_t providers_grid_central_moments[] = {
    {XTRACT_GRID_CENTRAL_MOMENTS, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_grid_central_moments = {"grid_central_moments", XTRACT_FALSE, XTRACT_CENTRAL_MOMENT_COEFFS, 1, providers_grid_central_moments};

static const xtract_provider_t providers_normalised_moments[] = {
    {XTRACT_NORMALISED_MOMENTS, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_normalised_moments = {"normalised_moments", XTRACT_FALSE, XTRACT_NORMALISED_MOMENT_COEFFS, 1, providers_normalised_moments};

static const xtract_provider_t providers_lowest_value[] = {
    {XTRACT_LOWEST_VALUE, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_lowest_value = {"lowest_value", XTRACT_TRUE, XTRACT_ARBITRARY_SERIES, 1, providers_lowest_value};

static const xtract_provider_t providers_quantise[] = {
    {XTRACT_QUANTISE, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_quantise = {"quantise", XTRACT_FALSE, XTRACT_ARBITRARY_SERIES, 1, providers_quantise};

static const xtract_provider_t providers_cooccurrence_matrix[] = {
    {XTRACT_COOCCURRENCE_MATRIX, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_cooccurrence_matrix = {"cooccurrence_matrix", XTRACT_FALSE, XTRACT_SQUARE_MATRIX, 1, providers_cooccurrence_matrix};

static const xtract_provider_t providers_spectrum_with_nyquist[] = {
    {XTRACT_SPECTRUM_WITH_NYQUIST, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_spectrum_with_nyquist = {"spectrum_with_nyquist", XTRACT_FALSE, XTRACT_SPECTRAL_COMPLEX, 1, providers_spectrum_with_nyquist};

static const xtract_provider_t providers_nyquist_coefficient[] = {
    {XTRACT_NYQUIST_COEFFICIENT, XTRACT_PART_WHOLE, NULL},
};
static const xtract_quantity_t quantity_nyquist_coefficient = {"nyquist_coefficient", XTRACT_TRUE, XTRACT_ARBITRARY_SERIES, 1, providers_nyquist_coefficient};

static const xtract_quantity_t *const accepted_spectral_variance[] = {&quantity_magnitude_spectrum, &quantity_power_spectrum};
static const xtract_quantity_t *const accepted_spectral_skewness[] = {&quantity_magnitude_spectrum, &quantity_power_spectrum};
static const xtract_quantity_t *const accepted_spectral_kurtosis[] = {&quantity_magnitude_spectrum, &quantity_power_spectrum};
static const xtract_quantity_t *const accepted_spectral_centroid[] = {&quantity_magnitude_spectrum, &quantity_power_spectrum};
static const xtract_quantity_t *const accepted_irregularity_j[] = {&quantity_peak_spectrum, &quantity_harmonic_spectrum, &quantity_magnitude_spectrum};
static const xtract_quantity_t *const accepted_tristimulus_1[] = {&quantity_harmonic_spectrum};
static const xtract_quantity_t *const accepted_tristimulus_2[] = {&quantity_harmonic_spectrum};
static const xtract_quantity_t *const accepted_tristimulus_3[] = {&quantity_harmonic_spectrum};
static const xtract_quantity_t *const accepted_smoothness[] = {&quantity_peak_spectrum, &quantity_harmonic_spectrum};
static const xtract_quantity_t *const accepted_rolloff[] = {&quantity_power_bins};
static const xtract_quantity_t *const accepted_loudness[] = {&quantity_bark_coefficients};
static const xtract_quantity_t *const accepted_flatness[] = {&quantity_power_bins};
static const xtract_quantity_t *const accepted_noisiness[] = {&quantity_power_spectrum};
static const xtract_quantity_t *const accepted_spectral_inharmonicity[] = {&quantity_peak_spectrum};
static const xtract_quantity_t *const accepted_odd_even_ratio[] = {&quantity_power_harmonics};
static const xtract_quantity_t *const accepted_sharpness[] = {&quantity_bark_coefficients};
static const xtract_quantity_t *const accepted_spectral_slope[] = {&quantity_magnitude_spectrum, &quantity_harmonic_spectrum, &quantity_peak_spectrum};
static const xtract_quantity_t *const accepted_hps[] = {&quantity_magnitude_spectrum};
static const xtract_quantity_t *const accepted_lnorm[] = {&quantity_difference_vector};
static const xtract_quantity_t *const accepted_flux[] = {&quantity_magnitude_bins_from_one, &quantity_log_bins_from_one};
static const xtract_quantity_t *const accepted_difference_vector[] = {&quantity_bins};
static const xtract_quantity_t *const accepted_bark_coefficients[] = {&quantity_power_bins};
static const xtract_quantity_t *const accepted_peak_spectrum[] = {&quantity_bins};
static const xtract_quantity_t *const accepted_filterbank_cepstrum[] = {&quantity_power_bins};
static const xtract_quantity_t *const accepted_harmonic_spectrum[] = {&quantity_magnitude_spectrum};
static const xtract_quantity_t *const accepted_lpc[] = {&quantity_autocorrelation};
static const xtract_quantity_t *const accepted_lpcc[] = {&quantity_lpc_coefficients};
static const xtract_quantity_t *const accepted_subbands[] = {&quantity_bins};
static const xtract_quantity_t *const accepted_log_filterbank_energies[] = {&quantity_power_bins};
static const xtract_quantity_t *const accepted_peak[] = {&quantity_last_n};
static const xtract_quantity_t *const accepted_filterbank_entropies[] = {&quantity_spectrum};
static const xtract_quantity_t *const accepted_spectral_subband_centroids[] = {&quantity_magnitude_spectrum, &quantity_power_spectrum};
static const xtract_quantity_t *const accepted_spectral_entropy[] = {&quantity_power_bins};
static const xtract_quantity_t *const accepted_kullback_leibler_divergence[] = {&quantity_bins};
static const xtract_quantity_t *const accepted_itakura_saito_divergence[] = {&quantity_power_bins};
static const xtract_quantity_t *const accepted_modified_kullback_leibler[] = {&quantity_magnitude_bins};
static const xtract_quantity_t *const accepted_spectral_contrast[] = {&quantity_magnitude_spectrum};
static const xtract_quantity_t *const accepted_chroma[] = {&quantity_power_spectrum};
static const xtract_quantity_t *const accepted_cqt[] = {&quantity_spectrum};
static const xtract_quantity_t *const accepted_correlation_matrix[] = {&quantity_covariance_matrix};
static const xtract_quantity_t *const accepted_average_correlation[] = {&quantity_correlation_matrix};
static const xtract_quantity_t *const accepted_principal_variances[] = {&quantity_covariance_matrix, &quantity_correlation_matrix};
static const xtract_quantity_t *const accepted_normalised_moments[] = {&quantity_grid_central_moments};
static const xtract_quantity_t *const accepted_hu_moments[] = {&quantity_normalised_moments};
static const xtract_quantity_t *const accepted_histogram[] = {&quantity_quantise};
static const xtract_quantity_t *const accepted_cooccurrence_matrix[] = {&quantity_quantise};
static const xtract_quantity_t *const accepted_cooccurrence_contrast[] = {&quantity_cooccurrence_matrix};
static const xtract_quantity_t *const accepted_cooccurrence_correlation[] = {&quantity_cooccurrence_matrix};
static const xtract_quantity_t *const accepted_angular_second_moment[] = {&quantity_cooccurrence_matrix};
static const xtract_quantity_t *const accepted_inverse_difference_moment[] = {&quantity_cooccurrence_matrix};
static const xtract_quantity_t *const accepted_magnitude_spectrum[] = {&quantity_spectrum, &quantity_spectrum_with_nyquist};
static const xtract_quantity_t *const accepted_power_spectrum[] = {&quantity_spectrum, &quantity_spectrum_with_nyquist};
static const xtract_quantity_t *const accepted_log_spectrum[] = {&quantity_spectrum, &quantity_spectrum_with_nyquist};
static const xtract_quantity_t *const accepted_phase_spectrum[] = {&quantity_spectrum, &quantity_spectrum_with_nyquist};
static const xtract_quantity_t *const accepted_log[] = {&quantity_magnitude_bins_from_one};
static const xtract_quantity_t *const accepted_spectrum_with_nyquist[] = {&quantity_spectrum};
static const xtract_quantity_t *const accepted_filterbank_energies[] = {&quantity_power_bins};
static const xtract_quantity_t *const accepted_spectral_valleys[] = {&quantity_magnitude_spectrum};

static const char *const authors_variance_0[] = {"Gauss"};
static const xtract_source_t sources_variance[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_variance_0, 1823, "Theoria combinationis observationum erroribus minimis obnoxiae", "Commentationes societatis regiae scientiarum Gottingensis recentiores 5, reprinted in Werke 4, Koenigliche Gesellschaft der Wissenschaften, Goettingen (1873)", "pars posterior, article 38, page 49 of Werke 4, there with the number of unknowns in place of 1", "https://archive.org/details/bub_gb_0orB040cRWcC"},
};
static const char *const authors_standard_deviation_0[] = {"Gauss"};
static const xtract_source_t sources_standard_deviation[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_standard_deviation_0, 1823, "Theoria combinationis observationum erroribus minimis obnoxiae", "Commentationes societatis regiae scientiarum Gottingensis recentiores 5, reprinted in Werke 4, Koenigliche Gesellschaft der Wissenschaften, Goettingen (1873)", "pars prior, article 7, page 7 of Werke 4, the mean error", "https://archive.org/details/bub_gb_0orB040cRWcC"},
};
static const xtract_argument_descriptor_t arguments_standard_deviation[] = {
    {.name = "variance", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_ANY_SQUARED, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .accepts = &quantity_variance},
};

static const char *const authors_average_deviation_0[] = {"Laplace"};
static const char *const authors_average_deviation_1[] = {"Press", "Teukolsky", "Vetterling", "Flannery"};
static const xtract_source_t sources_average_deviation[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_average_deviation_0, 1812, "Theorie analytique des probabilites", "Courcier, Paris", "article 19, pages 309 to 312, the sum of the errors all taken positively", "https://archive.org/details/theorieanalytiqu0000mlec"},
    {XTRACT_SOURCE_FORMULATION, 4, authors_average_deviation_1, 1992, "Numerical Recipes in C: The Art of Scientific Computing", "Cambridge University Press", "equation 14.1.4, page 611", NULL},
};
static const char *const authors_skewness_0[] = {"Thiele"};
static const char *const authors_skewness_1[] = {"Joanes", "Gill"};
static const xtract_source_t sources_skewness[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_skewness_0, 1889, "Forelaesninger over almindelig Iagttagelseslaere: Sandsynlighedsregning og mindste Kvadraters Methode", "C. A. Reitzel, Copenhagen", "pages 21 and 22, the third half-invariant, standardised", "https://archive.org/details/forlaesingerove00thiegoog"},
    {XTRACT_SOURCE_FORMULATION, 2, authors_skewness_1, 1998, "Comparing measures of sample skewness and kurtosis", "Journal of the Royal Statistical Society: Series D (The Statistician) 47(1)", "section 2, page 184, b1", "doi:10.1111/1467-9884.00122"},
};
static const xtract_argument_descriptor_t arguments_skewness[] = {
    {.name = "standard_deviation", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_ANY, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .accepts = &quantity_standard_deviation, .subject = XTRACT_SUBJECT_INPUT},
};

static const char *const authors_kurtosis_0[] = {"Thiele"};
static const char *const authors_kurtosis_1[] = {"Joanes", "Gill"};
static const xtract_source_t sources_kurtosis[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_kurtosis_0, 1889, "Forelaesninger over almindelig Iagttagelseslaere: Sandsynlighedsregning og mindste Kvadraters Methode", "C. A. Reitzel, Copenhagen", "pages 21 and 22, the fourth half-invariant, standardised", "https://archive.org/details/forlaesingerove00thiegoog"},
    {XTRACT_SOURCE_FORMULATION, 2, authors_kurtosis_1, 1998, "Comparing measures of sample skewness and kurtosis", "Journal of the Royal Statistical Society: Series D (The Statistician) 47(1)", "section 2, page 185, b2", "doi:10.1111/1467-9884.00122"},
};
static const xtract_argument_descriptor_t arguments_kurtosis[] = {
    {.name = "standard_deviation", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_ANY, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .accepts = &quantity_standard_deviation, .subject = XTRACT_SUBJECT_INPUT},
};

static const char *const authors_spectral_variance_0[] = {"Gabor"};
static const char *const authors_spectral_variance_1[] = {"Kalman", "Johnston", "Zuech", "Kassam", "Poots"};
static const xtract_source_t sources_spectral_variance[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_spectral_variance_0, 1946, "Theory of communication. Part 1: The analysis of information", "Journal of the Institution of Electrical Engineers - Part III 93(26)", "equation 1.22, page 434", "doi:10.1049/ji-3-2.1946.0074"},
    {XTRACT_SOURCE_FORMULATION, 5, authors_spectral_variance_1, 1985, "In vitro comparison of alternative methods for quantifying the severity of Doppler spectral broadening for the diagnosis of carotid arterial occlusive disease", "Ultrasound in Medicine and Biology 11(3)", "the appendix, page 440", "doi:10.1016/0301-5629(85)90154-1"},
};
static const char *const authors_spectral_standard_deviation_0[] = {"Gabor"};
static const char *const authors_spectral_standard_deviation_1[] = {"Kalman", "Johnston", "Zuech", "Kassam", "Poots"};
static const xtract_source_t sources_spectral_standard_deviation[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_spectral_standard_deviation_0, 1946, "Theory of communication. Part 1: The analysis of information", "Journal of the Institution of Electrical Engineers - Part III 93(26)", "equation 1.22, page 434", "doi:10.1049/ji-3-2.1946.0074"},
    {XTRACT_SOURCE_FORMULATION, 5, authors_spectral_standard_deviation_1, 1985, "In vitro comparison of alternative methods for quantifying the severity of Doppler spectral broadening for the diagnosis of carotid arterial occlusive disease", "Ultrasound in Medicine and Biology 11(3)", "the appendix, page 440", "doi:10.1016/0301-5629(85)90154-1"},
};
static const xtract_argument_descriptor_t arguments_spectral_standard_deviation[] = {
    {.name = "variance", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ_SQUARED, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .accepts = &quantity_spectral_variance},
};

static const char *const authors_spectral_skewness_0[] = {"Adams", "Aldrich", "Arora", "Rochester"};
static const char *const authors_spectral_skewness_1[] = {"Kalman", "Johnston", "Zuech", "Kassam", "Poots"};
static const char *const authors_spectral_skewness_2[] = {"Forrest", "Weismer", "Milenkovic", "Dougall"};
static const xtract_source_t sources_spectral_skewness[] = {
    {XTRACT_SOURCE_ORIGIN, 4, authors_spectral_skewness_0, 1984, "Multivariate analysis of diaphragm EMG power spectral moments", "Computers and Biomedical Research 17", "equation 1, page 165", "doi:10.1016/0010-4809(84)90029-6"},
    {XTRACT_SOURCE_FORMULATION, 5, authors_spectral_skewness_1, 1985, "In vitro comparison of alternative methods for quantifying the severity of Doppler spectral broadening for the diagnosis of carotid arterial occlusive disease", "Ultrasound in Medicine and Biology 11(3)", "section 2.2, page 437, and the appendix, page 440", "doi:10.1016/0301-5629(85)90154-1"},
    {XTRACT_SOURCE_FORMULATION, 4, authors_spectral_skewness_2, 1988, "Statistical analysis of word-initial voiceless obstruents: preliminary data", "Journal of the Acoustical Society of America 84(1)", "page 118", NULL},
};
static const xtract_argument_descriptor_t arguments_spectral_skewness[] = {
    {.name = "standard_deviation", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .accepts = &quantity_spectral_standard_deviation, .subject = XTRACT_SUBJECT_INPUT},
};

static const char *const authors_spectral_kurtosis_0[] = {"Kalman", "Johnston", "Zuech", "Kassam", "Poots"};
static const char *const authors_spectral_kurtosis_1[] = {"Forrest", "Weismer", "Milenkovic", "Dougall"};
static const xtract_source_t sources_spectral_kurtosis[] = {
    {XTRACT_SOURCE_ORIGIN, 5, authors_spectral_kurtosis_0, 1985, "In vitro comparison of alternative methods for quantifying the severity of Doppler spectral broadening for the diagnosis of carotid arterial occlusive disease", "Ultrasound in Medicine and Biology 11(3)", "section 2.2, page 437, and the appendix, page 440", "doi:10.1016/0301-5629(85)90154-1"},
    {XTRACT_SOURCE_FORMULATION, 4, authors_spectral_kurtosis_1, 1988, "Statistical analysis of word-initial voiceless obstruents: preliminary data", "Journal of the Acoustical Society of America 84(1)", "page 118", NULL},
};
static const xtract_argument_descriptor_t arguments_spectral_kurtosis[] = {
    {.name = "standard_deviation", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .accepts = &quantity_spectral_standard_deviation, .subject = XTRACT_SUBJECT_INPUT},
};

static const char *const authors_spectral_centroid_0[] = {"Gabor"};
static const char *const authors_spectral_centroid_1[] = {"Grey", "Gordon"};
static const xtract_source_t sources_spectral_centroid[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_spectral_centroid_0, 1946, "Theory of communication. Part 1: The analysis of information", "Journal of the Institution of Electrical Engineers - Part III 93(26)", "equation 1.13, page 433", "doi:10.1049/ji-3-2.1946.0074"},
    {XTRACT_SOURCE_FORMULATION, 2, authors_spectral_centroid_1, 1978, "Perceptual effects of spectral modifications on musical timbres", "Journal of the Acoustical Society of America 63(5)", "section IV, pages 1497-1498", "doi:10.1121/1.381843"},
};
static const char *const authors_irregularity_k_0[] = {"Krimphoff", "McAdams", "Winsberg"};
static const xtract_source_t sources_irregularity_k[] = {
    {XTRACT_SOURCE_ORIGIN, 3, authors_irregularity_k_0, 1994, "Caracterisation du timbre des sons complexes. II. Analyses acoustiques et quantification psychophysique", "Journal de Physique IV 4(C5)", "equation 4", "doi:10.1051/jp4:19945134"},
};
static const xtract_argument_descriptor_t arguments_irregularity_k[] = {
    {.name = "smoothness", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_DECIBELS, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .accepts = &quantity_smoothness},
};

static const char *const authors_irregularity_j_0[] = {"Jensen"};
static const xtract_source_t sources_irregularity_j[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_irregularity_j_0, 1999, "Timbre models of musical sounds", "PhD thesis, University of Copenhagen", "equation 7.16", NULL},
};
static const char *const authors_tristimulus_1_0[] = {"Pollard", "Jansson"};
static const char *const authors_tristimulus_1_1[] = {"Jensen"};
static const xtract_source_t sources_tristimulus_1[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_tristimulus_1_0, 1982, "A tristimulus method for the specification of musical timbre", "Acustica 51(3)", "equations 4 to 6", NULL},
    {XTRACT_SOURCE_FORMULATION, 1, authors_tristimulus_1_1, 1999, "Timbre models of musical sounds", "PhD thesis, University of Copenhagen", "equations 7.10 to 7.12", NULL},
};
static const char *const authors_tristimulus_2_0[] = {"Pollard", "Jansson"};
static const char *const authors_tristimulus_2_1[] = {"Jensen"};
static const xtract_source_t sources_tristimulus_2[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_tristimulus_2_0, 1982, "A tristimulus method for the specification of musical timbre", "Acustica 51(3)", "equations 4 to 6", NULL},
    {XTRACT_SOURCE_FORMULATION, 1, authors_tristimulus_2_1, 1999, "Timbre models of musical sounds", "PhD thesis, University of Copenhagen", "equations 7.10 to 7.12", NULL},
};
static const char *const authors_tristimulus_3_0[] = {"Pollard", "Jansson"};
static const char *const authors_tristimulus_3_1[] = {"Jensen"};
static const xtract_source_t sources_tristimulus_3[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_tristimulus_3_0, 1982, "A tristimulus method for the specification of musical timbre", "Acustica 51(3)", "equations 4 to 6", NULL},
    {XTRACT_SOURCE_FORMULATION, 1, authors_tristimulus_3_1, 1999, "Timbre models of musical sounds", "PhD thesis, University of Copenhagen", "equations 7.10 to 7.12", NULL},
};
static const char *const authors_smoothness_0[] = {"Krimphoff", "McAdams", "Winsberg"};
static const char *const authors_smoothness_1[] = {"McAdams"};
static const xtract_source_t sources_smoothness[] = {
    {XTRACT_SOURCE_ORIGIN, 3, authors_smoothness_0, 1994, "Caracterisation du timbre des sons complexes. II. Analyses acoustiques et quantification psychophysique", "Journal de Physique IV 4(C5)", "equation 4", "doi:10.1051/jp4:19945134"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_smoothness_1, 1999, "Perspectives on the contribution of timbre to musical structure", "Computer Music Journal 23(3)", "equation 7, printed there with a sum from the first partial to the last, taken here over the partials with one on either side as in the origin's equation 4", "doi:10.1162/014892699559797"},
};
static const char *const authors_zcr_0[] = {"Chang", "Pihl", "Essigmann"};
static const char *const authors_zcr_1[] = {"Gouyon", "Pachet", "Delerue"};
static const xtract_source_t sources_zcr[] = {
    {XTRACT_SOURCE_ORIGIN, 3, authors_zcr_0, 1951, "Representations of speech sounds and some of their statistical properties", "Proceedings of the IRE 39(2)", "page 149", "doi:10.1109/JRPROC.1951.231091"},
    {XTRACT_SOURCE_FORMULATION, 3, authors_zcr_1, 2000, "On the use of zero-crossing rate for an application of classification of percussive sounds", "Proceedings of the COST G-6 Conference on Digital Audio Effects (DAFX-00)", "section 2.2.1, there after a DC offset is subtracted and a noise gate applied, and with a crossing counted at the first sample that is not 0 of a signal that begins at 0", "https://dafx.de/paper-archive/details/PMPmCG4vt7Eeuvn0803ULA"},
};
static const char *const authors_rolloff_0[] = {"Grey", "Gordon"};
static const char *const authors_rolloff_1[] = {"Scheirer", "Slaney"};
static const xtract_source_t sources_rolloff[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_rolloff_0, 1978, "Perceptual effects of spectral modifications on musical timbres", "Journal of the Acoustical Society of America 63(5)", "section IV, page 1497, the median", "doi:10.1121/1.381843"},
    {XTRACT_SOURCE_FORMULATION, 2, authors_rolloff_1, 1997, "Construction and evaluation of a robust multifeature speech/music discriminator", "Proceedings of ICASSP 1997, volume 2", "section 2", "doi:10.1109/ICASSP.1997.596192"},
};
static const xtract_argument_descriptor_t arguments_rolloff[] = {
    {.name = "bin_spacing", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .data_property = XTRACT_PROPERTY_BIN_SPACING},
    {.name = "threshold", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_PERCENT, .min = 0, .max = 100, .default_value = 95},
};

static const char *const authors_loudness_0[] = {"Zwicker"};
static const char *const authors_loudness_1[] = {"Peeters"};
static const xtract_source_t sources_loudness[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_loudness_0, 1958, "Ueber psychologische und methodische Grundlagen der Lautheit", "Acustica 8, Akustische Beihefte 1", "section 2.3, equations 3 and 12, pages 248 and 249", NULL},
    {XTRACT_SOURCE_FORMULATION, 1, authors_loudness_1, 2004, "A large set of audio features for sound description (similarity and classification) in the CUIDADO project", "Technical report, IRCAM", "section 8.1.1, over the 24 bands of section 2.4.3", NULL},
};
static const char *const authors_flatness_0[] = {"Makhoul", "Wolf"};
static const xtract_source_t sources_flatness[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_flatness_0, 1972, "Linear prediction and the spectral analysis of speech", "BBN Report No. 2304, Bolt Beranek and Newman", "equation 5-43, page 115", NULL},
};
static const char *const authors_flatness_db_0[] = {"Makhoul", "Wolf"};
static const xtract_source_t sources_flatness_db[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_flatness_db_0, 1972, "Linear prediction and the spectral analysis of speech", "BBN Report No. 2304, Bolt Beranek and Newman", "equation 5-60, page 126", NULL},
};
static const xtract_argument_descriptor_t arguments_flatness_db[] = {
    {.name = "flatness", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 1, .accepts = &quantity_flatness},
};

static const char *const authors_tonality_0[] = {"Johnston"};
static const xtract_source_t sources_tonality[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_tonality_0, 1988, "Transform coding of audio signals using perceptual noise criteria", "IEEE Journal on Selected Areas in Communications 6(2)", "page 318", "doi:10.1109/49.608"},
};
static const xtract_argument_descriptor_t arguments_tonality[] = {
    {.name = "flatness_db", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_DECIBELS, .min = XTRACT_UNBOUNDED_MIN, .max = 0, .accepts = &quantity_flatness_db},
};

static const char *const authors_crest_0[] = {"Herre", "Allamanche", "Hellmuth"};
static const xtract_source_t sources_crest[] = {
    {XTRACT_SOURCE_ORIGIN, 3, authors_crest_0, 2001, "Robust matching of audio signals using spectral flatness features", "Proceedings of the IEEE Workshop on Applications of Signal Processing to Audio and Acoustics 2001", "section 2.2, page 128, there of the power spectrum of a frequency band", "doi:10.1109/ASPAA.2001.969559"},
};
static const xtract_argument_descriptor_t arguments_crest[] = {
    {.name = "maximum", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_ANY, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .accepts = &quantity_highest_value},
    {.name = "mean", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_ANY, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .accepts = &quantity_mean},
};

static const char *const authors_noisiness_0[] = {"Kasuya", "Ogawa", "Mashima", "Ebihara"};
static const xtract_source_t sources_noisiness[] = {
    {XTRACT_SOURCE_ORIGIN, 4, authors_noisiness_0, 1986, "Normalized noise energy as an acoustic measure to evaluate pathologic voice", "Journal of the Acoustical Society of America 80(5)", "equations 3 and 7 to 12, there in decibels over the frames of a vowel and a band of frequencies, with peak regions of the bandwidth of a Hamming window, and with a frame left out when two successive dips are missing", "doi:10.1121/1.394384"},
};
static const xtract_argument_descriptor_t arguments_noisiness[] = {
    {.name = "fundamental", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .accepts = &quantity_fundamental, .subject = XTRACT_SUBJECT_SOURCE},
    {.name = "threshold", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 1, .default_value = 0.10000000000000001},
    {.name = "half_width", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_BINS, .min = 0, .max = (double)XTRACT_MAX_LENGTH, .default_value = 2, .is_whole = XTRACT_TRUE},
};

static const char *const authors_spectral_inharmonicity_0[] = {"Serra", "Bonada"};
static const char *const authors_spectral_inharmonicity_1[] = {"Peeters"};
static const xtract_source_t sources_spectral_inharmonicity[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_spectral_inharmonicity_0, 1998, "Sound transformations based on the SMS high level attributes", "International Conference on Digital Audio Effects (DAFx), Barcelona", "section 4.1, the harmonic distortion", "hdl:10230/34571"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_spectral_inharmonicity_1, 2004, "A large set of audio features for sound description (similarity and classification) in the CUIDADO project", "Technical report, IRCAM", "section 7.1.3", NULL},
};
static const xtract_argument_descriptor_t arguments_spectral_inharmonicity[] = {
    {.name = "fundamental", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .accepts = &quantity_fundamental, .subject = XTRACT_SUBJECT_SOURCE},
};

static const char *const authors_odd_even_ratio_0[] = {"Martin", "Kim"};
static const char *const authors_odd_even_ratio_1[] = {"Peeters"};
static const xtract_source_t sources_odd_even_ratio[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_odd_even_ratio_0, 1998, "Musical instrument identification: a pattern-recognition approach", "136th meeting of the Acoustical Society of America, paper 2pMU9", "table 1, page 6", NULL},
    {XTRACT_SOURCE_FORMULATION, 1, authors_odd_even_ratio_1, 2004, "A large set of audio features for sound description (similarity and classification) in the CUIDADO project", "Technical report, IRCAM", "section 7.1.5", NULL},
};
static const char *const authors_sharpness_0[] = {"von Bismarck"};
static const char *const authors_sharpness_1[] = {"Peeters"};
static const xtract_source_t sources_sharpness[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_sharpness_0, 1974, "Sharpness as an attribute of the timbre of steady sounds", "Acustica 30(3)", "equation 1, page 170", NULL},
    {XTRACT_SOURCE_FORMULATION, 1, authors_sharpness_1, 2004, "A large set of audio features for sound description (similarity and classification) in the CUIDADO project", "Technical report, IRCAM", "section 8.1.3, over the 24 bands of section 2.4.3", NULL},
};
static const char *const authors_spectral_slope_0[] = {"Serra", "Bonada"};
static const char *const authors_spectral_slope_1[] = {"Peeters"};
static const xtract_source_t sources_spectral_slope[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_spectral_slope_0, 1998, "Sound transformations based on the SMS high level attributes", "International Conference on Digital Audio Effects (DAFx), Barcelona", "section 4.1, the spectral tilt", "hdl:10230/34571"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_spectral_slope_1, 2004, "A large set of audio features for sound description (similarity and classification) in the CUIDADO project", "Technical report, IRCAM", "section 6.1.5", NULL},
};
static const xtract_argument_descriptor_t arguments_lowest_value[] = {
    {.name = "threshold", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_ANY, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .default_value = -1.7976931348623157e+308},
};

static const char *const authors_hps_0[] = {"Schroeder"};
static const char *const authors_hps_1[] = {"de la Cuadra", "Master", "Sapp"};
static const char *const authors_hps_2[] = {"Smith", "Serra"};
static const xtract_source_t sources_hps[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_hps_0, 1968, "Period histogram and product spectrum: new methods for fundamental-frequency measurement", "Journal of the Acoustical Society of America 43(4)", "equation 1", "doi:10.1121/1.1910902"},
    {XTRACT_SOURCE_FORMULATION, 3, authors_hps_1, 2001, "Efficient pitch detection techniques for interactive music", "Proceedings of the International Computer Music Conference 2001", "section 2.1, equations 1 and 2 and the octave rule, taken here on the largest peak of the magnitude spectrum below the chosen bin, with approximately 1/2 as between 0.4 and 0.6 and the threshold 0.2 given there as an example", NULL},
    {XTRACT_SOURCE_FORMULATION, 2, authors_hps_2, 1987, "PARSHL: an analysis/synthesis program for non-harmonic sounds based on a sinusoidal representation", "Proceedings of the International Computer Music Conference 1987", "section V, page 293, the parabola through the levels of a peak and of the bins either side of it, the levels in decibels by step 2, page 291", "hdl:2027/spo.bbp2372.1987.042"},
};
static const xtract_argument_descriptor_t arguments_hps[] = {
    {.name = "harmonics", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 2, .max = 16, .default_value = 3, .is_whole = XTRACT_TRUE},
};

static const xtract_argument_descriptor_t arguments_f0[] = {
    {.name = "sample_rate", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .data_property = XTRACT_PROPERTY_SAMPLE_RATE},
};

static const xtract_argument_descriptor_t arguments_failsafe_f0[] = {
    {.name = "sample_rate", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .data_property = XTRACT_PROPERTY_SAMPLE_RATE},
};

static const char *const authors_wavelet_f0_0[] = {"Larson", "Maddox"};
static const xtract_source_t sources_wavelet_f0[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_wavelet_f0_0, 2005, "Real-time time-domain pitch tracking using wavelets", "Report, NSF Research Experiences for Undergraduates, Department of Physics, University of Illinois at Urbana-Champaign", "section II, equations 2 and 3, table I and appendix A, without the period found in the window before", "https://courses.physics.illinois.edu/phys406/sp2017/NSF_REU_Reports/2005_reu/Real-Time_Time-Domain_Pitch_Tracking_Using_Wavelets.pdf"},
};
static const xtract_argument_descriptor_t arguments_wavelet_f0[] = {
    {.name = "sample_rate", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .data_property = XTRACT_PROPERTY_SAMPLE_RATE},
};

static const char *const authors_mcleod_f0_0[] = {"McLeod", "Wyvill"};
static const xtract_source_t sources_mcleod_f0[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_mcleod_f0_0, 2005, "A smarter way to find pitch", "Proceedings of the International Computer Music Conference, Barcelona", "equations 2, 6 and 9 and sections 5 and 6", NULL},
};
static const xtract_argument_descriptor_t arguments_mcleod_f0[] = {
    {.name = "sample_rate", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .data_property = XTRACT_PROPERTY_SAMPLE_RATE},
};

static const char *const authors_midicent_0[] = {"Ellis"};
static const char *const authors_midicent_1[] = {"MIDI Manufacturers Association"};
static const xtract_source_t sources_midicent[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_midicent_0, 1885, "On the musical scales of various nations", "Journal of the Society of Arts 33(1688)", "page 487, the cent", "https://soundandscience.net/wp-content/uploads/2023/03/435_Ellis1885_MusicalScales_pdf.pdf"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_midicent_1, 2004, "MIDI tuning messages", NULL, "frequency data format, pages 1 and 2, 440 Hz at key number 45H", "https://midi.org/midi-tuning-updated-specification"},
};
static const xtract_argument_descriptor_t arguments_midicent[] = {
    {.name = "frequency", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .accepts = &quantity_fundamental},
};

static const xtract_argument_descriptor_t arguments_lnorm[] = {
    {.name = "order", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .default_value = 2},
    {.name = "filter", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 2, .value_count = 3, .values = values_2, .default_value = 0, .is_whole = XTRACT_TRUE},
};

static const char *const authors_flux_0[] = {"Masri"};
static const char *const authors_flux_1[] = {"Scheirer", "Slaney"};
static const char *const authors_flux_2[] = {"Boeck", "Krebs", "Schedl"};
static const xtract_source_t sources_flux[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_flux_0, 1996, "Computer modelling of sound for transformation and synthesis of musical signals", "PhD thesis, University of Bristol", "section 5.2.3.1, the numerator of equation 5.10, page 139", NULL},
    {XTRACT_SOURCE_FORMULATION, 2, authors_flux_1, 1997, "Construction and evaluation of a robust multifeature speech/music discriminator", "Proceedings of ICASSP 1997, volume 2", "section 2, spectral flux", "doi:10.1109/ICASSP.1997.596192"},
    {XTRACT_SOURCE_FORMULATION, 3, authors_flux_2, 2012, "Evaluating the online capabilities of onset detection methods", "Proceedings of the 13th International Society for Music Information Retrieval Conference", "equation 3", "doi:10.5281/zenodo.1416036"},
};
static const xtract_argument_descriptor_t arguments_flux[] = {
    {.name = "order", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .default_value = 2},
    {.name = "filter", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 2, .value_count = 3, .values = values_2, .default_value = 0, .is_whole = XTRACT_TRUE},
};

static const char *const authors_attack_time_0[] = {"Luce"};
static const char *const authors_attack_time_1[] = {"Krimphoff", "McAdams", "Winsberg"};
static const char *const authors_attack_time_2[] = {"Peeters"};
static const xtract_source_t sources_attack_time[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_attack_time_0, 1963, "Physical correlates of nonpercussive musical instrument tones", "PhD thesis, Massachusetts Institute of Technology", "section 8.1, page 90, and table 8.1.1, page 91", NULL},
    {XTRACT_SOURCE_FORMULATION, 3, authors_attack_time_1, 1994, "Caracterisation du timbre des sons complexes. II. Analyses acoustiques et quantification psychophysique", "Journal de Physique IV 4(C5)", "section 3.2, the time in the logarithm of equation 3", "doi:10.1051/jp4:19945134"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_attack_time_2, 2004, "A large set of audio features for sound description (similarity and classification) in the CUIDADO project", "Technical report, IRCAM", "section 3.1.2.1, the fixed threshold method", NULL},
};
static const xtract_argument_descriptor_t arguments_attack_time[] = {
    {.name = "sample_rate", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .data_property = XTRACT_PROPERTY_SAMPLE_RATE},
    {.name = "start", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 1, .default_value = 0.20000000000000001},
    {.name = "stop", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 1, .default_value = 0.90000000000000002},
};

static const xtract_argument_descriptor_t arguments_decay_time[] = {
    {.name = "sample_rate", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .data_property = XTRACT_PROPERTY_SAMPLE_RATE},
    {.name = "threshold", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 1, .default_value = 0.40000000000000002},
};

static const char *const authors_autocorrelation_0[] = {"Taylor"};
static const char *const authors_autocorrelation_1[] = {"Bartlett"};
static const xtract_source_t sources_autocorrelation[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_autocorrelation_0, 1922, "Diffusion by continuous movements", "Proceedings of the London Mathematical Society s2-20(1)", "equation 12, page 205", "doi:10.1112/plms/s2-20.1.196"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_autocorrelation_1, 1948, "Smoothing Periodograms from Time-Series with Continuous Spectra", "Nature 161(4096)", "equation 2, page 686", "doi:10.1038/161686a0"},
};
static const char *const authors_amdf_0[] = {"Ross", "Shaffer", "Cohen", "Freudberg", "Manley"};
static const xtract_source_t sources_amdf[] = {
    {XTRACT_SOURCE_ORIGIN, 5, authors_amdf_0, 1974, "Average magnitude difference function pitch extractor", "IEEE Transactions on Acoustics, Speech, and Signal Processing 22(5)", "equation 5", "doi:10.1109/TASSP.1974.1162598"},
};
static const char *const authors_asdf_0[] = {"Jacovitti", "Scarano"};
static const xtract_source_t sources_asdf[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_asdf_0, 1993, "Discrete time techniques for time delay estimation", "IEEE Transactions on Signal Processing 41(2)", "equation 3, page 526, between two signals", "doi:10.1109/78.193195"},
};
static const char *const authors_bark_coefficients_0[] = {"Schroeder", "Atal", "Hall"};
static const char *const authors_bark_coefficients_1[] = {"Johnston"};
static const xtract_source_t sources_bark_coefficients[] = {
    {XTRACT_SOURCE_ORIGIN, 3, authors_bark_coefficients_0, 1979, "Optimizing digital speech coders by exploiting masking properties of the human ear", "Journal of the Acoustical Society of America 66(6)", "section III, equation 2, page 1648", "doi:10.1121/1.383662"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_bark_coefficients_1, 1988, "Transform coding of audio signals using perceptual noise criteria", "IEEE Journal on Selected Areas in Communications 6(2)", "section IV-A-1, page 317", "doi:10.1109/49.608"},
};
static const xtract_argument_descriptor_t arguments_bark_coefficients[] = {
    {.name = "band_limits", .kind = XTRACT_ARGUMENT_OBJECT, .type = XTRACT_INTARRAY, .unit = XTRACT_UNIT_NONE, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .builder_count = 1, .builders = built_by_init_bark},
};

static const char *const authors_peak_spectrum_0[] = {"Smith", "Serra"};
static const xtract_source_t sources_peak_spectrum[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_peak_spectrum_0, 1987, "PARSHL: an analysis/synthesis program for non-harmonic sounds based on a sinusoidal representation", "Proceedings of the International Computer Music Conference 1987", "steps 2 to 4, page 291, and section V, page 293, there with the amplitude also from the parabola through the levels in decibels", "hdl:2027/spo.bbp2372.1987.042"},
};
static const xtract_argument_descriptor_t arguments_peak_spectrum[] = {
    {.name = "bin_spacing", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .data_property = XTRACT_PROPERTY_BIN_SPACING},
    {.name = "threshold", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_PERCENT, .min = 0, .max = 100, .default_value = 10},
};

static const char *const authors_autocorrelation_fft_0[] = {"Taylor"};
static const char *const authors_autocorrelation_fft_1[] = {"Bartlett"};
static const xtract_source_t sources_autocorrelation_fft[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_autocorrelation_fft_0, 1922, "Diffusion by continuous movements", "Proceedings of the London Mathematical Society s2-20(1)", "equation 12, page 205", "doi:10.1112/plms/s2-20.1.196"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_autocorrelation_fft_1, 1948, "Smoothing Periodograms from Time-Series with Continuous Spectra", "Nature 161(4096)", "equation 2, page 686", "doi:10.1038/161686a0"},
};
static const char *const authors_filterbank_cepstrum_0[] = {"Bridle", "Brown"};
static const char *const authors_filterbank_cepstrum_1[] = {"Davis", "Mermelstein"};
static const char *const authors_filterbank_cepstrum_2[] = {"Valero", "Alias"};
static const xtract_source_t sources_filterbank_cepstrum[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_filterbank_cepstrum_0, 1974, "An experimental automatic word-recognition system: interim report", "JSRU Report No. 1003, Joint Speech Research Unit, Ruislip, Middlesex", "section 2.2 and appendix II, the spectrum-shape coefficients", NULL},
    {XTRACT_SOURCE_FORMULATION, 2, authors_filterbank_cepstrum_1, 1980, "Comparison of parametric representations for monosyllabic word recognition in continuously spoken sentences", "IEEE Transactions on Acoustics, Speech, and Signal Processing 28(4)", "equation 1, the transform of the log energies of a mel filterbank, there from the coefficient i = 1", "doi:10.1109/TASSP.1980.1163420"},
    {XTRACT_SOURCE_FORMULATION, 2, authors_filterbank_cepstrum_2, 2012, "Gammatone cepstral coefficients: biologically inspired features for non-speech audio classification", "IEEE Transactions on Multimedia 14(6)", "section II-D, equation 5, the transform of the log energies of a gammatone filterbank, there with a scale factor and with the half step on the index of the coefficient", "doi:10.1109/TMM.2012.2199972"},
};
static const xtract_argument_descriptor_t arguments_filterbank_cepstrum[] = {
    {.name = "filterbank", .kind = XTRACT_ARGUMENT_OBJECT, .type = XTRACT_FILTERBANK, .unit = XTRACT_UNIT_NONE, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .builder_count = 2, .builders = built_by_init_mel_filterbank_or_init_gammatone_filterbank},
};

static const char *const authors_dct_0[] = {"Ahmed", "Natarajan", "Rao"};
static const xtract_source_t sources_dct[] = {
    {XTRACT_SOURCE_ORIGIN, 3, authors_dct_0, 1974, "Discrete cosine transform", "IEEE Transactions on Computers C-23(1)", "equation 1, without its scale factors", "doi:10.1109/T-C.1974.223784"},
};
static const xtract_argument_descriptor_t arguments_dct[] = {
    {.name = "table", .kind = XTRACT_ARGUMENT_OBJECT, .type = XTRACT_DCT_TABLE, .unit = XTRACT_UNIT_NONE, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .builder_count = 1, .builders = built_by_init_dct, .is_optional = XTRACT_TRUE},
};

static const xtract_argument_descriptor_t arguments_harmonic_spectrum[] = {
    {.name = "fundamental", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .accepts = &quantity_fundamental, .subject = XTRACT_SUBJECT_SOURCE},
    {.name = "threshold", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 1, .default_value = 0.10000000000000001},
};

static const char *const authors_lpc_0[] = {"Yule"};
static const char *const authors_lpc_1[] = {"Levinson"};
static const xtract_source_t sources_lpc[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_lpc_0, 1927, "On a method of investigating periodicities in disturbed series, with special reference to Wolfer's sunspot numbers", "Philosophical Transactions of the Royal Society of London, Series A 226", "equation 33, page 282", "doi:10.1098/rsta.1927.0007"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_lpc_1, 1946, "The Wiener RMS (root mean square) error criterion in filter design and prediction", "Journal of Mathematics and Physics 25", "equations 17 and 18, page 268, in the reverse order and with the opposite sign", "doi:10.1002/sapm1946251261"},
};
static const char *const authors_lpcc_0[] = {"Atal"};
static const xtract_source_t sources_lpcc[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_lpcc_0, 1974, "Effectiveness of linear prediction characteristics of the speech wave for automatic speaker identification and verification", "Journal of the Acoustical Society of America 55(6)", "equation 15, with predictor coefficients of the opposite sign", "doi:10.1121/1.1914702"},
};
static const xtract_argument_descriptor_t arguments_lpcc[] = {
    {.name = "order", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .default_value = 12, .is_whole = XTRACT_TRUE},
};

static const xtract_argument_descriptor_t arguments_subbands[] = {
    {.name = "feature", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = XTRACT_FEATURES - 1, .value_count = XTRACT_FEATURES, .values = values_3, .default_value = 0, .is_whole = XTRACT_TRUE},
    {.name = "bands", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .default_value = 4, .is_whole = XTRACT_TRUE},
    {.name = "scale", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 1, .value_count = 2, .values = values_4, .default_value = 1, .is_whole = XTRACT_TRUE},
    {.name = "start", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_BINS, .min = 0, .max = (double)XTRACT_MAX_LENGTH, .default_value = 1, .is_whole = XTRACT_TRUE},
};

static const char *const authors_log_filterbank_energies_0[] = {"Davis", "Mermelstein"};
static const char *const authors_log_filterbank_energies_1[] = {"Ganchev", "Fakotakis", "Kokkinakis"};
static const xtract_source_t sources_log_filterbank_energies[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_log_filterbank_energies_0, 1980, "Comparison of parametric representations for monosyllabic word recognition in continuously spoken sentences", "IEEE Transactions on Acoustics, Speech, and Signal Processing 28(4)", "page 359, the log-energy output of each filter", "doi:10.1109/TASSP.1980.1163420"},
    {XTRACT_SOURCE_FORMULATION, 3, authors_log_filterbank_energies_1, 2005, "Comparative evaluation of various MFCC implementations on the speaker verification task", "Proceedings of SPECOM 2005, volume 1, pages 191-194", "section 2.2, equation 15, the natural logarithm, there of the sum of the magnitudes", NULL},
};
static const xtract_argument_descriptor_t arguments_log_filterbank_energies[] = {
    {.name = "filterbank", .kind = XTRACT_ARGUMENT_OBJECT, .type = XTRACT_FILTERBANK, .unit = XTRACT_UNIT_NONE, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .builder_count = 2, .builders = built_by_init_mel_filterbank_or_init_gammatone_filterbank},
};

static const xtract_argument_descriptor_t arguments_windowed[] = {
    {.name = "window", .kind = XTRACT_ARGUMENT_OBJECT, .type = XTRACT_WINDOW, .unit = XTRACT_UNIT_NONE, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .builder_count = 1, .builders = built_by_init_window},
};

static const xtract_argument_descriptor_t arguments_smoothed[] = {
    {.name = "gain", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 1, .default_value = 0.5},
};

static const char *const authors_peak_0[] = {"Dixon"};
static const char *const authors_peak_1[] = {"Boeck", "Krebs", "Schedl"};
static const xtract_source_t sources_peak[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_peak_0, 2006, "Onset detection revisited", "Proceedings of the 9th International Conference on Digital Audio Effects (DAFx-06)", "section 2.6, the first two conditions", "https://www.dafx.de/paper-archive/2006/papers/p_133.pdf"},
    {XTRACT_SOURCE_FORMULATION, 3, authors_peak_1, 2012, "Evaluating the online capabilities of onset detection methods", "Proceedings of the 13th International Society for Music Information Retrieval Conference", "section 2.3.4, conditions 1 and 2 with w2 = w4 = 0", "doi:10.5281/zenodo.1416036"},
};
static const xtract_argument_descriptor_t arguments_peak[] = {
    {.name = "threshold", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_ANY, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .default_value = 0},
};

static const char *const authors_filterbank_entropies_0[] = {"Camarena-Ibarrola", "Chavez"};
static const char *const authors_filterbank_entropies_1[] = {"Rincon", "Beltran", "Tentori", "Favela", "Chavez"};
static const xtract_source_t sources_filterbank_entropies[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_filterbank_entropies_0, 2006, "On musical performances identification, entropy and string matching", "MICAI 2006: Advances in Artificial Intelligence, Lecture Notes in Artificial Intelligence 4293", "section 1.1, equation 2, page 954", "doi:10.1007/11925231_91"},
    {XTRACT_SOURCE_FORMULATION, 5, authors_filterbank_entropies_1, 2013, "A context-aware baby monitor for the automatic selective archiving of the language of infants", "Mexican International Conference on Computer Science (ENC 2013)", "section V.C, equation 5, the same entropy through a mel filterbank", "doi:10.1109/ENC.2013.15"},
};
static const xtract_argument_descriptor_t arguments_filterbank_entropies[] = {
    {.name = "filterbank", .kind = XTRACT_ARGUMENT_OBJECT, .type = XTRACT_FILTERBANK, .unit = XTRACT_UNIT_NONE, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .builder_count = 1, .builders = built_by_init_mel_filterbank},
};

static const char *const authors_spectral_subband_centroids_0[] = {"Paliwal"};
static const xtract_source_t sources_spectral_subband_centroids[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_spectral_subband_centroids_0, 1997, "Spectral subband centroids as features for speech recognition", "Proceedings of the IEEE Workshop on Automatic Speech Recognition and Understanding", "equation 1, there of the power spectrum raised to a power", "doi:10.1109/ASRU.1997.658996"},
};
static const xtract_argument_descriptor_t arguments_spectral_subband_centroids[] = {
    {.name = "filterbank", .kind = XTRACT_ARGUMENT_OBJECT, .type = XTRACT_FILTERBANK, .unit = XTRACT_UNIT_NONE, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .builder_count = 1, .builders = built_by_init_mel_filterbank},
};

static const xtract_argument_descriptor_t arguments_moving_sum[] = {
    {.name = "window", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .default_value = 5, .is_whole = XTRACT_TRUE},
};

static const xtract_argument_descriptor_t arguments_moving_average[] = {
    {.name = "window", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .default_value = 5, .is_whole = XTRACT_TRUE},
};

static const xtract_argument_descriptor_t arguments_moving_variance[] = {
    {.name = "window", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 2, .max = (double)XTRACT_MAX_LENGTH, .default_value = 5, .is_whole = XTRACT_TRUE},
};

static const xtract_argument_descriptor_t arguments_moving_standard_deviation[] = {
    {.name = "window", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 2, .max = (double)XTRACT_MAX_LENGTH, .default_value = 5, .is_whole = XTRACT_TRUE},
};

static const xtract_argument_descriptor_t arguments_moving_max[] = {
    {.name = "window", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .default_value = 5, .is_whole = XTRACT_TRUE},
};

static const xtract_argument_descriptor_t arguments_moving_min[] = {
    {.name = "window", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .default_value = 5, .is_whole = XTRACT_TRUE},
};

static const char *const authors_ewma_average_0[] = {"Brown"};
static const char *const authors_ewma_average_1[] = {"Finch"};
static const xtract_source_t sources_ewma_average[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_ewma_average_0, 1956, "Exponential smoothing for predicting demand", "Arthur D. Little, Inc.", "equations 1 and 2, page 3", "https://www.industrydocuments.ucsf.edu/docs/jzlc0130"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_ewma_average_1, 2009, "Incremental calculation of weighted mean and variance", "Technical note, University of Cambridge Computing Service", "section 9, equations 122 and 128", "https://fanf2.user.srcf.net/hermes/doc/antiforgery/stats.pdf"},
};
static const xtract_argument_descriptor_t arguments_ewma_average[] = {
    {.name = "weight", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 1, .default_value = 0.10000000000000001},
};

static const char *const authors_ewma_variance_0[] = {"Brown"};
static const char *const authors_ewma_variance_1[] = {"Finch"};
static const xtract_source_t sources_ewma_variance[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_ewma_variance_0, 1956, "Exponential smoothing for predicting demand", "Arthur D. Little, Inc.", "note on page 6, the smoothed squares less the square of the smoothed mean", "https://www.industrydocuments.ucsf.edu/docs/jzlc0130"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_ewma_variance_1, 2009, "Incremental calculation of weighted mean and variance", "Technical note, University of Cambridge Computing Service", "section 9, equation 143", "https://fanf2.user.srcf.net/hermes/doc/antiforgery/stats.pdf"},
};
static const xtract_argument_descriptor_t arguments_ewma_variance[] = {
    {.name = "weight", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 1, .default_value = 0.10000000000000001},
};

static const char *const authors_median_absolute_deviation_0[] = {"Gauss"};
static const char *const authors_median_absolute_deviation_1[] = {"Hampel"};
static const xtract_source_t sources_median_absolute_deviation[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_median_absolute_deviation_0, 1816, "Bestimmung der Genauigkeit der Beobachtungen", "Zeitschrift fuer Astronomie 1, reprinted in Werke 4, Koenigliche Gesellschaft der Wissenschaften, Goettingen (1873)", "article 7, page 116 of Werke 4, the median of the errors taken absolutely", "https://archive.org/details/bub_gb_0orB040cRWcC"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_median_absolute_deviation_1, 1974, "The influence curve and its role in robust estimation", "Journal of the American Statistical Association 69(346)", "section 5.2, page 388", "doi:10.1080/01621459.1974.10482962"},
};
static const xtract_argument_descriptor_t arguments_median_absolute_deviation[] = {
    {.name = "median", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_ANY, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .accepts = &quantity_median, .subject = XTRACT_SUBJECT_INPUT},
};

static const char *const authors_hjorth_activity_0[] = {"Hjorth"};
static const xtract_source_t sources_hjorth_activity[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_hjorth_activity_0, 1970, "EEG analysis based on time domain properties", "Electroencephalography and Clinical Neurophysiology 29(3)", "table I", "doi:10.1016/0013-4694(70)90143-4"},
};
static const char *const authors_hjorth_mobility_0[] = {"Hjorth"};
static const xtract_source_t sources_hjorth_mobility[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_hjorth_mobility_0, 1970, "EEG analysis based on time domain properties", "Electroencephalography and Clinical Neurophysiology 29(3)", "table I and page 308", "doi:10.1016/0013-4694(70)90143-4"},
};
static const char *const authors_hjorth_complexity_0[] = {"Hjorth"};
static const xtract_source_t sources_hjorth_complexity[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_hjorth_complexity_0, 1970, "EEG analysis based on time domain properties", "Electroencephalography and Clinical Neurophysiology 29(3)", "table I and page 308", "doi:10.1016/0013-4694(70)90143-4"},
};
static const char *const authors_time_reversal_asymmetry_0[] = {"Pomeau"};
static const char *const authors_time_reversal_asymmetry_1[] = {"Ramsey", "Rothman"};
static const xtract_source_t sources_time_reversal_asymmetry[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_time_reversal_asymmetry_0, 1982, "Symetrie des fluctuations dans le renversement du temps", "Journal de Physique 43(6)", "section 5, page 865", "doi:10.1051/jphys:01982004306085900"},
    {XTRACT_SOURCE_FORMULATION, 2, authors_time_reversal_asymmetry_1, 1996, "Time irreversibility and business cycle asymmetry", "Journal of Money, Credit and Banking 28(1)", "equation 5, and equations 8 and 9 for the estimator", "doi:10.2307/2077963"},
};
static const xtract_argument_descriptor_t arguments_time_reversal_asymmetry[] = {
    {.name = "lag", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .default_value = 1, .is_whole = XTRACT_TRUE},
};

static const char *const authors_spectral_entropy_0[] = {"Powell", "Percival"};
static const char *const authors_spectral_entropy_1[] = {"Inouye", "Shinosaki", "Sakamoto", "Toi", "Ukai", "Iyama", "Katsuda", "Hirano"};
static const xtract_source_t sources_spectral_entropy[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_spectral_entropy_0, 1979, "A spectral entropy method for distinguishing regular and irregular motion of Hamiltonian systems", "Journal of Physics A: Mathematical and General 12(11)", "equations 2.7 and 2.8", "doi:10.1088/0305-4470/12/11/017"},
    {XTRACT_SOURCE_FORMULATION, 8, authors_spectral_entropy_1, 1991, "Quantification of EEG irregularity by use of the entropy of the power spectrum", "Electroencephalography and Clinical Neurophysiology 79(3)", "equations 1 and 2, and page 206 for the division by the largest entropy", "doi:10.1016/0013-4694(91)90138-T"},
};
static const char *const authors_petrosian_fractal_dimension_0[] = {"Katz"};
static const char *const authors_petrosian_fractal_dimension_1[] = {"Petrosian"};
static const xtract_source_t sources_petrosian_fractal_dimension[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_petrosian_fractal_dimension_0, 1988, "Fractals and the analysis of waveforms", "Computers in Biology and Medicine 18(3)", "page 150, equation 6", "doi:10.1016/0010-4825(88)90041-8"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_petrosian_fractal_dimension_1, 1995, "Kolmogorov complexity of finite sequences and recognition of different preictal EEG patterns", "Proceedings of the Eighth IEEE Symposium on Computer-Based Medical Systems", "page 214, binary sequence (c)", "doi:10.1109/CBMS.1995.465426"},
};
static const char *const authors_katz_fractal_dimension_0[] = {"Katz", "George"};
static const char *const authors_katz_fractal_dimension_1[] = {"Katz"};
static const xtract_source_t sources_katz_fractal_dimension[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_katz_fractal_dimension_0, 1985, "Fractals and the analysis of growth paths", "Bulletin of Mathematical Biology 47(2)", "equation 4", "doi:10.1007/BF02460036"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_katz_fractal_dimension_1, 1988, "Fractals and the analysis of waveforms", "Computers in Biology and Medicine 18(3)", "equations 2 to 5, whose distances are between the points (x, y) of a waveform in the plane", "doi:10.1016/0010-4825(88)90041-8"},
};
static const char *const authors_higuchi_fractal_dimension_0[] = {"Higuchi"};
static const xtract_source_t sources_higuchi_fractal_dimension[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_higuchi_fractal_dimension_0, 1988, "Approach to an irregular time series on the basis of the fractal theory", "Physica D 31(2)", "section 2", "doi:10.1016/0167-2789(88)90081-4"},
};
static const xtract_argument_descriptor_t arguments_higuchi_fractal_dimension[] = {
    {.name = "k_max", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 2, .max = (double)XTRACT_MAX_LENGTH, .default_value = 10, .is_whole = XTRACT_TRUE},
};

static const char *const authors_permutation_entropy_0[] = {"Bandt", "Pompe"};
static const char *const authors_permutation_entropy_1[] = {"Cao", "Tung", "Gao", "Protopopescu", "Hively"};
static const xtract_source_t sources_permutation_entropy[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_permutation_entropy_0, 2002, "Permutation entropy: a natural complexity measure for time series", "Physical Review Letters 88(17)", "section II, and section III for the normalisation", "doi:10.1103/PhysRevLett.88.174102"},
    {XTRACT_SOURCE_FORMULATION, 5, authors_permutation_entropy_1, 2004, "Detecting dynamical changes in time series using the permutation entropy", "Physical Review E 70(4)", "section II, the delay and the order of equal values", "doi:10.1103/PhysRevE.70.046217"},
};
static const xtract_argument_descriptor_t arguments_permutation_entropy[] = {
    {.name = "order", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 2, .max = 8, .default_value = 3, .is_whole = XTRACT_TRUE},
    {.name = "delay", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .default_value = 1, .is_whole = XTRACT_TRUE},
};

static const char *const authors_lempel_ziv_complexity_0[] = {"Lempel", "Ziv"};
static const char *const authors_lempel_ziv_complexity_1[] = {"Kaspar", "Schuster"};
static const xtract_source_t sources_lempel_ziv_complexity[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_lempel_ziv_complexity_0, 1976, "On the complexity of finite sequences", "IEEE Transactions on Information Theory 22(1)", "section III", "doi:10.1109/TIT.1976.1055501"},
    {XTRACT_SOURCE_FORMULATION, 2, authors_lempel_ziv_complexity_1, 1987, "Easily calculable measure for the complexity of spatiotemporal patterns", "Physical Review A 36(2)", "figure 1 and equation 1", "doi:10.1103/PhysRevA.36.842"},
};
static const xtract_argument_descriptor_t arguments_lempel_ziv_complexity[] = {
    {.name = "threshold", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_ANY, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .accepts = &quantity_mean, .subject = XTRACT_SUBJECT_INPUT},
};

static const char *const authors_sample_entropy_0[] = {"Richman", "Moorman"};
static const xtract_source_t sources_sample_entropy[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_sample_entropy_0, 2000, "Physiological time-series analysis using approximate entropy and sample entropy", "American Journal of Physiology - Heart and Circulatory Physiology 278(6)", "page H2042", "doi:10.1152/ajpheart.2000.278.6.H2039"},
};
static const xtract_argument_descriptor_t arguments_sample_entropy[] = {
    {.name = "template_length", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .default_value = 2, .is_whole = XTRACT_TRUE},
    {.name = "tolerance", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_ANY, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .default_value = 0.20000000000000001},
};

static const char *const authors_approximate_entropy_0[] = {"Pincus"};
static const xtract_source_t sources_approximate_entropy[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_approximate_entropy_0, 1991, "Approximate entropy as a measure of system complexity", "Proceedings of the National Academy of Sciences of the USA 88(6)", "equations 1, 2, 6 and 10", "doi:10.1073/pnas.88.6.2297"},
};
static const xtract_argument_descriptor_t arguments_approximate_entropy[] = {
    {.name = "template_length", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .default_value = 2, .is_whole = XTRACT_TRUE},
    {.name = "tolerance", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_ANY, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .default_value = 0.20000000000000001},
};

static const char *const authors_periodicity_0[] = {"McLeod", "Wyvill"};
static const xtract_source_t sources_periodicity[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_periodicity_0, 2005, "A smarter way to find pitch", "Proceedings of the International Computer Music Conference, Barcelona", "equations 2, 6 and 9 and section 5", NULL},
};
static const char *const authors_signal_confidence_0[] = {"McLeod", "Wyvill"};
static const xtract_source_t sources_signal_confidence[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_signal_confidence_0, 2005, "A smarter way to find pitch", "Proceedings of the International Computer Music Conference, Barcelona", "equations 2, 6 and 9 and sections 5 and 7", NULL},
};
static const char *const authors_decay_rate_0[] = {"Martin", "Kim"};
static const char *const authors_decay_rate_1[] = {"Peeters"};
static const xtract_source_t sources_decay_rate[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_decay_rate_0, 1998, "Musical instrument identification: a pattern-recognition approach", "136th meeting of the Acoustical Society of America, paper 2pMU9", "table 1, page 6", NULL},
    {XTRACT_SOURCE_FORMULATION, 1, authors_decay_rate_1, 2004, "A large set of audio features for sound description (similarity and classification) in the CUIDADO project", "Technical report, IRCAM", "section 3.1.3.1, where the slope is -alpha and the fit has no threshold", NULL},
};
static const xtract_argument_descriptor_t arguments_decay_rate[] = {
    {.name = "sample_rate", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .data_property = XTRACT_PROPERTY_SAMPLE_RATE},
    {.name = "threshold", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 0.99999999999999989, .default_value = 0.40000000000000002},
};

static const char *const authors_temporal_centroid_0[] = {"Gabor"};
static const char *const authors_temporal_centroid_1[] = {"Ricard"};
static const xtract_source_t sources_temporal_centroid[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_temporal_centroid_0, 1946, "Theory of communication. Part 1: The analysis of information", "Journal of the Institution of Electrical Engineers - Part III 93(26)", "equation 1.12, page 433, the mean epoch", "doi:10.1049/ji-3-2.1946.0074"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_temporal_centroid_1, 2004, "Towards computational morphological description of sound", "Diploma of Advanced Studies, Universitat Pompeu Fabra", "page 65, the temporal centroid to total length ratio, there divided by N and with the sum of n printed for the sum of A(n)", NULL},
};
static const char *const authors_peak_asymmetry_0[] = {"Ricard"};
static const xtract_source_t sources_peak_asymmetry[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_peak_asymmetry_0, 2004, "Towards computational morphological description of sound", "Diploma of Advanced Studies, Universitat Pompeu Fabra", "page 68, of a pitch curve, in words; here the energy is the sum of the squares and the maximum counts in both", NULL},
};
static const char *const authors_cross_correlation_0[] = {"Hooker"};
static const char *const authors_cross_correlation_1[] = {"Wiener"};
static const xtract_source_t sources_cross_correlation[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_cross_correlation_0, 1901, "Correlation of the marriage-rate with trade", "Journal of the Royal Statistical Society 64(3)", "pages 486 to 488, the correlation coefficient", "https://www.jstor.org/stable/2979868"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_cross_correlation_1, 1930, "Generalized harmonic analysis", "Acta Mathematica 55", "equation 9.03, page 183, over a finite record as in equation 3.07, page 133", "doi:10.1007/BF02546511"},
};
static const char *const authors_cross_correlation_lag_0[] = {"Hooker"};
static const char *const authors_cross_correlation_lag_1[] = {"Jacovitti", "Scarano"};
static const xtract_source_t sources_cross_correlation_lag[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_cross_correlation_lag_0, 1901, "Correlation of the marriage-rate with trade", "Journal of the Royal Statistical Society 64(3)", "pages 486 to 488, the lag at the maximum of the curve of coefficients", "https://www.jstor.org/stable/2979868"},
    {XTRACT_SOURCE_FORMULATION, 2, authors_cross_correlation_lag_1, 1993, "Discrete time techniques for time delay estimation", "IEEE Transactions on Signal Processing 41(2)", "equations 2 and 8, page 526, with the opposite sign of the lag", "doi:10.1109/78.193195"},
};
static const char *const authors_kullback_leibler_divergence_0[] = {"Kullback", "Leibler"};
static const xtract_source_t sources_kullback_leibler_divergence[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_kullback_leibler_divergence_0, 1951, "On information and sufficiency", "The Annals of Mathematical Statistics 22(1)", "equation 2.4", "doi:10.1214/aoms/1177729694"},
};
static const char *const authors_itakura_saito_divergence_0[] = {"Itakura", "Saito"};
static const char *const authors_itakura_saito_divergence_1[] = {"Fevotte", "Bertin", "Durrieu"};
static const xtract_source_t sources_itakura_saito_divergence[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_itakura_saito_divergence_0, 1968, "Analysis synthesis telephony based on the maximum likelihood method", "Proceedings of the 6th International Congress on Acoustics, Tokyo, as cited in Gray, Buzo, Gray and Matsuyama (1980), \"Distortion measures for speech processing\", IEEE Transactions on Acoustics, Speech, and Signal Processing 28(4), equation 15", NULL, NULL},
    {XTRACT_SOURCE_FORMULATION, 3, authors_itakura_saito_divergence_1, 2009, "Nonnegative matrix factorization with the Itakura-Saito divergence: with application to music analysis", "Neural Computation 21(3)", "equations 1.3 and 1.6, theorem 1", "doi:10.1162/neco.2008.04-08-771"},
};
static const char *const authors_modified_kullback_leibler_0[] = {"Hainsworth", "Macleod"};
static const char *const authors_modified_kullback_leibler_1[] = {"Brossier"};
static const xtract_source_t sources_modified_kullback_leibler[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_modified_kullback_leibler_0, 2003, "Onset detection in musical audio signals", "Proceedings of the International Computer Music Conference, Singapore", "equations 4 and 5", NULL},
    {XTRACT_SOURCE_FORMULATION, 1, authors_modified_kullback_leibler_1, 2006, "Automatic annotation of musical audio for interactive applications", "PhD thesis, Queen Mary, University of London", "equation 2.9", "https://aubio.org/phd/"},
};
static const xtract_argument_descriptor_t arguments_modified_kullback_leibler[] = {
    {.name = "offset", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_ANY, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .default_value = 9.9999999999999995e-07},
};

static const char *const authors_spectral_contrast_0[] = {"Jiang", "Lu", "Zhang", "Tao", "Cai"};
static const xtract_source_t sources_spectral_contrast[] = {
    {XTRACT_SOURCE_ORIGIN, 5, authors_spectral_contrast_0, 2002, "Music type classification by spectral contrast feature", "Proceedings of the IEEE International Conference on Multimedia and Expo 2002", "equations 1 to 3", "doi:10.1109/ICME.2002.1035731"},
};
static const xtract_argument_descriptor_t arguments_spectral_contrast[] = {
    {.name = "bands", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .default_value = 5, .is_whole = XTRACT_TRUE},
    {.name = "lower_edge", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .default_value = 200},
    {.name = "fraction", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 1, .default_value = 0.02},
};

static const char *const authors_chroma_0[] = {"Fujishima"};
static const xtract_source_t sources_chroma[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_chroma_0, 1999, "Realtime chord recognition of musical sound: a system using Common Lisp Music", "Proceedings of the International Computer Music Conference 1999", "section 2.2, without the scaling to a maximum of 1", NULL},
};
static const xtract_argument_descriptor_t arguments_chroma[] = {
    {.name = "tuning", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .default_value = 440},
    {.name = "lowest", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .default_value = 0},
    {.name = "highest", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .default_value = 0},
};

static const char *const authors_cqt_0[] = {"Gambardella"};
static const char *const authors_cqt_1[] = {"Brown"};
static const char *const authors_cqt_2[] = {"Brown", "Puckette"};
static const xtract_source_t sources_cqt[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_cqt_0, 1967, "Some properties of the cepstrum", "Quarterly Progress Report 87, Research Laboratory of Electronics, Massachusetts Institute of Technology", "section X-B.4, pages 139 and 140", "hdl:1721.1/55666"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_cqt_1, 1991, "Calculation of a constant Q spectral transform", "Journal of the Acoustical Society of America 89(1)", "section II, equation 5", "doi:10.1121/1.400476"},
    {XTRACT_SOURCE_FORMULATION, 2, authors_cqt_2, 1992, "An efficient algorithm for the calculation of a constant Q transform", "Journal of the Acoustical Society of America 92(5)", "equation 5", "doi:10.1121/1.404385"},
};
static const xtract_argument_descriptor_t arguments_cqt[] = {
    {.name = "kernel", .kind = XTRACT_ARGUMENT_OBJECT, .type = XTRACT_CQT_KERNEL, .unit = XTRACT_UNIT_NONE, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .builder_count = 1, .builders = built_by_init_cqt},
};

static const char *const authors_pearson_correlation_0[] = {"Pearson"};
static const xtract_source_t sources_pearson_correlation[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_pearson_correlation_0, 1896, "Mathematical contributions to the theory of evolution. III. Regression, heredity, and panmixia", "Philosophical Transactions of the Royal Society of London, Series A 187", "page 265", "doi:10.1098/rsta.1896.0007"},
};
static const char *const authors_covariance_matrix_0[] = {"Wishart"};
static const xtract_source_t sources_covariance_matrix[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_covariance_matrix_0, 1928, "The generalised product moment distribution in samples from a normal multivariate population", "Biometrika 20A(1/2)", "equation 9, page 38, with a divisor of N", "doi:10.2307/2331939"},
};
static const xtract_argument_descriptor_t arguments_covariance_matrix[] = {
    {.name = "series", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .data_property = XTRACT_PROPERTY_SERIES},
};

static const char *const authors_correlation_matrix_0[] = {"Edgeworth"};
static const char *const authors_correlation_matrix_1[] = {"Pearson"};
static const xtract_source_t sources_correlation_matrix[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_correlation_matrix_0, 1892, "Correlated averages", "The London, Edinburgh, and Dublin Philosophical Magazine and Journal of Science 34(207)", "pages 195 and 201", "doi:10.1080/14786449208620307"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_correlation_matrix_1, 1896, "Mathematical contributions to the theory of evolution. III. Regression, heredity, and panmixia", "Philosophical Transactions of the Royal Society of London, Series A 187", "equation epsilon, page 301, and the determinant R, page 302", "doi:10.1098/rsta.1896.0007"},
};
static const char *const authors_principal_variances_0[] = {"Pearson"};
static const xtract_source_t sources_principal_variances[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_principal_variances_0, 1901, "On lines and planes of closest fit to systems of points in space", "The London, Edinburgh, and Dublin Philosophical Magazine and Journal of Science 2(11)", "equation x, page 562", "doi:10.1080/14786440109462720"},
};
static const char *const authors_coherence_0[] = {"Wiener"};
static const char *const authors_coherence_1[] = {"Carter", "Knapp", "Nuttall"};
static const xtract_source_t sources_coherence[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_coherence_0, 1930, "Generalized harmonic analysis", "Acta Mathematica 55", "section 9, equation 9.57, page 194", "doi:10.1007/BF02546511"},
    {XTRACT_SOURCE_FORMULATION, 3, authors_coherence_1, 1973, "Estimation of the magnitude-squared coherence function via overlapped fast Fourier transform processing", "IEEE Transactions on Audio and Electroacoustics 21(4)", "equations 11 and 12", "doi:10.1109/TAU.1973.1162496"},
};
static const xtract_argument_descriptor_t arguments_coherence[] = {
    {.name = "segment_length", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 2, .max = (double)XTRACT_MAX_LENGTH, .default_value = 256, .is_whole = XTRACT_TRUE},
};

static const char *const authors_grid_moments_0[] = {"Pearson"};
static const xtract_source_t sources_grid_moments[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_grid_moments_0, 1905, "Mathematical contributions to the theory of evolution. XIV. On the general theory of skew correlation and non-linear regression", "Drapers' Company Research Memoirs, Biometric Series II, Dulau and Co., London", "footnote on page 32, the sum over any axes", "https://archive.org/details/cu31924003092917"},
};
static const xtract_argument_descriptor_t arguments_grid_moments[] = {
    {.name = "width", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .data_property = XTRACT_PROPERTY_WIDTH},
};

static const char *const authors_grid_central_moments_0[] = {"Sheppard"};
static const char *const authors_grid_central_moments_1[] = {"Pearson"};
static const xtract_source_t sources_grid_central_moments[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_grid_central_moments_0, 1899, "On the application of the theory of error to cases of normal distribution and normal correlation", "Philosophical Transactions of the Royal Society of London, Series A 192", "section 20, page 126", "doi:10.1098/rsta.1899.0003"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_grid_central_moments_1, 1905, "Mathematical contributions to the theory of evolution. XIV. On the general theory of skew correlation and non-linear regression", "Drapers' Company Research Memoirs, Biometric Series II, Dulau and Co., London", "equation xlii, page 23", "https://archive.org/details/cu31924003092917"},
};
static const xtract_argument_descriptor_t arguments_grid_central_moments[] = {
    {.name = "width", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .data_property = XTRACT_PROPERTY_WIDTH},
};

static const char *const authors_normalised_moments_0[] = {"Hu"};
static const xtract_source_t sources_normalised_moments[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_normalised_moments_0, 1961, "Pattern recognition by moment invariants", "Proceedings of the IRE 49(9)", "equation 6, page 1428", "https://www.worldradiohistory.com/Archive-IRE/60s/IRE-Proceedings-1961-09.pdf"},
};
static const char *const authors_hu_moments_0[] = {"Hu"};
static const char *const authors_hu_moments_1[] = {"Hu"};
static const xtract_source_t sources_hu_moments[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_hu_moments_0, 1961, "Pattern recognition by moment invariants", "Proceedings of the IRE 49(9)", "equations 9 and 11, page 1428, the first six", "https://www.worldradiohistory.com/Archive-IRE/60s/IRE-Proceedings-1961-09.pdf"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_hu_moments_1, 1962, "Visual pattern recognition by moment invariants", "IRE Transactions on Information Theory 8(2)", "equations 61 and 62", "doi:10.1109/TIT.1962.1057692"},
};
static const xtract_argument_descriptor_t arguments_quantise[] = {
    {.name = "lower", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_ANY, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .accepts = &quantity_lowest_value, .subject = XTRACT_SUBJECT_INPUT},
    {.name = "upper", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_ANY, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .accepts = &quantity_highest_value, .subject = XTRACT_SUBJECT_INPUT},
    {.name = "levels", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = 2147483647, .result_property = XTRACT_PROPERTY_LEVELS, .default_value = 256, .is_whole = XTRACT_TRUE},
};

static const xtract_argument_descriptor_t arguments_histogram[] = {
    {.name = "levels", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .data_property = XTRACT_PROPERTY_LEVELS},
};

static const char *const authors_cooccurrence_matrix_0[] = {"Rosenfeld", "Huang", "Schneider"};
static const char *const authors_cooccurrence_matrix_1[] = {"Haralick"};
static const xtract_source_t sources_cooccurrence_matrix[] = {
    {XTRACT_SOURCE_ORIGIN, 3, authors_cooccurrence_matrix_0, 1969, "An application of cluster detection to text and picture processing", "IEEE Transactions on Information Theory 15(6)", "section III-E, page 679", "doi:10.1109/TIT.1969.1054378"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_cooccurrence_matrix_1, 1971, "On a texture-context feature extraction algorithm for remotely sensed imagery", "1971 IEEE Conference on Decision and Control", "page 651 and figure 3", "doi:10.1109/CDC.1971.271084"},
};
static const xtract_argument_descriptor_t arguments_cooccurrence_matrix[] = {
    {.name = "width", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .data_property = XTRACT_PROPERTY_WIDTH},
    {.name = "levels", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .data_property = XTRACT_PROPERTY_LEVELS},
    {.name = "column_offset", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = -(double)XTRACT_MAX_LENGTH, .max = (double)XTRACT_MAX_LENGTH, .default_value = 1, .is_whole = XTRACT_TRUE},
    {.name = "row_offset", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = -(double)XTRACT_MAX_LENGTH, .max = (double)XTRACT_MAX_LENGTH, .default_value = 0, .is_whole = XTRACT_TRUE},
    {.name = "symmetric", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 1, .value_count = 2, .values = values_5, .default_value = 1, .is_whole = XTRACT_TRUE},
};

static const char *const authors_cooccurrence_contrast_0[] = {"Haralick"};
static const xtract_source_t sources_cooccurrence_contrast[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_cooccurrence_contrast_0, 1971, "On a texture-context feature extraction algorithm for remotely sensed imagery", "1971 IEEE Conference on Decision and Control", "page 652, the angular second moment difference", "doi:10.1109/CDC.1971.271084"},
};
static const char *const authors_cooccurrence_correlation_0[] = {"Haralick"};
static const xtract_source_t sources_cooccurrence_correlation[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_cooccurrence_correlation_0, 1971, "On a texture-context feature extraction algorithm for remotely sensed imagery", "1971 IEEE Conference on Decision and Control", "page 652, the correlation between neighboring grey tones", "doi:10.1109/CDC.1971.271084"},
};
static const char *const authors_angular_second_moment_0[] = {"Haralick"};
static const xtract_source_t sources_angular_second_moment[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_angular_second_moment_0, 1971, "On a texture-context feature extraction algorithm for remotely sensed imagery", "1971 IEEE Conference on Decision and Control", "page 652, the angular second moment", "doi:10.1109/CDC.1971.271084"},
};
static const char *const authors_inverse_difference_moment_0[] = {"Haralick"};
static const xtract_source_t sources_inverse_difference_moment[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_inverse_difference_moment_0, 1971, "On a texture-context feature extraction algorithm for remotely sensed imagery", "1971 IEEE Conference on Decision and Control", "page 652, the angular second moment inverse difference", "doi:10.1109/CDC.1971.271084"},
};
static const char *const authors_local_binary_patterns_0[] = {"Ojala", "Pietikainen", "Harwood"};
static const char *const authors_local_binary_patterns_1[] = {"Ojala", "Pietikainen", "Maenpaa"};
static const xtract_source_t sources_local_binary_patterns[] = {
    {XTRACT_SOURCE_ORIGIN, 3, authors_local_binary_patterns_0, 1994, "Performance evaluation of texture measures with classification based on Kullback discrimination of distributions", "Proceedings of the 12th International Conference on Pattern Recognition 1", "pages 582 and 583, figure 1", "doi:10.1109/ICPR.1994.576366"},
    {XTRACT_SOURCE_FORMULATION, 3, authors_local_binary_patterns_1, 2000, "Gray scale and rotation invariant texture classification with local binary patterns", "European Conference on Computer Vision 2000, Lecture Notes in Computer Science 1842", "equations 6 and 9, pages 407 to 409", "doi:10.1007/3-540-45054-8_27"},
};
static const xtract_argument_descriptor_t arguments_local_binary_patterns[] = {
    {.name = "width", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_INT, .unit = XTRACT_UNIT_NONE, .min = 3, .max = (double)XTRACT_MAX_LENGTH, .data_property = XTRACT_PROPERTY_WIDTH},
};

static const xtract_argument_descriptor_t arguments_last_n[] = {
    {.name = "state", .kind = XTRACT_ARGUMENT_OBJECT, .type = XTRACT_LAST_N_STATE, .unit = XTRACT_UNIT_NONE, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .builder_count = 1, .builders = built_by_last_n_state_new},
};

static const xtract_argument_descriptor_t arguments_magnitude_spectrum[] = {
    {.name = "bin_spacing", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .data_property = XTRACT_PROPERTY_BIN_SPACING},
};

static const char *const authors_power_spectrum_0[] = {"Schuster"};
static const xtract_source_t sources_power_spectrum[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_power_spectrum_0, 1900, "The periodogram of magnetic declination as obtained from the records of the Greenwich Observatory during the years 1871-1895", "Memoirs Presented to the Cambridge Philosophical Society on the Occasion of the Jubilee of Sir George Gabriel Stokes, Cambridge University Press", "equations 1 and 2, page 108", "https://archive.org/details/transactions-of-the-cambridge-philosophical-society-vol-18"},
};
static const xtract_argument_descriptor_t arguments_power_spectrum[] = {
    {.name = "bin_spacing", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .data_property = XTRACT_PROPERTY_BIN_SPACING},
};

static const xtract_argument_descriptor_t arguments_log_spectrum[] = {
    {.name = "bin_spacing", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .data_property = XTRACT_PROPERTY_BIN_SPACING},
};

static const xtract_argument_descriptor_t arguments_phase_spectrum[] = {
    {.name = "bin_spacing", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .data_property = XTRACT_PROPERTY_BIN_SPACING},
};

static const char *const authors_log_0[] = {"Delboeuf"};
static const char *const authors_log_1[] = {"Boeck", "Krebs", "Schedl"};
static const xtract_source_t sources_log[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_log_0, 1873, "Etude psychophysique. Recherches theoriques et experimentales sur la mesure des sensations et specialement des sensations de lumiere et de fatigue", "Memoires couronnes et autres memoires publies par l'Academie royale de Belgique, collection in-8, volume 23", "page 35, equation B", "doi:10.3406/marb.1873.2218"},
    {XTRACT_SOURCE_FORMULATION, 3, authors_log_1, 2012, "Evaluating the online capabilities of onset detection methods", "Proceedings of the 13th International Society for Music Information Retrieval Conference", "equation 1", "doi:10.5281/zenodo.1416036"},
};
static const xtract_argument_descriptor_t arguments_log[] = {
    {.name = "lambda", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .default_value = 1},
};

static const char *const authors_normalised_cross_correlation_0[] = {"Hooker"};
static const char *const authors_normalised_cross_correlation_1[] = {"Jenkins", "Watts"};
static const xtract_source_t sources_normalised_cross_correlation[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_normalised_cross_correlation_0, 1901, "Correlation of the marriage-rate with trade", "Journal of the Royal Statistical Society 64(3)", "pages 486 to 488", "https://www.jstor.org/stable/2979868"},
    {XTRACT_SOURCE_FORMULATION, 2, authors_normalised_cross_correlation_1, 1968, "Spectral Analysis and Its Applications", "Holden-Day", "equations 9.3.5 and 9.3.14, pages 383 and 384, with the opposite sign of the lag", NULL},
};
static const xtract_argument_descriptor_t arguments_spectrum_with_nyquist[] = {
    {.name = "nyquist_coefficient", .kind = XTRACT_ARGUMENT_RESULT, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_ANY, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .accepts = &quantity_nyquist_coefficient, .subject = XTRACT_SUBJECT_SOURCE},
};

static const char *const authors_filterbank_energies_0[] = {"Davis", "Mermelstein"};
static const char *const authors_filterbank_energies_1[] = {"Young", "Evermann", "Gales", "Hain", "Kershaw", "Liu", "Moore", "Odell", "Ollason", "Povey", "Valtchev", "Woodland"};
static const xtract_source_t sources_filterbank_energies[] = {
    {XTRACT_SOURCE_ORIGIN, 2, authors_filterbank_energies_0, 1980, "Comparison of parametric representations for monosyllabic word recognition in continuously spoken sentences", "IEEE Transactions on Acoustics, Speech, and Signal Processing 28(4)", "page 359, the energy output of each filter", "doi:10.1109/TASSP.1980.1163420"},
    {XTRACT_SOURCE_FORMULATION, 12, authors_filterbank_energies_1, 2009, "The HTK book, for HTK version 3.4", "Cambridge University Engineering Department", "section 5.4, the weighted sum of each channel, of the power when USEPOWER is set", NULL},
};
static const xtract_argument_descriptor_t arguments_filterbank_energies[] = {
    {.name = "filterbank", .kind = XTRACT_ARGUMENT_OBJECT, .type = XTRACT_FILTERBANK, .unit = XTRACT_UNIT_NONE, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .builder_count = 2, .builders = built_by_init_mel_filterbank_or_init_gammatone_filterbank},
};

static const char *const authors_spectral_valleys_0[] = {"Jiang", "Lu", "Zhang", "Tao", "Cai"};
static const xtract_source_t sources_spectral_valleys[] = {
    {XTRACT_SOURCE_ORIGIN, 5, authors_spectral_valleys_0, 2002, "Music type classification by spectral contrast feature", "Proceedings of the IEEE International Conference on Multimedia and Expo 2002", "equation 2", "doi:10.1109/ICME.2002.1035731"},
};
static const xtract_argument_descriptor_t arguments_spectral_valleys[] = {
    {.name = "bands", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 1, .max = (double)XTRACT_MAX_LENGTH, .default_value = 5, .is_whole = XTRACT_TRUE},
    {.name = "lower_edge", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .default_value = 200},
    {.name = "fraction", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 0, .max = 1, .default_value = 0.02},
};

static const char *const authors_welch_spectrum_0[] = {"Bartlett"};
static const char *const authors_welch_spectrum_1[] = {"Welch"};
static const xtract_source_t sources_welch_spectrum[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_welch_spectrum_0, 1948, "Smoothing Periodograms from Time-Series with Continuous Spectra", "Nature 161(4096)", "page 686", "doi:10.1038/161686a0"},
    {XTRACT_SOURCE_FORMULATION, 1, authors_welch_spectrum_1, 1967, "The use of fast Fourier transform for the estimation of power spectra: A method based on time averaging over short, modified periodograms", "IEEE Transactions on Audio and Electroacoustics 15(2)", "page 70, the method, whose n runs from 0 to L/2", "doi:10.1109/TAU.1967.1161901"},
};
static const xtract_argument_descriptor_t arguments_welch_spectrum[] = {
    {.name = "segment_length", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = 2, .max = (double)XTRACT_MAX_LENGTH, .default_value = 256, .is_whole = XTRACT_TRUE},
    {.name = "sample_rate", .kind = XTRACT_ARGUMENT_PROPERTY, .type = XTRACT_FLOAT, .unit = XTRACT_HERTZ, .min = 0, .max = XTRACT_UNBOUNDED_MAX, .data_property = XTRACT_PROPERTY_SAMPLE_RATE},
};

static const char *const authors_power_mean_0[] = {"Bienayme"};
static const char *const authors_power_mean_1[] = {"Hardy", "Littlewood", "Polya"};
static const xtract_source_t sources_power_mean[] = {
    {XTRACT_SOURCE_ORIGIN, 1, authors_power_mean_0, 1840, "Quelques proprietes des moyens arithmetiques de puissances de quantites positives", "L'Institut 342, volume 8, pages 216-217, as cited in the translation of Pulskamp (2010), Xavier University", NULL, NULL},
    {XTRACT_SOURCE_FORMULATION, 3, authors_power_mean_1, 1934, "Inequalities", "Cambridge University Press", "sections 2.1 and 2.3", NULL},
};
static const xtract_argument_descriptor_t arguments_power_mean[] = {
    {.name = "order", .kind = XTRACT_ARGUMENT_SETTING, .type = XTRACT_FLOAT, .unit = XTRACT_UNIT_NONE, .min = XTRACT_UNBOUNDED_MIN, .max = XTRACT_UNBOUNDED_MAX, .default_value = 1},
};

const xtract_function_descriptor_t xtract_descriptor_table[XTRACT_FEATURES] = {
    [XTRACT_MEAN] = {
        .id = XTRACT_MEAN,
        .name = "mean",
        .title = "Mean",
        .description = "Extract the mean of an input vector",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_ANY}},
    },
    [XTRACT_VARIANCE] = {
        .id = XTRACT_VARIANCE,
        .name = "variance",
        .title = "Variance",
        .description = "Extract the variance of an input vector",
        .source_count = 1,
        .sources = sources_variance,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 2"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_ANY_SQUARED}},
    },
    [XTRACT_STANDARD_DEVIATION] = {
        .id = XTRACT_STANDARD_DEVIATION,
        .name = "standard_deviation",
        .title = "Standard Deviation",
        .description = "Extract the standard deviation of an input vector",
        .source_count = 1,
        .sources = sources_standard_deviation,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_NO_DATA, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 0"},
        .argc = 1,
        .argv = arguments_standard_deviation,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_ANY}},
    },
    [XTRACT_AVERAGE_DEVIATION] = {
        .id = XTRACT_AVERAGE_DEVIATION,
        .name = "average_deviation",
        .title = "Average Deviation",
        .description = "Extract the average deviation of an input vector",
        .source_count = 2,
        .sources = sources_average_deviation,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_ANY}},
    },
    [XTRACT_SKEWNESS] = {
        .id = XTRACT_SKEWNESS,
        .name = "skewness",
        .title = "Skewness",
        .description = "Extract the skewness of an input vector",
        .source_count = 2,
        .sources = sources_skewness,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 1,
        .argv = arguments_skewness,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_KURTOSIS] = {
        .id = XTRACT_KURTOSIS,
        .name = "kurtosis",
        .title = "Kurtosis",
        .description = "Extract the kurtosis of an input vector",
        .source_count = 2,
        .sources = sources_kurtosis,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 1,
        .argv = arguments_kurtosis,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_SPECTRAL_VARIANCE] = {
        .id = XTRACT_SPECTRAL_VARIANCE,
        .name = "spectral_variance",
        .title = "Spectral Variance",
        .description = "Extract the variance of an input spectrum",
        .source_count = 2,
        .sources = sources_spectral_variance,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_IN_ANY_ORDER, 2, accepted_spectral_variance, 1, "N >= 2 && N % 2 == 0"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_HERTZ_SQUARED}},
    },
    [XTRACT_SPECTRAL_STANDARD_DEVIATION] = {
        .id = XTRACT_SPECTRAL_STANDARD_DEVIATION,
        .name = "spectral_standard_deviation",
        .title = "Spectral Standard Deviation",
        .description = "Extract the standard deviation of an input spectrum",
        .source_count = 2,
        .sources = sources_spectral_standard_deviation,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_NO_DATA, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 0"},
        .argc = 1,
        .argv = arguments_spectral_standard_deviation,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_HERTZ}},
    },
    [XTRACT_SPECTRAL_SKEWNESS] = {
        .id = XTRACT_SPECTRAL_SKEWNESS,
        .name = "spectral_skewness",
        .title = "Spectral Skewness",
        .description = "Extract the skewness of an input spectrum",
        .source_count = 3,
        .sources = sources_spectral_skewness,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_IN_ANY_ORDER, 2, accepted_spectral_skewness, 1, "N >= 2 && N % 2 == 0"},
        .argc = 1,
        .argv = arguments_spectral_skewness,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_SPECTRAL_KURTOSIS] = {
        .id = XTRACT_SPECTRAL_KURTOSIS,
        .name = "spectral_kurtosis",
        .title = "Spectral Kurtosis",
        .description = "Extract the kurtosis of an input spectrum",
        .source_count = 2,
        .sources = sources_spectral_kurtosis,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_IN_ANY_ORDER, 2, accepted_spectral_kurtosis, 1, "N >= 2 && N % 2 == 0"},
        .argc = 1,
        .argv = arguments_spectral_kurtosis,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {-2, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_SPECTRAL_CENTROID] = {
        .id = XTRACT_SPECTRAL_CENTROID,
        .name = "spectral_centroid",
        .title = "Spectral Centroid",
        .description = "Extract the spectral centroid of a spectrum",
        .source_count = 2,
        .sources = sources_spectral_centroid,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_IN_ANY_ORDER, 2, accepted_spectral_centroid, 1, "N >= 2 && N % 2 == 0"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_HERTZ}},
    },
    [XTRACT_IRREGULARITY_K] = {
        .id = XTRACT_IRREGULARITY_K,
        .name = "irregularity_k",
        .title = "Irregularity I",
        .description = "Extract the irregularity (type I) of a spectrum",
        .source_count = 1,
        .sources = sources_irregularity_k,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_NO_DATA, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 0"},
        .argc = 1,
        .argv = arguments_irregularity_k,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_IRREGULARITY_J] = {
        .id = XTRACT_IRREGULARITY_J,
        .name = "irregularity_j",
        .title = "Irregularity II",
        .description = "Extract the irregularity (type II) of a spectrum",
        .source_count = 1,
        .sources = sources_irregularity_j,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_PEAKS, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_IN_ANY_ORDER, 3, accepted_irregularity_j, 1, "N >= 2 && N % 2 == 0"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_TRISTIMULUS_1] = {
        .id = XTRACT_TRISTIMULUS_1,
        .name = "tristimulus_1",
        .title = "Tristimulus I",
        .description = "Extract the tristimulus (type I) of a spectrum",
        .source_count = 2,
        .sources = sources_tristimulus_1,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_HARMONICS, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_IN_ANY_ORDER, 1, accepted_tristimulus_1, 1, "N >= 2 && N % 2 == 0"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, 1, XTRACT_UNIT_NONE}},
    },
    [XTRACT_TRISTIMULUS_2] = {
        .id = XTRACT_TRISTIMULUS_2,
        .name = "tristimulus_2",
        .title = "Tristimulus II",
        .description = "Extract the tristimulus (type II) of a spectrum",
        .source_count = 2,
        .sources = sources_tristimulus_2,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_HARMONICS, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_IN_ANY_ORDER, 1, accepted_tristimulus_2, 1, "N >= 2 && N % 2 == 0"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, 1, XTRACT_UNIT_NONE}},
    },
    [XTRACT_TRISTIMULUS_3] = {
        .id = XTRACT_TRISTIMULUS_3,
        .name = "tristimulus_3",
        .title = "Tristimulus III",
        .description = "Extract the tristimulus (type III) of a spectrum",
        .source_count = 2,
        .sources = sources_tristimulus_3,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_HARMONICS, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_IN_ANY_ORDER, 1, accepted_tristimulus_3, 1, "N >= 2 && N % 2 == 0"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, 1, XTRACT_UNIT_NONE}},
    },
    [XTRACT_SMOOTHNESS] = {
        .id = XTRACT_SMOOTHNESS,
        .name = "smoothness",
        .title = "Spectral Smoothness",
        .description = "Extract the spectral smoothness of a spectrum",
        .source_count = 2,
        .sources = sources_smoothness,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_PEAKS, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_IN_ANY_ORDER, 2, accepted_smoothness, 1, "N >= 6 && N % 2 == 0"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_DECIBELS}},
    },
    [XTRACT_ZCR] = {
        .id = XTRACT_ZCR,
        .name = "zcr",
        .title = "Zero Crossing Rate",
        .description = "Extract the zero crossing rate of a vector",
        .source_count = 2,
        .sources = sources_zcr,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_AUDIO_SAMPLES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_ROLLOFF] = {
        .id = XTRACT_ROLLOFF,
        .name = "rolloff",
        .title = "Spectral Rolloff",
        .description = "Extract the rolloff point of a spectrum",
        .source_count = 2,
        .sources = sources_rolloff,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_MAGNITUDES, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_rolloff, 1, "N >= 1"},
        .argc = 2,
        .argv = arguments_rolloff,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_HERTZ}},
    },
    [XTRACT_LOUDNESS] = {
        .id = XTRACT_LOUDNESS,
        .name = "loudness",
        .title = "Loudness",
        .description = "Extract the loudness of a signal from its spectrum",
        .source_count = 2,
        .sources = sources_loudness,
        .validation_level = 3,
        .tags = XTRACT_TAG_SOUND,
        .data = {XTRACT_BARK_COEFFS, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_loudness, 1, "N >= 1 && N <= XTRACT_BARK_BANDS"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_FLATNESS] = {
        .id = XTRACT_FLATNESS,
        .name = "flatness",
        .title = "Spectral Flatness",
        .description = "Extract the spectral flatness of a spectrum",
        .source_count = 1,
        .sources = sources_flatness,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_MAGNITUDES, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_flatness, 1, "N >= 1"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, 1, XTRACT_UNIT_NONE}},
    },
    [XTRACT_FLATNESS_DB] = {
        .id = XTRACT_FLATNESS_DB,
        .name = "flatness_db",
        .title = "Log Spectral Flatness",
        .description = "Extract the log spectral flatness of a spectrum",
        .source_count = 1,
        .sources = sources_flatness_db,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_NO_DATA, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 0"},
        .argc = 1,
        .argv = arguments_flatness_db,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, 0, XTRACT_DECIBELS}},
    },
    [XTRACT_TONALITY] = {
        .id = XTRACT_TONALITY,
        .name = "tonality",
        .title = "Tonality",
        .description = "Extract the tonality of a spectrum",
        .source_count = 1,
        .sources = sources_tonality,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_NO_DATA, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 0"},
        .argc = 1,
        .argv = arguments_tonality,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, 1, XTRACT_UNIT_NONE}},
    },
    [XTRACT_CREST] = {
        .id = XTRACT_CREST,
        .name = "crest",
        .title = "Spectral Crest Measure",
        .description = "Extract the spectral crest measure of a spectrum",
        .source_count = 1,
        .sources = sources_crest,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_NO_DATA, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 0"},
        .argc = 2,
        .argv = arguments_crest,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {1, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_NOISINESS] = {
        .id = XTRACT_NOISINESS,
        .name = "noisiness",
        .title = "Noisiness",
        .description = "Extract the noisiness of a power spectrum",
        .source_count = 1,
        .sources = sources_noisiness,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_ASCENDING, 1, accepted_noisiness, 1, "N >= 2 && N % 2 == 0"},
        .argc = 3,
        .argv = arguments_noisiness,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_RMS_AMPLITUDE] = {
        .id = XTRACT_RMS_AMPLITUDE,
        .name = "rms_amplitude",
        .title = "RMS Amplitude",
        .description = "Extract the RMS amplitude of a signal",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_AUDIO_SAMPLES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_ANY}},
    },
    [XTRACT_SPECTRAL_INHARMONICITY] = {
        .id = XTRACT_SPECTRAL_INHARMONICITY,
        .name = "spectral_inharmonicity",
        .title = "Inharmonicity",
        .description = "Extract the inharmonicity of a spectrum",
        .source_count = 2,
        .sources = sources_spectral_inharmonicity,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_PEAKS, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_NOT_DESCENDING, 1, accepted_spectral_inharmonicity, 1, "N >= 2 && N % 2 == 0"},
        .argc = 1,
        .argv = arguments_spectral_inharmonicity,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, 1, XTRACT_UNIT_NONE}},
    },
    [XTRACT_ODD_EVEN_RATIO] = {
        .id = XTRACT_ODD_EVEN_RATIO,
        .name = "odd_even_ratio",
        .title = "Odd/even Harmonic Ratio",
        .description = "Extract the odd-to-even harmonic ratio of a spectrum",
        .source_count = 2,
        .sources = sources_odd_even_ratio,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_HARMONICS, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_IN_ANY_ORDER, 1, accepted_odd_even_ratio, 1, "N >= 2 && N % 2 == 0"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_SHARPNESS] = {
        .id = XTRACT_SHARPNESS,
        .name = "sharpness",
        .title = "Spectral Sharpness",
        .description = "Extract the spectral sharpness of a spectrum",
        .source_count = 2,
        .sources = sources_sharpness,
        .validation_level = 3,
        .tags = XTRACT_TAG_SOUND,
        .data = {XTRACT_BARK_COEFFS, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_sharpness, 1, "N >= 1 && N <= XTRACT_BARK_BANDS"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_SPECTRAL_SLOPE] = {
        .id = XTRACT_SPECTRAL_SLOPE,
        .name = "spectral_slope",
        .title = "Spectral Slope",
        .description = "Extract the spectral slope of a spectrum",
        .source_count = 2,
        .sources = sources_spectral_slope,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_IN_ANY_ORDER, 3, accepted_spectral_slope, 1, "N >= 2 && N % 2 == 0"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_PER_HERTZ}},
    },
    [XTRACT_LOWEST_VALUE] = {
        .id = XTRACT_LOWEST_VALUE,
        .name = "lowest_value",
        .title = "Lowest Value",
        .description = "Extract the lowest value from an input vector",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 1,
        .argv = arguments_lowest_value,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_ANY}},
    },
    [XTRACT_HIGHEST_VALUE] = {
        .id = XTRACT_HIGHEST_VALUE,
        .name = "highest_value",
        .title = "Highest Value",
        .description = "Extract the highest value from an input vector",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_ANY}},
    },
    [XTRACT_SUM] = {
        .id = XTRACT_SUM,
        .name = "sum",
        .title = "Sum of Values",
        .description = "Extract the sum of the values in an input vector",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_ANY}},
    },
    [XTRACT_NONZERO_COUNT] = {
        .id = XTRACT_NONZERO_COUNT,
        .name = "nonzero_count",
        .title = "Non-zero count",
        .description = "Extract the number of non-zero elements in the input vector",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_HPS] = {
        .id = XTRACT_HPS,
        .name = "hps",
        .title = "Harmonic Product Spectrum",
        .description = "Extract the harmonic product spectrum of a spectrum",
        .source_count = 3,
        .sources = sources_hps,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_EQUAL_STEPS, 1, accepted_hps, 1, "N % 2 == 0 && N > 4 * harmonics"},
        .argc = 1,
        .argv = arguments_hps,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_HERTZ}},
    },
    [XTRACT_F0] = {
        .id = XTRACT_F0,
        .name = "f0",
        .title = "Fundamental Frequency",
        .description = "Extract the fundamental frequency of a signal",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_AUDIO_SAMPLES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 1,
        .argv = arguments_f0,
        .relation = "sample_rate > 0.0",
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_HERTZ}},
    },
    [XTRACT_FAILSAFE_F0] = {
        .id = XTRACT_FAILSAFE_F0,
        .name = "failsafe_f0",
        .title = "Fundamental Frequency (failsafe)",
        .description = "Extract the fundamental frequency of a signal (failsafe)",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_AUDIO_SAMPLES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 2 && is_power_of_two(N)"},
        .argc = 1,
        .argv = arguments_failsafe_f0,
        .relation = "sample_rate > 0.0",
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_HERTZ}},
    },
    [XTRACT_WAVELET_F0] = {
        .id = XTRACT_WAVELET_F0,
        .name = "wavelet_f0",
        .title = "Fundamental Frequency (wavelet method)",
        .description = "Extract the fundamental frequency of a signal (wavelet method)",
        .source_count = 1,
        .sources = sources_wavelet_f0,
        .validation_level = 1,
        .tags = 0,
        .data = {XTRACT_AUDIO_SAMPLES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 1,
        .argv = arguments_wavelet_f0,
        .relation = "sample_rate > 0.0",
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_HERTZ}},
    },
    [XTRACT_MCLEOD_F0] = {
        .id = XTRACT_MCLEOD_F0,
        .name = "mcleod_f0",
        .title = "Fundamental Frequency (McLeod Pitch Method)",
        .description = "Extract the fundamental frequency of a signal (McLeod method)",
        .source_count = 1,
        .sources = sources_mcleod_f0,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_AUDIO_SAMPLES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 1,
        .argv = arguments_mcleod_f0,
        .relation = "sample_rate > 0.0",
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_HERTZ}},
    },
    [XTRACT_MIDICENT] = {
        .id = XTRACT_MIDICENT,
        .name = "midicent",
        .title = "Frequency to MIDI Cent conversion",
        .description = "Convert frequency in Hertz to Pitch in MIDI cents",
        .source_count = 2,
        .sources = sources_midicent,
        .validation_level = 3,
        .tags = XTRACT_TAG_SOUND,
        .data = {XTRACT_NO_DATA, XTRACT_UNIT_NONE, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 0"},
        .argc = 1,
        .argv = arguments_midicent,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, 12799, XTRACT_MIDI_CENT}},
    },
    [XTRACT_LNORM] = {
        .id = XTRACT_LNORM,
        .name = "lnorm",
        .title = "L-norm",
        .description = "Extract the L-norm of a vector",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_lnorm, 1, "N >= 1"},
        .argc = 2,
        .argv = arguments_lnorm,
        .relation = "order > 0.0",
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_TRUE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_ANY}},
    },
    [XTRACT_FLUX] = {
        .id = XTRACT_FLUX,
        .name = "flux",
        .title = "Spectral Flux",
        .description = "Extract the spectral flux of a spectrum",
        .source_count = 3,
        .sources = sources_flux,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SUBFRAMES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 2, accepted_flux, 2, "N >= 2 && N % 2 == 0"},
        .argc = 2,
        .argv = arguments_flux,
        .relation = "order > 0.0",
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_TRUE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_ANY}},
    },
    [XTRACT_ATTACK_TIME] = {
        .id = XTRACT_ATTACK_TIME,
        .name = "attack_time",
        .title = "Attack Time",
        .description = "Extract the attack time of an envelope",
        .source_count = 3,
        .sources = sources_attack_time,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 3,
        .argv = arguments_attack_time,
        .relation = "sample_rate > 0.0",
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_SECONDS}},
    },
    [XTRACT_DECAY_TIME] = {
        .id = XTRACT_DECAY_TIME,
        .name = "decay_time",
        .title = "Decay Time",
        .description = "Extract the decay time of an envelope",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 2,
        .argv = arguments_decay_time,
        .relation = "sample_rate > 0.0",
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_SECONDS}},
    },
    [XTRACT_DIFFERENCE_VECTOR] = {
        .id = XTRACT_DIFFERENCE_VECTOR,
        .name = "difference_vector",
        .title = "Difference vector",
        .description = "Extract the difference between two vectors",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SUBFRAMES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_difference_vector, 2, "N >= 2 && N % 2 == 0"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_TRUE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, "N / 2"}},
    },
    [XTRACT_AUTOCORRELATION] = {
        .id = XTRACT_AUTOCORRELATION,
        .name = "autocorrelation",
        .title = "Autocorrelation",
        .description = "Extract the autocorrelation of a signal",
        .source_count = 2,
        .sources = sources_autocorrelation,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_AUDIO_SAMPLES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY_SQUARED, "N"}},
    },
    [XTRACT_AMDF] = {
        .id = XTRACT_AMDF,
        .name = "amdf",
        .title = "Average Magnitude Difference Function",
        .description = "Extract the AMDF of a signal",
        .source_count = 1,
        .sources = sources_amdf,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_AUDIO_SAMPLES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, "N"}},
    },
    [XTRACT_ASDF] = {
        .id = XTRACT_ASDF,
        .name = "asdf",
        .title = "Average Squared Difference Function",
        .description = "Extract the ASDF of a signal",
        .source_count = 1,
        .sources = sources_asdf,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_AUDIO_SAMPLES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY_SQUARED, "N"}},
    },
    [XTRACT_BARK_COEFFICIENTS] = {
        .id = XTRACT_BARK_COEFFICIENTS,
        .name = "bark_coefficients",
        .title = "Bark Coefficients",
        .description = "Extract the energy of each Bark band from a power spectrum",
        .source_count = 2,
        .sources = sources_bark_coefficients,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_MAGNITUDES, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_bark_coefficients, 1, "N >= 1"},
        .argc = 1,
        .argv = arguments_bark_coefficients,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_BARK_COEFFS, XTRACT_UNIT_ANY, "XTRACT_BARK_BANDS"}},
    },
    [XTRACT_PEAK_SPECTRUM] = {
        .id = XTRACT_PEAK_SPECTRUM,
        .name = "peak_spectrum",
        .title = "Peak Spectrum",
        .description = "Extract the spectral peaks from of a spectrum",
        .source_count = 1,
        .sources = sources_peak_spectrum,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_MAGNITUDES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_peak_spectrum, 1, "N >= 1"},
        .argc = 2,
        .argv = arguments_peak_spectrum,
        .relation = "bin_spacing > 0.0",
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_SPECTRAL, XTRACT_UNIT_ANY, "2 * N"}},
    },
    [XTRACT_SPECTRUM] = {
        .id = XTRACT_SPECTRUM,
        .name = "spectrum",
        .title = "Spectrum",
        .description = "Extract the complex spectrum of an input vector",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_AUDIO_SAMPLES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 2 && is_power_of_two(N)"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_SPECTRAL_COMPLEX, XTRACT_UNIT_ANY, "N"}},
    },
    [XTRACT_AUTOCORRELATION_FFT] = {
        .id = XTRACT_AUTOCORRELATION_FFT,
        .name = "autocorrelation_fft",
        .title = "Autocorrelation (FFT method)",
        .description = "Extract the autocorrelation of a signal (fft method)",
        .source_count = 2,
        .sources = sources_autocorrelation_fft,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_AUDIO_SAMPLES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 2 && is_power_of_two(N)"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY_SQUARED, "N"}},
    },
    [XTRACT_FILTERBANK_CEPSTRUM] = {
        .id = XTRACT_FILTERBANK_CEPSTRUM,
        .name = "filterbank_cepstrum",
        .title = "Filterbank Cepstrum",
        .description = "Extract the cepstrum of a power spectrum through a filterbank, the MFCC of a mel filterbank and the GFCC of a gammatone filterbank",
        .source_count = 3,
        .sources = sources_filterbank_cepstrum,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_MAGNITUDES, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_filterbank_cepstrum, 1, "N >= 1 && 2 * N == filterbank_size(filterbank)"},
        .argc = 1,
        .argv = arguments_filterbank_cepstrum,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_FILTERBANK_COEFFS, XTRACT_UNIT_NONE, "filter_count(filterbank)"}},
    },
    [XTRACT_DCT] = {
        .id = XTRACT_DCT,
        .name = "dct",
        .title = "Discrete Cosine Transform",
        .description = "Extract the DCT of a signal",
        .source_count = 1,
        .sources = sources_dct,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_AUDIO_SAMPLES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 1,
        .argv = arguments_dct,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, "N"}},
    },
    [XTRACT_HARMONIC_SPECTRUM] = {
        .id = XTRACT_HARMONIC_SPECTRUM,
        .name = "harmonic_spectrum",
        .title = "Harmonic Spectrum",
        .description = "Extract the harmonics from a spectrum",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_ASCENDING, 1, accepted_harmonic_spectrum, 1, "N >= 2 && N % 2 == 0"},
        .argc = 2,
        .argv = arguments_harmonic_spectrum,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_SPECTRAL, XTRACT_UNIT_ANY, "N"}},
    },
    [XTRACT_LPC] = {
        .id = XTRACT_LPC,
        .name = "lpc",
        .title = "Linear predictive coding coefficients",
        .description = "Extract LPC from autocorrelation coefficients",
        .source_count = 2,
        .sources = sources_lpc,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_AUTOCORRELATION_COEFFS, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_lpc, 1, "N >= 2"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_LPC_COEFFS, XTRACT_UNIT_NONE, "2 * (N - 1)"}},
    },
    [XTRACT_LPCC] = {
        .id = XTRACT_LPCC,
        .name = "lpcc",
        .title = "Linear predictive coding cepstral coefficients",
        .description = "Extract LPC cepstrum from LPC coefficients",
        .source_count = 1,
        .sources = sources_lpcc,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_LPC_COEFFS, XTRACT_UNIT_NONE, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_lpcc, 1, "N >= 2"},
        .argc = 1,
        .argv = arguments_lpcc,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_LPCC_COEFFS, XTRACT_UNIT_NONE, "order"}},
    },
    [XTRACT_SUBBANDS] = {
        .id = XTRACT_SUBBANDS,
        .name = "subbands",
        .title = "Sub band coefficients",
        .description = "Extract subband coefficients from spectral magnitudes",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_MAGNITUDES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_subbands, 1, "bands >= 1 && start >= 0 && start < N && ((scale == XTRACT_LINEAR_SUBBANDS && N - start >= bands) || (scale == XTRACT_OCTAVE_SUBBANDS && start >= 1))"},
        .argc = 4,
        .argv = arguments_subbands,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, "bands"}},
    },
    [XTRACT_LOG_FILTERBANK_ENERGIES] = {
        .id = XTRACT_LOG_FILTERBANK_ENERGIES,
        .name = "log_filterbank_energies",
        .title = "Log Filterbank Energies",
        .description = "Extract the natural log of the energy each filter of a filterbank passes from a power spectrum",
        .source_count = 2,
        .sources = sources_log_filterbank_energies,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_MAGNITUDES, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_log_filterbank_energies, 1, "N >= 1 && 2 * N == filterbank_size(filterbank)"},
        .argc = 1,
        .argv = arguments_log_filterbank_energies,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_FILTERBANK_COEFFS, XTRACT_UNIT_NONE, "filter_count(filterbank)"}},
    },
    [XTRACT_WINDOWED] = {
        .id = XTRACT_WINDOWED,
        .name = "windowed",
        .title = "Windowed frame",
        .description = "Apply a window function to a frame of data",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N == window_length(window)"},
        .argc = 1,
        .argv = arguments_windowed,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, "N"}},
    },
    [XTRACT_SMOOTHED] = {
        .id = XTRACT_SMOOTHED,
        .name = "smoothed",
        .title = "Smoothed frame",
        .description = "Smooth a series by exponentially weighted averages taken from its start and from its end",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 1,
        .argv = arguments_smoothed,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, "N"}},
    },
    [XTRACT_PEAK] = {
        .id = XTRACT_PEAK,
        .name = "peak",
        .title = "Peak",
        .description = "Report whether the last value of a series is a peak",
        .source_count = 2,
        .sources = sources_peak,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_peak, 1, "N >= 1"},
        .argc = 1,
        .argv = arguments_peak,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_ANY}},
    },
    [XTRACT_FILTERBANK_ENTROPIES] = {
        .id = XTRACT_FILTERBANK_ENTROPIES,
        .name = "filterbank_entropies",
        .title = "Filterbank Entropies",
        .description = "Extract the differential entropy of a Gaussian fitted to the bins each filter of a filterbank passes from a complex spectrum",
        .source_count = 2,
        .sources = sources_filterbank_entropies,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_COMPLEX, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_filterbank_entropies, 1, "N >= 2 && N % 2 == 0 && N == filterbank_size(filterbank)"},
        .argc = 1,
        .argv = arguments_filterbank_entropies,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_FILTERBANK_COEFFS, XTRACT_UNIT_NONE, "filter_count(filterbank)"}},
    },
    [XTRACT_SPECTRAL_SUBBAND_CENTROIDS] = {
        .id = XTRACT_SPECTRAL_SUBBAND_CENTROIDS,
        .name = "spectral_subband_centroids",
        .title = "Spectral Subband Centroids",
        .description = "Extract the centroid of the band each filter of a filterbank passes from a spectrum",
        .source_count = 1,
        .sources = sources_spectral_subband_centroids,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_IN_ANY_ORDER, 2, accepted_spectral_subband_centroids, 1, "N >= 2 && N % 2 == 0 && N == filterbank_size(filterbank)"},
        .argc = 1,
        .argv = arguments_spectral_subband_centroids,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_FILTERBANK_COEFFS, XTRACT_HERTZ, "filter_count(filterbank)"}},
    },
    [XTRACT_MOVING_SUM] = {
        .id = XTRACT_MOVING_SUM,
        .name = "moving_sum",
        .title = "Moving Sum",
        .description = "Extract the sum of a series over a sliding window",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= window"},
        .argc = 1,
        .argv = arguments_moving_sum,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, "N - window + 1"}},
    },
    [XTRACT_MOVING_AVERAGE] = {
        .id = XTRACT_MOVING_AVERAGE,
        .name = "moving_average",
        .title = "Moving Average",
        .description = "Extract the mean of a series over a sliding window",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= window"},
        .argc = 1,
        .argv = arguments_moving_average,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, "N - window + 1"}},
    },
    [XTRACT_MOVING_VARIANCE] = {
        .id = XTRACT_MOVING_VARIANCE,
        .name = "moving_variance",
        .title = "Moving Variance",
        .description = "Extract the variance of a series over a sliding window",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= window"},
        .argc = 1,
        .argv = arguments_moving_variance,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY_SQUARED, "N - window + 1"}},
    },
    [XTRACT_MOVING_STANDARD_DEVIATION] = {
        .id = XTRACT_MOVING_STANDARD_DEVIATION,
        .name = "moving_standard_deviation",
        .title = "Moving Standard Deviation",
        .description = "Extract the standard deviation of a series over a sliding window",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= window"},
        .argc = 1,
        .argv = arguments_moving_standard_deviation,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, "N - window + 1"}},
    },
    [XTRACT_MOVING_MAX] = {
        .id = XTRACT_MOVING_MAX,
        .name = "moving_max",
        .title = "Moving Maximum",
        .description = "Extract the largest value of a series over a sliding window",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= window"},
        .argc = 1,
        .argv = arguments_moving_max,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, "N - window + 1"}},
    },
    [XTRACT_MOVING_MIN] = {
        .id = XTRACT_MOVING_MIN,
        .name = "moving_min",
        .title = "Moving Minimum",
        .description = "Extract the smallest value of a series over a sliding window",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= window"},
        .argc = 1,
        .argv = arguments_moving_min,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, "N - window + 1"}},
    },
    [XTRACT_EWMA_AVERAGE] = {
        .id = XTRACT_EWMA_AVERAGE,
        .name = "ewma_average",
        .title = "Exponentially Weighted Moving Average",
        .description = "Extract the exponentially weighted moving average of a series",
        .source_count = 2,
        .sources = sources_ewma_average,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 1,
        .argv = arguments_ewma_average,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, "N"}},
    },
    [XTRACT_EWMA_VARIANCE] = {
        .id = XTRACT_EWMA_VARIANCE,
        .name = "ewma_variance",
        .title = "Exponentially Weighted Moving Variance",
        .description = "Extract the exponentially weighted moving variance of a series",
        .source_count = 2,
        .sources = sources_ewma_variance,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 1,
        .argv = arguments_ewma_variance,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY_SQUARED, "N"}},
    },
    [XTRACT_MEDIAN] = {
        .id = XTRACT_MEDIAN,
        .name = "median",
        .title = "Median",
        .description = "Extract the median of an input vector",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_ANY}},
    },
    [XTRACT_MEDIAN_ABSOLUTE_DEVIATION] = {
        .id = XTRACT_MEDIAN_ABSOLUTE_DEVIATION,
        .name = "median_absolute_deviation",
        .title = "Median Absolute Deviation",
        .description = "Extract the median absolute deviation of an input vector",
        .source_count = 2,
        .sources = sources_median_absolute_deviation,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 1,
        .argv = arguments_median_absolute_deviation,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_ANY}},
    },
    [XTRACT_HJORTH_ACTIVITY] = {
        .id = XTRACT_HJORTH_ACTIVITY,
        .name = "hjorth_activity",
        .title = "Hjorth Activity",
        .description = "Extract the Hjorth activity of an input vector",
        .source_count = 1,
        .sources = sources_hjorth_activity,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_ANY_SQUARED}},
    },
    [XTRACT_HJORTH_MOBILITY] = {
        .id = XTRACT_HJORTH_MOBILITY,
        .name = "hjorth_mobility",
        .title = "Hjorth Mobility",
        .description = "Extract the Hjorth mobility of an input vector",
        .source_count = 1,
        .sources = sources_hjorth_mobility,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 2"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_RADIANS}},
    },
    [XTRACT_HJORTH_COMPLEXITY] = {
        .id = XTRACT_HJORTH_COMPLEXITY,
        .name = "hjorth_complexity",
        .title = "Hjorth Complexity",
        .description = "Extract the Hjorth complexity of an input vector",
        .source_count = 1,
        .sources = sources_hjorth_complexity,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 3"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_TIME_REVERSAL_ASYMMETRY] = {
        .id = XTRACT_TIME_REVERSAL_ASYMMETRY,
        .name = "time_reversal_asymmetry",
        .title = "Time Reversal Asymmetry",
        .description = "Extract the time reversal asymmetry statistic of an input vector",
        .source_count = 2,
        .sources = sources_time_reversal_asymmetry,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= lag + 1"},
        .argc = 1,
        .argv = arguments_time_reversal_asymmetry,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_ANY_CUBED}},
    },
    [XTRACT_SPECTRAL_ENTROPY] = {
        .id = XTRACT_SPECTRAL_ENTROPY,
        .name = "spectral_entropy",
        .title = "Spectral Entropy",
        .description = "Extract the normalised Shannon entropy of a spectrum",
        .source_count = 2,
        .sources = sources_spectral_entropy,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_MAGNITUDES, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_spectral_entropy, 1, "N >= 2"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, 1, XTRACT_UNIT_NONE}},
    },
    [XTRACT_PETROSIAN_FRACTAL_DIMENSION] = {
        .id = XTRACT_PETROSIAN_FRACTAL_DIMENSION,
        .name = "petrosian_fractal_dimension",
        .title = "Petrosian Fractal Dimension",
        .description = "Extract the Petrosian fractal dimension of an input vector",
        .source_count = 2,
        .sources = sources_petrosian_fractal_dimension,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 2"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_KATZ_FRACTAL_DIMENSION] = {
        .id = XTRACT_KATZ_FRACTAL_DIMENSION,
        .name = "katz_fractal_dimension",
        .title = "Katz Fractal Dimension",
        .description = "Extract the Katz fractal dimension of an input vector",
        .source_count = 2,
        .sources = sources_katz_fractal_dimension,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 2"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {1, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_HIGUCHI_FRACTAL_DIMENSION] = {
        .id = XTRACT_HIGUCHI_FRACTAL_DIMENSION,
        .name = "higuchi_fractal_dimension",
        .title = "Higuchi Fractal Dimension",
        .description = "Extract the Higuchi fractal dimension of an input vector",
        .source_count = 1,
        .sources = sources_higuchi_fractal_dimension,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 2 * k_max"},
        .argc = 1,
        .argv = arguments_higuchi_fractal_dimension,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_PERMUTATION_ENTROPY] = {
        .id = XTRACT_PERMUTATION_ENTROPY,
        .name = "permutation_entropy",
        .title = "Permutation Entropy",
        .description = "Extract the normalised permutation entropy of an input vector",
        .source_count = 2,
        .sources = sources_permutation_entropy,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= (order - 1) * delay + 1"},
        .argc = 2,
        .argv = arguments_permutation_entropy,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, 1, XTRACT_UNIT_NONE}},
    },
    [XTRACT_LEMPEL_ZIV_COMPLEXITY] = {
        .id = XTRACT_LEMPEL_ZIV_COMPLEXITY,
        .name = "lempel_ziv_complexity",
        .title = "Lempel-Ziv Complexity",
        .description = "Extract the normalised Lempel-Ziv complexity of an input vector",
        .source_count = 2,
        .sources = sources_lempel_ziv_complexity,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 2"},
        .argc = 1,
        .argv = arguments_lempel_ziv_complexity,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_SAMPLE_ENTROPY] = {
        .id = XTRACT_SAMPLE_ENTROPY,
        .name = "sample_entropy",
        .title = "Sample Entropy",
        .description = "Extract the sample entropy of an input vector",
        .source_count = 1,
        .sources = sources_sample_entropy,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= template_length + 2"},
        .argc = 2,
        .argv = arguments_sample_entropy,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_APPROXIMATE_ENTROPY] = {
        .id = XTRACT_APPROXIMATE_ENTROPY,
        .name = "approximate_entropy",
        .title = "Approximate Entropy",
        .description = "Extract the approximate entropy of an input vector",
        .source_count = 1,
        .sources = sources_approximate_entropy,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= template_length + 2"},
        .argc = 2,
        .argv = arguments_approximate_entropy,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_PERIODICITY] = {
        .id = XTRACT_PERIODICITY,
        .name = "periodicity",
        .title = "Periodicity",
        .description = "Extract the periodicity of an input vector",
        .source_count = 1,
        .sources = sources_periodicity,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, 1, XTRACT_UNIT_NONE}},
    },
    [XTRACT_SIGNAL_CONFIDENCE] = {
        .id = XTRACT_SIGNAL_CONFIDENCE,
        .name = "signal_confidence",
        .title = "Signal Confidence",
        .description = "Extract the confidence of the McLeod fundamental frequency estimate of a signal",
        .source_count = 1,
        .sources = sources_signal_confidence,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_AUDIO_SAMPLES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, 1, XTRACT_UNIT_NONE}},
    },
    [XTRACT_DECAY_RATE] = {
        .id = XTRACT_DECAY_RATE,
        .name = "decay_rate",
        .title = "Decay Rate",
        .description = "Extract the exponential decay rate of an envelope",
        .source_count = 2,
        .sources = sources_decay_rate,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 2,
        .argv = arguments_decay_rate,
        .relation = "sample_rate > 0.0",
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_PER_SECOND}},
    },
    [XTRACT_TEMPORAL_CENTROID] = {
        .id = XTRACT_TEMPORAL_CENTROID,
        .name = "temporal_centroid",
        .title = "Temporal Centroid",
        .description = "Extract the temporal centroid of an envelope",
        .source_count = 2,
        .sources = sources_temporal_centroid,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 2"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, 1, XTRACT_UNIT_NONE}},
    },
    [XTRACT_MAX_POSITION] = {
        .id = XTRACT_MAX_POSITION,
        .name = "max_position",
        .title = "Maximum Position",
        .description = "Extract the position of the largest value in an input vector",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 2"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, 1, XTRACT_UNIT_NONE}},
    },
    [XTRACT_MIN_POSITION] = {
        .id = XTRACT_MIN_POSITION,
        .name = "min_position",
        .title = "Minimum Position",
        .description = "Extract the position of the smallest value in an input vector",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 2"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, 1, XTRACT_UNIT_NONE}},
    },
    [XTRACT_PEAK_ASYMMETRY] = {
        .id = XTRACT_PEAK_ASYMMETRY,
        .name = "peak_asymmetry",
        .title = "Peak Asymmetry",
        .description = "Extract the peak asymmetry of an envelope",
        .source_count = 1,
        .sources = sources_peak_asymmetry,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_CROSS_CORRELATION] = {
        .id = XTRACT_CROSS_CORRELATION,
        .name = "cross_correlation",
        .title = "Cross-correlation",
        .description = "Extract the cross-correlation of two series at every lag",
        .source_count = 2,
        .sources = sources_cross_correlation,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SUBFRAMES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 2 && N % 2 == 0"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY_SQUARED, "N - 1"}},
    },
    [XTRACT_CROSS_CORRELATION_LAG] = {
        .id = XTRACT_CROSS_CORRELATION_LAG,
        .name = "cross_correlation_lag",
        .title = "Cross-correlation Lag",
        .description = "Extract the lag at which two series are most correlated",
        .source_count = 2,
        .sources = sources_cross_correlation_lag,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SUBFRAMES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 4 && N % 2 == 0"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_KULLBACK_LEIBLER_DIVERGENCE] = {
        .id = XTRACT_KULLBACK_LEIBLER_DIVERGENCE,
        .name = "kullback_leibler_divergence",
        .title = "Kullback-Leibler Divergence",
        .description = "Extract the Kullback-Leibler divergence between two spectral frames",
        .source_count = 1,
        .sources = sources_kullback_leibler_divergence,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SUBFRAMES, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_kullback_leibler_divergence, 2, "N >= 2 && N % 2 == 0"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_TRUE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_ITAKURA_SAITO_DIVERGENCE] = {
        .id = XTRACT_ITAKURA_SAITO_DIVERGENCE,
        .name = "itakura_saito_divergence",
        .title = "Itakura-Saito Divergence",
        .description = "Extract the Itakura-Saito divergence between two spectral frames",
        .source_count = 2,
        .sources = sources_itakura_saito_divergence,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SUBFRAMES, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_itakura_saito_divergence, 2, "N >= 2 && N % 2 == 0"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_TRUE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_MODIFIED_KULLBACK_LEIBLER] = {
        .id = XTRACT_MODIFIED_KULLBACK_LEIBLER,
        .name = "modified_kullback_leibler",
        .title = "Modified Kullback-Leibler",
        .description = "Extract the modified Kullback-Leibler onset function between two spectral frames",
        .source_count = 2,
        .sources = sources_modified_kullback_leibler,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SUBFRAMES, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_modified_kullback_leibler, 2, "N >= 2 && N % 2 == 0"},
        .argc = 1,
        .argv = arguments_modified_kullback_leibler,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_TRUE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_SPECTRAL_CONTRAST] = {
        .id = XTRACT_SPECTRAL_CONTRAST,
        .name = "spectral_contrast",
        .title = "Spectral Contrast",
        .description = "Extract the spectral contrast of a spectrum",
        .source_count = 1,
        .sources = sources_spectral_contrast,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_IN_ANY_ORDER, 1, accepted_spectral_contrast, 1, "N >= 2 && N % 2 == 0"},
        .argc = 3,
        .argv = arguments_spectral_contrast,
        .relation = "lower_edge > 0.0",
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_NONE, "bands + 1"}},
    },
    [XTRACT_CHROMA] = {
        .id = XTRACT_CHROMA,
        .name = "chroma",
        .title = "Chroma",
        .description = "Extract the chroma of a spectrum",
        .source_count = 1,
        .sources = sources_chroma,
        .validation_level = 3,
        .tags = XTRACT_TAG_SOUND,
        .data = {XTRACT_SPECTRAL, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_IN_ANY_ORDER, 1, accepted_chroma, 1, "N >= 2 && N % 2 == 0"},
        .argc = 3,
        .argv = arguments_chroma,
        .relation = "tuning > 0.0 && (highest == 0.0 || highest > lowest)",
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_CHROMA_COEFFS, XTRACT_UNIT_NONE, "XTRACT_PITCH_CLASSES"}},
    },
    [XTRACT_CQT] = {
        .id = XTRACT_CQT,
        .name = "cqt",
        .title = "Constant-Q Transform",
        .description = "Extract the constant-Q spectrum of a complex spectrum",
        .source_count = 3,
        .sources = sources_cqt,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_COMPLEX, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_cqt, 1, "N >= 2 && N % 2 == 0 && N == kernel_size(kernel)"},
        .argc = 1,
        .argv = arguments_cqt,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_SPECTRAL, XTRACT_UNIT_ANY, "2 * band_count(kernel)"}},
    },
    [XTRACT_PEARSON_CORRELATION] = {
        .id = XTRACT_PEARSON_CORRELATION,
        .name = "pearson_correlation",
        .title = "Pearson Correlation",
        .description = "Extract the Pearson correlation coefficient of two series",
        .source_count = 1,
        .sources = sources_pearson_correlation,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SUBFRAMES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 4 && N % 2 == 0"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {-1, 1, XTRACT_UNIT_NONE}},
    },
    [XTRACT_COVARIANCE_MATRIX] = {
        .id = XTRACT_COVARIANCE_MATRIX,
        .name = "covariance_matrix",
        .title = "Covariance Matrix",
        .description = "Extract the covariance matrix of a set of series",
        .source_count = 1,
        .sources = sources_covariance_matrix,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_CHANNELS, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "series >= 1 && N >= 2 * series && N % series == 0"},
        .argc = 1,
        .argv = arguments_covariance_matrix,
        .relation = "series <= XTRACT_MAX_SIDE",
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_SQUARE_MATRIX, XTRACT_UNIT_ANY_SQUARED, "series * series"}},
    },
    [XTRACT_CORRELATION_MATRIX] = {
        .id = XTRACT_CORRELATION_MATRIX,
        .name = "correlation_matrix",
        .title = "Correlation Matrix",
        .description = "Extract the correlation matrix of a set of series from their covariance matrix",
        .source_count = 2,
        .sources = sources_correlation_matrix,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SQUARE_MATRIX, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_correlation_matrix, 1, "N >= 1 && is_square(N)"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_SQUARE_MATRIX, XTRACT_UNIT_NONE, "N"}},
    },
    [XTRACT_AVERAGE_CORRELATION] = {
        .id = XTRACT_AVERAGE_CORRELATION,
        .name = "average_correlation",
        .title = "Average Correlation",
        .description = "Extract the average correlation of a set of series from their correlation matrix",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SQUARE_MATRIX, XTRACT_UNIT_NONE, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_average_correlation, 1, "N >= 4 && is_square(N)"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {-1, 1, XTRACT_UNIT_NONE}},
    },
    [XTRACT_PRINCIPAL_VARIANCES] = {
        .id = XTRACT_PRINCIPAL_VARIANCES,
        .name = "principal_variances",
        .title = "Principal Variances",
        .description = "Extract the variances of the principal components of a set of series from their covariance matrix",
        .source_count = 1,
        .sources = sources_principal_variances,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SQUARE_MATRIX, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 2, accepted_principal_variances, 1, "N >= 1 && is_square(N)"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, "root(N)"}},
    },
    [XTRACT_COHERENCE] = {
        .id = XTRACT_COHERENCE,
        .name = "coherence",
        .title = "Coherence",
        .description = "Extract the magnitude-squared coherence of two series",
        .source_count = 2,
        .sources = sources_coherence,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SUBFRAMES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "segment_length >= 2 && N >= 3 * segment_length && N % 2 == 0 && is_power_of_two(segment_length)"},
        .argc = 1,
        .argv = arguments_coherence,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_NONE, "segment_length / 2"}},
    },
    [XTRACT_GRID_MOMENTS] = {
        .id = XTRACT_GRID_MOMENTS,
        .name = "grid_moments",
        .title = "Grid Moments",
        .description = "Extract the moments of a grid up to the third order",
        .source_count = 1,
        .sources = sources_grid_moments,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_GRID, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1 && width >= 1 && N % width == 0"},
        .argc = 1,
        .argv = arguments_grid_moments,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, "10"}},
    },
    [XTRACT_GRID_CENTRAL_MOMENTS] = {
        .id = XTRACT_GRID_CENTRAL_MOMENTS,
        .name = "grid_central_moments",
        .title = "Grid Central Moments",
        .description = "Extract the central moments of a grid up to the third order",
        .source_count = 2,
        .sources = sources_grid_central_moments,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_GRID, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1 && width >= 1 && N % width == 0"},
        .argc = 1,
        .argv = arguments_grid_central_moments,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_CENTRAL_MOMENT_COEFFS, XTRACT_UNIT_ANY, "8"}},
    },
    [XTRACT_NORMALISED_MOMENTS] = {
        .id = XTRACT_NORMALISED_MOMENTS,
        .name = "normalised_moments",
        .title = "Normalised Moments",
        .description = "Extract the normalised moments of a grid from its central moments",
        .source_count = 1,
        .sources = sources_normalised_moments,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_CENTRAL_MOMENT_COEFFS, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_normalised_moments, 1, "N == 8"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_NORMALISED_MOMENT_COEFFS, XTRACT_UNIT_NONE, "7"}},
    },
    [XTRACT_HU_MOMENTS] = {
        .id = XTRACT_HU_MOMENTS,
        .name = "hu_moments",
        .title = "Hu Moments",
        .description = "Extract the seven Hu moments of a grid from its normalised moments",
        .source_count = 2,
        .sources = sources_hu_moments,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_NORMALISED_MOMENT_COEFFS, XTRACT_UNIT_NONE, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_hu_moments, 1, "N == 7"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_NONE, "7"}},
    },
    [XTRACT_QUANTISE] = {
        .id = XTRACT_QUANTISE,
        .name = "quantise",
        .title = "Quantise",
        .description = "Extract the level of each element of an input vector on a scale of equal steps",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 3,
        .argv = arguments_quantise,
        .relation = "upper >= lower",
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_NONE, "N"}},
    },
    [XTRACT_HISTOGRAM] = {
        .id = XTRACT_HISTOGRAM,
        .name = "histogram",
        .title = "Histogram",
        .description = "Extract the fraction of the elements of an input vector at each level",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_NONE, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_histogram, 1, "N >= 1"},
        .argc = 1,
        .argv = arguments_histogram,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_NONE, "levels"}},
    },
    [XTRACT_COOCCURRENCE_MATRIX] = {
        .id = XTRACT_COOCCURRENCE_MATRIX,
        .name = "cooccurrence_matrix",
        .title = "Co-occurrence Matrix",
        .description = "Extract the co-occurrence matrix of the levels of a grid at an offset",
        .source_count = 2,
        .sources = sources_cooccurrence_matrix,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_GRID, XTRACT_UNIT_NONE, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_cooccurrence_matrix, 1, "N >= 1 && width >= 1 && N % width == 0 && column_offset < width && column_offset + width > 0 && row_offset < (N - N % width) / width && row_offset + (N - N % width) / width > 0"},
        .argc = 5,
        .argv = arguments_cooccurrence_matrix,
        .relation = "levels <= XTRACT_MAX_SIDE",
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_SQUARE_MATRIX, XTRACT_UNIT_NONE, "levels * levels"}},
    },
    [XTRACT_COOCCURRENCE_CONTRAST] = {
        .id = XTRACT_COOCCURRENCE_CONTRAST,
        .name = "cooccurrence_contrast",
        .title = "Co-occurrence Contrast",
        .description = "Extract the contrast of a co-occurrence matrix",
        .source_count = 1,
        .sources = sources_cooccurrence_contrast,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SQUARE_MATRIX, XTRACT_UNIT_NONE, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_cooccurrence_contrast, 1, "N >= 1 && is_square(N)"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_NONE}},
    },
    [XTRACT_COOCCURRENCE_CORRELATION] = {
        .id = XTRACT_COOCCURRENCE_CORRELATION,
        .name = "cooccurrence_correlation",
        .title = "Co-occurrence Correlation",
        .description = "Extract the correlation of a co-occurrence matrix",
        .source_count = 1,
        .sources = sources_cooccurrence_correlation,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SQUARE_MATRIX, XTRACT_UNIT_NONE, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_cooccurrence_correlation, 1, "N >= 1 && is_square(N)"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {-1, 1, XTRACT_UNIT_NONE}},
    },
    [XTRACT_ANGULAR_SECOND_MOMENT] = {
        .id = XTRACT_ANGULAR_SECOND_MOMENT,
        .name = "angular_second_moment",
        .title = "Angular Second Moment",
        .description = "Extract the angular second moment of a co-occurrence matrix",
        .source_count = 1,
        .sources = sources_angular_second_moment,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SQUARE_MATRIX, XTRACT_UNIT_NONE, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_angular_second_moment, 1, "N >= 1 && is_square(N)"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, 1, XTRACT_UNIT_NONE}},
    },
    [XTRACT_INVERSE_DIFFERENCE_MOMENT] = {
        .id = XTRACT_INVERSE_DIFFERENCE_MOMENT,
        .name = "inverse_difference_moment",
        .title = "Inverse Difference Moment",
        .description = "Extract the inverse difference moment of a co-occurrence matrix",
        .source_count = 1,
        .sources = sources_inverse_difference_moment,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SQUARE_MATRIX, XTRACT_UNIT_NONE, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_inverse_difference_moment, 1, "N >= 1 && is_square(N)"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, 1, XTRACT_UNIT_NONE}},
    },
    [XTRACT_LOCAL_BINARY_PATTERNS] = {
        .id = XTRACT_LOCAL_BINARY_PATTERNS,
        .name = "local_binary_patterns",
        .title = "Local Binary Patterns",
        .description = "Extract the histogram of the rotation-invariant uniform local binary patterns of a grid",
        .source_count = 2,
        .sources = sources_local_binary_patterns,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_GRID, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "width >= 3 && N >= 3 * width && N % width == 0"},
        .argc = 1,
        .argv = arguments_local_binary_patterns,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_NONE, "10"}},
    },
    [XTRACT_LAST_N] = {
        .id = XTRACT_LAST_N,
        .name = "last_n",
        .title = "Last N Values",
        .description = "Extract the last N values of a stream given one value at a time",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SINGLE_VALUE, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1 && N == capacity(state)"},
        .argc = 1,
        .argv = arguments_last_n,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, "N"}},
    },
    [XTRACT_MAGNITUDE_SPECTRUM] = {
        .id = XTRACT_MAGNITUDE_SPECTRUM,
        .name = "magnitude_spectrum",
        .title = "Magnitude Spectrum",
        .description = "Extract the magnitude spectrum from a complex spectrum",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_COMPLEX, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 2, accepted_magnitude_spectrum, 1, "N >= 2 && N % 2 == 0"},
        .argc = 1,
        .argv = arguments_magnitude_spectrum,
        .relation = "bin_spacing > 0.0",
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_SPECTRAL, XTRACT_UNIT_ANY, "N"}},
    },
    [XTRACT_POWER_SPECTRUM] = {
        .id = XTRACT_POWER_SPECTRUM,
        .name = "power_spectrum",
        .title = "Power Spectrum",
        .description = "Extract the power spectrum from a complex spectrum",
        .source_count = 1,
        .sources = sources_power_spectrum,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_COMPLEX, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 2, accepted_power_spectrum, 1, "N >= 2 && N % 2 == 0"},
        .argc = 1,
        .argv = arguments_power_spectrum,
        .relation = "bin_spacing > 0.0",
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_SPECTRAL, XTRACT_UNIT_ANY_SQUARED, "N"}},
    },
    [XTRACT_LOG_SPECTRUM] = {
        .id = XTRACT_LOG_SPECTRUM,
        .name = "log_spectrum",
        .title = "Log Spectrum",
        .description = "Extract the log spectrum from a complex spectrum",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_COMPLEX, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 2, accepted_log_spectrum, 1, "N >= 2 && N % 2 == 0"},
        .argc = 1,
        .argv = arguments_log_spectrum,
        .relation = "bin_spacing > 0.0",
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_SPECTRAL, XTRACT_UNIT_NONE, "N"}},
    },
    [XTRACT_PHASE_SPECTRUM] = {
        .id = XTRACT_PHASE_SPECTRUM,
        .name = "phase_spectrum",
        .title = "Phase Spectrum",
        .description = "Extract the phase spectrum from a complex spectrum",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_COMPLEX, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 2, accepted_phase_spectrum, 1, "N >= 2 && N % 2 == 0"},
        .argc = 1,
        .argv = arguments_phase_spectrum,
        .relation = "bin_spacing > 0.0",
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_SPECTRAL, XTRACT_RADIANS, "N"}},
    },
    [XTRACT_LOG] = {
        .id = XTRACT_LOG,
        .name = "log",
        .title = "Logarithm",
        .description = "Extract the logarithm of each element of an input vector, compressed by a factor",
        .source_count = 2,
        .sources = sources_log,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_log, 1, "N >= 1"},
        .argc = 1,
        .argv = arguments_log,
        .relation = "lambda > 0.0",
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_NONE, "N"}},
    },
    [XTRACT_NORMALISED_CROSS_CORRELATION] = {
        .id = XTRACT_NORMALISED_CROSS_CORRELATION,
        .name = "normalised_cross_correlation",
        .title = "Normalised Cross-Correlation",
        .description = "Extract the correlation coefficient of two series at every lag",
        .source_count = 2,
        .sources = sources_normalised_cross_correlation,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SUBFRAMES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 4 && N % 2 == 0"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_NONE, "N - 1"}},
    },
    [XTRACT_NYQUIST_COEFFICIENT] = {
        .id = XTRACT_NYQUIST_COEFFICIENT,
        .name = "nyquist_coefficient",
        .title = "Nyquist Coefficient",
        .description = "Extract the coefficient of the transform of an input vector at half the sample rate",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 2 && N % 2 == 0"},
        .argc = 0,
        .argv = NULL,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_ANY}},
    },
    [XTRACT_SPECTRUM_WITH_NYQUIST] = {
        .id = XTRACT_SPECTRUM_WITH_NYQUIST,
        .name = "spectrum_with_nyquist",
        .title = "Spectrum With the Nyquist Bin",
        .description = "Extract the complex spectrum that holds the Nyquist bin from a complex spectrum and the Nyquist coefficient",
        .source_count = 0,
        .sources = NULL,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_COMPLEX, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_spectrum_with_nyquist, 1, "N >= 2 && N % 2 == 0"},
        .argc = 1,
        .argv = arguments_spectrum_with_nyquist,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_SPECTRAL_COMPLEX, XTRACT_UNIT_ANY, "N + 2"}},
    },
    [XTRACT_FILTERBANK_ENERGIES] = {
        .id = XTRACT_FILTERBANK_ENERGIES,
        .name = "filterbank_energies",
        .title = "Filterbank Energies",
        .description = "Extract the energy each filter of a filterbank passes from a power spectrum",
        .source_count = 2,
        .sources = sources_filterbank_energies,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL_MAGNITUDES, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 1, accepted_filterbank_energies, 1, "N >= 1 && 2 * N == filterbank_size(filterbank)"},
        .argc = 1,
        .argv = arguments_filterbank_energies,
        .relation = NULL,
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_FILTERBANK_COEFFS, XTRACT_UNIT_ANY, "filter_count(filterbank)"}},
    },
    [XTRACT_SPECTRAL_VALLEYS] = {
        .id = XTRACT_SPECTRAL_VALLEYS,
        .name = "spectral_valleys",
        .title = "Spectral Valleys",
        .description = "Extract the spectral valleys of a spectrum",
        .source_count = 1,
        .sources = sources_spectral_valleys,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_SPECTRAL, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_FREQUENCIES_IN_ANY_ORDER, 1, accepted_spectral_valleys, 1, "N >= 2 && N % 2 == 0"},
        .argc = 3,
        .argv = arguments_spectral_valleys,
        .relation = "lower_edge > 0.0",
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_NONE, "bands + 1"}},
    },
    [XTRACT_WELCH_SPECTRUM] = {
        .id = XTRACT_WELCH_SPECTRUM,
        .name = "welch_spectrum",
        .title = "Welch Spectrum",
        .description = "Extract the Welch estimate of the power spectral density of a series",
        .source_count = 2,
        .sources = sources_welch_spectrum,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_AUDIO_SAMPLES, XTRACT_UNIT_ANY, XTRACT_UNBOUNDED_MIN, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "segment_length >= 2 && N >= segment_length && is_power_of_two(segment_length)"},
        .argc = 2,
        .argv = arguments_welch_spectrum,
        .relation = "sample_rate > 0.0",
        .is_scalar = XTRACT_FALSE,
        .is_delta = XTRACT_FALSE,
        .result = {.vector = {XTRACT_SPECTRAL, XTRACT_UNIT_ANY_SQUARED, "segment_length"}},
    },
    [XTRACT_POWER_MEAN] = {
        .id = XTRACT_POWER_MEAN,
        .name = "power_mean",
        .title = "Power Mean",
        .description = "Extract the power mean of an input vector of values at or above 0",
        .source_count = 2,
        .sources = sources_power_mean,
        .validation_level = 3,
        .tags = 0,
        .data = {XTRACT_ARBITRARY_SERIES, XTRACT_UNIT_ANY, 0, XTRACT_UNBOUNDED_MAX, XTRACT_NO_FREQUENCIES, 0, NULL, 1, "N >= 1"},
        .argc = 1,
        .argv = arguments_power_mean,
        .relation = NULL,
        .is_scalar = XTRACT_TRUE,
        .is_delta = XTRACT_FALSE,
        .result = {.scalar = {0, XTRACT_UNBOUNDED_MAX, XTRACT_UNIT_ANY}},
    },
};

int xtract_length_is_accepted(const int feature, const ptrdiff_t N, const void *argv)
{
    const long long n = N;

    if (N > XTRACT_MAX_LENGTH)
        return 0;
    switch (feature)
    {
    case XTRACT_MEAN:
        return (n >= 1LL) != 0;
    case XTRACT_VARIANCE:
        return (n >= 2LL) != 0;
    case XTRACT_STANDARD_DEVIATION:
        return (n >= 0LL) != 0;
    case XTRACT_AVERAGE_DEVIATION:
        return (n >= 1LL) != 0;
    case XTRACT_SKEWNESS:
        return (n >= 1LL) != 0;
    case XTRACT_KURTOSIS:
        return (n >= 1LL) != 0;
    case XTRACT_SPECTRAL_VARIANCE:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_SPECTRAL_STANDARD_DEVIATION:
        return (n >= 0LL) != 0;
    case XTRACT_SPECTRAL_SKEWNESS:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_SPECTRAL_KURTOSIS:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_SPECTRAL_CENTROID:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_IRREGULARITY_K:
        return (n >= 0LL) != 0;
    case XTRACT_IRREGULARITY_J:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_TRISTIMULUS_1:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_TRISTIMULUS_2:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_TRISTIMULUS_3:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_SMOOTHNESS:
        return (n >= 6LL && n % 2LL == 0LL) != 0;
    case XTRACT_ZCR:
        return (n >= 1LL) != 0;
    case XTRACT_ROLLOFF:
        return (n >= 1LL) != 0;
    case XTRACT_LOUDNESS:
        return (n >= 1LL && n <= XTRACT_BARK_BANDS) != 0;
    case XTRACT_FLATNESS:
        return (n >= 1LL) != 0;
    case XTRACT_FLATNESS_DB:
        return (n >= 0LL) != 0;
    case XTRACT_TONALITY:
        return (n >= 0LL) != 0;
    case XTRACT_CREST:
        return (n >= 0LL) != 0;
    case XTRACT_NOISINESS:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_RMS_AMPLITUDE:
        return (n >= 1LL) != 0;
    case XTRACT_SPECTRAL_INHARMONICITY:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_ODD_EVEN_RATIO:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_SHARPNESS:
        return (n >= 1LL && n <= XTRACT_BARK_BANDS) != 0;
    case XTRACT_SPECTRAL_SLOPE:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_LOWEST_VALUE:
        return (n >= 1LL) != 0;
    case XTRACT_HIGHEST_VALUE:
        return (n >= 1LL) != 0;
    case XTRACT_SUM:
        return (n >= 1LL) != 0;
    case XTRACT_NONZERO_COUNT:
        return (n >= 1LL) != 0;
    case XTRACT_HPS:
        return argv != NULL && xtract_rule_is_whole_in(((const double *)argv)[0], 2, 16) && (n % 2LL == 0LL && n > 4LL * (long long)((const double *)argv)[0]) != 0;
    case XTRACT_F0:
        return (n >= 1LL) != 0;
    case XTRACT_FAILSAFE_F0:
        return (n >= 2LL && xtract_rule_is_power_of_two(n)) != 0;
    case XTRACT_WAVELET_F0:
        return (n >= 1LL) != 0;
    case XTRACT_MCLEOD_F0:
        return (n >= 1LL) != 0;
    case XTRACT_MIDICENT:
        return (n >= 0LL) != 0;
    case XTRACT_LNORM:
        return (n >= 1LL) != 0;
    case XTRACT_FLUX:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_ATTACK_TIME:
        return (n >= 1LL) != 0;
    case XTRACT_DECAY_TIME:
        return (n >= 1LL) != 0;
    case XTRACT_DIFFERENCE_VECTOR:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_AUTOCORRELATION:
        return (n >= 1LL) != 0;
    case XTRACT_AMDF:
        return (n >= 1LL) != 0;
    case XTRACT_ASDF:
        return (n >= 1LL) != 0;
    case XTRACT_BARK_COEFFICIENTS:
        return (n >= 1LL) != 0;
    case XTRACT_PEAK_SPECTRUM:
        return (n >= 1LL) != 0;
    case XTRACT_SPECTRUM:
        return (n >= 2LL && xtract_rule_is_power_of_two(n)) != 0;
    case XTRACT_AUTOCORRELATION_FFT:
        return (n >= 2LL && xtract_rule_is_power_of_two(n)) != 0;
    case XTRACT_FILTERBANK_CEPSTRUM:
        return argv != NULL && (n >= 1LL && 2LL * n == xtract_rule_filterbank_size(argv)) != 0;
    case XTRACT_DCT:
        return (n >= 1LL) != 0;
    case XTRACT_HARMONIC_SPECTRUM:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_LPC:
        return (n >= 2LL) != 0;
    case XTRACT_LPCC:
        return (n >= 2LL) != 0;
    case XTRACT_SUBBANDS:
        return argv != NULL && xtract_rule_is_in(((const ptrdiff_t *)argv)[1], 1, XTRACT_MAX_LENGTH) && xtract_rule_is_in(((const ptrdiff_t *)argv)[3], 0, XTRACT_MAX_LENGTH) && xtract_rule_is_in(((const ptrdiff_t *)argv)[2], 0, 1) && ((long long)((const ptrdiff_t *)argv)[1] >= 1LL && (long long)((const ptrdiff_t *)argv)[3] >= 0LL && (long long)((const ptrdiff_t *)argv)[3] < n && (((long long)((const ptrdiff_t *)argv)[2] == XTRACT_LINEAR_SUBBANDS && n - (long long)((const ptrdiff_t *)argv)[3] >= (long long)((const ptrdiff_t *)argv)[1]) || ((long long)((const ptrdiff_t *)argv)[2] == XTRACT_OCTAVE_SUBBANDS && (long long)((const ptrdiff_t *)argv)[3] >= 1LL))) != 0;
    case XTRACT_LOG_FILTERBANK_ENERGIES:
        return argv != NULL && (n >= 1LL && 2LL * n == xtract_rule_filterbank_size(argv)) != 0;
    case XTRACT_WINDOWED:
        return argv != NULL && (n == xtract_rule_window_length(argv)) != 0;
    case XTRACT_SMOOTHED:
        return (n >= 1LL) != 0;
    case XTRACT_PEAK:
        return (n >= 1LL) != 0;
    case XTRACT_FILTERBANK_ENTROPIES:
        return argv != NULL && (n >= 2LL && n % 2LL == 0LL && n == xtract_rule_filterbank_size(argv)) != 0;
    case XTRACT_SPECTRAL_SUBBAND_CENTROIDS:
        return argv != NULL && (n >= 2LL && n % 2LL == 0LL && n == xtract_rule_filterbank_size(argv)) != 0;
    case XTRACT_MOVING_SUM:
        return argv != NULL && xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 1, XTRACT_MAX_LENGTH) && (n >= (long long)((const ptrdiff_t *)argv)[0]) != 0;
    case XTRACT_MOVING_AVERAGE:
        return argv != NULL && xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 1, XTRACT_MAX_LENGTH) && (n >= (long long)((const ptrdiff_t *)argv)[0]) != 0;
    case XTRACT_MOVING_VARIANCE:
        return argv != NULL && xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 2, XTRACT_MAX_LENGTH) && (n >= (long long)((const ptrdiff_t *)argv)[0]) != 0;
    case XTRACT_MOVING_STANDARD_DEVIATION:
        return argv != NULL && xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 2, XTRACT_MAX_LENGTH) && (n >= (long long)((const ptrdiff_t *)argv)[0]) != 0;
    case XTRACT_MOVING_MAX:
        return argv != NULL && xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 1, XTRACT_MAX_LENGTH) && (n >= (long long)((const ptrdiff_t *)argv)[0]) != 0;
    case XTRACT_MOVING_MIN:
        return argv != NULL && xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 1, XTRACT_MAX_LENGTH) && (n >= (long long)((const ptrdiff_t *)argv)[0]) != 0;
    case XTRACT_EWMA_AVERAGE:
        return (n >= 1LL) != 0;
    case XTRACT_EWMA_VARIANCE:
        return (n >= 1LL) != 0;
    case XTRACT_MEDIAN:
        return (n >= 1LL) != 0;
    case XTRACT_MEDIAN_ABSOLUTE_DEVIATION:
        return (n >= 1LL) != 0;
    case XTRACT_HJORTH_ACTIVITY:
        return (n >= 1LL) != 0;
    case XTRACT_HJORTH_MOBILITY:
        return (n >= 2LL) != 0;
    case XTRACT_HJORTH_COMPLEXITY:
        return (n >= 3LL) != 0;
    case XTRACT_TIME_REVERSAL_ASYMMETRY:
        return argv != NULL && xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 1, XTRACT_MAX_LENGTH) && (n >= (long long)((const ptrdiff_t *)argv)[0] + 1LL) != 0;
    case XTRACT_SPECTRAL_ENTROPY:
        return (n >= 2LL) != 0;
    case XTRACT_PETROSIAN_FRACTAL_DIMENSION:
        return (n >= 2LL) != 0;
    case XTRACT_KATZ_FRACTAL_DIMENSION:
        return (n >= 2LL) != 0;
    case XTRACT_HIGUCHI_FRACTAL_DIMENSION:
        return argv != NULL && xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 2, XTRACT_MAX_LENGTH) && (n >= 2LL * (long long)((const ptrdiff_t *)argv)[0]) != 0;
    case XTRACT_PERMUTATION_ENTROPY:
        return argv != NULL && xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 2, 8) && xtract_rule_is_in(((const ptrdiff_t *)argv)[1], 1, XTRACT_MAX_LENGTH) && (n >= ((long long)((const ptrdiff_t *)argv)[0] - 1LL) * (long long)((const ptrdiff_t *)argv)[1] + 1LL) != 0;
    case XTRACT_LEMPEL_ZIV_COMPLEXITY:
        return (n >= 2LL) != 0;
    case XTRACT_SAMPLE_ENTROPY:
        return argv != NULL && xtract_rule_is_whole_in(((const double *)argv)[0], 1, XTRACT_MAX_LENGTH) && (n >= (long long)((const double *)argv)[0] + 2LL) != 0;
    case XTRACT_APPROXIMATE_ENTROPY:
        return argv != NULL && xtract_rule_is_whole_in(((const double *)argv)[0], 1, XTRACT_MAX_LENGTH) && (n >= (long long)((const double *)argv)[0] + 2LL) != 0;
    case XTRACT_PERIODICITY:
        return (n >= 1LL) != 0;
    case XTRACT_SIGNAL_CONFIDENCE:
        return (n >= 1LL) != 0;
    case XTRACT_DECAY_RATE:
        return (n >= 1LL) != 0;
    case XTRACT_TEMPORAL_CENTROID:
        return (n >= 2LL) != 0;
    case XTRACT_MAX_POSITION:
        return (n >= 2LL) != 0;
    case XTRACT_MIN_POSITION:
        return (n >= 2LL) != 0;
    case XTRACT_PEAK_ASYMMETRY:
        return (n >= 1LL) != 0;
    case XTRACT_CROSS_CORRELATION:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_CROSS_CORRELATION_LAG:
        return (n >= 4LL && n % 2LL == 0LL) != 0;
    case XTRACT_KULLBACK_LEIBLER_DIVERGENCE:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_ITAKURA_SAITO_DIVERGENCE:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_MODIFIED_KULLBACK_LEIBLER:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_SPECTRAL_CONTRAST:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_CHROMA:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_CQT:
        return argv != NULL && (n >= 2LL && n % 2LL == 0LL && n == xtract_rule_kernel_size(argv)) != 0;
    case XTRACT_PEARSON_CORRELATION:
        return (n >= 4LL && n % 2LL == 0LL) != 0;
    case XTRACT_COVARIANCE_MATRIX:
        return argv != NULL && xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 1, XTRACT_MAX_LENGTH) && ((long long)((const ptrdiff_t *)argv)[0] >= 1LL && n >= 2LL * (long long)((const ptrdiff_t *)argv)[0] && n % (long long)((const ptrdiff_t *)argv)[0] == 0LL) != 0;
    case XTRACT_CORRELATION_MATRIX:
        return (n >= 1LL && xtract_rule_is_square(n)) != 0;
    case XTRACT_AVERAGE_CORRELATION:
        return (n >= 4LL && xtract_rule_is_square(n)) != 0;
    case XTRACT_PRINCIPAL_VARIANCES:
        return (n >= 1LL && xtract_rule_is_square(n)) != 0;
    case XTRACT_COHERENCE:
        return argv != NULL && xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 2, XTRACT_MAX_LENGTH) && ((long long)((const ptrdiff_t *)argv)[0] >= 2LL && n >= 3LL * (long long)((const ptrdiff_t *)argv)[0] && n % 2LL == 0LL && xtract_rule_is_power_of_two((long long)((const ptrdiff_t *)argv)[0])) != 0;
    case XTRACT_GRID_MOMENTS:
        return argv != NULL && xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 1, XTRACT_MAX_LENGTH) && (n >= 1LL && (long long)((const ptrdiff_t *)argv)[0] >= 1LL && n % (long long)((const ptrdiff_t *)argv)[0] == 0LL) != 0;
    case XTRACT_GRID_CENTRAL_MOMENTS:
        return argv != NULL && xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 1, XTRACT_MAX_LENGTH) && (n >= 1LL && (long long)((const ptrdiff_t *)argv)[0] >= 1LL && n % (long long)((const ptrdiff_t *)argv)[0] == 0LL) != 0;
    case XTRACT_NORMALISED_MOMENTS:
        return (n == 8LL) != 0;
    case XTRACT_HU_MOMENTS:
        return (n == 7LL) != 0;
    case XTRACT_QUANTISE:
        return (n >= 1LL) != 0;
    case XTRACT_HISTOGRAM:
        return (n >= 1LL) != 0;
    case XTRACT_COOCCURRENCE_MATRIX:
        return argv != NULL && xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 1, XTRACT_MAX_LENGTH) && xtract_rule_is_in(((const ptrdiff_t *)argv)[2], -XTRACT_MAX_LENGTH, XTRACT_MAX_LENGTH) && xtract_rule_is_in(((const ptrdiff_t *)argv)[3], -XTRACT_MAX_LENGTH, XTRACT_MAX_LENGTH) && (n >= 1LL && (long long)((const ptrdiff_t *)argv)[0] >= 1LL && n % (long long)((const ptrdiff_t *)argv)[0] == 0LL && (long long)((const ptrdiff_t *)argv)[2] < (long long)((const ptrdiff_t *)argv)[0] && (long long)((const ptrdiff_t *)argv)[2] + (long long)((const ptrdiff_t *)argv)[0] > 0LL && (long long)((const ptrdiff_t *)argv)[3] < (n - n % (long long)((const ptrdiff_t *)argv)[0]) / (long long)((const ptrdiff_t *)argv)[0] && (long long)((const ptrdiff_t *)argv)[3] + (n - n % (long long)((const ptrdiff_t *)argv)[0]) / (long long)((const ptrdiff_t *)argv)[0] > 0LL) != 0;
    case XTRACT_COOCCURRENCE_CONTRAST:
        return (n >= 1LL && xtract_rule_is_square(n)) != 0;
    case XTRACT_COOCCURRENCE_CORRELATION:
        return (n >= 1LL && xtract_rule_is_square(n)) != 0;
    case XTRACT_ANGULAR_SECOND_MOMENT:
        return (n >= 1LL && xtract_rule_is_square(n)) != 0;
    case XTRACT_INVERSE_DIFFERENCE_MOMENT:
        return (n >= 1LL && xtract_rule_is_square(n)) != 0;
    case XTRACT_LOCAL_BINARY_PATTERNS:
        return argv != NULL && xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 3, XTRACT_MAX_LENGTH) && ((long long)((const ptrdiff_t *)argv)[0] >= 3LL && n >= 3LL * (long long)((const ptrdiff_t *)argv)[0] && n % (long long)((const ptrdiff_t *)argv)[0] == 0LL) != 0;
    case XTRACT_LAST_N:
        return argv != NULL && (n >= 1LL && n == xtract_rule_capacity(argv)) != 0;
    case XTRACT_MAGNITUDE_SPECTRUM:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_POWER_SPECTRUM:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_LOG_SPECTRUM:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_PHASE_SPECTRUM:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_LOG:
        return (n >= 1LL) != 0;
    case XTRACT_NORMALISED_CROSS_CORRELATION:
        return (n >= 4LL && n % 2LL == 0LL) != 0;
    case XTRACT_NYQUIST_COEFFICIENT:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_SPECTRUM_WITH_NYQUIST:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_FILTERBANK_ENERGIES:
        return argv != NULL && (n >= 1LL && 2LL * n == xtract_rule_filterbank_size(argv)) != 0;
    case XTRACT_SPECTRAL_VALLEYS:
        return (n >= 2LL && n % 2LL == 0LL) != 0;
    case XTRACT_WELCH_SPECTRUM:
        return argv != NULL && xtract_rule_is_whole_in(((const double *)argv)[0], 2, XTRACT_MAX_LENGTH) && ((long long)((const double *)argv)[0] >= 2LL && n >= (long long)((const double *)argv)[0] && xtract_rule_is_power_of_two((long long)((const double *)argv)[0])) != 0;
    case XTRACT_POWER_MEAN:
        return (n >= 1LL) != 0;
    default:
        return 0;
    }
}

int xtract_arguments_are_accepted(const int feature, const void *argv)
{
    switch (feature)
    {
    case XTRACT_F0:
        return argv != NULL && (((const double *)argv)[0] > 0.0) != 0;
    case XTRACT_FAILSAFE_F0:
        return argv != NULL && (((const double *)argv)[0] > 0.0) != 0;
    case XTRACT_WAVELET_F0:
        return argv != NULL && (((const double *)argv)[0] > 0.0) != 0;
    case XTRACT_MCLEOD_F0:
        return argv != NULL && (((const double *)argv)[0] > 0.0) != 0;
    case XTRACT_LNORM:
        return argv != NULL && (((const double *)argv)[0] > 0.0) != 0;
    case XTRACT_FLUX:
        return argv != NULL && (((const double *)argv)[0] > 0.0) != 0;
    case XTRACT_ATTACK_TIME:
        return argv != NULL && (((const double *)argv)[0] > 0.0) != 0;
    case XTRACT_DECAY_TIME:
        return argv != NULL && (((const double *)argv)[0] > 0.0) != 0;
    case XTRACT_PEAK_SPECTRUM:
        return argv != NULL && (((const double *)argv)[0] > 0.0) != 0;
    case XTRACT_DECAY_RATE:
        return argv != NULL && (((const double *)argv)[0] > 0.0) != 0;
    case XTRACT_SPECTRAL_CONTRAST:
        return argv != NULL && (((const double *)argv)[1] > 0.0) != 0;
    case XTRACT_CHROMA:
        return argv != NULL && (((const double *)argv)[0] > 0.0 && (((const double *)argv)[2] == 0.0 || ((const double *)argv)[2] > ((const double *)argv)[1])) != 0;
    case XTRACT_COVARIANCE_MATRIX:
        return argv != NULL && xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 1, XTRACT_MAX_LENGTH) && ((long long)((const ptrdiff_t *)argv)[0] <= XTRACT_MAX_SIDE) != 0;
    case XTRACT_QUANTISE:
        return argv != NULL && (((const double *)argv)[1] >= ((const double *)argv)[0]) != 0;
    case XTRACT_COOCCURRENCE_MATRIX:
        return argv != NULL && xtract_rule_is_in(((const ptrdiff_t *)argv)[1], 1, XTRACT_MAX_LENGTH) && ((long long)((const ptrdiff_t *)argv)[1] <= XTRACT_MAX_SIDE) != 0;
    case XTRACT_MAGNITUDE_SPECTRUM:
        return argv != NULL && (((const double *)argv)[0] > 0.0) != 0;
    case XTRACT_POWER_SPECTRUM:
        return argv != NULL && (((const double *)argv)[0] > 0.0) != 0;
    case XTRACT_LOG_SPECTRUM:
        return argv != NULL && (((const double *)argv)[0] > 0.0) != 0;
    case XTRACT_PHASE_SPECTRUM:
        return argv != NULL && (((const double *)argv)[0] > 0.0) != 0;
    case XTRACT_LOG:
        return argv != NULL && (((const double *)argv)[0] > 0.0) != 0;
    case XTRACT_SPECTRAL_VALLEYS:
        return argv != NULL && (((const double *)argv)[1] > 0.0) != 0;
    case XTRACT_WELCH_SPECTRUM:
        return argv != NULL && (((const double *)argv)[1] > 0.0) != 0;
    default:
        return feature >= 0 && feature < XTRACT_FEATURES;
    }
}

ptrdiff_t xtract_result_length(const int feature, const ptrdiff_t N, const void *argv)
{
    const long long n = N;
    long long length;

    if (!xtract_length_is_accepted(feature, N, argv))
        return -1;
    switch (feature)
    {
    case XTRACT_DIFFERENCE_VECTOR:
        length = n / 2LL;
        break;
    case XTRACT_AUTOCORRELATION:
        length = n;
        break;
    case XTRACT_AMDF:
        length = n;
        break;
    case XTRACT_ASDF:
        length = n;
        break;
    case XTRACT_BARK_COEFFICIENTS:
        length = XTRACT_BARK_BANDS;
        break;
    case XTRACT_PEAK_SPECTRUM:
        length = 2LL * n;
        break;
    case XTRACT_SPECTRUM:
        length = n;
        break;
    case XTRACT_AUTOCORRELATION_FFT:
        length = n;
        break;
    case XTRACT_FILTERBANK_CEPSTRUM:
        if (argv == NULL || !(xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = xtract_rule_filter_count(argv);
        break;
    case XTRACT_DCT:
        length = n;
        break;
    case XTRACT_HARMONIC_SPECTRUM:
        length = n;
        break;
    case XTRACT_LPC:
        length = 2LL * (n - 1LL);
        break;
    case XTRACT_LPCC:
        if (argv == NULL || !(xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 1, XTRACT_MAX_LENGTH) && xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = (long long)((const ptrdiff_t *)argv)[0];
        break;
    case XTRACT_SUBBANDS:
        if (argv == NULL || !(xtract_rule_is_in(((const ptrdiff_t *)argv)[1], 1, XTRACT_MAX_LENGTH) && xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = (long long)((const ptrdiff_t *)argv)[1];
        break;
    case XTRACT_LOG_FILTERBANK_ENERGIES:
        if (argv == NULL || !(xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = xtract_rule_filter_count(argv);
        break;
    case XTRACT_WINDOWED:
        length = n;
        break;
    case XTRACT_SMOOTHED:
        length = n;
        break;
    case XTRACT_FILTERBANK_ENTROPIES:
        if (argv == NULL || !(xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = xtract_rule_filter_count(argv);
        break;
    case XTRACT_SPECTRAL_SUBBAND_CENTROIDS:
        if (argv == NULL || !(xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = xtract_rule_filter_count(argv);
        break;
    case XTRACT_MOVING_SUM:
        if (argv == NULL || !(xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 1, XTRACT_MAX_LENGTH) && xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = n - (long long)((const ptrdiff_t *)argv)[0] + 1LL;
        break;
    case XTRACT_MOVING_AVERAGE:
        if (argv == NULL || !(xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 1, XTRACT_MAX_LENGTH) && xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = n - (long long)((const ptrdiff_t *)argv)[0] + 1LL;
        break;
    case XTRACT_MOVING_VARIANCE:
        if (argv == NULL || !(xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 2, XTRACT_MAX_LENGTH) && xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = n - (long long)((const ptrdiff_t *)argv)[0] + 1LL;
        break;
    case XTRACT_MOVING_STANDARD_DEVIATION:
        if (argv == NULL || !(xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 2, XTRACT_MAX_LENGTH) && xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = n - (long long)((const ptrdiff_t *)argv)[0] + 1LL;
        break;
    case XTRACT_MOVING_MAX:
        if (argv == NULL || !(xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 1, XTRACT_MAX_LENGTH) && xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = n - (long long)((const ptrdiff_t *)argv)[0] + 1LL;
        break;
    case XTRACT_MOVING_MIN:
        if (argv == NULL || !(xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 1, XTRACT_MAX_LENGTH) && xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = n - (long long)((const ptrdiff_t *)argv)[0] + 1LL;
        break;
    case XTRACT_EWMA_AVERAGE:
        length = n;
        break;
    case XTRACT_EWMA_VARIANCE:
        length = n;
        break;
    case XTRACT_CROSS_CORRELATION:
        length = n - 1LL;
        break;
    case XTRACT_SPECTRAL_CONTRAST:
        if (argv == NULL || !(xtract_rule_is_whole_in(((const double *)argv)[0], 1, XTRACT_MAX_LENGTH) && xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = (long long)((const double *)argv)[0] + 1LL;
        break;
    case XTRACT_CHROMA:
        length = XTRACT_PITCH_CLASSES;
        break;
    case XTRACT_CQT:
        if (argv == NULL || !(xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = 2LL * xtract_rule_band_count(argv);
        break;
    case XTRACT_COVARIANCE_MATRIX:
        if (argv == NULL || !(xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 1, XTRACT_MAX_LENGTH) && xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = (long long)((const ptrdiff_t *)argv)[0] * (long long)((const ptrdiff_t *)argv)[0];
        break;
    case XTRACT_CORRELATION_MATRIX:
        length = n;
        break;
    case XTRACT_PRINCIPAL_VARIANCES:
        length = xtract_rule_root(n);
        break;
    case XTRACT_COHERENCE:
        if (argv == NULL || !(xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 2, XTRACT_MAX_LENGTH) && xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = (long long)((const ptrdiff_t *)argv)[0] / 2LL;
        break;
    case XTRACT_GRID_MOMENTS:
        length = 10LL;
        break;
    case XTRACT_GRID_CENTRAL_MOMENTS:
        length = 8LL;
        break;
    case XTRACT_NORMALISED_MOMENTS:
        length = 7LL;
        break;
    case XTRACT_HU_MOMENTS:
        length = 7LL;
        break;
    case XTRACT_QUANTISE:
        length = n;
        break;
    case XTRACT_HISTOGRAM:
        if (argv == NULL || !(xtract_rule_is_in(((const ptrdiff_t *)argv)[0], 1, XTRACT_MAX_LENGTH) && xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = (long long)((const ptrdiff_t *)argv)[0];
        break;
    case XTRACT_COOCCURRENCE_MATRIX:
        if (argv == NULL || !(xtract_rule_is_in(((const ptrdiff_t *)argv)[1], 1, XTRACT_MAX_LENGTH) && xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = (long long)((const ptrdiff_t *)argv)[1] * (long long)((const ptrdiff_t *)argv)[1];
        break;
    case XTRACT_LOCAL_BINARY_PATTERNS:
        length = 10LL;
        break;
    case XTRACT_LAST_N:
        length = n;
        break;
    case XTRACT_MAGNITUDE_SPECTRUM:
        length = n;
        break;
    case XTRACT_POWER_SPECTRUM:
        length = n;
        break;
    case XTRACT_LOG_SPECTRUM:
        length = n;
        break;
    case XTRACT_PHASE_SPECTRUM:
        length = n;
        break;
    case XTRACT_LOG:
        length = n;
        break;
    case XTRACT_NORMALISED_CROSS_CORRELATION:
        length = n - 1LL;
        break;
    case XTRACT_SPECTRUM_WITH_NYQUIST:
        length = n + 2LL;
        break;
    case XTRACT_FILTERBANK_ENERGIES:
        if (argv == NULL || !(xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = xtract_rule_filter_count(argv);
        break;
    case XTRACT_SPECTRAL_VALLEYS:
        if (argv == NULL || !(xtract_rule_is_whole_in(((const double *)argv)[0], 1, XTRACT_MAX_LENGTH) && xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = (long long)((const double *)argv)[0] + 1LL;
        break;
    case XTRACT_WELCH_SPECTRUM:
        if (argv == NULL || !(xtract_rule_is_whole_in(((const double *)argv)[0], 2, XTRACT_MAX_LENGTH) && xtract_arguments_are_accepted(feature, argv)))
            return -1;
        length = (long long)((const double *)argv)[0];
        break;
    default:
        length = 1;
        break;
    }

    return length >= 0 && length <= XTRACT_MAX_LENGTH ? (ptrdiff_t)length : -1;
}
