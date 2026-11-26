import QtQuick
import Quickshell
import Quickshell.Wayland
import "../"
import "../widgets/faces/music" as MusicWidgets

// A compact desktop companion to the full Win+M music panel. Reuse the
// established MusicFace so player selection, artwork and controls stay shared.
PanelWindow {
    id: root

    function s(value) { return Math.round(Scaler.s(value)); }

    readonly property var generalSettings: {
        const settings = Config.rawSettings;
        return settings && settings.general ? settings.general : {};
    }
    readonly property bool enabledByUser: generalSettings.desktopMusicCardEnabled !== false
    readonly property bool showCard: enabledByUser && MprisController.hasActivePlayer && MprisController.isPlaying
    readonly property var targetScreen: {
        const screens = Quickshell.screens;
        if (!screens || screens.length === 0) return null;
        const configured = generalSettings.desktopMusicCardMonitor || "";
        if (configured !== "") {
            const selected = screens.find(screen => screen.name === configured);
            if (selected) return selected;
        }
        // Prefer the built-in display and never duplicate playback controls
        // across every connected screen.
        return screens.find(screen => /^eDP-/.test(screen.name)) || screens[0];
    }

    screen: targetScreen
    visible: showCard && targetScreen !== null
    color: "transparent"
    focusable: false
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "serpantinum-desktop-music"
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors.right: true
    anchors.bottom: true
    margins.right: s(20)
    margins.bottom: s(112)
    implicitWidth: s(360)
    implicitHeight: s(142)

    // Unload the face on pause/stop: no idle visualizer consumer, stale cover,
    // empty card, or invisible click target is left on the desktop.
    Loader {
        anchors.fill: parent
        active: root.showCard && root.targetScreen !== null
        sourceComponent: MusicWidgets.MusicFace {}
    }
}
