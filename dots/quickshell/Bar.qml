import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

PanelWindow {
    id: bar
    required property var stateData
    required property bool primary
    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property var player: stateData.player
    readonly property var weather: stateData.weather
    readonly property var disk: stateData.disk
    readonly property int count: stateData.notifications.count ?? 0
    anchors { top: true; left: true; right: true }
    implicitHeight: 24
    color: "#1e222a"
    WlrLayershell.namespace: "quickshell-bar"

    function forecastLine(label, day) {
        const details = []
        if (day?.low != null && day.high != null)
            details.push(day.low + "° to " + day.high + "°C")
        if (day?.precipitation != null)
            details.push(day.precipitation + "% peak precip. chance")
        return details.length ? label + ": " + details.join(" · ") : ""
    }

    Row {
        id: workspaces
        x: 15
        spacing: 2
        Repeater {
            model: 10
            Chip {
                required property int index
                readonly property int number: index + 1
                readonly property bool active: bar.monitor?.activeWorkspace?.id === number
                readonly property var workspace: Hyprland.workspaces.values.find(w => w.id === number)
                text: number
                width: 30
                interactive: true
                bold: active
                ink: active || workspace?.toplevels.values.length ? "#98c379" : "#61afef"
                onClick: Quickshell.execDetached(["hyprctl", "dispatch",
                    "hl.dsp.focus({ workspace = " + number + ", on_current_monitor = true })"])
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 2
                    color: parent.active ? "#c678dd" : "transparent"
                }
            }
        }
        Divider {}
    }
    component Divider: Chip { text: "|"; ink: "#565c64" }
    Row {
        anchors.right: widgets.left
        Chip {
            id: song
            readonly property string track: [bar.player?.trackArtist, bar.player?.trackTitle].filter(Boolean).join(" · ")
            visible: bar.primary && track !== "" && width > 12
            labelWidth: width - 12
            width: Math.max(12, Math.min(580, measure.advanceWidth, widgets.x - workspaces.width - 60) + 12)
            TextMetrics { id: measure; text: song.text; font.family: "JetBrains Mono"; font.pixelSize: 16 }
            text: "󰝚 " + track
            ink: "#e06c75"
            interactive: true
            hint: "Play / pause • Right-click for next"
            onClick: right => right ? bar.player.next() : bar.player.togglePlaying()
        }
        Divider { visible: song.visible }
    }
    Row {
        id: widgets
        anchors.right: parent.right
        anchors.rightMargin: 15
        Row {
            visible: bar.primary
            Chip {
                textFormat: Text.StyledText
                text: (bar.weather.icon ?? "") + (bar.weather.temp ?? "--") +
                      "°  <font color='#56b6c2'>󰖌" + (bar.weather.humidity ?? "--") +
                      "%</font>  <font color='#98c379'>" + (bar.weather.wind ?? "--") + " km/h</font>"
                hint: {
                    const weather = bar.weather
                    let current = weather.condition ?? "Loading weather…"
                    if (!weather.error && weather.feels_like != null)
                        current += " · Feels like " + weather.feels_like + "°C"
                    return [
                        current,
                        bar.forecastLine("Today", weather.forecast?.today),
                        bar.forecastLine("Tomorrow", weather.forecast?.tomorrow),
                        "Left-click to refresh • Right-click for Open-Meteo"
                    ].filter(Boolean).join("\n")
                }
                interactive: true
                ink: "#e5c07b"
                onClick: right => {
                    if (right) Quickshell.execDetached(["xdg-open", "https://open-meteo.com/en/licence"])
                    else bar.stateData.refreshWeather()
                }
            }
            Divider {}
            Chip { text: "󰍛 " + (bar.stateData.stats.cpu ?? "--") + "%"; ink: "#e06c75" }
            Divider {}
            Chip { text: "󰉉 " + (bar.stateData.stats.ram ?? "--") + "%"; ink: "#98c379" }
            Divider {}
            Chip {
                text: "󰋊 " + (bar.disk.percent >= 0 ? bar.disk.percent : "--") + "%"
                ink: bar.disk.percent >= 95 ? "#e06c75" : bar.disk.percent >= 85 ? "#e5c07b" : "#56b6c2"
                hint: bar.disk.available ? "/ • " + bar.disk.available + " available" : "Disk usage unavailable"
            }
            Divider {}
        }
        Chip {
            text: bar.stateData.audio.muted ? "󰖁 Muted" : "󰕾 " + (bar.stateData.audio.volume ?? "--") + "%"
            interactive: true
            ink: "#61afef"
            hint: "Mute • Right-click for mixer • Scroll for volume"
            onClick: right => Quickshell.execDetached(right ? ["pavucontrol"] : ["amixer", "set", "Master", "toggle"])
            onScroll: up => Quickshell.execDetached(["amixer", "set", "Master", up ? "1%+" : "1%-", "unmute"])
        }
        Divider {}
        Chip {
            text: bar.stateData.suspendEnabled ? "󰤄" : "󰅶"
            ink: bar.stateData.suspendEnabled ? "#61afef" : "#e5c07b"
            hint: bar.stateData.suspendEnabled ? "Suspend after 30 idle minutes • Click to disable" : "Automatic suspend disabled • Click to enable"
            interactive: true
            onClick: Quickshell.execDetached(["bash", bar.stateData.idleScript, "toggle"])
        }
        Divider {}
        Chip {
            text: bar.stateData.time
            ink: "#61afef"
            fontSize: 14
            interactive: true
            hint: "Open Google Calendar"
            onClick: Quickshell.execDetached(["xdg-open", "https://calendar.google.com"])
        }
        Loader {
            active: bar.primary
            sourceComponent: Row {
                Divider {}
                Tray { panel: bar }
                Divider {}
                Chip {
                    text: bar.count ? "" : ""
                    ink: bar.count ? "#e06c75" : "#abb2bf"
                    hint: bar.count + " notifications"
                    interactive: true
                    onClick: Quickshell.execDetached(["swaync-client", "--toggle-panel"])
                }
            }
        }
    }

    CalendarPanel {
        screen: bar.screen
        today: bar.stateData.today
        visible: bar.primary && !!bar.stateData.notifications.visible
    }
}
