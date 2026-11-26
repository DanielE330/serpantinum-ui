-- Look and feel configuration (from the pre-switch Serpantinum-era config)
hl.config({
    general = {
        border_size = 0,
        gaps_in = 5,
        gaps_out = 10,
        float_gaps = 8,
        resize_on_border = true,
        extend_border_grab_area = 30,
        col = {
            active_border = {
                colors = { CACHYLGREEN, CACHYDGREEN },
                angle = 45,
            },
            inactive_border = CACHYGRAY,
        },
    },
    group = {
        col = {
            border_active = CACHYLBLUE,
            border_inactive = CACHYGRAY,
            border_locked_active = CACHYDBLUE,
            border_locked_inactive = CACHYGRAY,
        },
        groupbar = {
            col = {
                active = CACHYLGREEN,
                inactive = CACHYGRAY,
                locked_active = CACHYDBLUE,
                locked_inactive = CACHYGRAY,
            },
        },
    },
    decoration = {
        dim_special = 0.3,
        rounding = 12,
        active_opacity = 0.97,
        inactive_opacity = 0.91,
        fullscreen_opacity = 1,
        blur = {
            enabled = true,
            size = 6,
            passes = 3,
            new_optimizations = true,
            xray = false,
            ignore_opacity = true,
            popups = true,
            popups_ignorealpha = 0.6,
            special = true,
        },
        shadow = {
            enabled = true,
            range = 18,
            render_power = 3,
            color = 0x66000000,        -- soft black, ~40% alpha
            color_inactive = 0x33000000,
        },
    },
})
