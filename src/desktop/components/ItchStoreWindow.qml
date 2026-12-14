import QtQuick

Rectangle {
    id: root
    width: 740
    height: 460
    radius: 14
    color: "#F206080C"
    border.color: "#EF4444"
    border.width: 1.5
    visible: false

    property string statusText: "Ready • itch.io Indie & DRM-Free Library"
    property var storeCatalog: [
        { "title": "Celeste Classic", "author": "Maddy Makes Games", "size": "45 MB", "genre": "Precision Platformer", "installed": true, "url": "https://itch.io" },
        { "title": "Superhot Prototype", "author": "SUPERHOT Team", "size": "120 MB", "genre": "FPS Puzzle", "installed": false, "url": "https://itch.io" },
        { "title": "Mindustry", "author": "Anuken", "size": "88 MB", "genre": "Factory RTS", "installed": false, "url": "https://anuke.itch.io/mindustry" },
        { "title": "Vampire Survivors (Web)", "author": "poncle", "size": "62 MB", "genre": "Action Roguelite", "installed": true, "url": "https://poncle.itch.io/vampire-survivors" },
        { "title": "OpenRA (Red Alert)", "author": "OpenRA Team", "size": "140 MB", "genre": "Classic RTS", "installed": false, "url": "https://www.openra.net" }
    ]

    // Draggable Title Bar
    Rectangle {
        id: titleBar
        width: parent.width
        height: 38
        radius: 14
        color: "#1A0608"

        MouseArea {
            anchors.fill: parent
            drag.target: root
            drag.minimumX: 0
            drag.minimumY: 0
        }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10
            Text { text: "🕹️"; font.pixelSize: 14 }
            Text {
                text: "itch.io Game Store & Runner"
                font.pixelSize: 12
                font.bold: true
                color: "#EF4444"
            }
        }

        Rectangle {
            width: 24; height: 24; radius: 6; color: "#260C0E"
            anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
            Text { anchors.centerIn: parent; text: "✕"; font.pixelSize: 11; color: "#F87171" }
            MouseArea {
                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                onClicked: root.visible = false
            }
        }
    }

    // Store Header Banner
    Rectangle {
        id: storeBanner
        height: 64
        anchors.top: titleBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 10
        radius: 10
        color: "#14080C"
        border.color: "#3F1218"
        border.width: 1

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 14

            Rectangle {
                width: 38; height: 38; radius: 8; color: "#FA5C5C"
                Text { anchors.centerIn: parent; text: "itch"; font.pixelSize: 12; font.bold: true; color: "#FFFFFF" }
            }

            Column {
                Text { text: "itch.io Storefront Integration"; font.pixelSize: 14; font.bold: true; color: "#FFFFFF" }
                Text { text: root.statusText; font.pixelSize: 11; color: "#94A3B8" }
            }
        }

        // Open Full itch.io Website Button
        Rectangle {
            width: 145; height: 32; radius: 8
            color: "#1E293B"; border.color: "#FA5C5C"; border.width: 1
            anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter
            Text { anchors.centerIn: parent; text: "Browse itch.io Web ↗"; font.pixelSize: 11; font.bold: true; color: "#FA5C5C" }
            MouseArea {
                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (typeof desktopBackend !== "undefined") {
                        desktopBackend.openExternalBrowser("https://itch.io/games/platform-linux")
                    }
                }
            }
        }
    }

    // Store Catalog List
    ListView {
        anchors.top: storeBanner.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 10
        spacing: 8
        clip: true
        model: root.storeCatalog

        delegate: Rectangle {
            width: parent ? parent.width : 700
            height: 62
            radius: 10
            color: "#0D121D"
            border.color: "#1E293B"
            border.width: 1

            Row {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 14

                Rectangle {
                    width: 40; height: 40; radius: 8; color: "#1A0608"; border.color: "#EF4444"
                    Text { anchors.centerIn: parent; text: modelData.title.charAt(0); font.pixelSize: 18; font.bold: true; color: "#EF4444" }
                }

                Column {
                    spacing: 2
                    Text { text: modelData.title; font.pixelSize: 13; font.bold: true; color: "#F8FAFC" }
                    Text { text: modelData.author + "  •  " + modelData.genre + "  •  " + modelData.size; font.pixelSize: 11; color: "#94A3B8" }
                }
            }

            // Action Button (Launch or Download/Install)
            Rectangle {
                width: 110; height: 32; radius: 8
                color: modelData.installed ? "#16A34A" : "#EF4444"
                anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter

                Text {
                    anchors.centerIn: parent
                    text: modelData.installed ? "▶ LAUNCH" : "⬇ INSTALL"
                    font.pixelSize: 11
                    font.bold: true
                    color: "#FFFFFF"
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (modelData.installed) {
                            root.statusText = "Launching " + modelData.title + " via Proton/Native Runner..."
                        } else {
                            root.statusText = "Fetching " + modelData.title + " (" + modelData.size + ") from itch.io..."
                            if (typeof desktopBackend !== "undefined") {
                                desktopBackend.openExternalBrowser(modelData.url)
                            }
                        }
                    }
                }
            }
        }
    }

    function openWindow() {
        root.visible = true
    }
}
