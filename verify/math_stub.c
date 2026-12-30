/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#undef sqrt

#include <float.h>
#include <limits.h>
#include <math.h>

#include "verify.h"

double pow(double x, double y)
{
    return nondet_double();
}

_Bool stub_any_sqrt;

double stub_sqrt(double x)
{
    return stub_any_sqrt ? nondet_double() : sqrt(x);
}

double remainder(double x, double y)
{
    return nondet_double();
}

double atan2(double y, double x)
{
    return nondet_double();
}

double cbrt(double x)
{
    return nondet_double();
}

double log1p(double x)
{
    return nondet_double();
}

double expm1(double x)
{
    return nondet_double();
}

double hypot(double x, double y)
{
    return nondet_double();
}

double fma(double x, double y, double z)
{
    return nondet_double();
}

int __builtin_isfinite(double x)
{
    return __CPROVER_isfinited(x);
}

double frexp(double x, int *exponent)
{
    *exponent = nondet_int();
    __CPROVER_assume(*exponent >= DBL_MIN_EXP - DBL_MANT_DIG && *exponent <= DBL_MAX_EXP);

    return nondet_double();
}

double ldexp(double x, int exponent)
{
    return nondet_double();
}

int ilogb(double x)
{
    int exponent = nondet_int();

    if (x == 0.0)
        return FP_ILOGB0;
    if (__CPROVER_isnand(x))
        return FP_ILOGBNAN;
    if (__CPROVER_isinfd(x))
        return INT_MAX;
    __CPROVER_assume(exponent >= DBL_MIN_EXP - DBL_MANT_DIG && exponent < DBL_MAX_EXP);

    return exponent;
}
