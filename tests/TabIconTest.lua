-- Sidebar tabs should render their Icon (with IconColor/IconShape producing the
-- colored tile from the example: solar icon in a rounded square).
local WindUI = require("../src/Init")

local IconColor = Color3.fromHex("#83889E")
local Window = WindUI:CreateWindow({
	Title = "Tab Icon Test",
	Size = UDim2.fromOffset(700, 480),
	NewElements = true,
})

local Tab = Window:Tab({
	Title = "Overview",
	Icon = "solar:home-2-bold",
	IconColor = IconColor,
	IconShape = "Square",
	Border = true,
})

local IconAsset = "rbxassetid://117906088481880"
local IconLabel
for _, Descendant in ipairs(Tab.UIElements.Main:GetDescendants()) do
	if Descendant:IsA("ImageLabel") and Descendant.Image == IconAsset then
		IconLabel = Descendant
		break
	end
end

assert(IconLabel, "tab does not contain a rendered icon")
assert(
	IconLabel.Image == IconAsset,
	"tab icon resolved to the wrong asset: " .. tostring(IconLabel.Image)
)
assert(IconLabel.ImageTransparency < 1, "tab icon is transparent")

local PlainTab = Window:Tab({
	Title = "Plain",
	Icon = "solar:info-square-bold",
})
local PlainIcon
for _, Descendant in ipairs(PlainTab.UIElements.Main:GetDescendants()) do
	if Descendant:IsA("ImageLabel") and Descendant.Image == "rbxassetid://104423298306796" then
		PlainIcon = Descendant
		break
	end
end
assert(PlainIcon, "tab without IconShape/IconColor did not render its icon")

local ShapeOnlyTab = Window:Tab({
	Title = "Shape Only",
	Icon = "solar:check-square-bold",
	IconShape = "Square",
})
local ShapeOnlyIcon
for _, Descendant in ipairs(ShapeOnlyTab.UIElements.Main:GetDescendants()) do
	if Descendant:IsA("ImageLabel") and Descendant.Image == "rbxassetid://99566491733646" then
		ShapeOnlyIcon = Descendant
		break
	end
end
assert(ShapeOnlyIcon, "IconShape without IconColor left the tab without an icon")

print("TAB_ICON_TEST_OK")
