/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include "ooura/fftsg.h"

void rdft(ptrdiff_t n, int isgn, double *a, ptrdiff_t *ip, double *w)
{
    __CPROVER_havoc_object(a);
}

void dfct(ptrdiff_t n, double *a, double *t, ptrdiff_t *ip, double *w)
{
    __CPROVER_havoc_object(a);
}

void makewt(ptrdiff_t nw, ptrdiff_t *ip, double *w)
{
    __CPROVER_havoc_object(ip);
    __CPROVER_havoc_object(w);
}

void makect(ptrdiff_t nc, ptrdiff_t *ip, double *c)
{
    __CPROVER_havoc_object(ip);
    __CPROVER_havoc_object(c);
}
