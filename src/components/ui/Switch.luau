local Creator = require(script.Parent.Parent.Parent.modules.creator)
local Types = require(script.Parent.Parent.Parent.types)

type SwitchModuleType = {
	New: (self: SwitchModuleType, Properties: Types.SwitchComponentPropertiesType) -> Types.SwitchComponentType,
}

local SwitchModule: SwitchModuleType = {
	New = nil,
}

local BorderModule = require(script.Parent.Border)
local RefractionModule = require(script.Parent.Parent.Parent.modules.refraction)

function SwitchModule:New(Properties)
	local Switch: Types.SwitchComponentType = {
		Title = Properties.Title or "Switch",
		Content = Properties.Content,

		Value = Properties.Value or false,

		IsLabel = Properties.IsLabel or false,

		EnabledAccentColor = Properties.EnabledAccentColor or "SwitchEnabled",
		DisabledAccentColor = Properties.DisabledAccentColor or "SwitchDisabled",
		EnabledBarColor = Properties.EnabledBarColor or "SwitchBarEnabled",
		DisabledBarColor = Properties.DisabledBarColor or "SwitchBarDisabled",
		EnabledLabelColor = Properties.EnabledLabelColor or "SwitchLabelEnabled",
		DisabledLabelColor = Properties.DisabledLabelColor or "SwitchLabelDisabled",

		OnSwitch = Properties.OnSwitch,

		Set = nil,
	}

	local BarXPos = Properties.Value and 1 or 0 -- 0-1

	local BarSize = not Properties.Window.IsFlat
			and UDim2.new(0, math.round(20.8 * Creator.GlobalScale), 0, math.round(13 * Creator.GlobalScale))
		or UDim2.new(0, math.round(13 * Creator.GlobalScale), 0, math.round(13 * Creator.GlobalScale))
	local BarAbsoluteXPos = BarXPos

	--[[
	local GlassSS = {
		Id = "rbxassetid://93675646979399",
		MirroredId = "rbxassetid://79397538393727",
		Size = Vector2.new(1024 / 4, 1024 / 8),
		Total = 32,
		Cols = 4,
	}

	local function GetGlassFrame(T: number): (string, Vector2, Vector2)
		local Frame: number

		local Min = 0.49
		local Max = 0.51

		if T <= Min then
			Frame = math.floor((T / Min) * (GlassSS.Total - 1))
		elseif T < Max then
			Frame = GlassSS.Total - 1
		else
			Frame = math.floor(((T - Max) / 0.4) * (GlassSS.Total - 1))
		end

		Frame = math.clamp(Frame, 0, GlassSS.Total - 1)

		local Mirrored = T >= Max
		if Mirrored then
			Frame = (GlassSS.Total - 1) - Frame
		end

		local Id = Mirrored and GlassSS.MirroredId or GlassSS.Id

		return Id,
			GlassSS.Size,
			Vector2.new((Frame % GlassSS.Cols) * GlassSS.Size.X, math.floor(Frame / GlassSS.Cols) * GlassSS.Size.Y)
	end
	]]

	--[[local Image = "rbxassetid://80511667997387"
	if Properties.Window.IsFlat or Properties.Window.Radius == 0 then
		Image = "rbxassetid://115599020983301"
	end]]

	local Background = Creator:DynamicShape(999, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		--Image = Image,
		BackgroundTransparency = 1,
		ThemeTag = {
			ImageColor3 = Switch.Value and Switch.EnabledBarColor or Switch.DisabledBarColor,
		},
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Name = "Background",
		ImageTransparency = 0, -- 0.88
	}, nil, nil, false, nil, Vector2.new(BarSize.X.Offset, BarSize.Y.Offset), false)

	local Bar = Creator:New("ImageLabel", {
		Size = BarSize,
		--Image = Image,
		BackgroundTransparency = 1,
		--[[ThemeTag = {
			ImageColor3 = Switch.Value and Switch.EnabledBarColor or Switch.DisabledBarColor,
		},]]

		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(Switch.Value and 1 or 0, 0, 0.5, 0),
		Name = "Bar",
		--ImageTransparency = 0, -- 0.65
		ImageTransparency = 1,
	}, {
		--Creator:New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Creator:New("UIShadow", {
			BlurRadius = UDim.new(0, 10),
			Offset = UDim2.new(0, 0, 0, 3),
			ThemeTag = {
				Color = "SwitchShadowHidden",
			},
		}),

		--

		Creator:New("UIScale", {
			Scale = 1, --1.67
		}),
		Creator:DynamicShape(999, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			--Image = Image,
			BackgroundTransparency = 1,
			ThemeTag = {
				ImageColor3 = "Element",
			},
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Name = "GlassSSBackground",
			ImageTransparency = 0, -- 0.65
			Visible = Properties.Window.IsRefraction,
		}, nil, nil, false, nil, Vector2.new(BarSize.X.Offset, BarSize.Y.Offset), false),
		Creator:New("ImageLabel", {
			--Name = "GlassSS",
			Name = "Refraction",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			--Visible = Properties.Window.Radius > 0,
			Visible = Properties.Window.IsRefraction,
			ThemeTag = {
				ImageColor3 = Switch.Value and Switch.EnabledAccentColor or Switch.DisabledAccentColor,
			},
		}),
		Background,

		--BarBorder,
	})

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

	local LabelOffIcon
	local LabelOnIcon

	if Switch.IsLabel then
		LabelOffIcon = Creator.IconsModule:GetImage({
			Icon = "lucide:minus",
			IconSize = math.round(7 * Creator.GlobalScale),
			IconTheme = Switch.DisabledLabelColor,
		})
		LabelOffIcon.Rotation = 90
		LabelOffIcon.AnchorPoint = Vector2.new(0, 0.5)
		LabelOffIcon.Position = UDim2.new(
			0,
			((math.round(16 * Creator.GlobalScale) - math.round(8 * Creator.GlobalScale)) / 2)
				- (Properties.Window.IsFlat and 2 or 0),
			0.5,
			0
		)

		LabelOnIcon = Creator.IconsModule:GetImage({
			Icon = "lucide:circle",
			IconSize = math.round(7 * Creator.GlobalScale),
			IconTheme = Switch.DisabledLabelColor,
		})
		LabelOnIcon.AnchorPoint = Vector2.new(1, 0.5)
		LabelOnIcon.Position = UDim2.new(
			1,
			-((math.round(16 * Creator.GlobalScale) - math.round(8 * Creator.GlobalScale)) / 2)
				+ (Properties.Window.IsFlat and 2 or 0),
			0.5,
			0
		)
	end

	local Accent = Creator:DynamicShape(Properties.Window.Radius, "Squircle", {
		Size = UDim2.new(
			0,
			not Properties.Window.IsFlat and math.round(36.5 * Creator.GlobalScale)
				or math.round((36.5 - (20.8 - 13) - 1 - 2) * Creator.GlobalScale),
			0,
			math.round(16 * Creator.GlobalScale)
		),
		ThemeTag = {
			ImageColor3 = Switch.Value and Switch.EnabledAccentColor or Switch.DisabledAccentColor,
		},
		Parent = Properties.Parent,
	}, {
		--[[Creator:New("UIPadding", {
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 2),
		}),]]

		LabelOffIcon,
		LabelOnIcon,

		Creator:New("Frame", {
			Size = UDim2.new(
				0,
				(
					not Properties.Window.IsFlat and math.round(36.5 * Creator.GlobalScale)
					or math.round((36.5 - (20.8 - 13) - 1 - 2) * Creator.GlobalScale)
				)
					- BarSize.X.Offset
					- 4,
				1,
				0
			),
			Name = "BarHolder",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
		}, {
			Bar,
		}),
	}, true)

	local Scene = Creator:New("Frame", {
		--Name = "Scene",
		BackgroundTransparency = 1,
		Size = UDim2.new(
			0,
			not Properties.Window.IsFlat and math.round(36.5 * Creator.GlobalScale)
				or math.round((36.5 - (20.8 - 13) - 1 - 2) * Creator.GlobalScale),
			0,
			math.round(16 * Creator.GlobalScale)
		),
		Visible = false,
	}, {
		Creator:DynamicShape(Properties.Window.Radius, "Squircle", {
			Size = UDim2.new(0.95, 0, 0.8, 0),
			ImageColor3 = Color3.fromHex("#ffffff"),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Name = "SceneBG",
		}),
		Creator:New("Frame", {
			Size = UDim2.new(1, -BarSize.X.Offset - 4, 1, 0),
			Name = "BarHolder",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
		}, {
			Creator:New("Frame", {
				Size = UDim2.new(0, BarSize.X.Offset * 1.67, 0, BarSize.Y.Offset * 1.67),
				BackgroundTransparency = 1,
				Position = UDim2.new(Switch.Value and 1 or 0, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Name = "Bar",
			}),
		}),
	})

	--Properties.RefractionLayers = Properties.RefractionLayers or {}

	Properties.RefractionLayers = {}

	if Properties.RefractionLayers and Scene then
		table.insert(Properties.RefractionLayers, Scene.SceneBG)
	end

	function Switch:Set(NewValue, IsOnlyColor)
		local AccentColor
		local BarColor
		--local BarGlassSSColor
		local RefractionColorColor
		local LabelOffColor
		local LabelOnColor

		if not IsOnlyColor then
			if self.OnSwitch and NewValue ~= self.Value then
				self.OnSwitch(NewValue)
			end

			self.Value = NewValue
			BarXPos = NewValue and 1 or 0
		end

		if NewValue then
			AccentColor = Creator.ThemeModule:SetThemeTag(Accent, "ImageColor3", Switch.EnabledAccentColor)
			--BarGlassSSColor = Creator.ThemeModule:SetThemeTag(Bar.GlassSS, "ImageColor3", Switch.EnabledAccentColor)
			RefractionColorColor =
				Creator.ThemeModule:SetThemeTag(Bar.Refraction, "ImageColor3", Switch.EnabledAccentColor)
			BarColor = Creator.ThemeModule:SetThemeTag(Background, "ImageColor3", Switch.EnabledBarColor)
			if LabelOffIcon then
				LabelOffColor = Creator.ThemeModule:SetThemeTag(LabelOffIcon, "ImageColor3", Switch.EnabledLabelColor)
			end
			if LabelOnIcon then
				LabelOnColor = Creator.ThemeModule:SetThemeTag(LabelOnIcon, "ImageColor3", Switch.EnabledLabelColor)
			end
		else
			AccentColor = Creator.ThemeModule:SetThemeTag(Accent, "ImageColor3", Switch.DisabledAccentColor)
			--BarGlassSSColor = Creator.ThemeModule:SetThemeTag(Bar.GlassSS, "ImageColor3", Switch.DisabledAccentColor)
			RefractionColorColor =
				Creator.ThemeModule:SetThemeTag(Bar.Refraction, "ImageColor3", Switch.DisabledAccentColor)
			BarColor = Creator.ThemeModule:SetThemeTag(Background, "ImageColor3", Switch.DisabledBarColor)
			if LabelOffIcon then
				LabelOffColor = Creator.ThemeModule:SetThemeTag(LabelOffIcon, "ImageColor3", Switch.DisabledLabelColor)
			end
			if LabelOnIcon then
				LabelOnColor = Creator.ThemeModule:SetThemeTag(LabelOnIcon, "ImageColor3", Switch.DisabledLabelColor)
			end
		end

		Creator.TweenModule
			:Tween(Accent, 0.12, { ImageColor3 = AccentColor.Color, ImageTransparency = AccentColor.Transparency })
			:Play()
		--[[Creator.TweenModule
			:Tween(Bar.GlassSS, 0.34, {
				ImageColor3 = BarGlassSSColor.Color,
				ImageTransparency = BarGlassSSColor.Transparency,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			:Play()]]
		Creator.TweenModule
			:Tween(Bar.Refraction, 0.34, {
				ImageColor3 = RefractionColorColor.Color,
				ImageTransparency = RefractionColorColor.Transparency,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			:Play()

		--Creator.TweenModule:Tween(Bar, 0.18, {  }):Play()
		if not IsOnlyColor then
			if BarBorder then
				Creator.TweenModule:Tween(BarBorder.BlackBorder, 0.18, { ImageTransparency = 1 }):Play()
				Creator.TweenModule:Tween(BarBorder.WhiteBorder, 0.18, { ImageTransparency = 1 }):Play()
				Creator.TweenModule:Tween(BarBorder.BlackShade, 0.18, { ImageTransparency = 1 }):Play()
				Creator.TweenModule:Tween(BarBorder.WhiteShade, 0.18, { ImageTransparency = 1 }):Play()
			end

			Creator.TweenModule
				:Tween(Background, 0.34, {
					ImageColor3 = BarColor.Color,
					ImageTransparency = BarColor.Transparency,
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				:Play()
			Creator.TweenModule
				:Tween(Bar, 0.44, {
					Position = not IsOnlyColor and UDim2.new(NewValue and 1 or 0, 0, 0.5, 0) or nil,
					Size = BarSize,
				}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
				:Play()

			if Scene then
				Creator.TweenModule
					:Tween(Scene.BarHolder.Bar, 0.44, {
						Position = not IsOnlyColor and UDim2.new(NewValue and 1 or 0, 0, 0.5, 0) or nil,
						Size = UDim2.new(0, BarSize.X.Offset * 1.67, 0, BarSize.Y.Offset * 1.67),
					}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
					:Play()
			end
		end

		if LabelOffIcon then
			Creator.TweenModule
				:Tween(
					LabelOffIcon,
					0.12,
					{ ImageColor3 = LabelOffColor.Color, ImageTransparency = LabelOffColor.Transparency }
				)
				:Play()
		end
		if LabelOnIcon then
			Creator.TweenModule
				:Tween(
					LabelOnIcon,
					0.12,
					{ ImageColor3 = LabelOnColor.Color, ImageTransparency = LabelOnColor.Transparency }
				)
				:Play()
		end

		if Properties.Config and not IsOnlyColor then
			Properties.Config:SaveChanges(Properties)
		end

		return self
	end

	--[[Accent.MouseButton1Click:Connect(function()
		Switch:Set(not Switch.Value)
	end)]]

	-- drag
	do
		if not Properties.Window.IsFlat then
			local function GetBarPos(): number
				local CenterX = Bar.AbsolutePosition.X + Bar.AbsoluteSize.X * Bar.AnchorPoint.X
				return (CenterX - Accent.BarHolder.AbsolutePosition.X) / Accent.BarHolder.AbsoluteSize.X
			end

			local function GetCursorPos(CursorX: number): number
				return (CursorX - Accent.BarHolder.AbsolutePosition.X) / Accent.BarHolder.AbsoluteSize.X
			end

			-- local DragStartCursorX, DragStartBarX,
			local IsDragging
			local DragBarInput
			--local CurrentFingerInput = nil
			local IsMoved = false
			local GrabOffset = 0

			local LastCursorX = 0
			local LastTime = os.clock()
			local Velocity = 0

			local IsEven = false

			local function Update()
				if Properties.Window.IsRefraction then
					local Result = RefractionModule.Render(Scene.BarHolder.Bar, Properties.RefractionLayers, {
						Radius = Properties.Window.Radius,
						Bezel = 8,
						Thickness = 12,
						UIScale = Creator.UIScale,
						MinSize = 100,
						MaxSize = 100,
						--Dynamic = { AccentLine },
						Static = Properties.RefractionLayers,
						--Debug = true,
					})

					Bar.Refraction.ImageContent = Content.fromObject(Result)
				end
			end

			Creator:AddSignal(Accent.InputBegan, function(Input: InputObject)
				if Creator:IsInputClick(Input) and not Creator:IsInputExist(Input) and not DragBarInput then
					--print(IsDragging)

					--Creator.CurrentInput = DragBarInput
					DragBarInput = Creator:AddInput(Input)
					IsDragging = true

					LastCursorX = Creator:GetCursor(Input).X
					LastTime = os.clock()
					Velocity = 0

					if Properties.ScrollFrame then
						Properties.ScrollFrame.ScrollingEnabled = false
					end

					Bar.GlassSSBackground.Visible = Properties.Window.IsRefraction
					Bar.Refraction.Visible = Properties.Window.IsRefraction

					--[[DragStartCursorX = Creator.Services.UserInputService.MouseEnabled
						and Creator.Services.UserInputService:GetMouseLocation().X
					or Input.Position.X]]

					local BarPos = GetBarPos()
					GrabOffset = GetCursorPos(Creator:GetCursor(Input).X) - BarPos
					BarAbsoluteXPos = BarPos

					--print(Properties.Window.IsRefraction)
					if Properties.Window.IsRefraction then
						Update()
					end

					--

					Creator.TweenModule:CustomTween(Bar.UIScale, 0.67, { Scale = 1.67 }, "Spring")
					Creator.TweenModule:Tween(Background, 0.18, { ImageTransparency = 0.88 }):Play()
					if BarBorder then
						Creator.TweenModule:Tween(BarBorder.BlackBorder, 0.18, { ImageTransparency = 0.9 }):Play()
						Creator.TweenModule:Tween(BarBorder.WhiteBorder, 0.18, { ImageTransparency = 0.8 }):Play()
						Creator.TweenModule:Tween(BarBorder.BlackShade, 0.18, { ImageTransparency = 0.78 }):Play()
						Creator.TweenModule:Tween(BarBorder.WhiteShade, 0.18, { ImageTransparency = 0.78 }):Play()
					end

					local ShadowColor = Creator.ThemeModule:SetThemeTag(Bar.UIShadow, "Color", "SwitchShadow")
					Creator.TweenModule
						:Tween(Bar.UIShadow, 0.18, {
							Color = ShadowColor.Color,
							Transparency = ShadowColor.Transparency,
						})
						:Play()
				end
			end)

			--[[Creator:AddSignal(Accent.InputEnded, function(Input: InputObject)
			if
				Input.UserInputType == Enum.UserInputType.Touch
				or Input.UserInputType == Enum.UserInputType.MouseButton1
			then
				--[[if Creator.CurrentInput and Creator.CurrentInput ~= DragBarInput then
					return
				end

				Creator.CurrentInput = nil

				if not IsDragging then
					return
				end

				if not IsMoved then
					--print("not IsMoved")
					Switch:Set(not Switch.Value)
					--IsDragging = false
				end
				IsMoved = false
			end
		end)]]

			Creator:AddSignal(Creator.Services.UserInputService.InputEnded, function(Input: InputObject)
				if
					Creator:IsInputClick(Input)
					and Creator:IsInputExist(Input)
					and Creator:CompareInputs(DragBarInput, Input)
				then
					if not IsDragging then
						return
					end

					--Creator.CurrentInput = nil
					DragBarInput = nil

					IsDragging = false

					if Properties.ScrollFrame then
						Properties.ScrollFrame.ScrollingEnabled = true
					end

					--print("ENDEDDDDEDED", Input.UserInputType)

					--if IsMoved then
					local NewValue
					if IsMoved then
						NewValue = BarXPos >= 0.5
					else
						NewValue = not Switch.Value
					end
					IsMoved = false

					Switch:Set(NewValue)
					--end

					--

					Creator.TweenModule
						:Tween(Bar.UIScale, 0.54, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
						:Play()

					local ShadowColor = Creator.ThemeModule:SetThemeTag(Bar.UIShadow, "Color", "SwitchShadowHidden")
					Creator.TweenModule
						:Tween(Bar.UIShadow, 0.18, {
							Color = ShadowColor.Color,
							Transparency = ShadowColor.Transparency,
						})
						:Play()
				end
			end)

			Creator:AddSignal(Creator.Services.UserInputService.InputChanged, function(Input: InputObject)
				if
					Creator:IsInputMove(Input)
					and Creator:IsInputExist(Input)
					and Creator:CompareInputs(DragBarInput, Input)
				then
					if not IsDragging then
						return
					end

					--[[local CurrentX = Creator.Services.UserInputService.MouseEnabled
						and Creator.Services.UserInputService:GetMouseLocation().X
					or Input.Position.X]]

					local NewAbsoluteXPos = GetCursorPos(Creator:GetCursor(Input).X) - GrabOffset
					local NewXPos = math.clamp(NewAbsoluteXPos, 0, 1)

					if NewAbsoluteXPos == BarAbsoluteXPos then
						return
					end

					IsMoved = true

					BarXPos = NewXPos
					BarAbsoluteXPos = NewAbsoluteXPos

					if BarXPos >= 0.5 then
						Switch:Set(true, true)
					else
						Switch:Set(false, true)
					end

					--print(BarXPos)

					--print((BarXPos - 0.5) * 2)
					--print(BarXPos)

					--print("Raw:", NewAbsoluteXPos, "Result:", NewAbsoluteXPos / (GetOverflowMultiplier(NewAbsoluteXPos)))

					local CursorX = Creator:GetCursor(Input).X
					local Now = os.clock()
					local Dt = math.max(Now - LastTime, 1 / 240)

					local InstantVelocity = math.abs(CursorX - LastCursorX) / Dt

					Velocity = Velocity + (InstantVelocity - Velocity) * 0.35

					LastCursorX = CursorX
					LastTime = Now

					local Alpha = math.clamp(Velocity / 2000, 0, 1)
					local TweenTime = 0.65 - (0.65 - 0.26) * Alpha

					--

					local Holder = Accent.BarHolder
					local Width = Holder.AbsoluteSize.X / Creator.UIScale
					local Height = Holder.AbsoluteSize.Y / Creator.UIScale

					local StretchPx = Creator:GetStretch(NewAbsoluteXPos, Width)
					local StretchX = StretchPx / Width
					local StretchY = StretchPx / Height

					Creator.TweenModule:Tween(Bar, TweenTime, {
						Position = UDim2.new(NewXPos + StretchX * 0.36, 0, 0.5, 0),
						Size = BarSize + UDim2.new(math.abs(StretchX) * 0.1, 0, -math.abs(StretchY) * 0.077, 0),
					}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

					if Scene then
						Creator.TweenModule:Tween(Scene.BarHolder.Bar, TweenTime, {
							Position = UDim2.new(NewXPos + StretchX * 0.36, 0, 0.5, 0),
							Size = UDim2.new(0, BarSize.X.Offset * 1.67, 0, BarSize.Y.Offset * 1.67)
								+ UDim2.new(math.abs(StretchX) * 0.1, 0, -math.abs(StretchY) * 0.077, 0),
						}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					end
				end
			end)

			Creator:AddSignal(Bar:GetPropertyChangedSignal("AbsolutePosition"), function()
				if Properties.Window.IsRefraction then
					if IsEven then
						if IsDragging then
							Update()
						end
					end

					IsEven = not IsEven
				end
			end)
		else
			Creator:AddSignal(Accent.MouseButton1Click, function()
				Switch:Set(not Switch.Value)
			end)
		end
	end

	return Switch
end

return SwitchModule
