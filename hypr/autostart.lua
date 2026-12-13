-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/
-- Equivalente ao exec-once: roda só quando o Hyprland inicia
hl.on("hyprland.start", function()
    --hl.exec_cmd("swww-daemon")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("~/.config/archrice/scripts/autostart.sh")
    --hl.exec_cmd("~/.config/archrice/scripts/wal-reload.sh")
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/configuring/core/environment-variables/
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
