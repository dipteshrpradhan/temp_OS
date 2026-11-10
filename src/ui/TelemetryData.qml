import QtQuick

pragma Singleton

QtObject {
    id: root

    // CPU Telemetry
    property real cpuUsagePercent: 18.5
    property real cpuFreqGhz: 4.2
    property real cpuTempC: 48.0

    // Memory Telemetry
    property real ramUsedGb: 3.2
    property real ramTotalGb: 16.0
    property real ramUsagePercent: 20.0

    // GPU Telemetry
    property real gpuUsagePercent: 34.0
    property real vramUsedGb: 1.8
    property real vramTotalGb: 8.0
    property real gpuTempC: 55.0

    // Display & Frame Telemetry
    property real fps: 60.0
    property real frameTimeMs: 16.6

    // Battery Telemetry
    property int batteryPercent: 94
    property bool isBatteryCharging: true

    // Performance Profile State
    property string activeProfile: "esports" // "esports" | "balanced" | "powersave"

    function setProfile(profileName) {
        root.activeProfile = profileName
        console.log("[ARENA TELEMETRY] Switched performance profile to:", profileName)
    }

    // Update telemetry state from external reader or host runner
    function updateMetrics(metrics) {
        if (!metrics) return
        if (metrics.cpuUsage !== undefined) root.cpuUsagePercent = metrics.cpuUsage
        if (metrics.cpuFreq !== undefined) root.cpuFreqGhz = metrics.cpuFreq
        if (metrics.cpuTemp !== undefined) root.cpuTempC = metrics.cpuTemp

        if (metrics.ramUsed !== undefined) root.ramUsedGb = metrics.ramUsed
        if (metrics.ramTotal !== undefined) root.ramTotalGb = metrics.ramTotal
        if (metrics.ramPercent !== undefined) root.ramUsagePercent = metrics.ramPercent

        if (metrics.gpuUsage !== undefined) root.gpuUsagePercent = metrics.gpuUsage
        if (metrics.vramUsed !== undefined) root.vramUsedGb = metrics.vramUsed
        if (metrics.gpuTemp !== undefined) root.gpuTempC = metrics.gpuTemp

        if (metrics.fps !== undefined) root.fps = metrics.fps
        if (metrics.frameTime !== undefined) root.frameTimeMs = metrics.frameTime

        if (metrics.battery !== undefined) root.batteryPercent = metrics.battery
        if (metrics.charging !== undefined) root.isBatteryCharging = metrics.charging
    }
}
