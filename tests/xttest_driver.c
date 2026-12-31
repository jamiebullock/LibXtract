/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <limits.h>
#include <math.h>
#include <stdlib.h>
#include <string.h>

#include "xtract/libxtract.h"

#include "xttest_approx.h"
#include "xttest_driver.h"
#include "xttest_util.h"

enum
{
    DRIVER_SEARCH = 4096,
    DRIVER_SHARED_OBJECTS = 64
};

#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif

static const double DRIVER_SAMPLE_RATE = 44100.0;

static int call_feature(int feature, xtract_context *ctx, const double *data, ptrdiff_t N, const void *argv, double *result) XTTEST_REALTIME;
static int call_feature(int feature, xtract_context *ctx, const double *data, ptrdiff_t N, const void *argv, double *result)
{
    return xtract[feature](ctx, data, N, argv, result);
}

/* An object that no call changes is built once for each set of parameters
 * and shared by every call that needs it, because a constant-Q kernel long
 * enough for the lowest default band costs more than all the features the
 * driver calls */
typedef struct shared_object_
{
    const xtract_builder_descriptor_t *builder;
    double parameters[XTTEST_DRIVER_PARAMETERS];
    void *object;
} shared_object;

static shared_object shared_objects[DRIVER_SHARED_OBJECTS];
static int shared_object_count = 0;

static void release_shared_objects(void)
{
    int i;

    for (i = 0; i < shared_object_count; i++)
        shared_objects[i].builder->release(shared_objects[i].object);
    shared_object_count = 0;
}

static void *build_object(const xtract_builder_descriptor_t *builder, const double *parameters)
{
    const size_t size = (size_t)builder->argc * sizeof(double);
    void *object;
    int i;

    if (builder->is_per_stream)
        return builder->build(parameters);
    for (i = 0; i < shared_object_count; i++)
    {
        if (shared_objects[i].builder == builder && memcmp(shared_objects[i].parameters, parameters, size) == 0)
            return shared_objects[i].object;
    }
    object = builder->build(parameters);
    if (object == NULL || shared_object_count == DRIVER_SHARED_OBJECTS)
        return object;
    if (shared_object_count == 0)
        atexit(release_shared_objects);
    shared_objects[shared_object_count].builder = builder;
    memcpy(shared_objects[shared_object_count].parameters, parameters, size);
    shared_objects[shared_object_count].object = object;
    shared_object_count++;

    return object;
}

/* Whether the call owns its object, which it does unless the object is shared */
static int owns_object(const xttest_call *call)
{
    int i;

    for (i = 0; i < shared_object_count; i++)
    {
        if (shared_objects[i].object == call->object)
            return 0;
    }

    return 1;
}

static int is_usable(int rv)
{
    return rv != XTRACT_ARGUMENT_ERROR && rv != XTRACT_BAD_STATE;
}

/* What came of making a call from a series: the call, or nothing. A longer
 * series can give the call only where a builder built no object from the
 * shorter one */
typedef enum driver_outcome_
{
    DRIVER_NOTHING,
    DRIVER_NO_OBJECT,
    DRIVER_MADE
} driver_outcome;

static driver_outcome prepare(xttest_call *call, int feature, int builder, const xttest_source *source,
                              const xttest_data *given_data, const xtract_provider_t *as);

/* argv is an array of doubles or an array of ptrdiff_t */
static void set_value(const xtract_argument_descriptor_t *argument, double *doubles, ptrdiff_t *ints, int i, double value)
{
    if (argument->type == XTRACT_INT)
        ints[i] = (ptrdiff_t)value;
    else
        doubles[i] = value;
}

/* What a caller has: three harmonics of 880 Hz from part of the way into a
 * period, so that the first element is not 0, its n elements rotated by
 * rotation. It is a series, two series, the rows of a grid or the channels
 * of a recording according to the feature that takes it */
