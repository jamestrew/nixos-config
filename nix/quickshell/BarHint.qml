import QtQuick
import Quickshell

PopupWindow {
    id: popup
    required property Item target
    required property string message
    required property bool hovered
    color: "transparent"
    visible: shown && hovered && message !== ""
    implicitWidth: Math.min(440, Math.ceil(metrics.advanceWidth) + 18)
    implicitHeight: label.contentHeight + 12

    anchor {
        item: popup.target
        edges: Edges.Bottom | Edges.Right
        gravity: Edges.Bottom | Edges.Left
    }

    property bool shown: false
    onHoveredChanged: {
        shown = false
        if (hovered) delay.restart()
        else delay.stop()
    }
    Timer {
        id: delay
        interval: 450
        onTriggered: popup.shown = true
    }
    TextMetrics { id: metrics; text: popup.message; font: label.font }
    Rectangle {
        anchors.fill: parent
        color: "#1e222a"
        border.color: "#3e4451"
        radius: 4
        Text {
            id: label
            x: 9
            y: 6
            width: parent.width - 18
            color: "#c8ccd4"
            font.family: "JetBrains Mono"
            font.pixelSize: 13
            text: popup.message
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
        }
    }
}
