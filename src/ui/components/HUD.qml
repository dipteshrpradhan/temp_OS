import QtQuick
import ".."

Item {
    id: root
    anchors.fill: parent
    visible: opacity > 0
    opacity: 0.0

    property bool isShown: false

    Behavior on opacity {
        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
    }

    onIsShownChanged: {
        root.opacity = isShown ? 1.0 : 0.0
    }

    // Direct bindings to telemetryBackend with fallback
    readonly property real cpuUsage: (typeof telemetryBackend !== "undefined") ? telemetryBackend.cpuUsage : 18.5
    readonly property real cpuFreq: (typeof telemetryBackend !== "undefined") ? telemetryBackend.cpuFreq : 4.2
    readonly property real cpuTemp: (typeof telemetryBackend !== "undefined") ? telemetryBackend.cpuTemp : 48.0

    readonly property real ramUsed: (typeof telemetryBackend !== "undefined") ? telemetryBackend.ramUsed : 4.0
    readonly property real ramTotal: (typeof telemetryBackend !== "undefined") ? telemetryBackend.ramTotal : 16.0

    readonly property real gpuUsage: (typeof telemetryBackend !== "undefined") ? telemetryBackend.gpuUsage : 34.0
    readonly property real vramUsed: (typeof telemetryBackend !== "undefined") ? telemetryBackend.vramUsed : 1.8
    readonly property real gpuTemp: (typeof telemetryBackend !== "undefined") ? telemetryBackend.gpuTemp : 55.0

    readonly property real fpsVal: (typeof telemetryBackend !== "undefined") ? telemetryBackend.fps : 60.0
    readonly property real frameTimeVal: (typeof telemetryBackend !== "undefined") ? telemetryBackend.frameTime : 16.6

    readonly property string currentProfile: (typeof telemetryBackend !== "undefined") ? telemetryBackend.activeProfile : "esports"

    // Modal Dimmer
    Rectangle {
        anchors.fill: parent
        color: "#99000000"

        MouseArea {
            anchors.fill: parent
            onClicked: root.isShown = false
        }
    }

    // Centered Obsidian HUD Window
    GlassPanel {
        width: 680
        height: 480
        anchors.centerIn: parent
        cornerRadius: 20
        panelColor: "#F20B0E14"
        panelBorderColor: "#00F0FF"
        isHighlighted: true

        Column {
            anchors.fill: parent
            anchors.margins: 28
            spacing: 20

            // Header Row
            Row {
                width: parent.width
                spacing: 16

                Rectangle {
                    width: 32
                    height: 32
                    radius: 8
                    color: "#00F0FF"
                    Text {
                        anchors.centerIn: parent
                        text: "⚙"
                        font.pixelSize: 18
                        color: "#06080C"
                    }
                }

                Column {
                    Text {
                        text: "ARENA SYSTEM OVERLAY (HUD)"
                        font.pixelSize: 16
                        font.bold: true
                        font.letterSpacing: 1.5
                        color: "#00F0FF"
                    }
                    Text {
                        text: "Hardware Monitoring & Quick Profile Control"
                        font.pixelSize: 12
                        color: "#94A3B8"
                    }
                }

                Item { width: 120; height: 1 }

                // Close Button
                Rectangle {
                    width: 28
                    height: 28
                    radius: 6
                    color: "#1E293B"
                    Text {
                        anchors.centerIn: parent
                        text: "✕"
                        font.pixelSize: 12
                        font.bold: true
                        color: "#F8FAFC"
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.isShown = false
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: "#1E293B"
            }

            // Real-Time Telemetry Grid
            Grid {
                columns: 3
                spacing: 16
                width: parent.width

                // CPU Box
                GlassPanel {
                    width: 195
                    height: 85
                    panelColor: "#1A2234"
                    cornerRadius: 10
                    Column {
                        anchors.centerIn: parent
                        spacing: 4
                        Text { text: "CPU USAGE"; font.pixelSize: 10; font.bold: true; color: "#94A3B8" }
                        Text {
                            text: root.cpuUsage.toFixed(1) + " %"
                            font.pixelSize: 22
                            font.bold: true
                            color: root.cpuUsage > 80 ? "#EF4444" : "#00F0FF"
                        }
                        Text {
                            text: "Temp: " + root.cpuTemp.toFixed(0) + "°C • " + root.cpuFreq.toFixed(1) + " GHz"
                            font.pixelSize: 10
                            color: "#64748B"
                        }
                    }
                }

                // GPU Box
                GlassPanel {
                    width: 195
                    height: 85
                    panelColor: "#1A2234"
                    cornerRadius: 10
                    Column {
                        anchors.centerIn: parent
                        spacing: 4
                        Text { text: "GPU USAGE"; font.pixelSize: 10; font.bold: true; color: "#94A3B8" }
                        Text {
                            text: root.gpuUsage.toFixed(1) + " %"
                            font.pixelSize: 22
                            font.bold: true
                            color: "#38BDF8"
                        }
                        Text {
                            text: "VRAM: " + root.vramUsed.toFixed(1) + " GB • " + root.gpuTemp.toFixed(0) + "°C"
                            font.pixelSize: 10
                            color: "#64748B"
                        }
                    }
                }

                // FPS & V-Sync Box
                GlassPanel {
                    width: 195
                    height: 85
                    panelColor: "#1A2234"
                    cornerRadius: 10
                    Column {
                        anchors.centerIn: parent
                        spacing: 4
                        Text { text: "GAMESCOPE V-SYNC"; font.pixelSize: 10; font.bold: true; color: "#94A3B8" }
                        Text {
                            text: root.fpsVal.toFixed(1) + " FPS"
                            font.pixelSize: 22
                            font.bold: true
                            color: "#4ADE80"
                        }
                        Text {
                            text: "Frame Time: " + root.frameTimeVal.toFixed(1) + " ms"
                            font.pixelSize: 10
                            color: "#64748B"
                        }
                    }
                }
            }

            // Power / Mode Quick Actions
            Column {
                spacing: 10
                width: parent.width

                Text {
                    text: "PERFORMANCE PROFILE"
                    font.pixelSize: 11
                    font.bold: true
                    color: "#94A3B8"
                }

                Row {
                    spacing: 14

                    // Esports Button
                    Rectangle {
                        width: 120
                        height: 36
                        radius: 8
                        color: root.currentProfile === "esports" ? "#00F0FF" : "#1E293B"
                        border.color: root.currentProfile === "esports" ? "#00F0FF" : "#334155"
                        border.width: 1
                        Text {
                            anchors.centerIn: parent
                            text: "Esports (Low Lat)"
                            font.pixelSize: 11
                            font.bold: true
                            color: root.currentProfile === "esports" ? "#06080C" : "#94A3B8"
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (typeof telemetryBackend !== "undefined") {
                                    telemetryBackend.setProfile("esports")
                                }
                            }
                        }
                    }

                    // Balanced Button
                    Rectangle {
                        width: 120
                        height: 36
                        radius: 8
                        color: root.currentProfile === "balanced" ? "#00F0FF" : "#1E293B"
                        border.color: root.currentProfile === "balanced" ? "#00F0FF" : "#334155"
                        border.width: 1
                        Text {
                            anchors.centerIn: parent
                            text: "Balanced"
                            font.pixelSize: 11
                            font.bold: true
                            color: root.currentProfile === "balanced" ? "#06080C" : "#94A3B8"
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (typeof telemetryBackend !== "undefined") {
                                    telemetryBackend.setProfile("balanced")
                                }
                            }
                        }
                    }

                    // Power Saver Button
                    Rectangle {
                        width: 120
                        height: 36
                        radius: 8
                        color: root.currentProfile === "powersave" ? "#00F0FF" : "#1E293B"
                        border.color: root.currentProfile === "powersave" ? "#00F0FF" : "#334155"
                        border.width: 1
                        Text {
                            anchors.centerIn: parent
                            text: "Power Saver"
                            font.pixelSize: 11
                            font.bold: true
                            color: root.currentProfile === "powersave" ? "#06080C" : "#94A3B8"
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (typeof telemetryBackend !== "undefined") {
                                    telemetryBackend.setProfile("powersave")
                                }
                            }
                        }
                    }
                }
            }

            // Hotkey Hint Footer
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Press [ Ctrl + G ] or [ Esc ] anytime to dismiss HUD"
                font.pixelSize: 11
                color: "#64748B"
            }
        }
    }
}
