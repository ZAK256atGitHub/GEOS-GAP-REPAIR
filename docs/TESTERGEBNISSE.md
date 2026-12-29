# Testergebnisse

> Programm und Dokumente sind mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic).

Alle Messreihen, von der ersten Fassung bis V0.96. Wo nichts anderes steht, lief alles in **VICE 3.9 mit PAL**. VICE beweist nicht, dass es auf echten Geräten geht: Dort weichen Quarze, Drehzahl und Köpfe voneinander ab.

Was die Tests im Einzelnen prüfen und wie man sie aufruft, steht in [TECHNIK.md, Abschnitt 18](TECHNIK.md#18-tests). Disketten und ROMs dafür: [testdata/README.md](../testdata/README.md).

## Echte Hardware

| Fassung | Gerät | Ergebnis |
|---|---|---|
| V0.91 (nur Spur 21) | nicht genannt | läuft, gemeldet am 25.12.2026 |
| V0.91 | C128DCR im C64-Modus, JiffyDOS | **läuft nicht**: `1 von 37 Lücken`, mehrere Versuche, gemeldet am 27.12.2026 |
| V0.91 | MeGALoDOS-Floppy | **läuft nicht**, DOS unbekannt |
| Prototyp V0.04 | C64 mit 1541 | läuft in allen vier Zonen, gemeldet am 27.12.2026 |
| Prototyp V0.07 | 1541 mit MeGALoDOS | **bricht im Abgleich ab**, nichts geschrieben, gemeldet am 28.12.2026 |
| V0.95, V0.96 | – | noch nicht getestet |

Die ungeklärten Fälle stehen in [OFFENE_PUNKTE.md](OFFENE_PUNKTE.md#ungeklärte-geräte).

## V0.96 (29.12.2026)

Neu ist nur der blinkende Hinweis auf die KI im Menü. Der Laufwerkscode aller vier Zonen ist bytegleich zu V0.95, Taktpläne und Sender sind unverändert, der C64-Code dahinter liegt 19 Byte weiter hinten.

| Test | Umfang | Ergebnis |
|---|---|---|
| `anzeige_test.py` | wie bei V0.95, dazu das Menü: Hinweis in Zeile 20 und 21, blinkt, bleibt nach STOP sichtbar | bestanden |
| `dialog_test.py` | `source`, `nodisk`, `stop`, `retry` | bestanden |
| `batch_test.py` | 10 Fälle, dazu Spur 14, 18, 21, 33 | bestanden |
| `takt_test.py` | 11 Fälle | bestanden |
| `vice_test.py -n 2` | Spur 14, 21, 28, 33 | bestanden |
| `g64_test.py` | Spur 14, 21, 28, 33 | bestanden |
| `asm_test.py` | 64tass 1.60 | PRG bytegleich |

Die volle Matrix und die Tests mit echtem Kopierschutz wurden nicht wiederholt, sie gelten für V0.95.

## V0.95 (29.12.2026)

Der Laufwerkscode zum Schreiben ist in allen vier Zonen bytegleich zu V0.24, geändert sind nur Name, Version und ein Hinweis.

| Test | Umfang | Ergebnis |
|---|---|---|
| `vice_test.py -n 3 --seed 9500` | Spur 1, 14, 21, 28, 33 | 15 von 15 Kopien fehlerfrei |
| `g64_test.py` | Spur 14, 21, 28, 33 | jedes Bit wie vorgesehen, Kopf einmal ein, einmal aus |
| `g64_test.py --rpm 29600` | Spur 21 bei 296 U/min | fehlerfrei |
| `g64_test.py --case …` | `readonly`, `plaingaps`, `spoil`, `badspeed` (320 U/min) auf Spur 14 | jeder Fehler wird gemeldet |
| `dos_read_test.py` | Spur 14, 21, 28, 33 | mit normalem DOS lesbar |
| `lader_test.py` | alle 35 Spuren | 35 von 35. Lesen 6,5–9,0 s, Vergleichen 3,0–3,7 s |
| `lader_test.py --stall 100 --tracks 14` | gestörter Schnelllader | bestanden |
| `abgleich_test.py` | alle Zonen | gleicher Takt wie beim Schreiben, Kopf bleibt aus |
| `takt_test.py` | alle Fälle | bestanden |
| `batch_test.py` | 10 Fälle, dazu Spur 14, 18, 21, 33 | bestanden |
| `dialog_test.py` | `source`, `nodisk`, `stop`, `retry` | bestanden |
| `anzeige_test.py` | Rahmen, seltene Anzeigen, F1 gleich F5 | bestanden |
| `original_test.py publish`, `boot` | echter Kopierschutz | Original besteht, normale Kopie fällt durch, reparierte Kopie besteht |

`anzeige_test.py` fiel im ersten Lauf durch: Im Test stand noch der alte Abstand in der Kopfzeile, der Bildschirm war richtig. Nach der Korrektur des Tests bestand er zweimal.

### Assembler-Quelltext

64tass 1.60 macht aus `asm/` Byte für Byte das PRG aus `src/build.py` (27.905 Byte), ebenso die 119 Byte der GEOS-Prüfung. Ein absichtlich geänderter Befehl wurde gemeldet. Das PRG ist dasselbe wie vor der Einführung von `asm/`, die Messungen mit VICE gelten also weiter.

### Volle Matrix

34 von 34 Feldern fehlerfrei, zusammen 1.292 Prüfungen in 34 Minuten. Der C128 lief im C64-Modus. In jedem Feld war der echte Kopierschutz von geoPublish und GEOS 2.0 dabei.

| Laufwerk und ROM | C64 Original | C64 JiffyDOS | C128 Original | C128 JiffyDOS |
|---|---|---|---|---|
| 1541 Original | 48/48 | 48/48 | 48/48 | 48/48 |
| 1541 JiffyDOS | 48/48 | 48/48 | 48/48 | 48/48 |
| 1541-II Original | 48/48 | 48/48 | 48/48 | 48/48 |
| 1541-II JiffyDOS | 48/48 | 48/48 | 48/48 | 48/48 |
| 1571 Original | 48/48 | 48/48 | 48/48 | 48/48 |
| 1571 JiffyDOS | 48/48 | 48/48 | 48/48 | 48/48 |

Dazu zehn Felder mit kurzer Testreihe, alle 14/14:

- 1571 vorher im 2-MHz-Modus: C64 und C128, jeweils Original und JiffyDOS
- 1571 mit JiffyDOS 5.05 und 6.0: C64 und C128, jeweils mit JiffyDOS
- C128 mit 1571CR: Original und JiffyDOS

Aufruf: `matrix_test.py --jiffy ORDNER --c128 ORDNER --log ORDNER`

## Prototyp V0.01 bis V0.24

### Reserven je Zone

Gemessen mit `scan.py` in V0.04. Der Schreibcode ist seitdem inhaltlich derselbe.

| Spuren | Takte pro Byte | Übertragung (`--link`) | Schreibzeitpunkt (`--start`) |
|---|---|---|---|
| 1–17 | 26 | ±1,125 Takte | −2 bis +1 |
| 18–24 | 28 | ±1,5 | −3 bis +3 |
| 25–30 | 30 | ±1,5 | −2 bis +2 |
| 31–35 | 32 | ±2,5 | −3 bis +2 |

### Schreiben und Drehzahl

| Messung | Ergebnis |
|---|---|
| Kopf an bis Kopf aus | Spur 14: 548 ms, Spur 21: 512 ms, Spur 28: 498 ms, Spur 33: 484 ms. Davon 289–352 ms Löschen |
| Einzelkopien, alle 35 Spuren je dreimal (V0.04 und V0.10) | 105 von 105 |
| Drehzahl | 294–305 U/min fehlerfrei |

### Abgleich

| Messung | Ergebnis |
|---|---|
| Quarzfehler ±100 ppm, `--link` −2 bis +2, Spur 14 und 28 | V0.05 mit Abgleich 40 von 40 Kopien gut, V0.04 ohne Abgleich 16 von 40 |
| Quarzfehler ab etwa ±200 ppm | Abbruch auf Spur 1–17, nichts geschrieben |
| NTSC-C64 | Abbruch, nichts geschrieben |
| Dauer mit Taktmessung (ab V0.22) | 5,7 s (Spur 1–17) bis 8,5 s (Spur 31–35), davor 5,3 bis 7,9 s |
| Übliche Lage | 0 mit 3 guten Lagen, auf Spur 31–35 mit 5 |
| Taktmessung | normales Laufwerk 1.000 kHz, 1571 mit 2 MHz 2.000–2.001 kHz |

### Schnelllader

| Messung | Schnelllader (V0.10) | DOS (V0.09) |
|---|---|---|
| Lesen je Spur | 6,5–9 s | 15–18 s |
| Vergleichen je Spur | 3–4 s | 14–16 s |
| Alle 35 Spuren | 14:45 min | 28:06 min |

Dauerlauf mit V0.10: 24 Disketten × 35 Spuren, 16.392 Sektoren, ohne Fehler. Davor blieb der Lader auf Spur 14 etwa einmal in 500 Spuren bis zur Zeitgrenze hängen, siehe [ENTWICKLUNG.md, Abschnitt 5.2](ENTWICKLUNG.md#52-der-seltene-hänger).

### Matrix

Jedes Feld ist eine Kombination aus Rechner, Laufwerk und ROMs.

| Version | Felder | Ergebnis |
|---|---|---|
| V0.04 | alle 34, dazu echter Kopierschutz | 34 von 34 |
| V0.05 | alle 34 | 34 von 34. Einmal brach die Verbindung zu VICE ab, bevor das Programm geladen war. 16 Wiederholungen ohne Fehler |
| V0.09 | – | abgebrochen, durch V0.10 ersetzt |
| V0.10 | alle 34 | 34 von 34, 1.268 Prüfungen |
| V0.11 bis V0.23 | 1, 4, 12, 17, 24, 25, 30, 34 | jeweils alle gut |
| V0.24 | – | keine Matrix, nur die Einzeltests. Geändert war nur eine Bildschirmzeile |

## Nur Spur 21

| Messung | 19 Schreibvorgänge | mit Drehzahlmessung | V0.91 |
|---|---|---|---|
| Schreibzeit | 196,6 ms | 200,5 ms | 401,4 ms, davon 208 ms Löschen |
| Zufallsdaten | 100 von 100 | 104 von 104 | 100 von 100 |
| Zurücklesen mit DOS | alle 19 Sektoren | alle 19 Sektoren | alle 19 Sektoren |
| GEOS-Prüfung (Nachbau) | nicht vorgesehen | 37 von 37 | 37 von 37 |
| Übertragung (`--link`) | ±1,25 Takte gut | −1,25 bis +1,5 gut | ±1,25 gut |
| Schreibzeitpunkt (`--start`) | Fenster 5 Takte breit | −2 bis +3 gut | −2 bis +3 gut |
| Drehzahl | – | 296 und 304 gut, 292 und 308 Abbruch | 294–310 gut, 292 und 320 meldet die Prüfung |
| Matrix | – | – | 34 von 34 Feldern (24 mit voller, 10 mit kurzer Testreihe) |

Lücken nur aus `$55` fallen beim Nachbau der GEOS-Prüfung wie vorgesehen durch. Schreibschutz, unlesbare Quelle, fehlendes Laufwerk, STOP und neuer Versuch wurden ab der zweiten Fassung geprüft.

Mit absichtlich verschobener Übertragung (`--link` 2, 3, 4 und −3) meldet V0.91 in VICE `1 von 37 Lücken`, also dieselbe Meldung wie auf dem C128DCR. Mit falschem Schreibzeitpunkt waren es 13 oder 37. Geprüft wurde das mit einem einzigen Datensatz.
