BASEWEB.Events = BASEWEB.Events or {}


function BASEWEB.Events:on(name, id, fn)
self[name] = self[name] or {}
self[name][id] = fn
end


function BASEWEB.Events:off(name, id)
if self[name] then self[name][id] = nil end
end


function BASEWEB.Events:emit(name, ...)
if not self[name] then return end
for _, fn in pairs(self[name]) do
local ok, err = pcall(fn, ...)
if not ok then ErrorNoHalt("[BaseWeb:Events] " .. tostring(err) .. "\n") end
end
end
