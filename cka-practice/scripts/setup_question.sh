#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ $# -lt 1 ]]; then
  echo "Usage: ./cka-practice/scripts/setup_question.sh <question-number|question-dir>" >&2
  exit 1
fi

exec "${SCRIPT_DIR}/run-question.sh" "$@"
