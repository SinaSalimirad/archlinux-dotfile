import QtQuick
import QtQuick.Window
import QtQuick.Controls.Basic

Popup {
    id: dialog
    property bool darkMode: true
    property string fontFamily: "sans-serif"
    property string action: ""
    property var previousFocus: null
    signal confirmed(string action)
    width: Math.min(360, parent.width - 32)
    height: contentColumn.implicitHeight + 48
    anchors.centerIn: parent
    padding: 24
    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    function request(actionName) {
        previousFocus = parent.Window.window.activeFocusItem
        action = actionName
        open()
    }
    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 120 }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 100 }
    }
    onAboutToShow: cancelButton.forceActiveFocus()
    onClosed: {
        action = ""
        if (previousFocus)
            previousFocus.forceActiveFocus()
    }
    Overlay.modal: Rectangle { color: "#99000000" }
    background: Rectangle {
        radius: 14
        color: dialog.darkMode ? "#18181b" : "#ffffff"
        border.color: dialog.darkMode ? "#3f3f46" : "#d4d4d8"
    }
    contentItem: Column {
        id: contentColumn
        Accessible.name: dialog.action === "poweroff" ? "Confirm power off" : "Confirm restart"
        spacing: 16
        Text {
            width: parent.width
            text: dialog.action === "poweroff" ? "Power off this device?" : "Restart this device?"
            wrapMode: Text.WordWrap
            color: dialog.darkMode ? "#fafafa" : "#18181b"
            font.family: dialog.fontFamily
            font.pixelSize: 17
            font.weight: Font.DemiBold
        }
        Text {
            width: parent.width
            text: "Any unsaved work in other sessions may be lost."
            wrapMode: Text.WordWrap
            color: dialog.darkMode ? "#a1a1aa" : "#52525b"
            font.family: dialog.fontFamily
            font.pixelSize: 13
        }
        Row {
            width: parent.width
            spacing: 8
            ThemeButton {
                id: cancelButton
                width: (parent.width - 8) / 2
                text: "Cancel"
                secondary: true
                darkMode: dialog.darkMode
                fontFamily: dialog.fontFamily
                KeyNavigation.tab: confirmButton
                KeyNavigation.backtab: confirmButton
                onClicked: dialog.close()
            }
            ThemeButton {
                id: confirmButton
                width: (parent.width - 8) / 2
                text: dialog.action === "poweroff" ? "Power off" : "Restart"
                destructive: true
                darkMode: dialog.darkMode
                fontFamily: dialog.fontFamily
                KeyNavigation.tab: cancelButton
                KeyNavigation.backtab: cancelButton
                onClicked: {
                    dialog.confirmed(dialog.action)
                    dialog.close()
                }
            }
        }
    }
}
