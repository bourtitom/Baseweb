-- File: gamemode/models/sh_playerstats.lua
local Player = FindMetaTable("Player")

BASEWEB.Models = BASEWEB.Models or {}
BASEWEB.Models.PlayerStats = {}

function BASEWEB.Models.PlayerStats:ensure(ply)
    ply.BaseWebStats = ply.BaseWebStats or { xp = 0, level = 1 }

    -- Sync NWs pour que TOUS les clients voient le level/xp
    if SERVER then
        ply:SetNWInt("bw_xp", ply.BaseWebStats.xp or 0)
        ply:SetNWInt("bw_level", ply.BaseWebStats.level or 1)
    end

    return ply.BaseWebStats
end

if SERVER then
    function BASEWEB.Models.PlayerStats:addXP(ply, amount)
        local s = self:ensure(ply)
        s.xp = s.xp + (amount or 0)

        local newLevel = 1 + math.floor(s.xp / 100)
        local leveledUp = (newLevel ~= s.level)
        s.level = newLevel

        -- 🔁 Réplication globale pour le scoreboard (tous les clients)
        ply:SetNWInt("bw_xp", s.xp)
        ply:SetNWInt("bw_level", s.level)

        -- 🔔 Feedback & sync local (HUD/UI du joueur)
        if leveledUp then
            BASEWEB.Net.broadcast("stats:levelup", { steamid = ply:SteamID(), level = s.level })
        end
        BASEWEB.Net.sendToClient(ply, "stats:update", { xp = s.xp, level = s.level })
    end

    -- Exemple: kill NPC => +5 xp
    hook.Add("OnNPCKilled", "baseweb:xpOnNPCKill", function(npc, attacker)
        if IsValid(attacker) and attacker:IsPlayer() then
            BASEWEB.Models.PlayerStats:addXP(attacker, 5)
        end
    end)
end

if CLIENT then
    -- Cache local pour HUD/UI
    BASEWEB.LocalStats = { xp = 0, level = 1 }

    BASEWEB.Net.register("stats:update", function(payload)
        BASEWEB.LocalStats.xp   = payload.xp    or BASEWEB.LocalStats.xp
        BASEWEB.LocalStats.level= payload.level or BASEWEB.LocalStats.level
        BASEWEB.Events:emit("stats:changed", BASEWEB.LocalStats)
    end)

    BASEWEB.Net.register("stats:levelup", function(payload)
        surface.PlaySound("buttons/button9.wav")
        notification.AddLegacy("Level Up! Now level " .. tostring(payload.level), NOTIFY_HINT, 3)
    end)
end
