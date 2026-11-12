import QtQuick

Item {
    id: root
    anchors.fill: parent
    visible: opacity > 0
    opacity: 1.0

    property string expectedUser: "gamer"
    property string expectedPin: "gamer"
    property bool errorState: false
    signal loginSucceeded(string username)
    signal powerMenuRequested()

    Behavior on opacity {
        NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
    }

    // Deep Obsidian Background
    Rectangle {
        anchors.fill: parent
        color: "#040608"
    }

    // Subtle Cyan Ambient Core Glow
    Rectangle {
        width: parent.width * 0.7
        height: parent.height * 0.7
        anchors.centerIn: parent
        radius: width / 2
        opacity: 0.14
        color: "#00F0FF"
    }

    // Top-Right Live Clock & Date
    Column {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 36
        spacing: 2

        Text {
            id: loginTime
            font.pixelSize: 32
            font.bold: true
            color: "#F8FAFC"
            anchors.right: parent.right
        }
        Text {
            id: loginDate
            font.pixelSize: 13
            color: "#94A3B8"
            anchors.right: parent.right
        }

        Timer {
            interval: 1000
            running: root.visible
            repeat: true
            triggeredOnStart: true
            onTriggered: {
                var now = new Date()
                loginTime.text = Qt.formatDateTime(now, "hh:mm AP")
                loginDate.text = Qt.formatDateTime(now, "dddd, MMMM d")
            }
        }
    }

    // Top-Left ARENA OS Badge
    Row {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 36
        spacing: 12

        Rectangle {
            width: 32
            height: 32
            radius: 8
            color: "#00F0FF"
            anchors.verticalCenter: parent.verticalCenter
            Text {
                anchors.centerIn: parent
                text: "A"
                font.pixelSize: 18
                font.bold: true
                color: "#040608"
            }
        }
        Text {
            text: "ARENA OS"
            font.pixelSize: 16
            font.bold: true
            font.letterSpacing: 3.0
            color: "#FFFFFF"
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    // Center Login Card
    GlassPanel {
        width: 380
        height: 410
        anchors.centerIn: parent
        cornerRadius: 22
        panelColor: "#E60B0E14"
        panelBorderColor: root.errorState ? "#EF4444" : "#00F0FF"
        isHighlighted: true

        Column {
            anchors.centerIn: parent
            width: parent.width - 64
            spacing: 18

            // Glowing User Avatar Ring
            Rectangle {
                width: 92
                height: 92
                radius: 46
                color: "#0F172A"
                border.color: root.errorState ? "#EF4444" : "#00F0FF"
                border.width: 2.5
                anchors.horizontalCenter: parent.horizontalCenter

                Text {
                    anchors.centerIn: parent
                    text: "G"
                    font.pixelSize: 38
                    font.bold: true
                    color: "#00F0FF"
                }
            }

            // Username & Subtitle
            Column {
                spacing: 4
                anchors.horizontalCenter: parent.horizontalCenter

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "GAMER"
                    font.pixelSize: 20
                    font.bold: true
                    font.letterSpacing: 2.0
                    color: "#FFFFFF"
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "ARENA Local Profile"
                    font.pixelSize: 12
                    color: "#94A3B8"
                }
            }

            // Password Input Box
            Rectangle {
                width: parent.width
                height: 44
                radius: 10
                color: "#161F30"
                border.color: root.errorState ? "#EF4444" : (pinInput.activeFocus ? "#00F0FF" : "#334155")
                border.width: 1.5

                TextInput {
                    id: pinInput
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    color: "#FFFFFF"
                    font.pixelSize: 14
                    focus: root.visible
                    onTextChanged: root.errorState = false
                    Keys.onReturnPressed: attemptLogin()
                    Keys.onEnterPressed: attemptLogin()

                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        text: "Password (default: gamer) or Enter..."
                        color: "#64748B"
                        font.pixelSize: 12
                        visible: pinInput.text.length === 0
                    }
                }
            }

            // Error label
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.errorState ? "Incorrect password (hint: 'gamer')" : "Press Enter to unlock session"
                font.pixelSize: 11
                color: root.errorState ? "#EF4444" : "#64748B"
            }

            // Unlock Button
            Rectangle {
                width: parent.width
                height: 44
                radius: 10
                color: unlockMouse.containsMouse ? "#33F3FF" : "#00F0FF"

                Text {
                    anchors.centerIn: parent
                    text: "ENTER ARENA"
                    font.pixelSize: 13
                    font.bold: true
                    font.letterSpacing: 1.5
                    color: "#040608"
                }

                MouseArea {
                    id: unlockMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: attemptLogin()
                }
            }
        }
    }

    // Bottom-Right Power Icon
    Rectangle {
        width: 44
        height: 44
        radius: 22
        color: pwrMouse.containsMouse ? "#EF4444" : "#161F30"
        border.color: pwrMouse.containsMouse ? "#EF4444" : "#334155"
        border.width: 1
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 32

        Text {
            anchors.centerIn: parent
            text: "⏻"
            font.pixelSize: 18
            color: pwrMouse.containsMouse ? "#FFFFFF" : "#F87171"
        }

        MouseArea {
            id: pwrMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.powerMenuRequested()
        }
    }

    function attemptLogin() {
        var val = pinInput.text.trim()
        // Allow empty quick-unlock for dev convenience or exact password match
        if (val === "" || val === root.expectedPin) {
            root.errorState = false
            root.opacity = 0.0
            root.loginSucceeded(root.expectedUser)
        } else {
            root.errorState = true
            pinInput.text = ""
        }
    }

    function lockScreen() {
        pinInput.text = ""
        root.errorState = false
        root.opacity = 1.0
        pinInput.forceActiveFocus()
    }
}
