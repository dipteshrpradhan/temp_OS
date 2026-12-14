import QtQuick

Item {
    id: root
    anchors.fill: parent
    visible: opacity > 0
    opacity: 0.0

    property string userName: "gamer"
    property string targetSession: "Desktop Session (KDE Plasma)"
    signal transitionCompleted()

    Behavior on opacity {
        NumberAnimation { duration: 320; easing.type: Easing.InOutQuad }
    }

    // Full Obsidian Black Fade Screen
    Rectangle {
        anchors.fill: parent
        color: "#040608"

        // Center Content Block
        Column {
            anchors.centerIn: parent
            spacing: 20

            // Animated Crimson Hexagon Pulse with "ARENA" Branding
            Rectangle {
                id: pulseLogo
                width: 140
                height: 52
                radius: 12
                color: "#1A0608"
                border.color: "#EF4444"
                border.width: 2
                anchors.horizontalCenter: parent.horizontalCenter

                Text {
                    anchors.centerIn: parent
                    text: "ARENA"
                    font.pixelSize: 20
                    font.bold: true
                    font.letterSpacing: 3.0
                    color: "#EF4444"
                }

                SequentialAnimation on scale {
                    running: root.visible
                    loops: Animation.Infinite
                    NumberAnimation { to: 1.05; duration: 600; easing.type: Easing.InOutQuad }
                    NumberAnimation { to: 0.97; duration: 600; easing.type: Easing.InOutQuad }
                }
            }

            // User Identity & Session Text
            Column {
                spacing: 6
                anchors.horizontalCenter: parent.horizontalCenter

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "SWITCHING SESSION"
                    font.pixelSize: 11
                    font.bold: true
                    font.letterSpacing: 2.0
                    color: "#EF4444"
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Signed in as: " + root.userName.toUpperCase()
                    font.pixelSize: 18
                    font.bold: true
                    color: "#F8FAFC"
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Preparing " + root.targetSession + "..."
                    font.pixelSize: 13
                    color: "#94A3B8"
                }
            }

            // Loading Progress Bar
            Rectangle {
                width: 220
                height: 4
                radius: 2
                color: "#161B26"
                anchors.horizontalCenter: parent.horizontalCenter

                Rectangle {
                    id: progressBar
                    height: parent.height
                    radius: 2
                    color: "#EF4444"
                    width: 0

                    PropertyAnimation on width {
                        id: barAnim
                        running: false
                        to: 220
                        duration: 1100
                        easing.type: Easing.OutQuad
                        onFinished: root.transitionCompleted()
                    }
                }
            }
        }
    }

    function startTransition(user, session) {
        if (user) root.userName = user
        if (session) root.targetSession = session
        root.opacity = 1.0
        progressBar.width = 0
        barAnim.restart()
    }
}
