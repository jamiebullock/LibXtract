/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2006 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

/** \mainpage
 *
 * LibXtract is a portable C99 library of feature extraction functions for time series and other numeric data. Each function takes an array of doubles and returns a number or a vector that describes it: a statistic, a measure of spectral shape, a pitch estimate, a measure of complexity. The library has a full set of audio features, and its statistical, complexity and moving-window functions make no assumption about what the numbers represent.
 *
 * A feature that depends on another takes it as an argument. The standard deviation takes the variance, and the skewness and kurtosis take the standard deviation, so the variance is computed once and passed on. A feature of the magnitude spectrum, such as the irregularity, takes the magnitude coefficients that xtract_magnitude_spectrum() writes to the first half of its result.
 *
 * A value is therefore computed once however many features use it, and features can be combined: the irregularity of a set of Mel Frequency Cepstral Coefficients is a valid call.
 *
 * All feature extraction functions follow the same prototype:
 *
 * **int xtract_function_name(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);**
 *
 * \param xtract_context *ctx points to a context, or is NULL
 * \param const double *data points to an array of doubles representing the input data
 * \param const ptrdiff_t N represents the number of elements from *data to be considered in the calculation, at most XTRACT_MAX_LENGTH
 * \param const void *argv represents an arbitrary list of arguments. Used to pass in values required by the feature calculation
 * \param double *result points to an array of doubles, or a single double representing the result of the calculation
 *
 *
 * No feature extraction function allocates. A function that needs working memory or a transform takes it from the context, which xtract_context_new() creates for a largest N, and every other function accepts NULL. The documentation of each function says how large a context it needs. One thread may use a context at a time.
 *
 * It is up to the calling function to allocate enough memory for the *data, *argv, and *result, and to free it when required. The memory of *result must not overlap the memory of *data or of *argv, unless the documentation of a function says that it may. Some feature extraction functions may also require an _init() function to be called in order to perform some initialisation. The struct xtract_function_descriptor_t is used to give an indication of recommended default values, and argc for the *argv array.
 *
 * LibXtract is developed at https://github.com/jamiebullock/LibXtract
 *
 */

#ifndef XTRACT_H
#define XTRACT_H

