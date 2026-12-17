pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var lines: []
    property bool hasSynced: false
    property string _fetchedKey: ""
    property string _pendingKey: ""

    readonly property string currentLine: {
        if (!Config.lyricsEnabled || !MediaState.isPlaying || !hasSynced || lines.length === 0)
            return "";
        const pos = MediaState.position + 0.15;
        let lo = 0;
        let hi = lines.length - 1;
        let idx = -1;
        while (lo <= hi) {
            const mid = (lo + hi) >> 1;
            if (lines[mid].time <= pos) {
                idx = mid;
                lo = mid + 1;
            } else {
                hi = mid - 1;
            }
        }
        if (idx < 0)
            return "";
        return String(lines[idx].text || "").trim();
    }

    readonly property bool active: currentLine.length > 0

    function _scheduleFetch() {
        if (!Config.lyricsEnabled || !MediaState.hasPlayer || MediaState.title.length === 0) {
            root.lines = [];
            root.hasSynced = false;
            root._fetchedKey = "";
            return;
        }
        const key = MediaState.trackKey;
        if (key === root._fetchedKey)
            return;
        root.lines = [];
        root.hasSynced = false;
        fetchDebounce.restart();
    }

    function _runFetch() {
        if (!Config.lyricsEnabled || !MediaState.hasPlayer || MediaState.title.length === 0)
            return;
        const key = MediaState.trackKey;
        if (key === root._fetchedKey)
            return;
        if (lyricsProc.running) {
            lyricsProc.running = false;
        }
        root._pendingKey = key;
        lyricsProc.command = [
            "python3",
            Config.scriptPath("fetch-lyrics.py"),
            "--artist",
            MediaState.artist,
            "--title",
            MediaState.title,
            "--album",
            MediaState.album,
            "--duration",
            String(Math.round(MediaState.length || 0))
        ];
        lyricsProc.running = true;
    }

    Timer {
        id: fetchDebounce
        interval: 350
        repeat: false
        onTriggered: root._runFetch()
    }

    Process {
        id: lyricsProc
        stdout: StdioCollector {
            onStreamFinished: {
                if (root._pendingKey !== MediaState.trackKey)
                    return;
                try {
                    const data = JSON.parse(this.text.trim());
                    root._fetchedKey = root._pendingKey;
                    if (data && data.ok && data.hasSynced && Array.isArray(data.lines) && data.lines.length > 0) {
                        root.lines = data.lines;
                        root.hasSynced = true;
                    } else {
                        root.lines = [];
                        root.hasSynced = false;
                    }
                } catch (err) {
                    root.lines = [];
                    root.hasSynced = false;
                }
            }
        }
    }

    Connections {
        target: MediaState
        function onTrackKeyChanged() {
            root._scheduleFetch();
        }
    }

    Connections {
        target: Config
        function onLyricsEnabledChanged() {
            root._scheduleFetch();
        }
    }

    Component.onCompleted: _scheduleFetch()
}
