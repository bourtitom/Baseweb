-- File: gamemode/core/sh_admin.lua
BASEWEB.Admin = BASEWEB.Admin or {}

BASEWEB.Admin.Groups = {
    user  = { power = 0,  title = "User" },
    mod   = { power = 50, title = "Moderator" },
    admin = { power = 80, title = "Admin" },
    owner = { power = 100,title = "Owner" },
}

local Player = FindMetaTable("Player")

-- 🚀 Réplication côté client via NWString
function Player:BW_GetGroup()
    return self:GetNWString("bw_group", "user")
end

function Player:BW_SetGroup(name)
    local g = BASEWEB.Admin.Groups[name] and name or "user"
    self:SetNWString("bw_group", g) -- networked to all clients
end

function Player:BW_Power()
    local info = BASEWEB.Admin.Groups[self:BW_GetGroup()]
    return info and info.power or 0
end

function BASEWEB.Admin.IsAdmin(ply)
    return IsValid(ply) and ply:BW_Power() >= 80
end

-- ✅ Autorise le self-change ; sinon, doit avoir + de power
function BASEWEB.Admin.Can(actor, target)
    if not IsValid(actor) or not IsValid(target) then return false end
    if actor == target then return true end
    return actor:BW_Power() > target:BW_Power()
end
