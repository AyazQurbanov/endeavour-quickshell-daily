import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../singletons"
import "../components"

Item {
    id: root

    implicitHeight: 92
    readonly property bool hasArt: MediaState.hasPlayer && artImg.status === Image.Ready

    ClippingRectangle {
        anchors.fill: parent
        radius: Theme.radiusCard
        color: Theme.cardBgSolid

        Image {
            id: artImg
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            width: parent.width * 0.64
            source: MediaState.hasPlayer ? MediaState.artUrl : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            smooth: true
            mipmap: true
            visible: MediaState.hasPlayer && MediaState.artUrl.length > 0
        }

        // Fallback music glyph when artwork is unavailable
        SvgIcon {
            anchors.right: parent.right
            anchors.rightMargin: 28
            anchors.verticalCenter: parent.verticalCenter
            name: "music"
            size: 34
            color: Theme.textDim
            opacity: 0.45
            visible: !root.hasArt
        }

        // Left-to-right gradient scrim blending dark surface smoothly into artwork
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Theme.cardBgSolid }
                GradientStop { position: 0.36; color: Qt.rgba(34 / 255, 24 / 255, 26 / 255, 0.96) }
                GradientStop { position: 0.62; color: Qt.rgba(34 / 255, 24 / 255, 26 / 255, 0.56) }
                GradientStop { position: 0.86; color: Qt.rgba(34 / 255, 24 / 255, 26 / 255, 0.18) }
                GradientStop { position: 1.0; color: Qt.rgba(34 / 255, 24 / 255, 26 / 255, 0.10) }
            }
        }

        ColumnLayout {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 15
            anchors.rightMargin: MediaState.hasPlayer ? 112 : 76
            anchors.verticalCenterOffset: MediaState.hasPlayer ? -4 : 0
            spacing: 2

            Text {
                Layout.fillWidth: true
                text: MediaState.hasPlayer ? MediaState.title : "Nothing playing"
                color: MediaState.hasPlayer ? Theme.accent : Theme.textSecondary
                font.family: Theme.fontSans
                font.pixelSize: 13.5
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                text: MediaState.hasPlayer ? (MediaState.artist || "Unknown artist") : "Play audio from any MPRIS app"
                color: MediaState.hasPlayer ? Theme.textPrimary : Theme.textMuted
                font.family: Theme.fontSans
                font.pixelSize: 11.5
                font.weight: Font.Normal
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                visible: MediaState.hasPlayer && MediaState.album.length > 0
                text: MediaState.album
                color: Theme.textMuted
                font.family: Theme.fontSans
                font.pixelSize: 10.5
                elide: Text.ElideRight
            }
        }

        // Compact playback controls pill (always discoverable, highlights on hover)
        Rectangle {
            visible: MediaState.hasPlayer
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: 10
            anchors.bottomMargin: 10
            implicitWidth: ctrlRow.implicitWidth + 8
            implicitHeight: 24
            radius: 7
            color: Qt.rgba(18 / 255, 13 / 255, 14 / 255, 0.72)
            border.width: 1
            border.color: Theme.borderFaint
            opacity: cardHover.hovered ? 1.0 : 0.72

            Behavior on opacity {
                NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
            }

            RowLayout {
                id: ctrlRow
                anchors.centerIn: parent
                spacing: 2

                Repeater {
                    model: [
                        { id: "prev", icon: "prev", enabled: MediaState.canPrev },
                        { id: "toggle", icon: MediaState.isPlaying ? "pause" : "play", enabled: MediaState.canToggle },
                        { id: "next", icon: "next", enabled: MediaState.canNext }
                    ]

                    delegate: Rectangle {
                        id: ctrlBtn
                        required property var modelData
                        implicitWidth: 22
                        implicitHeight: 20
                        radius: 5
                        color: ctrlMouse.containsMouse && modelData.enabled ? Theme.accentSoft : "transparent"

                        SvgIcon {
                            anchors.centerIn: parent
                            name: ctrlBtn.modelData.icon
                            size: 11
                            color: !ctrlBtn.modelData.enabled
                                ? Theme.textDim
                                : (ctrlMouse.containsMouse ? Theme.accent : Theme.textPrimary)
                        }

                        MouseArea {
                            id: ctrlMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: ctrlBtn.modelData.enabled
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (ctrlBtn.modelData.id === "prev")
                                    MediaState.previous();
                                else if (ctrlBtn.modelData.id === "next")
                                    MediaState.next();
                                else
                                    MediaState.togglePlaying();
                            }
                        }
                    }
                }
            }
        }

        // Subtle track progress bar along bottom edge
        Rectangle {
            visible: MediaState.hasPlayer && MediaState.length > 0
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 2
            color: Qt.rgba(255, 255, 255, 0.06)

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: parent.width * MediaState.progress
                color: Theme.accent

                Behavior on width {
                    NumberAnimation { duration: 220; easing.type: Easing.Linear }
                }
            }
        }

        HoverHandler {
            id: cardHover
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusCard
        color: "transparent"
        border.width: 1
        border.color: Theme.borderFaint
    }
}
