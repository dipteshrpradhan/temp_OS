import QtQuick
import QtQuick.Window
import "components"

Item {
    id: root
    anchors.fill: parent
    visible: opacity > 0
    opacity: 0.0

    signal returnToGamingRequested()

    Behavior on opacity {
        NumberAnimation { duration: 300; easing.type: Easing.InOutQuad }
    }

    // 0. Solid Obsidian Black Background Layer (Ensures 100% opacity, no bleed-through)
    Rectangle {
        anchors.fill: parent
        color: "#040608"
    }

    // 1. Desktop Wallpaper (Crimson Waves & Deep Obsidian 4K)
    Image {
        id: bgWallpaper
        anchors.fill: parent
        source: Qt.resolvedUrl("wallpaper/arena-crimson-4k.png")
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    // 2. Desktop Shortcut Grid (Top-Left)
    Column {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 28
        spacing: 16

        // Return to Gaming Mode Shortcut
        DesktopIcon {
            title: "Return to Gaming Mode"
            iconText: "🎮"
            accentColor: "#EF4444"
            onExecuted: {
                console.log("[DESKTOP] Return to Gaming Mode clicked")
                root.returnToGamingRequested()
            }
        }

        // Terminal Console
        DesktopIcon {
            title: "Terminal"
            iconText: "⚡"
            accentColor: "#DC2626"
            onExecuted: {
                console.log("[DESKTOP] Launching Gamer Terminal...")
                desktopNotify.show("Opening Terminal (Gamer Shell)...")
            }
        }

        // Web Browser
        DesktopIcon {
            title: "Web Browser"
            iconText: "🌐"
            accentColor: "#F87171"
            onExecuted: {
                console.log("[DESKTOP] Launching Web Browser...")
                desktopNotify.show("Opening Web Browser...")
            }
        }

        // Game Store & Mods
        DesktopIcon {
            title: "Game Store"
            iconText: "🕹️"
            accentColor: "#EF4444"
            onExecuted: {
                console.log("[DESKTOP] Launching Game Store / itch.io...")
                desktopNotify.show("Opening Game Store & Mods...")
            }
        }
    }

    // 3. Mock Window (e.g. Terminal or Welcome Window on double-click)
    Rectangle {
        id: sampleWindow
        width: 480
        height: 280
        anchors.centerIn: parent
        radius: 12
        color: "#E60B0E14"
        border.color: "#EF4444"
        border.width: 1.5
        visible: false

        Column {
            anchors.fill: parent

            // Window Header Bar
            Rectangle {
                width: parent.width
                height: 34
                radius: 12
                color: "#1A0608"

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    Text { text: "⚡"; font.pixelSize: 13 }
                    Text {
                        text: "gamer@arena-os: ~"
                        font.pixelSize: 12
                        font.bold: true
                        color: "#EF4444"
                    }
                }

                Rectangle {
                    width: 24
                    height: 24
                    radius: 6
                    color: "#260C0E"
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        anchors.centerIn: parent
                        text: "✕"
                        font.pixelSize: 11
                        color: "#F87171"
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: sampleWindow.visible = false
                    }
                }
            }

            // Window Body
            Text {
                anchors.fill: parent
                anchors.margins: 14
                anchors.topMargin: 44
                text: "[gamer@arena-os ~]$ uname -a\nLinux arena-os 6.13.0-arena #1 SMP PREEMPT_DYNAMIC x86_64\n[gamer@arena-os ~]$ echo 'KDE Plasma Wayland Session active.'\nKDE Plasma Wayland Session active.\n[gamer@arena-os ~]$ _"
                font.family: "Monospace"
                font.pixelSize: 12
                color: "#F8FAFC"
            }
        }
    }

    // 4. KDE Plasma Bottom Taskbar Panel
    Rectangle {
        id: taskbar
        height: 48
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        color: "#F206080C"
        border.color: "#1E2433"
        border.width: 1

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 12

            // KDE Application Launcher Button (Full "ARENA" Mark)
            Rectangle {
                width: 82
                height: 36
                radius: 8
                color: "#1A0608"
                border.color: "#EF4444"
                border.width: 1.5
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    anchors.centerIn: parent
                    text: "ARENA"
                    font.pixelSize: 12
                    font.bold: true
                    font.letterSpacing: 1.5
                    color: "#EF4444"
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sampleWindow.visible = !sampleWindow.visible
                }
            }

            // Pinned Taskbar App Icons
            Rectangle {
                width: 34
                height: 34
                radius: 6
                color: "#101622"
                Text { anchors.centerIn: parent; text: "⚡"; font.pixelSize: 16 }
                MouseArea { anchors.fill: parent; onClicked: sampleWindow.visible = true }
            }

            Rectangle {
                width: 34
                height: 34
                radius: 6
                color: "#101622"
                Text { anchors.centerIn: parent; text: "🌐"; font.pixelSize: 16 }
                MouseArea { anchors.fill: parent; onClicked: desktopNotify.show("Opening Web Browser...") }
            }

            Rectangle {
                width: 34
                height: 34
                radius: 6
                color: "#101622"
                Text { anchors.centerIn: parent; text: "📁"; font.pixelSize: 16 }
                MouseArea { anchors.fill: parent; onClicked: desktopNotify.show("Opening Dolphin File Manager...") }
            }
        }

        // Right Taskbar System Tray
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 16

            // Live Resource Badges
            Row {
                spacing: 10
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    text: "⚡ 60Hz Wayland"
                    font.pixelSize: 11
                    font.bold: true
                    color: "#EF4444"
                }

                Text {
                    text: "🔊 80%"
                    font.pixelSize: 11
                    color: "#94A3B8"
                }

                Text {
                    text: "📶 Wi-Fi"
                    font.pixelSize: 11
                    color: "#94A3B8"
                }
            }

            Rectangle {
                width: 1
                height: 20
                color: "#334155"
                anchors.verticalCenter: parent.verticalCenter
            }

            // Taskbar Digital Clock
            Text {
                id: taskbarClock
                font.pixelSize: 12
                font.bold: true
                color: "#F8FAFC"
                anchors.verticalCenter: parent.verticalCenter

                function updateTime() {
                    var now = new Date()
                    taskbarClock.text = Qt.formatDateTime(now, "hh:mm AP  •  MMM d")
                }

                Component.onCompleted: updateTime()
            }

            Timer {
                interval: 1000
                running: true
                repeat: true
                onTriggered: taskbarClock.updateTime()
            }
        }
    }

    // Quick Notification Pill
    Rectangle {
        id: desktopNotify
        height: 36
        width: notifyMsg.width + 36
        radius: 18
        color: "#E60B0E14"
        border.color: "#EF4444"
        border.width: 1
        anchors.bottom: taskbar.top
        anchors.bottomMargin: 16
        anchors.horizontalCenter: parent.horizontalCenter
        visible: opacity > 0
        opacity: 0.0

        Behavior on opacity {
            NumberAnimation { duration: 180 }
        }

        Text {
            id: notifyMsg
            anchors.centerIn: parent
            font.pixelSize: 12
            font.bold: true
            color: "#EF4444"
        }

        Timer {
            id: notifyTimer
            interval: 2000
            onTriggered: desktopNotify.opacity = 0.0
        }

        function show(msg) {
            notifyMsg.text = msg
            desktopNotify.opacity = 1.0
            notifyTimer.restart()
        }
    }

    function showDesktop() {
        root.opacity = 1.0
    }

    function hideDesktop() {
        root.opacity = 0.0
    }
}
