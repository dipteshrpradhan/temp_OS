# ARENA OS User Interface Shell

This directory contains the user interface shell for **ARENA OS**, implemented in **Qt 6 / QML**.

## Architecture & Visual Design
- **Theme**: Obsidian Black (`#0B0E14`), Neon Cyan (`#00F0FF`), and Translucent Glassmorphism.
- **Dynamic Artwork**: Background atmospherics dynamically cross-fade based on the highlighted title.
- **Navigation**: Dual hybrid support for Gamepad and Keyboard (`Left` / `Right` arrows, `Enter` / `Space` to launch).
- **System Overlay (HUD)**: Press `Ctrl + G` or click the status bar shortcut to toggle the hardware telemetry and performance profile overlay.
- **Top Status Bar**: Live date/time clock, battery percentage indicator, resource telemetry, and Desktop Mode switch action.

## File Structure
- `Main.qml`: Root application window, hero banner, keyboard routing, and state manager.
- `Theme.qml`: Centralized design system palette, glow colors, radii, and typography tokens.
- `games.json`: Local game catalog and poster metadata store.
- `run-ui.sh`: Launch script configuring Wayland platform plugins and QML import paths.
- `components/`:
  - `GlassPanel.qml`: Glassmorphic obsidian panel with reactive border glow.
  - `DynamicBackground.qml`: Multi-layer atmospheric ambient gradient with vignette.
  - `StatusBar.qml`: Header bar with telemetry, clock, battery, and desktop mode button.
  - `PosterCard.qml`: Smooth scaling game poster card with genre badge and playtime.
  - `PosterGrid.qml`: Horizontal carousel with snap-to-center physics.
  - `HUD.qml`: Hardware telemetry and performance profile modal overlay (`Ctrl + G`).

## Running the UI
To launch the shell under an existing Wayland or X11 environment:
```bash
bash src/ui/run-ui.sh
```
Or directly via QML runner:
```bash
qml6 src/ui/Main.qml
```
