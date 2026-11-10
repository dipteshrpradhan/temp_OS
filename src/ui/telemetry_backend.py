#!/usr/bin/env python3
"""
telemetry_backend.py - Native Hardware Telemetry Collector for ARENA OS
- On Linux: Reads directly from /proc/stat, /proc/meminfo, /sys/class/thermal, /sys/class/power_supply
- On Windows: Reads directly from Win32 kernel32 API (GetSystemTimes, GlobalMemoryStatusEx, GetSystemPowerStatus)
Zero external pip dependencies (like psutil) required!
"""

import sys
import os
import time
import glob
import ctypes
from pathlib import Path
from PySide6.QtCore import QObject, Signal, Slot, QTimer, Property


class TelemetryCollector(QObject):
    telemetryUpdated = Signal()
    profileChanged = Signal(str)

    def __init__(self, parent=None):
        super().__init__(parent)
        self._cpu_usage = 12.0
        self._cpu_freq = 4.2
        self._cpu_temp = 48.0

        self._ram_used_gb = 4.0
        self._ram_total_gb = 16.0
        self._ram_percent = 25.0

        self._gpu_usage = 28.0
        self._vram_used_gb = 2.1
        self._vram_total_gb = 8.0
        self._gpu_temp = 52.0

        self._fps = 60.0
        self._frame_time = 16.6

        self._battery_percent = 100
        self._is_charging = True

        self._profile = "esports"

        # Previous state for CPU differential calculation
        self._prev_idle = 0
        self._prev_total = 0
        self._prev_win_idle = 0
        self._prev_win_kernel = 0
        self._prev_win_user = 0

        # Periodic timer (polls every 1000ms)
        self._timer = QTimer(self)
        self._timer.timeout.connect(self.poll_metrics)
        self._timer.start(1000)

        # Initial poll
        self.poll_metrics()

    # --- QML Property Getters ---
    @Property(float, notify=telemetryUpdated)
    def cpuUsage(self): return float(self._cpu_usage)

    @Property(float, notify=telemetryUpdated)
    def cpuFreq(self): return float(self._cpu_freq)

    @Property(float, notify=telemetryUpdated)
    def cpuTemp(self): return float(self._cpu_temp)

    @Property(float, notify=telemetryUpdated)
    def ramUsed(self): return float(self._ram_used_gb)

    @Property(float, notify=telemetryUpdated)
    def ramTotal(self): return float(self._ram_total_gb)

    @Property(float, notify=telemetryUpdated)
    def ramPercent(self): return float(self._ram_percent)

    @Property(float, notify=telemetryUpdated)
    def gpuUsage(self): return float(self._gpu_usage)

    @Property(float, notify=telemetryUpdated)
    def vramUsed(self): return float(self._vram_used_gb)

    @Property(float, notify=telemetryUpdated)
    def gpuTemp(self): return float(self._gpu_temp)

    @Property(float, notify=telemetryUpdated)
    def fps(self): return float(self._fps)

    @Property(float, notify=telemetryUpdated)
    def frameTime(self): return float(self._frame_time)

    @Property(int, notify=telemetryUpdated)
    def battery(self): return int(self._battery_percent)

    @Property(bool, notify=telemetryUpdated)
    def charging(self): return bool(self._is_charging)

    @Property(str, notify=profileChanged)
    def activeProfile(self): return str(self._profile)

    @Slot(str)
    def setProfile(self, name):
        if name in ["esports", "balanced", "powersave"]:
            self._profile = name
            print(f"[ARENA TELEMETRY] Active profile changed to: {name}")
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
        """Reads hardware metrics using native OS APIs."""
        if sys.platform.startswith("linux"):
            self._poll_linux()
        elif sys.platform.startswith("win"):
            self._poll_windows()
        else:
            self._poll_simulated()

        self.telemetryUpdated.emit()

    def _poll_linux(self):
        """Native Linux /proc and /sys reader."""
        # 1. CPU Usage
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

        # 2. CPU Freq
        try:
            with open("/proc/cpuinfo", "r") as f:
                for line in f:
                    if line.startswith("cpu MHz"):
                        mhz = float(line.split(":")[1].strip())
                        self._cpu_freq = round(mhz / 1000.0, 2)
                        break
        except Exception:
            pass

        # 3. RAM
        try:
            mem = {}
            with open("/proc/meminfo", "r") as f:
                for line in f:
                    parts = line.split(":")
                    if len(parts) == 2:
                        mem[parts[0]] = float(parts[1].strip().split()[0])
            total_kb = mem.get("MemTotal", 16 * 1024 * 1024)
            avail_kb = mem.get("MemAvailable", mem.get("MemFree", 0))
            used_kb = total_kb - avail_kb
            self._ram_total_gb = round(total_kb / (1024 * 1024), 1)
            self._ram_used_gb = round(used_kb / (1024 * 1024), 1)
            self._ram_percent = round((used_kb / max(total_kb, 1)) * 100.0, 1)
        except Exception:
            pass

        # 4. Temperature
        try:
            temp_files = glob.glob("/sys/class/thermal/thermal_zone*/temp")
            if temp_files:
                with open(temp_files[0], "r") as f:
                    self._cpu_temp = round(float(f.read().strip()) / 1000.0, 1)
        except Exception:
            pass

        # 5. Battery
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

    def _poll_windows(self):
        """Native Windows Win32 API calls via ctypes."""
        # 1. RAM via GlobalMemoryStatusEx
        try:
            class MEMORYSTATUSEX(ctypes.Structure):
                _fields_ = [
                    ('dwLength', ctypes.c_ulong),
                    ('dwMemoryLoad', ctypes.c_ulong),
                    ('ullTotalPhys', ctypes.c_ulonglong),
                    ('ullAvailPhys', ctypes.c_ulonglong),
                    ('ullTotalPageFile', ctypes.c_ulonglong),
                    ('ullAvailPageFile', ctypes.c_ulonglong),
                    ('ullTotalVirtual', ctypes.c_ulonglong),
                    ('ullAvailVirtual', ctypes.c_ulonglong),
                    ('ullAvailExtendedVirtual', ctypes.c_ulonglong),
                ]
            stat = MEMORYSTATUSEX()
            stat.dwLength = ctypes.sizeof(MEMORYSTATUSEX)
            if ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(stat)):
                self._ram_total_gb = round(stat.ullTotalPhys / (1024**3), 1)
                self._ram_used_gb = round((stat.ullTotalPhys - stat.ullAvailPhys) / (1024**3), 1)
                self._ram_percent = float(stat.dwMemoryLoad)
        except Exception:
            pass

        # 2. Battery via GetSystemPowerStatus
        try:
            class SYSTEM_POWER_STATUS(ctypes.Structure):
                _fields_ = [
                    ('ACLineStatus', ctypes.c_byte),
                    ('BatteryFlag', ctypes.c_byte),
                    ('BatteryLifePercent', ctypes.c_byte),
                    ('SystemStatusFlag', ctypes.c_byte),
                    ('BatteryLifeTime', ctypes.c_ulong),
                    ('BatteryFullLifeTime', ctypes.c_ulong),
                ]
            pstat = SYSTEM_POWER_STATUS()
            if ctypes.windll.kernel32.GetSystemPowerStatus(ctypes.byref(pstat)):
                if pstat.BatteryLifePercent != 255: # 255 means no battery / unknown
                    self._battery_percent = int(pstat.BatteryLifePercent)
                self._is_charging = (pstat.ACLineStatus == 1)
        except Exception:
            pass

        # 3. CPU Usage via GetSystemTimes
        try:
            class FILETIME(ctypes.Structure):
                _fields_ = [('dwLowDateTime', ctypes.c_ulong), ('dwHighDateTime', ctypes.c_ulong)]
            idle = FILETIME()
            kernel = FILETIME()
            user = FILETIME()
            if ctypes.windll.kernel32.GetSystemTimes(ctypes.byref(idle), ctypes.byref(kernel), ctypes.byref(user)):
                def ft_val(ft): return (ft.dwHighDateTime << 32) + ft.dwLowDateTime
                curr_idle = ft_val(idle)
                curr_kernel = ft_val(kernel)
                curr_user = ft_val(user)

                if self._prev_win_kernel != 0:
                    usr_diff = curr_user - self._prev_win_user
                    ker_diff = curr_kernel - self._prev_win_kernel
                    idl_diff = curr_idle - self._prev_win_idle
                    sys_diff = usr_diff + ker_diff
                    if sys_diff > 0:
                        calc_cpu = ((sys_diff - idl_diff) / sys_diff) * 100.0
                        self._cpu_usage = round(max(0.0, min(100.0, calc_cpu)), 1)

                self._prev_win_idle = curr_idle
                self._prev_win_kernel = curr_kernel
                self._prev_win_user = curr_user
        except Exception:
            pass

    def _poll_simulated(self):
        import random
        self._cpu_usage = round(16.0 + random.uniform(-4, 7), 1)
        self._ram_used_gb = 4.2
        self._ram_percent = 26.0