static int caller_data(xttest_data *data, int n, double scale, int rotation)
{
    int i;

    data->values = (double *)malloc((size_t)(n + XTTEST_DRIVER_SLACK) * sizeof(double));
    if (data->values == NULL)
        return 0;
    for (i = 0; i < n + XTTEST_DRIVER_SLACK; i++)
    {
        const int at = i < n ? (i + rotation) % n : i;
        const double phase = 0.5 + 2.0 * M_PI * 880.0 * at / DRIVER_SAMPLE_RATE;

        data->values[i] = scale * (0.6 * sin(phase) + 0.3 * sin(2.0 * phase) + 0.1 * sin(3.0 * phase));
    }
    data->n = n;
    data->sample_rate = DRIVER_SAMPLE_RATE;
    data->transform_size = n;
    data->width = 8;
    data->series = 2;
    data->levels = 0;

    return 1;
}

/* Moves the elements of a series of the caller's into the range the feature
 * states for its data, each by its magnitude */
static void keep_in_range(const xtract_function_descriptor_t *d, xttest_data *data)
{
    const int has_min = d->data.min != XTRACT_UNBOUNDED_MIN, has_max = d->data.max != XTRACT_UNBOUNDED_MAX;
    int i;

    for (i = 0; i < data->n + XTTEST_DRIVER_SLACK; i++)
    {
        const double magnitude = fabs(data->values[i]);

        if (has_min && has_max)
            data->values[i] = d->data.min + (d->data.max - d->data.min) * magnitude / (1.0 + magnitude);
        else if (has_min)
            data->values[i] = d->data.min + magnitude;
        else if (has_max)
            data->values[i] = d->data.max - magnitude;
    }
}

static double property_of(const xttest_data *data, xtract_property_t property)
{
    switch (property)
    {
    case XTRACT_PROPERTY_LENGTH:
        return data->n;
    case XTRACT_PROPERTY_SAMPLE_RATE:
        return data->sample_rate;
    case XTRACT_PROPERTY_TRANSFORM_SIZE:
        return data->transform_size;
    case XTRACT_PROPERTY_BIN_SPACING:
        return data->sample_rate / data->transform_size;
    case XTRACT_PROPERTY_WIDTH:
        return data->width;
    case XTRACT_PROPERTY_SERIES:
        return data->series;
    case XTRACT_PROPERTY_LEVELS:
        return data->levels;
    case XTRACT_PROPERTY_NONE:
        break;
    }
    return 0.0;
}

/* The quantity a provider gives: a part of the result of its feature, with
 * the properties of the data the feature was given unless a setting of the
 * feature is one of them */
static driver_outcome provide(const xtract_provider_t *provider, const xttest_source *source, xttest_data *out)
{
    const xtract_function_descriptor_t *d = xtract_descriptor(provider->feature);
    xttest_call call;
    const driver_outcome made = prepare(&call, provider->feature, 0, source, NULL, provider);
    int i, first = 0, count;

    if (made != DRIVER_MADE)
        return made;
    if (!is_usable(xttest_call_run(&call, source->ctx)))
    {
        xttest_call_free(&call);
        return DRIVER_NOTHING;
    }
    count = call.result_length;
    if (provider->part == XTRACT_PART_FIRST_HALF)
        count = call.result_length / 2;
    else if (provider->part == XTRACT_PART_FROM_ONE_BEFORE_THE_SECOND_HALF)
    {
        first = call.result_length / 2 - 1;
        count = call.result_length / 2 + 1;
    }
    else if (provider->part == XTRACT_PART_FIRST_HALF_FROM_ONE)
    {
        first = 1;
        count = call.result_length / 2 - 1;
    }
    if (first < 0 || count < 1)
    {
        xttest_call_free(&call);
        return DRIVER_NOTHING;
    }

    *out = call.data;
    out->values = (double *)malloc((size_t)(2 * count + XTTEST_DRIVER_SLACK) * sizeof(double));
    if (out->values == NULL)
    {
        xttest_call_free(&call);
        return DRIVER_NOTHING;
    }
    memcpy(out->values, call.result + first, (size_t)count * sizeof(double));
    for (i = count; i < 2 * count + XTTEST_DRIVER_SLACK; i++)
        out->values[i] = 0.0;
    out->n = count;
    for (i = 0; i < d->argc; i++)
    {
        if (d->argv[i].result_property == XTRACT_PROPERTY_LEVELS)
            out->levels = d->argv[i].type == XTRACT_INT ? (int)call.ints[i] : (int)call.doubles[i];
    }
    xttest_call_free(&call);

    return DRIVER_MADE;
}

