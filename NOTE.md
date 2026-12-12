# NOTE — GhostESP per Freenove FNK0104B

## Stato attuale

Avanzamento al 2026-12-12: ESP-IDF v6.1 installato in `~/esp-idf`; GhostESP v2.2.2
clonato in `GhostESP-src/`; profilo scheda `sdkconfig.freenove_fnk0104b` creato;
**build locale completata**, patch rigenerabile verificata, **flash su hardware
eseguito (hash verificato) e primo giro di test fatto**: avvio/UI ritratto leggibile,
touch (tocchi) OK, SD 1-bit lettura/scrittura OK, scansione WiFi (4 AP) OK, BLE
advertiser scan (20 dispositivi) OK, CLI seriale OK, `rgbmode rainbow` accettato.
Problemi noti: "slide to unlock" rotto dopo lo spegnimento/riaccensione dello
schermo (i tocchi normali funzionano). NeoPixel **verificato a occhio**:
spento di default (mode RGB OFF upstream), dopo `rgbmode rainbow` da CLI i
colori ciclano; il successivo `rgbmode off` ha coinciso con un reboot con
core dump salvato in flash — boot pulito successivo OK e 60 s di watch seriale
passivo senza crash; da confermare se il mode è rimasto rainbow o off
(primo controllo visivo della prossima sessione). Binari beta in
`firmware/fnk0104b_s3_2.8/`. Repo personale in `ghost/` (branch `main`);
primo commit locale in preparazione alla chiusura sessione del 2026-12-12,
nessun remoto/push ancora (solo su richiesta esplicita). Resta il file sciolto
`i` (cookie Netscape, preesistente 20:16 del 2026-12-12, escluso dal commit).

## Obiettivo

Portare GhostESP (firmware open source di ricerca wireless per ESP32, repository
`GhostESP-Revival/GhostESP`), sulla scheda **Freenove FNK0104B** (ESP32-S3R8, 16 MB
flash, 8 MB PSRAM OPI = Octal PSRAM Interface, display ILI9341 240x320 SPI, touch
FT6336 I2C, microSD su bus SDMMC). Prima tappa: repo personale con porting basato
sull'ultima release stabile upstream. Seconda tappa (dopo verifica su hardware):
repo ufficiale come fork di GhostESP e proposta di integrazione ai maintainer
tramite pull request (PR = proposta di modifica su GitHub), con l'obiettivo finale
di una build ufficiale nelle release GhostESP.

## Ramo e cartella di lavoro

- Repo personale (questo): `/home/anto/progetti/freemoove/ghost`. Sorgente upstream
  clonato in `GhostESP-src/` (cartella ignorata da git, rigenerata da
  `scripts/bootstrap.sh`), patch in `patches/`, binari in `firmware/`.
- Riferimenti locali precedenti (stessa scheda, già verificati su hardware):
  `/home/anto/progetti/freemoove/dickinson/bruce-freenove-fnk0104b` (Bruce) e
  `/home/anto/progetti/freemoove/maramau` + fork
  `/home/anto/progetti/freemoove/ESP32Marauder` (Marauder).
- Upstream di riferimento: `GhostESP-Revival/GhostESP`, release stabile **v2.2.2**
  (2026-10-15, commit `98d92efb8202cb4139e995600e4357ae50bbaab6`), build ufficiale
  con ESP-IDF v6.1 (`ESP_IDF_VERSION = "6.1"` in `build.py` del tag).

## Decisioni registrate

1. **Doppio repo, si parte dal personale**: prima repo personale con il porting
   della release stabile v2.2.2; successivamente (a test hardware superati) si
   crea il repo ufficiale come fork di `GhostESP-Revival/GhostESP`, branch
   `port/freenove-fnk0104b`, e si propone l'integrazione ai maintainer con PR.
   Il repo personale resta il canale release/documentazione.
2. **ESP-IDF installato in `~/esp-idf`** (versione v6.1, come CI upstream).
3. **Ambito v0.1 minimo verificabile**: display+touch, SD in 1-bit, WiFi/BLE core,
   CLI seriale, WebUI, NeoPixel, batteria ADC. Esclusi: audio ES8311 (GhostESP non
   lo supporta), GPS, OTA, SD 4-bit.
4. **Scheda disponibile ora** per flash e test reali.

## Pinout scheda (da verifiche Bruce/Marauder su hardware)

| Funzione | Pin |
| --- | --- |
| Display ILI9341 SPI | SCLK 12, MOSI 11, MISO 13, CS 10, DC 46, BL 45, RST = reset scheda (-1) |
| Touch FT6336G I2C @0x38 | SDA 16, SCL 15, INT 17, RST 18 (bus condiviso col codec ES8311) |
| SDMMC | CLK 38, CMD 40, D0 39, D1 41, D2 48, D3 47 |
| Audio I2S (escluso v0.1) | MCLK 4, BCLK 5, LRC 7, DOUT 8, DIN 6, amp-enable 1 |
| NeoPixel | GPIO42 |
| Batteria ADC | GPIO9 (divisore ×2) |
| BOOT/Select | GPIO0 |
| GPIO liberi (header) | 2, 3, 14, 21, 43, 44 |

