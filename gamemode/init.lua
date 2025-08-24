-- File: gamemode/init.lua
AddCSLuaFile("shared.lua")
AddCSLuaFile("core/sh_boot.lua")
AddCSLuaFile("core/sh_config.lua")
AddCSLuaFile("core/sh_admin.lua")
AddCSLuaFile("core/sh_util.lua")
AddCSLuaFile("core/sh_events.lua")
AddCSLuaFile("core/sh_net.lua")
AddCSLuaFile("models/sh_playerstats.lua")
AddCSLuaFile("controllers/cl_stats.lua")
AddCSLuaFile("ui/cl_ui.lua")
AddCSLuaFile("ui/hud/cl_hud.lua")
AddCSLuaFile("controllers/cl_scoreboard.lua")
-- (No AddCSLuaFile for HTML/CSS/JS assets)

include("shared.lua")

-- Server-only controllers
include("controllers/sv_stats.lua")
include("controllers/sv_admin.lua")        -- ← NEW

-- Example: Console command to grant XP (for testing)
concommand.Add("bw_givexp", function(ply, cmd, args)
    if not IsValid(ply) then return end
    local amt = tonumber(args[1]) or 10
    BASEWEB.Models.PlayerStats:addXP(ply, amt)
end, nil, "Give yourself XP for testing.")
