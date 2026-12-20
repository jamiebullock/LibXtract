/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <stddef.h>

#include "xtract/libxtract.h"

#include "utest.h"
#include "xttest_driver.h"

/* The test binary is linked with the allocator wrapped, so that every
 * allocation the library makes passes through these */
void *__real_malloc(size_t size);
void *__real_calloc(size_t count, size_t size);
void *__real_realloc(void *pointer, size_t size);
void __real_free(void *pointer);
void *__wrap_malloc(size_t size);
void *__wrap_calloc(size_t count, size_t size);
void *__wrap_realloc(void *pointer, size_t size);
void __wrap_free(void *pointer);

/* While armed, the allocation numbered failing, counted from 1, fails, and
 * live counts the blocks allocated and not yet freed. While empty_fails is
 * set, an allocation of 0 bytes fails, as a C library may make it */
static int armed;
static long allocations;
static long failing;
static long live;
static int empty_fails;

static int fails_now(const int empty)
{
    return (empty_fails && empty) || (armed && ++allocations == failing);
}

void *__wrap_malloc(size_t size)
{
    void *block;

    if (fails_now(size == 0))
        return NULL;
    block = __real_malloc(size);
    live += armed && block != NULL;
    return block;
}

void *__wrap_calloc(size_t count, size_t size)
{
    void *block;

    if (fails_now(count == 0 || size == 0))
        return NULL;
    block = __real_calloc(count, size);
    live += armed && block != NULL;
    return block;
}

void *__wrap_realloc(void *pointer, size_t size)
{
    void *block;

    if (fails_now(size == 0))
        return NULL;
    block = __real_realloc(pointer, size);
    live += armed && block != NULL && pointer == NULL;
    return block;
}

void __wrap_free(void *pointer)
{
    live -= armed && pointer != NULL;
    __real_free(pointer);
}

static void arm(const long allocation)
{
    allocations = 0;
    failing = allocation;
    live = 0;
    armed = 1;
}

/* Each setting of the builder at its least value, or at 2 for a whole number
 * whose least value is 1, where the builder still builds from it. A builder
 * that grows its storage once for each item of a count grows it from nothing
 * at the first item and from a block it owns at the second, and the
 * constant-Q kernel at the settings of the driver takes seconds to build once
 * for each of its allocations */
static void take_small_settings(const xtract_builder_descriptor_t *builder, double *parameters)
{
    void *object;
    double kept;
    int i;

    for (i = 0; i < builder->argc; i++)
    {
        if (builder->argv[i].kind != XTRACT_ARGUMENT_SETTING || builder->argv[i].min == XTRACT_UNBOUNDED_MIN)
            continue;
        kept = parameters[i];
        parameters[i] = builder->argv[i].is_whole && builder->argv[i].min == 1.0 ? 2.0 : builder->argv[i].min;
        object = builder->build(parameters);
        if (object == NULL)
            parameters[i] = kept;
        builder->release(object);
    }
}

UTEST(allocation, a_builder_that_cannot_make_any_one_of_its_allocations_builds_nothing_and_frees_the_rest)
{
    xtract_context *ctx = xtract_context_new(XTTEST_DRIVER_LIMIT);
    xttest_call call;
    void *object;
    long k;
    int f, b, made = 0, built = 0;

    ASSERT_TRUE(ctx != NULL);
    for (f = 0, b = 0; f < XTRACT_FEATURES; xttest_next_call(&f, &b))
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);

        if (d->argc == 0 || d->argv[0].kind != XTRACT_ARGUMENT_OBJECT)
            continue;
        ASSERT_TRUE_MSG(xttest_call_reach(&call, f, b, ctx, 1.0), d->name);
        take_small_settings(call.builder, call.parameters);
        for (k = 1;; k++)
        {
            arm(k);
            object = call.builder->build(call.parameters);
            made = object != NULL;
            call.builder->release(object);
            armed = 0;
            ASSERT_EQ_MSG(live, 0L, call.builder->name);
            if (allocations < k)
                break;
            ASSERT_FALSE_MSG(made, call.builder->name);
        }
        ASSERT_TRUE_MSG(made, call.builder->name);
        built++;
        xttest_call_free(&call);
    }
    ASSERT_GE(built, 1);
    xtract_context_delete(ctx);
}

UTEST(allocation, a_context_or_filterbank_that_cannot_make_any_one_of_its_allocations_is_not_made)
{
    const double gains[4] = {1.0, 1.0, 1.0, 1.0};
    xtract_context *ctx;
    xtract_filterbank *filterbank;
    long k;
    int made = 0;

    for (k = 1;; k++)
    {
        arm(k);
        ctx = xtract_context_new(16);
        made = ctx != NULL;
        xtract_context_delete(ctx);
        armed = 0;
        ASSERT_EQ(live, 0L);
        if (allocations < k)
            break;
        ASSERT_FALSE(made);
    }
    ASSERT_TRUE(made);

    for (k = 1;; k++)
    {
        arm(k);
        filterbank = xtract_init_filterbank(4, 2, gains);
        made = filterbank != NULL;
        xtract_free_filterbank(filterbank);
        armed = 0;
        ASSERT_EQ(live, 0L);
        if (allocations < k)
            break;
        ASSERT_FALSE(made);
    }
    ASSERT_TRUE(made);
}

UTEST(allocation, a_context_of_size_0_is_made_where_an_allocation_of_0_bytes_fails)
{
    xtract_context *ctx;

    empty_fails = 1;
    ctx = xtract_context_new(0);
    empty_fails = 0;
    ASSERT_TRUE(ctx != NULL);
    xtract_context_delete(ctx);
}
