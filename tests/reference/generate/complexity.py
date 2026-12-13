# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""The settings at which the scripts of the packages of complexity measures
compare them with the library, so that every package is called at the same
ones."""

import numpy as np

import series as stored
import tools

K_MAX = [5, 10, 32]
# (order, delay)
PERMUTATION = [(3, 1), (4, 1), (5, 2), (6, 1)]
# (template length, tolerance as a fraction of the population standard
# deviation of the series)
TEMPLATES = [(2, 0.2), (1, 0.15), (3, 0.25)]


def synthetic():
    """The name and the values of each synthetic series."""
    return [(name, tools.series(name)) for name in stored.SYNTHETIC]


def templates(x):
    """The template length and the absolute tolerance of each template
    setting, for the series."""
    return [(length, fraction * np.std(x)) for length, fraction in TEMPLATES]
