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
    signal settingsRequested()
    signal powerMenuRequested()

    // Real-time values bound directly to backend if present, else fallback
    readonly property real cpuVal: (typeof telemetryBackend !== "undefined") ? telemetryBackend.cpuUsage : 18.5
    readonly property real ramVal: (typeof telemetryBackend !== "undefined") ? telemetryBackend.ramUsed : 4.0
    readonly property int batVal: (typeof telemetryBackend !== "undefined") ? telemetryBackend.battery : 94
    readonly property bool chargingVal: (typeof telemetryBackend !== "undefined") ? telemetryBackend.charging : true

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

        // Right side: Telemetry, Battery, Clock, Desktop Mode, Settings, Power
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 14

            // Live Dynamic Hardware Telemetry
            Row {
                spacing: 12
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    text: "CPU: " + root.cpuVal.toFixed(1) + "%"
                    font.pixelSize: 12
                    font.bold: true
                    color: root.cpuVal > 80 ? "#EF4444" : "#00F0FF"
                }

                Text {
                    text: "RAM: " + root.ramVal.toFixed(1) + "G"
                    font.pixelSize: 12
                    font.bold: true
                    color: "#38BDF8"
                }

                Text {
                    text: "BAT: " + root.batVal + "%" + (root.chargingVal ? " ⚡" : "")
                    font.pixelSize: 12
                    font.bold: true
                    color: root.batVal < 20 ? "#EF4444" : "#4ADE80"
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
                font.pixelSize: 12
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
                width: desktopBtnText.width + 18
                radius: 8
                color: desktopMouse.containsMouse ? "#00F0FF" : "#1E293B"
                border.color: "#00F0FF"
                border.width: 1
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    id: desktopBtnText
                    anchors.centerIn: parent
                    text: "Desktop Mode"
                    font.pixelSize: 11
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

            // Settings Button
            Rectangle {
                width: 30
                height: 30
                radius: 8
                color: setMouse.containsMouse ? "#00F0FF" : "#161F30"
                border.color: "#334155"
                border.width: 1
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    anchors.centerIn: parent
                    text: "⚙"
                    font.pixelSize: 14
                    color: setMouse.containsMouse ? "#06080C" : "#F8FAFC"
                }

                MouseArea {
                    id: setMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.settingsRequested()
                }
            }

            // Power Button
            Rectangle {
                width: 30
                height: 30
                radius: 8
                color: pwrMouse.containsMouse ? "#EF4444" : "#1A0608"
                border.color: "#EF4444"
                border.width: 1
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    anchors.centerIn: parent
                    text: "⏻"
                    font.pixelSize: 14
                    color: pwrMouse.containsMouse ? "#FFFFFF" : "#EF4444"
                }

                MouseArea {
                    id: pwrMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.powerMenuRequested()
                }
            }
        }
    }
}
