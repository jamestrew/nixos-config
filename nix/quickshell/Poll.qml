import QtQuick
import Quickshell.Io

Process {
    id: poll
    required property int interval
    property var value: ({})
    running: true
    stdout: StdioCollector {
        onStreamFinished: {
            if (text.trim()) poll.value = JSON.parse(text)
        }
    }
    property Timer timer: Timer {
        interval: poll.interval
        running: true
        repeat: true
        onTriggered: poll.running = true
    }
}
