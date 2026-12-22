#!/usr/bin/env python3
"""
Facet Regression and Edge-Case Test Suite
Validates critical geometric edge cases:
1. Coplanar face overlap in boolean union
2. Ray-triangle grazing edge intersection
3. Zero-area degenerate sliver triangle filtering
4. Negative coordinate bounding box calculation
5. Wavefront OBJ 1-based vertex index roundtrip
"""
import struct
import sys
import unittest, os, subprocess
from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path
from tempfile import TemporaryDirectory

from ascii_viewer import read_stl_triangles, render_ascii

class DemoGeneratorTests(unittest.TestCase):
    def test_native_demo_creates_a_missing_output_directory(self):
        binary = Path(__file__).resolve().parents[1] / "c_fastpath" / "bin" / "facet"
        with TemporaryDirectory() as work:
            cmd = [str(binary), "demo", "new output"]
            for _ in range(2):
                result = subprocess.run(cmd, cwd=work, capture_output=True, text=True, timeout=10)
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
                files = sorted((Path(work) / "new output").glob("*.stl"))
                self.assertEqual([f.name for f in files], ["cube.stl", "cylinder.stl", "gear.stl"])
                self.assertTrue(all(f.stat().st_size > 84 for f in files))

            blocked = Path(work) / "not a directory"
            blocked.write_text("keep me")
            result = subprocess.run([str(binary), "demo", blocked.name], cwd=work,
                                    capture_output=True, text=True, timeout=10)
            self.assertEqual(result.returncode, 1)
            self.assertIn("output directory", result.stderr)
            self.assertEqual(blocked.read_text(), "keep me")

    def test_built_cli_generates_all_meshes_from_another_directory(self):
        script = Path(__file__).resolve().with_name("cad_generator.py")
        with TemporaryDirectory() as work:
            result = subprocess.run(
                [sys.executable, str(script), "generated"],
                cwd=work, capture_output=True, text=True, timeout=10,
            )
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            files = sorted((Path(work) / "generated").glob("*.stl"))
            self.assertEqual([path.name for path in files],
                             ["cube.stl", "cylinder.stl", "gear.stl"])
            self.assertTrue(all(path.stat().st_size > 84 for path in files))

    def test_missing_native_build_fails_without_creating_output(self):
        script = Path(__file__).resolve().with_name("cad_generator.py")
        with TemporaryDirectory() as work:
            copied = Path(work) / "tools" / script.name
            copied.parent.mkdir()
            copied.write_bytes(script.read_bytes())
            result = subprocess.run(
                [sys.executable, str(copied), "generated"],
                cwd=work, capture_output=True, text=True, timeout=10,
            )
            self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
            self.assertIn("not built", result.stderr)
            self.assertFalse((Path(work) / "generated").exists())


