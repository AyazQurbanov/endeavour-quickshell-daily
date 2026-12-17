import QtQuick
import QtQuick.Layouts
import "../singletons"

Rectangle {
    id: root

    signal hintChanged(string text)

    implicitHeight: 104
    radius: Theme.radiusCard
    color: weatherMouse.containsMouse ? Theme.cardBgHover : Theme.cardBg
    border.width: 1
    border.color: weatherMouse.containsMouse ? Theme.borderSubtle : Theme.borderFaint

    Behavior on color {
        ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
    }

    ColumnLayout {
        anchors.left: parent.left
        anchors.right: weatherIcon.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 16
        anchors.rightMargin: 8
        spacing: 2

        Text {
            Layout.fillWidth: true
            text: WeatherState.temperatureText
            color: Theme.textPrimary
            font.family: Theme.fontSans
            font.pixelSize: 24
            font.weight: Font.DemiBold
            font.features: ({ "tnum": 1 })
            elide: Text.ElideRight
        }

        Text {
            Layout.fillWidth: true
            text: WeatherState.city
            color: Theme.textSecondary
            font.family: Theme.fontSans
            font.pixelSize: 12
            font.weight: Font.Medium
            elide: Text.ElideRight
        }

        Text {
            Layout.fillWidth: true
            text: WeatherState.stale ? (WeatherState.condition + " (cached)") : WeatherState.condition
            color: Theme.textMuted
            font.family: Theme.fontSans
            font.pixelSize: 10.5
            elide: Text.ElideRight
        }
    }

    Image {
        id: weatherIcon
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        width: 54
        height: 54
        sourceSize: Qt.size(108, 108)
        source: WeatherState.iconUrl
        fillMode: Image.PreserveAspectFit
        smooth: true
        opacity: WeatherState.loading ? 0.55 : 1.0

        Behavior on opacity {
            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
        }
    }

    MouseArea {
        id: weatherMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: root.hintChanged("Click to refresh weather")
        onExited: root.hintChanged("")
        onClicked: WeatherState.refresh(true)
    }
}
