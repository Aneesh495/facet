#!/usr/bin/env python3
"""
Facet Terminal 3D ASCII Mesh Visualizer
Renders shaded wireframes and depth-buffered projections of STL models directly in terminal.
"""
import sys, math, struct

def _require_finite_facet(values):
    if not all(math.isfinite(value) for value in values):
        raise ValueError("STL facet contains a non-finite coordinate or normal")


def _read_ascii_facets(stream):
    triangles = []
    normal = None
    vertices = []
    loop_state = None
    solid_open = False
    saw_solid = False
    for line in stream:
        words = line.split()
        if not words:
            continue
        if words[0] == b"solid":
            if solid_open:
                raise ValueError("Incomplete ASCII STL: missing endsolid")
            saw_solid = solid_open = True
            continue
        if words[0] == b"endsolid":
            if normal is not None:
                raise ValueError("Incomplete ASCII STL facet")
            if not solid_open:
                raise ValueError("Unexpected ASCII STL endsolid")
            solid_open = False
            continue
        if not solid_open:
            raise ValueError("Expected ASCII STL solid")
        if words[:2] == [b"facet", b"normal"]:
            if normal is not None:
                raise ValueError("Incomplete ASCII STL facet")
            normal = tuple(map(float, words[2:]))
            vertices = []
            loop_state = "expected"
        elif words == [b"outer", b"loop"]:
            if normal is None or loop_state != "expected":
                raise ValueError("Unexpected ASCII STL outer loop")
            loop_state = "open"
        elif words[0] == b"vertex":
            if loop_state != "open" or len(vertices) == 3 or len(words) != 4:
                raise ValueError("Invalid ASCII STL vertex")
            vertices.append(tuple(map(float, words[1:])))
        elif words == [b"endloop"]:
            if loop_state != "open" or len(vertices) != 3:
                raise ValueError("Invalid ASCII STL endloop")
            loop_state = "closed"
        elif words == [b"endfacet"]:
            if (normal is None or len(normal) != 3 or loop_state != "closed"
                    or len(vertices) != 3):
                raise ValueError("Invalid ASCII STL facet")
            _require_finite_facet(value for point in (normal, *vertices) for value in point)
            triangles.append((normal, *vertices))
            normal = None
            loop_state = None
        else:
            raise ValueError("Unexpected ASCII STL facet record")
    if not saw_solid or solid_open:
        raise ValueError("Incomplete ASCII STL: missing endsolid")
    return triangles


def read_stl_triangles(filepath):
    triangles = []
    with open(filepath, 'rb') as f:
        header = f.read(80)
        num_tri_bytes = f.read(4)
        if len(num_tri_bytes) < 4:
            short_file = header + num_tri_bytes
            lines = short_file.strip().splitlines()
            if (b"\0" not in short_file and lines
                    and lines[0].split()[:1] == [b"solid"]
                    and lines[-1].split()[:1] == [b"endsolid"]):
                f.seek(0)
                return _read_ascii_facets(f)
            raise ValueError("incomplete binary STL header")
        num_triangles = struct.unpack('<I', num_tri_bytes)[0]
        size = f.seek(0, 2)
        # Binary headers may also begin with "solid". The binary count often
        # supplies the first NUL even when that header is entirely printable.
        if (header.lstrip().split()[:1] == [b"solid"]
                and b"\0" not in header + num_tri_bytes
                and size != 84 + 50 * num_triangles):
            f.seek(0)
            return _read_ascii_facets(f)
        if size < 84 + 50 * num_triangles:
            raise ValueError(f"Binary STL declares {num_triangles} facets, but the file is incomplete")
        f.seek(84)
        for _ in range(num_triangles):
            data = f.read(50)
            if len(data) < 50:
                raise ValueError(f"Binary STL declares {num_triangles} facets, but the file is incomplete")
            floats = struct.unpack('<12fH', data)
            _require_finite_facet(floats[:12])
            normal = (floats[0], floats[1], floats[2])
            v0 = (floats[3], floats[4], floats[5])
            v1 = (floats[6], floats[7], floats[8])
            v2 = (floats[9], floats[10], floats[11])
            triangles.append((normal, v0, v1, v2))
    return triangles

