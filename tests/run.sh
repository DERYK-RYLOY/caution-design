#!/usr/bin/env bash
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
failed=0
for t in "$ROOT"/tests/test-*.sh; do
  [ -f "$t" ] || continue
  printf '\n== %s ==\n' "$(basename "$t")"
  bash "$t" || failed=$((failed + 1))
done
printf '\nsuite :: %d failed\n' "$failed"
[ "$failed" -eq 0 ]
