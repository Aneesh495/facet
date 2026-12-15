#!/usr/bin/env python3
"""Generate the native CLI's benchmark geometry fixtures."""

import subprocess
import sys
from pathlib import Path


def generate_benchmark_parts(out_dir):
    cli_bin = Path(__file__).resolve().parents[1] / "c_fastpath" / "bin" / "facet"
    if not cli_bin.is_file():
        print(f"Error: {cli_bin} not built. Run make c-build first.", file=sys.stderr)
        return False

    try:
        Path(out_dir).mkdir(parents=True, exist_ok=True)
        print("Generating procedural CAD parts...", flush=True)
        result = subprocess.run([str(cli_bin), "demo", str(out_dir)], check=False)
    except OSError as error:
        print(f"Error generating CAD parts: {error}", file=sys.stderr)
        return False
    return result.returncode == 0


if __name__ == "__main__":
    target = sys.argv[1] if len(sys.argv) > 1 else "demo_models"
    sys.exit(0 if generate_benchmark_parts(target) else 1)
