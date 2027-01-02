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

#include "xttest_driver.h"
#include "xttest_reference.h"

static int values_length(const xttest_reference_values *values)
{
    return values->prefix_count + values->cycle_count * values->repeats;
}

/* The values, each times `factor`, in a block of exactly their number, so
 * that a feature that reads past the end of its data reads past the end of
 * the block. NULL when there is no memory for it */
static double *values_times(const xttest_reference_values *values, const double factor)
{
    const int n = values_length(values);
    double *block = (double *)malloc((size_t)n * sizeof(double));
    int i;

    if (block == NULL)
        return NULL;
    for (i = 0; i < n; i++)
    {
        const int past_prefix = i - values->prefix_count;

        block[i] = factor * (past_prefix < 0 ? values->prefix[i] : values->cycle[past_prefix % values->cycle_count]);
    }
    return block;
}

static int series_length(const xttest_reference_series *series)
{
    return series == NULL ? 0 : values_length(&series->values);
}

static double *series_values(const xttest_reference_series *series)
{
    return values_times(&series->values, 1.0);
}

/* The record that lists the expected values of the record */
static const xttest_reference_record *expected_from(const xttest_reference_record *record)
{
    return record->base != NULL ? record->base : record;
}

static int expected_length(const xttest_reference_record *record)
{
    return values_length(&expected_from(record)->expected);
}

/* The expected values of the record in a block, or NULL when there is no
 * memory for it */
static double *expected_values(const xttest_reference_record *record)
{
    return values_times(&expected_from(record)->expected, record->base != NULL ? record->times : 1.0);
}

/* The data length of the record's call. A feature that reads one value a
 * call takes the length of its result there */
static int call_length(const xttest_reference_record *record)
{
    if (xtract_descriptor(record->feature)->data.format == XTRACT_SINGLE_VALUE)
        return expected_length(record);
    return series_length(record->series);
}

/* The builder of the record's object: the one of its argument's list that
 * the record names. NULL when the record gives no object, or names a
 * builder that the argument does not list */
static const xtract_builder_descriptor_t *builder_of(const xttest_reference_record *record)
{
    const xtract_function_descriptor_t *descriptor = xtract_descriptor(record->feature);
    int b;

    for (b = 0; record->builder != NULL && b < descriptor->argv[0].builder_count; b++)
    {
        if (strcmp(descriptor->argv[0].builders[b]->name, record->builder) == 0)
            return descriptor->argv[0].builders[b];
    }
    return NULL;
}

/* Whether the record is one of those of its feature for the builder at that
 * place in the list of its object: it names that builder, or gives no
 * object. Every record of a feature that takes no object is one for its
 * builder 0 */
static int is_built_by(const xttest_reference_record *record, const int builder)
{
    return record->builder == NULL || builder_of(record) == xtract_descriptor(record->feature)->argv[0].builders[builder];
}

/* For a message: the feature, and the builder at that place in the list of
 * its object where it takes one */
