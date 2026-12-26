#!/bin/sh
set -eu
cd "$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
agda --version
agda --no-libraries --safe -isrc -itests/agda tests/agda/BoundaryProof.agda
agda --no-libraries --safe -isrc -itests/agda tests/agda/IncidenceProof.agda
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT HUP INT TERM
if agda --no-libraries --safe -isrc -itests/agda tests/agda/BoundaryNegative.agda >"$scratch/negative.log" 2>&1; then
  printf '%s\n' 'ERROR: Agda accepted the false open-edge certificate' >&2
  exit 1
fi
cat "$scratch/negative.log"
grep -F 'BoundaryNegative.agda' "$scratch/negative.log" >/dev/null
grep -E '!=|not equal' "$scratch/negative.log" >/dev/null
printf '%s\n' 'Abstract chain proof accepted; false open-edge certificate rejected.'
if agda --no-libraries --safe -isrc -itests/agda tests/agda/IncidenceNegative.agda >"$scratch/incidence-negative.log" 2>&1; then
  printf '%s\n' 'ERROR: Agda accepted the false closed-edge assertion' >&2
  exit 1
fi
cat "$scratch/incidence-negative.log"
grep -F 'IncidenceNegative.agda' "$scratch/incidence-negative.log" >/dev/null
grep -E '!=|not equal' "$scratch/incidence-negative.log" >/dev/null
printf '%s\n' 'Abstract incidence witnesses accepted; false closed-edge assertion rejected.'
agda --no-libraries --safe -isrc -itests/agda tests/agda/VertexLinkProof.agda
if agda --no-libraries --safe -isrc -itests/agda tests/agda/VertexLinkNegative.agda >"$scratch/link-negative.log" 2>&1; then
  printf '%s\n' 'ERROR: Agda accepted the false disconnected-link assertion' >&2
  exit 1
fi
cat "$scratch/link-negative.log"
grep -F 'VertexLinkNegative.agda' "$scratch/link-negative.log" >/dev/null
grep -E '!=|not equal' "$scratch/link-negative.log" >/dev/null
printf '%s\n' 'Symbolic vertex-link witnesses accepted; false disconnected-link assertion rejected.'

agda --no-libraries --safe -isrc -itests/agda tests/agda/GlobalLinksProof.agda
if agda --no-libraries --safe -isrc -itests/agda tests/agda/GlobalLinksNegative.agda >"$scratch/global-negative.log" 2>&1; then
  printf '%s\n' 'ERROR: Agda accepted the false universal link certificate' >&2
  exit 1
fi
cat "$scratch/global-negative.log"
grep -F 'GlobalLinksNegative.agda' "$scratch/global-negative.log" >/dev/null
grep -E '!=|not equal' "$scratch/global-negative.log" >/dev/null
printf '%s\n' 'All-vertex symbolic certificates accepted; false universal assertion rejected.'

agda --no-libraries --safe -isrc -itests/agda tests/agda/ConnectednessProof.agda
if agda --no-libraries --safe -isrc -itests/agda tests/agda/ConnectednessNegative.agda >"$scratch/connected-negative.log" 2>&1; then
  printf '%s\\n' 'ERROR: Agda accepted the false connectedness assertion' >&2
  exit 1
fi
cat "$scratch/connected-negative.log"
grep -F 'ConnectednessNegative.agda' "$scratch/connected-negative.log" >/dev/null
grep -E '!=|not equal' "$scratch/connected-negative.log" >/dev/null
printf '%s\\n' 'Symbolic connectivity witnesses accepted; false connectedness rejected.'

agda --no-libraries --safe -isrc -itests/agda tests/agda/CutProof.agda
if agda --no-libraries --safe -isrc -itests/agda tests/agda/CutNegative.agda >"$scratch/cut-negative.log" 2>&1; then
  printf '%s\n' 'ERROR: Agda accepted a false separation assertion' >&2
  exit 1
fi
cat "$scratch/cut-negative.log"
grep -F 'CutNegative.agda' "$scratch/cut-negative.log" >/dev/null
grep -E '!=|not equal' "$scratch/cut-negative.log" >/dev/null
printf '%s\n' 'Symbolic cut witnesses accepted; false separation rejected.'

agda --no-libraries --safe -isrc -itests/agda tests/agda/ChainSummaryProof.agda
if agda --no-libraries --safe -isrc -itests/agda tests/agda/ChainSummaryNegative.agda >"$scratch/summary-negative.log" 2>&1; then
  printf '%s\\n' 'ERROR: Agda accepted false combined chain assertion' >&2
  exit 1
fi
cat "$scratch/summary-negative.log"
grep -F 'ChainSummaryNegative.agda' "$scratch/summary-negative.log" >/dev/null
grep -E '!=|not equal' "$scratch/summary-negative.log" >/dev/null
printf '%s\\n' 'Symbolic chain counts and combined certificates accepted; false combined assertion rejected.'

