import QtQuick

Item {
    id: root
    anchors.fill: parent
    visible: opacity > 0
    opacity: 0.0

    property bool isShown: false
    property bool isFullscreen: false
    property int volumeLevel: 80
    property int targetRefreshRate: 60

    signal fullscreenToggled(bool fullscreen)

    Behavior on opacity {
        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
    }

    onIsShownChanged: {
        root.opacity = isShown ? 1.0 : 0.0
    }

    // Modal Dimmer
    Rectangle {
        anchors.fill: parent
        color: "#AA000000"
        MouseArea {
            anchors.fill: parent
            onClicked: root.isShown = false
        }
    }

    // Settings Window
    GlassPanel {
        width: 640
        height: 460
        anchors.centerIn: parent
        cornerRadius: 20
        panelColor: "#F20B0E14"
        panelBorderColor: "#00F0FF"
        isHighlighted: true

        Column {
            anchors.fill: parent
            anchors.margins: 28
            spacing: 18

            // Header
            Row {
                width: parent.width
                spacing: 14

                Rectangle {
                    width: 34
                    height: 34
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
                        text: "ARENA OS SETTINGS"
                        font.pixelSize: 16
                        font.bold: true
                        font.letterSpacing: 1.5
                        color: "#00F0FF"
                    }
                    Text {
                        text: "Display, Audio, Network & System Information"
                        font.pixelSize: 12
                        color: "#94A3B8"
                    }
                }

                Item { width: 160; height: 1 }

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

            Rectangle { width: parent.width; height: 1; color: "#1E293B" }

            // 1. Display Settings
            Column {
                width: parent.width
                spacing: 8
                Text { text: "DISPLAY & COMPOSITOR"; font.pixelSize: 11; font.bold: true; color: "#94A3B8" }

                Row {
                    width: parent.width
                    spacing: 16

                    // Fullscreen Toggle
                    Rectangle {
                        width: 190
                        height: 42
                        radius: 8
                        color: root.isFullscreen ? "#00F0FF" : "#1A2234"
                        border.color: "#00F0FF"
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: root.isFullscreen ? "Mode: Fullscreen (F11)" : "Mode: Windowed (F11)"
                            font.pixelSize: 12
                            font.bold: true
                            color: root.isFullscreen ? "#06080C" : "#F8FAFC"
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.isFullscreen = !root.isFullscreen
                                root.fullscreenToggled(root.isFullscreen)
                            }
                        }
                    }

                    // Refresh Rate Toggle
                    Rectangle {
                        width: 160
                        height: 42
                        radius: 8
                        color: "#1A2234"
                        border.color: "#334155"
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: "Target Refresh: " + root.targetRefreshRate + " Hz"
                            font.pixelSize: 12
                            font.bold: true
                            color: "#38BDF8"
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (root.targetRefreshRate === 60) root.targetRefreshRate = 120
                                else if (root.targetRefreshRate === 120) root.targetRefreshRate = 144
                                else root.targetRefreshRate = 60
                            }
                        }
                    }
                }
            }

            // 2. Audio Volume
            Column {
                width: parent.width
                spacing: 8
                Text { text: "MASTER AUDIO OUTPUT"; font.pixelSize: 11; font.bold: true; color: "#94A3B8" }

                Row {
                    spacing: 12
                    Rectangle {
                        width: 34; height: 34; radius: 6; color: "#1A2234"; border.color: "#334155"
                        Text { anchors.centerIn: parent; text: "−"; color: "#FFFFFF"; font.bold: true }
                        MouseArea { anchors.fill: parent; onClicked: root.volumeLevel = Math.max(0, root.volumeLevel - 10) }
                    }
                    Rectangle {
                        width: 240; height: 10; radius: 5; color: "#1A2234"; anchors.verticalCenter: parent.verticalCenter
                        Rectangle {
                            width: (parent.width * root.volumeLevel) / 100
                            height: parent.height
                            radius: 5
                            color: "#00F0FF"
                        }
                    }
                    Rectangle {
                        width: 34; height: 34; radius: 6; color: "#1A2234"; border.color: "#334155"
                        Text { anchors.centerIn: parent; text: "+"; color: "#FFFFFF"; font.bold: true }
                        MouseArea { anchors.fill: parent; onClicked: root.volumeLevel = Math.min(100, root.volumeLevel + 10) }
                    }
                    Text {
                        text: root.volumeLevel + "%"
                        font.pixelSize: 13; font.bold: true; color: "#00F0FF"
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            // 3. System Information Box
            GlassPanel {
                width: parent.width
                height: 115
                panelColor: "#121824"
                cornerRadius: 12

                Column {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 6

                    Text { text: "SYSTEM INFORMATION"; font.pixelSize: 10; font.bold: true; color: "#00F0FF" }
                    Text { text: "OS: ARENA OS (Fedora 44 bootc Immutable Base)"; font.pixelSize: 12; color: "#F8FAFC" }
                    Text { text: "Graphics Stack: Mesa EGL / Wayland / DRM KMS"; font.pixelSize: 12; color: "#94A3B8" }
                    Text { text: "Desktop Mode: KDE Plasma Wayland (Crimson-Obsidian)"; font.pixelSize: 12; color: "#94A3B8" }
                }
            }
        }
    }
}
