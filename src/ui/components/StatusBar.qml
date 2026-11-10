import QtQuick
import ".."

Item {
    id: root
    height: 54
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    anchors.margins: 20

    signal desktopModeRequested()
    signal hudToggleRequested()

    GlassPanel {
        anchors.fill: parent
        panelColor: "#D90B0E14"
        panelBorderColor: "#1E293B"
        cornerRadius: 12

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            spacing: 14

            // Arena OS Logo Mark
            Rectangle {
                width: 26
                height: 26
                radius: 6
                color: "#00F0FF"
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    anchors.centerIn: parent
                    text: "A"
                    font.pixelSize: 15
                    font.bold: true
                    color: "#06080C"
                }
            }

            Text {
                text: "ARENA OS"
                font.pixelSize: 15
                font.bold: true
                font.letterSpacing: 2.0
                color: "#FFFFFF"
                anchors.verticalCenter: parent.verticalCenter
            }

            Rectangle {
                width: 1
                height: 20
                color: "#334155"
                anchors.verticalCenter: parent.verticalCenter
            }

            // Quick HUD Hint Pill
            Rectangle {
                height: 24
                width: hudHintText.width + 16
                radius: 6
                color: "#161F30"
                border.color: "#00F0FF"
                border.width: 1
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    id: hudHintText
                    anchors.centerIn: parent
                    text: "HUD: Ctrl + G"
                    font.pixelSize: 11
                    font.bold: true
                    color: "#00F0FF"
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.hudToggleRequested()
                }
            }
        }

        // Right side: Telemetry, Battery, Clock, Switch to Desktop
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            spacing: 18

            // Live Dynamic Hardware Telemetry (Safe checks against undefined)
            Row {
                spacing: 14
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    text: "CPU: " + ((typeof TelemetryData !== "undefined" && TelemetryData.cpuUsagePercent !== undefined) ? TelemetryData.cpuUsagePercent.toFixed(1) : "18.5") + "%"
                    font.pixelSize: 12
                    font.bold: true
                    color: ((typeof TelemetryData !== "undefined" && TelemetryData.cpuUsagePercent > 80) ? "#EF4444" : "#00F0FF")
                }

                Text {
                    text: "RAM: " + ((typeof TelemetryData !== "undefined" && TelemetryData.ramUsedGb !== undefined) ? TelemetryData.ramUsedGb.toFixed(1) : "3.2") + "G"
                    font.pixelSize: 12
                    font.bold: true
                    color: "#38BDF8"
                }

                Text {
                    text: {
                        var bat = (typeof TelemetryData !== "undefined" && TelemetryData.batteryPercent !== undefined) ? TelemetryData.batteryPercent : 94
                        var charging = (typeof TelemetryData !== "undefined" && TelemetryData.isBatteryCharging) ? " ⚡" : ""
                        return "BAT: " + bat + "%" + charging
                    }
                    font.pixelSize: 12
                    font.bold: true
                    color: ((typeof TelemetryData !== "undefined" && TelemetryData.batteryPercent < 20) ? "#EF4444" : "#4ADE80")
                }
            }

            Rectangle {
                width: 1
                height: 20
                color: "#334155"
                anchors.verticalCenter: parent.verticalCenter
            }

            // Live Clock
            Text {
                id: clockText
                font.pixelSize: 13
                font.bold: true
                color: "#F8FAFC"
                anchors.verticalCenter: parent.verticalCenter

                function updateTime() {
                    var now = new Date()
                    clockText.text = Qt.formatDateTime(now, "ddd, MMM d  •  hh:mm AP")
                }

                Component.onCompleted: updateTime()
            }

            Timer {
                interval: 1000
                running: true
                repeat: true
                onTriggered: clockText.updateTime()
            }

            Rectangle {
                width: 1
                height: 20
                color: "#334155"
                anchors.verticalCenter: parent.verticalCenter
            }

            // Switch to Desktop Button
            Rectangle {
                height: 30
                width: desktopBtnText.width + 20
                radius: 8
                color: desktopMouse.containsMouse ? "#00F0FF" : "#1E293B"
                border.color: "#00F0FF"
                border.width: 1
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    id: desktopBtnText
                    anchors.centerIn: parent
                    text: "Desktop Mode"
                    font.pixelSize: 12
                    font.bold: true
                    color: desktopMouse.containsMouse ? "#06080C" : "#FFFFFF"
                }

                MouseArea {
                    id: desktopMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.desktopModeRequested()
                }
            }
        }
    }
}
