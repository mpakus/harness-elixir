#!/usr/bin/env bash
set -euo pipefail

# Bash 3.2 can continue past a failed [[ ... ]] under set -e.
fail_assertion() {
  echo "Assertion failed at line $1" >&2
  exit 1
}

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
[[ "$output" == *"MISSING: $skill"* ]] || fail_assertion "$LINENO"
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
case "$1" in
  test) exit "${test_status:-0}" ;;
  credo) exit "${credo_status:-0}" ;;
  sobelow) exit "${sobelow_status:-0}" ;;
  dialyzer) exit "${dialyzer_status:-0}" ;;
esac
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
# A package can remain in deps/ after it disappears from the lock. Retain
# the paths, but warn once per package, separately from the listing.
printf '%%{\n  "phoenix": {:hex, :phoenix, "1.8.19"},\n  "tool_extra": {}\n}\n' > "$expected_root/mix.lock"
"$check" guidance --mix-root "services/web app" > "$fixture/guides" 2> "$fixture/notes"
LC_ALL=C sort -o "$fixture/guides" "$fixture/guides"
diff -u - "$fixture/guides" <<'GUIDES'
deps/phoenix/usage-rules/liveview.md
deps/tool/usage-rules.md
deps/tool/usage-rules/skills/check/SKILL.md
GUIDES
[[ "$(wc -l < "$fixture/notes")" -eq 1 ]] || fail_assertion "$LINENO"
grep -Fq 'deps/tool ' "$fixture/notes"
[[ ! -e "$mix_log" ]] || fail_assertion "$LINENO"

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
[[ "$("$check" guidance)" == "deps/other/usage-rules.md" ]] || fail_assertion "$LINENO"
mkdir "$app/empty"
mv "$app/mix.exs" "$app/empty/mix.exs"
"$check" guidance --mix-root empty > "$fixture/empty-list"
[[ ! -s "$fixture/empty-list" ]] || fail_assertion "$LINENO"
for invalid in "services" "../outside" "external" "missing"; do
  for mode in full guidance; do
    if "$check" "$mode" --mix-root "$invalid" > /dev/null 2>&1; then
      echo "Accepted invalid Mix root: $invalid" >&2
      exit 1
    else
      [[ $? == 2 ]] || fail_assertion "$LINENO"
    fi
  done
done

if version_status=1 "$check" full --mix-root "services/web app" > /dev/null 2>&1; then
  echo "Accepted a broken Mix installation" >&2
  exit 1
fi

printf '%s\n' '{:sobelow, "~> 0.20"}' '{:dialyxir, "~> 1.4"}' >> "$expected_root/mix.exs"
if output="$(MIX_ENV=test test_status=17 "$check" full --mix-root "services/web app" 2>&1)"; then
  echo "Accepted a failed test command" >&2
  exit 1
else
  [[ $? == 17 && "$output" == *"MIX_ENV=test"* && "$output" == *"FAILED: mix test (exit 17)"* ]] || fail_assertion "$LINENO"
  [[ "$(tail -n 1 "$mix_log")" == test ]] || fail_assertion "$LINENO"
fi

# Full reports every configured analyzer after tests pass, preserving the
# first failure. Quality still stops on the first failed command.
if output="$(credo_status=30 sobelow_status=1 "$check" full --mix-root "services/web app" 2>&1)"; then
  echo "Accepted failed analysis" >&2
  exit 1
else
  [[ $? == 30 && "$output" == *"FAILED: mix credo --strict"* && "$output" == *"FAILED: mix sobelow --exit"* ]] || fail_assertion "$LINENO"
  [[ "$(tail -n 1 "$mix_log")" == dialyzer ]] || fail_assertion "$LINENO"
  [[ "$output" == *"==> mix dialyzer"*"Harness analysis failed:"*"mix credo --strict (exit 30)"*"mix sobelow --exit (exit 1)" ]] || fail_assertion "$LINENO"
fi
if credo_status=30 "$check" quality --mix-root "services/web app" > /dev/null 2>&1; then
  exit 1
else
  [[ $? == 30 && "$(tail -n 1 "$mix_log")" == "credo --strict" ]] || fail_assertion "$LINENO"
fi
if dialyzer_status=4 "$check" full --mix-root "services/web app" > /dev/null 2>&1; then
  exit 1
else
  [[ $? == 4 ]] || fail_assertion "$LINENO"
fi

# Long task identifiers can contain the key prefix inside a word.
mkdir -p "$app/lib"
printf '%s\n' 'id="task-dependency-selection-panel"' > "$app/lib/board.ex"
printf '%s\n' 'task-list-item-checkbox-enabled' > "$deps/tool/markup.md"
"$check" structure

# Keep scanning application and dependency files. Report filenames only.
marker="sk-$(printf '%024d' 0)"
printf '%s\n' "$marker" > "$app/sample.txt"
printf 'value="%s"\n' "$marker" > "$deps/tool/sample.ex"
if output="$("$check" structure 2>&1)"; then
  echo "Accepted a secret marker" >&2
  exit 1
fi
[[ "$output" == *"sample.txt"* && "$output" != *"$marker"* ]] || fail_assertion "$LINENO"
[[ "$output" == *"sample.ex"* && "$output" != *"board.ex"* && "$output" != *"markup.md"* ]] || fail_assertion "$LINENO"

# An incomplete scan must not silently turn into a pass.
cat > "$fixture/bin/grep" <<'GREP'
#!/usr/bin/env bash
exit 2
GREP
chmod +x "$fixture/bin/grep"
if output="$("$check" structure 2>&1)"; then
  echo "Accepted an incomplete scan" >&2
  exit 1
fi
[[ "$output" == *"secret scan incomplete"* ]] || fail_assertion "$LINENO"
