/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

/*
 * libFuzzer harness for the vector feature functions (xtract_vector.h).
 *
 * These write an array (not a scalar) into result and, unlike the scalar/delta
 * features, each needs specific setup: a context, a mel/gammatone filterbank,
 * bark band limits, a window or the state of a stream, plus an argv whose
 * shape differs per feature. The filterbanks, bark limits, window, stream
 * state and the context are built once at a fixed power-of-two N in
 * LLVMFuzzerInitialize. The features that need no such setup (DCT,
 * autocorrelation, AMDF, ASDF, LPC, LPCC, the moving-window features,
 * quantise, histogram, the four spectra taken from a complex
 * spectrum, the complex spectrum with the Nyquist bin, the logarithm,
 * smoothing and the Welch spectrum), and windowing, are called with a
 * fuzzer-chosen N from 0 up to it, which includes the lengths each of them
 * rejects. A filterbank feature and xtract_last_n() are called at the one N
 * their object serves or, when a bit of the input is set, at a fuzzer-chosen
 * N, which they reject unless it is that N.
 * Every other call runs at the fixed N. The input is allocated at exactly
 * the length each call declares, so a read past it is out of bounds to the
 * sanitizer. Features are called by name.
 *
 * What is fuzzed: the input vector (always), a flag that passes a NULL argv,
 * and the plain scalar argv fields (bin spacing, peak/harmonic thresholds,
 * f0), each folded into a range around its valid one so that both accepted
 * and rejected values are reached. What is held valid: the filterbank/bark
 * pointers (each feature's maths is fuzzed on adversarial input; the init
 * routines are out of scope), and the argv fields that select the result
 * size (the band count of subbands, the order of LPCC) -- feeding those
 * garbage would overflow the harness's own buffer, which the contract makes
 * the caller's error.
 *
 * The result buffer is sized to the largest need across all features
 * (peak_spectrum's 2N) plus a margin. Run under AddressSanitizer + UBSan.
 *
 * Build/run: the fuzz preset (see fuzz/CMakeLists.txt)
 */

#include <math.h>
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#include "xtract/libxtract.h"
#include "xtract/xtract_vector.h"

enum
{
    VEC_N = 512,
    N_FILTERS = 13,
    RESULT_CAP = 2 * VEC_N + 64
};
enum
{
    FZ_SPECTRUM,
    FZ_AUTOCORRELATION_FFT,
    FZ_FILTERBANK_CEPSTRUM,
    FZ_FILTERBANK_ENERGIES,
    FZ_WELCH_SPECTRUM,
    FZ_LOG_FILTERBANK_ENERGIES,
    FZ_FILTERBANK_ENTROPIES,
    FZ_SPECTRAL_SUBBAND_CENTROIDS,
    FZ_DCT,
    FZ_AUTOCORRELATION,
    FZ_AMDF,
    FZ_ASDF,
    FZ_BARK_COEFFICIENTS,
    FZ_PEAK_SPECTRUM,
    FZ_HARMONIC_SPECTRUM,
    FZ_LPC,
    FZ_LPCC,
    FZ_SUBBANDS,
    FZ_MOVING_SUM,
    FZ_MOVING_AVERAGE,
    FZ_MOVING_VARIANCE,
    FZ_MOVING_STANDARD_DEVIATION,
    FZ_MOVING_MAX,
    FZ_MOVING_MIN,
    FZ_EWMA_AVERAGE,
    FZ_EWMA_VARIANCE,
    FZ_SPECTRAL_CONTRAST,
    FZ_SPECTRAL_VALLEYS,
    FZ_CHROMA,
    FZ_CQT,
    FZ_QUANTISE,
    FZ_HISTOGRAM,
    FZ_MAGNITUDE_SPECTRUM,
    FZ_POWER_SPECTRUM,
    FZ_LOG_SPECTRUM,
    FZ_PHASE_SPECTRUM,
    FZ_SPECTRUM_WITH_NYQUIST,
    FZ_LOG,
    FZ_WINDOWED,
    FZ_SMOOTHED,
    FZ_LAST_N,
    FZ_N_FEATURES
};

static const double SR = 44100.0;

static xtract_filterbank *mel;
static xtract_filterbank *gammatone;
static xtract_cqt_kernel *cqt;
static ptrdiff_t bark_limits[XTRACT_BARK_BANDS];
static xtract_window *window;
static xtract_last_n_state *last_n;
static xtract_context *ctx;

