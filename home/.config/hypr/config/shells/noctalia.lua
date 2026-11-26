-- Noctalia (https://github.com/noctalia-dev/noctalia)
-- Mapped onto the same keys as the user's Serpantinum-era widget binds
local mainMod = "SUPER"
local noctCall = "noctalia msg "

local function sh(cmd) return hl.dsp.exec_cmd(cmd) end
local function panel(id) return sh(noctCall .. "panel-toggle " .. id) end

-- Launcher / panels
hl.bind(mainMod .. " + D",         panel("launcher"))
hl.bind(mainMod .. " + period",    panel("launcher /emo"))
hl.bind(mainMod .. " + R",         sh("pkill -x noctalia; sleep 0.5; setsid -f noctalia"))
hl.bind(mainMod .. " + V",         panel("clipboard"))
hl.bind(mainMod .. " + M",         sh(noctCall .. "media toggle"))
hl.bind(mainMod .. " + Z",         panel("control-center audio"))
hl.bind(mainMod .. " + B",         panel("control-center"))
hl.bind(mainMod .. " + N",         panel("control-center"))
hl.bind(mainMod .. " + W",         panel("wallpaper"))
hl.bind(mainMod .. " + SHIFT + S", sh(noctCall .. "settings-toggle"))
hl.bind(mainMod .. " + SHIFT + D", panel("control-center notifications"))
hl.bind(mainMod .. " + O",         sh(noctCall .. "window-switcher"))

-- Lock / night light
hl.bind(mainMod .. " + L",         sh(noctCall .. "session lock"), { locked = true })
hl.bind("XF86PowerOff",            sh(noctCall .. "session lock"), { locked = true })
hl.bind(mainMod .. " + SHIFT + N", sh(noctCall .. "nightlight-force-toggle"))

-- Volume / brightness
hl.bind(mainMod .. " + F3", sh(noctCall .. "brightness-down"))
hl.bind(mainMod .. " + F4", sh(noctCall .. "brightness-up"))
hl.bind(mainMod .. " + F5", sh(noctCall .. "mic-volume-down"), { repeating = true })
hl.bind(mainMod .. " + F6", sh(noctCall .. "mic-volume-up"),   { repeating = true })
hl.bind(mainMod .. " + F7", sh(noctCall .. "volume-mute"))
hl.bind(mainMod .. " + F8", sh(noctCall .. "volume-down"))
hl.bind(mainMod .. " + F9", sh(noctCall .. "volume-up"))
hl.bind("XF86MonBrightnessDown", sh(noctCall .. "brightness-down"), { repeating = true, locked = true })
hl.bind("XF86MonBrightnessUp",   sh(noctCall .. "brightness-up"),   { repeating = true, locked = true })
hl.bind("XF86AudioMute",         sh(noctCall .. "volume-mute"),     { locked = true })
hl.bind("XF86AudioMicMute",      sh(noctCall .. "mic-mute"),        { locked = true })
hl.bind("XF86AudioLowerVolume",  sh(noctCall .. "volume-down"),     { repeating = true, locked = true })
hl.bind("XF86AudioRaiseVolume",  sh(noctCall .. "volume-up"),       { repeating = true, locked = true })

-- Screenshots
hl.bind("Print",               sh(noctCall .. "screenshot-region"),     { locked = true })
hl.bind("SHIFT + Print",       sh(noctCall .. "screenshot-annotate"),   { locked = true })
hl.bind(mainMod .. " + Print", sh(noctCall .. "screenshot-fullscreen"), { locked = true })

hl.layer_rule({
  name = "noctalia",
  match = {
    namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$",
  },
  no_anim = true,
  ignore_alpha = 0.5,
  blur = true,
  blur_popups = true,
})
