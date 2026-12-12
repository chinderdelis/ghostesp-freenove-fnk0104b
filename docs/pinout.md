# Pinout

## On-board (already configured)

| Function | Pins |
| --- | --- |
| Display (ILI9341, SPI) | SCLK 12, MOSI 11, MISO 13, CS 10, DC 46, RST board-reset (-1), BL 45 |
| Touch (FT6336, I2C @0x38) | SDA 16, SCL 15, INT 17, RST 18 |
| SD card (SDMMC) | CLK 38, CMD 40, D0 39, D1 41, D2 48, D3 47 |
| Audio (I2S, not used in v0.1) | MCLK 4, BCLK 5, LRC 7, DOUT 8, DIN 6 |
| Audio amplifier enable | GPIO1 (active low) |
| RGB LED (WS2812) | 42 |
| Button (Select) | 0 (BOOT) |
| Battery ADC | 9 (x2 divider) |

## Free GPIOs (broken-out headers)

| Header | Free GPIOs | Notes |
| --- | --- | --- |
| Expanded IO | 2, 3, 14, 21 | + 3V3 + GND |
| UART | 43 (TX0), 44 (RX0) | free if the serial console is unused |
| IIC | 16 (SDA), 15 (SCL) | shared touch/audio bus — for I2C add-ons |

Power modules from the header **3V3** pin — external radio modules are 3.3 V,
not 5 V-tolerant.

## Notes

- GPIO40 is the SD card CMD line, **not** the RGB LED. The RGB LED is on GPIO42.
- The touch I2C bus is wired **SDA=16, SCL=15** on this board (reversed with
  respect to most ESP32-S3 boards): the GhostESP profile sets I2C manager 1
  accordingly.
- The GhostESP v0.1 profile uses the SD card in **1-bit SDMMC mode**
  (CLK 38, CMD 40, D0 39): GhostESP only exposes 1-bit SDMMC via Kconfig.
  The D1/D2/D3 lines (41/48/47) are unused until/unless 4-bit support is added.
- Backlight is active-high on GPIO45 and is driven with LEDC PWM.