/* The value of one argument, or of one parameter of a builder. of is the
 * data that the result the feature is being called for is to be of, or
 * NULL when the caller chose the data: a result argument of the caller's
 * choice of data is then a result of that data too */
static driver_outcome value_of(const xtract_argument_descriptor_t *argument, const xttest_data *data,
                               const xttest_data *of, const xttest_source *source, double *value)
{
    const xttest_data *subject = NULL;

    xttest_call call;
    xttest_data whole;
    double result = 0.0;
    driver_outcome made;

    switch (argument->kind)
    {
    case XTRACT_ARGUMENT_SETTING:
        *value = argument->default_value;
        return DRIVER_MADE;
    case XTRACT_ARGUMENT_PROPERTY:
        *value = property_of(data, argument->data_property);
        return DRIVER_MADE;
    case XTRACT_ARGUMENT_RESULT:
        if (argument->subject == XTRACT_SUBJECT_INPUT)
            subject = data;
        else if (argument->subject == XTRACT_SUBJECT_ANY)
            subject = of;
        if (subject != NULL)
        {
            made = prepare(&call, argument->accepts->providers[0].feature, 0, source, subject, NULL);
            if (made != DRIVER_MADE)
                return made;
            call.result[0] = 0.0;
            if (!is_usable(xttest_call_run(&call, source->ctx)))
                made = DRIVER_NOTHING;
            result = call.result[0];
            xttest_call_free(&call);
        }
        else
        {
            made = provide(&argument->accepts->providers[0], source, &whole);
            if (made == DRIVER_MADE)
            {
                result = whole.values[0];
                free(whole.values);
            }
        }
        *value = result;
        return made;
    default:
        return DRIVER_NOTHING;
    }
}

/* The data of a feature whose data only a caller has: the shortest series
 * of at least base elements that the feature accepts with its settings at
 * their defaults */
static int data_from_the_caller(const xtract_function_descriptor_t *d, const xttest_source *source, xttest_data *data)
{
    double doubles[XTRACT_MAXARGS];
    ptrdiff_t ints[XTRACT_MAXARGS];
    const void *argv = NULL;
    int n, i;

    if (d->data.format == XTRACT_NO_DATA)
    {
        if (!caller_data(data, 0, source->scale, 0))
            return 0;
        return 1;
    }
    for (n = source->base; n < source->base + DRIVER_SEARCH; n++)
    {
        xttest_data probe;

        memset(&probe, 0, sizeof(probe));
        probe.n = n;
        probe.sample_rate = DRIVER_SAMPLE_RATE;
        probe.transform_size = n;
        probe.width = 8;
        probe.series = 2;
        if (d->argc > 0 && d->argv[0].kind != XTRACT_ARGUMENT_OBJECT)
        {
            for (i = 0; i < d->argc; i++)
            {
                double value = 0.0;

                if (d->argv[i].kind == XTRACT_ARGUMENT_SETTING)
                    value = d->argv[i].default_value;
                else if (d->argv[i].kind == XTRACT_ARGUMENT_PROPERTY)
                    value = property_of(&probe, d->argv[i].data_property);
                set_value(&d->argv[i], doubles, ints, i, value);
            }
            argv = d->argv[0].type == XTRACT_INT ? (const void *)ints : (const void *)doubles;
        }
        /* An object is built for the data, after it, and the length of the
         * result is checked against the rule then */
        if ((d->argc > 0 && d->argv[0].kind == XTRACT_ARGUMENT_OBJECT) || xtract_length_is_accepted(d->id, n, argv))
        {
            if (!caller_data(data, n, source->scale, source->rotation))
                return 0;
            keep_in_range(d, data);
            return 1;
        }
    }

    return 0;
}

