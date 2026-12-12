import QtQuick

Rectangle {
    id: indicator
    property var keyboardModel
    property bool darkMode: true
    property string fontFamily: "sans-serif"
    readonly property var activeLayout: keyboardModel
        && keyboardModel.currentLayout >= 0
        && keyboardModel.currentLayout < keyboardModel.layouts.length
        ? keyboardModel.layouts[keyboardModel.currentLayout] : null
    readonly property string layoutCode: activeLayout ? activeLayout.shortName : ""
    readonly property string layoutName: activeLayout ? activeLayout.longName : ""
    readonly property string layoutLabel: {
        // This SDDM build can expose an empty shortName; use its actual layout name.
        if (!layoutCode) {
            if (/^English(?:\s|$)/i.test(layoutName)) return "EN"
            if (/^(?:Persian|Farsi)(?:\s|$)/i.test(layoutName)) return "FA"
            return layoutName || "—"
        }
        switch (layoutCode.toLowerCase()) {
        case "us": case "gb": return "EN"
        case "ir": return "FA"
        case "ara": return "AR"
        default: return layoutCode ? layoutCode.toUpperCase() : "—"
        }
    }
    width: 72
    height: 40
    radius: 9
    color: darkMode ? "#1f2024" : "#ffffff"
    border.color: darkMode ? "#38383f" : "#e4e4e7"
    Accessible.role: Accessible.StaticText
    Accessible.name: activeLayout
        ? "Keyboard layout: " + activeLayout.longName : "Keyboard layout unavailable"
    Text {
        anchors.fill: parent
        anchors.margins: 8
        text: indicator.layoutLabel
        color: indicator.darkMode ? "#fafafa" : "#18181b"
        font.family: indicator.fontFamily
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        Accessible.ignored: true
    }
}
