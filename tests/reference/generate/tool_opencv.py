# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes OpenCV's values of the features it computes, on the grids that
series.py writes, to tests/reference/values/tool_opencv.json.

usage: tool_opencv.py
"""

from importlib.metadata import version

import cv2
import numpy as np

import grids
import series as stored
import tools


def main():
    out = tools.Values("tool_opencv", "OpenCV",
                       f"opencv-python-headless {version('opencv-python-headless')}, numpy {np.__version__}",
                       "https://opencv.org", "Apache-2.0", "tool_opencv.py")
    for name, width, grid in grids.grids():
        moments = cv2.moments(grid, binaryImage=False)
        out.add("grid_moments", name, [moments[f"m{p}{q}"] for p, q in grids.MOMENT_ORDERS],
                "m = cv2.moments(x.reshape(-1, width), binaryImage=False): m['m' + p + q] for each (p, q) of the "
                "library's order", arguments={"width": width})
        out.add("grid_central_moments", name,
                [moments["m00"]] + [moments[f"mu{p}{q}"] for p, q in grids.CENTRAL_ORDERS[1:]],
                "m = cv2.moments(x.reshape(-1, width), binaryImage=False): m['m00'], then m['mu' + p + q] for each "
                "(p, q) of the library's order", arguments={"width": width})
        stored_normalised = tools.series(stored.normalised_moments_name(name))
        out.add("hu_moments", stored.normalised_moments_name(name),
                cv2.HuMoments({f"nu{p}{q}": value for value, (p, q) in
                               zip(stored_normalised, grids.NORMALISED_ORDERS)}).ravel(),
                "cv2.HuMoments({'nu' + p + q: the element of x of the order (p, q)}).ravel()")
    out.write()


if __name__ == "__main__":
    main()
