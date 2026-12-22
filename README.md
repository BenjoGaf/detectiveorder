# Detective Order

Koop-Detektivspiel für 2 Spieler (Arbeitstitel). Wo Blut liegt, können die Detektive das Geschehen wiedererleben: einer als Täter, einer als Opfer.

- Spielidee und Entscheidungen: [docs/design.md](docs/design.md)
- Story und Fälle: [docs/story/](docs/story/README.md)
- Regeln für die Zusammenarbeit und für die Agenten: [AGENTS.md](AGENTS.md)

## Spiel starten

1. [Godot 4.8](https://godotengine.org/) installieren, auf dem Mac z. B. mit `brew install --cask godot`.
2. In Godot `project.godot` importieren und mit F5 starten (auf dem Mac Cmd+B).

Steuerung: WASD oder Pfeiltasten zum Laufen, Maus zum Umsehen, E zum Benutzen, Esc gibt die Maus frei und zeigt den Knopf zurück ins Menü, ein Klick fängt sie wieder ein.

## Zu zweit spielen

1. Eine Person klickt auf „Spiel hosten“. Oben links steht dann ihre Adresse.
2. Die andere gibt diese Adresse ein und klickt auf „Beitreten“.

Das klappt, wenn beide im selben Netz sind. Über das Internet muss beim Host der UDP-Port 24565 im Router freigegeben sein, und man gibt dessen öffentliche Adresse ein. Fragt die Firewall nach, eingehende Verbindungen für Godot erlauben.

Zum Testen an einem Rechner das Spiel zweimal starten und als Adresse `127.0.0.1` eingeben.
