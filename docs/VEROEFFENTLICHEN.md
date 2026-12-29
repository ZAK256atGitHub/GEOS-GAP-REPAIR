# Veröffentlichen

> Programm und Dokumente sind mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic).

Das Werkzeug `tools/publish` bringt geprüfte Stände auf GitHub. Es stammt aus dem Schwesterprojekt CMD PartitionScout.

- **`develop`** ist der lokale Arbeitsbranch und wird nie gesendet.
- **`master`** ist öffentlich. Jeder veröffentlichte Stand ist dort genau ein Commit.
- Gesendet wird nur, wenn die Prüfung nichts findet, und nur auf ausdrücklichen Wunsch des Entwicklers.

## Was die Prüfung sucht

`python3 -m tools.publish check` prüft den eingecheckten Stand:

| Fund | Beispiele |
|---|---|
| private Angaben | Home-Pfade, Benutzername, E-Mail-Adressen, eigene Suchbegriffe |
| Schlüssel | GitHub-Token, private Schlüssel |
| verbotene Dateien | Disketten-Images, ROMs, C64-Programme, Archive, alles aus `testdata/lokal/` und `dist/`. Images und Archive werden auch umbenannt erkannt |
| Metadaten in Bildern | Texte, Zeitangaben und EXIF in PNG, EXIF in JPEG |

Verbotene Dateien und Metadaten lassen sich nicht freigeben. PRG und D64 gehören nicht ins Repo, sondern in das Release.

## Einmal einrichten

Die Einstellungen liegen außerhalb des Projekts in `~/.config/geos-gap-repair/publish.toml`:

```toml
[identity]
name = "ZAK256"
email = "NUMMER+KONTO@users.noreply.github.com"

[search]
terms = ["Vorname Nachname", "Wohnort"]
```

Die Suchbegriffe zeigt das Werkzeug nie an, es nennt nur ihre Nummer. Statt der Datei geht auch `--config DATEI`.

## Zum ersten Mal

1. Auf `develop` alles committen, `python3 -m tools.publish check` muss `0 Funde` melden.
2. `python3 -m tools.publish build ZIELORDNER` erzeugt außerhalb des Projekts ein neues Repo mit genau einem Commit, ohne die lokale Vorgeschichte. Es sendet nichts.
3. Auf GitHub ein leeres Repo `GEOS-GAP-REPAIR` anlegen, im `ZIELORDNER` als `origin` eintragen und `master` senden. Die Befehle dafür gibt Schritt 2 aus.
4. Im Arbeitsordner mit dem neuen Repo verbinden:
   ```bash
   git remote add origin https://github.com/ZAK256atGitHub/GEOS-GAP-REPAIR.git
   git fetch origin
   git branch master origin/master
   git merge --allow-unrelated-histories master     # auf develop, der Inhalt ist gleich
   python3 -m tools.publish schutz_einrichten       # verhindert versehentliches Senden
   ```

## Jeder weitere Stand

```bash
python3 -m tools.publish an_GitHub_senden "Short English message"
```

Der Befehl prüft, fragt nach, legt den Stand von `develop` als einen Commit auf `master` und sendet nur `master`.

## Release

1. `VERSION` in `src/texte.py`, die Dokumente und der Release-Text [RELEASE.md](RELEASE.md) stimmen, der Stand ist gesendet und „Checks“ ist grün.
2. `python3 -m tools.publish release_erstellen` setzt den Tag, zum Beispiel `v0.97`, und sendet ihn.
3. Den Rest macht GitHub mit `.github/workflows/release.yml`: prüfen, PRG und D64 bauen, ein Pre-release mit beiden Dateien und dem Text anlegen. Es erscheint erst, wenn alles vollständig ist. Ein schon veröffentlichtes Release wird nie geändert.

**Schlägt der Lauf fehl,** gibt es kein Release. Lag es nur an GitHub, den Lauf unter „Actions“ → „Release“ → „Run workflow“ mit dem Tag neu starten. Ohne Tag gestartet, ist es ein Probebau ohne Release.

**Pre-release:** Alle Releases sind so gekennzeichnet, bis das Programm auf echter Hardware bestätigt ist. Danach `--prerelease` in `release.yml` entfernen. Die Automatik gilt ab dem Tag nach `v0.96`.

## Tests des Werkzeugs

```bash
python3 -m pytest tests/publish
```

Dafür wird `pytest` gebraucht. Die Tests senden nichts, „GitHub“ ist dabei ein Ordner auf dem eigenen Rechner. Auf GitHub laufen dieselben Tests, der Bau und `asm_test.py` bei jedem Stand auf `master`. Die Tests mit VICE brauchen ROMs und bleiben lokal.
