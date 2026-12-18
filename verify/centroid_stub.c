/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include "xtract_centroid_private.h"

#include "verify.h"

static void a_spectrum_that_can_be_read(const double *amps, const double *freqs, const ptrdiff_t m)
{
    __CPROVER_assert(m < 1 || __CPROVER_r_ok(amps, (size_t)m * sizeof(double)), "a spectrum has m amplitudes that can be read");
    __CPROVER_assert(m < 1 || __CPROVER_r_ok(freqs, (size_t)m * sizeof(double)), "a spectrum has m frequencies that can be read");
}

void xtract_centroid_sums(const double *amps, const double *freqs, const ptrdiff_t m, double *weighted, double *total)
{
    a_spectrum_that_can_be_read(amps, freqs, m);
    *weighted = nondet_double();
    *total = nondet_double();
}

int xtract_centroid_in_two_parts(const double *amps, const double *freqs, const ptrdiff_t m, double *centroid, double *rest)
{
    a_spectrum_that_can_be_read(amps, freqs, m);
    if (nondet_bool())
        return 0;
    *centroid = nondet_double();
    *rest = nondet_double();

    return 1;
}

void xtract_scaled_moment_sums(const double *amps, const double *freqs, const ptrdiff_t m, const double centre, const double rest,
                               const int power, double *sum, double *total)
{
    a_spectrum_that_can_be_read(amps, freqs, m);
    __CPROVER_assert(power >= 1 && power <= 4, "a moment's power is from 1 to 4");
    if (nondet_bool())
    {
        *sum = nondet_double();
        *total = nondet_double();
    }
}
