#!/usr/bin/env python3
"""
preview_ui.py - Live Desktop Preview Runner for ARENA OS UI Shell
Runs the Qt 6 / QML interface locally on your host machine
with active live hardware telemetry and mock session actions.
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

# Import the native telemetry collector
sys.path.insert(0, str(Path(__file__).resolve().parent / "src" / "ui"))
from telemetry_backend import TelemetryCollector


class SessionBridge(QObject):
    """Bridge for session management actions (like Switch to Desktop)."""
    @Slot()
    def switchToDesktop(self):
        print("\n[SESSION BRIDGE] Switch to Desktop Mode triggered!")
        print("  → On ARENA OS Linux, this runs: /usr/bin/arena-switch-session desktop")
        print("  → Stoppping Gamescope shell and launching secondary desktop (Plasma / GNOME).\n")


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

    # Instantiate live hardware telemetry collector
    telemetry_collector = TelemetryCollector()
    session_bridge = SessionBridge()

    # Expose backends as QML context properties
    ctx = engine.rootContext()
    ctx.setContextProperty("telemetryBackend", telemetry_collector)
    ctx.setContextProperty("sessionBridge", session_bridge)

    # Sync telemetry collector to QML TelemetryData singleton on every update
    def sync_telemetry():
        root_objs = engine.rootObjects()
        if not root_objs:
            return
        metrics = {
            "cpuUsage": telemetry_collector.cpuUsage,
            "cpuFreq": telemetry_collector.cpuFreq,
            "cpuTemp": telemetry_collector.cpuTemp,
            "ramUsed": telemetry_collector.ramUsed,
            "ramTotal": telemetry_collector.ramTotal,
            "ramPercent": telemetry_collector.ramPercent,
            "gpuUsage": telemetry_collector.gpuUsage,
            "vramUsed": telemetry_collector.vramUsed,
            "gpuTemp": telemetry_collector.gpuTemp,
            "fps": telemetry_collector.fps,
            "frameTime": telemetry_collector.frameTime,
            "battery": telemetry_collector.battery,
            "charging": telemetry_collector.charging
        }
        # In QML, invoke TelemetryData.updateMetrics
        engine.evaluate(f"TelemetryData.updateMetrics({json.dumps(metrics)})")

    telemetry_collector.telemetryUpdated.connect(sync_telemetry)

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
    print("Live Telemetry: ACTIVE (polling CPU / RAM / Battery)")
    print("Controls:")
    print("  • Arrow Keys [Left / Right]: Navigate games")
    print("  • [Enter] / [Space]: Launch selected title")
    print("  • [Ctrl + G]: Toggle hardware telemetry HUD")
    print("  • [Esc]: Close HUD overlay")
    print("  • [Desktop Mode Button]: Triggers session switch")
    print("==================================================")

    engine.load(str(main_qml))

    if not engine.rootObjects():
        print("[ERROR] Failed to load QML root object.")
        sys.exit(1)

    # Initial sync
    sync_telemetry()

    sys.exit(app.exec())


if __name__ == "__main__":
    main()
