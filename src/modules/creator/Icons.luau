--04.30.26

local Types = require(script.Parent.Parent.Parent.types)
local Creator: Types.CreatorType

local IconsModule: Types.IconsModuleType = {
	Init = nil,
	GetImage = nil,
	GetIcon = nil,
	ParseIconString = nil,

	Icons = {},
	IconsType = nil,

	Blacklist = {
		"geist", -- * cuz one icon in this pack (geist) has several parts * --
		"craft", -- * just deprecated * --
	},
}

function IconsModule:Init(CreatorObj)
	Creator = CreatorObj

	local Module

	Module = require(script.Parent.Parent.Icons["Main-v2"])

	self.Icons = Module.Icons
	self.IconsType = Module.IconsType

	return self
end

function IconsModule:ParseIconString(IconString)
	if type(IconString) == "string" then
		local SplitIndex = IconString:find(":")
		if SplitIndex then
			local IconType = IconString:sub(1, SplitIndex - 1)
			local IconName = IconString:sub(SplitIndex + 1)
			return IconType, IconName
		end
	end
	return nil, IconString
end

function IconsModule:GetIcon(Config)
	if string.find(Config.Icon, "rbxasset") or string.find(Config.Icon, "rbxthumb") then
		return Config.Icon
	end
	--print(Config.Icon)
	local IconType, IconName = self:ParseIconString(Config.Icon)
	return self.Icons[IconType or self.IconsType] ~= nil and self.Icons[IconType or self.IconsType][IconName]
		or Config.Icon
end

function IconsModule:GetImage(Config)
	local Icon = self:GetIcon({ Icon = Config.Icon })

	local ImageLabel = Creator:New("ImageLabel", {
		Image = Icon,
		Name = Config.Name,
		Size = UDim2.new(0, Config.IconSize or 24, 0, Config.IconSize or 24),
		BackgroundTransparency = 1,
		ThemeTag = Config.IconThemed ~= false and {
			ImageColor3 = Config.IconTheme and (typeof(Config.IconTheme) == "string" and Config.IconTheme or nil)
				or "Foreground",
		} or nil,
		ImageColor3 = Config.IconTheme and (typeof(Config.IconTheme) == "Color3" and Config.IconTheme or nil),
		Visible = Icon and true or false,
		LayoutOrder = Config.LayoutOrder,
	}, {
		Config.Radius ~= nil and Creator:New("UICorner", {
			CornerRadius = UDim.new(0, Config.Radius),
		}) or nil,
	})

	return ImageLabel
end

return IconsModule
