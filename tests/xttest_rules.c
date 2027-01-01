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

#include "utest.h"
#include "xttest_driver.h"

/* The rules that descriptors publish, read by the notation that CONTRIBUTING.md
 * states and evaluated here independently of the library */

typedef enum rule_type_
{
    RULE_WHOLE,
    RULE_REAL,
    RULE_TRUTH,
    RULE_OBJECT
} rule_type;

/* A truth value is a whole number of 0 or 1. An error is a whole number
 * divided by 0, which && and || absorb when the side before it decides */
typedef struct rule_value_
{
    rule_type type;
    int is_error;
    long long whole;
    double real;
} rule_value;

typedef struct rule_reader_
{
    const char *at;
    int refused;
    int reads_argument;
    int outside;
    int overflows;
    long long n;
    const xtract_function_descriptor_t *descriptor;
    const xttest_call *call;
    const xtract_builder_descriptor_t *builder;
    const double *parameters;
} rule_reader;

static const struct
{
    const char *name;
    long long value;
} rule_constants[] = {
    {"XTRACT_BARK_BANDS", XTRACT_BARK_BANDS},
    {"XTRACT_LINEAR_SUBBANDS", XTRACT_LINEAR_SUBBANDS},
    {"XTRACT_MAX_LENGTH", XTRACT_MAX_LENGTH},
    {"XTRACT_MAX_SIDE", XTRACT_MAX_SIDE},
    {"XTRACT_OCTAVE_SUBBANDS", XTRACT_OCTAVE_SUBBANDS},
    {"XTRACT_PITCH_CLASSES", XTRACT_PITCH_CLASSES},
};

/* Each function of an object, and the parameter of the object's builder
 * that it gives */
static const struct
{
    const char *function;
    const char *parameter;
} rule_object_functions[] = {
    {"filter_count", "n_filters"},
    {"filterbank_size", "transform_size"},
    {"band_count", "n_bins"},
    {"kernel_size", "transform_size"},
    {"window_length", "length"},
    {"capacity", "capacity"},
};

static rule_value rule_or(rule_reader *reader);

static rule_value rule_whole(long long whole)
{
    rule_value value = {RULE_WHOLE, 0, whole, 0.0};

    return value;
}

static rule_value rule_truth(int truth)
{
    rule_value value = {RULE_TRUTH, 0, truth != 0, 0.0};

    return value;
}

static rule_value rule_refuse(rule_reader *reader)
{
    rule_value value = {RULE_WHOLE, 1, 0, 0.0};

    reader->refused = 1;
    return value;
}

static void rule_skip_spaces(rule_reader *reader)
{
    while (*reader->at == ' ')
        reader->at++;
}

/* Whether the text at the reader starts with the operator, which is then
 * passed. An operator that is the start of a longer one is not matched */
static int rule_take(rule_reader *reader, const char *op)
{
    const size_t length = strlen(op);

    rule_skip_spaces(reader);
    if (strncmp(reader->at, op, length) != 0)
        return 0;
    if (length == 1 && strchr("<>=!&|", op[0]) != NULL && reader->at[1] == '=')
        return 0;
    if (length == 1 && (op[0] == '&' || op[0] == '|') && reader->at[1] == op[0])
        return 0;
    reader->at += length;
    return 1;
}

static int rule_is_number(const rule_value *value)
{
    return value->type == RULE_WHOLE || value->type == RULE_REAL;
}

static long long rule_root(long long n)
{
    long long r;

    if (n < 1 || n > INT_MAX)
        return 0;
    r = (long long)floor(sqrt((double)n) + 0.5);
    return r * r == n ? r : 0;
}

/* The value of an argument or a parameter: whole when its type is int or its
 * values are whole numbers, and real otherwise */
static rule_value rule_number(rule_reader *reader, const xtract_argument_descriptor_t *argument, double v)
{
    rule_value value = rule_whole(0);

    if (argument->type == XTRACT_INT || argument->is_whole)
    {
        if (v != floor(v) || fabs(v) > (double)XTRACT_MAX_LENGTH)
            return rule_refuse(reader);
        return rule_whole((long long)v);
    }
    value.type = RULE_REAL;
    value.real = v;
    return value;
}

/* Whether a whole argument is a whole number in its range, which a rule
 * needs before it reads the argument */
static int rule_is_in_range(const xtract_argument_descriptor_t *argument, double v)
{
    return v == floor(v) && v >= argument->min && v <= argument->max;
}

static rule_value rule_argument(rule_reader *reader, int i)
{
    const xtract_argument_descriptor_t *argument = &reader->descriptor->argv[i];
    const double v = argument->type == XTRACT_INT ? (double)reader->call->ints[i] : reader->call->doubles[i];
    rule_value value = rule_whole(i);

    if (argument->kind == XTRACT_ARGUMENT_OBJECT)
    {
        value.type = RULE_OBJECT;
        return value;
    }
    reader->reads_argument = 1;
    if ((argument->type == XTRACT_INT || argument->is_whole) && !rule_is_in_range(argument, v))
    {
        reader->outside = 1;
        return rule_whole(1);
    }
    return rule_number(reader, argument, v);
}

static rule_value rule_object_function(rule_reader *reader, const char *function, const rule_value *object)
{
    const xtract_builder_descriptor_t *builder = reader->call->builder;
    size_t f;
    int i;

    if (object->type != RULE_OBJECT || builder == NULL)
        return rule_refuse(reader);
    for (f = 0; f < sizeof rule_object_functions / sizeof rule_object_functions[0]; f++)
    {
        if (strcmp(function, rule_object_functions[f].function) != 0)
            continue;
        for (i = 0; i < builder->argc; i++)
        {
            if (strcmp(builder->argv[i].name, rule_object_functions[f].parameter) == 0)
                return rule_whole((long long)reader->call->parameters[i]);
        }
    }
    return rule_refuse(reader);
}

