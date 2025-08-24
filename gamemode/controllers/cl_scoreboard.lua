-- File: gamemode/controllers/cl_scoreboard.lua
local SCOREBOARD = {}

function SCOREBOARD:Init()
    self:SetSize(700, 500)
    self:Center()
    self:MakePopup()
    self:SetKeyboardInputEnabled(false)

    self.list = vgui.Create("DListView", self)
    self.list:Dock(FILL)
    self.list:AddColumn("Name")
    self.list:AddColumn("Ping")
    self.list:AddColumn("Level")
    self.list:AddColumn("Group")

    self:Refresh()
end

function SCOREBOARD:Refresh()
    self.list:Clear()
    for _, ply in ipairs(player.GetAll()) do
        local level = ply:GetNWInt("bw_level", 1)           -- ✅ lit la valeur réseau
        local group = ply.BW_GetGroup and ply:BW_GetGroup() or "user"
        self.list:AddLine(ply:Nick(), ply:Ping(), level, group)
    end
end

vgui.Register("BWScoreboard", SCOREBOARD, "DFrame")

local function OpenScoreboard()
    if IsValid(BASEWEB.Scoreboard) then BASEWEB.Scoreboard:Remove() end
    BASEWEB.Scoreboard = vgui.Create("BWScoreboard")
    BASEWEB.Scoreboard:SetTitle("BaseWeb Scoreboard")
end

function GM:ScoreboardShow()
    OpenScoreboard()
end
function GM:ScoreboardHide()
    if IsValid(BASEWEB.Scoreboard) then BASEWEB.Scoreboard:Remove() end
end

-- Refresh régulier tant qu’ouvert
hook.Add("Think", "baseweb:sb_refresh", function()
    if IsValid(BASEWEB.Scoreboard) and BASEWEB.Scoreboard:IsVisible() then
        if (BASEWEB._sbNext or 0) < CurTime() then
            BASEWEB.Scoreboard:Refresh()
            BASEWEB._sbNext = CurTime() + 1
        end
    end
end)

-- Quand un level change (réception côté client local), tente un refresh visuel si ouvert
BASEWEB.Events:on("stats:changed", "sb_sync_local", function()
    if IsValid(BASEWEB.Scoreboard) then BASEWEB.Scoreboard:Refresh() end
end)

-- Quand un groupe change, on refresh aussi
BASEWEB.Net.register("admin:groupchanged", function()
    if IsValid(BASEWEB.Scoreboard) then BASEWEB.Scoreboard:Refresh() end
end)
