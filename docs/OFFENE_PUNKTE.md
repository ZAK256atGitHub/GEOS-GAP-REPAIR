# Offene Punkte

> Programm und Dokumente sind mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic).

Stand: V0.96, 29.12.2026

## Bis V1.0

V1.0 gibt es erst, wenn das Programm auf echter Hardware bestätigt ist.

- [ ] V0.96 auf einem C64 mit 1541 testen: F1, F3 und F5, mit einer Kopie der GEOS-Systemdiskette. Alles ab V0.05 (Abgleich, Menü, Schnelllader, Laufwerkstest) lief bisher nur in VICE.
- [ ] Dasselbe mit 1541-II, 1571 und C128 im C64-Modus
- [ ] Die beiden ungeklärten Geräte (unten)
- [ ] Eine reparierte GEOS-Diskette auf echter Hardware booten

## Ungeklärte Geräte

**C128DCR mit JiffyDOS, C64-Modus.** V0.91 meldet bei mehreren Versuchen `1 von 37 Lücken`, `Lücken falsch`. In VICE entsteht diese Meldung, wenn die Übertragung um 2 oder mehr Takte verschoben ist. Der Verdacht fällt deshalb auf die Übertragung, bewiesen ist das nicht. In VICE lief C128 mit 1571CR und JiffyDOS fehlerfrei.
Nächster Schritt: V0.96 mit F1 auf demselben Gerät. V0.91 hatte noch keinen Abgleich.

**1541 mit MeGALoDOS.** Der Prototyp V0.07 fand im Abgleich keine gute Lage und brach ab, geschrieben wurde nichts. Welches DOS eingestellt war, ist nicht bekannt. Verdacht: ein DOS, das mit 2 MHz läuft. Bewiesen ist das nicht, VICE bildet MeGALoDOS nicht nach.
Nächster Schritt: V0.96 zeigt schon vor dem Einlegen der Diskette, ob der Takt falsch ist oder das Laufwerk nicht antwortet. Erst mit dem bisherigen DOS versuchen, dann mit `1541 CBM DOS (internes ROM der Floppy)`.

**Was ein Bericht enthalten sollte:** Rechner, Laufwerk, ROMs, Spur, Meldung, Foto des Bildschirms und nach dem Programmende diese Werte:

```
PRINT PEEK(681)-4, PEEK(682)
PRINT PEEK(748), PEEK(749)+256*PEEK(750), PEEK(751)+256*PEEK(752)
```

Bedeutung: [TECHNIK.md, Abschnitt 16](TECHNIK.md#16-fehlercodes-und-peeks).

## Ideen

- [ ] Englische Bildschirmtexte. Alle Texte stehen in `src/texte.py`. Im Speicher sind im Programm 638 Byte und bei den Texten rund 900 Byte frei, zwei Sprachen in einem Programm passen deshalb nicht ohne Weiteres.
- [ ] Zeit für GCR-Wandlung und Vorpuffern messen. Das Vorpuffern läuft bitweise und ist nicht optimiert.
- [ ] Getrennte Quell- und Zieldiskette. Das konnte V0.91 und entfiel mit V0.18 zugunsten eines einfachen Ablaufs.
- [ ] NTSC bräuchte eigene Fahrpläne für den C64.
