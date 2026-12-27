#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
BASE_DIR="$PROJECT_ROOT/cka-practice"
STATE_DIR="$PROJECT_ROOT/.cka-state"
ACTIVE_FILE="$STATE_DIR/active-question"
export KUBECONFIG="${KUBECONFIG:-$HOME/.kube/cka-config}"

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

[[ $# -eq 1 ]] || { echo "Usage: ./cka-practice/scripts/teardown-question.sh <number|question-NN-name|all>" >&2; exit 2; }
INPUT="$1"
if [[ "$INPUT" == all ]]; then
  [[ -f "$ACTIVE_FILE" ]] || { echo "No active exercise to teardown."; exit 0; }
  INPUT="$(cat "$ACTIVE_FILE")"
  if [[ "$INPUT" == question-08-* ]]; then
    echo "Exercise 8 teardown resets the entire cluster. Select it explicitly with teardown-question.sh 8." >&2
    exit 1
  fi
fi
QUESTION_DIR="$(resolve_question_dir "$INPUT")" || { echo "Error: no exercise matches '$INPUT'." >&2; exit 1; }
DIR_NAME="$(basename "$QUESTION_DIR")"
[[ -f "$ACTIVE_FILE" ]] || { echo "No active exercise marker. Refusing unowned cleanup." >&2; exit 1; }
ACTIVE="$(cat "$ACTIVE_FILE")"
[[ "$ACTIVE" == "$DIR_NAME" ]] || {
  echo "Active exercise is $ACTIVE, not $DIR_NAME. Teardown the active exercise first." >&2
  exit 1
}
TEARDOWN="$QUESTION_DIR/teardown.bash"
[[ -f "$TEARDOWN" ]] || { echo "Missing teardown script: $TEARDOWN" >&2; exit 1; }
export CKA_PROJECT_ROOT="$PROJECT_ROOT" CKA_STATE_DIR="$STATE_DIR"
if [[ ! -f "$STATE_DIR/preflight-ok" ]]; then
  echo "Setup preflight did not pass; no lab mutations were started, so no resources will be removed."
  case "$DIR_NAME" in
    question-09-*) rm -rf "$STATE_DIR/question-09" ;;
    question-11-*) rm -rf "$STATE_DIR/question-11" ;;
    question-14-*) rm -rf "$STATE_DIR/question-14" ;;
    question-15-*)
      if [[ -f "$STATE_DIR/question-15/preflight-started" ]]; then
        rm -f "$STATE_DIR/question-15-apiserver.yaml" "$STATE_DIR/question-15-apiserver.meta"
        rm -rf "$STATE_DIR/question-15"
      fi
      ;;
  esac
  rm -f "$STATE_DIR/active-details"
  rm -f "$ACTIVE_FILE"
  rmdir "$STATE_DIR" 2>/dev/null || true
  exit 0
fi
echo "==> Tearing down $DIR_NAME"
if ! bash "$TEARDOWN"; then
  echo "Teardown failed. The active marker is intentionally retained for recovery." >&2
  exit 1
fi
if [[ "$DIR_NAME" == question-15-* ]]; then rm -f "$STATE_DIR/question-15-apiserver.yaml" "$STATE_DIR/question-15-apiserver.meta"; fi
rm -f "$STATE_DIR/preflight-ok"
case "$DIR_NAME" in
  question-09-*) rm -rf "$STATE_DIR/question-09" ;;
  question-11-*) rm -rf "$STATE_DIR/question-11" ;;
  question-14-*) rm -rf "$STATE_DIR/question-14" ;;
  question-17-*) rm -rf "$STATE_DIR/question-17" ;;
  question-15-*) rm -rf "$STATE_DIR/question-15" ;;
esac
rm -f "$STATE_DIR/active-details" "$ACTIVE_FILE"
rmdir "$STATE_DIR" 2>/dev/null || true
echo "Teardown complete; no exercise is marked active."