static void name_call(char *text, const size_t size, const int feature, const int builder)
{
    const xtract_function_descriptor_t *descriptor = xtract_descriptor(feature);

    if (descriptor->argc > 0 && descriptor->argv[0].kind == XTRACT_ARGUMENT_OBJECT)
        snprintf(text, size, "%s with an object from %s", descriptor->name, descriptor->argv[0].builders[builder]->name);
    else
        snprintf(text, size, "%s", descriptor->name);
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
        if (expected_length(&source->records[r]) > longest)
            longest = expected_length(&source->records[r]);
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
        const xtract_builder_descriptor_t *builder = builder_of(record);
        const int n = call_length(record);
        const int expected_count = expected_length(record);
        double *data = record->series != NULL ? series_values(record->series) : NULL;
        double *expected = expected_values(record);
        void *object = builder != NULL ? builder->build(record->parameters) : NULL;
        const void *argv = record->builder != NULL ? object : record->arguments;
        double largest = 0.0;
        char call[192], element[320];
        ptrdiff_t length;
        int status;

        snprintf(call, sizeof call, "%s, record %d: %s of %s", source->id, r, descriptor->name, record->series != NULL ? record->series->name : "its arguments");
        EXPECT_TRUE_MSG(record->series == NULL || data != NULL, call);
        EXPECT_TRUE_MSG(expected != NULL, call);
        EXPECT_TRUE_MSG(record->builder == NULL || object != NULL, call);
        length = record->builder == NULL || object != NULL ? xtract_result_length(record->feature, n, argv) : -1;
        EXPECT_EQ_MSG(length, expected_count, call);
        if ((record->series == NULL || data != NULL) && expected != NULL && length == expected_count)
        {
            status = call_feature(record, ctx, data, argv, result);
            EXPECT_EQ_MSG(status, XTRACT_SUCCESS, call);
            if (status == XTRACT_SUCCESS)
            {
                for (i = 0; i < expected_count; i++)
                    largest = fmax(largest, fabs(expected[i]));
                for (i = 0; i < expected_count; i++)
                {
                    snprintf(element, sizeof element, "%s, element %d: %.17g against %.17g", call, i, result[i], expected[i]);
                    EXPECT_TRUE_MSG(fabs(result[i] - expected[i]) <= record->tolerance * largest, element);
                }
            }
        }
        if (builder != NULL)
            builder->release(object);
        free(expected);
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

/* What the records of a certified feature must vary between them */
typedef struct xttest_coverage_
{
    /* The count of values of the record that varies nothing, and the least
     * count of a record that varies the count to a large one, or 0 where
     * the feature has no such record */
    int typical;
    int large;
    /* The sum of VARIES() of each variation that some record must state.
     * Every setting of the feature must be varied as well */
    unsigned required;
    /* The builder whose object leaves the feature no result at its least
     * count, so that no record through it states that count, or NULL */
    const char *no_least_count_from;
    /* Why the feature is exempt, or NULL */
    const char *exception;
} xttest_coverage;

#define VARIES(variation) (1u << XTTEST_VARIES_##variation)
/* The counts of a feature whose definition has no result at its least count */
#define COUNTS_ABOVE_THE_LEAST (VARIES(NOTHING) | VARIES(COUNT_SMALL) | VARIES(COUNT_LARGE))
#define COUNTS (COUNTS_ABOVE_THE_LEAST | VARIES(COUNT_LEAST))
#define COUNTS_TO_THE_TYPICAL (VARIES(NOTHING) | VARIES(COUNT_SMALL) | VARIES(COUNT_LEAST))
#define LEVELS (VARIES(LEVEL_UP) | VARIES(LEVEL_DOWN))

/* A feature that takes no data has an entry only when a record of it must
 * state a threshold. A feature whose standard deviation is 0 on constant
 * data has no result there, and a record with a deviation just above 0
 * states the threshold. An amplitude, an energy or an envelope has one sign,
 * and so have the values of a power mean, none of which is below 0. A level that a histogram or
 * a co-occurrence matrix counts is a whole number from zero, which has
 * one sign and no other level, and a co-occurrence matrix has no
 * value below 0. The level law of the modified Kullback-Leibler divergence
 * moves its offset with the data, so a record of it at another level would
 * have a setting off its default. The decay rate of constant data is 0,
 * and the rounding of the library's mean logarithm leaves a result near 0
 * that no tolerance in proportion to the expected value covers. The NSDF of
 * a series of one sign is above zero at every lag, so no run starts and the
 * three features that read it have no result: the record of each that
 * varies nothing has both signs. The threshold of the signal confidence and
 * of the McLeod fundamental frequency is the 1/100 that the highest key
 * maximum reaches, and the periodicity has a result at any height. The
 * coherence of two constant series has no result, and a sum of squared
 * magnitudes is just above 0 only at a series within a few units in the
 * last place of a constant one, where the bounds of a theorem of a record
 * do not separate it from 0. A constant autocorrelation has a prediction
 * error of 0 after one order and no result, and the coefficients of a
 * predictor have no level. No filter of a mel filterbank passes the one bin
 * of a transform of 2 points, so the log energies, the cepstrum and the
 * subband centroids through one have no result at the least count. A
 * spectrum of one coefficient and a constant spectrum have no peak, and the
 * peak spectrum has no result */
static const xttest_coverage coverage[XTRACT_FEATURES] = {
    [XTRACT_MEAN] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_VARIANCE] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_AVERAGE_DEVIATION] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_SKEWNESS] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(THRESHOLD)},
    [XTRACT_KURTOSIS] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(THRESHOLD)},
    [XTRACT_SPECTRAL_VARIANCE] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_SPECTRAL_SKEWNESS] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(THRESHOLD)},
    [XTRACT_SPECTRAL_KURTOSIS] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_SPECTRAL_CENTROID] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_IRREGULARITY_J] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_TRISTIMULUS_1] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_TRISTIMULUS_2] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_TRISTIMULUS_3] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_SMOOTHNESS] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_ZCR] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_ROLLOFF] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT)},
    [XTRACT_LOUDNESS] = {.typical = 26, .required = COUNTS_TO_THE_TYPICAL | VARIES(CONSTANT)},
    [XTRACT_FLATNESS] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_CREST] = {.required = VARIES(THRESHOLD)},
    [XTRACT_NOISINESS] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_RMS_AMPLITUDE] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_SPECTRAL_INHARMONICITY] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_ODD_EVEN_RATIO] = {.typical = 1024, .large = 4096, .required = COUNTS_ABOVE_THE_LEAST | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_SHARPNESS] = {.typical = 26, .required = COUNTS_TO_THE_TYPICAL | LEVELS | VARIES(CONSTANT)},
    [XTRACT_SPECTRAL_SLOPE] = {.typical = 1024, .large = 4096, .required = COUNTS_ABOVE_THE_LEAST | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_LOWEST_VALUE] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_HIGHEST_VALUE] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_SUM] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_NONZERO_COUNT] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_HPS] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_F0] = {.typical = 1024, .large = 4096, .required = COUNTS_ABOVE_THE_LEAST | LEVELS | VARIES(SIGN) | VARIES(THRESHOLD)},
    [XTRACT_FAILSAFE_F0] = {.typical = 256, .large = 1024, .required = COUNTS_ABOVE_THE_LEAST | LEVELS | VARIES(SIGN) | VARIES(THRESHOLD)},
    [XTRACT_MCLEOD_F0] = {.typical = 1024, .large = 4096, .required = COUNTS_ABOVE_THE_LEAST | LEVELS | VARIES(THRESHOLD)},
    [XTRACT_MIDICENT] = {.required = VARIES(THRESHOLD)},
    [XTRACT_LNORM] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_FLUX] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_ATTACK_TIME] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_DECAY_TIME] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_DIFFERENCE_VECTOR] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_AUTOCORRELATION] = {.typical = 256, .required = COUNTS_TO_THE_TYPICAL | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_AMDF] = {.typical = 256, .required = COUNTS_TO_THE_TYPICAL | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_ASDF] = {.typical = 256, .required = COUNTS_TO_THE_TYPICAL | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_BARK_COEFFICIENTS] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_PEAK_SPECTRUM] = {.typical = 1024, .large = 4096, .required = COUNTS_ABOVE_THE_LEAST | LEVELS | VARIES(SIGN) | VARIES(THRESHOLD)},
    [XTRACT_SPECTRUM] = {.typical = 256, .large = 1024, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_AUTOCORRELATION_FFT] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_FILTERBANK_CEPSTRUM] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD), .no_least_count_from = "init_mel_filterbank"},
    [XTRACT_DCT] = {.typical = 256, .large = 1024, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_HARMONIC_SPECTRUM] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_LPC] = {.typical = 32, .large = 128, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(THRESHOLD)},
    [XTRACT_LPCC] = {.typical = 32, .large = 128, .required = COUNTS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_SUBBANDS] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_FILTERBANK_ENERGIES] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT)},
    [XTRACT_LOG_FILTERBANK_ENERGIES] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD), .no_least_count_from = "init_mel_filterbank"},
    [XTRACT_WINDOWED] = {.typical = 256, .large = 1024, .required = COUNTS_ABOVE_THE_LEAST | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_SMOOTHED] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_PEAK] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_FILTERBANK_ENTROPIES] = {.typical = 1024, .large = 4096, .required = COUNTS_ABOVE_THE_LEAST | LEVELS | VARIES(SIGN) | VARIES(THRESHOLD)},
    [XTRACT_SPECTRAL_SUBBAND_CENTROIDS] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD), .no_least_count_from = "init_mel_filterbank"},
    [XTRACT_MOVING_SUM] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_MOVING_AVERAGE] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_MOVING_VARIANCE] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_MOVING_STANDARD_DEVIATION] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_MOVING_MAX] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_MOVING_MIN] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_EWMA_AVERAGE] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_EWMA_VARIANCE] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_MEDIAN] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_MEDIAN_ABSOLUTE_DEVIATION] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_HJORTH_ACTIVITY] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_HJORTH_MOBILITY] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(THRESHOLD)},
    [XTRACT_HJORTH_COMPLEXITY] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(THRESHOLD)},
    [XTRACT_TIME_REVERSAL_ASYMMETRY] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_SPECTRAL_ENTROPY] = {.typical = 64, .large = 256, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_PETROSIAN_FRACTAL_DIMENSION] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_KATZ_FRACTAL_DIMENSION] = {.typical = 1024, .large = 4096, .required = COUNTS_ABOVE_THE_LEAST | LEVELS | VARIES(SIGN)},
    [XTRACT_HIGUCHI_FRACTAL_DIMENSION] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN)},
    [XTRACT_PERMUTATION_ENTROPY] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_LEMPEL_ZIV_COMPLEXITY] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_SAMPLE_ENTROPY] = {.typical = 256, .required = COUNTS_TO_THE_TYPICAL | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_APPROXIMATE_ENTROPY] = {.typical = 256, .required = COUNTS_TO_THE_TYPICAL | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_PERIODICITY] = {.typical = 1024, .large = 4096, .required = COUNTS_ABOVE_THE_LEAST | LEVELS},
    [XTRACT_SIGNAL_CONFIDENCE] = {.typical = 1024, .large = 4096, .required = COUNTS_ABOVE_THE_LEAST | LEVELS | VARIES(THRESHOLD)},
    [XTRACT_DECAY_RATE] = {.typical = 128, .large = 400, .required = COUNTS_ABOVE_THE_LEAST | LEVELS | VARIES(THRESHOLD)},
    [XTRACT_TEMPORAL_CENTROID] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_MAX_POSITION] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_MIN_POSITION] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_PEAK_ASYMMETRY] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_CROSS_CORRELATION] = {.typical = 256, .required = COUNTS_TO_THE_TYPICAL | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_CROSS_CORRELATION_LAG] = {.typical = 256, .required = COUNTS_TO_THE_TYPICAL | LEVELS | VARIES(SIGN) | VARIES(THRESHOLD)},
    [XTRACT_KULLBACK_LEIBLER_DIVERGENCE] = {.typical = 128, .large = 400, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_ITAKURA_SAITO_DIVERGENCE] = {.typical = 128, .large = 400, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_MODIFIED_KULLBACK_LEIBLER] = {.typical = 128, .large = 400, .required = COUNTS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_SPECTRAL_CONTRAST] = {.typical = 1024, .large = 4096, .required = COUNTS_ABOVE_THE_LEAST | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_SPECTRAL_VALLEYS] = {.typical = 1024, .large = 4096, .required = COUNTS_ABOVE_THE_LEAST | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_CHROMA] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_CQT] = {.exception = "its kernel is certified at one band to the octave, at the sizes of its records"},
    [XTRACT_PEARSON_CORRELATION] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(THRESHOLD)},
    [XTRACT_COVARIANCE_MATRIX] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_CORRELATION_MATRIX] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_AVERAGE_CORRELATION] = {.typical = 1024, .large = 4096, .required = COUNTS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_PRINCIPAL_VARIANCES] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_COHERENCE] = {.typical = 1024, .large = 2048, .required = COUNTS | LEVELS | VARIES(SIGN)},
    [XTRACT_WELCH_SPECTRUM] = {.typical = 1024, .large = 2048, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_POWER_MEAN] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(CONSTANT)},
    [XTRACT_GRID_MOMENTS] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_GRID_CENTRAL_MOMENTS] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_NORMALISED_MOMENTS] = {.typical = 8, .required = VARIES(NOTHING) | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_HU_MOMENTS] = {.typical = 7, .required = VARIES(NOTHING) | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_QUANTISE] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_HISTOGRAM] = {.typical = 1024, .large = 4096, .required = COUNTS | VARIES(CONSTANT)},
    [XTRACT_COOCCURRENCE_MATRIX] = {.typical = 1024, .large = 4096, .required = COUNTS | VARIES(CONSTANT)},
    [XTRACT_COOCCURRENCE_CONTRAST] = {.typical = 1024, .large = 4096, .required = COUNTS | VARIES(CONSTANT)},
    [XTRACT_COOCCURRENCE_CORRELATION] = {.typical = 1024, .large = 4096, .required = COUNTS_ABOVE_THE_LEAST | VARIES(CONSTANT)},
    [XTRACT_ANGULAR_SECOND_MOMENT] = {.typical = 1024, .large = 4096, .required = COUNTS | VARIES(CONSTANT)},
    [XTRACT_INVERSE_DIFFERENCE_MOMENT] = {.typical = 1024, .large = 4096, .required = COUNTS | VARIES(CONSTANT)},
    [XTRACT_LOCAL_BINARY_PATTERNS] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_LAST_N] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_MAGNITUDE_SPECTRUM] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_POWER_SPECTRUM] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_LOG_SPECTRUM] = {.typical = 128, .large = 400, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT) | VARIES(THRESHOLD)},
    [XTRACT_PHASE_SPECTRUM] = {.typical = 128, .large = 400, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_LOG] = {.typical = 64, .large = 256, .required = COUNTS | VARIES(CONSTANT)},
    [XTRACT_NORMALISED_CROSS_CORRELATION] = {.typical = 256, .required = COUNTS_TO_THE_TYPICAL | LEVELS | VARIES(SIGN) | VARIES(THRESHOLD)},
    [XTRACT_NYQUIST_COEFFICIENT] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
    [XTRACT_SPECTRUM_WITH_NYQUIST] = {.typical = 1024, .large = 4096, .required = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT)},
};

