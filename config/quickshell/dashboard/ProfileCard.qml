import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../singletons"
import "../components"

ColumnLayout {
    id: root

    property bool powerExpanded: false
    property bool themesExpanded: false
    property string pendingConfirm: ""
    property var hoveredTheme: null

    readonly property var previewTheme: hoveredTheme || Theme.activeTheme

    signal requestClose()

    function resetState() {
        powerExpanded = false;
        themesExpanded = false;
        pendingConfirm = "";
        hoveredTheme = null;
        confirmTimer.stop();
    }

    function triggerPower(actionId, needsConfirm) {
        if (needsConfirm && root.pendingConfirm !== actionId) {
            root.pendingConfirm = actionId;
            confirmTimer.restart();
            return;
        }
        root.resetState();
        root.requestClose();
        ToggleState.powerAction(actionId);
    }

    spacing: 0

    Timer {
        id: confirmTimer
        interval: 4000
        repeat: false
        onTriggered: root.pendingConfirm = ""
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 2
        Layout.rightMargin: 2
        spacing: 12

        Item {
            implicitWidth: 50
            implicitHeight: 50

            ClippingRectangle {
                anchors.fill: parent
                radius: 25
                color: Theme.tileBg

                Image {
                    id: avatarImg
                    anchors.fill: parent
                    source: Config.avatarUrl
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    smooth: true
                    mipmap: true
                }

                Text {
                    anchors.centerIn: parent
                    visible: avatarImg.status !== Image.Ready
                    text: SystemStats.username.length > 0 ? SystemStats.username.charAt(0).toUpperCase() : "U"
                    color: Theme.textPrimary
                    font.family: Theme.fontSans
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: 25
                color: "transparent"
                border.width: 1
                border.color: Theme.borderSubtle
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            Text {
                Layout.fillWidth: true
                text: SystemStats.username
                color: Theme.textPrimary
                font.family: Theme.fontSans
                font.pixelSize: 14
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                text: SystemStats.osName
                color: Theme.textSecondary
                font.family: Theme.fontSans
                font.pixelSize: 11.5
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                text: SystemStats.uptimeText
                color: Theme.textMuted
                font.family: Theme.fontSans
                font.pixelSize: 11
                elide: Text.ElideRight
            }
        }

        RowLayout {
            spacing: 5
            Layout.alignment: Qt.AlignVCenter

            Rectangle {
                implicitWidth: 25
                implicitHeight: 25
                radius: 12.5
                color: root.themesExpanded ? Theme.accentSoft : (paletteMouse.containsMouse ? Theme.tileBgHover : Theme.tileBg)
                border.width: 1
                border.color: root.themesExpanded ? Theme.accentBorder : (paletteMouse.containsMouse ? Theme.borderSubtle : Theme.borderFaint)

                Behavior on color {
                    ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
                }

                SvgIcon {
                    anchors.centerIn: parent
                    name: "palette"
                    size: 12
                    color: root.themesExpanded ? Theme.accent : (paletteMouse.containsMouse ? Theme.textPrimary : Theme.textSecondary)
                }

                MouseArea {
                    id: paletteMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const opening = !root.themesExpanded;
                        root.themesExpanded = opening;
                        if (opening) {
                            root.powerExpanded = false;
                            root.pendingConfirm = "";
                            confirmTimer.stop();
                        } else {
                            root.hoveredTheme = null;
                        }
                    }
                }
            }

            Rectangle {
                implicitWidth: 25
                implicitHeight: 25
                radius: 12.5
                color: settingsMouse.containsMouse ? Theme.tileBgHover : Theme.tileBg
                border.width: 1
                border.color: settingsMouse.containsMouse ? Theme.borderSubtle : Theme.borderFaint

                Behavior on color {
                    ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
                }

                SvgIcon {
                    anchors.centerIn: parent
                    name: "settings"
                    size: 12
                    color: settingsMouse.containsMouse ? Theme.textPrimary : Theme.textSecondary
                }

                MouseArea {
                    id: settingsMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton)
                            root.triggerPower("lock", false);
                        else {
                            root.requestClose();
                            ToggleState.openConfig();
                        }
                    }
                }
            }

            Rectangle {
                implicitWidth: 25
                implicitHeight: 25
                radius: 12.5
                color: root.powerExpanded ? Theme.dangerSoft : (powerMouse.containsMouse ? Theme.tileBgHover : Theme.tileBg)
                border.width: 1
                border.color: root.powerExpanded ? Theme.accentBorder : (powerMouse.containsMouse ? Theme.borderSubtle : Theme.borderFaint)

                Behavior on color {
                    ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
                }

                SvgIcon {
                    anchors.centerIn: parent
                    name: "power"
                    size: 12
                    color: root.powerExpanded ? Theme.danger : (powerMouse.containsMouse ? Theme.textPrimary : Theme.textSecondary)
                }

                MouseArea {
                    id: powerMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const opening = !root.powerExpanded;
                        root.powerExpanded = opening;
                        if (opening) {
                            root.themesExpanded = false;
                            root.hoveredTheme = null;
                        } else {
                            root.pendingConfirm = "";
                            confirmTimer.stop();
                        }
                    }
                }
            }
        }
    }

    // Collapsible Theme Switcher drawer
    Item {
        Layout.fillWidth: true
        Layout.topMargin: root.themesExpanded ? 8 : 0
        implicitHeight: root.themesExpanded ? 74 : 0
        clip: true
        opacity: root.themesExpanded ? 1.0 : 0.0
        visible: implicitHeight > 0 || root.themesExpanded

        Behavior on implicitHeight {
            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
            NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
        }

        Rectangle {
            anchors.fill: parent
            radius: Theme.radiusCard
            color: Theme.cardBg
            border.width: 1
            border.color: Theme.borderFaint

            ColumnLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                anchors.topMargin: 7
                anchors.bottomMargin: 8
                spacing: 6

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        Text {
                            Layout.fillWidth: true
                            text: root.previewTheme ? root.previewTheme.name : Theme.currentName
                            color: Theme.textPrimary
                            font.family: Theme.fontSans
                            font.pixelSize: 11.5
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true
                            text: root.previewTheme ? root.previewTheme.description : Theme.currentDescription
                            color: Theme.textMuted
                            font.family: Theme.fontSans
                            font.pixelSize: 9.5
                            elide: Text.ElideRight
                        }
                    }

                    Rectangle {
                        implicitWidth: syncLabel.implicitWidth + 14
                        implicitHeight: 20
                        radius: Theme.radiusItem
                        color: Config.themeSyncWallpaper
                            ? Theme.accentSoft
                            : (syncMouse.containsMouse ? Theme.tileBgHover : Theme.tileBg)
                        border.width: 1
                        border.color: Config.themeSyncWallpaper ? Theme.accentBorder : Theme.borderFaint

                        Behavior on color {
                            ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
                        }

                        Text {
                            id: syncLabel
                            anchors.centerIn: parent
                            text: Config.themeSyncWallpaper ? "Sync WP: On" : "Sync WP: Off"
                            color: Config.themeSyncWallpaper ? Theme.accent : Theme.textMuted
                            font.family: Theme.fontSans
                            font.pixelSize: 9.5
                            font.weight: Font.Medium
                        }

                        MouseArea {
                            id: syncMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ToggleState.toggleThemeSyncWallpaper()
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Repeater {
                        model: Theme.themes

                        delegate: Item {
                            id: swatchSlot
                            required property var modelData
                            readonly property bool isActive: modelData && modelData.id === Theme.currentId
                            readonly property bool isHovered: swatchMouse.containsMouse

                            Layout.fillWidth: true
                            implicitHeight: 26

                            Rectangle {
                                anchors.centerIn: parent
                                width: 26
                                height: 26
                                radius: 13
                                color: Qt.color(swatchSlot.modelData.popup)
                                border.width: swatchSlot.isActive ? 2 : 1
                                border.color: swatchSlot.isActive
                                    ? Qt.color(swatchSlot.modelData.accent)
                                    : (swatchSlot.isHovered ? Theme.borderSubtle : Theme.borderFaint)

                                Behavior on border.color {
                                    ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
                                }

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: swatchSlot.isHovered || swatchSlot.isActive ? 15 : 13
                                    height: width
                                    radius: width / 2
                                    color: Qt.color(swatchSlot.modelData.accent)

                                    Behavior on width {
                                        NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
                                    }

                                    Rectangle {
                                        anchors.centerIn: parent
                                        visible: swatchSlot.isActive
                                        width: 4.5
                                        height: 4.5
                                        radius: 2.25
                                        color: Qt.color(swatchSlot.modelData.onAccent)
                                    }
                                }

                                MouseArea {
                                    id: swatchMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onEntered: root.hoveredTheme = swatchSlot.modelData
                                    onExited: {
                                        if (root.hoveredTheme === swatchSlot.modelData)
                                            root.hoveredTheme = null;
                                    }
                                    onClicked: ToggleState.setTheme(swatchSlot.modelData.id)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // Collapsible Power Strip
    Item {
        Layout.fillWidth: true
        Layout.topMargin: root.powerExpanded ? 8 : 0
        implicitHeight: root.powerExpanded ? 42 : 0
        clip: true
        opacity: root.powerExpanded ? 1.0 : 0.0
        visible: implicitHeight > 0 || root.powerExpanded

        Behavior on implicitHeight {
            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
            NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
        }

        Rectangle {
            anchors.fill: parent
            radius: Theme.radiusCard
            color: Theme.cardBg
            border.width: 1
            border.color: Theme.borderFaint

            RowLayout {
                anchors.fill: parent
                anchors.margins: 4
                spacing: 4

                Repeater {
                    model: [
                        { id: "lock", label: "Lock", icon: "lock", confirm: false },
                        { id: "suspend", label: "Sleep", icon: "moon", confirm: false },
                        { id: "logout", label: "Exit", icon: "logout", confirm: true },
                        { id: "reboot", label: "Reboot", icon: "reboot", confirm: true },
                        { id: "shutdown", label: "Power", icon: "power", confirm: true }
                    ]

                    delegate: Rectangle {
                        id: pBtn
                        required property var modelData
                        readonly property bool armed: root.pendingConfirm === modelData.id

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: Theme.radiusItem
                        color: armed ? Theme.dangerSoft : (btnMouse.containsMouse ? Theme.tileBgHover : "transparent")
                        border.width: armed ? 1 : 0
                        border.color: Theme.danger

                        Behavior on color {
                            ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
                        }

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 1

                            SvgIcon {
                                Layout.alignment: Qt.AlignHCenter
                                name: pBtn.modelData.icon
                                size: 12
                                color: pBtn.armed
                                    ? Theme.danger
                                    : (btnMouse.containsMouse ? Theme.accent : Theme.textSecondary)
                            }

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: pBtn.armed ? "Sure?" : pBtn.modelData.label
                                color: pBtn.armed ? Theme.danger : Theme.textMuted
                                font.family: Theme.fontSans
                                font.pixelSize: 9.5
                                font.weight: pBtn.armed ? Font.DemiBold : Font.Medium
                            }
                        }

                        MouseArea {
                            id: btnMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.triggerPower(pBtn.modelData.id, pBtn.modelData.confirm)
                        }
                    }
                }
            }
        }
    }
}
