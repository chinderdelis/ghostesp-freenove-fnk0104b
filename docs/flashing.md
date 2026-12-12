# Flashing

## Bring the board into download mode

If the serial port is not detected, put the board in download mode:
hold **BOOT**, tap **RESET**, release **BOOT**.

## Flash the merged image

Flash the merged binary at offset `0x0`:

```sh
python3 -m esptool --chip esp32s3 -p /dev/ttyACM0 --no-stub write_flash 0x0 Ghost_ESP_IDF_FULL.bin
```

Replace `/dev/ttyACM0` with your serial port.

> **Do not raise the baud rate.** Flash with `--no-stub` at the default baud
> rate: on this board's native USB CDC port, flashing at 921600 baud reliably
> stalls (verified with the Marauder port on the FNK0104B).

## Split images

Alternatively flash the three images at their offsets:

| File | Offset |
| --- | --- |
| `bootloader.bin` | `0x0` |
| `partitions.bin` | `0x8000` |
| `firmware.bin` (app) | see the partition table (`scripts/partition_table.py offset` upstream; OTA layout puts the first app slot at `0x20000`) |

Do not flash the app image alone at `0x0`.

## Before the first flash

Back up the stock firmware locally (never commit it):

```sh
mkdir -p backups
python3 -m esptool --chip esp32s3 -p /dev/ttyACM0 --no-stub read_flash 0x0 0x400000 backups/fnk0104b_stock_first4MB.bin
```
