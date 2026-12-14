import QtQuick

Rectangle {
    id: root

    property color panelColor: "#B30B0E14"   // Translucent obsidian
    property color panelBorderColor: "#1E293B" // Subtle border
    property color glowColor: "#00F0FF"
    property bool isHighlighted: false
    property int cornerRadius: 14

    color: panelColor
    radius: cornerRadius
    border.color: isHighlighted ? glowColor : panelBorderColor
    border.width: isHighlighted ? 2 : 1

    Behavior on border.color {
        ColorAnimation { duration: 180 }
    }
}
