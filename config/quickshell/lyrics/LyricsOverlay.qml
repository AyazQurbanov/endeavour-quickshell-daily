import QtQuick
import Quickshell
import Quickshell.Wayland
import "../singletons"

PanelWindow {
    id: lyricsRoot

    property string displayText: ""

    anchors {
        bottom: true
        left: true
        right: true
    }
    implicitHeight: 36
    exclusiveZone: 0
    color: "transparent"
    visible: Config.lyricsEnabled && (LyricsState.active || pill.opacity > 0.01)

    WlrLayershell.namespace: "quickshell-lyrics"
    WlrLayershell.layer: Config.lyricsAboveWindows ? WlrLayer.Top : WlrLayer.Bottom
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    // Empty mask makes the lyrics overlay completely click-through
    mask: Region {}

    Connections {
        target: LyricsState
        function onCurrentLineChanged() {
            if (LyricsState.currentLine.length > 0)
                lyricsRoot.displayText = LyricsState.currentLine;
        }
    }

    Component.onCompleted: {
        if (LyricsState.currentLine.length > 0)
            lyricsRoot.displayText = LyricsState.currentLine;
    }

    Rectangle {
        id: pill
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 8
        implicitWidth: Math.min(parent.width - 64, lyricText.implicitWidth + 24)
        implicitHeight: 22
        radius: 6
        color: Theme.lyricsBg
        border.width: 1
        border.color: Qt.rgba(255 / 255, 208 / 255, 200 / 255, 0.05)
        opacity: LyricsState.active ? 1.0 : 0.0

        Behavior on opacity {
            NumberAnimation { duration: Theme.animSlow; easing.type: Easing.OutCubic }
        }
        Behavior on implicitWidth {
            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
        }

        Text {
            id: lyricText
            anchors.centerIn: parent
            width: Math.min(implicitWidth, parent.width - 20)
            text: lyricsRoot.displayText
            color: Theme.textLyrics
            font.family: Theme.fontSans
            font.pixelSize: 12
            font.weight: Font.Normal
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
