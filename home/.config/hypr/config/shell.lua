-- Desktop shell selection
-- The active shell is stored in ~/.local/state/hypr-shell/current and switched with
-- ~/.config/hypr/scripts/hypr-shell (SUPER + F2 opens the menu).
-- Each shell module in config/shells/ adds its own binds and layer rules.

local SHELLS = { noctalia = true, serpantinum = true, ii = true }

local function current_shell()
    local f = io.open(os.getenv("HOME") .. "/.local/state/hypr-shell/current", "r")
    if not f then return "noctalia" end
    local name = (f:read("l") or ""):gsub("%s+", "")
    f:close()
    return SHELLS[name] and name or "noctalia"
end

ACTIVE_SHELL = current_shell()
require("config.shells." .. ACTIVE_SHELL)

hl.on("hyprland.start", function ()
    hl.exec_cmd("$HOME/.config/hypr/scripts/hypr-shell start")
end)