def render_ascii(triangles, width=80, height=36, yaw=0.6, pitch=0.4):
    if not triangles:
        print("Empty or invalid mesh.")
        return

    cos_y, sin_y = math.cos(yaw), math.sin(yaw)
    cos_p, sin_p = math.cos(pitch), math.sin(pitch)

    def rotate(point):
        x, y, z = point
        x1 = x * cos_y + z * sin_y
        z1 = -x * sin_y + z * cos_y
        return x1, y * cos_p - z1 * sin_p, y * sin_p + z1 * cos_p

    rotated = [(rotate(normal), rotate(v0), rotate(v1), rotate(v2))
               for normal, v0, v1, v2 in triangles]
    points = (point for _, v0, v1, v2 in rotated for point in (v0, v1, v2))
    x0, y0, _ = next(points)
    min_x = max_x = x0
    min_y = max_y = y0
    for x, y, _ in points:
        min_x, max_x = min(min_x, x), max(max_x, x)
        min_y, max_y = min(min_y, y), max(max_y, y)
    span_x, span_y = max_x - min_x, max_y - min_y
    center_x, center_y = min_x + span_x / 2, min_y + span_y / 2
    cell_aspect = 1.8  # Terminal cells are taller than they are wide.

    # Fit the rotated silhouette, reserving one cell on each side.
    limits = []
    if span_x > 0:
        limits.append(max(0, width - 3) / (span_x * cell_aspect))
    if span_y > 0:
        limits.append(max(0, height - 3) / span_y)
    scale = min(limits, default=1.0)

    def project(point):
        x, y, z = point
        screen_x = round((width - 1) / 2 + (x - center_x) * scale * cell_aspect)
        screen_y = round((height - 1) / 2 - (y - center_y) * scale)
        return screen_x, screen_y, z

    zbuffer = [[-math.inf for _ in range(width)] for _ in range(height)]
    frame = [[' ' for _ in range(width)] for _ in range(height)]
    shading_chars = " .:-=+*#%@"

    # The light is fixed in view coordinates, as are the rotated normals.
    light_dir = (0.577, 0.577, 0.577)

    for normal, v0, v1, v2 in rotated:
        p0 = project(v0)
        p1 = project(v1)
        p2 = project(v2)

        # Flat shading based on light dot product
        length = math.hypot(*normal)
        nl = sum((axis / length) * light for axis, light in zip(normal, light_dir)) if length else 0.0
        intensity = max(0.0, min(1.0, nl * 0.7 + 0.3))
        char_idx = int(intensity * (len(shading_chars) - 1))
        char = shading_chars[char_idx]

        # Draw wireframe edges
        def draw_line(pA, pB):
            x0, y0, z0 = pA
            x1, y1, z1 = pB
            dx = abs(x1 - x0)
            dy = abs(y1 - y0)
            steps = max(dx, dy, 1)
            for s in range(steps + 1):
                t = s / steps
                px = int(x0 + (x1 - x0) * t)
                py = int(y0 + (y1 - y0) * t)
                pz = z0 + (z1 - z0) * t
                if 0 <= px < width and 0 <= py < height:
                    if pz > zbuffer[py][px]:
                        zbuffer[py][px] = pz
                        frame[py][px] = char

        draw_line(p0, p1)
        draw_line(p1, p2)
        draw_line(p2, p0)

    print("+" + "-" * width + "+")
    for row in frame:
        print("|" + "".join(row) + "|")
    print("+" + "-" * width + "+")

if __name__ == '__main__':
    if len(sys.argv) < 2:
        print("Usage: ascii_viewer.py <mesh.stl>")
        sys.exit(1)
    try:
        tris = read_stl_triangles(sys.argv[1])
    except (OSError, ValueError) as exc:
        print(f"Cannot render STL: {exc}", file=sys.stderr)
        sys.exit(1)
    print(f"Loaded {len(tris)} facets from {sys.argv[1]}")
    render_ascii(tris)