/* real(n) of a whole number, and pow(x, y) and floor(x) of real numbers */
static rule_value rule_math(rule_reader *reader, const char *function, const rule_value *argument, int argc, const rule_value *second)
{
    rule_value value = *argument;

    if (strcmp(function, "real") == 0 && argc == 1 && argument->type == RULE_WHOLE)
    {
        value.type = RULE_REAL;
        value.real = (double)argument->whole;
        return value;
    }
    if (argument->type != RULE_REAL || (argc == 2 && second->type != RULE_REAL))
        return rule_refuse(reader);
    if (strcmp(function, "floor") == 0 && argc == 1)
    {
        value.real = floor(argument->real);
        return value;
    }
    if (strcmp(function, "pow") == 0 && argc == 2)
    {
        value.is_error = argument->is_error || second->is_error;
        value.real = pow(argument->real, second->real);
        return value;
    }
    return rule_refuse(reader);
}

static rule_value rule_call(rule_reader *reader, const char *function)
{
    rule_value argument = rule_or(reader);
    rule_value second = rule_whole(0);
    int argc = 1;

    if (rule_take(reader, ","))
    {
        second = rule_or(reader);
        argc = 2;
    }
    if (!rule_take(reader, ")"))
        return rule_refuse(reader);
    if (strcmp(function, "real") == 0 || strcmp(function, "pow") == 0 || strcmp(function, "floor") == 0)
        return rule_math(reader, function, &argument, argc, &second);
    if (argc != 1)
        return rule_refuse(reader);
    if (strcmp(function, "is_power_of_two") == 0 || strcmp(function, "is_square") == 0 || strcmp(function, "root") == 0)
    {
        if (argument.type != RULE_WHOLE)
            return rule_refuse(reader);
        if (argument.is_error && function[0] == 'r')
            return argument;
        if (argument.is_error)
        {
            argument = rule_truth(0);
            argument.is_error = 1;
            return argument;
        }
        if (function[0] == 'r')
            return rule_whole(rule_root(argument.whole));
        if (function[3] == 's')
            return rule_truth(rule_root(argument.whole) != 0);
        return rule_truth(argument.whole > 0 && (argument.whole & (argument.whole - 1)) == 0);
    }
    return rule_object_function(reader, function, &argument);
}

static rule_value rule_primary(rule_reader *reader)
{
    char name[64];
    char *end;
    size_t length = 0;
    size_t c;
    int i;

    if (rule_take(reader, "("))
    {
        rule_value value = rule_or(reader);

        return rule_take(reader, ")") ? value : rule_refuse(reader);
    }
    rule_skip_spaces(reader);
    if (*reader->at >= '0' && *reader->at <= '9')
    {
        const char *start = reader->at;
        rule_value value = rule_whole(0);

        while (*reader->at >= '0' && *reader->at <= '9')
            value.whole = 10 * value.whole + (*reader->at++ - '0');
        if (*reader->at != '.')
            return value;
        if (reader->at[1] < '0' || reader->at[1] > '9')
            return rule_refuse(reader);
        value.type = RULE_REAL;
        value.real = strtod(start, &end);
        reader->at = end;
        return value;
    }
    while ((*reader->at >= 'A' && *reader->at <= 'Z') || (*reader->at >= 'a' && *reader->at <= 'z') ||
           (*reader->at >= '0' && *reader->at <= '9') || *reader->at == '_')
    {
        if (length + 1 == sizeof name)
            return rule_refuse(reader);
        name[length++] = *reader->at++;
    }
    name[length] = '\0';
    if (length == 0)
        return rule_refuse(reader);
    if (rule_take(reader, "("))
        return rule_call(reader, name);
    if (strcmp(name, "N") == 0)
        return reader->n >= 0 ? rule_whole(reader->n) : rule_refuse(reader);
    for (c = 0; c < sizeof rule_constants / sizeof rule_constants[0]; c++)
    {
        if (strcmp(name, rule_constants[c].name) == 0)
            return rule_whole(rule_constants[c].value);
    }
    for (i = 0; reader->builder != NULL && i < reader->builder->argc; i++)
    {
        if (strcmp(name, reader->builder->argv[i].name) == 0)
            return rule_number(reader, &reader->builder->argv[i], reader->parameters[i]);
    }
    for (i = 0; reader->builder == NULL && i < reader->descriptor->argc; i++)
    {
        if (strcmp(name, reader->descriptor->argv[i].name) == 0)
            return rule_argument(reader, i);
    }
    return rule_refuse(reader);
}

static rule_value rule_unary(rule_reader *reader)
{
    rule_value value;

    if (rule_take(reader, "-"))
    {
        value = rule_unary(reader);
        if (value.type == RULE_REAL)
            value.real = -value.real;
        else if (value.type == RULE_WHOLE)
            value.whole = -value.whole;
        else
            return rule_refuse(reader);
        return value;
    }
    if (rule_take(reader, "!"))
    {
        value = rule_unary(reader);
        if (value.type != RULE_TRUTH)
            return rule_refuse(reader);
        value.whole = !value.whole;
        return value;
    }
    return rule_primary(reader);
}

/* Applies an arithmetic operator to two numbers of one type. % takes whole
 * numbers of at least 0, and / two of them that it divides exactly or two
 * real numbers */
/* Whether the product of two whole numbers is at most LLONG_MAX in magnitude */
static int rule_product_fits(const long long a, const long long b)
{
    const long long magnitude = a < 0 ? -a : a;

    return magnitude == 0 || (b <= LLONG_MAX / magnitude && b >= -(LLONG_MAX / magnitude));
}

