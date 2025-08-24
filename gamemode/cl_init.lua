-- File: gamemode/cl_init.lua
include("shared.lua")
include("controllers/cl_stats.lua")
include("controllers/cl_scoreboard.lua")
include("ui/hud/cl_hud.lua")
include("ui/cl_ui.lua")
include("controllers/cl_thirdperson.lua")
-- Show a small hint on join
hook.Add("InitPostEntity", "baseweb:hello", function()
    chat.AddText(Color(120,200,255), "[BaseWeb] ", color_white, "Press F2 to open the BaseWeb menu.")
end)
