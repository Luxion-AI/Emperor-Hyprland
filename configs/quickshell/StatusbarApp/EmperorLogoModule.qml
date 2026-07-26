import Quickshell
import QtQuick
import qs.CustomTheme

Rectangle {
    id: btn
    property bool focused: false
    signal clicked()

    function activate(): void { btn.clicked() }

    readonly property bool active: mouseArea.containsMouse || btn.focused

    implicitWidth: 36
    implicitHeight: 36
    radius: 18

    color: btn.active ? Theme.primary : "transparent"

    Behavior on color {
        ColorAnimation { duration: 500; easing.type: Easing.OutQuint }
    }

    Image {
        anchors.centerIn: parent
        source: Quickshell.env("HOME") + "/.config/emperor/assets/emperor-logo-white.png"
        width: 28
        height: 28
        sourceSize.width: 28
        sourceSize.height: 28
        fillMode: Image.PreserveAspectFit
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            btn.clicked()
            Quickshell.execDetached(["qs", "ipc", "call", "sidebar", "toggle"])
        }
    }
}
