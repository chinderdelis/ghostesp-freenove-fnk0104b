# Known issues

- **Audio (ES8311 codec + FM8002E amplifier, microphone):** not supported by
  GhostESP and disabled in the v0.1 profile. The codec shares the touch I2C
  bus; the bus is used for touch only.
- **SD card in 1-bit mode:** the v0.1 profile uses SDMMC 1-bit
  (CLK 38, CMD 40, D0 39) because GhostESP only exposes 1-bit SDMMC via
  Kconfig. The card is wired for 4-bit; 4-bit support would need a code change.
- **On-device OTA:** not enabled in v0.1 (no `board_key` in the CI matrix).
  The partition table is the 16 MB OTA layout, so enabling OTA later does not
  require repartitioning.
- **GPS:** no GPS module on board; not configured in v0.1.
- **External modules (CC1101, nRF24, PN532, IR):** no defaults are set in the
  v0.1 profile. Check `docs/pinout.md` before wiring; default pin suggestions
  from other GhostESP boards collide with display/SD pins on this board.
- **USB CDC flashing:** use `esptool --no-stub` at the default baud rate
  (921600 baud stalls on the native USB port). See `docs/flashing.md`.
- **Display orientation/touch mapping:** portrait-native (240x320) in v0.1,
  verified readable with correct touch mapping on hardware (2026-12-12).
  Landscape orientation remains a documented alternative for later.
- **"Slide to unlock" after screen sleep:** verified on hardware 2026-12-12 —
  the slide gesture works the first time, but after the screen turns off and
  back on it no longer unlocks, while ordinary taps on the same screen (e.g.
  "Favourites") still work. Looks like a drag-gesture state issue after
  wake; taps are unaffected. Not yet investigated in the patch (candidate
  upstream bug to confirm on another board before patching locally).
- **NeoPixel off by default:** at boot no LED light is seen because the
  default RGB mode is off (upstream default). Verified working on hardware
  2026-12-12: CLI `rgbmode rainbow` makes GPIO42 cycle colors. Note: the
  follow-up CLI `rgbmode off` coincided with a reboot with a core dump saved
  to flash; clean boot afterwards was fine and a 60 s passive watch showed
  no crash. Cause unconfirmed (transient? mode-switch race?) — only a
  known issue if it recurs; decode with `idf.py coredump-info` if needed.
  Check the LED state at the start of the next session.
- **Boot warnings (non-blocking):** `ledc: GPIO 45 is not usable, maybe
  conflict with others` and `i2c.master: this port has not been initialized`
  appear once during early LVGL/driver init; display, backlight and touch
  work afterwards.
- **`df` CLI command reports `/mnt unavailable`** even though the SD card is
  mounted and readable/writable (`sd status`, `sd list` work). Cosmetic
  upstream quirk, not a board problem.
