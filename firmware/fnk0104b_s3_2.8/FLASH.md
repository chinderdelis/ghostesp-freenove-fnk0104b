# Flash — FNK0104B GhostESP beta (2026-12-12)

Build: GhostESP `v2.2.2` + `patches/0001-freenove-fnk0104b.patch`, ESP-IDF v6.1.
Tested on real FNK0104B hardware on 2026-12-12: boot/UI, touch (taps),
SD 1-bit read/write, WiFi scan, BLE scan, serial CLI, NeoPixel
(`rgbmode rainbow`/`off`). This binary set also includes local fixes for
the `rgbmode off` panic and slide-to-unlock after wake (both verified on
hardware 2026-12-12 evening); it was flashed at `0x0` with
`esptool --no-stub` (hash verified). Known issues: see
`../../docs/known-issues.md`. Full procedure: `../../docs/flashing.md`.

| File | Flash offset | Notes |
| --- | --- | --- |
| `Ghost_ESP_IDF_FULL.bin` | `0x0` | Recommended: merged image (bootloader + partitions + ota_data + app) |
| `bootloader.bin` | `0x0` | Split flashing |
| `partitions.bin` | `0x8000` | Split flashing |
| `ota_data_initial.bin` | `0x10000` | Split flashing |
| `firmware.bin` | `0x20000` | App only — do not flash alone at `0x0` |

```sh
sha256sum -c SHA256SUMS
python3 -m esptool --chip esp32s3 -p /dev/ttyACM0 --no-stub write_flash 0x0 Ghost_ESP_IDF_FULL.bin
```

Use `--no-stub` at the default baud rate (921600 stalls on the native USB CDC).
