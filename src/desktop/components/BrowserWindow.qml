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

    property string currentUrl: "https://itch.io/games/platform-linux"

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
            Text { text: "🌐"; font.pixelSize: 14 }
            Text {
                text: "ARENA Web Navigator"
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

    // URL Address Bar
    Rectangle {
        id: urlBar
        height: 40
        anchors.top: titleBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 8
        radius: 8
        color: "#101622"
        border.color: urlInput.activeFocus ? "#EF4444" : "#1E293B"
        border.width: 1

        Row {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            spacing: 10

            Text {
                text: "🔒"
                font.pixelSize: 12
                anchors.verticalCenter: parent.verticalCenter
            }

            TextInput {
                id: urlInput
                width: parent.width - 140
                height: parent.height
                verticalAlignment: TextInput.AlignVCenter
                text: root.currentUrl
                font.pixelSize: 12
                color: "#F8FAFC"
                selectByMouse: true
                Keys.onReturnPressed: navigateTo(urlInput.text)
            }

            Rectangle {
                width: 90; height: 26; radius: 6; color: "#EF4444"
                anchors.verticalCenter: parent.verticalCenter
                Text { anchors.centerIn: parent; text: "Open ↗"; font.pixelSize: 11; font.bold: true; color: "#FFFFFF" }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onClicked: navigateTo(urlInput.text)
                }
            }
        }
    }

    // Quick Bookmarks Grid
    Column {
        anchors.top: urlBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 24
        spacing: 20

        Text {
            text: "QUICK GAMING & SYSTEM BOOKMARKS"
            font.pixelSize: 11
            font.bold: true
            font.letterSpacing: 1.5
            color: "#EF4444"
        }

        Grid {
            columns: 2
            spacing: 16
            width: parent.width

            Repeater {
                model: [
                    { "name": "itch.io (DRM-Free Indie Games)", "url": "https://itch.io/games/platform-linux", "desc": "Browse & download native Linux and indie releases" },
                    { "name": "ProtonDB (Compatibility)", "url": "https://www.protondb.com", "desc": "Check Steam Play & Proton compatibility reports" },
                    { "name": "ARENA OS GitHub Repository", "url": "https://github.com/dipteshrpradhan/temp_OS", "desc": "View source code, ADRs, and build workflows" },
                    { "name": "Fedora bootc Documentation", "url": "https://docs.fedoraproject.org/en-US/bootc/", "desc": "Immutable container OS architecture reference" }
                ]

                delegate: Rectangle {
                    width: 330
                    height: 82
                    radius: 12
                    color: bmMouse.containsMouse ? "#1A0608" : "#0D121D"
                    border.color: bmMouse.containsMouse ? "#EF4444" : "#1E293B"
                    border.width: 1

                    Column {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 4
                        Text { text: modelData.name; font.pixelSize: 13; font.bold: true; color: "#F8FAFC" }
                        Text { text: modelData.desc; font.pixelSize: 11; color: "#94A3B8"; wrapMode: Text.WordWrap; width: parent.width }
                    }

                    MouseArea {
                        id: bmMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            urlInput.text = modelData.url
                            navigateTo(modelData.url)
                        }
                    }
                }
            }
        }
    }

    function navigateTo(url) {
        root.currentUrl = url
        if (typeof desktopBackend !== "undefined") {
            desktopBackend.openExternalBrowser(url)
        }
    }

    function openWindow() {
        root.visible = true
    }
}
