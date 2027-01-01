/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <float.h>
#include <limits.h>
#include <math.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#include "xtract/libxtract.h"
#include "xtract/xtract_stateful.h"

#include "xtract_descriptors_private.h"

#include "xttest_approx.h"
#include "xttest_driver.h"
#include "xttest_properties.h"
#include "xttest_util.h"

static const double EPSILON = 1e-10;

UTEST(descriptors, a_feature_has_the_descriptor_of_its_number)
{
    int f;
    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        ASSERT_TRUE(xtract_descriptor(f) != NULL);
        ASSERT_EQ(xtract_descriptor(f)->id, f);
    }
}

UTEST(descriptors, a_number_that_is_not_a_feature_has_no_descriptor)
{
    ASSERT_TRUE(xtract_descriptor(-1) == NULL);
    ASSERT_TRUE(xtract_descriptor(XTRACT_FEATURES) == NULL);
}

UTEST(descriptors, a_feature_is_found_by_its_name)
{
    int f;
    for (f = 0; f < XTRACT_FEATURES; f++)
        ASSERT_EQ_MSG(xtract_feature_by_name(xtract_descriptor(f)->name), f, xtract_descriptor(f)->name);
    ASSERT_EQ(xtract_feature_by_name("spectral_centroid"), XTRACT_SPECTRAL_CENTROID);
}

UTEST(descriptors, a_name_that_is_not_a_feature_is_not_found)
{
    ASSERT_EQ(xtract_feature_by_name(NULL), -1);
    ASSERT_EQ(xtract_feature_by_name(""), -1);
    ASSERT_EQ(xtract_feature_by_name("Spectral Centroid"), -1);
    ASSERT_EQ(xtract_feature_by_name("spectral_centroi"), -1);
    ASSERT_EQ(xtract_feature_by_name("spectral_centroid "), -1);
}

UTEST(descriptors, a_feature_has_a_name_a_title_and_a_description)
{
    int f;
    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);
        ASSERT_TRUE(d->name != NULL && d->name[0] != 0);
        ASSERT_TRUE_MSG(d->title != NULL && d->title[0] != 0, d->name);
        ASSERT_TRUE_MSG(d->description != NULL && d->description[0] != 0, d->name);
    }
    ASSERT_STREQ(xtract_descriptor(XTRACT_SPECTRAL_CENTROID)->name, "spectral_centroid");
    ASSERT_STREQ(xtract_descriptor(XTRACT_SPECTRAL_CENTROID)->title, "Spectral Centroid");
}

static int is_absent_or_text(const char *text)
{
    return text == NULL || text[0] != 0;
}

static void expect_sources(const int count, const xtract_source_t *sources, const char *name, int *utest_result)
{
    int s, a;

    ASSERT_TRUE_MSG(count >= 0, name);
    ASSERT_TRUE_MSG((count == 0) == (sources == NULL), name);
    for (s = 0; s < count; s++)
    {
        const xtract_source_t *source = &sources[s];
        ASSERT_EQ_MSG(source->role, s == 0 ? XTRACT_SOURCE_ORIGIN : XTRACT_SOURCE_FORMULATION, name);
        ASSERT_TRUE_MSG(source->author_count >= 1 && source->authors != NULL, name);
        for (a = 0; a < source->author_count; a++)
            ASSERT_TRUE_MSG(source->authors[a] != NULL && source->authors[a][0] != 0, name);
        ASSERT_TRUE_MSG(source->year >= 0, name);
        ASSERT_TRUE_MSG(is_absent_or_text(source->title) && is_absent_or_text(source->venue), name);
        ASSERT_TRUE_MSG(is_absent_or_text(source->locator) && is_absent_or_text(source->permalink), name);
    }
}

static void expect_sources_of_values(const int argc, const xtract_argument_descriptor_t *argv, int *utest_result)
{
    int i, k;

    for (i = 0; i < argc; i++)
    {
        for (k = 0; k < argv[i].value_count; k++)
        {
            const xtract_named_value_t *value = &argv[i].values[k];

            expect_sources(value->source_count, value->sources, argv[i].name, utest_result);
            ASSERT_TRUE_MSG(value->name != NULL || value->source_count == 0, argv[i].name);
        }
    }
}

UTEST(descriptors, a_source_names_its_authors_and_the_first_source_is_the_origin)
{
    int f, b;
    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);
        expect_sources(d->source_count, d->sources, d->name, utest_result);
        expect_sources_of_values(d->argc, d->argv, utest_result);
        for (b = 0; d->argc == 1 && b < d->argv[0].builder_count; b++)
        {
            const xtract_builder_descriptor_t *builder = d->argv[0].builders[b];

            expect_sources(builder->source_count, builder->sources, builder->name, utest_result);
            expect_sources_of_values(builder->argc, builder->argv, utest_result);
        }
    }
}

UTEST(descriptors, a_feature_the_library_defines_has_no_source)
{
    const xtract_function_descriptor_t *mean = xtract_descriptor(XTRACT_MEAN);
    const xtract_function_descriptor_t *hu = xtract_descriptor(XTRACT_HU_MOMENTS);

    ASSERT_EQ(mean->source_count, 0);
    ASSERT_TRUE(mean->sources == NULL);
    ASSERT_EQ(hu->source_count, 2);
    ASSERT_EQ(hu->sources[0].role, XTRACT_SOURCE_ORIGIN);
    ASSERT_STREQ(hu->sources[0].authors[0], "Hu");
    ASSERT_EQ(hu->sources[0].year, 1961);
}

UTEST(descriptors, a_measure_introduced_before_its_formulation_names_both_works)
{
    static const struct
    {
        int feature;
        int source_count;
        const char *introduced_by;
        int introduced;
        const char *formulated_by;
        int formulated;
    } measures[48] = {
        {XTRACT_SPECTRAL_INHARMONICITY, 2, "Serra", 1998, "Peeters", 2004},
        {XTRACT_SPECTRAL_SLOPE, 2, "Serra", 1998, "Peeters", 2004},
        {XTRACT_ODD_EVEN_RATIO, 2, "Martin", 1998, "Peeters", 2004},
        {XTRACT_DECAY_RATE, 2, "Martin", 1998, "Peeters", 2004},
        {XTRACT_TEMPORAL_CENTROID, 2, "Gabor", 1946, "Ricard", 2004},
        {XTRACT_ATTACK_TIME, 3, "Luce", 1963, "Krimphoff", 1994},
        {XTRACT_ROLLOFF, 2, "Grey", 1978, "Scheirer", 1997},
        {XTRACT_FLUX, 3, "Masri", 1996, "Scheirer", 1997},
        {XTRACT_SPECTRAL_CENTROID, 2, "Gabor", 1946, "Grey", 1978},
        {XTRACT_SPECTRAL_VARIANCE, 2, "Gabor", 1946, "Kalman", 1985},
        {XTRACT_SPECTRAL_STANDARD_DEVIATION, 2, "Gabor", 1946, "Kalman", 1985},
        {XTRACT_SPECTRAL_SKEWNESS, 3, "Adams", 1984, "Kalman", 1985},
        {XTRACT_SPECTRAL_KURTOSIS, 2, "Kalman", 1985, "Forrest", 1988},
        {XTRACT_ZCR, 2, "Chang", 1951, "Gouyon", 2000},
        {XTRACT_LOG, 2, "Delboeuf", 1873, "Boeck", 2012},
        {XTRACT_LOUDNESS, 2, "Zwicker", 1958, "Peeters", 2004},
        {XTRACT_LPC, 2, "Yule", 1927, "Levinson", 1946},
        {XTRACT_COHERENCE, 2, "Wiener", 1930, "Carter", 1973},
        {XTRACT_WELCH_SPECTRUM, 2, "Bartlett", 1948, "Welch", 1967},
        {XTRACT_POWER_MEAN, 2, "Bienayme", 1840, "Hardy", 1934},
        {XTRACT_EWMA_AVERAGE, 2, "Brown", 1956, "Finch", 2009},
        {XTRACT_EWMA_VARIANCE, 2, "Brown", 1956, "Finch", 2009},
        {XTRACT_GRID_CENTRAL_MOMENTS, 2, "Sheppard", 1899, "Pearson", 1905},
        {XTRACT_HU_MOMENTS, 2, "Hu", 1961, "Hu", 1962},
        {XTRACT_COOCCURRENCE_MATRIX, 2, "Rosenfeld", 1969, "Haralick", 1971},
        {XTRACT_LOCAL_BINARY_PATTERNS, 2, "Ojala", 1994, "Ojala", 2000},
        {XTRACT_TRISTIMULUS_1, 2, "Pollard", 1982, "Jensen", 1999},
        {XTRACT_TRISTIMULUS_2, 2, "Pollard", 1982, "Jensen", 1999},
        {XTRACT_TRISTIMULUS_3, 2, "Pollard", 1982, "Jensen", 1999},
        {XTRACT_PETROSIAN_FRACTAL_DIMENSION, 2, "Katz", 1988, "Petrosian", 1995},
        {XTRACT_KATZ_FRACTAL_DIMENSION, 2, "Katz", 1985, "Katz", 1988},
        {XTRACT_SKEWNESS, 2, "Thiele", 1889, "Joanes", 1998},
        {XTRACT_KURTOSIS, 2, "Thiele", 1889, "Joanes", 1998},
        {XTRACT_TIME_REVERSAL_ASYMMETRY, 2, "Pomeau", 1982, "Ramsey", 1996},
        {XTRACT_AVERAGE_DEVIATION, 2, "Laplace", 1812, "Press", 1992},
        {XTRACT_MEDIAN_ABSOLUTE_DEVIATION, 2, "Gauss", 1816, "Hampel", 1974},
        {XTRACT_AUTOCORRELATION, 2, "Taylor", 1922, "Bartlett", 1948},
        {XTRACT_AUTOCORRELATION_FFT, 2, "Taylor", 1922, "Bartlett", 1948},
        {XTRACT_CROSS_CORRELATION, 2, "Hooker", 1901, "Wiener", 1930},
        {XTRACT_NORMALISED_CROSS_CORRELATION, 2, "Hooker", 1901, "Jenkins", 1968},
        {XTRACT_CROSS_CORRELATION_LAG, 2, "Hooker", 1901, "Jacovitti", 1993},
        {XTRACT_CORRELATION_MATRIX, 2, "Edgeworth", 1892, "Pearson", 1896},
        {XTRACT_MIDICENT, 2, "Ellis", 1885, "MIDI Manufacturers Association", 2004},
        {XTRACT_FILTERBANK_ENERGIES, 2, "Davis", 1980, "Young", 2009},
        {XTRACT_LOG_FILTERBANK_ENERGIES, 2, "Davis", 1980, "Ganchev", 2005},
        {XTRACT_FILTERBANK_CEPSTRUM, 3, "Bridle", 1974, "Davis", 1980},
        {XTRACT_FILTERBANK_ENTROPIES, 2, "Camarena-Ibarrola", 2006, "Rincon", 2013},
        {XTRACT_HPS, 3, "Schroeder", 1968, "de la Cuadra", 2001},
    };
    int i;

    for (i = 0; i < 48; i++)
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(measures[i].feature);
        ASSERT_EQ_MSG(d->source_count, measures[i].source_count, d->name);
        ASSERT_EQ_MSG(d->sources[0].role, XTRACT_SOURCE_ORIGIN, d->name);
        ASSERT_EQ_MSG(d->sources[1].role, XTRACT_SOURCE_FORMULATION, d->name);
        ASSERT_STREQ_MSG(d->sources[0].authors[0], measures[i].introduced_by, d->name);
        ASSERT_EQ_MSG(d->sources[0].year, measures[i].introduced, d->name);
        ASSERT_STREQ_MSG(d->sources[1].authors[0], measures[i].formulated_by, d->name);
        ASSERT_EQ_MSG(d->sources[1].year, measures[i].formulated, d->name);
    }
}

UTEST(descriptors, a_measure_computed_by_the_formula_of_its_origin_names_one_work)
{
    static const struct
    {
        int feature;
        const char *introduced_by;
        int introduced;
    } measures[19] = {
        {XTRACT_CREST, "Herre", 2001},
        {XTRACT_FLATNESS, "Makhoul", 1972},
        {XTRACT_FLATNESS_DB, "Makhoul", 1972},
        {XTRACT_TONALITY, "Johnston", 1988},
        {XTRACT_LPCC, "Atal", 1974},
        {XTRACT_GRID_MOMENTS, "Pearson", 1905},
        {XTRACT_NORMALISED_MOMENTS, "Hu", 1961},
        {XTRACT_COOCCURRENCE_CONTRAST, "Haralick", 1971},
        {XTRACT_COOCCURRENCE_CORRELATION, "Haralick", 1971},
        {XTRACT_ANGULAR_SECOND_MOMENT, "Haralick", 1971},
        {XTRACT_INVERSE_DIFFERENCE_MOMENT, "Haralick", 1971},
        {XTRACT_APPROXIMATE_ENTROPY, "Pincus", 1991},
        {XTRACT_VARIANCE, "Gauss", 1823},
        {XTRACT_STANDARD_DEVIATION, "Gauss", 1823},
        {XTRACT_POWER_SPECTRUM, "Schuster", 1900},
        {XTRACT_ASDF, "Jacovitti", 1993},
        {XTRACT_COVARIANCE_MATRIX, "Wishart", 1928},
        {XTRACT_PEAK_ASYMMETRY, "Ricard", 2004},
        {XTRACT_NOISINESS, "Kasuya", 1986},
    };
    int i;

    for (i = 0; i < 19; i++)
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(measures[i].feature);
        ASSERT_EQ_MSG(d->source_count, 1, d->name);
        ASSERT_EQ_MSG(d->sources[0].role, XTRACT_SOURCE_ORIGIN, d->name);
        ASSERT_STREQ_MSG(d->sources[0].authors[0], measures[i].introduced_by, d->name);
        ASSERT_EQ_MSG(d->sources[0].year, measures[i].introduced, d->name);
    }
}

UTEST(descriptors, scalar_vector_classification)
{
    /* mean reduces to a single value; spectrum produces a vector. */
    ASSERT_EQ(xtract_descriptor(XTRACT_MEAN)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_PEAK)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_FILTERBANK_ENTROPIES)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_SUBBAND_CENTROIDS)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_MOVING_SUM)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_MOVING_STANDARD_DEVIATION)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_EWMA_AVERAGE)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_EWMA_VARIANCE)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_MEDIAN)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_MEDIAN_ABSOLUTE_DEVIATION)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_HJORTH_COMPLEXITY)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_TIME_REVERSAL_ASYMMETRY)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_ENTROPY)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_HIGUCHI_FRACTAL_DIMENSION)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_PERMUTATION_ENTROPY)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_LEMPEL_ZIV_COMPLEXITY)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_SAMPLE_ENTROPY)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_APPROXIMATE_ENTROPY)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_PERIODICITY)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_SIGNAL_CONFIDENCE)->is_scalar, XTRACT_TRUE);
}

UTEST(descriptors, units_keep_their_values)
{
    ASSERT_EQ((int)XTRACT_UNIT_NONE, 0);
    ASSERT_EQ((int)XTRACT_UNIT_ANY, 1);
    ASSERT_EQ((int)XTRACT_UNIT_ANY_SQUARED, 2);
    ASSERT_EQ((int)XTRACT_UNIT_ANY_CUBED, 3);
    ASSERT_EQ((int)XTRACT_HERTZ, 4);
    ASSERT_EQ((int)XTRACT_HERTZ_SQUARED, 5);
    ASSERT_EQ((int)XTRACT_PER_HERTZ, 6);
    ASSERT_EQ((int)XTRACT_SECONDS, 7);
    ASSERT_EQ((int)XTRACT_PER_SECOND, 8);
    ASSERT_EQ((int)XTRACT_DECIBELS, 9);
    ASSERT_EQ((int)XTRACT_PERCENT, 10);
    ASSERT_EQ((int)XTRACT_BINS, 11);
    ASSERT_EQ((int)XTRACT_MIDI_CENT, 12);
    ASSERT_EQ((int)XTRACT_SONE, 13);
    ASSERT_EQ((int)XTRACT_ACUM, 14);
    ASSERT_EQ((int)XTRACT_RADIANS, 15);
}

UTEST(descriptors, a_variance_is_in_the_square_of_the_unit_it_is_taken_of)
{
    static const int scalars[] = {XTRACT_VARIANCE, XTRACT_HJORTH_ACTIVITY};
    /* Each element is a mean of products of two values of the data. */
    static const int vectors[] = {
        XTRACT_MOVING_VARIANCE, XTRACT_EWMA_VARIANCE, XTRACT_AUTOCORRELATION,
        XTRACT_AUTOCORRELATION_FFT, XTRACT_ASDF, XTRACT_COVARIANCE_MATRIX};
    static const int in_hertz[] = {XTRACT_SPECTRAL_VARIANCE};
    size_t i;

    for (i = 0; i < sizeof(scalars) / sizeof(scalars[0]); i++)
    {
        ASSERT_EQ_MSG(xtract_descriptor(scalars[i])->data.unit, XTRACT_UNIT_ANY, xtract_descriptor(scalars[i])->name);
        ASSERT_EQ_MSG(xtract_descriptor(scalars[i])->result.scalar.unit, XTRACT_UNIT_ANY_SQUARED, xtract_descriptor(scalars[i])->name);
    }
    for (i = 0; i < sizeof(vectors) / sizeof(vectors[0]); i++)
    {
        ASSERT_EQ_MSG(xtract_descriptor(vectors[i])->data.unit, XTRACT_UNIT_ANY, xtract_descriptor(vectors[i])->name);
        ASSERT_EQ_MSG(xtract_descriptor(vectors[i])->result.vector.unit, XTRACT_UNIT_ANY_SQUARED, xtract_descriptor(vectors[i])->name);
    }
    for (i = 0; i < sizeof(in_hertz) / sizeof(in_hertz[0]); i++)
    {
        ASSERT_EQ_MSG(xtract_descriptor(in_hertz[i])->result.scalar.unit, XTRACT_HERTZ_SQUARED, xtract_descriptor(in_hertz[i])->name);
        ASSERT_EQ_MSG(xtract_descriptor(in_hertz[i])->result.scalar.min, 0.0, xtract_descriptor(in_hertz[i])->name);
        ASSERT_EQ_MSG(xtract_descriptor(in_hertz[i])->result.scalar.max, XTRACT_UNBOUNDED_MAX, xtract_descriptor(in_hertz[i])->name);
    }

    /* A standard deviation is in the unit its variance is the square of. */
    ASSERT_EQ(xtract_descriptor(XTRACT_STANDARD_DEVIATION)->argv[0].unit, XTRACT_UNIT_ANY_SQUARED);
    ASSERT_EQ(xtract_descriptor(XTRACT_STANDARD_DEVIATION)->result.scalar.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_MOVING_STANDARD_DEVIATION)->result.vector.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_STANDARD_DEVIATION)->argv[0].unit, XTRACT_HERTZ_SQUARED);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_STANDARD_DEVIATION)->result.scalar.unit, XTRACT_HERTZ);
}

UTEST(descriptors, scalar_result_ranges_are_ordered)
{
    /* No scalar feature should advertise a result_min above its result_max. */
    int f;
    for (f = 0; f < XTRACT_FEATURES; f++)
        if (xtract_descriptor(f)->is_scalar)
            ASSERT_LE(xtract_descriptor(f)->result.scalar.min, xtract_descriptor(f)->result.scalar.max);
}

UTEST(descriptors, audited_result_ranges_and_units)
{
    /* Representative features from the range/unit audit. */

    /* Tristimulus is an energy ratio in [0, 1], dimensionless. */
    CHECK_REL(xtract_descriptor(XTRACT_TRISTIMULUS_1)->result.scalar.min, 0.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_TRISTIMULUS_1)->result.scalar.max, 1.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_TRISTIMULUS_1)->result.scalar.unit, XTRACT_UNIT_NONE);

    /* Excess kurtosis is floored at -2. */
    CHECK_REL(xtract_descriptor(XTRACT_SPECTRAL_KURTOSIS)->result.scalar.min, -2.0, EPSILON);

    /* Crest factor max/mean is >= 1. */
    CHECK_REL(xtract_descriptor(XTRACT_CREST)->result.scalar.min, 1.0, EPSILON);

    /* Flatness in dB is <= 0 with no true floor. */
    CHECK_REL(xtract_descriptor(XTRACT_FLATNESS_DB)->result.scalar.max, 0.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_FLATNESS_DB)->result.scalar.unit, XTRACT_DECIBELS);

    /* Loudness and sharpness in the simplified forms of Peeters (2004) are
     * not calibrated to sones or acums. */
    ASSERT_EQ(xtract_descriptor(XTRACT_LOUDNESS)->result.scalar.unit, XTRACT_UNIT_NONE);
    ASSERT_EQ(xtract_descriptor(XTRACT_SHARPNESS)->result.scalar.unit, XTRACT_UNIT_NONE);

    /* Cepstral coefficients are dimensionless. */
    ASSERT_EQ(xtract_descriptor(XTRACT_LPCC)->result.vector.unit, XTRACT_UNIT_NONE);

    /* A Bark coefficient is a sum of the magnitudes in a band. */
    ASSERT_EQ(xtract_descriptor(XTRACT_BARK_COEFFICIENTS)->result.vector.unit, XTRACT_UNIT_ANY);
}

UTEST(descriptors, only_the_decibel_quantities_carry_the_decibel_unit)
{
    int f, i;

    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        const xtract_unit_t result_unit = xtract_descriptor(f)->is_scalar ? xtract_descriptor(f)->result.scalar.unit : xtract_descriptor(f)->result.vector.unit;
        const int gives_decibels = f == XTRACT_FLATNESS_DB || f == XTRACT_SMOOTHNESS;

        ASSERT_EQ_MSG(result_unit == XTRACT_DECIBELS, gives_decibels, xtract_descriptor(f)->name);
        for (i = 0; i < xtract_descriptor(f)->argc; i++)
        {
            const int takes_decibels = i == 0 && (f == XTRACT_TONALITY || f == XTRACT_IRREGULARITY_K);

            ASSERT_EQ_MSG(xtract_descriptor(f)->argv[i].unit == XTRACT_DECIBELS, takes_decibels, xtract_descriptor(f)->name);
        }
    }
}

