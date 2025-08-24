include("shared.lua")
include("controllers/cl_stats.lua")
include("ui/cl_ui.lua")


-- Show a small hint on join
hook.Add("InitPostEntity", "baseweb:hello", function()
chat.AddText(Color(120,200,255), "[BaseWeb] ", color_white, "Press F2 to open the BaseWeb menu.")
end)
