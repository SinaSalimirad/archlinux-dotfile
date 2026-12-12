import QtQuick
import QtQuick.Controls.Basic

Button {
    id: control
    implicitWidth: 42
    implicitHeight: 42
    property url iconSource
    property string accessibleName: ""
    property bool darkMode: true
    Accessible.name: accessibleName
    hoverEnabled: true
    opacity: enabled ? 1 : 0.4
    contentItem: Image {
        source: control.iconSource
        sourceSize: Qt.size(18, 18)
        fillMode: Image.Pad
    }
    background: Rectangle {
        radius: 10
        color: control.down || control.hovered
            ? (control.darkMode ? "#343438" : "#e4e4e7")
            : (control.darkMode ? "#242427" : "#fafafa")
        Behavior on color {
            ColorAnimation { duration: 90 }
        }
        border.width: control.visualFocus ? 2 : 1
        border.color: control.visualFocus
            ? (control.darkMode ? "#fafafa" : "#18181b")
            : (control.darkMode ? "#3f3f46" : "#d4d4d8")
    }
}
