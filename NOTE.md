# NOTE — GhostESP per Freenove FNK0104B

## Stato attuale

Avanzamento al 2026-12-12: ESP-IDF v6.1 installato in `~/esp-idf`; GhostESP v2.2.2
clonato in `GhostESP-src/`; profilo scheda `sdkconfig.freenove_fnk0104b` creato;
**build locale completata**, patch rigenerabile verificata, **flash su hardware
eseguito (hash verificato) e primo giro di test fatto**: avvio/UI ritratto leggibile,
touch (tocchi) OK, SD 1-bit lettura/scrittura OK, scansione WiFi (4 AP) OK, BLE
advertiser scan (20 dispositivi) OK, CLI seriale OK, `rgbmode rainbow` accettato.
Problemi riscontrati nel primo giro di test (corretti in serata, vedi
sotto): "slide to unlock" rotto dopo lo spegnimento/riaccensione dello
schermo (i tocchi normali funzionano). NeoPixel **verificato a occhio**:
spento di default (mode RGB OFF upstream), dopo `rgbmode rainbow` da CLI i
colori ciclano; il successivo `rgbmode off` ha coinciso con un reboot con
core dump salvato in flash — boot pulito successivo OK e 60 s di watch seriale
passivo senza crash. Sessione serale 2026-12-12: LED controllato a occhio
all'avvio = **spento**; `rgbmode rainbow` poi `rgbmode off` nella stessa
sessione seriale riproducono in modo deterministico il panic
`StoreProhibited`; backtrace decodificato (`uxListRemove` <- `vTaskDelete`
<- `handle_rgb_mode`, `cmd_rgb.c:79`): `rainbow_task` non azzera
`rgb_effect_task_handle` prima di auto-eliminarsi, a differenza degli altri
task effetto — fix di 1 riga applicata in `rgb_manager.c`, patch rigenerata (6 file) e
riverificata su clone pulito; **flash eseguito (hash verificato) e fix
verificata su hardware**: `rainbow` → `off` = `RGB disabled`, LED spento,
nessun panic/reboot.
Per lo slide-to-unlock: knob fermo dopo wake (soprattutto dopo un comando
seguito da sleep schermo); ipotesi verificata nel codice = gate producer
dei move-event che guarda la view sottostante e non l'overlay lockscreen;
fix minima applicata in `display_manager.c`
(`touch_move_events_enabled_for_current_view` → `true` se overlay attivo);
**flash eseguito e verificata su hardware**: view dal menu touch → sleep →
wake → knob segue il dito e sblocca. Test residui dell'ambito v0.1 chiusi:
WebUI verificata con telefono associato all'AP `GhostNet` (password di
default `GhostNet`, pagina `http://192.168.4.1` caricata) e batteria ADC
GPIO9 verificata a occhio con LiPo collegata (percentuale visibile in UI;
la CLI `status` non stampa la batteria). Binari beta aggiornati in
`firmware/fnk0104b_s3_2.8/`. **Sessione chiusa il 2026-12-12** con commit
locale di chiusura (branch `main`, secondo commit dopo `bfe8dfd`);
nessun remoto/push ancora (solo su richiesta esplicita in una sessione
successiva). Resta il file sciolto `i` (cookie Netscape, preesistente
20:16 del 2026-12-12, escluso dal commit e da non toccare). Aggiornamento
2026-12-12 (sessione successiva, su ordine esplicito dell'utente): eseguiti
il Passo 1 (tag locale annotato `v0.1.0` su `39a502a`) e il Passo 2 (repo
personale pubblico `chinderdelis/ghostesp-freenove-fnk0104b` creato su
GitHub, con push di `main` e del tag `v0.1.0`; descrizione e topics
impostati, nessun segreto nei file tracciati). README riscritto secondo le
regole (inglese, sezione italiana breve in fondo, struttura titolo/descrizione,
cosa fa, requisiti, installazione passo-passo, uso, problemi noti, licenza,
crediti con citazione dell'upstream) e allineato allo stato verificato
(WebUI/slide/NeoPixel OK, batteria solo percentuale in UI); commit
`555073f` pubblicato sul repo personale. Release GitHub `v0.1.0` creata
dal tag esistente con i 5 binari + `SHA256SUMS` allegati come asset
singoli (verificati via API: nomi/dimensioni coincidenti con i file
locali): https://github.com/chinderdelis/ghostesp-freenove-fnk0104b/releases/tag/v0.1.0
— distinto dal tag: prima esistevano solo i binari nell'albero del repo,
nessun asset in sezione Release. Subito dopo, su richiesta dell'utente,
la numerazione è stata allineata a quella ufficiale upstream (ultima
release stabile GhostESP = `v2.2.2`, stessa base di `upstream.lock`):
nuovo tag annotato e nuova Release `v2.2.2+fnk0104b.1` sullo stesso
commit `39a502a` con gli stessi binari (verificati), poi vecchia
Release/tag `v0.1.0` eliminati (locale e remoto); URL attuale:
https://github.com/chinderdelis/ghostesp-freenove-fnk0104b/releases/tag/v2.2.2%2Bfnk0104b.1
Nel README restano solo i riferimenti storici in questo NOTE.md.
Aggiunto `.gitattributes` con `*.patch linguist-language=C` (la patch è
prevalentemente codice C; verificato con `git check-attr`). Dopo il push,
le statistiche linguaggi GitHub mostravano ancora solo `Shell` via API:
su richiesta dell'utente è stato creato un commit vuoto di trigger
(`5ebf93f`) per riaccodare l’analisi Linguist in background. Esito
verificato via API (`/languages`): `{"C": 101564, "Shell": 3718}` —
la patch conta come C (barra ~96% C). Riallineamento PR verificato
(2026-12-12): la branch `port/freenove-fnk0104b` del fork è già
allineata a `Development-deki` (`405d76f7b`, confronto API
`ahead_by=2, behind_by=0`: i 2 commit sono quelli della PR); nessun
rebase necessario. Passo 3 completato: fork ufficiale
`chinderdelis/GhostESP`, branch `port/freenove-fnk0104b` (2 commit:
`97390fb13` supporto scheda, `5c30c824b` fix generica `rainbow_task`),
patch riapplicata su `Development-deki` in un worktree temporaneo in
`/tmp/opencode/` poi rimosso (`GhostESP-src/` principale inalterato);
in rebase il fix slide-to-unlock è stato escluso perché già presente
upstream su `Development-deki` (verificato nel codice), restano solo i
ritocchi batteria in `display_manager.c`; build ESP-IDF v6.1 contro
`Development-deki` completata con successo in locale (non riflashatato
su hardware da questo branch). PR aperta ai maintainer:
https://github.com/GhostESP-Revival/GhostESP/pull/454 (stato OPEN alla
creazione; esito/revisioni in attesa dei maintainer). Allineamento
allo standard di contributo upstream (2026-12-12/17, su ordine
esplicito): aggiunto 3° commit `c8dab2597` sul branch del fork (riga
CHANGELOG sotto v2.2.3 con tag `@chinderdelis`, riga matrice
compatibilità + riga tabella vendor boards in
`docs/hugo docs/content/latest/getting-started/supported-hardware.md`,
nome leggibile nel splash per `freenove_fnk0104b`); build ESP-IDF
v6.1 su `Development-deki` OK (non riflashato su hardware dopo queste
modifiche a docs/splash); corpo PR riscritto seguendo
`.github/pull_request_template.md` con verifiche dichiarate; worktree
temporaneo rimosso, PR `MERGEABLE` con 3 commit.
**PR #454 accettata:** MERGED in `Development-deki` il 2026-12-19 05:16 UTC
(merge commit `03e9a524`). Unico commento di un maintainer
(`jaylikesbunda`): «thank you for your work!»; nessuna review né richiesta
di modifiche.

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
  - `patches/0001-freenove-fnk0104b.patch` (5 file in questa prima versione;
    poi portata a 6 file con la fix NeoPixel della sessione serale, vedi sotto)
    generata dal working tree e riverificata: si applica pulita su un clone
    fresco di v2.2.2 e riproduce il profilo identico (`git apply --check` +
    `diff` in `/tmp/ghost_patchtest`).
  - Repo personale: `upstream.lock`, `scripts/{bootstrap,apply-patches,build,flash}.sh`,
    `docs/{hardware,pinout,flashing,known-issues,tested-features}.md`, `README.md`,
    `NOTICE.md`, `LICENSE` (GPL-3.0 upstream); `git init` locale (in questa
    prima fase nessun commit; i due commit sono arrivati in serata, vedi sotto).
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
- Fatto e verificato (sessione serale 2026-12-12, fix + test residui):
  - Panic `rgbmode off` riprodotto in modo deterministico (stessa sessione
    seriale: rainbow → off), decodificato con `addr2line` sul backtrace
    (`vTaskDelete` da `handle_rgb_mode`, `cmd_rgb.c:79`); causa: handle
    stale perché `rainbow_task` non azzera `rgb_effect_task_handle`.
    Fix di 1 riga in `GhostESP-src/main/managers/rgb_manager.c`.
  - Slide-to-unlock: knob fermo dopo wake (repro: view dal menu touch →
    sleep → wake); nessuna issue upstream trovata su GitHub. Causa da
    codice: gate producer dei move-event in `display_manager.c` che ignora
    l'overlay lockscreen. Fix minima: il gate restituisce `true` se
    `s_lockscreen_overlay_active`.
  - Build completata (`scripts/build.sh`), patch rigenerata a 6 file e
    riverificata su clone pulito di v2.2.2 in `/tmp/ghost_patchtest2`
    (`PATCH_OK`). Flash del merged aggiornato con `scripts/flash.sh`
    (`--no-stub`, baud predefinito): `Hash of data verified`.
  - Retest su hardware: `rainbow` → `off` = `RGB disabled`, LED spento a
    occhio, nessun panic/reboot; slide dopo view+sleep+wake = knob segue
    il dito e sblocca. Binari in `firmware/fnk0104b_s3_2.8/` aggiornati
    alla nuova build (+ `SHA256SUMS` rigenerati, `FLASH.md` aggiornato).
  - WebUI verificata con telefono: AP `GhostNet` (password default
    `GhostNet`), `http://192.168.4.1` carica. Batteria ADC GPIO9 verificata
    a occhio con LiPo collegata (percentuale in UI; `status` CLI non
    stampa la batteria).
- Da completare: nulla dell'ambito v0.1 resta senza prova hardware;
  commit/remoto/fork ufficiale/PR solo su richiesta esplicita.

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

- Lettura numerica della batteria ADC: verificata solo a occhio in UI con
  LiPo collegata (percentuale presente); la CLI `status` non stampa la
  batteria, quindi nessun valore tensione/percentuale è stato catturato a
  log. WebUI invece verificata con telefono reale (vedi «Cosa è stato fatto»).
- Landscape 320x240: non provato (ritratto verificato leggibile, non serve in v0.1).
- Audio (ES8311+F8002E): nessuna opzione GhostESP per il codec ES8311 (presenti
  ES7210, TLV320, AW88298, MAX98357A); escluso dalla v0.1.
- SD 4-bit: GhostESP espone via configurazione solo SDMMC 1-bit
  (`USING_MMC_1_BIT`); le linee D1/D2/D3 sono fuori uso in v0.1.
- OTA: escluso dalla v0.1 (nessun `board_key`); si usa comunque tabella partizioni
  per flash 16 MB.
- GPS: assente a bordo; non configurato.

## Prossimi passi

1. Fatto (2026-12-12 sera): LED iniziale spento; panic `rgbmode off`
   riprodotto e decodificato (handle stale in `rainbow_task`), fix flashata
   e verificata (rainbow→off senza crash). Nota: `idf.py coredump-info`
   non trova la dump perché il firmware la autosalva su SD e cancella la
   partizione flash al boot successivo; la decodifica è stata fatta con
   `addr2line` sul backtrace stampato a seriale.
2. Fatto (2026-12-12 sera): slide-to-unlock indagato (nessuna issue
   upstream trovata; knob fermo dopo wake, soprattutto dopo view dal menu
   touch + sleep), fix del gate producer applicata, flashata e verificata.
3. Fatti (2026-12-12 sera): WebUI con telefono su `GhostNet`
   (password default `GhostNet`, `http://192.168.4.1` OK) e batteria ADC
   con LiPo (percentuale in UI). Resta solo eventuale landscape, non in v0.1.
4. Fatto (2026-12-12, sessione successiva, su ordine esplicito): release
   personale v0.1.0 completata — tag annotato `v0.1.0` su `39a502a`, repo
   personale pubblico `chinderdelis/ghostesp-freenove-fnk0104b` con push di
   commit e tag, README riscritto e pubblicato (`555073f`), Release GitHub
   v0.1.0 con i 5 binari + `SHA256SUMS` allegati come asset singoli; poi
   rinominata in `v2.2.2+fnk0104b.1` per allineare la numerazione alla
   release ufficiale upstream `v2.2.2` (stesso commit e binari, vecchia
   v0.1.0 eliminata dopo verifica della nuova).
5. Fatto (2026-12-12, stessa sessione): fork ufficiale
   `chinderdelis/GhostESP`, branch `port/freenove-fnk0104b` con rebase del
   diff su `Development-deki` (fix slide già presente upstream, esclusa;
   build locale ESP-IDF v6.1 OK, non riflashatato da questo branch) e PR
   #454 aperta ai maintainer:
   https://github.com/GhostESP-Revival/GhostESP/pull/454
6. Chiuso (2026-12-19): PR #454 unita, non c'è nulla a cui rispondere.
   La scheda non risulta ancora in una release (al 2026-12-21 l'ultima
   elencata è `v2.2.3-pre4`, del 2026-11-16).
7. Aggiornare questa sezione «Stato attuale» a ogni passo verificato.

## Regole di sicurezza specifiche

- Backup del firmware stock della scheda solo locale (es. `backups/*.bin`
  ignorato da git), prima del primo flash; mai committato.
- Flash solo con `esptool --no-stub` al baud predefinito: su USB CDC nativa
  dell'ESP32-S3 baud alti (921600) causano stalli (verificato in Maramau).
- Nessun push, nessuna creazione di repo/remoto GitHub e nessuna PR senza
  richiesta esplicita dell'utente in quella sessione.
- Nessun segreto in repo/README/commit; la cartella `ghost/` non deve contenere
  percorsi personali nei file tracciati.