static const char *const variation_names[XTTEST_VARIATIONS] = {
    [XTTEST_VARIES_UNSTATED] = "unstated",
    [XTTEST_VARIES_NOTHING] = "nothing",
    [XTTEST_VARIES_COUNT_LEAST] = "count_least",
    [XTTEST_VARIES_COUNT_SMALL] = "count_small",
    [XTTEST_VARIES_COUNT_LARGE] = "count_large",
    [XTTEST_VARIES_SIGN] = "sign",
    [XTTEST_VARIES_CONSTANT] = "constant",
    [XTTEST_VARIES_LEVEL_UP] = "level_up",
    [XTTEST_VARIES_LEVEL_DOWN] = "level_down",
    [XTTEST_VARIES_THRESHOLD] = "threshold",
    [XTTEST_VARIES_SETTING] = "setting",
};

/* The count of leading values that a pattern or a level is stated of: the
 * amplitudes of a spectrum, which are its first half, and otherwise every
 * value */
static int varied_count(const xttest_reference_record *record)
{
    const int n = series_length(record->series);

    switch (xtract_descriptor(record->feature)->data.format)
    {
    case XTRACT_SPECTRAL:
    case XTRACT_SPECTRAL_PEAKS:
    case XTRACT_SPECTRAL_HARMONICS:
        return n / 2;
    default:
        return n;
    }
}

/* Whether element i of the values of the record is one that its feature
 * passes over: a peak or a harmonic with a frequency below 0. */
static int is_empty_element(const xttest_reference_record *record, const double *values, const int i)
{
    switch (xtract_descriptor(record->feature)->data.format)
    {
    case XTRACT_SPECTRAL_PEAKS:
    case XTRACT_SPECTRAL_HARMONICS:
        return values[varied_count(record) + i] < 0.0;
    default:
        return 0;
    }
}

static double argument_value(const xttest_reference_record *record, const int i)
{
    if (xtract_descriptor(record->feature)->argv[i].type == XTRACT_INT)
        return (double)((const ptrdiff_t *)record->arguments)[i];
    return ((const double *)record->arguments)[i];
}

