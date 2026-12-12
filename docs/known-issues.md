# Known issues

- **GhostNet AP password:** the boot AP is WPA2-protected; the default
  password is `GhostNet` (same as the SSID) unless changed with the
  `apcred` CLI command (upstream defaults in `settings_manager.c` /
  fallback in `ap_manager.c`). Verified on hardware 2026-12-12 evening:
  a phone joins with `GhostNet` and `http://192.168.4.1` loads the WebUI.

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
  the slide gesture works the first time (boot lockscreen), but after the
  screen turns off and back on the knob does not move at all, while
  ordinary taps on the same screen (e.g. "Favourites") still work.
  Repro refinement 2026-12-12: it appears after running a command/view and
  then letting the screen sleep. Likely cause in `display_manager.c`:
  move events are gated at the producer by
  `touch_move_events_enabled_for_current_view()`, which only looks at the
  underlying view, while the consumer (`processEvent`) correctly routes
  input to the lockscreen overlay. If the underlying view is not in the
  move-enabled list, no move events are ever produced for the overlay
  slider (taps, which are always produced, still work). No matching
  upstream issue found (GitHub search, repo `GhostESP-Revival/GhostESP`,
  2026-12-12); slide-to-unlock itself is new in v2.2.2. Local fix in the
  port patch: return `true` from the producer gate while
  `s_lockscreen_overlay_active`. Verified on hardware 2026-12-12 evening
  after flashing: open a view from the touch menu, let the screen sleep,
  wake by touch, slide slowly — the knob follows the finger and unlocks.
- **NeoPixel off by default:** at boot no LED light is seen because the
  default RGB mode is off (upstream default). Verified working on hardware
  2026-12-12: CLI `rgbmode rainbow` makes GPIO42 cycle colors, and the LED
  was visually confirmed still off at the start of the 2026-12-12 evening
  session. The follow-up CLI `rgbmode off` deterministically panics
  (`StoreProhibited`); backtrace decoded with addr2line on the ELF:
  `uxListRemove` <- `vTaskDelete` <- `handle_rgb_mode`
  (`main/core/commands/cmd_rgb.c:79`). Root cause: `rainbow_task` deletes
  itself without clearing `rgb_effect_task_handle` (unlike
  police/strobe/knightrider tasks in `rgb_manager.c`), so
  `handle_rgb_mode` later calls `vTaskDelete` on a stale handle. Note:
  `idf.py coredump-info` finds nothing because the firmware autosaves the
  dump to SD and erases the flash partition on the next boot
  (`main.c`, `COREDUMP_AUTOSAVE_ERASE_AFTER_SAVE`). Local fix in the port
  patch: clear `rgb_effect_task_handle` in `rainbow_task` before
  `vTaskDelete(NULL)`, like the other effect tasks. Verified on hardware
  2026-12-12 evening after flashing: `rgbmode rainbow` then `rgbmode off`
  in one serial session logs `RGB disabled`, the LED goes dark, no panic
  and no reboot.
- **Boot warnings (non-blocking):** `ledc: GPIO 45 is not usable, maybe
  conflict with others` and `i2c.master: this port has not been initialized`
  appear once during early LVGL/driver init; display, backlight and touch
  work afterwards.
- **`df` CLI command reports `/mnt unavailable`** even though the SD card is
  mounted and readable/writable (`sd status`, `sd list` work). Cosmetic
  upstream quirk, not a board problem.
