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

# A monorepo may keep its harness at the top and run Mix from a subdirectory.
mkdir -p "$fixture/bin" "$app/services/web app"
cat > "$fixture/bin/mix" <<'MIX'
#!/usr/bin/env bash
set -eu
[[ "$PWD" -ef "$expected_root" ]] || exit 12
echo "$*" >> "$mix_log"
if [[ "$*" == "--version" ]]; then
  echo "Mix fixture"
  exit "${version_status:-0}"
fi
MIX
chmod +x "$fixture/bin/mix"
export PATH="$fixture/bin:$PATH"
export mix_log="$fixture/commands"
export expected_root="$app/services/web app"
echo '{:credo, "~> 1.7"}' > "$expected_root/mix.exs"
"$check" --mix-root "services/web app"
"$check" quality --mix-root "services/web app"
diff -u - "$mix_log" <<'COMMANDS'
--version
--version
format --check-formatted
compile --warnings-as-errors
test
credo --strict
COMMANDS

mkdir "$fixture/apps/outside"
touch "$fixture/apps/outside/mix.exs"
ln -s "$fixture/apps/outside" "$app/external"
for invalid in "services" "../outside" "external" "missing"; do
  if "$check" full --mix-root "$invalid" > /dev/null 2>&1; then
    echo "Accepted invalid Mix root: $invalid" >&2
    exit 1
  else
    [[ $? == 2 ]]
  fi
done

if version_status=1 "$check" full --mix-root "services/web app" > /dev/null 2>&1; then
  echo "Accepted a broken Mix installation" >&2
  exit 1
fi

# Report the filename, without disclosing the matching value in logs.
marker="sk-$(printf '%024d' 0)"
printf '%s\n' "$marker" > "$app/sample.txt"
if output="$("$check" structure 2>&1)"; then
  echo "Accepted a secret marker" >&2
  exit 1
fi
[[ "$output" == *"sample.txt"* && "$output" != *"$marker"* ]]
