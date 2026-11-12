import QtQuick

Rectangle {
    id: root
    width: 660
    height: 400
    radius: 14
    color: "#F206080C"
    border.color: "#EF4444"
    border.width: 1.5
    visible: false

    property string historyText: "ARENA OS Interactive Shell [Version 1.0]\nType 'help' or 'neofetch' to begin.\n"
    property var cmdHistory: []
    property int historyIdx: -1

    // Draggable Header Bar
    Rectangle {
        id: titleBar
        width: parent.width
        height: 36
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
            spacing: 8
            Text { text: "⚡"; font.pixelSize: 13 }
            Text {
                text: "Terminal — " + ((typeof desktopBackend !== "undefined") ? desktopBackend.currentPath : "~")
                font.pixelSize: 12
                font.bold: true
                color: "#EF4444"
                elide: Text.ElideMiddle
                width: 480
            }
        }

        // Close button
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

    // Output Log Area
    Flickable {
        id: outputScroll
        anchors.top: titleBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: inputRow.top
        anchors.margins: 12
        contentHeight: outputText.height
        clip: true

        Text {
            id: outputText
            width: outputScroll.width
            text: root.historyText
            font.family: "Consolas, Monospace"
            font.pixelSize: 12
            color: "#E2E8F0"
            wrapMode: Text.WrapAnywhere
        }

        onContentHeightChanged: {
            if (contentHeight > height) {
                contentY = contentHeight - height
            }
        }
    }

    // Command Prompt Input Row
    Rectangle {
        id: inputRow
        height: 36
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 10
        radius: 8
        color: "#101622"
        border.color: cmdInput.activeFocus ? "#EF4444" : "#1E293B"
        border.width: 1

        Row {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            spacing: 8

            Text {
                text: "gamer@arena:~$"
                font.family: "Consolas, Monospace"
                font.pixelSize: 12
                font.bold: true
                color: "#EF4444"
                anchors.verticalCenter: parent.verticalCenter
            }

            TextInput {
                id: cmdInput
                width: parent.width - 130
                height: parent.height
                verticalAlignment: TextInput.AlignVCenter
                font.family: "Consolas, Monospace"
                font.pixelSize: 12
                color: "#FFFFFF"
                focus: root.visible
                selectByMouse: true

                Keys.onReturnPressed: executeCommand()
                Keys.onEnterPressed: executeCommand()
                Keys.onUpPressed: {
                    if (root.cmdHistory.length > 0 && root.historyIdx < root.cmdHistory.length - 1) {
                        root.historyIdx++
                        cmdInput.text = root.cmdHistory[root.cmdHistory.length - 1 - root.historyIdx]
                    }
                }
                Keys.onDownPressed: {
                    if (root.historyIdx > 0) {
                        root.historyIdx--
                        cmdInput.text = root.cmdHistory[root.cmdHistory.length - 1 - root.historyIdx]
                    } else {
                        root.historyIdx = -1
                        cmdInput.text = ""
                    }
                }
            }
        }
    }

    function executeCommand() {
        var cmd = cmdInput.text.trim()
        cmdInput.text = ""
        root.historyIdx = -1

        if (cmd === "") return

        root.cmdHistory.push(cmd)

        if (cmd === "clear" || cmd === "cls") {
            root.historyText = ""
            return
        }

        root.historyText += "\ngamer@arena:~$ " + cmd + "\n"

        if (typeof desktopBackend !== "undefined") {
            var result = desktopBackend.runCommand(cmd)
            if (result !== "") {
                root.historyText += result + "\n"
            }
        } else {
            root.historyText += "[Preview mode: runCommand unavailable]\n"
        }
    }

    function openWindow() {
        root.visible = true
        cmdInput.forceActiveFocus()
    }
}
