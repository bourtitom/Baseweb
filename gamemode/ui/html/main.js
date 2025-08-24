(function(){
const listeners = {}
const on = (e, id, fn) => {
listeners[e] = listeners[e] || {}
listeners[e][id] = fn
}
const off = (e, id) => { if (listeners[e]) delete listeners[e][id] }
const emit = (e, payload) => {
if (!listeners[e]) return
Object.values(listeners[e]).forEach(fn => { try { fn(payload) } catch(e){} })
}
window.BaseWeb = { on, off, emit }


// Update UI when stats change
const levelEl = document.getElementById('level')
const xpEl = document.getElementById('xp')
on('stats:update', 'ui', (stats)=>{
if (levelEl) levelEl.textContent = stats.level
if (xpEl) xpEl.textContent = stats.xp
})


// Ask Lua for initial stats after load
if (window.gmod && window.gmod.requestStats) {
window.gmod.requestStats()
}
})();
