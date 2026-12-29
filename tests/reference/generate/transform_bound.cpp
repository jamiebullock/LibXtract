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
 * usage: transform_bound <feature> <length> [argument [argument]]
 *
 * The data is read from the standard input, one double a line in
 * hexadecimal, and each value of the result is written with its bound, both
 * in hexadecimal. The length is the one the library's context is made for,
 * which sets the size of the tables of the transform, and the arguments are
 * the feature's own where it takes any. Compile with
 * -ffp-contract=off, so that every operation rounds once, as the bound
 * assumes. A computation that leaves the range in which a rounding is
 * relative to its result, or that divides by a number whose bound reaches 0,
 * stops with an error. */

#include <cfloat>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <type_traits>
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
    /* A whole number, which the bound of 0 takes to be exact as a double */
    template <typename T, typename std::enable_if<std::is_integral<T>::value, int>::type = 0>
    carried(T v) : value((double)v), bound(0)
    {
        if (!(std::fabs(value) <= 9007199254740992.0))
            fail("a whole number is not exact as a double");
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
 * times that value. `moved` is the most the argument's bound moves the
 * value. */
static carried call(double value, double moved)
{
    if (!std::isfinite(value) || (value != 0 && std::fabs(value) < 0x1p-900))
        fail("a call's value is outside the range in which its error is relative to it");
    return carried(value, up(up(up(moved + up(4 * U * up(std::fabs(value) + moved))) * (1 + 16 * U))));
}

/* The cosine, the sine and the arctangent have a slope of at most 1, so the
 * argument's bound moves the value by at most as much */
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

/* The logarithm's slope is at most 1 over the least the argument can be */
static carried log(const carried &x)
{
    const double least = down(x.value - x.bound);
    if (!(least > 0))
        fail("a logarithm of a number whose bound reaches 0");
    return call(std::log(x.value), up(x.bound / least));
}

/* The square root is correctly rounded, and the argument's bound moves it by
 * at most the bound over the root of the least the argument can be, and by
 * at most the root of the bound, which holds where the bound reaches 0 */
static carried sqrt(const carried &x)
{
    double least = down(x.value - x.bound);
    double moved = up(std::sqrt(x.bound));
    if (x.value < 0)
        fail("a square root of a number below 0");
    if (least > 0 && up(x.bound / down(std::sqrt(least))) < moved)
        moved = up(x.bound / down(std::sqrt(least)));
    return rounded(std::sqrt(x.value), moved);
}

/* Whether a number whose exact value is 0 or clear of 0 by its bound is 0 */
static bool is_zero(const carried &x)
{
    if (x.value == 0 && x.bound == 0)
        return true;
    if (std::fabs(x.value) > x.bound)
        return false;
    fail("a comparison with 0 is not decided by the bound");
    return false;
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
    ptrdiff_t limit;
    std::vector<ptrdiff_t> bit_reversal;
    std::vector<carried> cosines;
};

static ptrdiff_t transform_limit_for(ptrdiff_t length)
{
    ptrdiff_t power = 2;

    if (length < 2)
        return 0;
    while (power < length)
        power *= 2;
    return 2 * power;
}

static tables build_tables(ptrdiff_t length)
{
    tables t;
    ptrdiff_t root = 1;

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

static void transform(tables &t, ptrdiff_t n, int direction, carried *values)
{
    if (n > t.limit)
        fail("a transform is longer than the context allows");
    rdft(n, direction, values, t.bit_reversal.data(), t.cosines.data());
}

static void cosine_transform(tables &t, ptrdiff_t n, carried *values, carried *work)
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

/* xtract_mean_in_two_parts() of src/mean.c. An element less the first part,
 * less the second, is the element less the mean whatever number the first
 * part is. So the first part is taken as the double that the library
 * computes, an exact number, and its rounding moves no difference from the
 * mean */
static void mean_in_two_parts(const carried *series, const int count, carried *mean, carried *rest)
{
    carried offsets = 0.0, differences = 0.0;
    int n;

    for (n = 1; n < count; n++)
        offsets += series[n] - series[0];
    *mean = carried((series[0] + offsets / count).value);
    for (n = 0; n < count; n++)
        differences += series[n] - *mean;
    *rest = differences / count;
}

/* Whether a - b is a double, as lost_by_difference() of src/vector.c finds */
static bool difference_is_exact(const double a, const double b)
{
    const double difference = a - b;
    const double part = difference - a;

    return (a - (difference - part)) - (b + part) == 0.0;
}

/* xtract_spectrum() of src/vector.c */
static std::vector<carried> spectrum(tables &t, const std::vector<carried> &data)
{
    const int N = (int)data.size();
    const int M = N / 2;
    std::vector<carried> fft(data);
    std::vector<carried> result((size_t)N);
    carried scale, mean, rest;
    bool centred = true;
    int n;

    if (N < 2 || (N & (N - 1)) != 0)
        fail("spectrum takes a power of two of at least 2 values");
    scale = 1.0 / carried((double)N);

    /* The library takes the mean off every element where each subtraction
     * is exact, and those differences carry only what their elements carry */
    mean_in_two_parts(data.data(), N, &mean, &rest);
    for (n = 0; n < N; n++)
        centred = centred && difference_is_exact(data[n].value, mean.value);
    if (centred)
        for (n = 0; n < N; n++)
            fft[n] = carried(data[n].value - mean.value, data[n].bound);
    transform(t, N, 1, fft.data());

    for (n = 0; n < M; n++)
    {
        carried real = fft[2 * n];
        carried imag = n == 0 ? carried(0.0) : -fft[2 * n + 1];
        result[n] = real * scale;
        result[M + n] = imag * scale;
    }
    if (centred)
        result[0] = mean + result[0];
    return result;
}

/* M_PI, the double nearest pi, which is within 1.23e-16 of it */
static const carried pi_double(M_PI, 0x1.2p-53);

/* unit_scale() of src/multivariate.c at a centre of 0 */
static double unit_scale(const carried *series, const int M)
{
    double largest = 0.0;
    int n, exponent;

    for (n = 0; n < M; n++)
    {
        if (!std::isfinite(series[n].value))
            return 1.0;
        largest = std::fmax(largest, std::fabs(series[n].value));
    }
    if (largest == 0.0)
        return 0.0;
    (void)std::frexp(largest, &exponent);
    return std::ldexp(1.0, exponent < DBL_MIN_EXP ? -DBL_MIN_EXP : -exponent);
}

/* windowed_segment() and segment_bins() of src/multivariate.c. A number
 * times a power of two is exact, and so is its bound times it */
static void segment_bins(tables &t, const carried *series, const double scale, const std::vector<carried> &window,
                         const int L, carried *real, carried *imaginary)
{
    std::vector<carried> segment((size_t)L);
    carried mean, rest;
    int n, k;

    for (n = 0; n < L; n++)
        segment[n] = carried(scale * series[n].value, scale * series[n].bound);
    mean_in_two_parts(segment.data(), L, &mean, &rest);
    for (n = 0; n < L; n++)
        segment[n] = ((segment[n] - mean) - rest) * window[n];
    transform(t, L, 1, segment.data());
    real[0] = segment[0];
    for (k = 1; k < L / 2; k++)
    {
        real[k] = segment[2 * k];
        imaginary[k] = segment[2 * k + 1];
    }
    imaginary[0] = 0.0;
}

/* xtract_coherence() of src/multivariate.c */
static std::vector<carried> coherence(tables &t, const std::vector<carried> &data, const int L)
{
    const int N = (int)data.size();
    const int M = N / 2;
    const int bins = L / 2;
    std::vector<carried> window((size_t)L), real_x((size_t)bins), imaginary_x((size_t)bins);
    std::vector<carried> real_y((size_t)bins), imaginary_y((size_t)bins), power_x((size_t)bins);
    std::vector<carried> power_y((size_t)bins), cross_real((size_t)bins), cross_imaginary((size_t)bins);
    std::vector<carried> result((size_t)bins);
    double scale_x, scale_y;
    int read, start, n, k;

    if (N < 2 || N % 2 != 0 || L < 2 || (L & (L - 1)) != 0 || N / 3 < L)
        fail("coherence takes two frames of at least one and a half segments of a power of two");
    for (n = 0; n < L; n++)
        window[n] = 0.5 - 0.5 * cos(2.0 * pi_double * n / L);

    read = (M - L) / bins * bins + L;
    scale_x = unit_scale(data.data(), read);
    scale_y = unit_scale(data.data() + M, read);

    for (start = 0; start + L <= M; start += bins)
    {
        segment_bins(t, data.data() + start, scale_x, window, L, real_x.data(), imaginary_x.data());
        segment_bins(t, data.data() + M + start, scale_y, window, L, real_y.data(), imaginary_y.data());
        for (k = 0; k < bins; k++)
        {
            power_x[k] += square(real_x[k]) + square(imaginary_x[k]);
            power_y[k] += square(real_y[k]) + square(imaginary_y[k]);
            cross_real[k] += real_x[k] * real_y[k] + imaginary_x[k] * imaginary_y[k];
            cross_imaginary[k] += imaginary_x[k] * real_y[k] - real_x[k] * imaginary_y[k];
        }
    }

    for (k = 0; k < bins; k++)
    {
        carried norm_x, norm_y, value;

        if (is_zero(power_x[k]) || is_zero(power_y[k]))
        {
            result[k] = 0.0;
            continue;
        }
        norm_x = sqrt(power_x[k]);
        norm_y = sqrt(power_y[k]);
        value = square(cross_real[k] / norm_x / norm_y) + square(cross_imaginary[k] / norm_x / norm_y);
        /* The least of 1 and a number moves by no more than the number */
        result[k] = value.value > 1.0 ? carried(1.0, value.bound) : value;
    }
    return result;
}

/* A number times a power of two is exact where the product is 0 or a normal
 * double. Its bound times the power is exact too, or is below the least
 * normal double, where ldexp() rounds it by less than the step that up()
 * adds */
static carried times_power_of_two(const carried &x, const int power)
{
    const double value = std::ldexp(x.value, power);
    double bound = std::ldexp(x.bound, power);

    if ((value != 0.0 && !(std::fabs(value) >= DBL_MIN)) || !std::isfinite(value) || !std::isfinite(bound))
        fail("a number times a power of two leaves the normal doubles");
    if (x.bound != 0.0 && bound < DBL_MIN)
        bound = up(bound);
    return carried(value, bound);
}

/* xtract_welch_spectrum() of src/vector.c */
static std::vector<carried> welch_spectrum(tables &t, const std::vector<carried> &data, const int L,
                                           const double sample_rate)
{
    const int N = (int)data.size();
    const int bins = L / 2;
    std::vector<carried> window((size_t)L), real((size_t)bins), imaginary((size_t)bins), result((size_t)L);
    carried window_squares, spacing;
    double scale;
    int start, exponent, n, k, segments = 0;

    if (L < 2 || (L & (L - 1)) != 0 || N < L)
        fail("welch_spectrum takes at least one segment of a power of two of at least 2 values");
    for (n = 0; n < L; n++)
    {
        window[n] = 0.5 * (1.0 - cos(2.0 * pi_double * n / L));
        window_squares += square(window[n]);
    }
    scale = unit_scale(data.data(), (N - L) / bins * bins + L);
    (void)std::frexp(scale, &exponent);

    for (start = 0; start + L <= N; start += bins)
    {
        segment_bins(t, data.data() + start, scale, window, L, real.data(), imaginary.data());
        for (k = 0; k < bins; k++)
            result[k] += square(real[k]) + square(imaginary[k]);
        segments++;
    }

    spacing = carried(sample_rate) / L;
    for (k = 0; k < bins; k++)
    {
        result[k] = times_power_of_two(result[k] / (segments * window_squares), 2 * (1 - exponent));
        result[bins + k] = k * spacing;
    }
    return result;
}

/* Which of two numbers is the greater, as both the doubles and their exact
 * values order them: two exact numbers by their values, and otherwise two
 * numbers whose bounds keep them apart */
static int order(const carried &a, const carried &b)
{
    if (a.bound == 0 && b.bound == 0)
        return a.value < b.value ? -1 : a.value > b.value;
    if (down(a.value - a.bound) > up(b.value + b.bound))
        return 1;
    if (up(a.value + a.bound) < down(b.value - b.bound))
        return -1;
    fail("a comparison is not decided by the bounds");
    return 0;
}

static carried fabs(const carried &x)
{
    return carried(std::fabs(x.value), x.bound);
}

/* The greater of two numbers moves by no more than the larger bound */
static carried greater(const carried &a, const carried &b)
{
    return carried(a.value > b.value ? a.value : b.value, a.bound > b.bound ? a.bound : b.bound);
}

/* 0.8 and 0.01, the doubles nearest 4/5 and 1/100, which are within 4.5e-17
 * and 2.1e-19 of them */
static const carried four_fifths(0.8, 0x1p-54);
static const carried one_hundredth(0.01, 0x1p-62);

/* The capacity of the scratch of a context, in doubles a value of the length
 * it is made for, as src/context.c gives it */
static const int scratch_doubles_per_element = 3;

/* mcleod_lags() of src/scalar.c */
static int mcleod_lags(const int N)
{
    return N / 2 + 1 < N - 1 ? N / 2 + 1 : N - 1;
}

/* The power of two of unit_exponent() of src/scalar.c */
static double mcleod_unit_scale(const std::vector<carried> &data)
{
    double largest = 0.0;
    int exponent;

    for (const carried &x : data)
    {
        if (std::fabs(x.value) > largest)
            largest = std::fabs(x.value);
    }
    if (largest == 0.0 || !std::isfinite(largest))
        return 1.0;
    (void)std::frexp(largest, &exponent);
    return std::ldexp(1.0, exponent < DBL_MIN_EXP ? -DBL_MIN_EXP : -exponent);
}

/* mcleod_rounding() of src/scalar.c */
static carried mcleod_rounding(const std::vector<carried> &data, const carried &unit)
{
    const int N = (int)data.size();
    carried energy = 0.0;
    int n;

    for (n = 0; n < N; n++)
        energy += square(unit * data[n]);
    return 4.0 * carried(N) * DBL_EPSILON * energy;
}

/* mcleod_nsdf_of() of src/scalar.c */
static carried mcleod_nsdf_of(const carried &r, const carried &m, const carried &rounding)
{
    return (order(m, 0.0) > 0 && order(fabs(r), rounding) > 0) ? 2.0 * r / m : carried(0.0);
}

/* mcleod_nsdf_take() and mcleod_nsdf_by_transform() of src/scalar.c, in a
 * context made for `context` values with none of its scratch held */
static std::vector<carried> mcleod_nsdf(tables &t, const std::vector<carried> &data, const int context)
{
    const int N = (int)data.size();
    const int lags = mcleod_lags(N);
    const carried unit = mcleod_unit_scale(data);
    const carried rounding = mcleod_rounding(data, unit);
    const size_t capacity = (size_t)scratch_doubles_per_element * (size_t)context;
    int length = 8, half, tau, n;
    carried first = 0.0, last = 0.0, scale, r, nyquist;
    std::vector<carried> work;

    if (N < 1)
        fail("the NSDF takes at least one value");
    while (length < N + lags && length < t.limit)
        length *= 2;
    if (N > context || length < N + lags || length > t.limit || (size_t)length > capacity)
        fail("the library computes the NSDF by its sums for this length");
    half = length / 2;
    work.assign((size_t)length, carried());

    for (n = 0; n < N; n++)
        work[n] = unit * data[n];
    transform(t, length, 1, work.data());

    nyquist = 0.5 * square(work[1]);
    work[0] = 0.5 * square(work[0]);
    for (n = 1; n < half; n++)
        work[n] = square(work[2 * n]) + square(work[2 * n + 1]);
    work[half] = nyquist;

    cosine_transform(t, half, work.data(), work.data() + half + 1);

    scale = 2.0 / carried(length);

    for (n = 0; n < N - lags; n++)
        first += square(unit * data[n]);
    for (n = lags; n < N; n++)
        last += square(unit * data[n]);

    for (tau = lags; tau >= 0; tau--)
    {
        if (tau < lags)
        {
            first += square(unit * data[N - tau - 1]);
            last += square(unit * data[tau]);
        }

        r = scale * work[tau];
        work[tau] = mcleod_nsdf_of(r, first + last, rounding);
    }
    work.resize((size_t)lags + 1);
    return work;
}

/* mcleod_interpolate() of src/scalar.c */
static void mcleod_interpolate(const std::vector<carried> &nsdf, const int tau, carried *offset, carried *height)
{
    const carried a = nsdf[tau - 1];
    const carried b = nsdf[tau];
    const carried c = nsdf[tau + 1];
    const carried denom = a - 2.0 * b + c;
    carried value;

    if (is_zero(denom))
    {
        *offset = 0.0;
        *height = b;
        return;
    }

    *offset = 0.5 * (a - c) / denom;
    value = b - 0.125 * (a - c) * (a - c) / denom;
    /* The least of 1 and a number moves by no more than the number */
    *height = value.value < 1.0 ? value : carried(1.0, value.bound);
}

static carried mcleod_peak_height(const std::vector<carried> &nsdf, const int tau)
{
    carried offset, height;

    mcleod_interpolate(nsdf, tau, &offset, &height);
    return height;
}

/* mcleod_next_key_maximum() of src/scalar.c */
static bool mcleod_next_key_maximum(const std::vector<carried> &nsdf, const int lags, int *scan, int *peak)
{
    int tau = *scan;

    while (tau < lags && !(order(nsdf[tau], 0.0) > 0 && order(nsdf[tau - 1], 0.0) <= 0))
        tau++;

    if (tau >= lags)
    {
        *scan = lags;
        return false;
    }

    *peak = tau;
    while (++tau < lags && order(nsdf[tau], 0.0) > 0)
    {
        if (order(nsdf[tau], nsdf[*peak]) > 0)
            *peak = tau;
    }
    *scan = tau;

    return !(*peak == lags - 1 && order(nsdf[lags], nsdf[*peak]) > 0);
}

/* mcleod_highest_key_maximum() of src/scalar.c */
static bool mcleod_highest_key_maximum(const std::vector<carried> &nsdf, const int lags, carried *highest)
{
    int scan = 1, peak;
    bool found = false;

    *highest = 0.0;
    while (mcleod_next_key_maximum(nsdf, lags, &scan, &peak))
    {
        *highest = greater(*highest, mcleod_peak_height(nsdf, peak));
        found = true;
    }
    return found;
}

/* mcleod_pitch_peak() of src/scalar.c */
static bool mcleod_pitch_peak(const std::vector<carried> &nsdf, const int lags, int *peak)
{
    carried highest, cutoff;
    int scan = 1;

    if (!mcleod_highest_key_maximum(nsdf, lags, &highest) || order(highest, one_hundredth) < 0)
        return false;

    cutoff = four_fifths * highest;
    while (mcleod_next_key_maximum(nsdf, lags, &scan, peak))
    {
        if (order(mcleod_peak_height(nsdf, *peak), cutoff) >= 0)
            return true;
    }
    return false;
}

/* xtract_mcleod_f0() of src/scalar.c */
static std::vector<carried> mcleod_f0(tables &t, const std::vector<carried> &data, const int context,
                                      const double sample_rate)
{
    const std::vector<carried> nsdf = mcleod_nsdf(t, data, context);
    const int lags = mcleod_lags((int)data.size());
    carried offset, height;
    int best_tau;

    if (!mcleod_pitch_peak(nsdf, lags, &best_tau))
        fail("mcleod_f0 gives no result for the data");
    mcleod_interpolate(nsdf, best_tau, &offset, &height);
    return {carried(sample_rate) / (carried(best_tau) + offset)};
}

/* xtract_periodicity() of src/scalar.c */
static std::vector<carried> periodicity(tables &t, const std::vector<carried> &data, const int context)
{
    const std::vector<carried> nsdf = mcleod_nsdf(t, data, context);
    carried highest;

    if (!mcleod_highest_key_maximum(nsdf, mcleod_lags((int)data.size()), &highest))
        fail("periodicity gives no result for the data");
    return {highest};
}

/* xtract_signal_confidence() of src/scalar.c */
static std::vector<carried> signal_confidence(tables &t, const std::vector<carried> &data, const int context)
{
    const std::vector<carried> nsdf = mcleod_nsdf(t, data, context);
    int peak;

    if (!mcleod_pitch_peak(nsdf, mcleod_lags((int)data.size()), &peak))
        fail("signal_confidence gives no result for the data");
    return {mcleod_peak_height(nsdf, peak)};
}

/* xtract_log_of_counted_share() of src/xtract_macros_private.h: the log of
 * a coefficient as a share of the largest, a share of no less than
 * DBL_EPSILON. A share whose bound reaches DBL_EPSILON is within that bound
 * of the share counted. */
static carried log_of_counted_share(const carried &coefficient, const carried &largest)
{
    const carried share = coefficient / largest;

    if (up(share.value + share.bound) <= DBL_EPSILON)
        return log(carried(DBL_EPSILON));
    return log(carried(share.value > DBL_EPSILON ? share.value : DBL_EPSILON, share.bound));
}

/* Whether a coefficient's share of the largest is above DBL_EPSILON by
 * more than its bound */
static bool is_counted_as_its_share(const carried &coefficient, const carried &largest)
{
    const carried share = coefficient / largest;

    return down(share.value - share.bound) > DBL_EPSILON;
}

/* xtract_log_parabola_offset() of src/xtract_macros_private.h. The largest
 * coefficient divides all three, so where each counts as its share the
 * bound of the largest moves the three logs alike and their differences by
 * nothing, and the largest is taken as the double it is. */
static carried log_parabola_offset(const carried &below, const carried &middle, const carried &above,
                                   const carried &largest)
{
    const bool as_shares = is_counted_as_its_share(below, largest) && is_counted_as_its_share(middle, largest) &&
                           is_counted_as_its_share(above, largest);
    const carried divisor = as_shares ? carried(largest.value) : largest;
    const carried log_middle = log_of_counted_share(middle, divisor);
    const carried log_below = log_of_counted_share(below, divisor) - log_middle;
    const carried log_above = log_of_counted_share(above, divisor) - log_middle;
    const carried denominator = log_below + log_above;

    if (is_zero(denominator))
        fail("the logs of three coefficients are equal");
    return 0.5 * (log_below - log_above) / denominator;
}

/* xtract_failsafe_f0() of src/scalar.c where xtract_f0() gives no result:
 * the magnitudes of the spectrum, xtract_peak_spectrum() of src/vector.c on
 * them, and xtract_lowest_value() of src/scalar.c of the frequencies of the
 * peaks above 0 */
static std::vector<carried> failsafe_f0(tables &t, const std::vector<carried> &data, const double sample_rate)
{
    const int N = (int)data.size();
    const int M = N / 2;
    const std::vector<carried> bins = spectrum(t, data);
    const carried q = carried(sample_rate) / carried(N);
    std::vector<carried> magnitudes((size_t)M), frequencies((size_t)M);
    carried max = 0.0, threshold, largest, lowest;
    int n;

    for (n = 0; n < M; n++)
        magnitudes[n] = sqrt(square(bins[n]) + square(bins[M + n]));

    for (n = 1; n < M; n++)
        max = greater(max, magnitudes[n]);
    threshold = 10.0 * (one_hundredth * max);
    largest = greater(magnitudes[0], max);
    if (!(order(largest, 0.0) > 0))
        fail("failsafe_f0 has no magnitude above 0");

    for (n = 0; n < M; n++)
    {
        if (n >= 1 && n + 1 < M && order(magnitudes[n], threshold) >= 0 &&
            order(magnitudes[n], magnitudes[n - 1]) > 0 && order(magnitudes[n], magnitudes[n + 1]) > 0)
            frequencies[n] =
                q * (carried(n) + log_parabola_offset(magnitudes[n - 1], magnitudes[n], magnitudes[n + 1], largest));
        else
            frequencies[n] = -1.0;
    }

    n = 0;
    while (n < M && !(order(frequencies[n], 0.0) > 0))
        n++;
    if (n == M)
        fail("failsafe_f0 gives no result for the data");
    lowest = frequencies[n];
    for (n++; n < M; n++)
    {
        if (order(frequencies[n], 0.0) > 0 && order(frequencies[n], lowest) < 0)
            lowest = frequencies[n];
    }
    return {lowest};
}

/* A sample rate that the library accepts: a whole argument that is a finite
 * number above 0 */
static double sample_rate_of(const char *argument)
{
    char *end;
    const double rate = std::strtod(argument, &end);

    if (end == argument || *end != '\0' || !std::isfinite(rate) || !(rate > 0))
        fail("the sample rate is not a finite number above 0");
    return rate;
}

int main(int argc, char **argv)
{
    std::vector<carried> data, result;
    char line[128];
    tables t;

    if (argc < 3 || argc > 5)
        fail("usage: transform_bound <feature> <length> [argument [argument]]");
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
    else if (std::strcmp(argv[1], "coherence") == 0 && argc == 4)
        result = coherence(t, data, std::atoi(argv[3]));
    else if (std::strcmp(argv[1], "welch_spectrum") == 0 && argc == 5)
        result = welch_spectrum(t, data, std::atoi(argv[3]), sample_rate_of(argv[4]));
    else if (std::strcmp(argv[1], "mcleod_f0") == 0 && argc == 4)
        result = mcleod_f0(t, data, std::atoi(argv[2]), sample_rate_of(argv[3]));
    else if (std::strcmp(argv[1], "periodicity") == 0)
        result = periodicity(t, data, std::atoi(argv[2]));
    else if (std::strcmp(argv[1], "signal_confidence") == 0)
        result = signal_confidence(t, data, std::atoi(argv[2]));
    else if (std::strcmp(argv[1], "failsafe_f0") == 0 && argc == 4)
        result = failsafe_f0(t, data, sample_rate_of(argv[3]));
    else
        fail("the feature is not one the tool has");

    for (const carried &value : result)
        std::printf("%a %a\n", value.value, value.bound);
    return 0;
}
