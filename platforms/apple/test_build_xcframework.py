import runpy
import sys
from pathlib import Path

import cv_build_utils
import pytest


SCRIPT = Path(__file__).with_name("build_xcframework.py")


@pytest.mark.parametrize(
    "cmake, xcode, message",
    [((3, 18, 4), (12, 2), "CMake 3.18.5"), ((3, 18, 5), (12, 1), "Xcode 12.2")],
)
def test_xcframework_rejects_unsupported_tools(monkeypatch, cmake, xcode, message):
    monkeypatch.setattr(cv_build_utils, "get_cmake_version", lambda: cmake)
    monkeypatch.setattr(cv_build_utils, "get_xcode_version", lambda: xcode)
    monkeypatch.setattr(sys, "argv", [str(SCRIPT), "--help"])

    with pytest.raises(RuntimeError, match=message):
        runpy.run_path(str(SCRIPT), run_name="__main__")
