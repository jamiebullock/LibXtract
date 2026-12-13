# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes scikit-image's values of the features it computes, on the grids
that series.py writes, to tests/reference/values/tool_scikit_image.json.

usage: tool_scikit_image.py
"""

import math
from importlib.metadata import version

import numpy as np
import skimage.feature as feature
import skimage.measure as measure

import grids
import series as stored
import tools

PROPERTIES = [("contrast", "cooccurrence_contrast"), ("correlation", "cooccurrence_correlation"),
              ("ASM", "angular_second_moment"), ("homogeneity", "inverse_difference_moment")]


def one_side_constant(matrix):
    return min(np.count_nonzero(matrix.sum(axis=0)), np.count_nonzero(matrix.sum(axis=1))) < 2


def main():
    out = tools.Values("tool_scikit_image", "scikit-image",
                       f"scikit-image {version('scikit-image')}, numpy {np.__version__}",
                       "https://scikit-image.org", "BSD-3-Clause", "tool_scikit_image.py")
    for name, width, grid in grids.grids():
        moments = measure.moments(grid, order=3)
        out.add("grid_moments", name, [moments[q, p] for p, q in grids.MOMENT_ORDERS],
                "m = skimage.measure.moments(x.reshape(-1, width), order=3): m[q, p] for each (p, q) of the library's "
                "order", arguments={"width": width})
        central = measure.moments_central(grid, order=3)
        out.add("grid_central_moments", name, [central[q, p] for p, q in grids.CENTRAL_ORDERS],
                "m = skimage.measure.moments_central(x.reshape(-1, width), order=3): m[q, p] for each (p, q) of the "
                "library's order", arguments={"width": width})

        stored_central = tools.series(stored.central_moments_name(name))
        normalised = measure.moments_normalized(grids.by_row_then_column(stored_central, grids.CENTRAL_ORDERS), order=3)
        out.add("normalised_moments", stored.central_moments_name(name),
                [normalised[q, p] for p, q in grids.NORMALISED_ORDERS],
                "m = skimage.measure.moments_normalized(c, order=3), c[q, p] the element of x of the order (p, q): "
                "m[q, p] for each (p, q) of the library's order")
        stored_normalised = tools.series(stored.normalised_moments_name(name))
        out.add("hu_moments", stored.normalised_moments_name(name),
                measure.moments_hu(grids.by_column_then_row(stored_normalised, grids.NORMALISED_ORDERS)),
                "skimage.measure.moments_hu(n), n[p, q] the element of x of the order (p, q)")

        levels = tools.series(stored.quantised_name(name, stored.GRID_LEVELS)).reshape(-1, width).astype(np.uint8)
        for column_offset, row_offset in stored.OFFSETS:
            distance = math.hypot(column_offset, row_offset)
            if distance != round(distance):
                continue
            for symmetric in (False, True):
                matrix = feature.graycomatrix(levels, [round(distance)], [math.atan2(row_offset, column_offset)],
                                              levels=stored.GRID_LEVELS, symmetric=symmetric, normed=True)
                out.add("cooccurrence_matrix", stored.quantised_name(name, stored.GRID_LEVELS), matrix[:, :, 0, 0].ravel(),
                        f"skimage.feature.graycomatrix(x.reshape(-1, width).astype(np.uint8), [{round(distance)}], "
                        f"[np.arctan2({row_offset}, {column_offset})], levels={stored.GRID_LEVELS}, "
                        f"symmetric={symmetric}, normed=True)[:, :, 0, 0].ravel()",
                        arguments={"width": width, "levels": stored.GRID_LEVELS, "column_offset": column_offset,
                                   "row_offset": row_offset, "symmetric": int(symmetric)})
        for column_offset, row_offset in stored.OFFSETS:
            for symmetric in (False, True):
                data = stored.cooccurrence_name(name, column_offset, row_offset, symmetric)
                matrix = tools.series(data).reshape(stored.GRID_LEVELS, stored.GRID_LEVELS)[:, :, None, None]
                for property_, feature_name in PROPERTIES:
                    # The library has no correlation when the levels on one
                    # side of every pair are the same; scikit-image gives 1
                    if feature_name == "cooccurrence_correlation" and one_side_constant(matrix[:, :, 0, 0]):
                        continue
                    out.add(feature_name, data, feature.graycoprops(matrix, property_)[0, 0],
                            f"skimage.feature.graycoprops(x.reshape({stored.GRID_LEVELS}, {stored.GRID_LEVELS}, 1, 1), "
                            f"'{property_}')[0, 0]")
    out.write()


if __name__ == "__main__":
    main()