static rule_value rule_arithmetic(rule_reader *reader, char op, rule_value left, const rule_value *right)
{
    if (!rule_is_number(&left) || left.type != right->type)
        return rule_refuse(reader);
    if (left.is_error || right->is_error)
    {
        left.is_error = 1;
        return left;
    }
    if (left.type == RULE_REAL)
    {
        if (op == '%')
            return rule_refuse(reader);
        if (op == '/' && right->real == 0.0)
        {
            left.is_error = 1;
            return left;
        }
        if (op == '/')
            left.real /= right->real;
        else if (op == '*')
            left.real *= right->real;
        else if (op == '+')
            left.real += right->real;
        else
            left.real -= right->real;
        return left;
    }
    if (op == '/' || op == '%')
    {
        if (left.whole < 0 || right->whole < 0)
            return rule_refuse(reader);
        if (right->whole == 0)
        {
            left.is_error = 1;
            return left;
        }
        if (op == '/' && left.whole % right->whole != 0)
            return rule_refuse(reader);
        left.whole = op == '/' ? left.whole / right->whole : left.whole % right->whole;
        return left;
    }
    if (op == '*' && !rule_product_fits(left.whole, right->whole))
    {
        reader->overflows = 1;
        left.whole = 0;
    }
    else if (op == '*')
        left.whole *= right->whole;
    else if (op == '+')
        left.whole += right->whole;
    else
        left.whole -= right->whole;
    return left;
}

static rule_value rule_term(rule_reader *reader)
{
    rule_value value = rule_unary(reader);
    rule_value right;

    for (;;)
    {
        char op;

        if (rule_take(reader, "*"))
            op = '*';
        else if (rule_take(reader, "/"))
            op = '/';
        else if (rule_take(reader, "%"))
            op = '%';
        else
            return value;
        right = rule_unary(reader);
        value = rule_arithmetic(reader, op, value, &right);
    }
}

static rule_value rule_sum(rule_reader *reader)
{
    rule_value value = rule_term(reader);
    rule_value right;

    for (;;)
    {
        char op;

        if (rule_take(reader, "+"))
            op = '+';
        else if (rule_take(reader, "-"))
            op = '-';
        else
            return value;
        right = rule_term(reader);
        value = rule_arithmetic(reader, op, value, &right);
    }
}

/* Compares two values of one type: numbers by any comparison, truth values
 * by == and != */
static rule_value rule_compare(rule_reader *reader, const char *op, const rule_value *left, const rule_value *right)
{
    rule_value value;
    int order;

    if (left->type != right->type || left->type == RULE_OBJECT || (left->type == RULE_TRUTH && op[0] != '=' && op[0] != '!'))
        return rule_refuse(reader);
    if (left->is_error || right->is_error)
    {
        value = rule_truth(0);
        value.is_error = 1;
        return value;
    }
    if (left->type == RULE_REAL)
        order = (left->real > right->real) - (left->real < right->real);
    else
        order = (left->whole > right->whole) - (left->whole < right->whole);
    if (strcmp(op, "==") == 0)
        return rule_truth(order == 0);
    if (strcmp(op, "!=") == 0)
        return rule_truth(order != 0);
    if (strcmp(op, "<=") == 0)
        return rule_truth(order <= 0);
    if (strcmp(op, ">=") == 0)
        return rule_truth(order >= 0);
    if (strcmp(op, "<") == 0)
        return rule_truth(order < 0);
    return rule_truth(order > 0);
}

/* The first of the operators that the text at the reader starts with, which
 * is then passed, or NULL */
static const char *rule_take_any(rule_reader *reader, const char *const *ops, size_t count)
{
    size_t i;

    for (i = 0; i < count; i++)
    {
        if (rule_take(reader, ops[i]))
            return ops[i];
    }
    return NULL;
}

/* One comparison at most: CEL gives the six comparisons one precedence, so a
 * comparison as a side of another groups otherwise than in C unless it is in
 * parentheses */
static rule_value rule_comparison(rule_reader *reader)
{
    static const char *const ops[] = {"<=", ">=", "==", "!=", "<", ">"};
    const size_t count = sizeof ops / sizeof ops[0];
    rule_value value = rule_sum(reader);
    rule_value right;
    const char *op;

    if ((op = rule_take_any(reader, ops, count)) == NULL)
        return value;
    right = rule_sum(reader);
    value = rule_compare(reader, op, &value, &right);
    if (rule_take_any(reader, ops, count) != NULL)
        return rule_refuse(reader);
    return value;
}

/* && and || of two truth values. Neither side is skipped, and an error on the
 * right is absorbed when the left side decides, as C does not evaluate it */
static rule_value rule_logic(rule_reader *reader, int is_and, const rule_value *left, const rule_value *right)
{
    const int decides = is_and ? 0 : 1;
    rule_value value;

    if (left->type != RULE_TRUTH || right->type != RULE_TRUTH)
        return rule_refuse(reader);
    if (!left->is_error && left->whole == decides)
        return rule_truth(decides);
    if (left->is_error || right->is_error)
    {
        value = rule_truth(0);
        value.is_error = 1;
        return value;
    }
    return rule_truth(right->whole != 0);
}

static rule_value rule_and(rule_reader *reader)
{
    rule_value value = rule_comparison(reader);
    rule_value right;

    while (rule_take(reader, "&&"))
    {
        right = rule_comparison(reader);
        value = rule_logic(reader, 1, &value, &right);
    }
    return value;
}

static rule_value rule_or(rule_reader *reader)
{
    rule_value value = rule_and(reader);
    rule_value right;

    while (rule_take(reader, "||"))
    {
        right = rule_and(reader);
        value = rule_logic(reader, 0, &value, &right);
    }
    return value;
}

