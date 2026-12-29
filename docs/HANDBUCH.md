# GEOS GAP REPAIR: Handbuch

> Programm und Dokumente sind mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic).

Für Version V0.96

GEOS GAP REPAIR repariert Kopien von GEOS-Disketten. Es schreibt Spuren einer 1541-Diskette so neu, dass auch die Lücken zwischen den Sektoren wieder stimmen. Genau diese Lücken prüft der Kopierschutz von GEOS, und genau sie gehen beim normalen Kopieren verloren.

Du brauchst keinen Umbau und kein Spezialkabel.

**Wenn du nur schnell loslegen willst:** Lies [Bevor du anfängst](#1-bevor-du-anfängst) und [Schnellstart](#2-schnellstart). [Teil 2](#teil-2-die-technik-dahinter) erklärt, wie das Ganze funktioniert. Vorwissen ist dafür nicht nötig.

## Inhalt

**Teil 1: Bedienung**

1. [Bevor du anfängst](#1-bevor-du-anfängst)
2. [Schnellstart](#2-schnellstart)
3. [Das Menü](#3-das-menü)
4. [Spuren selbst auswählen](#4-spuren-selbst-auswählen)
5. [Der Bildschirm während der Arbeit](#5-der-bildschirm-während-der-arbeit)
6. [Der Schlussbericht](#6-der-schlussbericht)
7. [Fehlermeldungen und was hilft](#7-fehlermeldungen-und-was-hilft)
8. [Häufige Fragen](#8-häufige-fragen)

**Teil 2: Die Technik dahinter**

9. [Wie Daten auf der Diskette liegen](#9-wie-daten-auf-der-diskette-liegen)
10. [Der Trick mit den Lücken](#10-der-trick-mit-den-lücken)
11. [Warum die ganze Spur auf einmal?](#11-warum-die-ganze-spur-auf-einmal)
12. [Das Wettrennen gegen die Diskette](#12-das-wettrennen-gegen-die-diskette)
13. [Zwei Uhren, die nicht gleich gehen](#13-zwei-uhren-die-nicht-gleich-gehen)
14. [Der Laufwerkstest](#14-der-laufwerkstest)
15. [Der Abgleich](#15-der-abgleich)
16. [Was mit einer Spur passiert](#16-was-mit-einer-spur-passiert)
17. [Der Schnelllader](#17-der-schnelllader)
18. [Grenzen](#18-grenzen)
19. [Kleines Lexikon](#19-kleines-lexikon)

# Teil 1: Bedienung

## 1. Bevor du anfängst

> **Nimm nie das Original.** Das Programm überschreibt die gewählten Spuren auf der Diskette, die im Laufwerk liegt. Arbeite immer mit einer Kopie.

**Diese Version ist auf echter Hardware noch nicht bestätigt.** Dort gelaufen ist bisher ein früherer Prototyp (V0.04) auf einem C64 mit 1541. V0.96 ist nur im Emulator VICE getestet. Nimm deshalb Kopien, die du notfalls neu machen kannst.

**Das brauchst du:**

| | |
|---|---|
| Rechner | C64 in PAL-Ausführung oder C128 im C64-Modus (beim Einschalten die Taste C= halten) |
| Laufwerk | 1541, 1541-II oder 1571 als Gerät **8** |
| Kabel | das normale serielle Kabel |
| Diskette | eine Kopie, nicht schreibgeschützt |

**Vorher erledigen:**

- Alle anderen Geräte vom seriellen Bus abziehen, auch Drucker und zweites Laufwerk.
- Die Kopie mit einem gewöhnlichen Kopierprogramm anlegen. GEOS GAP REPAIR kopiert nicht von einer Diskette auf eine andere, es bessert eine fertige Kopie nach.
- Falls JiffyDOS eingebaut ist: während des Laufs nicht umschalten.

## 2. Schnellstart

So reparierst du die Kopie einer GEOS-Systemdiskette:

1. Programm laden und starten:
   ```
   LOAD"GEOS GAP REPAIR",8
   RUN
   ```
2. **F1** drücken. Das Programm prüft das Laufwerk, der Bildschirm wird dabei kurz dunkel.
3. **Die Programmdiskette herausnehmen und die Kopie einlegen.** Sonst wird die Programmdiskette bearbeitet.
4. **RETURN** drücken und etwa eine Minute warten.
5. Steht am Ende `Fertig` und `1 Spur repariert`, ist die Kopie bereit. Probiere aus, ob GEOS davon startet.

Schalte während der Arbeit nichts aus und nimm die Diskette nicht heraus.

## 3. Das Menü

| Taste | Was sie macht | Wann du sie brauchst |
|---|---|---|
| **F1** | repariert nur Spur 21 | GEOS-Systemdiskette. GEOS 2.0 prüft beim Start diese Spur. |
| **F3** | repariert alle 35 Spuren | wenn du nicht weißt, welche Spur geprüft wird. Dauert etwa 15 Minuten. |
| **F5** | du wählst die Spuren selbst | wenn du die Spur kennst, zum Beispiel 14 bei geoPublish 1.0 |
| **F7** | Zahl der Versuche bei Fehlern, 1 bis 9 | 3 ist voreingestellt und reicht normalerweise |
| **STOP** | beendet das Programm | |

F1, F3 und F5 arbeiten genau gleich. Sie unterscheiden sich nur darin, welche Spuren an die Reihe kommen.

Unten im Menü blinkt der Hinweis, dass das Programm mit KI-Hilfe erstellt wurde. Er ist keine Fehlermeldung.

Nach der Wahl folgt bei allen dreien derselbe Bildschirm:

```
GEOS GAP REPAIR V0.96

Laufwerk 8 wird geprueft ...         ok

KOPIE einlegen, nie das Original!
Sie wird neu beschrieben.

1 Spur, etwa 1 min

RETURN = Start, STOP = Menue
```

Für die Prüfung muss noch keine Diskette eingelegt sein. Bis du RETURN drückst, wird nichts geschrieben.

## 4. Spuren selbst auswählen

Mit F5 siehst du alle 35 Spuren als Karte. Die Spurnummer liest du von oben nach unten: `2` über `1` ist Spur 21.

```
GEOS GAP REPAIR V0.96   Spuren waehlen
┌Spuren───────────┬───────┬──────┬─────┐
│Zone1            │Zone2  │Zone3 │Zone4│
│         11111111│1122222│222223│33333│
│12345678901234567│8901234│567890│12345│
│-----------------│---X---│------│-----│
├─────────────────┴───────┴──────┴─────┤
│ - nicht gewaehlt    X wird bearbeitet│
```

| Taste | Wirkung |
|---|---|
| **Cursor links/rechts** | zu einer anderen Spur, das Feld blinkt |
| **Leertaste** | Spur auswählen oder wieder abwählen |
| **RETURN** | weiter mit den gewählten Spuren |
| **STOP** | zurück zum Menü |

Unter der Karte stehen die Werte der Spur, auf der du gerade stehst, und die geschätzte Dauer. Ist nichts gewählt, passiert bei RETURN nichts. Deine Auswahl bleibt erhalten, bis du das Programm beendest.

## 5. Der Bildschirm während der Arbeit

```
GEOS GAP REPAIR V0.96   1 Spur
┌Spuren───────────┬───────┬──────┬─────┐
│Zone1            │Zone2  │Zone3 │Zone4│
│         11111111│1122222│222223│33333│
│12345678901234567│8901234│567890│12345│
│                 │   *   │      │     │
├─────────────────┴───────┴──────┴─────┤
│.offen *laeuft +gut -unlesbar XFehler │
├Zone 2──────┬──────────────────────┬──┤
│Abgleich    │Verbindung gut bei 0  │ok│
├────────────┴──────────────────────┴──┤
│Lage-4  -3  -2  -1 [ 0] +1  +2  +3  +4│
│     x   x   x gut gut gut   x   x   x│
│19 Sektoren,28 Takte/Byte,Schnelllader│
├Spur 21─────┬──────────────────────┬──┤
│ Lesen      │...................   │ok│
│ Umwandeln  │Daten in GCR-Format   │ok│
│ Schreiben  │                      │  │
│ GEOS-Test  │                      │  │
│ Vergleichen│                      │  │
└────────────┴──────────────────────┴──┘
STOP = anhalten     noch etwa 1 min
```

**Oben, die Karte:** ein Zeichen je Spur. Die laufende Spur und ihre Zone sind gelb.

| Zeichen | Bedeutung |
|---|---|
| leer | nicht ausgewählt |
| `.` | kommt noch |
| `*` | läuft gerade |
| `+` | repariert und geprüft |
| `-` | nicht lesbar, wurde deshalb nicht verändert |
| `X` | Fehler beim Schreiben, Spur ist beschädigt |

**Mitte, der Abgleich:** Das Programm stellt sich auf dein Laufwerk ein. Ein paar `x` sind hier **völlig normal**, bei einem gesunden Aufbau sind oft nur drei Lagen gut. Die gewählte Lage steht in eckigen Klammern.

- `Verbindung gut`: alles in Ordnung.
- `Verbindung knapp`: Das Programm schreibt, hat aber wenig Reserve. Prüfe vor dem nächsten Lauf Kabel und angeschlossene Geräte.

**Infozeile:** Zahl der Sektoren auf dieser Spur, Zeit je Byte beim Schreiben und die benutzte Leseroutine. Klappt der `Schnelllader` nicht, wechselt das Programm zum langsameren `DOS-Lader`. Für das Ergebnis macht das keinen Unterschied.

**Unten, die fünf Schritte:** Hinter jedem erledigten Schritt steht `ok`. Beim Lesen und Vergleichen erscheint ein Punkt je Sektor.

**Dass der Bildschirm beim Abgleich und beim Schreiben dunkel wird, ist Absicht.** Der C64 braucht dann seine ganze Zeit für die Übertragung.

**STOP** hält nicht sofort an, sondern macht die laufende Spur erst fertig. So bleibt keine halb geschriebene Spur zurück. Halte die Taste etwas länger oder drücke sie noch einmal, falls die gelbe Meldung `Halt nach dieser Spur ...` nicht erscheint.

## 6. Der Schlussbericht

```
├Abgleich──────────────────────────────┤
│Lage -4 -3 -2 -1  0 +1 +2 +3 +4       │
│Zone1 -  -  -  -  -  -  -  -  -    -  │
│Zone2 x  x  x  ✓ [✓] ✓  x  x  x   gut │
│Zone3 -  -  -  -  -  -  -  -  -    -  │
│Zone4 -  -  -  -  -  -  -  -  -    -  │
└──────────────────────────────────────┘
Fertig
1 Spur repariert
   RETURN = Menue
```

Zonen mit Strichen wurden nicht gebraucht. Darunter können weitere Zeilen stehen:

| Zeile | Bedeutung |
|---|---|
| `Fertig` / `Angehalten` | alle Spuren abgearbeitet / vorher angehalten |
| `… repariert` | geschrieben, Lücken geprüft, Daten verglichen |
| `… noch offen` | nicht bearbeitet, weil der Lauf angehalten wurde |
| `Unlesbar, nicht verändert: 5 12` | diese Spuren ließen sich nicht lesen und sind so geblieben, wie sie waren |
| `FEHLER, Spur beschädigt: 7` | diese Spur ist nicht in Ordnung. Lege eine neue Kopie an und fange damit neu an. |

## 7. Fehlermeldungen und was hilft

Nach einer Meldung geht es mit **RETURN** noch einmal weiter. **STOP** beendet den Lauf und führt zum Schlussbericht, beim Laufwerkstest zurück ins Menü.

**Wichtig bei einem Schreibfehler:** Lass den C64 an und drücke RETURN. Die Daten der Spur sind noch im Speicher, ein neuer Versuch kann sie retten. Schaltest du aus oder drückst STOP, sind sie weg.

| Meldung | Was los ist | Was hilft |
|---|---|---|
| `Laufwerk antwortet nicht` | Das Laufwerk führt das Testprogramm nicht aus. | Laufwerk aus- und einschalten, **erst danach** RETURN. Sonst kann der C64 hängen bleiben. |
| `Laufwerkstakt nicht 1 MHz` | Das Laufwerk läuft zu schnell oder zu langsam, meist wegen eines Speeders oder eines anderen DOS. | Speeder abschalten oder das normale 1541-DOS einstellen. |
| `Übertragung zu unsicher` | Der Abgleich fand keine sichere Einstellung. Auf die laufende Spur wurde nichts geschrieben. | Andere Geräte und Module abziehen, Kabel tauschen. Ein NTSC-C64 geht nicht. |
| `Spur nicht lesbar` | Laufwerk oder Diskette fehlt. | Laufwerk 8 eingeschaltet? Diskette eingelegt, Hebel geschlossen? |
| `Nichts geschrieben` | Schreibschutz, oder Spur 18 ist nicht lesbar. | Schreibschutz entfernen, Diskette prüfen. |
| `Spur ist unvollständig` | Die Übertragung riss beim Schreiben ab. | RETURN |
| `Lücken falsch` | Der GEOS-Test fand falsche Byte in den Lücken. | RETURN. Kommt es immer wieder, andere Diskette und anderes Laufwerk versuchen. |
| `Daten stimmen nicht` | Beim Vergleichen kam etwas anderes zurück. | RETURN, sonst andere Diskette |

Bei den letzten drei Meldungen versucht es das Programm zuerst selbst noch einmal, so oft wie unter F7 eingestellt.

## 8. Häufige Fragen

**Kann ich gleich das Original reparieren, wenn es defekt ist?**
Nein. Lege immer zuerst eine Kopie an. Was nicht mehr lesbar ist, kann das Programm nicht wiederherstellen. Es repariert Lücken, keine verlorenen Daten.

**Ändern sich meine Dateien?**
Der Inhalt der Sektoren bleibt gleich. Das Programm liest ihn, schreibt ihn zurück und vergleicht am Ende. Auch die ID der Diskette bleibt erhalten.

**Darf ich die reparierte Diskette weiter kopieren?**
Ja, aber ein normales Kopierprogramm überträgt die Lücken wieder nicht. Die neue Kopie musst du erneut reparieren. Das Gleiche gilt für D64-Dateien, sie können Lücken gar nicht speichern.

**Darf ich auf die reparierte Diskette speichern?**
Ja. Schreibt das DOS dabei aber auf die geprüfte Spur, gehen die Lücken um den betroffenen Sektor verloren. Dann reparierst du die Spur noch einmal.

**Hilft das bei jedem Kopierschutz?**
Nein, nur bei dem mit den GEOS-Lücken. In VICE ausprobiert sind die Systemdiskette von GEOS 2.0 (deutsch, Spur 21) und geoPublish 1.0 (Spur 14). In beiden Fällen fiel die normale Kopie durch, und die reparierte lief.

**Ich habe noch GEOS GAP REPAIR V0.91. Was ist anders?**
V0.91 konnte nur Spur 21, dafür mit getrennter Quell- und Zieldiskette. Die neue Fassung kann alle 35 Spuren, stellt sich auf dein Laufwerk ein und arbeitet mit einer einzigen Diskette, der Kopie.

# Teil 2: Die Technik dahinter

## 9. Wie Daten auf der Diskette liegen

Eine 1541-Diskette hat 35 **Spuren**, das sind Ringe um die Mitte. Spur 1 liegt ganz außen. Jede Spur ist in **Sektoren** zu je 256 Byte geteilt. Der äußere Ring ist länger, deshalb passt dort mehr hin:

| Zone | Spuren | Sektoren je Spur | Zeit für ein Byte |
|---|---|---|---|
| 1 | 1–17 | 21 | 26 µs |
| 2 | 18–24 | 19 | 28 µs |
| 3 | 25–30 | 18 | 30 µs |
| 4 | 31–35 | 17 | 32 µs |

Eine Mikrosekunde (µs) ist eine Millionstelsekunde. In dieser Zeit schafft der Prozessor der 1541 genau einen **Takt**, deshalb steht im Programm `26 Takte/Byte`.

Auf der Spur gibt es keine Markierung für den Anfang. Das Laufwerk sieht nur einen endlosen Strom von Bits und muss sich darin zurechtfinden. Deshalb ist jeder Sektor so verpackt:

```
┌──────┬────────┬───────┬──────┬────────────┬───────┐
│ Sync │ Header │ Lücke │ Sync │ Datenblock │ Lücke │  dann der nächste Sektor
└──────┴────────┴───────┴──────┴────────────┴───────┘
```

- **Sync** ist eine lange Folge von Einsen. Sie sagt dem Laufwerk: Hier fängt etwas an.
- **Header** ist das Namensschild: Spur, Sektor und ID der Diskette.
- **Datenblock** enthält deine 256 Byte und eine Prüfsumme.
- **Lücken** sind Abstand. Das Laufwerk braucht dort Zeit zum Umschalten.

**Warum GCR?** Folgen im Magnetfeld zu viele Nullen aufeinander, verliert das Laufwerk den Takt. Zu viele Einsen hält es für einen Sync. Deshalb macht der **GCR-Code** aus je 4 Bit 5 Bit, und zwar so, dass beides nicht vorkommt. Aus 4 Byte werden also 5. Diese Umrechnung ist der Schritt `Umwandeln`.

## 10. Der Trick mit den Lücken

Beim normalen Lesen interessiert sich niemand für die Lücken. Das DOS überspringt sie, und Kopierprogramme übertragen nur die Daten.

Das nutzt GEOS als Kopierschutz. Auf der Originaldiskette stehen in den Lücken besondere Byte:

```
normale Lücke:   55 55 55 55 55 55 55 55 55
GEOS-Lücke:      55 55 55 55 55 67 55 55 67  │ Sync
                                          └─ das letzte Byte ist immer 67
```

Die Regel lautet: In der Lücke stehen nur die Werte `$55` und `$67`, und direkt vor dem Sync steht `$67`. GEOS liest beim Start die ganze Spur 21 mit einem eigenen Programm im Laufwerk und schaut sich die Lücken an. Bei einer gewöhnlichen Kopie steht vor dem Sync nur `$55`. Damit ist sie erkannt.

GEOS GAP REPAIR kennt diese Regel und schreibt die richtigen Lücken selbst. Es muss sie also nicht vom Original lesen. Deshalb genügt dir eine ganz normale Kopie als Ausgangspunkt.

## 11. Warum die ganze Spur auf einmal?

Wenn das DOS einen Sektor speichert, schaltet es den Schreibkopf mitten auf der Spur ein und wieder aus. An diesen Stellen bleiben kleine Nahtstellen mit unberechenbaren Bits zurück, und sie liegen ausgerechnet in den Lücken.

Sauber wird es nur, wenn der Kopf **einmal** eingeschaltet wird, die komplette Spur schreibt und erst dann wieder ausgeht:

```
Kopf an │ erst löschen: überall 55 │ dann alle Sektoren mit ihren Lücken │ Kopf aus
        └── mehr als 1 Umdrehung ──┴────────── knapp 1 Umdrehung ────────┘
```

Eine Umdrehung dauert 0,2 Sekunden. Bei Spur 21 ist der Kopf insgesamt etwa eine halbe Sekunde an.

Zuerst wird alles Alte gelöscht. Dadurch darf die neue Spur ruhig ein kleines Stück kürzer sein als eine Umdrehung: Im Rest steht einfach `$55`, und kein alter Sektor schaut mehr hervor. Kleine Abweichungen der Motordrehzahl stören deshalb nicht.

## 12. Das Wettrennen gegen die Diskette

Jetzt kommt das eigentliche Problem. **Die 1541 hat nur 2 KB Speicher.** Eine fertige Spur 21 ist mit Syncs, Headern und Lücken aber knapp 7 KB groß. Sie passt nicht hinein.

Anhalten geht auch nicht, denn die Diskette dreht sich weiter. Der C64 muss die Daten also **während des Schreibens** nachliefern, und zwar über ein Kabel, das für seine Langsamkeit bekannt ist.

Wie knapp das ist, zeigt die Rechnung für ein einziges Byte:

| | Takte |
|---|---|
| Zeit, bis das nächste Byte auf die Diskette muss (Spur 1–17) | 26 |
| Zeit, um ein Byte vom Kabel zu holen und zu schreiben | 30 |

Es fehlen 4 Takte bei jedem Byte. Das Programm löst das mit drei Ideen:

**Zwei Leitungen gleichzeitig.** Normalerweise überträgt der serielle Bus ein Bit nach dem anderen. Hier tragen beide Leitungen, CLK und DATA, gleichzeitig ein Bit. Ein Byte ist nach vier Schritten da.

**Ein Vorrat im Laufwerk.** Jedes fünfte Byte wird schon vorher in den Speicher der 1541 gelegt. Es kostet beim Schreiben nur 8 Takte, und die gesparte Zeit reicht für die vier anderen:

```
live  live  live  live  Vorrat │ live  live  live  live  Vorrat │ ...
```

Bei Spur 21 liegen so etwa 1,2 KB im Laufwerk bereit, rund 4,9 KB kommen live über das Kabel.

**Keine Rückfragen.** Für ein „Angekommen?“ und „Ja!“ ist keine Zeit. Der C64 legt die Bits einfach zum richtigen Zeitpunkt auf die Leitung, und das Laufwerk greift genau dann zu. Beide arbeiten blind nach der Uhr.

Syncs, Header und Lücken erzeugt das Laufwerk selbst. In dieser Zeit kann sich der C64 auf den nächsten Sektor vorbereiten.

## 13. Zwei Uhren, die nicht gleich gehen

Blind nach der Uhr zu arbeiten klappt nur, wenn beide Uhren gleich gehen. Das tun sie nicht:

| | Takte pro Sekunde |
|---|---|
| 1541 | 1.000.000 |
| C64 (PAL) | 985.248 |

Der C64 ist also etwa 1,5 % langsamer. Schon nach einem Sektor auf Spur 21 läge er rund 134 Takte zurück. Erlaubt sind je nach Zone nur etwa 1 bis 2,5 Takte Abweichung.

**Lösung 1: ein Fahrplan.** Für jede Übertragung in einem Sektor ist vorausberechnet, in welchem Takt sie stattfinden muss. Der C64 baut sich daraus vor dem Schreiben ein maßgeschneidertes Sendeprogramm von 6 bis 7 KB, für jede Zone ein eigenes. Es enthält keine Schleifen, sondern jeden Schritt einzeln hintereinander. Nur so lässt sich überall genau der richtige Zeitpunkt treffen.

**Lösung 2: bei jedem Sektor neu stellen.** Vor jedem Datenblock gibt das Laufwerk mehrere kurze Signale. Der C64 beobachtet sie und stellt sich danach ein, auf ungefähr einen Takt genau. Kleine Fehler können sich so nie über mehrere Sektoren aufsummieren.

Das ist wie bei zwei Leuten, deren Armbanduhren verschieden schnell gehen: Sie kennen den Unterschied und rechnen ihn ein, und zusätzlich vergleichen sie vor jeder Verabredung kurz die Zeit.

## 14. Der Laufwerkstest

Das alles setzt voraus, dass die 1541 wirklich mit 1 MHz läuft. Manche Erweiterungen machen sie schneller. Für das normale Laden ist das schön, für einen exakten Fahrplan nicht.

Deshalb misst das Programm nach, bevor du überhaupt eine Diskette einlegst. Das Laufwerk bekommt eine Aufgabe, deren Dauer genau bekannt ist, und hält so lange eine Leitung fest. Der C64 stoppt die Zeit. Gemessen wird zweimal: einmal beim reinen Rechnen und einmal beim Zugriff auf den Bus.

| Ergebnis | Folge |
|---|---|
| zwischen 0,990 und 1,010 MHz | weiter |
| außerhalb | `Laufwerkstakt nicht 1 MHz` mit den gemessenen Werten |
| keine Antwort | `Laufwerk antwortet nicht` |

Dieselbe Messung läuft vor jedem Abgleich noch einmal, falls inzwischen jemand etwas umgestellt hat.

**Für Neugierige:** Nach dem Programmende zeigt dieser Befehl in BASIC die gemessenen Werte in kHz.

```
PRINT PEEK(749)+256*PEEK(750), PEEK(751)+256*PEEK(752)
```

Bei einem normalen Laufwerk steht dort zweimal ungefähr 1000.

## 15. Der Abgleich

Auch zwei gesunde Geräte passen nie auf den Takt genau zusammen. Quarze weichen leicht voneinander ab, Bauteile und Kabel verzögern die Signale unterschiedlich. Der Laufwerkstest ist dafür zu grob, deshalb folgt eine feinere Probe.

Das Programm macht eine **Generalprobe mit ausgeschaltetem Schreibkopf**. Es läuft derselbe getaktete Ablauf wie beim Schreiben, nur landen die Daten im Speicher statt auf der Diskette. Dort lässt sich nachsehen, ob jedes Byte richtig angekommen ist.

Diese Probe läuft neunmal. Jedes Mal sendet der C64 ein wenig früher oder später:

```
Lage  -4  -3  -2  -1   0  +1  +2  +3  +4
       x   x   x  gut gut gut  x   x   x
                       ▲
             die Mitte ist am sichersten
```

Danach nimmt das Programm die **Mitte** des guten Bereichs. Dort ist nach beiden Seiten am meisten Platz, wenn sich später noch etwas verschiebt. Diese Einstellung wird zur Sicherheit noch viermal geprüft.

Sind nicht mindestens zwei Lagen nebeneinander gut, bricht das Programm ab. Im Test führte eine einzige gute Lage nämlich zu einer schlechten Spur.

Jede Zone hat einen anderen Fahrplan, deshalb gibt es bei jedem Zonenwechsel einen neuen Abgleich. Er dauert etwa 6 bis 9 Sekunden.

## 16. Was mit einer Spur passiert

1. **Lesen.** Alle Sektoren der Spur kommen in den C64. Stimmt eine Prüfsumme nicht, wird erneut gelesen. Bleibt die Spur unlesbar, rührt das Programm sie nicht an.
2. **Umwandeln.** Der C64 übersetzt die Daten in den GCR-Code und teilt sie auf: jedes fünfte Byte für den Vorrat, der Rest fertig sortiert zum Senden.
3. **Schreiben.** Das Laufwerk prüft den Schreibschutz, liest die ID und fährt zur Spur. Dann geht der Kopf an und löscht, während der Vorrat übertragen wird. Danach folgen alle Sektoren ohne Pause. Zum Schluss geht der Kopf aus, und das Laufwerk startet sich neu.
4. **GEOS-Test.** Ein Nachbau der GEOS-Prüfung kontrolliert die Lücken auf der neuen Spur. Bei Spur 21 sind das 37 Lücken, jede muss stimmen.
5. **Vergleichen.** Die Spur wird noch einmal gelesen und mit den Daten im Speicher verglichen.

Erst wenn beide Prüfungen bestanden sind, bekommt die Spur ihr `+`.

**Der heikle Moment** liegt zwischen Schritt 3 und 5: Die alte Spur ist gelöscht, und die Daten stehen nur im C64, bis die neue Spur geprüft ist. Deshalb darfst du währenddessen nichts ausschalten.

## 17. Der Schnelllader

Zum Lesen und Vergleichen hat das Programm einen eigenen Schnelllader. Er arbeitet ganz anders als die Übertragung beim Schreiben:

| | Schreiben | Schnelllader |
|---|---|---|
| Rückmeldung | keine | nach jedem einzelnen Bit |
| Zeitpunkt | auf den Takt genau | beliebig, einer wartet auf den anderen |
| Warum | Die Diskette wartet nicht. | Beim Lesen in den Speicher ist Zeit genug. |

Durch die Rückmeldung kann nichts verrutschen, auch wenn eine Seite kurz beschäftigt ist.

Beim Vergleichen ist er noch schneller. Dann rechnet das Laufwerk aus jedem Sektor Kontrollsummen aus und schickt nur diese. Sie müssen zu den Daten im C64 passen.

| Dauer je Spur (in VICE gemessen) | Schnelllader | DOS-Lader |
|---|---|---|
| Lesen | 6,5–9 s | 15–18 s |
| Vergleichen | 3–4 s | 14–16 s |

Klappt der Schnelllader nicht, liest das Programm die Spur mit den gewöhnlichen DOS-Befehlen. Nach dem zweiten Mal bleibt es dabei und zeigt `DOS-Lader` an.

## 18. Grenzen

- **Kein NTSC.** Ein NTSC-C64 hat einen anderen Takt, dafür gibt es keinen Fahrplan. Der Abgleich bricht ab, bevor etwas geschrieben wird.
- **Nur Gerät 8.** Bei anderen Gerätenummern liegen im Laufwerk andere Signale an, die die schnelle Übertragung stören würden.
- **Die Drehzahl muss ungefähr stimmen.** In VICE ging es von 294 bis 305 Umdrehungen pro Minute, normal sind 300. Bei stärkeren Abweichungen kann die Spur nicht mehr passen, das melden die Prüfungen am Ende.
- **Laufwerke mit anderem Takt** werden erkannt und abgelehnt. Auf einer 1541 mit MeGALoDOS brach eine frühere Version beim Abgleich ab, die Ursache ist noch offen.
- **Nur Spuren 1 bis 35** im normalen 1541-Format.

Mehr Einzelheiten, bis hin zu Speicheradressen und Taktplänen, stehen in [TECHNIK.md](TECHNIK.md). Den Ablauf kannst du dir in [animation.html](animation.html) im Browser ansehen.

## 19. Kleines Lexikon

| Begriff | Bedeutung |
|---|---|
| **Abgleich** | Probe ohne Schreiben, bei der das Programm den besten Sendezeitpunkt sucht |
| **DOS** | das Betriebssystem im Laufwerk |
| **GCR** | Code, der aus 4 Bit 5 Bit macht, damit das Laufwerk die Daten sicher lesen kann |
| **Header** | Namensschild vor jedem Sektor |
| **ID** | zwei Zeichen, die eine Diskette beim Formatieren bekommt |
| **Lage** | wie viele Takte der C64 früher oder später sendet |
| **Lücke** | Abstand zwischen den Teilen einer Spur, hier sitzt der GEOS-Kopierschutz |
| **Sektor** | 256 Byte, die kleinste Einheit auf der Diskette |
| **Spur** | ein Ring auf der Diskette |
| **Sync** | Folge von Einsen, an der das Laufwerk einen Anfang erkennt |
| **Takt** | kleinster Zeitschritt eines Prozessors, in der 1541 eine Millionstelsekunde |
| **Zone** | Gruppe von Spuren mit gleich vielen Sektoren |
| `$55`, `$67` | Zahlen in Hexadezimalschreibweise, dezimal 85 und 103 |
