---------------------
---- LOOK & FEEL ----
---------------------
 
hl.config({
    decoration = {
        rounding       = 6,
        rounding_power = 2,
 
        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 0.9,
 
        shadow = {
            enabled      = true,
            range        = 25,
            render_power = 4,
            color        = "rgba(000000bb)",
        },
 
        blur = {
            enabled  = true,
            size     = 6,
            passes   = 2,
            vibrancy = 0.1696,
        },
    },
 
    animations = {
        enabled = true,
    },
})
 
-- Curves, see https://wiki.hypr.land/configuring/core/animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.33, 1},    {0.68, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })
hl.curve("overshot",       { type = "bezier", points = { {0.05, 0.9},  {0.1, 1.2}   } })
hl.curve("smooth",         { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
 
-- Animations
hl.animation({ leaf = "global",        enabled = true, speed = 8,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5,    bezier = "easeInOutCubic" })
hl.animation({ leaf = "windows",       enabled = true, speed = 5,    bezier = "easeInOutCubic" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 5,    bezier = "easeOutQuint",       style = "slide" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 4,    bezier = "easeOutQuint",       style = "slide" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 2, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 2, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 4, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 3,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 2, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 2, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 5,    bezier = "easeInOutCubic",       style = "slidefade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 2, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 2, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 6,    bezier = "quick" })
 
-- Ref https://wiki.hypr.land/configuring/core/rules/workspace-rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
 
-- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/ for more
-- (o pseudotile é alternado com mainMod + P, em keybinds.lua)
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})
 
-- See https://wiki.hypr.land/configuring/layouts/master-layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})
 
hl.config({
    misc = {
        force_default_wallpaper = -1,    -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = false, -- If true disables the random hyprland logo / anime girl background
    },
})
 