/* The data of a feature: what its first quantity gives, twice over for a
 * feature that takes two successive frames, or a series of the caller's.
 * given, when it is not NULL, is the quantity to use in place of the first */
static driver_outcome data_for(const xtract_function_descriptor_t *d, const xttest_source *source,
                               const xtract_quantity_t *given, xttest_data *data)
{
    const xtract_quantity_t *quantity = given;
    driver_outcome made;
    int i;

    if (quantity == NULL && d->data.accept_count > 0)
        quantity = d->data.accepts[0];
    if (quantity == NULL)
        return data_from_the_caller(d, source, data) ? DRIVER_MADE : DRIVER_NOTHING;
    made = provide(&quantity->providers[0], source, data);
    if (made != DRIVER_MADE)
        return made;
    if (d->data.frames == 2)
    {
        /* The frame before is the same frame at half the level */
        for (i = 0; i < data->n; i++)
            data->values[data->n + i] = 0.5 * data->values[i];
        data->n *= 2;
    }

    return DRIVER_MADE;
}

static driver_outcome prepare(xttest_call *call, int feature, int builder, const xttest_source *source,
                              const xttest_data *given_data, const xtract_provider_t *as)
{
    const xtract_function_descriptor_t *d = xtract_descriptor(feature);
    driver_outcome made = DRIVER_MADE;
    double value;
    int i;

    memset(call, 0, sizeof(*call));
    call->feature = feature;
    if (given_data != NULL)
    {
        call->data = *given_data;
        call->data.values = (double *)malloc((size_t)(given_data->n + XTTEST_DRIVER_SLACK) * sizeof(double));
        if (call->data.values == NULL)
            return DRIVER_NOTHING;
        memcpy(call->data.values, given_data->values, (size_t)given_data->n * sizeof(double));
        for (i = 0; i < XTTEST_DRIVER_SLACK; i++)
            call->data.values[given_data->n + i] = 0.0;
    }
    else
    {
        made = data_for(d, source, as != NULL ? as->given : NULL, &call->data);
        if (made != DRIVER_MADE)
            return made;
    }

    if (d->argc > 0 && d->argv[0].kind == XTRACT_ARGUMENT_OBJECT)
    {
        if (builder < 0 || builder >= d->argv[0].builder_count)
            made = DRIVER_NOTHING;
        else
            call->builder = d->argv[0].builders[builder];
        if (made == DRIVER_MADE && call->builder->argc > XTTEST_DRIVER_PARAMETERS)
            made = DRIVER_NOTHING;
        for (i = 0; made == DRIVER_MADE && i < call->builder->argc; i++)
            made = value_of(&call->builder->argv[i], &call->data, given_data, source, &call->parameters[i]);
        if (made == DRIVER_MADE)
        {
            call->object = build_object(call->builder, call->parameters);
            if (call->object == NULL)
                made = DRIVER_NO_OBJECT;
        }
        call->argv = call->object;
    }
    else if (d->argc > 0)
    {
        for (i = 0; made == DRIVER_MADE && i < d->argc; i++)
        {
            made = value_of(&d->argv[i], &call->data, given_data, source, &value);
            set_value(&d->argv[i], call->doubles, call->ints, i, value);
        }
        call->argv = d->argv[0].type == XTRACT_INT ? (const void *)call->ints : (const void *)call->doubles;
    }

    if (made == DRIVER_MADE)
    {
        const ptrdiff_t result_length = xtract_result_length(feature, call->data.n, call->argv);

        if (result_length < 1 || result_length > INT_MAX)
            made = DRIVER_NOTHING;
        call->result_length = (int)result_length;
    }
    if (made == DRIVER_MADE)
    {
        call->result = (double *)calloc((size_t)(call->result_length + XTTEST_DRIVER_SLACK), sizeof(double));
        if (call->result == NULL)
            made = DRIVER_NOTHING;
    }
    if (made != DRIVER_MADE)
        xttest_call_free(call);

    return made;
}

int xttest_builder_count(int feature)
{
    const xtract_function_descriptor_t *d = xtract_descriptor(feature);

    return d->argc > 0 && d->argv[0].kind == XTRACT_ARGUMENT_OBJECT ? d->argv[0].builder_count : 1;
}

