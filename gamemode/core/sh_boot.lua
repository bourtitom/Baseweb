BASEWEB = BASEWEB or {}
BASEWEB.Version = "0.1.0"
BASEWEB.Debug = true


function BASEWEB:log(...)
if not self.Debug then return end
MsgC(Color(120,200,255), "[BaseWeb] ", color_white, table.concat({tostring(...)} , " ") .. "\n")
end


-- Simple include helpers
function BASEWEB.includeShared(path)
if SERVER then AddCSLuaFile(path) end
include(path)
end


function BASEWEB.includeClient(path)
if SERVER then AddCSLuaFile(path) else include(path) end
end


function BASEWEB.includeServer(path)
if SERVER then include(path) end
end