#ifdef __cplusplus
extern "C"
{
#endif

    /**
     * \file libxtract.h
     * \brief main header file and API definition
     */

#include "xtract_context.h"
#include "xtract_features.h"
#include "xtract_scalar.h"
#include "xtract_vector.h"
#include "xtract_delta.h"
#include "xtract_multivariate.h"
#include "xtract_grid.h"
#include "xtract_stateful.h"
#include "xtract_macros.h"
#include "xtract_helper.h"

    /** \defgroup libxtract API
     *
     * Defines a very simple API that provides access to the functions in the library
     * @{
     */

#define XTRACT_FEATURES XTRACT_FEATURE_COUNT

    /** \brief Enumeration of feature types */
    enum xtract_feature_types_
    {
        XTRACT_SCALAR,
        XTRACT_VECTOR,
        XTRACT_DELTA
    };

    /** \brief Mel filterbank gain styles for xtract_init_mel_filterbank(): XTRACT_EQUAL_GAIN gives every filter a peak gain of 1; XTRACT_EQUAL_AREA scales each filter's height inversely to its bandwidth so that every filter has the same area (Ganchev, Fakotakis and Kokkinakis 2005, section 2.3, equations 17 and 18), with the first filter's peak gain 1 */
    enum xtract_mel_filterbank_styles_
    {
        XTRACT_EQUAL_GAIN,
        XTRACT_EQUAL_AREA
    };

    enum xtract_lnorm_filter_types_
    {
        XTRACT_NO_LNORM_FILTER,
        XTRACT_POSITIVE_SLOPE,
        XTRACT_NEGATIVE_SLOPE
    };

    /** \brief Enumeration of return codes
     *
     * Every feature function returns one of these. A code other than XTRACT_SUCCESS means the result is not usable.
     *
     * XTRACT_ARGUMENT_ERROR: the caller broke the function's contract: N below the documented minimum, a NULL argv where one is required, an argv value outside its documented range, an element of the data outside its documented range, or more elements than the fixed table the function applies. A NaN is outside every documented range. A scalar result is set to 0, a vector result is left untouched, and nothing is computed.
     *
     * XTRACT_NO_RESULT: the arguments are valid but the data has no answer, such as a zero amplitude sum, a zero denominator or no periodicity. The result is set to 0, except that an array of the layout XTRACT_SPECTRAL has every element empty, its coefficient 0 and its frequency XTRACT_EMPTY_FREQUENCY, and every element of an array of frequencies is XTRACT_EMPTY_FREQUENCY.
     *
     * XTRACT_BAD_STATE: the context the function needs is missing or was created for fewer elements, or the state, kernel, filterbank, window or cosine table it is given was created for a different size. The result is left untouched.
     */
    enum xtract_return_codes_
    {
        XTRACT_SUCCESS,
        XTRACT_BAD_STATE,
        XTRACT_NO_RESULT,
        XTRACT_ARGUMENT_ERROR
    };

    /** \brief Subband scales */
    enum xtract_subband_scales_
    {
        XTRACT_OCTAVE_SUBBANDS,
        XTRACT_LINEAR_SUBBANDS
    };

    /** \brief Enumeration of the types of what argv points to: an array of XTRACT_FLOAT or XTRACT_INT values with one element for each argument, or one object of another type, which is then the only argument */
    typedef enum type_
    {
        XTRACT_FLOAT, /* a double */
        XTRACT_INT,   /* a ptrdiff_t */
        XTRACT_FILTERBANK,
        XTRACT_CQT_KERNEL,
        XTRACT_LAST_N_STATE,
        XTRACT_INTARRAY, /* an array of ptrdiff_t that a function of the library fills */
        XTRACT_WINDOW,
        XTRACT_DCT_TABLE
    } xtract_type_t;

    /** \brief Enumeration of units
     *
     * A feature has one unit for its result. The unit of an array whose first half is coefficients and whose second half is their frequencies, as in the layout XTRACT_SPECTRAL, is the unit of the coefficients.
     */
    typedef enum unit_
    {
        /* a unit added later goes at the end, so that the values stay stable
         * across releases */
        XTRACT_UNIT_NONE,        /* dimensionless */
        XTRACT_UNIT_ANY,         /* the unit of the input, whatever that is */
        XTRACT_UNIT_ANY_SQUARED, /* the square of the input's unit */
        XTRACT_UNIT_ANY_CUBED,   /* the cube of the input's unit */
        XTRACT_HERTZ,
        XTRACT_HERTZ_SQUARED,
        XTRACT_PER_HERTZ,
        XTRACT_SECONDS,
        XTRACT_PER_SECOND,
        XTRACT_DECIBELS,
        XTRACT_PERCENT,
        XTRACT_BINS,
        XTRACT_MIDI_CENT,
        XTRACT_SONE,
        XTRACT_ACUM,
        XTRACT_RADIANS
    } xtract_unit_t;

    /** \brief Boolean */
    typedef enum
    {
        XTRACT_FALSE,
        XTRACT_TRUE
    } xtract_bool_t;

    /** \brief Window types */
    enum xtract_window_types_
    {
        XTRACT_GAUSS,
        XTRACT_HAMMING,
        XTRACT_HANN,
        XTRACT_BARTLETT,
        XTRACT_TRIANGULAR,
        XTRACT_BARTLETT_HANN,
        XTRACT_BLACKMAN,
        XTRACT_KAISER,
        XTRACT_BLACKMAN_HARRIS_92,
        XTRACT_BLACKMAN_HARRIS_67,
        XTRACT_BLACKMAN_HARRIS_61
    };

    /** \brief Enumeration of vector format types*/
    typedef enum xtract_vector_
    {
        /* N/2 magnitude, power or log coefficients and N/2 frequencies */
        XTRACT_SPECTRAL,
        /* N spectral amplitudes */
        XTRACT_SPECTRAL_MAGNITUDES,
        /* N/2 magnitude, power or log peak coefficients and N/2
         * frequencies */
        XTRACT_SPECTRAL_PEAKS,
        /* N spectral peak amplitudes */
        XTRACT_SPECTRAL_PEAKS_MAGNITUDES,
        /* N spectral peak frequencies */
        XTRACT_SPECTRAL_PEAKS_FREQUENCIES,
        /* N/2 magnitude, power or log harmonic peak coefficients and N/2
         * frequencies */
        XTRACT_SPECTRAL_HARMONICS,
        /* N spectral harmonic amplitudes */
        XTRACT_SPECTRAL_HARMONICS_MAGNITUDES,
        /* N spectral harmonic frequencies */
        XTRACT_SPECTRAL_HARMONICS_FREQUENCIES,
        XTRACT_AUTOCORRELATION_COEFFS,
        XTRACT_ARBITRARY_SERIES,
        XTRACT_AUDIO_SAMPLES,
        /* One value for each filter of a filterbank */
        XTRACT_FILTERBANK_COEFFS,
        XTRACT_LPC_COEFFS,
        XTRACT_LPCC_COEFFS,
        XTRACT_BARK_COEFFS,
        XTRACT_SUBFRAMES,
        XTRACT_NO_DATA,
        /* N/2 real parts and N/2 imaginary parts, as xtract_spectrum() and
         * xtract_spectrum_with_nyquist() give */
        XTRACT_SPECTRAL_COMPLEX,
        /* 12 pitch class values from C to B */
        XTRACT_CHROMA_COEFFS,
        /* Series of equal length, one after another */
        XTRACT_CHANNELS,
        /* The rows of a square matrix, one after another */
        XTRACT_SQUARE_MATRIX,
        /* The rows of a grid of equal width, one after another */
        XTRACT_GRID,
        /* The sum of a grid and its 7 central moments of the second and third orders */
        XTRACT_CENTRAL_MOMENT_COEFFS,
        /* The 7 normalised moments of a grid of the second and third orders */
        XTRACT_NORMALISED_MOMENT_COEFFS,
        /* One value, read from the first element whatever N is */
        XTRACT_SINGLE_VALUE
    } xtract_vector_t;

    /** \brief Enumeration of the kinds of argument, which say where the value of an argument comes from */
    typedef enum xtract_argument_kind_
    {
        XTRACT_ARGUMENT_RESULT,   /* the result of another feature */
        XTRACT_ARGUMENT_PROPERTY, /* a property of the data, which whoever made the data knows */
        XTRACT_ARGUMENT_OBJECT,   /* an object that a function of the library builds */
        XTRACT_ARGUMENT_SETTING   /* a value the caller chooses */
    } xtract_argument_kind_t;

    /** \brief Enumeration of the properties of data that an argument can be
     *
     * The caller knows the properties of its own data. A result has the length its feature writes, and the levels are those a setting of xtract_quantise() gives its result, which the result_property member of that setting states. Its other properties are those of the data the feature was given: the bin spacing of a spectrum is the sample rate of the series divided by its length, which is the transform size.
     */
    typedef enum xtract_property_
    {
        XTRACT_PROPERTY_NONE,           /* not a property */
        XTRACT_PROPERTY_LENGTH,         /* the number of elements, the N of the call */
        XTRACT_PROPERTY_SAMPLE_RATE,    /* in hertz */
        XTRACT_PROPERTY_TRANSFORM_SIZE, /* the number of samples a spectrum was made from */
        XTRACT_PROPERTY_BIN_SPACING,    /* the sample rate divided by the transform size, in hertz */
        XTRACT_PROPERTY_WIDTH,          /* the number of elements in each row of a grid */
        XTRACT_PROPERTY_SERIES,         /* the number of series the data comprises */
        XTRACT_PROPERTY_LEVELS          /* the number of levels the elements were quantised to */
    } xtract_property_t;

    /** \brief Enumeration of the orders a feature requires of the frequencies of an array of coefficients and frequencies
     *
     * An array that is not in the order its feature requires is an argument error.
     */
    typedef enum xtract_frequency_order_
    {
        XTRACT_NO_FREQUENCIES,             /* the layout has no frequencies */
        XTRACT_FREQUENCIES_IN_ANY_ORDER,   /* the feature requires no order */
        XTRACT_FREQUENCIES_NOT_DESCENDING, /* no frequency is a NaN, and none is below that of an element before it. An element whose frequency is below 0 is empty and is passed over */
        XTRACT_FREQUENCIES_ASCENDING,      /* the first frequency is at least 0 and each other one is finite and above the one before it */
        XTRACT_FREQUENCIES_EQUAL_STEPS     /* the first frequency is 0, the second is the step, above 0 and finite, and frequency i is i times the step to within a billionth of the step */
    } xtract_frequency_order_t;

    /** \brief Enumeration of the data a result that a feature takes as an argument is the result of
     *
     * When a feature is called to give such a result, the data that result is to be of is the data of each XTRACT_SUBJECT_ANY argument the feature has in turn: the variance that xtract_standard_deviation() takes is the variance of the data the standard deviation is wanted of.
     */
    typedef enum xtract_subject_
    {
        XTRACT_SUBJECT_ANY,   /* the data the caller wants the feature's own result to be of, the same for each such argument of one feature */
        XTRACT_SUBJECT_INPUT, /* the data the feature itself is given */
        XTRACT_SUBJECT_SOURCE /* the data the feature's input was made from, e.g. the signal behind a spectrum */
    } xtract_subject_t;

    /** \brief Enumeration of the parts of a result that can be a quantity */
    typedef enum xtract_part_
    {
        XTRACT_PART_WHOLE,
        XTRACT_PART_FIRST_HALF,
        XTRACT_PART_FROM_ONE_BEFORE_THE_SECOND_HALF, /* the element before the second half, then the second half */
        XTRACT_PART_FIRST_HALF_FROM_ONE              /* the first half without its first element */
    } xtract_part_t;

    /** \brief Enumeration of tags. Each states something that a feature, or the object a function builds for one, assumes about the data, and a descriptor has the sum of its tags. A tag holds for the data of a call when the feature has it or the function that built the call's object has it */
    enum xtract_tags_
    {
        XTRACT_TAG_SOUND = 1 /* the feature or the object applies a model of hearing or a musical scale, so the data is sound */
    };

    /** \brief Enumeration of the roles a published source has for a feature, or for the object a function builds */
    typedef enum xtract_source_role_
    {
        XTRACT_SOURCE_ORIGIN,     /* the work that introduced the measure or the object */
        XTRACT_SOURCE_FORMULATION /* the work whose formulation the library computes, where it differs from the origin */
    } xtract_source_role_t;

    /** \brief A published work that defines a feature, or the object a function builds */
    typedef struct xtract_source_
    {
        xtract_source_role_t role;  /**< what the work is to the feature or the object */
        int author_count;           /**< the number of entries of authors, at least 1 */
        const char *const *authors; /**< the family names of the authors, in the order the work gives them */
        int year;                   /**< the year of publication, or 0 where it is not yet recorded */
        const char *title;          /**< the title of the work, or NULL where it is not yet recorded */
        const char *venue;          /**< the journal, proceedings, book or report it appeared in, e.g. "PhD thesis, University of Copenhagen", or NULL where it is not yet recorded */
        const char *locator;        /**< where in the work the definition is, e.g. "equation 7" or "section 6.1.7", or NULL */
        const char *permalink;      /**< a persistent identifier with its scheme, e.g. "doi:10.1121/1.426277", "hdl:1721.1/33941" or an https URL, or NULL where the work has none */
    } xtract_source_t;

    /** \brief A value of a setting that has a name */
    typedef struct xtract_named_value_
    {
        const char *name;               /**< the name of the value, e.g. "equal_area", or NULL for a value in the range that is not one the setting takes */
        int source_count;               /**< the number of entries of sources, or 0 for a value that has no source of its own */
        const xtract_source_t *sources; /**< the published works that define what the value selects, its origin first, or NULL when source_count is 0 */
    } xtract_named_value_t;

    struct xtract_quantity_;

    /** \brief A feature whose result is a quantity, and what makes it so */
    typedef struct xtract_provider_
    {
        int feature;                          /**< the feature, as given in the enumeration xtract_features_ */
        xtract_part_t part;                   /**< the part of its result that is the quantity */
        const struct xtract_quantity_ *given; /**< what the feature must be given as its data, or NULL when any data it accepts will do */
    } xtract_provider_t;

    /** \brief Something an argument or the data of a feature accepts, and the features that provide it */
    typedef struct xtract_quantity_
    {
        const char *name;                   /**< the name of a feature, or a name for a part of a result or for what several features provide, e.g. "fundamental" */
        xtract_bool_t is_scalar;            /**< it is one value; otherwise an array */
        xtract_vector_t format;             /**< the layout of the array, which for a part of a result differs from the layout its feature states for the whole. XTRACT_ARBITRARY_SERIES for a scalar */
        int provider_count;                 /**< the number of features that provide it, at least 1 */
        const xtract_provider_t *providers; /**< the features whose result is this quantity, the usual one first */
    } xtract_quantity_t;

    struct xtract_argument_descriptor_;

    /** \brief What the library records about one function that builds an object for a feature */
    typedef struct xtract_builder_descriptor_
    {
        const char *name;                               /**< the name of the function without the xtract_ prefix, e.g. "init_mel_filterbank" */
        const char *title;                              /**< a name for the object to show to a person, e.g. "Mel Filterbank" */
        const char *description;                        /**< what the function does, in a sentence */
        int source_count;                               /**< the number of entries of sources, or 0 for an object that has no definition of its own, or that has a source for each value of a setting */
        const xtract_source_t *sources;                 /**< the published works that define the object, its origin first, or NULL when source_count is 0 */
        unsigned int tags;                              /**< the sum of its tags, as given in the enumeration xtract_tags_ */
        xtract_type_t type;                             /**< the type of the object */
        xtract_bool_t is_per_stream;                    /**< the object is the state of one stream of data, which the feature changes; any other object can be shared */
        int argc;                                       /**< the number of parameters the function takes */
        const struct xtract_argument_descriptor_ *argv; /**< the parameters of the function in order, each a property or a setting */
        const char *relation;                           /**< what the parameters must meet beside the range of each: an expression in the names of the parameters that is true for them, in the notation xtract_length_is_accepted() states, or NULL when they need meet nothing more. The function builds no object from parameters that do not meet it */

        void *(*build)(const double *parameters); /**< calls the function with the argc values of parameters, one for each parameter in order. Returns the object, or NULL if a value is out of range, a value for a parameter of type XTRACT_INT is not a whole number, or allocation fails */
        void (*release)(void *object);            /**< frees an object that build returned; NULL is allowed */
    } xtract_builder_descriptor_t;

    /** \brief What the library records about one argument of a feature, or one parameter of a function that builds an object
     *
     * The fields after max are read according to kind: accepts and subject for XTRACT_ARGUMENT_RESULT, data_property for XTRACT_ARGUMENT_PROPERTY, builder_count, builders and is_optional for XTRACT_ARGUMENT_OBJECT, and result_property and the rest for XTRACT_ARGUMENT_SETTING.
     */
    typedef struct xtract_argument_descriptor_
    {
        const char *name;            /**< a name for the argument, which no other argument of the feature has */
        xtract_argument_kind_t kind; /**< where its value comes from */
        xtract_type_t type;          /**< the type of the element of argv that holds it, or of the object argv points to */
        xtract_unit_t unit;          /**< the unit of its value */
        double min;                  /**< the least value of its range, or XTRACT_UNBOUNDED_MIN when it has no lower bound. The range includes both its ends and no NaN, and a relation can refuse values in it. An argument whose values are whole numbers has both ends, neither further from 0 than XTRACT_MAX_LENGTH */
        double max;                  /**< the greatest value of its range, or XTRACT_UNBOUNDED_MAX when it has no upper bound */

        const xtract_quantity_t *accepts; /**< what the argument accepts. Its providers are where the value usually comes from: the function takes any value in the range */
        xtract_subject_t subject;         /**< the data that the result is the result of */

        xtract_property_t data_property; /**< which property of the data it is */

        xtract_property_t result_property; /**< for a setting, the property of the result that its value is, or XTRACT_PROPERTY_NONE */

        int builder_count;                                  /**< the number of entries of builders, at least 1 */
        const xtract_builder_descriptor_t *const *builders; /**< the functions that build the objects the feature's definition is stated for, the usual one first. The function takes any object of the type, and the validation level holds for the objects these build */
        xtract_bool_t is_optional;                          /**< argv may be NULL in place of the object */

        double default_value;               /**< the value to use when the caller has none of its own */
        xtract_bool_t is_whole;             /**< only whole numbers are values */
        int value_count;                    /**< the number of entries of values, or 0 when no value has a name */
        const xtract_named_value_t *values; /**< one record for each value from min to max, or NULL when value_count is 0 */
    } xtract_argument_descriptor_t;

    /** \brief What the library records about one feature, as xtract_descriptor() gives it */
    typedef struct xtract_function_descriptor_
    {
        int id; /**< the feature, as given in the enumeration xtract_features_ */

        const char *name;               /**< the name of the feature's function without the xtract_ prefix, e.g. "spectral_centroid". A feature keeps its name in every release, and its number in the enumeration may change, so a stored reference to a feature is its name */
        const char *title;              /**< a name to show to a person, e.g. "Spectral Centroid" */
        const char *description;        /**< what the feature is, in a sentence */
        int source_count;               /**< the number of entries of sources, or 0 for a feature the library defines itself */
        const xtract_source_t *sources; /**< the published works that define the feature, its origin first, or NULL when source_count is 0 */
        int validation_level;           /**< how far the results have been checked against values computed independently of the library: 3 certified by a machine-checked proof, 2 derived from the definition or from certified published data, 1 compared with an independent implementation, 0 not checked. The level holds for the inputs the checks use, on every platform the library is tested on. The page \ref definitions lists each feature's definition, sources and level */

        unsigned int tags; /**< the sum of its tags, as given in the enumeration xtract_tags_ */

        /** \brief The data the feature is given */
        struct
        {
            xtract_vector_t format;                  /**< the layout of the array */
            xtract_unit_t unit;                      /**< the unit of its elements */
            double min;                              /**< the least value of an element, or XTRACT_UNBOUNDED_MIN when the elements have no lower bound. The range includes both its ends, and an element outside it, as a NaN is, is an argument error. In a layout of coefficients and frequencies the range is that of a coefficient */
            double max;                              /**< the greatest value of an element, or XTRACT_UNBOUNDED_MAX when the elements have no upper bound or their bound depends on an argument */
            xtract_frequency_order_t frequencies;    /**< the order the feature requires of the frequencies, or XTRACT_NO_FREQUENCIES when the layout has none */
            int accept_count;                        /**< the number of entries of accepts, or 0 when only the caller has such data */
            const xtract_quantity_t *const *accepts; /**< the quantities the feature's definition is stated for, the one its sources use first, or NULL when accept_count is 0. The function takes any array of the layout, and the validation level holds for these quantities only. When frames is 2, each frame is the quantity */
            int frames;                              /**< 2 when the data is two frames of equal length one after the other, successive results of one feature with the current one first, and 1 otherwise */
            const char *lengths;                     /**< the numbers of elements N the feature accepts: an expression in N and the names of its arguments that is true for them, in the notation and as xtract_length_is_accepted() states. For XTRACT_SINGLE_VALUE the feature reads one element, and N is the length of its result */
        } data;

        int argc;                                 /**< the number of arguments */
        const xtract_argument_descriptor_t *argv; /**< one record for each argument in order, or NULL when argc is 0 */
        const char *relation;                     /**< what the arguments must meet beside the range of each: an expression in the names of the arguments that is true for them, in the notation xtract_length_is_accepted() states, as xtract_arguments_are_accepted() evaluates it, or NULL when the arguments need meet nothing more */

        xtract_bool_t is_scalar; /**< the result is one value, described by result.scalar; otherwise an array, described by result.vector */
        xtract_bool_t is_delta;  /**< the feature is declared in xtract_delta.h */

        /** \brief The result. A range of XTRACT_UNKNOWN_MIN or XTRACT_UNKNOWN_MAX is one that is not determined */
        union {
            /** \brief A scalar result */
            struct
            {
                double min;         /**< the least value, or XTRACT_UNBOUNDED_MIN */
                double max;         /**< the greatest value, or XTRACT_UNBOUNDED_MAX */
                xtract_unit_t unit; /**< the unit of the value */
            } scalar;

            /** \brief A vector result */
            struct
            {
                xtract_vector_t format; /**< the layout of the array */
                xtract_unit_t unit;     /**< the unit of its elements */
                const char *length;     /**< the number of elements the feature writes: an expression in N and the names of its arguments in the notation xtract_length_is_accepted() states, as xtract_result_length() evaluates it */
            } vector;

        } result;

    } xtract_function_descriptor_t;

    /**
     *
     * \brief An array of pointers to functions that perform the extraction
     *
     * Every function takes the same five arguments:
     *
     * - *ctx: a pointer to a context, or NULL
     * - *data: a pointer to the start of the input data (usually the first element in an array)
     * - N: the number of elements to be processed
     * - *argv: an arbitrary number of additional arguments, used to pass additional parameters to the function being called. All arguments are compulsory!
     * - *result: a pointer to the first element in the result
     *
     * Each function will iterate over N array elements, the first of which is
     * pointed to by *data. It is up to the calling function to ensure that the array is in the format expected by the function being called.
     *
     * For scalar and delta features, *result will point to a single value.
     *
     * For vector features it will point to the first element in an array.
     *
     * Memory for this array must be allocated and freed by the calling
     * function.
     *
     * All functions return an integer error code as described in the enumeration
     * return_codes_
     *
     * example:<br>
     * \verbatim
    #include <stdio.h>
    #include "libxtract.h"

    int main(void) {
    double values[] = {1.0, 2.0, 3.0, 4.0, 5.0};
    ptrdiff_t N = 5;
    double mean;

    xtract[XTRACT_MEAN](NULL, values, N, NULL, &mean);

    printf("Mean = %.2f\n", mean);
    }
    \endverbatim
     * The calling function may additionally make some tests against the value returned by xtract
     *
     */
    extern int (*xtract[XTRACT_FEATURES])(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result);

    /** \brief The filterbank that xtract_filterbank_energies(), xtract_filterbank_cepstrum() and the other filterbank features apply, built by xtract_init_mel_filterbank(), xtract_init_gammatone_filterbank() or xtract_init_filterbank() and freed by xtract_free_filterbank() */
    typedef struct xtract_filterbank_ xtract_filterbank;

    /** \brief Build a mel filterbank
     *
     * The filterbank has n_filters triangular filters on n_filters + 2 points equally spaced on the mel scale 1127 ln(1 + f / 700) (Makhoul and Cosell 1976, equation 3) from freq_min to freq_max: filter n rises from point n to its peak at point n + 1 and falls to point n + 2 (Rabiner and Juang 1993, section 4.5.6; the HTK Book, section 5.4). Each filter has a gain for each of the N / 2 bins of an N-point transform from DC upward, bin k being at frequency k * sr / N.
     *
     * \param N: the size of the transform the filters will be applied to, from 2 to XTRACT_MAX_LENGTH and even
     * \param sr: the sample rate in Hz, finite and above 0
     * \param style: XTRACT_EQUAL_GAIN or XTRACT_EQUAL_AREA, as given in the enumeration xtract_mel_filterbank_styles_
     * \param freq_min: the frequency in Hz at which the first filter starts to rise, finite and at least 0
     * \param freq_max: the frequency in Hz at which the last filter falls to 0, finite and above freq_min
     * \param n_filters: the number of filters, from 2 to XTRACT_MAX_LENGTH
     * \return a pointer to the filterbank, or NULL if an argument is out of range or allocation fails
     */
    xtract_filterbank *xtract_init_mel_filterbank(const ptrdiff_t N, const double sr, const int style, const double freq_min, const double freq_max, const ptrdiff_t n_filters);

    /** \brief Build a gammatone filterbank
     *
     * The filterbank has n_filters gammatone filters whose centre frequencies are equally spaced on the ERB-rate scale of Glasberg and Moore (1990) from freq_min to freq_max. Each filter has a gain for each of the N / 2 bins of an N-point transform from DC upward, bin k being at frequency k * sr / N: the power response of a fourth-order gammatone filter whose bandwidth parameter is 1.019 times the equivalent rectangular bandwidth (ERB) at its centre frequency (Holdsworth et al. 1988, equation 3 and table 1), so that the continuous response has an equivalent rectangular bandwidth of one ERB. The gains sampled at the bins need not add up to that bandwidth: a filter centred near 0 Hz has half its response at negative frequencies, and bins wide beside the ERB sample the response coarsely.
     *
     * \param N: the size of the transform the filters will be applied to, from 2 to XTRACT_MAX_LENGTH and even
     * \param sr: the sample rate in Hz, finite and above 0
     * \param freq_min: the centre frequency of the first filter in Hz, finite and at least 0
     * \param freq_max: the centre frequency of the last filter in Hz, finite and above freq_min
     * \param n_filters: the number of filters, from 2 to XTRACT_MAX_LENGTH
     * \return a pointer to the filterbank, or NULL if an argument is out of range or allocation fails
     */
    xtract_filterbank *xtract_init_gammatone_filterbank(const ptrdiff_t N, const double sr, const double freq_min, const double freq_max, const ptrdiff_t n_filters);

    /** \brief Build a filterbank from the gains of the caller's own filters
     *
     * \param N: the size of the transform the filters will be applied to, from 2 to XTRACT_MAX_LENGTH and even
     * \param n_filters: the number of filters, from 1 to XTRACT_MAX_LENGTH
     * \param *gains: a pointer to an array of n_filters * (N / 2) doubles, which is copied: the gain of the first filter at each of the N / 2 bins of the transform from DC upward, then the gains of the second filter, and so on
     * \return a pointer to the filterbank, or NULL if an argument is out of range or allocation fails
     */
    xtract_filterbank *xtract_init_filterbank(const ptrdiff_t N, const ptrdiff_t n_filters, const double *gains);

    /** \brief Free a filterbank as allocated by xtract_init_mel_filterbank(), xtract_init_gammatone_filterbank() or xtract_init_filterbank()
     *
     * \param *filterbank: a pointer to a filterbank, or NULL
     */
    void xtract_free_filterbank(xtract_filterbank *filterbank);

    /** \brief A function to initialise bark filter bounds
     *
     * There are XTRACT_BARK_BANDS bands. Their edges are the Bark band edges from 0 Hz to 15500 Hz as Smith and Abel (1999) give them, with the edge at 20500 Hz that they add above the 24 critical bands of Zwicker (1961), whose first band starts at 20 Hz. The last two bands run from 15500 Hz to 20500 Hz and from 20500 Hz to the Nyquist frequency
     *
     * A pointer to an array of XTRACT_BARK_BANDS ptrdiff_t must be passed in, and is populated with the first bin whose frequency is at or above the lower edge of each band, on the bin grid of an N-point transform with DC at bin 0. The spectrum these limits are applied to by xtract_bark_coefficients() therefore has N / 2 elements, element k being bin k
     *
     * \param N: the size of the transform the band limits will be applied to, from 2 to XTRACT_MAX_LENGTH
     * \param sr: the sample rate in Hz, finite and above 0
     * \param *band_limits: a pointer to an array of XTRACT_BARK_BANDS ptrdiff_t
     * \return XTRACT_SUCCESS, or XTRACT_ARGUMENT_ERROR, with the array left untouched, if an argument is out of range or the highest band would start above bin XTRACT_MAX_LENGTH
     */
    int xtract_init_bark(const ptrdiff_t N, const double sr, ptrdiff_t *band_limits);

    /** \brief The window that xtract_windowed() applies, built by xtract_init_window() and freed by xtract_free_window() */
    typedef struct xtract_window_ xtract_window;

    /** \brief Make a window of a given type and return a pointer to it
     *
     * Every window is periodic: element n of N is the window's value at n / N of its length, and the N values are one period of it. The page \ref definitions gives the formula and the sources of each type. The Gauss window has an alpha of 2.5, a standard deviation of 0.4 of half its length, and the Kaiser window an alpha of 3, as Harris (1978) defines the alpha of each. A Blackman-Harris window is named by the level Harris (1978) gives for its highest sidelobe: 92 dB below the main lobe for the window of four terms, and 67 and 61 dB for the two of three terms. In a window of 256 values or more the highest sidelobes are about 92.0, 70.8 and 62.0 dB below the main lobe
     *
     * \param N: the size of the window, from 2 to XTRACT_MAX_LENGTH
     * \param type: the type of the window as given in the enumeration xtract_window_types_
     * \return a pointer to the window, or NULL if an argument is out of range or allocation fails
     */
    xtract_window *xtract_init_window(const ptrdiff_t N, const int type);

    /** \brief Get the number of values of a window
     *
     * \param *window: a pointer to a window as allocated by xtract_init_window()
     * \return N, the size the window was made for
     */
    ptrdiff_t xtract_window_length(const xtract_window *window);

    /** \brief Get the values of a window
     *
     * \param *window: a pointer to a window as allocated by xtract_init_window()
     * \return a pointer to the N values of the window, element n being its value at n / N of its length, valid until the window is freed
     */
    const double *xtract_window_values(const xtract_window *window);

    /** \brief Free a window as allocated by xtract_init_window()
     *
     * \param *window: a pointer to a window as allocated by xtract_init_window(), or NULL
     */
    void xtract_free_window(xtract_window *window);

    /** \brief The cosine table that xtract_dct() applies, built by xtract_init_dct() and freed by xtract_free_dct() */
    typedef struct xtract_dct_table_ xtract_dct_table;

    /** \brief A function to initialise a cosine table for xtract_dct()
     *
     * \param N: the transform size, from 1 to XTRACT_MAX_LENGTH
     * \return a pointer to the table, or NULL if N is out of range or allocation fails
     */
    xtract_dct_table *xtract_init_dct(const ptrdiff_t N);

    /** \brief Free a table as allocated by xtract_init_dct()
     *
     * \param *table: a pointer to a table as allocated by xtract_init_dct(), or NULL
     */
    void xtract_free_dct(xtract_dct_table *table);

    /** \brief The kernel xtract_cqt() applies, built by xtract_init_cqt() and freed by xtract_free_cqt() */
    typedef struct xtract_cqt_kernel_ xtract_cqt_kernel;

    /** \brief Build a constant-Q kernel for xtract_cqt()
     *
     * The kernel has n_bins bands, bins_per_octave to the octave from fmin upward, each analysing Q cycles of its centre frequency through the Hamming window 25/46 - 21/46 cos(2 pi n / L) of its length L, where Q = 1 / (2^(1 / bins_per_octave) - 1), and dividing by L (Brown and Puckette 1992, pages 2698-2699). A tone at a band's centre frequency reads about 25/92 of its amplitude: half of it, times the mean of the window. Brown and Puckette leave out the coefficients below a fixed value, MINVAL, and threshold is a fraction of the largest coefficient of the band. That coefficient is about 25/46, so a MINVAL of 0.15 is a threshold of about 0.28. Building the kernel evaluates every band at every bin of the transform, so it is done once and kept for every frame of the same size.
     *
     * \param N: the size of the transform whose spectrum xtract_cqt() will be given, from 2 to XTRACT_MAX_LENGTH and even. The lowest band's window must fit in N samples: Q times the sample rate divided by fmin, which for 12 bands to the octave from 32.7 Hz at 44100 Hz is about 22680, so N must then be at least 22680, and 32768 when the spectrum comes from xtract_spectrum(), whose N is a power of two
     * \param sr: the sample rate in Hz, finite and above 0
     * \param fmin: the centre frequency of the lowest band in Hz, finite and above 0; 32.7, the C two octaves below middle C, is usual
     * \param bins_per_octave: the number of bands to the octave, from 1 to XTRACT_MAX_LENGTH; 12 is usual
     * \param n_bins: the number of bands, from 1 to XTRACT_MAX_LENGTH. The highest band's passband must stay below half the sample rate: its centre frequency times 1 + 1 / (2 Q); 84 bands at 12 to the octave is usual
     * \param threshold: the fraction of a band's largest kernel coefficient below which its coefficients are left out, from 0 to 1; 0.01 is usual and 0 keeps every coefficient
     * \return a pointer to the kernel, or NULL if an argument is out of range or allocation fails
     */
    xtract_cqt_kernel *xtract_init_cqt(const ptrdiff_t N, const double sr, const double fmin, const ptrdiff_t bins_per_octave, const ptrdiff_t n_bins, const double threshold);

    /** \brief Free a kernel as allocated by xtract_init_cqt()
     *
     * \param *kernel: a pointer to a kernel as allocated by xtract_init_cqt(), or NULL
     */
    void xtract_free_cqt(xtract_cqt_kernel *kernel);

    /** \brief Get what the library records about a feature
     *
     * \param feature: a feature, as given in the enumeration xtract_features_
     * \return a pointer to the descriptor of the feature, which belongs to the library and never changes, or NULL if feature is not in the enumeration
     */
    const xtract_function_descriptor_t *xtract_descriptor(const int feature);

    /** \brief Find a feature by its name
     *
     * \param *name: the name of a feature as its descriptor gives it, e.g. "spectral_centroid"
     * \return the feature, as given in the enumeration xtract_features_, or -1 if name is NULL or no feature has that name
     */
    int xtract_feature_by_name(const char *name);

    /** \brief Report whether a feature accepts a number of elements
     *
     * The rules that descriptors state are written in a part of C that the Common Expression Language (CEL) and TinyExpr read with the same meaning, so that a caller can evaluate one with either: whole numbers, numbers with a decimal point, N, the names of the arguments and of constants of the library, parentheses, calls with their arguments separated by commas, - and ! before a value, *, /, %, +, -, <, <=, >, >=, ==, !=, && and ||, with the precedence of C, and with a comparison in parentheses where it is a side of another, since CEL gives the six comparisons one precedence. TinyExpr computes in doubles, so it gives the same value where every value on the way is at most 2^53 in magnitude. A value is a whole number, a real number or a truth value. N, a whole number, a constant and an argument whose values are whole numbers are whole; a number with a point and any other argument of type XTRACT_FLOAT are real. The two sides of an operator have one type: arithmetic and the comparisons take two whole or two real numbers, == and != also truth values, and !, && and || truth values. % takes a whole number of at least 0 and one of at least 1, and / the same, which it divides exactly, or two real numbers, except that a division by 0 may stand on the right of a side that decides the result, false before && and true before ||. Apart from such a division, && and || give the same value when their sides are evaluated in either order and in full. The functions are is_power_of_two(n), is_square(n), whether n is at most PTRDIFF_MAX and the square of a whole number of at least 1, root(n), that number or 0, real(n), the whole number n as a real number, pow(x, y) and floor(x) of real numbers, as in C, and, of an object, filter_count and filterbank_size of a filterbank, band_count and kernel_size of a constant-Q kernel, window_length of a window and capacity of the state of xtract_last_n(): the number of filters, the size of the transform, the number of bands, the size of the transform, the length and the capacity that the object was built with
     *
     * \param feature: a feature, as given in the enumeration xtract_features_
     * \param N: the number of elements
     * \param *argv: a pointer to the arguments the feature would be called with. NULL is allowed for a feature whose rule for N reads none of them
     * \return 1 if N meets the rule that the data.lengths member of the feature's descriptor states, and 0 if it does not, if N is above XTRACT_MAX_LENGTH, if feature is not in the enumeration, if argv is NULL and the rule reads an argument, or if an argument whose values are whole numbers that the rule reads is outside its range
     */
    int xtract_length_is_accepted(const int feature, const ptrdiff_t N, const void *argv);

    /** \brief Report whether the arguments of a feature meet what they must meet together
     *
     * \param feature: a feature, as given in the enumeration xtract_features_
     * \param *argv: a pointer to the arguments the feature would be called with
     * \return 1 if the arguments meet the rule that the relation member of the feature's descriptor states, or the descriptor states none, and 0 if they do not, if feature is not in the enumeration, if argv is NULL and the descriptor states a rule, or if an argument whose values are whole numbers that the rule reads is outside its range. The range of any other argument is not checked
     */
    int xtract_arguments_are_accepted(const int feature, const void *argv);

    /** \brief Get the number of elements a feature writes to its result
     *
     * \param feature: a feature, as given in the enumeration xtract_features_
     * \param N: the number of elements the feature would be called with
     * \param *argv: a pointer to the arguments the feature would be called with
     * \return the number of elements a successful call of the feature writes to *result: 1 for a scalar result, and for a vector result the value of the expression its descriptor states. -1 if xtract_length_is_accepted() gives 0 for the same feature, N and argv, if the expression reads an argument and argv is NULL, an argument whose values are whole numbers that it reads is outside its range, or xtract_arguments_are_accepted() gives 0, or if the value is below 0 or above XTRACT_MAX_LENGTH
     */
    ptrdiff_t xtract_result_length(const int feature, const ptrdiff_t N, const void *argv);
    /* Free functions */

    /** @} */

#ifdef __cplusplus
}
#endif

#endif
