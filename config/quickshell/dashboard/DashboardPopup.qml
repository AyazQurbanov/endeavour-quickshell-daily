import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import "../singletons"

Item {
    id: root

    property var anchorWindow: null
    property bool open: false
    property string hoverHint: ""
    property double _lastClosedMs: 0

    function toggle() {
        if (root.open) {
            closeAll();
            return;
        }
        if (Date.now() - root._lastClosedMs < 180)
            return;
        openDashboard();
    }

    function openDashboard() {
        if (!root.anchorWindow)
            return;
        closeMenus();
        profileCard.resetState();
        root.hoverHint = "";
        ToggleState.refreshAll();
        closeTimer.stop();
        root.open = true;
    }

    function closeMenus() {
        traySubmenu2.closeMenu();
        traySubmenu.closeMenu();
        trayMenu.closeMenu();
    }

    function closeAll() {
        closeMenus();
        profileCard.resetState();
        root.hoverHint = "";
        if (root.open) {
            root._lastClosedMs = Date.now();
            root.open = false;
            closeTimer.restart();
        }
    }

    Timer {
        id: closeTimer
        interval: Theme.animFast
        repeat: false
    }

    PopupWindow {
        id: popup

        visible: root.anchorWindow !== null && (root.open || closeTimer.running)
        color: "transparent"
        implicitWidth: Theme.dashboardWidth
        implicitHeight: contentCol.implicitHeight + Theme.paddingPopup * 2

        anchor {
            window: root.anchorWindow
            rect.x: 10
            rect.y: root.anchorWindow ? (root.anchorWindow.height + 6) : 36
            rect.width: 1
            rect.height: 1
            edges: Edges.Top | Edges.Left
            gravity: Edges.Bottom | Edges.Right
            adjustment: PopupAdjustment.Slide
        }

        Rectangle {
            id: surface
            anchors.fill: parent
            radius: Theme.radiusPopup
            color: Theme.popupBg
            border.width: 1
            border.color: Theme.borderSubtle
            transformOrigin: Item.TopLeft
            opacity: root.open ? 1.0 : 0.0
            scale: root.open ? 1.0 : 0.97

            Behavior on opacity {
                NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
            }
            Behavior on scale {
                NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
            }

            ColumnLayout {
                id: contentCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Theme.paddingPopup
                spacing: Theme.spacingCard

                ProfileCard {
                    id: profileCard
                    Layout.fillWidth: true
                    onRequestClose: root.closeAll()
                }

                NowPlayingCard {
                    Layout.fillWidth: true
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spacingCard

                    QuickToggles {
                        onHintChanged: text => root.hoverHint = text
                    }

                    WeatherCard {
                        Layout.fillWidth: true
                        onHintChanged: text => root.hoverHint = text
                    }
                }

                TrayBar {
                    id: trayBar
                    Layout.fillWidth: true
                    onHintChanged: text => root.hoverHint = text
                    onMenuRequested: (trayItem, anchorItem) => {
                        if (!trayItem || !trayItem.menu || !anchorItem)
                            return;
                        if (trayMenu.shown && trayMenu.menuHandle === trayItem.menu) {
                            root.closeMenus();
                            return;
                        }
                        traySubmenu2.closeMenu();
                        traySubmenu.closeMenu();
                        const pos = anchorItem.mapToItem(surface, 0, anchorItem.height);
                        trayMenu.openAt(popup, trayItem.menu, pos.x, pos.y + 6, 1, 1);
                    }
                }
            }

            // Floating non-jittering tooltip pill for toggles, weather, and tray items
            Rectangle {
                z: 20
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: trayBar.height + Theme.paddingPopup + 6
                visible: opacity > 0.01
                opacity: root.hoverHint.length > 0 && !trayMenu.shown ? 0.96 : 0.0
                implicitWidth: Math.min(parent.width - 32, hintLabel.implicitWidth + 16)
                implicitHeight: 22
                radius: Theme.radiusItem
                color: Theme.menuBg
                border.width: 1
                border.color: Theme.borderSubtle

                Behavior on opacity {
                    NumberAnimation { duration: 100; easing.type: Easing.OutCubic }
                }

                Text {
                    id: hintLabel
                    anchors.centerIn: parent
                    width: Math.min(implicitWidth, parent.width - 16)
                    text: root.hoverHint
                    color: Theme.textPrimary
                    font.family: Theme.fontSans
                    font.pixelSize: 10.5
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignHCenter
                }
            }
        }
    }

    TrayMenuPopup {
        id: trayMenu
        isSubmenu: false
        onSubmenuRequested: (entry, yInPopup) => {
            traySubmenu2.closeMenu();
            traySubmenu.openAt(trayMenu, entry, 0, Math.max(0, yInPopup - 6), trayMenu.width + 4, 1);
        }
        onSubmenuCleared: {
            traySubmenu2.closeMenu();
            traySubmenu.closeMenu();
        }
        onEntryTriggered: root.closeMenus()
    }

    TrayMenuPopup {
        id: traySubmenu
        isSubmenu: true
        onSubmenuRequested: (entry, yInPopup) => {
            traySubmenu2.openAt(traySubmenu, entry, 0, Math.max(0, yInPopup - 6), traySubmenu.width + 4, 1);
        }
        onSubmenuCleared: traySubmenu2.closeMenu()
        onEntryTriggered: root.closeMenus()
    }

    TrayMenuPopup {
        id: traySubmenu2
        isSubmenu: true
        onEntryTriggered: root.closeMenus()
    }

    HyprlandFocusGrab {
        id: focusGrab
        active: root.open && popup.visible
        windows: [ popup, trayMenu, traySubmenu, traySubmenu2 ]
        onCleared: root.closeAll()
    }
}
