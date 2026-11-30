-- Local, lazy icon loader.
--
-- The upstream Icons module downloads every icon pack over HTTP at require
-- time when an executor is detected. The packs are already bundled into the
-- build (and present in the repo), so that costs seconds of startup for data
-- the script already contains. Here each pack is only built when an icon from
-- it is actually requested.

local PackLoaders = {
	lucide = function()
		return require("../Icons/lucide/dist/Icons")
	end,
	solar = function()
		return require("../Icons/solar/dist/Icons")
	end,
	craft = function()
		return require("../Icons/craft/dist/Icons")
	end,
	geist = function()
		return require("../Icons/geist/dist/Icons")
	end,
	sfsymbols = function()
		return require("../Icons/sfsymbols/dist/Icons")
	end,
	gravity = function()
		return require("../Icons/gravity/dist/Icons")
	end,
}

-- Upstream WindUI downloads the packs from the Icons repository at runtime.
-- The bundled packs are the fast path; this is the recovery path for a build
-- where the Icons submodule was not checked out (the pack require fails).
local FailedPacks = {}

local function FetchPack(packName)
	if type(packName) ~= "string" or not packName:match("^[%w_%-]+$") then
		return nil
	end

	local url = "https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/"
		.. packName
		.. "/dist/Icons.lua"

	local source
	local ok = pcall(function()
		if game and game.HttpGet then
			source = game:HttpGet(url)
		else
			source = game:GetService("HttpService"):GetAsync(url)
		end
	end)
	if not ok or type(source) ~= "string" then
		return nil
	end

	local chunk
	ok, chunk = pcall(loadstring, source)
	if not ok or type(chunk) ~= "function" then
		return nil
	end

	local pack
	ok, pack = pcall(chunk)
	if not ok or type(pack) ~= "table" then
		return nil
	end
	return pack
end

local Packs = setmetatable({}, {
	__index = function(self, packName)
		local Loader = PackLoaders[packName]
		if not Loader then
			return nil
		end
		if FailedPacks[packName] then
			return nil
		end

		local ok, Bundled = pcall(Loader)
		local Pack = ok and type(Bundled) == "table" and Bundled or nil
		if not Pack then
			Pack = FetchPack(packName)
		end
		if not Pack then
			FailedPacks[packName] = true
			warn(
				"[ WindUI.Icons ] Could not load icon pack '"
					.. tostring(packName)
					.. "' (bundled data missing and the Icons repository was unreachable)"
			)
			return nil
		end

		rawset(self, packName, Pack)
		return Pack
	end,
})

-- Some packs are flat maps (name -> "rbxassetid://...") and some use the
-- { Icons = ..., Spritesheets = ... } form. AddIcons merges into both.
local function NormalizePack(pack)
	if type(pack) ~= "table" then
		return pack
	end
	if pack.Icons then
		pack.Spritesheets = pack.Spritesheets or {}
		return pack
	end

	local normalized = { Icons = {}, Spritesheets = {} }
	for name, value in next, pack do
		if type(name) == "string" then
			if type(value) == "string" and value:find("rbxassetid://", 1, true) then
				normalized.Icons[name] = {
					Image = value,
					ImageRectSize = Vector2.new(0, 0),
					ImageRectPosition = Vector2.new(0, 0),
				}
				normalized.Spritesheets[value] = value
			elseif type(value) == "table" and value.Image ~= nil then
				local imageId = type(value.Image) == "number" and ("rbxassetid://" .. tostring(value.Image))
					or tostring(value.Image)
				normalized.Icons[name] = {
					Image = imageId,
					ImageRectSize = value.ImageRectSize or Vector2.new(0, 0),
					ImageRectPosition = value.ImageRectPosition or Vector2.new(0, 0),
					Parts = value.Parts,
				}
				normalized.Spritesheets[imageId] = imageId
			end
		end
	end
	return normalized
end

local IconModule = {
	IconsType = "lucide",
	New = nil,
	IconThemeTag = nil,
	Icons = Packs,
}

