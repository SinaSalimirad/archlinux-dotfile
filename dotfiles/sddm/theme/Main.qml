pragma ComponentBehavior: Bound
import QtQuick
import QtQml.Models
import QtQuick.Controls.Basic
import "components"

Rectangle {
    id: root

    width: 1920
    height: 1080
    color: darkMode ? "#09090b" : "#f4f4f5"

    property bool darkMode: config.appearance !== "light"
    property var currentDate: new Date()
    property bool authenticating: false
    property bool loginRevealed: false
    property bool changingUser: false
    property string selectedUser: config.defaultUser || userModel.lastUser || ""
    property string feedback: ""
    property string authenticationMessage: ""
    readonly property int clockDateSize: 16
    readonly property string fontFamily: Qt.fontFamilies().indexOf("Inter") >= 0
        ? "Inter" : "sans-serif"
    readonly property int edgeMargin: width < 1000 ? 24 : 48
    readonly property bool validSession: sessionBox.currentIndex >= 0
        && sessionBox.currentIndex < sessionBox.count

    readonly property color foreground: darkMode ? "#fafafa" : "#18181b"
    readonly property color mutedForeground: darkMode ? "#a1a1aa" : "#52525b"
    readonly property color surface: darkMode ? "#e616171a" : "#f2ffffff"
    readonly property color surfaceBorder: darkMode ? "#33ffffff" : "#d9e4e4e7"
    readonly property color fieldSurface: darkMode ? "#1f2024" : "#ffffff"
    readonly property color fieldBorder: darkMode ? "#38383f" : "#e4e4e7"

    function revealLogin(initialPassword) {
        if (authenticating || powerDialog.visible || sessionBox.popup.visible)
            return
        loginRevealed = true
        passwordField.text = initialPassword
        if (usernameField.text.trim().length === 0) {
            changingUser = true
            usernameField.forceActiveFocus()
        } else {
            passwordField.forceActiveFocus()
            passwordField.cursorPosition = passwordField.length
        }
    }

    function changeUser() {
        passwordField.clear()
        feedback = ""
        changingUser = true
        usernameField.forceActiveFocus()
        usernameField.selectAll()
    }

    function acceptUser() {
        if (usernameField.text.trim().length === 0) {
            feedback = "Enter your username."
            usernameField.forceActiveFocus()
            return
        }
        selectedUser = usernameField.text.trim()
        changingUser = false
        feedback = ""
        passwordField.forceActiveFocus()
    }

    function hideLogin() {
        if (authenticating || powerDialog.visible || sessionBox.popup.visible)
            return
        passwordField.clear()
        idleInput.clear()
        feedback = ""
        changingUser = false
        usernameField.text = selectedUser
        loginRevealed = false
        idleInput.forceActiveFocus()
    }

    function attemptLogin() {
        if (authenticating || powerDialog.visible)
            return
        root.feedback = ""
        authenticationMessage = ""

        if (usernameField.text.trim().length === 0) {
            root.feedback = "Enter your username."
            changingUser = true
            usernameField.forceActiveFocus()
            return
        }

        if (passwordField.text.length === 0) {
            root.feedback = "Enter your password."
            passwordField.forceActiveFocus()
            return
        }

        if (!validSession) {
            root.feedback = "No desktop sessions available."
            return
        }
        selectedUser = usernameField.text.trim()
        changingUser = false
        authenticating = true
        root.feedback = "Signing in…"
        sddm.login(usernameField.text.trim(), passwordField.text, sessionBox.currentIndex)
    }

    Instantiator {
        model: userModel
        delegate: QtObject {
            required property string name
            Component.onCompleted: {
                if (root.selectedUser.length === 0)
                    root.selectedUser = name
            }
        }
    }

    // Keep an actual text input focused while the card is hidden, including IME commits.
    TextInput {
        id: idleInput
        width: 1
        height: 1
        anchors.centerIn: parent
        opacity: 0
        enabled: !root.loginRevealed && !root.authenticating
        echoMode: TextInput.Password
        inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
        Accessible.name: "Type your password to sign in"
        onTextEdited: {
            if (text.length > 0) {
                root.revealLogin(text)
                clear()
            }
        }
        Keys.onReturnPressed: root.revealLogin("")
        Keys.onEnterPressed: root.revealLogin("")
    }

    Keys.onEscapePressed: root.hideLogin()

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.currentDate = new Date()
    }

    Image {
        id: wallpaper
        anchors.fill: parent
        source: Qt.resolvedUrl(config.background || "assets/backgrounds/default.svg")
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: root.darkMode ? 1 : 0.18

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

    // Top-left clock and date
    Column {
        id: clockBlock
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: root.edgeMargin
        anchors.topMargin: 42
        spacing: 3

        Text {
            text: Qt.formatDateTime(root.currentDate, config.clockFormat)
            color: root.foreground
            font.family: root.fontFamily
            font.pixelSize: root.clockDateSize
            font.weight: Font.DemiBold
        }

        Text {
            text: Qt.formatDateTime(root.currentDate, config.dateFormat)
            color: root.darkMode ? "#d4d4d8" : "#52525b"
            font.family: root.fontFamily
            font.pixelSize: root.clockDateSize
            font.weight: Font.Medium
        }
    }

    // Top-right system actions
    Row {
        id: actionBar
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: root.edgeMargin
        anchors.topMargin: 46
        spacing: 10

        IconButton {
            iconSource: Qt.resolvedUrl(root.darkMode
                ? "assets/icons/sun-light.svg"
                : "assets/icons/moon-dark.svg")
            darkMode: root.darkMode
            accessibleName: root.darkMode ? "Switch to light mode" : "Switch to dark mode"
            onClicked: {
                root.darkMode = !root.darkMode
                if (!root.loginRevealed)
                    idleInput.forceActiveFocus()
            }
        }

        IconButton {
            iconSource: Qt.resolvedUrl(root.darkMode
                ? "assets/icons/restart-light.svg"
                : "assets/icons/restart-dark.svg")
            darkMode: root.darkMode
            accessibleName: "Restart"
            enabled: sddm.canReboot && !root.authenticating
            onClicked: powerDialog.request("restart")
        }

        IconButton {
            iconSource: Qt.resolvedUrl(root.darkMode
                ? "assets/icons/power-light.svg"
                : "assets/icons/power-dark.svg")
            darkMode: root.darkMode
            accessibleName: "Power off"
            enabled: sddm.canPowerOff && !root.authenticating
            onClicked: powerDialog.request("poweroff")
        }

    }

    // Login card
    Rectangle {
        id: loginCard
        visible: root.loginRevealed || opacity > 0
        enabled: root.loginRevealed
        opacity: root.loginRevealed ? 1 : 0
        Behavior on opacity {
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }
        transform: Translate {
            y: root.loginRevealed ? 0 : 8
            Behavior on y {
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }
        }
        width: Math.min(390, root.width - 32)
        height: cardContent.implicitHeight + 56
        Behavior on height {
            NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
        }
        anchors.centerIn: parent
        radius: 18
        color: root.surface
        border.width: 1
        border.color: root.surfaceBorder

        Column {
            id: cardContent
            move: Transition {
                NumberAnimation {
                    properties: "x,y"
                    duration: 140
                    easing.type: Easing.OutCubic
                }
            }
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
                    id: avatarImage
                    anchors.fill: parent
                    anchors.margins: 2
                    source: Qt.resolvedUrl(config.avatar || "assets/avatar.svg")
                    onStatusChanged: {
                        if (status === Image.Error && source !== Qt.resolvedUrl("assets/avatar.svg"))
                            source = Qt.resolvedUrl("assets/avatar.svg")
                    }
                    fillMode: Image.PreserveAspectCrop
                    smooth: true
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.selectedUser || "Select user"
                color: root.foreground
                font.family: root.fontFamily
                font.pixelSize: 21
                font.weight: Font.DemiBold
            }

            Button {
                id: changeUserButton
                anchors.horizontalCenter: parent.horizontalCenter
                visible: !root.changingUser
                enabled: !root.authenticating
                text: "Change"
                height: 32
                leftPadding: 12
                rightPadding: 12
                contentItem: Text {
                    text: changeUserButton.text
                    font.family: root.fontFamily
                    font.pixelSize: 13
                    color: root.mutedForeground
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    radius: 6
                    color: changeUserButton.hovered ? root.fieldSurface : "transparent"
                    border.color: changeUserButton.visualFocus ? root.mutedForeground : "transparent"
                }
                onClicked: root.changeUser()
            }

            TextField {
                id: usernameField
                visible: root.changingUser
                Accessible.name: "Username"
                enabled: !root.authenticating
                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
                width: parent.width
                height: 46
                text: root.selectedUser
                placeholderText: "Username"
                selectByMouse: true
                color: root.foreground
                placeholderTextColor: root.mutedForeground
                font.family: root.fontFamily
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
                onAccepted: root.acceptUser()
            }

            TextField {
                id: passwordField
                Accessible.name: "Password"
                enabled: !root.authenticating
                inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
                width: parent.width
                height: 46
                placeholderText: "Password"
                echoMode: TextInput.Password
                selectByMouse: true
                color: root.foreground
                placeholderTextColor: root.mutedForeground
                font.family: root.fontFamily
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

            Text {
                id: capsLockWarning
                width: parent.width
                visible: keyboard.capsLock
                text: "Caps Lock is on"
                color: root.darkMode ? "#fcd34d" : "#92400e"
                font.family: root.fontFamily
                font.pixelSize: 12
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                Accessible.role: Accessible.StaticText
                Accessible.name: text
            }

            Text {
                id: errorLabel
                width: parent.width
                height: Math.max(32, implicitHeight)
                text: root.feedback || (root.validSession ? "" : "No desktop sessions available.")
                Accessible.role: Accessible.StaticText
                Accessible.name: text
                color: root.authenticating ? root.mutedForeground
                    : (root.darkMode ? "#fca5a5" : "#b91c1c")
                font.family: root.fontFamily
                font.pixelSize: 12
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                wrapMode: Text.WordWrap
            }
        }
    }

    Row {
        id: sessionBar
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: root.edgeMargin
        anchors.bottomMargin: 40
        spacing: 10

        KeyboardLayoutIndicator {
            id: layoutIndicator
            keyboardModel: keyboard
            darkMode: root.darkMode
            fontFamily: root.fontFamily
        }

        ComboBox {
            id: sessionBox
            Accessible.name: "Desktop session"
            enabled: !root.authenticating && count > 0
            width: Math.min(250, root.width - 2 * root.edgeMargin - layoutIndicator.width - sessionBar.spacing)
            height: 40
            model: sessionModel
            textRole: "name"
            currentIndex: count > 0
                ? Math.max(0, Math.min(sessionModel.lastIndex, count - 1)) : -1
            font.family: root.fontFamily
            font.pixelSize: 13

            contentItem: Text {
                leftPadding: 13
                rightPadding: 30
                text: sessionBox.count > 0 ? sessionBox.displayText : "No sessions available"
                color: root.mutedForeground
                font: sessionBox.font
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }

            background: Rectangle {
                radius: 9
                color: root.fieldSurface
                border.width: 1
                border.color: sessionBox.activeFocus ? root.mutedForeground : root.fieldBorder
            }

            indicator: Text {
                x: sessionBox.width - width - 14
                y: (sessionBox.height - height) / 2
                text: "⌄"
                color: root.foreground
                font.pixelSize: 18
            }

            delegate: ItemDelegate {
                id: sessionDelegate
                required property string name
                required property int index
                height: 38
                width: sessionBox.width
                contentItem: Text {
                    text: sessionDelegate.name
                    color: root.foreground
                    font.family: root.fontFamily
                    font.pixelSize: 13
                    verticalAlignment: Text.AlignVCenter
                }
                highlighted: sessionBox.highlightedIndex === sessionDelegate.index
                background: Rectangle {
                    radius: 6
                    color: sessionDelegate.highlighted
                        ? (root.darkMode ? "#3f3f46" : "#e4e4e7") : "transparent"
                }
            }

            popup: Popup {
                y: -height - 6
                width: sessionBox.width
                implicitHeight: Math.min(contentItem.implicitHeight + 2 * padding, 240)
                padding: 4
                enter: Transition {
                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 100 }
                }
                exit: Transition {
                    NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 80 }
                }
                onClosed: {
                    if (!root.loginRevealed)
                        idleInput.forceActiveFocus()
                }

                contentItem: ListView {
                    clip: true
                    implicitHeight: contentHeight
                    model: sessionBox.popup.visible
                        ? sessionBox.delegateModel : null
                    currentIndex: sessionBox.highlightedIndex
                    ScrollIndicator.vertical: ScrollIndicator { }
                }

                background: Rectangle {
                    radius: 9
                    color: root.darkMode ? "#202127" : "#ffffff"
                    border.width: 1
                    border.color: root.fieldBorder
                }
            }
        }
    }

    Connections {
        target: sddm

        function onLoginFailed() {
            root.authenticating = false
            root.feedback = root.authenticationMessage
                || "Sign-in failed. Check your credentials or try again later."
            passwordField.text = ""
            passwordField.forceActiveFocus()
        }

        function onInformationMessage(message: string) {
            root.authenticationMessage = message
            root.feedback = message
        }
    }

    Component.onCompleted: idleInput.forceActiveFocus()

    PowerDialog {
        id: powerDialog
        parent: root
        darkMode: root.darkMode
        fontFamily: root.fontFamily
        onConfirmed: function(action) {
            if (action === "poweroff" && sddm.canPowerOff)
                sddm.powerOff()
            else if (action === "restart" && sddm.canReboot)
                sddm.reboot()
        }
    }
}
