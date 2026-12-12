# Hardware

## Module

- **Freenove FNK0104B** (also labelled **FNK0104AB**): 2.8" IPS ESP32-S3 display
  module with capacitive touch.

## SoC and memory

| Item | Value |
| --- | --- |
| SoC | ESP32-S3R8 (dual-core Xtensa LX7, WiFi 2.4 GHz, BLE 5) |
| Flash | 16 MB QSPI |
| PSRAM | 8 MB OPI |
| USB | native USB-CDC/JTAG (ESP32-S3 USB peripheral) |

## On-board peripherals

| Peripheral | Details |
| --- | --- |
| Display | ILI9341V, 240x320 IPS, 4-wire SPI, backlight on GPIO45 (active high) |
| Touch | FT6336G, I2C address `0x38`, INT 17, RST 18 |
| Audio | ES8311 codec + FM8002E amplifier; I2S MCLK 4, BCLK 5, LRC 7, DOUT 8, DIN 6; amp enable GPIO1 (active low). Not used by the GhostESP v0.1 profile: GhostESP has no ES8311 support |
| Microphone | ES8311 ADC (shares the I2S bus) |
| Storage | microSD slot, SDMMC (CLK 38, CMD 40, D0 39, D1 41, D2 48, D3 47) |
| RGB LED | WS2812, GPIO42 |
| Battery | voltage divider x2 on GPIO9 (ADC) |
| Button | BOOT on GPIO0 |

## Power

- Powered over USB-C (5 V); onboard 3.3 V regulator.
- The expansion header exposes **3.3 V only**. Do not feed 5 V into the 3V3 rail.
- The battery percentage is an estimate from the ADC divider only; there is no
  fuel-gauge IC on this board and no charger-status GPIO.

## Notes for the GhostESP profile

- The touch controller and the ES8311 codec share the system I2C bus
  (SDA 16, SCL 15). In the GhostESP profile that bus is I2C manager 1 and is
  used only for the touch controller.
- Display reset is tied to the board reset (`LV_DISP_PIN_RST=-1`).
- The board design is the same family as the ES3C28P; the Freenove variant
  differs in RGB LED (GPIO42), battery ADC (GPIO9) and SD wiring (see
  `docs/pinout.md`), all corrected in the profile.