/* Reads the rule for a feature, with N, or none where n is below 0, and the
 * arguments of the call, and gives its value, which is false for a truth and
 * -1 for a whole number when a whole argument it reads is outside its range.
 * Returns 0 when the rule is outside the notation, is not of the type, or
 * gives an error */
static int rule_read(rule_reader *reader, const char *rule, rule_type type, long long *value)
{
    rule_value result;

    reader->at = rule;
    reader->refused = 0;
    reader->reads_argument = 0;
    reader->outside = 0;
    reader->overflows = 0;
    result = rule_or(reader);
    rule_skip_spaces(reader);
    if (reader->refused || *reader->at != '\0' || result.type != type || (reader->overflows && type == RULE_TRUTH))
        return 0;
    if (reader->outside)
    {
        *value = type == RULE_TRUTH ? 0 : -1;
        return 1;
    }
    if (result.is_error)
        return 0;
    *value = result.whole;
    return 1;
}

static int rule_evaluate_reading(const char *rule, rule_type type, const xtract_function_descriptor_t *descriptor,
                                 const xttest_call *call, long long n, long long *value, int *reads_argument, int *overflows)
{
    rule_reader reader;
    int read;

    reader.n = n;
    reader.descriptor = descriptor;
    reader.call = call;
    reader.builder = NULL;
    reader.parameters = NULL;
    read = rule_read(&reader, rule, type, value);
    *reads_argument = reader.reads_argument;
    *overflows = reader.overflows;
    return read;
}

static int rule_evaluate(const char *rule, rule_type type, const xtract_function_descriptor_t *descriptor, const xttest_call *call,
                         long long n, long long *value)
{
    int reads_argument, overflows;

    return rule_evaluate_reading(rule, type, descriptor, call, n, value, &reads_argument, &overflows);
}

/* Reads the relation of a builder with the parameters, and gives whether it
 * holds. Returns 0 when the rule is outside the notation */
static int rule_evaluate_builder(const xtract_builder_descriptor_t *builder, const double *parameters, long long *holds)
{
    rule_reader reader;

    reader.n = -1;
    reader.descriptor = NULL;
    reader.call = NULL;
    reader.builder = builder;
    reader.parameters = parameters;
    return rule_read(&reader, builder->relation, RULE_TRUTH, holds);
}

static void rule_set(const xtract_function_descriptor_t *descriptor, xttest_call *call, int i, double v)
{
    if (descriptor->argv[i].type == XTRACT_INT)
        call->ints[i] = (ptrdiff_t)v;
    else
        call->doubles[i] = v;
}

/* Whether the relation of the arguments reads in the notation without N and
 * is true exactly where xtract_arguments_are_accepted() gives 1; and, for
 * every length from 0 to 40 and either side of the call's, the rule for N
 * reads in it, is true exactly where xtract_length_is_accepted() gives 1, and
 * the length of a vector result reads in it and has the value
 * xtract_result_length() gives: -1 where it is outside 0 to
 * XTRACT_MAX_LENGTH, or reads an argument and the relation is false. A
 * product on the way above LLONG_MAX in magnitude is allowed only where the
 * relation is false */
static int rule_agrees(const xtract_function_descriptor_t *descriptor, const xttest_call *call)
{
    long long n, accepted, related, length;
    int reads_argument, overflows;

    if (descriptor->relation == NULL)
        related = 1;
    else if (!rule_evaluate(descriptor->relation, RULE_TRUTH, descriptor, call, -1, &related))
        return 0;
    if (related != xtract_arguments_are_accepted(descriptor->id, call->argv))
        return 0;
    for (n = 0; n <= call->data.n + 1; n++)
    {
        if (n > 40 && n < call->data.n - 1)
            n = call->data.n - 1;
        if (!rule_evaluate(descriptor->data.lengths, RULE_TRUTH, descriptor, call, n, &accepted))
            return 0;
        if (accepted != xtract_length_is_accepted(descriptor->id, (ptrdiff_t)n, call->argv))
            return 0;
        if (!accepted || descriptor->is_scalar)
            continue;
        if (!rule_evaluate_reading(descriptor->result.vector.length, RULE_WHOLE, descriptor, call, n, &length, &reads_argument, &overflows))
            return 0;
        if (overflows && !(reads_argument && !related))
            return 0;
        if (overflows || length < 0 || length > XTRACT_MAX_LENGTH || (reads_argument && !related))
            length = -1;
        if (length != xtract_result_length(descriptor->id, (ptrdiff_t)n, call->argv))
            return 0;
    }
    return 1;
}

UTEST(rules, every_rule_a_descriptor_states_reads_in_the_notation_with_the_value_the_library_gives)
{
    xtract_context *ctx = xtract_context_new(XTTEST_DRIVER_LIMIT);
    xttest_call call;
    int f, b, i;

    ASSERT_TRUE(ctx != NULL);
    for (f = 0, b = 0; f < XTRACT_FEATURES; xttest_next_call(&f, &b))
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);

        ASSERT_TRUE_MSG(xttest_call_reach(&call, f, b, ctx, 1.0), d->name);
        ASSERT_TRUE_MSG(rule_agrees(d, &call), d->name);

        /* Each argument at its least, one and two above, its greatest, and for a
         * setting one above twice its default; and a whole argument one
         * below its least, at twice its greatest and, when its type is
         * XTRACT_FLOAT, half above its least */
        for (i = 0; d->argc > 0 && d->argv[0].kind != XTRACT_ARGUMENT_OBJECT && i < d->argc; i++)
        {
            const xtract_argument_descriptor_t *argument = &d->argv[i];
            const int is_whole = argument->type == XTRACT_INT || argument->is_whole;
            const double value = argument->type == XTRACT_INT ? (double)call.ints[i] : call.doubles[i];
            double values[8];
            int k, count = 0;

            if (argument->min != XTRACT_UNBOUNDED_MIN)
            {
                values[count++] = argument->min;
                values[count++] = argument->min + 1.0;
                values[count++] = argument->min + 2.0;
            }
            if (argument->max != XTRACT_UNBOUNDED_MAX && (is_whole || argument->max <= INT_MAX))
                values[count++] = argument->max;
            if (is_whole)
            {
                values[count++] = argument->min - 1.0;
                values[count++] = 2.0 * argument->max;
                if (argument->type == XTRACT_FLOAT)
                    values[count++] = argument->min + 0.5;
            }
            if (argument->kind == XTRACT_ARGUMENT_SETTING && 2.0 * argument->default_value + 1.0 <= argument->max &&
                2.0 * argument->default_value + 1.0 <= INT_MAX)
                values[count++] = 2.0 * argument->default_value + 1.0;
            for (k = 0; k < count; k++)
            {
                rule_set(d, &call, i, values[k]);
                ASSERT_TRUE_MSG(rule_agrees(d, &call), argument->name);
            }
            rule_set(d, &call, i, value);
        }
        xttest_call_free(&call);
    }
    xtract_context_delete(ctx);
}