int LLVMFuzzerInitialize(int *argc, char ***argv)
{
    (void)argc;
    (void)argv;

    mel = xtract_init_mel_filterbank(VEC_N, SR, XTRACT_EQUAL_GAIN, 20.0, 8000.0, N_FILTERS);
    gammatone = xtract_init_gammatone_filterbank(VEC_N, SR, 20.0, 8000.0, N_FILTERS);

    xtract_init_bark(VEC_N, SR, bark_limits);
    cqt = xtract_init_cqt(VEC_N, SR, 2000.0, 12, 36, 0.01);

    window = xtract_init_window(VEC_N, XTRACT_HANN);
    last_n = xtract_last_n_state_new(VEC_N);
    ctx = xtract_context_new(VEC_N);
    if (mel == NULL || gammatone == NULL || cqt == NULL || window == NULL || last_n == NULL || ctx == NULL)
        abort();

    return 0;
}

static int input_length(int feature, int n, int any_length)
{
    switch (feature)
    {
    case FZ_FILTERBANK_CEPSTRUM:
    case FZ_FILTERBANK_ENERGIES:
    case FZ_LOG_FILTERBANK_ENERGIES:
        return any_length ? n : VEC_N / 2;
    case FZ_FILTERBANK_ENTROPIES:
    case FZ_SPECTRAL_SUBBAND_CENTROIDS:
        return any_length ? n : VEC_N;
    case FZ_DCT:
    case FZ_AUTOCORRELATION:
    case FZ_AMDF:
    case FZ_ASDF:
    case FZ_LPC:
    case FZ_LPCC:
    case FZ_MOVING_SUM:
    case FZ_MOVING_AVERAGE:
    case FZ_MOVING_VARIANCE:
    case FZ_MOVING_STANDARD_DEVIATION:
    case FZ_MOVING_MAX:
    case FZ_MOVING_MIN:
    case FZ_EWMA_AVERAGE:
    case FZ_EWMA_VARIANCE:
    case FZ_MAGNITUDE_SPECTRUM:
    case FZ_POWER_SPECTRUM:
    case FZ_LOG_SPECTRUM:
    case FZ_PHASE_SPECTRUM:
    case FZ_SPECTRUM_WITH_NYQUIST:
    case FZ_LOG:
    case FZ_QUANTISE:
    case FZ_HISTOGRAM:
    case FZ_WINDOWED:
    case FZ_SMOOTHED:
    case FZ_WELCH_SPECTRUM:
        return n;
    case FZ_LAST_N:
        return 1;
    default:
        return VEC_N;
    }
}

/* Fold a finite fuzzer double into [0, limit); NaN and infinities pass through */
static double fold(double v, double limit)
{
    return isfinite(v) ? fmod(fabs(v), limit) : v;
}

static const void *maybe_null(int null_argv, const void *p)
{
    return null_argv ? NULL : p;
}

/* Map a fuzzer double to an int in [lo, hi], treating NaN/out-of-range as lo. */
static int clamp_int(double v, int lo, int hi)
{
    if (!(v >= (double)lo))
        return lo;
    if (v > (double)hi)
        return hi;
    return (int)v;
}

