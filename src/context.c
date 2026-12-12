/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <assert.h>
#include <stdlib.h>

#include "ooura/fftsg.h"

#include "xtract/xtract_context.h"
#include "xtract/xtract_macros.h"

#include "xtract_context_private.h"
#include "xtract_macros_private.h"

#if defined(__SANITIZE_ADDRESS__)
#define XTRACT_ADDRESS_SANITIZER
#elif defined(__has_feature)
#if __has_feature(address_sanitizer)
#define XTRACT_ADDRESS_SANITIZER
#endif
#endif

#ifdef XTRACT_ADDRESS_SANITIZER
#include <sanitizer/asan_interface.h>
#endif

#define SCRATCH_DOUBLES_PER_ELEMENT 3

struct xtract_context_
{
    double *scratch;
    size_t capacity;
    size_t held;
    ptrdiff_t max_N;
    ptrdiff_t transform_limit;
    ptrdiff_t *bit_reversal;
    double *cosines;
};

/* Under the address sanitizer the scratch that no call holds is poisoned, so
 * that a read or a write past what a call took is reported as it would be
 * past an allocation of that size */
static void mark_free(const double *scratch, const size_t count)
{
#ifdef XTRACT_ADDRESS_SANITIZER
    ASAN_POISON_MEMORY_REGION(scratch, count * sizeof(double));
#else
    (void)scratch;
    (void)count;
#endif
}

static void mark_taken(const double *scratch, const size_t count)
{
#ifdef XTRACT_ADDRESS_SANITIZER
    ASAN_UNPOISON_MEMORY_REGION(scratch, count * sizeof(double));
#else
    (void)scratch;
    (void)count;
#endif
}

/* The smallest power of two at or above twice the length.
 * xtract_autocorrelation_fft() transforms twice the length of its input, and
 * the lags that xtract_mcleod_f0() scans need a power of two of at least one
 * and a half times its input, which for a length that is no power of two can
 * be all of this. A length of at most XTRACT_MAX_LENGTH keeps it in range. */
static ptrdiff_t transform_limit_for(const ptrdiff_t max_N)
{
    ptrdiff_t power = 2;

    if (max_N < 2)
        return 0;

    while (power < max_N)
        power *= 2;

    return 2 * power;
}

static int build_transform(xtract_context *ctx)
{
    const ptrdiff_t quarter = ctx->transform_limit / 4;
    ptrdiff_t root = 1;

    if (ctx->transform_limit == 0)
        return 1;

    while (root * root < ctx->transform_limit / 2)
        root *= 2;

    ctx->bit_reversal = (ptrdiff_t *)calloc((size_t)root + 2, sizeof(ptrdiff_t));
    ctx->cosines = (double *)calloc((size_t)ctx->transform_limit / 2, sizeof(double));
    if (ctx->bit_reversal == NULL || ctx->cosines == NULL)
        return 0;

    makewt(quarter, ctx->bit_reversal, ctx->cosines);
    makect(quarter, ctx->bit_reversal, ctx->cosines + quarter);

    return 1;
}

static void free_transform(xtract_context *ctx)
{
    free(ctx->bit_reversal);
    free(ctx->cosines);
}

void xtract_transform(xtract_context *ctx, const ptrdiff_t n, const int direction, double *values)
{
    assert(n <= ctx->transform_limit);
    rdft(n, direction, values, ctx->bit_reversal, ctx->cosines);
}

void xtract_cosine_transform(xtract_context *ctx, const ptrdiff_t n, double *values, double *work)
{
    assert(n <= ctx->transform_limit / 2);
    dfct(n, values, work, ctx->bit_reversal, ctx->cosines);
}

xtract_context *xtract_context_new(const ptrdiff_t max_N)
{
    xtract_context *ctx;

    if (max_N < 0 || max_N > XTRACT_MAX_LENGTH)
        return NULL;

    ctx = (xtract_context *)calloc(1, sizeof(xtract_context));
    if (ctx == NULL)
        return NULL;

    ctx->max_N = max_N;
    ctx->capacity = SCRATCH_DOUBLES_PER_ELEMENT * (size_t)max_N;
    ctx->transform_limit = transform_limit_for(max_N);
    ctx->scratch = (double *)calloc(ctx->capacity > 0 ? ctx->capacity : 1, sizeof(double));
    if (ctx->scratch == NULL || !build_transform(ctx))
    {
        xtract_context_delete(ctx);
        return NULL;
    }
    mark_free(ctx->scratch, ctx->capacity);

    return ctx;
}

void xtract_context_delete(xtract_context *ctx)
{
    if (ctx == NULL)
        return;

    if (ctx->scratch != NULL)
        mark_taken(ctx->scratch, ctx->capacity);
    free(ctx->scratch);
    free_transform(ctx);
    free(ctx);
}

ptrdiff_t xtract_transform_limit(const xtract_context *ctx)
{
    return ctx == NULL ? 0 : ctx->transform_limit;
}

ptrdiff_t xtract_transform_length(const xtract_context *ctx, const ptrdiff_t n, const ptrdiff_t least)
{
    ptrdiff_t length = least;

    while (length < n)
        length *= 2;

    return length <= xtract_transform_limit(ctx) ? length : 0;
}

/* Scratch is handed out as untyped storage: a call may keep doubles in it and
 * a later call ints */
static void *take(xtract_context *ctx, const ptrdiff_t N, const size_t doubles)
{
    double *scratch;

    if (ctx == NULL || N > ctx->max_N || doubles > ctx->capacity - ctx->held)
        return NULL;

    scratch = ctx->scratch + ctx->held;
    ctx->held += doubles;
    mark_taken(scratch, doubles);

    return scratch;
}

static void give_back(xtract_context *ctx, const void *scratch, const size_t doubles)
{
    assert(doubles <= ctx->held && scratch == (const void *)(ctx->scratch + (ctx->held - doubles)));
    ctx->held -= doubles;
    mark_free(ctx->scratch + ctx->held, doubles);
}

double *xtract_scratch_take(xtract_context *ctx, const ptrdiff_t N, const size_t count)
{
    return (double *)take(ctx, N, count);
}

void xtract_scratch_return(xtract_context *ctx, double *scratch, const size_t count)
{
    give_back(ctx, scratch, count);
}

static size_t doubles_holding(const size_t indices)
{
    return (indices * sizeof(ptrdiff_t) + sizeof(double) - 1) / sizeof(double);
}

ptrdiff_t *xtract_scratch_take_indices(xtract_context *ctx, const ptrdiff_t N, const size_t count)
{
    return (ptrdiff_t *)take(ctx, N, doubles_holding(count));
}

void xtract_scratch_return_indices(xtract_context *ctx, ptrdiff_t *scratch, const size_t count)
{
    give_back(ctx, scratch, doubles_holding(count));
}