/* Whether a rule for N of a feature without arguments reads in the notation
 * for a length of 4 */
static int rule_reads(const char *rule)
{
    xttest_call call;
    long long value;

    memset(&call, 0, sizeof call);
    return rule_evaluate(rule, RULE_TRUTH, xtract_descriptor(XTRACT_MEAN), &call, 4, &value);
}

UTEST(rules, a_rule_outside_the_notation_does_not_read)
{
    ASSERT_TRUE(rule_reads("N >= 2 && N % 2 == 0"));
    ASSERT_TRUE(rule_reads("!(N < 1) || -N > 0"));
    ASSERT_TRUE(rule_reads("N / 2 == 2 && is_power_of_two(N) == is_square(N)"));
    ASSERT_TRUE(rule_reads("N >= 5 && (N - 4) % (N - 4) == 0 || N >= 1"));
    ASSERT_TRUE(rule_reads("root(-N) == 0 && root(N) == 2"));
    ASSERT_TRUE(rule_reads("N == 4 || is_square(0 / (N - 4)) || is_power_of_two(0 / (N - 4))"));
    ASSERT_TRUE(rule_reads("(N < 5) == (N > 3)"));

    ASSERT_FALSE(rule_reads("N ^ 2 == 16"));
    ASSERT_FALSE(rule_reads("N >= 1 ? 1 : 0"));
    ASSERT_FALSE(rule_reads("(N & 1) == 0"));
    ASSERT_FALSE(rule_reads("(N | 1) == 5"));
    ASSERT_FALSE(rule_reads("N = 4"));
    ASSERT_FALSE(rule_reads("N >= 1, N >= 2"));
    ASSERT_FALSE(rule_reads("N >= 1 && 2"));
    ASSERT_FALSE(rule_reads("0 < N < 8"));
    ASSERT_FALSE(rule_reads("N >= 1 && (N - 4) % (N - 4) == 0 || N >= 1"));
    ASSERT_FALSE(rule_reads("(N - 4) % (N - 4) == 0 && N >= 5"));
    ASSERT_FALSE(rule_reads("N < 5 == N > 3"));
    ASSERT_FALSE(rule_reads("N == 4 != 0 > 1"));
    ASSERT_FALSE(rule_reads("N / 3 >= 1"));
    ASSERT_FALSE(rule_reads("(N - 8) % 3 == 1"));
    ASSERT_FALSE(rule_reads("N % 0 == 0"));
    ASSERT_FALSE(rule_reads("N >= unknown"));
    ASSERT_FALSE(rule_reads("is_power_of_two(N >= 1)"));
    ASSERT_FALSE(rule_reads("N >= 1.5"));
    ASSERT_FALSE(rule_reads("1.5 % 0.5 == 0.0"));
    ASSERT_FALSE(rule_reads("N >= 1. "));
    ASSERT_TRUE(rule_reads("1.5 / 0.5 == 3.0 && -0.5 < 0.25"));
    ASSERT_TRUE(rule_reads("(9007199254740991.0 / 9007199254740991.0) * 2048.0 == 2048.0"));
    ASSERT_TRUE(rule_reads("N == 4 || 1.0 / 0.0 > 0.0"));
    ASSERT_FALSE(rule_reads("1.0 / 0.0 > 0.0"));
    ASSERT_TRUE(rule_reads("pow(2.0, real(N)) == 16.0 && floor(2.5) == 2.0"));
    ASSERT_FALSE(rule_reads("pow(2, N) == 16"));
    ASSERT_FALSE(rule_reads("floor(2.5, 1.0) == 2.0"));
    ASSERT_FALSE(rule_reads("real(2.5) == 2.5"));
    ASSERT_FALSE(rule_reads("is_square(N, N)"));
    ASSERT_FALSE(rule_reads("N"));
}

/* Up to four values of a setting in its range that the feature takes: its
 * least, its default, one above twice its default and its greatest */
static int rule_setting_values(const xtract_argument_descriptor_t *argument, double *values)
{
    const double candidates[4] = {argument->min, argument->default_value, 2.0 * argument->default_value + 1.0, argument->max};
    int c, k, count = 0;

    for (c = 0; c < 4; c++)
    {
        int is_new = candidates[c] >= argument->min && candidates[c] <= argument->max && candidates[c] <= INT_MAX &&
                     (argument->values == NULL || argument->values[(int)(candidates[c] - argument->min)].name != NULL);

        for (k = 0; k < count; k++)
            is_new = is_new && values[k] != candidates[c];
        if (is_new)
            values[count++] = candidates[c];
    }
    return count;
}

