-- Curves and animations (from the pre-switch Serpantinum-era config)
-- see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/

hl.curve("myBezier",     { type = "bezier", points = { {0.05, 0.9},  {0.1, 1.05} } })  -- gentle overshoot
hl.curve("easeOutExpo",  { type = "bezier", points = { {0.16, 1},    {0.3, 1}   } })
hl.curve("easeOutQuint", { type = "bezier", points = { {0.22, 1},    {0.36, 1}  } })
hl.curve("snappy",       { type = "bezier", points = { {0.15, 0},    {0.1, 1}   } })

hl.animation({ leaf = "windows",             enabled = true, speed = 4.5, bezier = "myBezier",    style = "popin 80%" })
hl.animation({ leaf = "windowsIn",           enabled = true, speed = 4.5, bezier = "myBezier",    style = "popin 80%" })
hl.animation({ leaf = "windowsOut",          enabled = true, speed = 4,   bezier = "easeOutExpo", style = "popin 82%" })
hl.animation({ leaf = "windowsMove",         enabled = true, speed = 5,   bezier = "easeOutQuint" })
hl.animation({ leaf = "border",              enabled = true, speed = 5.4, bezier = "easeOutQuint" })
hl.animation({ leaf = "borderangle",         enabled = false })
hl.animation({ leaf = "fade",                enabled = true, speed = 6,   bezier = "snappy" })
hl.animation({ leaf = "layers",              enabled = true, speed = 5,   bezier = "easeOutExpo", style = "fade" })
hl.animation({ leaf = "layersIn",            enabled = true, speed = 5,   bezier = "easeOutExpo", style = "fade" })
hl.animation({ leaf = "layersOut",           enabled = true, speed = 6,   bezier = "snappy",      style = "fade" })
hl.animation({ leaf = "workspaces",          enabled = true, speed = 5,   bezier = "easeOutExpo", style = "slide" })
hl.animation({ leaf = "specialWorkspace",    enabled = true, speed = 5,   bezier = "easeOutExpo", style = "slidevert" })
hl.animation({ leaf = "specialWorkspaceIn",  enabled = true, speed = 5,   bezier = "easeOutExpo", style = "fade" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 6,   bezier = "snappy",      style = "fade" })