/* Whether the feature's relation refuses the arguments of the record with
 * argument i at its least. A least value that the relation refuses with the
 * arguments of every record doesn't need a record */
static int refuses_the_least(const xttest_reference_record *record, const int i)
{
    const xtract_function_descriptor_t *descriptor = xtract_descriptor(record->feature);
    double doubles[XTTEST_DRIVER_PARAMETERS];
    ptrdiff_t ints[XTTEST_DRIVER_PARAMETERS];
    int k;

    for (k = 0; k < descriptor->argc; k++)
    {
        if (descriptor->argv[k].type == XTRACT_INT)
            ints[k] = k == i ? (ptrdiff_t)descriptor->argv[i].min : ((const ptrdiff_t *)record->arguments)[k];
        else
            doubles[k] = k == i ? descriptor->argv[i].min : ((const double *)record->arguments)[k];
    }
    if (descriptor->argv[i].type == XTRACT_INT)
        return !xtract_arguments_are_accepted(record->feature, ints);
    return !xtract_arguments_are_accepted(record->feature, doubles);
}

/* The number of settings of the record that are not at their default, and
 * through which, the index of the last of them */
static int settings_off_default(const xttest_reference_record *record, int *which)
{
    const xtract_function_descriptor_t *descriptor = xtract_descriptor(record->feature);
    int i, count = 0;

    if (record->arguments == NULL || record->parameters != NULL)
        return 0;
    for (i = 0; i < descriptor->argc; i++)
    {
        if (descriptor->argv[i].kind == XTRACT_ARGUMENT_SETTING && argument_value(record, i) != descriptor->argv[i].default_value)
        {
            *which = i;
            count++;
        }
    }
    return count;
}

/* Whether n is the least count of values that the feature accepts with the
 * record's arguments */
static int is_least_count(const xttest_reference_record *record, const int n)
{
    const xtract_builder_descriptor_t *builder = builder_of(record);
    void *object = builder != NULL ? builder->build(record->parameters) : NULL;
    const void *argv = record->builder != NULL ? object : record->arguments;
    int m, is_least = xtract_length_is_accepted(record->feature, n, argv);

    for (m = 0; m < n && is_least; m++)
        is_least = !xtract_length_is_accepted(record->feature, m, argv);
    if (builder != NULL)
        builder->release(object);
    return is_least;
}

/* The power of two that the first `varied` of the n values are those of the
 * base times, above 1 for `up` and below 1 otherwise, where the rest are
 * those of the base, or 0 */
static double level_of(const double *values, const double *base, const int n, const int varied, const int up)
{
    double factor;
    int i, exponent;

    for (i = 0; i < varied && base[i] == 0.0; i++)
        ;
    if (i == varied)
        return 0.0;
    factor = values[i] / base[i];
    if (frexp(factor, &exponent) != 0.5 || (up ? factor <= 1.0 : factor >= 1.0))
        return 0.0;
    for (i = 0; i < n; i++)
    {
        if (values[i] != (i < varied ? base[i] * factor : base[i]))
            return 0.0;
    }
    return factor;
}

/* Whether each argument of the record is that of the base, or that times
 * the factor */
static int arguments_are_at_level(const xttest_reference_record *record, const xttest_reference_record *base, const double factor)
{
    int i;

    if (record->arguments == NULL || base->arguments == NULL)
        return record->arguments == base->arguments;
    for (i = 0; i < xtract_descriptor(record->feature)->argc; i++)
    {
        const double value = argument_value(record, i), of_base = argument_value(base, i);

        if (value != of_base && value != of_base * factor)
            return 0;
    }
    return 1;
}

/* Whether each setting of the record in the unit of the data is at its
 * default times the factor, and every other setting at its default. A
 * default of XTRACT_UNBOUNDED_MIN or XTRACT_UNBOUNDED_MAX stands for no bound
 * at every level and stays */
static int settings_are_at_level(const xttest_reference_record *record, const double factor)
{
    const xtract_function_descriptor_t *descriptor = xtract_descriptor(record->feature);
    int i;

    if (record->arguments == NULL || record->parameters != NULL)
        return 1;
    for (i = 0; i < descriptor->argc; i++)
    {
        const xtract_argument_descriptor_t *argument = &descriptor->argv[i];
        const double value = argument_value(record, i);
        const int scales = argument->unit != XTRACT_UNIT_NONE && argument->unit == descriptor->data.unit &&
                           argument->default_value != XTRACT_UNBOUNDED_MIN && argument->default_value != XTRACT_UNBOUNDED_MAX;

        if (argument->kind == XTRACT_ARGUMENT_SETTING && value != (scales ? argument->default_value * factor : argument->default_value))
            return 0;
    }
    return 1;
}

/* Whether the data and the arguments of the record are what it states it
 * varies from `base`, the record of its feature that varies nothing, which
 * may be NULL for a record that states no level. `row` is the coverage of
 * its feature */
static int varies_as_stated(const xttest_reference_record *record, const xttest_coverage *row, const xttest_reference_record *base)
{
    const int n = series_length(record->series);
    const int varied = varied_count(record);
    int which = -1;
    const int off_default = settings_off_default(record, &which);
    const int is_level = record->varies == XTTEST_VARIES_LEVEL_UP || record->varies == XTTEST_VARIES_LEVEL_DOWN;
    double *values, *base_values, factor;
    int i, below = 0, above = 0, differing = 0, first = -1, exponent;

    if (record->varies == XTTEST_VARIES_THRESHOLD)
        return 1;
    if (record->varies == XTTEST_VARIES_SETTING)
        return off_default == 1 && which == record->setting;
    if (record->series == NULL || (off_default != 0 && !is_level))
        return 0;
    switch (record->varies)
    {
    case XTTEST_VARIES_NOTHING:
        return n == row->typical;
    case XTTEST_VARIES_COUNT_LEAST:
        return is_least_count(record, n);
    case XTTEST_VARIES_COUNT_SMALL:
        return n < row->typical;
    case XTTEST_VARIES_COUNT_LARGE:
        return row->large > 0 && n >= row->large;
    case XTTEST_VARIES_SIGN:
    case XTTEST_VARIES_CONSTANT:
        values = series_values(record->series);
        if (values == NULL)
            return 0;
        for (i = 0; i < varied; i++)
        {
            if (is_empty_element(record, values, i))
                continue;
            if (first < 0)
                first = i;
            below += values[i] < 0.0;
            above += values[i] > 0.0;
            differing += values[i] != values[first];
        }
        free(values);
        if (record->varies == XTTEST_VARIES_SIGN)
            return n == row->typical && below > 0 && above > 0;
        return n == row->typical && differing == 0;
    case XTTEST_VARIES_LEVEL_UP:
    case XTTEST_VARIES_LEVEL_DOWN:
        if (base == NULL || series_length(base->series) != n)
            return 0;
        if (record->base != NULL && frexp(record->times, &exponent) != 0.5)
            return 0;
        values = series_values(record->series);
        base_values = series_values(base->series);
        factor = values != NULL && base_values != NULL ? level_of(values, base_values, n, varied, record->varies == XTTEST_VARIES_LEVEL_UP) : 0.0;
        free(values);
        free(base_values);
        return factor != 0.0 && settings_are_at_level(record, factor) && arguments_are_at_level(record, base, factor);
    default:
        return 0;
    }
}

