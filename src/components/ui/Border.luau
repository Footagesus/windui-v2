local Creator = require(script.Parent.Parent.Parent.modules.creator)

local BorderModule = {}

function BorderModule:New(Properties)
	local Border = {
		Shadow = Properties.IsShadow and Creator:New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Name = "Shadow",
			--Visible = Radius ~= 0,
		}, {
			Creator:New("UICorner", {
				CornerRadius = UDim.new(0, Properties.Radius or 999),
			}),
			Creator:New("UIShadow", {
				BlurRadius = UDim.new(0, 7),
				ShowBehindParent = false,
				--Transparency = 1,
				ThemeTag = {
					Color = Properties.ShadowColor or "Shadow",
				},
			}),
		}) or nil,
		BlackShade = Creator:DynamicShape(Properties.Radius or 999, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			ImageColor3 = Color3.fromHex("#000000"),
			ImageTransparency = Properties.IsTransparent and 1 or 1 - 0.22,
			Name = "BlackShade",
		}, {
			Creator:New("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromHex("#000000")),
					ColorSequenceKeypoint.new(0.5, Color3.fromHex("#000000")),
					ColorSequenceKeypoint.new(1, Color3.fromHex("#000000")),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.78),
					NumberSequenceKeypoint.new(0.5, 1),
					NumberSequenceKeypoint.new(1, 1),
				}),
				Rotation = 90,
			}),
		}, nil, Properties.IsSlice or false, nil, Properties.Size, Properties.IsChange or false),
		WhiteShade = Creator:DynamicShape(Properties.Radius or 999, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			ImageColor3 = Color3.fromHex("#ffffff"),
			ImageTransparency = Properties.IsTransparent and 1 or 0.87,
			Name = "WhiteShade",
		}, {
			Creator:New("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromHex("#ffffff")),
					ColorSequenceKeypoint.new(0.28, Color3.fromHex("#ffffff")),
					ColorSequenceKeypoint.new(0.5, Color3.fromHex("#ffffff")),
					ColorSequenceKeypoint.new(0.72, Color3.fromHex("#ffffff")),
					ColorSequenceKeypoint.new(1, Color3.fromHex("#ffffff")),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.86),
					NumberSequenceKeypoint.new(0.28, 0.92),
					NumberSequenceKeypoint.new(0.5, 1),
					NumberSequenceKeypoint.new(0.72, 0.92),
					NumberSequenceKeypoint.new(1, 0.86),
				}),
				Rotation = 90,
			}),
		}, nil, Properties.IsSlice or false, nil, Properties.Size, Properties.IsChange or false),
		WhiteBorder = Creator:DynamicShape(Properties.Radius or 999, "SquircleStroke_Inner_0.77", {
			Name = "WhiteBorder",
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = Properties.IsTransparent and "GlassWhiteBorderTransparent" or "GlassWhiteBorder",
			},
			Visible = Properties.IsWhiteBorder,
		}, {
			Creator:New("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromHex("#ffffff")),
					ColorSequenceKeypoint.new(0.25, Color3.fromHex("#ffffff")),
					ColorSequenceKeypoint.new(0.5, Color3.fromHex("#ffffff")),
					ColorSequenceKeypoint.new(0.75, Color3.fromHex("#ffffff")),
					ColorSequenceKeypoint.new(1, Color3.fromHex("#ffffff")),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.25, 1 - 0.18),
					NumberSequenceKeypoint.new(0.5, 1),
					NumberSequenceKeypoint.new(0.75, 1 - 0.18),
					NumberSequenceKeypoint.new(1, 0),
				}),
				Rotation = 90,
			}),
		}, nil, Properties.IsSlice or false, nil, Properties.Size, Properties.IsChange or false),
		BlackBorder = Creator:DynamicShape(Properties.Radius or 999, "SquircleStroke_Outer_0.74", {
			Name = "BlackBorder",
			Size = Properties.Size and UDim2.new(
				((Properties.Size.X + 0.77 + 0.8) / Properties.Size.X),
				0,
				((Properties.Size.Y + 0.77 + 0.8) / Properties.Size.Y),
				0
			) or UDim2.new(1, 1, 1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			--ImageColor3 = Color3.fromHex("#000000"),
			--ImageTransparency = 1 - 0.3,
			ThemeTag = {
				ImageColor3 = Properties.IsTransparent and "GlassBlackBorderTransparent" or "GlassBlackBorder",
			},
		}, {
			Creator:New("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromHex("#ffffff")),
					ColorSequenceKeypoint.new(0.5, Color3.fromHex("#ffffff")),
					ColorSequenceKeypoint.new(1, Color3.fromHex("#ffffff")),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.65),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(1, 0.65),
				}),
				Rotation = 90,
			}),
		}, nil, Properties.IsSlice or false, nil, Properties.Size, Properties.IsChange or false),
	}

	local Holder = Creator:New("Frame", {
		Name = "Border",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Parent = Properties.Parent,
	}, {
		Border.Shadow,
		Border.BlackShade,
		Border.WhiteShade,
		Border.WhiteBorder,
		Border.BlackBorder,
	})

	Border.Holder = Holder

	return Border
end

return BorderModule
