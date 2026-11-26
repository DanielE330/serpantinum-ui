-- Monitor wiki https://wiki.hypr.land/Configuring/Basics/Monitors/
-- Matched by panel description, not port name: on this hybrid Intel+NVIDIA
-- laptop the internal panel enumerates as eDP-1 on some boots and eDP-2 on
-- others (driver load order), so a hardcoded port name silently stops matching
-- and Hyprland falls back to 60Hz + auto scale.
hl.monitor({
    output   = "desc:China Star Optoelectronics Technology Co. Ltd MNG007DA5-1",
    mode     = "2560x1600@165",
    position = "auto",
    scale    = 1.25,
})

-- Any other monitor (external displays)
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})
