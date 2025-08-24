local Player = FindMetaTable("Player")


BASEWEB.Models = BASEWEB.Models or {}
BASEWEB.Models.PlayerStats = {}


function BASEWEB.Models.PlayerStats:ensure(ply)
ply.BaseWebStats = ply.BaseWebStats or { xp = 0, level = 1 }
return ply.BaseWebStats
end


if SERVER then
function BASEWEB.Models.PlayerStats:addXP(ply, amount)
local s = self:ensure(ply)
s.xp = s.xp + (amount or 0)
local newLevel = 1 + math.floor(s.xp / 100)
if newLevel ~= s.level then
s.level = newLevel
BASEWEB.Net.broadcast("stats:levelup", { steamid = ply:SteamID(), level = s.level })
end
-- sync to that player
BASEWEB.Net.sendToClient(ply, "stats:update", { xp = s.xp, level = s.level })
end


-- Example: when killing an NPC, earn 5xp
hook.Add("OnNPCKilled", "baseweb:xpOnNPCKill", function(npc, attacker)
if IsValid(attacker) and attacker:IsPlayer() then
BASEWEB.Models.PlayerStats:addXP(attacker, 5)
end
end)
end


if CLIENT then
-- Keep a local cache for the UI
BASEWEB.LocalStats = { xp = 0, level = 1 }


BASEWEB.Net.register("stats:update", function(payload)
BASEWEB.LocalStats.xp = payload.xp or BASEWEB.LocalStats.xp
BASEWEB.LocalStats.level = payload.level or BASEWEB.LocalStats.level
BASEWEB.Events:emit("stats:changed", BASEWEB.LocalStats)
end)


BASEWEB.Net.register("stats:levelup", function(payload)
surface.PlaySound("buttons/button9.wav")
notification.AddLegacy("Level Up! Now level " .. tostring(payload.level), NOTIFY_HINT, 3)
end)
end