void xttest_next_call(int *feature, int *builder)
{
    if (++*builder < xttest_builder_count(*feature))
        return;
    *builder = 0;
    ++*feature;
}

int xttest_call_prepare(xttest_call *call, int feature, int builder, const xttest_source *source)
{
    return prepare(call, feature, builder, source, NULL, NULL) == DRIVER_MADE;
}

int xttest_call_prepare_given(xttest_call *call, int feature, int builder, const xttest_source *source, const xttest_data *data)
{
    return prepare(call, feature, builder, source, data, NULL) == DRIVER_MADE;
}

int xttest_call_reach(xttest_call *call, int feature, int builder, xtract_context *ctx, double scale)
{
    driver_outcome made = DRIVER_NO_OBJECT;
    xttest_source source;

    source.ctx = ctx;
    source.scale = scale;
    source.rotation = 0;
    /* A constant-Q kernel needs a transform long enough for its lowest
     * band, and its builder builds nothing for a shorter one */
    for (source.base = XTTEST_DRIVER_SHORTEST; made == DRIVER_NO_OBJECT && source.base <= XTTEST_DRIVER_LIMIT; source.base *= 2)
        made = prepare(call, feature, builder, &source, NULL, NULL);

    return made == DRIVER_MADE;
}

int xttest_call_run(const xttest_call *call, xtract_context *ctx)
{
    return call_feature(call->feature, ctx, call->data.n > 0 ? call->data.values : NULL, call->data.n, call->argv,
                        call->result);
}

int xttest_has_frequencies(xtract_vector_t format)
{
    return format == XTRACT_SPECTRAL || format == XTRACT_SPECTRAL_PEAKS || format == XTRACT_SPECTRAL_HARMONICS;
}

void xttest_call_free(xttest_call *call)
{
    if (call->builder != NULL && call->object != NULL && owns_object(call))
        call->builder->release(call->object);
    free(call->data.values);
    free(call->result);
    memset(call, 0, sizeof(*call));
}

UTEST(driver, every_feature_runs_with_nothing_but_its_descriptor_to_go_on)
{
    static const double untouched[2] = {1234567.25, -7654321.75};
    xtract_context *ctx = xtract_context_new(XTTEST_DRIVER_LIMIT);
    int feature, builder, i, pass;

    ASSERT_TRUE(ctx != NULL);
    for (feature = 0, builder = 0; feature < XTRACT_FEATURES; xttest_next_call(&feature, &builder))
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(feature);
        xttest_call call[2];
        int written = 0;

        /* Two calls, each with a state of its own where the feature keeps
         * one, into arrays that start with different values: an element
         * the feature writes loses at least one of them */
        for (pass = 0; pass < 2; pass++)
        {
            ASSERT_TRUE_MSG(xttest_call_reach(&call[pass], feature, builder, ctx, 1.0), d->name);
            for (i = 0; i < call[pass].result_length + XTTEST_DRIVER_SLACK; i++)
                call[pass].result[i] = untouched[pass];
            ASSERT_EQ_MSG(xttest_call_run(&call[pass], ctx), XTRACT_SUCCESS, d->name);
        }
        ASSERT_EQ_MSG(call[0].result_length, call[1].result_length, d->name);
        for (i = 0; i < call[0].result_length; i++)
            written += call[0].result[i] != untouched[0] || call[1].result[i] != untouched[1];
        ASSERT_EQ_MSG(written, call[0].result_length, d->name);
        for (i = call[0].result_length; i < call[0].result_length + XTTEST_DRIVER_SLACK; i++)
        {
            ASSERT_EQ_MSG(call[0].result[i], untouched[0], d->name);
            ASSERT_EQ_MSG(call[1].result[i], untouched[1], d->name);
        }
        xttest_call_free(&call[0]);
        xttest_call_free(&call[1]);
    }
    xtract_context_delete(ctx);
}

/* Runs the call with one element of its data replaced, the result filled
 * with a value no feature writes, and says whether the call was refused as an
 * argument error that left a scalar result at 0 and a vector result as it
 * was */
