import QtQuick 2.15

Item {
    id: root

    width: 42
    height: 42

    property url iconSource
    property string accessibleName: ""
    property bool darkMode: true
    property bool hovered: false

    signal clicked()

    opacity: enabled ? 1.0 : 0.4

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: root.hovered
            ? (root.darkMode ? "#24ffffff" : "#12000000")
            : (root.darkMode ? "#16ffffff" : "#d9ffffff")
        border.width: 1
        border.color: root.darkMode ? "#28ffffff" : "#dce4e4e7"
    }

    Image {
        anchors.centerIn: parent
        width: 18
        height: 18
        source: root.iconSource
        sourceSize: Qt.size(18, 18)
        smooth: true
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.enabled
        hoverEnabled: true
        onEntered: root.hovered = true
        onExited: root.hovered = false
        onClicked: root.clicked()
    }

}
