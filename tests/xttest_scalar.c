/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include "xtract/xtract_scalar.h"
#include "xtract/libxtract.h"

#include "xttest_util.h"
#include "xttest_approx.h"

#include "xtract_mean_private.h"
#include "xtract_power_sum_private.h"

#include <float.h>
#include <math.h>
#include <stdint.h>
#include <string.h>

#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif

/*
 * Unit tests for LibXtract scalar feature functions, plus the f0/mcleod_f0
 * pitch detectors driven by synthetic sine and sawtooth signals.
 *
 * All expected values are derived mathematically from the input data, not from
 * running the functions, so the tests validate correctness. Tolerance: EPSILON
 * (1e-10) for exact-in-theory results, wider where noted.
 */

static const double EPSILON = 1e-10;

/* ===== xtract_f0: sine wave ===== */

UTEST(f0, of_a_short_series_follows_the_definition)
{
    /* Largest magnitude 3: clipped at 2.4, centre clipped at 0.9. The
     * difference function over samples 0 to 4 first falls below its value
     * at lag 1 at lag 3, where it is a thirteenth of it: 1000 / (3 + 1/13) */
    double data[10] = {3.0, 1.0, -2.0, 2.5, 0.5, -2.0, 2.0, 1.0, -1.5, 2.2};
    double samplerate = 1000.0;
    double result = 0.0;

    ASSERT_EQ(xtract_f0(xttest_context(), data, 10, &samplerate, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 325.0, 1e-12);
}

UTEST(f0, of_a_single_element_has_no_result)
{
    const double data[1] = {0.5};
    const double sr = 44100.0;
    double result = -1.0;

    ASSERT_EQ(xtract_f0(xttest_context(), data, 1, &sr, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(f0, failsafe_of_two_elements_has_no_result)
{
    /* xtract_f0() has none, and the spectrum of two values has no bin above
     * bin 0 for a peak */
    const double data[2] = {0.5, -0.5};
    const double sr = 44100.0;
    double result = -1.0;

    ASSERT_EQ(xtract_failsafe_f0(xttest_context(), data, 2, &sr, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(f0, finds_the_pitch_of_a_series_below_zero)
{
    double table[512];
    double samplerate = 44100.0;
    double frequency = 344.53125;
    double result = 0.0;
    int n;

    xttest_gen_sine(table, 512, samplerate, frequency, 1.0);
    for (n = 0; n < 512; n++)
        table[n] -= 2.0;
    ASSERT_EQ(xtract_f0(xttest_context(), table, 512, &samplerate, &result), XTRACT_SUCCESS);
    ASSERT_EQ(xttest_ftom(result), xttest_ftom(frequency));
}

UTEST(f0, sine_512_44100_86hz_no_result)
{
    /* period of exactly 512 samples: 1 cycle in the block */
    uint32_t blocksize = 512;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 86.1328125;
    double table[512];
    int rv;

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    rv = xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(rv, XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(f0, sine_512_44100_172hz_no_result)
{
    /* period of exactly 256 samples: 2 cycles in the block */
    uint32_t blocksize = 512;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 172.265625;
    double table[512];
    int rv;

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    rv = xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(rv, XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(f0, sine_512_44100_344hz_nearest_cent)
{
    /* period of exactly 128 samples: 4 cycles in the block */
    uint32_t blocksize = 512;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 344.53125;
    double table[512];

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), xttest_ftom(frequency));
}

UTEST(f0, sine_512_44100_344hz_amp001_nearest_cent)
{
    uint32_t blocksize = 512;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.01;
    double table[512];

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), xttest_ftom(frequency));
}

UTEST(f0, sine_1024_44100_86hz_no_result)
{
    /* period of exactly 512 samples: 2 cycles in the block */
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 86.1328125;
    double table[1024];
    int rv;

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    rv = xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(rv, XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(f0, sine_1024_44100_140hz_nearest_cent)
{
    /* period of 315 samples: 3.25 cycles in the block */
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 140;
    double table[1024];

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), xttest_ftom(frequency));
}

UTEST(f0, sine_1024_44100_155hz_quantized)
{
    /* period of 284.52 samples: 3.6 cycles in the block */
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 155;
    double table[1024];

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    /* period of 284 samples */
    ASSERT_EQ(xttest_ftom(result), xttest_ftom(155.28169014));
}

UTEST(f0, sine_1024_44100_172hz_nearest_cent)
{
    /* period of exactly 256 samples: 4 cycles in the block */
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 172.265625;
    double table[1024];

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), xttest_ftom(frequency));
}

UTEST(f0, sine_1024_44100_344hz_amp1_nearest_cent)
{
    /* period of exactly 128 samples: 8 cycles in the block */
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 344.53125;
    double table[1024];
    uint16_t expected = xttest_ftom(frequency);

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), expected);
}

UTEST(f0, sine_1024_44100_344hz_amp001_nearest_cent)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.01;
    double table[1024];
    uint16_t expected = xttest_ftom(frequency);

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), expected);
}

UTEST(f0, sine_1024_44100_344hz_noise10_nearest_cent)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.1;
    double table[1024];
    double noise[1024];
    uint16_t expected = xttest_ftom(frequency);

    xttest_gen_sine(table, blocksize, samplerate, frequency, 1.0 - amplitude);
    xttest_gen_noise(noise, blocksize, amplitude);
    xttest_add(table, noise, blocksize);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), expected);
}

UTEST(f0, sine_1024_44100_344hz_noise20_nearest_cent)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.2;
    double table[1024];
    double noise[1024];
    uint16_t expected = xttest_ftom(frequency);

    xttest_gen_sine(table, blocksize, samplerate, frequency, 1.0 - amplitude);
    xttest_gen_noise(noise, blocksize, amplitude);
    xttest_add(table, noise, blocksize);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), expected);
}

UTEST(f0, sine_1024_44100_344hz_noise25_returns_result)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.25;
    double table[1024];
    double noise[1024];

    xttest_gen_sine(table, blocksize, samplerate, frequency, 1.0 - amplitude);
    xttest_gen_noise(noise, blocksize, amplitude);
    xttest_add(table, noise, blocksize);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    /* At 25% noise with short blocks (1024 @ 44100), accuracy varies with
     * FFT backend and clipping. Only verify a result is produced. */
    ASSERT_GT(xttest_ftom(result), 0);
}

UTEST(f0, sine_1024_44100_344hz_noise35_inaccurate)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.35;
    double table[1024];
    double noise[1024];
    uint16_t expected = xttest_ftom(frequency);
    uint16_t actual;
    int difference;

    xttest_gen_sine(table, blocksize, samplerate, frequency, 1.0 - amplitude);
    xttest_gen_noise(noise, blocksize, amplitude);
    xttest_add(table, noise, blocksize);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    difference = abs((int)expected - (int)actual);
    ASSERT_GT(difference, 100);
}

UTEST(f0, sine_1024_11025_86hz_nearest_cent)
{
    /* period of exactly 512 samples: 2 cycles in the block */
    uint32_t blocksize = 1024;
    double samplerate = 11025;
    double result = -1.0;
    double frequency = 86.1328125;
    double amplitude = 1.0;
    double table[1024];

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), xttest_ftom(frequency));
}

UTEST(f0, sine_1024_11025_172hz_nearest_cent)
{
    /* period of exactly 256 samples: 4 cycles in the block */
    uint32_t blocksize = 1024;
    double samplerate = 11025;
    double result = -1.0;
    double frequency = 172.265625;
    double amplitude = 1.0;
    double table[1024];

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), xttest_ftom(frequency));
}

UTEST(f0, sine_1024_11025_344hz_amp1_nearest_cent)
{
    /* period of exactly 128 samples: 8 cycles in the block */
    uint32_t blocksize = 1024;
    double samplerate = 11025;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 1.0;
    double table[1024];
    uint16_t expected = xttest_ftom(frequency);

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), expected);
}

UTEST(f0, sine_1024_11025_344hz_amp001_nearest_cent)
{
    uint32_t blocksize = 1024;
    double samplerate = 11025;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.01;
    double table[1024];
    uint16_t expected = xttest_ftom(frequency);

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), expected);
}

UTEST(f0, sine_1024_11025_344hz_noise20_quarter_tone)
{
    uint32_t blocksize = 1024;
    double samplerate = 11025;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.2;
    double table[1024];
    double noise[1024];
    uint16_t expected = xttest_ftom(frequency);
    uint16_t actual;
    uint16_t min, max;

    xttest_gen_sine(table, blocksize, samplerate, frequency, 1.0 - amplitude);
    xttest_gen_noise(noise, blocksize, amplitude);
    xttest_add(table, noise, blocksize);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    min = expected - 50;
    max = expected + 50;
    ASSERT_GT(actual, min);
    ASSERT_LT(actual, max);
}

UTEST(f0, sine_1024_11025_344hz_noise40_semi_tone)
{
    uint32_t blocksize = 1024;
    double samplerate = 11025;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.4;
    double table[1024];
    double noise[1024];
    uint16_t expected = xttest_ftom(frequency);
    uint16_t actual;
    uint16_t min, max;

    xttest_gen_sine(table, blocksize, samplerate, frequency, 1.0 - amplitude);
    xttest_gen_noise(noise, blocksize, amplitude);
    xttest_add(table, noise, blocksize);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    min = expected - 100;
    max = expected + 100;
    ASSERT_GT(actual, min);
    ASSERT_LT(actual, max);
}

UTEST(f0, sine_1024_11025_344hz_noise60_returns_result)
{
    uint32_t blocksize = 1024;
    double samplerate = 11025;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.6;
    double table[1024];
    double noise[1024];

    xttest_gen_sine(table, blocksize, samplerate, frequency, 1.0 - amplitude);
    xttest_gen_noise(noise, blocksize, amplitude);
    xttest_add(table, noise, blocksize);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_GT(xttest_ftom(result), 0);
}

UTEST(f0, sine_1024_11025_344hz_noise80_inaccurate)
{
    uint32_t blocksize = 1024;
    double samplerate = 11025;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.8;
    double table[1024];
    double noise[1024];
    uint16_t expected = xttest_ftom(frequency);
    uint16_t actual;
    int difference;

    xttest_gen_sine(table, blocksize, samplerate, frequency, 1.0 - amplitude);
    xttest_gen_noise(noise, blocksize, amplitude);
    xttest_add(table, noise, blocksize);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    difference = abs((int)expected - (int)actual);
    ASSERT_GT(difference, 100);
}

UTEST(f0, sine_2048_44100_43hz_no_result)
{
    /* period of exactly 256 samples: 2 cycles in the block */
    uint32_t blocksize = 2048;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 43.06640625;
    double amplitude = 1.0;
    double table[2048];
    int rv;

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    rv = xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(rv, XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(f0, sine_2048_44100_86hz_nearest_cent)
{
    /* period of exactly 512 samples: 4 cycles in the block */
    uint32_t blocksize = 2048;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 86.1328125;
    double amplitude = 1.0;
    double table[2048];

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), xttest_ftom(frequency));
}

UTEST(f0, sine_2048_44100_172hz_nearest_cent)
{
    /* period of exactly 256 samples: 8 cycles in the block */
    uint32_t blocksize = 2048;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 172.265625;
    double amplitude = 1.0;
    double table[2048];

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), xttest_ftom(frequency));
}

UTEST(f0, sine_2048_44100_344hz_amp1_nearest_cent)
{
    /* period of exactly 128 samples: 16 cycles in the block */
    uint32_t blocksize = 2048;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 1.0;
    double table[2048];

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), xttest_ftom(frequency));
}

/* ===== xtract_f0: sawtooth wave ===== */

UTEST(f0, saw_512_44100_86hz_no_result)
{
    /* period of exactly 512 samples: 1 cycle in the block */
    uint32_t blocksize = 512;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 86.1328125;
    double table[512];
    int rv;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    rv = xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(rv, XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(f0, saw_512_44100_172hz_no_result)
{
    /* period of exactly 256 samples: 2 cycles in the block */
    uint32_t blocksize = 512;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 172.265625;
    double table[512];
    int rv;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    rv = xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(rv, XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(f0, saw_512_44100_344hz_quarter_tone)
{
    /* period of exactly 128 samples: 4 cycles in the block */
    uint32_t blocksize = 512;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 344.53125;
    double table[512];
    uint16_t actual, expected, min, max;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    expected = xttest_ftom(frequency);
    min = expected - 50;
    max = expected + 50;
    ASSERT_GT(actual, min);
    ASSERT_LT(actual, max);
}

UTEST(f0, saw_512_44100_344hz_amp001_quarter_tone)
{
    uint32_t blocksize = 512;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.01;
    double table[512];
    uint16_t actual, expected, min, max;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    expected = xttest_ftom(frequency);
    min = expected - 50;
    max = expected + 50;
    ASSERT_GT(actual, min);
    ASSERT_LT(actual, max);
}

UTEST(f0, saw_1024_44100_86hz_no_result)
{
    /* period of exactly 512 samples: 2 cycles in the block */
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 86.1328125;
    double table[1024];
    int rv;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    rv = xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(rv, XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(f0, saw_1024_44100_140hz_nearest_cent)
{
    /* period of 315 samples: 3.25 cycles in the block */
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 140;
    double table[1024];

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), xttest_ftom(frequency));
}

UTEST(f0, saw_1024_44100_155hz_quantized)
{
    /* period of 284.52 samples: 3.6 cycles in the block */
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 155;
    double table[1024];

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    /* period of 284 samples */
    ASSERT_EQ(xttest_ftom(result), xttest_ftom(155.28169014));
}

UTEST(f0, saw_1024_44100_172hz_quarter_tone)
{
    /* period of exactly 256 samples: 4 cycles in the block */
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 172.265625;
    double table[1024];
    uint16_t actual, expected, min, max;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    expected = xttest_ftom(frequency);
    min = expected - 50;
    max = expected + 50;
    ASSERT_GT(actual, min);
    ASSERT_LT(actual, max);
}

UTEST(f0, saw_1024_44100_344hz_amp1_quarter_tone)
{
    /* period of exactly 128 samples: 8 cycles in the block */
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 344.53125;
    double table[1024];
    uint16_t actual, expected, min, max;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    expected = xttest_ftom(frequency);
    min = expected - 50;
    max = expected + 50;
    ASSERT_GT(actual, min);
    ASSERT_LT(actual, max);
}

UTEST(f0, saw_1024_44100_344hz_amp001_quarter_tone)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.01;
    double table[1024];
    uint16_t actual, expected, min, max;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    expected = xttest_ftom(frequency);
    min = expected - 50;
    max = expected + 50;
    ASSERT_GT(actual, min);
    ASSERT_LT(actual, max);
}

UTEST(f0, saw_1024_44100_344hz_noise10_quarter_tone)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.1;
    double table[1024];
    double noise[1024];
    uint16_t actual, expected, min, max;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, 1.0 - amplitude);
    xttest_gen_noise(noise, blocksize, amplitude);
    xttest_add(table, noise, blocksize);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    expected = xttest_ftom(frequency);
    min = expected - 50;
    max = expected + 50;
    ASSERT_GT(actual, min);
    ASSERT_LT(actual, max);
}

UTEST(f0, saw_1024_44100_344hz_noise20_quarter_tone)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.2;
    double table[1024];
    double noise[1024];
    uint16_t actual, expected, min, max;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, 1.0 - amplitude);
    xttest_gen_noise(noise, blocksize, amplitude);
    xttest_add(table, noise, blocksize);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    expected = xttest_ftom(frequency);
    min = expected - 50;
    max = expected + 50;
    ASSERT_GT(actual, min);
    ASSERT_LT(actual, max);
}

UTEST(f0, saw_1024_44100_344hz_noise25_quarter_tone)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.25;
    double table[1024];
    double noise[1024];
    uint16_t actual, expected, min, max;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, 1.0 - amplitude);
    xttest_gen_noise(noise, blocksize, amplitude);
    xttest_add(table, noise, blocksize);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    expected = xttest_ftom(frequency);
    min = expected - 50;
    max = expected + 50;
    ASSERT_GT(actual, min);
    ASSERT_LT(actual, max);
}

UTEST(f0, saw_1024_44100_344hz_noise30_quarter_tone)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.25;
    double table[1024];
    double noise[1024];
    uint16_t expected = xttest_ftom(frequency);
    uint16_t actual, min, max;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, 1.0 - amplitude);
    xttest_gen_noise(noise, blocksize, amplitude);
    xttest_add(table, noise, blocksize);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    min = expected - 50;
    max = expected + 50;
    ASSERT_GT(actual, min);
    ASSERT_LT(actual, max);
}

UTEST(f0, saw_1024_44100_344hz_noise35_quarter_tone)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.35;
    double table[1024];
    double noise[1024];
    uint16_t actual, expected, min, max;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, 1.0 - amplitude);
    xttest_gen_noise(noise, blocksize, amplitude);
    xttest_add(table, noise, blocksize);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    expected = xttest_ftom(frequency);
    min = expected - 50;
    max = expected + 50;
    ASSERT_GT(actual, min);
    ASSERT_LT(actual, max);
}

UTEST(f0, saw_1024_11025_86hz_quarter_tone)
{
    /* period of exactly 512 samples: 2 cycles in the block */
    uint32_t blocksize = 1024;
    double samplerate = 11025;
    double result = -1.0;
    double frequency = 86.1328125;
    double amplitude = 1.0;
    double table[1024];
    uint16_t actual, expected, min, max;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    expected = xttest_ftom(frequency);
    min = expected - 50;
    max = expected + 50;
    ASSERT_GT(actual, min);
    ASSERT_LT(actual, max);
}

UTEST(f0, saw_1024_11025_172hz_quarter_tone)
{
    /* period of exactly 256 samples: 4 cycles in the block */
    uint32_t blocksize = 1024;
    double samplerate = 11025;
    double result = -1.0;
    double frequency = 172.265625;
    double amplitude = 1.0;
    double table[1024];
    uint16_t actual, expected, min, max;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    expected = xttest_ftom(frequency);
    min = expected - 50;
    max = expected + 50;
    ASSERT_GT(actual, min);
    ASSERT_LT(actual, max);
}

UTEST(f0, saw_1024_11025_344hz_amp1_quarter_tone)
{
    /* period of exactly 128 samples: 8 cycles in the block */
    uint32_t blocksize = 1024;
    double samplerate = 11025;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 1.0;
    double table[1024];
    uint16_t actual, expected, min, max;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    expected = xttest_ftom(frequency);
    min = expected - 50;
    max = expected + 50;
    ASSERT_GT(actual, min);
    ASSERT_LT(actual, max);
}

UTEST(f0, saw_1024_11025_344hz_amp001_quarter_tone)
{
    uint32_t blocksize = 1024;
    double samplerate = 11025;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.01;
    double table[1024];
    uint16_t actual, expected, min, max;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    expected = xttest_ftom(frequency);
    min = expected - 50;
    max = expected + 50;
    ASSERT_GT(actual, min);
    ASSERT_LT(actual, max);
}

UTEST(f0, saw_1024_11025_344hz_noise20_quarter_tone)
{
    uint32_t blocksize = 1024;
    double samplerate = 11025;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.2;
    double table[1024];
    double noise[1024];
    uint16_t expected = xttest_ftom(frequency);
    uint16_t actual, min, max;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, 1.0 - amplitude);
    xttest_gen_noise(noise, blocksize, amplitude);
    xttest_add(table, noise, blocksize);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    min = expected - 50;
    max = expected + 50;
    ASSERT_GT(actual, min);
    ASSERT_LT(actual, max);
}

UTEST(f0, saw_1024_11025_344hz_noise40_returns_result)
{
    uint32_t blocksize = 1024;
    double samplerate = 11025;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 0.4;
    double table[1024];
    double noise[1024];

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, 1.0 - amplitude);
    xttest_gen_noise(noise, blocksize, amplitude);
    xttest_add(table, noise, blocksize);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    /* At 40% noise on sawtooth, detection accuracy varies between FFT
     * backends. Some succeed, some fail. Only verify a result is produced. */
    ASSERT_GT(xttest_ftom(result), 0);
}

UTEST(f0, saw_2048_44100_43hz_no_result)
{
    /* period of exactly 256 samples: 2 cycles in the block */
    uint32_t blocksize = 2048;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 43.06640625;
    double table[2048];
    int rv;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    rv = xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(rv, XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(f0, saw_2048_44100_86hz_nearest_cent)
{
    /* period of exactly 512 samples: 4 cycles in the block */
    uint32_t blocksize = 2048;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 86.1328125;
    double amplitude = 1.0;
    double table[2048];

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), xttest_ftom(frequency));
}

UTEST(f0, saw_2048_44100_172hz_nearest_cent)
{
    /* period of exactly 256 samples: 8 cycles in the block */
    uint32_t blocksize = 2048;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 172.265625;
    double amplitude = 1.0;
    double table[2048];

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), xttest_ftom(frequency));
}

UTEST(f0, saw_2048_44100_344hz_amp1_nearest_cent)
{
    /* period of exactly 128 samples: 16 cycles in the block */
    uint32_t blocksize = 2048;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 344.53125;
    double amplitude = 1.0;
    double table[2048];

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    xtract_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), xttest_ftom(frequency));
}

/* ===== Basic Statistics ===== */

UTEST(scalar, mean_of_1_to_5)
{
    /* (1+2+3+4+5) / 5 = 15/5 = 3.0 */
    double result = 0.0;
    double data[] = {1.0, 2.0, 3.0, 4.0, 5.0};
    xtract_mean(NULL, data, 5, NULL, &result);
    CHECK_REL(result, 3.0, EPSILON);
}

UTEST(scalar, mean_of_constant_array)
{
    double result = 0.0;
    double data[] = {7.0, 7.0, 7.0, 7.0};
    xtract_mean(NULL, data, 4, NULL, &result);
    CHECK_REL(result, 7.0, EPSILON);
}

UTEST(scalar, mean_of_single_element)
{
    double result = 0.0;
    double data[] = {42.0};
    xtract_mean(NULL, data, 1, NULL, &result);
    CHECK_REL(result, 42.0, EPSILON);
}

UTEST(scalar, mean_of_symmetric_data)
{
    double result = 0.0;
    double data[] = {-3.0, -1.0, 0.0, 1.0, 3.0};
    xtract_mean(NULL, data, 5, NULL, &result);
    CHECK_NEAR(result, 0.0, EPSILON);
}

