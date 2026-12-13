import QtQuick
import QtQuick.Controls.Basic
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import Quickshell.Widgets

PanelWindow {
    id: popup
    property SystemTrayItem app: null
    property Item rootMenu: null
    property Item activeMenu: null
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    color: "transparent"
    visible: app !== null && app.hasMenu

    function open(item, edge) {
        dismiss()
        app = item
        rootMenu = page.createObject(input, { handle: item.menu, title: item.title || item.id, edge: edge })
        activeMenu = rootMenu
        input.forceActiveFocus()
    }

    function closeChild(parentMenu) {
        const child = parentMenu.childMenu
        if (!child) return
        closeChild(child)
        if (activeMenu === child) activeMenu = parentMenu
        parentMenu.childMenu = null
        child.destroy()
    }

    function resetMenus() {
        if (!rootMenu) return
        closeChild(rootMenu)
        rootMenu.destroy()
        rootMenu = null
        activeMenu = null
    }

    function dismiss() {
        resetMenus()
        app = null
    }

    function back(menu) {
        if (menu.parentMenu) closeChild(menu.parentMenu)
        else dismiss()
    }

    function enterSubmenu(parentMenu, item, y, focusChild) {
        if (parentMenu.childMenu?.handle !== item) {
            closeChild(parentMenu)
            parentMenu.childMenu = page.createObject(input, {
                parentMenu: parentMenu,
                handle: item,
                title: item.text,
                edge: parentMenu.x,
                rowY: y
            })
        }
        if (focusChild) activeMenu = parentMenu.childMenu
    }

    Connections {
        target: popup.app
        function onHasMenuChanged() { if (!popup.app?.hasMenu) popup.dismiss() }
    }
    onVisibleChanged: if (!visible) resetMenus()

    MouseArea {
        id: input
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onClicked: popup.dismiss()
        focus: true
        Keys.onPressed: event => {
            const menu = popup.activeMenu
            if (!menu) return
            switch (event.key) {
            case Qt.Key_Escape: popup.dismiss(); break
            case Qt.Key_Left:
            case Qt.Key_Backspace: popup.back(menu); break
            case Qt.Key_Up: menu.move(-1); break
            case Qt.Key_Down: menu.move(1); break
            case Qt.Key_Right: menu.choose(true); break
            case Qt.Key_Return:
            case Qt.Key_Enter:
            case Qt.Key_Space: menu.choose(false); break
            default: return
            }
            event.accepted = true
        }
    }

    // Keep parent pages and their D-Bus menu openers alive while a submenu is visible.
    Component {
        id: page
        Rectangle {
            id: card
            required property var handle
            required property string title
            required property real edge
            property Item parentMenu: null
            property Item childMenu: null
            property real rowY: 28
            readonly property int rowHeight: 34

            width: Math.min(340, input.width - 8)
            height: 50 + Math.min(input.height - 90, Math.max(36, list.contentHeight))
            x: Math.max(4, Math.min(edge - width, input.width - width - 4))
            y: Math.max(28, Math.min(rowY - 43, input.height - height - 4))
            color: "#202530"
            border.color: "#637086"
            radius: 6

            function selectable(i) {
                const item = list.model[i]
                return item && item.enabled && !item.isSeparator
            }

            function move(step) {
                popup.closeChild(card)
                for (let i = 1; i <= list.count; i++) {
                    const start = list.currentIndex < 0 && step < 0 ? 0 : list.currentIndex
                    const next = (start + step * i + list.count) % list.count
                    if (selectable(next)) {
                        list.currentIndex = next
                        list.positionViewAtIndex(next, ListView.Contain)
                        return
                    }
                }
            }

            function choose(submenuOnly) {
                if (!selectable(list.currentIndex)) return
                const item = list.model[list.currentIndex]
                if (item.hasChildren) {
                    const y = list.currentItem.mapToItem(input, 0, 0).y
                    popup.enterSubmenu(card, item, y, true)
                } else if (!submenuOnly) {
                    item.triggered()
                    popup.dismiss()
                }
            }

            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
            Chip {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 7
                width: parent.width - 16; labelWidth: width - 24; height: 32
                ink: "#93ceff"
                text: (card.parentMenu ? "‹  Back    " : "×  ") + card.title
                interactive: true
                onClick: popup.back(card)
            }

            ListView {
                id: list
                anchors.fill: parent
                anchors.margins: 7
                anchors.topMargin: 43
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                QsMenuOpener { id: opener; menu: card.handle }
                model: opener.children.values
                keyNavigationEnabled: false
                ScrollBar.vertical: ScrollBar {}
                WheelHandler {
                    id: wheel
                    target: null
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: event => {
                        popup.closeChild(card)
                        list.cancelFlick()
                        const ticks = event.angleDelta.y / 120
                        const wheelStep = ticks * 3 * card.rowHeight
                        // Wayland can provide both a small pixel delta and a full wheel tick.
                        const delta = Math.abs(ticks) >= 1 && Number.isInteger(ticks)
                            ? wheelStep : (event.pixelDelta.y || wheelStep)
                        const end = list.originY + Math.max(0, list.contentHeight - list.height)
                        list.contentY = Math.max(list.originY, Math.min(end, list.contentY - delta))
                        event.accepted = true
                    }
                }
                onMovementStarted: popup.closeChild(card)
                onCountChanged: Qt.callLater(() => {
                    if (!card.selectable(currentIndex)) card.move(1)
                })

                Text {
                    visible: !list.count
                    anchors.centerIn: parent
                    color: "#abb2bf"
                    text: "Waiting for menu items…"
                }

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property var entry: modelData
                    readonly property bool selected: ListView.isCurrentItem && enabled
                    width: list.width - 8
                    height: entry.isSeparator ? 9 : card.rowHeight
                    enabled: entry.enabled && !entry.isSeparator
                    radius: 4
                    color: selected ? "#375b85" : "transparent"
                    border.color: selected ? "#85bdf4" : "transparent"

                    Rectangle {
                        visible: row.entry.isSeparator
                        anchors.centerIn: parent
                        width: parent.width - 16; height: 1
                        color: "#485266"
                    }
                    IconImage {
                        x: 8; anchors.verticalCenter: parent.verticalCenter
                        implicitSize: 18
                        source: row.entry.icon
                        visible: row.entry.buttonType === QsMenuButtonType.None && source !== ""
                    }
                    Text {
                        x: 10; anchors.verticalCenter: parent.verticalCenter
                        visible: row.entry.buttonType !== QsMenuButtonType.None
                        text: row.entry.checkState === Qt.Checked ? "✓" : "○"
                        color: "#98c379"
                    }
                    Text {
                        x: 34; width: parent.width - 62
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.entry.text
                        textFormat: Text.PlainText
                        font.pixelSize: 15
                        elide: Text.ElideRight
                        color: row.enabled ? "#f4f7ff" : "#858fa1"
                    }
                    Text {
                        anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                        text: row.entry.hasChildren ? "‹" : ""
                        font.pixelSize: 21
                        color: "#abb2bf"
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: {
                            if (wheel.active || list.moving) return
                            popup.activeMenu = card
                            list.currentIndex = row.index
                            hoverDelay.restart()
                        }
                        onExited: hoverDelay.stop()
                        onClicked: {
                            hoverDelay.stop()
                            popup.activeMenu = card
                            list.currentIndex = row.index
                            card.choose(false)
                        }
                    }
                    Timer {
                        id: hoverDelay
                        interval: 240
                        onTriggered: {
                            if (list.moving || wheel.active) return
                            if (row.entry.hasChildren)
                                popup.enterSubmenu(card, row.entry, row.mapToItem(input, 0, 0).y, false)
                            else popup.closeChild(card)
                        }
                    }
                }
            }
        }
    }
}
