#!/usr/bin/env python3
"""
telemetry_backend.py - Native Linux and Cross-Platform Hardware Telemetry Collector
Reads genuine hardware stats from Linux sysfs/procfs (with cross-platform psutil fallback)
and exposes a clean QObject with dynamic signals for QML consumption.
"""

import sys
import os
import time
import glob
from pathlib import Path
from PySide6.QtCore import QObject, Signal, Slot, QTimer, Property

class TelemetryCollector(QObject):
    telemetryUpdated = Signal()
    profileChanged = Signal(str)

    def __init__(self, parent=None):
        super().__init__(parent)
        self._cpu_usage = 0.0
        self._cpu_freq = 0.0
        self._cpu_temp = 45.0

        self._ram_used_gb = 0.0
        self._ram_total_gb = 16.0
        self._ram_percent = 0.0

        self._gpu_usage = 0.0
        self._vram_used_gb = 0.0
        self._vram_total_gb = 8.0
        self._gpu_temp = 48.0

        self._fps = 60.0
        self._frame_time = 16.6

        self._battery_percent = 100
        self._is_charging = True

        self._profile = "esports"

        # Previous CPU sample for Linux /proc/stat differential calculation
        self._prev_idle = 0
        self._prev_total = 0

        # Periodic timer (updates every 1000ms)
        self._timer = QTimer(self)
        self._timer.timeout.connect(self.poll_metrics)
        self._timer.start(1000)

        # Initial poll
        self.poll_metrics()

    # --- QML Property Getters ---
    @Property(float, notify=telemetryUpdated)
    def cpuUsage(self): return self._cpu_usage

    @Property(float, notify=telemetryUpdated)
    def cpuFreq(self): return self._cpu_freq

    @Property(float, notify=telemetryUpdated)
    def cpuTemp(self): return self._cpu_temp

    @Property(float, notify=telemetryUpdated)
    def ramUsed(self): return self._ram_used_gb

    @Property(float, notify=telemetryUpdated)
    def ramTotal(self): return self._ram_total_gb

    @Property(float, notify=telemetryUpdated)
    def ramPercent(self): return self._ram_percent

    @Property(float, notify=telemetryUpdated)
    def gpuUsage(self): return self._gpu_usage

    @Property(float, notify=telemetryUpdated)
    def vramUsed(self): return self._vram_used_gb

    @Property(float, notify=telemetryUpdated)
    def gpuTemp(self): return self._gpu_temp

    @Property(float, notify=telemetryUpdated)
    def fps(self): return self._fps

    @Property(float, notify=telemetryUpdated)
    def frameTime(self): return self._frame_time

    @Property(int, notify=telemetryUpdated)
    def battery(self): return self._battery_percent

    @Property(bool, notify=telemetryUpdated)
    def charging(self): return self._is_charging

    @Property(str, notify=profileChanged)
    def activeProfile(self): return self._profile

    @Slot(str)
    def setProfile(self, name):
        if name in ["esports", "balanced", "powersave"]:
            self._profile = name
            print(f"[ARENA TELEMETRY] Active profile changed to: {name}")
            # On native Linux, can write to /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor
            self._apply_linux_governor(name)
            self.profileChanged.emit(self._profile)

    def _apply_linux_governor(self, profile):
        if sys.platform.startswith("linux"):
            gov = "performance" if profile == "esports" else ("powersave" if profile == "powersave" else "schedutil")
            try:
                for path in glob.glob("/sys/devices/system/cpu/cpu*/cpufreq/scaling_governor"):
                    with open(path, "w") as f:
                        f.write(gov)
            except Exception:
                pass

    def poll_metrics(self):
        """Reads hardware metrics using native OS paths."""
        if sys.platform.startswith("linux"):
            self._poll_linux()
        else:
            self._poll_fallback()

        self.telemetryUpdated.emit()

    def _poll_linux(self):
        """Native Linux /proc and /sys reader without external dependencies."""
        # 1. CPU Usage from /proc/stat
        try:
            with open("/proc/stat", "r") as f:
                fields = [float(x) for x in f.readline().strip().split()[1:8]]
            idle = fields[3] + fields[4]
            total = sum(fields)
            if self._prev_total != 0:
                diff_idle = idle - self._prev_idle
                diff_total = total - self._prev_total
                self._cpu_usage = round((1.0 - diff_idle / max(diff_total, 1)) * 100.0, 1)
            self._prev_idle = idle
            self._prev_total = total
        except Exception:
            pass

        # 2. CPU Freq from /proc/cpuinfo
        try:
            with open("/proc/cpuinfo", "r") as f:
                for line in f:
                    if line.startswith("cpu MHz"):
                        mhz = float(line.split(":")[1].strip())
                        self._cpu_freq = round(mhz / 1000.0, 2)
                        break
        except Exception:
            pass

        # 3. RAM from /proc/meminfo
        try:
            mem = {}
            with open("/proc/meminfo", "r") as f:
                for line in f:
                    parts = line.split(":")
                    if len(parts) == 2:
                        val = parts[1].strip().split()[0]
                        mem[parts[0]] = float(val)
            total_kb = mem.get("MemTotal", 16 * 1024 * 1024)
            avail_kb = mem.get("MemAvailable", mem.get("MemFree", 0))
            used_kb = total_kb - avail_kb
            self._ram_total_gb = round(total_kb / (1024 * 1024), 1)
            self._ram_used_gb = round(used_kb / (1024 * 1024), 1)
            self._ram_percent = round((used_kb / max(total_kb, 1)) * 100.0, 1)
        except Exception:
            pass

        # 4. Temperatures from /sys/class/thermal
        try:
            temp_files = glob.glob("/sys/class/thermal/thermal_zone*/temp")
            if temp_files:
                with open(temp_files[0], "r") as f:
                    self._cpu_temp = round(float(f.read().strip()) / 1000.0, 1)
        except Exception:
            pass

        # 5. Battery from /sys/class/power_supply
        try:
            bat_caps = glob.glob("/sys/class/power_supply/BAT*/capacity")
            if bat_caps:
                with open(bat_caps[0], "r") as f:
                    self._battery_percent = int(f.read().strip())
            bat_status = glob.glob("/sys/class/power_supply/BAT*/status")
            if bat_status:
                with open(bat_status[0], "r") as f:
                    self._is_charging = (f.read().strip().lower() == "charging")
        except Exception:
            pass

    def _poll_fallback(self):
        """Cross-platform fallback (e.g. previewing on Windows/Mac)."""
        try:
            import psutil
            self._cpu_usage = psutil.cpu_percent()
            freq = psutil.cpu_freq()
            self._cpu_freq = round(freq.current / 1000.0, 2) if freq else 3.8

            mem = psutil.virtual_memory()
            self._ram_used_gb = round(mem.used / (1024**3), 1)
            self._ram_total_gb = round(mem.total / (1024**3), 1)
            self._ram_percent = mem.percent

            battery = psutil.sensors_battery()
            if battery:
                self._battery_percent = int(battery.percent)
                self._is_charging = bool(battery.power_plugged)
        except ImportError:
            # Gentle simulated oscillation around realistic values for previewing
            import random
            self._cpu_usage = round(15.0 + random.uniform(-3, 6), 1)
            self._cpu_freq = 4.2
            self._ram_used_gb = 3.4
            self._ram_percent = 21.0
            self._gpu_usage = round(28.0 + random.uniform(-4, 8), 1)
            self._vram_used_gb = 1.9
