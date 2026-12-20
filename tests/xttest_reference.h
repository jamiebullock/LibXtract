/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#ifndef XTTEST_REFERENCE_H
#define XTTEST_REFERENCE_H

/* Values in order: those of prefix, then those of cycle taken repeats
 * times. Values that do not repeat are all in prefix, and a part that is
 * absent has a count of 0 */
typedef struct xttest_reference_values_
{
    const double *prefix;
    int prefix_count;
    const double *cycle;
    int cycle_count;
    int repeats;
} xttest_reference_values;

/* A series of data */
typedef struct xttest_reference_series_
{
    /* The name of its file in tests/reference/series */
    const char *name;
    xttest_reference_values values;
} xttest_reference_series;

/* What a record varies from the record of its feature that varies nothing,
 * which has the typical count of values and every setting at its default */
typedef enum xttest_varies_
{
    XTTEST_VARIES_UNSTATED,
    XTTEST_VARIES_NOTHING,
    XTTEST_VARIES_COUNT_LEAST,
    XTTEST_VARIES_COUNT_SMALL,
    XTTEST_VARIES_COUNT_LARGE,
    XTTEST_VARIES_SIGN,
    XTTEST_VARIES_CONSTANT,
    XTTEST_VARIES_LEVEL_UP,
    XTTEST_VARIES_LEVEL_DOWN,
    XTTEST_VARIES_THRESHOLD,
    XTTEST_VARIES_SETTING,
    XTTEST_VARIATIONS
} xttest_varies;

/* One call of a feature and the result a source of reference values gives
 * for it */
typedef struct xttest_reference_record_
{
    int feature;
    /* The data, or NULL for a feature that takes none */
    const xttest_reference_series *series;
    /* What the feature is given as argv: the value of each argument in the
     * order of the feature's descriptor, as doubles or as ptrdiff_t, or NULL for
     * a feature that has none */
    const void *arguments;
    xttest_varies varies;
    /* For XTTEST_VARIES_SETTING, the index of the argument that is varied */
    int setting;
    /* For a feature whose argument is an object, the name of the function
     * that builds it, one of those the argument lists, and its parameters
     * in that function's order: argv is the object built from them. Both
     * NULL for any other feature, and for an optional object that the
     * record leaves out */
    const char *builder;
    const double *parameters;
    /* The elements of the result. A record whose `base` is not NULL gives
     * none: its expected values are those of `base`, the record of its
     * feature in the same file that varies nothing, each times `times`, a
     * power of two */
    xttest_reference_values expected;
    const struct xttest_reference_record_ *base;
    double times;
    /* The most an element of the result may differ from its expected value,
     * as a fraction of the largest magnitude among the expected values */
    double tolerance;
} xttest_reference_record;

/* The records of one file in tests/reference/values */
typedef struct xttest_reference_source_
{
    const char *id;
    const char *name;
    /* The validation level its records support: 1 compared, 2 derived,
     * 3 certified */
    int level;
    int record_count;
    const xttest_reference_record *records;
} xttest_reference_source;

/* Written from tests/reference by the build target "reference" */
extern const xttest_reference_source *const xttest_reference_sources[];
extern const int xttest_reference_source_count;

/* Makes the call of every record of the source and fails the test whose
 * utest_result this is when a call does not succeed, writes a number of
 * elements other than the record's, or writes an element further from its
 * expected value than the tolerance. A feature that reads one value a call
 * is called once for each value of the series with one object, and the
 * result of the last call is the one compared */
void xttest_reference_check(const xttest_reference_source *source, int *utest_result);

#endif
