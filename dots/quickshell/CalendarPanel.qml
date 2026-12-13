import QtQuick
import QtQuick.Controls.Basic
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: calendar
    required property string today
    anchors { top: true; right: true }
    margins { top: 30; right: 10 }
    implicitWidth: 350
    implicitHeight: 212
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    color: "#1e222a"
    property date month: new Date()
    onVisibleChanged: if (visible) month = new Date()

    Column {
        anchors.centerIn: parent
        Row {
            Chip {
                text: "◀"; interactive: true
                onClick: calendar.month = new Date(grid.year, grid.month - 1, 1)
            }
            Item {
                width: 270; height: 24
                Chip {
                    anchors.centerIn: parent
                    text: grid.title
                    interactive: true
                    onClick: calendar.month = new Date()
                }
            }
            Chip {
                text: "▶"; interactive: true
                onClick: calendar.month = new Date(grid.year, grid.month + 1, 1)
            }
        }
        DayOfWeekRow {
            width: 330; height: 24
            delegate: Text {
                required property var model
                horizontalAlignment: Text.AlignHCenter
                text: model.shortName
                color: "#93ceff"
            }
        }
        MonthGrid {
            id: grid
            width: 330; height: 150
            month: calendar.month.getMonth()
            year: calendar.month.getFullYear()
            delegate: Text {
                required property var model
                readonly property bool isToday: Qt.formatDateTime(model.date, "yyyy-MM-dd") === calendar.today
                horizontalAlignment: Text.AlignHCenter
                text: model.day
                font.bold: isToday
                color: isToday ? "#61afef" : model.month === grid.month ? "#abb2bf" : "#727985"
            }
        }
    }
}
