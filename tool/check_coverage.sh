#!/usr/bin/env bash
# Fails when line coverage in coverage/lcov.info is below the floor.
# Usage: tool/check_coverage.sh [MIN_PERCENT]   (default: the floor below)
# Raise FLOOR as coverage improves; never lower it.
set -euo pipefail

FLOOR=60
min="${1:-$FLOOR}"
file="coverage/lcov.info"
[[ -f "$file" ]] || { echo "No $file. Run: flutter test --coverage" >&2; exit 1; }

# LF = lines found, LH = lines hit, summed over every file.
read -r found hit < <(awk -F: '/^LF:/{f+=$2} /^LH:/{h+=$2} END{print f, h}' "$file")
pct=$(awk -v f="$found" -v h="$hit" 'BEGIN{printf "%.1f", f ? 100*h/f : 0}')
echo "Line coverage: $pct% ($hit of $found lines). Floor: $min%."
awk -v p="$pct" -v m="$min" 'BEGIN{exit !(p+0 >= m+0)}' || {
  echo "Coverage fell below the floor." >&2
  exit 1
}
