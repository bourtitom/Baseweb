-- File: gamemode/controllers/cl_thirdperson.lua
-- Purpose: Toggle thirdperson on F1

BASEWEB.ThirdPerson = BASEWEB.ThirdPerson or {
    enabled = false
}

-- Toggle sur F1
hook.Add("PlayerButtonDown", "baseweb:toggleThirdPerson", function(ply, button)
    if ply ~= LocalPlayer() then return end
    if button == KEY_F1 then
        BASEWEB.ThirdPerson.enabled = not BASEWEB.ThirdPerson.enabled
        if BASEWEB.ThirdPerson.enabled then
            chat.AddText(Color(120,200,255), "[BaseWeb] ", color_white, "Third Person: ON")
        else
            chat.AddText(Color(120,200,255), "[BaseWeb] ", color_white, "Third Person: OFF")
        end
    end
end)

-- Custom camera
hook.Add("CalcView", "baseweb:thirdpersonView", function(ply, pos, ang, fov)
    if not BASEWEB.ThirdPerson.enabled then return end
    if not ply:Alive() then return end

    local view = {}
    view.origin = pos - ang:Forward() * 100 + ang:Up() * 10 -- distance derrière le joueur
    view.angles = ang
    view.fov = fov
    view.drawviewer = true -- montre le modèle du joueur

    return view
end)
