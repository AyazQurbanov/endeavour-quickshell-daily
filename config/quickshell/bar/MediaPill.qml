import QtQuick
import QtQuick.Layouts
import "../singletons"
import "../components"

Rectangle {
    id: root

    visible: MediaState.hasPlayer
    implicitWidth: visible ? mediaRow.implicitWidth + 12 : 0
    implicitHeight: 22
    radius: Theme.radiusItem
    color: mediaMouse.containsMouse ? Qt.rgba(255 / 255, 208 / 255, 200 / 255, 0.08) : "transparent"

    Behavior on color {
        ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
    }

    RowLayout {
        id: mediaRow
        anchors.centerIn: parent
        spacing: 6

        SvgIcon {
            name: MediaState.isPlaying ? "play" : "pause"
            size: 10
            color: mediaMouse.containsMouse ? Theme.accent : (MediaState.isPlaying ? Theme.textPrimary : Theme.textMuted)

            Behavior on color {
                ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
            }
        }

        Text {
            text: MediaState.summary
            color: MediaState.isPlaying ? Theme.textPrimary : Theme.textSecondary
            font.family: Theme.fontSans
            font.pixelSize: 11.5
            font.weight: Font.Normal
            elide: Text.ElideRight
            Layout.maximumWidth: 270
            verticalAlignment: Text.AlignVCenter
        }
    }

    MouseArea {
        id: mediaMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.LeftButton)
                MediaState.togglePlaying();
            else if (mouse.button === Qt.MiddleButton || mouse.button === Qt.RightButton)
                MediaState.next();
        }
        onWheel: wheel => {
            if (wheel.angleDelta.y < 0)
                MediaState.next();
            else if (wheel.angleDelta.y > 0)
                MediaState.previous();
        }
    }
}
