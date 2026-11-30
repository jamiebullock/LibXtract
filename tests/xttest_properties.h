/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#ifndef XTTEST_PROPERTIES_H
#define XTTEST_PROPERTIES_H

#include "xtract/libxtract.h"

/* How a result follows the level of the data a feature is given */
typedef enum xttest_level_
{
    /* By the power its unit states of the factor the data grows by: 0 for a
     * unit that does not follow the data */
    XTTEST_LEVEL_UNIT,
    /* Each element moves by a multiple of the log of the level */
    XTTEST_LEVEL_LOG,
    XTTEST_LEVEL_UNSTATED
} xttest_level;

/* What a change of the data a feature is given does to its result */
typedef enum xttest_effect_
{
    XTTEST_UNSTATED,
    XTTEST_UNCHANGED,
    /* Moves by the constant added to the data */
    XTTEST_FOLLOWS,
    XTTEST_NEGATED,
    /* Reordered as the data is, element by element */
    XTTEST_REORDERED,
    XTTEST_REVERSED
} xttest_effect;

/* The condition that a law holds under */
typedef enum xttest_condition_
{
    XTTEST_ALWAYS,
    /* Every setting has its default */
    XTTEST_DEFAULT_ARGUMENTS,
    /* No value of the series equals the one before it */
    XTTEST_NO_EQUAL_NEIGHBOURS,
    /* No two values of the series are equal */
    XTTEST_NO_EQUAL_VALUES,
    /* Every value of the series is above the setting named threshold */
    XTTEST_VALUES_ABOVE_THE_THRESHOLD
} xttest_condition;

typedef struct xttest_law_
{
    xttest_effect effect;
    xttest_condition when;
} xttest_law;

/* What the properties of a feature in src/features.json say of its result,
 * at every setting the feature accepts: how it follows the level of the
 * data, and what adding a constant to the data, negating it, reordering it
 * (the pairs of coefficient and frequency of a spectrum), reversing it, or
 * swapping the two series of a feature that takes two does to it */
typedef struct xttest_properties_
{
    xttest_level level;
    xttest_law offset;
    xttest_law sign;
    xttest_law order;
    xttest_law reversal;
    xttest_law swap;
} xttest_properties;

/* Indexed by feature, written from src/features.json by the build target
 * "features" */
extern const xttest_properties xttest_property_table[XTRACT_FEATURES];

#endif
