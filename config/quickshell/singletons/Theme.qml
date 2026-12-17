pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    // Surfaces (smoky charcoal-plum translucent glass matching crimson-fissure wallpaper)
    readonly property color barBg: Qt.rgba(16 / 255, 12 / 255, 13 / 255, 0.84)
    readonly property color barBorder: Qt.rgba(255 / 255, 208 / 255, 200 / 255, 0.08)
    readonly property color popupBg: Qt.rgba(26 / 255, 18 / 255, 20 / 255, 0.90)
    readonly property color menuBg: Qt.rgba(24 / 255, 17 / 255, 19 / 255, 0.95)
    readonly property color cardBg: Qt.rgba(40 / 255, 29 / 255, 31 / 255, 0.82)
    readonly property color cardBgSolid: Qt.rgba(34 / 255, 24 / 255, 26 / 255, 0.96)
    readonly property color cardBgHover: Qt.rgba(52 / 255, 38 / 255, 40 / 255, 0.88)
    readonly property color tileBg: Qt.rgba(42 / 255, 30 / 255, 32 / 255, 0.84)
    readonly property color tileBgHover: Qt.rgba(56 / 255, 40 / 255, 43 / 255, 0.92)
    readonly property color trayBg: Qt.rgba(36 / 255, 26 / 255, 28 / 255, 0.84)
    readonly property color lyricsBg: Qt.rgba(14 / 255, 10 / 255, 11 / 255, 0.44)
    readonly property color borderSubtle: Qt.rgba(255 / 255, 208 / 255, 200 / 255, 0.14)
    readonly property color borderFaint: Qt.rgba(255 / 255, 208 / 255, 200 / 255, 0.08)
    readonly property color separator: Qt.rgba(255 / 255, 208 / 255, 200 / 255, 0.11)
    readonly property color shadowColor: Qt.rgba(0, 0, 0, 0.52)

    // Accents
    readonly property color accent: "#e07a6c"
    readonly property color accentHover: "#e98a7d"
    readonly property color accentSoft: Qt.rgba(224 / 255, 122 / 255, 108 / 255, 0.20)
    readonly property color accentBorder: Qt.rgba(224 / 255, 122 / 255, 108 / 255, 0.45)
    readonly property color onAccent: "#181011"
    readonly property color danger: "#e0615c"
    readonly property color dangerSoft: Qt.rgba(224 / 255, 97 / 255, 92 / 255, 0.22)

    // Text hierarchy
    readonly property color textPrimary: "#f2e9e7"
    readonly property color textSecondary: "#cfc3c1"
    readonly property color textMuted: "#8f8180"
    readonly property color textDim: "#6c605f"
    readonly property color textLyrics: Qt.rgba(242 / 255, 233 / 255, 231 / 255, 0.48)

    // Typography
    readonly property string fontSans: "Inter"
    readonly property string fontMono: "JetBrainsMono Nerd Font"

    // Dimensions & spacing
    readonly property int barHeight: 30
    readonly property int dashboardWidth: 378
    readonly property int radiusPopup: 14
    readonly property int radiusCard: 10
    readonly property int radiusTile: 10
    readonly property int radiusItem: 6
    readonly property int paddingPopup: 12
    readonly property int spacingCard: 10

    // Motion
    readonly property int animFast: 120
    readonly property int animNormal: 200
    readonly property int animSlow: 280
}
