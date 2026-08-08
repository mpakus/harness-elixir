#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FALLBACK_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ROOT="$(git -C "$FALLBACK_ROOT" rev-parse --show-toplevel 2>/dev/null || printf '%s\n' "$FALLBACK_ROOT")"
cd "$ROOT"

MODE="${1:-structure}"
if [[ "$MODE" != "structure" && "$MODE" != "quality" && "$MODE" != "full" ]]; then
  echo "Usage: $0 [structure|quality|full]"
  exit 2
fi

required=(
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

if grep -RInE --exclude-dir=.git --exclude='*.example' \
  '(sk-[A-Za-z0-9_-]{20,}|AKIA[0-9A-Z]{16}|BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY)' \
  . >"$secret_scan" 2>/dev/null; then
  echo "POSSIBLE SECRET MATERIAL FOUND:"
  cat "$secret_scan"
  failed=1
fi

has_dep() {
  local dep="$1"
  grep -Eq "\{:${dep},|\"${dep}\"" mix.exs 2>/dev/null
}

run_check() {
  echo
  echo "==> $*"
  "$@"
}

if [[ -f mix.exs ]]; then
  echo "Phoenix/Elixir project detected."

  if command -v mix >/dev/null 2>&1; then
    echo "mix available: $(mix --version | tail -n 1)"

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
        run_check mix credo --strict
      fi

      if has_dep sobelow; then
        run_check mix sobelow --exit
      fi
    fi

    if [[ "$MODE" == "full" ]] && has_dep dialyxir; then
      run_check mix dialyzer
    fi
  else
    echo "WARN: mix is not available in PATH; code checks skipped."
  fi
else
  echo "INFO: mix.exs not present yet; harness-only check."
fi

if grep -q 'Product name: `TODO`' PROJECT.md 2>/dev/null; then
  echo "WARN: PROJECT.md has not been initialized."
fi

if [[ "$failed" -ne 0 ]]; then
  echo "Harness check failed."
  exit 1
fi

echo
echo "Harness structure OK."
if [[ "$MODE" == "structure" && -f mix.exs ]]; then
  echo "TIP: run '$0 quality' for format/compile/test/Credo/Sobelow."
  echo "TIP: run '$0 full' to include Dialyxir."
fi
