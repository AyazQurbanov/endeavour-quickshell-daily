import QtQuick
import "../singletons"
import "../components"

Grid {
    id: root

    signal hintChanged(string text)

    columns: 2
    rowSpacing: 8
    columnSpacing: 8
    implicitWidth: 104
    implicitHeight: 104

    Repeater {
        model: [
            {
                id: "nightLight",
                icon: "moon",
                active: ToggleState.nightLight,
                hint: "Night Light · " + (ToggleState.nightLight ? (Config.nightLightTemperature + "K") : "Off")
            },
            {
                id: "dnd",
                icon: ToggleState.dnd ? "bell-off" : "bell",
                active: ToggleState.dnd,
                hint: "Do Not Disturb · " + (ToggleState.dnd ? "On" : "Off")
            },
            {
                id: "caffeine",
                icon: "coffee",
                active: ToggleState.caffeine,
                hint: "Caffeine · " + (ToggleState.caffeine ? "On" : "Off")
            },
            {
                id: "mute",
                icon: ToggleState.muted ? "volume-off" : "volume",
                active: ToggleState.muted,
                hint: ToggleState.muted ? "Audio · Muted" : ("Audio · " + ToggleState.volume + "%")
            }
        ]

        delegate: Rectangle {
            id: tile
            required property var modelData
            readonly property bool hovered: tileMouse.containsMouse

            width: 48
            height: 48
            radius: Theme.radiusTile
            color: modelData.active
                ? (hovered ? Theme.accentHover : Theme.accent)
                : (hovered ? Theme.tileBgHover : Theme.tileBg)
            border.width: 1
            border.color: modelData.active ? Theme.accentHover : (hovered ? Theme.borderSubtle : Theme.borderFaint)

            Behavior on color {
                ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
            }

            SvgIcon {
                anchors.centerIn: parent
                name: tile.modelData.icon
                size: 18
                color: tile.modelData.active
                    ? Theme.onAccent
                    : (tile.hovered ? Theme.textPrimary : Theme.textSecondary)

                Behavior on color {
                    ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
                }
            }

            MouseArea {
                id: tileMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: root.hintChanged(tile.modelData.hint)
                onExited: root.hintChanged("")
                onClicked: {
                    if (tile.modelData.id === "nightLight")
                        ToggleState.toggleNightLight();
                    else if (tile.modelData.id === "dnd")
                        ToggleState.toggleDnd();
                    else if (tile.modelData.id === "caffeine")
                        ToggleState.toggleCaffeine();
                    else if (tile.modelData.id === "mute")
                        ToggleState.toggleMute();
                }
            }
        }
    }
}
