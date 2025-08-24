-- File: gamemode/controllers/sv_admin.lua
-- Purpose: setgroup robuste + messages uniques + réplication NWString

-- Helpers
local function ValidGroupsStr()
    local t = {}
    for k,_ in pairs(BASEWEB.Admin.Groups or {}) do table.insert(t, k) end
    table.sort(t)
    return table.concat(t, ", ")
end

local function ToSID64(ident)
    if not ident then return nil end
    ident = tostring(ident)
    if ident:match("^%d+$") then return ident end -- déjà SteamID64
    if ident:match("^STEAM_%d:%d:%d+$") then
        return util.SteamIDTo64(ident) or nil
    end
    return nil
end

-- Recompose si la console split "STEAM_1" " :1:XXXX"
local function ParseIdentAndGroup(args)
    if not args or #args == 0 then return nil, nil end

    -- Reconstitue ident
    local ident
    if args[1] and args[1]:match("^STEAM_%d$") and args[2] and args[2]:sub(1,1) == ":" then
        local buff = { args[1], args[2] }
        local j = 3
        while args[j] and args[j]:sub(1,1) == ":" do
            table.insert(buff, args[j]); j=j+1
        end
        ident = table.concat(buff, "")
        -- shift args (on garde le reste pour group)
        local rest = {}
        for i=j,#args do table.insert(rest, args[i]) end
        args = { ident, unpack(rest) }
    else
        ident = args[1]
    end

    -- Trouve le group dans args[2..n]
    local group
    for i=2,#args do
        local tok = tostring(args[i])
        local k,v = tok:match("^([%w_]+)%s*[:=]%s*([%w_%-]+)$")
        if k and k:lower() == "group" then
            group = v; break
        end
        local cand = tok:gsub("[:;,%.]+$", "")
        if BASEWEB.Admin.Groups[cand:lower()] then
            group = cand; break
        end
    end

    return ident, group
end

local function FindPlayerByIdent(ident)
    if not ident or ident == "" then return nil end
    ident = tostring(ident)

    -- SteamID64 / SteamID legacy
    local sid64 = ToSID64(ident)
    if sid64 then
        for _, p in ipairs(player.GetAll()) do
            if p:SteamID64() == sid64 then return p end
        end
    end
    if ident:match("^STEAM_%d:%d:%d+$") then
        for _, p in ipairs(player.GetAll()) do
            if p:SteamID() == ident then return p end
        end
    end

    -- Exact nickname
    for _, p in ipairs(player.GetAll()) do
        if p:Nick() == ident then return p end
    end
    return nil
end

local function NormalizeGroup(g)
    if not g then return nil end
    g = string.lower(tostring(g))
    return BASEWEB.Admin.Groups[g] and g or nil
end

local function SetGroupDo(actor, target, group)
    target:BW_SetGroup(group) -- NWString => sync clients
    BASEWEB.Net.broadcast("admin:groupchanged", { steamid = target:SteamID(), group = group }) -- refresh scoreboard UI

    local who = IsValid(actor) and actor:Nick() or "CONSOLE"
    local msg = string.format("[BaseWeb] %s set %s to group %s", who, target:Nick(), group)

    -- Un seul affichage côté serveur
    print(msg)
    -- Et retour au joueur qui a exécuté (si joueur)
    if IsValid(actor) then actor:ChatPrint(msg) end
end

-- Net route (pour future UI)
BASEWEB.Net.register("admin:setgroup", function(ply, payload)
    if not IsValid(ply) or not BASEWEB.Admin.IsAdmin(ply) then return end
    local ident = tostring(payload.steamid or "")
    local group = NormalizeGroup(payload.group)
    if not group then
        ply:ChatPrint("[BaseWeb] Unknown group. Valid: " .. ValidGroupsStr())
        return
    end
    local target = FindPlayerByIdent(ident)
    if not IsValid(target) then
        ply:ChatPrint("[BaseWeb] Player not found: " .. ident)
        return
    end
    if not BASEWEB.Admin.Can(ply, target) then
        ply:ChatPrint("[BaseWeb] You cannot change group of someone with equal/higher power.")
        return
    end
    SetGroupDo(ply, target, group)
end)

-- Owner auto (listen server) + default NW value
hook.Add("PlayerInitialSpawn", "baseweb:ownerHost", function(ply)
    if not IsValid(ply) then return end
    if not game.IsDedicated() and ply == player.GetHumans()[1] then
        ply:BW_SetGroup("owner")
    else
        -- Assure une valeur NW par défaut
        if ply:BW_GetGroup() == "user" then
            ply:BW_SetGroup("user")
        end
    end
end)

-- Console commands
local function cmd_setgroup(ply, cmd, args)
    local ident, groupArg = ParseIdentAndGroup(args)
    if not ident or not groupArg then
        local usage = "Usage: " .. cmd .. " <steamid|steam64|nick> <group>\nValid groups: " .. ValidGroupsStr()
        if IsValid(ply) then ply:ChatPrint(usage) else print(usage) end
        return
    end

    local group = NormalizeGroup(groupArg)
    if not group then
        local msg = "[BaseWeb] Unknown group: " .. tostring(groupArg) .. "  (valid: " .. ValidGroupsStr() .. ")"
        if IsValid(ply) then ply:ChatPrint(msg) else print(msg) end
        return
    end

    local target = FindPlayerByIdent(ident)
    if not IsValid(target) then
        local msg = "[BaseWeb] Player not found: " .. tostring(ident)
        if IsValid(ply) then ply:ChatPrint(msg) else print(msg) end
        return
    end

    -- Permissions : console serveur = always allowed ; joueur = admin + (self-change OK) + supérieur sinon
    if IsValid(ply) then
        if not BASEWEB.Admin.IsAdmin(ply) then
            ply:ChatPrint("[BaseWeb] You are not allowed to use this command.")
            return
        end
        if not BASEWEB.Admin.Can(ply, target) then
            ply:ChatPrint("[BaseWeb] You cannot change group of someone with equal/higher power.")
            return
        end
    end

    SetGroupDo(ply, target, group)
end

concommand.Add("bw_setgroup",    cmd_setgroup, nil, "Set a player's BaseWeb group. Usage: bw_setgroup <steamid|steam64|nick> <group>")
concommand.Add("admin_setgroup", cmd_setgroup, nil, "Alias of bw_setgroup.")
