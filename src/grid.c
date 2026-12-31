/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#include <math.h>
#include <stddef.h>
#include <string.h>

#include "xtract/libxtract.h"

#include "xtract_macros_private.h"
#include "xtract_matrix_private.h"

enum
{
    CENTRAL_MOMENTS = 8,
    NORMALISED_MOMENTS = 7,
    NEIGHBOURS = 8,
    PATTERN_CLASSES = 10
};

/* The width that argv gives for a grid of N elements, or 0 when argv is
 * missing or the width does not divide N into whole rows */
static ptrdiff_t grid_width(const ptrdiff_t N, const void *argv)
{
    ptrdiff_t width;

    if (N < 1 || argv == NULL)
        return 0;
    width = *(const ptrdiff_t *)argv;

    return width >= 1 && width <= N && N % width == 0 ? width : 0;
}

int xtract_grid_moments(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t width = grid_width(N, argv);
    double m00 = 0.0, m10 = 0.0, m01 = 0.0, m20 = 0.0, m11 = 0.0, m02 = 0.0;
    double m30 = 0.0, m21 = 0.0, m12 = 0.0, m03 = 0.0;
    double sum = 0.0, sum_x = 0.0, sum_xx = 0.0, sum_xxx = 0.0;
    ptrdiff_t x = 0, y = 0, n;

    if (width == 0)
        return XTRACT_ARGUMENT_ERROR;

    for (n = 0; n < N; n++)
    {
        const double column = x;
        const double value = data[n];

        sum += value;
        sum_x += column * value;
        sum_xx += column * column * value;
        sum_xxx += column * column * column * value;
        if (++x == width)
        {
            const double row = y;

            m00 += sum;
            m10 += sum_x;
            m01 += row * sum;
            m20 += sum_xx;
            m11 += row * sum_x;
            m02 += row * row * sum;
            m30 += sum_xxx;
            m21 += row * sum_xx;
            m12 += row * row * sum_x;
            m03 += row * row * row * sum;
            sum = sum_x = sum_xx = sum_xxx = 0.0;
            x = 0;
            y++;
        }
    }

    result[0] = m00;
    result[1] = m10;
    result[2] = m01;
    result[3] = m20;
    result[4] = m11;
    result[5] = m02;
    result[6] = m30;
    result[7] = m21;
    result[8] = m12;
    result[9] = m03;

    return XTRACT_SUCCESS;
}

/* The sum over the whole numbers 0 to count - 1 of the powers 0, 1, 2 and 3
 * of a number's distance from a centre, where shift is that centre less the
 * middle of the numbers, (count - 1) / 2 */
static void lattice_sums(const ptrdiff_t count, const double shift, double *sums)
{
    const double numbers = (double)count;
    const double about_the_middle = numbers * (numbers * numbers - 1.0) / 12.0;

    sums[0] = numbers;
    sums[1] = -numbers * shift;
    sums[2] = about_the_middle + numbers * shift * shift;
    sums[3] = -3.0 * shift * about_the_middle - numbers * shift * shift * shift;
}

