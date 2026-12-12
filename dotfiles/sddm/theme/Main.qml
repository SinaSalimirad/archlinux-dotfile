import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Window 2.15
import "components"

Rectangle {
    id: root

    width: 1920
    height: 1080
    color: darkMode ? "#09090b" : "#f4f4f5"

    property bool darkMode: config.appearance !== "light"
    property var currentDate: new Date()
    property string pendingAction: ""

    readonly property color foreground: darkMode ? "#fafafa" : "#18181b"
    readonly property color mutedForeground: darkMode ? "#a1a1aa" : "#71717a"
    readonly property color surface: darkMode ? "#e616171a" : "#f2ffffff"
    readonly property color surfaceBorder: darkMode ? "#33ffffff" : "#d9e4e4e7"
    readonly property color fieldSurface: darkMode ? "#1f2024" : "#ffffff"
    readonly property color fieldBorder: darkMode ? "#38383f" : "#e4e4e7"
    readonly property color primarySurface: darkMode ? "#fafafa" : "#18181b"
    readonly property color primaryForeground: darkMode ? "#18181b" : "#fafafa"

    function attemptLogin() {
        errorLabel.text = ""

        if (usernameField.text.trim().length === 0) {
            errorLabel.text = "Enter your username."
            usernameField.forceActiveFocus()
            return
        }

        if (passwordField.text.length === 0) {
            errorLabel.text = "Enter your password."
            passwordField.forceActiveFocus()
            return
        }

        sddm.login(usernameField.text.trim(), passwordField.text, sessionBox.currentIndex)
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.currentDate = new Date()
    }

    Image {
        id: wallpaper
        anchors.fill: parent
        source: Qt.resolvedUrl(config.background)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true

        onStatusChanged: {
            if (status === Image.Error &&
                    source !== Qt.resolvedUrl("assets/backgrounds/default.svg")) {
                source = Qt.resolvedUrl("assets/backgrounds/default.svg")
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: root.darkMode ? "#6509090b" : "#22ffffff"
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: root.darkMode ? "#9909090b" : "#66ffffff"
            }
            GradientStop {
                position: 0.48
                color: root.darkMode ? "#2209090b" : "#11ffffff"
            }
            GradientStop {
                position: 1.0
                color: root.darkMode ? "#7709090b" : "#33ffffff"
            }
        }
    }

    // Top-left clock and date
    Column {
        id: clockBlock
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: 48
        anchors.topMargin: 42
        spacing: 3

        Text {
            text: Qt.formatDateTime(root.currentDate, config.clockFormat)
            color: root.foreground
            font.family: "Inter"
            font.pixelSize: 54
            font.weight: Font.DemiBold
            font.letterSpacing: -1.5
        }

        Text {
            text: Qt.formatDateTime(root.currentDate, config.dateFormat)
            color: root.darkMode ? "#d4d4d8" : "#52525b"
            font.family: "Inter"
            font.pixelSize: 14
            font.weight: Font.Medium
        }
    }

    // Top-right system actions
    Row {
        id: actionBar
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: 48
        anchors.topMargin: 46
        spacing: 10

        IconButton {
            iconSource: Qt.resolvedUrl(root.darkMode
                ? "assets/icons/power-light.svg"
                : "assets/icons/power-dark.svg")
            darkMode: root.darkMode
            accessibleName: "Power off"
            enabled: sddm.canPowerOff
            onClicked: root.pendingAction = "poweroff"
        }

        IconButton {
            iconSource: Qt.resolvedUrl(root.darkMode
                ? "assets/icons/restart-light.svg"
                : "assets/icons/restart-dark.svg")
            darkMode: root.darkMode
            accessibleName: "Restart"
            enabled: sddm.canReboot
            onClicked: root.pendingAction = "restart"
        }

        IconButton {
            iconSource: Qt.resolvedUrl(root.darkMode
                ? "assets/icons/sun-light.svg"
                : "assets/icons/moon-dark.svg")
            darkMode: root.darkMode
            accessibleName: root.darkMode ? "Switch to light mode" : "Switch to dark mode"
            onClicked: root.darkMode = !root.darkMode
        }
    }

    // Login card
    Rectangle {
        id: loginCard
        width: 390
        height: 492
        anchors.centerIn: parent
        radius: 18
        color: root.surface
        border.width: 1
        border.color: root.surfaceBorder

        Column {
            anchors.fill: parent
            anchors.leftMargin: 34
            anchors.rightMargin: 34
            anchors.topMargin: 28
            anchors.bottomMargin: 24
            spacing: 10

            Rectangle {
                width: 76
                height: 76
                radius: 38
                anchors.horizontalCenter: parent.horizontalCenter
                color: root.darkMode ? "#292a30" : "#f4f4f5"
                border.width: 1
                border.color: root.surfaceBorder
                clip: true

                Image {
                    anchors.fill: parent
                    anchors.margins: 2
                    source: Qt.resolvedUrl(config.avatar)
                    fillMode: Image.PreserveAspectCrop
                    smooth: true
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Welcome back"
                color: root.foreground
                font.family: "Inter"
                font.pixelSize: 21
                font.weight: Font.DemiBold
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Sign in to continue"
                color: root.mutedForeground
                font.family: "Inter"
                font.pixelSize: 13
            }

            Item { width: 1; height: 2 }

            TextField {
                id: usernameField
                width: parent.width
                height: 46
                text: userModel.lastUser
                placeholderText: "Username"
                selectByMouse: true
                color: root.foreground
                placeholderTextColor: root.mutedForeground
                font.family: "Inter"
                font.pixelSize: 14
                leftPadding: 14
                rightPadding: 14
                background: Rectangle {
                    radius: 9
                    color: root.fieldSurface
                    border.width: 1
                    border.color: usernameField.activeFocus
                        ? (root.darkMode ? "#a1a1aa" : "#71717a")
                        : root.fieldBorder
                }
                onAccepted: passwordField.forceActiveFocus()
            }

            TextField {
                id: passwordField
                width: parent.width
                height: 46
                placeholderText: "Password"
                echoMode: TextInput.Password
                selectByMouse: true
                color: root.foreground
                placeholderTextColor: root.mutedForeground
                font.family: "Inter"
                font.pixelSize: 14
                leftPadding: 14
                rightPadding: 14
                background: Rectangle {
                    radius: 9
                    color: root.fieldSurface
                    border.width: 1
                    border.color: passwordField.activeFocus
                        ? (root.darkMode ? "#a1a1aa" : "#71717a")
                        : root.fieldBorder
                }
                onAccepted: root.attemptLogin()
            }

            ComboBox {
                id: sessionBox
                width: parent.width
                height: 40
                model: sessionModel
                textRole: "name"
                currentIndex: sessionModel.lastIndex >= 0
                    ? sessionModel.lastIndex : 0
                font.family: "Inter"
                font.pixelSize: 13

                contentItem: Text {
                    leftPadding: 13
                    rightPadding: 30
                    text: sessionBox.displayText
                    color: root.mutedForeground
                    font: sessionBox.font
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }

                background: Rectangle {
                    radius: 9
                    color: root.fieldSurface
                    border.width: 1
                    border.color: root.fieldBorder
                }

                delegate: ItemDelegate {
                    width: sessionBox.width
                    contentItem: Text {
                        text: name
                        color: root.foreground
                        font.family: "Inter"
                        font.pixelSize: 13
                        verticalAlignment: Text.AlignVCenter
                    }
                    highlighted: sessionBox.highlightedIndex === index
                }

                popup: Popup {
                    y: sessionBox.height + 4
                    width: sessionBox.width
                    implicitHeight: contentItem.implicitHeight
                    padding: 4

                    contentItem: ListView {
                        clip: true
                        implicitHeight: contentHeight
                        model: sessionBox.popup.visible
                            ? sessionBox.delegateModel : null
                        currentIndex: sessionBox.highlightedIndex
                    }

                    background: Rectangle {
                        radius: 9
                        color: root.darkMode ? "#202127" : "#ffffff"
                        border.width: 1
                        border.color: root.fieldBorder
                    }
                }
            }

            Text {
                id: errorLabel
                width: parent.width
                height: 18
                color: "#ef4444"
                font.family: "Inter"
                font.pixelSize: 12
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }

            Button {
                id: loginButton
                width: parent.width
                height: 44
                text: "Sign in"
                onClicked: root.attemptLogin()

                contentItem: Text {
                    text: loginButton.text
                    color: root.primaryForeground
                    font.family: "Inter"
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                background: Rectangle {
                    radius: 9
                    color: loginButton.down
                        ? (root.darkMode ? "#d4d4d8" : "#27272a")
                        : root.primarySurface
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: sessionBox.displayText
                color: root.mutedForeground
                font.family: "Inter"
                font.pixelSize: 11
            }
        }
    }

    Connections {
        target: sddm

        function onLoginFailed() {
            errorLabel.text = "Incorrect username or password."
            passwordField.text = ""
            passwordField.forceActiveFocus()
        }

        function onInformationMessage(message) {
            errorLabel.text = message
        }
    }

    Component.onCompleted: {
        if (usernameField.text.length > 0)
            passwordField.forceActiveFocus()
        else
            usernameField.forceActiveFocus()
    }

    // Confirmation overlay for power actions
    Rectangle {
        id: confirmationOverlay
        anchors.fill: parent
        visible: root.pendingAction !== ""
        z: 20
        color: "#99000000"

        MouseArea {
            anchors.fill: parent
            onClicked: root.pendingAction = ""
        }

        Rectangle {
            width: 340
            height: 190
            anchors.centerIn: parent
            radius: 14
            color: root.darkMode ? "#18181b" : "#ffffff"
            border.width: 1
            border.color: root.darkMode ? "#3f3f46" : "#e4e4e7"

            MouseArea {
                anchors.fill: parent
                onClicked: function(mouse) { mouse.accepted = true }
            }

            Column {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 12

                Text {
                    width: parent.width
                    text: root.pendingAction === "poweroff"
                        ? "Power off this device?"
                        : "Restart this device?"
                    color: root.foreground
                    font.family: "Inter"
                    font.pixelSize: 17
                    font.weight: Font.DemiBold
                }

                Text {
                    width: parent.width
                    text: "Any unsaved work in other sessions may be lost."
                    color: root.mutedForeground
                    font.family: "Inter"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                Item { width: 1; height: 4 }

                Row {
                    width: parent.width
                    spacing: 8
                    layoutDirection: Qt.RightToLeft

                    Button {
                        width: (parent.width - 8) / 2
                        height: 38
                        text: root.pendingAction === "poweroff" ? "Power off" : "Restart"
                        onClicked: {
                            if (root.pendingAction === "poweroff" && sddm.canPowerOff)
                                sddm.powerOff()
                            else if (root.pendingAction === "restart" && sddm.canReboot)
                                sddm.reboot()
                            root.pendingAction = ""
                        }
                        contentItem: Text {
                            text: parent.text
                            color: "#ffffff"
                            font.family: "Inter"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            radius: 8
                            color: "#dc2626"
                        }
                    }

                    Button {
                        width: (parent.width - 8) / 2
                        height: 38
                        text: "Cancel"
                        onClicked: root.pendingAction = ""
                        contentItem: Text {
                            text: parent.text
                            color: root.foreground
                            font.family: "Inter"
                            font.pixelSize: 12
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            radius: 8
                            color: root.darkMode ? "#27272a" : "#f4f4f5"
                            border.width: 1
                            border.color: root.fieldBorder
                        }
                    }
                }
            }
        }
    }
}
