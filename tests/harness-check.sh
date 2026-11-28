#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
fixture="$(mktemp -d)"
trap 'rm -rf "$fixture"' EXIT

# The harness can live inside a Mix subproject of a larger Git checkout.
git init -q "$fixture"
app="$fixture/apps/example"
skill=.agents/skills/elixir-project-harness/SKILL.md
mkdir -p "$app/${skill%/*}"
cp "$root/$skill" "$app/$skill"
cp -R "$root"/{AGENTS.md,PROJECT.md,ARCHITECTURE.md,docs,scripts} "$app/"
check="$app/scripts/harness-check.sh"
"$check" structure

# A partial copy must identify which bundled skill is missing.
mv "$app/$skill" "$fixture/skill.md"
if output="$("$check" structure 2>&1)"; then
  echo "Accepted an incomplete harness" >&2
  exit 1
fi
[[ "$output" == *"MISSING: $skill"* ]]
mv "$fixture/skill.md" "$app/$skill"

# Report the filename, without disclosing the matching value in logs.
marker="sk-$(printf '%024d' 0)"
printf '%s\n' "$marker" > "$app/sample.txt"
if output="$("$check" structure 2>&1)"; then
  echo "Accepted a secret marker" >&2
  exit 1
fi
[[ "$output" == *"sample.txt"* && "$output" != *"$marker"* ]]