local function parseIconString(iconString)
	if type(iconString) == "string" then
		local splitIndex = iconString:find(":")
		if splitIndex then
			local iconType = iconString:sub(1, splitIndex - 1)
			local iconName = iconString:sub(splitIndex + 1)
			return iconType, iconName
		end
	end
	return nil, iconString
end

function IconModule.AddIcons(packName, iconsData)
	if type(packName) ~= "string" or type(iconsData) ~= "table" then
		error("AddIcons: packName must be string, iconsData must be table")
		return
	end

	local iconSet = IconModule.Icons[packName]
	if iconSet == nil then
		iconSet = {
			Icons = {},
			Spritesheets = {},
		}
		IconModule.Icons[packName] = iconSet
	else
		-- Flat packs (for example the bundled solar/lucide data) have no
		-- .Icons / .Spritesheets tables. Normalize them once so custom icons
		-- can be merged in, instead of indexing a nil table.
		iconSet = NormalizePack(iconSet)
		IconModule.Icons[packName] = iconSet
	end

	for iconName, iconValue in pairs(iconsData) do
		if type(iconValue) == "number" or (type(iconValue) == "string" and iconValue:match("^rbxassetid://")) then
			local imageId = iconValue
			if type(iconValue) == "number" then
				imageId = "rbxassetid://" .. tostring(iconValue)
			end

			iconSet.Icons[iconName] = {
				Image = imageId,
				ImageRectSize = Vector2.new(0, 0),
				ImageRectPosition = Vector2.new(0, 0),
				Parts = nil,
			}
			iconSet.Spritesheets[imageId] = imageId
		elseif type(iconValue) == "table" then
			if iconValue.Image and iconValue.ImageRectSize and iconValue.ImageRectPosition then
				local imageId = iconValue.Image
				if type(imageId) == "number" then
					imageId = "rbxassetid://" .. tostring(imageId)
				end

				iconSet.Icons[iconName] = {
					Image = imageId,
					ImageRectSize = iconValue.ImageRectSize,
					ImageRectPosition = iconValue.ImageRectPosition,
					Parts = iconValue.Parts,
				}

				if not iconSet.Spritesheets[imageId] then
					iconSet.Spritesheets[imageId] = imageId
				end
			else
				warn("AddIcons: Invalid spritesheet data format for icon '" .. iconName .. "'")
			end
		else
			warn("AddIcons: Unsupported data type for icon '" .. iconName .. "': " .. type(iconValue))
		end
	end
end

function IconModule.SetIconsType(iconType)
	IconModule.IconsType = iconType
end

function IconModule.Init(New, IconThemeTag)
	IconModule.New = New
	IconModule.IconThemeTag = IconThemeTag

	return IconModule
end

function IconModule.Icon(Icon, Type, DefaultFormat)
	DefaultFormat = DefaultFormat ~= false
	local iconType, iconName = parseIconString(Icon)

	local targetType = iconType or Type or IconModule.IconsType
	local targetName = iconName

	local iconSet = IconModule.Icons[targetType]
	local iconData = iconSet and iconSet.Icons and iconSet.Icons[targetName]

	if iconData then
		local spritesheet = iconSet.Spritesheets and iconSet.Spritesheets[tostring(iconData.Image)] or iconData.Image
		return {
			spritesheet or iconData.Image,
			iconData,
		}
	elseif
		iconSet
		and type(iconSet[targetName]) == "string"
		and string.find(iconSet[targetName], "rbxassetid://", 1, true)
	then
		return DefaultFormat
				and {
					iconSet[targetName],
					{ ImageRectSize = Vector2.new(0, 0), ImageRectPosition = Vector2.new(0, 0) },
				}
			or iconSet[targetName]
	end
	return nil
end

function IconModule.GetIcon(Icon, Type)
	return IconModule.Icon(Icon, Type, false)
end

function IconModule.Icon2(Icon, Type, DefaultFormat)
	return IconModule.Icon(Icon, Type, true)
end