## Cosa è stato fatto

- Fatto e verificato (analisi preliminare 2026-12-12): lettura dei repo upstream
  GhostESP e Freenove, dei repo personali Bruce/Marauder e dei loro `NOTE.md`/
  documenti locali; confronto del profilo scheda più vicino upstream
  (`configs/sdkconfig.crowpanel_advance28`) col profilo generico ESP32-S3; verifica
  che sul tag v2.2.2 esistono `configs/sdkconfig.crowpanel_advance28`,
  `configs/sdkconfig.default.esp32s3`, `partitions_ota_16mb.csv` e che `build.py`
  del tag richiede ESP-IDF 6.1.
- Fatto e verificato (sessione 2026-12-12, build):
  - ESP-IDF v6.1 installato in `~/esp-idf` (`install.sh esp32s3` + tool `cmake`/`ninja`
    via `idf_tools.py`, assenti di sistema).
  - Clone GhostESP @ v2.2.2 (`98d92efb`) in `GhostESP-src/` con sottomodulo
    `doomgeneric`; profilo `configs/sdkconfig.freenove_fnk0104b` derivato da
    `crowpanel_advance28` con correzioni display/touch/SD/batteria/LED (vedi sotto e
    `docs/pinout.md`); scheda registrata in `build.py` e
    `.github/workflows/compile_all.yml`.
  - Patch codice minima per la batteria: bool Kconfig `FREENOVE_FNK0104B_LCD` in
    `main/Kconfig.projbuild` e rami ADC1 GPIO9 + scala ×2 in
    `main/managers/display_manager.c` (senza, `HAS_BATTERY_ADC` non compila per
    schede non cablate nel codice: `_batAdcCh` è definito solo per
    Cardputer/T-Deck/TDisplay-S3).
  - Build completata con successo (target esp32s3): artefatti in `dist/`
    (bootloader, partitions, app 3,2 MB, merged `Ghost_ESP_IDF_FULL.bin`; layout OTA
    16 MB: app a `0x20000`, `ota_data` a `0x10000`) + `SHA256SUMS`.
  - `patches/0001-freenove-fnk0104b.patch` (5 file) generata dal working tree e
    riverificata: si applica pulita su un clone fresco di v2.2.2 e riproduce il
    profilo identico (`git apply --check` + `diff` in `/tmp/ghost_patchtest`).
  - Repo personale: `upstream.lock`, `scripts/{bootstrap,apply-patches,build,flash}.sh`,
    `docs/{hardware,pinout,flashing,known-issues,tested-features}.md`, `README.md`,
    `NOTICE.md`, `LICENSE` (GPL-3.0 upstream); `git init` locale, nessun commit.
- Fatto e verificato (sessione 2026-12-12, hardware):
  - Backup stock locale `backups/fnk0104b_stock_first4MB.bin` (4 MB, SHA-256
    `fd161178...`, ignorato da git) letto prima del flash; chip identificato via
    esptool: ESP32-S3 rev v0.2, PSRAM 8 MB AP_3v3, flash 16 MB.
  - Flash merged a `0x0` con `--no-stub` (baud predefinito): `Hash of data verified`.
  - Log seriale USB CDC: banner `Build Name: freenove_fnk0104b`, Git `98d92ef`,
    app `v2.2.2-dirty`; AP `GhostNet` avviato (192.168.4.1). Warning non bloccanti:
    `ledc: GPIO 45 is not usable, maybe conflict` e `i2c.master: this port has not
    been initialized` una tantum in init precoce.
  - CLI: `version`/`status` OK; `sd status` physical 30255 MB, file di scansione
    scritto e riletto in `/mnt/ghostesp/scans/ap_scan_0.txt`; `scanap` 4 AP con
    vendor; `blescan -adv` 20 advertiser e stop pulito; `rgbmode rainbow` accettato
    (LED mai visto acceso con i default). `df` risponde `/mnt unavailable` (cosmetico).
  - A occhio (utente, 2026-12-12): UI leggibile in ritratto, touch preciso;
    "slide to unlock" OK la prima volta, **KO dopo spegnimento/riaccensione schermo**
    con i tocchi normali funzionanti.
  - NeoPixel verificato a occhio (utente, 2026-12-12): dopo
    `rgbmode rainbow` da CLI il LED cicla i colori. Il successivo
    `rgbmode off` ha coinciso con reboot + core dump in flash; boot pulito
    successivo OK, watch passivo 60 s senza crash (causa non determinata).
  - Binari beta copiati in `firmware/fnk0104b_s3_2.8/` (+ `SHA256SUMS`, `FLASH.md`).
