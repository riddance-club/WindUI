-- Creator.AddIcons used to crash for flat packs (solar, lucide, ...) because
-- those packs have no .Icons table to merge into. It also has to keep the
-- built-in icons working after the pack is normalized.
local WindUI = require("../src/Init")
local Creator = WindUI.Creator

local AddedId = "rbxassetid://132438947521974"
local AddedOk, AddedError = pcall(Creator.AddIcons, "solar", {
	["TestIconBold"] = AddedId,
})
assert(AddedOk, "AddIcons failed for the flat solar pack: " .. tostring(AddedError))

local Added = Creator.Icon("solar:TestIconBold")
assert(Added and Added[1] == AddedId, "custom solar icon was not registered")

local Builtin = Creator.Icon("solar:info-square-bold")
assert(Builtin and Builtin[1] == "rbxassetid://104423298306796", "built-in solar icon broke after AddIcons")

local NewPackId = "rbxassetid://123456789"
Creator.AddIcons("locktestpack", {
	["Thing"] = NewPackId,
})
local NewPackIcon = Creator.Icon("locktestpack:Thing")
assert(NewPackIcon and NewPackIcon[1] == NewPackId, "custom icon pack was not registered")

print("ADD_ICONS_TEST_OK")
