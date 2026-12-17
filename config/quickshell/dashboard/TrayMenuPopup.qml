import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import "../singletons"
import "../components"

PopupWindow {
    id: root

    property var parentWindow: null
    property var menuHandle: null
    property real anchorX: 0
    property real anchorY: 0
    property real anchorWidth: 1
    property real anchorHeight: 1
    property bool isSubmenu: false
    property var activeSubmenuEntry: null
    property bool shown: false

    signal submenuRequested(var entry, real yInPopup)
    signal submenuCleared()
    signal entryTriggered()

    readonly property bool hasAnyLeading: {
        const list = opener.children ? opener.children.values : [];
        for (let i = 0; i < list.length; i++) {
            const item = list[i];
            if (!item || item.isSeparator)
                continue;
            if ((item.icon && item.icon.length > 0) || item.buttonType !== QsMenuButtonType.None)
                return true;
        }
        return false;
    }

    function openAt(win, handle, x, y, w, h) {
        parentWindow = win;
        menuHandle = handle;
        anchorX = x;
        anchorY = y;
        anchorWidth = Math.max(1, w || 1);
        anchorHeight = Math.max(1, h || 1);
        activeSubmenuEntry = null;
        if (anchor && typeof anchor.updateAnchor === "function")
            anchor.updateAnchor();
        shown = true;
    }

    function closeMenu() {
        shown = false;
        activeSubmenuEntry = null;
        menuHandle = null;
        submenuCleared();
    }

    function cleanLabel(raw) {
        if (!raw)
            return "";
        return String(raw).split("&&").join("\u0001").split("&").join("").split("\u0001").join("&");
    }

    visible: shown && menuHandle !== null && parentWindow !== null && parentWindow.visible && itemRepeater.count > 0
    color: "transparent"
    implicitWidth: Math.max(148, Math.min(280, menuCol.implicitWidth + 12))
    implicitHeight: Math.max(20, menuCol.implicitHeight + 12)

    anchor {
        window: root.parentWindow
        rect.x: Math.max(0, Math.round(root.anchorX))
        rect.y: Math.max(0, Math.round(root.anchorY))
        rect.width: Math.max(1, Math.round(root.anchorWidth))
        rect.height: Math.max(1, Math.round(root.anchorHeight))
        edges: root.isSubmenu ? (Edges.Top | Edges.Right) : (Edges.Bottom | Edges.Left)
        gravity: Edges.Bottom | Edges.Right
        adjustment: PopupAdjustment.Flip | PopupAdjustment.Slide
    }

    QsMenuOpener {
        id: opener
        menu: root.menuHandle
    }

    Rectangle {
        id: menuFrame
        anchors.fill: parent
        radius: Theme.radiusCard
        color: Theme.menuBg
        border.width: 1
        border.color: Theme.borderSubtle

        ColumnLayout {
            id: menuCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 6
            spacing: 1

            Repeater {
                id: itemRepeater
                model: opener.children

                delegate: Item {
                    id: entryWrap
                    required property QsMenuEntry modelData

                    readonly property bool sep: Boolean(modelData && modelData.isSeparator)
                    readonly property bool hasSub: Boolean(modelData && !sep && modelData.hasChildren)
                    readonly property bool isEnabled: Boolean(modelData && modelData.enabled)
                    readonly property bool isActiveSub: hasSub && root.activeSubmenuEntry === modelData
                    readonly property bool hovered: !sep && rowMouse.containsMouse

                    Layout.fillWidth: true
                    implicitWidth: sep ? 120 : (rowLayout.implicitWidth + 16)
                    implicitHeight: sep ? 9 : 26

                    Rectangle {
                        visible: entryWrap.sep
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.leftMargin: 6
                        anchors.rightMargin: 6
                        height: 1
                        color: Theme.separator
                    }

                    Rectangle {
                        visible: !entryWrap.sep
                        anchors.fill: parent
                        radius: Theme.radiusItem
                        color: entryWrap.isEnabled && (entryWrap.hovered || entryWrap.isActiveSub)
                            ? Theme.accentSoft
                            : "transparent"

                        Behavior on color {
                            ColorAnimation { duration: 90; easing.type: Easing.OutCubic }
                        }

                        RowLayout {
                            id: rowLayout
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 8

                            Item {
                                visible: root.hasAnyLeading
                                implicitWidth: 14
                                implicitHeight: 14

                                // CheckBox indicator
                                Rectangle {
                                    anchors.centerIn: parent
                                    visible: !entryWrap.sep && entryWrap.modelData.buttonType === QsMenuButtonType.CheckBox
                                    width: 12
                                    height: 12
                                    radius: 3
                                    color: entryWrap.modelData.checkState === Qt.Checked ? Theme.accent : "transparent"
                                    border.width: 1
                                    border.color: entryWrap.modelData.checkState === Qt.Checked ? Theme.accent : Theme.textMuted

                                    SvgIcon {
                                        anchors.centerIn: parent
                                        visible: entryWrap.modelData.checkState === Qt.Checked
                                        name: "check"
                                        size: 9
                                        color: Theme.onAccent
                                    }
                                }

                                // RadioButton indicator
                                Rectangle {
                                    anchors.centerIn: parent
                                    visible: !entryWrap.sep && entryWrap.modelData.buttonType === QsMenuButtonType.RadioButton
                                    width: 12
                                    height: 12
                                    radius: 6
                                    color: "transparent"
                                    border.width: 1
                                    border.color: entryWrap.modelData.checkState === Qt.Checked ? Theme.accent : Theme.textMuted

                                    Rectangle {
                                        anchors.centerIn: parent
                                        visible: entryWrap.modelData.checkState === Qt.Checked
                                        width: 6
                                        height: 6
                                        radius: 3
                                        color: Theme.accent
                                    }
                                }

                                // Entry icon
                                IconImage {
                                    anchors.centerIn: parent
                                    visible: !entryWrap.sep
                                        && entryWrap.modelData.buttonType === QsMenuButtonType.None
                                        && entryWrap.modelData.icon
                                        && entryWrap.modelData.icon.length > 0
                                    implicitSize: 14
                                    source: entryWrap.modelData.icon || ""
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                text: entryWrap.sep ? "" : root.cleanLabel(entryWrap.modelData.text)
                                color: entryWrap.isEnabled
                                    ? ((entryWrap.hovered || entryWrap.isActiveSub) ? Theme.textPrimary : Theme.textSecondary)
                                    : Theme.textDim
                                font.family: Theme.fontSans
                                font.pixelSize: 11.5
                                font.weight: (entryWrap.hovered || entryWrap.isActiveSub) && entryWrap.isEnabled ? Font.Medium : Font.Normal
                                elide: Text.ElideRight
                                verticalAlignment: Text.AlignVCenter
                            }

                            SvgIcon {
                                visible: entryWrap.hasSub
                                name: "triangle-right"
                                size: 9
                                color: entryWrap.isEnabled
                                    ? ((entryWrap.hovered || entryWrap.isActiveSub) ? Theme.accent : Theme.textMuted)
                                    : Theme.textDim
                            }
                        }

                        MouseArea {
                            id: rowMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: !entryWrap.sep && entryWrap.isEnabled
                            cursorShape: Qt.PointingHandCursor
                            onEntered: {
                                if (entryWrap.hasSub) {
                                    const pos = entryWrap.mapToItem(menuFrame, 0, 0);
                                    root.activeSubmenuEntry = entryWrap.modelData;
                                    root.submenuRequested(entryWrap.modelData, pos.y);
                                } else {
                                    root.activeSubmenuEntry = null;
                                    root.submenuCleared();
                                }
                            }
                            onClicked: {
                                if (!entryWrap.isEnabled)
                                    return;
                                if (entryWrap.hasSub) {
                                    const pos = entryWrap.mapToItem(menuFrame, 0, 0);
                                    root.activeSubmenuEntry = entryWrap.modelData;
                                    root.submenuRequested(entryWrap.modelData, pos.y);
                                } else {
                                    entryWrap.modelData.triggered();
                                    root.entryTriggered();
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
