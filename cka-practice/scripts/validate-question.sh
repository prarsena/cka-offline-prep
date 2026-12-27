#!/usr/bin/env bash
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
BASE_DIR="$PROJECT_ROOT/cka-practice"
STATE_DIR="$PROJECT_ROOT/.cka-state"
ACTIVE_FILE="$STATE_DIR/active-question"

resolve_question_dir() {
  local input="$1" match
  if [[ "$input" =~ ^[0-9]+$ ]]; then
    printf -v input 'question-%02d' "$((10#$input))"
    match="$(find "$BASE_DIR" -mindepth 1 -maxdepth 1 -type d -name "$input-*" -print -quit)"
  else
    match="$BASE_DIR/$input"
    [[ -d "$match" ]] || match="$input"
  fi
  [[ -d "$match" && "$(dirname "$match")" == "$BASE_DIR" ]] || return 1
  printf '%s\n' "$match"
}

if [[ $# -ne 1 ]]; then
  echo "Usage: ./cka-practice/scripts/validate-question.sh <number|question-NN-name|all>" >&2
  exit 2
fi
[[ -n "${KUBECONFIG:-}" ]] || {
  echo 'Error: KUBECONFIG is unset. Run: export KUBECONFIG="$HOME/.kube/cka-config"' >&2
  exit 1
}

run_one() {
  local dir="$1" validator="$1/validate.bash" name
  name="$(basename "$dir")"
  if [[ ! -f "$validator" ]]; then
    echo "UNAVAILABLE: $name has no validate.bash"
    return 3
  fi
  echo "==> Validating $name"
  bash "$validator"
}

if [[ "$1" == all ]]; then
  total=0 passed=0 failed=0 unavailable=0
  for i in $(seq 1 19); do
    dir="$(resolve_question_dir "$i")" || { echo "UNAVAILABLE: exercise $i directory missing"; unavailable=$((unavailable + 1)); total=$((total + 1)); continue; }
    total=$((total + 1))
    run_one "$dir"
    rc=$?
    if [[ $rc -eq 0 ]]; then passed=$((passed + 1))
    elif [[ $rc -eq 3 ]]; then unavailable=$((unavailable + 1))
    else failed=$((failed + 1)); fi
  done
  printf '\nValidation summary: %s total, %s passed, %s failed, %s unavailable\n' "$total" "$passed" "$failed" "$unavailable"
  (( failed == 0 && unavailable == 0 ))
else
  dir="$(resolve_question_dir "$1")" || { echo "Error: no exercise matches '$1'." >&2; exit 1; }
  if [[ ! -f "$ACTIVE_FILE" ]]; then
    echo "No active exercise marker. Run its setup first." >&2
    exit 1
  fi
  if [[ "$(cat "$ACTIVE_FILE")" != "$(basename "$dir")" ]]; then
    echo "Active exercise is $(cat "$ACTIVE_FILE"); validate it or teardown it before checking another." >&2
    exit 1
  fi
  run_one "$dir"
  exit $?
fi
