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

            // Real-Time Telemetry Grid (Safe bound to TelemetryData)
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
                            text: ((typeof TelemetryData !== "undefined" && TelemetryData.cpuUsagePercent !== undefined) ? TelemetryData.cpuUsagePercent.toFixed(1) : "18.5") + " %"
                            font.pixelSize: 22
                            font.bold: true
                            color: ((typeof TelemetryData !== "undefined" && TelemetryData.cpuUsagePercent > 80) ? "#EF4444" : "#00F0FF")
                        }
                        Text {
                            text: "Temp: " + ((typeof TelemetryData !== "undefined" && TelemetryData.cpuTempC !== undefined) ? TelemetryData.cpuTempC.toFixed(0) : "48") + "°C • " +
                                  ((typeof TelemetryData !== "undefined" && TelemetryData.cpuFreqGhz !== undefined) ? TelemetryData.cpuFreqGhz.toFixed(1) : "4.2") + " GHz"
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
                            text: ((typeof TelemetryData !== "undefined" && TelemetryData.gpuUsagePercent !== undefined) ? TelemetryData.gpuUsagePercent.toFixed(1) : "34.0") + " %"
                            font.pixelSize: 22
                            font.bold: true
                            color: "#38BDF8"
                        }
                        Text {
                            text: "VRAM: " + ((typeof TelemetryData !== "undefined" && TelemetryData.vramUsedGb !== undefined) ? TelemetryData.vramUsedGb.toFixed(1) : "1.8") + " GB • " +
                                  ((typeof TelemetryData !== "undefined" && TelemetryData.gpuTempC !== undefined) ? TelemetryData.gpuTempC.toFixed(0) : "55") + "°C"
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
                            text: ((typeof TelemetryData !== "undefined" && TelemetryData.fps !== undefined) ? TelemetryData.fps.toFixed(1) : "60.0") + " FPS"
                            font.pixelSize: 22
                            font.bold: true
                            color: "#4ADE80"
                        }
                        Text {
                            text: "Frame Time: " + ((typeof TelemetryData !== "undefined" && TelemetryData.frameTimeMs !== undefined) ? TelemetryData.frameTimeMs.toFixed(1) : "16.6") + " ms"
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
                        color: (typeof TelemetryData !== "undefined" && TelemetryData.activeProfile === "esports") ? "#00F0FF" : "#1E293B"
                        border.color: (typeof TelemetryData !== "undefined" && TelemetryData.activeProfile === "esports") ? "#00F0FF" : "#334155"
                        border.width: 1
                        Text {
                            anchors.centerIn: parent
                            text: "Esports (Low Lat)"
                            font.pixelSize: 11
                            font.bold: true
                            color: (typeof TelemetryData !== "undefined" && TelemetryData.activeProfile === "esports") ? "#06080C" : "#94A3B8"
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (typeof TelemetryData !== "undefined") {
                                    TelemetryData.setProfile("esports")
                                }
                            }
                        }
                    }

                    // Balanced Button
                    Rectangle {
                        width: 120
                        height: 36
                        radius: 8
                        color: (typeof TelemetryData !== "undefined" && TelemetryData.activeProfile === "balanced") ? "#00F0FF" : "#1E293B"
                        border.color: (typeof TelemetryData !== "undefined" && TelemetryData.activeProfile === "balanced") ? "#00F0FF" : "#334155"
                        border.width: 1
                        Text {
                            anchors.centerIn: parent
                            text: "Balanced"
                            font.pixelSize: 11
                            font.bold: true
                            color: (typeof TelemetryData !== "undefined" && TelemetryData.activeProfile === "balanced") ? "#06080C" : "#94A3B8"
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (typeof TelemetryData !== "undefined") {
                                    TelemetryData.setProfile("balanced")
                                }
                            }
                        }
                    }

                    // Power Saver Button
                    Rectangle {
                        width: 120
                        height: 36
                        radius: 8
                        color: (typeof TelemetryData !== "undefined" && TelemetryData.activeProfile === "powersave") ? "#00F0FF" : "#1E293B"
                        border.color: (typeof TelemetryData !== "undefined" && TelemetryData.activeProfile === "powersave") ? "#00F0FF" : "#334155"
                        border.width: 1
                        Text {
                            anchors.centerIn: parent
                            text: "Power Saver"
                            font.pixelSize: 11
                            font.bold: true
                            color: (typeof TelemetryData !== "undefined" && TelemetryData.activeProfile === "powersave") ? "#06080C" : "#94A3B8"
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (typeof TelemetryData !== "undefined") {
                                    TelemetryData.setProfile("powersave")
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