static int driver_element_is_refused(xttest_call *call, xtract_context *ctx, int is_scalar, int index, double element)
{
    const double untouched = -12345.5, inside = call->data.values[index];
    int n, rv, is_left = 1;

    for (n = 0; n < call->result_length + XTTEST_DRIVER_SLACK; n++)
        call->result[n] = untouched;
    call->data.values[index] = element;
    rv = xttest_call_run(call, ctx);
    call->data.values[index] = inside;

    if (is_scalar)
        is_left = call->result[0] == 0.0;
    for (n = is_scalar ? 1 : 0; n < call->result_length + XTTEST_DRIVER_SLACK; n++)
        is_left = is_left && call->result[n] == untouched;
    return rv == XTRACT_ARGUMENT_ERROR && is_left;
}

UTEST(driver, an_element_outside_the_range_a_feature_states_for_its_data_or_a_nan_is_an_argument_error)
{
    xtract_context *ctx = xtract_context_new(XTTEST_DRIVER_LIMIT);
    int feature, builder, stated = 0;

    ASSERT_TRUE(ctx != NULL);
    for (feature = 0, builder = 0; feature < XTRACT_FEATURES; xttest_next_call(&feature, &builder))
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(feature);
        const int has_min = d->data.min != XTRACT_UNBOUNDED_MIN, has_max = d->data.max != XTRACT_UNBOUNDED_MAX;
        xttest_call call;
        double inside;
        int at_the_end;

        if (d->data.format == XTRACT_NO_DATA)
        {
            ASSERT_FALSE_MSG(has_min || has_max, d->name);
            continue;
        }
        ASSERT_LE_MSG(d->data.min, d->data.max, d->name);
        if (!has_min && !has_max)
            continue;

        stated++;
        ASSERT_TRUE_MSG(xttest_call_reach(&call, feature, builder, ctx, 1.0), d->name);
        ASSERT_EQ_MSG(xttest_call_run(&call, ctx), XTRACT_SUCCESS, d->name);
        inside = call.data.values[1];
        ASSERT_TRUE_MSG(driver_element_is_refused(&call, ctx, d->is_scalar, 1, NAN), d->name);
        if (has_min)
        {
            ASSERT_TRUE_MSG(driver_element_is_refused(&call, ctx, d->is_scalar, 1, nextafter(d->data.min, -INFINITY)), d->name);
            call.data.values[1] = d->data.min;
            at_the_end = xttest_call_run(&call, ctx);
            ASSERT_TRUE_MSG(at_the_end == XTRACT_SUCCESS || at_the_end == XTRACT_NO_RESULT, d->name);
        }
        if (has_max)
        {
            ASSERT_TRUE_MSG(driver_element_is_refused(&call, ctx, d->is_scalar, 1, nextafter(d->data.max, INFINITY)), d->name);
            call.data.values[1] = d->data.max;
            at_the_end = xttest_call_run(&call, ctx);
            ASSERT_TRUE_MSG(at_the_end == XTRACT_SUCCESS || at_the_end == XTRACT_NO_RESULT, d->name);
        }
        call.data.values[1] = inside;
        xttest_call_free(&call);
    }
    ASSERT_GE(stated, 28);
    xtract_context_delete(ctx);
}

/* The index of the first element of the call's data that holds something
 * and whose frequency differs from that of the next element that does, which
 * is *next, or -1 when there are no two such elements */
static int driver_first_of_two_frequencies(const xttest_call *call, int *next)
{
    const int half = call->data.n / 2;
    const double *frequencies = call->data.values + half;
    int i, previous = -1;

    for (i = 0; i < half; i++)
    {
        if (frequencies[i] < 0.0)
            continue;
        if (previous >= 0 && frequencies[i] != frequencies[previous])
        {
            *next = i;
            return previous;
        }
        previous = i;
    }
    return -1;
}

