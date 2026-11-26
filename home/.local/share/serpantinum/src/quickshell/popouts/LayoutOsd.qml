import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import "../"

PanelWindow {
    id: root
    property string layoutName: ""
    property bool initialized: false
    readonly property string code: layoutName.toLowerCase().indexOf("russian") >= 0 ? "RU"
        : (layoutName.toLowerCase().indexOf("english") >= 0 ? "EN" : layoutName.slice(0, 2).toUpperCase())
    readonly property string title: code === "RU" ? "Русский" : (code === "EN" ? "English" : layoutName)
    visible: hideTimer.running
    screen: Quickshell.screens.find(s => s.name === (Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "")) || Quickshell.screens[0]
    implicitWidth: 236
    implicitHeight: 76
    anchors.bottom: true
    margins.bottom: 100
    color: "transparent"
    focusable: false
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "serpantinum-layout-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    mask: Region {}
    Timer { id: hideTimer; interval: 1200 }
    Process {
        running: true
        command: ["python3", Caching.qsDir + "/watchers/layout_osd.py"]
        stdout: SplitParser {
            onRead: data => {
                const next = data.trim();
                if (!next || next === root.layoutName) return;
                root.layoutName = next;
                if (root.initialized) hideTimer.restart();
                root.initialized = true;
            }
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: ThemeBackend.borderRadius + 8
        color: ThemeBackend.base
        border.width: 1
        border.color: ThemeBackend.surface2
        RowLayout {
            anchors.centerIn: parent
            spacing: 18
            Text {
                text: root.code
                color: ThemeBackend.primary
                font.family: ThemeBackend.fontFamily
                font.pixelSize: 28
                font.bold: true
            }
            Text {
                text: root.title
                color: ThemeBackend.text
                font.family: ThemeBackend.fontFamily
                font.pixelSize: 17
            }
        }
    }
}
