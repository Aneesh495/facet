"""Reproducibly package only the self-contained abstract Agda proof closure."""
from __future__ import annotations

import argparse
import gzip
import hashlib
import io
from pathlib import Path
import tarfile

MODULES = (
    "Boundary", "Incidence", "VertexLink", "GlobalLinks", "Connectedness", "Cut", "ChainSummary", "EdgeClasses", "PairedClasses", "IncidenceCardinality", "PairedEuler", "FacePermutation", "PermutationIncidence", "PermutationCounts",
)
ROOT = Path(__file__).resolve().parents[1]
SOURCE_PATHS = {
    **{f"src/Facet/Topology/{name}.agda": f"src/Facet/Topology/{name}.agda"
       for name in MODULES},
    **{f"tests/agda/{name}{kind}.agda": f"tests/agda/{name}{kind}.agda"
       for name in MODULES for kind in ("Proof", "Negative")},
    "tools/check_boundary_proof.sh": "tools/check_boundary_proof.sh",
    "README.md": "docs/symbolic-proof-bundle.md",
}


def build_bundle(output: Path, root: Path = ROOT) -> None:
    payload = {name: (root / source).read_bytes() for name, source in SOURCE_PATHS.items()}
    payload["MANIFEST.sha256"] = "".join(
        f"{hashlib.sha256(data).hexdigest()}  {name}\n"
        for name, data in sorted(payload.items())
    ).encode("utf-8")
    output.parent.mkdir(parents=True, exist_ok=True)
    with output.open("wb") as handle:
        with gzip.GzipFile(filename="", fileobj=handle, mode="wb", mtime=0, compresslevel=9) as compressed:
            with tarfile.open(fileobj=compressed, mode="w", format=tarfile.USTAR_FORMAT) as archive:
                for name, data in sorted(payload.items()):
                    entry = tarfile.TarInfo(name)
                    entry.size = len(data)
                    entry.mtime = 0
                    entry.uid = entry.gid = 0
                    entry.mode = 0o755 if name.endswith(".sh") else 0o644
                    archive.addfile(entry, io.BytesIO(data))


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    build_bundle(args.output)


if __name__ == "__main__":
    main()
