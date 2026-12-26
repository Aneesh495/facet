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

The third isolated formal module checks a **local symbolic vertex link**.
It rejects degenerate and duplicate unordered faces, derives the directed
opposite-edge list from the input, checks unit incoming and outgoing
degrees, and carries a dependent removal witness for each step of a closed
walk. The walk must consume the entire link without returning early to
its start. Two tetrahedral abstract complexes sharing only a vertex
satisfy edge pairing but fail this local link test; disjoint components
can each have valid local links. This is a finite combinatorial certificate
only, not a global connectivity, geometric, embedding, or physical
validity theorem. No C fastpath or output-generation behavior is changed.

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


### Universal symbolic link certificate

`Facet.Topology.GlobalLinks` derives the vertex list from every symbolic face,
proves that deduplication preserves membership and yields unique labels,
and checks each link against the very same face list. Its dependent certificate
cannot be obtained by passing an arbitrary chosen subset to the checker.
The general `pickLength` and `walkLength` theorems establish exact occurrence
consumption. Empty input, malformed or duplicate faces, and the first failed
symbolic link have distinct diagnostics. Two disjoint abstract components can
both pass this local condition; the certificate does not establish connectedness
or any geometric or physical property. The existing safe compiler gate checks
the general proofs and concrete examples, and rejects a deliberately false
universal link claim.

### Abstract symbolic connectivity

`Facet.Topology.Connectedness` independently checks graph connectivity on the exact symbolic face-derived labels. Each reached label has an Agda path witness made of actual edge occurrences, traversable in either direction. A synchronous finite path-table exploration uses the number of distinct labels as its default fuel. Unknown labels are reported as unreached with the fuel used, not a proof of disconnection. The certificate covers every raw label (deduplication is proved sound and complete for membership). Local link validity and connectivity are separate: the disjoint and touching examples exercise opposite outcomes. This is finite graph mathematics, not a claim about embedded geometry or the C implementation.

### Certified separation versus bounded unknown

`Facet.Topology.Cut` checks a distinct cut certificate on the original symbolic chain: the root and target are actual input labels, their side values differ, and every original edge occurrence has endpoints on the same side. Induction over the existing indexed path constructors proves that any reachable label remains on the root side, in both traversal directions. A bounded search yields connected, certified separated, or undetermined; failure to reach a label alone is never accepted as a cut. This is abstract finite graph mathematics, not a completeness claim for the bounded search or a geometric/physical validity claim.

### Exact symbolic chain summary

`Facet.Topology.ChainSummary` counts the full symbolic face list, deduplicated
raw vertex labels, and normalized unordered edge occurrences. Agda proves
orientation-independent normalization and unique, sound and complete
membership of the deduplicated edge list. Euler arithmetic is signed:
`V + F - E` never truncates negative values. Counts are available even for
repeated or otherwise rejected face lists; they are not validity claims.

The combined certificate carries paired edge incidence, universal local
links, actual connectedness, and the checked equality `3F = 2E` for the
computed counts. The arithmetic equality is checked on the particular
input; the separate general incidence theorem below is now proved. Rejected local
conditions, certified separation, and bounded unknown remain distinct.
The native fixtures include disjoint and touching symbolic examples, an
open and duplicate chain, and a deliberately false combined claim. This
is abstract mathematics, not an embedding, geometry or physical validity
certificate. No C fastpath is changed.

`Facet.Topology.EdgeClasses` strengthens the symbolic count evidence:
two normalized edge labels agree exactly when their original endpoints
are identical or reversed. A native induction proves that summing
multiplicities across unique covering edge classes preserves every
original occurrence. For any abstract face list, the sum is three edge
occurrences per face, including repeated and degenerate faces. This is
a general partition theorem independent of edge incidence.
`Facet.Topology.PairedClasses` then proves the directed-to-unordered
multiplicity identity for distinct symbolic endpoints and derives exactly
two occurrences for every actual class from the dependent paired
incidence witness.

`Facet.Topology.IncidenceCardinality` combines these two general theorems:
for every finite symbolic chain with its actual paired-incidence witness,
`3F = 2E` follows without a checked arithmetic premise, and the number
of faces has an indexed even-count witness. The combined checker's API
is unchanged. Two equally oriented copies of one face satisfy the count
ratio but fail the incidence condition; the compiler rejects the false
converse. These are abstract combinatorial theorems only, not global
validity, geometry, or physical claims.


`Facet.Topology.PairedEuler` derives a constructive exact half of the
face count from the even-count witness. Injectivity of doubling gives
`F = 2H` and `E = 3H` for that half `H`. Common-summand cancellation
in the signed count type proves the actual Euler arithmetic equals
`V - H`, preserving negative values. The safe compiler checks general
consumers, empty and paired symbolic chains, disjoint and touching
examples, and rejects a deliberately truncated negative count.
The theorem does not assert global validity, connectivity, embedding,
or any physical property.

### Symbolic representation permutations

`Facet.Topology.FacePermutation` models reordering by adjacent swaps and
composition while retaining repeated oriented face occurrences. The native
proof gives exact directed multiplicity equality for every symbolic pair and
preserves face counts. This is a theorem about abstract finite lists, not
face reversal, geometric transformations, embedding, or physical validity.
The gate rejects an intentionally false equality obtained by omitting a face.

`Facet.Topology.PermutationIncidence` extends this to actual indexed edge
occurrences and transports a pre-existing paired-incidence witness without
re-running the checker. Both directed counts are justified by the general
permutation theorem; the source boundary occurrence is retained as proof
provenance. Inverse transport is available. The certificate still says
nothing about an embedding, physical validity or the separate C fastpath.

`Facet.Topology.PermutationCounts` shows that every actual canonical
edge class and actual vertex label survives a face reordering. It derives
equal cardinalities from unique-list membership in both directions, then
proves equality of all three symbolic counts and signed Euler values even
on rejected, repeated, or degenerate chains. The proof never infers
incidence from arithmetic and does not assert geometric validity.

### Isolated reproducible symbolic proof bundle

Run `sh tools/check_symbolic_bundle.sh` with the pinned compiler. The script
builds two byte-identical proof-only source archives, verifies their manifest,
and reruns the native positive and negative proof gate in a relocated
temporary checkout. The result excludes the geometry and C fastpath and is
not a claim of complete engine verification. The boundary workflow uploads
the verified source preview and its archive checksum.
