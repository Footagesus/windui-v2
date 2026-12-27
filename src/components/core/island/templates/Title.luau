--[[ template example ]]

local Types = require(script.Parent.Parent.Parent.Parent.Parent.types) -- optional
local Creator = require(script.Parent.Parent.Parent.Parent.Parent.modules.creator)

-- optional
type TitleTemplateType = {
	New: Types.IslandTemplateTitleFunc<TitleTemplateType>,
}

local TitleTemplate: TitleTemplateType = {
	New = nil,
}

function TitleTemplate:New(Properties) -- `:New(Properties)` is important
	--

	local IconSize = Properties.IconSize or 29
	local SubIconSize = Properties.SubIconSize or 19

	-- title?
	local Title = Properties.Title
			and Creator:New("TextLabel", {
				Text = Properties.Title,
				Size = UDim2.new(Properties.TitleDirection == "Horizontal" and 0 or 1, 0, 0, 0),
				AutomaticSize = Properties.TitleDirection == "Horizontal" and "XY" or "Y",
				BackgroundTransparency = 1,
				ThemeTag = {
					TextColor3 = Properties.TitleColor or "IslandTitle",
				},
				FontFace = Creator:SetFont(Properties.TitleWeight or "Medium"),
				TextSize = Properties.TitleSize or 18,
				TextXAlignment = Properties.HorizontalAlignment or "Left",
				Name = "Title",
				--TextWrapped = true,
			})
		or nil

	--content?
	local Content = Properties.Content
			and Creator:New("TextLabel", {
				Text = Properties.Content,
				Size = UDim2.new(Properties.TitleDirection == "Horizontal" and 0 or 1, 0, 0, 0),
				AutomaticSize = Properties.TitleDirection == "Horizontal" and "XY" or "Y",
				BackgroundTransparency = 1,
				ThemeTag = {
					TextColor3 = Properties.ContentColor or "IslandContent",
				},
				FontFace = Creator:SetFont(Properties.ContentWeight or "Regular"),
				TextSize = Properties.ContentSize or 14,
				TextXAlignment = Properties.HorizontalAlignment or "Left",
				Name = "Content",
				--TextWrapped = true,
			})
		or nil

	--icon?
	local Icon = Properties.Icon
			and Creator.IconsModule:GetImage({
				Icon = Properties.Icon,
				IconSize = IconSize,
				IconTheme = Properties.IconColor or "IslandIcon",
				Radius = 8,
			})
		or nil
	if Icon then
		Icon.AnchorPoint = Vector2.new(0.5, 0.5)
		Icon.Position = UDim2.new(0.5, 0, 0.5, 0)
	end
	local Icon2 = Properties.SubIcon
			and Creator.IconsModule:GetImage({
				Icon = Properties.SubIcon,
				IconSize = SubIconSize,
				IconTheme = Properties.SubIconColor or "IslandIcon",
				Radius = 8,
			})
		or nil
	if Icon2 then
		Icon2.AnchorPoint = Vector2.new(0.5, 0.5)
		Icon2.Position = UDim2.new(0.5, 0, 0.5, 0)
	end

	local Frame = Creator:New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		Creator:New("UIListLayout", {
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalAlignment = Properties.HorizontalAlignment or "Left",
			Padding = UDim.new(0, -(66 - IconSize) / 2),
		}),
		Icon and Creator:New("Frame", {
			Size = UDim2.new(0, 66, 0, 66),
			BackgroundTransparency = 1,
			--[[AnchorPoint = Vector2.new(
				(Title or Content) and 0 or (Properties.HorizontalAlignment == "Right" and 1 or 0),
				0
			),
			Position = UDim2.new(
				(Title or Content) and 0 or (Properties.HorizontalAlignment == "Right" and 1 or 0),
				0,
				0,
				0
			),]]
			LayoutOrder = Properties.IconAlign == "Right" and 9999 or 0,
			Name = "Icon",
		}, {
			Icon,
			Icon2 and Creator:DynamicShape(999, "Squircle", {
				Size = UDim2.new(0, SubIconSize + 6, 0, SubIconSize + 6),
				Position = UDim2.new(0.5, IconSize / 2, 0.5, IconSize / 2),
				AnchorPoint = Vector2.new(0.5, 0.5),
				ThemeTag = {
					ImageColor3 = "Island",
				},
			}, {
				Icon2,
			}) or nil,
		}) or nil,
		(Title or Content) and Creator:New("Frame", {
			Size = UDim2.new(0, 0, 0, 66),
			AutomaticSize = "XY",
			BackgroundTransparency = 1,
			--[[AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),]]
			Name = "Title",
		}, {
			Title,
			Content,
			Creator:New("UIListLayout", {
				FillDirection = Properties.TitleDirection or "Vertical",
				VerticalAlignment = Properties.VerticalAlignment or "Center",
				HorizontalAlignment = Properties.TextAlign or "Left",
				Padding = UDim.new(0, 2),
			}),
			Creator:New("UIPadding", {
				PaddingTop = UDim.new(0, 12),
				PaddingLeft = UDim.new(0, Properties.TitlePaddingX or 12),
				PaddingRight = UDim.new(0, Properties.TitlePaddingX or 12),
				PaddingBottom = UDim.new(0, 12),
			}),
		}) or nil,
	})

	if Properties.OnFrame then
		Properties.OnFrame(Frame)
	end

	return Frame
end

return TitleTemplate
