import QtQuick
import Quickshell
import "./bar"
import "./lyrics"

ShellRoot {
    Variants {
        model: Quickshell.screens

        Bar {
            required property var modelData
            screen: modelData
        }
    }

    Variants {
        model: Quickshell.screens

        LyricsOverlay {
            required property var modelData
            screen: modelData
        }
    }
}
