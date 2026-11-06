import QtQuick

Item {
    id: root
    anchors.fill: parent

    property color activeAccent: "#00F0FF"
    property string activeTitle: ""

    // Deep Obsidian Base
    Rectangle {
        anchors.fill: parent
        color: "#06080C"
    }

    // Dynamic Atmospheric Ambient Glow Layer 1
    Rectangle {
        id: ambientGlow1
        width: parent.width * 0.9
        height: parent.height * 0.9
        anchors.centerIn: parent
        radius: width / 2
        opacity: 0.18
        color: root.activeAccent

        Behavior on color {
            ColorAnimation { duration: 450; easing.type: Easing.OutQuad }
        }
    }

    // Dynamic Atmospheric Ambient Glow Layer 2 (Offset Top-Right)
    Rectangle {
        id: ambientGlow2
        width: parent.width * 0.5
        height: parent.height * 0.6
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: -100
        radius: width / 2
        opacity: 0.12
        color: root.activeAccent

        Behavior on color {
            ColorAnimation { duration: 600; easing.type: Easing.OutCubic }
        }
    }

    // Vignette Shadow Overlay (Deep Obsidian Edges)
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#E606080C" }
            GradientStop { position: 0.35; color: "#660B0E14" }
            GradientStop { position: 0.75; color: "#9906080C" }
            GradientStop { position: 1.0; color: "#F206080C" }
        }
    }
}
