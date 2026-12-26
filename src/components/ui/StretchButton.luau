local Creator = require(script.Parent.Parent.Parent.modules.creator)
local Types = require(script.Parent.Parent.Parent.types)

type StretchButtonModuleType = {
	New: (self: StretchButtonModuleType, Properties: Types.StretchButtonPropertiesType) -> Types.StretchButtonType,
}

local StretchButtonModule: StretchButtonModuleType = {
	New = nil,
}

local ButtonModule = require(script.Parent.Button)
local BorderModule = require(script.Parent.Border)
local RefractionModule = require(script.Parent.Parent.Parent.modules.refraction)

function StretchButtonModule:New(Properties)
	local StretchButton: Types.StretchButtonType = {
		Icon = Properties.Icon,
		IconSize = Properties.IconSize or 14,
		Size = Properties.Size or Vector2.new(24, 24),

		IsRefraction = Properties.IsRefraction or false,
		RefractionLayers = Properties.RefractionLayers,

		IsBlur = Properties.IsBlur or false,

		IconColor = Properties.IconColor or "StretchButtonIcon",
		AccentColor = Properties.AccentColor or (Properties.Window.IsFlat and "StretchButton2" or "StretchButton"),

		IconFrame = nil,
		ButtonFrame = nil,
		HolderFrame = nil,

		OnClick = Properties.OnClick,

		SetIcon = nil,
	}

	local Highlight = Creator:DynamicShape(999, "Squircle", {
		Name = "Highlight",
		Size = UDim2.new(1, 0, 1, 0),
		--Image = Properties.Window.Radius > 0 and "rbxassetid://111665032676235" or "rbxassetid://115599020983301",
		ImageColor3 = Color3.fromHex("#ffffff"),
		ImageTransparency = 1,
		ZIndex = 99999,
	}, nil, nil, false, nil, Vector2.new(StretchButton.Size, StretchButton.Size), false)

	local Frame = Creator:DynamicShape(999, "Squircle", {
		Size = UDim2.new(0, StretchButton.Size, 0, StretchButton.Size),
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		ImageTransparency = 1,
		--Image = Properties.Window.Radius > 0 and "rbxassetid://111665032676235" or "rbxassetid://115599020983301",
		--[[ThemeTag = {
			ImageColor3 = StretchButton.AccentColor,
		},]]
		Active = true,
		ZIndex = 99999999999,
	}, {
		StretchButton.IsRefraction and Creator:DynamicShape(999, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = "Background",
			},
		}, nil, nil, false, nil, Vector2.new(StretchButton.Size, StretchButton.Size), false) or nil,
		StretchButton.IsRefraction and Creator:New("ImageLabel", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Name = "Refractions",
		}) or nil,

		StretchButton.IsBlur and Creator:New("Frame", {
			Name = "Blur",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			Creator:New("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}),
			Creator:New("UIBlur", {
				Strength = "Light",
			}),
		}) or nil,
		Creator:DynamicShape(999, "Squircle", {
			Name = "Background",
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = StretchButton.AccentColor,
			},
		}, nil, nil, false, nil, Vector2.new(StretchButton.Size, StretchButton.Size), false),
		Highlight,

		Creator:New("UIScale", {
			Scale = 1, -- 1.3
		}),
		Creator:New("UICorner", {
			CornerRadius = UDim.new(0, Properties.Window.Radius > 0 and 999 or 0),
		}),
		--[[Creator:New("UIShadow", {
			Enabled = not Properties.Window.IsFlat and (Properties.Window.Radius ~= 0),
			BlurRadius = UDim.new(0, 4),
			ThemeTag = {
				Color = ButtonModule.ButtonShadowColors[StretchButton.AccentColor],
			},
		}),]]
	}, true, false, nil, Vector2.new(StretchButton.Size, StretchButton.Size), false)

	if not Properties.Window.IsFlat and Creator.EditableSupported then
		BorderModule:New({
			IsSlice = false,
			IsChange = false,
			Size = Vector2.new(StretchButton.Size, StretchButton.Size),

			IsShadow = true,
			ShadowColor = ButtonModule.ButtonShadowColors[StretchButton.AccentColor],

			Parent = Frame,
		})
	end

	local Holder = Creator:New("Frame", {
		Size = UDim2.new(0, StretchButton.Size, 0, StretchButton.Size),
		BackgroundTransparency = 1,
		Parent = Properties.Parent,
	}, {
		Frame,
	})

	StretchButton.ButtonFrame = Frame
	StretchButton.HolderFrame = Holder

	function StretchButton:SetIcon(NewIcon, NewIconSize)
		task.spawn(function()
			StretchButton.IconSize = NewIconSize or StretchButton.IconSize

			if StretchButton.IconFrame then
				Creator.TweenModule
					:Tween(
						StretchButton.IconFrame,
						0.3,
						{ Size = UDim2.new(0, 0, 0, 0) },
						Enum.EasingStyle.Quint,
						Enum.EasingDirection.In
					)
					:Play()
				task.wait(0.3)
			end

			StretchButton.IconFrame = Creator.IconsModule:GetImage({
				Icon = NewIcon,
				IconSize = 0,
				IconTheme = StretchButton.IconColor,
			}) :: ImageLabel

			StretchButton.IconFrame.AnchorPoint = Vector2.new(0.5, 0.5)
			StretchButton.IconFrame.Position = UDim2.fromScale(0.5, 0.5)
			StretchButton.IconFrame.Parent = Frame
			StretchButton.IconFrame.Name = "Icon"

			Creator.TweenModule
				:Tween(StretchButton.IconFrame, 0.3, {
					Size = UDim2.fromScale(
						StretchButton.IconSize / StretchButton.Size,
						StretchButton.IconSize / StretchButton.Size
					),
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				:Play()
		end)
	end

	StretchButton:SetIcon(StretchButton.Icon)

	-- stretch

	local function GetCursorPos(Cursor: Vector2): Vector2
		return (Vector2.new(Cursor.X, Cursor.Y) - (Frame.AbsolutePosition + (Frame.AbsoluteSize / 2)))
	end

	do
		local ButtonHoldInput
		--local CurrentFingerInput
		local IsHolding = false
		local GrabOffset = Vector2.zero

		Creator:AddSignal(Frame.InputBegan, function(Input: InputObject)
			if Creator:IsInputClick(Input) and not Creator:IsInputExist(Input) and not ButtonHoldInput then
				--Creator.CurrentInput = ButtonHoldInput
				--CurrentFingerInput = Input
				ButtonHoldInput = Creator:AddInput(Input)
				IsHolding = true

				GrabOffset = GetCursorPos(Creator:GetCursor(Input))

				Creator.TweenModule:Tween(Highlight, 0.09, { ImageTransparency = 0.88 }):Play()

				if not Properties.Window.IsFlat then
					Creator.TweenModule:CustomTween(Frame.UIScale, 0.4, { Scale = 1.3 }, "Spring")
				end

				Holder.ZIndex = 999999999
			end
		end)

		Creator:AddSignal(Creator.Services.UserInputService.InputEnded, function(Input: InputObject)
			if
				Creator:IsInputClick(Input)
				and Creator:IsInputExist(Input)
				and Creator:CompareInputs(ButtonHoldInput, Input)
			then
				if not IsHolding then
					return
				end

				--Creator.CurrentInput = nil
				--CurrentFingerInput = nil
				ButtonHoldInput = Creator:RemoveInput(Input)
				IsHolding = false

				Creator.TweenModule:CustomTween(Frame, 0.67, {
					Size = UDim2.fromOffset(StretchButton.Size, StretchButton.Size),
					Position = UDim2.fromScale(0.5, 0.5),
				}, "Spring")

				local IsHighlight, _Result = pcall(function(...)
					return Highlight
				end)

				if IsHighlight then
					Creator.TweenModule:Tween(Highlight, 0.09, { ImageTransparency = 1 }):Play()
					if not Properties.Window.IsFlat then
						Creator.TweenModule:CustomTween(Frame.UIScale, 0.75, { Scale = 1 }, "Spring")
					end
				end

				Holder.ZIndex = 99999999
			end
		end)

		Creator:AddSignal(Creator.Services.UserInputService.InputChanged, function(Input: InputObject)
			if
				Creator:IsInputMove(Input)
				and Creator:IsInputExist(Input)
				and Creator:CompareInputs(ButtonHoldInput, Input)
			then
				if not IsHolding then
					return
				end

				--

				--local Holder = Frame
				local Width = StretchButton.Size * 2
				local Height = StretchButton.Size * 2

				local Pos = GetCursorPos(Creator:GetCursor(Input)) - GrabOffset

				local StretchX = Creator:GetStretch(Pos.X, Width) / Width
				local StretchY = Creator:GetStretch(Pos.Y, Height) / Height

				local FixedStretchX = math.abs(StretchX) - math.abs(StretchY / 1.5)
				local FixedStretchY = math.abs(StretchY) - math.abs(StretchX / 1.5)

				--print(StretchX, StretchY)

				--local StretchX = StretchPx / Width
				--local StretchY = StretchPx / Height

				--print(StretchX, StretchY, StretchButton.Size)

				if not Properties.Window.IsFlat then
					Creator.TweenModule:CustomTween(Frame, 0.67, {
						Size = UDim2.fromOffset(StretchButton.Size, StretchButton.Size)
							+ UDim2.new(FixedStretchX / 16, 0, FixedStretchY / 16, 0),
						Position = UDim2.fromScale(0.5, 0.5) + UDim2.new(StretchX / 16, 0, StretchY / 16, 0),
					}, "Spring")
				end
			end
		end)

		if StretchButton.IsRefraction then
			Creator:AddSignal(Creator.Services.RunService.RenderStepped, function(DeltaTime)
				if not StretchButton.RefractionLayers then
					return
				end

				local Result = RefractionModule.Render(Frame, StretchButton.RefractionLayers, {
					MinSize = 40,
					MaxSize = 50,
					Bezel = 16,
					Thickness = 22,
					--Blur = 1,
				})

				Frame.Refractions.ImageContent = Content.fromObject(Result)
			end)
		end
	end

	Creator:AddSignal(Frame.MouseButton1Click, function()
		if StretchButton.OnClick then
			StretchButton.OnClick()
		end
	end)

	return StretchButton
end

return StretchButtonModule
