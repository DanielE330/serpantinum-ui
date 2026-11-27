-- Serpantinum (https://github.com/ilyamiro/serpantinum)
-- Widget keys from the user's Serpantinum-era config (~/Флешка/hypr/config/keybinds.lua)
local mainMod = "SUPER"
local serp = os.getenv("HOME") .. "/.local/bin/serpantinum "
local qsManager = "bash ~/.local/share/serpantinum/src/scripts/qs_manager.sh "

local function sh(cmd) return hl.dsp.exec_cmd(cmd) end
local function widget(name) return sh(serp .. "msg toggle " .. name) end

-- Launcher / widgets
hl.bind(mainMod .. " + D",          widget("launcher"))
hl.bind(mainMod .. " + R",          sh(serp .. "reload"))
hl.bind(mainMod .. " + V",          widget("clipboard"))
hl.bind(mainMod .. " + M",          widget("music"))
hl.bind(mainMod .. " + Z",          widget("volume"))
hl.bind(mainMod .. " + B",          sh(qsManager .. "toggle system"))  -- same as clicking the bar's battery pill
hl.bind(mainMod .. " + Cyrillic_i", sh(qsManager .. "toggle system"))  -- same, with the RU layout active
hl.bind(mainMod .. " + W",          widget("wallpaper"))
hl.bind(mainMod .. " + S",          widget("calendar"))
hl.bind(mainMod .. " + N",          widget("network"))
hl.bind(mainMod .. " + SHIFT + S",  widget("system"))
hl.bind(mainMod .. " + SHIFT + D",  widget("notifications"))

-- Lock / blue light
hl.bind(mainMod .. " + L",  sh(serp .. "lock"), { repeating = true, locked = true })
hl.bind("XF86PowerOff",     sh(serp .. "lock"), { locked = true })
hl.bind(mainMod .. " + SHIFT + N", sh("bash -c 'f=$XDG_RUNTIME_DIR/serp-bluelight; if [ -e \"$f\" ]; then " .. serp .. "blue_light_filter reset; rm -f \"$f\"; else " .. serp .. "blue_light_filter set 4000; touch \"$f\"; fi'"))

-- Volume / brightness
hl.bind(mainMod .. " + F3", sh(serp .. "brightness lower"))
hl.bind(mainMod .. " + F4", sh(serp .. "brightness raise"))
hl.bind(mainMod .. " + F5", sh(serp .. "volume mic-lower"), { repeating = true })
hl.bind(mainMod .. " + F6", sh(serp .. "volume mic-raise"), { repeating = true })
hl.bind(mainMod .. " + F7", sh(serp .. "volume mute-toggle"))
hl.bind(mainMod .. " + F8", sh(serp .. "volume lower"))
hl.bind(mainMod .. " + F9", sh(serp .. "volume raise"))
hl.bind("XF86MonBrightnessDown", sh(serp .. "brightness lower"),   { repeating = true, locked = true })
hl.bind("XF86MonBrightnessUp",   sh(serp .. "brightness raise"),   { repeating = true, locked = true })
hl.bind("XF86AudioMute",         sh(serp .. "volume mute-toggle"), { locked = true })
-- The installer saves the keycode only if it receives a key press.
local fnConfig = io.open(os.getenv("HOME") .. "/.config/serpantinum-session/hypr/config/serpantinum-fn-key", "r")
if fnConfig then
    local fnCode = (fnConfig:read("l") or ""):match("^(%d+)$")
    fnConfig:close()
    if fnCode then
        local fnKey = "code:" .. fnCode
        hl.bind(fnKey, sh("$HOME/.local/bin/switch-desktop-layout fn"))
        hl.bind(mainMod .. " + " .. fnKey, sh(serp .. "volume mic-toggle"), { locked = true })
    end
end
hl.bind("XF86AudioLowerVolume",  sh(serp .. "volume lower"),       { repeating = true, locked = true })
hl.bind("XF86AudioRaiseVolume",  sh(serp .. "volume raise"),       { repeating = true, locked = true })

-- Screenshots
hl.bind("Print",                       sh(serp .. "screenshot"),                  { locked = true })  -- region select + editor UI
hl.bind("SHIFT + Print",               sh(serp .. "screenshot --edit"),           { locked = true })  -- region + annotate
hl.bind("CTRL + Print",                sh(serp .. "screenshot --record --full --backend wf-recorder"),         { locked = true })  -- screen recording start/stop
hl.bind(mainMod .. " + Print",         sh(serp .. "screenshot --full"),           { locked = true })
hl.bind(mainMod .. " + SHIFT + Print", sh(serp .. "screenshot --full --edit"),    { locked = true })
hl.bind(mainMod .. " + CTRL + Print",  sh(serp .. "screenshot --scan-qr --full"),        { locked = true })  -- scan a QR code on screen

-- Appearance profiles and snapshots
hl.bind(mainMod .. " + SHIFT + P", sh("$HOME/.local/bin/desktop-profile menu"))

-- Workspace overview
hl.bind(mainMod .. " + O", sh("qs -p $HOME/.local/share/serpantinum/src/quickshell/Shell.qml ipc call desktopOverview toggle"))