/* The record of the record's feature that states it varies nothing, with
 * its object from the same builder where both records name one, or NULL */
static const xttest_reference_record *base_record(const xttest_reference_record *record)
{
    int s, r;

    for (s = 0; s < xttest_reference_source_count; s++)
    {
        const xttest_reference_source *source = xttest_reference_sources[s];

        for (r = 0; r < source->record_count; r++)
        {
            const xttest_reference_record *base = &source->records[r];

            if (base->feature != record->feature || base->varies != XTTEST_VARIES_NOTHING)
                continue;
            if (record->builder == NULL || base->builder == NULL || strcmp(record->builder, base->builder) == 0)
                return base;
        }
    }
    return NULL;
}

static int stated_of(const int feature, const double *values, const int n, const xttest_varies varies, const double *base_values)
{
    const xttest_coverage row = {.typical = 4, .large = 8};
    const xttest_reference_series series = {.name = "values", .values = {.prefix = values, .prefix_count = n}};
    const xttest_reference_series base_series = {.name = "base", .values = {.prefix = base_values, .prefix_count = n}};
    const xttest_reference_record record = {.feature = feature, .series = &series, .varies = varies};
    const xttest_reference_record base = {.feature = feature, .series = &base_series, .varies = XTTEST_VARIES_NOTHING};

    return varies_as_stated(&record, &row, base_values != NULL ? &base : NULL);
}

UTEST(reference, a_count_is_as_stated_only_at_the_counts_of_its_feature)
{
    const double values[8] = {1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0};

    EXPECT_TRUE(stated_of(XTRACT_MEAN, values, 4, XTTEST_VARIES_NOTHING, NULL));
    EXPECT_FALSE(stated_of(XTRACT_MEAN, values, 3, XTTEST_VARIES_NOTHING, NULL));
    EXPECT_FALSE(stated_of(XTRACT_MEAN, values, 5, XTTEST_VARIES_NOTHING, NULL));
    EXPECT_TRUE(stated_of(XTRACT_MEAN, values, 1, XTTEST_VARIES_COUNT_LEAST, NULL));
    EXPECT_FALSE(stated_of(XTRACT_MEAN, values, 2, XTTEST_VARIES_COUNT_LEAST, NULL));
    EXPECT_TRUE(stated_of(XTRACT_VARIANCE, values, 2, XTTEST_VARIES_COUNT_LEAST, NULL));
    EXPECT_FALSE(stated_of(XTRACT_VARIANCE, values, 3, XTTEST_VARIES_COUNT_LEAST, NULL));
    EXPECT_TRUE(stated_of(XTRACT_MEAN, values, 3, XTTEST_VARIES_COUNT_SMALL, NULL));
    EXPECT_FALSE(stated_of(XTRACT_MEAN, values, 4, XTTEST_VARIES_COUNT_SMALL, NULL));
    EXPECT_TRUE(stated_of(XTRACT_MEAN, values, 8, XTTEST_VARIES_COUNT_LARGE, NULL));
    EXPECT_FALSE(stated_of(XTRACT_MEAN, values, 7, XTTEST_VARIES_COUNT_LARGE, NULL));
}

UTEST(reference, a_sign_or_a_constant_is_as_stated_only_when_the_values_have_it)
{
    const double of_one_sign[4] = {1.0, 2.0, 3.0, 4.0};
    const double of_both_signs[4] = {1.0, -2.0, 3.0, 4.0};
    const double constant[4] = {2.0, 2.0, 2.0, 2.0};
    /* The amplitudes of two bins, then their frequencies */
    const double flat_spectrum[4] = {2.0, 2.0, 100.0, 200.0};

    EXPECT_TRUE(stated_of(XTRACT_MEAN, of_both_signs, 4, XTTEST_VARIES_SIGN, NULL));
    EXPECT_FALSE(stated_of(XTRACT_MEAN, of_one_sign, 4, XTTEST_VARIES_SIGN, NULL));
    EXPECT_FALSE(stated_of(XTRACT_MEAN, of_both_signs, 3, XTTEST_VARIES_SIGN, NULL));
    EXPECT_TRUE(stated_of(XTRACT_MEAN, constant, 4, XTTEST_VARIES_CONSTANT, NULL));
    EXPECT_FALSE(stated_of(XTRACT_MEAN, of_one_sign, 4, XTTEST_VARIES_CONSTANT, NULL));
    EXPECT_TRUE(stated_of(XTRACT_SPECTRAL_CENTROID, flat_spectrum, 4, XTTEST_VARIES_CONSTANT, NULL));
    EXPECT_FALSE(stated_of(XTRACT_MEAN, flat_spectrum, 4, XTTEST_VARIES_CONSTANT, NULL));
}

UTEST(reference, a_constant_harmonic_spectrum_is_as_stated_whatever_its_empty_elements_hold)
{
    /* The amplitudes of three elements, then their frequencies: the second
     * element is empty */
    const double equal_harmonics[6] = {2.0, 0.0, 2.0, 100.0, -1.0, 200.0};
    const double unequal_harmonics[6] = {2.0, 2.0, 3.0, 100.0, -1.0, 200.0};
    const xttest_coverage row = {.typical = 6, .large = 12};
    const xttest_reference_series equal = {.name = "equal", .values = {.prefix = equal_harmonics, .prefix_count = 6}};
    const xttest_reference_series unequal = {.name = "unequal", .values = {.prefix = unequal_harmonics, .prefix_count = 6}};
    xttest_reference_record record = {.feature = XTRACT_TRISTIMULUS_1, .series = &equal, .varies = XTTEST_VARIES_CONSTANT};

    EXPECT_TRUE(varies_as_stated(&record, &row, NULL));
    record.series = &unequal;
    EXPECT_FALSE(varies_as_stated(&record, &row, NULL));
    record.series = &equal;
    record.feature = XTRACT_SPECTRAL_CENTROID;
    EXPECT_FALSE(varies_as_stated(&record, &row, NULL));
}