int xtract_grid_central_moments(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t width = grid_width(N, argv);
    double smallest, largest, level, middle_x, middle_y;
    double total, first_x = 0.0, first_y = 0.0, shift_x, shift_y, rest_x = 0.0, rest_y = 0.0;
    double mu20 = 0.0, mu11 = 0.0, mu02 = 0.0, mu30 = 0.0, mu21 = 0.0, mu12 = 0.0, mu03 = 0.0;
    double sum = 0.0, sum_x = 0.0, sum_xx = 0.0, sum_xxx = 0.0;
    double offsets = 0.0;
    double of_columns[4], of_rows[4];
    ptrdiff_t x = 0, y = 0, n;

    if (width == 0)
        return XTRACT_ARGUMENT_ERROR;
    middle_x = (double)(width - 1) / 2.0;
    middle_y = (double)(N / width - 1) / 2.0;

    /* Each element is taken as a level that all of them share and its offset
     * from that level: the value nearest 0 that is no less than the smallest
     * element and no more than the largest. The level's part of a moment is
     * the level times sums over the columns and rows alone, which
     * lattice_sums() gives without adding them up. Only the offsets are
     * summed, and a moment that is near 0 for the level then rounds at the
     * size of the offsets */
    smallest = largest = data[0];
    for (n = 1; n < N; n++)
    {
        smallest = fmin(smallest, data[n]);
        largest = fmax(largest, data[n]);
    }
    level = fmin(fmax(0.0, smallest), largest);

    for (n = 0; n < N; n++)
    {
        const double offset = data[n] - level;

        sum += offset;
        sum_x += (x - middle_x) * offset;
        if (++x == width)
        {
            offsets += sum;
            first_x += sum_x;
            first_y += (y - middle_y) * sum;
            sum = sum_x = 0.0;
            x = 0;
            y++;
        }
    }
    total = (double)N * level + offsets;
    if (total == 0.0)
    {
        memset(result, 0, CENTRAL_MOMENTS * sizeof(double));
        return XTRACT_NO_RESULT;
    }
    shift_x = first_x / total;
    shift_y = first_y / total;

    /* The elements times their distances from the centroid add up to 0. About
     * the centroid as first found they add up to the total times what its
     * rounding lost, which is the second part of the centroid. A column less
     * the first part, less the second, is then its distance from the
     * centroid, rounded at the size of that distance: a grid with nearly all
     * of its total in one element has a centroid that close to the element's
     * column. The rows are the same */
    y = 0;
    for (n = 0; n < N; n++)
    {
        const double offset = data[n] - level;

        sum += offset;
        sum_x += ((x - middle_x) - shift_x) * offset;
        if (++x == width)
        {
            rest_x += sum_x;
            rest_y += ((y - middle_y) - shift_y) * sum;
            sum = sum_x = 0.0;
            x = 0;
            y++;
        }
    }
    if (level != 0.0)
    {
        lattice_sums(width, shift_x, of_columns);
        lattice_sums(N / width, shift_y, of_rows);
        rest_x += level * of_columns[1] * of_rows[0];
        rest_y += level * of_columns[0] * of_rows[1];
    }
    rest_x /= total;
    rest_y /= total;

    y = 0;
    for (n = 0; n < N; n++)
    {
        const double dx = ((x - middle_x) - shift_x) - rest_x;
        const double offset = data[n] - level;

        sum += offset;
        sum_x += dx * offset;
        sum_xx += dx * dx * offset;
        sum_xxx += dx * dx * dx * offset;
        if (++x == width)
        {
            const double dy = ((y - middle_y) - shift_y) - rest_y;

            mu20 += sum_xx;
            mu11 += dy * sum_x;
            mu02 += dy * dy * sum;
            mu30 += sum_xxx;
            mu21 += dy * sum_xx;
            mu12 += dy * dy * sum_x;
            mu03 += dy * dy * dy * sum;
            sum = sum_x = sum_xx = sum_xxx = 0.0;
            x = 0;
            y++;
        }
    }
    /* The centroid of a grid of both signs can be far enough outside it for
     * these sums to overflow. Its level is 0 and has no part in a moment */
    if (level != 0.0)
    {
        lattice_sums(width, shift_x + rest_x, of_columns);
        lattice_sums(N / width, shift_y + rest_y, of_rows);
        mu20 += level * of_columns[2] * of_rows[0];
        mu11 += level * of_columns[1] * of_rows[1];
        mu02 += level * of_columns[0] * of_rows[2];
        mu30 += level * of_columns[3] * of_rows[0];
        mu21 += level * of_columns[2] * of_rows[1];
        mu12 += level * of_columns[1] * of_rows[2];
        mu03 += level * of_columns[0] * of_rows[3];
    }

    result[0] = total;
    result[1] = mu20;
    result[2] = mu11;
    result[3] = mu02;
    result[4] = mu30;
    result[5] = mu21;
    result[6] = mu12;
    result[7] = mu03;

    return XTRACT_SUCCESS;
}

int xtract_normalised_moments(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double sum, root;
    ptrdiff_t n;

    (void)argv;
    if (N != CENTRAL_MOMENTS)
        return XTRACT_ARGUMENT_ERROR;

    sum = data[0];
    if (!(sum > 0.0))
    {
        memset(result, 0, NORMALISED_MOMENTS * sizeof(double));
        return XTRACT_NO_RESULT;
    }
    root = sqrt(sum);

    /* One division at a time: a power of the sum can be beyond the range of
     * a double when the moment divided by it is not */
    for (n = 0; n < 3; n++)
        result[n] = data[n + 1] / sum / sum;
    for (n = 3; n < NORMALISED_MOMENTS; n++)
        result[n] = data[n + 1] / sum / sum / root;

    return XTRACT_SUCCESS;
}