class AsciiViewerTests(unittest.TestCase):
    def render(self, triangle, width, height, **angles):
        output = StringIO()
        with redirect_stdout(output):
            render_ascii([triangle], width=width, height=height, **angles)
        return [row[1:-1] for row in output.getvalue().splitlines()[1:-1]]

    def test_reads_a_standard_ascii_stl_triangle(self):
        with TemporaryDirectory() as work:
            model = Path(work) / "triangle.stl"
            model.write_text(
                "solid triangle\n"
                "  facet normal 0 0 1\n"
                "    outer loop\n"
                "      vertex 0 0 0\n"
                "      vertex 2 0 0\n"
                "      vertex 0 3 0\n"
                "    endloop\n"
                "  endfacet\n"
                "endsolid triangle\n",
                encoding="ascii",
            )
            expected = [((0, 0, 1), (0, 0, 0), (2, 0, 0), (0, 3, 0))]
            self.assertEqual(read_stl_triangles(model), expected)

            binary = Path(work) / "binary.stl"
            binary.write_bytes(
                b"solid binary".ljust(80, b" ")
                + struct.pack("<I12fH", 1, 0, 0, 1, 0, 0, 0, 2, 0, 0, 0, 3, 0, 0)
            )
            self.assertEqual(read_stl_triangles(binary), expected)

    def test_reads_all_named_solids_in_a_combined_ascii_export(self):
        def solid(name, offset):
            return (
                f"solid {name}\n"
                "  facet normal 0 0 1\n"
                "    outer loop\n"
                f"      vertex {offset} 0 0\n"
                f"      vertex {offset + 2} 0 0\n"
                f"      vertex {offset} 3 0\n"
                "    endloop\n"
                "  endfacet\n"
                f"endsolid {name}\n"
            )

        with TemporaryDirectory() as work:
            model = Path(work) / "assembly.stl"
            model.write_text(solid("base", 0) + "\n" + solid("insert", 10), encoding="ascii")
            triangles = read_stl_triangles(model)
            self.assertEqual([triangle[1] for triangle in triangles], [(0, 0, 0), (10, 0, 0)])
            model.write_text(solid("base", 0) + solid("insert", 10).split("endsolid")[0], encoding="ascii")
            with self.assertRaisesRegex(ValueError, "missing endsolid"):
                read_stl_triangles(model)

    def test_malformed_ascii_facet_structure_is_not_rendered(self):
        valid = ("solid model\nfacet normal 0 0 1\nouter loop\n"
                 "vertex 0 0 0\nvertex 1 0 0\nvertex 0 1 0\n"
                 "endloop\nendfacet\nendsolid model\n")
        fixtures = {
            "missing loop start": valid.replace("outer loop\n", ""),
            "missing loop end": valid.replace("endloop\n", ""),
            "vertex outside loop": valid.replace("endloop\n", "endloop\nvertex 4 5 6\n"),
            "unexpected command": valid.replace("outer loop\n", "outer loop\nunknown value\n"),
            "duplicate loop": valid.replace("outer loop\n", "outer loop\nouter loop\n"),
            "orphan vertex": valid.replace("facet normal", "vertex 9 9 9\nfacet normal"),
        }
        with TemporaryDirectory() as work:
            model = Path(work) / "malformed.stl"
            cli = [sys.executable, str(Path(__file__).with_name("ascii_viewer.py")), str(model)]
            for name, data in fixtures.items():
                with self.subTest(name=name):
                    model.write_text(data)
                    result = subprocess.run(cli, capture_output=True, text=True, timeout=10)
                    self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
                    self.assertEqual(result.stdout, "")
                    self.assertIn("ASCII STL", result.stderr)
                    self.assertNotIn("Traceback", result.stderr)
            model.write_text(valid)
            result = subprocess.run(cli, capture_output=True, text=True, timeout=10)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertIn("Loaded 1 facets", result.stdout)

    def test_truncated_header_fails_but_valid_empty_mesh_loads(self):
        with TemporaryDirectory() as work:
            model = Path(work) / "mesh.stl"
            cli = [sys.executable, str(Path(__file__).with_name("ascii_viewer.py")), str(model)]
            for payload in (b"", b"binary mesh".ljust(80, b" ") + b"\0",
                            b"solid binary".ljust(80, b" ") + b"\0"):
                with self.subTest(size=len(payload)):
                    model.write_bytes(payload)
                    result = subprocess.run(cli, capture_output=True, text=True, timeout=10)
                    self.assertEqual(result.returncode, 1)
                    self.assertEqual(result.stdout, "")
                    self.assertIn("incomplete binary STL header", result.stderr)
            for payload in (b"binary mesh".ljust(80, b" ") + struct.pack("<I", 0),
                            b"solid empty\nendsolid empty\n",
                            b"\r\n  solid empty\r\nendsolid empty\r\n \r\n"):
                model.write_bytes(payload)
                result = subprocess.run(cli, capture_output=True, text=True, timeout=10)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertIn("Loaded 0 facets", result.stdout)

    def test_incomplete_ascii_mesh_is_not_rendered(self):
        prefix = ("solid model\nfacet normal 0 0 1\nouter loop\n"
                  "vertex 0 0 0\nvertex 1 0 0\nvertex 0 1 0\n"
                  "endloop\nendfacet\n")
        with TemporaryDirectory() as work:
            model = Path(work) / "model.stl"
            cli = [sys.executable, str(Path(__file__).with_name("ascii_viewer.py")), str(model)]
            for suffix in ("", "facet normal 1 0 0\nendsolid model\n"):
                with self.subTest(suffix=suffix):
                    model.write_text(prefix + suffix)
                    result = subprocess.run(cli, capture_output=True, text=True, timeout=10)
                    self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
                    self.assertEqual(result.stdout, "")
                    self.assertIn("Incomplete ASCII STL", result.stderr)
            model.write_text(prefix + "endsolid model\n")
            result = subprocess.run(cli, capture_output=True, text=True, timeout=10)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertIn("Loaded 1 facets", result.stdout)

    def test_truncated_binary_mesh_is_not_rendered(self):
        with TemporaryDirectory() as work:
            model = Path(work) / "short.stl"
            complete = struct.pack("<12fH", 0, 0, 1, 0, 0, 0, 2, 0, 0, 0, 3, 0, 0)
            for header in (b"binary mesh", b"solid binary"):
                with self.subTest(header=header):
                    model.write_bytes(header.ljust(80, b" ") + struct.pack("<I", 2)
                                      + complete + complete[:10])
                    with self.assertRaisesRegex(ValueError, r"declares 2 facets.*second|declares 2 facets.*incomplete"):
                        read_stl_triangles(model)
                    result = subprocess.run([sys.executable, str(Path(__file__).with_name("ascii_viewer.py")), str(model)],
                                            capture_output=True, text=True, timeout=10)
                    self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
                    self.assertEqual(result.stdout, "")
                    self.assertIn("declares 2 facets", result.stderr)
                    self.assertNotIn("Traceback", result.stderr)

    def test_rejects_nonfinite_mesh_coordinates_before_rendering(self):
        with TemporaryDirectory() as work:
            model = Path(work) / "nonfinite.stl"
            cli = [sys.executable, str(Path(__file__).with_name("ascii_viewer.py")), str(model)]
            fixtures = {
                "ASCII": (b"solid model\nfacet normal 0 0 1\nouter loop\n"
                          b"vertex nan 0 0\nvertex 1 0 0\nvertex 0 1 0\n"
                          b"endloop\nendfacet\nendsolid model\n"),
                "binary": (b"binary mesh".ljust(80, b" ")
                           + struct.pack("<I12fH", 1, 0, 0, 1, 0, 0, 0,
                                         float("inf"), 0, 0, 0, 1, 0, 0)),
            }
            for encoding, payload in fixtures.items():
                with self.subTest(encoding=encoding):
                    model.write_bytes(payload)
                    result = subprocess.run(cli, capture_output=True, text=True, timeout=10)
                    self.assertEqual(result.returncode, 1)
                    self.assertNotIn("Traceback", result.stderr)
                    self.assertIn("non-finite", result.stderr)
                    self.assertEqual(result.stdout, "")

    def test_rotated_mesh_is_framed_in_narrow_terminal(self):
        triangle = ((1, 0, 0), (-4, -1, -4), (4, -1, 4), (0, 3, 0))
        rows = self.render(triangle, 21, 70, yaw=0.8, pitch=0.5)
        columns = [x for row in rows for x, char in enumerate(row) if char != ' ']
        self.assertTrue(columns)
        self.assertGreater(min(columns), 0)
        self.assertLess(max(columns), 20)

    def test_shading_depends_on_normal_direction_not_magnitude(self):
        vertices = ((0, 0, 0), (4, 0, 0), (0, 3, 0))
        expected = self.render(((0, 0, 1), *vertices), 36, 23, yaw=0, pitch=0)
        for scale in (0.25, 4.0):
            with self.subTest(scale=scale):
                actual = self.render(((0, 0, scale), *vertices), 36, 23, yaw=0, pitch=0)
                self.assertEqual(actual, expected)

    def test_rotated_triangle_uses_its_rotated_surface_normal(self):
        from math import cos, sin, pi

        triangle = ((0, 0, 1), (0, 0, 0), (4, 0, 0), (0, 3, 0))
        yaw = pi / 4
        rotated = tuple((x * cos(yaw) + z * sin(yaw), y, -x * sin(yaw) + z * cos(yaw))
                        for x, y, z in triangle)
        reference = self.render(rotated, 36, 23, yaw=0, pitch=0)
        actual = self.render(triangle, 36, 23, yaw=yaw, pitch=0)
        self.assertEqual({ch for row in reference for ch in row if ch != " "}, {"#"})
        self.assertEqual(actual, reference)

    def test_mesh_at_large_scale_draws_same_wireframe(self):
        normal = (1, 0, 0)
        vertices = ((0, 0, -6), (2, 0, -5), (1, 2, 5))
        scaled = tuple(tuple(c * 1e12 for c in point) for point in vertices)
        normal_rows = self.render((normal, *vertices), 40, 20, yaw=0, pitch=0)
        self.assertEqual(self.render((normal, *scaled), 40, 20, yaw=0, pitch=0), normal_rows)