UTEST(descriptors, a_result_has_one_unit_whatever_the_settings)
{
    ASSERT_EQ(xtract_descriptor(XTRACT_LNORM)->result.scalar.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_FLUX)->result.scalar.unit, XTRACT_UNIT_ANY);
    /* A product of the two series, in the square of their unit, and a coefficient */
    ASSERT_EQ(xtract_descriptor(XTRACT_CROSS_CORRELATION)->result.vector.unit, XTRACT_UNIT_ANY_SQUARED);
    ASSERT_EQ(xtract_descriptor(XTRACT_NORMALISED_CROSS_CORRELATION)->result.vector.unit, XTRACT_UNIT_NONE);
    /* The unit of a spectrum is that of its coefficients */
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM)->result.vector.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_MAGNITUDE_SPECTRUM)->result.vector.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_POWER_SPECTRUM)->result.vector.unit, XTRACT_UNIT_ANY_SQUARED);
    ASSERT_EQ(xtract_descriptor(XTRACT_LOG_SPECTRUM)->result.vector.unit, XTRACT_UNIT_NONE);
    ASSERT_EQ(xtract_descriptor(XTRACT_PHASE_SPECTRUM)->result.vector.unit, XTRACT_RADIANS);
    ASSERT_EQ(xtract_descriptor(XTRACT_LOG)->result.vector.unit, XTRACT_UNIT_NONE);
}

UTEST(descriptors, a_ratio_or_a_count_has_no_unit_and_its_arguments_have_theirs)
{
    int i;

    ASSERT_EQ(xtract_descriptor(XTRACT_SKEWNESS)->result.scalar.unit, XTRACT_UNIT_NONE);
    ASSERT_EQ(xtract_descriptor(XTRACT_KURTOSIS)->result.scalar.unit, XTRACT_UNIT_NONE);
    ASSERT_EQ(xtract_descriptor(XTRACT_NONZERO_COUNT)->result.scalar.unit, XTRACT_UNIT_NONE);
    /* Crossings for each sample: the feature takes no sample rate. */
    ASSERT_EQ(xtract_descriptor(XTRACT_ZCR)->result.scalar.unit, XTRACT_UNIT_NONE);

    /* A standard deviation. */
    ASSERT_EQ(xtract_descriptor(XTRACT_SKEWNESS)->argv[0].unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_KURTOSIS)->argv[0].unit, XTRACT_UNIT_ANY);

    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_SKEWNESS)->argv[0].unit, XTRACT_HERTZ);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_KURTOSIS)->argv[0].unit, XTRACT_HERTZ);

    /* A maximum and a mean. */
    for (i = 0; i < 2; i++)
        ASSERT_EQ(xtract_descriptor(XTRACT_CREST)->argv[i].unit, XTRACT_UNIT_ANY);

    /* A slope of amplitude over frequency, divided by the sum of the amplitudes. */
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_SLOPE)->result.scalar.unit, XTRACT_PER_HERTZ);
}

UTEST(descriptors, data_has_no_unit_exactly_when_every_feature_that_gives_it_has_none)
{
    int f, q, p, checked = 0;

    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);
        int unitless = 1;

        for (q = 0; q < d->data.accept_count; q++)
        {
            const xtract_quantity_t *quantity = d->data.accepts[q];

            for (p = 0; p < quantity->provider_count; p++)
            {
                const xtract_function_descriptor_t *provider = xtract_descriptor(quantity->providers[p].feature);
                const xtract_unit_t unit = provider->is_scalar ? provider->result.scalar.unit : provider->result.vector.unit;

                unitless = unitless && unit == XTRACT_UNIT_NONE;
            }
        }
        if (d->data.accept_count == 0)
            continue;
        ASSERT_EQ_MSG(d->data.unit == XTRACT_UNIT_NONE, unitless, d->name);
        checked++;
    }
    ASSERT_GT(checked, 50);
}

UTEST(descriptors, an_argument_has_the_unit_of_the_value_it_takes)
{
    /* A median or a threshold of the data. */
    static const int unit_of_the_data[] = {
        XTRACT_MEDIAN_ABSOLUTE_DEVIATION, XTRACT_LEMPEL_ZIV_COMPLEXITY, XTRACT_LOWEST_VALUE};
    /* A spectral standard deviation. */
    static const int hertz[] = {XTRACT_SPECTRAL_SKEWNESS, XTRACT_SPECTRAL_KURTOSIS};
    /* A flatness from 0 to 1, a filterbank or a kernel. */
    static const int no_unit[] = {
        XTRACT_FLATNESS_DB, XTRACT_FILTERBANK_CEPSTRUM, XTRACT_FILTERBANK_ENERGIES, XTRACT_LOG_FILTERBANK_ENERGIES,
        XTRACT_FILTERBANK_ENTROPIES, XTRACT_SPECTRAL_SUBBAND_CENTROIDS, XTRACT_CQT};
    size_t i;

    for (i = 0; i < sizeof(unit_of_the_data) / sizeof(unit_of_the_data[0]); i++)
        ASSERT_EQ_MSG(xtract_descriptor(unit_of_the_data[i])->argv[0].unit, XTRACT_UNIT_ANY, xtract_descriptor(unit_of_the_data[i])->name);
    for (i = 0; i < sizeof(hertz) / sizeof(hertz[0]); i++)
        ASSERT_EQ_MSG(xtract_descriptor(hertz[i])->argv[0].unit, XTRACT_HERTZ, xtract_descriptor(hertz[i])->name);
    for (i = 0; i < sizeof(no_unit) / sizeof(no_unit[0]); i++)
        ASSERT_EQ_MSG(xtract_descriptor(no_unit[i])->argv[0].unit, XTRACT_UNIT_NONE, xtract_descriptor(no_unit[i])->name);

    ASSERT_EQ(xtract_descriptor(XTRACT_FILTERBANK_ENERGIES)->result.vector.unit, XTRACT_UNIT_ANY);
    /* The log of a band energy is a natural logarithm. */
    ASSERT_EQ(xtract_descriptor(XTRACT_LOG_FILTERBANK_ENERGIES)->result.vector.unit, XTRACT_UNIT_NONE);
}

UTEST(descriptors, irregularity_k_takes_the_smoothness_and_no_data)
{
    ASSERT_EQ(xtract_descriptor(XTRACT_IRREGULARITY_K)->data.format, XTRACT_NO_DATA);
    ASSERT_EQ(xtract_descriptor(XTRACT_IRREGULARITY_K)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_IRREGULARITY_K)->argv[0].type, XTRACT_FLOAT);
    ASSERT_EQ(xtract_descriptor(XTRACT_IRREGULARITY_K)->argv[0].accepts->providers[0].feature, XTRACT_SMOOTHNESS);
    ASSERT_EQ(xtract_descriptor(XTRACT_IRREGULARITY_K)->argv[0].unit, xtract_descriptor(XTRACT_SMOOTHNESS)->result.scalar.unit);
    ASSERT_EQ(xtract_descriptor(XTRACT_IRREGULARITY_K)->argv[0].min, 0.0);
    ASSERT_EQ(xtract_descriptor(XTRACT_IRREGULARITY_K)->argv[0].max, XTRACT_UNBOUNDED_MAX);
    ASSERT_EQ(xtract_descriptor(XTRACT_IRREGULARITY_K)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_IRREGULARITY_K)->result.scalar.unit, XTRACT_UNIT_NONE);
    ASSERT_EQ(xtract_descriptor(XTRACT_IRREGULARITY_K)->result.scalar.min, XTRACT_UNBOUNDED_MIN);
    ASSERT_EQ(xtract_descriptor(XTRACT_IRREGULARITY_K)->result.scalar.max, XTRACT_UNBOUNDED_MAX);
}

UTEST(descriptors, autocorrelation_fft_and_difference_vector_give_a_series)
{
    ASSERT_EQ(xtract_descriptor(XTRACT_AUTOCORRELATION_FFT)->result.vector.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_AUTOCORRELATION_FFT)->result.vector.unit, xtract_descriptor(XTRACT_AUTOCORRELATION)->result.vector.unit);
    ASSERT_EQ(xtract_descriptor(XTRACT_DIFFERENCE_VECTOR)->result.vector.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_DIFFERENCE_VECTOR)->result.vector.unit, XTRACT_UNIT_ANY);
}

UTEST(descriptors, argv_ranges_match_the_functions)
{
    int i;

    CHECK_REL(xtract_descriptor(XTRACT_ROLLOFF)->argv[0].min, 0.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_ROLLOFF)->argv[0].max, XTRACT_UNBOUNDED_MAX);
    ASSERT_EQ(xtract_descriptor(XTRACT_ROLLOFF)->argv[0].unit, XTRACT_HERTZ);
    CHECK_REL(xtract_descriptor(XTRACT_ROLLOFF)->argv[1].min, 0.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_ROLLOFF)->argv[1].max, 100.0, EPSILON);

    ASSERT_EQ(xtract_descriptor(XTRACT_SKEWNESS)->argv[0].min, 0.0);
    ASSERT_EQ(xtract_descriptor(XTRACT_SKEWNESS)->argv[0].max, XTRACT_UNBOUNDED_MAX);
    ASSERT_EQ(xtract_descriptor(XTRACT_KURTOSIS)->argv[0].min, 0.0);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_SKEWNESS)->argv[0].min, 0.0);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_KURTOSIS)->argv[0].min, 0.0);
    ASSERT_EQ(xtract_descriptor(XTRACT_TONALITY)->argv[0].min, XTRACT_UNBOUNDED_MIN);
    ASSERT_EQ(xtract_descriptor(XTRACT_TONALITY)->argv[0].max, 0.0);
    ASSERT_STREQ(xtract_descriptor(XTRACT_QUANTISE)->relation, "upper >= lower");
    ASSERT_EQ(xtract_descriptor(XTRACT_CREST)->argv[0].min, 0.0);
    ASSERT_EQ(xtract_descriptor(XTRACT_CREST)->argv[1].min, 0.0);
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->argv[0].max, XTRACT_UNBOUNDED_MAX);

    ASSERT_EQ(xtract_descriptor(XTRACT_F0)->argv[0].min, 0.0);
    ASSERT_STREQ(xtract_descriptor(XTRACT_F0)->relation, "sample_rate > 0.0");
    ASSERT_EQ(xtract_descriptor(XTRACT_MCLEOD_F0)->argv[0].min, 0.0);
    CHECK_REL(xtract_descriptor(XTRACT_MIDICENT)->argv[0].min, 0.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_MIDICENT)->argv[0].max, XTRACT_UNBOUNDED_MAX);
    ASSERT_EQ(xtract_descriptor(XTRACT_MIDICENT)->argv[0].unit, XTRACT_HERTZ);
    ASSERT_EQ(xtract_descriptor(XTRACT_MIDICENT)->data.format, XTRACT_NO_DATA);
    ASSERT_EQ(xtract_descriptor(XTRACT_MIDICENT)->data.unit, XTRACT_UNIT_NONE);

    ASSERT_EQ(xtract_descriptor(XTRACT_TRISTIMULUS_1)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_TRISTIMULUS_2)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_TRISTIMULUS_3)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_ODD_EVEN_RATIO)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_TRISTIMULUS_1)->data.format, XTRACT_SPECTRAL_HARMONICS);
    ASSERT_EQ(xtract_descriptor(XTRACT_TRISTIMULUS_2)->data.format, XTRACT_SPECTRAL_HARMONICS);
    ASSERT_EQ(xtract_descriptor(XTRACT_TRISTIMULUS_3)->data.format, XTRACT_SPECTRAL_HARMONICS);
    ASSERT_EQ(xtract_descriptor(XTRACT_ODD_EVEN_RATIO)->data.format, XTRACT_SPECTRAL_HARMONICS);
    ASSERT_EQ(xtract_descriptor(XTRACT_ODD_EVEN_RATIO)->data.unit, xtract_descriptor(XTRACT_TRISTIMULUS_1)->data.unit);
    ASSERT_EQ(xtract_descriptor(XTRACT_ODD_EVEN_RATIO)->result.scalar.min, 0.0);
    ASSERT_EQ(xtract_descriptor(XTRACT_ODD_EVEN_RATIO)->result.scalar.max, XTRACT_UNBOUNDED_MAX);

    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM)->argc, 0);
    for (i = 0; i < 4; i++)
    {
        const xtract_function_descriptor_t *derived = xtract_descriptor(XTRACT_MAGNITUDE_SPECTRUM + i);

        ASSERT_EQ_MSG(derived->argc, 1, derived->name);
        ASSERT_EQ_MSG(derived->argv[0].min, 0.0, derived->name);
        ASSERT_STREQ(derived->relation, "bin_spacing > 0.0");
        ASSERT_EQ_MSG(derived->argv[0].max, XTRACT_UNBOUNDED_MAX, derived->name);
        ASSERT_EQ_MSG(derived->argv[0].data_property, XTRACT_PROPERTY_BIN_SPACING, derived->name);
    }

    CHECK_REL(xtract_descriptor(XTRACT_SUBBANDS)->argv[0].max, (double)(XTRACT_FEATURES - 1), EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_SUBBANDS)->argv[2].max, (double)XTRACT_LINEAR_SUBBANDS, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_VARIANCE)->argc, 0);

    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_VARIANCE)->data.format, XTRACT_SPECTRAL);
    ASSERT_EQ(xtract_descriptor(XTRACT_HPS)->data.format, XTRACT_SPECTRAL);
}

UTEST(descriptors, harmonic_spectrum_takes_a_spectrum_and_gives_one)
{
    ASSERT_EQ(xtract_descriptor(XTRACT_HARMONIC_SPECTRUM)->data.format, XTRACT_SPECTRAL);
    ASSERT_EQ(xtract_descriptor(XTRACT_HARMONIC_SPECTRUM)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_HARMONIC_SPECTRUM)->result.vector.format, XTRACT_SPECTRAL);
    ASSERT_EQ(xtract_descriptor(XTRACT_HARMONIC_SPECTRUM)->result.vector.unit, XTRACT_UNIT_ANY);
}

UTEST(descriptors, noisiness_takes_a_power_spectrum_a_fundamental_a_threshold_and_a_half_width)
{
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->data.format, XTRACT_SPECTRAL);
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->data.accept_count, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->data.accepts[0]->providers[0].feature, XTRACT_POWER_SPECTRUM);
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->argc, 3);
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->argv[0].min, 0.0);
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->argv[0].unit, XTRACT_HERTZ);
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->argv[0].accepts->providers[0].feature, XTRACT_FAILSAFE_F0);
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->argv[1].min, 0.0);
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->argv[1].max, 1.0);
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->argv[1].unit, XTRACT_UNIT_NONE);
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->argv[2].min, 0.0);
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->argv[2].max, (double)XTRACT_MAX_LENGTH);
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->argv[2].default_value, 2.0);
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->argv[2].is_whole, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->argv[2].unit, XTRACT_BINS);
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->result.scalar.max, XTRACT_UNBOUNDED_MAX);
}

