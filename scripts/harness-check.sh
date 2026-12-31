#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd -P "$SCRIPT_DIR/.."

usage() {
  echo "Usage: $0 [structure|quality|full|guidance] [--mix-root DIRECTORY]" >&2
  exit 2
}

MODE=structure
case "${1:-}" in
  structure|quality|full|guidance) MODE="$1"; shift ;;
esac

mix_root=.
if (( $# > 0 )); then
  [[ $# == 2 && "$1" == "--mix-root" && -n "$2" && "$2" != /* ]] || usage
  mix_root="$2"
fi

project_dir="$PWD"
if [[ $# -gt 0 || "$MODE" == guidance ]]; then
  if ! project_dir="$(cd -P -- "./$mix_root" && pwd -P)" ||
     [[ "$project_dir/" != "$PWD/"* || ! -f "$project_dir/mix.exs" ]]; then
    echo "ERROR: select a directory with mix.exs inside the harness using --mix-root." >&2
    exit 2
  fi
fi

# Check the conventional Mix lock key once per package that ships guidance.
# Path dependencies and shared locks can legitimately lack a local entry.
list_guide() {
  [[ -f "$1" && ! -L "$1" ]] || return 0
  if [[ "$package" != "$last_package" ]]; then
    last_package="$package"
    if [[ -f mix.lock && ! -L mix.lock ]] && ! grep -Fq "\"${package#deps/}\":" mix.lock; then
      printf 'NOTE: %q has no matching key in local mix.lock. Verify the dependency source.\n' "$package" >&2
    fi
  fi
  printf '%q\n' "$1"
}

# Discovery lists paths only. Do not evaluate mix.exs or follow linked packages.
if [[ "$MODE" == guidance ]]; then
  cd "$project_dir"
  [[ -d deps && ! -L deps ]] || exit 0
  last_package=
  for package in deps/*; do
    [[ -d "$package" && ! -L "$package" ]] || continue
    rules="$package/usage-rules"
    list_guide "$rules.md"
    [[ -d "$rules" && ! -L "$rules" ]] || continue
    for guide in "$rules"/*.md; do
      list_guide "$guide"
    done
    [[ -d "$rules/skills" && ! -L "$rules/skills" ]] || continue
    for skill in "$rules/skills"/*; do
      [[ ! -L "$skill" ]] || continue
      list_guide "$skill/SKILL.md"
    done
  done
  exit 0
fi

required=(
  ".agents/skills/elixir-project-harness/SKILL.md"
  "AGENTS.md"
  "PROJECT.md"
  "ARCHITECTURE.md"
  "docs/ENGINEERING.md"
  "docs/PHOENIX.md"
  "docs/DATABASE.md"
  "docs/SECURITY.md"
  "docs/STATIC_ANALYSIS.md"
  "docs/TESTING.md"
  "docs/PLANS.md"
)

failed=0

for file in "${required[@]}"; do
  if [[ ! -f "$file" ]]; then
    echo "MISSING: $file"
    failed=1
  fi
done

secret_scan="$(mktemp -t harness-secrets.XXXXXX)"
trap 'rm -f "$secret_scan"' EXIT

# Match a token prefix, not the end of a word such as "task-...".
scan_status=0
LC_ALL=C grep -RIlE --exclude-dir=.git --exclude='*.example' \
  '((^|[^[:alnum:]])sk-[A-Za-z0-9_-]{20,}|AKIA[0-9A-Z]{16}|BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY)' \
  . >"$secret_scan" 2>/dev/null || scan_status=$?
if [[ -s "$secret_scan" ]]; then
  echo "POSSIBLE SECRET MATERIAL FOUND:"
  cat "$secret_scan"
  failed=1
fi
if (( scan_status > 1 )); then
  echo "ERROR: secret scan incomplete (grep exit $scan_status)." >&2
  failed=1
fi

has_dep() {
  local dep="$1"
  grep -Eq "\{:${dep},|\"${dep}\"" mix.exs 2>/dev/null
}

run_check() {
  echo
  echo "==> $*"
  "$@" || {
    local status=$?
    echo "FAILED: $* (exit $status)" >&2
    return "$status"
  }
}

# Independent analyzers can still give useful results after another fails.
analysis_status=0
analysis_failures=()
run_analysis() {
  run_check "$@" || {
    local status=$?
    [[ "$MODE" == full ]] || exit "$status"
    analysis_failures+=("$* (exit $status)")
    if (( analysis_status == 0 )); then
      analysis_status=$status
    fi
  }
}

if grep -q 'Product name: `TODO`' PROJECT.md 2>/dev/null; then
  echo "WARN: PROJECT.md has not been initialized."
fi

cd "$project_dir"
if [[ -f mix.exs ]]; then
  echo "Phoenix/Elixir project detected in $mix_root (MIX_ENV=${MIX_ENV:-task default})."

  if command -v mix >/dev/null 2>&1 && mix_version="$(mix --version)"; then
    echo "mix available: ${mix_version##*$'\n'}"

    for dep in credo dialyxir sobelow; do
      if has_dep "$dep"; then
        echo "quality dependency present: $dep"
      else
        echo "WARN: recommended quality dependency missing: $dep"
      fi
    done

    if [[ "$MODE" == "quality" || "$MODE" == "full" ]]; then
      run_check mix format --check-formatted
      run_check mix compile --warnings-as-errors
      run_check mix test

      if has_dep credo; then
        run_analysis mix credo --strict
      fi

      if has_dep sobelow; then
        run_analysis mix sobelow --exit
      fi
    fi

    if [[ "$MODE" == "full" ]] && has_dep dialyxir; then
      run_analysis mix dialyzer
    fi
  elif [[ "$MODE" == "structure" ]]; then
    echo "WARN: Mix is unavailable in $mix_root."
  else
    echo "ERROR: $MODE checks require a working Mix installation in $mix_root." >&2
    exit 1
  fi
else
  echo "INFO: mix.exs not present yet; harness-only check."
fi

if (( analysis_status != 0 )); then
  echo "Harness analysis failed:" >&2
  printf '  %s\n' "${analysis_failures[@]}" >&2
  exit "$analysis_status"
fi

if [[ "$failed" -ne 0 ]]; then
  echo "Harness check failed."
  exit 1
fi

echo
echo "Harness structure OK."
if [[ "$MODE" == "structure" && -f mix.exs ]]; then
  echo "TIP: use quality for format/compile/test/Credo/Sobelow or full to include Dialyxir."
fi