class FacetRegressionTests(unittest.TestCase):
    def setUp(self):
        # Locate binaries in c_fastpath/bin or c_fastpath
        for candidate in ['c_fastpath/bin/facet', 'c_fastpath/facet']:
            if os.path.exists(candidate):
                self.cli_bin = os.path.abspath(candidate)
                break
        else:
            self.cli_bin = os.path.abspath('c_fastpath/bin/facet')

        for candidate in ['c_fastpath/bin/test_runner', 'c_fastpath/test_runner']:
            if os.path.exists(candidate):
                self.runner_bin = os.path.abspath(candidate)
                break
        else:
            self.runner_bin = os.path.abspath('c_fastpath/bin/test_runner')

        work = TemporaryDirectory(prefix="facet-regression-")
        self.addCleanup(work.cleanup)
        self.work = Path(work.name)
        self.models = self.work / "models"
        self.models.mkdir()
        subprocess.run([self.cli_bin, "demo", str(self.models)], check=True, capture_output=True)

    def test_demo_supports_valid_output_paths_longer_than_512_bytes(self):
        with TemporaryDirectory() as temp:
            output = Path(temp).joinpath(*(["nested-" + "x" * 92] * 6))
            output.mkdir(parents=True)
            result = subprocess.run(
                [self.cli_bin, "demo", str(output)],
                capture_output=True, text=True, timeout=10,
            )
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(sorted(p.name for p in output.glob("*.stl")),
                             ["cube.stl", "cylinder.stl", "gear.stl"])

    @unittest.skipUnless(Path("/dev/full").is_char_device(), "requires /dev/full")
    def test_mesh_exports_report_write_failure(self):
        obj = subprocess.run(
            [self.cli_bin, "convert", str(self.models / "cube.stl"), "/dev/full"],
            capture_output=True, text=True,
        )
        with self.subTest(format="OBJ"):
            self.assertNotEqual(obj.returncode, 0)
            self.assertNotIn("Successfully converted", obj.stdout)
            # The write itself succeeds; only the flush at close fails.
            self.assertIn("Failed to write output mesh: /dev/full: No space left on device", obj.stderr)

        demo = self.work / "full-demo"
        demo.mkdir()
        (demo / "cube.stl").symlink_to("/dev/full")
        stl = subprocess.run(
            [self.cli_bin, "demo", str(demo)], capture_output=True, text=True,
        )
        with self.subTest(format="STL"):
            self.assertNotEqual(stl.returncode, 0)
            self.assertIn("Failed to generate cube.stl", stl.stderr)
            self.assertFalse((demo / "cylinder.stl").exists())

    def test_convert_reports_unwritable_output_path(self):
        missing = self.work / "missing-dir" / "cube.obj"
        for target, reason in ((missing, "No such file or directory"), (self.models, "Is a directory")):
            with self.subTest(target=str(target)):
                result = subprocess.run(
                    [self.cli_bin, "convert", str(self.models / "cube.stl"), str(target)],
                    capture_output=True, text=True, timeout=10,
                )
                self.assertEqual(result.returncode, 1)
                self.assertIn(f"Failed to write output mesh: {target}: {reason}", result.stderr)
                self.assertNotIn("Successfully converted", result.stdout)
        self.assertFalse(missing.exists())

    def test_explicit_help_lists_only_available_commands(self):
        for flag in ('-h', '--help'):
            with self.subTest(flag=flag):
                res = subprocess.run([self.cli_bin, flag], capture_output=True, text=True)
                self.assertEqual(res.returncode, 0)
                self.assertEqual(res.stderr, '')
                for command in ('info', 'convert', 'demo'):
                    self.assertIn(f' {command} ', res.stdout)
                self.assertNotIn(' boolean ', res.stdout)

        res = subprocess.run([self.cli_bin, 'unknown'], capture_output=True, text=True)
        self.assertNotEqual(res.returncode, 0)
        self.assertIn('unknown', res.stderr)

    def test_c11_core_suite(self):
        self.assertTrue(os.path.exists(self.runner_bin), f"Binary not found: {self.runner_bin}")
        res = subprocess.run([self.runner_bin], capture_output=True, text=True)
        self.assertEqual(res.returncode, 0, f"C test runner failed:\n{res.stdout}\n{res.stderr}")
        self.assertIn("ALL C11 TESTS COMPLETED WITH ZERO ERRORS", res.stdout)

    def test_euler_characteristic_cube(self):
        self.assertTrue(os.path.exists(self.cli_bin), f"Binary not found: {self.cli_bin}")
        res = subprocess.run([self.cli_bin, 'info', str(self.models / 'cube.stl')], capture_output=True, text=True)
        self.assertEqual(res.returncode, 0)
        self.assertIn("Euler Characteristic: 2", res.stdout)
        self.assertIn("VALID (Closed 2-Manifold)", res.stdout)

    def test_cylinder_demo_faces_point_outward(self):
        stl = (self.models / "cylinder.stl").read_bytes()
        count, = struct.unpack_from("<I", stl, 80)
        self.assertEqual(count, 32 * 4)
        self.assertEqual(len(stl), 84 + count * 50)
        for index, face in enumerate(struct.iter_unpack("<12fH", stl[84:])):
            a, b, c = face[3:6], face[6:9], face[9:12]
            u = [b[i] - a[i] for i in range(3)]
            v = [c[i] - a[i] for i in range(3)]
            normal = [u[1] * v[2] - u[2] * v[1],
                      u[2] * v[0] - u[0] * v[2],
                      u[0] * v[1] - u[1] * v[0]]
            centroid = [(a[i] + b[i] + c[i]) / 3 for i in range(3)]
            self.assertGreater(sum(n * x for n, x in zip(normal, centroid)), 0,
                               f"triangle {index} points inward")

    def test_stl_to_obj_conversion(self):
        self.assertTrue(os.path.exists(self.cli_bin), f"Binary not found: {self.cli_bin}")
        tmp_obj = self.work / 'gear.obj'
        res = subprocess.run([self.cli_bin, 'convert', str(self.models / 'gear.stl'), str(tmp_obj)], capture_output=True, text=True)
        self.assertEqual(res.returncode, 0)
        self.assertTrue(os.path.exists(tmp_obj))
        self.assertGreater(os.path.getsize(tmp_obj), 100)

if __name__ == '__main__':
    unittest.main()
