import QtQuick

Rectangle {
    id: root
    width: 720
    height: 440
    radius: 14
    color: "#F206080C"
    border.color: "#EF4444"
    border.width: 1.5
    visible: false

    property var entriesModel: []
    property string currentDir: ""
    property string previewText: ""
    property string previewFileName: ""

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
            Text { text: "📁"; font.pixelSize: 14 }
            Text {
                text: "ARENA File Explorer"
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

    // Navigation Toolbar
    Rectangle {
        id: navBar
        height: 38
        anchors.top: titleBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 8
        radius: 8
        color: "#101622"

        Row {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            spacing: 8

            // Up Button
            Rectangle {
                width: 56; height: 26; radius: 6; color: "#1A0608"; border.color: "#EF4444"; border.width: 1
                anchors.verticalCenter: parent.verticalCenter
                Text { anchors.centerIn: parent; text: "↑ Up"; font.pixelSize: 11; font.bold: true; color: "#F8FAFC" }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (typeof desktopBackend !== "undefined") {
                            var p = desktopBackend.goUpDirectory()
                            refreshDir(p)
                        }
                    }
                }
            }

            // Home Button
            Rectangle {
                width: 62; height: 26; radius: 6; color: "#1E293B"; border.color: "#334155"; border.width: 1
                anchors.verticalCenter: parent.verticalCenter
                Text { anchors.centerIn: parent; text: "🏠 Home"; font.pixelSize: 11; color: "#F8FAFC" }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (typeof desktopBackend !== "undefined") {
                            var p = desktopBackend.goHomeDirectory()
                            refreshDir(p)
                        }
                    }
                }
            }

            // Current Path Display
            Text {
                text: root.currentDir
                font.pixelSize: 11
                font.family: "Consolas, Monospace"
                color: "#94A3B8"
                elide: Text.ElideLeft
                width: parent.width - 140
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    // Main Split Area: Left Directory List, Right File Preview
    Row {
        anchors.top: navBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 8
        spacing: 8

        // File List
        ListView {
            id: fileList
            width: parent.width * 0.52
            height: parent.height
            clip: true
            model: root.entriesModel
            spacing: 4

            delegate: Rectangle {
                width: fileList.width - 4
                height: 32
                radius: 6
                color: itemMouse.containsMouse ? "#260C0E" : "#0D121D"
                border.color: itemMouse.containsMouse ? "#EF4444" : "transparent"
                border.width: 1

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 10

                    Text {
                        text: modelData.isDir ? "📁" : "📄"
                        font.pixelSize: 13
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: modelData.name
                        font.pixelSize: 12
                        color: modelData.isDir ? "#F8FAFC" : "#CBD5E1"
                        font.bold: modelData.isDir
                        elide: Text.ElideRight
                        width: parent.width - 95
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: modelData.size
                        font.pixelSize: 10
                        color: "#64748B"
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: itemMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (modelData.isDir) {
                            refreshDir(modelData.path)
                        } else if (typeof desktopBackend !== "undefined") {
                            root.previewFileName = modelData.name
                            root.previewText = desktopBackend.readTextFile(modelData.path)
                        }
                    }
                }
            }
        }

        // File Content Previewer
        Rectangle {
            width: parent.width * 0.46
            height: parent.height
            radius: 8
            color: "#090D16"
            border.color: "#1E293B"
            border.width: 1
            clip: true

            Column {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 6

                Text {
                    text: root.previewFileName ? ("Preview: " + root.previewFileName) : "Select any text file to preview"
                    font.pixelSize: 11
                    font.bold: true
                    color: "#EF4444"
                }

                Flickable {
                    width: parent.width
                    height: parent.height - 24
                    contentHeight: previewBody.height
                    clip: true

                    Text {
                        id: previewBody
                        width: parent.width
                        text: root.previewText
                        font.family: "Consolas, Monospace"
                        font.pixelSize: 11
                        color: "#94A3B8"
                        wrapMode: Text.WrapAnywhere
                    }
                }
            }
        }
    }

    function refreshDir(targetPath) {
        if (typeof desktopBackend !== "undefined") {
            root.entriesModel = desktopBackend.listDirectory(targetPath || "")
            root.currentDir = desktopBackend.currentPath
        }
    }

    function openWindow() {
        root.visible = true
        refreshDir("")
    }
}
