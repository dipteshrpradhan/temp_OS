import QtQuick

Item {
    id: root
    width: 260
    height: 380

    property var gameData: null
    property bool isCurrent: false
    signal launched(var game)

    scale: isCurrent ? 1.05 : 1.0

    Behavior on scale {
        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
    }

    GlassPanel {
        anchors.fill: parent
        cornerRadius: 16
        isHighlighted: root.isCurrent
        glowColor: root.gameData ? root.gameData.bannerColor : "#00F0FF"
        panelColor: root.isCurrent ? "#E6162238" : "#B3101624"

        // Poster Visual Card
        Rectangle {
            id: posterArtArea
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 8
            height: parent.height * 0.64
            radius: 12
            clip: true
            color: root.gameData ? root.gameData.accentColor : "#1E293B"

            // Real Poster Art Image
            Image {
                anchors.fill: parent
                source: (root.gameData && root.gameData.posterArt) ? Qt.resolvedUrl("../" + root.gameData.posterArt) : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                smooth: true
            }

            // Subtle Glass Glare
            Rectangle {
                anchors.fill: parent
                radius: 12
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#25FFFFFF" }
                    GradientStop { position: 0.4; color: "#00000000" }
                    GradientStop { position: 1.0; color: "#8006080C" }
                }
            }

            // Genre Badge
            Rectangle {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: 10
                height: 20
                width: genreText.width + 12
                radius: 4
                color: "#E606080C"
                border.color: root.gameData ? root.gameData.bannerColor : "#00F0FF"
                border.width: 1

                Text {
                    id: genreText
                    anchors.centerIn: parent
                    text: root.gameData ? root.gameData.genre : ""
                    font.pixelSize: 10
                    font.bold: true
                    color: root.gameData ? root.gameData.bannerColor : "#00F0FF"
                }
            }
        }

        // Title and Metadata Area
        Column {
            anchors.top: posterArtArea.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 12
            spacing: 4

            Text {
                width: parent.width
                text: root.gameData ? root.gameData.title : ""
                font.pixelSize: 15
                font.bold: true
                elide: Text.ElideRight
                color: root.isCurrent ? "#00F0FF" : "#F8FAFC"
            }

            Text {
                width: parent.width
                text: root.gameData ? root.gameData.developer : ""
                font.pixelSize: 12
                elide: Text.ElideRight
                color: "#94A3B8"
            }

            Item { height: 4; width: 1 }

            Row {
                spacing: 6
                Text {
                    text: "⏱"
                    font.pixelSize: 11
                }
                Text {
                    text: root.gameData ? root.gameData.playtime : "0 hrs"
                    font.pixelSize: 11
                    font.bold: true
                    color: "#38BDF8"
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.launched(root.gameData)
    }
}
