# GhostESP for Freenove FNK0104B

Unofficial board-support port of GhostESP to the Freenove FNK0104B ESP32-S3 display module, based on the upstream GhostESP v2.2.2 stable release.

Status: **v2.2.2+fnk0104b.1** (version numbering aligned to the upstream GhostESP v2.2.2 base: first FNK0104B build on v2.2.2) — verified on real hardware on 2026-12-12 (see `docs/tested-features.md`). This is a community project and is not affiliated with or endorsed by GhostESP-Revival, Espressif, or Freenove.

## What it does

Adds a GhostESP board target for the FNK0104B (ESP32-S3R8, 16 MB flash, 8 MB OPI PSRAM):

- ILI9341 SPI display, portrait 240x320, with FT6336 capacitive touch;
- microSD card in 1-bit SDMMC mode (read/write verified);
- NeoPixel addressable LED on GPIO42 (off by default, as upstream);
- battery ADC on GPIO9 (level shown as a percentage in the UI);
- upstream GhostESP features enabled by the profile: WiFi scan/AP, BLE scan, serial CLI, WebUI.

The port is delivered as a single patch (`patches/0001-freenove-fnk0104b.patch`, 6 files) against GhostESP `v2.2.2` at commit `98d92efb8202cb4139e995600e4357ae50bbaab6`, plus the board profile `configs/sdkconfig.freenove_fnk0104b`. The patch also contains two small upstream bug fixes (stale NeoPixel effect-task handle; touch move-event gate ignoring the lockscreen overlay), both verified on hardware.

Out of scope for v0.1: audio (ES8311 codec — not supported by GhostESP), SD 4-bit mode, on-device OTA, landscape orientation (unverified). See `docs/known-issues.md`.

## Repository layout

```text
patches/     port patch against GhostESP v2.2.2 (see upstream.lock)
firmware/    prebuilt binaries (firmware/fnk0104b_s3_2.8/) with SHA256SUMS and FLASH.md
scripts/     bootstrap.sh, apply-patches.sh, build.sh, flash.sh
docs/        hardware.md, pinout.md, flashing.md, tested-features.md, known-issues.md
GhostESP-src upstream clone created by bootstrap.sh (git-ignored, not tracked)
dist/        local build output (git-ignored)
```

## Requirements

- Linux host (the build was verified on Debian-based Linux; other platforms are untested);
- ESP-IDF v6.1 (the version used by the upstream GhostESP v2.2.2 build), installed in `~/esp-idf`:

  ```sh
  git clone -b v6.1 --depth 1 --recursive https://github.com/espressif/esp-idf.git ~/esp-idf
  ~/esp-idf/install.sh esp32s3
  ```

  If your system lacks `cmake`/`ninja`, install them through `idf_tools.py` as described in the ESP-IDF documentation;
- `git`, Python 3, and `esptool` (`python3 -m esptool`) for flashing;
- a Freenove FNK0104B board and a USB cable (the board serial port appears as `/dev/ttyACM0` on Linux).

## Quick start: prebuilt firmware

Prebuilt binaries from the verified v2.2.2+fnk0104b.1 build are in `firmware/fnk0104b_s3_2.8/`:

```sh
cd firmware/fnk0104b_s3_2.8
sha256sum -c SHA256SUMS
python3 -m esptool --chip esp32s3 -p /dev/ttyACM0 --no-stub write_flash 0x0 Ghost_ESP_IDF_FULL.bin
```

Flash the merged image at offset `0x0`. Use `--no-stub` at the default baud rate: 921600 baud reliably stalls on this board's native USB CDC port. If the serial port is not detected, put the board in download mode (hold **BOOT**, tap **RESET**, release **BOOT**). See `firmware/fnk0104b_s3_2.8/FLASH.md` and `docs/flashing.md` for the split-image offsets.

## Build from source, step by step

1. Clone this repository and enter it.
2. Fetch the upstream GhostESP source at the locked commit and apply the patch:

   ```sh
   ./scripts/bootstrap.sh
   ```

   This clones GhostESP into `GhostESP-src/` (git-ignored) at the commit recorded in `upstream.lock`, initializes submodules, and applies every patch in `patches/`.
3. Build (ESP-IDF is expected in `~/esp-idf`; override with `IDF_PATH`):

   ```sh
   ./scripts/build.sh
   ```

   Artifacts land in `dist/`: `bootloader.bin` (offset `0x0`), `partitions.bin` (`0x8000`), `firmware.bin` (app, `0x20000` in the 16 MB OTA partition layout), `Ghost_ESP_IDF_FULL.bin` (merged image, recommended), and `SHA256SUMS`.
