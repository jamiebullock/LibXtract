#ifndef FFTSG_H
#define FFTSG_H

#include <stddef.h>

/* FFT functions */
void cdft(ptrdiff_t n, int isgn, double *a, ptrdiff_t *ip, double *w);
void rdft(ptrdiff_t n, int isgn, double *a, ptrdiff_t *ip, double *w);
void ddct(ptrdiff_t n, int isgn, double *a, ptrdiff_t *ip, double *w);
void ddst(ptrdiff_t n, int isgn, double *a, ptrdiff_t *ip, double *w);
void dfct(ptrdiff_t n, double *a, double *t, ptrdiff_t *ip, double *w);
void dfst(ptrdiff_t n, double *a, double *t, ptrdiff_t *ip, double *w);

/* Auxiliary functions */
void makewt(ptrdiff_t nw, ptrdiff_t *ip, double *w);
void makect(ptrdiff_t nc, ptrdiff_t *ip, double *c);

#endif
