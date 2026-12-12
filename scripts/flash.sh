#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PORT="${PORT:-/dev/ttyACM0}"
ESPTOOL="${ESPTOOL:-python3 -m esptool}"
BIN="${1:-$ROOT/dist/Ghost_ESP_IDF_FULL.bin}"

if [ ! -f "$BIN" ]; then
    echo "ERROR: merged binary not found: $BIN" >&2
    echo "Build it first with ./scripts/build.sh and merge the images (see docs/flashing.md)." >&2
    exit 1
fi

# NOTE: --no-stub at the default baud rate. On the ESP32-S3 native USB CDC
# port, flashing at 921600 baud reliably stalls (verified on this board
# with the Marauder port). Do not raise the baud rate here.
$ESPTOOL --chip esp32s3 -p "$PORT" --no-stub write_flash 0x0 "$BIN"
