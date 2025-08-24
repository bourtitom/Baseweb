-- File: gamemode/ui/cl_ui.lua (CLIENT)

local function OpenUI()
    if IsValid(BASEWEB.UIFrame) then BASEWEB.UIFrame:Remove() end

    local cfg = BASEWEB.Config.UI

    local frame = vgui.Create("DFrame")
    frame:SetSize(cfg.Width, cfg.Height)
    frame:Center()
    frame:SetTitle(cfg.Title)
    frame:MakePopup()
    frame:ShowCloseButton(true)

    local html = vgui.Create("DHTML", frame)
    html:Dock(FILL)

    html:AddFunction("gmod", "addXP", function(amount)
        BASEWEB.AddXP(tonumber(amount) or 0)
    end)

    html:AddFunction("gmod", "requestStats", function()
        local js = string.format(
            "window.BaseWeb && window.BaseWeb.emit('stats:update', %s);",
            util.TableToJSON(BASEWEB.LocalStats or { xp = 0, level = 1 })
        )
        html:QueueJavascript(js)
    end)

    BASEWEB.Events:on("stats:changed", "ui_sync", function(stats)
        if not IsValid(html) then return end
        local js = string.format(
            "window.BaseWeb && window.BaseWeb.emit('stats:update', %s);",
            util.TableToJSON(stats)
        )
        html:QueueJavascript(js)
    end)

    local inline = [[
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8" />
<title>BaseWeb UI</title>
<style>
  html, body { margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Arial, sans-serif; }
  #app { padding: 16px; }
  header { display: flex; justify-content: space-between; align-items: end; margin-bottom: 12px; }
  header h1 { margin: 0; font-size: 20px; }
  .stats { display: grid; grid-template-columns: repeat(2, 1fr); gap: 12px; }
  .card { padding: 12px; border-radius: 8px; box-shadow: 0 1px 4px rgba(0,0,0,.15); }
  .label { font-size: 12px; opacity: .7; }
  .value { font-size: 24px; font-weight: 700; }
  .actions { margin-top: 16px; display: flex; gap: 8px; }
  button { padding: 10px 14px; border-radius: 8px; border: none; cursor: pointer; box-shadow: 0 1px 3px rgba(0,0,0,.2); }
  button:hover { filter: brightness(1.05); }
</style>
</head>
<body>
  <div id="app">
    <header>
      <h1>BaseWeb</h1>
      <p>Minimal web UI powered by DHTML (HTML/CSS/JS).</p>
    </header>
    <section class="stats">
      <div class="card">
        <div class="label">Level</div>
        <div class="value" id="level">1</div>
      </div>
      <div class="card">
        <div class="label">XP</div>
        <div class="value" id="xp">0</div>
      </div>
    </section>
    <section class="actions">
      <button onclick="window.gmod.addXP(10)">+10 XP</button>
      <button onclick="window.gmod.addXP(50)">+50 XP</button>
      <button onclick="window.gmod.addXP(100)">+100 XP</button>
    </section>
  </div>
  <script>
  (function(){
    const listeners = {}
    const on = (e, id, fn) => { (listeners[e] ||= {})[id] = fn }
    const off = (e, id) => { if (listeners[e]) delete listeners[e][id] }
    const emit = (e, payload) => { if (!listeners[e]) return; Object.values(listeners[e]).forEach(fn => { try { fn(payload) } catch(e){} }) }
    window.BaseWeb = { on, off, emit }

    const levelEl = document.getElementById('level')
    const xpEl = document.getElementById('xp')
    on('stats:update', 'ui', (stats)=>{
      if (levelEl) levelEl.textContent = stats.level
      if (xpEl) xpEl.textContent = stats.xp
    })

    if (window.gmod && window.gmod.requestStats) {
      window.gmod.requestStats()
    }
  })();
  </script>
</body>
</html>]]

    html:SetHTML(inline)

    BASEWEB.UIFrame = frame
end

hook.Add("PlayerButtonDown", "baseweb:openui", function(ply, button)
    if button == BASEWEB.Config.OpenKey and ply == LocalPlayer() then
        OpenUI()
    end
end)
