-- Input configuration (from the pre-switch Serpantinum-era config)

hl.config({
    input = {
        kb_layout = "us,ru",
        kb_options = "", -- Win+Space handled explicitly to synchronize keyboard interfaces
        accel_profile = "flat",
        sensitivity = 0.25,                  -- ~1.25x faster pointer (flat profile, no accel)
        touchpad = {
            natural_scroll = true,
            disable_while_typing = false,
        },
    },
    -- Uncomment the section below to enable software cursors; this can help with cursor display or behavior issues
    -- cursor = {
    --     no_hardware_cursors = 1,
    -- },
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 4, direction = "up",         action = "fullscreen" })
