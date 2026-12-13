import QtQuick

Rectangle {
    id: chip
    property alias text: label.text
    property alias textFormat: label.textFormat
    property alias fontSize: label.font.pixelSize
    property alias ink: label.color
    property alias bold: label.font.bold
    property alias labelWidth: label.width
    property string hint: ""
    property bool interactive: false
    signal click(bool right)
    signal scroll(bool up)
    implicitWidth: label.width + 12
    implicitHeight: 24
    color: interactive && mouse.containsMouse ? "#353b45" : "transparent"
    Text {
        id: label
        anchors.centerIn: parent
        font.family: "JetBrains Mono"
        font.pixelSize: 16
        color: "#abb2bf"
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: chip.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: event => chip.click(event.button === Qt.RightButton)
        onWheel: event => chip.scroll(event.angleDelta.y > 0)
    }
    Loader {
        active: chip.hint !== ""
        sourceComponent: BarHint { target: chip; message: chip.hint; hovered: mouse.containsMouse }
    }
}
