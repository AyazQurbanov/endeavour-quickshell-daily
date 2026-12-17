pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string homeDir: Quickshell.env("HOME") || ""
    readonly property string configDir: homeDir + "/.config/quickshell"
    readonly property string baseConfigPath: decodeURIComponent(Qt.resolvedUrl("../config.json").toString().replace("file://", ""))
    readonly property string localConfigPath: configDir + "/config.local.json"

    property var _baseData: ({})
    property var _localData: ({})

    property string themeName: "crimson-fissure"
    property bool themeSyncWallpaper: true
    property string city: "Baku"
    property string temperatureUnit: "C"
    property string idleTitle: "totally not hyprland"
    property var workspaceLabels: ["I", "II", "III", "IV", "V", "VI"]
    property string avatarPath: "~/.local/share/endeavour-quickshell-daily/assets/avatar.png"
    property string wallpaperPath: "~/.local/share/endeavour-quickshell-daily/assets/wallpapers/crimson-fissure.png"
    property int nightLightTemperature: 4500
    property bool lyricsEnabled: true
    property bool lyricsAboveWindows: false
    property int weatherRefreshMinutes: 20
    property string terminal: "kitty"
    property string editor: ""

    readonly property url avatarUrl: toFileUrl(avatarPath)
    readonly property url wallpaperUrl: toFileUrl(wallpaperPath)

    function expandPath(rawPath) {
        if (!rawPath || typeof rawPath !== "string")
            return "";
        if (rawPath === "~")
            return root.homeDir;
        if (rawPath.startsWith("~/"))
            return root.homeDir + rawPath.slice(1);
        return rawPath;
    }

    function toFileUrl(rawPath) {
        const expanded = expandPath(rawPath);
        if (!expanded)
            return "";
        if (expanded.indexOf("://") !== -1)
            return expanded;
        return "file://" + expanded;
    }

    function scriptPath(name) {
        const urlStr = Qt.resolvedUrl("../scripts/" + name).toString();
        return decodeURIComponent(urlStr.replace("file://", ""));
    }

    function iconUrl(name) {
        return Qt.resolvedUrl("../icons/" + name);
    }

    function _applyMerged() {
        const merged = Object.assign({}, root._baseData, root._localData);
        const baseLyrics = (root._baseData && typeof root._baseData.lyrics === "object") ? root._baseData.lyrics : {};
        const localLyrics = (root._localData && typeof root._localData.lyrics === "object") ? root._localData.lyrics : {};
        const lyrics = Object.assign({}, baseLyrics, localLyrics);

        root.themeName = typeof merged.theme === "string" && merged.theme.trim().length > 0 ? merged.theme.trim() : "crimson-fissure";
        root.themeSyncWallpaper = merged.themeSyncWallpaper !== undefined ? Boolean(merged.themeSyncWallpaper) : true;
        root.city = typeof merged.city === "string" && merged.city.trim().length > 0 ? merged.city.trim() : "Baku";
        root.temperatureUnit = (typeof merged.temperatureUnit === "string" && merged.temperatureUnit.toUpperCase() === "F") ? "F" : "C";
        root.idleTitle = typeof merged.idleTitle === "string" ? merged.idleTitle : "totally not hyprland";
        if (Array.isArray(merged.workspaceLabels) && merged.workspaceLabels.length > 0)
            root.workspaceLabels = merged.workspaceLabels;
        if (typeof merged.avatarPath === "string" && merged.avatarPath.length > 0)
            root.avatarPath = merged.avatarPath;
        if (typeof merged.wallpaperPath === "string" && merged.wallpaperPath.length > 0)
            root.wallpaperPath = merged.wallpaperPath;
        if (typeof merged.nightLightTemperature === "number" && merged.nightLightTemperature >= 1500 && merged.nightLightTemperature <= 6500)
            root.nightLightTemperature = Math.round(merged.nightLightTemperature);
        root.lyricsEnabled = lyrics.enabled !== undefined ? Boolean(lyrics.enabled) : true;
        root.lyricsAboveWindows = lyrics.aboveWindows !== undefined ? Boolean(lyrics.aboveWindows) : false;
        if (typeof merged.weatherRefreshMinutes === "number" && merged.weatherRefreshMinutes >= 2)
            root.weatherRefreshMinutes = Math.round(merged.weatherRefreshMinutes);
        if (typeof merged.terminal === "string" && merged.terminal.length > 0)
            root.terminal = merged.terminal;
        root.editor = typeof merged.editor === "string" ? merged.editor : "";
    }

    FileView {
        id: baseFile
        path: root.baseConfigPath
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const parsed = JSON.parse(text());
                if (parsed && typeof parsed === "object") {
                    root._baseData = parsed;
                    root._applyMerged();
                }
            } catch (err) {
                console.warn("Config: failed to parse config.json:", err);
            }
        }
    }

    FileView {
        id: localFile
        path: root.localConfigPath
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const parsed = JSON.parse(text());
                if (parsed && typeof parsed === "object") {
                    root._localData = parsed;
                    root._applyMerged();
                }
            } catch (err) {
                console.warn("Config: failed to parse config.local.json:", err);
            }
        }
        onLoadFailed: {
            root._localData = ({});
            root._applyMerged();
        }
    }
}
