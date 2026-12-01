/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

/* Bounds how far each value that the library computes for a feature built on
 * Ooura's transform can be from the exact value of the feature's expression
 * at the data. Ooura's file is compiled as it is with its double replaced by
 * a type that carries a value and a bound on its distance from the exact
 * value, and the lines of each feature around the transform are written
 * again on that type as src/ has them.
 *
 * usage: transform_bound <feature> <length>
 *
 * The data is read from the standard input, one double a line in
 * hexadecimal, and each value of the result is written with its bound, both
 * in hexadecimal. The length is the one the library's context is made for,
 * which sets the size of the tables of the transform. Compile with
 * -ffp-contract=off, so that every operation rounds once, as the bound
 * assumes. A computation that leaves the range in which a rounding is
 * relative to its result, or that divides by a number whose bound reaches 0,
 * stops with an error. */

#include <cfloat>
#include <climits>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>

/* The most a correctly rounded result differs from the exact one, relatively */
static const double U = DBL_EPSILON / 2;

/* The bound arithmetic rounds each of its own results away from the exact
 * value on the side that keeps a bound sound */
static double up(double x)
{
    return std::nextafter(x, INFINITY);
}

static double down(double x)
{
    return std::nextafter(x, -INFINITY);
}

static void fail(const char *reason)
{
    std::fprintf(stderr, "transform_bound: %s\n", reason);
    std::exit(2);
}

struct carried
{
    double value;
    double bound;
    carried() : value(0), bound(0)
    {
    }
    carried(double v) : value(v), bound(0)
    {
    }
    carried(int v) : value(v), bound(0)
    {
    }
    carried(double v, double b) : value(v), bound(b)
    {
    }
};

static double magnitude(const carried &x)
{
    return up(std::fabs(x.value) + x.bound);
}

/* The rounded result of an operation whose result before rounding is within
 * `moved` of the exact one. The rounding is at most U times the result before
 * rounding, which is at most the rounded result over 1 - U. */
static carried rounded(double value, double moved)
{
    if (!std::isfinite(value) || (value != 0 && std::fabs(value) < 0x1p-900))
        fail("a result is outside the range in which a rounding is relative to it");
    return carried(value, up(up(up(moved + up(U * up(std::fabs(value) + moved))) * (1 + 8 * U))));
}

static carried operator+(const carried &a, const carried &b)
{
    return rounded(a.value + b.value, up(a.bound + b.bound));
}

static carried operator-(const carried &a, const carried &b)
{
    return rounded(a.value - b.value, up(a.bound + b.bound));
}

static carried operator-(const carried &a)
{
    return carried(-a.value, a.bound);
}

static carried operator*(const carried &a, const carried &b)
{
    double product = a.value * b.value;
    if (product == 0 && a.value != 0 && b.value != 0)
        fail("a product underflows");
    return rounded(product, up(up(magnitude(a) * b.bound) + up(std::fabs(b.value) * a.bound)));
}

static carried operator/(const carried &a, const carried &b)
{
    double least = down(std::fabs(b.value) - b.bound);
    double quotient;
    if (!(least > 0))
        fail("a divisor's bound reaches zero");
    quotient = a.value / b.value;
    if (quotient == 0 && a.value != 0)
        fail("a quotient underflows");
    return rounded(quotient, up(up(a.bound + up(magnitude(carried(quotient)) * b.bound)) / least));
}

static carried &operator+=(carried &a, const carried &b)
{
    a = a + b;
    return a;
}

static carried &operator-=(carried &a, const carried &b)
{
    a = a - b;
    return a;
}

static carried &operator*=(carried &a, const carried &b)
{
    a = a * b;
    return a;
}

/* A call of the mathematics library is taken as within two units in the last
 * place of the function's value at the call's argument, which is at most 4 U
 * times that value. The functions called have a slope of at most 1, so the
 * argument's bound moves the value by at most as much. */
static carried call(double value, double moved)
{
    if (!std::isfinite(value) || (value != 0 && std::fabs(value) < 0x1p-900))
        fail("a call's value is outside the range in which its error is relative to it");
    return carried(value, up(up(up(moved + up(4 * U * up(std::fabs(value) + moved))) * (1 + 16 * U))));
}

static carried cos(const carried &x)
{
    return call(std::cos(x.value), x.bound);
}

static carried sin(const carried &x)
{
    return call(std::sin(x.value), x.bound);
}

static carried atan(const carried &x)
{
    return call(std::atan(x.value), x.bound);
}

