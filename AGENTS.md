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

## Entscheidungen

- Offene Punkte in `docs/design.md` nicht selbst entscheiden, sondern nachfragen.
- Getroffene Entscheidungen im selben Pull Request in `docs/design.md` eintragen.
- Keine Passwörter, Tokens oder API-Schlüssel committen.
