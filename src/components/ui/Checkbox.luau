local Types = require(script.Parent.Parent.Parent.types)
local Creator = require(script.Parent.Parent.Parent.modules.creator)

type CheckboxModuleType = {
	New: (self: CheckboxModuleType, Properties: Types.CheckboxComponentPropertiesType) -> Types.CheckboxComponentType,
}

local CheckboxModule: CheckboxModuleType = {
	New = nil,
}

function CheckboxModule:New(Properties)
	local Checkbox: Types.CheckboxComponentType = {
		Value = Properties.Value or false,

		CheckboxIcon = Properties.CheckboxIcon or "lucide:check",

		EnabledAccentColor = Properties.EnabledAccentColor or "CheckboxEnabled",
		DisabledAccentColor = Properties.DisabledAccentColor or "CheckboxDisabled",
		EnabledIconColor = Properties.EnabledIconColor or "CheckboxIconEnabled",
		DisabledIconColor = Properties.DisabledIconColor or "CheckboxIconDisabled",

		Set = nil,

		OnToggle = Properties.OnToggle,
	}

	local Size = math.round(16 * Creator.GlobalScale)
	local Radius = 7.8

	local Icon = Creator.IconsModule:GetImage({
		Icon = Checkbox.CheckboxIcon,
		IconSize = Size - 6,
		IconTheme = Checkbox.Value and Checkbox.EnabledIconColor or Checkbox.DisabledIconColor,
	})
	Icon.AnchorPoint = Vector2.new(0.5, 0.5)
	Icon.Position = UDim2.new(0.5, 0, 0.5, 0)
	Icon.ZIndex = 99999

	local Background = Creator:DynamicShape(Radius, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		ThemeTag = {
			ImageColor3 = Checkbox.Value and Checkbox.EnabledAccentColor or Checkbox.DisabledAccentColor,
		},
		Name = "Background",
	})

	--local Frame = Creator:DynamicShape(Radius, "Squircle", {
	local Frame = Creator:New("TextButton", {
		Size = UDim2.new(0, Size, 0, Size),
		--[[ThemeTag = {
			ImageColor3 = Checkbox.DisabledAccentColor,
		},]]
		BackgroundTransparency = 1,
		Parent = Properties.Parent,
	}, {
		Background,
		Icon,
	})
	--}, true)

	function Checkbox:Set(Value, IgnoreCallback)
		self.Value = Value

		local AccentColor = Creator.ThemeModule:SetThemeTag(
			Frame.Background,
			"ImageColor3",
			Checkbox.Value and Checkbox.EnabledAccentColor or Checkbox.DisabledAccentColor
		)
		local IconColor = Creator.ThemeModule:SetThemeTag(
			Icon,
			"ImageColor3",
			Checkbox.Value and Checkbox.EnabledIconColor or Checkbox.DisabledIconColor
		)

		Creator.TweenModule
			:Tween(Background, 0.09, {
				ImageColor3 = AccentColor.Color,
				ImageTransparency = AccentColor.Transparency,
			})
			:Play()
		Creator.TweenModule
			:Tween(Icon, 0.09, {
				ImageColor3 = IconColor.Color,
				ImageTransparency = IconColor.Transparency,
			})
			:Play()

		if not IgnoreCallback and Checkbox.OnToggle then
			Checkbox.OnToggle(Value)
		end
	end

	local HoldInput
	local Allowed = false

	Creator:AddSignal(Frame.InputBegan, function(Input: InputObject)
		if Creator:IsInputClick(Input) and not Creator:IsInputExist(Input) and not HoldInput then
			HoldInput = Creator:AddInput(Input)

			Allowed = true
		end
	end)
	Creator:AddSignal(Creator.Services.UserInputService.InputEnded, function(Input: InputObject)
		if Creator:IsInputClick(Input) and Creator:IsInputExist(Input) and Creator:CompareInputs(HoldInput, Input) then
			HoldInput = Creator:RemoveInput(Input)
		end
	end)

	Creator:AddSignal(Frame.MouseButton1Click, function()
		if Allowed then
			Checkbox:Set(not Checkbox.Value)

			Allowed = false
		end
	end)

	return Checkbox
end

return CheckboxModule
