-- File: gamemode/ui/hud/cl_hud.lua
local hide = {
    ["CHudHealth"] = true,
    ["CHudBattery"] = true,
}
hook.Add("HUDShouldDraw", "baseweb:hideDefaultHUD", function(name)
    if hide[name] then return false end
end)

local function DrawBar(x,y,w,h,frac,bg,fg)
    surface.SetDrawColor(bg)
    surface.DrawRect(x,y,w,h)
    surface.SetDrawColor(fg)
    surface.DrawRect(x+2,y+2,(w-4)*math.Clamp(frac,0,1),h-4)
end

hook.Add("HUDPaint", "baseweb:hud", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local hp = math.max(ply:Health(),0)
    local ar = math.max(ply:Armor(),0)
    local xp = (BASEWEB.LocalStats and BASEWEB.LocalStats.xp) or 0
    local lvl = (BASEWEB.LocalStats and BASEWEB.LocalStats.level) or 1

    local sw, sh = ScrW(), ScrH()
    local x = 20
    local y = sh - 120
    local w = 260
    local h = 22

    -- Health
    DrawBar(x,y,w,h, hp/100, Color(25,25,25,220), Color(200,60,60,240))
    draw.SimpleText("HP: "..hp, "Trebuchet18", x+10, y+h/2, color_white, 0, 1)

    -- Armor
    y = y + 30
    DrawBar(x,y,w,h, ar/100, Color(25,25,25,220), Color(60,120,200,240))
    draw.SimpleText("Armor: "..ar, "Trebuchet18", x+10, y+h/2, color_white, 0, 1)

    -- XP/Level
    y = y + 30
    DrawBar(x,y,w,h, (xp%100)/100, Color(25,25,25,220), Color(60,200,120,240))
    draw.SimpleText("Level "..lvl.."  ("..(xp%100).."/100)", "Trebuchet18", x+10, y+h/2, color_white, 0, 1)
end)
