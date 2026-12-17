pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root

    readonly property var player: {
        const list = Mpris.players ? Mpris.players.values : [];
        if (!list || list.length === 0)
            return null;
        for (let i = 0; i < list.length; i++) {
            if (list[i] && list[i].playbackState === MprisPlaybackState.Playing)
                return list[i];
        }
        for (let j = 0; j < list.length; j++) {
            if (list[j] && list[j].trackTitle && list[j].trackTitle.length > 0)
                return list[j];
        }
        return list[0] || null;
    }

    readonly property bool hasPlayer: player !== null && title.length > 0
    readonly property bool isPlaying: player !== null && player.playbackState === MprisPlaybackState.Playing
    readonly property string title: player && player.trackTitle ? String(player.trackTitle).trim() : ""
    readonly property string artist: player && player.trackArtist ? String(player.trackArtist).trim() : ""
    readonly property string album: player && player.trackAlbum ? String(player.trackAlbum).trim() : ""
    readonly property string artUrl: player && player.trackArtUrl ? String(player.trackArtUrl) : ""
    readonly property real length: player && player.length > 0 ? Number(player.length) : 0
    readonly property bool canToggle: player !== null && Boolean(player.canTogglePlaying)
    readonly property bool canNext: player !== null && Boolean(player.canGoNext)
    readonly property bool canPrev: player !== null && Boolean(player.canGoPrevious)
    readonly property string trackKey: artist + "||" + title + "||" + album + "||" + Math.round(length)

    readonly property string summary: {
        if (!hasPlayer)
            return "";
        if (artist.length > 0 && title.length > 0)
            return artist + " - " + title;
        return title;
    }

    property real position: 0
    property real _lastReportedPosition: -1
    readonly property real progress: length > 0 ? Math.max(0, Math.min(1, position / length)) : 0

    onTrackKeyChanged: {
        _lastReportedPosition = -1;
        syncPosition(true);
    }

    onPlayerChanged: {
        _lastReportedPosition = -1;
        syncPosition(true);
    }

    onIsPlayingChanged: syncPosition(false)

    function syncPosition(force) {
        if (!root.player) {
            root.position = 0;
            root._lastReportedPosition = -1;
            return;
        }
        const raw = Number(root.player.position || 0);
        if (force || Math.abs(raw - root._lastReportedPosition) > 0.001 || Math.abs(raw - root.position) > 1.5) {
            root.position = Math.max(0, raw);
            root._lastReportedPosition = raw;
        } else if (root.isPlaying) {
            const nextPos = root.position + 0.25;
            root.position = root.length > 0 ? Math.min(root.length, nextPos) : nextPos;
        }
    }

    function togglePlaying() {
        if (root.player && root.player.canTogglePlaying)
            root.player.togglePlaying();
    }

    function next() {
        if (root.player && root.player.canGoNext)
            root.player.next();
    }

    function previous() {
        if (root.player && root.player.canGoPrevious)
            root.player.previous();
    }

    Timer {
        interval: 250
        repeat: true
        running: root.isPlaying
        onTriggered: root.syncPosition(false)
    }

    Component.onCompleted: syncPosition(true)
}