UTEST(driver, frequencies_out_of_the_order_a_feature_requires_are_an_argument_error)
{
    xtract_context *ctx = xtract_context_new(XTTEST_DRIVER_LIMIT);
    int feature, builder, ordered = 0, unordered = 0;

    ASSERT_TRUE(ctx != NULL);
    for (feature = 0, builder = 0; feature < XTRACT_FEATURES; xttest_next_call(&feature, &builder))
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(feature);
        xttest_call call;
        double *frequencies;
        double lower;
        int half, i, first, rv, next = 0;

        ASSERT_EQ_MSG(d->data.frequencies != XTRACT_NO_FREQUENCIES, xttest_has_frequencies(d->data.format), d->name);
        if (d->data.frequencies == XTRACT_NO_FREQUENCIES)
            continue;

        ASSERT_EQ_MSG(d->data.frames, 1, d->name);
        ASSERT_TRUE_MSG(xttest_call_reach(&call, feature, builder, ctx, 1.0), d->name);
        ASSERT_EQ_MSG(xttest_call_run(&call, ctx), XTRACT_SUCCESS, d->name);
        half = call.data.n / 2;
        frequencies = call.data.values + half;
        ASSERT_GE_MSG(half, 3, d->name);

        switch (d->data.frequencies)
        {
        case XTRACT_FREQUENCIES_IN_ANY_ORDER:
            for (i = 0; i < half / 2; i++)
            {
                const double coefficient = call.data.values[i], frequency = frequencies[i];

                call.data.values[i] = call.data.values[half - 1 - i];
                frequencies[i] = frequencies[half - 1 - i];
                call.data.values[half - 1 - i] = coefficient;
                frequencies[half - 1 - i] = frequency;
            }
            rv = xttest_call_run(&call, ctx);
            ASSERT_TRUE_MSG(rv == XTRACT_SUCCESS || rv == XTRACT_NO_RESULT, d->name);
            unordered++;
            break;
        case XTRACT_FREQUENCIES_NOT_DESCENDING:
            first = driver_first_of_two_frequencies(&call, &next);
            ASSERT_GE_MSG(first, 0, d->name);
            ASSERT_TRUE_MSG(driver_element_is_refused(&call, ctx, d->is_scalar, half + first, nextafter(frequencies[next], INFINITY)), d->name);
            ASSERT_TRUE_MSG(driver_element_is_refused(&call, ctx, d->is_scalar, half + first, NAN), d->name);
            lower = frequencies[first];
            frequencies[first] = frequencies[next];
            rv = xttest_call_run(&call, ctx);
            frequencies[first] = lower;
            ASSERT_TRUE_MSG(rv == XTRACT_SUCCESS || rv == XTRACT_NO_RESULT, d->name);
            ordered++;
            break;
        case XTRACT_FREQUENCIES_ASCENDING:
            ASSERT_TRUE_MSG(driver_element_is_refused(&call, ctx, d->is_scalar, half + 1, frequencies[0]), d->name);
            ASSERT_TRUE_MSG(driver_element_is_refused(&call, ctx, d->is_scalar, half + 1, NAN), d->name);
            ASSERT_TRUE_MSG(driver_element_is_refused(&call, ctx, d->is_scalar, half, nextafter(0.0, -INFINITY)), d->name);
            ASSERT_TRUE_MSG(driver_element_is_refused(&call, ctx, d->is_scalar, call.data.n - 1, INFINITY), d->name);
            ordered++;
            break;
        case XTRACT_FREQUENCIES_EQUAL_STEPS:
            ASSERT_TRUE_MSG(driver_element_is_refused(&call, ctx, d->is_scalar, half, nextafter(0.0, INFINITY)), d->name);
            ASSERT_TRUE_MSG(driver_element_is_refused(&call, ctx, d->is_scalar, half + 2, frequencies[2] * (1.0 + 1.0e-6)), d->name);
            ASSERT_TRUE_MSG(driver_element_is_refused(&call, ctx, d->is_scalar, half + 2, NAN), d->name);
            ordered++;
            break;
        case XTRACT_NO_FREQUENCIES:
            break;
        }
        xttest_call_free(&call);
    }
    ASSERT_GE(ordered, 4);
    ASSERT_GE(unordered, 1);
    xtract_context_delete(ctx);
}
