#!/usr/bin/env bash
set -euo pipefail

: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR for screenshots}"
: "${RUNTIME_DIR:?RUNTIME_DIR must point to the preview runtime}"

/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
# The explicit selector starts this game's menu before both captures. The
# runtime owns browser launch, load/render checks, screenshots, and cleanup.
export CAPTURE_START_SELECTOR="${CAPTURE_START_SELECTOR:-button#start}"
export CAPTURE_STRICT="${CAPTURE_STRICT:-1}"
/usr/bin/time -p node "$RUNTIME_DIR/scripts/default-capture.mjs"
