local Types = require(script.Parent.Parent.Parent.types)
local Creator = require(script.Parent.Parent.Parent.modules.creator)

type SelfBottomButtonModuleType = {
	Holder: TextButton,
	Enabled: boolean,
	New: (self: SelfBottomButtonModuleType, Properties: Types.BottomButtonPropertiesType) -> Types.BottomButtonType,
	AllButtons: { Types.BottomButtonType },
	Hide: (self: SelfBottomButtonModuleType) -> SelfBottomButtonModuleType,
	Show: (self: SelfBottomButtonModuleType) -> SelfBottomButtonModuleType,
	CurrentIndex: number?,
	Index: string,
	Size: number,
	Padding: number,
}

type BottomButtonModuleType = {
	--Size: number,
	--Padding: number,
	--New: (self: BottomButtonModuleType, Properties: Types.BottomButtonPropertiesType) -> Types.BottomButtonType,
	Init: (self: BottomButtonModuleType, Properties: { Holder: Frame }) -> SelfBottomButtonModuleType,

	--Hide: (self: BottomButtonModuleType) -> BottomButtonModuleType,
	--Show: (self: BottomButtonModuleType) -> BottomButtonModuleType,

	--AllButtons: { Types.BottomButtonType },

	--Holder: TextButton?,
	--Enabled: boolean,

	--CurrentIndex: number,
}

local BottomButtonModule: BottomButtonModuleType = {
	--Size = 38,
	--Padding = 8,
	New = nil,
	Init = nil,

	--Hide = nil,
	--Show = nil,

	--AllButtons = {},

	--Holder = nil,
	--Enabled = false,

	--CurrentIndex = nil,

	--Index = Creator:GenerateGUID(),
}

local function GetCursorPos(PosX, Frame)
	return (PosX - Frame.AbsolutePosition.X) / Frame.AbsoluteSize.X
end

