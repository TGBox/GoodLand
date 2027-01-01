# GoodLand

![Version](https://img.shields.io/badge/version-1.0.0-blue?style=flat)

A Godot adaptation of the mobile game Badland.

---

## 🎮 Projektübersicht

Halte eine Taste, um zu fliegen, und bring möglichst viele Klone deines Schwarms durch 50 Level ins Ziel, die nach und nach schwerer werden. Je mehr ankommen, desto mehr Sterne gibt es.

- **Engine:** Godot 4.8 (`config_version=5`)
- **Skriptsprache:** GDScript (statisch typisiert)
- **Dimension:** 2D
- **Renderer:** Forward+ (Desktop Vulkan / D3D12 / Metal)
- **Grafik und Ton:** Vollständig im Code erzeugt, ohne fremde Dateien
- **Tests:** Unit-Tests, Hindernisprüfung und automatischer Durchlauf aller Level

---

## 🚀 Schnellstart

### Im Godot Editor öffnen

```bash
godot --editor --path .
```

Oder im Godot Project Manager auf **Importieren** klicken und die Datei `project.godot` auswählen.

### Direkt starten

Nach dem Klonen oder einem Branch-Wechsel einmal importieren, sonst meldet Godot unbekannte Klassen:

```bash
godot --path . --import
godot --path .
```

---

## 🖥️ Steuerung & Fenster-/Vollbildmodus

- **Fliegen:** `Leertaste`, `W`, `Pfeil hoch`, linke Maustaste oder Touch halten; loslassen zum Fallen
- **Neustart am letzten Checkpoint:** `R`
- **Pause und Einstellungen:** `Esc`
- **Gamepad:** `A` fliegen, `Y` Neustart, `Start` Pause
- **Vollbild ↔ Fenstermodus:** `F11` oder `Alt + Enter`

### Entwicklermodus

Im Menü das Wort `goodland` tippen: Alle Level sind offen. Noch einmal tippen schaltet den Modus wieder aus.

### Schwierigkeit

Im Hauptmenü und in der Levelauswahl wählbar. Das ganze Spiel läuft schneller, Fallen eingeschlossen. Sterne zählen je Stufe.

| Stufe | Tempo | Am Checkpoint kommt zurück |
| --- | --- | --- |
| Leicht | 100 % | der ganze Schwarm |
| Normal | 120 % | der ganze Schwarm |
| Schwer | 145 % | die Hälfte |
| Extrem | 175 % | eine Figur |

### Spielelemente

- **Flammen** kündigen sich durch Glühen an und schlagen im festen Takt aus dem Schlot.
- **Pilze** stehen über Abgründen und schleudern den Schwarm wieder nach oben.
- **Tore** öffnen sich, sobald eine Figur nah am Schalter davor vorbeifliegt. Ein Kabel zeigt, welches Tor dazugehört.
- **Wind** trägt den Schwarm mit: Im Aufwind steigt er beim Halten viel schneller und sinkt beim Loslassen langsamer. Nach unten kommt man trotzdem immer.
- **Enge Wege** sind für große Figuren zu schmal. Wo man vorher wachsen konnte, hängt im Eingang ein Verkleinerer.
- **Büsche, Farne und Lianen** biegen sich, wenn der Schwarm sie streift, verlieren Blätter und bremsen ihn ein wenig. Wind bewegt sie mit. Kiesel lassen sich wegstoßen, versperren aber nie den Weg.
- **Gelbe Kapseln** fügen so viele Klone hinzu, wie sie Punkte zeigen.
- **Violett (Plus und Minus)** ändert die Größe, **Blau (Pfeile)** das Tempo des ganzen Schwarms.
- **Rot markiert Gefahr:** Sägen und die blutroten Dornen töten bei Berührung, Stampfer zerquetschen.
- **Laternen** sind Checkpoints: Sie merken sich Schwarmgröße und Power-ups.

Der Fortschritt liegt in `user://save.cfg`.

Der `ScreenModeController` merkt sich beim Wechsel in den Vollbildmodus automatisch die vorherige Fenstergröße (Standard: `1280x720`) und Position und stellt diese beim Zurückwechseln sauber wieder her.

---

## 🏗️ Projektstruktur

```text
GoodLand/
├── scenes/
│   ├── main_menu.tscn            # Startszene: Menü und Levelauswahl
│   ├── game.tscn                 # Spielablauf für jedes Level
│   ├── levels/                   # 50 Level, im Editor bearbeitbar
│   ├── ui/                       # HUD, Pause, Ergebnis, Einstellungen, Theme
│   ├── backdrop.tscn             # Himmel und Parallax-Hügel
│   ├── player.tscn               # Eine Spielfigur (auch jeder Klon)
│   └── *_pickup.tscn             # Klone und Power-ups zum Einsammeln
├── scripts/
│   ├── game.gd                   # Start, Scrollen, Checkpoints, Rettung
│   ├── core/                     # Zustand, Speicherstand, Levelliste, Autoloads
│   ├── gameplay/                 # Flug, Schwarm, Hindernisse, Gelände
│   ├── audio/                    # Klangsynthese und Wiedergabe
│   ├── visuals/                  # Hintergrund und Partikel
│   └── ui/                       # Skripte der Oberflächen
├── tests/                        # Siehe „Tests ausführen“
├── docs/PLAN.md                  # Projektplan in vier Schritten
└── project.godot                 # Godot-4-Projektkonfiguration
```

---

## 🧪 Tests ausführen

```bash
# Unit-Tests
godot --headless --path . --script res://tests/run_tests.gd
# Hindernisse in der laufenden Physik
godot --headless --fixed-fps 60 --path . res://tests/obstacle_check.tscn
# Alle Level automatisch durchspielen, optional nur bestimmte: -- awakening mills
godot --headless --fixed-fps 60 --path . res://tests/playthrough.tscn
# Schwierigkeit messen: Ein ungeschickter Autopilot fliegt mit einer Figur, mehr Versuche heißen schwerer
godot --headless --fixed-fps 60 --path . res://tests/playthrough.tscn -- clumsy normal seed=1
# Wie das normale Durchspielen, aber ab jedem Checkpoint mit nur einer Figur weiter
godot --headless --fixed-fps 60 --path . res://tests/playthrough.tscn -- solo
# Beides geht auch mit einer Schwierigkeit: easy, normal, hard, extreme
godot --headless --fixed-fps 60 --path . res://tests/playthrough.tscn -- solo extreme
```

---

## 🗺️ Level bearbeiten oder ergänzen

1. Szene in `scenes/levels/` öffnen oder kopieren. Sie braucht `Start`, `Exit`, `Pickups` und `Checkpoints` (von links nach rechts). Das Bild zeigt 1600 × 900 Pixel des Levels, so weit muss das Gelände an beiden Enden reichen.
2. Neue Level in `scripts/core/level_catalog.gd` eintragen. Die ID ist der Dateiname.
3. Pflanzen und Kiesel wachsen beim Start von selbst auf dem Gelände und halten Abstand zu Gefahren, Schaltern und Power-ups. `has_plants` schaltet sie für einen Geländeblock ab.
4. In `tests/level_routes.gd` einen sicheren Flugweg hinterlegen und den Durchlauf starten. Bewegten Gefahren weicht der Autopilot (`tests/pilot.gd`) selbst aus.
5. Mit `clumsy` messen, ob das Level zu seinen Nachbarn passt. Die 50 Level sollen stetig schwerer werden.

---

## 🪟 Windows-Export

`export_presets.cfg.example` nach `export_presets.cfg` kopieren und im Editor die Export-Vorlagen für Godot 4.8 installieren. Danach:

```bash
godot --headless --path . --export-release "Windows Desktop"
```

---

## 📦 Git LFS & Git Hooks

- **Git LFS:** Für Binär-Assets (`.png`, `.jpg`, `.webp`, `.ogg`, `.wav`, `.mp3`, `.glb`, `.gltf`, `.blend`, `.fbx`, `.psd`) vorkonfiguriert.
- **Post-Commit Hook:** Synchronisiert SemVer-Versionsbumps automatisch in `project.godot` (`config/version="X.Y.Z"`).
- **Pre-Push Hook:** Führt bei aktivem Test-Gate automatisch den Godot Headless-Testrunner aus.
