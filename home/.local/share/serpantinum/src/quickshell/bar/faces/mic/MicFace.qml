import QtQuick
import QtQuick.Controls
import "../../../"
Item {
    id: root
    property var module: null
    property var widget: module
    readonly property bool isVertical: module && module.orientation === "vertical"
    readonly property bool isPreview: module && module.isPreview
    readonly property var sourceNode: Audio.defaultSource || null
    readonly property bool muted: !sourceNode || !sourceNode.audio || sourceNode.audio.muted
    function s(v) { return Scaler.s(v); }
    implicitWidth: s(34)
    implicitHeight: s(30)
    Rectangle {
        anchors.centerIn: parent
        width: root.s(30); height: root.s(28)
        radius: ThemeBackend.borderRadius
        color: area.containsMouse ? ThemeBackend.surface2 : ThemeBackend.surface0
        Text {
            anchors.centerIn: parent
            text: root.muted ? "󰍭" : "󰍬"
            color: root.muted ? ThemeBackend.subtext0 : ThemeBackend.red
            font.family: ThemeBackend.iconFont
            font.pixelSize: root.s(17)
        }
        MouseArea {
            id: area
            anchors.fill: parent; hoverEnabled: true
            acceptedButtons: Qt.LeftButton
            cursorShape: Qt.PointingHandCursor
            enabled: !root.isPreview && !!root.sourceNode
            onClicked: Audio.toggleMute(root.sourceNode)
        }
        ToolTip.visible: area.containsMouse
        ToolTip.text: !root.sourceNode ? "Микрофон недоступен" : (root.muted ? "Микрофон выключен — нажмите, чтобы включить" : "Микрофон включён — нажмите, чтобы выключить")
    }
}
