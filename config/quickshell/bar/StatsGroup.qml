import QtQuick
import QtQuick.Layouts
import "../singletons"
import "../components"

RowLayout {
    id: root
    spacing: 10

    RowLayout {
        spacing: 4

        SvgIcon {
            name: "cpu"
            size: 12
            color: Theme.textSecondary
        }

        Text {
            text: SystemStats.cpuPercent + "%"
            color: Theme.textPrimary
            font.family: Theme.fontSans
            font.pixelSize: 11.5
            font.weight: Font.Normal
            font.features: ({ "tnum": 1 })
            verticalAlignment: Text.AlignVCenter
        }
    }

    RowLayout {
        spacing: 4

        SvgIcon {
            name: "ram"
            size: 12
            color: Theme.textSecondary
        }

        Text {
            text: SystemStats.ramPercent + "%"
            color: Theme.textPrimary
            font.family: Theme.fontSans
            font.pixelSize: 11.5
            font.weight: Font.Normal
            font.features: ({ "tnum": 1 })
            verticalAlignment: Text.AlignVCenter
        }
    }
}