local function ResetOption(Option, NoColor)
	local IconColor
	local TitleColor
	if not NoColor then
		IconColor = Creator.ThemeModule:SetThemeTag(Option.IconFrame, "ImageColor3", "BottomButtonIcon")
		TitleColor = Creator.ThemeModule:SetThemeTag(Option.TitleFrame, "TextColor3", "BottomButtonTitle")
	end

	Creator.TweenModule
		:Tween(Option.IconFrame, 0.5, {
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),

			ImageColor3 = not NoColor and IconColor.Color or nil,
			ImageTransparency = not NoColor and IconColor.Transparency or nil,
		}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
		:Play()

	Creator.TweenModule
		:Tween(Option.IconFrame.UIScale, 0.5, {
			Scale = 1,
		}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
		:Play()

	Creator.TweenModule:Tween(Option.TitleFrame, 0.22, {
		Position = UDim2.new(0.5, 0, 0.5, 0),
		TextColor3 = not NoColor and TitleColor.Color or nil,
		TextTransparency = not NoColor and TitleColor.Transparency or nil,
	}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
end

function BottomButtonModule:Init(Properties)
	local Self: SelfBottomButtonModuleType = {
		Index = Creator:GenerateGUID(),
		Holder = Properties.Holder,
		Enabled = false,
		New = nil,
		AllButtons = {},
		Hide = nil,
		Show = nil,
		CurrentIndex = nil,
		Size = 38,
		Padding = 8,
	}
	--Self.Holder = Properties.Holder

	--local PosX

	--local CurrentIndex

	local function OnHold(Input: InputObject)
		if Self.Enabled and (Creator:IsInputMove(Input)) then
			local OptionIndex = math.clamp(
				math.floor(GetCursorPos(Creator:GetCursor(Input).X, Self.Holder) * #Self.AllButtons) + 1,
				1,
				#Self.AllButtons
			)

			if Properties.Window and Properties.Window.ActiveDialogs then
				Properties.Window:ShowSomething()
				Properties.Window.ActiveDialogs[Self.Index] = Self
			end

			if OptionIndex and Self.AllButtons[OptionIndex] and Self.AllButtons[OptionIndex].IconFrame then
				local MovePercent = GetCursorPos(Creator:GetCursor(Input).X, Self.AllButtons[OptionIndex].Frame)

				if MovePercent >= 0 and MovePercent <= 1 then
					--local Dist = (MovePercent - 0.5) * 2

					if Self.CurrentIndex and Self.CurrentIndex == OptionIndex then
						return
					end

					Self.CurrentIndex = OptionIndex

					if Self.CurrentIndex then
						local HoverIconColor = Creator.ThemeModule:SetThemeTag(
							Self.AllButtons[OptionIndex].IconFrame,
							"ImageColor3",
							"BottomButtonHoverIcon"
						)
						local HoverTitleColor = Creator.ThemeModule:SetThemeTag(
							Self.AllButtons[OptionIndex].TitleFrame,
							"TextColor3",
							"BottomButtonHoverTitle"
						)

						local UIScale = Self.AllButtons[OptionIndex].IconFrame:FindFirstChild("UIScale")

						Creator.TweenModule:CustomTween(UIScale, 0.55, {
							Scale = 1.7,
						}, "Spring")
						Creator.TweenModule:CustomTween(Self.AllButtons[OptionIndex].IconFrame, 0.54, {
							Position = UDim2.new(0.5, 0, -1.53, 0),

							ImageColor3 = HoverIconColor.Color,
							ImageTransparency = HoverIconColor.Transparency,
						}, "Spring")
						Creator.TweenModule:Tween(Self.AllButtons[OptionIndex].TitleFrame, 0.28, {
							Position = UDim2.new(0.5, 0, -1.53, Self.Size),
							TextColor3 = HoverTitleColor.Color,
							TextTransparency = HoverTitleColor.Transparency,
						}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
					end
				end
			end

			for Index, Option in next, Self.AllButtons do
				if Index ~= OptionIndex then
					ResetOption(Option)
				end
			end
		end
	end

	Creator:AddSignal(Self.Holder.InputChanged, OnHold)
	Creator:AddSignal(Self.Holder.InputBegan, OnHold)

	Creator:AddSignal(Self.Holder.InputEnded, function(Input: InputObject)
		if Self.Enabled and Creator:IsInputMove(Input) then
			if Properties.Window and Properties.Window.ActiveDialogs then
				Properties.Window.ActiveDialogs[Self.Index] = nil

				if next(Properties.Window.ActiveDialogs) == nil then
					Properties.Window:HideSomething()
				end
			end

			Self.CurrentIndex = nil

			for _, Option in next, Self.AllButtons do
				ResetOption(Option)
			end
		end
	end)

	Creator:AddSignal(Self.Holder.MouseButton1Click, function()
		--print("A")
		if Self.CurrentIndex and Self.AllButtons[Self.CurrentIndex].OnClick then
			--print("B")
			pcall(function(...)
				return Self.AllButtons[Self.CurrentIndex].OnClick()
			end)
		end
	end)

	---

	function Self:Hide()
		Self.CurrentIndex = nil

		for _, Option in next, Self.AllButtons do
			ResetOption(Option)

			local IconColor = Creator.ThemeModule:SetThemeTag(Option.IconFrame, "ImageColor3", "BottomButtonHiddenIcon")

			Creator.TweenModule
				:Tween(Option.IconFrame, 0.16, {
					ImageColor3 = IconColor.Color,
					ImageTransparency = IconColor.Transparency,
				}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
				:Play()
		end

		return Self
	end
	function Self:Show()
		for _, Option in next, Self.AllButtons do
			ResetOption(Option, true)

			local IconColor = Creator.ThemeModule:SetThemeTag(Option.IconFrame, "ImageColor3", "BottomButtonIcon")

			Creator.TweenModule
				:Tween(Option.IconFrame, 0.22, {
					ImageColor3 = IconColor.Color,
					ImageTransparency = IconColor.Transparency,
				}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
				:Play()
		end

		return Self
	end

	function Self:New(Properties)
		local BottomButton: Types.BottomButtonType = {
			Index = Creator:GenerateGUID(),

			Title = Properties.Title or "Button",
			Icon = Properties.Icon or "sfsymbols:questionmark",
			IconSize = Properties.IconSize or 24,

			Frame = nil,
			IconFrame = nil,
			TitleFrame = nil,

			OnClick = Properties.OnClick,
		}

		local Icon = Creator.IconsModule:GetImage({
			Icon = BottomButton.Icon,
			IconSize = BottomButton.IconSize,
			IconTheme = "BottomButtonHiddenIcon",
		})
		Icon.AnchorPoint = Vector2.new(0.5, 0.5)
		Icon.Position = UDim2.new(0.5, 0, 0.5, 0)

		Creator:New("UIScale", {
			Scale = 1,
			Parent = Icon,
		})

		local Title = Creator:New("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			BackgroundTransparency = 1,
			Text = BottomButton.Title,
			TextSize = 16,
			FontFace = Creator:SetFont("Medium"),
			ThemeTag = {
				TextColor3 = "BottomButtonTitle",
			},
			TextXAlignment = "Center",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
		})

		local Frame = Creator:New("Frame", {
			Size = UDim2.new(0, Self.Size, 0, Self.Size),
			BackgroundTransparency = 1,
			Parent = Self.Holder,
		}, {
			Icon,
			Title,
		})

		BottomButton.Frame = Frame._Instance
		BottomButton.IconFrame = Icon._Instance
		BottomButton.TitleFrame = Title._Instance

		Self.AllButtons[#Self.AllButtons + 1] = BottomButton

		return BottomButton
	end

	return Self
end

return BottomButtonModule
