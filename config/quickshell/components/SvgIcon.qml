import QtQuick
import QtQuick.Effects
import "../singletons"

Item {
    id: root

    property string name: ""
    property real size: 14
    property color color: Theme.textPrimary

    implicitWidth: size
    implicitHeight: size

    Image {
        id: sourceImg
        anchors.fill: parent
        source: root.name.length > 0 ? Config.iconUrl(root.name + ".svg") : ""
        sourceSize: Qt.size(Math.max(1, Math.ceil(root.size * 2)), Math.max(1, Math.ceil(root.size * 2)))
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
        visible: false
    }

    MultiEffect {
        anchors.fill: sourceImg
        source: sourceImg
        colorization: 1.0
        colorizationColor: root.color
        autoPaddingEnabled: false
        visible: sourceImg.status === Image.Ready
    }
}
