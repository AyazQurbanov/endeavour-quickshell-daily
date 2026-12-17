import QtQuick
import QtQuick.Layouts
import "../singletons"

Item {
    id: root

    implicitWidth: wsRow.implicitWidth
    implicitHeight: Theme.barHeight

    RowLayout {
        id: wsRow
        anchors.centerIn: parent
        spacing: 2

        Repeater {
            model: HyprlandState.workspaceIds

            delegate: Rectangle {
                id: wsItem
                required property var modelData

                readonly property int wsId: Number(modelData)
                readonly property bool focused: HyprlandState.isFocused(wsId)
                readonly property bool occupied: HyprlandState.isOccupied(wsId)
                readonly property bool hovered: wsMouse.containsMouse

                implicitWidth: Math.max(20, wsLabel.implicitWidth + 10)
                implicitHeight: 22
                radius: 5
                color: hovered && !focused ? Qt.rgba(255 / 255, 208 / 255, 200 / 255, 0.08) : "transparent"

                Behavior on color {
                    ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
                }

                Text {
                    id: wsLabel
                    anchors.centerIn: parent
                    text: HyprlandState.labelFor(wsItem.wsId)
                    font.family: Theme.fontSans
                    font.pixelSize: 11
                    font.weight: wsItem.focused ? Font.DemiBold : (wsItem.occupied ? Font.Medium : Font.Normal)
                    color: wsItem.focused
                        ? Theme.textPrimary
                        : (wsItem.hovered ? Theme.textPrimary : (wsItem.occupied ? Theme.textSecondary : Theme.textDim))

                    Behavior on color {
                        ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
                    }
                }

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 1
                    width: wsItem.focused ? 10 : 0
                    height: 1.5
                    radius: 1
                    color: Theme.accent
                    opacity: wsItem.focused ? 1.0 : 0.0

                    Behavior on width {
                        NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
                    }
                    Behavior on opacity {
                        NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
                    }
                }

                MouseArea {
                    id: wsMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: HyprlandState.focusWorkspace(wsItem.wsId)
                    onWheel: wheel => {
                        if (wheel.angleDelta.y < 0)
                            HyprlandState.stepWorkspace(1);
                        else if (wheel.angleDelta.y > 0)
                            HyprlandState.stepWorkspace(-1);
                    }
                }
            }
        }
    }
}
