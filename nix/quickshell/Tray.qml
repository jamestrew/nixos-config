import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets

Row {
    id: tray
    required property var panel
    spacing: 4
    Repeater {
        model: SystemTray.items
        MouseArea {
            id: button
            required property var modelData
            width: 24; height: 24
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            BarHint {
                target: button
                hovered: button.containsMouse && !menu.visible
                message: button.modelData.tooltipTitle || button.modelData.title || button.modelData.id
            }
            Rectangle {
                anchors.fill: parent
                color: button.containsMouse ? "#353b45" : "transparent"
                IconImage {
                    anchors.centerIn: parent
                    implicitSize: 20
                    source: button.modelData.icon
                }
            }
            onClicked: event => {
                const app = modelData
                if (event.button === Qt.MiddleButton) app.secondaryActivate()
                else if (app.hasMenu) menu.open(app, mapToItem(tray.panel.contentItem, width, 0).x)
                else if (event.button === Qt.LeftButton) app.activate()
            }
            onWheel: event => modelData.scroll(event.angleDelta.y, false)
        }
    }
    TrayMenu { id: menu; screen: tray.panel.screen }
}
