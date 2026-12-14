import QtQuick

Item {
    id: root
    anchors.fill: parent

    property color activeAccent: "#00F0FF"
    property string activeTitle: ""
    property string heroArtSource: ""

    // Deep Obsidian Base
    Rectangle {
        anchors.fill: parent
        color: "#06080C"
    }

    // Cinematic Game Hero Artwork (Right-aligned with smooth cross-fade)
    Image {
        id: heroImage
        anchors.fill: parent
        source: root.heroArtSource ? Qt.resolvedUrl("../" + root.heroArtSource) : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        smooth: true
        opacity: 0.55

        Behavior on source {
            SequentialAnimation {
                NumberAnimation { target: heroImage; property: "opacity"; to: 0.0; duration: 180 }
                PropertyAction { target: heroImage; property: "source" }
                NumberAnimation { target: heroImage; property: "opacity"; to: 0.55; duration: 250 }
            }
        }
    }

    // Dynamic Atmospheric Ambient Glow Layer 1
    Rectangle {
        id: ambientGlow1
        width: parent.width * 0.9
        height: parent.height * 0.9
        anchors.centerIn: parent
        radius: width / 2
        opacity: 0.20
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
        opacity: 0.15
        color: root.activeAccent

        Behavior on color {
            ColorAnimation { duration: 600; easing.type: Easing.OutCubic }
        }
    }

    // Left Darkening Shield (ensures hero text & buttons have 100% legibility)
    Rectangle {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        width: parent.width * 0.70
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#F206080C" }
            GradientStop { position: 0.65; color: "#CC0B0E14" }
            GradientStop { position: 1.0; color: "#000B0E14" }
        }
    }

    // Vignette Shadow Overlay (Deep Obsidian Edges)
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#E606080C" }
            GradientStop { position: 0.35; color: "#400B0E14" }
            GradientStop { position: 0.75; color: "#8006080C" }
            GradientStop { position: 1.0; color: "#F206080C" }
        }
    }
}
