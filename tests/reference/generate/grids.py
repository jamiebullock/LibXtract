# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""What the scripts of the image packages share: the stored grids, the orders
of the moments in the library's layout, and the moments arranged as the
packages take them."""

import numpy as np

import series as stored
import tools

# (p, q), p the power of the column and q of the row, in the order of the
# library's results
MOMENT_ORDERS = [(0, 0), (1, 0), (0, 1), (2, 0), (1, 1), (0, 2), (3, 0), (2, 1), (1, 2), (0, 3)]
CENTRAL_ORDERS = [(0, 0)] + stored.CENTRAL_ORDERS
NORMALISED_ORDERS = stored.CENTRAL_ORDERS


def grids():
    """The name, the width and the rows of each stored grid."""
    return [(name, width, tools.series(name).reshape(-1, width)) for name, width in stored.GRIDS]


def by_row_then_column(values, orders):
    """The moments as a 4 by 4 array whose element [q, p] is the moment of
    the order (p, q)."""
    arranged = np.zeros((4, 4))
    for value, (p, q) in zip(values, orders):
        arranged[q, p] = value
    return arranged


def by_column_then_row(values, orders):
    """The moments as a 4 by 4 array whose element [p, q] is the moment of
    the order (p, q)."""
    return by_row_then_column(values, orders).T
