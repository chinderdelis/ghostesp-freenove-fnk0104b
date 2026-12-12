# GhostESP for Freenove FNK0104B

Board support for running [GhostESP](https://github.com/GhostESP-Revival/GhostESP) on the **Freenove FNK0104B** 2.8" ESP32-S3 display module.

This repository contains:

- the board profile and small upstream fixes as a **patch** against GhostESP `v2.2.2` (see `upstream.lock` and `patches/`);
- **documentation** (pinout, flashing, tested features, known issues);
- **build/flash scripts**;
- prebuilt firmware under `dist/` (local build output, git-ignored) once a release is cut.

Upstream base: GhostESP `v2.2.2` @ `98d92efb8202cb4139e995600e4357ae50bbaab6` (latest stable release, 2026-10-15), built with ESP-IDF v6.1, board profile `configs/sdkconfig.freenove_fnk0104b`.

> Unofficial community project, not affiliated with Freenove or GhostESP-Revival. GhostESP is licensed GPL-3.0; see `NOTICE.md` and `LICENSE`.

## What it does

Adds a GhostESP board target for the FNK0104B (ESP32-S3R8, 16 MB flash, 8 MB OPI PSRAM): ILI9341 SPI display (portrait 240x320) with FT6336 touch, microSD in 1-bit SDMMC mode, NeoPixel on GPIO42, battery ADC on GPIO9. WiFi/BLE/CLI/WebUI are the upstream GhostESP features enabled by the profile. Audio (ES8311 codec) and on-device OTA are out of scope for v0.1; see `docs/known-issues.md`.

## Requirements

- Linux (macOS likely works, untested)
- ESP-IDF v6.1 installed in `~/esp-idf` (`git clone -b v6.1 --depth 1 --recursive https://github.com/espressif/esp-idf.git ~/esp-idf`, then `~/esp-idf/install.sh esp32s3`, plus the `cmake` and `ninja` tools if your system lacks them)
- Python 3, `git`, `esptool` (`python3 -m esptool`) for flashing

## Install / load step by step

1. Clone this repository and enter it.
2. Bootstrap the upstream source at the locked commit and apply the patch:

   ```sh
   ./scripts/bootstrap.sh
   ```

   This clones GhostESP into `GhostESP-src/` (git-ignored) at the commit recorded in `upstream.lock`, then applies everything in `patches/`.

3. Build:

   ```sh
   ./scripts/build.sh
   ```

   Artifacts land in `dist/`: `bootloader.bin` (0x0), `partitions.bin` (0x8000), `firmware.bin` (app, 0x20000 in the OTA layout), `Ghost_ESP_IDF_FULL.bin` (merged image, recommended), `SHA256SUMS`.

## Usage

Flash the merged image at offset `0x0` (see `docs/flashing.md` for download mode and the full procedure):

```sh
python3 -m esptool --chip esp32s3 -p /dev/ttyACM0 --no-stub write_flash 0x0 dist/Ghost_ESP_IDF_FULL.bin
```

> Use `--no-stub` at the default baud rate: 921600 baud stalls on this board's native USB CDC port.

Pinout summary: display SPI SCLK 12, MOSI 11, MISO 13, CS 10, DC 46, BL 45; touch I2C SDA 16, SCL 15, INT 17, RST 18; SDMMC CLK 38, CMD 40, D0 39; NeoPixel 42; battery ADC 9. Full tables in `docs/pinout.md`.

Useful environment variables for the scripts: `PORT` (default `/dev/ttyACM0`), `IDF_PATH` (default `~/esp-idf`), `CONFIG` (default `configs/sdkconfig.freenove_fnk0104b`).

## Known issues

See `docs/known-issues.md`. In short: audio (ES8311) is not supported by GhostESP and is disabled; SD is 1-bit only; on-device OTA is not enabled in v0.1. First hardware test run (2026-12-12): boot/UI, touch taps, SD read/write, WiFi scan, BLE scan, NeoPixel (via CLI `rgbmode rainbow`) and serial CLI verified; slide-to-unlock after screen sleep is broken and WebUI/battery are not yet verified (see `docs/tested-features.md`). Prebuilt beta binaries are in `firmware/fnk0104b_s3_2.8/`.

## License

GPL-3.0. See `LICENSE` and `NOTICE.md`.

## Credits

- [GhostESP](https://github.com/GhostESP-Revival/GhostESP) and its contributors (upstream firmware and board-profile system).
- Freenove for the hardware (unofficial support).
- The author's previous Bruce and Marauder ports for this board, used as pinout/hardware reference.

---

# Italiano (riassunto)

Porting non ufficiale di GhostESP per la scheda Freenove FNK0104B (ESP32-S3, display ILI9341 240x320 con touch FT6336, microSD, NeoPixel, ADC batteria). Basato sulla release stabile upstream `v2.2.2`, compilato con ESP-IDF v6.1 installato in `~/esp-idf`.

Per compilare: `./scripts/bootstrap.sh` poi `./scripts/build.sh`. Per flashare l'immagine merged (`dist/Ghost_ESP_IDF_FULL.bin` a offset `0x0`): `python3 -m esptool --chip esp32s3 -p /dev/ttyACM0 --no-stub write_flash 0x0 dist/Ghost_ESP_IDF_FULL.bin` (mai baud 921600: il CDC USB nativo si blocca). Dettagli in `docs/flashing.md`.

Stato: build locale verificata e primo test su hardware reale il 2026-12-12 (avvio/UI, touch, SD, scansioni WiFi/BLE, NeoPixel via CLI, CLI: OK; slide-to-unlock dopo lo spegnimento schermo: guasto noto; WebUI/batteria: da verificare — dettagli in `docs/tested-features.md`). Binari beta in `firmware/fnk0104b_s3_2.8/` con `FLASH.md`. Audio ES8311 escluso (non supportato da GhostESP), SD solo 1-bit, OTA escluso in v0.1. Licenza GPL-3.0.
