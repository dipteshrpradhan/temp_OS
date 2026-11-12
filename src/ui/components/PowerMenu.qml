import QtQuick

Item {
    id: root
    anchors.fill: parent
    visible: opacity > 0
    opacity: 0.0

    property bool isShown: false
    signal lockScreenRequested()
    signal terminalRequested()
    signal restartRequested()
    signal shutdownRequested()

    Behavior on opacity {
        NumberAnimation { duration: 180; easing.type: Easing.OutQuad }
    }

    onIsShownChanged: {
        root.opacity = isShown ? 1.0 : 0.0
    }

    // Dimmer Backdrop
    Rectangle {
        anchors.fill: parent
        color: "#AA000000"
        MouseArea {
            anchors.fill: parent
            onClicked: root.isShown = false
        }
    }

    // Power Dialog Card
    GlassPanel {
        width: 340
        height: 360
        anchors.centerIn: parent
        cornerRadius: 20
        panelColor: "#F20B0E14"
        panelBorderColor: "#EF4444"
        isHighlighted: true

        Column {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 12

            Text {
                text: "POWER & SESSION"
                font.pixelSize: 13
                font.bold: true
                font.letterSpacing: 1.5
                color: "#EF4444"
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Rectangle {
                width: parent.width
                height: 1
                color: "#1E293B"
            }

            // Lock Session
            Rectangle {
                width: parent.width
                height: 48
                radius: 10
                color: lockMouse.containsMouse ? "#1E293B" : "#121824"
                border.color: lockMouse.containsMouse ? "#00F0FF" : "#1E293B"
                border.width: 1

                Row {
                    anchors.centerIn: parent
                    spacing: 10
                    Text { text: "🔒"; font.pixelSize: 15 }
                    Text { text: "Lock Session"; font.pixelSize: 13; font.bold: true; color: "#F8FAFC" }
                }

                MouseArea {
                    id: lockMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.isShown = false
                        root.lockScreenRequested()
                    }
                }
            }

            // Switch to TTY / Terminal
            Rectangle {
                width: parent.width
                height: 48
                radius: 10
                color: ttyMouse.containsMouse ? "#1E293B" : "#121824"
                border.color: ttyMouse.containsMouse ? "#38BDF8" : "#1E293B"
                border.width: 1

                Row {
                    anchors.centerIn: parent
                    spacing: 10
                    Text { text: "⚡"; font.pixelSize: 15 }
                    Text { text: "Drop to Terminal (TTY)"; font.pixelSize: 13; font.bold: true; color: "#F8FAFC" }
                }

                MouseArea {
                    id: ttyMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.isShown = false
                        root.terminalRequested()
                    }
                }
            }

            // Restart System
            Rectangle {
                width: parent.width
                height: 48
                radius: 10
                color: rebootMouse.containsMouse ? "#451A03" : "#121824"
                border.color: rebootMouse.containsMouse ? "#F59E0B" : "#1E293B"
                border.width: 1

                Row {
                    anchors.centerIn: parent
                    spacing: 10
                    Text { text: "🔄"; font.pixelSize: 15 }
                    Text { text: "Restart ARENA OS"; font.pixelSize: 13; font.bold: true; color: "#FBBF24" }
                }

                MouseArea {
                    id: rebootMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.isShown = false
                        root.restartRequested()
                    }
                }
            }

            // Shutdown System
            Rectangle {
                width: parent.width
                height: 48
                radius: 10
                color: shutMouse.containsMouse ? "#450A0A" : "#121824"
                border.color: shutMouse.containsMouse ? "#EF4444" : "#1E293B"
                border.width: 1

                Row {
                    anchors.centerIn: parent
                    spacing: 10
                    Text { text: "⏻"; font.pixelSize: 15; color: "#EF4444" }
                    Text { text: "Shut Down"; font.pixelSize: 13; font.bold: true; color: "#F87171" }
                }

                MouseArea {
                    id: shutMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.isShown = false
                        root.shutdownRequested()
                    }
                }
            }

            // Cancel Button
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Cancel (Esc)"
                font.pixelSize: 12
                color: "#64748B"
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.isShown = false
                }
            }
        }
    }
}