UTEST(descriptors, appended_features_are_fully_described)
{
    int f, i;

    ASSERT_EQ(xtract_descriptor(XTRACT_PEAK)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_PEAK)->argv[0].type, XTRACT_FLOAT);
    ASSERT_EQ(xtract_descriptor(XTRACT_PEAK)->data.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_PEAK)->result.scalar.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_PEAK)->is_delta, XTRACT_FALSE);
    ASSERT_TRUE(xtract_descriptor(XTRACT_PEAK)->name[0] != 0);

    ASSERT_EQ(xtract_descriptor(XTRACT_FILTERBANK_ENTROPIES)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_FILTERBANK_ENTROPIES)->argv[0].type, XTRACT_FILTERBANK);
    ASSERT_EQ(xtract_descriptor(XTRACT_FILTERBANK_ENTROPIES)->argv[0].builder_count, 1);
    ASSERT_STREQ(xtract_descriptor(XTRACT_FILTERBANK_ENTROPIES)->argv[0].builders[0]->name, "init_mel_filterbank");
    ASSERT_EQ(xtract_descriptor(XTRACT_FILTERBANK_ENTROPIES)->data.format, XTRACT_SPECTRAL_COMPLEX);
    ASSERT_EQ(xtract_descriptor(XTRACT_FILTERBANK_ENTROPIES)->result.vector.format, XTRACT_FILTERBANK_COEFFS);
    ASSERT_EQ(xtract_descriptor(XTRACT_FILTERBANK_ENTROPIES)->result.vector.unit, XTRACT_UNIT_NONE);
    ASSERT_EQ(xtract_descriptor(XTRACT_FILTERBANK_ENTROPIES)->sources[0].year, 2006);

    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_SUBBAND_CENTROIDS)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_SUBBAND_CENTROIDS)->argv[0].type, XTRACT_FILTERBANK);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_SUBBAND_CENTROIDS)->argv[0].builder_count, 1);
    ASSERT_STREQ(xtract_descriptor(XTRACT_SPECTRAL_SUBBAND_CENTROIDS)->argv[0].builders[0]->name, "init_mel_filterbank");
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_SUBBAND_CENTROIDS)->data.format, XTRACT_SPECTRAL);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_SUBBAND_CENTROIDS)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_SUBBAND_CENTROIDS)->result.vector.format, XTRACT_FILTERBANK_COEFFS);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_SUBBAND_CENTROIDS)->result.vector.unit, XTRACT_HERTZ);

    for (f = XTRACT_MOVING_SUM; f <= XTRACT_MOVING_MIN; f++)
    {
        ASSERT_EQ_MSG(xtract_descriptor(f)->argc, 1, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->argv[0].type, XTRACT_INT, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->argv[0].max, (double)XTRACT_MAX_LENGTH, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.format, XTRACT_ARBITRARY_SERIES, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.unit, XTRACT_UNIT_ANY, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->result.vector.format, XTRACT_ARBITRARY_SERIES, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->result.vector.unit, f == XTRACT_MOVING_VARIANCE ? XTRACT_UNIT_ANY_SQUARED : XTRACT_UNIT_ANY,
                      xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->is_delta, XTRACT_FALSE, xtract_descriptor(f)->name);
        ASSERT_TRUE_MSG(xtract_descriptor(f)->name[0] != 0, "moving feature without a name");
    }
    CHECK_REL(xtract_descriptor(XTRACT_MOVING_SUM)->argv[0].min, 1.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_MOVING_AVERAGE)->argv[0].min, 1.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_MOVING_VARIANCE)->argv[0].min, 2.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_MOVING_STANDARD_DEVIATION)->argv[0].min, 2.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_MOVING_MAX)->argv[0].min, 1.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_MOVING_MIN)->argv[0].min, 1.0, EPSILON);

    for (f = XTRACT_EWMA_AVERAGE; f <= XTRACT_EWMA_VARIANCE; f++)
    {
        ASSERT_EQ_MSG(xtract_descriptor(f)->argc, 1, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->argv[0].type, XTRACT_FLOAT, xtract_descriptor(f)->name);
        CHECK_NEAR(xtract_descriptor(f)->argv[0].min, 0.0, EPSILON);
        CHECK_REL(xtract_descriptor(f)->argv[0].max, 1.0, EPSILON);
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.format, XTRACT_ARBITRARY_SERIES, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.unit, XTRACT_UNIT_ANY, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->result.vector.format, XTRACT_ARBITRARY_SERIES, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->result.vector.unit, f == XTRACT_EWMA_VARIANCE ? XTRACT_UNIT_ANY_SQUARED : XTRACT_UNIT_ANY,
                      xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->is_delta, XTRACT_FALSE, xtract_descriptor(f)->name);
        ASSERT_TRUE_MSG(xtract_descriptor(f)->name[0] != 0, "ewma feature without a name");
    }

    ASSERT_EQ(xtract_descriptor(XTRACT_MEDIAN)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_MEDIAN)->data.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_MEDIAN)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_MEDIAN)->result.scalar.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_MEDIAN)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_MEDIAN_ABSOLUTE_DEVIATION)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_MEDIAN_ABSOLUTE_DEVIATION)->argv[0].type, XTRACT_FLOAT);
    ASSERT_EQ(xtract_descriptor(XTRACT_MEDIAN_ABSOLUTE_DEVIATION)->argv[0].accepts->providers[0].feature, XTRACT_MEDIAN);
    ASSERT_EQ(xtract_descriptor(XTRACT_MEDIAN_ABSOLUTE_DEVIATION)->data.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_MEDIAN_ABSOLUTE_DEVIATION)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_MEDIAN_ABSOLUTE_DEVIATION)->result.scalar.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_MEDIAN_ABSOLUTE_DEVIATION)->is_delta, XTRACT_FALSE);

    for (f = XTRACT_HJORTH_ACTIVITY; f <= XTRACT_HJORTH_COMPLEXITY; f++)
    {
        ASSERT_EQ_MSG(xtract_descriptor(f)->argc, 0, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.format, XTRACT_ARBITRARY_SERIES, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.unit, XTRACT_UNIT_ANY, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->is_delta, XTRACT_FALSE, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->sources[0].year, 1970, xtract_descriptor(f)->name);
        CHECK_NEAR(xtract_descriptor(f)->result.scalar.min, 0.0, EPSILON);
    }
    ASSERT_EQ(xtract_descriptor(XTRACT_HJORTH_ACTIVITY)->result.scalar.unit, XTRACT_UNIT_ANY_SQUARED);
    ASSERT_EQ(xtract_descriptor(XTRACT_HJORTH_MOBILITY)->result.scalar.unit, XTRACT_RADIANS);
    ASSERT_EQ(xtract_descriptor(XTRACT_HJORTH_COMPLEXITY)->result.scalar.unit, XTRACT_UNIT_NONE);

    ASSERT_EQ(xtract_descriptor(XTRACT_TIME_REVERSAL_ASYMMETRY)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_TIME_REVERSAL_ASYMMETRY)->argv[0].type, XTRACT_INT);
    CHECK_REL(xtract_descriptor(XTRACT_TIME_REVERSAL_ASYMMETRY)->argv[0].min, 1.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_TIME_REVERSAL_ASYMMETRY)->argv[0].max, (double)XTRACT_MAX_LENGTH);
    ASSERT_EQ(xtract_descriptor(XTRACT_TIME_REVERSAL_ASYMMETRY)->data.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_TIME_REVERSAL_ASYMMETRY)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_TIME_REVERSAL_ASYMMETRY)->result.scalar.unit, XTRACT_UNIT_ANY_CUBED);
    ASSERT_EQ(xtract_descriptor(XTRACT_TIME_REVERSAL_ASYMMETRY)->is_delta, XTRACT_FALSE);

    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_ENTROPY)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_ENTROPY)->data.format, XTRACT_SPECTRAL_MAGNITUDES);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_ENTROPY)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_ENTROPY)->result.scalar.unit, XTRACT_UNIT_NONE);
    CHECK_NEAR(xtract_descriptor(XTRACT_SPECTRAL_ENTROPY)->result.scalar.min, 0.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_SPECTRAL_ENTROPY)->result.scalar.max, 1.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_ENTROPY)->is_delta, XTRACT_FALSE);

    for (f = XTRACT_PETROSIAN_FRACTAL_DIMENSION; f <= XTRACT_HIGUCHI_FRACTAL_DIMENSION; f++)
    {
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.format, XTRACT_ARBITRARY_SERIES, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.unit, XTRACT_UNIT_ANY, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->result.scalar.unit, XTRACT_UNIT_NONE, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->is_delta, XTRACT_FALSE, xtract_descriptor(f)->name);
        ASSERT_TRUE_MSG(xtract_descriptor(f)->sources[0].year != 0, xtract_descriptor(f)->name);
    }
    ASSERT_EQ(xtract_descriptor(XTRACT_PETROSIAN_FRACTAL_DIMENSION)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_KATZ_FRACTAL_DIMENSION)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_HIGUCHI_FRACTAL_DIMENSION)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_HIGUCHI_FRACTAL_DIMENSION)->argv[0].type, XTRACT_INT);
    CHECK_REL(xtract_descriptor(XTRACT_HIGUCHI_FRACTAL_DIMENSION)->argv[0].min, 2.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_HIGUCHI_FRACTAL_DIMENSION)->argv[0].default_value, 10.0, EPSILON);

    ASSERT_EQ(xtract_descriptor(XTRACT_PERMUTATION_ENTROPY)->argc, 2);
    ASSERT_EQ(xtract_descriptor(XTRACT_PERMUTATION_ENTROPY)->argv[0].type, XTRACT_INT);
    CHECK_REL(xtract_descriptor(XTRACT_PERMUTATION_ENTROPY)->argv[0].min, 2.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_PERMUTATION_ENTROPY)->argv[0].max, 8.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_PERMUTATION_ENTROPY)->argv[0].default_value, 3.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_PERMUTATION_ENTROPY)->argv[1].min, 1.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_PERMUTATION_ENTROPY)->argv[1].max, (double)XTRACT_MAX_LENGTH);
    CHECK_REL(xtract_descriptor(XTRACT_PERMUTATION_ENTROPY)->argv[1].default_value, 1.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_PERMUTATION_ENTROPY)->data.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_PERMUTATION_ENTROPY)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_PERMUTATION_ENTROPY)->result.scalar.unit, XTRACT_UNIT_NONE);
    CHECK_NEAR(xtract_descriptor(XTRACT_PERMUTATION_ENTROPY)->result.scalar.min, 0.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_PERMUTATION_ENTROPY)->result.scalar.max, 1.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_PERMUTATION_ENTROPY)->is_delta, XTRACT_FALSE);

    ASSERT_EQ(xtract_descriptor(XTRACT_LEMPEL_ZIV_COMPLEXITY)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_LEMPEL_ZIV_COMPLEXITY)->argv[0].type, XTRACT_FLOAT);
    ASSERT_EQ(xtract_descriptor(XTRACT_LEMPEL_ZIV_COMPLEXITY)->argv[0].accepts->providers[0].feature, XTRACT_MEAN);
    ASSERT_EQ(xtract_descriptor(XTRACT_LEMPEL_ZIV_COMPLEXITY)->data.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_LEMPEL_ZIV_COMPLEXITY)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_LEMPEL_ZIV_COMPLEXITY)->result.scalar.unit, XTRACT_UNIT_NONE);
    CHECK_NEAR(xtract_descriptor(XTRACT_LEMPEL_ZIV_COMPLEXITY)->result.scalar.min, 0.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_LEMPEL_ZIV_COMPLEXITY)->is_delta, XTRACT_FALSE);

    for (f = XTRACT_SAMPLE_ENTROPY; f <= XTRACT_APPROXIMATE_ENTROPY; f++)
    {
        ASSERT_EQ_MSG(xtract_descriptor(f)->argc, 2, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->argv[0].type, XTRACT_FLOAT, xtract_descriptor(f)->name);
        CHECK_REL(xtract_descriptor(f)->argv[0].min, 1.0, EPSILON);
        CHECK_REL(xtract_descriptor(f)->argv[0].default_value, 2.0, EPSILON);
        CHECK_NEAR(xtract_descriptor(f)->argv[1].min, 0.0, EPSILON);
        ASSERT_EQ_MSG(xtract_descriptor(f)->argv[1].max, XTRACT_UNBOUNDED_MAX, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->argv[1].unit, XTRACT_UNIT_ANY, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.format, XTRACT_ARBITRARY_SERIES, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.unit, XTRACT_UNIT_ANY, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->result.scalar.unit, XTRACT_UNIT_NONE, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->is_delta, XTRACT_FALSE, xtract_descriptor(f)->name);
    }
    CHECK_NEAR(xtract_descriptor(XTRACT_SAMPLE_ENTROPY)->result.scalar.min, 0.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_APPROXIMATE_ENTROPY)->result.scalar.min, XTRACT_UNBOUNDED_MIN);

    for (f = XTRACT_PERIODICITY; f <= XTRACT_SIGNAL_CONFIDENCE; f++)
    {
        ASSERT_EQ_MSG(xtract_descriptor(f)->argc, 0, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.unit, XTRACT_UNIT_ANY, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->result.scalar.unit, XTRACT_UNIT_NONE, xtract_descriptor(f)->name);
        CHECK_NEAR(xtract_descriptor(f)->result.scalar.min, 0.0, EPSILON);
        CHECK_REL(xtract_descriptor(f)->result.scalar.max, 1.0, EPSILON);
        ASSERT_EQ_MSG(xtract_descriptor(f)->is_delta, XTRACT_FALSE, xtract_descriptor(f)->name);
    }
    ASSERT_EQ(xtract_descriptor(XTRACT_PERIODICITY)->data.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_SIGNAL_CONFIDENCE)->data.format, XTRACT_AUDIO_SAMPLES);

    ASSERT_EQ(xtract_descriptor(XTRACT_ATTACK_TIME)->argc, 3);
    CHECK_REL(xtract_descriptor(XTRACT_ATTACK_TIME)->argv[1].default_value, 0.2, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_ATTACK_TIME)->argv[2].default_value, 0.9, EPSILON);
    CHECK_NEAR(xtract_descriptor(XTRACT_ATTACK_TIME)->argv[2].min, 0.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_ATTACK_TIME)->argv[2].max, 1.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_DECAY_TIME)->argc, 2);
    ASSERT_EQ(xtract_descriptor(XTRACT_DECAY_RATE)->argc, 2);
    CHECK_REL(xtract_descriptor(XTRACT_DECAY_TIME)->argv[1].default_value, 0.4, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_DECAY_RATE)->argv[1].default_value, 0.4, EPSILON);
    for (f = XTRACT_ATTACK_TIME; f <= XTRACT_DECAY_TIME; f++)
    {
        ASSERT_EQ_MSG(xtract_descriptor(f)->result.scalar.unit, XTRACT_SECONDS, xtract_descriptor(f)->name);
        CHECK_NEAR(xtract_descriptor(f)->result.scalar.min, 0.0, EPSILON);
    }
    ASSERT_EQ(xtract_descriptor(XTRACT_DECAY_RATE)->result.scalar.unit, XTRACT_PER_SECOND);
    ASSERT_EQ(xtract_descriptor(XTRACT_DECAY_RATE)->result.scalar.min, XTRACT_UNBOUNDED_MIN);
    for (i = 0; i < 3; i++)
    {
        f = i == 0 ? XTRACT_ATTACK_TIME : i == 1 ? XTRACT_DECAY_TIME
                                                 : XTRACT_DECAY_RATE;
        ASSERT_EQ_MSG(xtract_descriptor(f)->argv[0].type, XTRACT_FLOAT, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->argv[0].unit, XTRACT_HERTZ, xtract_descriptor(f)->name);
        CHECK_NEAR(xtract_descriptor(f)->argv[1].min, 0.0, EPSILON);
        CHECK_REL(xtract_descriptor(f)->argv[1].max, 1.0, EPSILON);
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.format, XTRACT_ARBITRARY_SERIES, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.unit, XTRACT_UNIT_ANY, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->is_scalar, XTRACT_TRUE, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->is_delta, XTRACT_FALSE, xtract_descriptor(f)->name);
    }

    for (f = XTRACT_TEMPORAL_CENTROID; f <= XTRACT_PEAK_ASYMMETRY; f++)
    {
        ASSERT_EQ_MSG(xtract_descriptor(f)->argc, 0, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.format, XTRACT_ARBITRARY_SERIES, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.unit, XTRACT_UNIT_ANY, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->result.scalar.unit, XTRACT_UNIT_NONE, xtract_descriptor(f)->name);
        CHECK_NEAR(xtract_descriptor(f)->result.scalar.min, 0.0, EPSILON);
        ASSERT_EQ_MSG(xtract_descriptor(f)->is_scalar, XTRACT_TRUE, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->is_delta, XTRACT_FALSE, xtract_descriptor(f)->name);
    }
    for (f = XTRACT_TEMPORAL_CENTROID; f <= XTRACT_MIN_POSITION; f++)
        CHECK_REL(xtract_descriptor(f)->result.scalar.max, 1.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_PEAK_ASYMMETRY)->result.scalar.max, XTRACT_UNBOUNDED_MAX);

    ASSERT_EQ(xtract_descriptor(XTRACT_CROSS_CORRELATION)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_NORMALISED_CROSS_CORRELATION)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_NORMALISED_CROSS_CORRELATION)->data.format, XTRACT_SUBFRAMES);
    ASSERT_EQ(xtract_descriptor(XTRACT_CROSS_CORRELATION)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_CROSS_CORRELATION)->result.vector.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_CROSS_CORRELATION)->result.vector.unit, XTRACT_UNIT_ANY_SQUARED);
    ASSERT_EQ(xtract_descriptor(XTRACT_CROSS_CORRELATION_LAG)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_CROSS_CORRELATION_LAG)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_CROSS_CORRELATION_LAG)->result.scalar.unit, XTRACT_UNIT_NONE);
    ASSERT_EQ(xtract_descriptor(XTRACT_CROSS_CORRELATION_LAG)->result.scalar.min, XTRACT_UNBOUNDED_MIN);
    for (f = XTRACT_CROSS_CORRELATION; f <= XTRACT_MODIFIED_KULLBACK_LEIBLER; f++)
    {
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.format, XTRACT_SUBFRAMES, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.unit, XTRACT_UNIT_ANY, xtract_descriptor(f)->name);
    }
    ASSERT_EQ(xtract_descriptor(XTRACT_CROSS_CORRELATION)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_CROSS_CORRELATION_LAG)->is_delta, XTRACT_FALSE);

    ASSERT_STREQ(xtract_descriptor(XTRACT_PEARSON_CORRELATION)->name, "pearson_correlation");
    ASSERT_EQ(xtract_descriptor(XTRACT_PEARSON_CORRELATION)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_PEARSON_CORRELATION)->data.format, XTRACT_SUBFRAMES);
    ASSERT_EQ(xtract_descriptor(XTRACT_PEARSON_CORRELATION)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_PEARSON_CORRELATION)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_PEARSON_CORRELATION)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_PEARSON_CORRELATION)->result.scalar.unit, XTRACT_UNIT_NONE);
    CHECK_REL(xtract_descriptor(XTRACT_PEARSON_CORRELATION)->result.scalar.min, -1.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_PEARSON_CORRELATION)->result.scalar.max, 1.0, EPSILON);

    ASSERT_STREQ(xtract_descriptor(XTRACT_COVARIANCE_MATRIX)->name, "covariance_matrix");
    ASSERT_EQ(xtract_descriptor(XTRACT_COVARIANCE_MATRIX)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_COVARIANCE_MATRIX)->argv[0].type, XTRACT_INT);
    CHECK_REL(xtract_descriptor(XTRACT_COVARIANCE_MATRIX)->argv[0].min, 1.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_COVARIANCE_MATRIX)->argv[0].max, (double)XTRACT_MAX_LENGTH);
    ASSERT_EQ(xtract_descriptor(XTRACT_COVARIANCE_MATRIX)->data.format, XTRACT_CHANNELS);
    ASSERT_EQ(xtract_descriptor(XTRACT_COVARIANCE_MATRIX)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_COVARIANCE_MATRIX)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_COVARIANCE_MATRIX)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_COVARIANCE_MATRIX)->result.vector.format, XTRACT_SQUARE_MATRIX);
    ASSERT_EQ(xtract_descriptor(XTRACT_COVARIANCE_MATRIX)->result.vector.unit, XTRACT_UNIT_ANY_SQUARED);

    ASSERT_STREQ(xtract_descriptor(XTRACT_CORRELATION_MATRIX)->name, "correlation_matrix");
    ASSERT_EQ(xtract_descriptor(XTRACT_CORRELATION_MATRIX)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_CORRELATION_MATRIX)->data.format, XTRACT_SQUARE_MATRIX);
    ASSERT_EQ(xtract_descriptor(XTRACT_CORRELATION_MATRIX)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_CORRELATION_MATRIX)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_CORRELATION_MATRIX)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_CORRELATION_MATRIX)->result.vector.format, XTRACT_SQUARE_MATRIX);
    ASSERT_EQ(xtract_descriptor(XTRACT_CORRELATION_MATRIX)->result.vector.unit, XTRACT_UNIT_NONE);

    ASSERT_STREQ(xtract_descriptor(XTRACT_AVERAGE_CORRELATION)->name, "average_correlation");
    ASSERT_EQ(xtract_descriptor(XTRACT_AVERAGE_CORRELATION)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_AVERAGE_CORRELATION)->data.format, XTRACT_SQUARE_MATRIX);
    ASSERT_EQ(xtract_descriptor(XTRACT_AVERAGE_CORRELATION)->data.unit, XTRACT_UNIT_NONE);
    ASSERT_EQ(xtract_descriptor(XTRACT_AVERAGE_CORRELATION)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_AVERAGE_CORRELATION)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_AVERAGE_CORRELATION)->result.scalar.unit, XTRACT_UNIT_NONE);
    CHECK_REL(xtract_descriptor(XTRACT_AVERAGE_CORRELATION)->result.scalar.min, -1.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_AVERAGE_CORRELATION)->result.scalar.max, 1.0, EPSILON);

    ASSERT_STREQ(xtract_descriptor(XTRACT_PRINCIPAL_VARIANCES)->name, "principal_variances");
    ASSERT_EQ(xtract_descriptor(XTRACT_PRINCIPAL_VARIANCES)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_PRINCIPAL_VARIANCES)->data.format, XTRACT_SQUARE_MATRIX);
    ASSERT_EQ(xtract_descriptor(XTRACT_PRINCIPAL_VARIANCES)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_PRINCIPAL_VARIANCES)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_PRINCIPAL_VARIANCES)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_PRINCIPAL_VARIANCES)->result.vector.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_PRINCIPAL_VARIANCES)->result.vector.unit, XTRACT_UNIT_ANY);

    ASSERT_STREQ(xtract_descriptor(XTRACT_COHERENCE)->name, "coherence");
    ASSERT_EQ(xtract_descriptor(XTRACT_COHERENCE)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_COHERENCE)->argv[0].type, XTRACT_INT);
    CHECK_REL(xtract_descriptor(XTRACT_COHERENCE)->argv[0].min, 2.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_COHERENCE)->argv[0].max, (double)XTRACT_MAX_LENGTH);
    CHECK_REL(xtract_descriptor(XTRACT_COHERENCE)->argv[0].default_value, 256.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_COHERENCE)->data.format, XTRACT_SUBFRAMES);
    ASSERT_EQ(xtract_descriptor(XTRACT_COHERENCE)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_COHERENCE)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_COHERENCE)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_COHERENCE)->result.vector.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_COHERENCE)->result.vector.unit, XTRACT_UNIT_NONE);

    ASSERT_STREQ(xtract_descriptor(XTRACT_WELCH_SPECTRUM)->name, "welch_spectrum");
    ASSERT_EQ(xtract_descriptor(XTRACT_WELCH_SPECTRUM)->argc, 2);
    ASSERT_EQ(xtract_descriptor(XTRACT_WELCH_SPECTRUM)->argv[0].type, XTRACT_FLOAT);
    ASSERT_EQ(xtract_descriptor(XTRACT_WELCH_SPECTRUM)->argv[0].is_whole, XTRACT_TRUE);
    CHECK_REL(xtract_descriptor(XTRACT_WELCH_SPECTRUM)->argv[0].min, 2.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_WELCH_SPECTRUM)->argv[0].default_value, 256.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_WELCH_SPECTRUM)->argv[1].kind, XTRACT_ARGUMENT_PROPERTY);
    ASSERT_EQ(xtract_descriptor(XTRACT_WELCH_SPECTRUM)->argv[1].unit, XTRACT_HERTZ);
    ASSERT_EQ(xtract_descriptor(XTRACT_WELCH_SPECTRUM)->data.format, XTRACT_AUDIO_SAMPLES);
    ASSERT_EQ(xtract_descriptor(XTRACT_WELCH_SPECTRUM)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_WELCH_SPECTRUM)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_WELCH_SPECTRUM)->result.vector.format, XTRACT_SPECTRAL);
    ASSERT_EQ(xtract_descriptor(XTRACT_WELCH_SPECTRUM)->result.vector.unit, XTRACT_UNIT_ANY_SQUARED);

    ASSERT_STREQ(xtract_descriptor(XTRACT_POWER_MEAN)->name, "power_mean");
    ASSERT_EQ(xtract_descriptor(XTRACT_POWER_MEAN)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_POWER_MEAN)->argv[0].type, XTRACT_FLOAT);
    ASSERT_EQ(xtract_descriptor(XTRACT_POWER_MEAN)->argv[0].is_whole, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_POWER_MEAN)->argv[0].min, XTRACT_UNBOUNDED_MIN);
    ASSERT_EQ(xtract_descriptor(XTRACT_POWER_MEAN)->argv[0].max, XTRACT_UNBOUNDED_MAX);
    ASSERT_EQ(xtract_descriptor(XTRACT_POWER_MEAN)->argv[0].default_value, 1.0);
    ASSERT_EQ(xtract_descriptor(XTRACT_POWER_MEAN)->data.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_POWER_MEAN)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_POWER_MEAN)->data.min, 0.0);
    ASSERT_EQ(xtract_descriptor(XTRACT_POWER_MEAN)->data.max, XTRACT_UNBOUNDED_MAX);
    ASSERT_EQ(xtract_descriptor(XTRACT_HISTOGRAM)->data.min, 0.0);
    ASSERT_EQ(xtract_descriptor(XTRACT_HISTOGRAM)->data.max, XTRACT_UNBOUNDED_MAX);
    ASSERT_EQ(xtract_descriptor(XTRACT_ITAKURA_SAITO_DIVERGENCE)->data.min, 0.0);
    ASSERT_EQ(xtract_descriptor(XTRACT_MEAN)->data.min, XTRACT_UNBOUNDED_MIN);
    ASSERT_EQ(xtract_descriptor(XTRACT_MEAN)->data.max, XTRACT_UNBOUNDED_MAX);
    ASSERT_EQ(xtract_descriptor(XTRACT_POWER_MEAN)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_POWER_MEAN)->result.scalar.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_POWER_MEAN)->result.scalar.min, 0.0);

    ASSERT_STREQ(xtract_descriptor(XTRACT_GRID_MOMENTS)->name, "grid_moments");
    ASSERT_EQ(xtract_descriptor(XTRACT_GRID_MOMENTS)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_GRID_MOMENTS)->argv[0].type, XTRACT_INT);
    CHECK_REL(xtract_descriptor(XTRACT_GRID_MOMENTS)->argv[0].min, 1.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_GRID_MOMENTS)->argv[0].max, (double)XTRACT_MAX_LENGTH);
    ASSERT_EQ(xtract_descriptor(XTRACT_GRID_MOMENTS)->data.format, XTRACT_GRID);
    ASSERT_EQ(xtract_descriptor(XTRACT_GRID_MOMENTS)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_GRID_MOMENTS)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_GRID_MOMENTS)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_GRID_MOMENTS)->result.vector.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_GRID_MOMENTS)->result.vector.unit, XTRACT_UNIT_ANY);

    ASSERT_STREQ(xtract_descriptor(XTRACT_GRID_CENTRAL_MOMENTS)->name, "grid_central_moments");
    ASSERT_EQ(xtract_descriptor(XTRACT_GRID_CENTRAL_MOMENTS)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_GRID_CENTRAL_MOMENTS)->argv[0].type, XTRACT_INT);
    CHECK_REL(xtract_descriptor(XTRACT_GRID_CENTRAL_MOMENTS)->argv[0].min, 1.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_GRID_CENTRAL_MOMENTS)->argv[0].max, (double)XTRACT_MAX_LENGTH);
    ASSERT_EQ(xtract_descriptor(XTRACT_GRID_CENTRAL_MOMENTS)->data.format, XTRACT_GRID);
    ASSERT_EQ(xtract_descriptor(XTRACT_GRID_CENTRAL_MOMENTS)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_GRID_CENTRAL_MOMENTS)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_GRID_CENTRAL_MOMENTS)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_GRID_CENTRAL_MOMENTS)->result.vector.format, XTRACT_CENTRAL_MOMENT_COEFFS);
    ASSERT_EQ(xtract_descriptor(XTRACT_GRID_CENTRAL_MOMENTS)->result.vector.unit, XTRACT_UNIT_ANY);

    ASSERT_STREQ(xtract_descriptor(XTRACT_NORMALISED_MOMENTS)->name, "normalised_moments");
    ASSERT_EQ(xtract_descriptor(XTRACT_NORMALISED_MOMENTS)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_NORMALISED_MOMENTS)->data.format, XTRACT_CENTRAL_MOMENT_COEFFS);
    ASSERT_EQ(xtract_descriptor(XTRACT_NORMALISED_MOMENTS)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_NORMALISED_MOMENTS)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_NORMALISED_MOMENTS)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_NORMALISED_MOMENTS)->result.vector.format, XTRACT_NORMALISED_MOMENT_COEFFS);
    ASSERT_EQ(xtract_descriptor(XTRACT_NORMALISED_MOMENTS)->result.vector.unit, XTRACT_UNIT_NONE);

    ASSERT_STREQ(xtract_descriptor(XTRACT_HU_MOMENTS)->name, "hu_moments");
    ASSERT_EQ(xtract_descriptor(XTRACT_HU_MOMENTS)->sources[0].year, 1961);
    ASSERT_EQ(xtract_descriptor(XTRACT_HU_MOMENTS)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_HU_MOMENTS)->data.format, XTRACT_NORMALISED_MOMENT_COEFFS);
    ASSERT_EQ(xtract_descriptor(XTRACT_HU_MOMENTS)->data.unit, XTRACT_UNIT_NONE);
    ASSERT_EQ(xtract_descriptor(XTRACT_HU_MOMENTS)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_HU_MOMENTS)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_HU_MOMENTS)->result.vector.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_HU_MOMENTS)->result.vector.unit, XTRACT_UNIT_NONE);

    ASSERT_STREQ(xtract_descriptor(XTRACT_QUANTISE)->name, "quantise");
    ASSERT_EQ(xtract_descriptor(XTRACT_QUANTISE)->argc, 3);
    ASSERT_EQ(xtract_descriptor(XTRACT_QUANTISE)->argv[0].type, XTRACT_FLOAT);
    ASSERT_EQ(xtract_descriptor(XTRACT_QUANTISE)->argv[0].min, XTRACT_UNBOUNDED_MIN);
    ASSERT_EQ(xtract_descriptor(XTRACT_QUANTISE)->argv[1].max, XTRACT_UNBOUNDED_MAX);
    CHECK_REL(xtract_descriptor(XTRACT_QUANTISE)->argv[2].min, 1.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_QUANTISE)->argv[2].max, 2147483647.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_QUANTISE)->argv[0].accepts->providers[0].feature, XTRACT_LOWEST_VALUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_QUANTISE)->argv[1].accepts->providers[0].feature, XTRACT_HIGHEST_VALUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_QUANTISE)->data.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_QUANTISE)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_QUANTISE)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_QUANTISE)->result.vector.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_QUANTISE)->result.vector.unit, XTRACT_UNIT_NONE);

    ASSERT_STREQ(xtract_descriptor(XTRACT_HISTOGRAM)->name, "histogram");
    ASSERT_EQ(xtract_descriptor(XTRACT_HISTOGRAM)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_HISTOGRAM)->argv[0].type, XTRACT_INT);
    CHECK_REL(xtract_descriptor(XTRACT_HISTOGRAM)->argv[0].min, 1.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_HISTOGRAM)->argv[0].max, (double)XTRACT_MAX_LENGTH);
    ASSERT_EQ(xtract_descriptor(XTRACT_HISTOGRAM)->data.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_HISTOGRAM)->data.unit, XTRACT_UNIT_NONE);
    ASSERT_EQ(xtract_descriptor(XTRACT_HISTOGRAM)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_HISTOGRAM)->result.vector.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_HISTOGRAM)->result.vector.unit, XTRACT_UNIT_NONE);

    ASSERT_STREQ(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->name, "cooccurrence_matrix");
    ASSERT_EQ(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->sources[0].year, 1969);
    ASSERT_EQ(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->argc, 5);
    ASSERT_EQ(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->argv[0].type, XTRACT_INT);
    CHECK_REL(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->argv[0].min, 1.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->argv[1].min, 1.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->argv[1].max, (double)XTRACT_MAX_LENGTH);
    ASSERT_STREQ(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->relation, "levels <= XTRACT_MAX_SIDE");
    ASSERT_EQ(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->argv[2].min, -(double)XTRACT_MAX_LENGTH);
    ASSERT_EQ(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->argv[3].max, (double)XTRACT_MAX_LENGTH);
    ASSERT_EQ(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->argv[4].min, 0.0);
    CHECK_REL(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->argv[4].max, 1.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->argv[4].default_value, 1.0, EPSILON);
    for (i = 0; i < 5; i++)
        ASSERT_EQ(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->data.format, XTRACT_GRID);
    ASSERT_EQ(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->data.unit, XTRACT_UNIT_NONE);
    ASSERT_EQ(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->result.vector.format, XTRACT_SQUARE_MATRIX);
    ASSERT_EQ(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->result.vector.unit, XTRACT_UNIT_NONE);

    ASSERT_STREQ(xtract_descriptor(XTRACT_COOCCURRENCE_CONTRAST)->name, "cooccurrence_contrast");
    ASSERT_STREQ(xtract_descriptor(XTRACT_COOCCURRENCE_CORRELATION)->name, "cooccurrence_correlation");
    ASSERT_STREQ(xtract_descriptor(XTRACT_ANGULAR_SECOND_MOMENT)->name, "angular_second_moment");
    ASSERT_STREQ(xtract_descriptor(XTRACT_INVERSE_DIFFERENCE_MOMENT)->name, "inverse_difference_moment");
    for (f = XTRACT_COOCCURRENCE_CONTRAST; f <= XTRACT_INVERSE_DIFFERENCE_MOMENT; f++)
    {
        ASSERT_EQ_MSG(xtract_descriptor(f)->sources[0].year, 1971, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->argc, 0, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.format, XTRACT_SQUARE_MATRIX, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->data.unit, XTRACT_UNIT_NONE, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->is_scalar, XTRACT_TRUE, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->is_delta, XTRACT_FALSE, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->result.scalar.unit, XTRACT_UNIT_NONE, xtract_descriptor(f)->name);
    }
    ASSERT_EQ(xtract_descriptor(XTRACT_COOCCURRENCE_CONTRAST)->result.scalar.min, 0.0);
    ASSERT_EQ(xtract_descriptor(XTRACT_COOCCURRENCE_CONTRAST)->result.scalar.max, XTRACT_UNBOUNDED_MAX);
    CHECK_REL(xtract_descriptor(XTRACT_COOCCURRENCE_CORRELATION)->result.scalar.min, -1.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_COOCCURRENCE_CORRELATION)->result.scalar.max, 1.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_ANGULAR_SECOND_MOMENT)->result.scalar.min, 0.0);
    CHECK_REL(xtract_descriptor(XTRACT_ANGULAR_SECOND_MOMENT)->result.scalar.max, 1.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_INVERSE_DIFFERENCE_MOMENT)->result.scalar.min, 0.0);
    CHECK_REL(xtract_descriptor(XTRACT_INVERSE_DIFFERENCE_MOMENT)->result.scalar.max, 1.0, EPSILON);

    ASSERT_STREQ(xtract_descriptor(XTRACT_LOCAL_BINARY_PATTERNS)->name, "local_binary_patterns");
    ASSERT_EQ(xtract_descriptor(XTRACT_LOCAL_BINARY_PATTERNS)->sources[0].year, 1994);
    ASSERT_EQ(xtract_descriptor(XTRACT_LOCAL_BINARY_PATTERNS)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_LOCAL_BINARY_PATTERNS)->argv[0].type, XTRACT_INT);
    CHECK_REL(xtract_descriptor(XTRACT_LOCAL_BINARY_PATTERNS)->argv[0].min, 3.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_LOCAL_BINARY_PATTERNS)->data.format, XTRACT_GRID);
    ASSERT_EQ(xtract_descriptor(XTRACT_LOCAL_BINARY_PATTERNS)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_LOCAL_BINARY_PATTERNS)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_LOCAL_BINARY_PATTERNS)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_LOCAL_BINARY_PATTERNS)->result.vector.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_LOCAL_BINARY_PATTERNS)->result.vector.unit, XTRACT_UNIT_NONE);
    for (f = XTRACT_KULLBACK_LEIBLER_DIVERGENCE; f <= XTRACT_MODIFIED_KULLBACK_LEIBLER; f++)
        ASSERT_EQ_MSG(xtract_descriptor(f)->is_delta, XTRACT_TRUE, xtract_descriptor(f)->name);

    for (f = XTRACT_KULLBACK_LEIBLER_DIVERGENCE; f <= XTRACT_MODIFIED_KULLBACK_LEIBLER; f++)
    {
        ASSERT_EQ_MSG(xtract_descriptor(f)->is_scalar, XTRACT_TRUE, xtract_descriptor(f)->name);
        ASSERT_EQ_MSG(xtract_descriptor(f)->result.scalar.unit, XTRACT_UNIT_NONE, xtract_descriptor(f)->name);
        CHECK_NEAR(xtract_descriptor(f)->result.scalar.min, 0.0, EPSILON);
        ASSERT_EQ_MSG(xtract_descriptor(f)->result.scalar.max, XTRACT_UNBOUNDED_MAX, xtract_descriptor(f)->name);
    }
    ASSERT_EQ(xtract_descriptor(XTRACT_KULLBACK_LEIBLER_DIVERGENCE)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_ITAKURA_SAITO_DIVERGENCE)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_MODIFIED_KULLBACK_LEIBLER)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_MODIFIED_KULLBACK_LEIBLER)->argv[0].type, XTRACT_FLOAT);
    CHECK_NEAR(xtract_descriptor(XTRACT_MODIFIED_KULLBACK_LEIBLER)->argv[0].min, 0.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_MODIFIED_KULLBACK_LEIBLER)->argv[0].max, XTRACT_UNBOUNDED_MAX);
    ASSERT_EQ(xtract_descriptor(XTRACT_MODIFIED_KULLBACK_LEIBLER)->argv[0].unit, XTRACT_UNIT_ANY);

    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_CONTRAST)->argc, 3);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_CONTRAST)->argv[0].type, XTRACT_FLOAT);
    CHECK_REL(xtract_descriptor(XTRACT_SPECTRAL_CONTRAST)->argv[0].min, 1.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_SPECTRAL_CONTRAST)->argv[0].default_value, 5.0, EPSILON);
    CHECK_NEAR(xtract_descriptor(XTRACT_SPECTRAL_CONTRAST)->argv[1].min, 0.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_SPECTRAL_CONTRAST)->argv[1].default_value, 200.0, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_CONTRAST)->argv[1].unit, XTRACT_HERTZ);
    CHECK_NEAR(xtract_descriptor(XTRACT_SPECTRAL_CONTRAST)->argv[2].min, 0.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_SPECTRAL_CONTRAST)->argv[2].max, 1.0, EPSILON);
    CHECK_REL(xtract_descriptor(XTRACT_SPECTRAL_CONTRAST)->argv[2].default_value, 0.02, EPSILON);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_CONTRAST)->data.format, XTRACT_SPECTRAL);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_CONTRAST)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_CONTRAST)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_CONTRAST)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_CONTRAST)->result.vector.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_CONTRAST)->result.vector.unit, XTRACT_UNIT_NONE);

    ASSERT_EQ(xtract_descriptor(XTRACT_CHROMA)->argc, 3);
    ASSERT_EQ(xtract_descriptor(XTRACT_CHROMA)->argv[0].type, XTRACT_FLOAT);
    CHECK_REL(xtract_descriptor(XTRACT_CHROMA)->argv[0].default_value, 440.0, EPSILON);
    CHECK_NEAR(xtract_descriptor(XTRACT_CHROMA)->argv[1].default_value, 0.0, EPSILON);
    CHECK_NEAR(xtract_descriptor(XTRACT_CHROMA)->argv[2].default_value, 0.0, EPSILON);
    for (i = 0; i < 3; i++)
    {
        ASSERT_EQ(xtract_descriptor(XTRACT_CHROMA)->argv[i].min, 0.0);
        ASSERT_EQ(xtract_descriptor(XTRACT_CHROMA)->argv[i].max, XTRACT_UNBOUNDED_MAX);
        ASSERT_EQ(xtract_descriptor(XTRACT_CHROMA)->argv[i].unit, XTRACT_HERTZ);
    }
    ASSERT_EQ(xtract_descriptor(XTRACT_CHROMA)->data.format, XTRACT_SPECTRAL);
    ASSERT_EQ(xtract_descriptor(XTRACT_CHROMA)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_CHROMA)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_CHROMA)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_CHROMA)->result.vector.format, XTRACT_CHROMA_COEFFS);
    ASSERT_EQ(xtract_descriptor(XTRACT_CHROMA)->result.vector.unit, XTRACT_UNIT_NONE);

    ASSERT_EQ(xtract_descriptor(XTRACT_CQT)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_CQT)->argv[0].type, XTRACT_CQT_KERNEL);
    ASSERT_EQ(xtract_descriptor(XTRACT_CQT)->argv[0].builder_count, 1);
    ASSERT_STREQ(xtract_descriptor(XTRACT_CQT)->argv[0].builders[0]->name, "init_cqt");
    ASSERT_EQ(xtract_descriptor(XTRACT_CQT)->data.format, XTRACT_SPECTRAL_COMPLEX);
    ASSERT_EQ(xtract_descriptor(XTRACT_CQT)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_CQT)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_CQT)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_CQT)->result.vector.format, XTRACT_SPECTRAL);
    ASSERT_EQ(xtract_descriptor(XTRACT_CQT)->result.vector.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_CQT)->source_count, 3);
    ASSERT_STREQ(xtract_descriptor(XTRACT_CQT)->sources[0].authors[0], "Gambardella");
    ASSERT_EQ(xtract_descriptor(XTRACT_CQT)->sources[0].year, 1967);
    ASSERT_EQ(xtract_descriptor(XTRACT_CQT)->sources[1].role, XTRACT_SOURCE_FORMULATION);
    ASSERT_EQ(xtract_descriptor(XTRACT_CQT)->sources[1].year, 1991);
    ASSERT_EQ(xtract_descriptor(XTRACT_CQT)->sources[2].year, 1992);

    ASSERT_EQ(xtract_descriptor(XTRACT_WAVELET_F0)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_WAVELET_F0)->argv[0].type, XTRACT_FLOAT);
    ASSERT_EQ(xtract_descriptor(XTRACT_WAVELET_F0)->argv[0].kind, XTRACT_ARGUMENT_PROPERTY);
    ASSERT_EQ(xtract_descriptor(XTRACT_WAVELET_F0)->argv[0].unit, XTRACT_HERTZ);

    ASSERT_STREQ(xtract_descriptor(XTRACT_LAST_N)->name, "last_n");
    ASSERT_EQ(xtract_descriptor(XTRACT_LAST_N)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_LAST_N)->argv[0].type, XTRACT_LAST_N_STATE);
    ASSERT_EQ(xtract_descriptor(XTRACT_LAST_N)->argv[0].min, XTRACT_UNBOUNDED_MIN);
    ASSERT_EQ(xtract_descriptor(XTRACT_LAST_N)->argv[0].max, XTRACT_UNBOUNDED_MAX);
    ASSERT_EQ(xtract_descriptor(XTRACT_LAST_N)->argv[0].unit, XTRACT_UNIT_NONE);
    ASSERT_EQ(xtract_descriptor(XTRACT_LAST_N)->data.format, XTRACT_SINGLE_VALUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_LAST_N)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_LAST_N)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_LAST_N)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_LAST_N)->result.vector.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_LAST_N)->result.vector.unit, XTRACT_UNIT_ANY);

    ASSERT_STREQ(xtract_descriptor(XTRACT_NYQUIST_COEFFICIENT)->name, "nyquist_coefficient");
    ASSERT_EQ(xtract_descriptor(XTRACT_NYQUIST_COEFFICIENT)->argc, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_NYQUIST_COEFFICIENT)->source_count, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_NYQUIST_COEFFICIENT)->data.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(xtract_descriptor(XTRACT_NYQUIST_COEFFICIENT)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_NYQUIST_COEFFICIENT)->is_scalar, XTRACT_TRUE);
    ASSERT_EQ(xtract_descriptor(XTRACT_NYQUIST_COEFFICIENT)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_NYQUIST_COEFFICIENT)->result.scalar.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_NYQUIST_COEFFICIENT)->result.scalar.min, XTRACT_UNBOUNDED_MIN);
    ASSERT_EQ(xtract_descriptor(XTRACT_NYQUIST_COEFFICIENT)->result.scalar.max, XTRACT_UNBOUNDED_MAX);

    ASSERT_STREQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->name, "spectrum_with_nyquist");
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->argc, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->argv[0].type, XTRACT_FLOAT);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->argv[0].kind, XTRACT_ARGUMENT_RESULT);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->argv[0].unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->argv[0].min, XTRACT_UNBOUNDED_MIN);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->argv[0].max, XTRACT_UNBOUNDED_MAX);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->argv[0].subject, XTRACT_SUBJECT_SOURCE);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->argv[0].accepts->provider_count, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->argv[0].accepts->providers[0].feature, XTRACT_NYQUIST_COEFFICIENT);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->source_count, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->data.format, XTRACT_SPECTRAL_COMPLEX);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->data.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->data.accept_count, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->data.accepts[0]->providers[0].feature, XTRACT_SPECTRUM);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->is_scalar, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->is_delta, XTRACT_FALSE);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->result.vector.format, XTRACT_SPECTRAL_COMPLEX);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->result.vector.unit, XTRACT_UNIT_ANY);
    ASSERT_EQ(xtract_result_length(XTRACT_SPECTRUM_WITH_NYQUIST, 512, NULL), 514);
    ASSERT_EQ(xtract_result_length(XTRACT_SPECTRUM_WITH_NYQUIST, 2, NULL), 4);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_SPECTRUM_WITH_NYQUIST, 511, NULL), 0);
}

