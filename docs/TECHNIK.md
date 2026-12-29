# GEOS GAP REPAIR: Technik

> Programm und Dokumente sind mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic).

Stand: V0.96, 29.12.2026. Die Zahlen stammen aus dem Quelltext und einem Bau dieser Version, Messwerte aus VICE 3.9, wenn nichts anderes dabeisteht. Bei Widersprüchen gilt der Quelltext. Marken und Konstanten stehen so da, wie sie im Quelltext heißen.

Wie das Programm entstanden ist, mit allen Problemen und Lösungen: [ENTWICKLUNG.md](ENTWICKLUNG.md). Versionen bis V0.24 meinen den Prototyp GAP PROTO 17, aus dem V0.95 hervorgegangen ist. Bilder zum Ablauf: [animation.html](animation.html). Einfache Erklärung für Benutzer: [HANDBUCH.md](HANDBUCH.md).

## Inhalt

1. [Aufgabe und Ablauf](#1-aufgabe-und-ablauf)
2. [Dateien](#2-dateien)
3. [Zonen](#3-zonen)
4. [Aufbau der Spur](#4-aufbau-der-spur)
5. [Serielle Leitungen](#5-serielle-leitungen)
6. [Schreiben: Teil im Laufwerk](#6-schreiben-teil-im-laufwerk)
7. [Schreiben: Teil im C64](#7-schreiben-teil-im-c64)
8. [Taktmessung (Laufwerkstest)](#8-taktmessung-laufwerkstest)
9. [Abgleich](#9-abgleich)
10. [Schnelllader und DOS-Lader](#10-schnelllader-und-dos-lader)
11. [Prüfung nach dem Schreiben](#11-prüfung-nach-dem-schreiben)
12. [Bedienung und Bildschirm](#12-bedienung-und-bildschirm)
13. [Speicher im C64](#13-speicher-im-c64)
14. [Speicher im Laufwerk](#14-speicher-im-laufwerk)
15. [Benutzte ROM-Routinen](#15-benutzte-rom-routinen)
16. [Fehlercodes und PEEKs](#16-fehlercodes-und-peeks)
17. [Bauen](#17-bauen)
18. [Tests](#18-tests)
19. [Messwerte](#19-messwerte)
20. [Fallstricke](#20-fallstricke)
21. [Neue Version anlegen](#21-neue-version-anlegen)
22. [Offen](#22-offen)

## 1. Aufgabe und Ablauf

Das Programm liest nur die Sektordaten einer Spur (1–35) und schreibt die ganze Spur in **einem** Schreibvorgang neu, im normalen 1541-Format und mit den GEOS-Lücken. Der Kopf geht je Spur einmal an und einmal aus. Es braucht keine Umbauten, nur das normale serielle Kabel. Das RAM der 1541 (2 KB) fasst keine ganze Spur, deshalb schickt der C64 die Daten während des Schreibens.

Quelle und Ziel sind dieselbe Diskette, eine Kopie. F1 (Spur 21), F3 (alle 35) und F5 (selbst gewählt) unterscheiden sich nur in der Aufgabenliste `RESULT`.

| Schritt | Marke | Was passiert |
|---|---|---|
| 1. Laufwerkstest | `dt1` | Takt des Laufwerks messen, ohne Diskette |
| 2. Frage | `dt2` | Kopie einlegen, RETURN |
| 3. Zone wählen | `setzone` | Werte und Laufwerkscode der Zone bereitstellen |
| 4. Abgleich | `calib` | nur beim Zonenwechsel: Sender erzeugen, Takt messen, beste Lage suchen |
| 5. Lesen | `rdtrk` | alle Sektoren nach `RAW`, Schnelllader oder DOS |
| 6. Wandeln | `encode` | GCR bilden, auf Vorpuffer und Sendetabellen verteilen |
| 7. Schreiben | `dowrite` | Laufwerkscode laden, Vorpuffer senden, Spur schreiben |
| 8. GEOS-Prüfung | `verify` | Lücken mit einem Nachbau der GEOS-Prüfung zählen |
| 9. Vergleichen | `rdtrk`, `grp` = 1 | Spur zurücklesen und mit `RAW` vergleichen |
| 10. Ende | `bend` | Tabelle der Zonen und Schlussbericht |

Schritte 3 bis 9 laufen je Spur, in aufsteigender Reihenfolge.

## 2. Dateien

| Datei | Inhalt |
|---|---|
| `src/build.py` | Hauptprogramm: Speicherplan, Laufwerkscode (`timed_part`, `drive_code`, `drive_boot`, `drive_check`), C64-Code (`c64_program`) |
| `src/timing.py` | Taktpläne je Zone (`PLANS`), Fahrplan des C64 (`c64_schedule`), Einrasten (`EDGES`, `tune_sync`) |
| `src/abgleich.py` | Taktmessung und Abgleich, Laufwerks- und C64-Teil |
| `src/schnelllader.py` | Lesen und Vergleichen mit quittierten Bits |
| `src/bedienung.py` | Menü, Spurwahl, Lauf, Anzeigen |
| `src/texte.py` | alle Bildschirmtexte und `VERSION` |
| `src/asm6502.py` | kleiner Assembler |
| `src/disk.py` | schreibt das Disketten-Image, Byte für Byte wie `c1541` |
| `src/listing.py` | schreibt das Programm als Quelltext für 64tass nach `asm/` |
| `tools/release_text.py` | prüft den Versions-Tag und gibt den Release-Text aus `docs/RELEASE.md` aus |
| `asm/` | erzeugter Quelltext, nicht von Hand ändern, siehe [asm/README.md](../asm/README.md) |
| `tools/taktplan.py` | hat den Taktplan für 26 Takte gesucht |
| `tools/zonenplan.py` | hat die Taktpläne für 28, 30 und 32 Takte gesucht |
| `tools/scan.py`, `tests/*_test.py` | Messungen und Tests, siehe [Tests](#18-tests) |
| `tools/publish/` | Prüfung und Weg auf GitHub, siehe [VEROEFFENTLICHEN.md](VEROEFFENTLICHEN.md) |

## 3. Zonen

`ZONES` in `build.py`. Die Nummer der Zone hier zählt wie auf dem Bildschirm ab 1, im Programm (`zidx`) ab 0.

| | Zone 1 | Zone 2 | Zone 3 | Zone 4 |
|---|---|---|---|---|
| Spuren | 1–17 | 18–24 | 25–30 | 31–35 |
| Sektoren (`sectors`) | 21 | 19 | 18 | 17 |
| Takte pro GCR-Byte (`slot`) | 26 | 28 | 30 | 32 |
| Dichtebits in `$1C00` (`density`) | `$60` | `$40` | `$20` | `$00` |
| Lücke hinter den Daten (`tailgap`) | 5 | 8 | 8 | 5 |
| Geschriebene Spur ohne Löschteil (`fixed`), Byte | 7.555 | 6.889 | 6.526 | 6.115 |
| Eine Umdrehung bei 300 U/min, Byte (200.000 / `slot`) | 7.692 | 7.143 | 6.667 | 6.250 |
| `$FF` aus der Schleife vor den Daten (`lead`) | 0 | 0 | 1 | 0 |
| Live-Byte je Sektor | 258 | 258 | 259 | 258 |
| Bitpaare je Sektor | 1.032 | 1.032 | 1.036 | 1.032 |
| Gerechnete Reserve (`margin`), Laufwerkstakte | 1,59 | 2,13 | 2,38 | 3,02 |
| Gemessene Reserve der Übertragung (`--link`) | ±1,125 | ±1,5 | ±1,5 | ±2,5 |
| Gemessene Reserve des Schreibzeitpunkts (`--start`) | −2 bis +1 | −3 bis +3 | −2 bis +2 | −3 bis +2 |

## 4. Aufbau der Spur

Alle Angaben in GCR-Byte, in dieser Reihenfolge je Sektor:

| Teil | Länge | Inhalt |
|---|---|---|
| Sync 1 (`SYNC1`) | 5 | `$FF` |
| Header | 10 | `$52` und 9 weitere Byte |
| Lücke hinter dem Header (`HEADGAP`) | 9 | `55 55 55 55 55 67 55 55 67` |
| Sync 2 (`SYNC2`) | 6 | `$FF` |
| Datenblock | 325 | `$07`, 256 Datenbyte, Prüfsumme, `$00 $00` in GCR |
| Lücke hinter den Daten (`tailgap`) | 5 oder 8 | `$55`, am Ende `67 55 55 67` (`GAPEND`) |

- **GEOS-Regel:** In den Lücken stehen nur `$55` und `$67`, das letzte Byte vor dem Sync ist `$67`. Eine normale DOS-Kopie hat nur `$55` und fällt bei der GEOS-Prüfung durch.
- **Letzter Sektor:** Nach seiner Lücke geht der Kopf aus. Der Rest der Umdrehung bleibt `$55` vom Löschen.
- **Header vor GCR:** `$08`, Prüfsumme, Sektor, Spur, ID 2, ID 1, `$0F`, `$0F`. Prüfsumme = Sektor XOR Spur XOR ID 1 XOR ID 2. Die ID liest das Laufwerk mit `I0` von der Diskette, sie bleibt also gleich.
- **Feste GCR-Byte:** Das erste Datenbyte ist immer `$55` (`DATA_START`), die letzten zwei stehen in `DATA_END`. Sie werden nicht übertragen (Ausnahme: das `$55` in Zone 3).
- **Löschen ohne eigenen Code:** Der Kopf geht schon vor dem Vorpuffer an, der Port gibt solange immer wieder `$55` aus. Das dauert 289 bis 352 ms, also mehr als eine Umdrehung (200 ms).

## 5. Serielle Leitungen

| Wert in `$DD00` (C64) | Name | Wirkung |
|---|---|---|
| `$07` | `IDLE` | Leitungen frei |
| `$17` | `CLK` | CLK low |
| `$27` | `DAT` | DATA low |

Lesen am C64: `BIT $DD00`, N = DATA, V = CLK (1 = frei). Im Laufwerk in `$1800`: Bit 0 = DATA low, Bit 2 = CLK low. Ausgaben dort: `$02` = DATA low, `$08` = CLK low. ATN benutzt das Programm in den eigenen Protokollen nicht.

Es gibt drei eigene Übertragungen:

| Übertragung | Richtung | Quittung | Takt |
|---|---|---|---|
| Live-Byte | C64 → Laufwerk | keine | 2 Bit gleichzeitig (CLK und DATA), taktgenau |
| Vorpuffer | C64 → Laufwerk | keine | Startimpuls auf CLK, dann 8 Bit auf DATA, Bit 0 zuerst, Abstand 18 Takte |
| Schnelllader | beide | jedes Bit | beliebig langsam |

**Live-Byte:** vier Lesezugriffe auf `$1800`, dazwischen Schieben: `LDA`, `ASL`, `ORA`, `ASL`, `ASL`, `ASL`, `ORA`, `ASL`, `ORA`, `STA $1C01`.

| Bitpaar | 1 | 2 | 3 | 4 |
|---|---|---|---|---|
| CLK | Bit 7 | Bit 6 | Bit 3 | Bit 2 |
| DATA | Bit 5 | Bit 4 | Bit 1 | Bit 0 |

Dieses Zusammensetzen mit `ORA` setzt voraus, dass alle anderen Bits von `$1800` 0 sind. Dazu gehören die Brücken für die Gerätenummer (Bit 5 und 6), bei Gerät 8 sind sie 0. Der Code ist deshalb nur für Laufwerk 8 gedacht.

## 6. Schreiben: Teil im Laufwerk

### Laden

`dowrite` schickt `U0>M0` und `I0`, dann mit `M-W` (je 32 Byte) den Schreibcode nach `$0300` (`IMAGE`), den Boot-Code nach `$0640` (`BOOT`, immer 9 Blöcke) und die Spurnummer nach `$07F8` (`DTRK`). Gestartet wird mit `M-E` auf `$0640`.

### Boot-Code (`drive_boot`)

1. Seek-Job `$B0` auf Spur 18. Ergebnis nach `$07FE` (`JOBRES`), bei Fehler Abbruch.
2. Schreibschutz prüfen (`$1C00`, Bit 4).
3. `$1C0C` = `$EE`, Dichtebits in `$1C00` setzen.
4. Von Spur 18 mit zwei Halbschritten pro Spur zur Zielspur, je Halbschritt 15 ms.
5. Header aller Sektoren mit der ROM-Routine `$F6D0` bilden. Veränderlich sind je Sektor nur drei Byte, sie kommen nach `hvar`. Die anderen Byte sind auf der ganzen Spur gleich und kommen fest nach `str2`.
6. Kopf an: `$1C01` = `$55`, `$1C03` = `$FF`, dann `$1C0C` = (alter Wert AND `$1F`) OR `$C0`.
7. Schreibcode von `$0300` nach `$0000` kopieren, Handschlag mit dem C64, Sprung nach `rx`.

Bei einem Fehler zieht das Laufwerk CLK low statt DATA. Der C64 quittiert mit DATA, das Laufwerk macht einen Reset, der C64 meldet `E_DISK`.

### Schreibcode (`drive_code`, ab `$0000`)

1. **Vorpuffer empfangen (`rx`):** 64 Byte je Sektor (`CHUNK`), bis Adresse `$0800` erreicht ist.
2. **Lücke, Sync und Header (`s1`, `s2`):** Diese Byte wartet das Laufwerk mit `BVC` einzeln auf Byte-Ready ab. Sie stehen rückwärts in `str1` und `str2`.
3. **`more`:** Während Sync 1 läuft, setzt der Code die drei Header-Byte und die Adressen des Vorpuffers für den nächsten Sektor ein und zieht CLK low („gleich kommt ein Sektor“).
4. **Einrasten (`lock`):** auf eine Bytegrenze warten, danach sechs Flanken auf DATA ausgeben.
5. **Datenblock (`loop`):** läuft rein nach Takten, ohne auf Byte-Ready zu warten.
6. **Ende (`tail`, `gate_off`):** nach dem letzten Sektor `$1C0C` = `$EE`, `$1C03` = 0, Reset über `($FFFC)`.

### Taktplan der Datenschleife (`PLANS`)

Ein Live-Byte kostet 30 Takte, dazu kommt die Schleife. Auf der Spur ist aber nur Zeit für 26 bis 32 Takte. Deshalb kommt jedes fünfte Byte aus dem Vorpuffer. Ein Durchlauf der Schleife schreibt 20 Byte: 16 live, 4 gepuffert (`LDX base,Y`, `STX $1C01`). Er dauert genau 20 × `slot` Takte.

| Kürzel | Befehl | Takte |
|---|---|---|
| `R` | `LDA`/`ORA $1800` | 4 |
| `s` | `ASL` | 2 |
| `W` | `STA $1C01` | 4 |
| `ldx`, `stx` | Pufferbyte holen, schreiben | je 4 |
| `jmp`, `dey`, `bpl`, `nop` | Schleife, Auffüllen | 3, 2, 3, 2 |

- Y läuft von 16 (`ROWS`) bis 0. Der Einsprung liegt mitten in der Schleife (`entry`): hinter dem letzten `W` vor dem letzten `STX`. Das erste `STX` schreibt deshalb den Startwert von X: `$55`, das erste Byte des Datenblocks. In Zone 3 (`lead` = 1) ist es noch ein `$FF` vom Sync, das `$55` wird dort mit übertragen.
- Der Vorpuffer eines Sektors hat 4 Spalten zu 16 Zeilen, Platz = Spalte × 16 + Y.
- Der Schreibzeitpunkt liegt in der Mitte des erlaubten Bereichs, verschoben um `LOCK_MID` = 1 (in VICE mit `scan.py` gemessen).
- Im Zonenplan für 28, 30 und 32 Takte sind alle vier Gruppen gleich und mit NOPs aufgefüllt. Der Plan für 26 Takte hat keine Luft und ist einzeln gesucht.

## 7. Schreiben: Teil im C64

### Fahrplan (`c64_schedule`)

Der C64 läuft mit 985.248 Hz, das Laufwerk mit 1 MHz (`RATIO` = 1,01497). Eine feste Schleife läuft auseinander. `timing.py` rechnet deshalb für jedes Bitpaar eines Sektors aus, wann es ausgegeben werden muss, und sucht passende Befehlsfolgen (`transitions`). Das Ergebnis ist ein ausgerollter Sender für einen ganzen Sektor, der für jeden Sektor wieder benutzt wird. Y = Sektor + 1.

- `LDA tab,Y` kann zwei Bitpaare laden: das erste in Bit 5/4, das zweite in Bit 7/6. `ALR #$C0` und `LSR` holen das zweite nach vorn. So lassen sich Ausgaben in 2-Takte-Schritten verschieben.
- Ein Zugriff über die Seitengrenze kostet einen Takt mehr und verschiebt um 1. Dafür bekommen solche Zugriffe einen Platz am Seitenanfang (Low-Byte 0, Operand eine Adresse davor). Höchstens 50 je Zone (`MAX_SLOW`).
- `ALR` löscht Bit 0–2. Beim Senden steht `$DD02` deshalb auf `$38`, dann sind nur ATN, CLK und DATA Ausgänge.
- `LINK_MID` = 1,0 ist die in VICE gemessene Mitte der Übertragung.

### Generator (`gen`)

Der Sender steht nicht im Programm, der C64 erzeugt ihn nach der Wahl der Zone ab `$6A00`.

| | Zone 1 | Zone 2 | Zone 3 | Zone 4 |
|---|---|---|---|---|
| Sender in Byte, dazu 11 Byte Abschluss | 6.192 | 6.497 | 6.834 | 7.142 |
| Verschiedene Befehlsfolgen | 23 | 33 | 46 | 44 |
| Größe der Folgen in Byte | 77 | 123 | 189 | 193 |
| Tabellenseiten ab `$8700` | 73 | 69 | 59 | 61 |
| Ladebefehle je Seite (`per_page`) | 11 | 12 | 13 | 14 |
| Wartezeit vor dem ersten Befehl (`first`) | 37 | 32 | 14 | 53 |

- `zi…`: je Bitpaar ein Byte mit der Nummer der Folge.
- `zs…`: die Folgen, Kennzahlen 0 NOP, 1 ALR, 2 LSR, 3 STA, 4 STX, 5 LDA, 6 LDX, 7/8 LDA/LDX mit einem Takt mehr. Nach 5 bis 8 folgt ein Byte: unteres Nibble erstes Paar, oberes zweites Paar (`$F` = keins).
- `zf…`: Zeiger auf die Folgen.
- `zd…`: Verteilungstabelle für `encode`, 325 Byte: 0–63 Platz im Vorpuffer, `$FF` live, `$FE` fest (wird nicht übertragen). Zone 1, 2 und 4 sind gleich, die Tabelle liegt nur einmal je Inhalt vor.
- `PLO` (`$6180`): vom Generator angelegt, je Bitpaar der Tabellenplatz. Bit 15 gesetzt = zweites Paar (kommt nach Bit 7/6).
- `ztab`: je Zone eine Zeile mit 18 Byte (`ZROW`), `setzone` kopiert sie nach `zparm`: `zsect`, `zcmdn`, `zchk`, `zslide`, `zfree`, `zper` (je 1 Byte), `zbuf`, `zcmd`, `zseq`, `zseqe`, `zfol`, `zdest` (je 2 Byte).

### Wandeln (`encode`)

Bildet je Sektor die 325 GCR-Byte in `GCRBUF`, verteilt sie nach `zd…` auf den Vorpuffer (`PREBUF`, 64 Byte je Sektor) und zerlegt die Live-Byte in Bitpaare für die Sendetabellen. `nenc` ist die Zahl der Sektoren; der Abgleich wandelt damit nur 2 Testsektoren.

### Einrasten (`ws`, `fine`, `f0`)

1. Grob: warten, bis CLK low ist, höchstens etwa 0,8 s, sonst `E_TIMEOUT`.
2. Fein: Schleife `BIT $DD00 / BMI` (7 Takte) bis zur ersten DATA-Flanke.
3. Vier weitere Abfragen halbieren die Unsicherheit. Die Flanken des Laufwerks liegen bei 0, 18, 32, 46, 60 und 70 Takten (`EDGES`), der Laufzeitunterschied der Zweige ist 4, 2, 1, 1 (`DIFF`), die Wartezeiten sind 8, 5, 6, 6.
4. Im Modell endet das bei 63,1 bis 64,1 C64-Takten nach der ersten Flanke, die Reststreuung ist also knapp ein C64-Takt.
5. Danach springt `goslide` in die Warterutsche `slide` (60 Byte). Jedes Byte früher ist ein Takt mehr. Darüber stellt der Abgleich die Lage ein.

Die Einrast-Schleife ab `f0` und die Rutsche dürfen keine Seitengrenze kreuzen, das prüft der Bau.

Beim Schreiben sind Interrupts, Bildschirm und Sprites aus und das BASIC-ROM ausgeblendet (`$01` = `$36`).

## 8. Taktmessung (Laufwerkstest)

Zweck: ein Laufwerk erkennen, das nicht mit 1 MHz läuft oder unseren Code nicht ausführt. Sie läuft vor dem Einlegen (`MODULE + 6`) und noch einmal vor jedem Abgleich (`MODULE`).

**Im Laufwerk (`drive_clock`, 86 Byte ab `$0300`):** Handschlag, dann zweimal rund 10 ms Pause und eine Schleife, während der CLK low ist.

| Schleife | Befehle | Takte pro Runde | Takte gesamt |
|---|---|---|---|
| Rechnen | `DEX`, `BNE` | 5 | 65.491 |
| Buszugriff | `BIT $1800`, `DEX`, `BNE` | 9 | 64.631 |

**Im C64 (`meas`, `khz`):** Timer A und B der CIA 2, verkettet, zählen die C64-Takte zwischen den CLK-Flanken. kHz = Takte der Schleife × C64-Takt in kHz / gezählte Takte, gerechnet durch wiederholtes Abziehen. Konstanten für PAL (985,248) und NTSC (1022,727), Wahl über `$02A6`. Höchstwert 9.984.

- Erlaubt sind 990 bis 1.010 kHz (`KHZ_MIN`, `KHZ_MAX`), für beide Werte.
- Die Abfrage dauert 11 Takte, der Fehler ist dadurch höchstens etwa 0,02 %. Kleine Quarzfehler sieht die Messung nicht, die gleicht der Abgleich aus.
- Es geht nur `U0>M0` an das Laufwerk, kein `I0`. Deshalb braucht der Test keine Diskette.
- `PHASE` (`$15`) ist 0 bei der Messung und 1 beim Abgleich. Nur in Phase 1 schickt der C64 am Ende `QUIT` (`$FF`).
- Antwortet das Laufwerk nicht, schließt das Programm Datei 15 nur in der Tabelle des KERNAL (`$FFE7`). Über den Bus würde das KERNAL endlos warten. Vor RETURN muss das Laufwerk aus- und eingeschaltet werden.

## 9. Abgleich

Zweck: die Verschiebung des Senders finden, bei der genau dieser C64 und dieses Laufwerk fehlerfrei zusammenarbeiten.

1. Das Laufwerk führt **dieselbe** getaktete Schleife aus wie beim Schreiben (`timed_part`), schreibt aber in 16 RAM-Zellen (`$0303`–`$0312`) statt nach `$1C01`. Der Kopf bleibt aus.
2. In den Zellen stehen am Ende die letzten 16 Live-Byte. Damit jedes Byte einmal geprüft wird, gibt es Läufe mit 1 bis 17 Zeilen.
3. Je Lage: 2 Testsektoren (`PATTERNS`, Zufallsdaten mit festem Startwert 1541) × 17 Längen × 2 Wiederholungen (`REPEAT`).
4. Geprüft werden 9 Lagen, −4 bis +4 C64-Takte (`SHIFTS`).
5. Gewählt wird die Mitte der längsten Folge guter Lagen, bei gerader Zahl die Lage näher an 0. Sie wird viermal bestätigt (`CONFIRM`).
6. Weniger als 2 gute Lagen nebeneinander (`MINIMUM`) bedeuten Abbruch mit `E_CAL`. Mit nur einer guten Lage entstand im Test eine schlechte Spur.

Ergebnis des Laufwerks je Lauf: CLK low = fertig, dazu DATA low = falsch. Die Sollwerte (544 Byte, `$05E0`–`$07FF`) schickt der C64 vorher.

Der Abgleich benutzt den echten Sender. Rückkehr und Zeitfehler laufen deshalb über die Vektoren `vback` und `vtime`, die das Modul umstellt und danach zurücksetzt.

Der Laufwerkscode ist je Zone 615, 640, 649 oder 690 Byte groß. Die ersten 96 Byte (`HEAD`) sind in allen Zonen gleich und liegen im C64 nur einmal.

Das Modul läuft ab `$4500`, genau dort, wo später die Sektordaten liegen. `getmod` holt es vor jedem Gebrauch aus der Kopie unter dem KERNAL. Beim Wiederholen nach einem Schreibfehler gibt es deshalb keinen neuen Abgleich.

## 10. Schnelllader und DOS-Lader

### Schnelllader (`schnelllader.py`)

Laufwerksteil: 368 Byte ab `$0400`, gestartet mit `M-E`. Gelesen wird mit dem Job `$80` des DOS in den Puffer `$0300`, das DOS prüft also Header und Prüfsumme.

**Ein Bit:** Der Sender zieht DATA (Bit = 1) oder CLK (Bit = 0), der Empfänger quittiert auf der anderen Leitung, der Sender lässt los, der Empfänger lässt los. Bit 0 kommt zuerst.

**Ablauf:** C64 schickt die Spur, dann je Sektor einen Auftrag. Das Laufwerk antwortet mit dem Ergebnis des Jobs und drei fortlaufenden Summen (24 Bit). Beim Lesen folgen 256 Byte, beim Vergleichen genügen die Summen.

| Bit im Auftrag | Bedeutung |
|---|---|
| 0 | wiederholt das zuletzt empfangene Bit |
| 1–5 | Sektor |
| 6 | Ende |
| 7 | nur vergleichen |

**Warum Bit 0:** Das Loslassen der letzten Quittung bestätigt niemand. Kommt im Laufwerk ein Interrupt dazwischen, wartet es noch darauf, während der C64 schon wieder zieht. Mit dem wiederholten Bit liegt der C64 auf der ungefährlichen Leitung. Ohne das hing Spur 14 etwa einmal in 500 Spuren.

- Abstand der Sektoren beim Lesen (`STEP`): 10, 8, 7, 8 für Zone 1 bis 4, beim Vergleichen (`STEPV`): 8, 8, 7, 7.
- Jeder Sektor wird bis zu sechsmal angefordert (`RETRY`).
- Zeitgrenzen: rund 0,7 bis 0,8 s je Bit.
- Schafft es der Schnelllader nicht, liest `rddos`. Klappt das, steigt `LFAIL`. Ab 2 liest das Programm nur noch über das DOS und zeigt `DOS-Lader` an. Beim ersten Rückfall steht dort noch `Schnelllader`.

### DOS-Lader (`rddos`)

Liest mit `U1` und `B-P` über Kanal 2 und das KERNAL. Etwa halb so schnell, läuft dafür mit jedem DOS, das diese Befehle kennt.

## 11. Prüfung nach dem Schreiben

1. **Pause 3 s:** Das Laufwerk macht nach dem Schreiben einen Reset.
2. **GEOS-Prüfung (`drive_check`, 117 Byte ab `$0500`, Einsprung `$0560`):** läuft als Execute-Job `$E0` auf der neuen Spur. Er sucht den Header von Sektor 0, überspringt jeweils die bekannte Zahl von Byte und verlangt bis zum nächsten Sync nur `$55` oder `$67`. Geprüft werden alle Lücken bis auf die letzte hinter den Daten, also 2 × Sektoren − 1: 41, 37, 35 oder 33. Ergebnis ab `$0600`: Jobcode (1 = bestanden), Zahl der guten Lücken, falsches Byte.
3. **Datenvergleich** über den Schnelllader oder das DOS.

Bei einem Fehler wird neu geschrieben, bis `VERS` Versuche verbraucht sind (1–9, Vorgabe 3).

## 12. Bedienung und Bildschirm

| Zeile (ab 0) | Inhalt im Lauf | Konstante |
|---|---|---|
| 2 | Zonen | `ROW_MAP` − 3 |
| 3, 4 | Spurnummern, Zehner und Einer | `ROW_MAP` − 2, − 1 |
| 5 | Karte: ein Zeichen je Spur | `ROW_MAP` |
| 7 | Legende zur Karte | |
| 8 | Zone | `ROW_CAL` |
| 9 | Ergebnis des Abgleichs | `ROW_CAL` + 1 |
| 11, 12 | Lagen −4 bis +4, gut oder x | `ROW_CAL` + 3, + 4 |
| 13 | Infozeile | `ROW_CAL` + 5 |
| 14 | laufende Spur, Versuch | `ROW_SPUR` |
| 15–19 | Lesen, Umwandeln, Schreiben, GEOS-Test, Vergleichen | `ROW_STEP` |
| 21 | Hilfe und Restzeit | `ROW_HELP` |
| 22–24 | Fehler und Frage | `ROW_ERR` |

**Infozeile:** `21 Sektoren,26 Takte/Byte,Schnelllader`. Die Takte zeigen, welche der vier Schreibroutinen läuft, der letzte Teil die Leseroutine. Genau 38 Zeichen, mehr passt nicht in den Rahmen.

**Karte:** `.` offen, `+` gut, `-` unlesbar, `X` Fehler, `*` läuft, leer = nicht gewählt. Laufende Spur und ihre Zone sind gelb.

**Restzeit:** offene Spuren × Dauer der letzten Spur, erste Schätzung 25 s (`FIRST`). Die Uhr `$A2` steht, solange Interrupts aus sind. `LOST` = 540 (9 s) gleicht das je Spur aus.

**STOP** wirkt nach der laufenden Spur (`STOPREQ`).

**Menü:** In Zeile 20 und 21 (`ROW_KI`) blinkt der Hinweis auf die KI. `kiblink` läuft in der Warteschleife `keynext` und wechselt nach der Uhr `$A2` nur die Farbe zwischen Gelb und der Hintergrundfarbe aus `$D021`. Nach STOP stellt `ki1` Gelb ein.

**`STAGE` (`$02A7`)** sagt den Tests, worauf das Programm wartet: 3 `S_CHECK` (Prüfung läuft), 4 `S_MENU`, 5 `S_RANGE` (Spurwahl), 6 `S_BATCH` (Frage nach der Kopie), 7 `S_END`, 8 `S_HALT` (Fehler).

**Texte:** Regeln wie in `../GEOS GAP REPAIR/texte.py`. Texte in `IM_PROGRAMM` (`t_eclk`, `t_enoans`, `t_karte`, `t_frame2`, `t_wahl`, `t_tab`) liegen im Programm, alle anderen unter dem KERNAL. Volle Zeilen mit 40 Zeichen bekommen kein Zeilenende, danach muss `unlink` laufen, sonst hält das KERNAL sie für verbunden.

## 13. Speicher im C64

| Adresse | Inhalt |
|---|---|
| `$0801` | BASIC-Zeile `10 SYS 2061` |
| `$080D–$3E41` | Programm |
| `$3E42–$40BF` | **frei, 638 Byte** |
| `$40C0` (`ZPACK`) | Laufwerkscode der gewählten Zone. `setzone` kopiert 5 Seiten, also bis in `RAW` hinein |
| `$4500–$59FF` (`RAW` = `MODULE`) | erst Modul für Taktmessung und Abgleich (voll), dann Sektordaten |
| `$5A00` (`GCRBUF`) | 325 GCR-Byte eines Sektors |
| `$5C00` (`PREBUF`) | Vorpuffer, 64 Byte je Sektor |
| `$6180` (`PLO`) | Tabellenplatz je Bitpaar |
| `$6A00` (`SENDER`) | erzeugter Sender, endet je nach Zone bei `$823B`, `$836C`, `$84BD` oder `$85F1` |
| `$8700` (`TABLES`) | Sendetabellen bis vor `$D000`, `$CC00`, `$C200` oder `$C400`; oberer Teil unter dem BASIC-ROM |
| `$D000–$DFFF` (`PACKS`) | Laufwerkscode aller Zonen, RAM unter I/O, 4.082 von 4.096 Byte belegt |
| `$E000–$F4FF` (`MODCOPY`) | Kopie des Abgleichmoduls, RAM unter dem KERNAL |
| `$F500–$FFF9` (`TEXTS`) | Texte, 1.865 Byte belegt, **945 Byte frei** |
| `$FFFA–$FFFF` | Vektoren auf ein `RTI`, für einen NMI bei ausgeblendetem KERNAL |

Die PRG-Datei lädt nach `$0801–$74FF`. Beim ersten Start verschiebt `main` Modul und Texte nach `$E000` und den Laufwerkscode nach `$D000` (Marke `moved`), ein zweites `RUN` tut das nicht noch einmal.

`info['texte']` (2.816) zählt Füllbyte und Vektoren mit und ist kein Maß für den belegten Platz.

### Zellen außerhalb des Programms

| Adresse | Name | Inhalt |
|---|---|---|
| `$02` | `STATUS` | Ergebnis, siehe Fehlercodes |
| `$02A7` | `STAGE` | worauf das Programm wartet |
| `$02A8` | `SPUR` | laufende Spur, 0 = keine |
| `$02A9`, `$02AA` | `LAGE`, `GUTE` | gewählte Lage + 4 (`$FF` = keine), Zahl der guten Lagen |
| `$02AB` | `CURS` | Spur unter dem Cursor |
| `$02AD`, `$02AE` | `VERS`, `TRY` | erlaubte Versuche, laufender Versuch |
| `$02B2` | `CALZ` | Zone des letzten Abgleichs, `$FF` = keiner |
| `$02B3` | `RDERR` | ungleich 0: Laufwerk oder Diskette fehlt |
| `$02B4` | `DIRTY` | auf der Spur wurde geschrieben, sie ist nicht in Ordnung |
| `$02B5` | `STOPREQ` | STOP wurde gedrückt |
| `$02B6`, `$02B8` | `T0`, `DUR` | Beginn und Dauer einer Spur in 1/60 s, je 2 Byte |
| `$02BA` | `LFAIL` | Rückfälle vom Schnelllader auf das DOS |
| `$02BB`, `$02BC` | `LSP`, `LSUMS` | Stapelzeiger, drei Summen des Schnellladers |
| `$02C0` | `RESULT` | 35 Byte: 0 offen, 1 gut, 2 unlesbar, 3 Fehler, 5 nicht gewählt |
| `$02E3` | `GOODT` | 9 Byte: gute Lagen |
| `$02EC` | `WHY` | Grund eines Abbruchs |
| `$02ED` | `KHZ` | Takt beim Rechnen und beim Buszugriff, je 2 Byte |
| `$0340` | `SEL` | 35 Byte: Auswahl unter F5, bleibt bis zum Programmende |

### Zeropage

Hauptprogramm (`c64_program`): `$03` `cnt`, `$04` `sec`, `$06` `acc`, `$07` `bits`, `$08/$09` `src`, `$0A/$0B` `bp`, `$0C` `chk`, `$0D` `tmp`, `$0E` `grp`, `$0F` `pos`, `$10` `blk`, `$11/$12` `pp`, `$13/$14` `gi`, `$FB/$FC` `ptr`, `$FD/$FE` `tp`. Schnelllader: `$11–$13` Summen. Abgleichmodul: `$11` `row`, `$12` `rep`, `$13` `shift`, `$14` `sp`, `$15` `PHASE`.

`num` benutzt das BASIC-ROM und ändert `$0D`. Darüber hinweg nichts in `tmp` aufheben.

## 14. Speicher im Laufwerk

Beim Schreiben gehört dem Programm das ganze RAM, auch Zeropage und Stapel. Es gibt dort keine Unterprogramme und keine Interrupts.

| | Zone 1 | Zone 2 | Zone 3 | Zone 4 |
|---|---|---|---|---|
| Schreibcode ab `$0000`, Byte | 701 | 728 | 739 | 781 |
| Vorpuffer ab | `$02C0` | `$0340` | `$0380` | `$03C0` |
| Frei dazwischen, Byte | 3 | 104 | 157 | 179 |
| Boot-Code ab `$0640`, Byte | 266 | 268 | 268 | 272 |

Der Vorpuffer reicht immer bis `$07FF`. Vorn in der Zeropage liegen `str1`, `str2`, `hvar` (3 Byte je Sektor), `tmp`, `sec` und die Pufferadresse.

| Vorgang | Belegung |
|---|---|
| Laden des Schreibcodes | `$0300` Code, `$0640` Boot, `$07E0` Arbeitsbereich (`SCRATCH`), `$07F8` Spur, `$07FE` Jobergebnis |
| Taktmessung | `$0300`, 86 Byte |
| Abgleich | `$0300` Code, `$05E0–$07FF` Sollwerte |
| Schnelllader | `$0300` Sektorpuffer, ab `$0400` Code |
| GEOS-Prüfung | `$0500` Code, `$0600` Ergebnis |

## 15. Benutzte ROM-Routinen

**1541:** `$F510` (Header suchen), `$F6D0` (`$52–$55` in fünf GCR-Byte wandeln), `$F969` (Job beenden), Reset über `($FFFC)`. Jobs: `$80` lesen, `$B0` Seek, `$E0` ausführen. JiffyDOS hat `$F6D0` neu geschrieben, Ein- und Ausgabe sind gleich.

**C64 KERNAL:** `$FFBA` SETLFS, `$FFBD` SETNAM, `$FFC0` OPEN, `$FFC3` CLOSE, `$FFC6` CHKIN, `$FFC9` CHKOUT, `$FFCC` CLRCHN, `$FFCF` CHRIN, `$FFD2` CHROUT, `$FFE1` STOP, `$FFE4` GETIN, `$FFE7` CLALL, `$FFF0` PLOT. **BASIC-ROM:** `$BDCD` (Zahl ausgeben).

**DOS-Befehle:** `U0>M0`, `I0`, `M-W`, `M-E`, `M-R`, `U1`, `B-P`. `U0>M0` stellt eine 1571 auf 1 MHz, 1541 und 1541-II ignorieren ihn. Ohne den Befehl scheiterte der 2-MHz-Fall und veränderte sogar andere Spuren.

## 16. Fehlercodes und PEEKs

| `STATUS` (`PEEK(2)`) | Name | Bedeutung |
|---|---|---|
| 1 | `OK` | alles gut |
| 2 | `E_TIMEOUT` | Laufwerk meldete sich beim Schreiben nicht rechtzeitig |
| 3 | `E_DISK` | Diskette oder Laufwerk nicht bereit, Schreibschutz |
| 4 | `E_SOURCE` | Lesen gescheitert, kein Laufwerk oder keine Diskette |
| 5 | `E_GEOS` | Lücken falsch |
| 6 | `E_DATA` | Daten nach dem Schreiben anders |
| 7 | `E_STOP` | abgebrochen |
| 8 | `E_CAL` | Taktmessung oder Abgleich gescheitert, nichts geschrieben |

| `WHY` (`PEEK(748)`) | Bedeutung |
|---|---|
| 0 | gut, oder Laufwerk 8 fehlt ganz (dann `E_SOURCE`) |
| 1 | Laufwerk antwortet nicht |
| 2 | Takt nicht 1 MHz |
| 3 | zu wenige gute Lagen |

Nach dem Programmende in BASIC:

```
PRINT PEEK(748), PEEK(749)+256*PEEK(750), PEEK(751)+256*PEEK(752)
PRINT PEEK(681)-4, PEEK(682)
```

Die erste Zeile zeigt Grund und beide Takte in kHz (gut: `0 1000 1000`), die zweite die gewählte Lage und die Zahl der guten Lagen.

## 17. Bauen

```bash
python3 src/build.py             # erzeugt dist/geos-gap-repair.prg
python3 src/build.py --d64       # dazu dist/geos-gap-repair-v0.96.d64
python3 src/build.py --asm       # dazu der Quelltext für 64tass in asm/
```

**`--asm`:** `Asm` merkt sich beim Bauen zu jedem Befehl die Zeile im Python-Code (`log`), Adressen von Marken kennen ihren Namen (`Ref`). `listing.py` macht daraus Marken, Operanden und Kommentare. Am PRG ändert das nichts. Ein neuer Programmteil mit eigenem `Asm` muss in `listing.files()` eingetragen werden, sonst erscheint er dort nur als `.byte`.

Disketten-ID = Versionsnummer. `build.py` prüft beim Bauen unter anderem Speichergrenzen, Seitengrenzen der getakteten Stellen, die Summe der Taktpläne und die Textlängen. `c64_program()` nimmt für Tests `start_shift`, `link_shift`, `geos` und `ppm`.

## 18. Tests

Alle Tests liegen in `tests/`. Außer `asm_test.py` und `tests/publish` laufen sie in VICE und arbeiten auf temporären Disketten. Nötig sind VICE 3.9 mit seinen ROMs, `c1541`, `petcat` und `xvfb-run`. `scan.py` liegt in `tools/`.

| Aufruf | Prüft |
|---|---|
| `vice_test.py -n 8 --track 14` | ganzer Ablauf wie ein Anwender; `--same`, `--start`, `--link`, `--ppm`, `--shot` |
| `g64_test.py --track 14` | rohe Spur Bit für Bit; `--rpm`, `--case badspeed\|readonly\|plaingaps\|spoil`. `--raw DATEI` speichert die rohe Spur |
| `dos_read_test.py 14` | Zurücklesen mit normalem DOS |
| `abgleich_test.py` | gleicher Takt wie beim Schreiben, Dauer, Kopf schreibt nie |
| `takt_test.py` | Taktmessung; `--case good,fast,hang1,nodrive,empty,latefast,latehang,retry,hang2,link,ntsc`, `--tracks`, `--shot` |
| `lader_test.py` | Schnelllader; `--tracks`, `--disks`, `--dos`, `--ntsc`, `--fault`, `--slow`, `--slow64`, `--stall`, `--stall64` |
| `batch_test.py` | Lauf über mehrere Spuren; `--von`, `--bis`, `--list`, `--case good\|unreadable\|always\|once\|readonly\|stop\|nodisk\|keys\|giveup\|ntsc` |
| `anzeige_test.py` | Menü mit KI-Hinweis, seltene Anzeigen, Rahmen, F1 und F5 Zeichen für Zeichen gleich |
| `dialog_test.py source\|nodisk\|stop\|retry` | Bedienung |
| `asm_test.py` | ohne VICE: `asm/` passt zu `src/`, 64tass macht daraus dasselbe PRG; `--tass PROGRAMM`. Fehlt 64tass, endet der Test mit Code 77 (übersprungen) |
| `original_test.py publish\|boot` | echter Kopierschutz von geoPublish und GEOS 2.0, Disketten aus `testdata/lokal/`; `--batch`. Fehlt die Diskette, endet der Test mit Code 77 (übersprungen) |
| `scan.py --start … --link …` | Reserven ausmessen |
| `matrix_test.py --jiffy ORDNER --c128 ORDNER --log ORDNER` | alle Rechner, Laufwerke und ROMs; `--cells`, `--publish`, `--boot` |

- Andere Rechner und ROMs: Umgebungsvariablen `GAP_EMU`, `GAP_KERNAL`, `GAP_DOS`, `GAP_DOS2`, `GAP_DOS71`, `GAP_DOS71CR`, `GAP_MODE71`, siehe `vice_test.emulator()`.
- `vice_test.Hold` hält den C64 an einer Marke an. Die Tests wechseln so vor `dowrite` die Diskette und beweisen, dass wirklich neu geschrieben wurde.
- `monitor.py` ist der Client für den binären Monitor von VICE, übernommen aus CMD PartitionScout (gleicher Autor, MIT).
- Nötige ROMs und Aufbau des C128-Ordners: [testdata/README.md](../testdata/README.md). JiffyDOS-ROMs sind urheberrechtlich geschützt und gehören nicht ins Projekt.

**Nach welcher Änderung was testen**

| Geändert | Mindestens |
|---|---|
| nur Texte | `anzeige_test.py`, `batch_test.py`, `takt_test.py`, `dialog_test.py` |
| Bedienung | dazu alle Fälle von `batch_test.py` und `vice_test.py` in allen Zonen |
| Schnelllader | `lader_test.py` mit allen Spuren und `--stall 100 --tracks 14` |
| `timing.py`, `timed_part`, `drive_code`, `ws` bis `slend` | alles, dazu `scan.py`, `g64_test.py` und die ganze Matrix |

## 19. Messwerte

| Messung (VICE, C64 PAL, 1541) | Spur 14 | Spur 21 | Spur 28 | Spur 33 |
|---|---|---|---|---|
| Kopf an bis Kopf aus | 548 ms | 512 ms | 498 ms | 484 ms |
| Taktmessung und Abgleich | 5,7 s | 6,0 s | 6,4–6,6 s | 8,4–8,5 s |

| Messung | Ergebnis |
|---|---|
| Lesen je Spur, Schnelllader / DOS | 6,5–9 s / 15–18 s |
| Vergleichen je Spur, Schnelllader / DOS | 3–4 s / 14–16 s |
| Alle 35 Spuren (V0.10) | 14:45 min, ohne Schnelllader (V0.09) 28:06 min |
| Übliche Lage | 0, mit 3 guten Lagen, bei Spur 31–35 mit 5 |
| Drehzahl | 294–305 U/min fehlerfrei |
| Quarzfehler ±100 ppm, Spur 14 und 28 (V0.05) | 40 von 40 Kopien gut; ohne Abgleich (V0.04) 16 von 40 |
| Quarzfehler ab etwa ±200 ppm | Abbruch auf Spur 1–17, nichts geschrieben |
| NTSC-C64 | Abbruch, nichts geschrieben |
| Einzelkopien | 105 von 105 |
| Dauerlauf (V0.10) | 24 Disketten × 35 Spuren ohne Fehler |
| Volle Matrix (V0.10) | 34 von 34 Feldern |
| Teilmatrix (V0.23), Felder 1, 4, 12, 17, 24, 25, 30, 34 | 8 von 8 |
| Taktmessung, normales Laufwerk / 1571 mit 2 MHz | 1.000 / 2.000–2.001 kHz |

**Echte Hardware:** Bestätigt ist nur V0.04 (C64 mit 1541, alle vier Zonen). V0.07 brach auf einer MeGALoDOS-1541 im Abgleich ab. Alles ab V0.05 ist sonst nur in VICE getestet.

## 20. Fallstricke

**Programm**
- `setzone` vor dem Lesen aufrufen, es überschreibt den Anfang der Sektordaten.
- `getmod` überschreibt die Sektordaten ganz.
- Nach dem Schreiben muss `$1C03` wieder 0 sein, sonst liest das DOS nach dem Reset nichts mehr.
- Nach dem Reset steht der Kopf bei geraden Spuren auf der Nachbarspur und liest dort die ID. Die ID muss auf allen Spuren gleich sein.
- `pause` darf die Uhr `$A2` nicht stellen, die Restzeit hängt daran.
- F1, F3 und F5 haben auf Wunsch des Entwicklers denselben Ablauf. Keine Sonderwege für eine einzelne Spur einbauen.
- Anzeige des Abgleichs ohne Zahlen wie „3 von 9“, das wirkt wie ein schlechtes Ergebnis.

**VICE**
- D64 speichert keine Lücken. Ob GEOS-Lücken geschrieben wurden, zeigt nur ein G64.
- Das Laufwerk läuft dem C64 nach, bis dieser auf den Bus zugreift. Checkpoints im Laufwerk stoppen sonst zu spät.
- Andere Drehzahlen gehen nur mit einem G64 passender Spurlänge.
- Beim Diskettenwechsel über den Textmonitor muss die Verbindung offen bleiben.
- VICE bildet MeGALoDOS nicht nach.

## 21. Neue Version anlegen

1. `VERSION` in `src/texte.py` erhöhen (nächste: V0.97).
2. Mit `--d64` bauen und testen. Die Disketten-ID folgt der Versionsnummer.
3. `python3 src/build.py --asm` ausführen und mit `asm_test.py` prüfen. Das gilt nach jeder Änderung in `src/`, auch an Kommentaren.
4. `animation.html` nachziehen: Versionsnummer, bei Änderungen am Timing auch Taktdaten, Zeiten (`ZONES`) und Abgleichwerte (`CAL`).
5. `docs/RELEASE.md`: stimmt der Teststand im Release-Text noch? Die Versionsnummer setzt GitHub ein.
6. Diese Datei, `HANDBUCH.md` (Version, Bildschirme, Meldungen), beide READMEs, `ENTWICKLUNG.md` und `TESTERGEBNISSE.md` anpassen.
7. Stand auf `develop` committen, nur auf Wunsch des Entwicklers.

**Platz schaffen, falls nötig** (am PC gerechnet, nicht umgesetzt, der Entwickler wollte am 28.12.2026 nichts ändern): Baupläne des Senders je Zone packen etwa 3.400 Byte, Laufwerkscode packen etwa 1.700, Texte packen etwa 1.500, jeweils vor Abzug des Entpackers.

## 22. Offen

Siehe [OFFENE_PUNKTE.md](OFFENE_PUNKTE.md).
