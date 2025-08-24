function BASEWEB.AddXP(amount)
BASEWEB.Net.sendToServer("stats:addxp", { amount = amount })
end
