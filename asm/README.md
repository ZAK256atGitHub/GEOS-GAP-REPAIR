# Assembler source (generated)

> The program and its documentation were created with the help of AI (Claude Opus 5.6 by Anthropic). / Programm und Dokumente sind mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic).

**English:** These files are the complete program as readable 6502 source for [64tass](https://tass64.sourceforge.net/). They are generated, please do not edit them: the source is the Python code in [`src/`](../src/), because the cycle-exact loops are calculated there. The comments are in German, as in `src/`.

**Deutsch:** Diese Dateien enthalten das ganze Programm als lesbaren 6502-Quelltext für 64tass. Sie werden erzeugt und nicht von Hand geändert: Quelle ist der Python-Code in [`src/`](../src/), weil dort die taktgenauen Schleifen berechnet werden.

```bash
python3 src/build.py --asm                                     # generate / erzeugen
64tass -C -o geos-gap-repair.prg asm/geos-gap-repair.asm       # assemble / übersetzen
python3 tests/asm_test.py                                      # compare with the PRG / mit dem PRG vergleichen
```

The result is byte for byte the same PRG as from `src/build.py`. / Das Ergebnis ist Byte für Byte dasselbe PRG wie aus `src/build.py`.

| File / Datei | Runs in / Läuft in | Content / Inhalt |
|---|---|---|
| `geos-gap-repair.asm` | C64 | main program, includes the others / Hauptprogramm, bindet die anderen ein |
| `abgleich.asm` | C64 | finds the best timing between this C64 and this drive / Abgleich |
| `floppy-schreiben-zone1.asm` … `zone4.asm` | 1541 | writes a track, one file per speed zone / schreibt eine Spur |
| `floppy-abgleich-zone1.asm` … `zone4.asm`, `floppy-abgleich-kopf.asm` | 1541 | drive side of `abgleich.asm`; `kopf` is the part shared by all zones / Laufwerksteil, `kopf` ist in allen Zonen gleich |
| `floppy-takt.asm` | 1541 | measures the drive clock / Taktmessung |
| `floppy-schnelllader.asm` | 1541 | fast loader / Schnelllader |
| `floppy-pruefung.asm` | 1541 | rebuild of the GEOS gap check, for reading only / Nachbau der GEOS-Prüfung, nur zum Lesen |

- After each instruction: address, cycles, comment. `2/3` means 3 cycles if the branch is taken. / Hinter jedem Befehl: Adresse, Takte, Kommentar. `2/3` heißt 3 Takte, wenn gesprungen wird.
- **The C64 routine that sends the data while writing is not in these files.** The program builds it in memory for the zone in use (label `gen`, from the tables `zi0`, `zs0_…`). See [TECHNIK.md](../docs/TECHNIK.md#7-schreiben-teil-im-c64). / Den Sender für das Schreiben erzeugt das Programm erst im Speicher (Marke `gen`).
