local WindUI = require("../src/Init")

local Window = WindUI:CreateWindow({ Title = "Button Test", NewElements = true, Size = UDim2.fromOffset(700, 480) })
local Tab = Window:Tab({ Title = "Buttons" })

local Hits = 0
local Button = Tab:Button({
	Title = "Click me",
	Desc = "Button callback regression",
	Callback = function()
		Hits += 1
	end,
})

assert(Button, "button was not returned")
assert(Button.ButtonFrame.UIElements.Main.ClassName == "ImageButton", "main is not an ImageButton")

local Callbacks = Button.ButtonFrame.UIElements.Main.MouseButton1Click.__callbacks or {}
assert(#Callbacks > 0, "button main has no click handler")
for _, Callback in ipairs(Callbacks) do
	Callback()
end
assert(Hits == 1, "button callback did not run: " .. tostring(Hits))

Button:Highlight()
assert(Button.ButtonFrame.UIElements.Main.MouseButton1Click ~= nil, "button lost its click signal")

print("BUTTON_TEST_OK hits=" .. Hits)
