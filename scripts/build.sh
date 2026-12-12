#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="${1:-$ROOT/GhostESP-src}"
CONFIG="${CONFIG:-configs/sdkconfig.freenove_fnk0104b}"

# ESP-IDF is expected in ~/esp-idf (see NOTE.md); override with IDF_PATH.
IDF_PATH="${IDF_PATH:-$HOME/esp-idf}"
if [ ! -f "$IDF_PATH/export.sh" ]; then
    echo "ERROR: ESP-IDF not found at $IDF_PATH (export.sh missing)." >&2
    echo "Clone espressif/esp-idf v6.1 there first; see NOTE.md." >&2
    exit 1
fi

# Apply the board profile the same way upstream CI (compile_all.yml) does.
rm -f "$SRC/sdkconfig" "$SRC/sdkconfig.defaults"
cp "$SRC/$CONFIG" "$SRC/sdkconfig.defaults"
cp "$SRC/$CONFIG" "$SRC/sdkconfig"
printf '\n# CONFIG_FATFS_USE_DYN_BUFFERS is not set\n' >> "$SRC/sdkconfig.defaults"
printf '\n# CONFIG_FATFS_USE_DYN_BUFFERS is not set\n' >> "$SRC/sdkconfig"
printf '\n# CONFIG_ESP_GDBSTUB_ENABLED is not set\n' >> "$SRC/sdkconfig.defaults"
printf '\n# CONFIG_ESP_GDBSTUB_ENABLED is not set\n' >> "$SRC/sdkconfig"

set +u
. "$IDF_PATH/export.sh" >/dev/null 2>&1
set -u
export CMAKE_BUILD_PARALLEL_LEVEL="${CMAKE_BUILD_PARALLEL_LEVEL:-$(nproc)}"
idf.py -C "$SRC" set-target esp32s3
idf.py -C "$SRC" build

idf.py -C "$SRC" merge-bin

mkdir -p "$ROOT/dist"
cp "$SRC/build/bootloader/bootloader.bin" "$ROOT/dist/bootloader.bin"
cp "$SRC/build/partition_table/partition-table.bin" "$ROOT/dist/partitions.bin"
cp "$SRC/build/Ghost_ESP_IDF.bin" "$ROOT/dist/firmware.bin"
cp "$SRC/build/Ghost_ESP_IDF.elf" "$ROOT/dist/Ghost_ESP_IDF.elf" || true
cp "$SRC/build/merged-binary.bin" "$ROOT/dist/Ghost_ESP_IDF_FULL.bin"
(cd "$ROOT/dist" && sha256sum bootloader.bin partitions.bin firmware.bin Ghost_ESP_IDF_FULL.bin > SHA256SUMS)
echo "artifacts: $ROOT/dist/"
