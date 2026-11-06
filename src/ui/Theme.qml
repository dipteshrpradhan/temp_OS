import QtQuick

pragma Singleton

QtObject {
    // Backgrounds - Deep Obsidian & Translucency
    readonly property color backgroundDark: "#06080C"
    readonly property color backgroundObsidian: "#0B0E14"
    readonly property color backgroundSurface: "#121824"
    readonly property color backgroundTranslucent: "#CC0B0E14"
    readonly property color backgroundCard: "#1A2234"
    readonly property color backgroundCardHover: "#243048"

    // Accents - Cyber Neon Cyan
    readonly property color accentCyan: "#00F0FF"
    readonly property color accentCyanHover: "#33F3FF"
    readonly property color accentCyanGlow: "#6600F0FF"
    readonly property color accentCyanDim: "#007788"

    // Secondary Accents
    readonly property color accentPurple: "#7B2CBF"
    readonly property color accentPink: "#FF007F"
    readonly property color accentGreen: "#39FF14"
    readonly property color accentWarning: "#FFB703"

    // Typography
    readonly property color textPrimary: "#FFFFFF"
    readonly property color textSecondary: "#94A3B8"
    readonly property color textMuted: "#64748B"
    readonly property color textCyan: "#00F0FF"

    // Borders & Glassmorphism
    readonly property color borderSubtle: "#1E293B"
    readonly property color borderCyanGlow: "#00F0FF"
    readonly property int borderRadiusSm: 6
    readonly property int borderRadiusMd: 12
    readonly property int borderRadiusLg: 18

    // Spacing
    readonly property int spacingSm: 8
    readonly property int spacingMd: 16
    readonly property int spacingLg: 24
    readonly property int spacingXl: 36
}
