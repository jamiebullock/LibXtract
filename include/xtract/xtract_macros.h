/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2006 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

/** \file xtract_macros.h: defines useful public macros */

#ifndef XTRACT_MACROS_H
#define XTRACT_MACROS_H

#ifdef __cplusplus
extern "C"
{
#endif

#include <float.h>
#include <stddef.h>
#include <stdint.h>

/** \brief The largest N a feature takes: the largest power of two below the
 * number of doubles in an array of PTRDIFF_MAX bytes, the longest the platform
 * can index. As a power of two it is exact as a double */
#define XTRACT_MAX_LENGTH (PTRDIFF_MAX / (ptrdiff_t)sizeof(double) / 2 + 1)

/** \brief The largest whole number whose square is at most XTRACT_MAX_LENGTH:
 * the most rows of a square result */
#define XTRACT_MAX_SIDE (PTRDIFF_MAX > 2147483647 ? (ptrdiff_t)759250124 : (ptrdiff_t)11585)

#define XTRACT_BARK_BANDS 26
#define XTRACT_PITCH_CLASSES 12
#define XTRACT_UNBOUNDED_MIN (-DBL_MAX) /* result/argv has no lower bound */
#define XTRACT_UNBOUNDED_MAX DBL_MAX    /* result/argv has no upper bound */
#define XTRACT_UNKNOWN_MIN (-DBL_MAX)   /* lower bound has not been determined */
#define XTRACT_UNKNOWN_MAX DBL_MAX      /* upper bound has not been determined */
#define XTRACT_MAXARGS 5

/* The frequency of an empty element of a spectrum, whose coefficient is 0: xtract_peak_spectrum() and xtract_harmonic_spectrum()
 * write it. A feature that reads the frequencies of a spectrum passes over
 * every element whose frequency is below 0 */
#define XTRACT_EMPTY_FREQUENCY (-1.0)

/* Recommended LPC cepstrum order Q for a given LPC order p. Rabiner & Juang
 * recommend Q ~ (3/2)p with Q > p; this rounds (3/2)p to the nearest integer
 * (and keeps Q > p for all p >= 1). Pass the result as xtract_lpcc's argv[0]
 * to request this many cepstral coefficients. */
#define XTRACT_LPCC_CEPSTRUM_ORDER(p) ((3 * (p) + 1) / 2)

#ifdef __cplusplus
}
#endif

#endif