UTEST(rules, a_feature_refuses_exactly_the_arguments_its_relation_and_its_rule_for_the_length_refuse)
{
    xtract_context *ctx = xtract_context_new(XTTEST_DRIVER_LIMIT);
    xttest_call call;
    int f, b, related = 0, refused = 0;

    ASSERT_TRUE(ctx != NULL);
    for (f = 0, b = 0; f < XTRACT_FEATURES; xttest_next_call(&f, &b))
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);
        double values[XTRACT_MAXARGS][4];
        int counts[XTRACT_MAXARGS];
        int at[XTRACT_MAXARGS] = {0};
        int i, rv, accepted;

        if (d->relation == NULL)
            continue;
        related++;
        ASSERT_TRUE_MSG(xttest_call_reach(&call, f, b, ctx, 1.0), d->name);
        ASSERT_EQ_MSG(xtract_arguments_are_accepted(f, call.argv), 1, d->name);
        ASSERT_EQ_MSG(xtract_arguments_are_accepted(f, NULL), 0, d->name);
        for (i = 0; i < d->argc; i++)
            counts[i] = d->argv[i].kind == XTRACT_ARGUMENT_SETTING ? rule_setting_values(&d->argv[i], values[i]) : 0;

        /* Every combination of the values of the settings */
        for (;;)
        {
            for (i = 0; i < d->argc; i++)
            {
                if (counts[i] > 0)
                    rule_set(d, &call, i, values[i][at[i]]);
            }
            rv = xtract[f](ctx, call.data.values, call.data.n, call.argv, call.result);
            accepted = xtract_arguments_are_accepted(f, call.argv) && xtract_length_is_accepted(f, call.data.n, call.argv);
            ASSERT_EQ_MSG(rv == XTRACT_ARGUMENT_ERROR, !accepted, d->name);
            refused += rv == XTRACT_ARGUMENT_ERROR;
            for (i = 0; i < d->argc && (counts[i] == 0 || ++at[i] == counts[i]); i++)
                at[i] = 0;
            if (i == d->argc)
                break;
        }
        xttest_call_free(&call);
    }
    ASSERT_GE(related, 1);
    ASSERT_GE(refused, 1);
    xtract_context_delete(ctx);
}

/* Values of an argument outside its range: the next whole number a double
 * holds, or the next double, below its least and above its greatest, a NaN
 * when it is held in a double and has a least or a greatest, and a fraction
 * above its least when it is whole and held in a double. Near
 * XTRACT_MAX_LENGTH the next whole number a double holds is more than 1
 * away */
static int rule_outside_values(const xtract_argument_descriptor_t *argument, double *values)
{
    const int is_whole = argument->type == XTRACT_INT || argument->is_whole;
    int count = 0;

    if (argument->min != XTRACT_UNBOUNDED_MIN)
    {
        values[count] = nextafter(argument->min, -INFINITY);
        values[count] = is_whole ? floor(values[count]) : values[count];
        count++;
    }
    if (argument->max != XTRACT_UNBOUNDED_MAX)
    {
        values[count] = nextafter(argument->max, INFINITY);
        values[count] = is_whole ? ceil(values[count]) : values[count];
        count++;
    }
    if (argument->type == XTRACT_FLOAT && count > 0)
        values[count++] = NAN;
    if (argument->type == XTRACT_FLOAT && is_whole)
        values[count++] = argument->min + 0.5;
    return count;
}

UTEST(rules, an_argument_outside_its_range_is_refused_with_the_result_the_return_code_states)
{
    const double untouched = -12345.5;
    xtract_context *ctx = xtract_context_new(XTTEST_DRIVER_LIMIT);
    xttest_call call;
    int f, b, refused = 0;

    ASSERT_TRUE(ctx != NULL);
    for (f = 0, b = 0; f < XTRACT_FEATURES; xttest_next_call(&f, &b))
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);
        int i;

        if (d->argc == 0 || d->argv[0].kind == XTRACT_ARGUMENT_OBJECT)
            continue;
        ASSERT_TRUE_MSG(xttest_call_reach(&call, f, b, ctx, 1.0), d->name);
        for (i = 0; i < d->argc; i++)
        {
            const double value = d->argv[i].type == XTRACT_INT ? (double)call.ints[i] : call.doubles[i];
            double values[4];
            int k, n, count = rule_outside_values(&d->argv[i], values);

            for (k = 0; k < count; k++)
            {
                rule_set(d, &call, i, values[k]);
                for (n = 0; n < call.result_length + XTTEST_DRIVER_SLACK; n++)
                    call.result[n] = untouched;
                ASSERT_EQ_MSG(xtract[f](ctx, call.data.values, call.data.n, call.argv, call.result), XTRACT_ARGUMENT_ERROR, d->argv[i].name);
                if (d->is_scalar)
                    ASSERT_EQ_MSG(call.result[0], 0.0, d->name);
                for (n = d->is_scalar ? 1 : 0; n < call.result_length + XTTEST_DRIVER_SLACK; n++)
                    ASSERT_EQ_MSG(call.result[n], untouched, d->name);
                refused++;
            }
            rule_set(d, &call, i, value);
        }
        xttest_call_free(&call);
    }
    ASSERT_GE(refused, 1);
    xtract_context_delete(ctx);
}

/* Runs the call with the result filled with a value no feature writes, and
 * says whether every element of the result is as it was */
static int rule_run_leaves_the_result(xttest_call *call, xtract_context *ctx, int *rv)
{
    const double untouched = -12345.5;
    int n, is_left = 1;

    for (n = 0; n < call->result_length + XTTEST_DRIVER_SLACK; n++)
        call->result[n] = untouched;
    *rv = xttest_call_run(call, ctx);
    for (n = 0; n < call->result_length + XTTEST_DRIVER_SLACK; n++)
        is_left = is_left && call->result[n] == untouched;
    return is_left;
}

