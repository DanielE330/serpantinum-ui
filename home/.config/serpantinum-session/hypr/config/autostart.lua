hl.on("hyprland.start", function ()
    hl.exec_cmd("uwsm finalize HYPRLAND_INSTANCE_SIGNATURE XDG_CONFIG_HOME KITTY_CONFIG_DIRECTORY QT_QPA_PLATFORM QT_QPA_PLATFORMTHEME HYPRCURSOR_THEME HYPRCURSOR_SIZE XCURSOR_THEME XCURSOR_SIZE")
    hl.exec_cmd("$HOME/.local/bin/serpantinum-session-services")
end)
