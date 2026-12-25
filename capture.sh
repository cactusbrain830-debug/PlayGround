#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to an output directory outside the source project}"

/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
/usr/bin/time -p test -f "${RUNTIME_DIR:?}/scripts/default-capture.mjs"
# The runtime capture opens the supplied URL unchanged, waits for visible content,
# captures 1440x900 and 390x844 PNGs, and closes only its own browser.
export CAPTURE_STRICT=1
export CAPTURE_READY_SELECTOR="${CAPTURE_READY_SELECTOR:-.intro-card}"
export CAPTURE_START_SELECTOR="${CAPTURE_START_SELECTOR:-#start}"
/usr/bin/time -p node "$RUNTIME_DIR/scripts/default-capture.mjs"
