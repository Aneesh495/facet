# Facet

Facet is an experimental solid-geometry and boundary-representation project with an Agda mathematical core and a separate C11 fastpath. The verified abstract chain theorem below has a dedicated compiler gate. This is not a complete proof of the geometry engine, its numerical fastpath, or any physical object's suitability.

## Architecture

- Core Layer (Agda): Exact rational arithmetic, 3D vector space operations, orientation determinants, half-edge mesh topology invariants, Euler characteristic computation and oriented abstract chain certificates, and binary space partitioning trees.
- Fastpath Layer (C11): AABB bounding volume hierarchies, polygon clipping, mesh welding, and binary STL and triangular Wavefront OBJ streaming. OBJ faces with more than three vertices must be triangulated before import; the reader rejects rather than truncates them.
- Tools Layer (Python): Interactive 3D ASCII terminal wireframe visualizer, procedural CAD part generator, and regression testing suite.

## Building and Verification

Prerequisites:
- Agda 2.8+ with standard library
- C11 compliant compiler (Clang or GCC)
- Python 3.10+ (standard library only)

The isolated abstract proof needs only Agda's built-in modules. On Ubuntu
24.04, the dedicated workflow pins the official Agda 2.6.3 package and checks
the module in safe mode, plus an intentionally false open-edge proof that
must be rejected. No external standard library is needed for this theorem.

```bash
make boundary-proof
```

The chain boundary is a genuine list of directed edges for each symbolic
triangle. At every vertex, a structural induction proves that incoming and
outgoing multiplicities are equal after taking the boundary of a finite
triangle chain. The proof covers repeated and degenerate symbolic faces,
not geometric validity, closed-manifold detection or C fastpath parity.
The fixture `BoundaryNegative.agda` is deliberately ill-typed and is used
only as a rejection control. The broader core's full Agda verification is
a separate gate; the C-only regression workflow does not establish it.

The second formal module checks **oriented edge incidence**, a separate
property from the chain identity. Each listed edge is checked against the
entire symbolic boundary: exactly one forward occurrence, exactly one
reverse occurrence, and no loops. Accepted results carry an inductive
`PairedIncidence` witness. Rejected results report the offending symbolic
edge and count. The native fixtures distinguish a closed tetrahedral
cycle, an open triangle, a repeated orientation and a loop; the negative
fixture rejects a false closed-edge assertion. This checks only the edge
condition, not connectedness, vertex links, embedding or geometric validity.

Run the full core check and build suite separately:

```bash
make all
```

Run demo CAD models and terminal visualization:

```bash
make demo
```

Run benchmarks and cross-language equivalence checks:

```bash
make benchmark
```
