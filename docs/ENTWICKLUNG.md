# Wie GEOS GAP REPAIR entstanden ist

Dieses Dokument hält den ganzen Weg fest: die Ausgangsfrage, jede Fassung, die Probleme mit ihren Lösungen und auch das, was nicht funktioniert hat. Der heutige Stand steht in [TECHNIK.md](TECHNIK.md), die Messreihen in [TESTERGEBNISSE.md](TESTERGEBNISSE.md).

**Wie die Angaben gemeint sind**

- Gemessen wurde im Emulator VICE 3.9, wenn nichts anderes dabeisteht. Echte Hardware ist immer ausdrücklich genannt.
- „Verdacht“ heißt: passt zu den Beobachtungen, ist aber nicht bewiesen.
- **Programm und Dokumente sind mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic).** Programmiert und getestet wurde zusammen mit der KI. Aufgabe, Vorgaben, Bedienung und die Tests auf echter Hardware kommen vom Entwickler (ZAK256) und seinen Testern.
- Die Quelltexte der alten Fassungen liegen in einem privaten Archiv, nicht in diesem Repo. Die Prüfsummen unten gehören zu den Programmen im Archiv.

## Inhalt

1. [Die Aufgabe](#1-die-aufgabe)
2. [Der Weg in Kurzform](#2-der-weg-in-kurzform)
3. [Alle Fassungen](#3-alle-fassungen)
4. [Probleme und Lösungen beim Schreiben](#4-probleme-und-lösungen-beim-schreiben)
5. [Probleme und Lösungen beim Lesen](#5-probleme-und-lösungen-beim-lesen)
6. [Probleme mit Geräten und ROMs](#6-probleme-mit-geräten-und-roms)
7. [Bedienung und Bildschirm](#7-bedienung-und-bildschirm)
8. [Fallen beim Testen](#8-fallen-beim-testen)
9. [Irrtümer und verworfene Ideen](#9-irrtümer-und-verworfene-ideen)
10. [Echte Hardware](#10-echte-hardware)
11. [Der Beweis mit echtem Kopierschutz](#11-der-beweis-mit-echtem-kopierschutz)
12. [Frühere Programme](#12-frühere-programme)
13. [Wie der Name entstand](#13-wie-der-name-entstand)

## 1. Die Aufgabe

GEOS 2.0 prüft beim Start die Lücken zwischen den Sektoren von Spur 21. Dort dürfen nur die Bytes `$55` und `$67` stehen, und das letzte Byte vor jedem Sync muss `$67` sein. Normale Kopierprogramme übertragen nur die Sektordaten. Die Lücken einer Kopie enthalten deshalb das Falsche, und GEOS startet nicht.

Die Lücken lassen sich nur richtig schreiben, wenn der Schreibkopf die ganze Spur lang eingeschaltet bleibt. Das ist das eigentliche Problem:

- Die Spur hat rund 7.000 Byte, die 1541 aber nur 2 KB RAM.
- Die Diskette dreht sich weiter und wartet nicht.
- Das serielle Kabel gilt als zu langsam, um währenddessen Daten nachzuliefern.

**Vorgaben des Entwicklers:** kein Umbau, nur das normale serielle Kabel, normales 1541-Format und ein einziger Schreibvorgang für die ganze Spur (Kopf einmal ein, einmal aus).

## 2. Der Weg in Kurzform

| Datum (2026) | Schritt |
|---|---|
| 23.12. | Alle 19 Sektoren von Spur 21 in einer Umdrehung, aber noch mit 19 einzelnen Schreibvorgängen |
| 23.12. | Ein einziger Schreibvorgang, GEOS-Lücken, Nachbau der GEOS-Prüfung |
| 23.12. | Volles Löschen ersetzt die Drehzahlmessung |
| 25.12. | GEOS GAP REPAIR V0.91, nur Spur 21. Läuft auf echter Hardware |
| 26.12. | Prototyp „GAP PROTO 17“ für die Spuren 1–17, am selben Tag für alle 35 Spuren |
| 26.12. | Reparierte Kopien bestehen den echten Kopierschutz von geoPublish und GEOS 2.0 in VICE |
| 27.12. | Prototyp V0.04 läuft auf echter Hardware in allen vier Zonen |
| 27.12. | Automatischer Abgleich, Menü, Lauf über viele Spuren, Schnelllader |
| 28.12. | Neuer Bildschirm, Taktmessung des Laufwerks |
| 29.12. | Der Prototyp übernimmt den Namen und wird GEOS GAP REPAIR V0.95 |

## 3. Alle Fassungen

Es gab zwei Zählungen: das alte Programm nur für Spur 21 (bis V0.91) und den Prototyp (V0.01 bis V0.24). V0.95 setzt den Prototyp fort. Die Nummer ist höher als beide, damit die Reihenfolge eindeutig ist. Angegeben sind die ersten 16 Stellen der SHA256-Summe des PRG.

### Nur Spur 21

| Fassung | Datum | PRG | SHA256 | Was sie ausmacht |
|---|---|---|---|---|
| 19 Schreibvorgänge | 23.12. | 8.182 Byte | `ab412a146382c822` | Kopf geht bei jedem Sektor an und aus, 196,6 ms für alle 19 Sektoren. Header und Lücken bleiben die alten |
| mit Drehzahlmessung | 23.12. | 9.966 Byte | `df2c200f95eef7e1` | Ein Schreibvorgang (200,5 ms). Misst auf Spur 18 die Umdrehung und berechnet daraus die Schlusslücke |
| V0.9, V0.91 | 24./25.12. | 10.284 Byte | `1e4b1ed15aabec7d` (V0.91) | Löscht erst eine Umdrehung, dann wird geschrieben (401,4 ms). Getrennte Quell- und Zieldiskette möglich |

### Prototyp GAP PROTO 17

| Version | Datum | SHA256 | Änderung und Grund |
|---|---|---|---|
| V0.01 | 26.12. | `39edbbbd74496f60` | Spuren 1–17 mit 26 Takten pro Byte. Reserve der Übertragung nur etwa ±0,5 Takte |
| V0.02 | 26.12. | `b813b476db141bb5` | Reserve auf ±1,125 Takte verdoppelt |
| V0.03 | 26.12. | `a904e710647bcf7c` | Feste Tasten statt „irgendeine Taste“, damit niemand versehentlich schreibt |
| V0.04 | 26.12. | `9b35a4304f805948` | Alle 35 Spuren, vier Taktpläne. **Auf echter Hardware bestätigt** |
| V0.05 | 27.12. | `6952d67d2320e9ae` | Abgleich vor dem Schreiben, weil echte Geräte voneinander abweichen |
| V0.06 | 27.12. | `c345aed74f044dc2` | „Verbindung gut“ statt „3 von 9 gut“, das wie ein schlechtes Ergebnis klang |
| V0.07 | 27.12. | `257f0a652ba4c3a0` | Tabelle der Lagen beim Abgleich |
| V0.08 | 27.12. | `d4663374f636c476` | Vorgabe Spur 21 statt 13 |
| V0.09 | 27.12. | `dd9c7b52716fbb9b` | Menü und Lauf über mehrere Spuren mit nur einer Diskette |
| V0.10 | 27.12. | `995960486bf672ca` | Schnelllader: 35 Spuren in 14:45 statt 28:06 Minuten |
| V0.11 | 28.12. | `b0856562b4bf998f` | Spurwahl als Zeile mit Cursor und Leertaste |
| V0.12 | 28.12. | `d21cdf7609f991d3` | Neuer Bildschirm, richtige Restzeit |
| V0.13 | 28.12. | `dc45fb63e3fe3263` | Spur 18 der Reihe nach statt zuletzt, spart einen Abgleich |
| V0.14 | 28.12. | `f0c5c028fbb5595c` | Spurkarte mit den vier Zonen |
| V0.15 | 28.12. | `80dbd408ab65704b` | Rahmen über alle 40 Spalten |
| V0.16 | 28.12. | `72f7ff7b85ea2e22` | Laufende Spur und Zone gelb |
| V0.17 | 28.12. | `1415c8237a0810cd` | Abgleich aller vier Zonen als Tabelle am Ende |
| V0.18 | 28.12. | `c2809712ec023303` | Einzelne Spur im selben Rahmen. Getrennte Quell- und Zieldiskette entfällt |
| V0.19 | 28.12. | `07c10f4f1584ab82` | F1, F3 und F5 mit genau demselben Ablauf. Schlussbericht nennt alle unlesbaren Spuren |
| V0.20 | 28.12. | `c3da1a5ff5034ba8` | Spurwahl mit Karte, Auswahlzeile gelb hinterlegt |
| V0.21 | 28.12. | `0e23f0f89e6e47c3` | Zonen linksbündig über den Spurnummern |
| V0.22 | 28.12. | `dfcb99346c613fe8` | Misst vor jedem Abgleich den Takt des Laufwerks |
| V0.23 | 29.12. | `4f7b018e6863d4c3` | Taktmessung schon vor dem Einlegen der Diskette |
| V0.24 | 29.12. | `c6cc5adf0ce98151` | Verständlichere Infozeile im Lauf |

Der Code, der im Laufwerk schreibt, ist seit V0.04 inhaltlich derselbe. Alles Spätere betrifft Abgleich, Lesen, Prüfung der Geräte und Bedienung.

### GEOS GAP REPAIR als eigenes Projekt

| Version | Datum | Änderung |
|---|---|---|
| V0.95 | 29.12. | V0.24 mit neuem Namen, neuer Warnzeile und eigenem Projektordner. Der Laufwerkscode ist in allen vier Zonen bytegleich zu V0.24 |
| V0.96 | 29.12. | Blinkender Hinweis auf die KI-Hilfe im Menü. Der Laufwerkscode ist bytegleich zu V0.95 |

Der 6502-Code steht in Python, weil die Taktpläne berechnet werden. Für die Veröffentlichung kam am 29.12. der Ordner `asm/` dazu: dasselbe Programm als erzeugter Quelltext für 64tass. Das PRG blieb dabei bytegleich, die Nummer deshalb V0.95.

V0.96 bekam auf Wunsch des Entwicklers einen blinkenden Hinweis im Menü, dass das Programm mit KI-Hilfe entstanden ist. Derselbe Hinweis steht seitdem in allen Dokumenten und Quelltexten.

## 4. Probleme und Lösungen beim Schreiben

### 4.1 Neunzehn Schreibvorgänge statt einem

- **Problem:** Die erste Fassung schrieb alle Sektoren in einer Umdrehung, schaltete den Kopf aber für jeden Sektor neu ein. Die alten Lücken blieben stehen, und genau um die geht es.
- **Lösung:** Das Laufwerk erzeugt Syncs, Header und Lücken selbst und lässt den Kopf an. Die Übertragung je Sektor konnte unverändert bleiben, weil Schreibtakt und Prozessor der 1541 am selben Quarz hängen.
- **Beleg:** `g64_test.py` füllt die Spur vorher mit falschen Headern und vergleicht danach jedes Bit.

### 4.2 Ein Byte kostet 30 Takte, es sind aber nur 28 da

- **Problem:** Auf Spur 21 muss alle 28 Takte ein Byte bereitliegen. Ein Byte live zu empfangen und zu schreiben dauert 30.
- **Lösung:** Jedes fünfte Byte liegt schon vorher im RAM der 1541. Vier Live-Bytes und ein gepuffertes brauchen zusammen genau 5 × 28 = 140 Takte. Der Puffer dafür (1.235 Byte) passt in die 2 KB.

### 4.3 Zwei Quarze, die nicht gleich laufen

- **Problem:** Ein PAL-C64 läuft mit 985.248 Hz, das Laufwerk mit 1 MHz.
- **Erster Versuch:** eine feste Schleife im C64. Die Rechnung zeigte, dass sie nicht aufgeht: Der Fehler wächst innerhalb eines Sektors über das erlaubte Maß.
- **Lösung:** Der Sender ist für einen ganzen Sektor ausgerollt, jeder Ausgabebefehl hat seinen eigenen berechneten Zeitpunkt. Zu Beginn jedes Sektors gibt das Laufwerk vier Flanken aus, an denen sich der C64 neu ausrichtet (Reststreuung ±0,86 Takte).

### 4.4 Wo hört die Spur auf?

- **Problem:** Beim Schreiben kommt immer genau alle 28 Takte ein Byte, aber jeder Motor dreht etwas anders. Bei 1,5 % Abweichung passen rund 107 Byte mehr oder weniger auf die Spur.
- **Erste Lösung:** Umdrehung auf Spur 18 messen und die letzte Lücke passend berechnen. Das ging von 296 bis 304 U/min und lehnte alles andere ab.
- **Bessere Lösung, Idee des Entwicklers:** die Spur vorher ganz mit `$55` löschen. Dann bleibt am Ende höchstens harmlose Lücke stehen, und die Messung ist überflüssig. Der erlaubte Bereich wuchs auf 294 bis 310 U/min.
- **Randnotiz:** 512 Byte Löschen hätten auch gereicht, der Entwickler wollte bewusst die volle Umdrehung. Nach unten begrenzt das DOS: Kommt etwa 20 ms lang kein Sync, bricht es das Lesen ab.

### 4.5 Spur 1 bis 17: nur 26 Takte

- **Ausgangslage:** Auf den äußeren Spuren sind es 21 Sektoren und nur 26 Takte pro Byte. Die erste Einschätzung war, dass zwei von fünf Bytes gepuffert werden müssten und das RAM dafür nicht reicht. **Das war falsch.**
- **Lösung:** Der Zugriff auf ein gepuffertes Byte wurde von 20 auf 8 Takte gedrückt. So genügt weiterhin etwa jedes fünfte Byte. Der Plan gilt jetzt für 20 Byte am Stück, 16 live und 4 gepuffert. Gefunden hat ihn ein Suchprogramm ([taktplan.py](../tools/taktplan.py)).
- **Platz:** Der Schreibcode belegt dort 701 von 704 möglichen Byte. Gespart hat auch, dass der Kopf schon während der Pufferübertragung an ist und dabei die Spur löscht. Eigener Löschcode entfällt.

### 4.6 Zu wenig Reserve

- **Problem:** V0.01 funktionierte, hatte aber nur etwa ±0,5 Takte Spielraum. Der C64 konnte seine Ausgaben nur in Schritten von 4 Takten verschieben, das Laufwerk liest aber teils nach 6 Takten wieder.
- **Lösung:** Zwei Bitpaare in einem Byte. Der C64 gibt das erste aus und schiebt das zweite mit `ALR #$C0` und `LSR` nach vorn. Das erlaubt Schritte von 2 Takten. `ALR` ist ein nicht dokumentierter Befehl, der auf dem Prozessor des C64 als stabil gilt. Zusätzlich werden die Taktpläne von Laufwerk und C64 gemeinsam gesucht statt nacheinander.
- **Ergebnis:** ±1,125 Takte.
- **Nebenwirkung:** `ALR` löscht die unteren Bits. Beim Senden steht `$DD02` deshalb auf `$38`.

### 4.7 Vier Zonen, vier Sender

- **Problem:** Die 1541 schreibt je nach Spur mit 26, 28, 30 oder 32 Takten pro Byte. Vier fertige Sender passen nicht in den C64.
- **Lösung:** Das Programm enthält nur Baupläne und erzeugt den Sender der gerade nötigen Zone selbst.
- **Platz:** Die Tabellen liegen teils unter dem BASIC-ROM, die Texte und der Laufwerkscode unter KERNAL und I/O.

### 4.8 Jedes Gerät ist etwas anders

- **Problem:** Eine Reserve von gut einem Takt genügt nur, wenn die Mitte stimmt. Quarze, Kabel und Bauteile verschieben sie.
- **Lösung (V0.05):** Vor dem Schreiben probiert das Programm neun Verschiebungen von −4 bis +4 Takten und nimmt die Mitte des fehlerfreien Bereichs. Das Laufwerk läuft dabei durch dieselbe getaktete Schleife, legt die Bytes aber ins RAM, und der Kopf bleibt aus.
- **Beleg:** Mit nachgestelltem Quarzfehler von ±100 ppm und bis zu ±2 Takten Verschiebung gelangen 40 von 40 Kopien, ohne Abgleich nur 16 von 40.
- **Grenze:** Der Abgleich macht den guten Bereich nicht breiter, er trifft nur dessen Mitte. Mit nur einer guten Lage entstand im Test eine schlechte Spur. Deshalb sind zwei das Minimum, sonst wird nicht geschrieben.

### 4.9 Laufwerk nach dem Schreiben

- Der Schreibausgang (`$1C03`) muss am Ende wieder auf 0, sonst liest das DOS nach dem Reset nichts mehr.
- Nach dem Reset steht der Kopf bei geraden Spuren auf der Nachbarspur und liest dort die ID. Sie muss deshalb auf der ganzen Diskette gleich sein.
- Vorgeschlagen war einmal, auf Spur 21 die ID der Quelldiskette zu schreiben. Das würde beim Lesen `29, DISK ID MISMATCH` auslösen. Es gilt die ID, die auf Spur 18 der bearbeiteten Diskette steht.

## 5. Probleme und Lösungen beim Lesen

### 5.1 Zu langsam

- **Problem:** Alle 35 Spuren dauerten mit den normalen DOS-Befehlen 28 Minuten.
- **Lösung (V0.10):** ein eigener Schnelllader, bei dem jedes Bit quittiert wird. Er ist nicht der schnellste, braucht aber keine genauen Takte und läuft deshalb auch mit NTSC und gebremsten Geräten. Beim Vergleichen schickt das Laufwerk nur Prüfsummen.
- **Rückfall:** Klappt der Schnelllader nicht, liest das DOS. Nach dem zweiten Rückfall bleibt es dabei.

### 5.2 Der seltene Hänger

- **Problem:** Im Dauerlauf blieb Spur 14 etwa einmal in 500 Spuren bis zur Zeitgrenze hängen. Falsche Daten gab es nie.
- **Ursache:** Beim Wechsel der Richtung lässt eine Seite die letzte Quittung los, und das bestätigt niemand. Ein Interrupt im Laufwerk konnte diesen kurzen Moment verpassen.
- **Lösung:** Das erste Bit jedes Auftrags wiederholt das zuletzt empfangene. So gibt es immer eine eindeutige Flanke.
- **Beleg:** Der Fall lässt sich mit `lader_test.py --stall 100 --tracks 14` gezielt auslösen. Vorher schlug er jedes Mal fehl. Danach liefen 24 Disketten mit je 35 Spuren (16.392 Sektoren) ohne Fehler.

### 5.3 Falsche Restzeit

- **Problem:** Bei Spur 3 von 35 standen noch 7 Minuten da, richtig waren 14.
- **Ursache:** Die Uhr des C64 steht während der Übertragungen, je Spur etwa 9 Sekunden. Zusätzlich stellte die Warteroutine sie zurück.
- **Lösung (V0.12):** Die Warteroutine lässt die Uhr in Ruhe, und die Standzeit wird je Spur dazugerechnet.

## 6. Probleme mit Geräten und ROMs

### 6.1 JiffyDOS

Das Programm springt drei Routinen im ROM der 1541 direkt an: `$F510`, `$F6D0` und `$F969`. Beim Nachsehen zeigte sich, dass JiffyDOS `$F6D0` neu geschrieben hat. Ein- und Ausgabe sind aber gleich, es läuft ohne Änderung. Das eigentliche Schreiben benutzt keine ROM-Routine.

### 6.2 Die 1571 mit 2 MHz

- **Problem:** War die 1571 vorher im schnellen Modus, wie nach dem C128-Modus und `GO64`, brach das Programm mit Zeitfehler ab **und veränderte andere Spuren**. Das ist der schwerste Fehler, der im Projekt gefunden wurde.
- **Lösung:** Vor jedem Zugriff geht `U0>M0` an das Laufwerk und stellt es auf 1 MHz. 1541 und 1541-II ignorieren den Befehl.

### 6.3 Laufwerke mit anderem Takt

- **Anlass:** Der Abgleich brach auf einer 1541 mit MeGALoDOS in allen neun Lagen ab. Die Anzeige unterschied nicht zwischen „falsche Daten“ und „keine Antwort“.
- **Lösung (V0.22):** Das Laufwerk hält eine Leitung für eine genau bekannte Zahl von Takten, der C64 stoppt die Zeit. Außerhalb von 990 bis 1010 kHz wird nicht weitergemacht. Gemessen werden eine Rechenschleife und eine mit Zugriffen auf den Bus.
- **Verbesserung (V0.23), Idee des Entwicklers:** Die Messung braucht keine Diskette und kommt deshalb vor die Aufforderung zum Einlegen.

## 7. Bedienung und Bildschirm

Die Bedienung hat der Entwickler in vielen kleinen Schritten vorgegeben. Diese Entscheidungen gelten weiter:

| Entscheidung | Grund |
|---|---|
| Nur eine Diskette, die Kopie (ab V0.09) | Einfacher, und niemand legt versehentlich das Original als Ziel ein |
| F1, F3 und F5 laufen genau gleich ab | Wer einen Weg kennt, kennt alle |
| Keine Zahlen wie „3 von 9“ beim Abgleich | Klingt nach Misserfolg, obwohl drei gute Lagen normal sind |
| Messwerte nur bei einem Abbruch | Im Normalfall verwirren sie nur |
| Zonen linksbündig über den Spurnummern | Mittig war nicht klar, wo eine Zone beginnt |
| Nur bestimmte Tasten lösen etwas aus | „Beliebige Taste“ startete das Schreiben zu leicht |
| STOP wirkt erst nach der laufenden Spur | So bleibt keine halb geschriebene Spur zurück |
| Unlesbare Spuren bleiben unberührt | Sonst ginge auch noch der Rest verloren |

**Spur 18** kam zuerst zuletzt an die Reihe, weil dort das Verzeichnis steht. Der Entwickler fragte, ob man sie nicht einsortieren kann. Das ging sogar ohne Zwischenspeichern der ID, weil beim Neuschreiben dieselbe ID auf die Spur kommt. Der Lauf braucht seitdem vier Abgleiche statt fünf.

**Fehler, die dabei auffielen**

- Der Schlussbericht nannte seit V0.09 nur die erste unlesbare Spur. Die Zahlenausgabe im BASIC-ROM ändert die Zelle `$0D`, in der der Zähler lag. Behoben in V0.19.
- Zeilen mit genau 40 Zeichen brechen von selbst um. Mit eigenem Zeilenende entsteht eine Leerzeile, und das KERNAL behandelt volle Zeilen als verbunden. Beides fängt das Programm seit V0.15 ab.

**Der Speicher wurde knapp.** In V0.22 waren im C64 noch 56 Byte frei. Seit V0.23 liegen gleiche Verteilungstabellen nur noch einmal im Speicher, das brachte 657 freie Byte.

## 8. Fallen beim Testen

Ein Teil der Arbeit steckt in den Tests. Diese Fehler lagen nicht am Programm:

| Beobachtung | Ursache |
|---|---|
| VICE blockiert nach dem Diskettenwechsel | Die Verbindung zum Textmonitor wurde geschlossen. Sie muss offen bleiben |
| Checkpoints im Laufwerk stoppen zu spät | VICE lässt das Laufwerk nachlaufen, bis der C64 auf den Bus zugreift |
| Lücken sind nach dem Speichern weg | D64 kann keine Lücken speichern, nur G64 |
| C128-Tests bestehen, benutzen JiffyDOS aber gar nicht | VICE 3.9 ignoriert `-kernal64`. Seitdem vergleicht jedes Feld der Matrix den Speicher mit der ROM-Datei |
| Test „falsche Daten“ fällt am C128 durch | Das Skript griff zu spät ein |
| Alle C128-Felder fallen durch | Im ROM-Ordner fehlte eine Datei mit dem richtigen Namen |
| 1541-II startet mit einem bestimmten JiffyDOS nicht | Die ROM-Datei war beschädigt, nicht einmal `LOAD"$",8` ging |
| `g64_test.py --track 14` war immer gut | Ohne Gleichheitszeichen wurde still Spur 13 getestet. Behoben in V0.95 |

Aus dem Umgang damit wurden drei Regeln: Jeder Test muss zeigen, dass er auch durchfallen kann. Die Diskette wird zwischen Lesen und Schreiben gewechselt, damit sicher ist, dass wirklich neu geschrieben wurde. Und ein einmaliger Aussetzer wird wiederholt und gemeldet, nicht weggelassen.

## 9. Irrtümer und verworfene Ideen

| Idee oder Annahme | Was daraus wurde |
|---|---|
| Feste Sendeschleife im C64 | Geht rechnerisch nicht auf, siehe 4.3 |
| Drehzahl messen | Funktionierte, wurde durch Löschen überflüssig |
| „Spur 1–17 geht nicht, das RAM reicht nicht“ | Falsch, siehe 4.5 |
| „Nur Spur 21 wird geprüft“ | Falsch. Anwendungen prüfen andere Spuren, geoPublish 1.0 zum Beispiel Spur 14 |
| „Bei MeGALoDOS sind 2 MHz am wahrscheinlichsten“ | Auf Nachfrage zurückgenommen: Es ist ein Verdacht, das eingestellte System ist unbekannt |
| Spur 18 zuletzt | Durch normale Reihenfolge ersetzt |
| Taste T für technische Angaben | Entfallen, die Angaben stehen immer auf dem Schirm |
| Eigene Seite für eine einzelne Spur | Entfallen, ein gemeinsamer Ablauf für alles |
| Sendepläne, Laufwerkscode und Texte packen | Rund 6.600 Byte möglich, nicht umgesetzt, weil der Platz reicht |

## 10. Echte Hardware

| Fassung | Gerät | Ergebnis |
|---|---|---|
| altes GEOS GAP REPAIR (25.12.) | nicht näher bekannt | läuft |
| altes GEOS GAP REPAIR (25.12.) | Laufwerk mit MeGALoDOS | läuft nicht, eingestelltes System unbekannt |
| altes GEOS GAP REPAIR (27.12.) | C128DCR im C64-Modus, interne Floppy, JiffyDOS | läuft nicht: `1 von 37 Lücken`, mehrere Versuche |
| Prototyp V0.04 (27.12.) | C64 mit 1541 | läuft in allen vier Zonen |
| Prototyp V0.07 (28.12.) | 1541 mit MeGALoDOS | Abgleich in allen neun Lagen schlecht, nichts geschrieben |

Alles ab V0.05 ist sonst nur in VICE getestet, auch V0.96.

### Ungeklärt: C128DCR

In VICE entsteht genau die Meldung „1 von 37“, wenn die Übertragung um 2 bis 4 Takte zu spät oder 3 zu früh kommt. Ein falscher Schreibzeitpunkt ergibt 13 oder 37. Der Verdacht ist deshalb eine feste Verschiebung auf diesem Gerät, nicht ein Fehler in den Lücken. In VICE lief die Kombination C128, 1571CR und JiffyDOS fehlerfrei. Der Abgleich könnte das Problem lösen, der Versuch steht aus.

### Ungeklärt: MeGALoDOS

Ein kleiner Taktunterschied ist unwahrscheinlich, denn dann wären ein paar Lagen gut. Laut C64-Wiki laufen zwei der dort wählbaren Systeme mit 2 MHz. Ob eines davon eingestellt war, ist nicht bekannt. Die Taktmessung seit V0.22 wurde gebaut, um genau das zu klären.

## 11. Der Beweis mit echtem Kopierschutz

Ein Nachbau der Prüfung beweist nur, dass die Regel richtig verstanden wurde. Deshalb wurde am 26.12. mit Images der Originaldisketten getestet, alles in VICE:

1. **geoPublish 1.0:** Auf der Diskette liegt der echte Prüfcode in Sektor 14/18. Er prüft die Spur, auf der der Kopf gerade steht, also Spur 14. Original bestanden, normale Kopie durchgefallen, reparierte Kopie bestanden.
2. **Unter GEOS 2.0:** Die reparierte Kopie lässt sich installieren und startet. Die unreparierte meldet „geoPublish kann auf dieser Disk nicht installiert werden“.
3. **GEOS-2.0-Systemdiskette:** Die reparierte Kopie bootet, die unreparierte löst einen Reset aus.

Beide Fälle laufen seitdem als [original_test.py](../tests/original_test.py) in jedem Feld der Testmatrix mit. Die Disketten selbst sind urheberrechtlich geschützt und nicht im Repo, siehe [testdata](../testdata/README.md).

Nicht gefunden wurde die Stelle in geoPublish, die den Prüfcode lädt.

## 12. Frühere Programme

Am 25.12. wurde im Netz nach Vorläufern gesucht. Ein Programm, das eine ganze Spur mit echten Daten und GEOS-Lücken live über das normale serielle Kabel schreibt, war nicht darunter. **Das beweist nicht, dass es keines gibt**, vor allem Foren ließen sich nur über Suchmaschinen prüfen.

| Programm | Unterschied |
|---|---|
| GeoCopy, GE64/G64 (1988), GEOSKONVERT 64/128 | Verschieben die Daten von Spur 21 auf andere Spuren und schreiben dort nur Füllsektoren mit den Lücken |
| Burst Nibbler | Braucht ein Parallelkabel |
| Maverick RAMBoard Nibbler | Braucht eine RAM-Erweiterung im Laufwerk |
| nibtools | Braucht einen PC und passende Hardware |
| nibconv67 (ZAK256), nibconv+, g64conv | Ergänzen die Lücken nur in Image-Dateien am PC |
| geoHacker, „geos 2.0 hacker“ | Entfernen den Schutz, statt ihn wiederherzustellen |

Die Anleitung von GeoCopy nennt den seriellen Bus „zu langsam zum direkten Übertragen auf die Diskette“. Genau dieses direkte Übertragen macht GEOS GAP REPAIR.

Quellen: [C64-Wiki, GEOS-Kopierschutz](https://www.c64-wiki.de/wiki/GEOS-Kopierschutz) (Grundlage für den Nachbau der Prüfung), [pagetable.com](https://www.pagetable.com/?p=1118).

## 13. Wie der Name entstand

- **spur21.prg:** Arbeitsname der ersten Fassungen.
- **geoTAO21** (24.12.): von „Track At Once“ beim CD-Brennen, dort bleibt der Laser ebenfalls eine ganze Spur lang an. Verworfen, weil `geoXXXX` nach einem Programm klingt, das unter GEOS läuft.
- **GEOS TAIL GAP REPAIR:** treffend, aber mit 20 Zeichen zu lang für einen Dateinamen auf der Diskette.
- **GEOS GAP REPAIR** (24.12.): passt mit 15 Zeichen und sagt, was das Programm tut.
- **GAP PROTO 17** (26.12.): Prototyp für die Spuren 1–17. Der Name blieb, obwohl bald alle 35 Spuren gingen, und ist seit V0.95 Geschichte.