UTEST(dispatch, every_feature_slot_points_to_a_function)
{
    int f;
    for (f = 0; f < XTRACT_FEATURES; f++)
        ASSERT_TRUE(xtract[f] != NULL);
}

UTEST(dispatch, slots_map_to_the_expected_function)
{
    /* Verifies the table is ordered consistently with the feature enum,
     * catching the copy-paste/ordering errors a flat pointer table invites.
     * sum and mean share input but must give different results. */
    double data[] = {2.0, 4.0, 6.0, 8.0};
    double result = -1.0;

    ASSERT_EQ(xtract[XTRACT_MEAN](NULL, data, 4, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 5.0, EPSILON);

    ASSERT_EQ(xtract[XTRACT_SUM](NULL, data, 4, NULL, &result), XTRACT_SUCCESS);
    CHECK_REL(result, 20.0, EPSILON);

    ASSERT_TRUE(xtract[XTRACT_PEAK] == xtract_peak);
    ASSERT_TRUE(xtract[XTRACT_FILTERBANK_ENTROPIES] == xtract_filterbank_entropies);
    ASSERT_TRUE(xtract[XTRACT_SPECTRAL_SUBBAND_CENTROIDS] == xtract_spectral_subband_centroids);
    ASSERT_TRUE(xtract[XTRACT_MOVING_SUM] == xtract_moving_sum);
    ASSERT_TRUE(xtract[XTRACT_MOVING_AVERAGE] == xtract_moving_average);
    ASSERT_TRUE(xtract[XTRACT_MOVING_VARIANCE] == xtract_moving_variance);
    ASSERT_TRUE(xtract[XTRACT_MOVING_STANDARD_DEVIATION] == xtract_moving_standard_deviation);
    ASSERT_TRUE(xtract[XTRACT_MOVING_MAX] == xtract_moving_max);
    ASSERT_TRUE(xtract[XTRACT_MOVING_MIN] == xtract_moving_min);
    ASSERT_TRUE(xtract[XTRACT_EWMA_AVERAGE] == xtract_ewma_average);
    ASSERT_TRUE(xtract[XTRACT_EWMA_VARIANCE] == xtract_ewma_variance);
    ASSERT_TRUE(xtract[XTRACT_MEDIAN] == xtract_median);
    ASSERT_TRUE(xtract[XTRACT_MEDIAN_ABSOLUTE_DEVIATION] == xtract_median_absolute_deviation);
    ASSERT_TRUE(xtract[XTRACT_HJORTH_ACTIVITY] == xtract_hjorth_activity);
    ASSERT_TRUE(xtract[XTRACT_HJORTH_MOBILITY] == xtract_hjorth_mobility);
    ASSERT_TRUE(xtract[XTRACT_HJORTH_COMPLEXITY] == xtract_hjorth_complexity);
    ASSERT_TRUE(xtract[XTRACT_TIME_REVERSAL_ASYMMETRY] == xtract_time_reversal_asymmetry);
    ASSERT_TRUE(xtract[XTRACT_SPECTRAL_ENTROPY] == xtract_spectral_entropy);
    ASSERT_TRUE(xtract[XTRACT_PETROSIAN_FRACTAL_DIMENSION] == xtract_petrosian_fractal_dimension);
    ASSERT_TRUE(xtract[XTRACT_KATZ_FRACTAL_DIMENSION] == xtract_katz_fractal_dimension);
    ASSERT_TRUE(xtract[XTRACT_HIGUCHI_FRACTAL_DIMENSION] == xtract_higuchi_fractal_dimension);
    ASSERT_TRUE(xtract[XTRACT_PERMUTATION_ENTROPY] == xtract_permutation_entropy);
    ASSERT_TRUE(xtract[XTRACT_LEMPEL_ZIV_COMPLEXITY] == xtract_lempel_ziv_complexity);
    ASSERT_TRUE(xtract[XTRACT_SAMPLE_ENTROPY] == xtract_sample_entropy);
    ASSERT_TRUE(xtract[XTRACT_APPROXIMATE_ENTROPY] == xtract_approximate_entropy);
    ASSERT_TRUE(xtract[XTRACT_PERIODICITY] == xtract_periodicity);
    ASSERT_TRUE(xtract[XTRACT_SIGNAL_CONFIDENCE] == xtract_signal_confidence);
    ASSERT_TRUE(xtract[XTRACT_ATTACK_TIME] == xtract_attack_time);
    ASSERT_TRUE(xtract[XTRACT_DECAY_TIME] == xtract_decay_time);
    ASSERT_TRUE(xtract[XTRACT_DECAY_RATE] == xtract_decay_rate);
    ASSERT_TRUE(xtract[XTRACT_TEMPORAL_CENTROID] == xtract_temporal_centroid);
    ASSERT_TRUE(xtract[XTRACT_MAX_POSITION] == xtract_max_position);
    ASSERT_TRUE(xtract[XTRACT_MIN_POSITION] == xtract_min_position);
    ASSERT_TRUE(xtract[XTRACT_PEAK_ASYMMETRY] == xtract_peak_asymmetry);
    ASSERT_TRUE(xtract[XTRACT_CROSS_CORRELATION] == xtract_cross_correlation);
    ASSERT_TRUE(xtract[XTRACT_CROSS_CORRELATION_LAG] == xtract_cross_correlation_lag);
    ASSERT_TRUE(xtract[XTRACT_KULLBACK_LEIBLER_DIVERGENCE] == xtract_kullback_leibler_divergence);
    ASSERT_TRUE(xtract[XTRACT_ITAKURA_SAITO_DIVERGENCE] == xtract_itakura_saito_divergence);
    ASSERT_TRUE(xtract[XTRACT_MODIFIED_KULLBACK_LEIBLER] == xtract_modified_kullback_leibler);
    ASSERT_TRUE(xtract[XTRACT_SPECTRAL_CONTRAST] == xtract_spectral_contrast);
    ASSERT_TRUE(xtract[XTRACT_SPECTRAL_VALLEYS] == xtract_spectral_valleys);
    ASSERT_TRUE(xtract[XTRACT_CHROMA] == xtract_chroma);
    ASSERT_TRUE(xtract[XTRACT_CQT] == xtract_cqt);
    ASSERT_TRUE(xtract[XTRACT_PEARSON_CORRELATION] == xtract_pearson_correlation);
    ASSERT_TRUE(xtract[XTRACT_COVARIANCE_MATRIX] == xtract_covariance_matrix);
    ASSERT_TRUE(xtract[XTRACT_CORRELATION_MATRIX] == xtract_correlation_matrix);
    ASSERT_TRUE(xtract[XTRACT_AVERAGE_CORRELATION] == xtract_average_correlation);
    ASSERT_TRUE(xtract[XTRACT_PRINCIPAL_VARIANCES] == xtract_principal_variances);
    ASSERT_TRUE(xtract[XTRACT_COHERENCE] == xtract_coherence);
    ASSERT_TRUE(xtract[XTRACT_WELCH_SPECTRUM] == xtract_welch_spectrum);
    ASSERT_TRUE(xtract[XTRACT_POWER_MEAN] == xtract_power_mean);
    ASSERT_TRUE(xtract[XTRACT_GRID_MOMENTS] == xtract_grid_moments);
    ASSERT_TRUE(xtract[XTRACT_GRID_CENTRAL_MOMENTS] == xtract_grid_central_moments);
    ASSERT_TRUE(xtract[XTRACT_NORMALISED_MOMENTS] == xtract_normalised_moments);
    ASSERT_TRUE(xtract[XTRACT_HU_MOMENTS] == xtract_hu_moments);
    ASSERT_TRUE(xtract[XTRACT_QUANTISE] == xtract_quantise);
    ASSERT_TRUE(xtract[XTRACT_HISTOGRAM] == xtract_histogram);
    ASSERT_TRUE(xtract[XTRACT_COOCCURRENCE_MATRIX] == xtract_cooccurrence_matrix);
    ASSERT_TRUE(xtract[XTRACT_COOCCURRENCE_CONTRAST] == xtract_cooccurrence_contrast);
    ASSERT_TRUE(xtract[XTRACT_COOCCURRENCE_CORRELATION] == xtract_cooccurrence_correlation);
    ASSERT_TRUE(xtract[XTRACT_ANGULAR_SECOND_MOMENT] == xtract_angular_second_moment);
    ASSERT_TRUE(xtract[XTRACT_INVERSE_DIFFERENCE_MOMENT] == xtract_inverse_difference_moment);
    ASSERT_TRUE(xtract[XTRACT_LOCAL_BINARY_PATTERNS] == xtract_local_binary_patterns);
    ASSERT_TRUE(xtract[XTRACT_LAST_N] == xtract_last_n);
    ASSERT_TRUE(xtract[XTRACT_NYQUIST_COEFFICIENT] == xtract_nyquist_coefficient);
    ASSERT_TRUE(xtract[XTRACT_SPECTRUM_WITH_NYQUIST] == xtract_spectrum_with_nyquist);
}

/* ===== Arguments ===== */

/* The size of the arrays the tests keep the parameters of a builder in */
enum
{
    MOST_PARAMETERS = 16
};

UTEST(descriptors, an_argument_is_described_according_to_its_kind)
{
    int f, i, j, b;

    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);

        ASSERT_TRUE_MSG(d->argc >= 0 && d->argc <= XTRACT_MAXARGS, d->name);
        ASSERT_EQ_MSG(d->argv == NULL, d->argc == 0, d->name);
        for (i = 0; i < d->argc; i++)
        {
            const xtract_argument_descriptor_t *a = &d->argv[i];

            ASSERT_TRUE_MSG(a->name != NULL && a->name[0] != 0, d->name);
            for (j = 0; j < i; j++)
                ASSERT_STRNE_MSG(a->name, d->argv[j].name, d->name);
            ASSERT_TRUE_MSG(a->min <= a->max, d->name);
            /* argv is an array of values of one type, or one object */
            if (a->kind == XTRACT_ARGUMENT_OBJECT)
                ASSERT_EQ_MSG(d->argc, 1, d->name);
            else
                ASSERT_EQ_MSG(a->type, d->argv[0].type, d->name);

            switch (a->kind)
            {
            case XTRACT_ARGUMENT_RESULT:
                ASSERT_TRUE_MSG(a->accepts != NULL && a->accepts->provider_count > 0, d->name);
                for (j = 0; j < a->accepts->provider_count; j++)
                {
                    const xtract_function_descriptor_t *provider = xtract_descriptor(a->accepts->providers[j].feature);

                    ASSERT_TRUE_MSG(provider != NULL && provider->is_scalar, d->name);
                    ASSERT_EQ_MSG(provider->result.scalar.unit, a->unit, d->name);
                }
                break;
            case XTRACT_ARGUMENT_PROPERTY:
                ASSERT_TRUE_MSG(a->type == XTRACT_FLOAT || a->type == XTRACT_INT, d->name);
                ASSERT_NE_MSG(a->data_property, XTRACT_PROPERTY_NONE, d->name);
                break;
            case XTRACT_ARGUMENT_OBJECT:
                ASSERT_TRUE_MSG(a->builder_count >= 1 && a->builders != NULL, d->name);
                for (b = 0; b < a->builder_count; b++)
                {
                    const xtract_builder_descriptor_t *builder = a->builders[b];

                    ASSERT_TRUE_MSG(builder != NULL, d->name);
                    for (j = 0; j < b; j++)
                        ASSERT_TRUE_MSG(a->builders[j] != builder, d->name);
                    ASSERT_EQ_MSG(a->type, builder->type, d->name);
                    ASSERT_TRUE_MSG(builder->argc > 0 && builder->build != NULL && builder->release != NULL, d->name);
                    for (j = 0; j < builder->argc; j++)
                        ASSERT_TRUE_MSG(builder->argv[j].kind == XTRACT_ARGUMENT_PROPERTY || builder->argv[j].kind == XTRACT_ARGUMENT_SETTING, d->name);
                }
                break;
            case XTRACT_ARGUMENT_SETTING:
                ASSERT_TRUE_MSG(a->default_value >= a->min && a->default_value <= a->max, d->name);
                if (a->type == XTRACT_INT || a->value_count > 0)
                    ASSERT_EQ_MSG(a->is_whole, XTRACT_TRUE, d->name);
                if (a->value_count > 0)
                {
                    ASSERT_TRUE_MSG(a->values != NULL && a->values[(int)a->default_value].name != NULL, d->name);
                    ASSERT_EQ_MSG(a->min, 0.0, d->name);
                    ASSERT_EQ_MSG(a->max, a->value_count - 1.0, d->name);
                }
                break;
            }
            if (a->kind != XTRACT_ARGUMENT_RESULT)
                ASSERT_TRUE_MSG(a->accepts == NULL, d->name);
            if (a->kind != XTRACT_ARGUMENT_PROPERTY)
                ASSERT_EQ_MSG(a->data_property, XTRACT_PROPERTY_NONE, d->name);
            if (a->kind != XTRACT_ARGUMENT_OBJECT)
                ASSERT_TRUE_MSG(a->builder_count == 0 && a->builders == NULL && a->is_optional == XTRACT_FALSE, d->name);
            if (a->kind != XTRACT_ARGUMENT_SETTING)
                ASSERT_TRUE_MSG(a->values == NULL && a->value_count == 0, d->name);
        }
    }
}

