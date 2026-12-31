# GoodLand

![Version](https://img.shields.io/badge/version-0.2.0-blue?style=flat)

A Godot adaptation of the mobile game Badland.

---

## 🎮 Projektübersicht

- **Engine:** Godot 4.4 (`config_version=5`)
- **Skriptsprache:** GDScript (statisch typisiert)- **Dimension:** 2D
- **Renderer:** Forward+ (Desktop Vulkan / D3D12 / Metal)- **Tests:** Eingebauter Headless-SceneTree-Testrunner (`tests/run_tests.gd`)
---

## 🚀 Schnellstart

### Im Godot Editor öffnen

```bash
godot --editor --path .
```

Oder im Godot Project Manager auf **Importieren** klicken und die Datei `project.godot` auswählen.

### Direkt starten

Nach dem ersten Klonen und nach jedem Branch-Wechsel mit neuen Skripten einmal importieren, sonst kennt Godot die Klassen nicht:

```bash
godot --path . --import
godot --path .
```

---

## 🐾 Spielprinzip

Ein Schwarm kleiner Flieger muss durch acht Level ins Licht. Gelbe Kugeln bringen Klone, lila Kugeln ändern die Größe, rote das Tempo. Sägen, Dornen, Stampfer, Mühlen und Wind stehen im Weg. Wer zurückbleibt, ist verloren. An Laternen geht es nach einem Fehlschlag weiter. Je mehr Klone das Ziel erreichen, desto mehr Sterne gibt es.

Fortschritt und Einstellungen liegen in `user://save.cfg`. Alle Grafiken und Sounds entstehen im Code, es gibt keine Bild- oder Audiodateien.

---

## 🖥️ Steuerung & Fenster-/Vollbildmodus

- **Fliegen:** `Leertaste`, `W`, `Pfeil hoch`, linke Maustaste, Touch oder Gamepad `A` halten; loslassen zum Fallen
- **Ab letztem Checkpoint:** `R` oder Gamepad `Zurück`
- **Pause:** `Esc`, Gamepad `Start` oder der Knopf oben rechts
- **Vollbild ↔ Fenstermodus:** `F11` oder `Alt + Enter`

Der `ScreenModeController` merkt sich beim Wechsel in den Vollbildmodus automatisch die vorherige Fenstergröße (Standard: `1280x720`) und Position und stellt diese beim Zurückwechseln sauber wieder her.

---

## 🏗️ Projektstruktur

```text
GoodLand/
├── assets/
│   ├── materials/                # Shader
│   ├── ui_theme.tres             # Aussehen der Menüs
│   └── audio/, fonts/, sprites/  # Noch leer (.gitkeep)
├── scenes/
│   ├── main.tscn                 # Hauptmenü (Startszene)
│   ├── run.tscn                  # Spielablauf, lädt das gewählte Level
│   ├── levels/                   # level_01.tscn bis level_08.tscn
│   ├── objects/                  # Figur, Pickups, Fallen, Checkpoint, Ziel
│   ├── ui/                       # Pause, Ergebnis, Einstellungen, Levelknopf
│   └── visuals/                  # Hintergrund & Atmosphäre
├── scripts/
│   ├── core/                     # Autoloads, Speicherstand, Levelliste, Sounds
│   ├── gameplay/                 # Ablauf, Schwarm, Flugphysik, Fallen, Pickups
│   ├── ui/                       # Menüs
│   ├── visuals/                  # Wald, Partikel, Kamerawackeln
│   └── release.ps1               # Windows-Release bauen und veröffentlichen
├── tests/                        # Headless-Testrunner & Unit-Tests
├── docs/
│   └── PLAN.md                   # Projektplan in vier Schritten
├── .editorconfig                 # Einrückungs- und Zeilenendungs-Standards
├── .gitattributes                # LF-Zeilenenden & Git-LFS-Regeln
├── .gitignore                    # Godot-Ignores (.godot/, builds/, etc.)
├── icon.svg                      # Projekt-Icon
└── project.godot                 # Godot-4-Projektkonfiguration
```

---

## 🗺️ Neues Level anlegen

1. Ein Level aus `scenes/levels/` kopieren und fortlaufend benennen, zum Beispiel `level_09.tscn`.
2. Gelände als `StaticBody2D` mit `terrain_block.gd` und einem `CollisionPolygon2D` bauen, Fallen und Pickups aus `scenes/objects/` hineinziehen.
3. Himmel, Scrolltempo und Sternziele am Wurzelknoten einstellen.
4. Den Titel in `scripts/core/level_catalog.gd` ergänzen. `tests/test_levels.gd` prüft das Level dann mit.

---

## 🧪 Tests ausführen

```bash
godot --headless --path . --script res://tests/run_tests.gd
```

---

## 📦 Git LFS & Git Hooks

- **Git LFS:** Für Binär-Assets (`.png`, `.jpg`, `.webp`, `.ogg`, `.wav`, `.mp3`, `.glb`, `.gltf`, `.blend`, `.fbx`, `.psd`) vorkonfiguriert.
- **Post-Commit Hook:** Synchronisiert SemVer-Versionsbumps automatisch in `project.godot` (`config/version="X.Y.Z"`).
- **Pre-Push Hook:** Führt bei aktivem Test-Gate automatisch den Godot Headless-Testrunner aus.