UTEST(rules, a_feature_without_the_context_it_needs_is_in_a_bad_state_that_leaves_the_result)
{
    xtract_context *ctx = xtract_context_new(XTTEST_DRIVER_LIMIT);
    xttest_call call;
    int f, b, needing = 0;

    ASSERT_TRUE(ctx != NULL);
    for (f = 0, b = 0; f < XTRACT_FEATURES; xttest_next_call(&f, &b))
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);
        double *with_result;
        size_t size;
        int with, without, is_left;

        ASSERT_TRUE_MSG(xttest_call_reach(&call, f, b, ctx, 1.0), d->name);
        size = (size_t)(call.result_length + XTTEST_DRIVER_SLACK) * sizeof(double);
        with_result = (double *)malloc(size);
        ASSERT_TRUE(with_result != NULL);
        (void)rule_run_leaves_the_result(&call, ctx, &with);
        memcpy(with_result, call.result, size);
        EXPECT_NE_MSG(with, XTRACT_BAD_STATE, d->name);
        is_left = rule_run_leaves_the_result(&call, NULL, &without);
        if (without == XTRACT_BAD_STATE)
        {
            EXPECT_TRUE_MSG(is_left, d->name);
            needing++;
        }
        else
        {
            /* A call that takes a state changes it, so the next call has
             * another result */
            const int takes_a_state = d->argc == 1 && d->argv[0].type == XTRACT_LAST_N_STATE;

            EXPECT_EQ_MSG(without, with, d->name);
            if (!takes_a_state)
                EXPECT_EQ_MSG(memcmp(call.result, with_result, size), 0, d->name);
        }
        free(with_result);
        xttest_call_free(&call);
    }
    ASSERT_GE(needing, 22);
    xtract_context_delete(ctx);
}

UTEST(rules, an_argument_error_comes_before_a_bad_state_and_a_bad_state_before_no_result)
{
    xtract_context *ctx = xtract_context_new(XTTEST_DRIVER_LIMIT);
    xttest_call call;
    int f, b, arguments = 0, lengths = 0, elements = 0, silent = 0;

    ASSERT_TRUE(ctx != NULL);
    for (f = 0, b = 0; f < XTRACT_FEATURES; xttest_next_call(&f, &b))
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);
        const int has_values = d->argc > 0 && d->argv[0].kind != XTRACT_ARGUMENT_OBJECT;
        int i, n, length;

        ASSERT_TRUE_MSG(xttest_call_reach(&call, f, b, ctx, 1.0), d->name);
        if (xttest_call_run(&call, NULL) != XTRACT_BAD_STATE)
        {
            xttest_call_free(&call);
            continue;
        }
        for (i = 0; has_values && i < d->argc; i++)
        {
            const double value = d->argv[i].type == XTRACT_INT ? (double)call.ints[i] : call.doubles[i];
            double values[4];
            int k, count = rule_outside_values(&d->argv[i], values);

            for (k = 0; k < count; k++)
            {
                rule_set(d, &call, i, values[k]);
                EXPECT_EQ_MSG(xttest_call_run(&call, NULL), XTRACT_ARGUMENT_ERROR, d->argv[i].name);
                arguments++;
            }
            rule_set(d, &call, i, value);
        }
        length = call.data.n;
        for (n = 0; n < length && xtract_length_is_accepted(f, n, call.argv); n++)
            ;
        if (n < length)
        {
            call.data.n = n;
            EXPECT_EQ_MSG(xttest_call_run(&call, NULL), XTRACT_ARGUMENT_ERROR, d->name);
            call.data.n = length;
            lengths++;
        }
        if (d->data.min != XTRACT_UNBOUNDED_MIN && length > 0)
        {
            const double inside = call.data.values[0];

            call.data.values[0] = nextafter(d->data.min, -INFINITY);
            EXPECT_EQ_MSG(xttest_call_run(&call, NULL), XTRACT_ARGUMENT_ERROR, d->name);
            call.data.values[0] = inside;
            elements++;
        }
        xttest_call_free(&call);

        if (!xttest_call_reach(&call, f, b, ctx, 0.0))
            continue;
        if (xttest_call_run(&call, ctx) == XTRACT_NO_RESULT)
        {
            EXPECT_EQ_MSG(xttest_call_run(&call, NULL), XTRACT_BAD_STATE, d->name);
            silent++;
        }
        xttest_call_free(&call);
    }
    ASSERT_GE(arguments, 48);
    ASSERT_GE(lengths, 22);
    ASSERT_GE(elements, 4);
    ASSERT_GE(silent, 12);
    xtract_context_delete(ctx);
}

/* Up to three values of a parameter: its least, the value of the call, and
 * one above that for a whole number or 1000 times it for a real, where that
 * is in range */
static int rule_property_values(const xtract_argument_descriptor_t *parameter, double value, double *values)
{
    int count = 0;

    values[count++] = parameter->min;
    if (value != parameter->min)
        values[count++] = value;
    if (parameter->type == XTRACT_INT && value + 1.0 <= parameter->max)
        values[count++] = value + 1.0;
    if (parameter->type != XTRACT_INT && value * 1000.0 <= parameter->max)
        values[count++] = value * 1000.0;
    return count;
}

