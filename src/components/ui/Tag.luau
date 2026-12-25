local Creator = require(script.Parent.Parent.Parent.modules.creator)
local Types = require(script.Parent.Parent.Parent.types)

type TagModuleType = {
	New: (self: TagModuleType, Properties: Types.TagPropertiesType) -> Types.TagType,
}

local TagModule: TagModuleType = {
	New = nil,
}

function TagModule:New(Properties)
	local Tag: Types.TagType = {
		Title = Properties.Title or "Tag",
		Icon = Properties.Icon,

		IconSize = Properties.IconSize or 14,

		Radius = Properties.Radius or Properties.Window.Radius,
		Height = 22,

		AccentColor = Properties.AccentColor or "TagAccent",
		TitleColor = Properties.TitleColor or "TagTitle",
		IconColor = Properties.IconColor or "TagIcon",

		SetTitle = nil,
		SetIcon = nil,

		SetAccentColor = nil,
		SetTitleColor = nil,
		SetIconColor = nil,

		Hide = nil,
		Show = nil,

		TagFrame = nil,
		IconFrame = nil,
		TitleFrame = nil,
	}

	local Title = Creator:New("TextLabel", {
		Text = Tag.Title,
		TextSize = 13,
		BackgroundTransparency = 1,
		FontFace = Creator:SetFont("Medium"),
		AutomaticSize = "XY",
		ThemeTag = {
			TextColor3 = Tag.TitleColor,
		},
	})

	local Frame = Creator:DynamicShape(Tag.Radius, "Squircle", {
		Size = UDim2.new(0, Tag.Height * 1.5, 0, Tag.Height),
		AutomaticSize = "X",
		ThemeTag = {
			ImageColor3 = Tag.AccentColor,
		},
		Parent = Properties.Parent,
	}, {
		Title,
		Creator:New("UIListLayout", {
			FillDirection = "Horizontal",
			HorizontalAlignment = "Center",
			VerticalAlignment = "Center",
			Padding = UDim.new(0, 3.5 * Creator.GlobalScale),
		}),
		Creator:New("UIPadding", {
			PaddingLeft = UDim.new(0, 5 * Creator.GlobalScale),
			PaddingRight = UDim.new(0, 5 * Creator.GlobalScale),
		}),
	})

	Tag.TitleFrame = Title
	Tag.TagFrame = Frame

	function Tag:SetAccentColor(NewColor)
		if NewColor then
			self.AccentColor = NewColor

			local NewAccentColor = Creator.ThemeModule:SetThemeTag(Frame, "ImageColor3", NewColor)
			Frame.ImageColor3 = NewAccentColor.Color
			Frame.ImageTransparency = NewAccentColor.Transparency
		end

		return self
	end

	function Tag:SetTitleColor(NewColor)
		if NewColor then
			self.TitleColor = NewColor

			local NewAccentColor = Creator.ThemeModule:SetThemeTag(Title, "TextColor3", NewColor)
			Title.TextColor3 = NewAccentColor.Color
			Title.TextTransparency = NewAccentColor.Transparency
		end

		return self
	end

	function Tag:SetIconColor(NewColor)
		if NewColor then
			self.IconColor = NewColor

			if self.IconFrame then
				local NewAccentColor = Creator.ThemeModule:SetThemeTag(self.IconFrame, "ImageColor3", NewColor)
				self.IconFrame.ImageColor3 = NewAccentColor.Color
				self.IconFrame.ImageTransparency = NewAccentColor.Transparency
			end
		end

		return self
	end

	function Tag:SetTitle(NewTitle)
		if not NewTitle then
			return self
		end

		self.Title = NewTitle
		Title.Text = NewTitle

		return self
	end

	function Tag:SetIcon(NewIcon)
		if not NewIcon then
			if self.IconFrame then
				self.IconFrame:Destroy()
			end
			self.IconFrame = nil
		else
			self.IconFrame = Creator.IconsModule:GetImage({
				Icon = NewIcon,
				IconSize = Tag.IconSize,
				IconTheme = Tag.IconColor,
				LayoutOrder = -99,
			})
			self.IconFrame.Parent = Frame
		end

		self.Icon = NewIcon

		return self
	end

	if Tag.Icon then
		Tag:SetIcon(Tag.Icon)
	end

	function Tag:Show()
		Frame.Visible = true
		return self
	end
	function Tag:Hide()
		Frame.Visible = false
		return self
	end

	return Tag
end

return TagModule
