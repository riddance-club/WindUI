-- Locked overlays carry free-form messages, so their title must wrap inside
-- the element instead of growing into one line that pushes the lock icon off
-- the element. Run in the same environment as the other tests.
local WindUI = require("../src/Init")

local Window = WindUI:CreateWindow({
	Title = "Locked Title Test",
	Size = UDim2.fromOffset(700, 480),
	NewElements = true,
})

local Tab = Window:Tab({ Title = "Locked" })
local LongTitle = table.concat({
	"This element is not available on Solara, needs Animation protection 2 (mitigate),",
	"this executor has 1 (detected), so the feature was locked instead of erroring.",
}, " ")

local Toggle = Tab:Toggle({
	Title = "Example Animation Toggle",
	Desc = 'Requires Animation protection (level 2). Callback: print("Hello World", State).',
	Locked = true,
	LockedTitle = LongTitle,
})

task.wait(0.25)

local Locked = Toggle.ToggleFrame.UIElements.Locked
assert(Locked and Locked.Visible, "locked overlay is not visible")

local LockedTitle
local LockIcon
local Padding
for _, Child in ipairs(Locked:GetChildren()) do
	if Child:IsA("TextLabel") then
		LockedTitle = Child
	elseif Child:IsA("Frame") then
		LockIcon = Child
	elseif Child:IsA("UIPadding") then
		Padding = Child
	end
end

assert(LockedTitle, "locked overlay has no title label")
assert(LockedTitle.Text == LongTitle, "locked title text was not applied")
assert(LockedTitle.TextWrapped == true, "locked title is not text wrapped")
assert(LockedTitle.AutomaticSize == Enum.AutomaticSize.None, "locked title height must be fitted explicitly")
assert(LockedTitle.TextFits == true, "locked title height was not fitted for the wrapped text")
assert(LockedTitle.TextBounds.Y > LockedTitle.TextSize, "locked title did not wrap to multiple lines")
assert(LockedTitle.Size.X.Scale == 1, "locked title must use the available width")
assert(
	LockedTitle.Size.X.Offset <= -(20 + 8 + 24),
	"locked title does not leave room for the lock icon and padding: " .. tostring(LockedTitle.Size.X.Offset)
)
assert(Locked.AutomaticSize == Enum.AutomaticSize.Y, "locked overlay must grow with a wrapped title")
assert(LockIcon and LockIcon.Size.X.Offset == 20, "lock icon is missing from the overlay")
assert(Padding and Padding.PaddingLeft.Offset == 12, "locked overlay has no horizontal padding")

print("LOCKED_TITLE_TEST_OK")
