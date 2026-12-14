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
        spacing: 14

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

        // Real Interactive Terminal Console
        DesktopIcon {
            title: "Terminal"
            iconText: "⚡"
            accentColor: "#DC2626"
            onExecuted: {
                terminalWin.openWindow()
            }
        }

        // Real File System Explorer
        DesktopIcon {
            title: "Files"
            iconText: "📁"
            accentColor: "#EF4444"
            onExecuted: {
                fileManagerWin.openWindow()
            }
        }

        // Web Navigator / Browser
        DesktopIcon {
            title: "Web Browser"
            iconText: "🌐"
            accentColor: "#F87171"
            onExecuted: {
                browserWin.openWindow()
            }
        }

        // itch.io Game Store
        DesktopIcon {
            title: "itch.io Store"
            iconText: "🕹️"
            accentColor: "#FA5C5C"
            onExecuted: {
                itchStoreWin.openWindow()
            }
        }
    }

    // 3. Functional Application Windows (Draggable!)
    TerminalWindow {
        id: terminalWin
        x: (root.width - width) / 2 - 40
        y: (root.height - height) / 2 - 30
    }

    FileManagerWindow {
        id: fileManagerWin
        x: (root.width - width) / 2 + 20
        y: (root.height - height) / 2 - 10
    }

    ItchStoreWindow {
        id: itchStoreWin
        x: (root.width - width) / 2
        y: (root.height - height) / 2 - 20
    }

    BrowserWindow {
        id: browserWin
        x: (root.width - width) / 2 + 40
        y: (root.height - height) / 2 + 10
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
                    onClicked: terminalWin.openWindow()
                }
            }

            // Pinned Taskbar App Icons (Launch functional windows)
            Rectangle {
                width: 34; height: 34; radius: 6
                color: terminalWin.visible ? "#260C0E" : "#101622"
                border.color: terminalWin.visible ? "#EF4444" : "transparent"
                Text { anchors.centerIn: parent; text: "⚡"; font.pixelSize: 16 }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: terminalWin.openWindow() }
            }

            Rectangle {
                width: 34; height: 34; radius: 6
                color: fileManagerWin.visible ? "#260C0E" : "#101622"
                border.color: fileManagerWin.visible ? "#EF4444" : "transparent"
                Text { anchors.centerIn: parent; text: "📁"; font.pixelSize: 16 }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: fileManagerWin.openWindow() }
            }

            Rectangle {
                width: 34; height: 34; radius: 6
                color: browserWin.visible ? "#260C0E" : "#101622"
                border.color: browserWin.visible ? "#EF4444" : "transparent"
                Text { anchors.centerIn: parent; text: "🌐"; font.pixelSize: 16 }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: browserWin.openWindow() }
            }

            Rectangle {
                width: 34; height: 34; radius: 6
                color: itchStoreWin.visible ? "#260C0E" : "#101622"
                border.color: itchStoreWin.visible ? "#FA5C5C" : "transparent"
                Text { anchors.centerIn: parent; text: "🕹️"; font.pixelSize: 16 }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: itchStoreWin.openWindow() }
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

    function showDesktop() {
        root.opacity = 1.0
    }

    function hideDesktop() {
        terminalWin.visible = false
        fileManagerWin.visible = false
        itchStoreWin.visible = false
        browserWin.visible = false
        root.opacity = 0.0
    }
}
