-- File: gamemode/shared.lua
GM.Name    = "BaseWeb"
GM.Author  = "You"
GM.Email   = ""
GM.Website = ""

-- Shared includes
include("core/sh_boot.lua")
include("core/sh_config.lua")
include("core/sh_util.lua")
include("core/sh_events.lua")
include("core/sh_net.lua")
include("core/sh_admin.lua") -- ← NEW

-- Models
include("models/sh_playerstats.lua")

-- Simple example: Make sure every player has a stats table when spawned
hook.Add("PlayerInitialSpawn", "baseweb:initStats", function(ply)
    if SERVER then
        BASEWEB.Models.PlayerStats:ensure(ply)
    end
end)
