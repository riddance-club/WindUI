-- Stress test: 800 mixed elements across 10 tabs.
-- Prints creation timings; intended for a live Roblox run and for the mock harness.

local WindUI = require("../src/Init")

local Started = os.clock()

local Window = WindUI:CreateWindow({
	Title = "Stress 800",
	Author = "Benchmark",
	Icon = "box",
	Size = UDim2.fromOffset(900, 620),
	NewElements = true,
	HideSearchBar = false,
	ScrollBarEnabled = true,
	Resizable = true,
})

local WindowTime = os.clock() - Started

local Tabs = {}
for Index = 1, 10 do
	Tabs[Index] = Window:Tab({ Title = "Tab " .. Index, Icon = "box" })
end
local TabsTime = os.clock() - Started - WindowTime

local Obfuscated = string.rep([[local a,b,c=1,2,3;local function f(x) return x*2+(a or b) end;]], 120)

local Elements = {}
local CallbackHits = 0

local function Callback(value)
	CallbackHits = CallbackHits + 1
	return value
end

local ElementStart = os.clock()

for Index = 1, 800 do
	local Tab = Tabs[(Index - 1) % #Tabs + 1]
	local Kind = Index % 10
	local Element

	if Kind == 0 then
		Element = Tab:Button({
			Title = "Button " .. Index,
			Desc = "Row description " .. Index,
			Icon = "mouse-pointer-click",
			Callback = Callback,
			Tags = { { Title = "tag" .. Index } },
		})
	elseif Kind == 1 then
		Element = Tab:Toggle({
			Title = "Toggle " .. Index,
			Desc = "Toggle row",
			Value = Index % 2 == 0,
			Callback = Callback,
		})
	elseif Kind == 2 then
		Element = Tab:Slider({
			Title = "Slider " .. Index,
			Value = { Min = 0, Max = 100, Default = Index % 100 },
			Step = 1,
			Callback = Callback,
		})
	elseif Kind == 3 then
		Element = Tab:Input({
			Title = "Input " .. Index,
			Value = "value-" .. Index,
			Placeholder = "type here",
			Callback = Callback,
		})
	elseif Kind == 4 then
		Element = Tab:Dropdown({
			Title = "Dropdown " .. Index,
			Values = { "Alpha", "Bravo", "Charlie", "Delta" },
			Value = "Alpha",
			Callback = Callback,
		})
	elseif Kind == 5 then
		Element = Tab:Paragraph({
			Title = "Paragraph " .. Index,
			Desc = "A paragraph of text used for stress testing row layout and wrapping.",
		})
	elseif Kind == 6 then
		Element = Tab:Keybind({
			Title = "Keybind " .. Index,
			Value = "F",
			Callback = Callback,
		})
	elseif Kind == 7 then
		Element = Tab:ProgressBar({
			Title = "Progress " .. Index,
			Value = { Min = 0, Max = 100, Default = Index % 100 },
		})
	elseif Kind == 8 then
		Element = Tab:Code({
			Title = "Code " .. Index,
			Code = Obfuscated,
			CanCopied = false,
		})
	else
		Element = Tab:Divider()
	end

	Elements[Index] = Element
end

local ElementsTime = os.clock() - ElementStart

-- Nested containers exercise the coalesced stack/group layout paths.
local NestedStart = os.clock()
for Index = 1, #Tabs do
	local Tab = Tabs[Index]

	local Stack = Tab:HStack({})
	for Item = 1, 4 do
		Stack:Button({ Title = "Stack " .. Index .. "-" .. Item, Callback = Callback })
	end

	local Group = Tab:Group({})
	for Item = 1, 4 do
		Group:Toggle({ Title = "Group " .. Index .. "-" .. Item, Value = false, Callback = Callback })
	end

	local Section = Tab:Section({ Title = "Section " .. Index, Opened = false })
	for Item = 1, 3 do
		Section:Button({ Title = "Section " .. Index .. "-" .. Item, Callback = Callback })
	end
end
local NestedTime = os.clock() - NestedStart

local NotificationStart = os.clock()
for Index = 1, 20 do
	WindUI:Notify({
		Title = "Stress notification " .. Index,
		Content = "A notification used to exercise the notification layout.",
		Icon = "bell",
		Duration = 5,
	})
end
local NotificationTime = os.clock() - NotificationStart

-- Exercise the lazy lock/highlight overlay paths.
local OverlayStart = os.clock()
for Index = 1, 800, 16 do
	local Element = Elements[Index]
	if Element then
		if Element.Lock then
			Element:Lock()
		end
		if Element.Highlight then
			Element:Highlight()
		end
	end
end
local OverlayTime = os.clock() - OverlayStart

-- Runtime churn: simulated callbacks changing many elements.
local RuntimeStart = os.clock()
for Index = 1, 3000 do
	local Element = Elements[(Index - 1) % #Elements + 1]
	if Element then
		if Element.__type == "Toggle" and Element.Set then
			Element:Set(Index % 2 == 0)
		elseif Element.__type == "Slider" and Element.Set then
			Element:Set(Index % 100)
		elseif Element.__type == "Input" and Element.Set then
			Element:Set("value-" .. (Index % 50))
		elseif Element.__type == "ProgressBar" and Element.Set then
			Element:Set(Index % 100)
		elseif Element.__type == "Dropdown" and Element.Select then
			Element:Select("Bravo")
		end

		if Element.SetDesc and Index % 11 == 0 then
			Element:SetDesc("updated description " .. Index)
		end
		if Element.SetTitle and Index % 13 == 0 then
			Element:SetTitle("updated title " .. Index)
		end
	end
end
local RuntimeTime = os.clock() - RuntimeStart

-- Tab switching churn.
local SwitchStart = os.clock()
for Index = 1, 200 do
	Window:SelectTab(Tabs[Index % #Tabs + 1])
end
local SwitchTime = os.clock() - SwitchStart

print(string.format("STRESS window=%.1fms tabs=%.1fms elements=%.1fms nested=%.1fms notify=%.1fms overlays=%.1fms runtime=%.1fms switch=%.1fms", WindowTime * 1000, TabsTime * 1000, ElementsTime * 1000, NestedTime * 1000, NotificationTime * 1000, OverlayTime * 1000, RuntimeTime * 1000, SwitchTime * 1000))
print(string.format("STRESS elements=%d callbacks=%d", #Elements, CallbackHits))
if Stats then print(string.format("STRESS_STATS instances=%d fonts=%d", Stats.Instances, Stats.Fonts)) end

return {
	Window = Window,
	Tabs = Tabs,
	Elements = Elements,
	CallbackHits = CallbackHits,
}