UTEST(rules, a_builder_builds_exactly_where_its_relation_holds)
{
    const xtract_builder_descriptor_t *seen[XTRACT_FEATURES];
    xtract_context *ctx = xtract_context_new(XTTEST_DRIVER_LIMIT);
    xttest_call call;
    int f, b, k, count = 0;

    ASSERT_TRUE(ctx != NULL);
    for (f = 0, b = 0; f < XTRACT_FEATURES; xttest_next_call(&f, &b))
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);
        const xtract_builder_descriptor_t *builder;
        double values[XTTEST_DRIVER_PARAMETERS][4];
        int counts[XTTEST_DRIVER_PARAMETERS];
        int at[XTTEST_DRIVER_PARAMETERS] = {0};
        int i, is_new = 1, refused = 0, built = 0;

        if (d->argc == 0 || d->argv[0].kind != XTRACT_ARGUMENT_OBJECT || d->argv[0].builders[b]->relation == NULL)
            continue;
        builder = d->argv[0].builders[b];
        for (k = 0; k < count; k++)
            is_new = is_new && seen[k] != builder;
        if (!is_new)
            continue;
        seen[count++] = builder;
        ASSERT_TRUE_MSG(xttest_call_reach(&call, f, b, ctx, 1.0), builder->name);
        for (i = 0; i < builder->argc; i++)
        {
            const xtract_argument_descriptor_t *parameter = &builder->argv[i];

            if (parameter->kind == XTRACT_ARGUMENT_SETTING)
                counts[i] = rule_setting_values(parameter, values[i]);
            else
                counts[i] = rule_property_values(parameter, call.parameters[i], values[i]);
        }

        /* Every combination of the values of the parameters */
        for (;;)
        {
            double parameters[XTTEST_DRIVER_PARAMETERS];
            long long holds;
            void *object;

            for (i = 0; i < builder->argc; i++)
                parameters[i] = values[i][at[i]];
            ASSERT_TRUE_MSG(rule_evaluate_builder(builder, parameters, &holds), builder->name);
            object = builder->build(parameters);
            ASSERT_EQ_MSG(object != NULL, (int)holds, builder->name);
            builder->release(object);
            refused += !holds;
            built += (int)holds;
            for (i = 0; i < builder->argc && ++at[i] == counts[i]; i++)
                at[i] = 0;
            if (i == builder->argc)
                break;
        }
        ASSERT_GE_MSG(refused, 1, builder->name);
        ASSERT_GE_MSG(built, 1, builder->name);
        xttest_call_free(&call);
    }
    ASSERT_EQ(count, 4);
    xtract_context_delete(ctx);
}

UTEST(rules, a_filterbank_needs_its_highest_frequency_above_its_lowest)
{
    /* The parameters of init_mel_filterbank, then those of
     * init_gammatone_filterbank, from 100 Hz to 100 Hz */
    double mel_parameters[6] = {64.0, 44100.0, XTRACT_EQUAL_GAIN, 100.0, 100.0, 13.0};
    double gammatone_parameters[5] = {64.0, 44100.0, 100.0, 100.0, 13.0};
    const xtract_builder_descriptor_t *mel = xtract_descriptor(XTRACT_FILTERBANK_CEPSTRUM)->argv[0].builders[0];
    const xtract_builder_descriptor_t *gammatone = xtract_descriptor(XTRACT_FILTERBANK_CEPSTRUM)->argv[0].builders[1];
    long long holds;
    void *object;

    ASSERT_TRUE(rule_evaluate_builder(mel, mel_parameters, &holds));
    ASSERT_EQ(holds, 0);
    ASSERT_TRUE(mel->build(mel_parameters) == NULL);
    ASSERT_TRUE(rule_evaluate_builder(gammatone, gammatone_parameters, &holds));
    ASSERT_EQ(holds, 0);
    ASSERT_TRUE(gammatone->build(gammatone_parameters) == NULL);

    mel_parameters[4] = nextafter(100.0, 200.0);
    gammatone_parameters[3] = nextafter(100.0, 200.0);
    ASSERT_TRUE(rule_evaluate_builder(mel, mel_parameters, &holds));
    ASSERT_EQ(holds, 1);
    object = mel->build(mel_parameters);
    ASSERT_TRUE(object != NULL);
    mel->release(object);
    ASSERT_TRUE(rule_evaluate_builder(gammatone, gammatone_parameters, &holds));
    ASSERT_EQ(holds, 1);
    object = gammatone->build(gammatone_parameters);
    ASSERT_TRUE(object != NULL);
    gammatone->release(object);
}

UTEST(rules, a_feature_with_no_result_for_a_series_of_zeros_sets_the_result_the_return_code_states)
{
    const double untouched = -12345.5;
    xtract_context *ctx = xtract_context_new(XTTEST_DRIVER_LIMIT);
    xttest_call call;
    int f, b, n, no_result = 0;

    ASSERT_TRUE(ctx != NULL);
    for (f = 0, b = 0; f < XTRACT_FEATURES; xttest_next_call(&f, &b))
    {
        const xtract_function_descriptor_t *d = xtract_descriptor(f);
        const int is_spectral = !d->is_scalar && d->result.vector.format == XTRACT_SPECTRAL;
        const int is_frequencies = !d->is_scalar && !is_spectral && d->result.vector.unit == XTRACT_HERTZ;
        int written;

        if (!xttest_call_reach(&call, f, b, ctx, 0.0))
            continue;
        written = d->is_scalar ? 1 : call.result_length;
        for (n = 0; n < call.result_length + XTTEST_DRIVER_SLACK; n++)
            call.result[n] = untouched;
        if (xtract[f](ctx, call.data.values, call.data.n, call.argv, call.result) == XTRACT_NO_RESULT)
        {
            for (n = 0; n < written; n++)
            {
                const double expected =
                    is_frequencies || (is_spectral && n >= written / 2) ? XTRACT_EMPTY_FREQUENCY : 0.0;
                ASSERT_EQ_MSG(call.result[n], expected, d->name);
            }
            for (; n < call.result_length + XTTEST_DRIVER_SLACK; n++)
                ASSERT_EQ_MSG(call.result[n], untouched, d->name);
            no_result++;
        }
        xttest_call_free(&call);
    }
    ASSERT_GE(no_result, 1);
    xtract_context_delete(ctx);
}
