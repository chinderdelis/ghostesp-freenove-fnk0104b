# Tested features

First hardware test run: 2026-12-12, board Freenove FNK0104B (ESP32-S3R8,
16 MB flash, 8 MB PSRAM), firmware built from GhostESP `v2.2.2` +
`patches/0001-freenove-fnk0104b.patch`, flashed as merged image at `0x0`
with `esptool --no-stub` (default baud). Serial log over native USB
(`/dev/ttyACM0`, 115200). Stock firmware backed up locally before flashing
(`backups/fnk0104b_stock_first4MB.bin`, git-ignored).

| Feature | Status |
| --- | --- |
| Build (ESP-IDF v6.1, `configs/sdkconfig.freenove_fnk0104b`) | Verified 2026-12-12 (`idf.py build` + `merge-bin` OK; resolved config checked in `build/config/sdkconfig.h`) |
| Boot / splash screen | Verified: boots to GhostESP UI, banner `Build Name: freenove_fnk0104b`, Git `98d92ef`, app `v2.2.2-dirty` |
| Display (ILI9341, portrait 240x320) | Verified by eye: UI readable, correct orientation. Boot log warns `ledc: GPIO 45 is not usable, maybe conflict` (non-blocking; backlight works) |
| Touch (FT6336) | Verified by eye: taps work across the UI, mapping correct. One issue: "slide to unlock" works the first time only; after the screen turns off/on the slide no longer unlocks while other taps on the same screen still work (see `docs/known-issues.md`) |
| Backlight PWM (GPIO45) | Verified by eye (display readable; screen sleep/wake exercised via the slide-unlock test) |
| SD card (SDMMC 1-bit) | Verified: mounts (`sd status`: physical, 30255 MB), WiFi scan file written to `/mnt/ghostesp/scans/ap_scan_0.txt` and listed back with `sd list`. (`df` reports `/mnt unavailable`: cosmetic, SD access itself works) |
| WiFi scan / AP | Verified: `scanap` found 4 APs with vendor lookup; AP `GhostNet` (192.168.4.1) starts at boot |
| WebUI | Not verified (AP starts; no client association test done) |
| BLE scan | Verified: `blescan -adv` listed 20 advertisers, `blescan -s` clean stop |
| Serial CLI | Verified: `version`, `status`, `sd status/list`, `scanap`, `blescan`, `rgbmode rainbow` all responded over USB CDC |
| NeoPixel (GPIO42) | Verified by eye 2026-12-12: not lit by default (default RGB mode off); after CLI `rgbmode rainbow` the LED cycles colors. A subsequent `rgbmode off` attempt coincided with a device reboot (core dump saved to flash); the following clean boot and a 60 s passive serial watch showed no crash. Whether the mode was persisted as off is unconfirmed — recheck LED state first thing next session |
| Battery ADC (GPIO9) | Not verified (USB-powered during the test run; no battery percentage checked) |
| Audio (ES8311) | Excluded in v0.1 (see `docs/known-issues.md`) |
| On-device OTA | Excluded in v0.1 |
