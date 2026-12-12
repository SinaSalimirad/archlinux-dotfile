import QtQuick
import QtQuick.Controls.Basic

Button {
    id: control
    property bool darkMode: true
    property bool destructive: false
    property bool secondary: false
    property string fontFamily: "sans-serif"
    implicitHeight: 44
    hoverEnabled: true
    opacity: enabled ? 1 : 0.45
    contentItem: Text {
        text: control.text
        color: control.destructive ? "#ffffff"
            : control.secondary ? (control.darkMode ? "#fafafa" : "#18181b")
            : (control.darkMode ? "#18181b" : "#fafafa")
        font.family: control.fontFamily
        font.pixelSize: 14
        font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
    background: Rectangle {
        radius: 9
        color: control.destructive ? (control.down ? "#991b1b" : "#b91c1c")
            : control.secondary ? (control.darkMode ? "#27272a" : "#f4f4f5")
            : control.darkMode ? (control.down || control.hovered ? "#d4d4d8" : "#fafafa")
            : (control.down || control.hovered ? "#3f3f46" : "#18181b")
        border.width: control.visualFocus ? 2 : 1
        border.color: control.visualFocus ? (control.darkMode ? "#a1a1aa" : "#71717a")
            : control.secondary ? (control.darkMode ? "#3f3f46" : "#d4d4d8") : color
    }
}
