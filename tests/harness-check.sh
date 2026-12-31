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

# List installed guidance without running Mix, reading file contents or
# picking up a different project's rules.
deps="$expected_root/deps"
mkdir -p "$deps/phoenix/usage-rules" "$deps/tool/usage-rules/skills/check" "$app/deps/other"
echo "fixture content" > "$deps/tool/usage-rules.md"
touch "$deps/phoenix/usage-rules/liveview.md" "$deps/tool/usage-rules/skills/check/SKILL.md"
touch "$deps/tool/usage-rules/skills/check/notes.md" "$app/deps/other/usage-rules.md"
ln -s "$app/deps/other" "$deps/linked"
ln -s "$app/deps/other/usage-rules.md" "$deps/tool/usage-rules/linked.md"
ln -s check "$deps/tool/usage-rules/skills/alias"
"$check" guidance --mix-root "services/web app" > "$fixture/guides"
LC_ALL=C sort -o "$fixture/guides" "$fixture/guides"
diff -u - "$fixture/guides" <<'GUIDES'
deps/phoenix/usage-rules/liveview.md
deps/tool/usage-rules.md
deps/tool/usage-rules/skills/check/SKILL.md
GUIDES
[[ ! -e "$mix_log" ]]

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
touch "$app/mix.exs"
[[ "$("$check" guidance)" == "deps/other/usage-rules.md" ]]
mkdir "$app/empty"
mv "$app/mix.exs" "$app/empty/mix.exs"
"$check" guidance --mix-root empty > "$fixture/empty-list"
[[ ! -s "$fixture/empty-list" ]]
for invalid in "services" "../outside" "external" "missing"; do
  for mode in full guidance; do
    if "$check" "$mode" --mix-root "$invalid" > /dev/null 2>&1; then
      echo "Accepted invalid Mix root: $invalid" >&2
      exit 1
    else
      [[ $? == 2 ]]
    fi
  done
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
