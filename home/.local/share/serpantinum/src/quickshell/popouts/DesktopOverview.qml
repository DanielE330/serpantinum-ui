import QtQuick
import QtQml.Models
import QtQuick.Layouts
import QtQuick.Controls as Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import "../"

PanelWindow {
    id: root
    property bool opened: false
    property var desktops: []
    property string errorText: ""
    property string lastData: ""
    readonly property var toplevels: ToplevelManager.toplevels.values
    function s(v) { return Scaler.s(v); }
    function refresh() { if (!fetch.running && opened) fetch.running = true; }
    function toggle() {
        if (opened) { opened = false; return; }
        screen = Quickshell.cursorScreen || Quickshell.screens[0];
        opened = true; refresh();
        Qt.callLater(() => keyArea.forceActiveFocus());
    }
    function selectWorkspace(id) {
        Hyprland.dispatch("workspace " + id);
        opened = false;
    }
    function selectWindow(address) {
        if (!/^0x[0-9a-f]+$/i.test(address)) return;
        Hyprland.dispatch("focuswindow address:" + address);
        opened = false;
    }
    function toplevelFor(address) {
        return toplevels.find(t => {
            const addr = String(t.HyprlandToplevel.address);
            return (addr.startsWith("0x") ? addr : "0x" + addr) === address;
        }) || null;
    }
    visible: opened
    color: "transparent"
    focusable: opened
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "serpantinum-desktop-overview"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: opened ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    anchors { top: true; bottom: true; left: true; right: true }
    onOpenedChanged: if (!opened) { desktops = []; errorText = ""; lastData = ""; }
    IpcHandler { target: "desktopOverview"; function toggle(): void { root.toggle(); } }
    Process {
        id: fetch
        command: [Quickshell.env("HOME") + "/.local/bin/desktop-overview-data"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!root.opened || text === root.lastData) return;
                root.lastData = text;
                try {
                    const data = JSON.parse(text);
                    root.desktops = data.workspaces || [];
                    root.errorText = data.error || "";
                } catch (_) { root.errorText = "Не удалось обновить рабочие столы"; }
            }
        }
    }
    Timer { interval: 900; running: root.opened; repeat: true; onTriggered: root.refresh() }
    Rectangle {
        anchors.fill: parent; color: Qt.alpha(ThemeBackend.crust, 0.94)
        MouseArea { anchors.fill: parent; onClicked: root.opened = false }
    }
    Item {
        id: keyArea
        anchors.fill: parent; focus: root.opened
        Keys.onEscapePressed: root.opened = false
        Keys.onPressed: event => {
            if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
                root.selectWorkspace(event.key - Qt.Key_0); event.accepted = true;
            }
        }
        ColumnLayout {
            anchors.fill: parent; anchors.margins: root.s(40)
            spacing: root.s(18)
            RowLayout {
                Layout.fillWidth: true
                Text { text: "Рабочие столы"; color: ThemeBackend.text; font.family: ThemeBackend.fontFamily; font.pixelSize: root.s(26); Layout.fillWidth: true }
                Controls.Button { text: "Закрыть · Esc"; onClicked: root.opened = false }
            }
            Text {
                text: root.errorText || "Клик — перейти  ·  ПКМ по окну — перенести на другой стол  ·  1–9 — выбрать стол"
                color: ThemeBackend.subtext0; font.family: ThemeBackend.fontFamily; font.pixelSize: root.s(13)
                Layout.fillWidth: true; wrapMode: Text.WordWrap
            }
            Controls.ScrollView {
                id: workspaceScroll
                Layout.fillWidth: true; Layout.fillHeight: true
                clip: true
                GridLayout {
                    id: grid
                    width: Math.max(1, workspaceScroll.availableWidth - root.s(12))
                    columns: width > root.s(1000) ? 3 : (width > root.s(620) ? 2 : 1)
                    columnSpacing: root.s(20); rowSpacing: root.s(20)
                    Repeater {
                        model: root.desktops
                        Rectangle {
                            id: desktop
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredWidth: (grid.width - (grid.columns - 1) * grid.columnSpacing) / grid.columns
                            Layout.preferredHeight: preview.height + root.s(60)
                            radius: ThemeBackend.borderRadius + 6
                            color: ThemeBackend.mantle
                            border.width: modelData.active ? 2 : 1
                            border.color: modelData.active ? ThemeBackend.primary : ThemeBackend.surface2
                            Column {
                                anchors { left: parent.left; right: parent.right; top: parent.top; margins: root.s(12) }
                                spacing: root.s(10)
                                RowLayout {
                                    width: parent.width
                                    Text { text: desktop.modelData.name + " · " + desktop.modelData.monitorLabel; color: ThemeBackend.text; font.family: ThemeBackend.fontFamily; font.pixelSize: root.s(15); Layout.fillWidth: true; elide: Text.ElideRight }
                                    Text { text: desktop.modelData.clients.length; color: ThemeBackend.subtext0; font.pixelSize: root.s(13) }
                                }
                                Rectangle {
                                    id: preview
                                    width: parent.width
                                    height: Math.max(root.s(130), Math.min(root.s(240), width * desktop.modelData.screenHeight / desktop.modelData.screenWidth))
                                    color: ThemeBackend.crust; radius: ThemeBackend.borderRadius
                                    clip: true
                                    MouseArea { anchors.fill: parent; onClicked: root.selectWorkspace(desktop.modelData.selector) }
                                    Text { anchors.centerIn: parent; visible: desktop.modelData.clients.length === 0; text: "Пустой стол"; color: ThemeBackend.subtext0; font.pixelSize: root.s(14) }
                                    Repeater {
                                        model: desktop.modelData.clients
                                        Rectangle {
                                            id: windowCard
                                            required property var modelData
                                            property var sourceWindow: root.toplevelFor(modelData.address)
                                            x: Math.max(0, Math.min(preview.width - root.s(24), modelData.x / desktop.modelData.screenWidth * preview.width))
                                            y: Math.max(0, Math.min(preview.height - root.s(24), modelData.y / desktop.modelData.screenHeight * preview.height))
                                            width: Math.min(preview.width - x, Math.max(root.s(32), modelData.width / desktop.modelData.screenWidth * preview.width))
                                            height: Math.min(preview.height - y, Math.max(root.s(26), modelData.height / desktop.modelData.screenHeight * preview.height))
                                            color: ThemeBackend.surface1
                                            border.color: ThemeBackend.primary; border.width: 1
                                            clip: true
                                            ScreencopyView {
                                                anchors.fill: parent
                                                captureSource: root.opened ? windowCard.sourceWindow : null
                                                live: root.opened
                                            }
                                            Rectangle {
                                                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                                                height: root.s(23); color: Qt.alpha(ThemeBackend.crust, 0.85)
                                                Text {
                                                    anchors.fill: parent; anchors.margins: root.s(3)
                                                    text: windowCard.modelData.title || windowCard.modelData.class
                                                    color: ThemeBackend.text; font.pixelSize: root.s(10); elide: Text.ElideRight
                                                }
                                            }
                                            MouseArea {
                                                anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton
                                                onClicked: event => {
                                                    if (event.button === Qt.RightButton) {
                                                        moveMenu.address = windowCard.modelData.address; moveMenu.popup();
                                                    } else root.selectWindow(windowCard.modelData.address);
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    Controls.Menu {
        id: moveMenu
        property string address: ""
        Instantiator {
            model: root.desktops
            onObjectAdded: (index, object) => moveMenu.insertItem(index, object)
            onObjectRemoved: (index, object) => moveMenu.removeItem(object)
            delegate: Controls.MenuItem {
                required property var modelData
                text: "На стол «" + modelData.name + "»"
                onTriggered: {
                    if (/^0x[0-9a-f]+$/i.test(moveMenu.address))
                        Hyprland.dispatch("movetoworkspacesilent " + modelData.selector + ",address:" + moveMenu.address);
                }
            }
        }
    }
}