agda --no-libraries --safe -isrc -itests/agda tests/agda/EdgeClassesProof.agda
if agda --no-libraries --safe -isrc -itests/agda tests/agda/EdgeClassesNegative.agda >"$scratch/classes-negative.log" 2>&1; then
  printf '%s\n' 'ERROR: Agda accepted unequal unordered endpoints' >&2
  exit 1
fi
cat "$scratch/classes-negative.log"
grep -F 'EdgeClassesNegative.agda' "$scratch/classes-negative.log" >/dev/null
grep -E '!=|not equal' "$scratch/classes-negative.log" >/dev/null
printf '%s\n' 'Exact symbolic edge partition proofs accepted; false endpoint equivalence rejected.'

agda --no-libraries --safe -isrc -itests/agda tests/agda/PairedClassesProof.agda
if agda --no-libraries --safe -isrc -itests/agda tests/agda/PairedClassesNegative.agda >"$scratch/paired-classes-negative.log" 2>&1; then
  printf '%s\n' 'ERROR: Agda accepted an unpaired single occurrence' >&2
  exit 1
fi
cat "$scratch/paired-classes-negative.log"
grep -F 'PairedClassesNegative.agda' "$scratch/paired-classes-negative.log" >/dev/null
grep -E '!=|not equal' "$scratch/paired-classes-negative.log" >/dev/null
printf '%s\n' 'Paired incidence implies exactly two actual class occurrences; false single occurrence rejected.'

agda --no-libraries --safe -isrc -itests/agda tests/agda/IncidenceCardinalityProof.agda
if agda --no-libraries --safe -isrc -itests/agda tests/agda/IncidenceCardinalityNegative.agda >"$scratch/cardinality-negative.log" 2>&1; then
  printf '%s\n' 'ERROR: Agda accepted the false arithmetic converse' >&2
  exit 1
fi
cat "$scratch/cardinality-negative.log"
grep -F 'IncidenceCardinalityNegative.agda' "$scratch/cardinality-negative.log" >/dev/null
grep -E '!=|not equal' "$scratch/cardinality-negative.log" >/dev/null
printf '%s\n' 'Paired incidence proves 3F = 2E and even F; false arithmetic converse rejected.'

agda --no-libraries --safe -isrc -itests/agda tests/agda/PairedEulerProof.agda
if agda --no-libraries --safe -isrc -itests/agda tests/agda/PairedEulerNegative.agda >"$scratch/paired-euler-negative.log" 2>&1; then
  printf '%s\n' 'ERROR: Agda accepted a false signed truncation' >&2
  exit 1
fi
cat "$scratch/paired-euler-negative.log"
grep -F 'PairedEulerNegative.agda' "$scratch/paired-euler-negative.log" >/dev/null
grep -E '!=|not equal' "$scratch/paired-euler-negative.log" >/dev/null
printf '%s\n' 'Constructive half-face Euler identity accepted; false signed truncation rejected.'

agda --no-libraries --safe -isrc -itests/agda tests/agda/FacePermutationProof.agda
if agda --no-libraries --safe -isrc -itests/agda tests/agda/FacePermutationNegative.agda >"$scratch/permutation-negative.log" 2>&1; then
  printf '%s\n' 'ERROR: Agda accepted deletion as a directed count equality' >&2
  exit 1
fi
cat "$scratch/permutation-negative.log"
grep -F 'FacePermutationNegative.agda' "$scratch/permutation-negative.log" >/dev/null
grep -E '!=|not equal' "$scratch/permutation-negative.log" >/dev/null
printf '%s\n' 'Algebraic representation permutation accepted; false omitted-face count rejected.'

agda --no-libraries --safe -isrc -itests/agda tests/agda/PermutationIncidenceProof.agda
if agda --no-libraries --safe -isrc -itests/agda tests/agda/PermutationIncidenceNegative.agda >"$scratch/permutation-incidence-negative.log" 2>&1; then
  printf '%s\n' 'ERROR: Agda accepted a nonexistent symbolic edge occurrence' >&2
  exit 1
fi
cat "$scratch/permutation-incidence-negative.log"
grep -F 'PermutationIncidenceNegative.agda' "$scratch/permutation-incidence-negative.log" >/dev/null
grep -E '!=|not equal' "$scratch/permutation-incidence-negative.log" >/dev/null
printf '%s\n' 'Original dependent incidence witnesses transported; false occurrence rejected.'

agda --no-libraries --safe -isrc -itests/agda tests/agda/PermutationCountsProof.agda
if agda --no-libraries --safe -isrc -itests/agda tests/agda/PermutationCountsNegative.agda >"$scratch/permutation-counts-negative.log" 2>&1; then
  printf '%s\n' 'ERROR: Agda accepted the false removed-class count' >&2
  exit 1
fi
cat "$scratch/permutation-counts-negative.log"
grep -F 'PermutationCountsNegative.agda' "$scratch/permutation-counts-negative.log" >/dev/null
grep -E '!=|not equal' "$scratch/permutation-counts-negative.log" >/dev/null
printf '%s\n' 'Actual symbolic vertex, edge, face counts and signed Euler invariant; false omitted class count rejected.'