UTEST(reference, a_level_is_as_stated_only_for_one_power_of_two_times_the_base)
{
    const double base[4] = {1.0, 0.0, 3.0, -4.0};
    const double times_four[4] = {4.0, 0.0, 12.0, -16.0};
    const double over_four[4] = {0.25, 0.0, 0.75, -1.0};
    const double times_three[4] = {3.0, 0.0, 9.0, -12.0};
    const double one_value_off[4] = {4.0, 0.0, 12.0, -16.5};
    const double zeros[4] = {0.0, 0.0, 0.0, 0.0};

    EXPECT_TRUE(stated_of(XTRACT_MEAN, times_four, 4, XTTEST_VARIES_LEVEL_UP, base));
    EXPECT_FALSE(stated_of(XTRACT_MEAN, times_four, 4, XTTEST_VARIES_LEVEL_DOWN, base));
    EXPECT_TRUE(stated_of(XTRACT_MEAN, over_four, 4, XTTEST_VARIES_LEVEL_DOWN, base));
    EXPECT_FALSE(stated_of(XTRACT_MEAN, over_four, 4, XTTEST_VARIES_LEVEL_UP, base));
    EXPECT_FALSE(stated_of(XTRACT_MEAN, times_three, 4, XTTEST_VARIES_LEVEL_UP, base));
    EXPECT_FALSE(stated_of(XTRACT_MEAN, one_value_off, 4, XTTEST_VARIES_LEVEL_UP, base));
    EXPECT_FALSE(stated_of(XTRACT_MEAN, base, 4, XTTEST_VARIES_LEVEL_UP, base));
    EXPECT_FALSE(stated_of(XTRACT_MEAN, zeros, 4, XTTEST_VARIES_LEVEL_UP, zeros));
    EXPECT_FALSE(stated_of(XTRACT_MEAN, times_four, 4, XTTEST_VARIES_LEVEL_UP, NULL));
}

UTEST(reference, a_level_with_a_factor_for_its_expected_values_is_as_stated_only_when_the_factor_is_a_power_of_two)
{
    const double base_values[2] = {1.0, 3.0};
    const double values[2] = {4.0, 12.0};
    const xttest_coverage row = {.typical = 2, .large = 4};
    const xttest_reference_series base_series = {.name = "base", .values = {.prefix = base_values, .prefix_count = 2}};
    const xttest_reference_series series = {.name = "values", .values = {.prefix = values, .prefix_count = 2}};
    const xttest_reference_record base = {.feature = XTRACT_VARIANCE, .series = &base_series, .varies = XTTEST_VARIES_NOTHING};
    xttest_reference_record record = {.feature = XTRACT_VARIANCE, .series = &series, .varies = XTTEST_VARIES_LEVEL_UP, .base = &base, .times = 16.0};

    EXPECT_TRUE(varies_as_stated(&record, &row, &base));
    record.times = 12.0;
    EXPECT_FALSE(varies_as_stated(&record, &row, &base));
}

UTEST(reference, a_level_of_a_spectrum_is_of_its_amplitudes_alone)
{
    const double base[4] = {1.0, 3.0, 100.0, 200.0};
    const double amplitudes_times_four[4] = {4.0, 12.0, 100.0, 200.0};
    const double every_value_times_four[4] = {4.0, 12.0, 400.0, 800.0};

    EXPECT_TRUE(stated_of(XTRACT_SPECTRAL_CENTROID, amplitudes_times_four, 4, XTTEST_VARIES_LEVEL_UP, base));
    EXPECT_FALSE(stated_of(XTRACT_SPECTRAL_CENTROID, every_value_times_four, 4, XTTEST_VARIES_LEVEL_UP, base));
    EXPECT_FALSE(stated_of(XTRACT_MEAN, amplitudes_times_four, 4, XTTEST_VARIES_LEVEL_UP, base));
}

UTEST(reference, a_level_is_as_stated_only_with_each_setting_in_the_unit_of_the_data_at_the_level)
{
    const xttest_coverage row = {.typical = 4, .large = 8};
    const double base_values[4] = {0.25, 0.5, 0.25, 0.5};
    const double values[4] = {1.0, 2.0, 1.0, 2.0};
    const xtract_argument_descriptor_t *settings = xtract_descriptor(XTRACT_SAMPLE_ENTROPY)->argv;
    const double at_default[2] = {settings[0].default_value, settings[1].default_value};
    const double at_the_level[2] = {settings[0].default_value, settings[1].default_value * 4.0};
    const double at_another_value[2] = {settings[0].default_value, settings[1].default_value * 2.0};
    const double with_the_length_at_the_level[2] = {settings[0].default_value * 4.0, settings[1].default_value * 4.0};
    const xttest_reference_series base_series = {.name = "base", .values = {.prefix = base_values, .prefix_count = 4}};
    const xttest_reference_series series = {.name = "values", .values = {.prefix = values, .prefix_count = 4}};
    const xttest_reference_record base = {.feature = XTRACT_SAMPLE_ENTROPY, .series = &base_series, .arguments = at_default, .varies = XTTEST_VARIES_NOTHING};
    xttest_reference_record record = {.feature = XTRACT_SAMPLE_ENTROPY, .series = &series, .arguments = at_the_level, .varies = XTTEST_VARIES_LEVEL_UP};

    EXPECT_TRUE(varies_as_stated(&record, &row, &base));
    record.arguments = at_default;
    EXPECT_FALSE(varies_as_stated(&record, &row, &base));
    record.arguments = at_another_value;
    EXPECT_FALSE(varies_as_stated(&record, &row, &base));
    record.arguments = with_the_length_at_the_level;
    EXPECT_FALSE(varies_as_stated(&record, &row, &base));
    record.arguments = at_the_level;
    record.varies = XTTEST_VARIES_SIGN;
    EXPECT_FALSE(varies_as_stated(&record, &row, &base));
}

UTEST(reference, a_setting_is_as_stated_only_when_it_alone_is_off_its_default)
{
    const xttest_coverage row = {.typical = 4, .large = 8};
    const double values[4] = {1.0, 2.0, 3.0, 4.0};
    const xttest_reference_series series = {.name = "values", .values = {.prefix = values, .prefix_count = 4}};
    const double at_default[1] = {xtract_descriptor(XTRACT_LOWEST_VALUE)->argv[0].default_value};
    const double off_default[1] = {2.0};
    xttest_reference_record record = {.feature = XTRACT_LOWEST_VALUE, .series = &series, .arguments = off_default, .varies = XTTEST_VARIES_SETTING, .setting = 0};

    EXPECT_TRUE(varies_as_stated(&record, &row, NULL));
    record.varies = XTTEST_VARIES_NOTHING;
    EXPECT_FALSE(varies_as_stated(&record, &row, NULL));
    record.arguments = at_default;
    EXPECT_TRUE(varies_as_stated(&record, &row, NULL));
    record.varies = XTTEST_VARIES_SETTING;
    EXPECT_FALSE(varies_as_stated(&record, &row, NULL));
}

