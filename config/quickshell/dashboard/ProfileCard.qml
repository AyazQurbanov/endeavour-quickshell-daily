import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../singletons"
import "../components"

ColumnLayout {
    id: root

    property bool powerExpanded: false
    property string pendingConfirm: ""

    signal requestClose()

    function resetState() {
        powerExpanded = false;
        pendingConfirm = "";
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

        ColumnLayout {
            spacing: 5
            Layout.alignment: Qt.AlignVCenter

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
                        root.powerExpanded = !root.powerExpanded;
                        if (!root.powerExpanded) {
                            root.pendingConfirm = "";
                            confirmTimer.stop();
                        }
                    }
                }
            }
        }
    }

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
