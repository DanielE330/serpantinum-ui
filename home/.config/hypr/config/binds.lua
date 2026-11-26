-- Keybinds: the user's long-standing layout from the Serpantinum-era config
-- (~/Флешка/hypr/config/keybinds.lua), shared by every desktop shell.
-- Shell-specific binds (launcher, widgets, lock, volume/brightness OSD, screenshots)
-- use the same keys in each shell and live in config/shells/*.lua.
-- Win+Space shares the same layout synchronization as Fn.

local mainMod = "SUPER"
local launchPrefix = "uwsm app -- " -- if you are not using UWSM, make this empty (e.g. "")

local function sh(cmd)
    return hl.dsp.exec_cmd(cmd)
end

hl.bind(mainMod .. " + Space", sh("$HOME/.local/bin/switch-desktop-layout space"), { locked = true })

-- Bind digits by physical keycode so they work in any keyboard layout
-- Digit d -> evdev keycode: 1..9 => 10..18, 0 => 19
local function digitCode(d)
    return "code:" .. (d == 0 and 19 or (9 + d))
end

--------------------------------------------------------------------------------
-- Mouse
--------------------------------------------------------------------------------
hl.bind(mainMod .. " + mouse:272",  hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273",  hl.dsp.window.resize(), { mouse = true })
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

--------------------------------------------------------------------------------
-- Apps
--------------------------------------------------------------------------------
hl.bind(mainMod .. " + RETURN",     sh(launchPrefix .. TERMINAL))
hl.bind(mainMod .. " + E",          sh(launchPrefix .. FILE_MANAGER))
hl.bind("XF86Calculator",           sh(launchPrefix .. CALCULATOR))
hl.bind("CONTROL + SHIFT + Escape", sh(launchPrefix .. TERMINAL .. " -e btop"))
hl.bind("CONTROL + ALT + code:45", sh(launchPrefix .. "@SERPANTINUM_HOME@/kontur/kontur-desktop/kontur-desktop.sh")) -- Ctrl+Alt+K, any keyboard layout

-- Desktop shell switcher (Noctalia / Serpantinum / illogical-impulse)
hl.bind(mainMod .. " + F2", sh("$HOME/.config/hypr/scripts/hypr-shell menu"))

--------------------------------------------------------------------------------
-- Window management
--------------------------------------------------------------------------------
hl.bind(mainMod .. " + Q",           hl.dsp.window.close())
hl.bind("ALT + F4",                  hl.dsp.window.close())
hl.bind(mainMod .. " + F",           hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + P",           hl.dsp.window.pseudo())
hl.bind(mainMod .. " + ALT + Space", hl.dsp.window.float({ action = "toggle" }))

hl.bind(mainMod .. " + H",         hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + J",         hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + K",         hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + semicolon", hl.dsp.focus({ direction = "right" }))

hl.bind(mainMod .. " + Left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + Right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + Up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + Down",  hl.dsp.focus({ direction = "down" }))

hl.bind(mainMod .. " + SHIFT + H",         hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + SHIFT + J",         hl.dsp.window.move({ direction = "d" }))
hl.bind(mainMod .. " + SHIFT + K",         hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + SHIFT + semicolon", hl.dsp.window.move({ direction = "r" }))

hl.bind(mainMod .. " + CTRL + SHIFT + Left",  hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + CTRL + SHIFT + Right", hl.dsp.window.move({ direction = "r" }))
hl.bind(mainMod .. " + CTRL + SHIFT + Up",    hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + CTRL + SHIFT + Down",  hl.dsp.window.move({ direction = "d" }))

hl.bind(mainMod .. " + CTRL + Left",  hl.dsp.window.resize({ x = -30, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + Right", hl.dsp.window.resize({ x = 30,  y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + Up",    hl.dsp.window.resize({ x = 0, y = -30, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + Down",  hl.dsp.window.resize({ x = 0, y = 30,  relative = true }), { repeating = true })

hl.bind(mainMod .. " + SHIFT + Left",  hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + Right", hl.dsp.window.resize({ x = 50,  y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + Up",    hl.dsp.window.resize({ x = 0, y = -50, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + Down",  hl.dsp.window.resize({ x = 0, y = 50,  relative = true }), { repeating = true })

hl.bind(mainMod .. " + TAB", sh("hyprctl dispatch focusmonitor +1"))

--------------------------------------------------------------------------------
-- Workspaces
--------------------------------------------------------------------------------
for i = 1, 10 do
    local key = digitCode(i % 10)
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind("ALT + TAB",         hl.dsp.focus({ workspace = "+1" }))
hl.bind("ALT + SHIFT + TAB", hl.dsp.focus({ workspace = "-1" }))

--------------------------------------------------------------------------------
-- Session / power
--------------------------------------------------------------------------------
hl.bind(mainMod .. " + G",      sh("$HOME/.local/bin/desktop-hibernate"))
hl.bind(mainMod .. " + Escape", sh("pidof wlogout || wlogout"))
hl.bind(mainMod .. " + F1",     sh("systemctl suspend"))

--------------------------------------------------------------------------------
-- Utilities
--------------------------------------------------------------------------------
hl.bind(mainMod .. " + SHIFT + V", sh("cliphist wipe && notify-send -t 2000 'Буфер обмена' 'История очищена'"))
hl.bind(mainMod .. " + SHIFT + C", sh("hyprpicker -a"))

-- Zoom
local function zoomfunction(value)
    local zoomvalue = hl.get_config("cursor:zoom_factor")
    if (zoomvalue + value) > 3.0 then
        hl.config({ cursor = { zoom_factor = 3.0 } })
    elseif (zoomvalue + value) < 1.0 then
        hl.config({ cursor = { zoom_factor = 1.0 } })
    else
        hl.config({ cursor = { zoom_factor = zoomvalue + value } })
    end
end
hl.bind(mainMod .. " + Minus",   function() zoomfunction(-0.3) end, { repeating = true })
hl.bind(mainMod .. " + Plus",    function() zoomfunction(0.3) end,  { repeating = true })
hl.bind(mainMod .. " + code:82", function() zoomfunction(-0.3) end, { repeating = true })
hl.bind(mainMod .. " + code:86", function() zoomfunction(0.3) end,  { repeating = true })

--------------------------------------------------------------------------------
-- Media (player)
--------------------------------------------------------------------------------
hl.bind(mainMod .. " + F10", sh("playerctl previous"))
hl.bind(mainMod .. " + F11", sh("playerctl play-pause"))
hl.bind(mainMod .. " + F12", sh("playerctl next"))
hl.bind("XF86AudioNext",  sh("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev",  sh("playerctl previous"),   { locked = true })
hl.bind("XF86AudioPause", sh("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  sh("playerctl play-pause"), { locked = true })
