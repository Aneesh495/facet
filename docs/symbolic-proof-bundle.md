# Facet: abstract symbolic proof bundle

This archive contains the isolated symbolic chain proof modules, positive
consumers and deliberately false negative fixtures. It is not a release of the
geometry engine, C fastpath, CAD tooling, or any physical validation software.

The dependency closure contains 14 native Agda modules and 28 native fixtures.
Their theorems concern abstract natural-number vertex labels, oriented face
lists, exact incidence witnesses, finite class counting, and representation
permutations. The proof package is independently runnable with the pinned Agda
2.6.3 compiler and its built-in modules. No external standard library is needed.

From the extracted archive on Ubuntu:

```sh
sha256sum -c MANIFEST.sha256
agda --version
sh tools/check_boundary_proof.sh
```

A failed positive proof or an accepted negative assertion fails the gate.
The archive manifest checks each included file. The companion archive
SHA-256 checksum applies to the exact compressed archive; byte reproducibility
is checked by two independent builds from matching source. The checks do not
claim a signed distribution or prove any other Facet subsystem.
