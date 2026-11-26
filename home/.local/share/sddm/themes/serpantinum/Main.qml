import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "Palette.js" as Palette

Rectangle {
    id: root
    width: 1600; height: 1000
    color: Palette.base
    property bool busy: false
    property string failure: ""
    property date now: new Date()
    function login() {
        if (busy || !users.currentValue || sessions.currentIndex < 0) return;
        failure = ""; busy = true;
        sddm.login(String(users.currentValue), password.text, sessions.currentIndex);
    }
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }
    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false; root.failure = "Не удалось войти. Проверьте пароль и раскладку.";
            password.clear(); password.forceActiveFocus();
        }
        function onInformationMessage(message) { root.failure = message; }
    }
    Image {
        anchors.fill: parent; source: "wallpaper.png"
        fillMode: Image.PreserveAspectCrop
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: "#55101418" }
            GradientStop { position: 1; color: "#e6101418" }
        }
    }
    Column {
        anchors.top: parent.top; anchors.topMargin: Math.max(35, root.height * 0.07)
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 2
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(root.now, "HH:mm"); color: "#ffffff"
            font.family: "sans-serif"; font.pixelSize: Math.min(100, root.height * 0.11); font.weight: Font.Light
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.locale("ru_RU").toString(root.now, "dddd, d MMMM")
            color: "#e7e1df"; font.pixelSize: 18
        }
    }
    Rectangle {
        id: card
        anchors.centerIn: parent; anchors.verticalCenterOffset: 50
        width: Math.min(420, parent.width - 40); height: form.implicitHeight + 64
        radius: 28; color: Palette.card; border.color: Palette.outline
        ColumnLayout {
            id: form
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 32 }
            spacing: 16
            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                width: 54; height: 4; radius: 2; color: Palette.accent
            }
            Label {
                text: "С возвращением"; color: Palette.text
                font.pixelSize: 27; font.weight: Font.DemiBold
                Layout.alignment: Qt.AlignHCenter
            }
            Label {
                text: "Войдите в своё пространство"; color: Palette.muted
                font.pixelSize: 14; Layout.alignment: Qt.AlignHCenter
            }
            ComboBox {
                id: users; Layout.fillWidth: true
                model: userModel
                textRole: "name"; valueRole: "name"
                enabled: !root.busy && count > 0
                font.pixelSize: 16
                implicitHeight: 48
                palette.button: Palette.field; palette.buttonText: Palette.text
                palette.window: Palette.card; palette.text: Palette.text
                palette.highlight: Palette.accent; palette.highlightedText: Palette.onAccent
                background: Rectangle {
                    radius: 12; color: Palette.field
                    border.color: users.activeFocus ? Palette.accent : Palette.outline
                }
                onActivated: {
                    password.clear(); root.failure = "";
                    password.forceActiveFocus();
                }
                Component.onCompleted: {
                    currentIndex = Math.max(0, indexOfValue(userModel.lastUser));
                }
            }
            TextField {
                id: password; Layout.fillWidth: true
                placeholderText: "Пароль"; echoMode: TextInput.Password
                enabled: !root.busy; color: Palette.text; font.pixelSize: 16
                leftPadding: 16; rightPadding: 16; topPadding: 14; bottomPadding: 14
                background: Rectangle { radius: 12; color: Palette.field; border.color: password.activeFocus ? Palette.accent : Palette.outline }
                onAccepted: root.login()
            }
            Label {
                visible: keyboard.capsLock
                text: "Включён Caps Lock"; color: Palette.accent; font.pixelSize: 13
            }
            Label {
                visible: root.failure !== ""; text: root.failure; color: "#ffb4ab"
                wrapMode: Text.WordWrap; Layout.fillWidth: true
            }
            Button {
                id: enter; Layout.fillWidth: true; implicitHeight: 48
                enabled: !root.busy && users.currentIndex >= 0
                contentItem: Text {
                    text: root.busy ? "Входим…" : "Войти →"
                    color: Palette.onAccent; horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter; font.pixelSize: 16; font.bold: true
                }
                background: Rectangle { radius: 12; color: Palette.accent; opacity: enter.down ? 0.75 : 1 }
                onClicked: root.login()
            }
            ComboBox {
                id: sessions; Layout.fillWidth: true
                model: sessionModel; textRole: "name"; currentIndex: sessionModel.lastIndex
                enabled: !root.busy
                palette.button: Palette.field; palette.buttonText: Palette.text
                palette.window: Palette.card; palette.text: Palette.text
                palette.highlight: Palette.accent; palette.highlightedText: Palette.onAccent
            }
            ComboBox {
                id: layouts; Layout.fillWidth: true
                visible: keyboard.enabled && keyboard.layouts.length > 0
                model: keyboard.layouts; textRole: "longName"; currentIndex: keyboard.currentLayout
                onActivated: keyboard.currentLayout = currentIndex
                palette.button: Palette.field; palette.buttonText: Palette.text
                palette.window: Palette.card; palette.text: Palette.text
            }
        }
    }
    Row {
        anchors.bottom: parent.bottom; anchors.bottomMargin: 26
        anchors.horizontalCenter: parent.horizontalCenter; spacing: 20
        Button { text: "Перезагрузка"; enabled: sddm.canReboot && !root.busy; onClicked: sddm.reboot() }
        Button { text: "Выключить"; enabled: sddm.canPowerOff && !root.busy; onClicked: sddm.powerOff() }
    }
    Component.onCompleted: {
        if (users.currentIndex >= 0) password.forceActiveFocus();
        else users.forceActiveFocus();
    }
}
