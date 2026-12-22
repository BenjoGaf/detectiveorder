# Regeln für alle Agenten

Zwei Personen entwickeln dieses Spiel gemeinsam, eine mit Claude Code, eine mit Codex. Die Agenten teilen weder Chat noch Gedächtnis: Was der andere wissen muss, steht im Repo.

Diese Datei gilt für beide. `CLAUDE.md` importiert sie nur, Regeln deshalb immer hier ändern.

## Vor jeder Aufgabe

1. `docs/design.md` lesen, bei Story-Themen auch `docs/story/`.
2. Aktuellen Stand von `main` holen und davon einen neuen Branch anlegen.

## Arbeitsablauf

- Pro Aufgabe ein GitHub Issue, ein Branch und ein Pull Request. Aufgaben klein halten.
- Nicht direkt auf `main` pushen. Die andere Person schaut den Pull Request vor dem Merge an.
- Nicht an Dateien arbeiten, die gerade in einem anderen offenen Pull Request geändert werden. Das gilt besonders für Szenen und Grafiken, die sich schlecht zusammenführen lassen.
- Im Pull Request beschreiben, was sich geändert hat und wie man es testet.

## Technik

- Godot **4.8** (Standard-Version, GDScript). Beide benutzen genau diese Version, ein Wechsel wird gemeinsam entschieden.
- Ordner:
  - `game/crime_scene/`: Tatort-Raum, verbindet die Teile miteinander
  - `game/network/`: Verbindung der zwei Spieler (Autoload `Network`)
  - `game/player/`: Ego-Steuerung und Benutzen von Objekten
  - `game/flashback/`: Blutspur und Rückblende
  - `game/ui/`: Startmenü und Anzeige im Spiel
  - `tests/`: automatische Tests
- Benutzbare Objekte liegen auf Physik-Ebene 2 und haben `prompt` und `interact()`, siehe `game/flashback/blood_trace.gd`.
- Jeder Rechner steuert nur den eigenen Spieler. Was der Partner sehen soll, muss per RPC verschickt werden, siehe `game/crime_scene/crime_scene.gd`.
- Namen im Code auf Englisch, Kommentare und Spieltexte auf Deutsch.
- `.uid`- und `.import`-Dateien gehören ins Repo, `.godot/` nicht.

Vor jedem Pull Request testen (der erste Befehl ist nach dem Klonen und bei neuen Dateien nötig):

```bash
godot --headless --path . --import
godot --headless --path . -s tests/test_crime_scene.gd
godot --headless --path . -s tests/test_flashback.gd
godot --headless --path . -s tests/test_multiplayer.gd
godot --headless --path . -s tests/test_join_failed.gd
```

## Entscheidungen

- Offene Punkte in `docs/design.md` nicht selbst entscheiden, sondern nachfragen.
- Getroffene Entscheidungen im selben Pull Request in `docs/design.md` eintragen.
- Keine Passwörter, Tokens oder API-Schlüssel committen.
