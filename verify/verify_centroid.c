/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <stdlib.h>

#include "verify.h"

/* The library's callers of the centroid and of the sums are linked to
 * centroid_stub.c, so the three are compiled here under names of their own */
#define xtract_centroid_sums centroid_sums_as_compiled
#define xtract_centroid_in_two_parts centroid_in_two_parts_as_compiled
#define xtract_scaled_moment_sums scaled_moment_sums_as_compiled
#include "../src/centroid.c"
#undef xtract_centroid_sums
#undef xtract_centroid_in_two_parts
#undef xtract_scaled_moment_sums

void verify_centroid_sums(void)
{
    const ptrdiff_t N = nondet_length();
    double *amps = nondet_doubles(N);
    double *freqs = nondet_doubles(N);
    double weighted, total;

    centroid_sums_as_compiled(amps, freqs, N, &weighted, &total);
    free(amps);
    free(freqs);
}

void verify_centroid_in_two_parts(void)
{
    const ptrdiff_t N = nondet_length();
    double *amps = nondet_doubles(N);
    double *freqs = nondet_doubles(N);
    double centroid, rest;

    (void)centroid_in_two_parts_as_compiled(amps, freqs, N, &centroid, &rest);
    free(amps);
    free(freqs);
}

void verify_scaled_moment_sums(void)
{
    const ptrdiff_t N = nondet_length();
    double *amps = nondet_doubles(N);
    double *freqs = nondet_doubles(N);
    double sum = nondet_double(), total = nondet_double();

    /* The library asks for powers 1 to 4 */
    scaled_moment_sums_as_compiled(amps, freqs, N, nondet_double(), nondet_double(), nondet_between(1, 4), &sum, &total);
    free(amps);
    free(freqs);
}
