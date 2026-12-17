import QtQuick
import QtQuick.Layouts
import "../singletons"
import "../components"

Rectangle {
    id: root

    property bool dashboardOpen: false
    signal toggled()

    readonly property bool hovered: pillMouse.containsMouse

    implicitWidth: contentRow.implicitWidth + 14
    implicitHeight: 22
    radius: Theme.radiusItem
    color: dashboardOpen ? Theme.accentSoft : (hovered ? Qt.rgba(255 / 255, 208 / 255, 200 / 255, 0.08) : "transparent")
    border.width: dashboardOpen ? 1 : 0
    border.color: Theme.accentBorder

    Behavior on color {
        ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
    }

    RowLayout {
        id: contentRow
        anchors.centerIn: parent
        spacing: 7

        SvgIcon {
            name: "emblem"
            size: 13
            color: root.dashboardOpen ? Theme.accent : Theme.textPrimary

            Behavior on color {
                ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
            }
        }

        SvgIcon {
            name: "chevron-right"
            size: 11
            color: root.dashboardOpen ? Theme.accent : Theme.textMuted
            rotation: root.dashboardOpen ? 90 : 0

            Behavior on rotation {
                NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
            }
            Behavior on color {
                ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
            }
        }

        Text {
            text: HyprlandState.activeTitle
            color: Theme.textPrimary
            font.family: Theme.fontSans
            font.pixelSize: 11.5
            font.weight: Font.Medium
            elide: Text.ElideRight
            Layout.maximumWidth: 340
            verticalAlignment: Text.AlignVCenter
        }
    }

    MouseArea {
        id: pillMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