int xtract_hu_moments(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double nu20, nu11, nu02, nu30, nu21, nu12, nu03;
    double spread, sum_x, sum_y, difference_x, difference_y;

    (void)argv;
    if (N != NORMALISED_MOMENTS)
        return XTRACT_ARGUMENT_ERROR;

    nu20 = data[0];
    nu11 = data[1];
    nu02 = data[2];
    nu30 = data[3];
    nu21 = data[4];
    nu12 = data[5];
    nu03 = data[6];

    spread = nu20 - nu02;
    sum_x = nu30 + nu12;
    sum_y = nu21 + nu03;
    difference_x = nu30 - 3.0 * nu12;
    difference_y = 3.0 * nu21 - nu03;

    result[0] = nu20 + nu02;
    result[1] = spread * spread + 4.0 * nu11 * nu11;
    result[2] = difference_x * difference_x + difference_y * difference_y;
    result[3] = sum_x * sum_x + sum_y * sum_y;
    result[4] = difference_x * sum_x * (sum_x * sum_x - 3.0 * sum_y * sum_y) +
                difference_y * sum_y * (3.0 * sum_x * sum_x - sum_y * sum_y);
    result[5] = spread * (sum_x * sum_x - sum_y * sum_y) + 4.0 * nu11 * sum_x * sum_y;
    result[6] = difference_y * sum_x * (sum_x * sum_x - 3.0 * sum_y * sum_y) -
                difference_x * sum_y * (3.0 * sum_x * sum_x - sum_y * sum_y);

    return XTRACT_SUCCESS;
}

/* The first and one past the last position, along an axis of the given
 * length, of an element whose partner at the offset is also on the axis */
static void paired_span(const ptrdiff_t length, const ptrdiff_t offset, ptrdiff_t *first, ptrdiff_t *end)
{
    *first = offset < 0 ? -offset : 0;
    *end = offset > 0 ? length - offset : length;
}

int xtract_cooccurrence_matrix(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t width = grid_width(N, argv);
    const ptrdiff_t *args = (const ptrdiff_t *)argv;
    ptrdiff_t levels, column_offset, row_offset, shift, symmetric;
    ptrdiff_t first_x, end_x, first_start, end_start, paired_rows = 0, x, start, n;
    size_t rows_apart, cells, cell;
    double pairs;

    if (width == 0)
        return XTRACT_ARGUMENT_ERROR;
    levels = args[1];
    column_offset = args[2];
    row_offset = args[3];
    symmetric = args[4];
    if (levels < 1 || levels > XTRACT_MAX_SIDE || column_offset < -XTRACT_MAX_LENGTH || column_offset > XTRACT_MAX_LENGTH ||
        row_offset < -XTRACT_MAX_LENGTH || row_offset > XTRACT_MAX_LENGTH || symmetric < 0 || symmetric > 1)
        return XTRACT_ARGUMENT_ERROR;

    for (n = 0; n < N; n++)
    {
        if (!(data[n] >= 0.0 && data[n] < levels) || data[n] != floor(data[n]))
            return XTRACT_ARGUMENT_ERROR;
    }

    cells = (size_t)levels * (size_t)levels;
    memset(result, 0, cells * sizeof(double));
    rows_apart = (size_t)(row_offset < 0 ? -row_offset : row_offset);
    if (column_offset <= -width || column_offset >= width || !xtract_spans_fit(N - width, width, rows_apart))
        return XTRACT_NO_RESULT;

    shift = row_offset * width;
    paired_span(width, column_offset, &first_x, &end_x);
    paired_span(N, shift, &first_start, &end_start);
    for (start = first_start; start < end_start; start += width)
    {
        const double *row = data + start;
        const double *partner_row = data + start + shift;

        for (x = first_x; x < end_x; x++)
        {
            const size_t level = (size_t)row[x];
            const size_t partner = (size_t)partner_row[x + column_offset];

            result[level * (size_t)levels + partner] += 1.0;
            if (symmetric)
                result[partner * (size_t)levels + level] += 1.0;
        }
        paired_rows++;
    }

    pairs = (double)(end_x - first_x) * (double)paired_rows * (symmetric ? 2.0 : 1.0);
    for (cell = 0; cell < cells; cell++)
        result[cell] /= pairs;

    return XTRACT_SUCCESS;
}

/* The rows of a co-occurrence matrix of N elements and the sum of its values,
 * with 0 rows when N is not a perfect square or a value is below 0 or a NaN */
static ptrdiff_t cooccurrence_rows(const double *data, const ptrdiff_t N, double *total)
{
    const ptrdiff_t rows = xtract_matrix_rows(N);
    double sum = 0.0;
    int outside = 0;
    ptrdiff_t n;

    for (n = 0; n < rows * rows; n++)
    {
        outside |= !(data[n] >= 0.0);
        sum += data[n];
    }
    *total = sum;

    return outside ? 0 : rows;
}

