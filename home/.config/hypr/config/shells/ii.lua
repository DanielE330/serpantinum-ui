-- illogical-impulse (https://github.com/end-4/dots-hyprland), Quickshell config "ii"
-- Mapped onto the same keys as the user's Serpantinum-era widget binds;
-- layer rules adapted from dots/.config/hypr/hyprland/rules.lua
local mainMod = "SUPER"
local qsIpcCall = "qs -c ii ipc call"
local qsScripts = "$HOME/.config/quickshell/ii/scripts"

local function sh(cmd) return hl.dsp.exec_cmd(cmd) end
local function global(name) return hl.dsp.global("quickshell:" .. name) end

-- Holding SUPER shows workspace numbers
hl.bind("SUPER_L", global("workspaceNumber"), { ignore_mods = true, transparent = true })
hl.bind("SUPER_L", global("workspaceNumber"), { ignore_mods = true, transparent = true, release = true })

-- Launcher / panels
hl.bind(mainMod .. " + D",         global("searchToggle"))
hl.bind(mainMod .. " + period",    global("overviewEmojiToggle"))
hl.bind(mainMod .. " + R",         sh("pkill -f '^qs -c ii'; sleep 0.5; setsid -f qs -c ii"))
hl.bind(mainMod .. " + V",         global("overviewClipboardToggle"))
hl.bind(mainMod .. " + M",         global("mediaControlsToggle"))
hl.bind(mainMod .. " + Z",         global("sidebarRightToggle"))
hl.bind(mainMod .. " + B",         global("sidebarRightToggle"))
hl.bind(mainMod .. " + N",         global("sidebarRightToggle"))
hl.bind(mainMod .. " + S",         global("sidebarRightToggle"))
hl.bind(mainMod .. " + SHIFT + D", global("sidebarRightToggle"))
hl.bind(mainMod .. " + A",         global("sidebarLeftToggle"))   -- AI chat, translator
hl.bind(mainMod .. " + O",         global("overviewWorkspacesToggle"))
hl.bind(mainMod .. " + W",         global("wallpaperSelectorToggle"))
hl.bind(mainMod .. " + SHIFT + S", sh("qs -p $HOME/.config/quickshell/ii/settings.qml"))
hl.bind(mainMod .. " + Slash",     global("cheatsheetToggle"))
hl.bind("CTRL + ALT + Delete",     global("sessionToggle"))

-- Lock / night light
hl.bind(mainMod .. " + L",         global("lock"), { locked = true })
hl.bind("XF86PowerOff",            global("lock"), { locked = true })
hl.bind(mainMod .. " + SHIFT + N", sh("pkill -x hyprsunset || setsid -f hyprsunset -t 4000"))

-- Volume / brightness
local volUp   = "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"
local volDown = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
local mute    = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
local brUp    = qsIpcCall .. " brightness increment || brightnessctl s 5%+"
local brDown  = qsIpcCall .. " brightness decrement || brightnessctl s 5%-"
hl.bind(mainMod .. " + F3", sh(brDown))
hl.bind(mainMod .. " + F4", sh(brUp))
hl.bind(mainMod .. " + F5", sh("wpctl set-volume @DEFAULT_AUDIO_SOURCE@ 5%-"), { repeating = true })
hl.bind(mainMod .. " + F6", sh("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SOURCE@ 5%+"), { repeating = true })
hl.bind(mainMod .. " + F7", sh(mute))
hl.bind(mainMod .. " + F8", sh(volDown))
hl.bind(mainMod .. " + F9", sh(volUp))
hl.bind("XF86MonBrightnessDown", sh(brDown),  { repeating = true, locked = true })
hl.bind("XF86MonBrightnessUp",   sh(brUp),    { repeating = true, locked = true })
hl.bind("XF86AudioMute",         sh(mute),    { locked = true })
hl.bind("XF86AudioMicMute",      sh("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86AudioLowerVolume",  sh(volDown), { repeating = true, locked = true })
hl.bind("XF86AudioRaiseVolume",  sh(volUp),   { repeating = true, locked = true })

-- Screenshots, OCR, recording
local shotDir = "$(xdg-user-dir PICTURES)/Screenshots"
hl.bind("Print",                   global("regionScreenshot"))
hl.bind("SHIFT + Print",           global("regionScreenshot"))
hl.bind("CTRL + Print",            global("regionRecord"), { locked = true })
hl.bind(mainMod .. " + Print",     sh("mkdir -p " .. shotDir .. " && grim " .. shotDir .. "/Screenshot_$(date +%F_%H.%M.%S).png && grim - | wl-copy"), { locked = true })
hl.bind(mainMod .. " + SHIFT + X", global("regionOcr"))
hl.bind(mainMod .. " + SHIFT + T", global("screenTranslate"))
hl.bind(mainMod .. " + SHIFT + ALT + R", sh(qsScripts .. "/videos/record.sh --fullscreen --sound"), { locked = true })

-- Layer rules
hl.layer_rule({ match = { namespace = "quickshell:.*" }, blur_popups = true, blur = true, ignore_alpha = 0.79 })
hl.layer_rule({ match = { namespace = "quickshell:background" }, blur = false })
hl.layer_rule({ match = { namespace = "quickshell:bar" }, animation = "slide" })
hl.layer_rule({ match = { namespace = "quickshell:verticalBar" }, animation = "slide" })
hl.layer_rule({ match = { namespace = "quickshell:cheatsheet" }, animation = "slide bottom" })
hl.layer_rule({ match = { namespace = "quickshell:dock" }, animation = "slide bottom" })
hl.layer_rule({ match = { namespace = "quickshell:osk" }, animation = "slide bottom", order = -1 })
hl.layer_rule({ match = { namespace = "quickshell:screenCorners" }, animation = "popin 120%" })
hl.layer_rule({ match = { namespace = "quickshell:notificationPopup" }, animation = "fade" })
hl.layer_rule({ match = { namespace = "quickshell:reloadPopup" }, animation = "slide" })
hl.layer_rule({ match = { namespace = "quickshell:sidebarRight" }, animation = "slide right" })
hl.layer_rule({ match = { namespace = "quickshell:sidebarLeft" }, animation = "slide left" })
hl.layer_rule({ match = { namespace = "quickshell:wallpaperSelector" }, animation = "slide top" })
hl.layer_rule({ match = { namespace = "quickshell:(actionCenter|lockWindowPusher|overview|polkit|regionSelector|screenshot|wNotificationCenter|wOnScreenDisplay|wStartMenu)" }, no_anim = true })
hl.layer_rule({ match = { namespace = "quickshell:overlay" }, no_anim = true, ignore_alpha = 1 })
hl.layer_rule({ match = { namespace = "quickshell:(popup|mediaControls)" }, xray = false, ignore_alpha = 1 })
hl.layer_rule({ match = { namespace = "quickshell:session" }, blur = true, no_anim = true, ignore_alpha = 0 })
hl.layer_rule({ match = { namespace = "quickshell:wTaskView" }, ignore_alpha = 0, no_anim = true })
