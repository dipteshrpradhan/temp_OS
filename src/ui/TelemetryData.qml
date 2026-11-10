import QtQuick

pragma Singleton

QtObject {
    id: root

    // CPU Telemetry
    property real cpuUsagePercent: (typeof telemetryBackend !== "undefined") ? telemetryBackend.cpuUsage : 18.5
    property real cpuFreqGhz: (typeof telemetryBackend !== "undefined") ? telemetryBackend.cpuFreq : 4.2
    property real cpuTempC: (typeof telemetryBackend !== "undefined") ? telemetryBackend.cpuTemp : 48.0

    // Memory Telemetry
    property real ramUsedGb: (typeof telemetryBackend !== "undefined") ? telemetryBackend.ramUsed : 3.2
    property real ramTotalGb: (typeof telemetryBackend !== "undefined") ? telemetryBackend.ramTotal : 16.0
    property real ramUsagePercent: (typeof telemetryBackend !== "undefined") ? telemetryBackend.ramPercent : 20.0

    // GPU Telemetry
    property real gpuUsagePercent: (typeof telemetryBackend !== "undefined") ? telemetryBackend.gpuUsage : 34.0
    property real vramUsedGb: (typeof telemetryBackend !== "undefined") ? telemetryBackend.vramUsed : 1.8
    property real vramTotalGb: 8.0
    property real gpuTempC: (typeof telemetryBackend !== "undefined") ? telemetryBackend.gpuTemp : 55.0

    // Display & Frame Telemetry
    property real fps: (typeof telemetryBackend !== "undefined") ? telemetryBackend.fps : 60.0
    property real frameTimeMs: (typeof telemetryBackend !== "undefined") ? telemetryBackend.frameTime : 16.6

    // Battery Telemetry
    property int batteryPercent: (typeof telemetryBackend !== "undefined") ? telemetryBackend.battery : 94
    property bool isBatteryCharging: (typeof telemetryBackend !== "undefined") ? telemetryBackend.charging : true

    // Performance Profile State
    property string activeProfile: (typeof telemetryBackend !== "undefined") ? telemetryBackend.activeProfile : "esports"

    function setProfile(profileName) {
        root.activeProfile = profileName
        if (typeof telemetryBackend !== "undefined") {
            telemetryBackend.setProfile(profileName)
        }
        console.log("[ARENA TELEMETRY] Switched performance profile to:", profileName)
    }

    // Connect dynamically to telemetryBackend signals if injected by runner
    Component.onCompleted: {
        if (typeof telemetryBackend !== "undefined") {
            telemetryBackend.telemetryUpdated.connect(function() {
                root.cpuUsagePercent = telemetryBackend.cpuUsage
                root.cpuFreqGhz = telemetryBackend.cpuFreq
                root.cpuTempC = telemetryBackend.cpuTemp

                root.ramUsedGb = telemetryBackend.ramUsed
                root.ramTotalGb = telemetryBackend.ramTotal
                root.ramUsagePercent = telemetryBackend.ramPercent

                root.gpuUsagePercent = telemetryBackend.gpuUsage
                root.vramUsedGb = telemetryBackend.vramUsed
                root.gpuTempC = telemetryBackend.gpuTemp

                root.fps = telemetryBackend.fps
                root.frameTimeMs = telemetryBackend.frameTime

                root.batteryPercent = telemetryBackend.battery
                root.isBatteryCharging = telemetryBackend.charging
            })

            telemetryBackend.profileChanged.connect(function(prof) {
                root.activeProfile = prof
            })
        }
    }
}