int xtract_cooccurrence_contrast(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double total, sum = 0.0;
    const ptrdiff_t rows = cooccurrence_rows(data, N, &total);
    ptrdiff_t i, j, n = 0;

    (void)argv;
    *result = 0.0;
    if (rows == 0)
        return XTRACT_ARGUMENT_ERROR;
    if (!(total > 0.0))
        return XTRACT_NO_RESULT;

    for (i = 0; i < rows; i++)
    {
        for (j = 0; j < rows; j++, n++)
        {
            const double difference = i - j;

            sum += data[n] / total * difference * difference;
        }
    }
    *result = sum;

    return XTRACT_SUCCESS;
}

int xtract_cooccurrence_correlation(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double total, smallest, level, shift_i = 0.0, shift_j = 0.0, rest_i = 0.0, rest_j = 0.0;
    double spread_i = 0.0, spread_j = 0.0, products = 0.0;
    double correlation = 0.0;
    double of_i[4], of_j[4];
    const ptrdiff_t rows = cooccurrence_rows(data, N, &total);
    const double middle = (double)(rows - 1) / 2.0;
    int status = XTRACT_NO_RESULT;
    ptrdiff_t first_i = -1, first_j = -1;
    int several_i = 0, several_j = 0;
    ptrdiff_t i, j, n;

    (void)argv;
    *result = 0.0;
    if (rows == 0)
        return XTRACT_ARGUMENT_ERROR;
    if (!(total > 0.0))
        return XTRACT_NO_RESULT;

    /* Each share is taken as the share of the smallest value, which every
     * element has, and an offset from it. That level's part of each sum is
     * the level times sums over the rows and columns alone, which
     * lattice_sums() gives without adding them up. Only the offsets are
     * summed, and the sum of products, which is near 0 for the level, then
     * rounds at the size of the offsets. The offset is taken before the
     * division, which would round each share at the size of the level */
    smallest = data[0];
    for (n = 1; n < rows * rows; n++)
        smallest = fmin(smallest, data[n]);
    level = smallest / total;

    n = 0;
    for (i = 0; i < rows; i++)
    {
        for (j = 0; j < rows; j++, n++)
        {
            const double offset = (data[n] - smallest) / total;

            shift_i += offset * (i - middle);
            shift_j += offset * (j - middle);
            if (data[n] != 0.0)
            {
                if (first_i < 0)
                {
                    first_i = i;
                    first_j = j;
                }
                several_i |= i != first_i;
                several_j |= j != first_j;
            }
        }
    }
    /* The shares times their distances from the mean row add up to 0. About
     * the mean as first found they add up to what its rounding lost, which
     * is the second part of the mean. A row less the first part, less the
     * second, is then its distance from the mean, rounded at the size of
     * that distance: a matrix with nearly all of its total in one row has a
     * mean that close to the row. The columns are the same */
    lattice_sums(rows, shift_i, of_i);
    lattice_sums(rows, shift_j, of_j);
    n = 0;
    for (i = 0; i < rows; i++)
    {
        for (j = 0; j < rows; j++, n++)
        {
            const double offset = (data[n] - smallest) / total;

            rest_i += offset * ((i - middle) - shift_i);
            rest_j += offset * ((j - middle) - shift_j);
        }
    }
    rest_i += level * of_i[1] * of_j[0];
    rest_j += level * of_i[0] * of_j[1];

    n = 0;
    for (i = 0; i < rows; i++)
    {
        for (j = 0; j < rows; j++, n++)
        {
            const double offset = (data[n] - smallest) / total;
            const double from_i = ((i - middle) - shift_i) - rest_i;
            const double from_j = ((j - middle) - shift_j) - rest_j;

            spread_i += offset * from_i * from_i;
            spread_j += offset * from_j * from_j;
            products += offset * from_i * from_j;
        }
    }
    lattice_sums(rows, shift_i + rest_i, of_i);
    lattice_sums(rows, shift_j + rest_j, of_j);
    spread_i += level * of_i[2] * of_j[0];
    spread_j += level * of_i[0] * of_j[2];
    products += level * of_i[1] * of_j[1];

    /* Whether each side of the pairs is at more than one level is taken from
     * which rows and columns have a value, since a mean that rounding moves
     * off its only level gives that level a spread */
    if (several_i && several_j && spread_i > 0.0 && spread_j > 0.0)
    {
        correlation = products / (sqrt(spread_i) * sqrt(spread_j));
        if (correlation > 1.0)
            correlation = 1.0;
        if (correlation < -1.0)
            correlation = -1.0;
        status = XTRACT_SUCCESS;
    }
    *result = correlation;

    return status;
}

