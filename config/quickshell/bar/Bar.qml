import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../singletons"
import "../dashboard"

PanelWindow {
    id: barRoot

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    exclusiveZone: Theme.barHeight
    color: "transparent"

    WlrLayershell.namespace: "quickshell-bar"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    Rectangle {
        anchors.fill: parent
        color: Theme.barBg

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1
            color: Theme.barBorder
        }

        Item {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 12

            LeftLauncherPill {
                id: leftPill
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                dashboardOpen: dashboard.open
                onToggled: dashboard.toggle()
            }

            Workspaces {
                anchors.centerIn: parent
            }

            RowLayout {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 14

                MediaPill {}
                StatsGroup {}
                ClockWidget {}
            }
        }
    }

    DashboardPopup {
        id: dashboard
        anchorWindow: barRoot
    }
}
