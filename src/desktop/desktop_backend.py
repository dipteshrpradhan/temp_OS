#!/usr/bin/env python3
"""
desktop_backend.py - Functional System Backend for ARENA OS Desktop Mode
Provides real OS capabilities to QML:
1. Interactive Shell Execution (Terminal)
2. Real File System Navigation & File Reading (File Manager)
3. External URL / Browser Launching fallback
"""

import os
import sys
import subprocess
import platform
from pathlib import Path
from PySide6.QtCore import QObject, Slot, Signal, Property


class DesktopBackend(QObject):
    terminalOutputReady = Signal(str)
    currentPathChanged = Signal(str)
    directoryLoaded = Signal(list)

    def __init__(self, parent=None):
        super().__init__(parent)
        self._cwd = str(Path.home())
        # If running inside temp_OS repo during dev, start in repo or home
        repo_path = Path(__file__).resolve().parent.parent.parent
        if repo_path.exists():
            self._cwd = str(repo_path)

    @Property(str, notify=currentPathChanged)
    def currentPath(self):
        return self._cwd

    # --- 1. REAL TERMINAL EXECUTION ---
    @Slot(str, result=str)
    def runCommand(self, cmd_str):
        cmd_str = cmd_str.strip()
        if not cmd_str:
            return ""

        # Built-in fast commands
        if cmd_str == "help":
            return (
                "ARENA OS Terminal (v1.0)\n"
                "Available built-ins: clear, pwd, cd <dir>, ls, neofetch, help\n"
                "Or run any standard OS command (e.g. python --version, git status, whoami)"
            )

        if cmd_str == "neofetch" or cmd_str == "arena":
            return (
                "    ___    ____  ______ _   __    ___       ____  _____\n"
                "   /   |  / __ \\/ ____// | / /   /   |     / __ \\/ ___/\n"
                "  / /| | / /_/ / __/  /  |/ /   / /| |    / / / /\\__ \\ \n"
                " / ___ |/ _, _/ /___ / /|  /   / ___ |   / /_/ /___/ / \n"
                "/_/  |_/_/ |_/_____//_/ |_/   /_/  |_|   \\____//____/  \n"
                f"OS: ARENA OS (Fedora 44 bootc) | Host: {platform.node()}\n"
                f"Kernel: {platform.system()} {platform.release()} ({platform.machine()})\n"
                "DE: KDE Plasma Wayland (ArenaCrimson)\n"
                "Shell: ARENA Qt6/QML Workstation"
            )

        if cmd_str == "pwd":
            return self._cwd

        if cmd_str.startswith("cd "):
            target = cmd_str[3:].strip().strip('"').strip("'")
            if target == "~":
                new_dir = Path.home()
            else:
                new_dir = (Path(self._cwd) / target).resolve()
            if new_dir.exists() and new_dir.is_dir():
                self._cwd = str(new_dir)
                self.currentPathChanged.emit(self._cwd)
                return ""
            else:
                return f"cd: no such directory: {target}"

        # Execute real system command safely
        try:
            proc = subprocess.run(
                cmd_str,
                shell=True,
                cwd=self._cwd,
                capture_output=True,
                text=True,
                timeout=8
            )
            out = proc.stdout or ""
            err = proc.stderr or ""
            combined = (out + ("\n" + err if err else "")).strip()
            return combined if combined else f"[Command exited with code {proc.returncode}]"
        except subprocess.TimeoutExpired:
            return "[Error: Command timed out after 8 seconds]"
        except Exception as e:
            return f"[Error: {e}]"

    # --- 2. REAL FILE SYSTEM EXPLORER ---
    @Slot(str, result=list)
    def listDirectory(self, path_str=""):
        target_path = Path(path_str) if path_str else Path(self._cwd)
        if not target_path.exists() or not target_path.is_dir():
            target_path = Path.home()

        self._cwd = str(target_path.resolve())
        self.currentPathChanged.emit(self._cwd)

        entries = []
        try:
            items = sorted(target_path.iterdir(), key=lambda p: (not p.is_dir(), p.name.lower()))
            for item in items[:150]:  # Cap at 150 items for snappy UI
                try:
                    is_dir = item.is_dir()
                    size_str = "<DIR>" if is_dir else self._format_size(item.stat().st_size)
                    entries.append({
                        "name": item.name,
                        "path": str(item),
                        "isDir": is_dir,
                        "size": size_str,
                        "ext": item.suffix.lower() if not is_dir else ""
                    })
                except Exception:
                    continue
        except PermissionError:
            pass
        return entries

    @Slot(result=str)
    def goUpDirectory(self):
        parent = Path(self._cwd).parent
        self._cwd = str(parent)
        self.currentPathChanged.emit(self._cwd)
        return self._cwd

    @Slot(result=str)
    def goHomeDirectory(self):
        self._cwd = str(Path.home())
        self.currentPathChanged.emit(self._cwd)
        return self._cwd

    @Slot(str, result=str)
    def readTextFile(self, file_path):
        try:
            p = Path(file_path)
            if p.is_file() and p.stat().st_size < 100_000:
                return p.read_text(encoding="utf-8", errors="replace")[:4000]
            return "[Binary or file too large to preview]"
        except Exception as e:
            return f"[Cannot read file: {e}]"

    def _format_size(self, num_bytes):
        for unit in ["B", "KB", "MB", "GB"]:
            if num_bytes < 1024.0:
                return f"{num_bytes:.1f} {unit}" if unit != "B" else f"{int(num_bytes)} B"
            num_bytes /= 1024.0
        return f"{num_bytes:.1f} TB"

    # --- 3. WEB URL FETCHER / BROWSER HELPER ---
    @Slot(str)
    def openExternalBrowser(self, url):
        import webbrowser
        if not url.startswith("http"):
            url = "https://" + url
        webbrowser.open(url)
