# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the values of Larson and Maddox's own MATLAB code for the
fundamental frequency by wavelets, wavePitch.m, on the tones that series.py
writes, to tests/reference/values/tool_wavepitch.json.

usage: tool_wavepitch.py <wavePitch.m>

The code is printed in Larson and Maddox 2005, appendix A, pages 11 and 12,
with its authors' copyright and no licence, so it is not in this repository:
the argument is the path of a transcription of it. The record states the
transcription's SHA-256. A tone where wavePitch.m finds no pitch, which it
reports as 0, has no record.
"""

import hashlib
import pathlib
import sys

import tool_matlab
import series as stored
import tools

PAPER = ("https://courses.physics.illinois.edu/phys406/sp2017/NSF_REU_Reports/2005_reu/"
         "Real-Time_Time-Domain_Pitch_Tracking_Using_Wavelets.pdf")


def main():
    code = pathlib.Path(sys.argv[1]).resolve()
    if code.name != "wavePitch.m":
        raise SystemExit("usage: tool_wavepitch.py <wavePitch.m>")
    digest = hashlib.sha256(code.read_bytes()).hexdigest()
    session = tool_matlab.Matlab()
    session.engine.addpath(str(code.parent), nargout=0)
    found = pathlib.Path(session.text("which('wavePitch')")).resolve()
    if found != code:
        raise SystemExit(f"MATLAB runs {found}, not {code}")
    out = tools.Values(
        "tool_wavepitch", "wavePitch.m, Larson and Maddox 2005, appendix A",
        f"the code printed on pages 11 and 12, transcribed with its comments left out and its argument-default line, "
        f"which does not parse as printed, written as separate statements (SHA-256 {digest}), run under MATLAB "
        f"{session.text('version')}",
        PAPER, "none stated; copyright 2005 Ross Maddox and Eric Larson; not in this repository", "tool_wavepitch.py",
        tool_matlab.libraries(session))
    call = f"wavePitch(x.', {stored.SAMPLE_RATE:g}, 0)"
    for (kind, period) in stored.tones():
        for length in stored.PITCH_LENGTHS:
            name = stored.tone_name(kind, period, length)
            session.put(tools.series(name))
            frequency = session.value(call)
            if frequency[0] > 0:
                out.add("wavelet_f0", name, frequency, call, arguments={"sample_rate": stored.SAMPLE_RATE})
    out.write()


if __name__ == "__main__":
    main()
