local Types = require(script.Parent.Parent.Parent.types)
local Creator = require(script.Parent.Parent.Parent.modules.creator)

type TooltipModuleType = {
	New: (self: TooltipModuleType, Properties: Types.TooltipPropertiesType) -> Types.TooltipType,
}

local TooltipModule = {}

function TooltipModule:New(Properties)
	local Tooltip: Types.TooltipType = {
		Title = Properties.Title or "Tooltip",
		Height = Properties.Height or 32,
		Radius = Properties.Radius or 32 / 2,
		--Radius = Properties.Radius or 999,

		IsCartouche = Properties.IsCartouche ~= false,
		Scale = Properties.Scale or 1,

		MinWidth = Properties.MinWidth or 47,

		AccentColor = Properties.AccentColor or "Tooltip",
		TitleColor = Properties.TitleColor or "TooltipTitle",

		Padding = math.round(6 * Creator.GlobalScale),

		TooltipFrame = nil,
		HolderFrame = nil,

		Show = nil,
		Hide = nil,
	}

	local Opened = false

	local UIScale = Creator:New("UIScale", {
		Scale = Tooltip.Scale,
	})

	local Title = Creator:New("TextLabel", {
		Name = "Title",
		AutomaticSize = "XY",
		BackgroundTransparency = 1,
		Text = Tooltip.Title,
		TextSize = 16,
		FontFace = Creator:SetFont("Medium"),
		ThemeTag = {
			TextColor3 = Tooltip.TitleColor,
		},
	})

	local Frame = Creator:DynamicShape(Tooltip.Radius, "Squircle", {
		AutomaticSize = "XY",
		Size = UDim2.new(0, Tooltip.MinWidth, 0, Tooltip.Height),
		ThemeTag = {
			ImageColor3 = Tooltip.AccentColor,
		},
	}, {
		Title,
		Creator:New("UIPadding", {
			PaddingLeft = UDim.new(0, Tooltip.Padding),
			PaddingRight = UDim.new(0, Tooltip.Padding),
		}),
		Creator:New("UIListLayout", {
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalAlignment = "Center",
		}),
	}, nil, nil, UIScale, nil, false)

	local TooltipFrame = Creator:New("Frame", {
		AutomaticSize = "XY",
		BackgroundTransparency = 1,
		Name = "Tooltip",
	}, {
		Frame,
		Creator:New("Frame", {
			Size = UDim2.new(0, 35 / 1.35, 0, 8 / 1.35),
			BackgroundTransparency = 1,
			Visible = Tooltip.IsCartouche,
			Name = "CartoucheHolder",
		}, {
			Creator:New("ImageLabel", {
				Image = "rbxassetid://138686168744443",
				Name = "Cartouche",
				Size = UDim2.new(1, 0, 1, 0),
				ThemeTag = {
					ImageColor3 = Tooltip.AccentColor,
				},
			}),
		}),
		Creator:New("UIListLayout", {
			FillDirection = "Vertical",
			VerticalAlignment = "Bottom",
			HorizontalAlignment = "Center",
			Padding = UDim.new(0, 0),
		}),
		UIScale,
	})

	local Holder = Creator:New("Frame", {
		Name = "Tooltip",
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = "XY",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 1),
		ZIndex = 9999999999,
		Parent = Properties.Parent,
	}, {
		Creator:New("Frame", {
			AutomaticSize = "XY",
			BackgroundTransparency = 1,
			Name = "Static",
		}),
		Creator:New("CanvasGroup", {
			AutomaticSize = "XY",
			BackgroundTransparency = 1,
			GroupTransparency = 1,
			Name = "Transparency",
		}, {
			TooltipFrame,
		}),
	})

	Tooltip.TooltipFrame = Frame
	Tooltip.HolderFrame = Holder

	--[[local function ResetSize()
		Creator.TweenModule
			:Tween(Frame, 0.4, {
				Size = UDim2.new(
					0,
					math.max((Frame.UIListLayout.AbsoluteContentSize.X / Creator.UIScale), Tooltip.MinWidth),
					0,
					Tooltip.Height
				),
			}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			:Play()
	end]]

	--[[
	Creator:AddSignal(Frame.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), ResetSize)
	ResetSize()
	]]

	function Tooltip:Show()
		if Opened then
			return
		end

		Opened = true

		TooltipFrame.Parent = Holder:FindFirstChild("Transparency")

		Creator.TweenModule
			:Tween(Holder:FindFirstChild("Transparency"), 0.3, {
				GroupTransparency = 0,
			})
			:Play()

		task.spawn(function()
			task.wait(0.3)

			if Opened then
				TooltipFrame.Parent = Holder:FindFirstChild("Static")
			end
		end)

		return self
	end
	function Tooltip:Hide()
		if not Opened then
			return
		end

		Opened = false

		TooltipFrame.Parent = Holder:FindFirstChild("Transparency")

		Creator.TweenModule
			:Tween(Holder:FindFirstChild("Transparency"), 0.3, {
				GroupTransparency = 1,
			})
			:Play()

		return self
	end

	return Tooltip
end

return TooltipModule
