util.AddNetworkString = util.AddNetworkString or function() end -- safety if called clientside


BASEWEB.Net = BASEWEB.Net or { routes = {} }


local CHANNEL = "baseweb:msg"
if SERVER then util.AddNetworkString(CHANNEL) end


-- Register a handler (server and/or client)
function BASEWEB.Net.register(route, handler)
BASEWEB.Net.routes[route] = handler
end


-- Send from client -> server
function BASEWEB.Net.sendToServer(route, payload)
if SERVER then return end
net.Start(CHANNEL)
net.WriteString(route)
net.WriteTable(payload or {})
net.SendToServer()
end


-- Send from server -> client
function BASEWEB.Net.sendToClient(ply, route, payload)
if CLIENT then return end
net.Start(CHANNEL)
net.WriteString(route)
net.WriteTable(payload or {})
net.Send(ply)
end


-- Broadcast server -> all clients
function BASEWEB.Net.broadcast(route, payload)
if CLIENT then return end
net.Start(CHANNEL)
net.WriteString(route)
net.WriteTable(payload or {})
net.Broadcast()
end


-- Route dispatcher
net.Receive(CHANNEL, function(len, ply)
local route = net.ReadString()
local payload = net.ReadTable() or {}
local handler = BASEWEB.Net.routes[route]
if not handler then return end


if SERVER then
-- server-side handler signature: function(ply, payload)
handler(ply, payload)
else
-- client-side handler signature: function(payload)
handler(payload)
end
end)
