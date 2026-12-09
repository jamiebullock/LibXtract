/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#ifndef XTRACT_MATRIX_PRIVATE_H
#define XTRACT_MATRIX_PRIVATE_H

#include <stddef.h>

/** \brief The number of rows of a square matrix of N elements, or 0 when N is not a positive perfect square */
ptrdiff_t xtract_matrix_rows(const ptrdiff_t N);

#endif
