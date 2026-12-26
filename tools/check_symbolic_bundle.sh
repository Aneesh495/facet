#!/bin/sh
set -eu
cd "$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT HUP INT TERM
python3 tools/package_symbolic_proofs.py "$scratch/first.tar.gz"
python3 tools/package_symbolic_proofs.py "$scratch/second.tar.gz"
cmp "$scratch/first.tar.gz" "$scratch/second.tar.gz"
mkdir "$scratch/replay"
# Extract only the self-generated archive, not an external or untrusted input.
tar -xzf "$scratch/first.tar.gz" -C "$scratch/replay"
(
    cd "$scratch/replay"
    sha256sum -c MANIFEST.sha256
    test "$(find src/Facet/Topology -type f -name '*.agda' | wc -l)" -eq 14
    test "$(find tests/agda -type f -name '*.agda' | wc -l)" -eq 28
    test ! -e c_fastpath
    test ! -e src/Facet/Geometry
    test ! -e src/Facet/BSP
    sh tools/check_boundary_proof.sh
)
mkdir -p dist
cp "$scratch/first.tar.gz" dist/facet-symbolic-proofs.tar.gz
(
    cd dist
    sha256sum facet-symbolic-proofs.tar.gz > SYMBOLIC-SHA256SUMS.txt
)
printf '%s\n' 'Two identical proof-only archives; manifest and relocated native positive/negative proof gate verified.'