UTEST(reference, a_record_without_data_states_a_threshold_or_a_setting_and_nothing_of_its_data)
{
    const xttest_coverage row = {.typical = 0, .large = 0};
    xttest_reference_record record = {.feature = XTRACT_CREST, .varies = XTTEST_VARIES_THRESHOLD};

    EXPECT_TRUE(varies_as_stated(&record, &row, NULL));
    record.varies = XTTEST_VARIES_NOTHING;
    EXPECT_FALSE(varies_as_stated(&record, &row, NULL));
    record.varies = XTTEST_VARIES_COUNT_LARGE;
    EXPECT_FALSE(varies_as_stated(&record, &row, NULL));
}

UTEST(reference, a_certified_feature_that_takes_data_has_its_coverage_or_an_exception_and_no_other_feature_has)
{
    const unsigned of_data = COUNTS | LEVELS | VARIES(SIGN) | VARIES(CONSTANT);
    int f;

    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        const xtract_function_descriptor_t *descriptor = xtract_descriptor(f);
        const int stated = (coverage[f].required != 0) + (coverage[f].exception != NULL);

        if (descriptor->validation_level != 3)
            EXPECT_EQ_MSG(stated, 0, descriptor->name);
        else if (descriptor->data.format != XTRACT_NO_DATA)
            EXPECT_EQ_MSG(stated, 1, descriptor->name);
        else
            EXPECT_EQ_MSG(coverage[f].required & of_data, 0u, descriptor->name);
    }
}

UTEST(reference, no_feature_has_two_records_that_vary_nothing_for_one_builder)
{
    char name[128], where[192];
    int s, r, f, b;

    for (f = 0, b = 0; f < XTRACT_FEATURES; xttest_next_call(&f, &b))
    {
        int count = 0;

        for (s = 0; s < xttest_reference_source_count; s++)
        {
            const xttest_reference_source *source = xttest_reference_sources[s];

            for (r = 0; r < source->record_count; r++)
                count += source->records[r].feature == f && source->records[r].varies == XTTEST_VARIES_NOTHING && is_built_by(&source->records[r], b);
        }
        name_call(name, sizeof name, f, b);
        snprintf(where, sizeof where, "%s has %d records that vary nothing", name, count);
        EXPECT_TRUE_MSG(count <= 1, where);
    }
}

UTEST(reference, every_record_varies_what_it_states)
{
    char where[192];
    int s, r;

    for (s = 0; s < xttest_reference_source_count; s++)
    {
        const xttest_reference_source *source = xttest_reference_sources[s];

        for (r = 0; r < source->record_count; r++)
        {
            const xttest_reference_record *record = &source->records[r];

            if (record->varies == XTTEST_VARIES_UNSTATED)
                continue;
            snprintf(where, sizeof where, "%s, record %d: %s states %s", source->id, r, xtract_descriptor(record->feature)->name, variation_names[record->varies]);
            EXPECT_TRUE_MSG(coverage[record->feature].required != 0, where);
            EXPECT_TRUE_MSG(varies_as_stated(record, &coverage[record->feature], base_record(record)), where);
        }
    }
}

UTEST(reference, the_records_of_a_certified_feature_state_every_variation_its_coverage_requires_for_each_builder)
{
    char name[128], where[192];
    int f, b, s, r, v;

    for (f = 0, b = 0; f < XTRACT_FEATURES; xttest_next_call(&f, &b))
    {
        const int no_least_count = coverage[f].no_least_count_from != NULL && strcmp(xtract_descriptor(f)->argv[0].builders[b]->name, coverage[f].no_least_count_from) == 0;
        const unsigned required = no_least_count ? coverage[f].required & ~VARIES(COUNT_LEAST) : coverage[f].required;
        unsigned stated = 0;

        for (s = 0; s < xttest_reference_source_count; s++)
        {
            const xttest_reference_source *source = xttest_reference_sources[s];

            for (r = 0; r < source->record_count; r++)
            {
                if (source->records[r].feature == f && is_built_by(&source->records[r], b))
                    stated |= 1u << source->records[r].varies;
            }
        }
        name_call(name, sizeof name, f, b);
        for (v = 0; v < XTTEST_VARIATIONS; v++)
        {
            snprintf(where, sizeof where, "%s has no record that states %s", name, variation_names[v]);
            EXPECT_TRUE_MSG(!(required & (1u << v)) || (stated & (1u << v)), where);
        }
        snprintf(where, sizeof where, "%s has a record at its least count, which its coverage excludes", name);
        EXPECT_TRUE_MSG(!no_least_count || !(stated & VARIES(COUNT_LEAST)), where);
    }
}

/* A setting with named values has a record at each of them. Any other has
 * one at its least value and one at its greatest, where it has them, and
 * one at a value that is neither of those nor its default */
/* Whether a record of the feature gives the argument the value */
static int has_record_at(const int feature, const int argument, const double value)
{
    int s, r;

    for (s = 0; s < xttest_reference_source_count; s++)
    {
        const xttest_reference_source *source = xttest_reference_sources[s];

        for (r = 0; r < source->record_count; r++)
        {
            const xttest_reference_record *record = &source->records[r];

            if (record->feature == feature && record->arguments != NULL && argument_value(record, argument) == value)
                return 1;
        }
    }
    return 0;
}

/* Whether an end of a range is one that no record can reach: no end at all,
 * or the length limit, where a record needs an input or a result of that many
 * elements */
static int is_beyond_any_record(const double end)
{
    return end == XTRACT_UNBOUNDED_MIN || end == XTRACT_UNBOUNDED_MAX || fabs(end) == (double)XTRACT_MAX_LENGTH;
}

UTEST(reference, the_records_of_a_certified_feature_vary_every_setting)
{
    char where[160];
    int f, i, s, r, k;

    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        const xtract_function_descriptor_t *descriptor = xtract_descriptor(f);

        for (i = 0; coverage[f].required != 0 && i < descriptor->argc; i++)
        {
            const xtract_argument_descriptor_t *argument = &descriptor->argv[i];
            const int named = argument->value_count;
            int at_least = is_beyond_any_record(argument->min), at_greatest = is_beyond_any_record(argument->max), between = 0;
            int records = 0, refused = argument->min != XTRACT_UNBOUNDED_MIN;

            if (argument->kind != XTRACT_ARGUMENT_SETTING)
                continue;
            for (k = 0; k < named; k++)
            {
                snprintf(where, sizeof where, "%s has no record with %s at %s", descriptor->name, argument->name, argument->values[k].name != NULL ? argument->values[k].name : "");
                EXPECT_TRUE_MSG(argument->values[k].name == NULL || has_record_at(f, i, argument->min + k), where);
            }
            if (named > 0)
                continue;
            for (s = 0; s < xttest_reference_source_count; s++)
            {
                const xttest_reference_source *source = xttest_reference_sources[s];

                for (r = 0; r < source->record_count; r++)
                {
                    double value;

                    if (source->records[r].feature != f || source->records[r].arguments == NULL)
                        continue;
                    value = argument_value(&source->records[r], i);
                    at_least |= value == argument->min;
                    refused = refused && refuses_the_least(&source->records[r], i);
                    records++;
                    at_greatest |= value == argument->max;
                    between |= value != argument->min && value != argument->max && value != argument->default_value;
                }
            }
            snprintf(where, sizeof where, "%s has no record with %s at its least, at its greatest and at another value off its default", descriptor->name, argument->name);
            EXPECT_TRUE_MSG((at_least || (records > 0 && refused)) && at_greatest && between, where);
        }
    }
}

