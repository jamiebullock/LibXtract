/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "utest.h"

#include "xtract/libxtract.h"

#include "xttest_reference.h"

static int series_length(const xttest_reference_series *series)
{
    return series == NULL ? 0 : series->prefix_count + series->cycle_count * series->repeats;
}

/* The values of the series in a block of exactly their number, so that a
 * feature that reads past the end of its data reads past the end of the
 * block. NULL when there is no memory for it */
static double *series_values(const xttest_reference_series *series)
{
    double *values = (double *)malloc((size_t)series_length(series) * sizeof(double));
    int r;

    if (values == NULL)
        return NULL;
    if (series->prefix_count > 0)
        memcpy(values, series->prefix, (size_t)series->prefix_count * sizeof(double));
    for (r = 0; r < series->repeats; r++)
        memcpy(values + series->prefix_count + r * series->cycle_count, series->cycle, (size_t)series->cycle_count * sizeof(double));
    return values;
}

/* The data length of the record's call. A feature that reads one value a
 * call takes the length of its result there */
static int call_length(const xttest_reference_record *record)
{
    if (xtract_descriptor(record->feature)->data.format == XTRACT_SINGLE_VALUE)
        return record->expected_count;
    return series_length(record->series);
}

/* Calls the feature on the data, once for each value when it reads one
 * value a call, and gives the status of the last call or of the first that
 * did not succeed */
static int call_feature(const xttest_reference_record *record, xtract_context *ctx, const double *data, const void *argv, double *result)
{
    const int n = call_length(record);
    int status = XTRACT_SUCCESS;
    int i;

    if (xtract_descriptor(record->feature)->data.format != XTRACT_SINGLE_VALUE)
        return xtract[record->feature](ctx, data, n, argv, result);
    for (i = 0; i < series_length(record->series) && status == XTRACT_SUCCESS; i++)
        status = xtract[record->feature](ctx, data + i, n, argv, result);
    return status;
}

void xttest_reference_check(const xttest_reference_source *source, int *utest_result)
{
    xtract_context *ctx;
    double *result;
    int r, i, largest_n = 0, longest = 0;

    for (r = 0; r < source->record_count; r++)
    {
        if (series_length(source->records[r].series) > largest_n)
            largest_n = series_length(source->records[r].series);
        if (call_length(&source->records[r]) > largest_n)
            largest_n = call_length(&source->records[r]);
        if (source->records[r].expected_count > longest)
            longest = source->records[r].expected_count;
    }
    /* A feature may need a context for the length of its result where that
     * is above the length of its data */
    ctx = xtract_context_new(largest_n > longest ? largest_n : longest);
    result = (double *)malloc((size_t)longest * sizeof(double));
    EXPECT_TRUE(ctx != NULL);
    EXPECT_TRUE(result != NULL);

    for (r = 0; ctx != NULL && result != NULL && r < source->record_count; r++)
    {
        const xttest_reference_record *record = &source->records[r];
        const xtract_function_descriptor_t *descriptor = xtract_descriptor(record->feature);
        const xtract_builder_descriptor_t *builder = record->parameters != NULL ? descriptor->argv[0].builder : NULL;
        const int n = call_length(record);
        double *data = record->series != NULL ? series_values(record->series) : NULL;
        void *object = builder != NULL ? builder->build(record->parameters) : NULL;
        const void *argv = builder != NULL ? object : record->arguments;
        double largest = 0.0;
        char call[192], element[320];
        int length, status;

        snprintf(call, sizeof call, "%s, record %d: %s of %s", source->id, r, descriptor->name, record->series != NULL ? record->series->name : "its arguments");
        EXPECT_TRUE_MSG(record->series == NULL || data != NULL, call);
        EXPECT_TRUE_MSG(builder == NULL || object != NULL, call);
        length = builder == NULL || object != NULL ? xtract_result_length(record->feature, n, argv) : -1;
        EXPECT_EQ_MSG(length, record->expected_count, call);
        if ((record->series == NULL || data != NULL) && length == record->expected_count)
        {
            status = call_feature(record, ctx, data, argv, result);
            EXPECT_EQ_MSG(status, XTRACT_SUCCESS, call);
            if (status == XTRACT_SUCCESS)
            {
                for (i = 0; i < record->expected_count; i++)
                    largest = fmax(largest, fabs(record->expected[i]));
                for (i = 0; i < record->expected_count; i++)
                {
                    snprintf(element, sizeof element, "%s, element %d: %.17g against %.17g", call, i, result[i], record->expected[i]);
                    EXPECT_TRUE_MSG(fabs(result[i] - record->expected[i]) <= record->tolerance * largest, element);
                }
            }
        }
        if (builder != NULL)
            builder->release(object);
        free(data);
    }

    free(result);
    xtract_context_delete(ctx);
}

UTEST(reference, the_validation_level_of_every_feature_is_the_highest_its_reference_values_support)
{
    int f, s, r;

    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        int supported = 0;

        for (s = 0; s < xttest_reference_source_count; s++)
        {
            const xttest_reference_source *source = xttest_reference_sources[s];

            for (r = 0; r < source->record_count; r++)
            {
                if (source->records[r].feature == f && source->level > supported)
                    supported = source->level;
            }
        }
        EXPECT_EQ_MSG(xtract_descriptor(f)->validation_level, supported, xtract_descriptor(f)->name);
    }
}
