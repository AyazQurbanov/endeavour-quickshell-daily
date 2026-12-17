import QtQuick
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import "../singletons"

Rectangle {
    id: root

    signal menuRequested(var trayItem, var anchorItem)
    signal hintChanged(string text)

    implicitHeight: Math.max(34, trayFlow.implicitHeight + 10)
    radius: Theme.radiusCard
    color: Theme.trayBg
    border.width: 1
    border.color: Theme.borderFaint

    Flow {
        id: trayFlow
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        spacing: 4

        Repeater {
            id: trayRepeater
            model: SystemTray.items

            delegate: Rectangle {
                id: iconTile
                required property var modelData

                readonly property string label: {
                    if (modelData.tooltipTitle && modelData.tooltipTitle.length > 0)
                        return modelData.tooltipTitle;
                    if (modelData.title && modelData.title.length > 0)
                        return modelData.title;
                    return "";
                }

                width: 24
                height: 24
                radius: Theme.radiusItem
                color: iconMouse.containsMouse ? Theme.accentSoft : "transparent"

                Behavior on color {
                    ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
                }

                IconImage {
                    anchors.centerIn: parent
                    implicitSize: 16
                    source: iconTile.modelData.icon
                }

                MouseArea {
                    id: iconMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    onEntered: root.hintChanged(iconTile.label)
                    onExited: root.hintChanged("")
                    onClicked: mouse => {
                        const item = iconTile.modelData;
                        if (mouse.button === Qt.RightButton) {
                            if (item.hasMenu && item.menu)
                                root.menuRequested(item, iconTile);
                        } else if (mouse.button === Qt.MiddleButton) {
                            item.secondaryActivate();
                        } else {
                            if (item.onlyMenu && item.hasMenu && item.menu)
                                root.menuRequested(item, iconTile);
                            else
                                item.activate();
                        }
                    }
                }
            }
        }
    }

    Text {
        anchors.centerIn: parent
        visible: trayRepeater.count === 0
        text: "No tray icons"
        color: Theme.textDim
        font.family: Theme.fontSans
        font.pixelSize: 10.5
    }
}