#define XTTEST_BUILDER_PARAMETERS 8

/* Whether a record of the feature builds its object with that builder and
 * the parameter at the value */
static int has_record_built_at(const int feature, const xtract_builder_descriptor_t *builder, const int parameter, const double value)
{
    int s, r;

    for (s = 0; s < xttest_reference_source_count; s++)
    {
        const xttest_reference_source *source = xttest_reference_sources[s];

        for (r = 0; r < source->record_count; r++)
        {
            const xttest_reference_record *record = &source->records[r];

            if (record->feature == feature && builder_of(record) == builder && record->parameters[parameter] == value)
                return 1;
        }
    }
    return 0;
}

/* Whether a record of the feature builds its object with that builder and
 * the parameter at a value that is neither its least, its greatest nor its
 * default */
static int has_record_built_off_its_ends(const int feature, const xtract_builder_descriptor_t *builder, const int parameter)
{
    const xtract_argument_descriptor_t *descriptor = &builder->argv[parameter];
    int s, r;

    for (s = 0; s < xttest_reference_source_count; s++)
    {
        const xttest_reference_source *source = xttest_reference_sources[s];

        for (r = 0; r < source->record_count; r++)
        {
            const xttest_reference_record *record = &source->records[r];
            double value;

            if (record->feature != feature || builder_of(record) != builder)
                continue;
            value = record->parameters[parameter];
            if (value != descriptor->min && value != descriptor->max && value != descriptor->default_value)
                return 1;
        }
    }
    return 0;
}

/* Whether the builder builds an object from the parameters of some record of
 * the feature with the parameter at the value: whether its relation holds
 * for them, as rules.a_builder_builds_exactly_where_its_relation_holds
 * checks. freq_max > freq_min refuses a highest frequency of 0 Hz with every
 * record */
static int builds_at(const int feature, const xtract_builder_descriptor_t *builder, const int parameter, const double value)
{
    double parameters[XTTEST_BUILDER_PARAMETERS];
    int s, r, built = 0;

    for (s = 0; !built && s < xttest_reference_source_count; s++)
    {
        const xttest_reference_source *source = xttest_reference_sources[s];

        for (r = 0; !built && r < source->record_count; r++)
        {
            const xttest_reference_record *record = &source->records[r];
            void *object;

            if (record->feature != feature || builder_of(record) != builder)
                continue;
            memcpy(parameters, record->parameters, (size_t)builder->argc * sizeof *parameters);
            parameters[parameter] = value;
            object = builder->build(parameters);
            built = object != NULL;
            builder->release(object);
        }
    }
    return built;
}

UTEST(reference, a_builder_builds_at_a_value_only_where_some_record_allows_it)
{
    const xtract_function_descriptor_t *descriptor = xtract_descriptor(XTRACT_FILTERBANK_CEPSTRUM);
    const xtract_builder_descriptor_t *builder = NULL;
    int i, freq_max = -1, n_filters = -1;

    for (i = 0; i < descriptor->argc; i++)
    {
        if (descriptor->argv[i].kind == XTRACT_ARGUMENT_OBJECT)
            builder = descriptor->argv[i].builders[0];
    }
    ASSERT_TRUE(builder != NULL);
    for (i = 0; i < builder->argc; i++)
    {
        if (strcmp(builder->argv[i].name, "freq_max") == 0)
            freq_max = i;
        if (strcmp(builder->argv[i].name, "n_filters") == 0)
            n_filters = i;
    }
    ASSERT_GE(freq_max, 0);
    ASSERT_GE(n_filters, 0);
    EXPECT_TRUE(builds_at(XTRACT_FILTERBANK_CEPSTRUM, builder, n_filters, 2.0));
    EXPECT_FALSE(builds_at(XTRACT_FILTERBANK_CEPSTRUM, builder, n_filters, 1.0));
    EXPECT_FALSE(builds_at(XTRACT_FILTERBANK_CEPSTRUM, builder, freq_max, 0.0));
}

UTEST(reference, the_records_of_a_certified_feature_vary_every_setting_of_each_builder_of_its_object)
{
    char where[200];
    int f, b, p, k;

    for (f = 0, b = 0; f < XTRACT_FEATURES; xttest_next_call(&f, &b))
    {
        const xtract_function_descriptor_t *descriptor = xtract_descriptor(f);

        if (coverage[f].required != 0 && descriptor->argc > 0 && descriptor->argv[0].kind == XTRACT_ARGUMENT_OBJECT)
        {
            const xtract_builder_descriptor_t *builder = descriptor->argv[0].builders[b];

            ASSERT_LE(builder->argc, XTTEST_BUILDER_PARAMETERS);
            for (p = 0; p < builder->argc; p++)
            {
                const xtract_argument_descriptor_t *parameter = &builder->argv[p];
                const int named = parameter->value_count;

                if (parameter->kind != XTRACT_ARGUMENT_SETTING)
                    continue;
                for (k = 0; k < named; k++)
                {
                    snprintf(where, sizeof where, "%s has no record whose %s has %s at %s", descriptor->name, builder->name, parameter->name, parameter->values[k].name != NULL ? parameter->values[k].name : "");
                    EXPECT_TRUE_MSG(parameter->values[k].name == NULL || has_record_built_at(f, builder, p, parameter->min + k), where);
                }
                if (named > 0)
                    continue;
                snprintf(where, sizeof where, "%s has no record whose %s has %s at its least", descriptor->name, builder->name, parameter->name);
                EXPECT_TRUE_MSG(is_beyond_any_record(parameter->min) || has_record_built_at(f, builder, p, parameter->min) || !builds_at(f, builder, p, parameter->min), where);
                snprintf(where, sizeof where, "%s has no record whose %s has %s at its greatest", descriptor->name, builder->name, parameter->name);
                EXPECT_TRUE_MSG(is_beyond_any_record(parameter->max) || has_record_built_at(f, builder, p, parameter->max) || !builds_at(f, builder, p, parameter->max), where);
                snprintf(where, sizeof where, "%s has no record whose %s has %s at another value off its default", descriptor->name, builder->name, parameter->name);
                EXPECT_TRUE_MSG(has_record_built_off_its_ends(f, builder, p), where);
            }
        }
    }
}
