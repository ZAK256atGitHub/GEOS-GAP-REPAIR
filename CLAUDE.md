# Hinweise für Claude

Antworten an den Entwickler immer auf Deutsch. Vor Änderungen das passende Dokument lesen, nicht alles steht hier.

| Dokument | Inhalt |
|---|---|
| `docs/TECHNIK.md` | Speicherpläne, Protokolle, Taktpläne, Fehlercodes, Tests, Fallstricke, neue Version anlegen |
| `docs/ENTWICKLUNG.md` | alle Fassungen, Probleme, Lösungen, Sackgassen |
| `docs/TESTERGEBNISSE.md` | Messreihen aller Versionen |
| `docs/OFFENE_PUNKTE.md` | was fehlt, ungeklärte Geräte |
| `docs/HANDBUCH.md` | Bedienung |
| `docs/VEROEFFENTLICHEN.md` | Weg auf GitHub |
| `testdata/README.md` | Disketten und ROMs für die Tests |

## Vorgaben des Entwicklers

- Name überall **GEOS GAP REPAIR**, auf dem PC `geos-gap-repair`.
- Keine Umbauten, normales serielles Kabel, normales 1541-Format, ein einziger Schreibvorgang je Spur.
- F1, F3 und F5 haben denselben Ablauf und dieselben Bildschirme. Keine Sonderwege für eine einzelne Spur.
- Überall steht, dass Programm und Dokumente mit KI-Hilfe entstanden sind, auch im C64-Menü und in neuen Dokumenten.
- Abgleich ohne Zahlen wie „3 von 9“ anzeigen, das wirkt wie ein schlechtes Ergebnis.
- V1.0 erst nach Bestätigung auf echter Hardware. Jede Änderung am Programm bekommt eine neue Nummer (nächste: V0.97).

## Regeln

- **Nichts an GitHub senden, kein Repo, kein Tag, kein Release** ohne ausdrücklichen Wunsch. `develop` wird nie gesendet.
- **Datenschutz:** keine Klarnamen, E-Mail-Adressen, Home- oder Sitzungspfade, keine Zitate aus privaten Nachrichten. Tester heißen „ein Tester“. Bilder ohne Metadaten. Vor jedem Commit für die Öffentlichkeit `python3 -m tools.publish check`.
- **Urheberrecht:** GEOS, geoPublish und ROMs nie ins Repo. Disketten liegen in `testdata/lokal/` (von Git ignoriert) und werden nur gelesen. JiffyDOS-ROMs gehören gar nicht in den Projektordner.
- Commits auf `develop`, Nachrichten englisch, Zeiten in UTC (`TZ=UTC`).
- Verdacht und Beweis trennen, besonders bei Berichten von echter Hardware. „In VICE getestet“ nicht als „läuft“ darstellen.
- Zu jeder neuen Version alle Dokumente nachziehen, siehe `docs/TECHNIK.md`, Abschnitt 21.

## Was leicht schiefgeht

- Jede Änderung an `timing.py`, `timed_part`, `drive_code` oder dem Sender verschiebt das Timing: danach alle Tests samt Matrix.
- `setzone` und `getmod` überschreiben Sektordaten, also nur vor dem Lesen aufrufen. Beim Wiederholen einer Spur keinen neuen Abgleich machen.
- `num` ruft das BASIC-ROM auf und ändert `$0D`.
- Speicher ist knapp: 638 Byte im Programm, das Abgleichmodul ist voll.
- D64 speichert keine Lücken, dafür ist ein G64 nötig.
- Höchstens etwa 8 VICE gleichzeitig starten. Die volle Matrix dauert rund 35 Minuten.