int xtract_angular_second_moment(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double total, sum = 0.0;
    const ptrdiff_t rows = cooccurrence_rows(data, N, &total);
    ptrdiff_t n;

    (void)argv;
    *result = 0.0;
    if (rows == 0)
        return XTRACT_ARGUMENT_ERROR;
    if (!(total > 0.0))
        return XTRACT_NO_RESULT;

    for (n = 0; n < N; n++)
    {
        const double p = data[n] / total;

        sum += p * p;
    }
    *result = sum;

    return XTRACT_SUCCESS;
}

int xtract_inverse_difference_moment(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    double total, sum = 0.0;
    const ptrdiff_t rows = cooccurrence_rows(data, N, &total);
    ptrdiff_t i, j, n = 0;

    (void)argv;
    *result = 0.0;
    if (rows == 0)
        return XTRACT_ARGUMENT_ERROR;
    if (!(total > 0.0))
        return XTRACT_NO_RESULT;

    for (i = 0; i < rows; i++)
    {
        for (j = 0; j < rows; j++, n++)
        {
            const double difference = i - j;

            sum += data[n] / total / (1.0 + difference * difference);
        }
    }
    *result = sum;

    return XTRACT_SUCCESS;
}

/* Whether the value at distance 1 from the centre towards a corner is at or
 * above the centre. The value is interpolated linearly in both directions
 * from the centre, the two elements beside the centre on the way to the
 * corner, and the corner: it lies 1 / sqrt(2) along both axes, so the
 * corner has weight 1/2 and each side 1 / sqrt(2) - 1/2. A difference from
 * the centre overflows only towards one sign; quartering them all keeps the
 * sum of the two sides finite and the sign of the weighted sum */
static int diagonal_at_or_above(const double centre, const double side, const double other_side, const double corner)
{
    const double side_weight = 0.70710678118654752440 - 0.5;
    double sides = (side - centre) + (other_side - centre), d3 = corner - centre;

    /* The two sides are added before they are weighted, so that swapping
     * them, as mirroring the grid does, gives the same rounding */
    if (!isfinite(sides) || !isfinite(d3))
    {
        sides = (ldexp(side, -2) - ldexp(centre, -2)) + (ldexp(other_side, -2) - ldexp(centre, -2));
        d3 = ldexp(corner, -2) - ldexp(centre, -2);
    }

    return side_weight * sides + 0.5 * d3 >= 0.0;
}

/* The class of the element at the centre of the three rows given: the number
 * of its neighbours at or above it when they form one unbroken run around
 * it, and the last class otherwise. A run has at most two places where a
 * neighbour at or above the centre lies next to one below it */
static int pattern_class(const double *above, const double *row, const double *below)
{
    const double centre = row[0];
    const int around[NEIGHBOURS] = {
        diagonal_at_or_above(centre, row[-1], above[0], above[-1]),
        above[0] >= centre,
        diagonal_at_or_above(centre, above[0], row[1], above[1]),
        row[1] >= centre,
        diagonal_at_or_above(centre, row[1], below[0], below[1]),
        below[0] >= centre,
        diagonal_at_or_above(centre, below[0], row[-1], below[-1]),
        row[-1] >= centre};
    ptrdiff_t k;
    int at_or_above = 0, changes = 0;

    for (k = 0; k < NEIGHBOURS; k++)
    {
        const int here = around[k];
        const int next = around[(k + 1) % NEIGHBOURS];

        at_or_above += here;
        changes += here != next;
    }

    return changes <= 2 ? at_or_above : PATTERN_CLASSES - 1;
}

int xtract_local_binary_patterns(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)
{
    const ptrdiff_t width = grid_width(N, argv);
    ptrdiff_t counts[PATTERN_CLASSES] = {0};
    ptrdiff_t interior = 0, start, x, k;

    if (width == 0)
        return XTRACT_ARGUMENT_ERROR;

    memset(result, 0, PATTERN_CLASSES * sizeof(double));
    if (width < 3 || N - width - width < width)
        return XTRACT_NO_RESULT;

    for (start = width; N - start > width; start += width)
    {
        const double *row = data + start;

        for (x = 1; x < width - 1; x++)
            counts[pattern_class(row - width + x, row + x, row + width + x)]++;
    }

    for (k = 0; k < PATTERN_CLASSES; k++)
        interior += counts[k];
    for (k = 0; k < PATTERN_CLASSES; k++)
        result[k] = counts[k] / (double)interior;

    return XTRACT_SUCCESS;
}
