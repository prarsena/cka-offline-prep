#!/usr/bin/env bash
set -euo pipefail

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
  [[ -d "$match" ]] || return 1
  [[ "$(dirname "$match")" == "$BASE_DIR" ]] || return 1
  printf '%s\n' "$match"
}

if [[ $# -ne 1 ]]; then
  echo "Usage: ./cka-practice/scripts/run-question.sh <number|question-NN-name>" >&2
  exit 2
fi

if ! command -v glow >/dev/null 2>&1; then
  echo "Error: glow is required to display exercise prompts. Install it with: brew install glow" >&2
  exit 1
fi

QUESTION_DIR="$(resolve_question_dir "$1")" || {
  echo "Error: no exercise matches '$1'." >&2
  exit 1
}
DIR_NAME="$(basename "$QUESTION_DIR")"
QUESTION_NUM="${DIR_NAME#question-}"
QUESTION_NUM="${QUESTION_NUM%%-*}"
SETUP="$QUESTION_DIR/LabSetUp.bash"
QUESTION_TEXT="$QUESTION_DIR/question-${QUESTION_NUM}.md"
SOLUTION="$QUESTION_DIR/SolutionNotes.bash"

[[ -f "$SETUP" ]] || { echo "Missing setup script: $SETUP" >&2; exit 1; }
[[ -f "$QUESTION_TEXT" ]] || { echo "Missing exercise prompt: $QUESTION_TEXT" >&2; exit 1; }
[[ -n "${KUBECONFIG:-}" ]] || {
  echo 'Error: KUBECONFIG is unset. From the project root run: export KUBECONFIG="$HOME/.kube/cka-config"' >&2
  exit 1
}

mkdir -p "$STATE_DIR"
chmod 700 "$STATE_DIR"
if ! (set -o noclobber; printf '%s\n' "$DIR_NAME" > "$ACTIVE_FILE") 2>/dev/null; then
  active="$(cat "$ACTIVE_FILE" 2>/dev/null || true)"
  [[ -n "$active" ]] || active="another launcher is starting"
  echo "Error: an exercise is already marked active: $active." >&2
  echo "Teardown that exercise before starting another." >&2
  exit 1
fi

printf 'question=%s\nstarted_at=%s\n' "$DIR_NAME" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" > "$STATE_DIR/active-details"

export CKA_PROJECT_ROOT="$PROJECT_ROOT"
export CKA_STATE_DIR="$STATE_DIR"
echo "==> Setting up $DIR_NAME"
if ! bash "$SCRIPT_DIR/preflight-question.sh" "$DIR_NAME" || ! bash "$SETUP"; then
  echo "Setup failed. The active marker is intentionally retained; run teardown for $DIR_NAME." >&2
  exit 1
fi

echo
echo "==> Exercise prompt"
glow "$QUESTION_TEXT"
echo
[[ -f "$SOLUTION" ]] && echo "Hints: see $SOLUTION"
