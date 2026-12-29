local Creator = require(script.Parent.Parent.Parent.modules.creator)
local Types = require(script.Parent.Parent.Parent.types)

type SliderModuleType = {
	New: (self: SliderModuleType, Properties: Types.SliderComponentPropertiesType) -> Types.SliderComponentType,
}

local SliderModule: SliderModuleType = {
	New = nil,
}

local BorderModule = require(script.Parent.Border)
local TooltipModule = require(script.Parent.Tooltip)
local RefractionModule = require(script.Parent.Parent.Parent.modules.refraction)

function GetValuePos(Current, Min, Max)
	return (Current - Min) / (Max - Min)
end

local function RoundToStep(Value, Min, Step)
	local Result = Min + math.round((Value - Min) / Step) * Step

	local Decimals = 0
	local ScaledStep = Step
	while math.abs(ScaledStep - math.round(ScaledStep)) > 1e-9 and Decimals < 10 do
		ScaledStep *= 10
		Decimals += 1
	end

	local Multiplier = 10 ^ Decimals

	return math.round(Result * Multiplier) / Multiplier
end

function SliderModule:New(Properties)
	local Slider: Types.SliderComponentType = {
		AccentColor = Properties.AccentColor or "SliderAccent",
		SecondaryColor = Properties.SecondaryColor or "SliderSecondary",
		BarColor = Properties.BarColor or "SliderBar",
		LabelColor = Properties.LabelColor or "Placeholder",
		LabelOnBarColor = Properties.LabelOnBarColor or "Black",
		TooltipAccentColor = Properties.TooltipAccentColor or (Properties.AccentColor or "SliderAccent"),
		TooltipTitleColor = Properties.TooltipTitleColor or (Properties.AccentColor or "Foreground"),

		IsNoAnim = Properties.IsNoAnim or false,

		Width = Properties.Width or (Properties.FullWidth and UDim.new(1, 0) or UDim.new(0, 200)),
		IsLabel = Properties.IsLabel or false,
		IsLabelOnBar = Properties.IsLabelOnBar or false,
		IsTooltip = Properties.IsTooltip or false,
		IsTooltipOnBottom = Properties.IsTooltipOnBottom or false,

		AutoSensitivity = Properties.AutoSensitivity ~= false,

		IsBar = Properties.IsBar ~= false,
		BarSize = Properties.BarSize or (not Properties.Window.IsFlat and Vector2.new(
			math.round(20.8 * Creator.GlobalScale),
			math.round(13 * Creator.GlobalScale)
		) or Vector2.new(math.round(13 * Creator.GlobalScale), math.round(13 * Creator.GlobalScale))),

		Set = nil,
		SetMin = nil,
		SetMax = nil,

		Value = Properties.Value or 50,
		Min = Properties.Min or 0,
		Max = Properties.Max or 100,
		Step = Properties.Step or 1,

		Thickness = Properties.Thickness or math.round(3.5 * Creator.GlobalScale),

		OnChange = Properties.OnChange,

		HolderFrame = nil,
		BarFrame = nil,
		LineFrame = nil,
	}

	local BarSize = UDim2.new(0, Slider.BarSize.X, 0, Slider.BarSize.Y)

	Slider.Value = math.clamp(RoundToStep(Slider.Value, Slider.Min, Slider.Step), Slider.Min, Slider.Max)
	local BarXPos = GetValuePos(Slider.Value, Slider.Min, Slider.Max)

	local IsScaleByMouseXMove = false -- when max-min > line.size.x

	local BarAbsoluteXPos = BarXPos

	local CurrentTweenTime = 0.45

	local TextBox = Creator:New(Slider.IsBar and (Slider.IsLabelOnBar and "TextLabel" or "TextBox") or "TextLabel", {
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = "X",
		Text = Slider.Value,
		TextSize = Slider.IsLabelOnBar and math.round(9.5 * Creator.GlobalScale)
			or math.round(11 * Creator.GlobalScale),
		FontFace = Slider.IsLabelOnBar and Creator:SetFont("SemiBold") or Creator:SetFont("Medium"),
		BackgroundTransparency = 1,
		TextXAlignment = "Right",
		TextYAlignment = "Center",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Visible = (Slider.IsLabelOnBar and true or Slider.IsLabel),
		ThemeTag = {
			TextColor3 = Slider.IsLabelOnBar and Slider.LabelOnBarColor or Slider.LabelColor,
		},
		ZIndex = 9999,
		Name = "Value",
	})
	--[[
	local Image = "rbxassetid://80511667997387"
	if Properties.Window.IsFlat or Properties.Window.Radius == 0 then
		Image = "rbxassetid://115599020983301"
	end
	]]

	local BarBackground = Creator:DynamicShape(999, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		Name = "Background",
		ThemeTag = {
			ImageColor3 = Slider.BarColor,
		},
		ZIndex = 999,
	}, nil, nil, false, nil, Vector2.new(BarSize.X.Offset, BarSize.Y.Offset), false)

	local Bar = Creator:DynamicShape(999, "Squircle", {
		Size = BarSize,
		--Image = Image,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(BarXPos, 0, 0.5, 0),
		Name = "Bar",
		--ImageTransparency = 0, -- 0.88
		ImageTransparency = 1,
		ZIndex = 999999,
	}, {
		Creator:New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Creator:New("UIShadow", {
			ThemeTag = {
				Color = "StretchButtonShadow",
			},
			BlurRadius = UDim.new(0, 14),
			Offset = UDim2.new(0, 0, 0, 3),
			ShowBehindParent = false,
		}),
		Creator:New("UIScale", {
			Scale = 1, --1.67
		}),
		Creator:DynamicShape(999, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			ThemeTag = {
				ImageColor3 = "Element",
			},
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Name = "GlassSSBackground",
			ImageTransparency = 0,
			Visible = Properties.Window.IsRefraction,
		}, nil, nil, false, nil, Vector2.new(BarSize.X.Offset, BarSize.Y.Offset), false),
		Creator:New("ImageLabel", {
			Name = "Refraction",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Visible = Properties.Window.IsRefraction,
		}),
		--BarBorder,
		Creator:New("Frame", {
			Size = UDim2.new(0, 0, 0, 0),
			Position = UDim2.new(
				0.5,
				0,
				Slider.IsTooltipOnBottom and 1 or 0,
				12 * (Slider.IsTooltipOnBottom and 1 or -1)
			),
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundTransparency = 1,
			Name = "TooltipHolder",
		}),
		BarBackground,
		Slider.IsLabelOnBar and TextBox or nil,
	}, nil, false, nil, Vector2.new(BarSize.X.Offset, BarSize.Y.Offset), false)

	local BarBorder = not Properties.Window.IsFlat
			and Creator.EditableSupported
			and BorderModule:New({
				IsSlice = false,
				IsChange = false,
				Size = Vector2.new(BarSize.X.Offset * 1.67, BarSize.Y.Offset * 1.67),
				IsTransparent = true,
				Parent = Bar,
			})
		or nil

	local Tooltip
	if Slider.IsTooltip then
		Tooltip = TooltipModule:New({
			Title = Slider.Value,
			Radius = Properties.Window.Radius ~= 0 and 999 or 0,
			Height = 28,
			MinWidth = 28 * 1.5,
			AccentColor = Slider.TooltipAccentColor,
			TitleColor = Slider.TooltipTitleColor,
			Scale = Properties.Window.IsFlat and 1 or 0.8,
			Parent = Bar:FindFirstChild("TooltipHolder"),
		})
		Tooltip.HolderFrame.Position = UDim2.new(0.5, 0, 0, 0)
		if Slider.IsTooltipOnBottom then
			Tooltip.TooltipFrame.Parent.CartoucheHolder.LayoutOrder = -999
			Tooltip.TooltipFrame.Parent.CartoucheHolder.Cartouche.Rotation = 180
			Tooltip.HolderFrame.AnchorPoint = Vector2.new(0.5, 0)
		end
	end

	local AccentLine = Creator:DynamicShape(Properties.Window.Radius, "Squircle", {
		Size = UDim2.new(BarXPos, math.round(Slider.Thickness * 2), 1, 0),
		Position = UDim2.new(0, -math.round(Slider.Thickness * 2), 0, 0),
		ThemeTag = {
			ImageColor3 = Slider.AccentColor,
		},
		--ZIndex = 99,
	}, {})

	local Line = Creator:DynamicShape(Properties.Window.Radius, "Squircle", {
		Size = UDim2.new(Slider.Width.Scale, Slider.Width.Offset, 0, Slider.Thickness),
		ThemeTag = {
			ImageColor3 = Slider.SecondaryColor,
		},
		Name = "Line",
		ZIndex = 10,
	}, {
		Creator:New("CanvasGroup", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			ZIndex = 1,
		}, {
			Creator:New("UICorner", {
				CornerRadius = UDim.new(0, Properties.Window.Radius),
			}),
			AccentLine,
		}),
		Creator:New("Frame", {
			Size = UDim2.new(
				1,
				Slider.Thickness > BarSize.Height.Offset
						and (-BarSize.Width.Offset - (Slider.Thickness - BarSize.Height.Offset))
					or -Slider.Thickness,
				0,
				0
			),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Name = "Content",
			ZIndex = 2,
		}, {}),
		Creator:New("Frame", {
			Size = UDim2.new(
				1,
				(
					-BarSize.Width.Offset
					- (Slider.Thickness > BarSize.Height.Offset and Slider.Thickness - BarSize.Height.Offset or 0)
				),
				0,
				math.round(16 * Creator.GlobalScale)
			),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Name = "BarHolder",
			ZIndex = 10,
		}, {
			Slider.IsBar and Bar or nil,
		}),
	})

	local Scene
	local SceneLine
	local SceneAccentLine
	SceneLine = Creator:DynamicShape(999, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		ThemeTag = {
			ImageColor3 = Slider.SecondaryColor,
		},
		Name = "Line",
	}, {
		Creator:New("Frame", {
			Size = UDim2.new(
				1,
				Slider.Thickness > BarSize.Height.Offset
						and (-BarSize.Width.Offset - (Slider.Thickness - BarSize.Height.Offset))
					or -Slider.Thickness,
				0,
				0
			),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Name = "Content",
		}, {}),
	})
	SceneAccentLine = Creator:DynamicShape(Properties.Window.Radius, "Squircle", {
		Size = UDim2.new(BarXPos, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		ThemeTag = {
			ImageColor3 = Slider.AccentColor,
		},
		Name = "AccentLine",
	})
	Scene = Creator:New("Frame", {
		Size = UDim2.new(0, Line.AbsoluteSize.X / Creator.UIScale, 0, Slider.Thickness),
		BackgroundTransparency = 1,
		Visible = false,
	}, {

		SceneLine,
		SceneAccentLine,
		Creator:New("Frame", {
			Size = UDim2.new(
				1,
				(
					-BarSize.Width.Offset
					- (Slider.Thickness > BarSize.Height.Offset and Slider.Thickness - BarSize.Height.Offset or 0)
				),
				0,
				math.round(16 * Creator.GlobalScale)
			),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Name = "BarHolder",
		}, {
			Creator:New("Frame", {
				Size = UDim2.new(0, BarSize.X.Offset * 1.67, 0, BarSize.Y.Offset * 1.67),
				BackgroundTransparency = 1,
				Position = UDim2.new(BarXPos, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Name = "Bar",
			}),
		}),
	})

	Creator:AddSignal(Line:GetPropertyChangedSignal("AbsoluteSize"), function(...)
		Scene.Size = UDim2.new(0, Line.AbsoluteSize.X / Creator.UIScale, 0, Slider.Thickness)
	end)

	local Holder = Creator:New("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = "X",
		Parent = Properties.Parent,
		BackgroundTransparency = 1,
	}, {

		Creator:New("UIListLayout", {
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalAlignment = "Right",
			Padding = UDim.new(0, 18),
		}),
		not Slider.IsLabelOnBar and TextBox or nil,
		Line,
	})

	--Properties.RefractionLayers = Properties.RefractionLayers or {}

	Properties.RefractionLayers = {}

	if Properties.RefractionLayers and Scene then
		table.insert(Properties.RefractionLayers, SceneLine._Instance)
		table.insert(Properties.RefractionLayers, SceneAccentLine._Instance)
	end

	Slider.HolderFrame = Holder
	Slider.BarFrame = Bar
	Slider.LineFrame = Line

	local function ResetDots()
		if (math.abs(Slider.Min - Slider.Max) / Slider.Step) <= 10 then
			for I = 0, (math.abs(Slider.Min - Slider.Max) / Slider.Step) do
				local _Dot = Creator:New("Frame", {
					Size = UDim2.new(
						0,
						math.round(3.5 * Creator.GlobalScale) - 2,
						0,
						math.round(3.5 * Creator.GlobalScale) - 2
					),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(I / (math.abs(Slider.Min - Slider.Max) / Slider.Step), 0, 0.5, 0),
					Name = "Dot",
					ThemeTag = {
						BackgroundColor3 = "SliderDots",
					},
					Parent = Line.Content,
				}, {
					Creator:New("UICorner", {
						CornerRadius = UDim.new(0, Properties.Window.Radius),
					}),
				})

				if Scene then
					local SceneDot = Creator:New("Frame", {
						Size = UDim2.new(
							0,
							math.round(3.5 * Creator.GlobalScale) - 2,
							0,
							math.round(3.5 * Creator.GlobalScale) - 2
						),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(I / (math.abs(Slider.Min - Slider.Max) / Slider.Step), 0, 0.5, 0),
						Name = "Dot",
						ThemeTag = {
							BackgroundColor3 = "SliderDots",
						},
						Parent = Scene.Line.Content,
					}, {
						Creator:New("UICorner", {
							CornerRadius = UDim.new(0, Properties.Window.Radius),
						}),
					})

					table.insert(Properties.RefractionLayers, SceneDot)
				end
			end
		end
	end

	ResetDots()

	local function ResetCalcMethod()
		if Slider.Max - Slider.Min > (Line.AbsoluteSize.X / Creator.UIScale) then
			IsScaleByMouseXMove = true
		else
			IsScaleByMouseXMove = false
		end
	end

	if Slider.AutoSensitivity then
		Creator:AddSignal(Line:GetPropertyChangedSignal("AbsoluteSize"), ResetCalcMethod)
		ResetCalcMethod()
	end

	local function SetAccentLineSize(Pos, Time)
		Creator.TweenModule
			:Tween(AccentLine, Time, {
				Size = UDim2.new(
					Pos,
					Pos == 0 and 0 + math.round(Slider.Thickness * 2)
						or (
								Slider.Thickness < BarSize.Height.Offset and (1 - Pos) * Slider.Thickness
								or (1 - Pos)
									* (BarSize.Width.Offset + math.max((Slider.Thickness - BarSize.Height.Offset), 0))
							)
							+ math.round(Slider.Thickness * 2),
					1,
					0
				),
			}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			:Play()

		if Scene then
			local SceneAccentLineColor = Pos == 0
					and Creator.ThemeModule:SetThemeTag(SceneAccentLine, "ImageColor3", "Transparent")
				or Creator.ThemeModule:SetThemeTag(SceneAccentLine, "ImageColor3", Slider.AccentColor)

			Creator.TweenModule
				:Tween(SceneAccentLine, Time, {
					Size = UDim2.new(
						Pos,
						Pos == 0 and 0 + math.round(Slider.Thickness * 2)
							or (
								Slider.Thickness < BarSize.Height.Offset and (1 - Pos) * Slider.Thickness
								or (1 - Pos)
									* (BarSize.Width.Offset + math.max((Slider.Thickness - BarSize.Height.Offset), 0))
							),
						1,
						0
					),
					ImageTransparency = SceneAccentLineColor.Transparency,
				}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
				:Play()
		end

		--print(Pos)

		if Slider.IsBar then
			Creator.TweenModule
				:Tween(
					Bar,
					Time,
					{ Position = UDim2.new(Pos, 0, 0.5, 0) },
					Enum.EasingStyle.Exponential,
					Enum.EasingDirection.Out
				)
				:Play()

			if Scene then
				Creator.TweenModule
					:Tween(
						Scene.BarHolder.Bar,
						Time,
						{ Position = UDim2.new(Pos, 0, 0.5, 0) },
						Enum.EasingStyle.Exponential,
						Enum.EasingDirection.Out
					)
					:Play()
			end
		end
	end

	SetAccentLineSize(BarXPos, CurrentTweenTime)

	function Slider:Set(NewValue, IsNoAnim)
		self.Value = math.clamp(RoundToStep(NewValue, self.Min, self.Step), self.Min, self.Max)
		TextBox.Text = Slider.Value

		if Tooltip then
			Tooltip.TooltipFrame.Title.Text = Slider.Value
		end

		SetAccentLineSize(GetValuePos(Slider.Value, Slider.Min, Slider.Max), IsNoAnim and 0 or CurrentTweenTime)

		if self.OnChange then
			self.OnChange(self.Value)
		end

		if Properties.Config then
			Properties.Config:SaveChanges(Properties)
		end

		return self
	end

	function Slider:SetMin(NewMin)
		self.Min = NewMin
		self:Set(self.Value)

		return self
	end

	function Slider:SetMax(NewMax)
		self.Min = NewMax
		self:Set(self.Value)

		return self
	end

	if Slider.IsBar and not Slider.IsTooltip and not Slider.IsLabelOnBar then
		Creator:AddSignal(TextBox.FocusLost, function(EnterPressed)
			if TextBox.Text and tonumber(TextBox.Text) then
				Slider:Set(tonumber(TextBox.Text) or Slider.Value)
			else
				TextBox.Text = Slider.Value
			end
		end)
	end

	-- drag
	do
		--[[local function GetBarPos(): number
			local CenterX = Bar.AbsolutePosition.X + (Bar.AbsoluteSize.X * Bar.AnchorPoint.X)
			return (CenterX - Line.BarHolder.AbsolutePosition.X) / Line.BarHolder.AbsoluteSize.X
		end]]

		if Slider.IsBar then
			local function GetCursorPos(CursorX: number): number
				return (CursorX - Line.BarHolder.AbsolutePosition.X) / Line.BarHolder.AbsoluteSize.X
			end

			local IsDragging = false
			local SliderDragInput
			--local CurrentFingerInput = nil
			local StartCursorXPos
			local StartValuePos

			local LastCursorX = 0
			local LastTime = os.clock()
			local Velocity = 0

			local IsEven = false

			local OldBarXPosition = 0

			--local BarVelocityX = 0

			--local RefractedImage

			local function Update()
				if Properties.Window.IsRefraction then
					local Result = RefractionModule.Render(Scene.BarHolder.Bar, Properties.RefractionLayers, {
						Radius = Properties.Window.Radius,
						Bezel = 9 * 1.67,
						Thickness = 10 * 1.67,
						UIScale = Creator.UIScale,
						MinSize = 150,
						MaxSize = 150,
						Static = Properties.RefractionLayers,
						--Dynamic = { AccentLine },
						--Debug = true,
					})

					--if Result and Result ~= RefractedImage then
					--RefractedImage = Result
					Bar.Refraction.ImageContent = Content.fromObject(Result)
					--end
				end
			end

			--	local GrabOffset = 0

			Creator:AddSignal(Holder.InputBegan, function(Input: InputObject)
				if Creator:IsInputClick(Input) and not Creator:IsInputExist(Input) and not SliderDragInput then
					SliderDragInput = Creator:AddInput(Input)

					IsDragging = true

					LastCursorX = Creator:GetCursor(Input).X
					LastTime = os.clock()
					Velocity = 0

					if Properties.ScrollFrame then
						Properties.ScrollFrame.ScrollingEnabled = false
					end

					Bar.GlassSSBackground.Visible = Properties.Window.IsRefraction
					Bar.Refraction.Visible = Properties.Window.IsRefraction

					local CursorPos = GetCursorPos(Creator:GetCursor(Input).X)
					--local BarPos = GetBarPos()
					--local IsOverBar = math.abs(CursorPos - BarPos) * Line.AbsoluteSize.X <= Bar.AbsoluteSize.X / 2

					--GrabOffset = CursorPos - BarPos
					--if not IsOverBar then
					local NewXPos = math.clamp(CursorPos, 0, 1)
					BarXPos = NewXPos
					BarAbsoluteXPos = CursorPos

					local NewVal =
						RoundToStep(Slider.Min + NewXPos * (Slider.Max - Slider.Min), Slider.Min, Slider.Step)

					if NewVal ~= Slider.Value then
						Slider:Set(NewVal, Slider.IsNoAnim)
					else
						--print("E")
						SetAccentLineSize(GetValuePos(Slider.Value, Slider.Min, Slider.Max), CurrentTweenTime)
					end

					--SetAccentLineSize(NewXPos)
					--end

					if not Slider.IsNoAnim and not Properties.Window.IsFlat then
						Creator.TweenModule:CustomTween(Bar.UIScale, 0.67, { Scale = 1.67 }, "Spring")
						Creator.TweenModule:Tween(BarBackground, 0.18, { ImageTransparency = 0.88 }):Play()
						--Creator.TweenModule:Tween(Bar.Glass, 0.18, { ImageTransparency = 0.6 }):Play()

						if BarBorder then
							Creator.TweenModule:Tween(BarBorder.BlackBorder, 0.18, { ImageTransparency = 0.9 }):Play()
							Creator.TweenModule:Tween(BarBorder.WhiteBorder, 0.18, { ImageTransparency = 0.8 }):Play()
							Creator.TweenModule:Tween(BarBorder.BlackShade, 0.18, { ImageTransparency = 0.78 }):Play()
							Creator.TweenModule:Tween(BarBorder.WhiteShade, 0.18, { ImageTransparency = 0.78 }):Play()
						end

						if Slider.IsLabelOnBar then
							local TextBoxOnScaleColor =
								Creator.ThemeModule:SetThemeTag(TextBox, "TextColor3", "Transparent")
							Creator.TweenModule
								:Tween(TextBox, 0.2, {
									TextColor3 = TextBoxOnScaleColor.Color,
									TextTransparency = TextBoxOnScaleColor.Transparency,
								})
								:Play()
						end
					end

					if Tooltip then
						Tooltip:Show()
					end
				end
			end)

			Creator:AddSignal(Creator.Services.UserInputService.InputEnded, function(Input: InputObject)
				if
					Creator:IsInputClick(Input)
					and Creator:IsInputExist(Input)
					and Creator:CompareInputs(SliderDragInput, Input)
				then
					if not IsDragging then
						return
					end

					--Creator.CurrentInput = nil
					SliderDragInput = Creator:RemoveInput(Input)
					IsDragging = false

					StartCursorXPos = nil
					StartValuePos = nil

					if Properties.ScrollFrame then
						Properties.ScrollFrame.ScrollingEnabled = true
					end

					if not Slider.IsNoAnim and not Properties.Window.IsFlat then
						Creator.TweenModule
							:Tween(Bar.UIScale, 0.54, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
							:Play()
						Creator.TweenModule
							:Tween(Bar, 0.18, {
								Size = BarSize,
								Position = UDim2.new(GetValuePos(Slider.Value, Slider.Min, Slider.Max), 0, 0.5, 0),
							})
							:Play()
						if Scene then
							Creator.TweenModule
								:Tween(Scene.BarHolder.Bar, 0.18, {
									Size = UDim2.new(0, BarSize.X.Offset * 1.67, 0, BarSize.Y.Offset * 1.67),
									Position = UDim2.new(GetValuePos(Slider.Value, Slider.Min, Slider.Max), 0, 0.5, 0),
								})
								:Play()
						end
						Creator.TweenModule
							:Tween(BarBackground, 0.18, {
								ImageTransparency = 0,
							})
							:Play()
						--Creator.TweenModule:Tween(Bar.Glass, 0.18, { ImageTransparency = 1 }):Play()
						if BarBorder then
							Creator.TweenModule:Tween(BarBorder.BlackBorder, 0.18, { ImageTransparency = 1 }):Play()
							Creator.TweenModule:Tween(BarBorder.WhiteBorder, 0.18, { ImageTransparency = 1 }):Play()
							Creator.TweenModule:Tween(BarBorder.BlackShade, 0.18, { ImageTransparency = 1 }):Play()
							Creator.TweenModule:Tween(BarBorder.WhiteShade, 0.18, { ImageTransparency = 1 }):Play()
						end

						if Slider.IsLabelOnBar then
							local TextBoxOnScaleColor =
								Creator.ThemeModule:SetThemeTag(TextBox, "TextColor3", Slider.LabelOnBarColor)

							Creator.TweenModule
								:Tween(TextBox, 0.2, {
									TextColor3 = TextBoxOnScaleColor.Color,
									TextTransparency = TextBoxOnScaleColor.Transparency,
								})
								:Play()
						end
					end

					if Tooltip then
						Tooltip:Hide()
					end
				end
			end)

			Creator:AddSignal(Creator.Services.UserInputService.InputChanged, function(Input: InputObject)
				if
					Creator:IsInputMove(Input)
					and Creator:IsInputExist(Input)
					and Creator:CompareInputs(SliderDragInput, Input)
				then
					if not IsDragging then
						return
					end

					--
					--[[local Ratio = math.abs(
					(Line.Content.AbsoluteSize.X / Creator.UIScale)
						/ (math.round(36.5 * Creator.GlobalScale) - BarSize.X.Offset - 4)
				)]]

					local NewAbsoluteXPos = GetCursorPos(Creator:GetCursor(Input).X)

					if IsScaleByMouseXMove then
						if StartCursorXPos and StartValuePos then
							local Delta = Creator:GetCursor(Input).X - StartCursorXPos

							local TruthValue = StartValuePos + (Delta * Slider.Step)

							--print(Delta, TruthValue)

							NewAbsoluteXPos = GetValuePos(TruthValue, Slider.Min, Slider.Max)
						else
							StartCursorXPos = Creator:GetCursor(Input).X
							StartValuePos = Slider.Value
						end
					else
						--NewAbsoluteXPos = GetCursorPos(Creator:GetCursor(Input).X)
					end

					local NewXPos = math.clamp(NewAbsoluteXPos, 0, 1)

					if NewAbsoluteXPos == BarAbsoluteXPos then
						return
					end

					BarXPos = NewXPos
					BarAbsoluteXPos = NewAbsoluteXPos

					local NewVal =
						RoundToStep(Slider.Min + NewXPos * (Slider.Max - Slider.Min), Slider.Min, Slider.Step)

					if NewVal ~= Slider.Value then
						Slider:Set(NewVal, Slider.IsNoAnim)
					else
						--SetAccentLineSize(GetValuePos(Slider.Value, Slider.Min, Slider.Max))
					end

					local CursorX = Creator:GetCursor(Input).X
					local Now = os.clock()
					local Dt = math.max(Now - LastTime, 1 / 240)

					local InstantVelocity = math.abs(CursorX - LastCursorX) / Dt

					Velocity = Velocity + (InstantVelocity - Velocity) * 0.35

					LastCursorX = CursorX
					LastTime = Now

					local Alpha = math.clamp(Velocity / 2000, 0, 1)
					local Max = not Properties.Window.IsFlat and 0.65 or 0.16
					local Min = not Properties.Window.IsFlat and 0.14 or 0.08
					local TweenTime = Slider.IsNoAnim and 0 or (Max - (Max - Min) * Alpha)

					CurrentTweenTime = TweenTime

					local Holder = Line.BarHolder
					local Width = Holder.AbsoluteSize.X / Creator.UIScale
					local Height = Holder.AbsoluteSize.Y / Creator.UIScale

					local StretchPx = Creator:GetStretch(NewAbsoluteXPos, Width)
					local StretchX = not Slider.IsNoAnim and not Properties.Window.IsFlat and (StretchPx / Width) or 0
					local StretchY = not Slider.IsNoAnim and not Properties.Window.IsFlat and (StretchPx / Height) or 0

					--print(StretchX, StretchPx, -math.abs(StretchY) * 0.077)

					Creator.TweenModule
						:Tween(Bar, TweenTime, {
							Position = StretchPx ~= 0 and UDim2.new(
								GetValuePos(Slider.Value, Slider.Min, Slider.Max) + StretchX * 0.36,
								0,
								0.5,
								0
							) or nil,
							Size = BarSize + UDim2.new(math.abs(StretchX) * 0.1, 0, (-math.abs(StretchY) * 0.077), 0),
						}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
						:Play()

					--print(BarVelocityX)

					if Scene then
						Creator.TweenModule
							:Tween(Scene.BarHolder.Bar, TweenTime, {
								Position = StretchPx ~= 0 and UDim2.new(
									GetValuePos(Slider.Value, Slider.Min, Slider.Max) + StretchX * 0.36,
									0,
									0.5,
									0
								) or nil,
								Size = UDim2.new(0, BarSize.X.Offset * 1.67, 0, BarSize.Y.Offset * 1.67)
									+ UDim2.new(math.abs(StretchX) * 0.1, 0, (-math.abs(StretchY) * 0.077), 0),
							}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
							:Play()
					end
				end
			end)

			Creator:AddSignal(Bar:GetPropertyChangedSignal("AbsolutePosition"), function()
				if OldBarXPosition ~= AccentLine.AbsoluteSize.X then
					local NewXPosition = AccentLine.AbsoluteSize.X
					local TooltipDelta = NewXPosition - OldBarXPosition

					--BarVelocityX = math.abs(TooltipDelta)

					if Slider.IsTooltip then
						local Rotation = -math.min(math.abs(TooltipDelta) / 1.1, 35)

						Creator.TweenModule
							:Tween(Bar.TooltipHolder, CurrentTweenTime, {
								Rotation = Rotation
									* (TooltipDelta > 0 and 1 or -1)
									* (Slider.IsTooltipOnBottom and -1 or 1),
							}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
							:Play()
					else
						Creator.TweenModule
							:Tween(Bar.TooltipHolder, CurrentTweenTime, {
								Rotation = 0,
							}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
							:Play()
					end

					OldBarXPosition = NewXPosition
				end

				if Properties.Window.IsRefraction then
					if not Slider.IsNoAnim then
						if IsEven then
							if IsDragging then
								Update()
							end
						end

						IsEven = not IsEven
					end
				end
			end)
		end
	end

	return Slider
end

return SliderModule