- Da completare: test WebUI con
  client associato all'AP, batteria con batteria collegata, indagine slide-to-unlock;
  poi commit/remoto/fork ufficiale/PR solo su richiesta esplicita.

## Cosa è stato verificato (e come)

- Pinout e funzionamento display/touch/SD/WiFi/BLE/audio su questa scheda:
  verificati in precedenza nei porting Bruce (`docs/tested-features.md` locale) e
  Marauder/Maramau (`README.md` upstream del repo personale Maramau).
- Hardware con GhostESP (2026-12-12): avvio/UI in ritratto leggibile e touch a
  tocchi preciso (conferma visiva utente); SDMMC 1-bit mount+scrittura+rilettura
  (`sd status/list`, file in `/mnt/ghostesp/scans/`); `scanap` 4 AP; `blescan -adv`
  20 advertiser; CLI `version/status/rgbmode` su USB CDC. Dettagli in
  `docs/tested-features.md`.
- Build GhostESP per FNK0104B: verificata il 2026-12-12 via `idf.py build`
  (ESP-IDF v6.1) nel clone `GhostESP-src/`; configurazione risolta controllata in
  `build/config/sdkconfig.h` (ILI9341, 240x320, pin display 11/12/10/46/45, touch
  I2C1 SDA16/SCL15, SDMMC 1-bit 38/40/39, NeoPixel 42, batteria ADC 9, PSRAM 80 MHz,
  flash 16 MB, partizioni `partitions_ota_16mb.csv`).
- Patch riproducibile: verificata su clone pulito in `/tmp/ghost_patchtest`
  (`git apply` pulito, `sdkconfig.freenove_fnk0104b` byte-identico).
- Sintassi script: `bash -n` pulito su `scripts/*.sh`.

## Cosa NON è verificato

- WebUI con client reale associato all'AP `GhostNet` (AP avviato da log, nessuna
  associazione provata), lettura batteria ADC GPIO9 (test a USB, senza batteria).
- Stato persistito del mode RGB dopo il reboot durante `rgbmode off`: non
  confermato (LED da ricontrollare a inizio sessione successiva).
- "Slide to unlock" dopo spegnimento/riaccensione schermo: **non funziona**
  (tocchi normali OK) — causa non indagata; verificare se è un bug upstream
  presente anche su altre schede prima di patchare in locale.
- Landscape 320x240: non provato (ritratto verificato leggibile, non serve in v0.1).
- Audio (ES8311+F8002E): nessuna opzione GhostESP per il codec ES8311 (presenti
  ES7210, TLV320, AW88298, MAX98357A); escluso dalla v0.1.
- SD 4-bit: GhostESP espone via configurazione solo SDMMC 1-bit
  (`USING_MMC_1_BIT`); le linee D1/D2/D3 sono fuori uso in v0.1.
- OTA: escluso dalla v0.1 (nessun `board_key`); si usa comunque tabella partizioni
  per flash 16 MB.
- GPS: assente a bordo; non configurato.

## Prossimi passi

1. Controllo LED a inizio sessione: se ancora rainbow, lasciarlo o spegnerlo con
   `rgbmode off` osservando il seriale; se il reboot con core dump si ripete,
   decodificarlo con `idf.py coredump-info` prima di qualsiasi altra modifica RGB.
2. Indagare "slide to unlock" dopo wake: confrontare con altre schede/display
   portrait upstream; se è specifico FNK0104B (FT6336 drag/state), patch minima
   nel driver touch o nella gestione wake, con retest.
3. Test residui: WebUI da client associato a `GhostNet`, batteria ADC con LiPo
   collegata (percentuale via UI/status), eventuale landscape solo se utile.
4. Release personale v0.1.0: tag/commit solo su richiesta esplicita (binari beta
   già in `firmware/fnk0104b_s3_2.8/`).
5. Solo su richiesta esplicita: remoto GitHub del repo personale, poi fork ufficiale
   di GhostESP, rebase del diff su `Development-deki`, issue + PR ai maintainer.
6. Aggiornare questa sezione «Stato attuale» a ogni passo verificato.

## Regole di sicurezza specifiche

- Backup del firmware stock della scheda solo locale (es. `backups/*.bin`
  ignorato da git), prima del primo flash; mai committato.
- Flash solo con `esptool --no-stub` al baud predefinito: su USB CDC nativa
  dell'ESP32-S3 baud alti (921600) causano stalli (verificato in Maramau).
- Nessun push, nessuna creazione di repo/remoto GitHub e nessuna PR senza
  richiesta esplicita dell'utente in quella sessione.
- Nessun segreto in repo/README/commit; la cartella `ghost/` non deve contenere
  percorsi personali nei file tracciati.
