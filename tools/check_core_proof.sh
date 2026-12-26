#!/bin/sh
set -eu
cd "$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
agda --version
stdlib=${AGDA_STDLIB:-/usr/share/agda-stdlib}
test -r "$stdlib/Data/Integer.agda"
agda --no-libraries --safe -i "$stdlib" -isrc -itests/agda tests/agda/CoreProof.agda
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT HUP INT TERM
if agda --no-libraries --safe -i "$stdlib" -isrc -itests/agda tests/agda/CoreNegative.agda >"$scratch/negative.log" 2>&1; then
  printf '%s\n' 'ERROR: Agda accepted the false orientation witness' >&2
  exit 1
fi
cat "$scratch/negative.log"
grep -F 'CoreNegative.agda' "$scratch/negative.log" >/dev/null
grep -E 'OrientPositive.*!=.*OrientNegative|OrientPositive.*not equal.*OrientNegative' "$scratch/negative.log" >/dev/null
printf '%s\n' 'Exact rational and basis orientation witnesses accepted; false orientation rejected.'
if agda --no-libraries --safe -i "$stdlib" -isrc -itests/agda tests/agda/CoreOrderNegative.agda >"$scratch/order-negative.log" 2>&1; then
  printf '%s\n' 'ERROR: Agda accepted the false rational equality' >&2
  exit 1
fi
cat "$scratch/order-negative.log"
grep -F 'CoreOrderNegative.agda' "$scratch/order-negative.log" >/dev/null
grep -E 'ratLess.*!=.*ratEqual|ratLess.*not equal.*ratEqual' "$scratch/order-negative.log" >/dev/null
printf '%s\n' 'False rational equality rejected.'
