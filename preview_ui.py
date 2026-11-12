#!/usr/bin/env python3
"""
preview_ui.py - Live Desktop Preview Runner for ARENA OS UI Shell
Runs the Qt 6 / QML interface locally on your host machine
with active live hardware telemetry, functional terminal, real filesystem,
itch.io store, and browser navigation.
"""

import sys
import os
import json
from pathlib import Path

# Allow local file access in QML
os.environ["QML_XHR_ALLOW_FILE_READ"] = "1"

try:
    from PySide6.QtGui import QGuiApplication
    from PySide6.QtQml import QQmlApplicationEngine
    from PySide6.QtCore import QObject, Slot
except ImportError:
    print("\n[ERROR] PySide6 is required to preview the UI locally on your computer.")
    print("Run this command to install PySide6 (Qt 6 for Python):")
    print("    pip install PySide6\n")
    sys.exit(1)

# Import native backends
sys.path.insert(0, str(Path(__file__).resolve().parent / "src" / "ui"))
sys.path.insert(0, str(Path(__file__).resolve().parent / "src" / "desktop"))
from telemetry_backend import TelemetryCollector
from desktop_backend import DesktopBackend


class SessionBridge(QObject):
    """Bridge for session management actions (like Switch to Desktop)."""
    @Slot()
    def switchToDesktop(self):
        print("\n[SESSION BRIDGE] Switch to Desktop Mode active!")


def main():
    app = QGuiApplication(sys.argv)
    app.setApplicationName("ARENA OS Shell")
    app.setOrganizationName("ArenaOS")

    engine = QQmlApplicationEngine()

    ui_dir = Path(__file__).resolve().parent / "src" / "ui"
    desktop_dir = Path(__file__).resolve().parent / "src" / "desktop"
    main_qml = ui_dir / "Main.qml"
    games_json = ui_dir / "games.json"

    if not main_qml.exists():
        print(f"[ERROR] Could not find Main.qml at {main_qml}")
        sys.exit(1)

    # Instantiate native collectors & bridges
    telemetry_collector = TelemetryCollector()
    desktop_backend = DesktopBackend()
    session_bridge = SessionBridge()

    # Expose backends as QML context properties BEFORE loading QML
    ctx = engine.rootContext()
    ctx.setContextProperty("telemetryBackend", telemetry_collector)
    ctx.setContextProperty("desktopBackend", desktop_backend)
    ctx.setContextProperty("sessionBridge", session_bridge)

    # Load games catalog from JSON directly into engine initial properties
    if games_json.exists():
        with open(games_json, "r", encoding="utf-8") as f:
            games_data = json.load(f)
        engine.setInitialProperties({"allGames": games_data})

    # Add QML import paths
    engine.addImportPath(str(ui_dir))
    engine.addImportPath(str(ui_dir / "components"))
    engine.addImportPath(str(desktop_dir))
    engine.addImportPath(str(desktop_dir / "components"))

    print("==================================================")
    print("       ARENA OS — Full Workstation & UI Shell     ")
    print("==================================================")
    print(f"Loading QML from: {main_qml}")
    print("Live Telemetry: ACTIVE")
    print("Desktop Apps: Terminal, File Explorer, itch.io, Web")
    print("==================================================")

    engine.load(str(main_qml))

    if not engine.rootObjects():
        print("[ERROR] Failed to load QML root object.")
        sys.exit(1)

    sys.exit(app.exec())


if __name__ == "__main__":
    main()