/* The one call of the arctangent in Ooura's file takes a literal, which stays
 * a double and would call the mathematics library's arctangent with no bound */
#define atan(x) atan(carried(x))
#define double carried
#include "../../../src/ooura/fftsg.c"
#undef double
#undef atan

/* The tables of the transform for a context made for the length, as
 * src/context.c builds them */
struct tables
{
    int limit;
    std::vector<int> bit_reversal;
    std::vector<carried> cosines;
};

static int transform_limit_for(int length)
{
    int power = 2;

    if (length < 2)
        return 0;
    while (power < length)
        power *= 2;
    return power > INT_MAX / 2 ? power : 2 * power;
}

static tables build_tables(int length)
{
    tables t;
    int root = 1;

    t.limit = transform_limit_for(length);
    if (t.limit == 0)
        fail("the context has no transform");
    while (root * root < t.limit / 2)
        root *= 2;
    t.bit_reversal.assign((size_t)root + 2, 0);
    t.cosines.assign((size_t)t.limit / 2, carried());
    makewt(t.limit / 4, t.bit_reversal.data(), t.cosines.data());
    makect(t.limit / 4, t.bit_reversal.data(), t.cosines.data() + t.limit / 4);
    return t;
}

static void transform(tables &t, int n, int direction, carried *values)
{
    if (n > t.limit)
        fail("a transform is longer than the context allows");
    rdft(n, direction, values, t.bit_reversal.data(), t.cosines.data());
}

static void cosine_transform(tables &t, int n, carried *values, carried *work)
{
    if (n > t.limit / 2)
        fail("a cosine transform is longer than the context allows");
    dfct(n, values, work, t.bit_reversal.data(), t.cosines.data());
}

static carried square(const carried &x)
{
    return x * x;
}

/* xtract_autocorrelation_fft() of src/vector.c */
static std::vector<carried> autocorrelation_fft(tables &t, const std::vector<carried> &data)
{
    const int N = (int)data.size();
    const int M = 2 * N;
    std::vector<carried> rfft((size_t)M + 1);
    std::vector<carried> result((size_t)N);
    carried nyquist;
    int n;

    if (N < 2 || (N & (N - 1)) != 0)
        fail("autocorrelation_fft takes a power of two of at least 2 values");
    for (n = 0; n < N; n++)
        rfft[n] = data[n];

    transform(t, M, 1, rfft.data());

    nyquist = 0.5 * square(rfft[1]);
    rfft[0] = 0.5 * square(rfft[0]);
    for (n = 1; n < N; n++)
        rfft[n] = square(rfft[2 * n]) + square(rfft[2 * n + 1]);
    rfft[N] = nyquist;

    cosine_transform(t, N, rfft.data(), rfft.data() + N + 1);

    for (n = 0; n < N; n++)
        result[n] = rfft[n] / (carried((double)N) * N);
    return result;
}

/* xtract_spectrum() of src/vector.c */
static std::vector<carried> spectrum(tables &t, const std::vector<carried> &data)
{
    const int N = (int)data.size();
    const int M = N / 2;
    std::vector<carried> fft(data);
    std::vector<carried> result((size_t)N);
    carried scale;
    int n;

    if (N < 2 || (N & (N - 1)) != 0)
        fail("spectrum takes a power of two of at least 2 values");
    scale = 1.0 / carried((double)N);

    transform(t, N, 1, fft.data());

    for (n = 0; n < M; n++)
    {
        carried real = fft[2 * n];
        carried imag = n == 0 ? carried(0.0) : -fft[2 * n + 1];
        result[n] = real * scale;
        result[M + n] = imag * scale;
    }
    return result;
}

int main(int argc, char **argv)
{
    std::vector<carried> data, result;
    char line[128];
    tables t;

    if (argc != 3)
        fail("usage: transform_bound <feature> <length>");
    while (std::fgets(line, sizeof line, stdin) != NULL)
    {
        char *end;
        double value = std::strtod(line, &end);
        if (end == line)
            fail("a line of the data is not a number");
        data.push_back(carried(value));
    }
    t = build_tables(std::atoi(argv[2]));

    if (std::strcmp(argv[1], "autocorrelation_fft") == 0)
        result = autocorrelation_fft(t, data);
    else if (std::strcmp(argv[1], "spectrum") == 0)
        result = spectrum(t, data);
    else
        fail("the feature is not one the tool has");

    for (const carried &value : result)
        std::printf("%a %a\n", value.value, value.bound);
    return 0;
}