int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size)
{
    int feature;
    int null_argv;
    int any_length;
    const xtract_filterbank *either_filterbank;
    int n;
    int in_len;
    uint64_t n_raw;
    double fz[8];
    double *in;
    const double *input;
    double *result;
    size_t fz_bytes;
    size_t avail;

    if (size < 2)
        return 0;

    feature = data[0] % FZ_N_FEATURES;
    null_argv = data[1] & 1;
    any_length = (data[1] >> 1) & 1;
    either_filterbank = (data[1] >> 2) & 1 ? gammatone : mel;
    data += 2;
    size -= 2;

    /* Carve a small prefix for the scalar argv fields; the rest is the input. */
    memset(fz, 0, sizeof(fz));
    fz_bytes = size < sizeof(fz) ? size : sizeof(fz);
    memcpy(fz, data, fz_bytes);
    data += fz_bytes;
    size -= fz_bytes;

    memcpy(&n_raw, &fz[4], sizeof(n_raw));
    n = (int)(n_raw % (VEC_N + 1));
    in_len = input_length(feature, n, any_length);

    /* At a length of 0 the allocation holds one element and the call receives
     * the pointer one past it: non-NULL, with nothing that may be read */
    in = (double *)calloc(in_len > 0 ? (size_t)in_len : 1, sizeof(double));
    result = (double *)calloc(RESULT_CAP, sizeof(double));
    if (in == NULL || result == NULL)
    {
        free(in);
        free(result);
        return 0;
    }
    avail = size / sizeof(double);
    if (avail > (size_t)in_len)
        avail = (size_t)in_len;
    memcpy(in, data, avail * sizeof(double));
    input = in_len > 0 ? in : in + 1;

    switch (feature)
    {
    case FZ_SPECTRUM:
        xtract_spectrum(ctx, input, VEC_N, NULL, result);
        break;
    case FZ_PEAK_SPECTRUM:
    {
        double a[2] = {fz[0], fold(fz[1], 110.0)};
        xtract_peak_spectrum(ctx, input, VEC_N, maybe_null(null_argv, a), result);
        break;
    }
    case FZ_HARMONIC_SPECTRUM:
    {
        double a[2] = {fabs(fz[0]), fold(fz[1], 1.1)};
        xtract_harmonic_spectrum(ctx, input, VEC_N, maybe_null(null_argv, a), result);
        break;
    }
    case FZ_SPECTRAL_CONTRAST:
    {
        double a[3] = {(double)clamp_int(fz[0], 0, 64), fz[1], fold(fz[2], 1.1)};
        xtract_spectral_contrast(ctx, input, VEC_N, maybe_null(null_argv, a), result);
        break;
    }
    case FZ_SPECTRAL_VALLEYS:
    {
        double a[3] = {(double)clamp_int(fz[0], 0, 64), fz[1], fold(fz[2], 1.1)};
        xtract_spectral_valleys(ctx, input, VEC_N, maybe_null(null_argv, a), result);
        break;
    }
    case FZ_CHROMA:
    {
        double a[3] = {fz[0], fabs(fz[1]), fabs(fz[2])};
        xtract_chroma(ctx, input, VEC_N, maybe_null(null_argv, a), result);
        break;
    }
    case FZ_CQT:
        xtract_cqt(ctx, input, VEC_N, maybe_null(null_argv, cqt), result);
        break;
    case FZ_FILTERBANK_CEPSTRUM:
        xtract_filterbank_cepstrum(ctx, input, in_len, maybe_null(null_argv, either_filterbank), result);
        break;
    case FZ_FILTERBANK_ENERGIES:
        xtract_filterbank_energies(ctx, input, in_len, maybe_null(null_argv, either_filterbank), result);
        break;
    case FZ_LOG_FILTERBANK_ENERGIES:
        xtract_log_filterbank_energies(ctx, input, in_len, maybe_null(null_argv, either_filterbank), result);
        break;
    case FZ_FILTERBANK_ENTROPIES:
        xtract_filterbank_entropies(ctx, input, in_len, maybe_null(null_argv, mel), result);
        break;
    case FZ_SPECTRAL_SUBBAND_CENTROIDS:
        xtract_spectral_subband_centroids(ctx, input, in_len, maybe_null(null_argv, mel), result);
        break;
    case FZ_BARK_COEFFICIENTS:
        xtract_bark_coefficients(ctx, input, VEC_N, maybe_null(null_argv, bark_limits), result);
        break;
    case FZ_SUBBANDS:
    {
        /* argv = {scalar function, band count, frequency scale, start bin}.
         * Constrain to a valid dispatch target and a band count the result
         * buffer can hold; only the start bin is freely fuzzed. */
        ptrdiff_t a[4];
        a[0] = (fz[0] < 0.0) ? XTRACT_SUM : XTRACT_MEAN;
        a[1] = clamp_int(fz[1], 1, VEC_N);
        a[2] = (fz[2] < 0.0) ? XTRACT_OCTAVE_SUBBANDS : XTRACT_LINEAR_SUBBANDS;
        a[3] = clamp_int(fz[3], 0, VEC_N - 1);
        xtract_subbands(ctx, input, VEC_N, maybe_null(null_argv, a), result);
        break;
    }
    case FZ_LPCC:
    {
        /* argv = order Q, which is also the result length. */
        ptrdiff_t order = clamp_int(fz[0], 1, VEC_N);
        xtract_lpcc(ctx, input, n, maybe_null(null_argv, &order), result);
        break;
    }
    case FZ_AUTOCORRELATION_FFT:
        xtract_autocorrelation_fft(ctx, input, VEC_N, NULL, result);
        break;
    case FZ_WELCH_SPECTRUM:
    {
        /* argv = the segment length, which is also the result length, and
         * the sample rate. */
        double a[2] = {(double)(1 << clamp_int(fz[0], 0, 10)), fz[1]};
        xtract_welch_spectrum(ctx, input, n, maybe_null(null_argv, a), result);
        break;
    }
    case FZ_DCT:
        xtract_dct(ctx, input, n, NULL, result);
        break;
    case FZ_AUTOCORRELATION:
        xtract_autocorrelation(ctx, input, n, NULL, result);
        break;
    case FZ_AMDF:
        xtract_amdf(ctx, input, n, NULL, result);
        break;
    case FZ_ASDF:
        xtract_asdf(ctx, input, n, NULL, result);
        break;
    case FZ_LPC:
        xtract_lpc(ctx, input, n, NULL, result);
        break;
    case FZ_MOVING_SUM:
    {
        ptrdiff_t window = clamp_int(fz[0], -1, VEC_N + 1);
        xtract_moving_sum(ctx, input, n, maybe_null(null_argv, &window), result);
        break;
    }
    case FZ_MOVING_AVERAGE:
    {
        ptrdiff_t window = clamp_int(fz[0], -1, VEC_N + 1);
        xtract_moving_average(ctx, input, n, maybe_null(null_argv, &window), result);
        break;
    }
    case FZ_MOVING_VARIANCE:
    {
        ptrdiff_t window = clamp_int(fz[0], -1, VEC_N + 1);
        xtract_moving_variance(ctx, input, n, maybe_null(null_argv, &window), result);
        break;
    }
    case FZ_MOVING_STANDARD_DEVIATION:
    {
        ptrdiff_t window = clamp_int(fz[0], -1, VEC_N + 1);
        xtract_moving_standard_deviation(ctx, input, n, maybe_null(null_argv, &window), result);
        break;
    }
    case FZ_MOVING_MAX:
    {
        ptrdiff_t window = clamp_int(fz[0], -1, VEC_N + 1);
        xtract_moving_max(ctx, input, n, maybe_null(null_argv, &window), result);
        break;
    }
    case FZ_MOVING_MIN:
    {
        ptrdiff_t window = clamp_int(fz[0], -1, VEC_N + 1);
        xtract_moving_min(ctx, input, n, maybe_null(null_argv, &window), result);
        break;
    }
    case FZ_EWMA_AVERAGE:
    {
        double alpha = fold(fz[0], 1.5) - 0.25;
        xtract_ewma_average(ctx, input, n, maybe_null(null_argv, &alpha), result);
        break;
    }
    case FZ_EWMA_VARIANCE:
    {
        double alpha = fold(fz[0], 1.5) - 0.25;
        xtract_ewma_variance(ctx, input, n, maybe_null(null_argv, &alpha), result);
        break;
    }
    case FZ_QUANTISE:
    {
        /* The bounds are taken as the fuzzer gives them; the level count is
         * folded around its valid range */
        double a[3];
        a[0] = fz[0];
        a[1] = fz[1];
        a[2] = fold(fz[2], 40.0) - 2.0;
        xtract_quantise(ctx, input, n, maybe_null(null_argv, a), result);
        break;
    }
    case FZ_HISTOGRAM:
    {
        /* argv = the level count, which is also the result length. The
         * input is folded onto whole numbers around the levels, since raw
         * doubles are almost never whole and would stop at the first check */
        ptrdiff_t levels = clamp_int(fz[0], -1, VEC_N);
        int i;
        for (i = 0; i < in_len; i++)
            in[i] = isfinite(in[i]) ? floor(fold(in[i], (double)VEC_N + 2.0)) - 1.0 : in[i];
        xtract_histogram(ctx, input, n, maybe_null(null_argv, &levels), result);
        break;
    }
    case FZ_MAGNITUDE_SPECTRUM:
    case FZ_POWER_SPECTRUM:
    case FZ_LOG_SPECTRUM:
    case FZ_PHASE_SPECTRUM:
    {
        static const int spectra[4] = {XTRACT_MAGNITUDE_SPECTRUM, XTRACT_POWER_SPECTRUM, XTRACT_LOG_SPECTRUM, XTRACT_PHASE_SPECTRUM};
        double q = fz[0];
        xtract[spectra[feature - FZ_MAGNITUDE_SPECTRUM]](ctx, input, n, maybe_null(null_argv, &q), result);
        break;
    }
    case FZ_SPECTRUM_WITH_NYQUIST:
    {
        double coefficient = fz[0];
        xtract_spectrum_with_nyquist(ctx, input, n, maybe_null(null_argv, &coefficient), result);
        break;
    }
    case FZ_LOG:
    {
        double lambda = fz[0];
        xtract_log(ctx, input, n, maybe_null(null_argv, &lambda), result);
        break;
    }
    case FZ_WINDOWED:
        xtract_windowed(ctx, input, n, maybe_null(null_argv, window), result);
        break;
    case FZ_SMOOTHED:
    {
        double gain = fz[0];
        xtract_smoothed(ctx, input, n, maybe_null(null_argv, &gain), result);
        break;
    }
    case FZ_LAST_N:
        xtract_last_n(ctx, input, any_length ? n : VEC_N, maybe_null(null_argv, last_n), result);
        break;
    default:
        break;
    }

    free(in);
    free(result);
    return 0;
}