UTEST(scalar, mean_of_values_whose_sum_is_above_the_largest_double)
{
    double result = 0.0;
    double largest[] = {DBL_MAX, DBL_MAX};
    double several[] = {1.0e308, 1.5e308, 0.5e308};
    double of_both_signs[] = {DBL_MAX, DBL_MAX, -DBL_MAX, -DBL_MAX};
    double three_largest[] = {DBL_MAX, DBL_MAX, DBL_MAX};
    /* A third of the spacing of the doubles above 2 to the 1023 is two
     * thirds of the spacing below it */
    double one_above[] = {ldexp(1.0, 1023), ldexp(1.0, 1023), ldexp(1.0, 1023) + ldexp(1.0, 971)};

    ASSERT_EQ(xtract_mean(NULL, largest, 2, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, DBL_MAX);

    ASSERT_EQ(xtract_mean(NULL, three_largest, 3, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, DBL_MAX);

    ASSERT_EQ(xtract_mean(NULL, one_above, 3, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, ldexp(1.0, 1023));

    ASSERT_EQ(xtract_mean(NULL, several, 3, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0e308, 4.0 * DBL_EPSILON);

    ASSERT_EQ(xtract_mean(NULL, of_both_signs, 4, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, mean_of_an_infinite_value_is_infinite_and_of_a_nan_is_nan)
{
    double result = 0.0;
    double data[] = {1.0, INFINITY, 2.0};
    ASSERT_EQ(xtract_mean(NULL, data, 3, NULL, &result), XTRACT_SUCCESS);
    ASSERT_TRUE(isinf(result) && result > 0.0);

    data[1] = -INFINITY;
    ASSERT_EQ(xtract_mean(NULL, data, 3, NULL, &result), XTRACT_SUCCESS);
    ASSERT_TRUE(isinf(result) && result < 0.0);

    data[1] = NAN;
    ASSERT_EQ(xtract_mean(NULL, data, 3, NULL, &result), XTRACT_SUCCESS);
    ASSERT_TRUE(isnan(result));
}

UTEST(scalar, variance_of_2_4_6)
{
    /* sample variance = ((2-4)^2 + (4-4)^2 + (6-4)^2) / (3-1)
     *                 = (4 + 0 + 4) / 2 = 4.0 */
    double result = 0.0;
    double data[] = {2.0, 4.0, 6.0};
    xtract_variance(NULL, data, 3, NULL, &result);
    CHECK_REL(result, 4.0, EPSILON);
}

UTEST(scalar, variance_of_constant_array)
{
    double result = 0.0;
    double data[] = {5.0, 5.0, 5.0, 5.0};
    xtract_variance(NULL, data, 4, NULL, &result);
    CHECK_NEAR(result, 0.0, EPSILON);
}

UTEST(scalar, variance_of_1_to_5)
{
    /* sample variance = ((1-3)^2 + (2-3)^2 + (3-3)^2 + (4-3)^2 + (5-3)^2) / (5-1)
     *                 = (4 + 1 + 0 + 1 + 4) / 4 = 10/4 = 2.5 */
    double result = 0.0;
    double data[] = {1.0, 2.0, 3.0, 4.0, 5.0};
    xtract_variance(NULL, data, 5, NULL, &result);
    CHECK_REL(result, 2.5, EPSILON);
}

UTEST(scalar, stddev_of_2_4_6)
{
    /* variance = 4.0 (see above), stddev = sqrt(4) = 2.0 */
    double result = 0.0;
    double data[] = {2.0, 4.0, 6.0};
    double variance = 4.0;
    xtract_standard_deviation(NULL, data, 3, &variance, &result);
    CHECK_REL(result, 2.0, EPSILON);
}

UTEST(scalar, stddev_of_constant_array)
{
    double result = 0.0;
    double data[] = {5.0, 5.0, 5.0};
    double variance = 0.0;
    xtract_standard_deviation(NULL, data, 3, &variance, &result);
    CHECK_NEAR(result, 0.0, EPSILON);
}

UTEST(scalar, average_deviation_of_1_to_5)
{
    /* avg_dev = (|1-3| + |2-3| + |3-3| + |4-3| + |5-3|) / 5
     *         = (2 + 1 + 0 + 1 + 2) / 5 = 6/5 = 1.2 */
    double result = 0.0;
    double data[] = {1.0, 2.0, 3.0, 4.0, 5.0};
    xtract_average_deviation(NULL, data, 5, NULL, &result);
    CHECK_REL(result, 1.2, EPSILON);
}

UTEST(scalar, average_deviation_of_constant_array)
{
    double result = 0.0;
    double data[] = {3.0, 3.0, 3.0};
    xtract_average_deviation(NULL, data, 3, NULL, &result);
    CHECK_NEAR(result, 0.0, EPSILON);
}

UTEST(scalar, skewness_of_symmetric_data)
{
    /* Symmetric about mean => skewness = 0 */
    double result = 0.0;
    double data[] = {1.0, 2.0, 3.0, 4.0, 5.0};
    /* mean=3, stddev=sqrt(2.5) */
    double stddev = sqrt(2.5);
    xtract_skewness(NULL, data, 5, &stddev, &result);
    CHECK_NEAR(result, 0.0, 1e-9);
}

UTEST(scalar, skewness_of_positively_skewed_data)
{
    /* [1, 1, 1, 1, 10]: heavily right-skewed */
    double result = 0.0;
    double data[] = {1.0, 1.0, 1.0, 1.0, 10.0};
    double mean = (1.0 + 1.0 + 1.0 + 1.0 + 10.0) / 5.0; /* 2.8 */
    /* sample variance = sum((xi-mean)^2) / (N-1) */
    double var_sum = 4.0 * (1.0 - mean) * (1.0 - mean) + (10.0 - mean) * (10.0 - mean);
    double variance = var_sum / 4.0;
    double stddev = sqrt(variance);
    xtract_skewness(NULL, data, 5, &stddev, &result);
    ASSERT_GT(result, 0.0);
}

UTEST(scalar, kurtosis_of_uniform_like_data)
{
    /* For a uniform distribution, excess kurtosis is negative (-1.2).
     * [1,2,3,4,5] is uniform-like, so kurtosis should be negative. */
    double result = 0.0;
    double data[] = {1.0, 2.0, 3.0, 4.0, 5.0};
    double stddev = sqrt(2.5);
    xtract_kurtosis(NULL, data, 5, &stddev, &result);
    ASSERT_LT(result, 0.0);
}

UTEST(scalar, kurtosis_of_peaked_data)
{
    /* [0, 0, 10, 0, 0]: all weight in centre
     * mean=2, sample_var = (4+4+64+4+4)/4 = 20, stddev = sqrt(20)
     * excess kurtosis = (1/N * sum((xi-mean)^4) / stddev^4) - 3
     * 4th moments: 16+16+4096+16+16 = 4160
     * raw_kurt = (4160/5) / 400 = 832/400 = 2.08
     * excess = 2.08 - 3 = -0.92 (platykurtic because N is small) */
    double result = 0.0;
    double data[] = {0.0, 0.0, 10.0, 0.0, 0.0};
    double stddev = sqrt(20.0);
    xtract_kurtosis(NULL, data, 5, &stddev, &result);
    CHECK_REL(result, -0.92, 0.01);
}

UTEST(scalar, skewness_and_kurtosis_of_a_zero_deviation_have_no_result)
{
    double data[] = {2.0, 2.0, 2.0};
    double deviation = 0.0;
    double result = 1.0;

    ASSERT_EQ(xtract_skewness(NULL, data, 3, &deviation, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_kurtosis(NULL, data, 3, &deviation, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, skewness_and_kurtosis_reject_a_negative_or_nan_deviation)
{
    double data[] = {1.0, 1.0, 1.0, 1.0, 10.0};
    double negative = -sqrt(16.2);
    double nan = NAN;
    double result = 1.0;

    ASSERT_EQ(xtract_skewness(NULL, data, 5, &negative, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_skewness(NULL, data, 5, &nan, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_kurtosis(NULL, data, 5, &negative, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_kurtosis(NULL, data, 5, &nan, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

/* ===== Simple Scalar Features ===== */

UTEST(scalar, rms_of_3_neg3)
{
    /* RMS = sqrt((9+9+9+9)/4) = sqrt(9) = 3.0 */
    double result = 0.0;
    double data[] = {3.0, -3.0, 3.0, -3.0};
    xtract_rms_amplitude(NULL, data, 4, NULL, &result);
    CHECK_REL(result, 3.0, EPSILON);
}

UTEST(scalar, rms_of_1_0_neg1_0)
{
    /* RMS = sqrt((1+0+1+0)/4) = sqrt(0.5) */
    double result = 0.0;
    double data[] = {1.0, 0.0, -1.0, 0.0};
    xtract_rms_amplitude(NULL, data, 4, NULL, &result);
    CHECK_REL(result, sqrt(0.5), EPSILON);
}

UTEST(scalar, rms_of_silence)
{
    double result = 0.0;
    double data[] = {0.0, 0.0, 0.0, 0.0};
    xtract_rms_amplitude(NULL, data, 4, NULL, &result);
    CHECK_NEAR(result, 0.0, EPSILON);
}

UTEST(scalar, rms_of_ordinary_values_is_the_root_of_the_mean_of_their_squares)
{
    /* sqrt(27 / 3) is 3 exactly. Taken of the values over the largest, the
     * squares are rounded and the result is the next double above 3 */
    double result = 0.0;
    double data[] = {1.0, -1.0, 5.0};
    ASSERT_EQ(xtract_rms_amplitude(NULL, data, 3, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 3.0);
}

UTEST(scalar, rms_of_values_whose_squares_overflow)
{
    /* sqrt((1 + 49) / 2) = 5, at 2^600 */
    double result = 0.0;
    double data[] = {ldexp(1.0, 600), ldexp(-7.0, 600)};
    ASSERT_EQ(xtract_rms_amplitude(NULL, data, 2, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, ldexp(5.0, 600), 4.0 * DBL_EPSILON);
}

UTEST(scalar, rms_of_values_whose_squares_underflow_to_zero)
{
    double result = 1.0;
    double data[] = {ldexp(1.0, -600), ldexp(-7.0, -600)};
    ASSERT_EQ(xtract_rms_amplitude(NULL, data, 2, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, ldexp(5.0, -600), 4.0 * DBL_EPSILON);
}

UTEST(scalar, rms_of_values_whose_squares_are_subnormal)
{
    /* The squares are near 2^-1040 and keep 34 of their 53 bits, so their
     * sum is finite, above zero and wrong from the eleventh digit */
    const double third = 1.0 / 3.0, fraction = 5.0 / 7.0;
    double result = 1.0;
    double data[] = {ldexp(third, -520), ldexp(-fraction, -520)};
    ASSERT_EQ(xtract_rms_amplitude(NULL, data, 2, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, ldexp(sqrt((third * third + fraction * fraction) / 2.0), -520), 4.0 * DBL_EPSILON);
}

UTEST(scalar, rms_of_an_infinite_value_is_infinite_and_of_a_nan_is_nan)
{
    double result = 0.0;
    double data[] = {1.0, INFINITY, 2.0};
    ASSERT_EQ(xtract_rms_amplitude(NULL, data, 3, NULL, &result), XTRACT_SUCCESS);
    ASSERT_TRUE(isinf(result) && result > 0.0);

    data[1] = NAN;
    ASSERT_EQ(xtract_rms_amplitude(NULL, data, 3, NULL, &result), XTRACT_SUCCESS);
    ASSERT_TRUE(isnan(result));
}

UTEST(scalar, mean_power_holds_from_the_smallest_normal_double_over_epsilon)
{
    const double least = DBL_MIN / DBL_EPSILON;

    ASSERT_TRUE(xtract_mean_power_holds(least));
    ASSERT_TRUE(xtract_mean_power_holds(1.0));
    ASSERT_TRUE(xtract_mean_power_holds(DBL_MAX));
    ASSERT_FALSE(xtract_mean_power_holds(nextafter(least, 0.0)));
    ASSERT_FALSE(xtract_mean_power_holds(0.0));
    ASSERT_FALSE(xtract_mean_power_holds(INFINITY));
    ASSERT_FALSE(xtract_mean_power_holds(NAN));
}

UTEST(scalar, power_sum_of_ordinary_values_is_the_sum_of_the_powers)
{
    double unit = 0.0, sum = 0.0;
    double series[] = {3.0, -4.0, 0.0, -1.0};

    ASSERT_EQ(xtract_power_sum(series, 4, 0, 2.0, &unit, &sum), 4);
    ASSERT_EQ(unit, 1.0);
    ASSERT_EQ(sum, 26.0);

    ASSERT_EQ(xtract_power_sum(series, 4, 1, 2.0, &unit, &sum), 1);
    ASSERT_EQ(unit, 1.0);
    ASSERT_EQ(sum, 9.0);

    ASSERT_EQ(xtract_power_sum(series, 4, -1, 3.0, &unit, &sum), 2);
    ASSERT_EQ(unit, 1.0);
    ASSERT_EQ(sum, 65.0);
}

UTEST(scalar, power_sum_at_an_order_below_zero_with_a_magnitude_of_zero_is_infinite_over_a_unit_of_1)
{
    double unit = 0.0, sum = 0.0;
    double series[] = {2.0, 0.0, -4.0};

    ASSERT_EQ(xtract_power_sum(series, 3, 0, -1.0, &unit, &sum), 3);
    ASSERT_EQ(unit, 1.0);
    ASSERT_EQ(sum, INFINITY);
}

UTEST(scalar, power_sum_of_large_values_is_over_the_largest_selected)
{
    double unit = 0.0, sum = 0.0;
    double series[] = {ldexp(2.0, 600), ldexp(-4.0, 600), ldexp(1.0, 600)};

    ASSERT_EQ(xtract_power_sum(series, 3, 0, 2.0, &unit, &sum), 3);
    ASSERT_EQ(unit, ldexp(4.0, 600));
    ASSERT_EQ(sum, 0.25 + 1.0 + 0.0625);

    ASSERT_EQ(xtract_power_sum(series, 3, 1, 2.0, &unit, &sum), 2);
    ASSERT_EQ(unit, ldexp(2.0, 600));
    ASSERT_EQ(sum, 1.0 + 0.25);

    ASSERT_EQ(xtract_power_sum(series, 3, -1, 2.0, &unit, &sum), 1);
    ASSERT_EQ(unit, ldexp(4.0, 600));
    ASSERT_EQ(sum, 1.0);
}

UTEST(scalar, power_sum_is_judged_by_the_mean_of_the_powers)
{
    /* Two squares of 2^-972 have a sum of 2^-971 and a mean of 2^-972, below
     * DBL_MIN / DBL_EPSILON, which is 2^-970; twice the sum is not below it */
    double unit = 0.0, sum = 0.0;
    double series[] = {ldexp(1.0, -486), ldexp(-1.0, -486)};

    ASSERT_EQ(xtract_power_sum(series, 2, 0, 2.0, &unit, &sum), 2);
    ASSERT_EQ(unit, ldexp(1.0, -486));
    ASSERT_EQ(sum, 2.0);
}

UTEST(scalar, power_sum_with_nothing_selected_is_zero_of_no_elements)
{
    double unit = 0.0, sum = 1.0;
    double series[] = {-1.0, 0.0, -2.0};

    ASSERT_EQ(xtract_power_sum(series, 3, 1, 2.0, &unit, &sum), 0);
    ASSERT_EQ(unit, 1.0);
    ASSERT_EQ(sum, 0.0);
}

UTEST(scalar, power_sum_of_zeros_has_a_unit_of_one)
{
    double unit = 0.0, sum = 1.0;
    double series[] = {0.0, -0.0, 0.0};

    ASSERT_EQ(xtract_power_sum(series, 3, 0, 2.0, &unit, &sum), 3);
    ASSERT_EQ(unit, 1.0);
    ASSERT_EQ(sum, 0.0);
}

UTEST(scalar, largest_magnitude_is_of_the_elements_that_the_sign_selects_and_counts_them)
{
    double largest = -1.0;
    double series[] = {3.0, -7.0, 0.0, 5.0, 5.0};

    ASSERT_EQ(xtract_largest_magnitude(series, 5, 0, &largest), 5);
    ASSERT_EQ(largest, 7.0);
    ASSERT_EQ(xtract_largest_magnitude(series, 5, 1, &largest), 3);
    ASSERT_EQ(largest, 5.0);
    ASSERT_EQ(xtract_largest_magnitude(series, 5, -1, &largest), 1);
    ASSERT_EQ(largest, 7.0);
    ASSERT_EQ(xtract_largest_magnitude(series + 2, 1, 1, &largest), 0);
    ASSERT_EQ(largest, 0.0);
}

UTEST(scalar, largest_magnitude_with_a_nan_among_every_element_is_a_nan)
{
    double largest = 0.0;
    double series[] = {3.0, NAN, 9.0};

    ASSERT_EQ(xtract_largest_magnitude(series, 3, 0, &largest), 3);
    ASSERT_TRUE(isnan(largest));
    ASSERT_EQ(xtract_largest_magnitude(series, 3, 1, &largest), 2);
    ASSERT_EQ(largest, 9.0);
}

UTEST(scalar, power_root_at_the_small_integer_orders_is_the_sum_or_its_square_cube_or_fourth_root)
{
    ASSERT_EQ(xtract_power_root(5.0, 1.0), 5.0);
    ASSERT_EQ(xtract_power_root(9.0, 2.0), 3.0);
    CHECK_REL(xtract_power_root(27.0, 3.0), 3.0, 2.0 * DBL_EPSILON);
    ASSERT_EQ(xtract_power_root(81.0, 4.0), 3.0);
}

UTEST(scalar, power_root_at_another_order_is_within_a_rounding_of_the_root_far_from_one)
{
    /* 2 to the 830 is 2 to the 332 to the power 2.5. 0.4 is not a double,
     * and the power of the double nearest it differs from the root in the
     * fourteenth digit */
    CHECK_REL(xtract_power_root(ldexp(1.0, 830), 2.5), ldexp(1.0, 332), 2.0 * DBL_EPSILON);
    CHECK_REL(xtract_power_root(ldexp(1.0, -830), 2.5), ldexp(1.0, -332), 2.0 * DBL_EPSILON);
    CHECK_REL(xtract_power_root(ldexp(1.0, 300), 0.75), ldexp(1.0, 400), 2.0 * DBL_EPSILON);
}

UTEST(scalar, power_root_of_zero_of_infinity_and_of_a_nan_is_itself)
{
    ASSERT_EQ(xtract_power_root(0.0, 2.5), 0.0);
    ASSERT_TRUE(isinf(xtract_power_root(INFINITY, 2.5)));
    ASSERT_TRUE(isnan(xtract_power_root(NAN, 2.5)));
}

UTEST(scalar, power_root_at_an_infinite_order_is_one)
{
    ASSERT_EQ(xtract_power_root(5.0, INFINITY), 1.0);
    ASSERT_EQ(xtract_power_root(0.0, INFINITY), 1.0);
}

UTEST(scalar, power_root_at_an_order_whose_reciprocal_is_infinite_is_no_nan)
{
    ASSERT_EQ(xtract_power_root(1.0, 1.0e-310), 1.0);
    ASSERT_TRUE(isinf(xtract_power_root(2.0, 1.0e-310)));
}

UTEST(scalar, geometric_mean_is_of_the_elements_above_zero_and_counts_them)
{
    double mean = -1.0;
    double series[] = {4.0, -1.0, 0.0, 1.0, NAN};
    double none[] = {0.0, -2.0};

    ASSERT_EQ(xtract_geometric_mean(series, 5, &mean), 2);
    ASSERT_EQ(mean, 2.0);
    ASSERT_EQ(xtract_geometric_mean(none, 2, &mean), 0);
    ASSERT_EQ(mean, 0.0);
}

UTEST(scalar, geometric_mean_is_within_two_doubles_at_the_ends_of_the_range)
{
    double mean = 0.0;
    double small[] = {1.0e-300, 4.0e-300, 2.0e-300};
    double large[] = {1.0e300, 4.0e300, 2.0e300};
    double apart[] = {0x1p-1000, 0x1p1000, 0x1p-900, 0x1p900, 8.0};
    double subnormal[] = {0x1p-1074, 0x1p-1072};

    xtract_geometric_mean(small, 3, &mean);
    CHECK_REL(mean, 2.0e-300, 2.0 * DBL_EPSILON);
    xtract_geometric_mean(large, 3, &mean);
    CHECK_REL(mean, 2.0e300, 2.0 * DBL_EPSILON);
    xtract_geometric_mean(apart, 5, &mean);
    CHECK_REL(mean, pow(2.0, 0.6), 2.0 * DBL_EPSILON);
    xtract_geometric_mean(subnormal, 2, &mean);
    ASSERT_EQ(mean, 0x1p-1073);
}

UTEST(scalar, geometric_mean_of_equal_elements_is_the_element_where_the_exponential_rounds_past_it)
{
    /* Without the limits to the smallest and largest element the mean of
     * the first is one double above it and that of the second one below */
    double mean = 0.0;
    double above[7], below[7], below_at_64_times[7], largest[3] = {DBL_MAX, DBL_MAX, DBL_MAX};
    int n;

    for (n = 0; n < 7; n++)
    {
        above[n] = 0x1.5df3d43844632p+0;
        below[n] = 0x1.6edd22562c4c6p+0;
        below_at_64_times[n] = 0x1.6edd22562c4c6p+6;
    }

    xtract_geometric_mean(above, 7, &mean);
    ASSERT_EQ(mean, 0x1.5df3d43844632p+0);
    xtract_geometric_mean(below, 7, &mean);
    ASSERT_EQ(mean, 0x1.6edd22562c4c6p+0);
    xtract_geometric_mean(below_at_64_times, 7, &mean);
    ASSERT_EQ(mean, 0x1.6edd22562c4c6p+6);
    xtract_geometric_mean(largest, 3, &mean);
    ASSERT_EQ(mean, DBL_MAX);
}

UTEST(scalar, geometric_mean_of_a_thousand_elements_just_above_powers_of_two_is_within_two_doubles)
{
    double mean = 0.0;
    double series[1000];
    int n;

    for (n = 0; n < 1000; n++)
        series[n] = (n % 2 ? 4.0 : 1.0) * (1.0 + 0x1p-10);

    ASSERT_EQ(xtract_geometric_mean(series, 1000, &mean), 1000);
    CHECK_REL(mean, 2.0 * (1.0 + 0x1p-10), 2.0 * DBL_EPSILON);
}

UTEST(scalar, geometric_mean_with_an_infinite_element_is_infinite)
{
    double mean = 0.0;
    double series[] = {1.0, INFINITY, 2.0};

    ASSERT_EQ(xtract_geometric_mean(series, 3, &mean), 3);
    ASSERT_TRUE(isinf(mean) && mean > 0.0);
}

UTEST(scalar, power_mean_with_no_element_no_order_or_a_nan_order_is_an_argument_error)
{
    double data[] = {1.0, 2.0};
    double order = 1.0, result = -1.0;

    ASSERT_EQ(xtract_power_mean(NULL, data, 0, &order, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_power_mean(NULL, data, 2, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    order = NAN;
    ASSERT_EQ(xtract_power_mean(NULL, data, 2, &order, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, power_mean_at_orders_of_1_and_2_is_the_mean_and_the_rms_amplitude)
{
    double data[] = {0.1, 0.7, 0.0, 2.5, 0.3};
    double order = 1.0, result = 0.0, expected = 0.0;

    ASSERT_EQ(xtract_power_mean(NULL, data, 5, &order, &result), XTRACT_SUCCESS);
    xtract_mean(NULL, data, 5, NULL, &expected);
    ASSERT_EQ(result, expected);

    order = 2.0;
    ASSERT_EQ(xtract_power_mean(NULL, data, 5, &order, &result), XTRACT_SUCCESS);
    xtract_rms_amplitude(NULL, data, 5, NULL, &expected);
    ASSERT_EQ(result, expected);
}

UTEST(scalar, power_mean_at_orders_of_0_and_minus_1_is_the_geometric_and_the_harmonic_mean)
{
    double data[] = {1.0, 2.0, 4.0};
    double order = 0.0, result = 0.0;

    ASSERT_EQ(xtract_power_mean(NULL, data, 3, &order, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 2.0);

    order = -1.0;
    ASSERT_EQ(xtract_power_mean(NULL, data, 3, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 12.0 / 7.0, 2.0 * DBL_EPSILON);
}

UTEST(scalar, power_mean_at_an_infinite_order_is_the_largest_value_and_at_a_negative_one_the_smallest)
{
    double data[] = {3.0, 0.5, 7.0, 2.0};
    double large[] = {75.0, 50.0, 100.0};
    double order = INFINITY, result = 0.0;

    ASSERT_EQ(xtract_power_mean(NULL, data, 4, &order, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 7.0);

    order = -INFINITY;
    ASSERT_EQ(xtract_power_mean(NULL, data, 4, &order, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.5);
    ASSERT_EQ(xtract_power_mean(NULL, large, 3, &order, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 50.0);
}

UTEST(scalar, power_mean_of_values_near_each_other_is_the_root_of_the_mean_power)
{
    double thirds[] = {1.0, 2.0, 3.0};
    double large_thirds[] = {1.0e300, 2.0e300, 3.0e300};
    double squares[] = {1.0, 4.0, 9.0};
    double pair[] = {1.0, 2.0};
    double order = 3.0, result = 0.0;

    ASSERT_EQ(xtract_power_mean(NULL, thirds, 3, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, cbrt(12.0), 4.0 * DBL_EPSILON);
    ASSERT_EQ(xtract_power_mean(NULL, large_thirds, 3, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, cbrt(12.0) * 1.0e300, 16.0 * DBL_EPSILON);

    order = 0.5;
    ASSERT_EQ(xtract_power_mean(NULL, squares, 3, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 4.0, 4.0 * DBL_EPSILON);

    order = -2.0;
    ASSERT_EQ(xtract_power_mean(NULL, pair, 2, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, sqrt(1.6), 4.0 * DBL_EPSILON);
}

UTEST(scalar, power_mean_of_values_far_from_each_other_is_the_root_of_the_mean_power)
{
    double data[] = {1.0, 10.0};
    double order = 3.0, result = 0.0;

    ASSERT_EQ(xtract_power_mean(NULL, data, 2, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, cbrt(500.5), 4.0 * DBL_EPSILON);

    order = -3.0;
    ASSERT_EQ(xtract_power_mean(NULL, data, 2, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, cbrt(2.0 / 1.001), 4.0 * DBL_EPSILON);
}

UTEST(scalar, power_mean_of_values_hundreds_of_decades_apart_is_the_root_of_the_mean_power)
{
    double about_1[] = {1.0e-100, 1.0e100};
    double up_to_1[] = {1.0e-300, 1.0};
    double order = 3.0, result = 0.0;

    ASSERT_EQ(xtract_power_mean(NULL, about_1, 2, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0e100 * cbrt(0.5), 8.0 * DBL_EPSILON);
    ASSERT_EQ(xtract_power_mean(NULL, up_to_1, 2, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, cbrt(0.5), 8.0 * DBL_EPSILON);

    order = -3.0;
    ASSERT_EQ(xtract_power_mean(NULL, about_1, 2, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0e-100 * cbrt(2.0), 8.0 * DBL_EPSILON);
    ASSERT_EQ(xtract_power_mean(NULL, up_to_1, 2, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0e-300 * cbrt(2.0), 8.0 * DBL_EPSILON);
}

UTEST(scalar, power_mean_at_an_order_near_zero_is_within_a_few_doubles)
{
    /* The geometric mean is 2 and the variance of the logarithms is two
     * thirds of the square of ln 2, half of which times the order is the
     * logarithm of the power mean over the geometric mean. The mean power
     * itself is 1 to within the order, and its root holds 7 digits */
    const double spread = 2.0 / 3.0 * log(2.0) * log(2.0);
    double data[] = {1.0, 2.0, 4.0};
    double order = 1.0e-9, result = 0.0;

    ASSERT_EQ(xtract_power_mean(NULL, data, 3, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 2.0 * exp(0.5 * order * spread), 4.0 * DBL_EPSILON);

    order = -1.0e-9;
    ASSERT_EQ(xtract_power_mean(NULL, data, 3, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 2.0 * exp(0.5 * order * spread), 4.0 * DBL_EPSILON);
}

UTEST(scalar, power_mean_is_finite_where_the_powers_are_beyond_the_range)
{
    double small[] = {1.0e-200, 4.0e-200};
    double large[] = {1.0e200, 4.0e200};
    double order = 3.0, result = 0.0;

    ASSERT_EQ(xtract_power_mean(NULL, small, 2, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, cbrt(32.5) * 1.0e-200, 8.0 * DBL_EPSILON);
    ASSERT_EQ(xtract_power_mean(NULL, large, 2, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, cbrt(32.5) * 1.0e200, 8.0 * DBL_EPSILON);

    order = -3.0;
    ASSERT_EQ(xtract_power_mean(NULL, small, 2, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, cbrt(128.0 / 65.0) * 1.0e-200, 8.0 * DBL_EPSILON);
    ASSERT_EQ(xtract_power_mean(NULL, large, 2, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, cbrt(128.0 / 65.0) * 1.0e200, 8.0 * DBL_EPSILON);
}

UTEST(scalar, power_mean_of_equal_values_is_the_value_at_every_other_order)
{
    static const double orders[] = {-INFINITY, -50.0, -2.5, -1.0, -1.0e-12, 0.0, 1.0e-12, 0.3, 3.0, 7.0, 50.0, INFINITY};
    double data[] = {0.1, 0.1, 0.1};
    double result = 0.0;
    int i;

    for (i = 0; i < 12; i++)
    {
        ASSERT_EQ(xtract_power_mean(NULL, data, 3, &orders[i], &result), XTRACT_SUCCESS);
        ASSERT_EQ(result, 0.1);
    }
}

UTEST(scalar, power_mean_does_not_fall_as_the_order_rises_and_is_between_the_smallest_and_largest_value)
{
    static const double orders[] = {-INFINITY, -40.0, -3.0, -1.0, -0.2, -1.0e-7, 0.0, 1.0e-7, 0.2, 1.0, 2.0, 3.0, 40.0, INFINITY};
    double data[] = {0.4, 3.0, 0.07, 1.5, 22.0};
    double result = 0.0, before = 0.07;
    int i;

    for (i = 0; i < 14; i++)
    {
        ASSERT_EQ(xtract_power_mean(NULL, data, 5, &orders[i], &result), XTRACT_SUCCESS);
        ASSERT_GE(result, before);
        ASSERT_LE(result, 22.0);
        before = result;
    }
    ASSERT_EQ(result, 22.0);
}

UTEST(scalar, power_mean_with_a_value_of_zero_is_zero_at_orders_of_zero_and_below)
{
    static const double orders[] = {-INFINITY, -3.0, -1.0, -1.0e-9, 0.0};
    double data[] = {4.0, 0.0, 9.0};
    double result = -1.0;
    int i;

    for (i = 0; i < 5; i++)
    {
        result = -1.0;
        ASSERT_EQ(xtract_power_mean(NULL, data, 3, &orders[i], &result), XTRACT_SUCCESS);
        ASSERT_EQ(result, 0.0);
    }
}

UTEST(scalar, power_mean_with_a_value_of_zero_counts_it_at_orders_above_zero)
{
    double data[] = {4.0, 0.0, 9.0, 0.0};
    double zeros[] = {0.0, 0.0};
    double order = 0.5, result = 0.0;

    ASSERT_EQ(xtract_power_mean(NULL, data, 4, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.5625, 4.0 * DBL_EPSILON);

    order = 3.0;
    ASSERT_EQ(xtract_power_mean(NULL, data, 4, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, cbrt(793.0 / 4.0), 4.0 * DBL_EPSILON);

    order = INFINITY;
    ASSERT_EQ(xtract_power_mean(NULL, data, 4, &order, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 9.0);

    order = 0.01;
    ASSERT_EQ(xtract_power_mean(NULL, data, 4, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, pow((pow(4.0, 0.01) + pow(9.0, 0.01)) / 4.0, 100.0), 1.0e-12);

    result = -1.0;
    order = 3.0;
    ASSERT_EQ(xtract_power_mean(NULL, zeros, 2, &order, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, power_mean_with_values_of_zero_is_a_double_where_the_root_of_their_share_of_the_count_is_not)
{
    double data[] = {1.0e300, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
    double order = 0x1p-9, result = 0.0;

    ASSERT_EQ(pow(0.125, 512.0), 0.0);
    ASSERT_EQ(xtract_power_mean(NULL, data, 8, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, ldexp(1.0e300, -1536), 4.0 * DBL_EPSILON);

    order = 0x1p-12;
    ASSERT_EQ(xtract_power_mean(NULL, data, 8, &order, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, power_mean_at_a_small_order_of_values_further_apart_than_the_range_of_a_double_is_near_their_geometric_mean)
{
    double data[] = {1.0e-200, 1.0e200, 1.0e200};
    double order = 1.0e-20, result = 0.0;

    ASSERT_EQ(1.0e200 / 1.0e-200, INFINITY);
    ASSERT_EQ(xtract_power_mean(NULL, data, 3, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, cbrt(1.0e200), 1.0e-12);

    order = -1.0e-20;
    ASSERT_EQ(xtract_power_mean(NULL, data, 3, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, cbrt(1.0e200), 1.0e-12);
}

UTEST(scalar, power_mean_of_a_value_further_from_the_geometric_mean_than_the_range_of_a_double_is_the_root_of_the_mean_power)
{
    double above[] = {0x1p-1024, 0x1p-1024, 0x1p-1024, 0x1p512};
    double below[] = {0x1p-1024, 0x1p512, 0x1p512, 0x1p512};
    double order = 0x1p-9, result = 0.0;

    ASSERT_EQ(0x1p512 / 0x1p-640, INFINITY);
    ASSERT_EQ(xtract_power_mean(NULL, above, 4, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, pow((3.0 * 0.25 + 2.0) / 4.0, 512.0), 1.0e-12);

    ASSERT_EQ(0x1p-1024 / 0x1p128, 0.0);
    ASSERT_EQ(xtract_power_mean(NULL, below, 4, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, pow((0.25 + 3.0 * 2.0) / 4.0, 512.0), 1.0e-12);
}

UTEST(scalar, power_mean_with_a_value_below_zero_is_an_argument_error_at_any_order)
{
    static const double orders[] = {-INFINITY, -2.0, 0.0, 1.0, 2.0, 2.5, INFINITY};
    double data[] = {4.0, 9.0, -1.0e-300};
    double with_nan[] = {NAN, -1.0};
    double result = -1.0;
    int i;

    for (i = 0; i < 7; i++)
    {
        result = -1.0;
        ASSERT_EQ(xtract_power_mean(NULL, data, 3, &orders[i], &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
    }

    result = -1.0;
    ASSERT_EQ(xtract_power_mean(NULL, with_nan, 2, &orders[3], &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, power_mean_with_a_nan_is_an_argument_error_at_any_order)
{
    static const double orders[] = {-INFINITY, -2.0, 0.0, 1.0, 2.0, 2.5, INFINITY};
    double data[] = {4.0, NAN, 0.0};
    double result;
    int i;

    for (i = 0; i < 7; i++)
    {
        result = -1.0;
        ASSERT_EQ(xtract_power_mean(NULL, data, 3, &orders[i], &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
    }
}

UTEST(scalar, power_mean_with_an_infinite_value_is_infinite_at_orders_of_zero_and_above_and_leaves_it_out_below)
{
    static const double above[] = {0.0, 0.5, 1.0, 2.0, 2.5, 40.0, INFINITY};
    static const double above_with_zero[] = {0x1p-11, 0.5, 1.0, 2.0, 2.5, 40.0, INFINITY};
    double data[] = {1.0, INFINITY};
    double with_zero[] = {0.0, INFINITY};
    double order = -1.0, result = 0.0;
    int i;

    for (i = 0; i < 7; i++)
    {
        result = 0.0;
        ASSERT_EQ(xtract_power_mean(NULL, data, 2, &above[i], &result), XTRACT_SUCCESS);
        ASSERT_EQ(result, INFINITY);
        result = 0.0;
        ASSERT_EQ(xtract_power_mean(NULL, with_zero, 2, &above_with_zero[i], &result), XTRACT_SUCCESS);
        ASSERT_EQ(result, INFINITY);
    }

    ASSERT_EQ(xtract_power_mean(NULL, data, 2, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 2.0, 2.0 * DBL_EPSILON);

    order = -3.0;
    ASSERT_EQ(xtract_power_mean(NULL, data, 2, &order, &result), XTRACT_SUCCESS);
    CHECK_REL(result, cbrt(2.0), 4.0 * DBL_EPSILON);

    order = -INFINITY;
    ASSERT_EQ(xtract_power_mean(NULL, data, 2, &order, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 1.0);
}

UTEST(scalar, zcr_of_alternating_signal)
{
    /* 3 zero crossings in 4 samples => ZCR = 3/4 = 0.75 */
    double result = 0.0;
    double data[] = {1.0, -1.0, 1.0, -1.0};
    xtract_zcr(NULL, data, 4, NULL, &result);
    CHECK_REL(result, 0.75, EPSILON);
}

UTEST(scalar, zcr_of_constant_signal)
{
    double result = 0.0;
    double data[] = {1.0, 1.0, 1.0, 1.0};
    xtract_zcr(NULL, data, 4, NULL, &result);
    CHECK_NEAR(result, 0.0, EPSILON);
}

UTEST(scalar, zcr_of_single_crossing)
{
    /* 1 zero crossing => ZCR = 1/4 = 0.25 */
    double result = 0.0;
    double data[] = {1.0, 1.0, -1.0, -1.0};
    xtract_zcr(NULL, data, 4, NULL, &result);
    CHECK_REL(result, 0.25, EPSILON);
}

UTEST(scalar, zcr_counts_a_crossing_through_zero_samples)
{
    /* the samples other than 0, 3 5 3 -3 -5 -3 3, change sign twice in 10 */
    double result = 0.0;
    double sine[] = {0.0, 3.0, 5.0, 3.0, 0.0, -3.0, -5.0, -3.0, 0.0, 3.0};
    double step[] = {1.0, 0.0, 0.0, -1.0, 0.0, 1.0};
    ASSERT_EQ(xtract_zcr(NULL, sine, 10, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.2, EPSILON);
    ASSERT_EQ(xtract_zcr(NULL, step, 6, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 2.0 / 6.0, EPSILON);
}

UTEST(scalar, zcr_does_not_count_a_touch_of_zero)
{
    double result = 1.0;
    double above[] = {2.0, 0.0, 1.0, 0.0, 0.0, 2.0};
    double below[] = {-2.0, 0.0, -1.0};
    ASSERT_EQ(xtract_zcr(NULL, above, 6, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_zcr(NULL, below, 3, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, zcr_starts_counting_at_the_first_sample_other_than_0)
{
    double result = 0.0;
    double data[] = {0.0, -1.0, 1.0};
    ASSERT_EQ(xtract_zcr(NULL, data, 3, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0 / 3.0, EPSILON);
}

UTEST(scalar, zcr_counts_crossings_between_tiny_samples)
{
    double result = 0.0;
    double data[] = {1e-200, -1e-200, 1e-200, -1e-200};
    ASSERT_EQ(xtract_zcr(NULL, data, 4, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.75, EPSILON);
}

UTEST(scalar, zcr_of_silence_is_0)
{
    double result = 1.0;
    double data[] = {0.0, -0.0, 0.0};
    ASSERT_EQ(xtract_zcr(NULL, data, 3, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, sum_of_1_to_5)
{
    double result = 0.0;
    double data[] = {1.0, 2.0, 3.0, 4.0, 5.0};
    xtract_sum(NULL, data, 5, NULL, &result);
    CHECK_REL(result, 15.0, EPSILON);
}

UTEST(scalar, sum_of_all_zero)
{
    double result = 0.0;
    double data[] = {0.0, 0.0, 0.0};
    xtract_sum(NULL, data, 3, NULL, &result);
    CHECK_NEAR(result, 0.0, EPSILON);
}

UTEST(scalar, nonzero_count_of_mixed)
{
    double result = 0.0;
    double data[] = {0.0, 1.0, 0.0, 2.0, 3.0};
    xtract_nonzero_count(NULL, data, 5, NULL, &result);
    CHECK_REL(result, 3.0, EPSILON);
}

UTEST(scalar, nonzero_count_of_all_zero)
{
    double result = 0.0;
    double data[] = {0.0, 0.0, 0.0};
    xtract_nonzero_count(NULL, data, 3, NULL, &result);
    CHECK_NEAR(result, 0.0, EPSILON);
}

UTEST(scalar, highest_value_positive)
{
    double result = 0.0;
    double data[] = {3.0, 1.0, 4.0, 1.0, 5.0};
    xtract_highest_value(NULL, data, 5, NULL, &result);
    CHECK_REL(result, 5.0, EPSILON);
}

UTEST(scalar, highest_value_rejects_empty_input)
{
    double result = 1.0;
    double data[1] = {7.0};

    ASSERT_EQ(xtract_highest_value(NULL, data, 0, NULL, &result), XTRACT_ARGUMENT_ERROR);
    CHECK_REL(result, 0.0, EPSILON);
    ASSERT_EQ(xtract_highest_value(NULL, data, 1, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 7.0, EPSILON);
}

UTEST(scalar, highest_value_all_negative)
{
    double result = 0.0;
    double data[] = {-5.0, -2.0, -8.0};
    xtract_highest_value(NULL, data, 3, NULL, &result);
    CHECK_REL(result, -2.0, EPSILON);
}

UTEST(scalar, lowest_value_with_threshold)
{
    double result = 0.0;
    double data[] = {3.0, 1.0, 4.0, 1.0, 5.0};
    double threshold = 0.0;
    xtract_lowest_value(NULL, data, 5, &threshold, &result);
    CHECK_REL(result, 1.0, EPSILON);
}

UTEST(scalar, lowest_value_skips_zeros)
{
    /* lowest_value skips values <= threshold, so with threshold=0 it skips
     * the zeros and finds 3 */
    double result = 0.0;
    double data[] = {0.0, 0.0, 5.0, 3.0};
    double threshold = 0.0;
    xtract_lowest_value(NULL, data, 4, &threshold, &result);
    CHECK_REL(result, 3.0, EPSILON);
}

UTEST(scalar, lowest_value_can_be_the_largest_double_or_infinity)
{
    double result = 0.0;
    double threshold = 0.0;
    double largest[] = {DBL_MAX};
    double infinite[] = {INFINITY, -5.0};
    ASSERT_EQ(xtract_lowest_value(NULL, largest, 1, &threshold, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, DBL_MAX);
    ASSERT_EQ(xtract_lowest_value(NULL, infinite, 2, &threshold, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, INFINITY);
}

UTEST(scalar, highest_value_leaves_out_a_nan_wherever_it_stands)
{
    double result = 0.0;
    double last[] = {1.0, 2.0, NAN};
    double first[] = {NAN, 1.0, 2.0};
    double middle[] = {1.0, NAN, 2.0};
    ASSERT_EQ(xtract_highest_value(NULL, last, 3, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 2.0);
    ASSERT_EQ(xtract_highest_value(NULL, first, 3, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 2.0);
    ASSERT_EQ(xtract_highest_value(NULL, middle, 3, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 2.0);
}

UTEST(scalar, highest_value_of_only_nans_gives_no_result)
{
    double result = 1.0;
    double data[] = {NAN, NAN};
    ASSERT_EQ(xtract_highest_value(NULL, data, 2, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, lowest_value_ignores_nan)
{
    double result = 0.0;
    double threshold = 0.0;
    double data[] = {NAN, 2.0, NAN, 1.5};
    ASSERT_EQ(xtract_lowest_value(NULL, data, 4, &threshold, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 1.5);
}

UTEST(scalar, lowest_value_skips_a_value_at_the_threshold_after_the_first_above_it)
{
    double result = 0.0;
    double threshold = 0.0;
    double data[] = {5.0, 0.0, 3.0};
    ASSERT_EQ(xtract_lowest_value(NULL, data, 3, &threshold, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 3.0);
}

UTEST(scalar, lowest_value_is_the_first_of_equal_lowest_values)
{
    double result = 1.0;
    double threshold = -1.0;
    double data[] = {0.0, -0.0};
    ASSERT_EQ(xtract_lowest_value(NULL, data, 2, &threshold, &result), XTRACT_SUCCESS);
    ASSERT_FALSE(signbit(result));
}

UTEST(scalar, lowest_value_no_qualifying_values)
{
    /* By library convention *result is 0 when XTRACT_NO_RESULT is returned. */
    double result = 0.0;
    double data[] = {1.0, 2.0, 3.0};
    double threshold = 10.0;
    result = 999.0;
    ASSERT_EQ(xtract_lowest_value(NULL, data, 3, &threshold, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, lowest_value_has_no_result_when_the_highest_value_is_at_the_threshold)
{
    double result = 1.0;
    double data[] = {3.0, -1.5, 9.5, 0.0};
    double threshold = 9.5;

    ASSERT_EQ(xtract_lowest_value(NULL, data, 4, &threshold, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, midicent_a4)
{
    /* midicent = 100 * (69 + 12 * log2(440/440)) = 6900 */
    double result = 0.0;
    double freq = 440.0;
    xtract_midicent(NULL, NULL, 0, &freq, &result);
    CHECK_REL(result, 6900.0, 1e-3);
}

UTEST(scalar, midicent_a3)
{
    /* midicent = 100 * (69 + 12 * log2(220/440)) = 100 * (69 - 12) = 5700 */
    double result = 0.0;
    double freq = 220.0;
    xtract_midicent(NULL, NULL, 0, &freq, &result);
    CHECK_REL(result, 5700.0, 1e-3);
}

UTEST(scalar, midicent_c4)
{
    double result = 0.0;
    double freq = 261.6255653;
    xtract_midicent(NULL, NULL, 0, &freq, &result);
    CHECK_NEAR(result, 6000.0, 1.0); /* 1 midicent absolute */
}

UTEST(scalar, midicent_rounds_to_the_nearest_cent_either_side_of_a_half_cent)
{
    /* 6900 + 1200 log2(f / 440) to 40 digits: 12000.50005000028 and
     * 1000.499949995927 */
    double result = 0.0;
    double freq = 8374.43661432;
    ASSERT_EQ(xtract_midicent(NULL, NULL, 0, &freq, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 12001.0);
    freq = 14.5718250271;
    ASSERT_EQ(xtract_midicent(NULL, NULL, 0, &freq, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 1000.0);
}

UTEST(scalar, midicent_of_a_pitch_just_below_0_cents_is_positive_zero)
{
    /* 0.42 cents below 8.1757989156 Hz, MIDI note 0 */
    double result = 1.0;
    double freq = 8.1738107;
    ASSERT_EQ(xtract_midicent(NULL, NULL, 0, &freq, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    ASSERT_FALSE(signbit(result));
}

UTEST(scalar, midicent_of_12799_cents_is_the_highest_pitch)
{
    double result = 0.0;
    double freq = 13282.076078374897;
    ASSERT_EQ(xtract_midicent(NULL, NULL, 0, &freq, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 12799.0);
}

UTEST(scalar, midicent_of_a_pitch_that_rounds_to_12800_cents_has_no_result)
{
    /* 12799.51 cents */
    double result = 999.0;
    double freq = 13286.0;
    ASSERT_EQ(xtract_midicent(NULL, NULL, 0, &freq, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, midicent_zero_frequency_has_no_result)
{
    double result = 999.0;
    double freq = 0.0;
    ASSERT_EQ(xtract_midicent(NULL, NULL, 0, &freq, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, midicent_negative_or_nan_frequency_is_an_argument_error)
{
    double result = 999.0;
    double freq = -440.0;
    ASSERT_EQ(xtract_midicent(NULL, NULL, 0, &freq, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = 999.0;
    freq = NAN;
    ASSERT_EQ(xtract_midicent(NULL, NULL, 0, &freq, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, midicent_pitch_outside_0_to_12799_has_no_result)
{
    double result = 999.0;
    double freq = 1.0e9;
    ASSERT_EQ(xtract_midicent(NULL, NULL, 0, &freq, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = 999.0;
    freq = 1.0e-6;
    ASSERT_EQ(xtract_midicent(NULL, NULL, 0, &freq, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

/* ===== Spectral Features (using synthetic spectral data) =====
 *
 * For spectral features, the input format is:
 *   data[0..N/2-1] = amplitudes
 *   data[N/2..N-1] = corresponding frequencies
 * So N is the total array size (2 * number of bins).
 */

UTEST(scalar, spectral_centroid_single_bin)
{
    /* 2 bins: only the second has energy */
    double result = 0.0;
    double data[] = {0.0, 1.0,       /* amplitudes */
                     500.0, 1000.0}; /* frequencies */
    xtract_spectral_centroid(NULL, data, 4, NULL, &result);
    /* centroid = (0*500 + 1*1000) / (0 + 1) = 1000 */
    CHECK_REL(result, 1000.0, EPSILON);
}

UTEST(scalar, spectral_centroid_equal_energy)
{
    double result = 0.0;
    double data[] = {1.0, 1.0,      /* amplitudes */
                     200.0, 800.0}; /* frequencies */
    xtract_spectral_centroid(NULL, data, 4, NULL, &result);
    /* centroid = (1*200 + 1*800) / (1 + 1) = 500 */
    CHECK_REL(result, 500.0, EPSILON);
}

UTEST(scalar, spectral_centroid_weighted)
{
    double result = 0.0;
    double data[] = {3.0, 1.0,      /* amplitudes */
                     100.0, 500.0}; /* frequencies */
    xtract_spectral_centroid(NULL, data, 4, NULL, &result);
    /* centroid = (3*100 + 1*500) / (3 + 1) = 800/4 = 200 */
    CHECK_REL(result, 200.0, EPSILON);
}

UTEST(scalar, spectral_variance_2_bin)
{
    /* Amplitudes [1, 3] at frequencies [100, 300]
     * spectral centroid (amplitude-weighted freq mean) = (1*100 + 3*300)/(1+3) = 1000/4 = 250
     * spectral_variance = (1*(100-250)^2 + 3*(300-250)^2) / (1+3)
     *                   = (1*22500 + 3*2500) / 4
     *                   = (22500 + 7500) / 4 = 7500 */
    double result = 0.0;
    double data[] = {1.0, 3.0,      /* amplitudes */
                     100.0, 300.0}; /* frequencies */
    xtract_spectral_variance(NULL, data, 4, NULL, &result);
    CHECK_REL(result, 7500.0, EPSILON);
}

UTEST(scalar, crest_of_ones)
{
    /* crest = max / mean = 1 / 1 = 1.0 */
    double result = 0.0;
    double data[] = {1.0, 1.0, 1.0, 1.0};
    double argv[] = {1.0, 1.0}; /* max, mean */
    xtract_crest(NULL, data, 4, argv, &result);
    CHECK_REL(result, 1.0, EPSILON);
}

UTEST(scalar, crest_of_impulse)
{
    double result = 0.0;
    double data[] = {0.0, 0.0, 0.0, 4.0};
    double argv[] = {4.0, 1.0};
    xtract_crest(NULL, data, 4, argv, &result);
    CHECK_REL(result, 4.0, EPSILON);
}

UTEST(scalar, crest_refuses_a_maximum_or_a_mean_below_0_or_a_nan)
{
    const double pairs[][2] = {{-1.0, 1.0}, {1.0, -1.0}, {-DBL_MIN, 0.0}, {0.0, -DBL_MIN}, {NAN, 1.0}, {1.0, NAN}};
    double result;
    int i;

    for (i = 0; i < 6; i++)
    {
        result = -1.0;
        ASSERT_EQ(xtract_crest(NULL, NULL, 0, pairs[i], &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
    }
}

UTEST(scalar, crest_of_a_maximum_below_the_mean_is_1)
{
    const double pairs[][2] = {{nextafter(2.75, 0.0), 2.75}, {0.0, 1.0}, {1.0, INFINITY}};
    double result;
    int i;

    for (i = 0; i < 3; i++)
    {
        result = -1.0;
        ASSERT_EQ(xtract_crest(NULL, NULL, 0, pairs[i], &result), XTRACT_SUCCESS);
        ASSERT_EQ(result, 1.0);
    }
}

UTEST(scalar, crest_of_an_infinite_maximum_and_mean_is_1)
{
    const double argv[] = {INFINITY, INFINITY};
    double result = -1.0;

    ASSERT_EQ(xtract_crest(NULL, NULL, 0, argv, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 1.0);
}

UTEST(scalar, flatness_of_a_flat_spectrum_never_exceeds_one)
{
    double data[64];
    double result = 0.0;
    double decibels = 0.0;
    int i;

    for (i = 0; i < 64; i++)
        data[i] = 0.1 + (i % 2) * 1e-14;
    ASSERT_EQ(xtract_flatness(NULL, data, 64, NULL, &result), XTRACT_SUCCESS);
    ASSERT_TRUE(result <= 1.0);
    ASSERT_EQ(xtract_flatness_db(NULL, NULL, 0, &result, &decibels), XTRACT_SUCCESS);
}

UTEST(scalar, flatness_of_a_constant_spectrum_at_any_level_is_at_most_1)
{
    /* The geometric mean of a constant spectrum rounds above the arithmetic
     * mean at some levels and below it at others */
    double data[64];
    double result;
    int level, n;

    for (level = 1; level <= 1000; level++)
    {
        for (n = 0; n < 64; n++)
            data[n] = 0.001 * level;
        ASSERT_EQ(xtract_flatness(NULL, data, 64, NULL, &result), XTRACT_SUCCESS);
        ASSERT_LE(result, 1.0);
        ASSERT_GT(result, 1.0 - 1e-12);
    }
}

UTEST(scalar, flatness_of_constant_spectrum)
{
    /* geometric mean = arithmetic mean for constant data => flatness = 1.0 */
    double result = 0.0;
    double data[] = {5.0, 5.0, 5.0, 5.0};
    xtract_flatness(NULL, data, 4, NULL, &result);
    CHECK_REL(result, 1.0, 1e-6);
}

UTEST(scalar, flatness_of_coefficients_whose_sum_is_above_the_largest_double)
{
    /* The geometric mean of DBL_MAX and a quarter of it is half of it, and
     * their arithmetic mean is five eighths of it. The logarithms are near
     * 709, and their rounding is that much larger in the flatness */
    double result = -1.0;
    double equal[] = {1.0e308, 1.0e308, 1.0e308};
    double unequal[] = {DBL_MAX, 0.25 * DBL_MAX};
    double largest[] = {DBL_MAX, DBL_MAX, DBL_MAX};

    ASSERT_EQ(xtract_flatness(NULL, equal, 3, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, 1000.0 * DBL_EPSILON);
    ASSERT_TRUE(result <= 1.0);

    ASSERT_EQ(xtract_flatness(NULL, largest, 3, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, 1000.0 * DBL_EPSILON);

    ASSERT_EQ(xtract_flatness(NULL, unequal, 2, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.8, 1000.0 * DBL_EPSILON);
}

UTEST(scalar, flatness_of_impulsive_spectrum)
{
    /* One large value among small ones => low flatness */
    double result = 0.0;
    double data[] = {0.01, 0.01, 0.01, 100.0};
    xtract_flatness(NULL, data, 4, NULL, &result);
    ASSERT_LT(result, 1.0);
    ASSERT_GT(result, 0.0);
}

UTEST(scalar, spectral_slope_flat)
{
    /* All amplitudes equal => slope = 0 */
    double result = 0.0;
    double data[] = {5.0, 5.0, 5.0, 5.0,          /* amplitudes */
                     100.0, 200.0, 300.0, 400.0}; /* frequencies */
    xtract_spectral_slope(NULL, data, 8, NULL, &result);
    CHECK_NEAR(result, 0.0, 1e-9);
}

UTEST(scalar, spectral_slope_increasing)
{
    double result = 0.0;
    double data[] = {1.0, 2.0, 3.0, 4.0,          /* amplitudes */
                     100.0, 200.0, 300.0, 400.0}; /* frequencies */
    xtract_spectral_slope(NULL, data, 8, NULL, &result);
    ASSERT_GT(result, 0.0);
}

/* ===== Edge Cases and Known Bugs ===== */

UTEST(scalar, rolloff_is_the_frequency_of_the_bin_where_the_running_sum_reaches_the_percentile)
{
    /* Coefficient n is bin n at n * freq_res. The whole sum is in the third
     * coefficient, so the running sum reaches 95% of it at bin 2. */
    double result = -1.0;
    double data[] = {0.0, 0.0, 100.0, 0.0};
    double freq_res = 100.0;
    double argv[] = {freq_res, 95.0};

    ASSERT_EQ(xtract_rolloff(NULL, data, 4, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 2.0 * freq_res, EPSILON);
}

UTEST(scalar, rolloff_is_0_hz_when_the_first_coefficient_reaches_the_percentile)
{
    double result = -1.0;
    double data[] = {100.0, 0.0, 0.0, 0.0};
    double argv[] = {100.0, 95.0};

    ASSERT_EQ(xtract_rolloff(NULL, data, 4, argv, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, rolloff_uniform_50)
{
    /* 4 equal bins, total = 4, pivot = 2: the running sum is 1 after bin 0
     * and reaches 2 at bin 1, so the result is 1 * freq_res */
    double result = 0.0;
    double data[] = {1.0, 1.0, 1.0, 1.0};
    double freq_res = 100.0;
    double argv[] = {freq_res, 50.0};
    int rv = xtract_rolloff(NULL, data, 4, argv, &result);
    ASSERT_EQ(rv, XTRACT_SUCCESS);
    CHECK_REL(result, 100.0, EPSILON);
}

UTEST(scalar, rolloff_of_the_whole_sum_is_the_last_bin_that_adds_to_it)
{
    /* 0.3 + 0.2 + 0.1 and 0.1 + 0.2 + 0.3 differ in the last place, and 100
     * percent of the sum is still reached at the third coefficient */
    double result = -1.0;
    double data[] = {0.3, 0.2, 0.1, 0.0};
    double argv[] = {100.0, 100.0};

    ASSERT_EQ(xtract_rolloff(NULL, data, 4, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 200.0, EPSILON);
}

UTEST(scalar, rolloff_and_flatness_refuse_a_coefficient_below_0_or_a_nan_in_any_element)
{
    const double outside[2] = {-0x1p-1074, NAN};
    const double argv[2] = {100.0, 50.0};
    int i, at;

    for (at = 0; at < 3; at++)
    {
        double data[3] = {3.0, 1.0, 1.0};
        double result = -1.0;

        data[at] = -0.0;
        ASSERT_EQ(xtract_rolloff(NULL, data, 3, argv, &result), XTRACT_SUCCESS);
        ASSERT_EQ(xtract_flatness(NULL, data, 3, NULL, &result), XTRACT_SUCCESS);
        ASSERT_EQ(result, 0.0);
        for (i = 0; i < 2; i++)
        {
            data[at] = outside[i];
            result = -1.0;
            ASSERT_EQ(xtract_rolloff(NULL, data, 3, argv, &result), XTRACT_ARGUMENT_ERROR);
            ASSERT_EQ(result, 0.0);
            result = -1.0;
            ASSERT_EQ(xtract_flatness(NULL, data, 3, NULL, &result), XTRACT_ARGUMENT_ERROR);
            ASSERT_EQ(result, 0.0);
        }
    }
}

UTEST(scalar, flatness_refuses_a_coefficient_below_0_beside_coefficients_of_0)
{
    double data[3] = {0.0, -1.0, 0.0};
    double result = -1.0;

    ASSERT_EQ(xtract_flatness(NULL, data, 3, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_slope_and_noisiness_refuse_a_coefficient_below_0_or_a_nan_in_any_element)
{
    const double outside[2] = {-0x1p-1074, NAN};
    const double argv[3] = {100.0, 0.1, 0.0};
    int i, at;

    for (at = 0; at < 4; at++)
    {
        double data[8] = {4.0, 3.0, 2.0, 1.0, 100.0, 200.0, 300.0, 400.0};
        double result = -1.0;

        data[at] = -0.0;
        ASSERT_NE(xtract_spectral_slope(NULL, data, 8, NULL, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_NE(xtract_noisiness(NULL, data, 8, argv, &result), XTRACT_ARGUMENT_ERROR);
        for (i = 0; i < 2; i++)
        {
            data[at] = outside[i];
            result = -1.0;
            ASSERT_EQ(xtract_spectral_slope(NULL, data, 8, NULL, &result), XTRACT_ARGUMENT_ERROR);
            ASSERT_EQ(result, 0.0);
            result = -1.0;
            ASSERT_EQ(xtract_noisiness(NULL, data, 8, argv, &result), XTRACT_ARGUMENT_ERROR);
            ASSERT_EQ(result, 0.0);
        }
    }
}

UTEST(scalar, spectral_slope_and_noisiness_refuse_a_coefficient_below_0_where_they_would_have_no_result)
{
    double data[6] = {0.0, 0.0, -1.0, 100.0, 200.0, 300.0};
    const double argv[3] = {0.0, 0.1, 0.0};
    double result = -1.0;

    ASSERT_EQ(xtract_spectral_slope(NULL, data, 6, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_noisiness(NULL, data, 6, argv, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    data[2] = 0.0;
    ASSERT_EQ(xtract_spectral_slope(NULL, data, 6, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(xtract_noisiness(NULL, data, 6, argv, &result), XTRACT_NO_RESULT);
}

UTEST(scalar, spectral_slope_refuses_a_coefficient_below_0_in_an_empty_element)
{
    double data[6] = {2.0, -1.0, 1.0, 100.0, XTRACT_EMPTY_FREQUENCY, 300.0};
    double result = -1.0;

    ASSERT_EQ(xtract_spectral_slope(NULL, data, 6, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, rolloff_with_a_bin_spacing_of_0_is_0_hz)
{
    const double data[3] = {1.0, 2.0, 3.0};
    const double argv[2] = {0.0, 50.0};
    double result = -1.0;

    ASSERT_EQ(xtract_rolloff(NULL, data, 3, argv, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(mean_in_two_parts, equal_elements_give_themselves_and_a_second_part_of_zero)
{
    const double series[] = {0.1, 0.1, 0.1};
    double mean = -1.0, rest = -1.0;

    xtract_mean_in_two_parts(series, 3, &mean, &rest);
    ASSERT_EQ(mean, 0.1);
    ASSERT_EQ(rest, 0.0);
}

UTEST(mean_in_two_parts, one_element_is_its_own_mean)
{
    const double series[] = {0.3};
    double mean = -1.0, rest = -1.0;

    xtract_mean_in_two_parts(series, 1, &mean, &rest);
    ASSERT_EQ(mean, 0.3);
    ASSERT_EQ(rest, 0.0);
}

/* The mean is 2^50 + 22 / 7. A double holds quarters there, so the first part
 * is 2^50 + 3.25 and the second is the 0.75 / 7 that it is above the mean */
UTEST(mean_in_two_parts, the_parts_add_up_to_a_mean_that_no_double_holds)
{
    const double series[] = {0x1p50 + 3.0, 0x1p50 + 1.0, 0x1p50 + 4.0, 0x1p50 + 1.0, 0x1p50 + 5.0, 0x1p50 + 2.0, 0x1p50 + 6.0};
    double mean = -1.0, rest = -1.0;

    xtract_mean_in_two_parts(series, 7, &mean, &rest);
    ASSERT_EQ(mean, 0x1p50 + 3.25);
    ASSERT_EQ(rest, -0.75 / 7.0);
}

/* The mean is 2^58 + 1.5, whose nearest double is 2^58 */
UTEST(mean_in_two_parts, the_first_part_is_near_the_mean_when_the_first_element_is_far_from_the_rest)
{
    const double series[] = {0x1p60, 1.0, 2.0, 3.0};
    double mean = -1.0, rest = -1.0;

    xtract_mean_in_two_parts(series, 4, &mean, &rest);
    ASSERT_EQ(mean, 0x1p58);
}

/* The three offsets from the first element add up to 3 * 2^1023, which is
 * more than a double holds */
UTEST(mean_in_two_parts, offsets_whose_sum_overflows_still_give_the_mean)
{
    const double series[] = {-0x1p1023, 0.0, 0.0, 0.0};
    double mean = -1.0, rest = -1.0;

    xtract_mean_in_two_parts(series, 4, &mean, &rest);
    ASSERT_EQ(mean, -0x1p1021);
    ASSERT_EQ(rest, 0.0);
}

/* The mean is -2^1023 / 3, which no double holds: the first part is the
 * double below it, and the second is the third of 2^970 that it is below by */
UTEST(mean_in_two_parts, offsets_whose_sum_overflows_still_give_a_second_part)
{
    const double series[] = {-0x1p1023, 0.0, 0.0};
    double mean = -1.0, rest = -1.0;

    xtract_mean_in_two_parts(series, 3, &mean, &rest);
    ASSERT_EQ(mean, -0x1.5555555555556p1021);
    ASSERT_EQ(rest, 0x1.5555555555555p968);
}

/* The mean is a third of 2^-1000. The first part is 0, and the second keeps
 * every bit of the mean */
UTEST(mean_in_two_parts, an_element_far_smaller_than_the_rest_keeps_its_bits_when_the_offsets_overflow)
{
    const double series[] = {-0x1p1023, 0x1p1023, 0x1p-1000};
    double mean = -1.0, rest = -1.0;

    xtract_mean_in_two_parts(series, 3, &mean, &rest);
    ASSERT_EQ(mean, 0.0);
    ASSERT_EQ(rest, 0x1.5555555555555p-1002);
}

/* Fifteen offsets of twice DBL_MAX: the mean is DBL_MAX less an eighth of
 * it */
UTEST(mean_in_two_parts, elements_at_both_ends_of_the_range_give_their_mean)
{
    double series[16];
    double mean = -1.0, rest = -1.0;
    int n;

    series[0] = -DBL_MAX;
    for (n = 1; n < 16; n++)
        series[n] = DBL_MAX;
    xtract_mean_in_two_parts(series, 16, &mean, &rest);
    CHECK_REL(mean + rest, 0.875 * DBL_MAX, 2.0 * DBL_EPSILON);
}

/* The offsets from the first element add up to -1.5 * 2^1023. The mean is
 * -2^1021, and the first three differences from it add up to 2.25 * 2^1023,
 * which is more than a double holds */
UTEST(mean_in_two_parts, differences_whose_sum_overflows_still_give_the_mean)
{
    const double series[] = {0.0, 0x1p1023, 0x1p1022, -0x1p1023, -0x1p1023, -0x1p1023};
    double mean = -1.0, rest = -1.0;

    xtract_mean_in_two_parts(series, 6, &mean, &rest);
    ASSERT_EQ(mean, -0x1p1021);
    ASSERT_EQ(rest, 0.0);
}

UTEST(scalar, mean_return_value)
{
    double result = 0.0;
    double data[] = {1.0, 2.0, 3.0};
    int rv = xtract_mean(NULL, data, 3, NULL, &result);
    ASSERT_EQ(rv, XTRACT_SUCCESS);
}

/* ===== More Scalar Features ===== */

UTEST(scalar, irregularity_k_is_the_base_10_logarithm_of_the_smoothness)
{
    double smoothness = 100.0;
    double result = -1.0;

    ASSERT_EQ(xtract_irregularity_k(NULL, NULL, 0, &smoothness, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 2.0, EPSILON);

    smoothness = 0.01;
    ASSERT_EQ(xtract_irregularity_k(NULL, NULL, 0, &smoothness, &result), XTRACT_SUCCESS);
    CHECK_REL(result, -2.0, EPSILON);

    smoothness = 1.0;
    ASSERT_EQ(xtract_irregularity_k(NULL, NULL, 0, &smoothness, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

/* The smoothness of partials with the amplitudes given, at frequencies 100
 * Hz apart */
static int smoothness_of(const double *amplitudes, const int count, const void *argv, double *result)
{
    double data[16];
    int n;

    for (n = 0; n < count; n++)
    {
        data[n] = amplitudes[n];
        data[count + n] = 100.0 * (n + 1);
    }

    return xtract_smoothness(NULL, data, 2 * count, argv, result);
}

UTEST(scalar, irregularity_k_of_partials_whose_even_ones_are_20_db_lower)
{
    /* Each of the three interior levels is 40 / 3 dB from the mean of
     * itself and its two neighbours, so the smoothness is 40 dB. */
    const double partials[5] = {1.0, 0.1, 1.0, 0.1, 1.0};
    double smoothness = -1.0;
    double result = -1.0;

    ASSERT_EQ(smoothness_of(partials, 5, NULL, &smoothness), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_irregularity_k(NULL, NULL, 0, &smoothness, &result), XTRACT_SUCCESS);
    CHECK_REL(result, log10(40.0), 1e-12);
}

UTEST(scalar, irregularity_k_reads_neither_its_data_nor_its_N)
{
    const double data[3] = {1.0, 2.0, 3.0};
    double smoothness = 1000.0;
    double from_null = -1.0;
    double from_data = -1.0;

    ASSERT_EQ(xtract_irregularity_k(NULL, NULL, 0, &smoothness, &from_null), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_irregularity_k(NULL, data, 3, &smoothness, &from_data), XTRACT_SUCCESS);
    CHECK_REL(from_null, 3.0, EPSILON);
    ASSERT_EQ(from_data, from_null);
}

UTEST(scalar, irregularity_k_of_a_smoothness_of_zero_gives_no_result)
{
    double smoothness = 0.0;
    double result = -1.0;

    ASSERT_EQ(xtract_irregularity_k(NULL, NULL, 0, &smoothness, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);

    smoothness = DBL_MIN;
    ASSERT_EQ(xtract_irregularity_k(NULL, NULL, 0, &smoothness, &result), XTRACT_SUCCESS);
    CHECK_REL(result, log10(DBL_MIN), 1e-12);
}

UTEST(scalar, irregularity_k_rejects_a_smoothness_that_is_negative_or_not_finite)
{
    const double rejected[4] = {-DBL_MIN, -1.0, NAN, INFINITY};
    double smoothness = DBL_MAX;
    double result = -1.0;
    int i;

    for (i = 0; i < 4; i++)
    {
        result = -1.0;
        ASSERT_EQ(xtract_irregularity_k(NULL, NULL, 0, &rejected[i], &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
    }

    ASSERT_EQ(xtract_irregularity_k(NULL, NULL, 0, &smoothness, &result), XTRACT_SUCCESS);
    CHECK_REL(result, log10(DBL_MAX), 1e-12);
}

UTEST(scalar, irregularity_j_of_equal_partials_is_one_over_their_number)
{
    /* The one difference that is not 0 is from the last partial to the 0
     * after it: 25 / (4 * 25) */
    double result = -1.0;
    double data[] = {5.0, 5.0, 5.0, 5.0,
                     100.0, 200.0, 300.0, 400.0};

    ASSERT_EQ(xtract_irregularity_j(NULL, data, 8, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.25, EPSILON);
}

UTEST(scalar, irregularity_j_known_value)
{
    /* ((3 - 1)^2 + (1 - 0)^2) / (3^2 + 1^2) = 5 / 10 */
    double result = -1.0;
    double data[] = {3.0, 1.0,
                     100.0, 200.0};

    ASSERT_EQ(xtract_irregularity_j(NULL, data, 4, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.5, EPSILON);
}

UTEST(scalar, irregularity_j_of_one_partial_is_one)
{
    double result = -1.0;
    double data[] = {0.7, 100.0};

    ASSERT_EQ(xtract_irregularity_j(NULL, data, 2, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, EPSILON);
}

UTEST(scalar, irregularity_j_counts_the_fall_from_the_last_partial)
{
    /* Up to the partial and down from it: (1 + 1) / 1 */
    double result = -1.0;
    double data[] = {0.0, 1.0,
                     100.0, 200.0};

    ASSERT_EQ(xtract_irregularity_j(NULL, data, 4, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 2.0, EPSILON);
}

UTEST(scalar, irregularity_j_does_not_depend_on_the_level)
{
    const double data[8] = {1.0, 0.25, 0.5, 0.125, 100.0, 200.0, 300.0, 400.0};
    const double louder[8] = {10.0, 2.5, 5.0, 1.25, 100.0, 200.0, 300.0, 400.0};
    double result = -1.0;
    double result_louder = -1.0;

    /* (0.5625 + 0.0625 + 0.140625 + 0.015625) / 1.328125 */
    ASSERT_EQ(xtract_irregularity_j(NULL, data, 8, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_irregularity_j(NULL, louder, 8, NULL, &result_louder), XTRACT_SUCCESS);
    CHECK_REL(result, 0.78125 / 1.328125, EPSILON);
    CHECK_REL(result_louder, result, 1e-12);
}

UTEST(scalar, irregularity_j_passes_over_empty_elements_wherever_they_stand)
{
    /* The partials of the known value above among empty elements, of which
     * one has an amplitude left in it: ((3 - 1)^2 + 1^2) / (3^2 + 1^2) */
    const double empty = XTRACT_EMPTY_FREQUENCY;
    double result = -1.0;
    double data[] = {0.0, 3.0, 7.0, 0.0, 1.0, 0.0,
                     empty, 100.0, -0.5, empty, 200.0, empty};

    ASSERT_EQ(xtract_irregularity_j(NULL, data, 12, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.5, EPSILON);
}

UTEST(scalar, irregularity_j_of_only_empty_elements_gives_no_result)
{
    const double empty = XTRACT_EMPTY_FREQUENCY;
    double result = -1.0;
    double data[] = {0.0, 2.0, empty, empty};

    ASSERT_EQ(xtract_irregularity_j(NULL, data, 4, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

typedef int (*harmonic_feature)(xtract_context *, const double *, const ptrdiff_t, const void *, double *);

static const harmonic_feature harmonic_features[7] = {xtract_irregularity_j, xtract_tristimulus_1, xtract_tristimulus_2,
                                                      xtract_tristimulus_3, xtract_smoothness, xtract_spectral_inharmonicity,
                                                      xtract_odd_even_ratio};

UTEST(scalar, features_of_peaks_and_harmonics_refuse_a_coefficient_below_0_or_a_nan_in_any_element)
{
    const double outside[2] = {-0x1p-1074, NAN};
    double fundamental = 100.0;
    int feature, i, at;

    for (feature = 0; feature < 7; feature++)
        for (at = 0; at < 4; at++)
        {
            double data[8] = {4.0, 3.0, 2.0, 1.0, 100.0, 200.0, XTRACT_EMPTY_FREQUENCY, 400.0};
            double result = 1.0;

            data[at] = -0.0;
            ASSERT_NE(harmonic_features[feature](NULL, data, 8, &fundamental, &result), XTRACT_ARGUMENT_ERROR);
            for (i = 0; i < 2; i++)
            {
                result = 1.0;
                data[at] = outside[i];
                ASSERT_EQ(harmonic_features[feature](NULL, data, 8, &fundamental, &result), XTRACT_ARGUMENT_ERROR);
                ASSERT_EQ(result, 0.0);
            }
        }
}

UTEST(scalar, features_of_peaks_and_harmonics_refuse_a_coefficient_below_0_where_they_would_have_no_result)
{
    double silent[8] = {0.0, 0.0, 0.0, -1.0, 100.0, 200.0, 300.0, XTRACT_EMPTY_FREQUENCY};
    double fundamental = 0.0;
    double result = 1.0;
    int feature;

    for (feature = 0; feature < 7; feature++)
    {
        result = 1.0;
        ASSERT_EQ(harmonic_features[feature](NULL, silent, 8, &fundamental, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
        silent[3] = 0.0;
        ASSERT_EQ(harmonic_features[feature](NULL, silent, 8, &fundamental, &result), XTRACT_NO_RESULT);
        silent[3] = -1.0;
    }
}

UTEST(scalar, irregularity_j_rejects_an_odd_or_short_input)
{
    double data[] = {3.0, 1.0, 100.0, 200.0};
    int lengths[] = {3, 1, 0, -2};
    double result;
    size_t i;

    for (i = 0; i < sizeof lengths / sizeof lengths[0]; i++)
    {
        result = -1.0;
        ASSERT_EQ(xtract_irregularity_j(NULL, data, lengths[i], NULL, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
    }
}

UTEST(scalar, flatness_db_0db)
{
    /* 10 * log10(1.0) = 0 */
    double result = 0.0;
    double flatness = 1.0;
    ASSERT_EQ(xtract_flatness_db(NULL, NULL, 0, &flatness, &result), XTRACT_SUCCESS);
    CHECK_NEAR(result, 0.0, EPSILON);
}

UTEST(scalar, flatness_db_neg10db)
{
    /* 10 * log10(0.1) = -10 */
    double result = 0.0;
    double flatness = 0.1;
    xtract_flatness_db(NULL, NULL, 0, &flatness, &result);
    CHECK_REL(result, -10.0, 1e-6);
}

UTEST(scalar, tonality_noise_like)
{
    /* tonality = min(0 / -60, 1) = 0 */
    double result = -1.0;
    double sfmdb = 0.0;

    ASSERT_EQ(xtract_tonality(NULL, NULL, 0, &sfmdb, &result), XTRACT_SUCCESS);
    CHECK_NEAR(result, 0.0, EPSILON);
}

UTEST(scalar, tonality_tonal)
{
    /* tonality = min(-60 / -60, 1) = 1 */
    double result = 0.0;
    double sfmdb = -60.0;
    xtract_tonality(NULL, NULL, 0, &sfmdb, &result);
    CHECK_REL(result, 1.0, EPSILON);
}

UTEST(scalar, tonality_half)
{
    double result = 0.0;
    double sfmdb = -30.0;
    xtract_tonality(NULL, NULL, 0, &sfmdb, &result);
    CHECK_REL(result, 0.5, EPSILON);
}

UTEST(scalar, tonality_refuses_a_flatness_above_0_decibels_or_a_nan)
{
    const double levels[] = {DBL_MIN, 1.0, INFINITY, NAN};
    double result;
    int i;

    for (i = 0; i < 4; i++)
    {
        result = -1.0;
        ASSERT_EQ(xtract_tonality(NULL, NULL, 0, &levels[i], &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
    }
}

UTEST(scalar, tonality_of_a_flatness_of_minus_infinity_is_1)
{
    double result = -1.0;
    double sfmdb = -INFINITY;

    ASSERT_EQ(xtract_tonality(NULL, NULL, 0, &sfmdb, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 1.0);
}

/* Sixteen elements 10 Hz apart from 0 Hz, each with a power of 1 */
static void noisiness_spectrum(double *data)
{
    int n;

    for (n = 0; n < 16; n++)
    {
        data[n] = 1.0;
        data[16 + n] = 10.0 * n;
    }
}

UTEST(scalar, noisiness_counts_the_dips_and_the_mean_of_the_dips_on_either_side_of_each_peak_region)
{
    /* f0 = 50: the harmonics have their peaks at elements 5, 10 and 15, and
     * with a half-width of 1 the dips are elements 0 to 3, 7 and 8, and 12
     * and 13, with means of 1, 3 and 6. The first peak region counts 2 in
     * each of its three elements, the second 4.5, and the last, which
     * reaches the end of the spectrum, 6 in each of its two.
     * (4 + 6 + 12 + 6 + 13.5 + 12) / 208 */
    double data[32] = {1.0, 1.0, 1.0, 1.0, 3.0, 100.0, 3.0, 2.0, 4.0, 4.0, 50.0, 4.0, 5.0, 7.0, 2.0, 20.0};
    double argv[] = {50.0, 0.1, 1.0};
    double result = 0.0;
    int n;

    for (n = 0; n < 16; n++)
        data[16 + n] = 10.0 * n;

    ASSERT_EQ(xtract_noisiness(NULL, data, 32, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 53.5 / 208.0, EPSILON);
}

UTEST(scalar, noisiness_takes_the_largest_element_within_the_threshold_as_the_peak_of_a_harmonic)
{
    /* f0 = 100 with a threshold of 0.25: elements 8 to 12 are within it,
     * element 12 is the largest of them, and the larger element 13 is
     * beyond it. The dips either side of element 12 have means of 16/12
     * and 22/3. At a threshold of 0 only element 10 is within it, and the
     * dips have means of 1 and 32/5. */
    double data[32];
    double argv[] = {100.0, 0.25, 0.0};
    double result = 0.0;

    noisiness_spectrum(data);
    data[10] = 5.0;
    data[12] = 9.0;
    data[13] = 20.0;

    ASSERT_EQ(xtract_noisiness(NULL, data, 32, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, (38.0 + 13.0 / 3.0) / 47.0, EPSILON);

    argv[1] = 0.0;
    ASSERT_EQ(xtract_noisiness(NULL, data, 32, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 45.7 / 47.0, EPSILON);
}

UTEST(scalar, noisiness_takes_an_element_exactly_at_the_threshold)
{
    /* 75 Hz is 0.25 of the fundamental below harmonic 1, with frequencies
     * 25 Hz apart */
    double data[] = {1.0, 1.0, 3.0, 9.0, 5.0, 1.0, 1.0, 1.0,
                     0.0, 25.0, 50.0, 75.0, 100.0, 125.0, 150.0, 175.0};
    double argv[] = {100.0, 0.25, 0.0};
    double result = 0.0;

    /* The peak of harmonic 1 is element 3, and harmonic 2 is a whole
     * spacing beyond the last element. The dips have means of 5/3 and 2. */
    ASSERT_EQ(xtract_noisiness(NULL, data, 16, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, (5.0 + 8.0 + (5.0 / 3.0 + 2.0) / 2.0) / 22.0, EPSILON);
}

UTEST(scalar, noisiness_takes_the_lowest_of_the_elements_equally_large_within_the_threshold)
{
    double data[32];
    double argv[] = {100.0, 0.25, 0.0};
    double result = 0.0;

    noisiness_spectrum(data);
    data[9] = 9.0;
    data[11] = 9.0;
    data[12] = 3.0;

    /* The peak is element 9: the dips have means of 1 and (1 + 9 + 3 + 3) / 6 */
    ASSERT_EQ(xtract_noisiness(NULL, data, 32, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, (9.0 + 16.0 + (1.0 + 16.0 / 6.0) / 2.0) / 34.0, EPSILON);
}

UTEST(scalar, noisiness_takes_the_element_nearest_a_harmonic_that_has_none_within_the_threshold)
{
    /* f0 = 105 with a threshold of 0: no element is at 105 Hz, and elements
     * 10 and 11 are equally near it. The peak is the lower: the dips have
     * means of 1 and 7/5. */
    double data[32];
    double argv[] = {105.0, 0.0, 0.0};
    double result = 0.0;

    noisiness_spectrum(data);
    data[10] = 7.0;
    data[11] = 3.0;

    ASSERT_EQ(xtract_noisiness(NULL, data, 32, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 18.2 / 24.0, EPSILON);

    /* f0 = 106: element 11 is the nearer, and the dips have means of 17/11
     * and 1 */
    argv[0] = 106.0;
    ASSERT_EQ(xtract_noisiness(NULL, data, 32, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, (21.0 + (17.0 / 11.0 + 1.0) / 2.0) / 24.0, EPSILON);
}

UTEST(scalar, noisiness_takes_the_first_element_as_the_peak_of_a_harmonic)
{
    /* f0 = 100 with a threshold of 0.25: elements 0 to 3 are within it,
     * element 0 is the largest of them and element 1 is the nearest to the
     * harmonic. The one dip has a mean of 11/5. */
    const double data[] = {9.0, 5.0, 3.0, 1.0, 1.0, 1.0,
                           75.0, 100.0, 110.0, 120.0, 130.0, 140.0};
    const double argv[] = {100.0, 0.25, 0.0};
    double result = 0.0;

    ASSERT_EQ(xtract_noisiness(NULL, data, 12, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, (11.0 + 11.0 / 5.0) / 20.0, EPSILON);
}

UTEST(scalar, noisiness_takes_the_first_element_as_the_nearest_to_a_harmonic)
{
    /* f0 = 100 with a threshold of 0: no element is at 100 Hz, and element
     * 0 is 2 Hz from it, within half its spacing of 12 Hz. The one dip has
     * a mean of 1. */
    const double data[] = {4.0, 1.0, 1.0, 1.0, 1.0,
                           98.0, 110.0, 120.0, 130.0, 140.0};
    const double argv[] = {100.0, 0.0, 0.0};
    double result = 0.0;

    ASSERT_EQ(xtract_noisiness(NULL, data, 10, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 5.0 / 8.0, EPSILON);
}

UTEST(scalar, noisiness_measures_the_spacing_on_the_side_of_the_harmonic)
{
    /* The element at 95 Hz is nearest to the first harmonic, 100 Hz. Its
     * spacing below is 5 Hz and above is 105 or 45 Hz, and 100 Hz lies
     * above it, so the distance of 5 Hz is within half the spacing. With
     * an element at the second harmonic the two regions join above a dip
     * with a mean of 1; without, the dips have means of 1 and 3. */
    const double two_harmonics[6] = {1.0, 6.0, 3.0, 90.0, 95.0, 200.0};
    const double one_harmonic[6] = {1.0, 6.0, 3.0, 90.0, 95.0, 140.0};
    const double argv[] = {100.0, 0.1, 0.0};
    double result = 0.0;

    ASSERT_EQ(xtract_noisiness(NULL, two_harmonics, 6, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 3.0 / 10.0, EPSILON);
    ASSERT_EQ(xtract_noisiness(NULL, one_harmonic, 6, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 6.0 / 10.0, EPSILON);
}

UTEST(scalar, noisiness_gives_peak_regions_that_join_the_dips_on_either_side_of_them_all)
{
    /* f0 = 40 with a half-width of 2: the regions about elements 4, 8 and
     * 12 join from element 2 to element 14, between a dip with a mean of 3
     * and one with a mean of 8. Harmonic 4, at 160 Hz, is a whole spacing
     * beyond the last element and has no region. */
    double data[32];
    double argv[] = {40.0, 0.1, 2.0};
    double result = 0.0;

    noisiness_spectrum(data);
    data[0] = 2.0;
    data[1] = 4.0;
    data[15] = 8.0;

    ASSERT_EQ(xtract_noisiness(NULL, data, 32, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, (6.0 + 8.0 + 13.0 * 5.5) / 27.0, EPSILON);

    /* With a half-width of 1 the regions are apart, and the dips have
     * means of 7/3, 5, 1 and 4.5 */
    argv[2] = 1.0;
    data[6] = 5.0;
    ASSERT_EQ(xtract_noisiness(NULL, data, 32, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, (7.0 + 5.0 + 1.0 + 9.0 + 11.0 + 9.0 + 8.25) / 31.0, EPSILON);
}

UTEST(scalar, noisiness_gives_a_peak_region_at_an_end_of_the_spectrum_the_one_dip_beside_it)
{
    /* The frequencies start at 90 Hz, 10 Hz apart, and f0 = 100 with a
     * threshold of 0.25: element 0 is the largest within the threshold of
     * harmonic 1, and element 1 the nearest to it. The region of elements 0
     * and 1 counts the mean of the dip above it, 2, and the region about
     * element 11, at 200 Hz, the mean of 2 and 5. */
    double data[] = {9.0, 4.0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 1.0, 30.0, 1.0, 5.0,
                     90.0, 100.0, 110.0, 120.0, 130.0, 140.0, 150.0, 160.0, 170.0, 180.0, 190.0, 200.0, 210.0, 220.0};
    double argv[] = {100.0, 0.25, 1.0};
    double result = 0.0;

    ASSERT_EQ(xtract_noisiness(NULL, data, 28, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, (16.0 + 5.0 + 2.0 * 2.0 + 3.0 * 3.5) / 66.0, EPSILON);

    /* f0 = 30 with a half-width of 1: every region from element 2 joins,
     * and the run takes the one dip below it */
    {
        double joined[32];

        noisiness_spectrum(joined);
        joined[0] = 2.0;
        joined[1] = 4.0;
        argv[0] = 30.0;
        argv[1] = 0.1;
        ASSERT_EQ(xtract_noisiness(NULL, joined, 32, argv, &result), XTRACT_SUCCESS);
        CHECK_REL(result, (6.0 + 14.0 * 3.0) / 20.0, EPSILON);
    }
}

UTEST(scalar, noisiness_gives_a_harmonic_beyond_the_elements_no_peak_region)
{
    /* Harmonic 3 of 52 Hz is 6 Hz above the last element, more than half
     * the spacing, and elements 12 to 15 are a dip. Harmonic 3 of 51.6 Hz
     * is 4.8 Hz above it, and its peak is the last element. */
    double data[32];
    double argv[] = {52.0, 0.1, 0.0};
    double result = 0.0;

    noisiness_spectrum(data);
    data[5] = 40.0;
    data[10] = 20.0;
    data[15] = 10.0;

    ASSERT_EQ(xtract_noisiness(NULL, data, 32, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, (5.0 + 4.0 + 14.0 + 1.0 + (1.0 + 2.8) / 2.0) / 83.0, EPSILON);

    argv[0] = 51.6;
    ASSERT_EQ(xtract_noisiness(NULL, data, 32, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, (5.0 + 4.0 + 4.0 + 1.0 + 1.0 + 1.0) / 83.0, EPSILON);
}

UTEST(scalar, noisiness_is_one_when_no_harmonic_lies_among_the_elements)
{
    double data[32];
    double argv[] = {1000.0, 0.1, 2.0};
    double result = 0.0;

    noisiness_spectrum(data);
    data[7] = 0.1;

    ASSERT_EQ(xtract_noisiness(NULL, data, 32, argv, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 1.0);

    /* 157 Hz is the harmonic number of the elements from 80 Hz and is 7 Hz
     * above the last */
    argv[0] = 157.0;
    result = 0.0;
    ASSERT_EQ(xtract_noisiness(NULL, data, 32, argv, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 1.0);
}

UTEST(scalar, noisiness_is_above_one_when_the_peak_regions_hold_less_than_the_dips_beside_them)
{
    double data[32];
    double argv[] = {50.0, 0.1, 0.0};
    double result = 0.0;

    noisiness_spectrum(data);
    data[5] = data[10] = data[15] = 0.0;

    ASSERT_EQ(xtract_noisiness(NULL, data, 32, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 16.0 / 13.0, EPSILON);
}

UTEST(scalar, noisiness_of_a_spectrum_of_one_element_is_one_unless_the_element_is_a_harmonic)
{
    double data[] = {3.0, 100.0};
    double argv[] = {80.0, 0.5, 0.0};
    double result = 0.0;

    ASSERT_EQ(xtract_noisiness(NULL, data, 2, argv, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 1.0);

    argv[0] = 50.0;
    result = 99.0;
    ASSERT_EQ(xtract_noisiness(NULL, data, 2, argv, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, noisiness_gives_no_result_at_a_fundamental_of_0_a_silent_spectrum_or_no_dip)
{
    double data[32];
    double silent[32] = {0};
    double argv[] = {50.0, 0.1, 2.0};
    double result = 99.0;
    int n;

    noisiness_spectrum(data);
    for (n = 0; n < 16; n++)
        silent[16 + n] = 10.0 * n;

    ASSERT_EQ(xtract_noisiness(NULL, silent, 32, argv, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);

    /* The regions about elements 5, 10 and 15 reach every element */
    result = 99.0;
    argv[2] = 5.0;
    ASSERT_EQ(xtract_noisiness(NULL, data, 32, argv, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);

    /* A half-width of 4 leaves element 0 */
    argv[2] = 4.0;
    ASSERT_EQ(xtract_noisiness(NULL, data, 32, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, EPSILON);

    result = 99.0;
    argv[0] = 0.0;
    ASSERT_EQ(xtract_noisiness(NULL, data, 32, argv, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, noisiness_rejects_an_odd_or_short_input_and_out_of_range_arguments)
{
    static const double refused[][3] = {
        {-100.0, 0.1, 2.0},
        {INFINITY, 0.1, 2.0},
        {NAN, 0.1, 2.0},
        {100.0, 1.5, 2.0},
        {100.0, -0.1, 2.0},
        {100.0, NAN, 2.0},
        {100.0, 0.1, -1.0},
        {100.0, 0.1, 1.5},
        {100.0, 0.1, NAN},
        {100.0, 0.1, INFINITY},
        {100.0, 0.1, 2.0 * (double)XTRACT_MAX_LENGTH},
    };
    double data[] = {1.0, 1.0, 100.0, 200.0};
    double argv[] = {100.0, 0.1, 2.0};
    double result = 99.0;
    size_t i;

    ASSERT_EQ(xtract_noisiness(NULL, data, 3, argv, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = 99.0;
    ASSERT_EQ(xtract_noisiness(NULL, data, 0, argv, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);

    for (i = 0; i < sizeof(refused) / sizeof(refused[0]); i++)
    {
        result = 99.0;
        ASSERT_EQ(xtract_noisiness(NULL, data, 4, refused[i], &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
    }

    argv[2] = (double)XTRACT_MAX_LENGTH;
    ASSERT_EQ(xtract_noisiness(NULL, data, 4, argv, &result), XTRACT_NO_RESULT);
}

UTEST(scalar, noisiness_rejects_frequencies_that_do_not_ascend_from_0_or_above)
{
    double descending[] = {1.0, 1.0, 1.0, 100.0, 300.0, 200.0};
    double repeated[] = {1.0, 1.0, 1.0, 100.0, 200.0, 200.0};
    double below_zero[] = {1.0, 1.0, 1.0, -1.0, 100.0, 200.0};
    double not_a_number[] = {1.0, 1.0, 1.0, 100.0, NAN, 200.0};
    double starting_at_nan[] = {1.0, 1.0, 1.0, NAN, 100.0, 200.0};
    double unbounded[] = {1.0, 1.0, 1.0, 100.0, 200.0, INFINITY};
    double *refused[] = {descending, repeated, below_zero, not_a_number, starting_at_nan, unbounded};
    double argv[] = {100.0, 0.1, 0.0};
    double result;
    size_t i;

    for (i = 0; i < sizeof(refused) / sizeof(refused[0]); i++)
    {
        result = 99.0;
        ASSERT_EQ(xtract_noisiness(NULL, refused[i], 6, argv, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
    }
}

/* An element counts as no lower than this many decibels below the largest. */
static double smoothness_range(void)
{
    return -20.0 * log10(DBL_EPSILON);
}

UTEST(scalar, smoothness_is_zero_for_a_constant_spectrum)
{
    double result = 1.0;
    double data[] = {10.0, 10.0, 10.0, 10.0, 10.0};

    ASSERT_EQ(smoothness_of(data, 5, NULL, &result), XTRACT_SUCCESS);
    CHECK_NEAR(result, 0.0, 1e-9);
}

UTEST(scalar, smoothness_is_zero_when_the_levels_lie_on_a_straight_line)
{
    /* Levels 0, 20, 40, 60 and 80 dB: every interior element is at the mean
     * of itself and its neighbours. */
    double result = 1.0;
    double data[] = {1.0, 10.0, 100.0, 1000.0, 10000.0};

    ASSERT_EQ(smoothness_of(data, 5, NULL, &result), XTRACT_SUCCESS);
    CHECK_NEAR(result, 0.0, 1e-9);
}

UTEST(scalar, smoothness_sums_the_distance_of_each_level_from_the_mean_of_three_in_decibels)
{
    /* Levels 0, 40, 0, 60 and 0 dB. The three interior elements lie
     * 40 - 40/3, 0 - 100/3 and 60 - 60/3 from the mean of their three, which
     * sum to 100. The asymmetry matters: with a symmetric spectrum a swapped
     * neighbour goes unnoticed. */
    double result = 0.0;
    double data[] = {1.0, 100.0, 1.0, 1000.0, 1.0};

    ASSERT_EQ(smoothness_of(data, 5, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 100.0, 1e-9);
}

UTEST(scalar, smoothness_counts_an_element_below_epsilon_times_the_largest_as_that_level)
{
    /* Levels 0, -400 and 0 dB count as 0, the lowest level and 0, and the
     * middle one lies two thirds of the range from their mean. */
    double result = 0.0;
    double data[] = {1.0, 1e-20, 1.0};

    ASSERT_EQ(smoothness_of(data, 3, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 2.0 * smoothness_range() / 3.0, 1e-9);
}

UTEST(scalar, smoothness_counts_an_element_of_zero_as_epsilon_times_the_largest)
{
    double result = 0.0;
    double data[] = {1.0, 0.0, 1.0};

    ASSERT_EQ(smoothness_of(data, 3, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 2.0 * smoothness_range() / 3.0, 1e-9);

    data[1] = -0.0;
    ASSERT_EQ(smoothness_of(data, 3, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 2.0 * smoothness_range() / 3.0, 1e-9);
}

UTEST(scalar, smoothness_leaves_an_element_above_epsilon_times_the_largest_as_it_is)
{
    /* Levels 0, -300 and 0 dB: the middle one lies 200 from the mean. */
    double result = 0.0;
    double data[] = {1.0, 1e-15, 1.0};

    ASSERT_EQ(smoothness_of(data, 3, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 200.0, 1e-9);
}

UTEST(scalar, smoothness_measures_the_lowest_level_from_the_largest_element_wherever_it_is)
{
    /* Levels 0, -200 and 200 dB. The middle element is 400 below the
     * largest, so it counts as the range below 200 and lies a third of twice
     * the range less 200 from the mean of the three. Measured from any other
     * element it would stay at -200. */
    const double expected = (2.0 * smoothness_range() - 200.0) / 3.0;
    double result = 0.0;
    double last[] = {1.0, 1e-10, 1e10};
    double first[] = {1e10, 1e-10, 1.0};

    ASSERT_EQ(smoothness_of(last, 3, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, expected, 1e-9);
    ASSERT_EQ(smoothness_of(first, 3, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, expected, 1e-9);
}

UTEST(scalar, smoothness_takes_each_element_at_its_own_level_between_two_others)
{
    /* Levels 0, 20, the lowest level, 40 and 60 dB, the lowest being the
     * range below 60. The interior elements lie (range - 20) / 3,
     * (2 range - 60) / 3 and (range - 40) / 3 from the mean of their three:
     * an element taken for its neighbour would move the lowest level to
     * another place. */
    double result = 0.0;
    double data[] = {1.0, 10.0, 0.0, 100.0, 1000.0};

    ASSERT_EQ(smoothness_of(data, 5, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, (4.0 * smoothness_range() - 120.0) / 3.0, 1e-9);
}

UTEST(scalar, smoothness_is_finite_for_the_largest_double)
{
    double result = 0.0;
    double data[] = {DBL_MAX, 0.0, DBL_MAX};

    ASSERT_EQ(smoothness_of(data, 3, NULL, &result), XTRACT_SUCCESS);
    ASSERT_TRUE(isfinite(result));
    CHECK_REL(result, 2.0 * smoothness_range() / 3.0, 1e-9);
}

UTEST(scalar, smoothness_does_not_depend_on_the_level_of_the_input)
{
    double quiet = 0.0, loud = 0.0;
    double data[] = {1.0, 1e-20, 0.01, 1.0, 0.5};
    double scaled[5];
    int n;

    for (n = 0; n < 5; n++)
        scaled[n] = data[n] * 4096.0;

    ASSERT_EQ(smoothness_of(data, 5, NULL, &quiet), XTRACT_SUCCESS);
    ASSERT_EQ(smoothness_of(scaled, 5, NULL, &loud), XTRACT_SUCCESS);
    ASSERT_GT(quiet, 0.0);
    CHECK_REL(loud, quiet, 1e-9);
}

UTEST(scalar, smoothness_ignores_its_argv)
{
    double with = 0.0, without = 1.0;
    double data[] = {1.0, 0.0, 100.0, 1.0};
    double argv = 60.0;

    ASSERT_EQ(smoothness_of(data, 4, &argv, &with), XTRACT_SUCCESS);
    ASSERT_EQ(smoothness_of(data, 4, NULL, &without), XTRACT_SUCCESS);
    ASSERT_EQ(with, without);
}

UTEST(scalar, smoothness_has_no_result_when_every_element_is_zero)
{
    double result = 1.0;
    double silent[] = {0.0, 0.0, 0.0};

    ASSERT_EQ(smoothness_of(silent, 3, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, smoothness_passes_over_empty_elements_wherever_they_stand)
{
    /* The partials of the test of the distances above, among empty elements
     * of which one has an amplitude left in it. */
    const double empty = XTRACT_EMPTY_FREQUENCY;
    double result = 0.0;
    double data[] = {0.0, 1.0, 100.0, 7.0, 1.0, 0.0, 1000.0, 1.0, 0.0,
                     empty, 100.0, 200.0, -0.5, 300.0, empty, 400.0, 500.0, -DBL_MAX};

    ASSERT_EQ(xtract_smoothness(NULL, data, 18, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 100.0, 1e-9);
}

UTEST(scalar, smoothness_of_a_peak_spectrum_is_that_of_its_peaks_alone)
{
    double bins[12] = {0.1, 0.9, 0.2, 0.1, 0.5, 0.3, 0.7, 0.2, 0.1, 0.6, 0.2, 0.1};
    double peak_argv[2] = {100.0, 0.0};
    double peaks[24], amplitudes[12], frequencies[12], alone[24];
    double sparse = 0.0, together = 1.0;
    int n, count = 0;

    ASSERT_EQ(xtract_peak_spectrum(NULL, bins, 12, peak_argv, peaks), XTRACT_SUCCESS);
    for (n = 0; n < 12; n++)
    {
        if (peaks[12 + n] == XTRACT_EMPTY_FREQUENCY)
            continue;
        amplitudes[count] = peaks[n];
        frequencies[count] = peaks[12 + n];
        count++;
    }
    for (n = 0; n < count; n++)
    {
        alone[n] = amplitudes[n];
        alone[count + n] = frequencies[n];
    }
    ASSERT_EQ(xtract_smoothness(NULL, peaks, 24, NULL, &sparse), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_smoothness(NULL, alone, 2 * count, NULL, &together), XTRACT_SUCCESS);

    ASSERT_LT(count, 12);
    ASSERT_GT(sparse, 0.0);
    ASSERT_EQ(sparse, together);
}

UTEST(scalar, smoothness_counts_a_partial_with_an_amplitude_of_0_at_a_frequency)
{
    double result = 0.0;
    double data[] = {1.0, 0.0, 1.0,
                     100.0, 200.0, 300.0};

    ASSERT_EQ(xtract_smoothness(NULL, data, 6, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 2.0 * smoothness_range() / 3.0, 1e-9);
}

UTEST(scalar, smoothness_has_no_result_with_fewer_than_three_partials)
{
    const double empty = XTRACT_EMPTY_FREQUENCY;
    double result = 1.0;
    double two[] = {1.0, 9.0, 2.0, 0.0,
                    100.0, empty, 300.0, empty};
    double none[] = {0.0, 0.0, 0.0,
                     empty, empty, empty};

    ASSERT_EQ(xtract_smoothness(NULL, two, 8, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_smoothness(NULL, none, 6, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, smoothness_has_no_result_when_no_partial_is_above_zero)
{
    double result = 1.0;
    double data[] = {0.0, 0.0, 0.0,
                     100.0, 200.0, 300.0};

    ASSERT_EQ(xtract_smoothness(NULL, data, 6, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, smoothness_takes_the_largest_amplitude_from_the_partials_alone)
{
    /* The amplitude left in the empty element is above every partial. Were
     * it the largest, the middle partial would be below the lowest level. */
    double result = 0.0;
    double data[] = {1.0, 1e-15, 1.0, 1e10,
                     100.0, 200.0, 300.0, XTRACT_EMPTY_FREQUENCY};

    ASSERT_EQ(xtract_smoothness(NULL, data, 8, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 200.0, 1e-9);
}

UTEST(scalar, smoothness_rejects_an_odd_or_short_input)
{
    static const int rejected[4] = {0, 4, 5, 7};
    double data[8] = {1.0, 2.0, 3.0, 4.0, 100.0, 200.0, 300.0, 400.0};
    double result;
    int i;

    for (i = 0; i < 4; i++)
    {
        result = 9.0;
        ASSERT_EQ(xtract_smoothness(NULL, data, rejected[i], NULL, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
    }
    ASSERT_EQ(xtract_smoothness(NULL, data, 6, NULL, &result), XTRACT_SUCCESS);
}

UTEST(scalar, spectral_slope_known_value)
{
    /* 4 bins: amps=[0,1,2,3] at freqs=[0,100,200,300]
     * M=4, F=0+100+200+300=600, A=0+1+2+3=6
     * FA=0+100+400+900=1400, F^2=0+10000+40000+90000=140000
     * slope = (1/6) * (4*1400 - 600*6) / (4*140000 - 600*600)
     *       = (1/6) * (5600 - 3600) / (560000 - 360000)
     *       = (1/6) * 2000 / 200000
     *       = (1/6) * 0.01 = 1/600 */
    double result = 0.0;
    double data[] = {0.0, 1.0, 2.0, 3.0,
                     0.0, 100.0, 200.0, 300.0};
    xtract_spectral_slope(NULL, data, 8, NULL, &result);
    CHECK_REL(result, 1.0 / 600.0, 1e-9);
}

UTEST(scalar, spectral_slope_of_peaks_among_empty_elements_is_that_of_the_peaks_alone)
{
    /* Three peaks among empty elements, the first element one of them, as
     * xtract_peak_spectrum() gives them. No empty element holds a point of
     * the line. */
    const double empty = XTRACT_EMPTY_FREQUENCY;
    double sparse[] = {0.0, 3.0, 0.0, 2.0, 0.0, 0.0, 0.5, 0.0,
                       empty, 100.0, empty, 250.0, empty, empty, 700.0, empty};
    double peaks[] = {3.0, 2.0, 0.5,
                      100.0, 250.0, 700.0};
    double alone = 0.0, among = 0.0;

    ASSERT_EQ(xtract_spectral_slope(NULL, peaks, 6, NULL, &alone), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_spectral_slope(NULL, sparse, 16, NULL, &among), XTRACT_SUCCESS);

    ASSERT_LT(alone, 0.0);
    CHECK_REL(among, alone, 1e-12);
}

UTEST(scalar, spectral_slope_of_one_element_has_no_result)
{
    const double data[2] = {1.0, 100.0};
    double result = -1.0;

    ASSERT_EQ(xtract_spectral_slope(NULL, data, 2, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_slope_does_not_change_when_1e16_is_added_to_the_frequencies_after_an_empty_element)
{
    /* The frequencies are 2 apart, the spacing of doubles near 1e16, so
     * their offsets from the first present frequency are exact */
    const double empty = XTRACT_EMPTY_FREQUENCY;
    double data[10] = {0.0, 1.0, 2.0, 4.0, 3.0, empty, 0.0, 2.0, 4.0, 6.0};
    double near_0 = 0.0, near_1e16 = 0.0;
    int n;

    ASSERT_EQ(xtract_spectral_slope(NULL, data, 10, NULL, &near_0), XTRACT_SUCCESS);
    for (n = 6; n < 10; n++)
        data[n] += 1e16;
    ASSERT_EQ(xtract_spectral_slope(NULL, data, 10, NULL, &near_1e16), XTRACT_SUCCESS);
    CHECK_REL(near_1e16, near_0, EPSILON);
}

UTEST(scalar, spectral_slope_takes_any_frequency_below_0_as_an_empty_element)
{
    double peaks[] = {3.0, 2.0, 0.5,
                      100.0, 250.0, 700.0};
    double marked[] = {9.0, 3.0, 2.0, 9.0, 0.5,
                       -0.25, 100.0, 250.0, -DBL_MAX, 700.0};
    double alone = 0.0, result = 0.0;

    ASSERT_EQ(xtract_spectral_slope(NULL, peaks, 6, NULL, &alone), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_spectral_slope(NULL, marked, 10, NULL, &result), XTRACT_SUCCESS);

    CHECK_REL(result, alone, 1e-12);
}

UTEST(scalar, spectral_slope_counts_an_element_with_a_frequency_and_a_coefficient_of_0)
{
    /* The bin at 300 Hz holds 0 and is a point of the line:
     * F = 600, A = 3, FA = 100 + 400 = 500, sum of f^2 = 140000
     * slope = (1/3) * (4 * 500 - 600 * 3) / (4 * 140000 - 600 * 600)
     *       = (1/3) * 200 / 200000 = 1/3000 */
    double data[] = {0.0, 1.0, 2.0, 0.0,
                     0.0, 100.0, 200.0, 300.0};
    double result = 0.0;

    ASSERT_EQ(xtract_spectral_slope(NULL, data, 8, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0 / 3000.0, 1e-9);
}

UTEST(scalar, spectral_slope_counts_an_element_of_0_at_0_hz_wherever_it_stands)
{
    /* The point at 0 Hz with a coefficient of 0 pulls the line up from
     * the flat one through the other two points. */
    double first[] = {0.0, 1.0, 1.0,
                      0.0, 100.0, 200.0};
    double last[] = {1.0, 1.0, 0.0,
                     100.0, 200.0, 0.0};
    double result = 0.0;

    ASSERT_EQ(xtract_spectral_slope(NULL, first, 6, NULL, &result), XTRACT_SUCCESS);

    /* F = 300, A = 2, FA = 300, sum of f^2 = 50000
     * slope = (1/2) * (3 * 300 - 300 * 2) / (3 * 50000 - 300 * 300) = 1/400 */
    CHECK_REL(result, 1.0 / 400.0, 1e-9);

    ASSERT_EQ(xtract_spectral_slope(NULL, last, 6, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0 / 400.0, 1e-9);
}

UTEST(scalar, spectral_slope_of_frequencies_that_are_large_beside_their_spread)
{
    /* Two points 2^-13 Hz apart at 16384 Hz. The sum of the squares of
     * the frequencies cannot hold their spread; their deviations from the
     * mean can. slope = (1/3) * (d/2) / (d^2/2) = 1 / (3d) = 8192 / 3 */
    double data[] = {1.0, 2.0, 0.0,
                     16384.0, 16384.0001220703125, XTRACT_EMPTY_FREQUENCY};
    double result = 0.0;

    ASSERT_EQ(xtract_spectral_slope(NULL, data, 6, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 8192.0 / 3.0, 1e-9);
}

UTEST(scalar, spectral_slope_of_equal_coefficients_at_close_frequencies_is_zero)
{
    /* Three points 2^-26 and 2^-25 Hz apart at 16384 Hz. The mean of the
     * frequencies themselves is rounded by more than their deviations
     * sum to. */
    const double d = 1.0 / 67108864.0;
    double data[] = {1.0, 1.0, 1.0,
                     16384.0, 0.0, 0.0};
    double result = 99.0;

    data[4] = 16384.0 + d;
    data[5] = 16384.0 + 3.0 * d;

    ASSERT_EQ(xtract_spectral_slope(NULL, data, 6, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_slope_of_points_at_one_frequency_gives_no_result)
{
    /* A third of the sum of three 0.1s is not 0.1. */
    double data[] = {1.0, 2.0, 3.0,
                     0.1, 0.1, 0.1};
    double result = 99.0;

    ASSERT_EQ(xtract_spectral_slope(NULL, data, 6, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_slope_of_coefficients_that_sum_to_zero_gives_no_result)
{
    double data[] = {0.0, 0.0, 0.0,
                     100.0, 200.0, 300.0};
    double result = 99.0;

    ASSERT_EQ(xtract_spectral_slope(NULL, data, 6, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_slope_of_one_point_or_none_among_the_empty_elements_gives_no_result)
{
    const double empty = XTRACT_EMPTY_FREQUENCY;
    double first[] = {2.0, 0.0, 0.0,
                      100.0, empty, empty};
    double second[] = {0.0, 2.0, 0.0,
                       empty, 100.0, empty};
    double none[] = {0.0, 0.0, 0.0,
                     empty, empty, empty};
    double result = 99.0;

    ASSERT_EQ(xtract_spectral_slope(NULL, first, 6, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = 99.0;
    ASSERT_EQ(xtract_spectral_slope(NULL, second, 6, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = 99.0;
    ASSERT_EQ(xtract_spectral_slope(NULL, none, 6, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = 99.0;
    ASSERT_EQ(xtract_spectral_slope(NULL, first, 2, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

/* ===== McLeod F0: sine wave ===== */

UTEST(mcleod_f0, sine_1024_44100_86hz_nearest_cent)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 86.1328125;
    double table[1024];

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xtract_mcleod_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), xttest_ftom(frequency));
}

UTEST(mcleod_f0, sine_1024_44100_172hz_nearest_cent)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 172.265625;
    double table[1024];

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xtract_mcleod_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), xttest_ftom(frequency));
}

UTEST(mcleod_f0, sine_1024_44100_344hz_nearest_cent)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 344.53125;
    double table[1024];

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xtract_mcleod_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(xttest_ftom(result), xttest_ftom(frequency));
}

UTEST(mcleod_f0, sine_1024_44100_1000hz_within_10_cents)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 1000.0;
    double table[1024];
    uint16_t actual, expected;

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xtract_mcleod_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    expected = xttest_ftom(frequency);
    ASSERT_LE(abs((int)actual - (int)expected), 10);
}

UTEST(mcleod_f0, sawtooth_1024_44100_172hz_within_10_cents)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double amplitude = 1.0;
    double frequency = 172.265625;
    double table[1024];
    uint16_t actual, expected;

    xttest_gen_sawtooth(table, blocksize, samplerate, frequency, amplitude);
    xtract_mcleod_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    expected = xttest_ftom(frequency);
    ASSERT_LE(abs((int)actual - (int)expected), 10);
}

UTEST(mcleod_f0, sine_1024_44100_strong_second_harmonic)
{
    /* The lobe at half the period is rejected by the key-maximum threshold
     * even though the harmonic dominates in amplitude */
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double frequency = 220.0;
    double table[1024];
    uint16_t actual, expected;
    uint32_t n;

    for (n = 0; n < blocksize; n++)
        table[n] = 0.6 * sin(2.0 * M_PI * frequency * n / samplerate) + 0.9 * sin(2.0 * M_PI * 2.0 * frequency * n / samplerate);

    xtract_mcleod_f0(xttest_context(), table, blocksize, &samplerate, &result);

    actual = xttest_ftom(result);
    expected = xttest_ftom(frequency);
    ASSERT_LE(abs((int)actual - (int)expected), 10);
}

UTEST(mcleod_f0, sine_1024_44100_silence_no_result)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double result = -1.0;
    double table[1024];
    int rv;

    memset(table, 0, blocksize * sizeof(double));
    rv = xtract_mcleod_f0(xttest_context(), table, blocksize, &samplerate, &result);

    ASSERT_EQ(rv, XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

/* ===== McLeod F0 detects pitch where xtract_f0 fails ===== */

UTEST(mcleod_f0, beats_f0_at_86hz)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double amplitude = 1.0;
    double table[1024];
    double result_f0 = -1.0;
    double result_mcleod = -1.0;
    int rv_f0, rv_mcleod;
    double frequency = 86.1328125;
    uint16_t actual, expected;

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    rv_f0 = xtract_f0(xttest_context(), table, blocksize, &samplerate, &result_f0);
    rv_mcleod = xtract_mcleod_f0(xttest_context(), table, blocksize, &samplerate, &result_mcleod);

    ASSERT_EQ(rv_f0, XTRACT_NO_RESULT);
    ASSERT_EQ(rv_mcleod, XTRACT_SUCCESS);
    actual = xttest_ftom(result_mcleod);
    expected = xttest_ftom(frequency);
    ASSERT_EQ(actual, expected);
}

/* ===== Periodicity and signal confidence ===== */

UTEST(periodicity, sine_is_one)
{
    double table[1024];
    double result = -1.0;

    xttest_gen_sine(table, 1024, 44100.0, 220.0, 1.0);

    ASSERT_EQ(xtract_periodicity(xttest_context(), table, 1024, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, 1e-4);
}

UTEST(periodicity, is_scale_invariant)
{
    double table[1024];
    double scaled[1024];
    double noise[1024];
    double unit = -1.0;
    double times_five = -1.0;
    int n;

    xttest_gen_sine(table, 1024, 44100.0, 220.0, 1.0);
    xttest_gen_noise(noise, 1024, 0.5);
    xttest_add(table, noise, 1024);
    for (n = 0; n < 1024; n++)
        scaled[n] = 5.0 * table[n];

    ASSERT_EQ(xtract_periodicity(xttest_context(), table, 1024, NULL, &unit), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_periodicity(xttest_context(), scaled, 1024, NULL, &times_five), XTRACT_SUCCESS);
    CHECK_REL(times_five, unit, 1e-12);
}

UTEST(periodicity, noise_is_low)
{
    double table[1024];
    double result = -1.0;

    xttest_gen_noise(table, 1024, 1.0);

    ASSERT_EQ(xtract_periodicity(xttest_context(), table, 1024, NULL, &result), XTRACT_SUCCESS);
    ASSERT_LT(result, 0.3);
}

UTEST(periodicity, silence_no_result)
{
    double table[1024];
    double result = -1.0;

    memset(table, 0, sizeof(table));

    ASSERT_EQ(xtract_periodicity(xttest_context(), table, 1024, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(periodicity, series_with_an_offset_no_result)
{
    /* The NSDF of a series that never crosses zero stays positive at every
     * lag, so there is no positively sloped zero crossing to open a region */
    double table[1024];
    double result = -1.0;
    int n;

    xttest_gen_sine(table, 1024, 44100.0, 220.0, 1.0);
    for (n = 0; n < 1024; n++)
        table[n] += 10.0;

    ASSERT_EQ(xtract_periodicity(xttest_context(), table, 1024, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(periodicity, single_sample_no_result)
{
    double data[] = {1.0};
    double result = -1.0;

    ASSERT_EQ(xtract_periodicity(xttest_context(), data, 1, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(periodicity, n_zero_argument_error)
{
    double data[] = {1.0};
    double result = -1.0;

    ASSERT_EQ(xtract_periodicity(xttest_context(), data, 0, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(signal_confidence, sine_is_one)
{
    double table[1024];
    double result = -1.0;

    xttest_gen_sine(table, 1024, 44100.0, 220.0, 1.0);

    ASSERT_EQ(xtract_signal_confidence(xttest_context(), table, 1024, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, 1e-4);
}

UTEST(signal_confidence, is_the_height_of_the_chosen_peak_not_the_highest)
{
    /* A fifth above the fundamental anticorrelates at the period of the
     * fundamental, so that key maximum is lower than the one a full cycle of
     * both later, yet it is the first within threshold of the highest and
     * is the peak the f0 estimate comes from */
    double table[1024];
    double samplerate = 44100.0;
    double confidence = -1.0;
    double periodicity = -1.0;
    double f0 = -1.0;
    int n;

    for (n = 0; n < 1024; n++)
        table[n] = sin(2.0 * M_PI * 220.0 * n / samplerate) + 0.3 * sin(2.0 * M_PI * 330.0 * n / samplerate);

    ASSERT_EQ(xtract_signal_confidence(xttest_context(), table, 1024, NULL, &confidence), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_periodicity(xttest_context(), table, 1024, NULL, &periodicity), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_mcleod_f0(xttest_context(), table, 1024, &samplerate, &f0), XTRACT_SUCCESS);

    CHECK_NEAR(confidence, (1.0 - 0.09) / 1.09, 1e-2);
    CHECK_REL(periodicity, 1.0, 1e-4);
    ASSERT_LE(abs((int)xttest_ftom(f0) - (int)xttest_ftom(220.0)), 10);
}

UTEST(signal_confidence, is_at_most_the_periodicity)
{
    double table[1024];
    double noise[1024];
    double confidence = -1.0;
    double periodicity = -1.0;

    xttest_gen_sine(table, 1024, 44100.0, 344.0, 1.0);
    xttest_gen_noise(noise, 1024, 1.0);
    xttest_add(table, noise, 1024);

    ASSERT_EQ(xtract_signal_confidence(xttest_context(), table, 1024, NULL, &confidence), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_periodicity(xttest_context(), table, 1024, NULL, &periodicity), XTRACT_SUCCESS);
    ASSERT_LE(confidence, periodicity);
    ASSERT_GT(confidence, 0.0);
}

UTEST(signal_confidence, no_result_exactly_when_f0_has_none)
{
    double table[1024];
    double samplerate = 44100.0;
    double confidence = -1.0;
    double f0 = -1.0;

    memset(table, 0, sizeof(table));
    ASSERT_EQ(xtract_signal_confidence(xttest_context(), table, 1024, NULL, &confidence), XTRACT_NO_RESULT);
    ASSERT_EQ(xtract_mcleod_f0(xttest_context(), table, 1024, &samplerate, &f0), XTRACT_NO_RESULT);
    ASSERT_EQ(confidence, 0.0);

    xttest_gen_noise(table, 1024, 1.0);
    ASSERT_EQ(xtract_signal_confidence(xttest_context(), table, 1024, NULL, &confidence), xtract_mcleod_f0(xttest_context(), table, 1024, &samplerate, &f0));
}

UTEST(signal_confidence, a_highest_key_maximum_below_0_01_gives_periodicity_a_result_and_mcleod_f0_and_signal_confidence_none)
{
    /* Beside the element of 1000 the NSDF at lag k is close to x_k / 500,
     * so lag 2 is the only key maximum, about 0.002 high */
    double data[8] = {1000.0, -1.0, 1.0, -1.0, 0.0, 0.0, 0.0, 0.0};
    double samplerate = 44100.0;
    double periodicity = -1.0;
    double f0 = -1.0;
    double confidence = -1.0;

    ASSERT_EQ(xtract_periodicity(xttest_context(), data, 8, NULL, &periodicity), XTRACT_SUCCESS);
    ASSERT_GT(periodicity, 0.0);
    ASSERT_LT(periodicity, 0.01);
    ASSERT_EQ(xtract_mcleod_f0(xttest_context(), data, 8, &samplerate, &f0), XTRACT_NO_RESULT);
    ASSERT_EQ(f0, 0.0);
    ASSERT_EQ(xtract_signal_confidence(xttest_context(), data, 8, NULL, &confidence), XTRACT_NO_RESULT);
    ASSERT_EQ(confidence, 0.0);
}

UTEST(signal_confidence, a_highest_key_maximum_just_below_0_01_gives_mcleod_f0_and_signal_confidence_no_result)
{
    /* Beside the element of 1000 the NSDF at lag 2 is close to 4.999 / 500,
     * and its only key maximum is 0.0099995 high. At 5 in the place of
     * 4.999 it is 0.0100015 high, and a certified record has that series */
    double data[8] = {1000.0, -1.0, 4.999, -1.0, 0.0, 0.0, 0.0, 0.0};
    double samplerate = 44100.0;
    double periodicity = -1.0;
    double f0 = -1.0;
    double confidence = -1.0;

    ASSERT_EQ(xtract_periodicity(xttest_context(), data, 8, NULL, &periodicity), XTRACT_SUCCESS);
    ASSERT_GT(periodicity, 0.00999);
    ASSERT_LT(periodicity, 0.01);
    ASSERT_EQ(xtract_mcleod_f0(xttest_context(), data, 8, &samplerate, &f0), XTRACT_NO_RESULT);
    ASSERT_EQ(xtract_signal_confidence(xttest_context(), data, 8, NULL, &confidence), XTRACT_NO_RESULT);
}

UTEST(signal_confidence, n_zero_argument_error)
{
    double data[] = {1.0};
    double result = -1.0;

    ASSERT_EQ(xtract_signal_confidence(xttest_context(), data, 0, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, a_series_too_short_to_hold_a_period_gives_no_pitch)
{
    const double one[] = {0.5};
    const double two[] = {1.0, 3.0};
    const double sr = 44100.0;
    double result;

    result = -1.0;
    ASSERT_EQ(xtract_f0(xttest_context(), one, 1, &sr, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_mcleod_f0(xttest_context(), one, 1, &sr, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_signal_confidence(xttest_context(), one, 1, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_failsafe_f0(xttest_context(), two, 2, &sr, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, katz_fractal_dimension_of_two_elements_gives_no_result)
{
    const double two[] = {1.0, 3.0};
    double result = -1.0;

    ASSERT_EQ(xtract_katz_fractal_dimension(NULL, two, 2, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

/* ===== Decay rate ===== */

UTEST(decay_rate, exponential_decay_gives_its_exponent)
{
    /* exp(-n / 100) at 1000 Hz is exp(-10 t) */
    double data[500];
    double argv[] = {1000.0, 0.0};
    double result = 1.0;
    int n;

    for (n = 0; n < 500; n++)
        data[n] = exp(-n / 100.0);

    ASSERT_EQ(xtract_decay_rate(NULL, data, 500, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, -10.0, 1e-9);
}

UTEST(decay_rate, fits_only_the_elements_above_the_threshold)
{
    /* The zeros after the decay would send the log to minus infinity */
    double data[500];
    double argv[] = {1000.0, 0.0};
    double result = 1.0;
    int n;

    for (n = 0; n < 500; n++)
        data[n] = n < 300 ? exp(-n / 100.0) : 0.0;

    ASSERT_EQ(xtract_decay_rate(NULL, data, 500, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, -10.0, 1e-9);
}

UTEST(decay_rate, ignores_the_elements_before_the_peak)
{
    double data[600];
    double argv[] = {1000.0, 0.0};
    double result = 1.0;
    int n;

    for (n = 0; n < 100; n++)
        data[n] = n / 100.0;
    for (n = 100; n < 600; n++)
        data[n] = exp(-(n - 100) / 100.0);

    ASSERT_EQ(xtract_decay_rate(NULL, data, 600, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, -10.0, 1e-9);
}

UTEST(decay_rate, is_zero_for_a_constant_envelope)
{
    double data[] = {1.0, 1.0, 1.0, 1.0};
    double argv[] = {1.0, 0.4};
    double result = 1.0;

    ASSERT_EQ(xtract_decay_rate(NULL, data, 4, argv, &result), XTRACT_SUCCESS);
    CHECK_NEAR(result, 0.0, 1e-12);
}

UTEST(decay_rate, no_result_with_fewer_than_two_elements_above_the_threshold)
{
    double single[] = {1.0};
    double peak_only[] = {1.0, 0.1, 0.1};
    double argv[] = {1.0, 0.5};
    double result = 1.0;

    ASSERT_EQ(xtract_decay_rate(NULL, single, 1, argv, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_decay_rate(NULL, peak_only, 3, argv, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(decay_rate, no_result_when_the_maximum_is_either_zero)
{
    double data[] = {-0.0, 0.0, -0.0};
    double argv[] = {1.0, 0.4};
    double result = 1.0;

    ASSERT_EQ(xtract_decay_rate(NULL, data, 3, argv, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(decay_rate, rejects_bad_arguments)
{
    double data[] = {1.0, 0.5};
    double negative_rate[] = {-1.0, 0.4};
    double zero_rate[] = {0.0, 0.4};
    double threshold_above_one[] = {1.0, 2.0};
    double threshold_of_one[] = {1.0, 1.0};
    double good[] = {1.0, 0.4};
    double result = 1.0;

    ASSERT_EQ(xtract_decay_rate(NULL, data, 2, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_decay_rate(NULL, data, 2, negative_rate, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_decay_rate(NULL, data, 2, zero_rate, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_decay_rate(NULL, data, 2, threshold_above_one, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_decay_rate(NULL, data, 2, threshold_of_one, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_decay_rate(NULL, data, 0, good, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(mcleod_f0, at_least_as_accurate_at_172hz)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double amplitude = 1.0;
    double table[1024];
    double result_f0 = -1.0;
    double result_mcleod = -1.0;
    int rv_f0, rv_mcleod;
    double frequency = 172.265625;
    int err_f0, err_mcleod;

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    rv_f0 = xtract_f0(xttest_context(), table, blocksize, &samplerate, &result_f0);
    rv_mcleod = xtract_mcleod_f0(xttest_context(), table, blocksize, &samplerate, &result_mcleod);

    ASSERT_EQ(rv_f0, XTRACT_SUCCESS);
    ASSERT_EQ(rv_mcleod, XTRACT_SUCCESS);

    err_f0 = abs((int)xttest_ftom(result_f0) - (int)xttest_ftom(frequency));
    err_mcleod = abs((int)xttest_ftom(result_mcleod) - (int)xttest_ftom(frequency));
    ASSERT_LE(err_mcleod, err_f0);
}

UTEST(mcleod_f0, detects_pitch_at_344hz_with_noise)
{
    uint32_t blocksize = 1024;
    double samplerate = 44100;
    double amplitude = 1.0;
    double table[1024];
    double result_f0 = -1.0;
    double result_mcleod = -1.0;
    int rv_f0, rv_mcleod;
    double frequency = 344.53125;
    double noise[1024];
    uint16_t actual, expected;

    xttest_gen_sine(table, blocksize, samplerate, frequency, amplitude);
    xttest_gen_noise(noise, blocksize, 0.25);
    xttest_add(table, noise, blocksize);

    rv_f0 = xtract_f0(xttest_context(), table, blocksize, &samplerate, &result_f0);
    rv_mcleod = xtract_mcleod_f0(xttest_context(), table, blocksize, &samplerate, &result_mcleod);

    ASSERT_EQ(rv_mcleod, XTRACT_SUCCESS);
    actual = xttest_ftom(result_mcleod);
    expected = xttest_ftom(frequency);
    ASSERT_LE(abs((int)actual - (int)expected), 10);
}

UTEST(mcleod_f0, interpolates_a_period_that_falls_between_lags)
{
    /* A period of 16.5 samples has no lag of its own; the parabola through
     * the lags either side places it. Without interpolation the answer
     * would be sr / 16 or sr / 17, three percent off. */
    const int N = 512;
    const double sr = 44100.0;
    const double period = 16.5;
    double data[512];
    double result = 0.0;
    int n;

    for (n = 0; n < N; n++)
        data[n] = sin(2.0 * M_PI * n / period);

    ASSERT_EQ(xtract_mcleod_f0(xttest_context(), data, N, &sr, &result), XTRACT_SUCCESS);
    CHECK_REL(result, sr / period, 2e-3);
}

UTEST(scalar, pitch_functions_reject_a_sample_rate_that_is_not_finite_and_above_zero)
{
    const double rates[4] = {0.0, -44100.0, NAN, INFINITY};
    double data[64];
    double result;
    int n, r;

    for (n = 0; n < 64; n++)
        data[n] = sin(2.0 * M_PI * n / 16.0);

    for (r = 0; r < 4; r++)
    {
        result = -1.0;
        ASSERT_EQ(xtract_f0(xttest_context(), data, 64, &rates[r], &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
        result = -1.0;
        ASSERT_EQ(xtract_failsafe_f0(xttest_context(), data, 64, &rates[r], &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
        result = -1.0;
        ASSERT_EQ(xtract_mcleod_f0(xttest_context(), data, 64, &rates[r], &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
    }
}

UTEST(mcleod_f0, rejects_a_null_argv)
{
    double data[64] = {0};
    double result = 1.0;

    ASSERT_EQ(xtract_mcleod_f0(xttest_context(), data, 64, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

/* A sine of period P whose amplitude alternates between 1 and a on
 * successive periods has an overall period of 2P. Its NSDF is 1 at lag 2P
 * and 2a / (1 + a^2) at lag P, so the ratio a sets whether the lag-P key
 * maximum clears the 0.8 threshold: a = 0.7 gives 0.94 and the reported
 * pitch is sr / P; a = 0.4 gives 0.69 and it is sr / 2P. */
static void alternating_sine(double *data, const int N, const int period, const double a)
{
    int n;

    for (n = 0; n < N; n++)
        data[n] = ((n / period) % 2 ? a : 1.0) * sin(2.0 * M_PI * n / period);
}

UTEST(mcleod_f0, first_key_maximum_within_threshold_of_the_highest_wins)
{
    const int N = 512;
    const double sr = 44100.0;
    double data[512];
    double result = 0.0;

    alternating_sine(data, N, 16, 0.7);
    ASSERT_EQ(xtract_mcleod_f0(xttest_context(), data, N, &sr, &result), XTRACT_SUCCESS);
    CHECK_REL(result, sr / 16.0, 2e-3);
}

UTEST(mcleod_f0, key_maximum_below_threshold_yields_to_the_next)
{
    const int N = 512;
    const double sr = 44100.0;
    double data[512];
    double result = 0.0;

    alternating_sine(data, N, 16, 0.4);
    ASSERT_EQ(xtract_mcleod_f0(xttest_context(), data, N, &sr, &result), XTRACT_SUCCESS);
    CHECK_REL(result, sr / 32.0, 2e-3);
}

UTEST(mcleod_f0, threshold_is_relative_to_the_highest_key_maximum)
{
    /* An exponential decay with time constant T scales the NSDF at lag P to
     * sech(P / T). With T = P that is 0.65: the lag-P key maximum is itself
     * the highest and must still be accepted, since the threshold is a
     * fraction of the highest key maximum, not of 1. */
    const int N = 512;
    const double sr = 44100.0;
    double data[512];
    double result = 0.0;
    int n;

    for (n = 0; n < N; n++)
        data[n] = exp(-n / 16.0) * sin(2.0 * M_PI * n / 16.0);

    ASSERT_EQ(xtract_mcleod_f0(xttest_context(), data, N, &sr, &result), XTRACT_SUCCESS);
    CHECK_REL(result, sr / 16.0, 1e-2);
}

UTEST(mcleod_f0, zero_crossings_that_land_exactly_on_zero_bound_the_regions)
{
    /* 1, 0, -1, 0 repeating has an NSDF of exactly 0, -1, 0, 1 at lags 1 to
     * 4, so every region boundary sits on an exact zero. */
    const int N = 64;
    const double sr = 44100.0;
    double data[64];
    double result = 0.0;
    int n;

    for (n = 0; n < N; n++)
        data[n] = (n % 2) ? 0.0 : (n % 4 ? -1.0 : 1.0);

    ASSERT_EQ(xtract_mcleod_f0(xttest_context(), data, N, &sr, &result), XTRACT_SUCCESS);
    CHECK_REL(result, sr / 4.0, 1e-9);
}

UTEST(mcleod_f0, a_lag_at_which_the_nsdf_is_0_ends_a_positive_region)
{
    /* Impulses of 1, 2, 1 and 2 every 8 elements. The NSDF is 12/19 at lag
     * 8, 2/3 at lag 16, 2/7 at lag 24 and 0 at every other lag, so each
     * multiple of 8 is a region of its own. The first key maximum is above
     * 0.8 of the highest */
    double data[64] = {0};
    const double sr = 44100.0;
    double result = 0.0;

    data[0] = data[16] = 1.0;
    data[8] = data[24] = 2.0;
    ASSERT_EQ(xtract_mcleod_f0(xttest_context(), data, 64, &sr, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, sr / 8.0);
}

UTEST(mcleod_f0, of_a_single_element_has_no_result_and_nor_has_its_confidence)
{
    const double data[1] = {0.5};
    const double sr = 44100.0;
    double result = -1.0;

    ASSERT_EQ(xtract_mcleod_f0(xttest_context(), data, 1, &sr, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_signal_confidence(xttest_context(), data, 1, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(mcleod_f0, key_maximum_height_is_the_interpolated_peak_not_the_sample)
{
    /* A period of 4.5 samples puts the first NSDF peak between lags 4 and 5,
     * both 0.766, while lag 9 is exactly 1. The lag-4 region only clears the
     * 0.8 threshold through its parabolic height (0.92); taken at face value
     * it would lose to lag 9 and the pitch would be an octave low. */
    const int N = 512;
    const double sr = 44100.0;
    const double period = 4.5;
    double data[512];
    double result = 0.0;
    int n;

    for (n = 0; n < N; n++)
        data[n] = sin(2.0 * M_PI * n / period);

    ASSERT_EQ(xtract_mcleod_f0(xttest_context(), data, N, &sr, &result), XTRACT_SUCCESS);
    CHECK_REL(result, sr / period, 1e-3);
}

UTEST(mcleod_f0, a_period_longer_than_half_the_window_gives_no_result)
{
    /* Period 60 in 64 samples: no lag up to 32 completes a cycle, so the
     * NSDF has no key maximum within the scanned lags */
    const int N = 64;
    const double sr = 44100.0;
    double data[64];
    double result = -1.0;
    int n;

    for (n = 0; n < N; n++)
        data[n] = cos(2.0 * M_PI * n / 60.0);

    ASSERT_EQ(xtract_mcleod_f0(xttest_context(), data, N, &sr, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(mcleod_f0, a_region_still_rising_at_the_last_scanned_lag_has_no_key_maximum)
{
    /* Period 70 in 128 samples: the positive region around lag 70 is still
     * rising when the scan stops at lag 64, so the lag beyond the scan is
     * higher than any scanned one and the region has no maximum of its own */
    const int N = 128;
    const double sr = 44100.0;
    double data[128];
    double result = -1.0;
    int n;

    for (n = 0; n < N; n++)
        data[n] = cos(2.0 * M_PI * n / 70.0);

    ASSERT_EQ(xtract_mcleod_f0(xttest_context(), data, N, &sr, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(mcleod_f0, every_period_up_to_half_the_window_is_found_and_none_beyond)
{
    const int N = 128;
    const double sr = 44100.0;
    double data[128];
    double f0, periodicity;
    int period, n;

    for (period = 2; period < N; period++)
    {
        for (n = 0; n < N; n++)
            data[n] = cos(2.0 * M_PI * n / period);

        if (period <= N / 2)
        {
            ASSERT_EQ(xtract_mcleod_f0(xttest_context(), data, N, &sr, &f0), XTRACT_SUCCESS);
            CHECK_REL(f0, sr / period, 1e-2);
            ASSERT_EQ(xtract_periodicity(xttest_context(), data, N, NULL, &periodicity), XTRACT_SUCCESS);
            ASSERT_GE(periodicity, 0.95);
        }
        else
        {
            ASSERT_EQ(xtract_mcleod_f0(xttest_context(), data, N, &sr, &f0), XTRACT_NO_RESULT);
            ASSERT_EQ(xtract_periodicity(xttest_context(), data, N, NULL, &periodicity), XTRACT_NO_RESULT);
        }
    }
}

UTEST(mcleod_f0, a_peak_on_the_last_scanned_lag_is_interpolated)
{
    /* cos with period N / 2 peaks exactly on the last lag scanned, so the
     * region is kept and the interpolation reads the lag beyond the scan;
     * the shrinking window makes the two neighbours unequal, which moves
     * the peak slightly */
    const int N = 128;
    const double sr = 44100.0;
    double data[128];
    double result = 0.0;
    int n;

    for (n = 0; n < N; n++)
        data[n] = cos(2.0 * M_PI * n / (N / 2));

    ASSERT_EQ(xtract_mcleod_f0(xttest_context(), data, N, &sr, &result), XTRACT_SUCCESS);
    CHECK_REL(result, sr / (N / 2), 1e-3);
}

/* ===== Flatness numerical stability ===== */

UTEST(scalar, flatness_stability_constant)
{
    double result = 0.0;
    double data[] = {1.0, 1.0, 1.0, 1.0};
    int rv = xtract_flatness(NULL, data, 4, NULL, &result);
    ASSERT_EQ(rv, XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, 1e-10);
}

UTEST(scalar, flatness_of_a_spectrum_with_an_empty_bin_is_0)
{
    /* The geometric mean of coefficients one of which is 0 is 0 */
    double result = -1.0;
    double single[] = {1.0, 0.0, 0.0, 0.0};
    double one_empty[] = {1.0, 0.0, 1.0, 1.0};

    ASSERT_EQ(xtract_flatness(NULL, single, 4, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_flatness(NULL, one_empty, 4, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, flatness_stability_large_n)
{
    /* The old direct multiplication approach would underflow to zero for 512
     * bins of typical spectral magnitudes (0.001-0.1). The log-domain
     * approach must handle this correctly. */
    double result = 0.0;
    const int N = 512;
    double data[512];
    int i;
    int rv;

    for (i = 0; i < N; i++)
        data[i] = 0.01 + 0.09 * (double)i / N; /* values in [0.01, 0.1] */

    rv = xtract_flatness(NULL, data, N, NULL, &result);
    ASSERT_EQ(rv, XTRACT_SUCCESS);
    ASSERT_GT(result, 0.0);
    ASSERT_LE(result, 1.0);
    ASSERT_TRUE(isfinite(result));
}

UTEST(scalar, flatness_stability_n4096)
{
    double result = 0.0;
    const int N = 4096;
    double data[4096];
    int i;
    int rv;

    for (i = 0; i < N; i++)
        data[i] = 0.001 + 0.009 * (double)i / N; /* values in [0.001, 0.01] */

    rv = xtract_flatness(NULL, data, N, NULL, &result);
    ASSERT_EQ(rv, XTRACT_SUCCESS);
    ASSERT_GT(result, 0.0);
    ASSERT_LE(result, 1.0);
    ASSERT_TRUE(isfinite(result));
}

UTEST(scalar, flatness_stability_all_zero)
{
    double result = 0.0;
    double data[] = {0.0, 0.0, 0.0, 0.0};
    int rv = xtract_flatness(NULL, data, 4, NULL, &result);
    ASSERT_EQ(rv, XTRACT_NO_RESULT);
}

/* The tristimulus features divide the sum of the harmonics into three parts
 * by harmonic number: the first harmonic, the second to the fourth, and the
 * fifth upwards. The input is the coefficients of the harmonics in order,
 * then their frequencies. The six harmonics below sum to 17 and the three
 * parts hold 4, 3 + 2 + 1 = 6 and 5 + 2 = 7. */
static const double TRISTIMULUS_HARMONICS[12] = {4.0, 3.0, 2.0, 1.0, 5.0, 2.0,
                                                 100.0, 200.0, 300.0, 400.0, 500.0, 600.0};

UTEST(scalar, tristimulus_1_is_the_part_of_the_sum_in_the_first_harmonic)
{
    double result = -1.0;

    ASSERT_EQ(xtract_tristimulus_1(NULL, TRISTIMULUS_HARMONICS, 12, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 4.0 / 17.0, EPSILON);
}

UTEST(scalar, tristimulus_2_is_the_part_of_the_sum_in_harmonics_two_to_four)
{
    double result = -1.0;

    ASSERT_EQ(xtract_tristimulus_2(NULL, TRISTIMULUS_HARMONICS, 12, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 6.0 / 17.0, EPSILON);
}

UTEST(scalar, tristimulus_3_is_the_part_of_the_sum_in_harmonics_five_and_above)
{
    double result = -1.0;

    ASSERT_EQ(xtract_tristimulus_3(NULL, TRISTIMULUS_HARMONICS, 12, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 7.0 / 17.0, EPSILON);
}

UTEST(scalar, tristimulus_parts_sum_to_one)
{
    double t1 = 0.0, t2 = 0.0, t3 = 0.0;

    ASSERT_EQ(xtract_tristimulus_1(NULL, TRISTIMULUS_HARMONICS, 12, NULL, &t1), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_tristimulus_2(NULL, TRISTIMULUS_HARMONICS, 12, NULL, &t2), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_tristimulus_3(NULL, TRISTIMULUS_HARMONICS, 12, NULL, &t3), XTRACT_SUCCESS);
    CHECK_REL(t1 + t2 + t3, 1.0, EPSILON);
}

UTEST(scalar, tristimulus_takes_fewer_harmonics_than_a_part_spans)
{
    /* Three harmonics: the second part holds the second and third. */
    double data[] = {4.0, 3.0, 2.0,
                     100.0, 200.0, 300.0};
    double fundamental[] = {4.0, 100.0};
    double result = -1.0;

    ASSERT_EQ(xtract_tristimulus_2(NULL, data, 6, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 5.0 / 9.0, EPSILON);

    ASSERT_EQ(xtract_tristimulus_1(NULL, fundamental, 2, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 1.0);
}

UTEST(scalar, tristimulus_passes_over_empty_elements_wherever_they_stand)
{
    /* The six harmonics above among empty elements, of which one has an
     * amplitude left in it. */
    const double empty = XTRACT_EMPTY_FREQUENCY;
    double data[] = {0.0, 4.0, 3.0, 9.0, 2.0, 1.0, 0.0, 5.0, 2.0, 0.0,
                     empty, 100.0, 200.0, empty, 300.0, 400.0, -0.5, 500.0, 600.0, empty};
    double result = -1.0;

    ASSERT_EQ(xtract_tristimulus_1(NULL, data, 20, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 4.0 / 17.0, EPSILON);
    ASSERT_EQ(xtract_tristimulus_2(NULL, data, 20, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 6.0 / 17.0, EPSILON);
    ASSERT_EQ(xtract_tristimulus_3(NULL, data, 20, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 7.0 / 17.0, EPSILON);
}

UTEST(scalar, tristimulus_is_0_when_its_part_is_0_and_the_sum_is_not)
{
    double no_fundamental[] = {0.0, 3.0, 2.0, 1.0, 5.0, 2.0,
                               100.0, 200.0, 300.0, 400.0, 500.0, 600.0};
    double no_middle[] = {4.0, 0.0, 0.0, 0.0, 5.0, 2.0,
                          100.0, 200.0, 300.0, 400.0, 500.0, 600.0};
    double four_harmonics[] = {4.0, 3.0, 2.0, 1.0,
                               100.0, 200.0, 300.0, 400.0};
    double fundamental[] = {4.0, 100.0};
    double result = -1.0;

    ASSERT_EQ(xtract_tristimulus_1(NULL, no_fundamental, 12, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_tristimulus_2(NULL, no_middle, 12, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_tristimulus_3(NULL, four_harmonics, 8, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_tristimulus_2(NULL, fundamental, 2, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_tristimulus_3(NULL, fundamental, 2, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, tristimulus_gives_no_result_when_the_sum_is_0)
{
    double silent[] = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                       100.0, 200.0, 300.0, 400.0, 500.0, 600.0};
    double result = -1.0;

    ASSERT_EQ(xtract_tristimulus_1(NULL, silent, 12, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_tristimulus_2(NULL, silent, 12, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_tristimulus_3(NULL, silent, 12, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, tristimulus_and_odd_even_ratio_reject_an_odd_or_short_input)
{
    double data[] = {4.0, 3.0, 100.0, 200.0};
    int lengths[] = {3, 1, 0, -2};
    double result;
    size_t i;

    for (i = 0; i < sizeof lengths / sizeof lengths[0]; i++)
    {
        result = -1.0;
        ASSERT_EQ(xtract_tristimulus_1(NULL, data, lengths[i], NULL, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
        result = -1.0;
        ASSERT_EQ(xtract_tristimulus_2(NULL, data, lengths[i], NULL, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
        result = -1.0;
        ASSERT_EQ(xtract_tristimulus_3(NULL, data, lengths[i], NULL, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
        result = -1.0;
        ASSERT_EQ(xtract_odd_even_ratio(NULL, data, lengths[i], NULL, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
    }
}

/* ===== xtract_odd_even_ratio ===== */

UTEST(scalar, odd_even_ratio_divides_the_odd_harmonics_by_the_even_ones)
{
    /* Harmonics 1, 3 and 5: 3.0 + 2.0 + 1.0 = 6.0
     * Harmonics 2 and 4: 0.5 + 0.25 = 0.75 */
    double data[] = {3.0, 0.5, 2.0, 0.25, 1.0,
                     100.0, 200.0, 300.0, 400.0, 500.0};
    double result = 0.0;

    ASSERT_EQ(xtract_odd_even_ratio(NULL, data, 10, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 8.0, EPSILON);
}

UTEST(scalar, odd_even_ratio_passes_over_empty_elements_wherever_they_stand)
{
    /* The five harmonics above among empty elements, of which one has an
     * amplitude left in it. */
    const double empty = XTRACT_EMPTY_FREQUENCY;
    double data[] = {0.0, 3.0, 0.5, 9.0, 2.0, 0.25, 0.0, 1.0,
                     empty, 100.0, 200.0, -0.5, 300.0, 400.0, empty, 500.0};
    double result = 0.0;

    ASSERT_EQ(xtract_odd_even_ratio(NULL, data, 16, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 8.0, EPSILON);
}

UTEST(scalar, odd_even_ratio_counts_a_harmonic_of_0_at_a_frequency)
{
    /* Harmonics 1 and 3: 3.0 + 0.5; harmonics 2 and 4: 0.0 + 2.0 */
    double data[] = {3.0, 0.0, 0.5, 2.0,
                     100.0, 200.0, 300.0, 400.0};
    double result = 0.0;

    ASSERT_EQ(xtract_odd_even_ratio(NULL, data, 8, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.75, EPSILON);
}

UTEST(scalar, odd_even_ratio_is_0_when_the_odd_harmonics_sum_to_0_and_the_even_ones_do_not)
{
    double no_odd[] = {0.0, 0.5, 0.0, 0.25,
                       100.0, 200.0, 300.0, 400.0};
    double result = -1.0;

    ASSERT_EQ(xtract_odd_even_ratio(NULL, no_odd, 8, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, odd_even_ratio_gives_no_result_when_the_even_harmonics_sum_to_0)
{
    double one_harmonic[] = {3.0, 100.0};
    double no_even[] = {3.0, 0.0, 2.0, 0.0,
                        100.0, 200.0, 300.0, 400.0};
    double silent[] = {0.0, 0.0, 100.0, 200.0};
    double result = -1.0;

    ASSERT_EQ(xtract_odd_even_ratio(NULL, one_harmonic, 2, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_odd_even_ratio(NULL, no_even, 8, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_odd_even_ratio(NULL, silent, 4, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, tristimulus_and_odd_even_ratio_of_a_harmonic_spectrum)
{
    /* Bins 100 Hz apart and a fundamental of 200 Hz: harmonics of 1, 0.5
     * and 0.25 at bins 2, 4 and 6. */
    double spectrum[16] = {0.0, 0.2, 1.0, 0.2, 0.5, 0.2, 0.25, 0.2,
                           0.0, 100.0, 200.0, 300.0, 400.0, 500.0, 600.0, 700.0};
    double harmonics[16];
    double argv[2] = {200.0, 0.2};
    double result = 0.0;

    ASSERT_EQ(xtract_harmonic_spectrum(NULL, spectrum, 16, argv, harmonics), XTRACT_SUCCESS);

    ASSERT_EQ(xtract_tristimulus_1(NULL, harmonics, 16, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0 / 1.75, EPSILON);
    ASSERT_EQ(xtract_tristimulus_2(NULL, harmonics, 16, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.75 / 1.75, EPSILON);
    ASSERT_EQ(xtract_odd_even_ratio(NULL, harmonics, 16, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.25 / 0.5, EPSILON);
}

UTEST(scalar, spectral_inharmonicity_harmonic)
{
    /* Every partial sits exactly on a multiple of the fundamental, so
     * |freq - h*fund| is zero for all bins. */
    double fund = 100.0;
    double result = -1.0;
    double data[] = {1.0, 1.0, 100.0, 200.0};
    int rv = xtract_spectral_inharmonicity(NULL, data, 4, &fund, &result);
    ASSERT_EQ(rv, XTRACT_SUCCESS);
    CHECK_NEAR(result, 0.0, EPSILON);
}

UTEST(scalar, spectral_inharmonicity_detuned)
{
    /* result = 2 * sum(|f - h*fund| * a^2) / (fund * sum(a^2)).
     * Bin 0 (100 Hz) is on pitch; bin 1 (205 Hz, h=2) is 5 Hz sharp.
     * = 2 * (5 * 1) / (100 * 2) = 10 / 200 = 0.05 */
    double fund = 100.0;
    double result = -1.0;
    double data[] = {1.0, 1.0, 100.0, 205.0};
    int rv = xtract_spectral_inharmonicity(NULL, data, 4, &fund, &result);
    ASSERT_EQ(rv, XTRACT_SUCCESS);
    CHECK_REL(result, 0.05, EPSILON);
}

UTEST(scalar, spectral_inharmonicity_finds_a_harmonic_number_above_the_largest_int)
{
    /* 3000000000.25 Hz is 0.25 Hz above harmonic 3000000000 of 1 Hz, so
     * result = 2 * 0.25 / 1 */
    double fund = 1.0;
    double result = -1.0;
    double data[] = {0.0, 1.0, 0.0, 3000000000.25};

    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, data, 4, &fund, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.5);
}

UTEST(scalar, spectral_inharmonicity_is_zero_for_a_peak_on_a_harmonic_above_two_to_the_52)
{
    /* The ratio of the frequency to the fundamental is 2^52 + 1 exactly */
    double data[2] = {1.0, 1.0 + DBL_EPSILON};
    double fund = DBL_EPSILON;
    double result = -1.0;

    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, data, 2, &fund, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_inharmonicity_is_finite_for_a_fundamental_far_below_a_peak)
{
    /* The frequency 2^30 is 2^1030 / 3 times the fundamental 3 * 2^-1000, a
     * ratio no double holds. 2^1030 is one more than a multiple of 3, so the
     * peak is 2^-1000 above its harmonic, a third of the fundamental */
    double data[2] = {1.0, ldexp(1.0, 30)};
    double fund = ldexp(3.0, -1000);
    double result = -1.0;

    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, data, 2, &fund, &result), XTRACT_SUCCESS);
    ASSERT_TRUE(isfinite(result));
    CHECK_REL(result, 2.0 / 3.0, 1e-15);
}

UTEST(scalar, spectral_inharmonicity_leaves_out_a_peak_below_half_the_fundamental)
{
    double fund = 200.0;
    double result = -1.0;
    double below_and_on[] = {1.0, 1.0, 40.0, 200.0};
    double below_only[] = {0.0, 1.0, 0.0, 40.0};

    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, below_and_on, 4, &fund, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, below_only, 4, &fund, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    below_only[3] = nextafter(100.0, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, below_only, 4, &fund, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_inharmonicity_counts_a_peak_at_half_the_fundamental_and_no_empty_element)
{
    /* Both peaks have coefficient 1 and the one at 400 Hz is on its multiple,
     * so the result is 2 d / (200 * 2) for the distance d of the other peak
     * from its multiple when that peak counts, and 0 when it is left out.
     * A peak at half the fundamental is harmonic 1, d = 100 Hz. An element
     * with a frequency below 0 is empty whatever its coefficient */
    double fund = 200.0;
    double result = -1.0;
    double at_half[] = {1.0, 1.0, 100.0, 400.0};
    double empty[] = {1.0, 1.0, XTRACT_EMPTY_FREQUENCY, 400.0};
    double far_below[] = {1.0, 1.0, -350.0, 400.0};

    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, at_half, 4, &fund, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.5, EPSILON);
    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, empty, 4, &fund, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, far_below, 4, &fund, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_inharmonicity_takes_the_largest_peak_of_a_harmonic)
{
    /* The peak at 100 Hz is on harmonic 1 and those at 190 and 205 Hz are 10
     * and 5 Hz from harmonic 2. With the squared coefficient s of the one
     * that counts, at a distance d, the result is 2 d s / (100 (1 + s)) */
    double fund = 100.0;
    double result = -1.0;
    double larger_and_nearer_last[] = {1.0, 1.0, 2.0, 100.0, 190.0, 205.0};
    double larger_and_further_first[] = {1.0, 2.0, 1.0, 100.0, 190.0, 205.0};
    double larger_and_further_last[] = {1.0, 1.0, 2.0, 100.0, 195.0, 210.0};

    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, larger_and_nearer_last, 6, &fund, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.08, EPSILON);
    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, larger_and_further_first, 6, &fund, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.16, EPSILON);
    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, larger_and_further_last, 6, &fund, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.16, EPSILON);
}

UTEST(scalar, spectral_inharmonicity_takes_the_nearest_of_the_equally_large_peaks_of_a_harmonic)
{
    /* The peak at 100 Hz is on harmonic 1 and the others are nearest to
     * harmonic 2. The largest of those have a squared coefficient of 4, so
     * the result is 2 d 4 / (100 * 5) for the least of their distances d */
    double fund = 100.0;
    double result = -1.0;
    double nearer_last[] = {1.0, 2.0, 2.0, 100.0, 190.0, 205.0};
    double nearer_first[] = {1.0, 2.0, 2.0, 100.0, 195.0, 210.0};
    double a_smaller_peak_nearest[] = {1.0, 2.0, 2.0, 1.0, 100.0, 190.0, 195.0, 201.0};

    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, nearer_last, 6, &fund, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.08, EPSILON);
    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, nearer_first, 6, &fund, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.08, EPSILON);
    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, a_smaller_peak_nearest, 8, &fund, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.08, EPSILON);
}

UTEST(scalar, spectral_inharmonicity_gives_a_peak_half_way_between_two_harmonics_to_the_upper_one)
{
    /* 250 Hz is half way between harmonics 2 and 3 of 100 Hz and 350 Hz half
     * way between 3 and 4. Each belongs to the upper harmonic, whose larger
     * peak is on it, so every peak that counts is on a harmonic */
    double fund = 100.0;
    double result = -1.0;
    double below_an_odd_harmonic[] = {1.0, 2.0, 3.0, 200.0, 250.0, 300.0};
    double below_an_even_harmonic[] = {1.0, 2.0, 3.0, 300.0, 350.0, 400.0};

    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, below_an_odd_harmonic, 6, &fund, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, below_an_even_harmonic, 6, &fund, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_inharmonicity_rejects_a_frequency_that_falls_or_is_nan)
{
    double fund = 100.0;
    double result = -1.0;
    double falling[] = {1.0, 1.0, 205.0, 100.0};
    double not_a_number[] = {1.0, 1.0, 100.0, NAN};
    double equal[] = {1.0, 2.0, 205.0, 205.0};
    double falling_past_an_empty_element[] = {1.0, 1.0, 1.0, 205.0, XTRACT_EMPTY_FREQUENCY, 100.0};

    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, falling, 4, &fund, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, not_a_number, 4, &fund, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, falling_past_an_empty_element, 6, &fund, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, equal, 4, &fund, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.1, EPSILON);
}

UTEST(scalar, spectral_inharmonicity_is_unchanged_by_a_peak_with_a_coefficient_of_0)
{
    double fund = 100.0;
    double with = -1.0, without = -1.0;
    double peaks[] = {1.0, 2.0, 100.0, 205.0};
    double and_a_silent_one[] = {1.0, 0.0, 2.0, 100.0, 150.0, 205.0};

    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, peaks, 4, &fund, &without), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, and_a_silent_one, 6, &fund, &with), XTRACT_SUCCESS);
    ASSERT_GT(without, 0.0);
    ASSERT_EQ(with, without);
}

UTEST(scalar, spectral_inharmonicity_passes_over_a_coefficient_of_0_whose_harmonic_overflows)
{
    /* Harmonic 2 of the fundamental is above the largest double, and the
     * peak nearest it has no coefficient. */
    double fund = 1e308;
    double result = -1.0;
    double data[] = {1.0, 0.0, 1e308, 1.7e308};

    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, data, 4, &fund, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_inharmonicity_zero_fundamental)
{
    double result = -1.0;
    double data[] = {1.0, 1.0, 100.0, 205.0};
    double zero = 0.0;
    int rv = xtract_spectral_inharmonicity(NULL, data, 4, &zero, &result);
    ASSERT_EQ(rv, XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_inharmonicity_all_zero_amplitude)
{
    double fund = 100.0;
    double result = -1.0;
    double data[] = {0.0, 0.0, 100.0, 205.0};
    int rv = xtract_spectral_inharmonicity(NULL, data, 4, &fund, &result);
    ASSERT_EQ(rv, XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, peak_last_sample_is_maximum)
{
    /* current = data[N-1] = 10, maximum = 10, average = 16/4 = 4,
     * threshold = 0, so current >= average + threshold. */
    double result = -1.0;
    double data[] = {1.0, 2.0, 3.0, 10.0};
    double threshold = 0.0;
    int rv = xtract_peak(NULL, data, 4, &threshold, &result);
    ASSERT_EQ(rv, XTRACT_SUCCESS);
    CHECK_REL(result, 10.0, EPSILON);
}

UTEST(scalar, peak_rejects_empty_input)
{
    double result = 1.0;
    double data[1] = {5.0};
    double threshold = 0.0;

    ASSERT_EQ(xtract_peak(NULL, data, 0, &threshold, &result), XTRACT_ARGUMENT_ERROR);
    CHECK_REL(result, 0.0, EPSILON);
    /* A single sample is its own maximum and equals the average */
    ASSERT_EQ(xtract_peak(NULL, data, 1, &threshold, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 5.0, EPSILON);
}

UTEST(scalar, peak_last_sample_not_maximum)
{
    double result = -1.0;
    double data[] = {1.0, 10.0, 3.0, 2.0};
    double threshold = 0.0;
    int rv = xtract_peak(NULL, data, 4, &threshold, &result);
    ASSERT_EQ(rv, XTRACT_NO_RESULT);
}

UTEST(scalar, peak_below_threshold)
{
    /* current = maximum = 4, average = 2.5, threshold = 5, so
     * current < average + threshold (4 < 7.5). */
    double result = -1.0;
    double data[] = {1.0, 2.0, 3.0, 4.0};
    double threshold = 5.0;
    int rv = xtract_peak(NULL, data, 4, &threshold, &result);
    ASSERT_EQ(rv, XTRACT_NO_RESULT);
}

/* ===== Argument contract ===== */

#define ASSERT_REJECTED(call)                     \
    do                                            \
    {                                             \
        result = 1.0;                             \
        ASSERT_EQ((call), XTRACT_ARGUMENT_ERROR); \
        ASSERT_EQ(result, 0.0);                   \
    } while (0)

UTEST(scalar, statistics_reject_too_few_elements_and_a_deviation_that_is_not_given)
{
    double data[2] = {1.0, 3.0};
    double deviation = 1.0;
    double result;

    ASSERT_REJECTED(xtract_mean(NULL, data, 0, NULL, &result));
    ASSERT_REJECTED(xtract_variance(NULL, data, 1, NULL, &result));
    ASSERT_REJECTED(xtract_average_deviation(NULL, data, 0, NULL, &result));
    ASSERT_REJECTED(xtract_skewness(NULL, data, 0, &deviation, &result));
    ASSERT_REJECTED(xtract_skewness(NULL, data, 2, NULL, &result));
    ASSERT_REJECTED(xtract_kurtosis(NULL, data, 0, &deviation, &result));
    ASSERT_REJECTED(xtract_kurtosis(NULL, data, 2, NULL, &result));

    ASSERT_EQ(xtract_mean(NULL, data, 1, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, EPSILON);
    ASSERT_EQ(xtract_variance(NULL, data, 2, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 2.0, EPSILON);
    ASSERT_EQ(xtract_average_deviation(NULL, data, 2, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, EPSILON);
    ASSERT_EQ(xtract_average_deviation(NULL, data, 1, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_skewness(NULL, data, 1, &deviation, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_kurtosis(NULL, data, 1, &deviation, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, -3.0);
}

/* Seven whole numbers above 2^50 whose mean, 2^50 + 22 / 7, is not a double.
 * Their differences from it are the sevenths -1, -15, 6, -15, 13, -8 and 20 */
static const double FAR_FROM_ZERO[7] = {0x1p50 + 3.0, 0x1p50 + 1.0, 0x1p50 + 4.0, 0x1p50 + 1.0, 0x1p50 + 5.0, 0x1p50 + 2.0, 0x1p50 + 6.0};

UTEST(scalar, variance_of_a_series_far_from_zero_is_that_of_its_differences_from_the_mean)
{
    double result;

    ASSERT_EQ(xtract_variance(NULL, FAR_FROM_ZERO, 7, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 80.0 / 21.0, 4.0 * DBL_EPSILON);
}

UTEST(scalar, average_deviation_of_a_series_far_from_zero_is_that_of_its_differences_from_the_mean)
{
    double result;

    ASSERT_EQ(xtract_average_deviation(NULL, FAR_FROM_ZERO, 7, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 78.0 / 49.0, 4.0 * DBL_EPSILON);
}

UTEST(scalar, skewness_of_a_series_far_from_zero_is_that_of_its_differences_from_the_mean)
{
    const double deviation = 2.0;
    double result;

    ASSERT_EQ(xtract_skewness(NULL, FAR_FROM_ZERO, 7, &deviation, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 225.0 / 1372.0, 16.0 * DBL_EPSILON);
}

UTEST(scalar, kurtosis_of_a_series_far_from_zero_is_that_of_its_differences_from_the_mean)
{
    const double deviation = 2.0;
    double result;

    ASSERT_EQ(xtract_kurtosis(NULL, FAR_FROM_ZERO, 7, &deviation, &result), XTRACT_SUCCESS);
    CHECK_REL(result, -18269.0 / 9604.0, 16.0 * DBL_EPSILON);
}

/* The mean is -2^1021, and the differences from it are -3 and 1, 1, 1 times
 * 2^1021 */
UTEST(scalar, average_deviation_skewness_and_kurtosis_are_found_when_the_offsets_from_the_first_element_overflow)
{
    const double data[] = {-0x1p1023, 0.0, 0.0, 0.0};
    const double deviation = 0x1p1021;
    double result = 0.0;

    ASSERT_EQ(xtract_average_deviation(NULL, data, 4, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0x1.8p1021);
    ASSERT_EQ(xtract_skewness(NULL, data, 4, &deviation, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, -6.0);
    ASSERT_EQ(xtract_kurtosis(NULL, data, 4, &deviation, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 18.0);
}

UTEST(scalar, standard_deviation_rejects_a_negative_variance_and_a_null_argv)
{
    double variance = -1.0;
    double result;

    ASSERT_REJECTED(xtract_standard_deviation(NULL, NULL, 0, &variance, &result));
    ASSERT_REJECTED(xtract_standard_deviation(NULL, NULL, 0, NULL, &result));
    ASSERT_REJECTED(xtract_spectral_standard_deviation(NULL, NULL, 0, &variance, &result));
    ASSERT_REJECTED(xtract_spectral_standard_deviation(NULL, NULL, 0, NULL, &result));

    variance = 0.0;
    ASSERT_EQ(xtract_standard_deviation(NULL, NULL, 0, &variance, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_spectral_standard_deviation(NULL, NULL, 0, &variance, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, magnitude_features_reject_too_few_elements_and_a_null_argv)
{
    double data[3] = {1.0, 2.0, 3.0};
    double threshold = 0.0;
    double result;

    ASSERT_REJECTED(xtract_zcr(NULL, data, 0, NULL, &result));
    ASSERT_REJECTED(xtract_flatness(NULL, data, 0, NULL, &result));
    ASSERT_REJECTED(xtract_rms_amplitude(NULL, data, 0, NULL, &result));
    ASSERT_REJECTED(xtract_sum(NULL, data, 0, NULL, &result));
    ASSERT_REJECTED(xtract_nonzero_count(NULL, data, 0, NULL, &result));
    ASSERT_REJECTED(xtract_lowest_value(NULL, data, 0, &threshold, &result));
    ASSERT_REJECTED(xtract_lowest_value(NULL, data, 3, NULL, &result));
    ASSERT_REJECTED(xtract_peak(NULL, data, 3, NULL, &result));

    ASSERT_EQ(xtract_zcr(NULL, data, 1, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_flatness(NULL, data, 1, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_rms_amplitude(NULL, data, 1, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_sum(NULL, data, 1, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_nonzero_count(NULL, data, 1, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_lowest_value(NULL, data, 1, &threshold, &result), XTRACT_SUCCESS);
}

UTEST(scalar, rolloff_rejects_a_percentile_outside_0_to_100_and_a_null_argv)
{
    double data[4] = {1.0, 1.0, 1.0, 1.0};
    double argv[2] = {100.0, 101.0};
    double result;

    ASSERT_REJECTED(xtract_rolloff(NULL, data, 4, argv, &result));
    argv[1] = -1.0;
    ASSERT_REJECTED(xtract_rolloff(NULL, data, 4, argv, &result));
    argv[1] = 50.0;
    ASSERT_REJECTED(xtract_rolloff(NULL, data, 0, argv, &result));
    ASSERT_REJECTED(xtract_rolloff(NULL, data, 4, NULL, &result));

    ASSERT_EQ(xtract_rolloff(NULL, data, 4, argv, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 100.0, EPSILON);
}

UTEST(scalar, argv_only_features_reject_a_null_argv)
{
    double result;

    ASSERT_REJECTED(xtract_flatness_db(NULL, NULL, 0, NULL, &result));
    ASSERT_REJECTED(xtract_irregularity_k(NULL, NULL, 0, NULL, &result));
    ASSERT_REJECTED(xtract_tonality(NULL, NULL, 0, NULL, &result));
    ASSERT_REJECTED(xtract_crest(NULL, NULL, 0, NULL, &result));
    ASSERT_REJECTED(xtract_noisiness(NULL, NULL, 0, NULL, &result));
    ASSERT_REJECTED(xtract_midicent(NULL, NULL, 0, NULL, &result));
}

UTEST(scalar, pitch_detectors_reject_an_empty_input_and_a_null_argv)
{
    double data[64] = {0};
    double sr = 44100.0;
    double result;

    ASSERT_REJECTED(xtract_f0(xttest_context(), data, 0, &sr, &result));
    ASSERT_REJECTED(xtract_f0(xttest_context(), data, 64, NULL, &result));
    ASSERT_REJECTED(xtract_failsafe_f0(xttest_context(), data, 0, &sr, &result));
    ASSERT_REJECTED(xtract_failsafe_f0(xttest_context(), data, 64, NULL, &result));
    ASSERT_REJECTED(xtract_mcleod_f0(xttest_context(), data, 0, &sr, &result));
    ASSERT_REJECTED(xtract_mcleod_f0(xttest_context(), data, 64, NULL, &result));
}

UTEST(scalar, spectral_features_reject_an_odd_or_too_short_input_and_a_null_argv)
{
    double data[4] = {1.0, 2.0, 100.0, 200.0};
    double deviation = 50.0;
    double f0 = 100.0;
    double harmonics = 3.0;
    double result;

    ASSERT_REJECTED(xtract_spectral_centroid(NULL, data, 3, NULL, &result));
    ASSERT_REJECTED(xtract_spectral_centroid(NULL, data, 0, NULL, &result));
    ASSERT_REJECTED(xtract_spectral_centroid(NULL, data, 1, NULL, &result));
    ASSERT_REJECTED(xtract_spectral_variance(NULL, data, 3, NULL, &result));
    ASSERT_REJECTED(xtract_spectral_skewness(NULL, data, 3, &deviation, &result));
    ASSERT_REJECTED(xtract_spectral_skewness(NULL, data, 4, NULL, &result));
    ASSERT_REJECTED(xtract_spectral_kurtosis(NULL, data, 3, &deviation, &result));
    ASSERT_REJECTED(xtract_spectral_kurtosis(NULL, data, 4, NULL, &result));
    ASSERT_REJECTED(xtract_spectral_slope(NULL, data, 3, NULL, &result));
    ASSERT_REJECTED(xtract_spectral_inharmonicity(NULL, data, 3, &f0, &result));
    ASSERT_REJECTED(xtract_spectral_inharmonicity(NULL, data, 4, NULL, &result));
    ASSERT_REJECTED(xtract_hps(NULL, data, 3, &harmonics, &result));
    ASSERT_REJECTED(xtract_hps(NULL, data, 2, &harmonics, &result));
    ASSERT_REJECTED(xtract_hps(NULL, data, 4, NULL, &result));

    ASSERT_EQ(xtract_spectral_centroid(NULL, data, 2, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 2.0, EPSILON);
    ASSERT_EQ(xtract_spectral_variance(NULL, data, 2, NULL, &result), XTRACT_SUCCESS);
}

UTEST(scalar, spectral_centroid_of_a_silent_spectrum_has_no_result)
{
    double data[4] = {0.0, 0.0, 100.0, 200.0};
    double result = 1.0;

    ASSERT_EQ(xtract_spectral_centroid(NULL, data, 4, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_centroid_of_the_least_amplitude_at_an_infinite_frequency_beside_a_large_one_is_infinite)
{
    double data[4] = {0x1p100, 0x1p-1074, 0.0, INFINITY};
    double result = 0.0;

    ASSERT_EQ(xtract_spectral_centroid(NULL, data, 4, NULL, &result), XTRACT_SUCCESS);
    ASSERT_TRUE(isinf(result) && result > 0.0);
}

typedef int (*spectral_moment)(xtract_context *, const double *, const ptrdiff_t, const void *, double *);

static const spectral_moment spectral_moments[4] = {xtract_spectral_centroid, xtract_spectral_variance,
                                                    xtract_spectral_skewness, xtract_spectral_kurtosis};

UTEST(scalar, spectral_centroid_and_moments_of_a_spectrum_with_a_coefficient_below_0_or_a_nan_are_an_argument_error)
{
    const uint64_t signalling = UINT64_C(0x7FF4000000000000);
    double outside[3] = {-0x1p-1074, NAN, 0.0};
    double deviation = 50.0;
    int moment, i, at;

    memcpy(&outside[2], &signalling, sizeof(signalling));

    for (moment = 0; moment < 4; moment++)
        for (i = 0; i < 3; i++)
            for (at = 0; at < 3; at++)
            {
                double data[6] = {1.0, 2.0, 3.0, 100.0, 200.0, 300.0};
                double result = 1.0;

                data[at] = outside[i];
                ASSERT_EQ(spectral_moments[moment](NULL, data, 6, &deviation, &result), XTRACT_ARGUMENT_ERROR);
                ASSERT_EQ(result, 0.0);
            }
}

UTEST(scalar, spectral_skewness_and_kurtosis_of_a_coefficient_below_0_are_an_argument_error_at_a_deviation_of_0)
{
    double data[4] = {1.0, -1.0, 100.0, 200.0};
    double deviation = 0.0;
    double result = 1.0;

    ASSERT_EQ(xtract_spectral_skewness(NULL, data, 4, &deviation, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = 1.0;
    ASSERT_EQ(xtract_spectral_kurtosis(NULL, data, 4, &deviation, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_centroid_and_moments_take_a_coefficient_of_either_zero_and_an_empty_element)
{
    double data[6] = {0.0, -0.0, 2.0, XTRACT_EMPTY_FREQUENCY, 100.0, 200.0};
    double deviation = 50.0;
    double result = 1.0;

    ASSERT_EQ(xtract_spectral_centroid(NULL, data, 6, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 200.0);
    ASSERT_EQ(xtract_spectral_variance(NULL, data, 6, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_spectral_skewness(NULL, data, 6, &deviation, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_spectral_kurtosis(NULL, data, 6, &deviation, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, -3.0);
}

UTEST(scalar, spectral_centroid_and_moments_of_a_spectrum_with_a_nan_frequency_are_nan)
{
    const uint64_t signalling = UINT64_C(0x7FF4000000000000);
    double data[4] = {1.0, 1.0, 100.0, 0.0};
    double deviation = 50.0;
    double result = 0.0;
    int moment;

    memcpy(&data[3], &signalling, sizeof(signalling));

    for (moment = 0; moment < 4; moment++)
    {
        ASSERT_EQ(spectral_moments[moment](NULL, data, 4, &deviation, &result), XTRACT_SUCCESS);
        ASSERT_TRUE(isnan(result));
    }
}

UTEST(scalar, spectral_centroid_keeps_a_small_amplitude_at_a_large_frequency_beside_amplitudes_at_the_top_of_the_range)
{
    double data[6] = {0x1p1023, 0x1p1023, 0x1p-100, 0.0, 0.0, 0x1p1023};
    double result = 0.0;

    ASSERT_EQ(xtract_spectral_centroid(NULL, data, 6, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0x1p-101);
}

UTEST(scalar, spectral_kurtosis_of_two_equal_amplitudes_at_the_top_of_the_range_is_minus_2)
{
    double data[4] = {0x1p1023, 0x1p1023, 0.0, 32768.0};
    double deviation = 16384.0;
    double result = 0.0;

    ASSERT_EQ(xtract_spectral_kurtosis(NULL, data, 4, &deviation, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, -2.0);
}

/* Amplitudes of 3, 1, 4 and 1 times `amplitude` at 0, 1, 3 and 4 spacings
 * above `frequency`. The centroid is 17 / 9 of a spacing above the
 * frequency, and the variance about it is 188 / 81 squared spacings */
static void spaced_partials(const double amplitude, const double frequency, const double spacing, double *data)
{
    static const double amplitudes[4] = {3.0, 1.0, 4.0, 1.0};
    static const double places[4] = {0.0, 1.0, 3.0, 4.0};
    int k;

    for (k = 0; k < 4; k++)
    {
        data[k] = amplitudes[k] * amplitude;
        data[4 + k] = frequency + places[k] * spacing;
    }
}

static const double SPACED_VARIANCE = 188.0 / 81.0;
static const double SPACED_SKEWNESS = -0.18931413790152274;
static const double SPACED_KURTOSIS = -1.6639882299683113;

#define ASSERT_SPACED_MOMENTS(data, spacing)                                                     \
    do                                                                                           \
    {                                                                                            \
        double deviation = sqrt(SPACED_VARIANCE) * (spacing);                                    \
        double result = 0.0;                                                                     \
                                                                                                 \
        ASSERT_EQ(xtract_spectral_variance(NULL, data, 8, NULL, &result), XTRACT_SUCCESS);       \
        CHECK_REL(result, SPACED_VARIANCE * (spacing) * (spacing), 1e-14);                       \
        ASSERT_EQ(xtract_spectral_skewness(NULL, data, 8, &deviation, &result), XTRACT_SUCCESS); \
        CHECK_REL(result, SPACED_SKEWNESS, 1e-13);                                               \
        ASSERT_EQ(xtract_spectral_kurtosis(NULL, data, 8, &deviation, &result), XTRACT_SUCCESS); \
        CHECK_REL(result, SPACED_KURTOSIS, 1e-13);                                               \
    } while (0)

UTEST(scalar, spectral_moments_of_partials_as_close_as_a_double_at_their_frequency_allows_are_about_their_centroid)
{
    double data[8];

    spaced_partials(1.0, 0x1p30, 0x1p-22, data);
    ASSERT_SPACED_MOMENTS(data, 0x1p-22);
}

UTEST(scalar, spectral_moments_of_close_partials_whose_amplitudes_sum_past_the_range_are_about_their_centroid)
{
    double data[8];

    spaced_partials(0x1p1021, 0x1p30, 0x1p-22, data);
    ASSERT_SPACED_MOMENTS(data, 0x1p-22);
}

UTEST(scalar, spectral_moments_of_close_partials_whose_weighted_deviations_sum_past_the_range_are_about_their_centroid)
{
    double data[8];

    spaced_partials(0x1p1020, 0x1p60, 256.0, data);
    ASSERT_SPACED_MOMENTS(data, 256.0);
}

UTEST(scalar, spectral_skewness_of_amplitudes_on_a_large_common_level_is_accurate_relative_to_the_cubed_deviations)
{
    /* Amplitudes of 2^40 plus a few units at 100 to 800: the cubed
     * deviations have a mean magnitude of 1.29 cubed standard deviations and
     * cancel to a skewness of 3.59e-13 */
    double data[16] = {0x1p40 + 4.0, 0x1p40 + 6.0, 0x1p40 + 8.0, 0x1p40 + 2.0, 0x1p40 + 9.0, 0x1p40 + 7.0, 0x1p40 + 4.0, 0x1p40 + 2.0,
                       100.0, 200.0, 300.0, 400.0, 500.0, 600.0, 700.0, 800.0};
    double deviation = 229.1287847476729;
    double result = 0.0;

    ASSERT_EQ(xtract_spectral_skewness(NULL, data, 16, &deviation, &result), XTRACT_SUCCESS);
    ASSERT_NEAR(result, 3.591325985718054e-13, 4e-15);
}

UTEST(scalar, spectral_variance_of_a_silent_spectrum_has_no_result)
{
    double data[4] = {0.0, 0.0, 100.0, 200.0};
    double result = 1.0;

    ASSERT_EQ(xtract_spectral_variance(NULL, data, 4, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_inharmonicity_treats_a_zero_fundamental_as_no_result_and_a_negative_or_infinite_one_as_an_error)
{
    double data[4] = {1.0, 2.0, 100.0, 200.0};
    double zero = 0.0;
    double negative = -100.0;
    double infinite = INFINITY;
    double result;

    result = 1.0;
    ASSERT_EQ(xtract_spectral_inharmonicity(NULL, data, 4, &zero, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);

    ASSERT_REJECTED(xtract_spectral_inharmonicity(NULL, data, 4, &negative, &result));
    ASSERT_REJECTED(xtract_spectral_inharmonicity(NULL, data, 4, &infinite, &result));
}

UTEST(scalar, peak_sets_the_result_to_zero_when_there_is_no_peak)
{
    double data[4] = {1.0, 10.0, 3.0, 2.0};
    double threshold = 0.0;
    double result = -1.0;

    ASSERT_EQ(xtract_peak(NULL, data, 4, &threshold, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

static void insertion_sort(double *values, int n)
{
    double key;
    int i, j;

    for (i = 1; i < n; i++)
    {
        key = values[i];
        for (j = i - 1; j >= 0 && values[j] > key; j--)
            values[j + 1] = values[j];
        values[j + 1] = key;
    }
}

UTEST(scalar, median_of_an_odd_length_series_is_the_middle_sorted_value)
{
    double data[5] = {4.0, 1.0, 5.0, 3.0, 2.0};
    double result = -1.0;

    ASSERT_EQ(xtract_median(xttest_context(), data, 5, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 3.0);
    ASSERT_EQ(data[0], 4.0);
    ASSERT_EQ(data[4], 2.0);
}

UTEST(scalar, median_of_an_even_length_series_is_the_mean_of_the_two_middle_values)
{
    double data[6] = {9.5, -6.0, 1.0, 3.0, -1.5, 4.25};
    double result = -1.0;

    ASSERT_EQ(xtract_median(xttest_context(), data, 6, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 2.0);
}

UTEST(scalar, median_of_two_values_at_the_double_limit_does_not_overflow)
{
    double data[2] = {DBL_MAX, DBL_MAX};
    double result = 0.0;

    ASSERT_EQ(xtract_median(xttest_context(), data, 2, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, DBL_MAX);
    data[0] = -DBL_MAX;
    data[1] = -DBL_MAX;
    ASSERT_EQ(xtract_median(xttest_context(), data, 2, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, -DBL_MAX);
}

UTEST(scalar, median_of_a_single_value_is_that_value)
{
    double data[1] = {-7.25};
    double result = 0.0;

    ASSERT_EQ(xtract_median(xttest_context(), data, 1, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, -7.25);
}

UTEST(scalar, median_orders_a_nan_element_after_every_number)
{
    double data[5] = {2.0, NAN, 1.0, 4.0, 3.0};
    double result = 0.0;

    ASSERT_EQ(xtract_median(xttest_context(), data, 5, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 3.0);
    data[0] = NAN;
    data[2] = NAN;
    ASSERT_EQ(xtract_median(xttest_context(), data, 5, NULL, &result), XTRACT_SUCCESS);
    ASSERT_TRUE(isnan(result));
}

UTEST(scalar, median_matches_a_sorted_copy_at_every_length)
{
    double data[12] = {3.0, -1.5, 4.25, 0.0, 2.0, 9.5, -6.0, 1.0, 1.0, 7.0, -2.5, 3.0};
    double sorted[12];
    double result, expected;
    int n;

    for (n = 1; n <= 12; n++)
    {
        memcpy(sorted, data, n * sizeof(double));
        insertion_sort(sorted, n);
        expected = n & 1 ? sorted[n / 2] : 0.5 * (sorted[n / 2 - 1] + sorted[n / 2]);
        ASSERT_EQ(xtract_median(xttest_context(), data, n, NULL, &result), XTRACT_SUCCESS);
        ASSERT_EQ(result, expected);
    }
}

static double pseudo_random(unsigned int *state)
{
    *state = *state * 1664525u + 1013904223u;

    return (double)(*state >> 8) / 16777216.0;
}

UTEST(scalar, median_matches_a_sorted_copy_of_long_series_in_any_order)
{
    enum
    {
        MAX_LENGTH = 150,
        ORDERS = 4
    };
    double data[MAX_LENGTH];
    double sorted[MAX_LENGTH];
    double result, expected;
    unsigned int state = 2026u;
    int order, n, i;

    for (order = 0; order < ORDERS; order++)
    {
        for (n = 1; n <= MAX_LENGTH; n++)
        {
            for (i = 0; i < n; i++)
            {
                if (order == 0)
                    data[i] = pseudo_random(&state) - 0.5;
                else if (order == 1)
                    data[i] = (double)i;
                else if (order == 2)
                    data[i] = (double)(n - i);
                else
                    data[i] = floor(4.0 * pseudo_random(&state));
            }
            memcpy(sorted, data, n * sizeof(double));
            insertion_sort(sorted, n);
            expected = n & 1 ? sorted[n / 2] : 0.5 * sorted[n / 2 - 1] + 0.5 * sorted[n / 2];
            ASSERT_EQ(xtract_median(xttest_context(), data, n, NULL, &result), XTRACT_SUCCESS);
            ASSERT_EQ(result, expected);
        }
    }
}

UTEST(scalar, median_rejects_an_empty_series_and_sets_the_result_to_zero)
{
    double data[1] = {1.0};
    double result = -1.0;

    ASSERT_EQ(xtract_median(xttest_context(), data, 0, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, median_absolute_deviation_of_1_to_5_is_1)
{
    double data[5] = {1.0, 2.0, 3.0, 4.0, 5.0};
    double median = 3.0;
    double result = -1.0;

    ASSERT_EQ(xtract_median_absolute_deviation(xttest_context(), data, 5, &median, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 1.0);
}

UTEST(scalar, median_absolute_deviation_of_an_even_length_series)
{
    double data[4] = {1.0, 2.0, 4.0, 8.0};
    double median = 3.0;
    double result = -1.0;

    ASSERT_EQ(xtract_median_absolute_deviation(xttest_context(), data, 4, &median, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 1.5);
}

UTEST(scalar, median_absolute_deviation_of_a_constant_series_is_exactly_zero)
{
    double data[4] = {2.5, 2.5, 2.5, 2.5};
    double median = 2.5;
    double result = -1.0;

    ASSERT_EQ(xtract_median_absolute_deviation(xttest_context(), data, 4, &median, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, median_absolute_deviation_is_the_median_of_the_deviations_from_the_median)
{
    double data[9] = {3.0, -1.5, 4.25, 0.0, 2.0, 9.5, -6.0, 1.0, 7.0};
    double deviations[9];
    double median, expected, result;
    int i;

    ASSERT_EQ(xtract_median(xttest_context(), data, 9, NULL, &median), XTRACT_SUCCESS);
    for (i = 0; i < 9; i++)
        deviations[i] = fabs(data[i] - median);
    ASSERT_EQ(xtract_median(xttest_context(), deviations, 9, NULL, &expected), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_median_absolute_deviation(xttest_context(), data, 9, &median, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, expected);
}

UTEST(scalar, median_absolute_deviation_rejects_a_missing_median_or_empty_series_and_sets_the_result_to_zero)
{
    double data[3] = {1.0, 2.0, 3.0};
    double median = 2.0;
    double result = -1.0;

    ASSERT_EQ(xtract_median_absolute_deviation(xttest_context(), data, 3, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_median_absolute_deviation(xttest_context(), data, 0, &median, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

static double population_variance(const double *values, int n)
{
    double mean = 0.0;
    double sum = 0.0;
    int i;

    for (i = 0; i < n; i++)
        mean += values[i] / n;
    for (i = 0; i < n; i++)
        sum += (values[i] - mean) * (values[i] - mean);
    return sum / n;
}

UTEST(scalar, hjorth_activity_is_the_population_variance)
{
    double data[5] = {1.0, 2.0, 3.0, 4.0, 5.0};
    double result = -1.0;

    ASSERT_EQ(xtract_hjorth_activity(NULL, data, 5, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 2.0, EPSILON);
}

UTEST(scalar, hjorth_parameters_of_a_series_with_a_large_mean_are_those_of_its_deviations)
{
    double data[8];
    double activity, mobility, complexity;
    int i;

    for (i = 0; i < 8; i++)
        data[i] = 1.0e7 + (i % 4) - 1.5;

    ASSERT_EQ(xtract_hjorth_activity(NULL, data, 8, NULL, &activity), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_hjorth_mobility(NULL, data, 8, NULL, &mobility), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_hjorth_complexity(NULL, data, 8, NULL, &complexity), XTRACT_SUCCESS);
    ASSERT_EQ(activity, 1.25);
    CHECK_REL(mobility, sqrt(384.0 / 245.0), 4.0 * DBL_EPSILON);
    CHECK_REL(complexity, sqrt(49.0 / 18.0) / sqrt(384.0 / 245.0), 4.0 * DBL_EPSILON);
}

UTEST(scalar, hjorth_activity_and_mobility_of_values_whose_mean_is_no_double_are_those_of_their_deviations)
{
    const double data[3] = {0x1p40, 0x1p40, 0x1p40 + 0x1p-12};
    double activity = -1.0;
    double mobility = -1.0;

    ASSERT_EQ(xtract_hjorth_activity(NULL, data, 3, NULL, &activity), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_hjorth_mobility(NULL, data, 3, NULL, &mobility), XTRACT_SUCCESS);
    CHECK_REL(activity, 0x1p-24 * 2.0 / 9.0, 4.0 * DBL_EPSILON);
    CHECK_REL(mobility, sqrt(9.0 / 8.0), 4.0 * DBL_EPSILON);
}

UTEST(scalar, hjorth_complexity_of_values_just_below_a_power_of_two_is_that_of_their_deviations)
{
    const double deviations[5] = {0.0, 12.0, 1.0, 12.0, 0.0};
    double data[5];
    double complexity = -1.0;
    int i;

    for (i = 0; i < 5; i++)
        data[i] = 0x1p53 - 16.0 + deviations[i];

    ASSERT_EQ(xtract_hjorth_complexity(NULL, data, 5, NULL, &complexity), XTRACT_SUCCESS);
    CHECK_REL(complexity, sqrt(11808.0 / 14045.0), 4.0 * DBL_EPSILON);
}

UTEST(scalar, hjorth_activity_of_equal_values_whose_sum_rounds_is_0_and_mobility_has_no_result)
{
    double data[3] = {0.1, 0.1, 0.1};
    double activity = -1.0;
    double mobility = -1.0;

    ASSERT_EQ(xtract_hjorth_activity(NULL, data, 3, NULL, &activity), XTRACT_SUCCESS);
    ASSERT_EQ(activity, 0.0);
    ASSERT_EQ(xtract_hjorth_mobility(NULL, data, 3, NULL, &mobility), XTRACT_NO_RESULT);
    ASSERT_EQ(mobility, 0.0);
}

UTEST(scalar, hjorth_parameters_of_a_geometric_series_match_the_definitions)
{
    double data[5] = {1.0, 2.0, 4.0, 8.0, 16.0};
    double first[4] = {1.0, 2.0, 4.0, 8.0};
    double second[3] = {1.0, 2.0, 4.0};
    double activity, mobility, complexity;
    double var_x = population_variance(data, 5);
    double var_d = population_variance(first, 4);
    double var_dd = population_variance(second, 3);

    ASSERT_EQ(xtract_hjorth_activity(NULL, data, 5, NULL, &activity), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_hjorth_mobility(NULL, data, 5, NULL, &mobility), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_hjorth_complexity(NULL, data, 5, NULL, &complexity), XTRACT_SUCCESS);
    CHECK_REL(activity, var_x, EPSILON);
    CHECK_REL(mobility, sqrt(var_d / var_x), EPSILON);
    CHECK_REL(complexity, sqrt(var_dd / var_d) / sqrt(var_d / var_x), EPSILON);
}

UTEST(scalar, hjorth_mobility_and_complexity_are_unchanged_by_scaling_to_the_limits_of_a_double)
{
    double data[6] = {1.0, -2.0, 0.5, 3.0, -1.0, 2.0};
    double scaled[6];
    double scales[2] = {1.0e150, 1.0e-150};
    double mobility, complexity, scaled_mobility, scaled_complexity;
    int k, i;

    ASSERT_EQ(xtract_hjorth_mobility(NULL, data, 6, NULL, &mobility), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_hjorth_complexity(NULL, data, 6, NULL, &complexity), XTRACT_SUCCESS);
    for (k = 0; k < 2; k++)
    {
        for (i = 0; i < 6; i++)
            scaled[i] = data[i] * scales[k];
        ASSERT_EQ(xtract_hjorth_mobility(NULL, scaled, 6, NULL, &scaled_mobility), XTRACT_SUCCESS);
        ASSERT_EQ(xtract_hjorth_complexity(NULL, scaled, 6, NULL, &scaled_complexity), XTRACT_SUCCESS);
        CHECK_REL(scaled_mobility, mobility, EPSILON);
        CHECK_REL(scaled_complexity, complexity, EPSILON);
    }
}

UTEST(scalar, hjorth_mobility_and_complexity_are_the_same_at_every_power_of_two_a_double_allows)
{
    double data[6] = {1.0, -2.0, 0.5, 3.0, -1.0, 2.0};
    double scaled[6];
    int exponents[4] = {1000, 600, -600, -1070};
    double mobility, complexity, scaled_mobility, scaled_complexity;
    int k, i;

    ASSERT_EQ(xtract_hjorth_mobility(NULL, data, 6, NULL, &mobility), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_hjorth_complexity(NULL, data, 6, NULL, &complexity), XTRACT_SUCCESS);
    for (k = 0; k < 4; k++)
    {
        for (i = 0; i < 6; i++)
            scaled[i] = ldexp(data[i], exponents[k]);
        ASSERT_EQ(xtract_hjorth_mobility(NULL, scaled, 6, NULL, &scaled_mobility), XTRACT_SUCCESS);
        ASSERT_EQ(xtract_hjorth_complexity(NULL, scaled, 6, NULL, &scaled_complexity), XTRACT_SUCCESS);
        ASSERT_EQ(scaled_mobility, mobility);
        ASSERT_EQ(scaled_complexity, complexity);
    }
}

UTEST(scalar, hjorth_activity_is_exact_in_the_power_of_two_of_the_data_wherever_it_is_a_double)
{
    double data[6] = {1.0, -2.0, 0.5, 3.0, -1.0, 2.0};
    double scaled[6];
    int exponents[4] = {510, 300, -300, -510};
    double activity, scaled_activity;
    int k, i;

    ASSERT_EQ(xtract_hjorth_activity(NULL, data, 6, NULL, &activity), XTRACT_SUCCESS);
    for (k = 0; k < 4; k++)
    {
        for (i = 0; i < 6; i++)
            scaled[i] = ldexp(data[i], exponents[k]);
        ASSERT_EQ(xtract_hjorth_activity(NULL, scaled, 6, NULL, &scaled_activity), XTRACT_SUCCESS);
        ASSERT_EQ(scaled_activity, ldexp(activity, 2 * exponents[k]));
    }
}

UTEST(scalar, hjorth_mobility_of_a_sinusoid_is_its_frequency_and_its_complexity_is_1)
{
    double data[2000];
    double omega = 2.0 * M_PI * 32.0 / 2000.0;
    double mobility, complexity;
    int i;

    for (i = 0; i < 2000; i++)
        data[i] = sin(omega * i);

    ASSERT_EQ(xtract_hjorth_mobility(NULL, data, 2000, NULL, &mobility), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_hjorth_complexity(NULL, data, 2000, NULL, &complexity), XTRACT_SUCCESS);
    CHECK_NEAR(mobility, 2.0 * sin(omega / 2.0), 1e-3);
    CHECK_NEAR(complexity, 1.0, 1e-2);
}

UTEST(scalar, hjorth_mobility_of_a_ramp_is_zero_and_its_complexity_has_no_result)
{
    double data[5] = {1.0, 2.0, 3.0, 4.0, 5.0};
    double result = -1.0;

    ASSERT_EQ(xtract_hjorth_mobility(NULL, data, 5, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_hjorth_complexity(NULL, data, 5, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, hjorth_mobility_and_complexity_of_a_constant_series_have_no_result)
{
    double data[4] = {3.0, 3.0, 3.0, 3.0};
    double result = -1.0;

    ASSERT_EQ(xtract_hjorth_activity(NULL, data, 4, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_hjorth_mobility(NULL, data, 4, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_hjorth_complexity(NULL, data, 4, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, hjorth_parameters_reject_a_series_shorter_than_their_differences_need)
{
    double data[3] = {1.0, 2.0, 4.0};
    double result = -1.0;

    ASSERT_EQ(xtract_hjorth_activity(NULL, data, 0, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_hjorth_mobility(NULL, data, 1, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_hjorth_complexity(NULL, data, 2, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_hjorth_activity(NULL, data, 1, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_hjorth_mobility(NULL, data, 2, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_hjorth_complexity(NULL, data, 3, NULL, &result), XTRACT_SUCCESS);
}

UTEST(scalar, time_reversal_asymmetry_of_1_to_5_at_lag_1)
{
    double data[5] = {1.0, 2.0, 3.0, 4.0, 5.0};
    double result = -1.0;
    ptrdiff_t lag = 1;

    ASSERT_EQ(xtract_time_reversal_asymmetry(NULL, data, 5, &lag, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 10.0, EPSILON); /* (2 + 6 + 12 + 20) / 4 */
}

UTEST(scalar, time_reversal_asymmetry_at_lag_2_uses_every_pair_that_fits)
{
    double data[6] = {1.0, -2.0, 0.5, 3.0, -1.0, 2.0};
    double result = -1.0;
    double expected = 0.0;
    ptrdiff_t lag = 2;
    int t;

    for (t = 2; t < 6; t++)
        expected += data[t] * data[t] * data[t - 2] - data[t] * data[t - 2] * data[t - 2];
    expected /= 4.0;
    ASSERT_EQ(xtract_time_reversal_asymmetry(NULL, data, 6, &lag, &result), XTRACT_SUCCESS);
    CHECK_REL(result, expected, EPSILON);
}

UTEST(scalar, time_reversal_asymmetry_changes_sign_when_the_series_is_reversed)
{
    double data[8] = {3.0, -1.5, 4.25, 0.0, 2.0, 9.5, -6.0, 1.0};
    double reversed[8];
    double forward, backward;
    ptrdiff_t lag;
    int i;

    for (i = 0; i < 8; i++)
        reversed[i] = data[7 - i];
    for (lag = 1; lag <= 3; lag++)
    {
        ASSERT_EQ(xtract_time_reversal_asymmetry(NULL, data, 8, &lag, &forward), XTRACT_SUCCESS);
        ASSERT_EQ(xtract_time_reversal_asymmetry(NULL, reversed, 8, &lag, &backward), XTRACT_SUCCESS);
        CHECK_REL(backward, -forward, EPSILON);
    }
}

UTEST(scalar, time_reversal_asymmetry_of_a_palindromic_series_is_zero)
{
    double data[7] = {1.0, 4.0, 2.0, 7.0, 2.0, 4.0, 1.0};
    double result = -1.0;
    ptrdiff_t lag = 1;

    ASSERT_EQ(xtract_time_reversal_asymmetry(NULL, data, 7, &lag, &result), XTRACT_SUCCESS);
    CHECK_NEAR(result, 0.0, EPSILON);
}

UTEST(scalar, time_reversal_asymmetry_of_equal_large_values_is_zero)
{
    double data[3] = {1e200, 1e200, 1e200};
    double result = -1.0;
    ptrdiff_t lag = 1;

    ASSERT_EQ(xtract_time_reversal_asymmetry(NULL, data, 3, &lag, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, time_reversal_asymmetry_of_a_large_and_a_small_value)
{
    /* 1e200^2 * 1e-200 - 1e200 * 1e-200^2 */
    double data[2] = {1e-200, 1e200};
    double result = -1.0;
    ptrdiff_t lag = 1;

    ASSERT_EQ(xtract_time_reversal_asymmetry(NULL, data, 2, &lag, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1e200, 1e-14);
}

UTEST(scalar, time_reversal_asymmetry_rejects_a_missing_or_unusable_lag_and_sets_the_result_to_zero)
{
    double data[5] = {1.0, 2.0, 3.0, 4.0, 5.0};
    double result = -1.0;
    ptrdiff_t lag;

    ASSERT_EQ(xtract_time_reversal_asymmetry(NULL, data, 5, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    lag = 0;
    result = -1.0;
    ASSERT_EQ(xtract_time_reversal_asymmetry(NULL, data, 5, &lag, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    lag = 5;
    result = -1.0;
    ASSERT_EQ(xtract_time_reversal_asymmetry(NULL, data, 5, &lag, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    lag = 4;
    ASSERT_EQ(xtract_time_reversal_asymmetry(NULL, data, 5, &lag, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 25.0 - 5.0, EPSILON); /* one pair: 5^2 1 - 5 1^2 */
    lag = 1;
    result = -1.0;
    ASSERT_EQ(xtract_time_reversal_asymmetry(NULL, data, 1, &lag, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_time_reversal_asymmetry(NULL, data, 2, &lag, &result), XTRACT_SUCCESS);
}

UTEST(scalar, time_reversal_asymmetry_rejects_the_most_negative_length)
{
    double data[5] = {1.0, 2.0, 3.0, 4.0, 5.0};
    double result = -1.0;
    ptrdiff_t lag = 1;

    ASSERT_EQ(xtract_time_reversal_asymmetry(NULL, data, PTRDIFF_MIN, &lag, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_entropy_of_a_flat_spectrum_is_1)
{
    double data[8] = {0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5};
    double result = -1.0;

    ASSERT_EQ(xtract_spectral_entropy(NULL, data, 8, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, EPSILON);
}

UTEST(scalar, spectral_entropy_of_a_flat_spectrum_of_any_length_is_1_and_no_more)
{
    double data[1024];
    double result = -1.0;
    ptrdiff_t n;

    for (n = 0; n < 1024; n++)
        data[n] = 0.5;
    for (n = 2; n <= 1024; n++)
    {
        ASSERT_EQ(xtract_spectral_entropy(NULL, data, n, NULL, &result), XTRACT_SUCCESS);
        ASSERT_LE(result, 1.0);
        CHECK_REL(result, 1.0, EPSILON);
    }
}

UTEST(scalar, spectral_entropy_of_a_single_bin_is_0)
{
    double data[6] = {0.0, 0.0, 7.0, 0.0, 0.0, 0.0};
    double result = -1.0;

    ASSERT_EQ(xtract_spectral_entropy(NULL, data, 6, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_entropy_of_a_single_bin_at_any_level_is_0)
{
    double data[8] = {0.0};
    double result;
    int level;

    for (level = 1; level <= 1000; level++)
    {
        data[3] = 0.001 * level;
        ASSERT_EQ(xtract_spectral_entropy(NULL, data, 8, NULL, &result), XTRACT_SUCCESS);
        ASSERT_EQ(result, 0.0);
    }
}

UTEST(scalar, spectral_entropy_of_one_bin_far_above_the_rest_has_every_digit)
{
    /* -sum p ln p / ln 4 with p = (2^40, 1, 1, 1) / (2^40 + 3), evaluated to
     * 50 digits */
    double data[4] = {0x1p40, 1.0, 1.0, 1.0};
    double result = -1.0;

    ASSERT_EQ(xtract_spectral_entropy(NULL, data, 4, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 5.6537867350168002e-11, 4 * DBL_EPSILON);
}

UTEST(scalar, spectral_entropy_of_bins_too_small_to_share_with_the_largest_is_0)
{
    double data[3] = {1e300, 1e-300, 0.0};
    double result = -1.0;

    ASSERT_EQ(xtract_spectral_entropy(NULL, data, 3, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_entropy_of_two_equal_bins_among_four_is_a_half)
{
    double data[4] = {3.0, 0.0, 3.0, 0.0};
    double result = -1.0;

    ASSERT_EQ(xtract_spectral_entropy(NULL, data, 4, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.5, EPSILON);
}

UTEST(scalar, spectral_entropy_matches_the_normalised_distribution_definition)
{
    double data[7] = {0.1, 2.5, 0.0, 4.0, 1.25, 0.75, 3.0};
    double total = 0.0;
    double expected = 0.0;
    double p, result;
    int i;

    for (i = 0; i < 7; i++)
        total += data[i];
    for (i = 0; i < 7; i++)
    {
        p = data[i] / total;
        if (p > 0.0)
            expected -= p * log(p);
    }
    expected /= log(7.0);
    ASSERT_EQ(xtract_spectral_entropy(NULL, data, 7, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, expected, EPSILON);
}

UTEST(scalar, spectral_entropy_is_unchanged_by_scaling_the_spectrum)
{
    double data[5] = {0.1, 2.5, 4.0, 1.25, 0.75};
    double scaled[5];
    double result, scaled_result;
    int i;

    for (i = 0; i < 5; i++)
        scaled[i] = data[i] * 1.0e100;
    ASSERT_EQ(xtract_spectral_entropy(NULL, data, 5, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_spectral_entropy(NULL, scaled, 5, NULL, &scaled_result), XTRACT_SUCCESS);
    CHECK_REL(scaled_result, result, EPSILON);
}

UTEST(scalar, spectral_entropy_passes_over_bins_of_either_zero)
{
    double data[4] = {3.0, 0.0, 3.0, -0.0};
    double result = -1.0;

    ASSERT_EQ(xtract_spectral_entropy(NULL, data, 4, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.5, EPSILON);
}

UTEST(scalar, spectral_entropy_refuses_a_bin_below_0_or_a_nan_in_any_element)
{
    const double outside[2] = {-0x1p-1074, NAN};
    int i, at;

    for (at = 0; at < 3; at++)
        for (i = 0; i < 2; i++)
        {
            double data[3] = {0.0, 0.0, 0.0};
            double result = -1.0;

            data[at] = outside[i];
            ASSERT_EQ(xtract_spectral_entropy(NULL, data, 3, NULL, &result), XTRACT_ARGUMENT_ERROR);
            ASSERT_EQ(result, 0.0);
        }
}

UTEST(scalar, spectral_entropy_of_an_empty_spectrum_has_no_result)
{
    double data[3] = {0.0, 0.0, 0.0};
    double result = -1.0;

    ASSERT_EQ(xtract_spectral_entropy(NULL, data, 3, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, spectral_entropy_rejects_fewer_than_two_bins_and_sets_the_result_to_zero)
{
    double data[2] = {1.0, 1.0};
    double result = -1.0;

    ASSERT_EQ(xtract_spectral_entropy(NULL, data, 1, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_spectral_entropy(NULL, data, 0, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_spectral_entropy(NULL, data, 2, NULL, &result), XTRACT_SUCCESS);
}

UTEST(scalar, petrosian_fractal_dimension_of_a_line_is_1)
{
    double data[6] = {1.0, 2.0, 3.0, 4.0, 5.0, 6.0};
    double result = -1.0;

    ASSERT_EQ(xtract_petrosian_fractal_dimension(NULL, data, 6, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, EPSILON);
}

UTEST(scalar, petrosian_fractal_dimension_counts_every_sign_change_of_the_difference)
{
    double data[6] = {0.0, 1.0, 0.0, 1.0, 0.0, 1.0};
    double result = -1.0;
    double expected = log10(6.0) / (log10(6.0) + log10(6.0 / (6.0 + 0.4 * 4.0)));

    ASSERT_EQ(xtract_petrosian_fractal_dimension(NULL, data, 6, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, expected, EPSILON);
}

UTEST(scalar, petrosian_fractal_dimension_treats_a_zero_difference_as_non_negative)
{
    double data[5] = {0.0, 1.0, 1.0, 2.0, 1.0};
    double result = -1.0;
    double expected = log10(5.0) / (log10(5.0) + log10(5.0 / (5.0 + 0.4 * 1.0)));

    ASSERT_EQ(xtract_petrosian_fractal_dimension(NULL, data, 5, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, expected, EPSILON);
}

UTEST(scalar, petrosian_fractal_dimension_rejects_fewer_than_two_values_and_sets_the_result_to_zero)
{
    double data[2] = {1.0, 2.0};
    double result = -1.0;

    ASSERT_EQ(xtract_petrosian_fractal_dimension(NULL, data, 1, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_petrosian_fractal_dimension(NULL, data, 2, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, EPSILON);
}

UTEST(scalar, katz_fractal_dimension_matches_the_definition)
{
    double data[5] = {0.0, 1.0, 3.0, 2.0, 5.0};
    double result = -1.0;
    double expected = log10(4.0) / log10(5.0 / (7.0 / 4.0));

    ASSERT_EQ(xtract_katz_fractal_dimension(NULL, data, 5, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, expected, EPSILON);
}

UTEST(scalar, katz_fractal_dimension_of_a_line_is_1)
{
    double data[7] = {-3.0, -1.0, 1.0, 3.0, 5.0, 7.0, 9.0};
    double result = -1.0;

    ASSERT_EQ(xtract_katz_fractal_dimension(NULL, data, 7, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, EPSILON);
}

UTEST(scalar, katz_fractal_dimension_has_no_result_when_no_element_is_further_from_the_first_than_the_mean_step)
{
    double constant[4] = {2.0, 2.0, 2.0, 2.0};
    double oscillation[5] = {0.0, 1.0, 0.0, 1.0, 0.0};
    double alternation[5] = {0.0, 1.0, -1.0, 1.0, -1.0};
    double result = -1.0;

    ASSERT_EQ(xtract_katz_fractal_dimension(NULL, constant, 4, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_katz_fractal_dimension(NULL, oscillation, 5, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_katz_fractal_dimension(NULL, alternation, 5, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, katz_fractal_dimension_of_a_series_that_only_rises_is_1)
{
    double data[10] = {0.002, 0.028, 0.094, 0.433, 0.445, 0.652, 0.722, 0.762, 0.789, 0.836};
    double result = -1.0;

    ASSERT_EQ(xtract_katz_fractal_dimension(NULL, data, 10, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 1.0);
}

UTEST(scalar, katz_fractal_dimension_rejects_fewer_than_two_values_and_sets_the_result_to_zero)
{
    double data[1] = {1.0};
    double result = -1.0;

    ASSERT_EQ(xtract_katz_fractal_dimension(NULL, data, 1, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, higuchi_fractal_dimension_of_a_line_is_1)
{
    double data[64];
    double result = -1.0;
    ptrdiff_t k_max = 8;
    int i;

    for (i = 0; i < 64; i++)
        data[i] = 0.5 * i - 3.0;
    ASSERT_EQ(xtract_higuchi_fractal_dimension(NULL, data, 64, &k_max, &result), XTRACT_SUCCESS);
    CHECK_NEAR(result, 1.0, 1e-9);
}

UTEST(scalar, higuchi_fractal_dimension_of_a_noise_series_is_close_to_2)
{
    double data[4096];
    double result = -1.0;
    ptrdiff_t k_max = 10;
    unsigned int state = 12345u;
    int i;

    for (i = 0; i < 4096; i++)
    {
        state = state * 1664525u + 1013904223u;
        data[i] = (state >> 8) / 16777216.0 - 0.5;
    }
    ASSERT_EQ(xtract_higuchi_fractal_dimension(NULL, data, 4096, &k_max, &result), XTRACT_SUCCESS);
    CHECK_NEAR(result, 2.0, 0.05);
}

UTEST(scalar, higuchi_fractal_dimension_of_a_constant_series_has_no_result)
{
    double data[20] = {1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0};
    double result = -1.0;
    ptrdiff_t k_max = 4;

    ASSERT_EQ(xtract_higuchi_fractal_dimension(NULL, data, 20, &k_max, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, higuchi_fractal_dimension_rejects_a_missing_or_unusable_k_max_and_sets_the_result_to_zero)
{
    double data[10] = {1.0, 3.0, 2.0, 5.0, 4.0, 6.0, 2.0, 7.0, 1.0, 3.0};
    double result = -1.0;
    ptrdiff_t k_max;

    ASSERT_EQ(xtract_higuchi_fractal_dimension(NULL, data, 10, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    k_max = 1;
    result = -1.0;
    ASSERT_EQ(xtract_higuchi_fractal_dimension(NULL, data, 10, &k_max, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    k_max = 6;
    result = -1.0;
    ASSERT_EQ(xtract_higuchi_fractal_dimension(NULL, data, 10, &k_max, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    k_max = 5;
    ASSERT_EQ(xtract_higuchi_fractal_dimension(NULL, data, 10, &k_max, &result), XTRACT_SUCCESS);
    k_max = 2;
    result = -1.0;
    ASSERT_EQ(xtract_higuchi_fractal_dimension(NULL, data, 3, &k_max, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_higuchi_fractal_dimension(NULL, data, 4, &k_max, &result), XTRACT_SUCCESS);
}

UTEST(scalar, permutation_entropy_of_the_bandt_pompe_example_is_their_published_value)
{
    double data[7] = {4.0, 7.0, 9.0, 10.0, 6.0, 11.0, 3.0};
    double result = -1.0;
    ptrdiff_t args[2] = {3, 1};
    double expected = -(2.0 * 0.4 * log(0.4) + 0.2 * log(0.2)) / log(6.0);

    ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, 7, args, &result), XTRACT_SUCCESS);
    CHECK_REL(result, expected, EPSILON);
    CHECK_NEAR(result * log(6.0), 1.0549, 1e-4);
}

UTEST(scalar, permutation_entropy_of_a_monotonic_series_is_0)
{
    double data[6] = {1.0, 2.0, 3.0, 5.0, 8.0, 13.0};
    double result = -1.0;
    ptrdiff_t args[2] = {3, 1};

    ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, 6, args, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    args[0] = 2;
    ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, 6, args, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, permutation_entropy_of_an_alternating_series_at_order_2)
{
    double data[6] = {1.0, 3.0, 2.0, 4.0, 3.0, 5.0};
    double result = -1.0;
    ptrdiff_t args[2] = {2, 1};
    double expected = -(0.6 * log(0.6) + 0.4 * log(0.4)) / log(2.0);

    ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, 6, args, &result), XTRACT_SUCCESS);
    CHECK_REL(result, expected, EPSILON);
}

UTEST(scalar, permutation_entropy_with_a_delay_skips_elements_between_pattern_points)
{
    double data[6] = {1.0, 5.0, 2.0, 6.0, 3.0, 7.0};
    double result = -1.0;
    ptrdiff_t args[2] = {2, 2};

    ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, 6, args, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    args[1] = 1;
    ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, 6, args, &result), XTRACT_SUCCESS);
    CHECK_REL(result, -(0.6 * log(0.6) + 0.4 * log(0.4)) / log(2.0), EPSILON);
}

UTEST(scalar, permutation_entropy_orders_equal_values_by_position)
{
    double data[4] = {1.0, 1.0, 2.0, 1.0};
    double result = -1.0;
    ptrdiff_t args[2] = {2, 1};
    double expected = -(2.0 / 3.0 * log(2.0 / 3.0) + 1.0 / 3.0 * log(1.0 / 3.0)) / log(2.0);

    ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, 4, args, &result), XTRACT_SUCCESS);
    CHECK_REL(result, expected, EPSILON);
}

UTEST(scalar, permutation_entropy_of_a_noise_series_is_close_to_1_at_every_order)
{
    double data[4096];
    double result = -1.0;
    ptrdiff_t args[2] = {3, 1};
    unsigned int state = 54321u;
    int i;

    for (i = 0; i < 4096; i++)
    {
        state = state * 1664525u + 1013904223u;
        data[i] = (state >> 8) / 16777216.0;
    }
    for (args[0] = 2; args[0] <= 5; args[0]++)
    {
        ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, 4096, args, &result), XTRACT_SUCCESS);
        CHECK_NEAR(result, 1.0, 0.02);
    }
}

UTEST(scalar, permutation_entropy_of_equally_frequent_patterns_is_1)
{
    double data[5] = {1.0, 2.0, 1.0, 2.0, 1.0};
    double result = -1.0;
    ptrdiff_t args[2] = {2, 1};

    ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, 5, args, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, EPSILON);
    ASSERT_LE(result, 1.0);
}

/* The next permutation of values in lexicographic order, or 0 after the
 * last */
static int next_permutation(double *values, const int count)
{
    int i = count - 2, j = count - 1;
    double swap;

    while (i >= 0 && values[i] >= values[i + 1])
        i--;
    if (i < 0)
        return 0;
    while (values[j] <= values[i])
        j--;
    swap = values[i];
    values[i] = values[j];
    values[j] = swap;
    for (i++, j = count - 1; i < j; i++, j--)
    {
        swap = values[i];
        values[i] = values[j];
        values[j] = swap;
    }
    return 1;
}

UTEST(scalar, permutation_entropy_of_every_pattern_once_is_at_most_1_at_orders_4_to_7)
{
    /* With a delay of order! the windows share no element, so window n can
     * hold permutation n of the order and every pattern occurs once. The
     * entropy of that spread rounds above log(order!) at some orders */
    static double data[7 * 5040];
    double permutation[7];
    double result;
    ptrdiff_t args[2];
    ptrdiff_t patterns, n;
    int order, j;

    for (order = 4; order <= 7; order++)
    {
        for (patterns = 1, j = 2; j <= order; j++)
            patterns *= j;
        for (j = 0; j < order; j++)
            permutation[j] = j;
        for (n = 0; n < patterns; n++)
        {
            for (j = 0; j < order; j++)
                data[n + j * patterns] = permutation[j];
            next_permutation(permutation, order);
        }
        args[0] = order;
        args[1] = patterns;
        ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, order * patterns, args, &result), XTRACT_SUCCESS);
        ASSERT_LE(result, 1.0);
        ASSERT_GT(result, 1.0 - 1e-12);
    }
}

UTEST(scalar, permutation_entropy_at_order_8_of_fewer_windows_than_patterns)
{
    /* Five windows: the first two rise throughout, and the drops at 0.0 and -1.0 give each of the other three a pattern of its own */
    double data[12] = {1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 0.0, 10.0, -1.0};
    double result = -1.0;
    ptrdiff_t args[2] = {8, 1};
    double expected = -(0.4 * log(0.4) + 3.0 * 0.2 * log(0.2)) / log(40320.0);

    ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, 12, args, &result), XTRACT_SUCCESS);
    CHECK_REL(result, expected, EPSILON);
}

static int rank_in_window(const double *window, const int order, const int delay, const int k)
{
    int rank = 0;
    int j;

    for (j = 0; j < order; j++)
    {
        if (window[j * delay] < window[k * delay] || (window[j * delay] == window[k * delay] && j < k))
            rank++;
    }

    return rank;
}

static int same_pattern(const double *a, const double *b, const int order, const int delay)
{
    int k;

    for (k = 0; k < order; k++)
    {
        if (rank_in_window(a, order, delay, k) != rank_in_window(b, order, delay, k))
            return 0;
    }

    return 1;
}

static double permutation_entropy_by_comparing_every_pair_of_windows(const double *data, const int N, const int order, const int delay)
{
    const int windows = N - (order - 1) * delay;
    double entropy = 0.0;
    double patterns = 1.0;
    int i, j, alike;

    for (i = 2; i <= order; i++)
        patterns *= i;
    for (i = 0; i < windows; i++)
    {
        alike = 0;
        for (j = 0; j < windows; j++)
            alike += same_pattern(data + i, data + j, order, delay);
        entropy -= log((double)alike / windows) / windows;
    }

    return entropy / log(patterns);
}

UTEST(scalar, permutation_entropy_matches_a_count_of_alike_windows_at_every_order_and_delay)
{
    double data[97];
    double result;
    ptrdiff_t args[2];
    unsigned int state = 97u;
    int i, N;

    for (i = 0; i < 97; i++)
        data[i] = floor(8.0 * pseudo_random(&state));

    for (N = 50; N <= 97; N += 47)
    {
        for (args[0] = 2; args[0] <= 8; args[0]++)
        {
            for (args[1] = 1; args[1] <= 3; args[1]++)
            {
                ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, N, args, &result), XTRACT_SUCCESS);
                CHECK_NEAR(result, permutation_entropy_by_comparing_every_pair_of_windows(data, N, (int)args[0], (int)args[1]), 1e-12);
            }
        }
    }
}

UTEST(scalar, permutation_entropy_rejects_a_missing_or_out_of_range_argument_and_sets_the_result_to_zero)
{
    double data[8] = {3.0, -1.5, 4.25, 0.0, 2.0, 9.5, -6.0, 1.0};
    double result = -1.0;
    ptrdiff_t args[2] = {3, 1};

    ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, 8, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    args[0] = 1;
    result = -1.0;
    ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, 8, args, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    args[0] = 9;
    result = -1.0;
    ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, 8, args, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    args[0] = 3;
    args[1] = 0;
    result = -1.0;
    ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, 8, args, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    args[1] = 4;
    result = -1.0;
    ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, 8, args, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    args[1] = 3;
    ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, 8, args, &result), XTRACT_SUCCESS);
    args[0] = 8;
    args[1] = 1;
    ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, 8, args, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_permutation_entropy(xttest_context(), data, 7, args, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

static double lempel_ziv_phrases(double normalised, int n)
{
    return normalised * n * log(2.0) / log((double)n);
}

UTEST(scalar, lempel_ziv_complexity_of_the_lempel_ziv_example_has_6_phrases)
{
    double data[16] = {0.0, 0.0, 0.0, 1.0, 1.0, 0.0, 1.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 1.0};
    double threshold = 0.5;
    double result = -1.0;

    ASSERT_EQ(xtract_lempel_ziv_complexity(NULL, data, 16, &threshold, &result), XTRACT_SUCCESS);
    CHECK_REL(lempel_ziv_phrases(result, 16), 6.0, EPSILON);
}

UTEST(scalar, lempel_ziv_complexity_of_the_kaspar_schuster_example_has_3_phrases)
{
    double data[4] = {0.0, 0.0, 1.0, 0.0};
    double threshold = 0.5;
    double result = -1.0;

    ASSERT_EQ(xtract_lempel_ziv_complexity(NULL, data, 4, &threshold, &result), XTRACT_SUCCESS);
    CHECK_REL(lempel_ziv_phrases(result, 4), 3.0, EPSILON);
}

UTEST(scalar, lempel_ziv_complexity_of_a_constant_series_has_2_phrases)
{
    double data[12] = {3.0, 3.0, 3.0, 3.0, 3.0, 3.0, 3.0, 3.0, 3.0, 3.0, 3.0, 3.0};
    double threshold = 3.0;
    double result = -1.0;

    ASSERT_EQ(xtract_lempel_ziv_complexity(NULL, data, 12, &threshold, &result), XTRACT_SUCCESS);
    CHECK_REL(lempel_ziv_phrases(result, 12), 2.0, EPSILON);
}

UTEST(scalar, lempel_ziv_complexity_of_an_alternating_series_has_3_phrases)
{
    double data[10] = {0.0, 1.0, 0.0, 1.0, 0.0, 1.0, 0.0, 1.0, 0.0, 1.0};
    double threshold = 0.5;
    double result = -1.0;

    ASSERT_EQ(xtract_lempel_ziv_complexity(NULL, data, 10, &threshold, &result), XTRACT_SUCCESS);
    CHECK_REL(lempel_ziv_phrases(result, 10), 3.0, EPSILON);
}

UTEST(scalar, lempel_ziv_complexity_binarises_above_the_threshold_from_argv)
{
    double data[4] = {1.0, 2.0, 3.0, 4.0};
    double median, result;

    ASSERT_EQ(xtract_median(xttest_context(), data, 4, NULL, &median), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_lempel_ziv_complexity(NULL, data, 4, &median, &result), XTRACT_SUCCESS);
    CHECK_REL(lempel_ziv_phrases(result, 4), 3.0, EPSILON);
    median = 4.0;
    ASSERT_EQ(xtract_lempel_ziv_complexity(NULL, data, 4, &median, &result), XTRACT_SUCCESS);
    CHECK_REL(lempel_ziv_phrases(result, 4), 2.0, EPSILON);
}

UTEST(scalar, lempel_ziv_complexity_of_a_noise_series_is_close_to_1)
{
    double data[4096];
    double threshold = 0.5;
    double result = -1.0;
    unsigned int state = 98765u;
    int i;

    for (i = 0; i < 4096; i++)
    {
        state = state * 1664525u + 1013904223u;
        data[i] = (state >> 8) / 16777216.0;
    }
    ASSERT_EQ(xtract_lempel_ziv_complexity(NULL, data, 4096, &threshold, &result), XTRACT_SUCCESS);
    CHECK_NEAR(result, 1.0, 0.15);
}

UTEST(scalar, lempel_ziv_complexity_rejects_a_missing_threshold_or_a_single_value_and_sets_the_result_to_zero)
{
    double data[3] = {1.0, 2.0, 3.0};
    double threshold = 1.5;
    double result = -1.0;

    ASSERT_EQ(xtract_lempel_ziv_complexity(NULL, data, 3, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_lempel_ziv_complexity(NULL, data, 1, &threshold, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_lempel_ziv_complexity(NULL, data, 2, &threshold, &result), XTRACT_SUCCESS);
}

UTEST(scalar, sample_entropy_of_a_periodic_series_is_0)
{
    double data[10] = {1.0, 2.0, 3.0, 1.0, 2.0, 3.0, 1.0, 2.0, 3.0, 1.0};
    double args[2] = {2.0, 0.1};
    double result = -1.0;

    ASSERT_EQ(xtract_sample_entropy(NULL, data, 10, args, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, sample_entropy_counts_template_pairs_without_self_matches)
{
    double data[8] = {1.0, 2.0, 3.0, 1.0, 2.0, 3.0, 1.0, 5.0};
    double args[2] = {2.0, 0.1};
    double result = -1.0;

    ASSERT_EQ(xtract_sample_entropy(NULL, data, 8, args, &result), XTRACT_SUCCESS);
    CHECK_REL(result, -log(2.0 / 3.0), EPSILON);
}

UTEST(scalar, approximate_entropy_counts_self_matches_and_is_the_signed_difference_of_the_log_fractions)
{
    double data[8] = {1.0, 2.0, 3.0, 1.0, 2.0, 3.0, 1.0, 5.0};
    double args[2] = {2.0, 0.1};
    double result = -1.0;
    double phi_2 = (6.0 * log(2.0 / 7.0) + log(1.0 / 7.0)) / 7.0;
    double phi_3 = (4.0 * log(2.0 / 6.0) + 2.0 * log(1.0 / 6.0)) / 6.0;

    ASSERT_EQ(xtract_approximate_entropy(NULL, data, 8, args, &result), XTRACT_SUCCESS);
    CHECK_REL(result, phi_2 - phi_3, EPSILON);
}

UTEST(scalar, approximate_entropy_of_a_constant_series_is_0)
{
    double data[6] = {4.0, 4.0, 4.0, 4.0, 4.0, 4.0};
    double args[2] = {2.0, 0.5};
    double result = -1.0;

    ASSERT_EQ(xtract_approximate_entropy(NULL, data, 6, args, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, sample_and_approximate_entropy_match_at_a_distance_equal_to_the_tolerance)
{
    double data[3] = {0.0, 1.0, 2.0};
    double args[2] = {1.0, 1.0};
    double result = -1.0;

    ASSERT_EQ(xtract_sample_entropy(NULL, data, 3, args, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_approximate_entropy(NULL, data, 3, args, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 2.0 * log(2.0 / 3.0) / 3.0, EPSILON);
    args[1] = 0.99;
    result = -1.0;
    ASSERT_EQ(xtract_sample_entropy(NULL, data, 3, args, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, sample_entropy_has_no_result_when_no_longer_template_matches)
{
    double data[5] = {1.0, 2.0, 1.0, 2.0, 5.0};
    double args[2] = {2.0, 0.1};
    double result = -1.0;

    ASSERT_EQ(xtract_sample_entropy(NULL, data, 5, args, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, sample_and_approximate_entropy_are_unchanged_by_scaling_the_series_and_tolerance_together)
{
    double data[12] = {3.0, -1.5, 4.25, 0.0, 2.0, 9.5, -6.0, 1.0, 1.0, 7.0, -2.5, 3.0};
    double scaled[12];
    double args[2] = {2.0, 3.0};
    double scaled_args[2] = {2.0, 3.0e-100};
    double sample, approximate, scaled_sample, scaled_approximate;
    int i;

    for (i = 0; i < 12; i++)
        scaled[i] = data[i] * 1.0e-100;
    ASSERT_EQ(xtract_sample_entropy(NULL, data, 12, args, &sample), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_approximate_entropy(NULL, data, 12, args, &approximate), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_sample_entropy(NULL, scaled, 12, scaled_args, &scaled_sample), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_approximate_entropy(NULL, scaled, 12, scaled_args, &scaled_approximate), XTRACT_SUCCESS);
    CHECK_REL(scaled_sample, sample, EPSILON);
    CHECK_REL(scaled_approximate, approximate, EPSILON);
}

UTEST(scalar, sample_and_approximate_entropy_reject_a_missing_or_out_of_range_argument_and_set_the_result_to_zero)
{
    double data[6] = {3.0, -1.5, 4.25, 0.0, 2.0, 9.5};
    double args[2] = {2.0, 1.0};
    double result;
    int (*functions[2])(xtract_context *, const double *, const ptrdiff_t, const void *, double *) = {xtract_sample_entropy, xtract_approximate_entropy};
    int f;

    for (f = 0; f < 2; f++)
    {
        result = -1.0;
        ASSERT_EQ(functions[f](NULL, data, 6, NULL, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
        args[0] = 0.0;
        result = -1.0;
        ASSERT_EQ(functions[f](NULL, data, 6, args, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
        args[0] = 1.5;
        result = -1.0;
        ASSERT_EQ(functions[f](NULL, data, 6, args, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
        args[0] = 5.0;
        result = -1.0;
        ASSERT_EQ(functions[f](NULL, data, 6, args, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
        args[0] = 4.0;
        ASSERT_NE(functions[f](NULL, data, 6, args, &result), XTRACT_ARGUMENT_ERROR);
        args[0] = 2.0;
        args[1] = -1.0;
        result = -1.0;
        ASSERT_EQ(functions[f](NULL, data, 6, args, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
        args[1] = NAN;
        result = -1.0;
        ASSERT_EQ(functions[f](NULL, data, 6, args, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
        args[1] = 1.0;
        result = -1.0;
        ASSERT_EQ(functions[f](NULL, data, 3, args, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
        ASSERT_NE(functions[f](NULL, data, 4, args, &result), XTRACT_ARGUMENT_ERROR);
    }
}

UTEST(scalar, sample_and_approximate_entropy_reject_the_most_negative_lengths)
{
    double data[6] = {3.0, -1.5, 4.25, 0.0, 2.0, 9.5};
    double args[2] = {2.0, 1.0};
    double result;
    int (*functions[2])(xtract_context *, const double *, const ptrdiff_t, const void *, double *) = {xtract_sample_entropy, xtract_approximate_entropy};
    int f;

    for (f = 0; f < 2; f++)
    {
        result = -1.0;
        ASSERT_EQ(functions[f](NULL, data, PTRDIFF_MIN, args, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
        result = -1.0;
        ASSERT_EQ(functions[f](NULL, data, PTRDIFF_MIN + 1, args, &result), XTRACT_ARGUMENT_ERROR);
        ASSERT_EQ(result, 0.0);
    }
}

/* ===== Temporal centroid ===== */

UTEST(temporal_centroid, symmetric_envelope_is_centred)
{
    double data[] = {0.0, 1.0, 2.0, 3.0, 2.0, 1.0, 0.0};
    double result = -1.0;

    ASSERT_EQ(xtract_temporal_centroid(NULL, data, 7, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.5, 1e-12);
}

UTEST(temporal_centroid, impulse_sits_at_its_own_position)
{
    double data[11] = {0.0};
    double result = -1.0;

    data[3] = 2.5;

    ASSERT_EQ(xtract_temporal_centroid(NULL, data, 11, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.3, 1e-12);
}

UTEST(temporal_centroid, rising_ramp_lies_past_the_middle)
{
    /* data[n] = n: sum of n^2 over sum of n, divided by N - 1, is (2N - 1) / (3 (N - 1)) */
    double data[10];
    double result = -1.0;
    int n;

    for (n = 0; n < 10; n++)
        data[n] = n;

    ASSERT_EQ(xtract_temporal_centroid(NULL, data, 10, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 19.0 / 27.0, 1e-12);
}

UTEST(temporal_centroid, no_result_when_every_element_is_either_zero)
{
    double zeros[] = {0.0, 0.0, 0.0};
    double negative_zeros[] = {-0.0, -0.0};
    double result = -1.0;

    ASSERT_EQ(xtract_temporal_centroid(NULL, zeros, 3, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_temporal_centroid(NULL, negative_zeros, 2, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(scalar, the_envelope_features_refuse_a_value_below_0_or_a_nan_at_any_position)
{
    int (*const features[5])(xtract_context *, const double *, const ptrdiff_t, const void *, double *) = {
        xtract_attack_time, xtract_decay_time, xtract_decay_rate, xtract_temporal_centroid, xtract_peak_asymmetry};
    const double outside[2] = {-0x1p-1074, NAN};
    const double argv[3] = {1.0, 0.2, 0.9};
    int i, at, feature;

    for (feature = 0; feature < 5; feature++)
        for (at = 0; at < 4; at++)
            for (i = 0; i < 2; i++)
            {
                double data[5] = {1.0, 3.0, 2.0, 1.5, 0.0};
                double result = 1.0;

                data[at] = outside[i];
                ASSERT_EQ(features[feature](NULL, data, 4, argv, &result), XTRACT_ARGUMENT_ERROR);
                ASSERT_EQ(result, 0.0);
                data[at] = -0.0;
                data[4] = outside[i];
                ASSERT_EQ(features[feature](NULL, data, 4, argv, &result), XTRACT_SUCCESS);
            }
}

UTEST(temporal_centroid, needs_two_elements)
{
    double data[] = {1.0};
    double result = -1.0;

    ASSERT_EQ(xtract_temporal_centroid(NULL, data, 1, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

/* ===== Maximum and minimum position ===== */

UTEST(max_position, ends_of_a_ramp)
{
    double rising[] = {0.0, 1.0, 2.0, 3.0, 4.0};
    double falling[] = {4.0, 3.0, 2.0, 1.0, 0.0};
    double result = -1.0;

    ASSERT_EQ(xtract_max_position(NULL, rising, 5, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, 1e-12);
    ASSERT_EQ(xtract_max_position(NULL, falling, 5, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_min_position(NULL, rising, 5, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_min_position(NULL, falling, 5, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, 1e-12);
}

UTEST(max_position, first_occurrence_wins)
{
    double data[] = {0.0, 5.0, 5.0, -2.0, -2.0};
    double result = -1.0;

    ASSERT_EQ(xtract_max_position(NULL, data, 5, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.25, 1e-12);
    ASSERT_EQ(xtract_min_position(NULL, data, 5, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.75, 1e-12);
}

UTEST(max_position, constant_input_is_the_first_element)
{
    double data[] = {2.0, 2.0, 2.0};
    double result = -1.0;

    ASSERT_EQ(xtract_max_position(NULL, data, 3, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    ASSERT_EQ(xtract_min_position(NULL, data, 3, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(max_position, needs_two_elements)
{
    double data[] = {1.0};
    double result = -1.0;

    ASSERT_EQ(xtract_max_position(NULL, data, 1, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_min_position(NULL, data, 1, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

/* ===== Peak asymmetry ===== */

UTEST(peak_asymmetry, symmetric_envelope_is_one)
{
    double data[] = {0.5, 1.0, 2.0, 1.0, 0.5};
    double result = -1.0;

    ASSERT_EQ(xtract_peak_asymmetry(NULL, data, 5, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, 1e-12);
}

UTEST(peak_asymmetry, energy_after_the_peak_over_energy_before_it)
{
    /* before = 1 + 4 + 9 = 14, after = 9 + 1 = 10, the peak counting in both */
    double data[] = {1.0, 2.0, 3.0, 1.0};
    double result = -1.0;

    ASSERT_EQ(xtract_peak_asymmetry(NULL, data, 4, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 10.0 / 14.0, 1e-12);
}

UTEST(peak_asymmetry, peak_first_puts_all_energy_after)
{
    double data[] = {2.0, 1.0, 1.0};
    double result = -1.0;

    ASSERT_EQ(xtract_peak_asymmetry(NULL, data, 3, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 6.0 / 4.0, 1e-12);
}

UTEST(peak_asymmetry, impulse_and_single_element_are_one)
{
    double impulse[] = {0.0, 0.0, 3.0, 0.0};
    double single[] = {4.0};
    double result = -1.0;

    ASSERT_EQ(xtract_peak_asymmetry(NULL, impulse, 4, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, 1e-12);
    ASSERT_EQ(xtract_peak_asymmetry(NULL, single, 1, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0, 1e-12);
}

UTEST(peak_asymmetry, the_same_at_every_power_of_two_a_double_allows)
{
    const double data[5] = {1.0, 2.0, 3.0, 0.5, 1.0};
    double scaled[5];
    int exponents[4] = {1000, 600, -600, -1070};
    double asymmetry, scaled_asymmetry;
    int k, i;

    ASSERT_EQ(xtract_peak_asymmetry(NULL, data, 5, NULL, &asymmetry), XTRACT_SUCCESS);
    for (k = 0; k < 4; k++)
    {
        for (i = 0; i < 5; i++)
            scaled[i] = ldexp(data[i], exponents[k]);
        ASSERT_EQ(xtract_peak_asymmetry(NULL, scaled, 5, NULL, &scaled_asymmetry), XTRACT_SUCCESS);
        ASSERT_EQ(scaled_asymmetry, asymmetry);
    }
}

UTEST(peak_asymmetry, reads_only_the_elements_it_is_given)
{
    /* The four elements given lie between others that are not: the squares
     * up to the peak sum to 2^-200 to within rounding, and those from it to
     * 2^-200 (1 + 2^-20) */
    double padded[12];
    double asymmetry;
    int i;

    for (i = 0; i < 12; i++)
        padded[i] = DBL_MAX;
    padded[4] = ldexp(1.0, -1070);
    padded[5] = ldexp(1.0, -1070);
    padded[6] = ldexp(1.0, -100);
    padded[7] = ldexp(1.0, -110);
    ASSERT_EQ(xtract_peak_asymmetry(NULL, padded + 4, 4, NULL, &asymmetry), XTRACT_SUCCESS);
    ASSERT_EQ(asymmetry, 1.0 + ldexp(1.0, -20));
}

UTEST(peak_asymmetry, no_result_when_every_element_is_zero)
{
    double data[] = {0.0, 0.0};
    double result = -1.0;

    ASSERT_EQ(xtract_peak_asymmetry(NULL, data, 2, NULL, &result), XTRACT_NO_RESULT);
    ASSERT_EQ(result, 0.0);
}

UTEST(peak_asymmetry, n_zero_argument_error)
{
    double data[] = {1.0};
    double result = -1.0;

    ASSERT_EQ(xtract_peak_asymmetry(NULL, data, 0, NULL, &result), XTRACT_ARGUMENT_ERROR);
    ASSERT_EQ(result, 0.0);
}

UTEST(nyquist_coefficient, is_the_sum_with_alternating_signs_over_the_count)
{
    /* 3 - 1 + 4 - 1 + 5 - 9 = 1 */
    double data[6] = {3.0, 1.0, 4.0, 1.0, 5.0, 9.0};
    double result = -1.0;

    ASSERT_EQ(xtract_nyquist_coefficient(NULL, data, 6, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 1.0 / 6.0, EPSILON);
}

UTEST(nyquist_coefficient, of_an_alternation_is_its_amplitude_with_the_sign_of_the_first_element)
{
    double rising[4] = {0.5, -0.5, 0.5, -0.5};
    double falling[4] = {-0.5, 0.5, -0.5, 0.5};
    double result = -1.0;

    ASSERT_EQ(xtract_nyquist_coefficient(NULL, rising, 4, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.5);
    ASSERT_EQ(xtract_nyquist_coefficient(NULL, falling, 4, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, -0.5);
}

UTEST(nyquist_coefficient, of_two_elements_is_half_the_first_less_the_second)
{
    double data[2] = {1.25, -0.5};
    double result = -1.0;

    ASSERT_EQ(xtract_nyquist_coefficient(NULL, data, 2, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.875);
}

UTEST(nyquist_coefficient, picks_the_alternation_out_of_a_sum_of_sinusoids)
{
    double data[16];
    double result = -1.0;
    int n;

    for (n = 0; n < 16; n++)
        data[n] = 0.3 + 0.7 * cos(2.0 * M_PI * 3.0 * n / 16.0) + 0.1 * sin(2.0 * M_PI * 5.0 * n / 16.0) + (n % 2 ? -0.2 : 0.2);

    ASSERT_EQ(xtract_nyquist_coefficient(NULL, data, 16, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 0.2, 1e-12);
}

UTEST(nyquist_coefficient, of_equal_elements_is_exactly_zero)
{
    double tenths[6] = {0.1, 0.1, 0.1, 0.1, 0.1, 0.1};
    double large[4] = {1e200, 1e200, 1e200, 1e200};
    double result = -1.0;

    ASSERT_EQ(xtract_nyquist_coefficient(NULL, tenths, 6, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
    result = -1.0;
    ASSERT_EQ(xtract_nyquist_coefficient(NULL, large, 4, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(nyquist_coefficient, of_elements_on_a_large_offset_is_that_of_their_differences_from_it)
{
    /* (0.5 + 0.25 + 0.125 + 1) / 4, and each element is a double */
    const double offset = 1099511627776.0;
    double data[4] = {offset + 0.5, offset - 0.25, offset + 0.125, offset - 1.0};
    double result = -1.0;

    ASSERT_EQ(xtract_nyquist_coefficient(NULL, data, 4, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.46875);
}

UTEST(nyquist_coefficient, changes_sign_when_the_elements_are_reversed)
{
    double data[8] = {0.3, -1.2, 2.5, 0.7, -0.4, 1.9, 0.05, -2.2};
    double reversed[8];
    double forward = 0.0, backward = 0.0;
    int n;

    for (n = 0; n < 8; n++)
        reversed[n] = data[7 - n];

    ASSERT_EQ(xtract_nyquist_coefficient(NULL, data, 8, NULL, &forward), XTRACT_SUCCESS);
    ASSERT_EQ(xtract_nyquist_coefficient(NULL, reversed, 8, NULL, &backward), XTRACT_SUCCESS);
    /* 0.3 + 1.2 + 2.5 - 0.7 - 0.4 - 1.9 + 0.05 + 2.2 = 3.25 */
    CHECK_REL(forward, 3.25 / 8.0, EPSILON);
    CHECK_REL(backward, -3.25 / 8.0, EPSILON);
}

UTEST(nyquist_coefficient, reads_no_element_past_the_count)
{
    double data[6] = {1.0, 2.0, 3.0, 4.0, 100.0, -100.0};
    double result = -1.0;

    ASSERT_EQ(xtract_nyquist_coefficient(NULL, data, 4, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, -0.5);
}

UTEST(nyquist_coefficient, of_an_alternation_of_the_largest_double_is_that_double)
{
    double data[16];
    double result = -1.0;
    int n;

    for (n = 0; n < 16; n++)
        data[n] = n % 2 ? -DBL_MAX : DBL_MAX;

    ASSERT_EQ(xtract_nyquist_coefficient(NULL, data, 2, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, DBL_MAX);
    ASSERT_EQ(xtract_nyquist_coefficient(NULL, data, 16, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, DBL_MAX);
    ASSERT_EQ(xtract_nyquist_coefficient(NULL, data + 1, 2, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, -DBL_MAX);
}

UTEST(nyquist_coefficient, of_differences_that_overflow_is_finite_where_the_coefficient_is)
{
    /* (2 DBL_MAX + 2e300) / 6 */
    double data[6] = {DBL_MAX, -DBL_MAX, 1e300, -1e300, 0.0, 0.0};
    double cancelling[4] = {DBL_MAX, -DBL_MAX, -DBL_MAX, DBL_MAX};
    double result = -1.0;

    ASSERT_EQ(xtract_nyquist_coefficient(NULL, data, 6, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, DBL_MAX / 3.0 + 1e300 / 3.0, 1e-15);
    ASSERT_EQ(xtract_nyquist_coefficient(NULL, cancelling, 4, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 0.0);
}

UTEST(nyquist_coefficient, keeps_the_last_bit_of_an_element_near_the_least_normal_double)
{
    const double above_the_least = nextafter(DBL_MIN, 1.0);
    double data[2] = {2.0 * above_the_least, 0.0};
    double result = -1.0;

    ASSERT_EQ(xtract_nyquist_coefficient(NULL, data, 2, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, above_the_least);
}

UTEST(nyquist_coefficient, keeps_the_last_bit_of_a_small_element_beside_differences_that_overflow)
{
    /* The differences of the first two pairs overflow and cancel, which
     * leaves an eighth of the fifth element. At the scale the sum is taken
     * again at, 1 / 64, that element is the double after DBL_MIN */
    const double small = ldexp(nextafter(DBL_MIN, 1.0), 6);
    double data[8] = {DBL_MAX, -DBL_MAX, -DBL_MAX, DBL_MAX, 0.0, 0.0, 0.0, 0.0};
    double result = -1.0;

    data[4] = small;
    ASSERT_EQ(xtract_nyquist_coefficient(NULL, data, 8, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, small / 8.0);
}

UTEST(nyquist_coefficient, of_an_element_that_is_not_finite_is_not_finite)
{
    double infinite[2] = {INFINITY, 1.0};
    double undefined[4] = {1.0, 2.0, NAN, 4.0};
    double result = 0.0;

    ASSERT_EQ(xtract_nyquist_coefficient(NULL, infinite, 2, NULL, &result), XTRACT_SUCCESS);
    ASSERT_TRUE(isinf(result) && result > 0.0);
    ASSERT_EQ(xtract_nyquist_coefficient(NULL, undefined, 4, NULL, &result), XTRACT_SUCCESS);
    ASSERT_TRUE(isnan(result));
}

UTEST(nyquist_coefficient, rejects_an_odd_count_and_a_count_below_two_and_sets_the_result_to_zero)
{
    static const ptrdiff_t refused[6] = {3, 1, 0, -1, -2, PTRDIFF_MIN};
    double data[4] = {1.0, -2.0, 3.0, -4.0};
    double result;
    int i;

    for (i = 0; i < 6; i++)
    {
        result = -1.0;
        ASSERT_EQ_MSG(xtract_nyquist_coefficient(NULL, data, refused[i], NULL, &result), XTRACT_ARGUMENT_ERROR, "a refused count");
        ASSERT_EQ(result, 0.0);
    }
    ASSERT_EQ(xtract_nyquist_coefficient(NULL, data, 2, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 1.5);
    ASSERT_EQ(xtract_nyquist_coefficient(NULL, data, 4, NULL, &result), XTRACT_SUCCESS);
    ASSERT_EQ(result, 2.5);
}

typedef int (*scalar_feature)(xtract_context *, const double *, const ptrdiff_t, const void *, double *);

enum
{
    NEEDY_FEATURES = 7,
    NEEDY_LONGEST = 96
};

static const scalar_feature NEEDY[NEEDY_FEATURES] = {xtract_median, xtract_median_absolute_deviation, xtract_permutation_entropy,
                                                     xtract_f0, xtract_mcleod_f0, xtract_periodicity, xtract_signal_confidence};

static const void *needy_argv(const int feature)
{
    static const double centre = 0.25;
    static const double samplerate = 8000.0;
    static const ptrdiff_t order_and_delay[2] = {3, 1};

    if (feature == 1)
        return &centre;
    if (feature == 2)
        return order_and_delay;
    if (feature == 3 || feature == 4)
        return &samplerate;
    return NULL;
}

static void fill_tone(double *data, const int N)
{
    int n;

    for (n = 0; n < N; n++)
        data[n] = sin(0.4 * n) + 0.2 * sin(1.3 * n);
}

UTEST(scalar, a_feature_that_takes_scratch_is_in_a_bad_state_without_a_context_for_its_length)
{
    double data[NEEDY_LONGEST];
    double result;
    xtract_context *shorter = xtract_context_new(NEEDY_LONGEST - 1);
    int f;

    fill_tone(data, NEEDY_LONGEST);
    for (f = 0; f < NEEDY_FEATURES; f++)
    {
        result = -1.0;
        ASSERT_EQ(NEEDY[f](NULL, data, NEEDY_LONGEST, needy_argv(f), &result), XTRACT_BAD_STATE);
        ASSERT_EQ(result, -1.0);
        ASSERT_EQ(NEEDY[f](shorter, data, NEEDY_LONGEST, needy_argv(f), &result), XTRACT_BAD_STATE);
        ASSERT_EQ(result, -1.0);
    }
    xtract_context_delete(shorter);
}

UTEST(scalar, a_context_created_for_exactly_the_length_serves_every_feature_that_takes_scratch)
{
    double data[NEEDY_LONGEST];
    double exact_result, shared_result;
    xtract_context *exact;
    int f, N, exact_code, shared_code;

    fill_tone(data, NEEDY_LONGEST);
    for (N = 4; N <= NEEDY_LONGEST; N++)
    {
        exact = xtract_context_new(N);
        ASSERT_TRUE(exact != NULL);
        for (f = 0; f < NEEDY_FEATURES; f++)
        {
            exact_result = shared_result = -1.0;
            exact_code = NEEDY[f](exact, data, N, needy_argv(f), &exact_result);
            shared_code = NEEDY[f](xttest_context(), data, N, needy_argv(f), &shared_result);
            ASSERT_TRUE(exact_code == XTRACT_SUCCESS || exact_code == XTRACT_NO_RESULT);
            ASSERT_EQ(exact_code, shared_code);
            ASSERT_EQ(exact_result, shared_result);
        }
        xtract_context_delete(exact);
    }
}
