import QtQuick
import QtQuick.Layouts
import Quickshell
import "../singletons"
import "../components"

RowLayout {
    id: root
    spacing: 5

    SystemClock {
        id: sysClock
        precision: SystemClock.Minutes
    }

    SvgIcon {
        name: "clock"
        size: 12
        color: Theme.textSecondary
    }

    Text {
        text: Qt.formatDateTime(sysClock.date, "dd.MM.yyyy HH:mm")
        color: Theme.textPrimary
        font.family: Theme.fontSans
        font.pixelSize: 11.5
        font.weight: Font.Normal
        font.features: ({ "tnum": 1 })
        verticalAlignment: Text.AlignVCenter
    }
}
