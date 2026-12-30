local Creator = require(script.Parent.Parent.Parent.modules.creator)
local Types = require(script.Parent.Parent.Parent.types)

type ButtonModuleType = {
	New: (self: ButtonModuleType, Properties: Types.ActionPropertiesType) -> Types.ActionType,
	ButtonShadowColors: { [string]: string },
}

local ButtonModule: ButtonModuleType = {
	New = nil,

	ButtonShadowColors = {
		Red = "RedHalfTransparent",
		Orange = "OrangeHalfTransparent",
		Yellow = "YellowHalfTransparent",
		Green = "GreenHalfTransparent",
		Mint = "MintHalfTransparent",
		Teal = "TealHalfTransparent",
		Cyan = "CyanHalfTransparent",
		Blue = "BlueHalfTransparent",
		Indigo = "IndigoHalfTransparent",
		Purple = "PurpleHalfTransparent",
		Pink = "PinkHalfTransparent",
		Brown = "BrownHalfTransparent",
		StretchButton = "StretchButtonShadow",
		StretchButton2 = "StretchButtonShadow",
	},
}

local BorderModule = require(script.Parent.Border)

function ButtonModule:New(Properties)
	local Button: Types.ActionType = {
		Icon = Properties.Icon,
		Title = Properties.Title,

		AccentColor = Properties.AccentColor or "Blue",
		StrokeColor = Properties.StrokeColor or "Blue",
		PlaceholderColor = Properties.PlaceholderColor or "Placeholder2",
		TitleColor = Properties.TitleColor or "Foreground",
		IconColor = Properties.IconColor or "Foreground",

		IconSize = Properties.IconSize or math.round(11 * Creator.GlobalScale),

		IsCustomColors = Properties.IsCustomColors or false,

		FlatMode = Properties.FlatMode or false,

		IsBlur = Properties.IsBlur or false,

		IsTextBox = Properties.IsTextBox or false,
		IsTitleBold = Properties.IsTitleBold or false,
		IsMultiLine = Properties.IsMultiLine,
		Placeholder = Properties.Placeholder,

		FullWidth = Properties.FullWidth or false,
		FullHeight = Properties.FullHeight or false,
		AutoTitleSize = Properties.AutoTitleSize or false,
		MaxWidth = Properties.MaxWidth,

		PaddingX = Properties.PaddingX or math.round(4 * Creator.GlobalScale),

		Radius = Properties.Radius or Properties.Window.Radius - math.round(5 * Creator.GlobalScale),

		ScaleAndHighlightOnHover = Properties.ScaleAndHighlightOnHover or false,

		OnClick = Properties.OnClick,

		IconFrame = nil,
		TitleFrame = nil,
		ButtonFrame = nil,
		HighlightFrame = nil,
		HolderFrame = nil,

		HideStroke = nil,
		ShowStroke = nil,

		SetIcon = nil,
		SetTitle = nil,
		SetCustomColor = nil,
	}

	local IconSize = Button.IconSize
	local TitlePaddingLeft = math.round(3 * Creator.GlobalScale)
	local TitlePaddingRight = math.round(3 * Creator.GlobalScale)

	local Icon = Button.Icon
			and Creator.IconsModule:GetImage({
				Icon = Properties.Icon,
				IconSize = IconSize,
				IconThemed = not Button.IsCustomColors,
				IconTheme = not Button.IsCustomColors and Button.IconColor or nil,
				Name = "Icon",
			})
		or nil

	local Title = Button.Title
			and Creator:New(Button.IsTextBox and "TextBox" or "TextLabel", {
				AutomaticSize = "XY",
				Size = UDim2.new(0, 0, 0, 0),
				Text = Button.Title,
				TextSize = math.round(11 * Creator.GlobalScale),
				BackgroundTransparency = 1,
				FontFace = Button.IsTitleBold and Creator:SetFont("SemiBold") or Creator:SetFont("Medium"),
				ThemeTag = not Button.IsCustomColors and {
					TextColor3 = Button.TitleColor,
					PlaceholderColor3 = Button.IsTextBox and Button.PlaceholderColor or nil,
				} or nil,
				ClearTextOnFocus = Button.IsTextBox and not true or nil,
				MultiLine = Button.IsTextBox and Button.IsMultiLine or nil,
				PlaceholderText = Button.IsTextBox and Button.Placeholder or nil,
				TextXAlignment = (Button.IsTextBox or Button.MaxWidth) and "Left" or "Center",
				ClipsDescendants = Button.IsTextBox and true or nil,
				ShowNativeInput = Button.IsTextBox and not true or nil,
			}, {
				Creator:New("UIPadding", {
					PaddingLeft = UDim.new(0, TitlePaddingLeft),
					PaddingRight = UDim.new(0, TitlePaddingRight),
				}),
			})
		or nil

	local TestTitle
	if Properties.Library then
		TestTitle = Title:Clone()
		TestTitle.Parent = Properties.Library.ScreenGui.Calibrate
		TestTitle.TextTransparency = 1
		--TestTitle.Name = "TitleAbsoluteSize"
	end

	local Highlight = Creator:DynamicShape(Button.Radius, "Squircle", {
		Size = UDim2.new(Button.FullWidth and 1 or 0, 0, 1, 0),
		--Position = UDim2.new(0,0,0,0)
		AutomaticSize = Button.FullWidth and "None" or "X",
		--[[ThemeTag = {
				ImageColor3 = "Black",
			},]]
		--[[ImageColor3 = Button.ScaleAndHighlightOnHover and Color3.fromHex("#FFFFFF")
				or Creator.ThemeModule:GetProperty(Button.AccentColor).Transparency < 0.5 and (Creator.ColorModule:GetPerceivedBrightness(
					Creator.ThemeModule:GetProperty(Button.AccentColor).Color
				) > 0.45 and Color3.fromHex("#000000") or Color3.fromHex("#ffffff"))
				or Color3.fromHex("#ffffff"),]]
		ImageTransparency = 1, -- 0.75
		Name = "Highlight",
	}, {
		Creator:New("UIListLayout", {
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalAlignment = Button.IsTextBox and "Left" or "Center",
			Padding = UDim.new(0, 2),
		}),
		Creator:New("UIPadding", {
			PaddingLeft = UDim.new(0, Button.PaddingX),
			PaddingRight = UDim.new(0, Button.PaddingX),
		}),
		Icon,
		Title,
	})

	local Background = Creator:DynamicShape(Button.Radius, "Squircle", {
		Name = "Background",
		Size = UDim2.new(1, 0, 1, 0),
		ThemeTag = (Title and not Button.IsCustomColors) and {
			ImageColor3 = Button.AccentColor,
		} or nil,
		ImageTransparency = not Title and 1 or nil,
	})

	local Frame = Creator:DynamicShape(Button.Radius, "Squircle", {
		Size = UDim2.new(Button.FullWidth and 1 or 0, 0, 1, 0),
		--Position = UDim2.new(0,0,0,0)
		AutomaticSize = Button.FullWidth and "None" or "X",
		--[[ThemeTag = (Title and not Button.IsCustomColors) and {
			ImageColor3 = Button.AccentColor,
		} or nil,]]
		--ImageTransparency = not Title and 1 or nil,
		ImageTransparency = 1,
		Name = "Button",
		AnchorPoint = Button.ScaleAndHighlightOnHover and Vector2.new(0.5, 0.5) or nil,
		Position = Button.ScaleAndHighlightOnHover and UDim2.fromScale(0.5, 0.5) or nil,
	}, {
		Button.ScaleAndHighlightOnHover and Creator:New("UIScale", {
			Scale = 1, -- 1.18
		}) or nil,
		Creator:New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = not Button.IsCustomColors and {
				BackgroundColor3 = Button.AccentColor,
			} or nil,
			Visible = not Title and true or false,
		}, {
			Creator:New("UICorner", {
				CornerRadius = UDim.new(0, Button.Radius),
			}),
		}),

		Background,
		Highlight,
	}, true)

	local Holder = Creator:New("Frame", {
		Size = UDim2.new(Button.FullWidth and 1 or 0, 0, 1, 0),
		BackgroundTransparency = 1,
		Parent = Properties.Parent,
	}, {
		Button.IsBlur and Creator:New("Frame", {
			Name = "Blur",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			Creator:New("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}),
			Creator:New("UIBlur", {
				Strength = "Medium",
			}),
		}) or nil,

		Button.MaxWidth and Creator:New("UISizeConstraint", {
			MaxSize = Vector2.new(Button.MaxWidth, math.huge),
		}) or nil,
		Frame,

		--[[Creator:DynamicShape(Radius, "SquircleH-BorderWhite", {
			Size = UDim2.new(1, 0, 1, 0),
			ImageTransparency = 0.85,
			Name = "BorderWhite",
			Visible = not Button.FlatMode and not Properties.Window.IsFlat,
			ThemeTag = {
				ImageColor3 = "GlassWhiteBorder",
			},
		}, {
			Creator:DynamicShape(Radius, "SquircleH-BorderBlack", {
				Size = UDim2.new(1, 1, 1, 1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				ImageTransparency = 0.35,
				Name = "BorderBlack",
				ThemeTag = {
					ImageColor3 = "GlassBlackBorder",
				},
			}),
			Creator:New("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Name = "Shadow",
				Visible = Radius ~= 0,
			}, {
				Creator:New("UICorner", {
					CornerRadius = UDim.new(0, Radius),
				}),
				Creator:New("UIShadow", {
					BlurRadius = UDim.new(0, 4),
					Transparency = 1,
					ThemeTag = {
						Color = not Button.IsCustomColors and self.ButtonShadowColors[Button.AccentColor] or nil,
					},
				}),
			}),
		}),]]

		Creator:New("Frame", {
			Name = "Stroke",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			Creator:New("UICorner", {
				CornerRadius = UDim.new(0, Button.Radius),
			}),
			Creator:New("UIStroke", {
				Thickness = 0,
				ThemeTag = {
					Color = Button.StrokeColor,
				},
			}),
		}),
	})

	if (not Button.FlatMode and not Properties.Window.IsFlat) and Creator.EditableSupported then
		BorderModule:New({
			IsSlice = true,
			IsChange = true,
			IsShadow = true,
			Parent = Holder,
			IsWhiteBorder = (Creator.ThemeModule:GetProperty(Button.AccentColor).Transparency ~= 0),
			ShadowColor = not Button.IsCustomColors and self.ButtonShadowColors[Button.AccentColor]
				or "StretchButtonShadow",
		})
	end

	Button.IconFrame = Icon --
	Button.TitleFrame = Title
	Button.HolderFrame = Holder
	Button.ButtonFrame = Frame
	Button.HighlightFrame = Highlight

	local function ResetSize()
		if Frame:FindFirstChild("UIScale") and Frame.UIScale.Scale ~= 1 then
			return
		end
		if Button.FullWidth then
			return
		end

		local AllSize = UDim2.new(
			0,
			Title and (Highlight.UIListLayout.AbsoluteContentSize.X / Creator.UIScale) + (Button.PaddingX * 2)
				or Frame.AbsoluteSize.Y / Creator.UIScale,
			Button.FullHeight and 1 or 0,
			not Button.FullHeight and Holder.AbsoluteSize.Y / Creator.UIScale or 0
		)

		Holder.Size = AllSize

		if not Title then
			Frame.Size = UDim2.new(0, Holder.AbsoluteSize.Y / Creator.UIScale, 1, 0)
		end

		if Button.IsTextBox or Button.MaxWidth then
			if TestTitle then
				TestTitle.Text = Title.Text
				TestTitle.AutomaticSize = "None"
			end

			if not Button.IsTextBox then
				Title.TextTruncate = "AtEnd"

				Frame.AutomaticSize = "None"
				Frame.Size = AllSize
				Highlight.AutomaticSize = "None"
				Highlight.Size = AllSize
			end

			Title.AutomaticSize = "None"
			Title.Size = UDim2.new(
				0,
				math.min(
					((Button.MaxWidth or 0) - (Button.PaddingX * 2) - (Icon and IconSize + 2 or 0)),
					(TestTitle and TestTitle.TextBounds.X or Title.TextBounds.X) / Creator.UIScale
						+ (TitlePaddingLeft + TitlePaddingRight)
				),
				1,
				0
			)

			--print(TestTitle.TextBounds.X)
		end
	end

	local function ResetTitleSize()
		Title.AutomaticSize = "None"
		Title.Size = UDim2.new(1, Icon and -IconSize - (1 * Creator.GlobalScale) or 0, 1, 0)
	end

	Creator:AddSignal(Frame:GetPropertyChangedSignal("AbsoluteSize"), ResetSize)
	if Title then
		--[[if TestTitle then
			Creator:AddSignal(TestTitle:GetPropertyChangedSignal("TextBounds"), ResetSize)
		end]]

		Creator:AddSignal(Title:GetPropertyChangedSignal("TextBounds"), ResetSize)
		Creator:AddSignal(Title:GetPropertyChangedSignal("Text"), ResetSize)
	else
		Highlight.UIListLayout.HorizontalAlignment = "Center"
		Highlight.AutomaticSize = "None"
		Highlight.Size = UDim2.new(1, 0, 1, 0)
		Frame.AutomaticSize = "None"
	end
	ResetSize()
	if Button.AutoTitleSize and Title then
		Creator:AddSignal(Title:GetPropertyChangedSignal("AbsoluteSize"), ResetTitleSize)
		ResetTitleSize()
	end

	--

	function Button:ShowStroke(Color)
		if Color then
			local StrokeColor = Creator.ThemeModule:SetThemeTag(Holder.Stroke.UIStroke, "Color", Color)

			Holder.Stroke.UIStroke.Color = StrokeColor.Color
			Holder.Stroke.UIStroke.Transparency = StrokeColor.Transparency
		end

		Creator.TweenModule
			:Tween(Holder.Stroke.UIStroke, 0.29, { Thickness = 2 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			:Play()

		return self
	end

	function Button:HideStroke()
		Creator.TweenModule
			:Tween(Holder.Stroke.UIStroke, 0.34, { Thickness = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			:Play()

		return self
	end

	function Button:SetIcon(NewIcon)
		if Title then
			Icon.Image = Creator.IconsModule:GetIcon({ Icon = NewIcon })
		else
			Creator.TweenModule
				:Tween(Icon, 0.16, { Size = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				:Play()

			task.spawn(function()
				task.wait(0.16)

				Icon.Image = Creator.IconsModule:GetIcon({ Icon = NewIcon })

				Creator.TweenModule:CustomTween(Icon, 0.45, { Size = UDim2.new(0, IconSize, 0, IconSize) }, "Spring")
			end)
		end

		return self
	end

	function Button:SetCustomColor(Color, Transparency, IconColor, TextColor)
		if not self.IsCustomColors then
			return self
		end

		if Color then
			Background.ImageColor3 = Color
		end
		if Transparency then
			Background.ImageTransparency = Transparency
		end

		if IconColor and Icon then
			Icon.ImageColor3 = IconColor
		end
		if TextColor and Title then
			Title.TextColor3 = TextColor
		end

		return self
	end

	function Button:SetTitle(NewTitle)
		self.Title = NewTitle

		if Title then
			Title.Text = NewTitle
		end

		return self
	end

	-- hold

	do
		local IsHolding = false
		local HoldInput
		--local CurrentFingerInput = nil
		local IsAllowed = false

		Creator:AddSignal(Frame.InputBegan, function(Input: InputObject)
			if Creator:IsInputClick(Input) and not Creator:IsInputExist(Input) and not HoldInput then
				--Creator.CurrentInput = HoldInput

				HoldInput = Creator:AddInput(Input)
				--print(HoldInput)
				IsHolding = true
				IsAllowed = true
			end

			if Creator:IsInputMove(Input) and not Creator:IsInputExist(Input) then
				if not Button.IsTextBox then
					Highlight.ImageColor3 = Button.ScaleAndHighlightOnHover and Color3.fromHex("#FFFFFF")
						or Creator.ThemeModule:GetProperty(Button.AccentColor).Transparency < 0.5 and (Creator.ColorModule:GetPerceivedBrightness(
							Creator.ThemeModule:GetProperty(Button.AccentColor).Color
						) > 0.45 and Color3.fromHex("#000000") or Color3.fromHex("#ffffff"))
						or Creator.ThemeModule:GetProperty("Hover").Color
					Creator.TweenModule:Tween(Highlight, 0.09, { ImageTransparency = 0.94 }):Play()
				end
				if Button.ScaleAndHighlightOnHover then
					Creator.TweenModule:CustomTween(Frame.UIScale, 0.44, { Scale = 1.18 }, "Spring")
				end
			end
		end)

		Creator:AddSignal(Creator.Services.UserInputService.InputEnded, function(Input: InputObject)
			--print(Creator:IsInputClick(Input))
			--print(Creator:IsInputExist(Input))
			--print(Creator:CompareInputs(HoldInput, Input))
			if
				Creator:IsInputClick(Input)
				and Creator:IsInputExist(Input)
				and Creator:CompareInputs(HoldInput, Input)
			then
				if not IsHolding then
					return
				end

				--Creator.CurrentInput = nil
				HoldInput = Creator:RemoveInput(Input)

				IsHolding = false
			end
		end)
		Creator:AddSignal(Frame.InputEnded, function(Input: InputObject)
			if Creator:IsInputMove(Input) then
				if not Button.IsTextBox then
					local IsHighlight, _Result = pcall(function()
						return Highlight
					end)
					if IsHighlight then
						Creator.TweenModule:Tween(Highlight, 0.14, { ImageTransparency = 1 }):Play()
					end
				end
				if Button.ScaleAndHighlightOnHover then
					Creator.TweenModule
						:Tween(Frame.UIScale, 0.5, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
						:Play()
				end
			end
		end)

		if Button.OnClick then
			Creator:AddSignal(Frame.MouseButton1Click, function()
				if IsAllowed then
					Button.OnClick(Button)
					IsAllowed = false
				end
			end)
		end
	end

	return Button
end

return ButtonModule