UTEST(descriptors, a_named_value_of_a_setting_is_the_value_of_its_enumerator)
{
    const xtract_argument_descriptor_t *filter = &xtract_descriptor(XTRACT_LNORM)->argv[1];
    const xtract_argument_descriptor_t *scale = &xtract_descriptor(XTRACT_SUBBANDS)->argv[2];
    const xtract_argument_descriptor_t *feature = &xtract_descriptor(XTRACT_SUBBANDS)->argv[0];
    const xtract_builder_descriptor_t *window = xtract_descriptor(XTRACT_WINDOWED)->argv[0].builders[0];
    const xtract_builder_descriptor_t *mel = xtract_descriptor(XTRACT_FILTERBANK_CEPSTRUM)->argv[0].builders[0];

    ASSERT_EQ(filter->value_count, 3);
    ASSERT_STREQ(filter->values[XTRACT_NO_LNORM_FILTER].name, "none");
    ASSERT_STREQ(filter->values[XTRACT_POSITIVE_SLOPE].name, "positive_slope");
    ASSERT_STREQ(filter->values[XTRACT_NEGATIVE_SLOPE].name, "negative_slope");
    ASSERT_TRUE(xtract_descriptor(XTRACT_FLUX)->argv[1].values == filter->values);

    ASSERT_EQ(scale->value_count, 2);
    ASSERT_STREQ(scale->values[XTRACT_OCTAVE_SUBBANDS].name, "octave");
    ASSERT_STREQ(scale->values[XTRACT_LINEAR_SUBBANDS].name, "linear");

    ASSERT_EQ(feature->value_count, XTRACT_FEATURES);
    ASSERT_EQ(feature->max, XTRACT_FEATURES - 1.0);
    ASSERT_STREQ(feature->values[XTRACT_SUM].name, "sum");
    ASSERT_TRUE(feature->values[XTRACT_LAST_N].name == NULL);

    ASSERT_STREQ(window->argv[1].name, "type");
    ASSERT_EQ(window->argv[1].value_count, 11);
    ASSERT_STREQ(window->argv[1].values[XTRACT_GAUSS].name, "gauss");
    ASSERT_STREQ(window->argv[1].values[XTRACT_HANN].name, "hann");
    ASSERT_STREQ(window->argv[1].values[XTRACT_BARTLETT_HANN].name, "bartlett_hann");
    ASSERT_STREQ(window->argv[1].values[XTRACT_KAISER].name, "kaiser");
    ASSERT_STREQ(window->argv[1].values[XTRACT_BLACKMAN_HARRIS_92].name, "blackman_harris_92");
    ASSERT_STREQ(window->argv[1].values[XTRACT_BLACKMAN_HARRIS_67].name, "blackman_harris_67");
    ASSERT_STREQ(window->argv[1].values[XTRACT_BLACKMAN_HARRIS_61].name, "blackman_harris_61");

    ASSERT_STREQ(mel->argv[2].name, "style");
    ASSERT_STREQ(mel->argv[2].values[XTRACT_EQUAL_GAIN].name, "equal_gain");
    ASSERT_STREQ(mel->argv[2].values[XTRACT_EQUAL_AREA].name, "equal_area");
}

UTEST(descriptors, subbands_takes_the_features_its_descriptor_names_and_no_other)
{
    const xtract_argument_descriptor_t *feature = &xtract_descriptor(XTRACT_SUBBANDS)->argv[0];
    const double data[8] = {1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0};
    double result[2];
    ptrdiff_t argv[4] = {0, 2, XTRACT_LINEAR_SUBBANDS, 0};
    int f, named = 0;

    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        const int rv = (argv[0] = f, xtract_subbands(NULL, data, 8, argv, result));

        named += feature->values[f].name != NULL;
        if (feature->values[f].name != NULL)
        {
            ASSERT_STREQ_MSG(feature->values[f].name, xtract_descriptor(f)->name, xtract_descriptor(f)->name);
            ASSERT_NE_MSG(rv, XTRACT_ARGUMENT_ERROR, xtract_descriptor(f)->name);
        }
        else
            ASSERT_EQ_MSG(rv, XTRACT_ARGUMENT_ERROR, xtract_descriptor(f)->name);
    }
    ASSERT_EQ(named, 4);
}

UTEST(descriptors, the_spectral_skewness_and_kurtosis_take_the_spectral_standard_deviation_alone)
{
    static const int takers[] = {XTRACT_SPECTRAL_SKEWNESS, XTRACT_SPECTRAL_KURTOSIS};
    const xtract_quantity_t *deviation = xtract_descriptor(XTRACT_SPECTRAL_SKEWNESS)->argv[0].accepts;
    size_t t;

    ASSERT_STREQ(deviation->name, "spectral_standard_deviation");
    ASSERT_EQ(deviation->provider_count, 1);
    ASSERT_EQ(deviation->providers[0].feature, XTRACT_SPECTRAL_STANDARD_DEVIATION);
    for (t = 0; t < sizeof(takers) / sizeof(takers[0]); t++)
    {
        ASSERT_EQ_MSG(xtract_descriptor(takers[t])->argc, 1, xtract_descriptor(takers[t])->name);
        ASSERT_TRUE_MSG(xtract_descriptor(takers[t])->argv[0].accepts == deviation, xtract_descriptor(takers[t])->name);
    }
}

UTEST(descriptors, a_fundamental_comes_from_any_pitch_feature_and_first_from_the_one_that_always_answers)
{
    static const int takers[] = {XTRACT_NOISINESS, XTRACT_SPECTRAL_INHARMONICITY, XTRACT_HARMONIC_SPECTRUM, XTRACT_MIDICENT};
    static const int pitch_features[] = {XTRACT_F0, XTRACT_FAILSAFE_F0, XTRACT_WAVELET_F0, XTRACT_MCLEOD_F0, XTRACT_HPS};
    const xtract_quantity_t *fundamental = xtract_descriptor(XTRACT_NOISINESS)->argv[0].accepts;
    size_t t, p;
    int i;

    ASSERT_STREQ(fundamental->name, "fundamental");
    ASSERT_EQ(fundamental->provider_count, 5);
    ASSERT_EQ(fundamental->providers[0].feature, XTRACT_FAILSAFE_F0);
    for (p = 0; p < sizeof(pitch_features) / sizeof(pitch_features[0]); p++)
    {
        int found = 0;

        for (i = 0; i < fundamental->provider_count; i++)
            found += fundamental->providers[i].feature == pitch_features[p];
        ASSERT_EQ_MSG(found, 1, xtract_descriptor(pitch_features[p])->name);
    }
    for (t = 0; t < sizeof(takers) / sizeof(takers[0]); t++)
        ASSERT_TRUE_MSG(xtract_descriptor(takers[t])->argv[0].accepts == fundamental, xtract_descriptor(takers[t])->name);
    /* The spectrum is given to the three that take one, and the fundamental is that of the signal behind it */
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->argv[0].subject, XTRACT_SUBJECT_SOURCE);
    ASSERT_EQ(xtract_descriptor(XTRACT_MIDICENT)->argv[0].subject, XTRACT_SUBJECT_ANY);
}

UTEST(descriptors, a_quantity_named_after_a_feature_comes_first_from_that_feature)
{
    const xtract_quantity_t *mean = xtract_descriptor(XTRACT_LEMPEL_ZIV_COMPLEXITY)->argv[0].accepts;
    const xtract_quantity_t *spectral_variance = xtract_descriptor(XTRACT_SPECTRAL_STANDARD_DEVIATION)->argv[0].accepts;

    ASSERT_STREQ(mean->name, "mean");
    ASSERT_EQ(mean->provider_count, 1);
    ASSERT_EQ(mean->providers[0].feature, XTRACT_MEAN);
    ASSERT_EQ(xtract_descriptor(XTRACT_LEMPEL_ZIV_COMPLEXITY)->argv[0].subject, XTRACT_SUBJECT_INPUT);

    ASSERT_EQ(spectral_variance->provider_count, 1);
    ASSERT_EQ(spectral_variance->providers[0].feature, XTRACT_SPECTRAL_VARIANCE);
}

UTEST(descriptors, a_builder_gives_what_its_function_gives)
{
    const xtract_builder_descriptor_t *builder = xtract_descriptor(XTRACT_WINDOWED)->argv[0].builders[0];
    const double parameters[2] = {8.0, XTRACT_BLACKMAN};
    xtract_window *built = (xtract_window *)builder->build(parameters);
    xtract_window *made = xtract_init_window(8, XTRACT_BLACKMAN);
    int i;

    ASSERT_STREQ(builder->name, "init_window");
    ASSERT_EQ(builder->type, XTRACT_WINDOW);
    ASSERT_EQ(builder->argc, 2);
    ASSERT_TRUE(built != NULL && made != NULL);
    ASSERT_EQ(xtract_window_length(built), 8);
    for (i = 0; i < 8; i++)
        ASSERT_EQ(xtract_window_values(built)[i], xtract_window_values(made)[i]);
    builder->release(built);
    xtract_free_window(made);
}

UTEST(descriptors, a_builder_refuses_values_its_function_cannot_take)
{
    static const int built_for[] = {XTRACT_FILTERBANK_CEPSTRUM, XTRACT_BARK_COEFFICIENTS, XTRACT_WINDOWED, XTRACT_DCT, XTRACT_CQT, XTRACT_LAST_N};
    double parameters[MOST_PARAMETERS];
    size_t f;
    int b, i;

    ASSERT_EQ(xtract_descriptor(XTRACT_FILTERBANK_CEPSTRUM)->argv[0].builder_count, 2);
    for (f = 0; f < sizeof(built_for) / sizeof(built_for[0]); f++)
    {
        const xtract_argument_descriptor_t *object = &xtract_descriptor(built_for[f])->argv[0];

        for (b = 0; b < object->builder_count; b++)
        {
            const xtract_builder_descriptor_t *builder = object->builders[b];

            ASSERT_TRUE_MSG(builder->argc <= MOST_PARAMETERS, builder->name);
            ASSERT_TRUE_MSG(builder->build(NULL) == NULL, builder->name);
            for (i = 0; i < builder->argc; i++)
                parameters[i] = NAN;
            ASSERT_TRUE_MSG(builder->build(parameters) == NULL, builder->name);
            for (i = 0; i < builder->argc; i++)
                parameters[i] = builder->argv[i].type == XTRACT_INT ? 8.5 : 44100.0;
            if (builder->argv[0].type == XTRACT_INT)
                ASSERT_TRUE_MSG(builder->build(parameters) == NULL, builder->name);
            builder->release(NULL);
        }
    }
}

UTEST(descriptors, a_builder_has_a_title_and_a_description)
{
    int f, b;

    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);

        for (b = 0; d->argc == 1 && b < d->argv[0].builder_count; b++)
        {
            const xtract_builder_descriptor_t *builder = d->argv[0].builders[b];

            ASSERT_TRUE_MSG(builder->title != NULL && builder->title[0] != 0, builder->name);
            ASSERT_TRUE_MSG(builder->description != NULL && builder->description[0] != 0, builder->name);
        }
    }
    ASSERT_STREQ(xtract_descriptor(XTRACT_FILTERBANK_CEPSTRUM)->argv[0].builders[0]->title, "Mel Filterbank");
}

UTEST(descriptors, a_work_that_defines_an_object_is_a_source_of_its_builder)
{
    const xtract_builder_descriptor_t *mel = xtract_descriptor(XTRACT_LOG_FILTERBANK_ENERGIES)->argv[0].builders[0];
    const xtract_builder_descriptor_t *gammatone = xtract_descriptor(XTRACT_LOG_FILTERBANK_ENERGIES)->argv[0].builders[1];
    const xtract_builder_descriptor_t *limits = xtract_descriptor(XTRACT_BARK_COEFFICIENTS)->argv[0].builders[0];
    const xtract_builder_descriptor_t *kernel = xtract_descriptor(XTRACT_CQT)->argv[0].builders[0];

    ASSERT_EQ(kernel->source_count, 1);
    ASSERT_STREQ(kernel->sources[0].authors[1], "Puckette");
    ASSERT_EQ(kernel->sources[0].year, 1992);

    ASSERT_EQ(mel->source_count, 4);
    ASSERT_STREQ(mel->sources[0].authors[0], "Davis");
    ASSERT_STREQ(mel->sources[0].locator, "figure 1");
    ASSERT_STREQ(mel->sources[1].authors[0], "Makhoul");
    ASSERT_EQ(mel->sources[1].year, 1976);
    ASSERT_EQ(gammatone->source_count, 3);
    ASSERT_STREQ(gammatone->sources[0].authors[0], "Patterson");
    ASSERT_EQ(gammatone->sources[0].year, 1987);
    ASSERT_STREQ(gammatone->sources[1].authors[0], "Holdsworth");
    ASSERT_STREQ(gammatone->sources[2].authors[0], "Glasberg");
    ASSERT_STREQ(xtract_descriptor(XTRACT_FILTERBANK_CEPSTRUM)->sources[2].authors[0], "Valero");

    ASSERT_EQ(limits->source_count, 2);
    ASSERT_EQ(limits->sources[0].year, 1961);
    ASSERT_EQ(xtract_descriptor(XTRACT_BARK_COEFFICIENTS)->source_count, 2);
    ASSERT_STREQ(xtract_descriptor(XTRACT_BARK_COEFFICIENTS)->sources[0].authors[0], "Schroeder");
    ASSERT_STREQ(xtract_descriptor(XTRACT_BARK_COEFFICIENTS)->sources[1].authors[0], "Johnston");
}

