/*
 * Silverskin: SDDM greeter (Qt6)
 * A white skin window on the chrome-cable wallpaper: silver title strip with round
 * buttons, a buddy-list of users under a black header bar, thin-ruled fields,
 * pill buttons, and a black log-on key.
 */
import QtQuick
import QtQuick.Window

Item {
    id: root
    width: Screen.width
    height: Screen.height

    FontLoader { id: sans; source: "art/DejaVuSans.ttf" }
    FontLoader { id: bold; source: "art/DejaVuSans-Bold.ttf" }

    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string message: ""
    property bool failed: false
    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    function doLogin() {
        if (!userField.text.length) { userField.forceActiveFocus(); return }
        root.message = "Signing on " + userField.text + " ..."
        root.failed = false
        loginWatchdog.restart()
        sddm.login(userField.text, pwField.text, root.sessionIndex)
    }
    // if the login service never answers (it doesn't in --test-mode), don't hang on "Signing on ..."
    Timer {
        id: loginWatchdog; interval: 12000
        onTriggered: { root.failed = true; root.message = "No answer from the login service. Try again."; pwField.forceActiveFocus() }
    }
    Connections {
        target: sddm
        function onLoginFailed() {
            loginWatchdog.stop()
            root.failed = true
            root.message = "Sign-on failed. Check the password."
            pwField.text = ""
            pwField.forceActiveFocus()
            shake.restart()
        }
        function onLoginSucceeded() { loginWatchdog.stop(); root.message = "Loading session ..." }
    }

    Image { anchors.fill: parent; source: "art/wallpaper.png"; fillMode: Image.PreserveAspectCrop; smooth: true }

    Item {
        id: win
        readonly property real s: Math.max(1, Math.min(root.width / 1920, root.height / 1080))
        width: 640 * s; height: 392 * s
        x: (root.width - width) / 2; y: (root.height - height) / 2 - 20 * s

        SequentialAnimation {
            id: shake
            NumberAnimation { target: win; property: "x"; to: (root.width - win.width) / 2 - 10; duration: 40 }
            NumberAnimation { target: win; property: "x"; to: (root.width - win.width) / 2 + 10; duration: 60 }
            NumberAnimation { target: win; property: "x"; to: (root.width - win.width) / 2 - 6; duration: 50 }
            NumberAnimation { target: win; property: "x"; to: (root.width - win.width) / 2; duration: 40 }
        }

        // soft drop shadow
        Repeater {
            model: 6
            Rectangle { required property int index
                x: (4 + index * 2) * win.s; y: (6 + index * 2.5) * win.s; width: win.width; height: win.height
                radius: 8 * win.s; color: "#000000"; opacity: 0.05 }
        }
        Rectangle {
            id: frame
            anchors.fill: parent; radius: 6 * win.s
            color: "#ececea"; border.color: "#5c5e60"; border.width: 1
            clip: true

            // title strip
            Rectangle {
                id: title
                x: 1; y: 1; width: parent.width - 2; height: 24 * win.s; radius: 5 * win.s
                gradient: Gradient {
                    GradientStop { position: 0; color: "#f4f4f4" }
                    GradientStop { position: 0.45; color: "#d6d6d6" }
                    GradientStop { position: 0.55; color: "#c7c7c7" }
                    GradientStop { position: 1; color: "#b2b2b0" }
                }
                Rectangle { y: parent.height - 1; width: parent.width; height: 1; color: "#5c5e60" }
                Rectangle { x: 4; y: 1; width: parent.width - 8; height: 1; color: "#ffffff" }
                Text {
                    x: 10 * win.s; anchors.verticalCenter: parent.verticalCenter
                    text: "Sign On" + (sddm.hostName ? "  -  " + sddm.hostName : "")
                    font.family: bold.name; font.pixelSize: 11 * win.s; color: "#141414"
                }
                Row {
                    anchors.right: parent.right; anchors.rightMargin: 7 * win.s
                    anchors.verticalCenter: parent.verticalCenter; spacing: 3 * win.s
                    Repeater { model: 2; SkinDot {} }
                }
            }

            // buddy list of users
            Rectangle {
                id: list
                x: 10 * win.s; y: title.height + 10 * win.s
                width: 220 * win.s; height: parent.height - y - 44 * win.s
                color: "#ffffff"; border.color: "#919598"; border.width: 1
                Rectangle {
                    id: head
                    x: 1; y: 1; width: parent.width - 2; height: 18 * win.s; color: "#141414"
                    Rectangle { width: parent.width; height: 1; color: "#3a3a3c" }
                    Text { x: 6 * win.s; anchors.verticalCenter: parent.verticalCenter; text: "Users (" + userModel.count + ")"
                        font.family: bold.name; font.pixelSize: 11 * win.s; color: "#ffffff" }
                    Text { anchors.right: parent.right; anchors.rightMargin: 6 * win.s; anchors.verticalCenter: parent.verticalCenter
                        text: "▼"; font.pixelSize: 8 * win.s; color: "#ffffff" }
                }
                ListView {
                    id: users
                    x: 1; y: head.y + head.height; width: parent.width - 2; height: parent.height - y - 1
                    clip: true; model: userModel; currentIndex: root.userIndex
                    interactive: count * 22 * win.s > height
                    delegate: Rectangle {
                        required property int index
                        required property string name
                        required property string realName
                        readonly property bool current: ListView.isCurrentItem
                        width: users.width; height: 22 * win.s
                        color: current ? "#141414" : (index % 2 ? "#f4f4f2" : "#ffffff")
                        // tiny buddy glyph: head + shoulders
                        Item {
                            x: 8 * win.s; width: 10 * win.s; height: 12 * win.s; anchors.verticalCenter: parent.verticalCenter
                            Rectangle { x: 2.5 * win.s; width: 5 * win.s; height: 5 * win.s; radius: width / 2; color: parent.parent.current ? "#ffffff" : "#141414" }
                            Rectangle { y: 5.5 * win.s; width: 10 * win.s; height: 6.5 * win.s; radius: 3 * win.s; color: parent.parent.current ? "#ffffff" : "#141414" }
                        }
                        Text {
                            x: 26 * win.s; anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - x - 6 * win.s; elide: Text.ElideRight
                            text: (realName && realName.length ? realName : name)
                            font.family: parent.current ? bold.name : sans.name; font.bold: parent.current
                            font.pixelSize: 12 * win.s; color: parent.current ? "#ffffff" : "#141414"
                        }
                        MouseArea { anchors.fill: parent
                            onClicked: { root.userIndex = index; userField.text = name; pwField.forceActiveFocus() } }
                        Component.onCompleted: if (index === root.userIndex) userField.text = name
                    }
                }
            }

            // right column: clock, fields, session, log-on key
            Column {
                x: list.x + list.width + 18 * win.s; y: title.height + 12 * win.s
                width: frame.width - x - 14 * win.s
                spacing: 7 * win.s

                Text { text: Qt.formatTime(root.now, "h:mm AP"); font.family: sans.name; font.pixelSize: 44 * win.s; color: "#141414" }
                Text { text: Qt.formatDate(root.now, "dddd, MMMM d"); font.family: sans.name; font.pixelSize: 12 * win.s; color: "#4e4e50" }
                Item { width: 1; height: 4 * win.s }

                Text { text: "Screen name"; font.family: bold.name; font.pixelSize: 10 * win.s; color: "#4e4e50" }
                Field { id: userBox; TextInput {
                    id: userField
                    anchors.fill: parent; anchors.leftMargin: 7 * win.s; anchors.rightMargin: 7 * win.s
                    verticalAlignment: TextInput.AlignVCenter; clip: true
                    font.family: sans.name; font.pixelSize: 12 * win.s; color: "#141414"
                    selectionColor: "#141414"; selectedTextColor: "#ffffff"
                    KeyNavigation.tab: pwField
                    onAccepted: pwField.forceActiveFocus()
                } }
                Text { text: "Password"; font.family: bold.name; font.pixelSize: 10 * win.s; color: "#4e4e50" }
                Field { id: pwBox; TextInput {
                    id: pwField
                    anchors.fill: parent; anchors.leftMargin: 7 * win.s; anchors.rightMargin: 7 * win.s
                    verticalAlignment: TextInput.AlignVCenter; clip: true
                    echoMode: TextInput.Password; passwordCharacter: "•"
                    font.family: sans.name; font.pixelSize: 12 * win.s; color: "#141414"
                    selectionColor: "#141414"; selectedTextColor: "#ffffff"
                    focus: true
                    KeyNavigation.tab: loginBtn
                    onAccepted: root.doLogin()
                    onTextChanged: if (text.length) root.failed = false
                } }

                Row {
                    spacing: 4 * win.s
                    Pill { label: "◂"; w: 22; onClicked: root.sessionIndex = (root.sessionIndex - 1 + sessionModel.rowCount()) % Math.max(1, sessionModel.rowCount()) }
                    Rectangle {
                        width: 196 * win.s; height: 22 * win.s; radius: 3 * win.s
                        color: "#ffffff"; border.color: "#919598"
                        Text {
                            anchors.fill: parent; anchors.leftMargin: 8 * win.s; anchors.rightMargin: 8 * win.s
                            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
                            text: sessionName.text; font.family: sans.name; font.pixelSize: 11 * win.s; color: "#141414"
                        }
                        Repeater {
                            model: sessionModel
                            Item { required property int index; required property string name
                                Component.onCompleted: if (index === root.sessionIndex) sessionName.text = name
                                Connections { target: root; function onSessionIndexChanged() { if (index === root.sessionIndex) sessionName.text = name } } }
                        }
                        Text { id: sessionName; visible: false; text: "" }
                    }
                    Pill { label: "▸"; w: 22; onClicked: root.sessionIndex = (root.sessionIndex + 1) % Math.max(1, sessionModel.rowCount()) }
                }
                Row {
                    spacing: 10 * win.s
                    Pill { id: loginBtn; label: "Sign On"; w: 100; dark: true; onClicked: root.doLogin()
                        Keys.onReturnPressed: root.doLogin(); Keys.onEnterPressed: root.doLogin() }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter; visible: keyboard.capsLock
                        text: "Caps Lock is on"; font.family: bold.name; font.pixelSize: 10 * win.s; color: "#b8322e"
                    }
                }
            }

            // status line + power pills
            Rectangle {
                x: 1; y: parent.height - 34 * win.s; width: parent.width - 2; height: 1; color: "#919598"
            }
            Item {
                x: 10 * win.s; y: parent.height - 30 * win.s; width: parent.width - 20 * win.s; height: 24 * win.s
                Rectangle {
                    id: dotLed; width: 8 * win.s; height: 8 * win.s; radius: 4 * win.s
                    anchors.verticalCenter: parent.verticalCenter
                    color: root.failed ? "#b8322e" : (root.message.length ? "#33337f" : "#141414")
                }
                Text {
                    x: dotLed.width + 7 * win.s; anchors.verticalCenter: parent.verticalCenter
                    text: root.message.length ? root.message : "Pick a user and type the password."
                    font.family: sans.name; font.pixelSize: 11 * win.s; color: root.failed ? "#b8322e" : "#4e4e50"
                }
                Row {
                    anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: 4 * win.s
                    Pill { label: "Sleep"; w: 62; visible: sddm.canSuspend; onClicked: sddm.suspend() }
                    Pill { label: "Restart"; w: 68; visible: sddm.canReboot; onClicked: sddm.reboot() }
                    Pill { label: "Shut Down"; w: 82; visible: sddm.canPowerOff; onClicked: sddm.powerOff() }
                }
            }
        }
    }

    component SkinDot: Rectangle {
        width: 13 * win.s; height: width; radius: width / 2
        border.color: "#5c5e60"; border.width: 1
        gradient: Gradient { GradientStop { position: 0; color: "#ffffff" } GradientStop { position: 1; color: "#cfcfcd" } }
    }
    component Field: Rectangle {
        width: 300 * win.s; height: 24 * win.s; radius: 3 * win.s
        color: "#ffffff"; border.width: 1
        border.color: children[0] && children[0].activeFocus ? "#33337f" : "#919598"
    }
    component Pill: Rectangle {
        id: pill
        property string label
        property real w: 80
        property bool dark: false
        signal clicked()
        width: w * win.s; height: 22 * win.s; radius: 4 * win.s
        activeFocusOnTab: true
        border.width: 1
        border.color: dark ? "#000000" : (ma.containsMouse || activeFocus ? "#5c5e60" : "#919598")
        gradient: Gradient {
            GradientStop { position: 0; color: pill.dark ? (ma.pressed ? "#141414" : "#3a3a3c") : (ma.pressed ? "#d4d4d2" : "#ffffff") }
            GradientStop { position: 1; color: pill.dark ? "#141414" : (ma.pressed ? "#e6e6e4" : "#e2e2e0") }
        }
        Keys.onSpacePressed: pill.clicked()
        Text {
            anchors.centerIn: parent
            text: pill.label
            font.family: bold.name; font.pixelSize: 11 * win.s
            color: pill.dark ? "#ffffff" : "#141414"
        }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; onClicked: pill.clicked() }
    }

    Component.onCompleted: pwField.forceActiveFocus()
}