function IconModule.Image(IconConfig)
	local Icon = {
		Icon = IconConfig.Icon or nil,
		Type = IconConfig.Type,
		Colors = IconConfig.Colors or { (IconModule.IconThemeTag or Color3.new(1, 1, 1)), Color3.new(1, 1, 1) },
		Size = IconConfig.Size or UDim2.new(0, 24, 0, 24),

		IconFrame = nil,
	}

	local Colors = {}

	for Index, Color in next, Icon.Colors do
		Colors[Index] = {
			ThemeTag = typeof(Color) == "string" and Color,
			Color = typeof(Color) == "Color3" and Color,
		}
	end

	local IconLabel = IconModule.Icon2(Icon.Icon, Icon.Type)
	if not IconLabel then
		-- Unknown icon or a pack that could not be loaded. Return an invisible
		-- label instead of erroring so one bad icon cannot take down a tab.
		local IconFrame
		if IconModule.New then
			IconFrame = IconModule.New("ImageLabel", {
				Size = Icon.Size,
				BackgroundTransparency = 1,
				Image = "",
				ImageTransparency = 1,
			})
		else
			IconFrame = Instance.new("ImageLabel")
			IconFrame.Size = Icon.Size
			IconFrame.BackgroundTransparency = 1
			IconFrame.Image = ""
			IconFrame.ImageTransparency = 1
		end
		Icon.IconFrame = IconFrame
		return Icon
	end
	local isrbxassetid = typeof(IconLabel) == "string" and string.find(IconLabel, "rbxassetid://")

	if IconModule.New then
		local New = IconModule.New

		local IconFrame = New("ImageLabel", {
			Size = Icon.Size,
			BackgroundTransparency = 1,
			ImageColor3 = Colors[1].Color or nil,
			ThemeTag = Colors[1].ThemeTag and {
				ImageColor3 = Colors[1].ThemeTag,
			},
			Image = isrbxassetid and IconLabel or IconLabel[1],
			ImageRectSize = isrbxassetid and nil or IconLabel[2].ImageRectSize,
			ImageRectOffset = isrbxassetid and nil or IconLabel[2].ImageRectPosition,
		})

		if not isrbxassetid and IconLabel[2].Parts then
			for Index, part in next, IconLabel[2].Parts do
				local IconPartLabel = IconModule.Icon(part, Icon.Type)

				New("ImageLabel", {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					ImageColor3 = Colors[1 + Index].Color or nil,
					ThemeTag = Colors[1 + Index].ThemeTag and {
						ImageColor3 = Colors[1 + Index].ThemeTag,
					},
					Image = IconPartLabel[1],
					ImageRectSize = IconPartLabel[2].ImageRectSize,
					ImageRectOffset = IconPartLabel[2].ImageRectPosition,
					Parent = IconFrame,
				})
			end
		end

		Icon.IconFrame = IconFrame
	else
		local IconFrame = Instance.new("ImageLabel")
		IconFrame.Size = Icon.Size
		IconFrame.BackgroundTransparency = 1
		IconFrame.ImageColor3 = Colors[1].Color
		IconFrame.Image = isrbxassetid and IconLabel or IconLabel[1]
		IconFrame.ImageRectSize = isrbxassetid and nil or IconLabel[2].ImageRectSize
		IconFrame.ImageRectOffset = isrbxassetid and nil or IconLabel[2].ImageRectPosition

		if not isrbxassetid and IconLabel[2].Parts then
			for Index, part in next, IconLabel[2].Parts do
				local IconPartLabel = IconModule.Icon(part, Icon.Type)

				local IconPart = Instance.new("ImageLabel")
				IconPart.Size = UDim2.new(1, 0, 1, 0)
				IconPart.BackgroundTransparency = 1
				IconPart.ImageColor3 = Colors[1 + Index].Color
				IconPart.Image = IconPartLabel[1]
				IconPart.ImageRectSize = IconPartLabel[2].ImageRectSize
				IconPart.ImageRectOffset = IconPartLabel[2].ImageRectPosition
				IconPart.Parent = IconFrame
			end
		end

		Icon.IconFrame = IconFrame
	end

	return Icon
end

return IconModule
