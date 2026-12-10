/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#ifndef XTRACT_DCT_PRIVATE_H
#define XTRACT_DCT_PRIVATE_H

#include "xtract/libxtract.h"

/** \brief The table xtract_init_dct() builds and xtract_dct() applies: N rows of N cosines, row n holding the DCT-II basis function of index n */
struct xtract_dct_table_
{
    ptrdiff_t N;
    double *cosines;
};

#endif
