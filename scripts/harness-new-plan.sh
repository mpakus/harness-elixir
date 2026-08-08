#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 short-plan-name"
  exit 2
fi

slug="$(printf '%s' "$*" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g')"
date_part="$(date +%Y-%m-%d)"
dir="docs/exec-plans/active"
out="$dir/${date_part}-${slug}.md"

mkdir -p "$dir"

if [[ -e "$out" ]]; then
  echo "Already exists: $out"
  exit 1
fi

cp docs/exec-plans/TEMPLATE.md "$out"

if command -v perl >/dev/null 2>&1; then
  perl -0pi -e "s/# ExecPlan: <title>/# ExecPlan: $slug/; s/Started: YYYY-MM-DD/Started: $date_part/; s/Updated: YYYY-MM-DD/Updated: $date_part/; s/### YYYY-MM-DD/### $date_part/" "$out"
fi

echo "$out"