UTEST(descriptors, each_type_of_window_has_sources_of_its_own)
{
    const xtract_builder_descriptor_t *window = xtract_descriptor(XTRACT_WINDOWED)->argv[0].builders[0];
    const xtract_named_value_t *types = window->argv[1].values;
    int k;

    ASSERT_EQ(window->source_count, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_WINDOWED)->source_count, 0);
    for (k = 0; k < window->argv[1].value_count; k++)
        ASSERT_GE_MSG(types[k].source_count, 1, types[k].name);

    ASSERT_EQ(types[XTRACT_GAUSS].source_count, 2);
    ASSERT_STREQ(types[XTRACT_GAUSS].sources[0].authors[0], "Gabor");
    ASSERT_STREQ(types[XTRACT_GAUSS].sources[0].permalink, "doi:10.1049/ji-3-2.1946.0076");
    ASSERT_STREQ(types[XTRACT_GAUSS].sources[1].authors[0], "Harris");
    ASSERT_STREQ(types[XTRACT_BARTLETT].sources[0].authors[0], "Bartlett");
    ASSERT_STREQ(types[XTRACT_TRIANGULAR].sources[0].authors[0], "Bartlett");
    ASSERT_STREQ(types[XTRACT_BLACKMAN].sources[0].authors[0], "Blackman");
    ASSERT_EQ(types[XTRACT_HAMMING].source_count, 2);
    ASSERT_STREQ(types[XTRACT_HAMMING].sources[0].authors[0], "Tukey");
    ASSERT_EQ(types[XTRACT_HAMMING].sources[0].year, 1950);
    ASSERT_STREQ(types[XTRACT_HAMMING].sources[1].authors[0], "Blackman");
    ASSERT_EQ(types[XTRACT_HANN].source_count, 1);
    ASSERT_STREQ(types[XTRACT_HANN].sources[0].authors[0], "Blackman");
    ASSERT_EQ(types[XTRACT_KAISER].source_count, 1);
    ASSERT_STREQ(types[XTRACT_KAISER].sources[0].authors[0], "Kaiser");
    ASSERT_EQ(types[XTRACT_KAISER].sources[0].year, 1963);
    ASSERT_EQ(types[XTRACT_BARTLETT_HANN].source_count, 1);
    ASSERT_STREQ(types[XTRACT_BARTLETT_HANN].sources[0].authors[0], "Ha");
    for (k = XTRACT_BLACKMAN_HARRIS_92; k <= XTRACT_BLACKMAN_HARRIS_61; k++)
    {
        ASSERT_EQ(types[k].source_count, 1);
        ASSERT_STREQ(types[k].sources[0].authors[0], "Harris");
    }
}

UTEST(descriptors, the_equal_area_style_has_sources_and_the_equal_gain_style_has_none)
{
    const xtract_builder_descriptor_t *mel = xtract_descriptor(XTRACT_LOG_FILTERBANK_ENERGIES)->argv[0].builders[0];
    const xtract_named_value_t *styles = mel->argv[2].values;

    ASSERT_EQ(styles[XTRACT_EQUAL_GAIN].source_count, 0);
    ASSERT_EQ(styles[XTRACT_EQUAL_AREA].source_count, 2);
    ASSERT_STREQ(styles[XTRACT_EQUAL_AREA].sources[0].authors[0], "Slaney");
    ASSERT_STREQ(styles[XTRACT_EQUAL_AREA].sources[1].authors[0], "Ganchev");
}

UTEST(descriptors, a_value_that_no_published_work_defines_has_no_source)
{
    const xtract_named_value_t *none = &xtract_descriptor(XTRACT_LNORM)->argv[1].values[XTRACT_NO_LNORM_FILTER];

    ASSERT_EQ(none->source_count, 0);
    ASSERT_TRUE(none->sources == NULL);
}

UTEST(descriptors, the_spectral_valleys_take_the_arguments_of_the_spectral_contrast)
{
    const xtract_function_descriptor_t *contrast = xtract_descriptor(XTRACT_SPECTRAL_CONTRAST);
    const xtract_function_descriptor_t *valleys = xtract_descriptor(XTRACT_SPECTRAL_VALLEYS);
    int k;

    ASSERT_EQ(valleys->argc, contrast->argc);
    for (k = 0; k < contrast->argc; k++)
    {
        ASSERT_STREQ(valleys->argv[k].name, contrast->argv[k].name);
        ASSERT_EQ(valleys->argv[k].type, contrast->argv[k].type);
        ASSERT_EQ(valleys->argv[k].unit, contrast->argv[k].unit);
        ASSERT_EQ(valleys->argv[k].min, contrast->argv[k].min);
        ASSERT_EQ(valleys->argv[k].max, contrast->argv[k].max);
        ASSERT_EQ(valleys->argv[k].default_value, contrast->argv[k].default_value);
    }
    ASSERT_EQ(valleys->data.format, contrast->data.format);
    ASSERT_EQ(valleys->result.vector.format, XTRACT_ARBITRARY_SERIES);
    ASSERT_EQ(valleys->result.vector.unit, XTRACT_UNIT_NONE);
}

UTEST(descriptors, an_object_with_no_definition_of_its_own_has_no_source)
{
    ASSERT_EQ(xtract_descriptor(XTRACT_DCT)->argv[0].builders[0]->source_count, 0);
    ASSERT_EQ(xtract_descriptor(XTRACT_LAST_N)->argv[0].builders[0]->source_count, 0);
}

UTEST(descriptors, the_energies_the_log_energies_and_the_cepstrum_are_stated_for_the_mel_and_the_gammatone_filterbank)
{
    static const int features[3] = {XTRACT_FILTERBANK_ENERGIES, XTRACT_LOG_FILTERBANK_ENERGIES, XTRACT_FILTERBANK_CEPSTRUM};
    int i;

    for (i = 0; i < 3; i++)
    {
        const xtract_argument_descriptor_t *filterbank = &xtract_descriptor(features[i])->argv[0];

        ASSERT_EQ(filterbank->type, XTRACT_FILTERBANK);
        ASSERT_EQ(filterbank->builder_count, 2);
        ASSERT_STREQ(filterbank->builders[0]->name, "init_mel_filterbank");
        ASSERT_STREQ(filterbank->builders[1]->name, "init_gammatone_filterbank");
        ASSERT_EQ(xtract_descriptor(features[i])->tags, 0u);
    }
}

UTEST(descriptors, a_state_belongs_to_one_stream_and_any_other_object_is_shared)
{
    int f, b;

    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);

        for (b = 0; d->argc == 1 && b < d->argv[0].builder_count; b++)
            ASSERT_EQ_MSG(d->argv[0].builders[b]->is_per_stream == XTRACT_TRUE, f == XTRACT_LAST_N, d->name);
    }
}

UTEST(descriptors, dct_takes_a_table_or_none)
{
    const xtract_function_descriptor_t *d = xtract_descriptor(XTRACT_DCT);

    ASSERT_EQ(d->argc, 1);
    ASSERT_EQ(d->argv[0].kind, XTRACT_ARGUMENT_OBJECT);
    ASSERT_EQ(d->argv[0].is_optional, XTRACT_TRUE);
    ASSERT_EQ(d->argv[0].builder_count, 1);
    ASSERT_STREQ(d->argv[0].builders[0]->name, "init_dct");
    ASSERT_EQ(xtract_descriptor(XTRACT_WINDOWED)->argv[0].is_optional, XTRACT_FALSE);
}

/* ===== Data ===== */

UTEST(descriptors, the_data_of_a_feature_accepts_what_vector_features_provide)
{
    int f, q, p, v;

    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);

        ASSERT_TRUE_MSG(d->data.frames == 1 || d->data.frames == 2, d->name);
        ASSERT_EQ_MSG(d->data.accepts == NULL, d->data.accept_count == 0, d->name);
        if (d->data.format == XTRACT_NO_DATA)
            ASSERT_EQ_MSG(d->data.accept_count, 0, d->name);
        for (q = 0; q < d->data.accept_count; q++)
        {
            const xtract_quantity_t *quantity = d->data.accepts[q];

            ASSERT_TRUE_MSG(quantity != NULL && quantity->provider_count > 0, d->name);
            for (p = 0; p < quantity->provider_count; p++)
            {
                const xtract_provider_t *provider = &quantity->providers[p];
                const xtract_function_descriptor_t *feature = xtract_descriptor(provider->feature);

                ASSERT_TRUE_MSG(feature != NULL && feature->is_scalar == XTRACT_FALSE, d->name);
            }
        }
    }
}

UTEST(descriptors, a_part_of_a_spectrum_is_a_quantity_of_its_own)
{
    const xtract_quantity_t *bins = xtract_descriptor(XTRACT_PEAK_SPECTRUM)->data.accepts[0];
    const xtract_quantity_t *magnitudes = xtract_descriptor(XTRACT_MODIFIED_KULLBACK_LEIBLER)->data.accepts[0];
    const xtract_quantity_t *powers = xtract_descriptor(XTRACT_FILTERBANK_CEPSTRUM)->data.accepts[0];
    int p;

    /* The first half of any of the four spectra with frequencies */
    ASSERT_STREQ(bins->name, "bins");
    ASSERT_EQ(bins->provider_count, 4);
    ASSERT_EQ(bins->providers[0].feature, XTRACT_MAGNITUDE_SPECTRUM);
    ASSERT_EQ(bins->providers[1].feature, XTRACT_POWER_SPECTRUM);
    ASSERT_EQ(bins->providers[2].feature, XTRACT_LOG_SPECTRUM);
    ASSERT_EQ(bins->providers[3].feature, XTRACT_WELCH_SPECTRUM);
    for (p = 0; p < bins->provider_count; p++)
        ASSERT_EQ(bins->providers[p].part, XTRACT_PART_FIRST_HALF);

    ASSERT_STREQ(magnitudes->name, "magnitude_bins");
    ASSERT_EQ(magnitudes->provider_count, 1);
    ASSERT_EQ(magnitudes->providers[0].feature, XTRACT_MAGNITUDE_SPECTRUM);
    ASSERT_EQ(magnitudes->providers[0].part, XTRACT_PART_FIRST_HALF);

    ASSERT_STREQ(powers->name, "power_bins");
    ASSERT_EQ(powers->provider_count, 2);
    ASSERT_EQ(powers->providers[0].feature, XTRACT_POWER_SPECTRUM);
    ASSERT_EQ(powers->providers[1].feature, XTRACT_WELCH_SPECTRUM);
    ASSERT_TRUE(xtract_descriptor(XTRACT_FILTERBANK_CEPSTRUM)->data.accepts[0] == powers);
    ASSERT_EQ(xtract_descriptor(XTRACT_FILTERBANK_CEPSTRUM)->data.accept_count, 1);
    ASSERT_TRUE(xtract_descriptor(XTRACT_SPECTRAL_ENTROPY)->data.accepts[0] == powers);
    ASSERT_TRUE(xtract_descriptor(XTRACT_FLATNESS)->data.accepts[0] == powers);
    ASSERT_TRUE(xtract_descriptor(XTRACT_BARK_COEFFICIENTS)->data.accepts[0] == powers);
    ASSERT_EQ(xtract_descriptor(XTRACT_BARK_COEFFICIENTS)->data.accept_count, 1);
}

UTEST(descriptors, each_spectrum_is_the_quantity_of_its_own_name)
{
    const xtract_quantity_t *complex_spectrum = xtract_descriptor(XTRACT_CQT)->data.accepts[0];
    const xtract_quantity_t *with_nyquist = xtract_descriptor(XTRACT_MAGNITUDE_SPECTRUM)->data.accepts[1];
    const xtract_quantity_t *magnitudes = xtract_descriptor(XTRACT_HPS)->data.accepts[0];
    const xtract_quantity_t *with_frequencies = xtract_descriptor(XTRACT_SPECTRAL_CENTROID)->data.accepts[0];
    int i;

    /* The complex spectrum is the data of the four spectra, of the two
     * features that take real and imaginary parts and of the spectrum that
     * holds the Nyquist bin, which the four spectra take as well */
    ASSERT_STREQ(complex_spectrum->name, "spectrum");
    ASSERT_EQ(complex_spectrum->provider_count, 1);
    ASSERT_EQ(complex_spectrum->providers[0].feature, XTRACT_SPECTRUM);
    ASSERT_EQ(complex_spectrum->format, XTRACT_SPECTRAL_COMPLEX);
    ASSERT_TRUE(xtract_descriptor(XTRACT_FILTERBANK_ENTROPIES)->data.accepts[0] == complex_spectrum);
    ASSERT_EQ(xtract_descriptor(XTRACT_FILTERBANK_ENTROPIES)->data.accept_count, 1);
    ASSERT_EQ(xtract_descriptor(XTRACT_CQT)->data.accept_count, 1);
    ASSERT_TRUE(xtract_descriptor(XTRACT_SPECTRUM_WITH_NYQUIST)->data.accepts[0] == complex_spectrum);
    ASSERT_STREQ(with_nyquist->name, "spectrum_with_nyquist");
    ASSERT_EQ(with_nyquist->provider_count, 1);
    ASSERT_EQ(with_nyquist->providers[0].feature, XTRACT_SPECTRUM_WITH_NYQUIST);
    ASSERT_EQ(with_nyquist->format, XTRACT_SPECTRAL_COMPLEX);
    for (i = 0; i < 4; i++)
    {
        const xtract_function_descriptor_t *derived = xtract_descriptor(XTRACT_MAGNITUDE_SPECTRUM + i);

        ASSERT_EQ_MSG(derived->data.format, XTRACT_SPECTRAL_COMPLEX, derived->name);
        ASSERT_EQ_MSG(derived->data.accept_count, 2, derived->name);
        ASSERT_TRUE_MSG(derived->data.accepts[0] == complex_spectrum, derived->name);
        ASSERT_TRUE_MSG(derived->data.accepts[1] == with_nyquist, derived->name);
        ASSERT_EQ_MSG(derived->result.vector.format, XTRACT_SPECTRAL, derived->name);
    }

    ASSERT_STREQ(magnitudes->name, "magnitude_spectrum");
    ASSERT_EQ(magnitudes->format, XTRACT_SPECTRAL);
    ASSERT_EQ(with_frequencies->providers[0].feature, XTRACT_MAGNITUDE_SPECTRUM);
    ASSERT_EQ(with_frequencies->format, XTRACT_SPECTRAL);
    for (i = 0; i < with_frequencies->provider_count; i++)
        ASSERT_NE(with_frequencies->providers[i].feature, XTRACT_PHASE_SPECTRUM);
    ASSERT_EQ(xtract_descriptor(XTRACT_ROLLOFF)->data.accepts[0]->format, XTRACT_SPECTRAL_MAGNITUDES);
}

UTEST(descriptors, a_quantity_is_a_scalar_or_an_array_as_its_providers_give)
{
    int f, i, q, p;

    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);

        for (i = 0; i < d->argc; i++)
        {
            const xtract_quantity_t *quantity = d->argv[i].accepts;

            if (quantity == NULL)
                continue;
            ASSERT_EQ_MSG(quantity->is_scalar, XTRACT_TRUE, d->name);
            for (p = 0; p < quantity->provider_count; p++)
                ASSERT_EQ_MSG(xtract_descriptor(quantity->providers[p].feature)->is_scalar, XTRACT_TRUE, d->name);
        }
        for (q = 0; q < d->data.accept_count; q++)
        {
            const xtract_quantity_t *quantity = d->data.accepts[q];

            ASSERT_EQ_MSG(quantity->is_scalar, XTRACT_FALSE, d->name);
            /* A quantity named after a feature has the layout that feature states for its result */
            for (p = 0; p < quantity->provider_count; p++)
            {
                const xtract_function_descriptor_t *provider = xtract_descriptor(quantity->providers[p].feature);

                if (strcmp(quantity->name, provider->name) == 0)
                    ASSERT_EQ_MSG(quantity->format, provider->result.vector.format, d->name);
            }
        }
    }
}

UTEST(descriptors, the_spectral_slope_takes_a_magnitude_spectrum_or_its_harmonics_or_peaks)
{
    const xtract_function_descriptor_t *d = xtract_descriptor(XTRACT_SPECTRAL_SLOPE);

    ASSERT_EQ(d->data.accept_count, 3);
    ASSERT_STREQ(d->data.accepts[0]->name, "magnitude_spectrum");
    ASSERT_STREQ(d->data.accepts[1]->name, "harmonic_spectrum");
    ASSERT_STREQ(d->data.accepts[2]->name, "peak_spectrum");
    ASSERT_EQ(d->data.min, 0.0);
}

UTEST(descriptors, the_spectral_moments_take_a_magnitude_or_a_power_spectrum)
{
    static const int takers[] = {XTRACT_SPECTRAL_VARIANCE, XTRACT_SPECTRAL_SKEWNESS, XTRACT_SPECTRAL_KURTOSIS,
                                 XTRACT_SPECTRAL_CENTROID};
    size_t t;

    for (t = 0; t < sizeof(takers) / sizeof(takers[0]); t++)
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(takers[t]);

        ASSERT_EQ_MSG(d->data.accept_count, 2, d->name);
        ASSERT_STREQ_MSG(d->data.accepts[0]->name, "magnitude_spectrum", d->name);
        ASSERT_STREQ_MSG(d->data.accepts[1]->name, "power_spectrum", d->name);
    }
}

UTEST(descriptors, the_tristimulus_takes_a_harmonic_spectrum_as_it_is_given)
{
    static const int takers[] = {XTRACT_TRISTIMULUS_1, XTRACT_TRISTIMULUS_2, XTRACT_TRISTIMULUS_3};
    const xtract_quantity_t *harmonics = xtract_descriptor(XTRACT_TRISTIMULUS_1)->data.accepts[0];
    size_t t;

    ASSERT_STREQ(harmonics->name, "harmonic_spectrum");
    ASSERT_EQ(harmonics->providers[0].feature, XTRACT_HARMONIC_SPECTRUM);
    ASSERT_EQ(harmonics->providers[0].part, XTRACT_PART_WHOLE);
    for (t = 0; t < sizeof(takers) / sizeof(takers[0]); t++)
    {
        ASSERT_EQ_MSG(xtract_descriptor(takers[t])->data.accept_count, 1, xtract_descriptor(takers[t])->name);
        ASSERT_TRUE_MSG(xtract_descriptor(takers[t])->data.accepts[0] == harmonics, xtract_descriptor(takers[t])->name);
    }
}

UTEST(descriptors, smoothness_takes_a_peak_spectrum_or_a_harmonic_spectrum_as_it_is_given)
{
    const xtract_function_descriptor_t *d = xtract_descriptor(XTRACT_SMOOTHNESS);

    ASSERT_EQ(d->data.format, XTRACT_SPECTRAL_PEAKS);
    ASSERT_EQ(d->data.accept_count, 2);
    ASSERT_EQ(d->data.accepts[0]->providers[0].feature, XTRACT_PEAK_SPECTRUM);
    ASSERT_EQ(d->data.accepts[0]->providers[0].part, XTRACT_PART_WHOLE);
    ASSERT_EQ(d->data.accepts[1]->providers[0].feature, XTRACT_HARMONIC_SPECTRUM);
}

UTEST(descriptors, the_energy_features_are_given_quantities_of_a_power_spectrum)
{
    const xtract_quantity_t *power_harmonics = xtract_descriptor(XTRACT_ODD_EVEN_RATIO)->data.accepts[0];
    const xtract_quantity_t *bark_coefficients = xtract_descriptor(XTRACT_LOUDNESS)->data.accepts[0];

    ASSERT_STREQ(power_harmonics->name, "power_harmonics");
    ASSERT_EQ(power_harmonics->providers[0].feature, XTRACT_HARMONIC_SPECTRUM);
    ASSERT_EQ(power_harmonics->providers[0].part, XTRACT_PART_WHOLE);
    ASSERT_EQ(power_harmonics->providers[0].given->providers[0].feature, XTRACT_POWER_SPECTRUM);

    ASSERT_STREQ(bark_coefficients->name, "bark_coefficients");
    ASSERT_EQ(bark_coefficients->provider_count, 1);
    ASSERT_EQ(bark_coefficients->providers[0].feature, XTRACT_BARK_COEFFICIENTS);
    ASSERT_EQ(bark_coefficients->providers[0].part, XTRACT_PART_WHOLE);
    ASSERT_TRUE(bark_coefficients->providers[0].given == NULL);
    ASSERT_TRUE(xtract_descriptor(XTRACT_SHARPNESS)->data.accepts[0] == bark_coefficients);
    ASSERT_STREQ(xtract_descriptor(XTRACT_BARK_COEFFICIENTS)->data.accepts[0]->name, "power_bins");
    ASSERT_STREQ(xtract_descriptor(XTRACT_ROLLOFF)->data.accepts[0]->name, "power_bins");
}

UTEST(descriptors, the_spectral_flux_of_boeck_takes_the_bins_from_bin_1)
{
    const xtract_quantity_t *magnitudes = xtract_descriptor(XTRACT_LOG)->data.accepts[0];
    const xtract_quantity_t *logs = xtract_descriptor(XTRACT_FLUX)->data.accepts[1];

    ASSERT_STREQ(magnitudes->name, "magnitude_bins_from_one");
    ASSERT_EQ(magnitudes->providers[0].feature, XTRACT_MAGNITUDE_SPECTRUM);
    ASSERT_EQ(magnitudes->providers[0].part, XTRACT_PART_FIRST_HALF_FROM_ONE);
    ASSERT_TRUE(xtract_descriptor(XTRACT_FLUX)->data.accepts[0] == magnitudes);
    ASSERT_STREQ(logs->name, "log_bins_from_one");
    ASSERT_EQ(logs->providers[0].feature, XTRACT_LOG);
    ASSERT_TRUE(logs->providers[0].given == magnitudes);
}

