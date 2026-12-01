local WindUI = require("../src/Init")

local Window = WindUI:CreateWindow({ Title = "Smoke", NewElements = true, Size = UDim2.fromOffset(700, 500) })
local Tab = Window:Tab({ Title = "Test" })
local D = Tab:Dropdown({ Title = "Configs", Values = {}, Callback = function() end })

D:Open()
D:Close()
D:Refresh({ "one", "two" })
D:Open()
assert(#D.Tabs == 2, "Refresh did not rebuild rows: " .. tostring(#D.Tabs))
print("CONFIG_DROPDOWN_SMOKE_OK rows=" .. #D.Tabs)
