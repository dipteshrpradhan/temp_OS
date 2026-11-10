#!/usr/bin/env python3
"""
preview_ui.py - Live Desktop Preview Runner for ARENA OS UI Shell
Runs the Qt 6 / QML interface locally on your host machine.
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
except ImportError:
    print("\n[ERROR] PySide6 is required to preview the UI locally on your computer.")
    print("Run this command to install PySide6 (Qt 6 for Python):")
    print("    pip install PySide6\n")
    sys.exit(1)


def main():
    app = QGuiApplication(sys.argv)
    app.setApplicationName("ARENA OS Shell Preview")
    app.setOrganizationName("ArenaOS")

    engine = QQmlApplicationEngine()

    ui_dir = Path(__file__).resolve().parent / "src" / "ui"
    main_qml = ui_dir / "Main.qml"
    games_json = ui_dir / "games.json"

    if not main_qml.exists():
        print(f"[ERROR] Could not find Main.qml at {main_qml}")
        sys.exit(1)

    # Load games catalog from JSON directly into engine initial properties
    if games_json.exists():
        with open(games_json, "r", encoding="utf-8") as f:
            games_data = json.load(f)
        engine.setInitialProperties({"allGames": games_data})

    # Add components directory to QML import path
    engine.addImportPath(str(ui_dir))
    engine.addImportPath(str(ui_dir / "components"))

    print("==================================================")
    print("       ARENA OS — Live UI Shell Preview           ")
    print("==================================================")
    print(f"Loading QML from: {main_qml}")
    print("Controls:")
    print("  • Arrow Keys [Left / Right]: Navigate games")
    print("  • [Enter] / [Space]: Launch selected title")
    print("  • [Ctrl + G]: Toggle hardware telemetry HUD")
    print("  • [Esc]: Close HUD overlay")
    print("==================================================")

    engine.load(str(main_qml))

    if not engine.rootObjects():
        print("[ERROR] Failed to load QML root object.")
        sys.exit(1)

    sys.exit(app.exec())


if __name__ == "__main__":
    main()
