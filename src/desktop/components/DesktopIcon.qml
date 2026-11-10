import QtQuick

Item {
    id: root
    width: 100
    height: 100

    property string title: "Shortcut"
    property string iconText: "📁"
    property color accentColor: "#EF4444"
    signal executed()

    Rectangle {
        id: bgCard
        anchors.fill: parent
        radius: 12
        color: mouseArea.containsMouse ? "#4DDC2626" : (mouseArea.pressed ? "#66DC2626" : "transparent")
        border.color: mouseArea.containsMouse ? root.accentColor : "transparent"
        border.width: 1

        Column {
            anchors.centerIn: parent
            spacing: 8

            Rectangle {
                width: 48
                height: 48
                radius: 12
                color: "#1A0608"
                border.color: root.accentColor
                border.width: 1.5
                anchors.horizontalCenter: parent.horizontalCenter

                Text {
                    anchors.centerIn: parent
                    text: root.iconText
                    font.pixelSize: 22
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.title
                font.pixelSize: 11
                font.bold: true
                color: "#FFFFFF"
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                width: 90
            }
        }

        MouseArea {
            id: mouseArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onDoubleClicked: root.executed()
            onClicked: root.executed()
        }
    }
}
