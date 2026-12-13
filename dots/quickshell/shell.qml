//@ pragma IconTheme Adwaita
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

ShellRoot {
    id: root
    readonly property string dots: Quickshell.env("BAR_DOTS") || Quickshell.env("HOME") + "/nixos-config/dots"
    readonly property string scripts: dots + "/eww/scripts/"
    readonly property string idleScript: dots + "/hypr/idle-suspend.sh"
    readonly property var player: Mpris.players.values.find(p => p.dbusName.startsWith("org.mpris.MediaPlayer2.chromium")) ?? null
    property var stats: ({})
    property var audio: ({})
    property var notifications: ({})
    property var weather: weatherPoll.value
    property var disk: diskPoll.value
    property bool suspendEnabled: idle.value === true
    property string time: Qt.formatDateTime(clock.date, "ddd MMM dd HH:mm:ss")
    readonly property string today: Qt.formatDateTime(clock.date, "yyyy-MM-dd")

    SystemClock { id: clock; precision: SystemClock.Seconds }
    Poll { id: idle; interval: 1000; command: ["bash", root.idleScript, "status"] }
    Poll { id: diskPoll; interval: 60000; command: ["bash", root.scripts + "root-disk.sh"] }
    Poll {
        id: weatherPoll
        interval: 600000
        command: ["bash", root.scripts + "weather.sh"]
    }
    function refreshWeather() {
        if (!weatherPoll.running) weatherPoll.exec(["bash", scripts + "weather.sh", "refresh"])
    }
    Process {
        command: ["bash", Quickshell.shellDir + "/stats.sh"]
        running: true
        stdout: SplitParser { onRead: data => root.stats = JSON.parse(data) }
    }
    Process {
        command: ["bash", root.scripts + "audio.sh"]
        running: true
        stdout: SplitParser { onRead: data => root.audio = JSON.parse(data) }
    }
    Process {
        id: swaync
        command: ["swaync-client", "--subscribe"]
        running: true
        stdout: SplitParser { onRead: data => root.notifications = JSON.parse(data) }
        onExited: {
            root.notifications = {}
            reconnect.restart()
        }
    }
    Timer { id: reconnect; interval: 2000; onTriggered: swaync.running = true }

    Variants {
        model: Quickshell.screens.filter(s => ["DP-2", "HDMI-A-1"].includes(s.name))
        Bar {
            required property var modelData
            screen: modelData
            stateData: root
            primary: modelData.name === "DP-2"
        }
    }
}