4. Flash the merged image:

   ```sh
   ./scripts/flash.sh
   ```

   or directly:

   ```sh
   python3 -m esptool --chip esp32s3 -p /dev/ttyACM0 --no-stub write_flash 0x0 dist/Ghost_ESP_IDF_FULL.bin
   ```

Useful environment variables: `PORT` (serial port, default `/dev/ttyACM0`, used by `flash.sh`), `IDF_PATH` (default `~/esp-idf`), `CONFIG` (board profile, default `configs/sdkconfig.freenove_fnk0104b`, used by `build.sh`).

## Usage

After flashing, the board boots to the GhostESP UI in portrait: taps work across the UI, and the lockscreen slide-to-unlock gesture works after screen sleep/wake. Verified on hardware:

- SD card read/write (e.g. CLI `sd status`, `sd list`);
- WiFi scan (`scanap`) and BLE advertiser scan (`blescan -adv`) from the USB serial CLI (115200 baud; verified commands include `version`, `status`, `sd status/list`, `scanap`, `blescan`, `rgbmode rainbow`, `rgbmode off`);
- NeoPixel: `rgbmode rainbow` cycles colors on GPIO42, `rgbmode off` turns the LED off cleanly;
- WebUI: join the boot AP `GhostNet` (default WPA password `GhostNet`) and open <http://192.168.4.1>;
- battery percentage in the UI status bar with a LiPo connected (the serial `status` command does not print the battery level).

Pinout summary: display SPI SCLK 12, MOSI 11, MISO 13, CS 10, DC 46, BL 45; touch I2C SDA 16, SCL 15, INT 17, RST 18; SDMMC CLK 38, CMD 40, D0 39; NeoPixel 42; battery ADC 9. Full tables in `docs/pinout.md`.

## Known issues

See `docs/known-issues.md` for the full list. In summary: audio (ES8311) is unsupported by GhostESP and disabled; SD runs in 1-bit mode only (the board is wired for 4-bit, but GhostESP exposes 1-bit SDMMC via configuration); on-device OTA is not enabled in v0.1; landscape orientation is unverified; a numeric battery voltage reading was not captured (UI percentage only). Do not raise the esptool baud rate above the default (see above).

## Documentation

- `docs/hardware.md` — board overview;
- `docs/pinout.md` — pin assignments;
- `docs/flashing.md` — flashing procedure and download mode;
- `docs/tested-features.md` — what was verified on hardware, and how;
- `docs/known-issues.md` — known limitations and fixed upstream bugs.

## License

GPL-3.0. See `LICENSE` and `NOTICE.md`. The port in `patches/` is a derivative work of GhostESP and is distributed under the same license.

## Credits

- [GhostESP](https://github.com/GhostESP-Revival/GhostESP) by the GhostESP-Revival team and contributors — upstream firmware and board-profile system.
- Freenove — FNK0104B hardware (this port is unofficial support).
- The author's previous Bruce and Marauder ports for the same board, used as hardware/pinout reference.

FNK0104B port by [Antonino Albanese (chinderdelis)](https://github.com/chinderdelis).

---

## Italiano (riassunto)

Porting non ufficiale di GhostESP per la scheda Freenove FNK0104B (ESP32-S3R8, display ILI9341 240x320 con touch FT6336, microSD 1-bit, NeoPixel GPIO42, ADC batteria GPIO9), basato sulla release stabile upstream `v2.2.2` e compilato con ESP-IDF v6.1.

Stato (v2.2.2+fnk0104b.1, numerazione allineata alla base upstream GhostESP v2.2.2, verificato su hardware reale il 2026-12-12): avvio/UI in ritratto, touch, lettura/scrittura SD, scansioni WiFi e BLE, CLI seriale, WebUI (AP `GhostNet`, password `GhostNet`, <http://192.168.4.1>), NeoPixel (`rgbmode rainbow`/`off` senza crash dopo la correzione dell'handle stale) e slide-to-unlock dopo wake: tutto OK. Batteria visibile in UI solo come percentuale. Esclusi in questa release: audio ES8311 (non supportato da GhostESP), SD 4-bit, OTA, landscape non verificato.

Per flashare i binari precompilati: `sha256sum -c SHA256SUMS` nella cartella `firmware/fnk0104b_s3_2.8/`, poi `python3 -m esptool --chip esp32s3 -p /dev/ttyACM0 --no-stub write_flash 0x0 Ghost_ESP_IDF_FULL.bin` (mai baud 921600: il CDC USB nativo si blocca). Per compilare dai sorgenti: `./scripts/bootstrap.sh` poi `./scripts/build.sh`, infine `./scripts/flash.sh`. Dettagli in `docs/flashing.md`, `docs/tested-features.md` e `docs/known-issues.md`. Licenza GPL-3.0.
