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

```bash
godot --path .
```

---

## 🖥️ Steuerung & Fenster-/Vollbildmodus

- **Fliegen:** `Leertaste`, `W`, `Pfeil hoch`, linke Maustaste oder Touch halten; loslassen zum Fallen
- **Neustart:** `R`
- **Pause:** `Esc`
- **Vollbild ↔ Fenstermodus:** `F11` oder `Alt + Enter`

Der `ScreenModeController` merkt sich beim Wechsel in den Vollbildmodus automatisch die vorherige Fenstergröße (Standard: `1280x720`) und Position und stellt diese beim Zurückwechseln sauber wieder her.

---

## 🏗️ Projektstruktur

```text
GoodLand/
├── assets/
│   ├── audio/                    # Soundeffekte & Musik (.gitkeep)
│   ├── fonts/                    # Schriftarten (.gitkeep)
│   ├── materials/                # Materialien & Shader (.gitkeep)
│   └── sprites/                  # 2D-Texturen & Sprites (.gitkeep)
├── scenes/
│   ├── main.tscn                 # Hauptszene (2D)
│   ├── player.tscn               # Eine Spielfigur (auch jeder Klon)
│   ├── clone_pickup.tscn         # Einsammelbare Klone
│   ├── power_up_pickup.tscn      # Power-up für Größe oder Tempo
│   └── test_course.tscn          # Teststrecke aus einfachen Formen
├── scripts/
│   ├── main.gd                   # Ablauf eines Versuchs & HUD
│   ├── core/
│   │   ├── game_state.gd         # Entkoppelte Spiellogik (RefCounted)
│   │   ├── game_manager.gd       # Zentrales Autoload (Pause, Punkte)
│   │   └── screen_mode_controller.gd # F11 / Alt+Enter Vollbild-Toggle
│   └── gameplay/
│       ├── swarm.gd              # Alle lebenden Figuren als Schwarm
│       ├── swarm_model.gd        # Reine Abstandsberechnung (testbar)
│       ├── pickup.gd             # Gemeinsame Basis zum Einsammeln
│       ├── clone_pickup.gd       # Platzhalter zum Einsammeln von Klonen
│       ├── power_up_pickup.gd    # Platzhalter für Power-ups
│       ├── power_up_state.gd     # Reine Größen- und Tempostufen (testbar)
│       ├── player_controller.gd  # Spielfigur: Eingabe & Platzhaltergrafik
│       ├── flight_model.gd       # Reine Flugphysik (testbar)
│       ├── flight_settings.gd    # Einstellbare Flugwerte
│       └── terrain_block.gd      # Platzhalter-Hindernis
├── tests/
│   ├── run_tests.gd              # Headless-SceneTree-Testrunner
│   ├── test_game_state.gd        # Unit-Tests für GameState
│   ├── test_flight.gd            # Unit-Tests für Flug & Kamera
│   ├── test_swarm.gd             # Unit-Tests für den Schwarm
│   └── test_power_ups.gd         # Unit-Tests für Power-ups
├── docs/
│   └── PLAN.md                   # Projektplan in vier Schritten
├── .editorconfig                 # Einrückungs- und Zeilenendungs-Standards
├── .gitattributes                # LF-Zeilenenden & Git-LFS-Regeln
├── .gitignore                    # Godot-Ignores (.godot/, builds/, etc.)
├── icon.svg                      # Projekt-Icon
└── project.godot                 # Godot-4-Projektkonfiguration
```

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
