# GEOS GAP REPAIR

**Repariert Kopien von GEOS-Disketten auf einem echten C64, mit normaler 1541 und normalem seriellem Kabel.** Version 0.96. [English version](README.md)

> **Mit KI erstellt:** Programm und Dokumente sind mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic).

![Das Programm bei der Reparatur von Spur 21](docs/bilder/lauf.png)

GEOS prüft die Lücken zwischen den Sektoren einer Diskettenspur. Normale Kopierprogramme übertragen nur die Sektordaten. Die Lücken der Kopie sind deshalb falsch, und GEOS startet nicht. GEOS GAP REPAIR liest die Sektoren einer Spur und schreibt die ganze Spur mit den richtigen Lücken neu, und zwar in einem Durchgang: Der Schreibkopf geht einmal an und einmal aus. Das Laufwerk hat zu wenig Speicher für eine ganze Spur, deshalb schickt der C64 die Daten, während sich die Diskette dreht.

- Repariert jede der 35 Spuren: Spur 21 (Systemdiskette von GEOS 2.0), alle Spuren oder eine eigene Auswahl
- Normales 1541-Format, kein Umbau, kein Parallelkabel
- Prüft vor dem Schreiben das Laufwerk und stellt die Übertragung darauf ein
- Prüft danach jede Spur: die Lücken nach der GEOS-Regel, die Daten Byte für Byte

## Bevor du anfängst

> **Nimm nie das Original. Das Programm überschreibt die gewählten Spuren der eingelegten Diskette.** Arbeite mit einer Kopie, die du neu machen kannst.

**Teststand:** V0.96 ist nur im Emulator VICE getestet. Auf echter Hardware bestätigt ist der Prototyp V0.04 (C64 mit 1541, alle vier Zonen). Auf zwei Geräten liefen frühere Versionen nicht, die Ursache ist offen: ein C128DCR mit JiffyDOS und eine 1541 mit MeGALoDOS. Berichte von echter Hardware sind sehr willkommen, dafür gibt es die Issue-Vorlage „Hardware-Testbericht“.

| Du brauchst | |
|---|---|
| Rechner | PAL-C64 oder PAL-C128 im C64-Modus. NTSC geht nicht, das Programm bricht vor dem Schreiben ab |
| Laufwerk | 1541, 1541-II oder 1571 als Gerät 8, keine weiteren Geräte am seriellen Bus |
| Diskette | eine Kopie, nicht schreibgeschützt |

## Schnellstart

1. Programm besorgen: selbst bauen (siehe unten) oder unter [Releases](https://github.com/ZAK256atGitHub/GEOS-GAP-REPAIR/releases) herunterladen, sobald es dort eines gibt.
2. `LOAD"GEOS GAP REPAIR",8` und `RUN`
3. **F1** (Spur 21), **F3** (alle Spuren, etwa 15 Minuten) oder **F5** (Spuren wählen) drücken. Das Programm prüft das Laufwerk.
4. **Programmdiskette herausnehmen, Kopie einlegen**, dann **RETURN**. Beim Abgleich und beim Schreiben wird der Bildschirm kurz dunkel, das ist Absicht.
5. `Fertig` und `1 Spur repariert` heißt: Die Spur ist geschrieben und geprüft.

Alle Meldungen und was dann hilft, stehen im [Handbuch](docs/HANDBUCH.md#7-fehlermeldungen-und-was-hilft). **Das Wichtigste: Nach einem Schreibfehler den C64 anlassen und RETURN drücken**, die Daten sind noch im Speicher.

Eine Kopie der reparierten Diskette muss wieder repariert werden. D64-Images können Lücken gar nicht speichern.

## Bauen

Python ab 3.11 genügt, weitere Pakete sind nicht nötig:

```bash
python3 src/build.py          # dist/geos-gap-repair.prg
python3 src/build.py --d64    # dazu ein Disketten-Image, braucht c1541 aus VICE
python3 src/build.py --asm    # dazu der Assembler-Quelltext in asm/
```

**Du suchst den Assembler-Quelltext?** Der 6502-Code steht in Python ([src/](src/)), weil die taktgenauen Schleifen berechnet werden. Dasselbe Programm als lesbarer Quelltext für 64tass liegt in [asm/](asm/) und ergibt genau dasselbe PRG.

Die Tests laufen in VICE 3.9 unter Linux, zum Beispiel `python3 tests/vice_test.py -n 3 --track 21`. Alle Tests stehen in [TECHNIK.md](docs/TECHNIK.md#18-tests).

## Dokumente

| | |
|---|---|
| [HANDBUCH.md](docs/HANDBUCH.md) | Bedienung, dazu die Technik einfach erklärt |
| [TECHNIK.md](docs/TECHNIK.md) | alle technischen Einzelheiten |
| [ENTWICKLUNG.md](docs/ENTWICKLUNG.md) | wie das Programm entstanden ist: Probleme, Lösungen, Sackgassen |
| [TESTERGEBNISSE.md](docs/TESTERGEBNISSE.md) | Testergebnisse aller Versionen |
| [OFFENE_PUNKTE.md](docs/OFFENE_PUNKTE.md) | was bis V1.0 noch fehlt |
| [VEROEFFENTLICHEN.md](docs/VEROEFFENTLICHEN.md) | wie ein Stand auf GitHub kommt |
| [animation.html](docs/animation.html) | interaktive Animation, herunterladen und im Browser öffnen |

## Lizenz

[MIT](LICENSE) für den eigenen Code und die eigenen Texte. GEOS, geoPublish, JiffyDOS und alle ROMs gehören ihren Rechteinhabern und sind nicht enthalten. Zu ihnen besteht keine Verbindung. Das Programm ist für Kopien eigener Disketten gedacht.

Programm und Dokumente sind mit KI-Hilfe entstanden: Claude Opus 5.6 von Anthropic.