UTEST(descriptors, data_that_more_than_one_quantity_can_be_names_the_usual_one_first)
{
    const xtract_function_descriptor_t *irregularity = xtract_descriptor(XTRACT_IRREGULARITY_J);
    const xtract_function_descriptor_t *variances = xtract_descriptor(XTRACT_PRINCIPAL_VARIANCES);
    const xtract_quantity_t *autocorrelation = xtract_descriptor(XTRACT_LPC)->data.accepts[0];
    const xtract_quantity_t *lpc = xtract_descriptor(XTRACT_LPCC)->data.accepts[0];

    ASSERT_EQ(irregularity->data.accept_count, 3);
    ASSERT_EQ(irregularity->data.accepts[0]->providers[0].feature, XTRACT_PEAK_SPECTRUM);
    ASSERT_EQ(irregularity->data.accepts[1]->providers[0].feature, XTRACT_HARMONIC_SPECTRUM);
    ASSERT_EQ(irregularity->data.accepts[2]->providers[0].feature, XTRACT_MAGNITUDE_SPECTRUM);

    ASSERT_EQ(variances->data.accept_count, 2);
    ASSERT_EQ(variances->data.accepts[0]->providers[0].feature, XTRACT_COVARIANCE_MATRIX);
    ASSERT_EQ(variances->data.accepts[1]->providers[0].feature, XTRACT_CORRELATION_MATRIX);

    ASSERT_EQ(autocorrelation->provider_count, 2);
    ASSERT_EQ(autocorrelation->providers[0].feature, XTRACT_AUTOCORRELATION);
    ASSERT_EQ(autocorrelation->providers[1].feature, XTRACT_AUTOCORRELATION_FFT);

    ASSERT_EQ(lpc->providers[0].feature, XTRACT_LPC);
    ASSERT_EQ(lpc->providers[0].part, XTRACT_PART_FROM_ONE_BEFORE_THE_SECOND_HALF);
}

UTEST(descriptors, five_features_take_two_successive_frames)
{
    int f;

    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);
        const int takes_two = f == XTRACT_FLUX || f == XTRACT_DIFFERENCE_VECTOR || f == XTRACT_KULLBACK_LEIBLER_DIVERGENCE ||
                              f == XTRACT_ITAKURA_SAITO_DIVERGENCE || f == XTRACT_MODIFIED_KULLBACK_LEIBLER;

        ASSERT_EQ_MSG(d->data.frames, takes_two ? 2 : 1, d->name);
        if (takes_two)
            ASSERT_TRUE_MSG(d->data.accepts[0]->providers[0].feature ==
                                    (f == XTRACT_ITAKURA_SAITO_DIVERGENCE ? XTRACT_POWER_SPECTRUM : XTRACT_MAGNITUDE_SPECTRUM) &&
                                d->data.accepts[0]->providers[0].part == (f == XTRACT_FLUX ? XTRACT_PART_FIRST_HALF_FROM_ONE : XTRACT_PART_FIRST_HALF),
                            d->name);
    }
}

UTEST(descriptors, four_features_require_an_order_of_their_frequencies)
{
    int f, ordered = 0;

    ASSERT_EQ(xtract_descriptor(XTRACT_HPS)->data.frequencies, XTRACT_FREQUENCIES_EQUAL_STEPS);
    ASSERT_EQ(xtract_descriptor(XTRACT_NOISINESS)->data.frequencies, XTRACT_FREQUENCIES_ASCENDING);
    ASSERT_EQ(xtract_descriptor(XTRACT_HARMONIC_SPECTRUM)->data.frequencies, XTRACT_FREQUENCIES_ASCENDING);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_INHARMONICITY)->data.frequencies, XTRACT_FREQUENCIES_NOT_DESCENDING);
    ASSERT_EQ(xtract_descriptor(XTRACT_SPECTRAL_CENTROID)->data.frequencies, XTRACT_FREQUENCIES_IN_ANY_ORDER);
    ASSERT_EQ(xtract_descriptor(XTRACT_MEAN)->data.frequencies, XTRACT_NO_FREQUENCIES);

    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        const xtract_frequency_order_t order = xtract_descriptor(f)->data.frequencies;

        ordered += order != XTRACT_NO_FREQUENCIES && order != XTRACT_FREQUENCIES_IN_ANY_ORDER;
    }
    ASSERT_EQ(ordered, 4);
}

UTEST(descriptors, only_the_levels_of_quantise_become_a_property_of_its_result)
{
    int f, i;

    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);

        for (i = 0; i < d->argc; i++)
            ASSERT_EQ_MSG(d->argv[i].result_property, f == XTRACT_QUANTISE && i == 2 ? XTRACT_PROPERTY_LEVELS : XTRACT_PROPERTY_NONE, d->name);
    }
    ASSERT_EQ(xtract_descriptor(XTRACT_HISTOGRAM)->argv[0].data_property, XTRACT_PROPERTY_LEVELS);
    ASSERT_EQ(xtract_descriptor(XTRACT_HISTOGRAM)->data.accepts[0]->providers[0].feature, XTRACT_QUANTISE);
    ASSERT_EQ(xtract_descriptor(XTRACT_COOCCURRENCE_MATRIX)->data.accepts[0]->providers[0].feature, XTRACT_QUANTISE);
}

UTEST(descriptors, the_features_that_model_hearing_or_a_musical_scale_are_tagged_as_sound)
{
    static const int sound[] = {XTRACT_LOUDNESS, XTRACT_SHARPNESS, XTRACT_CHROMA, XTRACT_MIDICENT};
    size_t s;
    int f;

    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        unsigned int expected = 0;

        for (s = 0; s < sizeof(sound) / sizeof(sound[0]); s++)
        {
            if (sound[s] == f)
                expected = XTRACT_TAG_SOUND;
        }
        ASSERT_EQ_MSG(xtract_descriptor(f)->tags, expected, xtract_descriptor(f)->name);
    }
}

UTEST(descriptors, the_builders_of_a_model_of_hearing_are_tagged_as_sound)
{
    static const char *const sound[] = {"init_mel_filterbank", "init_gammatone_filterbank", "init_bark"};
    size_t s;
    int f, b;

    for (f = 0; f < XTRACT_FEATURES; f++)
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);

        for (b = 0; d->argc == 1 && b < d->argv[0].builder_count; b++)
        {
            const xtract_builder_descriptor_t *builder = d->argv[0].builders[b];
            unsigned int expected = 0;

            for (s = 0; s < sizeof(sound) / sizeof(sound[0]); s++)
            {
                if (strcmp(sound[s], builder->name) == 0)
                    expected = XTRACT_TAG_SOUND;
            }
            ASSERT_EQ_MSG(builder->tags, expected, builder->name);
        }
    }
}

UTEST(descriptors, a_result_in_hertz_has_no_upper_bound)
{
    static const int in_hertz[] = {XTRACT_SPECTRAL_STANDARD_DEVIATION, XTRACT_SPECTRAL_CENTROID, XTRACT_ROLLOFF,
                                   XTRACT_HPS, XTRACT_F0, XTRACT_FAILSAFE_F0, XTRACT_WAVELET_F0, XTRACT_MCLEOD_F0};
    size_t i;

    for (i = 0; i < sizeof(in_hertz) / sizeof(in_hertz[0]); i++)
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(in_hertz[i]);

        ASSERT_EQ_MSG(d->result.scalar.unit, XTRACT_HERTZ, d->name);
        ASSERT_EQ_MSG(d->result.scalar.min, 0.0, d->name);
        ASSERT_EQ_MSG(d->result.scalar.max, XTRACT_UNBOUNDED_MAX, d->name);
    }
}

/* ===== Lengths ===== */

UTEST(descriptors, a_length_is_accepted_when_it_meets_the_rule_the_descriptor_states)
{
    const ptrdiff_t window = 5;
    const ptrdiff_t no_series = 0;
    const ptrdiff_t grid[5] = {0, 8, 1, 0, 0};

    ASSERT_STREQ(xtract_descriptor(XTRACT_MEAN)->data.lengths, "N >= 1");
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_MEAN, 1, NULL), 1);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_MEAN, 0, NULL), 0);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_MEAN, -1, NULL), 0);

    ASSERT_STREQ(xtract_descriptor(XTRACT_SPECTRUM)->data.lengths, "N >= 2 && is_power_of_two(N)");
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_SPECTRUM, 1024, NULL), 1);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_SPECTRUM, 1000, NULL), 0);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_SPECTRUM, 1, NULL), 0);

    ASSERT_STREQ(xtract_descriptor(XTRACT_MOVING_SUM)->data.lengths, "N >= window");
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_MOVING_SUM, 5, &window), 1);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_MOVING_SUM, 4, &window), 0);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_MOVING_SUM, 5, NULL), 0);

    ASSERT_EQ(xtract_length_is_accepted(XTRACT_AVERAGE_CORRELATION, 9, NULL), 1);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_AVERAGE_CORRELATION, 8, NULL), 0);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_AVERAGE_CORRELATION, 1, NULL), 0);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_HU_MOMENTS, 7, NULL), 1);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_HU_MOMENTS, 8, NULL), 0);

    /* A feature that takes no data takes any N */
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_MIDICENT, 0, NULL), 1);

    /* An argument that a rule divides by is tested first */
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_COVARIANCE_MATRIX, 8, &no_series), 0);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_COOCCURRENCE_MATRIX, 8, grid), 0);

    ASSERT_EQ(xtract_length_is_accepted(-1, 8, NULL), 0);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_FEATURES, 8, NULL), 0);
}

UTEST(descriptors, the_largest_length_is_a_power_of_two_exact_as_a_double)
{
    ASSERT_EQ(XTRACT_MAX_LENGTH & (XTRACT_MAX_LENGTH - 1), 0);
    ASSERT_EQ((ptrdiff_t)(double)XTRACT_MAX_LENGTH, XTRACT_MAX_LENGTH);
    ASSERT_LE(XTRACT_MAX_LENGTH, PTRDIFF_MAX / (ptrdiff_t)sizeof(double));
    ASSERT_GT(2 * XTRACT_MAX_LENGTH, PTRDIFF_MAX / (ptrdiff_t)sizeof(double));
}

UTEST(descriptors, the_largest_side_is_the_whole_square_root_of_the_largest_length)
{
    ASSERT_LE(XTRACT_MAX_SIDE * XTRACT_MAX_SIDE, XTRACT_MAX_LENGTH);
    ASSERT_GT((XTRACT_MAX_SIDE + 1) * (XTRACT_MAX_SIDE + 1), XTRACT_MAX_LENGTH);
}

UTEST(descriptors, the_root_rule_finds_the_largest_square_a_ptrdiff_t_holds_and_not_its_neighbours)
{
    long long root = (long long)sqrt((double)PTRDIFF_MAX);

    while (root > PTRDIFF_MAX / root)
        root--;
    while (root + 1 <= PTRDIFF_MAX / (root + 1))
        root++;

    ASSERT_EQ(xtract_rule_root(root * root), root);
    ASSERT_EQ(xtract_rule_root(root * root - 1), 0);
    ASSERT_EQ(xtract_rule_root(root * root + 1), 0);
    ASSERT_EQ(xtract_rule_root((root - 1) * (root - 1)), root - 1);
    ASSERT_EQ(xtract_rule_root(PTRDIFF_MAX), 0);
}

UTEST(descriptors, a_length_is_accepted_up_to_the_largest_length)
{
    const double sample_rate = 44100.0;

    ASSERT_EQ(xtract_length_is_accepted(XTRACT_MEAN, XTRACT_MAX_LENGTH, NULL), 1);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_MEAN, XTRACT_MAX_LENGTH + 1, NULL), 0);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_MIDICENT, XTRACT_MAX_LENGTH + 1, NULL), 0);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_MEAN, PTRDIFF_MAX, NULL), 0);
    ASSERT_EQ(xtract_result_length(XTRACT_PEAK_SPECTRUM, XTRACT_MAX_LENGTH / 2, &sample_rate), 2 * (XTRACT_MAX_LENGTH / 2));
    ASSERT_EQ(xtract_result_length(XTRACT_PEAK_SPECTRUM, XTRACT_MAX_LENGTH / 2 + 1, &sample_rate), -1);
    ASSERT_EQ(xtract_result_length(XTRACT_PEAK_SPECTRUM, XTRACT_MAX_LENGTH, &sample_rate), -1);
}

UTEST(descriptors, a_setting_whose_square_is_the_result_length_is_accepted_while_the_square_is_a_length)
{
    const ptrdiff_t largest = XTRACT_MAX_SIDE;
    ptrdiff_t series, grid[5] = {2, 0, 1, 0, 0};

    series = largest;
    ASSERT_EQ(xtract_arguments_are_accepted(XTRACT_COVARIANCE_MATRIX, &series), 1);
    ASSERT_EQ(xtract_result_length(XTRACT_COVARIANCE_MATRIX, 2 * largest, &series), largest * largest);
    series = largest + 1;
    ASSERT_EQ(xtract_arguments_are_accepted(XTRACT_COVARIANCE_MATRIX, &series), 0);
    ASSERT_EQ(xtract_result_length(XTRACT_COVARIANCE_MATRIX, 2 * series, &series), -1);

    grid[1] = largest;
    ASSERT_EQ(xtract_arguments_are_accepted(XTRACT_COOCCURRENCE_MATRIX, grid), 1);
    ASSERT_EQ(xtract_result_length(XTRACT_COOCCURRENCE_MATRIX, 8, grid), largest * largest);
    grid[1] = largest + 1;
    ASSERT_EQ(xtract_arguments_are_accepted(XTRACT_COOCCURRENCE_MATRIX, grid), 0);
    ASSERT_EQ(xtract_result_length(XTRACT_COOCCURRENCE_MATRIX, 8, grid), -1);
}

UTEST(descriptors, a_setting_outside_its_range_is_refused_by_every_rule_that_reads_it)
{
    ptrdiff_t series = PTRDIFF_MAX, grid[5] = {1, PTRDIFF_MAX, 1, 0, 0};
    const ptrdiff_t window = XTRACT_MAX_LENGTH + 1;
    const double bands[3] = {2.5, 200.0, 0.02};
    const double welch_segment[2] = {2.5, 44100.0};
    const double templates[2] = {0x1p63, 0.2};
    const ptrdiff_t octaves[4] = {XTRACT_SUM, XTRACT_MAX_LENGTH + 1, XTRACT_OCTAVE_SUBBANDS, 1};
    /* With a ptrdiff_t of 64 bits, three times the segment and the square of
     * the number of series are above LLONG_MAX */
    const ptrdiff_t segment = PTRDIFF_MAX / 2 + 1;
    const ptrdiff_t wide = (ptrdiff_t)1 << (4 * sizeof(ptrdiff_t));

    ASSERT_EQ(xtract_length_is_accepted(XTRACT_COVARIANCE_MATRIX, 8, &series), 0);
    ASSERT_EQ(xtract_arguments_are_accepted(XTRACT_COVARIANCE_MATRIX, &series), 0);
    ASSERT_EQ(xtract_result_length(XTRACT_COVARIANCE_MATRIX, 8, &series), -1);
    series = PTRDIFF_MIN;
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_COVARIANCE_MATRIX, 8, &series), 0);
    ASSERT_EQ(xtract_arguments_are_accepted(XTRACT_COOCCURRENCE_MATRIX, grid), 0);
    ASSERT_EQ(xtract_result_length(XTRACT_COOCCURRENCE_MATRIX, 8, grid), -1);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_MOVING_SUM, XTRACT_MAX_LENGTH, &window), 0);
    ASSERT_EQ(xtract_result_length(XTRACT_MOVING_SUM, XTRACT_MAX_LENGTH, &window), -1);
    ASSERT_EQ(xtract_result_length(XTRACT_SPECTRAL_CONTRAST, 64, bands), -1);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_WELCH_SPECTRUM, 64, welch_segment), 0);
    ASSERT_EQ(xtract_result_length(XTRACT_WELCH_SPECTRUM, 64, welch_segment), -1);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_SAMPLE_ENTROPY, 64, templates), 0);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_APPROXIMATE_ENTROPY, 64, templates), 0);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_SUBBANDS, 8, octaves), 0);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_COHERENCE, 8, &segment), 0);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_COVARIANCE_MATRIX, 2 * wide, &wide), 1);
    ASSERT_EQ(xtract_arguments_are_accepted(XTRACT_COVARIANCE_MATRIX, &wide), 0);
    ASSERT_EQ(xtract_result_length(XTRACT_COVARIANCE_MATRIX, 2 * wide, &wide), -1);
}

UTEST(descriptors, a_feature_outside_the_table_accepts_no_arguments)
{
    ASSERT_EQ(xtract_arguments_are_accepted(XTRACT_MEAN, NULL), 1);
    ASSERT_EQ(xtract_arguments_are_accepted(-1, NULL), 0);
    ASSERT_EQ(xtract_arguments_are_accepted(XTRACT_FEATURES, NULL), 0);
}

/* Whether the feature takes data of length N with the arguments */
static int takes(int feature, ptrdiff_t N, const void *argv)
{
    double data[16] = {1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 1.0, 3.0, 2.0, 4.0, 3.0, 5.0, 4.0, 6.0};
    double result[16];
    xtract_context *ctx = xtract_context_new(16);
    int rv = xtract[feature](ctx, data, N, argv, result);

    xtract_context_delete(ctx);
    return rv != XTRACT_ARGUMENT_ERROR && rv != XTRACT_BAD_STATE;
}

UTEST(descriptors, the_rule_for_n_accepts_what_the_feature_takes_where_its_arguments_decide)
{
    /* Linear bands need a bin each after the start, octave bands a start of
     * at least 1 */
    const ptrdiff_t four_linear_from_1[4] = {XTRACT_MEAN, 4, XTRACT_LINEAR_SUBBANDS, 1};
    const ptrdiff_t octave_from_0[4] = {XTRACT_MEAN, 2, XTRACT_OCTAVE_SUBBANDS, 0};
    const ptrdiff_t octave_from_8[4] = {XTRACT_MEAN, 2, XTRACT_OCTAVE_SUBBANDS, 8};
    const ptrdiff_t segment_1 = 1;
    const ptrdiff_t segment_3 = 3;
    const ptrdiff_t segment_4 = 4;
    const double welch_3[2] = {3.0, 44100.0};
    const double welch_4[2] = {4.0, 44100.0};
    xtract_last_n_state *four = xtract_last_n_state_new(4);
    xtract_filterbank *smallest = xtract_init_filterbank(2, 1, (const double[]){1.0});
    const int filtered[5] = {XTRACT_FILTERBANK_CEPSTRUM, XTRACT_FILTERBANK_ENERGIES, XTRACT_LOG_FILTERBANK_ENERGIES, XTRACT_FILTERBANK_ENTROPIES, XTRACT_SPECTRAL_SUBBAND_CENTROIDS};
    int N, f;

    ASSERT_TRUE(four != NULL);
    ASSERT_TRUE(smallest != NULL);
    for (N = 1; N <= 4; N++)
    {
        for (f = 0; f < 5; f++)
            ASSERT_EQ(xtract_length_is_accepted(filtered[f], N, smallest), takes(filtered[f], N, smallest));
    }
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_FILTERBANK_CEPSTRUM, 1, smallest), 1);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_FILTERBANK_ENTROPIES, 2, smallest), 1);
    xtract_free_filterbank(smallest);
    for (N = 1; N <= 16; N++)
    {
        ASSERT_EQ(xtract_length_is_accepted(XTRACT_SUBBANDS, N, four_linear_from_1), takes(XTRACT_SUBBANDS, N, four_linear_from_1));
        ASSERT_EQ(xtract_length_is_accepted(XTRACT_SUBBANDS, N, octave_from_0), takes(XTRACT_SUBBANDS, N, octave_from_0));
        ASSERT_EQ(xtract_length_is_accepted(XTRACT_SUBBANDS, N, octave_from_8), takes(XTRACT_SUBBANDS, N, octave_from_8));
        ASSERT_EQ(xtract_length_is_accepted(XTRACT_COHERENCE, N, &segment_1), takes(XTRACT_COHERENCE, N, &segment_1));
        ASSERT_EQ(xtract_length_is_accepted(XTRACT_COHERENCE, N, &segment_3), takes(XTRACT_COHERENCE, N, &segment_3));
        ASSERT_EQ(xtract_length_is_accepted(XTRACT_COHERENCE, N, &segment_4), takes(XTRACT_COHERENCE, N, &segment_4));
        ASSERT_EQ(xtract_length_is_accepted(XTRACT_WELCH_SPECTRUM, N, welch_3), takes(XTRACT_WELCH_SPECTRUM, N, welch_3));
        ASSERT_EQ(xtract_length_is_accepted(XTRACT_WELCH_SPECTRUM, N, welch_4), takes(XTRACT_WELCH_SPECTRUM, N, welch_4));
        ASSERT_EQ(xtract_length_is_accepted(XTRACT_LAST_N, N, four), takes(XTRACT_LAST_N, N, four));
    }
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_SUBBANDS, 4, four_linear_from_1), 0);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_SUBBANDS, 5, four_linear_from_1), 1);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_COHERENCE, 12, &segment_3), 0);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_COHERENCE, 12, &segment_4), 1);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_WELCH_SPECTRUM, 3, welch_4), 0);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_WELCH_SPECTRUM, 4, welch_4), 1);
    ASSERT_EQ(xtract_result_length(XTRACT_WELCH_SPECTRUM, 9, welch_4), 4);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_LAST_N, 4, four), 1);
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_LAST_N, 8, four), 0);
    xtract_last_n_state_delete(four);
}

