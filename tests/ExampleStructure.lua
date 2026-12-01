-- Mirrors the structural parts of main_example.lua (without network/config).
local WindUI = require("../src/Init")

local Window = WindUI:CreateWindow({
	Title = ".ftgs hub | WindUI Example",
	Folder = "ftgshub",
	Icon = "solar:folder-2-bold-duotone",
	NewElements = true,
	HideSearchBar = false,
	OpenButton = {
		Title = "Open .ftgs hub UI",
		CornerRadius = UDim.new(1, 0),
		StrokeThickness = 3,
		Enabled = true,
		Draggable = true,
		OnlyMobile = false,
		Scale = 0.5,
		Color = ColorSequence.new(Color3.fromHex("#30FF6A"), Color3.fromHex("#e7ff2f")),
	},
	Topbar = { Height = 44, ButtonsType = "Mac" },
})

Window:Tag({
	Title = "v" .. WindUI.Version,
	Icon = "github",
	Color = Color3.fromHex("#1c1c1c"),
	Border = true,
})

local AboutTab = Window:Tab({
	Title = "About WindUI",
	Desc = "Description Example",
	Icon = "solar:info-square-bold",
	IconColor = Color3.fromHex("#83889E"),
	IconShape = "Square",
	Border = true,
})

local AboutSection = AboutTab:Section({ Title = "About WindUI" })
AboutSection:Image({
	Image = "rbxassetid://880118829",
	AspectRatio = "16:9",
	Radius = 9,
})
AboutSection:Space({ Columns = 3 })
AboutSection:Section({ Title = "What is WindUI?", TextSize = 24, FontWeight = Enum.FontWeight.SemiBold })
AboutSection:Space()

local ElementsSection = Window:Section({ Title = "Elements" })
local OverviewTab = ElementsSection:Tab({
	Title = "Overview",
	Icon = "solar:home-2-bold",
	IconColor = Color3.fromHex("#83889E"),
	IconShape = "Square",
	Border = true,
})

OverviewTab:Section({ Title = "Group's Example" })
local OverviewGroup1 = OverviewTab:Group({})
OverviewGroup1:Button({ Title = "Button 1", Justify = "Center", Icon = "", Callback = function() end })
OverviewGroup1:Space()
OverviewGroup1:Button({ Title = "Button 2", Justify = "Center", Icon = "", Callback = function() end })

OverviewTab:Space()
local OverviewGroup2 = OverviewTab:Group({})
OverviewGroup2:Button({ Title = "Button 1", Justify = "Center", Icon = "", Callback = function() end })
OverviewGroup2:Space()
OverviewGroup2:Toggle({ Title = "Toggle 2", Callback = function() end })
OverviewGroup2:Space()
OverviewGroup2:Colorpicker({ Title = "Colorpicker 3", Default = Color3.fromHex("#30ff6a"), Callback = function() end })

OverviewTab:Space()
local OverviewGroup3 = OverviewTab:Group({})
local NestedSection = OverviewGroup3:Section({
	Title = "Section 1",
	Desc = "Section exampleee",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
NestedSection:Button({ Title = "Button 1", Justify = "Center", Icon = "", Callback = function() end })
NestedSection:Space()
NestedSection:Toggle({ Title = "Toggle 2", Callback = function() end })

local ToggleTab = ElementsSection:Tab({ Title = "Toggle", Icon = "solar:check-square-bold" })
ToggleTab:Toggle({ Title = "Toggle" })
ToggleTab:Space()
ToggleTab:Toggle({ Title = "Toggle", Desc = "Toggle example" })
ToggleTab:Space()
ToggleTab:Toggle({ Title = "Checkbox", Type = "Checkbox" })

local InputTab = ElementsSection:Tab({ Title = "Input" })
InputTab:Input({ Title = "Input", Icon = "mouse" })
InputTab:Space()
InputTab:Input({ Title = "Input Textarea", Type = "Textarea" })

local SliderTab = ElementsSection:Tab({ Title = "Slider" })
SliderTab:Section({ Title = "Default Slider", TextSize = 14 })
SliderTab:Slider({
	Title = "Slider Example",
	Desc = "Hahahahaha hello",
	IsTooltip = true,
	IsTextbox = false,
	Width = 200,
	Step = 1,
	Value = { Min = 0, Max = 200, Default = 100 },
	Callback = function() end,
})

local DropdownTab = ElementsSection:Tab({ Title = "Dropdown" })
DropdownTab:Dropdown({
	Title = "Advanced Dropdown (example)",
	Values = {
		{ Title = "New file", Desc = "Create a new file", Icon = "file-plus", Callback = function() end },
		{ Type = "Divider" },
		{ Title = "Delete file", Desc = "Permanently delete the file", Icon = "trash", Callback = function() end },
	},
})
DropdownTab:Space()
DropdownTab:Dropdown({
	Title = "Multi Dropdown",
	Values = { "Привет", "Hello", "Сәлем", "Bonjour" },
	Value = nil,
	AllowNone = true,
	Multi = true,
	Callback = function() end,
})
DropdownTab:Space()
DropdownTab:Dropdown({
	Title = "No Multi Dropdown",
	Values = { "Привет", "Hello", "Сәлем", "Bonjour" },
	Value = 1,
	Callback = function() end,
})

WindUI:Notify({ Title = "Hello", Content = "Welcome to the WindUI Example!", Icon = "solar:bell-bold", Duration = 5 })

print("EXAMPLE_STRUCTURE_OK tabs=3 elements=" .. #Window.AllElements)
