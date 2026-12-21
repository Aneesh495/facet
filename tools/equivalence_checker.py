#!/usr/bin/env python3
"""Compare native orientation to exact arithmetic on small dyadic fixtures.

The Python reference follows the formula in Facet.Core.Predicates. This
checks the C implementation on the named fixtures, not all Agda theorems.
"""
import ctypes
from fractions import Fraction
import os
from pathlib import Path
import shlex
import subprocess
import sys
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]


class Vec3(ctypes.Structure):
    _fields_ = [(axis, ctypes.c_double) for axis in ("x", "y", "z")]


def exact_orient(a, b, c, d):
    # Use the determinant expansion, independently of the C cross-product routine.
    x, y, z = ((tuple(Fraction(value) - Fraction(origin) for value, origin in zip(p, a)))
               for p in (b, c, d))
    return (x[0] * (y[1]*z[2] - y[2]*z[1])
            - x[1] * (y[0]*z[2] - y[2]*z[0])
            + x[2] * (y[0]*z[1] - y[1]*z[0]))


def verify_vector_math():
    a, b, c, d = (0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1)
    cases = {
        "positive": (a, b, c, d),
        "negative": (a, c, b, d),
        "coplanar": (a, b, c, (1, 1, 0)),
        "coincident": (a, b, b, d),
        "translated and oblique": ((2, -3, 4), (3, -1, 1), (5, 4, -2), (-2, 4, 6)),
        "dyadic": ((-0.5, 0.25, 0.5), (0.75, -1, -0.5), (0.25, 0.5, 1), (0.5, -0.25, 0.75)),
    }
    with TemporaryDirectory() as work:
        lib = Path(work) / "facet_math"
        mode = "-dynamiclib" if sys.platform == "darwin" else "-shared"
        cc = shlex.split(os.environ.get("CC") or "cc")
        subprocess.run([
            *cc, mode, "-fPIC", "-std=c11", "-I", str(ROOT / "c_fastpath/include"),
            str(ROOT / "c_fastpath/src/facet_math.c"), "-o", str(lib), "-lm",
        ], check=True)
        native = ctypes.CDLL(str(lib)).facet_orient3d
        native.argtypes = [Vec3] * 4
        native.restype = ctypes.c_double
        for name, points in cases.items():
            want = exact_orient(*points)
            got = native(*(Vec3(*point) for point in points))
            if got != want:
                raise SystemExit(f"{name}: native orientation {got}, exact reference {want}")
    print(f"Native orientation matches the exact reference on {len(cases)} fixtures.")


def verify_euler_characteristic():
    polyhedra = {
        "Tetrahedron": (4, 6, 4),
        "Cube": (8, 12, 6),
        "Octahedron": (6, 12, 8),
        "Icosahedron": (12, 30, 20),
    }
    for name, (v, e, f) in polyhedra.items():
        if v - e + f != 2:
            raise SystemExit(f"{name}: expected Euler characteristic 2")
    print(f"Euler characteristic sanity check passed on {len(polyhedra)} reference counts.")


if __name__ == "__main__":
    verify_vector_math()
    verify_euler_characteristic()