UTEST(descriptors, a_result_has_the_length_the_descriptor_states)
{
    const ptrdiff_t window = 5;
    const double contrast[3] = {6.0, 200.0, 0.02};
    xtract_filterbank *filterbank = xtract_init_mel_filterbank(64, 44100.0, XTRACT_EQUAL_GAIN, 20.0, 20000.0, 13);

    ASSERT_TRUE(filterbank != NULL);

    ASSERT_EQ(xtract_result_length(XTRACT_MEAN, 100, NULL), 1);
    ASSERT_EQ(xtract_result_length(XTRACT_MEAN, 0, NULL), -1);

    ASSERT_STREQ(xtract_descriptor(XTRACT_MOVING_SUM)->result.vector.length, "N - window + 1");
    ASSERT_EQ(xtract_result_length(XTRACT_MOVING_SUM, 10, &window), 6);
    ASSERT_EQ(xtract_result_length(XTRACT_MOVING_SUM, 4, &window), -1);

    ASSERT_EQ(xtract_result_length(XTRACT_SPECTRUM, 1024, NULL), 1024);
    ASSERT_EQ(xtract_result_length(XTRACT_PEAK_SPECTRUM, 512, NULL), 1024);
    ASSERT_EQ(xtract_result_length(XTRACT_LPC, 9, NULL), 16);
    ASSERT_EQ(xtract_result_length(XTRACT_PRINCIPAL_VARIANCES, 9, NULL), 3);
    ASSERT_EQ(xtract_result_length(XTRACT_BARK_COEFFICIENTS, 32, NULL), XTRACT_BARK_BANDS);
    ASSERT_EQ(xtract_result_length(XTRACT_SPECTRAL_CONTRAST, 64, contrast), 7);
    ASSERT_EQ(xtract_result_length(XTRACT_SPECTRAL_VALLEYS, 64, contrast), 7);

    /* The number of filters is the filterbank's, and the length must be the one it was built for */
    ASSERT_STREQ(xtract_descriptor(XTRACT_FILTERBANK_CEPSTRUM)->result.vector.length, "filter_count(filterbank)");
    ASSERT_EQ(xtract_result_length(XTRACT_FILTERBANK_CEPSTRUM, 32, filterbank), 13);
    ASSERT_EQ(xtract_result_length(XTRACT_FILTERBANK_CEPSTRUM, 16, filterbank), -1);
    ASSERT_EQ(xtract_result_length(XTRACT_FILTERBANK_CEPSTRUM, 32, NULL), -1);

    /* A result length that reads an argument needs argv, though the rule
     * for N does not */
    ASSERT_EQ(xtract_length_is_accepted(XTRACT_LPCC, 2, NULL), 1);
    ASSERT_EQ(xtract_result_length(XTRACT_LPCC, 2, NULL), -1);

    ASSERT_EQ(xtract_result_length(-1, 8, NULL), -1);
    ASSERT_EQ(xtract_result_length(XTRACT_FEATURES, 8, NULL), -1);

    xtract_free_filterbank(filterbank);
}

/* ===== Descriptor conformance ===== */

static int conf_bounds_checkable(const xtract_function_descriptor_t *d, int i)
{
    /* xtract_lnorm() and xtract_flux() take a filter or a flag outside its
     * named values as the first of them */
    if ((d->id == XTRACT_LNORM || d->id == XTRACT_FLUX) && i > 0)
        return 0;
    return !(d->id == XTRACT_COOCCURRENCE_MATRIX && i == 1);
}

static int conf_call(int f, xtract_context *ctx, const double *data, ptrdiff_t N, const void *argv, double *result) XTTEST_REALTIME;
static int conf_call(int f, xtract_context *ctx, const double *data, ptrdiff_t N, const void *argv, double *result)
{
    return xtract[f](ctx, data, N, argv, result);
}

static int conf_refuses(int rv)
{
    return rv == XTRACT_ARGUMENT_ERROR || rv == XTRACT_BAD_STATE;
}

/* A value in the range of an argument is one the feature takes unless the
 * values have names and this one has none */
static int conf_is_taken(const xtract_argument_descriptor_t *argument, double value)
{
    return argument->values == NULL || argument->values[(int)(value - argument->min)].name != NULL;
}

static int conf_takes_values(const xtract_function_descriptor_t *d)
{
    return d->argc > 0 && d->argv[0].kind != XTRACT_ARGUMENT_OBJECT;
}

static double conf_get(const xtract_function_descriptor_t *d, const xttest_call *call, int i)
{
    return d->argv[i].type == XTRACT_INT ? (double)call->ints[i] : call->doubles[i];
}

static void conf_set(const xtract_function_descriptor_t *d, xttest_call *call, int i, double v)
{
    if (d->argv[i].type == XTRACT_INT)
        call->ints[i] = (ptrdiff_t)v;
    else
        call->doubles[i] = v;
}

/* The value one whole number beyond an end of a range, or the next double
 * beyond it where the doubles there are further apart than 1 */
static double conf_beyond(const double end, const double direction)
{
    return end + direction != end ? end + direction : nextafter(end, direction * INFINITY);
}

/* Whether the result of a call with its arguments as they stand fits the
 * array the call was given */
static int conf_result_fits(const int f, const xttest_call *call)
{
    const ptrdiff_t length = xtract_result_length(f, call->data.n, call->argv);

    return length >= 0 && length <= call->result_length;
}

UTEST(descriptors, every_feature_conforms_to_its_descriptor)
{
    enum
    {
        CONF_SHORT = 40
    };
    xtract_context *ctx = xtract_context_new(XTTEST_DRIVER_LIMIT);
    xttest_call call;
    int f, b, i, n;

    ASSERT_TRUE(ctx != NULL);

    for (f = 0, b = 0; f < XTRACT_FEATURES; xttest_next_call(&f, &b))
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);
        int N, smallest = -1;

        ASSERT_TRUE_MSG(xttest_call_reach(&call, f, b, ctx, 1.0), d->name);
        N = call.data.n;
        ASSERT_TRUE_MSG(xtract_length_is_accepted(f, N, call.argv), d->name);
        ASSERT_EQ_MSG(xttest_call_run(&call, ctx), XTRACT_SUCCESS, d->name);

        if (d->argc == 0 || d->argv[0].is_optional)
            ASSERT_NE_MSG(conf_call(f, ctx, call.data.values, N, NULL, call.result), XTRACT_ARGUMENT_ERROR, d->name);
        else
            ASSERT_EQ_MSG(conf_call(f, ctx, call.data.values, N, NULL, call.result), XTRACT_ARGUMENT_ERROR, d->name);

        /* The feature refuses every length that its rule for N does, among
         * the short ones and those either side of the one it was given */
        for (n = 0; n <= N + 1; n++)
        {
            if (n > CONF_SHORT && n < N - 1)
                n = N - 1;
            if (xtract_length_is_accepted(f, n, call.argv))
            {
                if (smallest < 0)
                    smallest = n;
                continue;
            }
            ASSERT_TRUE_MSG(conf_refuses(conf_call(f, ctx, call.data.values, n, call.argv, call.result)), d->name);
        }
        ASSERT_TRUE_MSG(smallest >= 0, d->name);

        for (i = 0; conf_takes_values(d) && i < d->argc; i++)
        {
            const xtract_argument_descriptor_t *argument = &d->argv[i];
            const double value = conf_get(d, &call, i);

            if (!conf_bounds_checkable(d, i))
                continue;
            /* A value outside the range is refused. A setting at either
             * end of its range is taken where the relation holds; a
             * property or a result at the end of its range may not be that
             * of the data given */
            if (argument->min != XTRACT_UNBOUNDED_MIN)
            {
                conf_set(d, &call, i, conf_beyond(argument->min, -1.0));
                ASSERT_EQ_MSG(conf_call(f, ctx, call.data.values, N, call.argv, call.result), XTRACT_ARGUMENT_ERROR, d->name);
                conf_set(d, &call, i, argument->min);
                if (argument->kind == XTRACT_ARGUMENT_SETTING && conf_is_taken(argument, argument->min) &&
                    xtract_arguments_are_accepted(f, call.argv) && conf_result_fits(f, &call))
                    ASSERT_NE_MSG(conf_call(f, ctx, call.data.values, N, call.argv, call.result), XTRACT_ARGUMENT_ERROR, d->name);
            }
            if (argument->max != XTRACT_UNBOUNDED_MAX)
            {
                conf_set(d, &call, i, conf_beyond(argument->max, 1.0));
                ASSERT_EQ_MSG(conf_call(f, ctx, call.data.values, N, call.argv, call.result), XTRACT_ARGUMENT_ERROR, d->name);
                conf_set(d, &call, i, argument->max);
                if (argument->kind == XTRACT_ARGUMENT_SETTING && conf_is_taken(argument, argument->max) &&
                    xtract_arguments_are_accepted(f, call.argv) && conf_result_fits(f, &call))
                    ASSERT_NE_MSG(conf_call(f, ctx, call.data.values, N, call.argv, call.result), XTRACT_ARGUMENT_ERROR, d->name);
            }
            conf_set(d, &call, i, value);
        }
        xttest_call_free(&call);
    }

    xtract_context_delete(ctx);
}

/* Whether a builder gives no object for its parameters, releasing any that
 * it gives */
static int conf_builder_refuses(const xtract_builder_descriptor_t *builder, const double *parameters)
{
    void *object = builder->build(parameters);

    builder->release(object);
    return object == NULL;
}

UTEST(descriptors, every_builder_refuses_a_parameter_its_descriptor_rules_out)
{
    const xtract_builder_descriptor_t *seen[XTRACT_FEATURES];
    xtract_context *ctx = xtract_context_new(XTTEST_DRIVER_LIMIT);
    xttest_call call;
    int f, b, i, k, count = 0;

    ASSERT_TRUE(ctx != NULL);

    for (f = 0, b = 0; f < XTRACT_FEATURES; xttest_next_call(&f, &b))
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);
        const xtract_builder_descriptor_t *builder;
        int is_new = 1;

        if (d->argc == 0 || d->argv[0].kind != XTRACT_ARGUMENT_OBJECT)
            continue;
        builder = d->argv[0].builders[b];
        for (k = 0; k < count; k++)
            is_new = is_new && seen[k] != builder;
        if (!is_new)
            continue;
        seen[count++] = builder;

        /* The driver's parameters build an object, and the parameters with
         * one value changed to a value outside what the descriptor allows
         * build none */
        ASSERT_TRUE_MSG(xttest_call_reach(&call, f, b, ctx, 1.0), builder->name);
        ASSERT_TRUE_MSG(call.object != NULL, builder->name);
        ASSERT_TRUE_MSG(builder->build(NULL) == NULL, builder->name);
        for (i = 0; i < builder->argc; i++)
        {
            const xtract_argument_descriptor_t *parameter = &builder->argv[i];
            const double value = call.parameters[i];
            double refused[7];
            int n = 0, r;

            refused[n++] = NAN;
            refused[n++] = INFINITY;
            refused[n++] = -INFINITY;
            if (parameter->min != XTRACT_UNBOUNDED_MIN)
                refused[n++] = conf_beyond(parameter->min, -1.0);
            if (parameter->min > 0.0)
                refused[n++] = 0.0;
            if (parameter->max != XTRACT_UNBOUNDED_MAX)
                refused[n++] = conf_beyond(parameter->max, 1.0);
            /* 2^63, the first double past the largest ptrdiff_t, whose
             * conversion to one is undefined */
            if (parameter->type == XTRACT_INT)
                refused[n++] = 0x1p63;
            for (r = 0; r < n; r++)
            {
                call.parameters[i] = refused[r];
                ASSERT_TRUE_MSG(conf_builder_refuses(builder, call.parameters), parameter->name);
            }
            if (parameter->type == XTRACT_INT)
            {
                call.parameters[i] = value + 0.5;
                ASSERT_TRUE_MSG(conf_builder_refuses(builder, call.parameters), parameter->name);
            }
            for (k = 0; parameter->values != NULL && k <= (int)(parameter->max - parameter->min); k++)
            {
                if (parameter->values[k].name != NULL)
                    continue;
                call.parameters[i] = parameter->min + k;
                ASSERT_TRUE_MSG(conf_builder_refuses(builder, call.parameters), parameter->name);
            }
            call.parameters[i] = value;
        }
        xttest_call_free(&call);
    }
    ASSERT_GT(count, 5);

    xtract_context_delete(ctx);
}

/* The power of a scale of the input that a value in the unit grows by, or 0
 * for a unit that does not follow the input. */
static int conf_power(xtract_unit_t unit)
{
    switch (unit)
    {
    case XTRACT_UNIT_ANY:
        return 1;
    case XTRACT_UNIT_ANY_SQUARED:
        return 2;
    case XTRACT_UNIT_ANY_CUBED:
        return 3;
    default:
        return 0;
    }
}

static double conf_scale_to_the(int power, double scale)
{
    double factor = 1.0;

    while (power-- > 0)
        factor *= scale;
    return factor;
}

/* How many times larger every coefficient of the second array of the
 * layout is than the same coefficient of the first, or 0 when the
 * coefficients do not share one ratio. */
static double conf_ratio(xtract_vector_t format, const xttest_data *first, const xttest_data *second)
{
    const int count = xttest_has_frequencies(format) ? first->n / 2 : first->n;
    double ratio = 0.0, largest = 0.0;
    int i;

    if (first->n != second->n)
        return 0.0;
    for (i = 0; i < count; i++)
    {
        if (fabs(first->values[i]) > largest)
        {
            largest = fabs(first->values[i]);
            ratio = second->values[i] / first->values[i];
        }
    }
    for (i = 0; i < count; i++)
    {
        if (fabs(second->values[i] - ratio * first->values[i]) > 1e-9 * fabs(ratio * first->values[i]))
            return 0.0;
    }

    return ratio;
}

/* A setting in the unit of the data scales with the data, which is ratio
 * times the level of the data at the defaults */
static void conf_scale_settings(const xtract_function_descriptor_t *d, xttest_call *call, double ratio)
{
    int i;

    for (i = 0; conf_takes_values(d) && i < d->argc; i++)
    {
        const xtract_argument_descriptor_t *argument = &d->argv[i];

        if (argument->kind == XTRACT_ARGUMENT_SETTING && conf_power(argument->unit) > 0)
            conf_set(d, call, i, argument->default_value * conf_scale_to_the(conf_power(argument->unit), ratio));
    }
}

UTEST(descriptors, a_result_scales_with_its_input_by_the_power_its_unit_states)
{
    static const double scale = 4.0;
    xtract_context *ctx = xtract_context_new(XTTEST_DRIVER_LIMIT);
    xttest_call call[2];
    int f, b, i, pass, checked = 0;

    ASSERT_TRUE(ctx != NULL);

    for (f = 0, b = 0; f < XTRACT_FEATURES; xttest_next_call(&f, &b))
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);
        const int power = conf_power(d->is_scalar ? d->result.scalar.unit : d->result.vector.unit);
        double ratio;
        int nonzero = 0;

        if (power == 0 || d->data.unit != XTRACT_UNIT_ANY)
            continue;
        /* The frequencies in the second half of these layouts do not scale
         * with the input; the tests of each spectrum check its coefficients */
        if (!d->is_scalar && (d->result.vector.format == XTRACT_SPECTRAL || d->result.vector.format == XTRACT_SPECTRAL_PEAKS ||
                              d->result.vector.format == XTRACT_SPECTRAL_HARMONICS))
            continue;

        /* The same call twice, the second from a series at four times the
         * level, each with a state of its own where the feature keeps one.
         * The data of the second is then the data of the first at some
         * multiple of its level: 4 for a series, 16 for a covariance */
        for (pass = 0; pass < 2; pass++)
            ASSERT_TRUE_MSG(xttest_call_reach(&call[pass], f, b, ctx, pass == 0 ? 1.0 : scale), d->name);
        ratio = call[0].data.n > 0 ? conf_ratio(d->data.format, &call[0].data, &call[1].data) : scale;
        ASSERT_TRUE_MSG(ratio > 1.0, d->name);

        conf_scale_settings(d, &call[1], ratio);
        for (pass = 0; pass < 2; pass++)
            ASSERT_EQ_MSG(xttest_call_run(&call[pass], ctx), XTRACT_SUCCESS, d->name);

        ASSERT_EQ_MSG(call[0].result_length, call[1].result_length, d->name);
        for (i = 0; i < call[0].result_length; i++)
        {
            const double expected = conf_scale_to_the(power, ratio) * call[0].result[i];

            nonzero += expected != 0.0;
            ASSERT_NEAR_MSG(call[1].result[i], expected, 1e-9 * fabs(expected), d->name);
        }
        ASSERT_GT_MSG(nonzero, 0, d->name);
        checked++;
        xttest_call_free(&call[0]);
        xttest_call_free(&call[1]);
    }
    ASSERT_GT(checked, 30);

    xtract_context_delete(ctx);
}

enum
{
    CONF_LEVELS = 5
};

/* A call from the driver's series at a level of scale, with each setting in
 * the unit of the data scaled with it */
static int conf_reach_at(xttest_call *call, int f, int b, xtract_context *ctx, const xttest_call *at_one, double scale)
{
    const xtract_function_descriptor_t *d = xtract_descriptor(f);

    if (!xttest_call_reach(call, f, b, ctx, scale))
        return 0;
    if (at_one != NULL)
        conf_scale_settings(d, call, at_one->data.n > 0 ? conf_ratio(d->data.format, &at_one->data, &call->data) : scale);

    return 1;
}

/* Whether element i of a result is in its second half of frequencies */
static int conf_is_frequency(const xtract_function_descriptor_t *d, int length, int i)
{
    return !d->is_scalar && xttest_has_frequencies(d->result.vector.format) && i >= length / 2;
}

/* The power of the level that element i of the result grows by: the power
 * its unit states of the factor the data grows by, and 0 for a frequency */
static int conf_exponent(const xtract_function_descriptor_t *d, int growth, int length, int i)
{
    if (conf_is_frequency(d, length, i))
        return 0;

    return growth * conf_power(d->is_scalar ? d->result.scalar.unit : d->result.vector.unit);
}

UTEST(descriptors, a_result_follows_the_level_of_its_input_by_the_law_its_feature_states)
{
    /* Powers of two scale every double exactly. A square of the input at
     * these levels, summed over every element the driver gives, is still a
     * normal double */
    static const double levels[CONF_LEVELS] = {1.0, 4.0, 16.0, 0x1p-500, 0x1p500};
    xtract_context *ctx = xtract_context_new(XTTEST_DRIVER_LIMIT);
    xttest_call call[CONF_LEVELS];
    int f, b, i, j, followed = 0;

    ASSERT_TRUE(ctx != NULL);

    for (f = 0, b = 0; f < XTRACT_FEATURES; xttest_next_call(&f, &b))
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);
        const xttest_level law = xttest_property_table[f].level;
        /* The largest magnitude among the coefficients and among the
         * frequencies of the result at level 1 */
        double largest[2] = {0.0, 0.0};
        int growth = 1, length;

        for (j = 0; j < CONF_LEVELS; j++)
        {
            ASSERT_TRUE_MSG(conf_reach_at(&call[j], f, b, ctx, j == 0 ? NULL : &call[0], levels[j]), d->name);
            ASSERT_EQ_MSG(xttest_call_run(&call[j], ctx), XTRACT_SUCCESS, d->name);
            ASSERT_EQ_MSG(call[j].result_length, call[0].result_length, d->name);
        }
        length = call[0].result_length;
        for (i = 0; i < length; i++)
        {
            if (isfinite(call[0].result[i]))
                largest[conf_is_frequency(d, length, i)] = fmax(largest[conf_is_frequency(d, length, i)], fabs(call[0].result[i]));
        }

        /* The data of a feature grows by a whole power of the level: 1 for
         * a series, 2 for a covariance, 0 for data that has no unit */
        if (call[0].data.n > 0)
        {
            const double ratio = conf_ratio(d->data.format, &call[0].data, &call[1].data);

            ASSERT_TRUE_MSG(ratio > 0.0 || law == XTTEST_LEVEL_UNSTATED, d->name);
            growth = ratio > 0.0 ? (int)lround(log(ratio) / log(levels[1])) : 0;
        }

        for (j = 1; j < CONF_LEVELS; j++)
        {
            for (i = 0; i < length; i++)
            {
                const double value = call[j].result[i], at_one = call[0].result[i];
                double expected, slope, tolerance;

                if (law != XTTEST_LEVEL_UNSTATED)
                    ASSERT_TRUE_MSG(isfinite(at_one), d->name);
                if (law == XTTEST_LEVEL_UNIT)
                {
                    const double factor = pow(levels[j], conf_exponent(d, growth, length, i));

                    expected = at_one * factor;
                    /* A value the double range cannot hold is the caller's range */
                    if (!isfinite(expected) || (expected != 0.0 && fabs(expected) < DBL_MIN))
                        continue;
                    ASSERT_TRUE_MSG(isfinite(value), d->name);
                    tolerance = 1e-9 * factor * largest[conf_is_frequency(d, length, i)];
                    ASSERT_NEAR_MSG(value, expected, tolerance, d->name);
                }
                else if (law == XTTEST_LEVEL_LOG)
                {
                    ASSERT_TRUE_MSG(isfinite(value), d->name);
                    /* The multiple of the log is the one levels 1 and 4 show */
                    slope = (call[1].result[i] - at_one) / log(levels[1]);
                    expected = at_one + slope * log(levels[j]);
                    tolerance = 1e-9 * (largest[conf_is_frequency(d, length, i)] + fabs(slope) * fabs(log(levels[j])));
                    ASSERT_NEAR_MSG(value, expected, tolerance, d->name);
                }
            }
        }
        followed += law != XTTEST_LEVEL_UNSTATED;
        for (j = 0; j < CONF_LEVELS; j++)
            xttest_call_free(&call[j]);
    }
    ASSERT_GT(followed, 100);

    xtract_context_delete(ctx);
}

UTEST(descriptors, the_rules_take_no_whole_number_below_1_as_a_power_of_two)
{
    ASSERT_EQ(xtract_rule_is_power_of_two(1), 1);
    ASSERT_EQ(xtract_rule_is_power_of_two(64), 1);
    ASSERT_EQ(xtract_rule_is_power_of_two(0), 0);
    ASSERT_EQ(xtract_rule_is_power_of_two(-64), 0);
    ASSERT_EQ(xtract_rule_is_power_of_two(LLONG_MIN), 0);
}
