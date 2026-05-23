#!/usr/bin/env bash
# test/run.sh — golden snapshot test runner.
#
# Iterates every fixture under test/fixtures/<case>/{input.md,expected.html},
# converts input.md via:
#   pandoc --lua-filter=../../src/aozora.lua --to=html5 input.md
# then diffs against expected.html. Differences are written to
# test/output/<case>.actual.html for inspection.
#
# Exits non-zero on any mismatch.

set -euo pipefail

cd "$(dirname "$0")"
mkdir -p output

failures=0
for fixture in fixtures/*/; do
  name=$(basename "$fixture")
  input="$fixture/input.md"
  expected="$fixture/expected.html"
  actual="output/$name.actual.html"

  if [[ ! -f "$input" || ! -f "$expected" ]]; then
    continue
  fi

  pandoc --lua-filter=../src/aozora.lua --to=html5 "$input" > "$actual"

  if ! diff -u "$expected" "$actual" > "output/$name.diff"; then
    echo "FAIL: $name (see test/output/$name.diff)"
    failures=$((failures + 1))
  else
    rm -f "output/$name.diff"
    echo "ok:   $name"
  fi
done

if (( failures > 0 )); then
  echo "$failures test(s) failed."
  exit 1
fi
