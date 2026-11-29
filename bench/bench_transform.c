/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

/*
 * Benchmarks for the features that take a transform.
 *
 * Run with: cmake --build --preset default --target bench
 * Filter with: xtbench_transform --filter="spectrum*", built under
 * build/default/bench
 */

#include <math.h>

#include "ubench.h"

#include "xtract/xtract_scalar.h"
#include "xtract/xtract_vector.h"
#include "xtract/libxtract.h"

#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif

enum
{
    LONGEST = 16384
};

static xtract_context *ctx;
static double input[LONGEST];
static double result[LONGEST];

static void setup(void)
{
    int i;

    for (i = 0; i < LONGEST; i++)
        input[i] = sin(2.0 * M_PI * 440.0 * i / 44100.0) + 0.3 * sin(2.0 * M_PI * 880.0 * i / 44100.0);
    ctx = xtract_context_new(LONGEST);
}

#define TRANSFORM_BENCH(feature, n)                    \
    UBENCH(feature, N##n)                              \
    {                                                  \
        xtract_##feature(ctx, input, n, NULL, result); \
        UBENCH_DO_NOTHING(result);                     \
    }

TRANSFORM_BENCH(spectrum, 512)
TRANSFORM_BENCH(spectrum, 4096)
TRANSFORM_BENCH(spectrum, 16384)
TRANSFORM_BENCH(autocorrelation_fft, 512)
TRANSFORM_BENCH(autocorrelation_fft, 4096)
TRANSFORM_BENCH(autocorrelation_fft, 16384)
TRANSFORM_BENCH(periodicity, 512)
TRANSFORM_BENCH(periodicity, 4096)
TRANSFORM_BENCH(periodicity, 16384)

UBENCH_STATE();

int main(int argc, const char *const argv[])
{
    int status;

    setup();
    if (ctx == NULL)
        return 1;
    status = ubench_main(argc, argv);
    xtract_context_delete(ctx);

    return status;
}
