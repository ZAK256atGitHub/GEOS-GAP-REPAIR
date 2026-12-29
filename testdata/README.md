# Testdaten

> Programm und Dokumente sind mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic).

## Was im Repo liegt

Nichts außer dieser Beschreibung. Die meisten Tests erzeugen ihre Disketten selbst: `make_d64()` in [vice_test.py](../tests/vice_test.py) füllt alle 683 Sektoren mit Zufallsdaten. Der Startwert (`--seed`) steht in der Ausgabe, damit lässt sich jeder Lauf genau wiederholen.

## Was nur lokal liegt: `testdata/lokal/`

Für die Tests mit echtem Kopierschutz braucht es Originale. GEOS und geoPublish sind urheberrechtlich geschützt. Die Dateien gehören deshalb nicht ins Repo, Git ignoriert den Ordner. Hier steht nur, womit getestet wurde.

| Datei | Was sie ist | Benutzt von |
|---|---|---|
| `geopublish_d1.g64` | geoPublish 1.0, erste Diskette, GEOS-Lücken auf allen Spuren. Prüfcode in Sektor 14/18 | `original_test.py publish` |
| `geopublish_d1_unrepariert.g64` | dieselben 683 Sektoren, Lücken nur aus `$55`. Fällt beim Kopierschutz durch | Ausprobieren von Hand (F5, Spur 14) |
| `geopublish_d1_repariert.g64` | die unreparierte Kopie nach der Reparatur von Spur 14 (Prototyp V0.02) | Vergleich |
| `GEOS64 V2.0 GE.7z` | Images der deutschen GEOS-2.0-Disketten | Ausgangsmaterial |
| `geos64_v2.0_system_installiert.g64` | Systemdiskette daraus, in VICE installiert. Bootet | `original_test.py boot` |
| `geos64_v2.0_system_unrepariert.g64` | dieselben Sektoren, Lücken nur aus `$55`. Bootet nicht | Ausprobieren von Hand (F1) |

```
74ef0857455c6396889eda082c8e1a52ebb2bebb01845f82552fc6f4bb6c962d  geopublish_d1.g64
4e4481ca7f9aa367f8e4220ac24833e9c5d572ec21e78cd05179956dda21b2eb  geopublish_d1_repariert.g64
2d725355f1d6b67ade55be66ca5fd760ad3bf2738f6dd505386c2b14e32c7498  geopublish_d1_unrepariert.g64
37c8f4e2fd5e147577cbe4b0961171abf38a25084d1a7c457f8a068a56abd8d7  GEOS64 V2.0 GE.7z
f04c5c756c9a80faea63644e7ab97f091b69ea008890a7bc71a5d77818a72987  geos64_v2.0_system_installiert.g64
f0d4f89ebba8d05f91f0099b77afc7b261df353af7ca53cc72fd10a9b2585369  geos64_v2.0_system_unrepariert.g64
```

Mit eigenen Images geht es auch: `original_test.py publish PFAD.g64` oder `boot PFAD.g64`. Es muss ein G64 sein, denn D64 speichert keine Lücken. Die Dateien werden nur gelesen, gearbeitet wird auf Kopien. Fehlt die Datei, meldet der Test `UEBERSPRUNGEN` und endet mit Code 77.

**Nicht mit den Vorlagen selbst in VICE arbeiten:** GEOS schreibt beim Benutzen auf die Diskette.

## ROMs

Auch ROMs gehören nicht ins Repo. Die einfachen Tests brauchen nur einen C64 mit 1541, wie VICE ihn mit seinen ROMs startet. Für `matrix_test.py` sind weitere nötig:

| Wo | Datei | SHA256 (Anfang) |
|---|---|---|
| `~/.local/share/vice/C64` | `kernal-901227-03.bin` | `83c60d47047d7bea` |
| `~/.local/share/vice/DRIVES` | `dos1541-325302-01+901229-05.bin` | `d1d45afb46fd4e2b` |
| | `dos1541ii-251968-03.bin` | `326c289c38753323` |
| | `dos1571-310654-05.bin` | `1fd73459b54a72a7` |
| | `dos1571cr-318047-01.bin` | `5ecaa4906147c5f5` |
| Ordner für `--jiffy` | `c64.bin` (JiffyDOS 6.01) | `29f21fb4060c7a21` |
| | `1541.bin`, `1541ii.bin` (gleicher Inhalt, 16 KB) | `2de4d06b4aa2a1b1` |
| | `1571.bin` (6.01) | `4f8bf0a28d05be36` |
| | `1571-505.bin` (5.05) | `241d685d0d4fb6c6` |
| | `1571-600.bin` (6.0) | `4c0277542ec3d4cc` |
| | `1571cr.bin` (für die Floppy im C128DCR) | `d527dd84aa4a9a35` |

- **Halbe 1541-ROMs:** Von JiffyDOS für die 1541 gibt es oft nur die obere Hälfte (8 KB). Davor gehört die Original-Hälfte `$C000–$DFFF`.
- **`--c128 ORDNER`:** ein VICE-Datenordner mit `vice/C64`, `vice/C128` und `vice/DRIVES`. Das C128-KERNAL muss echt sein (es enthält das BIOS für den Z80), das von JiffyDOS geht auch. Für das C128-BASIC genügen Platzhalter, weil nur der C64-Modus benutzt wird.
- **Damit `x128` startet**, müssen in `vice/C128` auch `kernalfi`, `kernalfr`, `kernalit` und `kernalno` (ohne Endung) sowie alle Zeichensätze `chargen-*.bin` (8 KB, zweimal `chargen-901225-01.bin` genügt) vorhanden sein.
- VICE 3.9 ignoriert `-kernal64`. `matrix_test.py` legt die Datei deshalb in einen eigenen Datenordner und prüft in jedem Feld, ob wirklich die gewünschten ROMs laufen.
