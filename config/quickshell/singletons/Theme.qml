pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string _catalogPath: decodeURIComponent(Qt.resolvedUrl("../themes.json").toString().replace("file://", ""))

    readonly property var _fallbackTheme: ({
        id: "crimson-fissure",
        name: "Crimson Fissure",
        description: "Smoky plum & coral glow",
        wallpaper: "crimson-fissure.png",
        base: "#100c0d",
        popup: "#1a1214",
        menu: "#181113",
        card: "#281d1f",
        cardSolid: "#22181a",
        cardHover: "#342628",
        tile: "#2a1e20",
        tileHover: "#38282b",
        tray: "#241a1c",
        lyrics: "#0e0a0b",
        tint: "#ffd0c8",
        accent: "#e07a6c",
        accentHover: "#e98a7d",
        accentAlt: "#b85750",
        onAccent: "#181011",
        danger: "#e0615c",
        textPrimary: "#f2e9e7",
        textSecondary: "#cfc3c1",
        textMuted: "#8f8180",
        textDim: "#6c605f"
    })

    property var themes: [_fallbackTheme]
    property string defaultThemeId: "crimson-fissure"

    readonly property var activeTheme: {
        const list = root.themes || [];
        const wanted = Config.themeName || root.defaultThemeId;
        for (let i = 0; i < list.length; i++) {
            if (list[i] && list[i].id === wanted)
                return list[i];
        }
        return list.length > 0 && list[0] ? list[0] : root._fallbackTheme;
    }

    readonly property string currentId: activeTheme.id || root._fallbackTheme.id
    readonly property string currentName: activeTheme.name || root._fallbackTheme.name
    readonly property string currentDescription: activeTheme.description || root._fallbackTheme.description

    function withAlpha(hex, alpha) {
        const c = Qt.color(hex || "#100c0d");
        return Qt.rgba(c.r, c.g, c.b, alpha);
    }

    function _pick(key) {
        const val = root.activeTheme ? root.activeTheme[key] : "";
        return (typeof val === "string" && val.length > 0) ? val : root._fallbackTheme[key];
    }

    FileView {
        id: themesFile
        path: root._catalogPath
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const parsed = JSON.parse(text());
                if (parsed && Array.isArray(parsed.themes) && parsed.themes.length > 0) {
                    if (typeof parsed.defaultTheme === "string" && parsed.defaultTheme.length > 0)
                        root.defaultThemeId = parsed.defaultTheme;
                    root.themes = parsed.themes;
                }
            } catch (err) {
                console.warn("Theme: failed to parse themes.json:", err);
            }
        }
    }

    // Surfaces (writable so Behavior smoothly cross-fades on theme change)
    property color barBg: withAlpha(_pick("base"), 0.84)
    property color barBorder: withAlpha(_pick("tint"), 0.08)
    property color popupBg: withAlpha(_pick("popup"), 0.90)
    property color menuBg: withAlpha(_pick("menu"), 0.95)
    property color cardBg: withAlpha(_pick("card"), 0.82)
    property color cardBgSolid: withAlpha(_pick("cardSolid"), 0.96)
    property color cardBgHover: withAlpha(_pick("cardHover"), 0.88)
    property color tileBg: withAlpha(_pick("tile"), 0.84)
    property color tileBgHover: withAlpha(_pick("tileHover"), 0.92)
    property color trayBg: withAlpha(_pick("tray"), 0.84)
    property color lyricsBg: withAlpha(_pick("lyrics"), 0.44)
    property color lyricsBorder: withAlpha(_pick("tint"), 0.05)
    property color hoverOverlay: withAlpha(_pick("tint"), 0.08)
    property color borderSubtle: withAlpha(_pick("tint"), 0.14)
    property color borderFaint: withAlpha(_pick("tint"), 0.08)
    property color separator: withAlpha(_pick("tint"), 0.11)
    property color shadowColor: Qt.rgba(0, 0, 0, 0.52)

    // Media card scrim & controls
    property color scrimMid: withAlpha(_pick("cardSolid"), 0.56)
    property color scrimLow: withAlpha(_pick("cardSolid"), 0.18)
    property color scrimMin: withAlpha(_pick("cardSolid"), 0.10)
    property color controlsBg: withAlpha(_pick("base"), 0.76)
    property color progressTrack: withAlpha(_pick("tint"), 0.09)

    // Accents
    property color accent: Qt.color(_pick("accent"))
    property color accentHover: Qt.color(_pick("accentHover"))
    property color accentAlt: Qt.color(_pick("accentAlt"))
    property color accentSoft: withAlpha(_pick("accent"), 0.20)
    property color accentBorder: withAlpha(_pick("accent"), 0.45)
    property color onAccent: Qt.color(_pick("onAccent"))
    property color danger: Qt.color(_pick("danger"))
    property color dangerSoft: withAlpha(_pick("danger"), 0.22)

    // Text hierarchy
    property color textPrimary: Qt.color(_pick("textPrimary"))
    property color textSecondary: Qt.color(_pick("textSecondary"))
    property color textMuted: Qt.color(_pick("textMuted"))
    property color textDim: Qt.color(_pick("textDim"))
    property color textLyrics: withAlpha(_pick("textPrimary"), 0.48)

    Behavior on barBg { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on barBorder { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on popupBg { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on menuBg { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on cardBg { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on cardBgSolid { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on cardBgHover { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on tileBg { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on tileBgHover { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on trayBg { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on lyricsBg { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on lyricsBorder { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on hoverOverlay { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on borderSubtle { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on borderFaint { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on separator { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on scrimMid { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on scrimLow { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on scrimMin { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on controlsBg { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on progressTrack { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on accent { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on accentHover { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on accentAlt { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on accentSoft { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on accentBorder { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on onAccent { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on danger { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on dangerSoft { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on textPrimary { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on textSecondary { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on textMuted { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on textDim { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }
    Behavior on textLyrics { ColorAnimation { duration: root.animNormal; easing.type: Easing.OutCubic } }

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
