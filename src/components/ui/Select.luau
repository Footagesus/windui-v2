local Creator = require(script.Parent.Parent.Parent.modules.creator)
local Types = require(script.Parent.Parent.Parent.types)

type SelectModuleType = {
	New: (self: SelectModuleType, Properties: Types.SelectComponentPropertiesType) -> Types.SelectComponentType,
}

local SelectModule: SelectModuleType = {
	New = nil,
}

local BorderModule = require(script.Parent.Border)

function SelectModule:New(Properties)
	local Select: Types.SelectComponentType = {
		Options = Properties.Options,
		Selected = Properties.Selected,

		TitleColor = Properties.TitleColor or "SelectTitle",
		BackgroundColor = Properties.BackgroundColor or "Select",
		IconColor = Properties.IconColor or "SelectIcon",
		SelectedIconColor = Properties.SelectedIconColor or "Foreground",
		SelectedTitleColor = Properties.SelectedTitleColor or "Foreground",
		BarColor = Properties.BarColor or "SelectBar",

		OnChange = Properties.OnChange,

		Update = nil,
		Select = nil,
		GetOption = nil,

		HolderFrame = nil,
	}

	local OptionsObjects = {}

	local Frame = Creator:DynamicShape(Properties.Window.Radius, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		ThemeTag = {
			ImageColor3 = Select.BackgroundColor,
		},
		Parent = Properties.Parent,
	}, {
		Creator:New("Frame", {
			--Size = UDim2.new(1 - (1 / #Select.Options), 0, 1, 0),
			Size = UDim2.new(1 / #Select.Options, 0, 1, 0),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Name = "BarHolder",
		}),
		Creator:New("Frame", {
			Name = "Content",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			Creator:New("UIListLayout", {
				Padding = UDim.new(0, 0),
				FillDirection = "Horizontal",
				VerticalAlignment = "Center",
				HorizontalFlex = "Fill",
			}),
		}),
	})

	local Highlight = Creator:DynamicShape(Properties.Window.Radius, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		ImageColor3 = Color3.fromHex("#ffffff"),
		ImageTransparency = 1,
		Name = "Highlight",
	})

	local Bar = Creator:DynamicShape(Properties.Window.Radius, "Squircle", {
		Size = UDim2.new(1, -math.round(1.5 * Creator.GlobalScale) * 2, 1, -math.round(1.5 * Creator.GlobalScale) * 2),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ThemeTag = {
			ImageColor3 = Select.BarColor,
		},
		Parent = Frame.BarHolder,
		Name = "Bar",
	}, {
		Creator:New("UIScale", {
			Scale = 1, -- 1.5,
		}),
		Creator:New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Name = "Shadow",
			Visible = false,
		}, {
			Creator:New("UICorner", {
				CornerRadius = UDim.new(0, Properties.Window.Radius),
			}),
			Creator:New("UIShadow", {
				BlurRadius = UDim.new(0, 4),
				ThemeTag = {
					Color = "Hover",
				},
			}),
		}),
		Highlight,

		--BarBorder,
	})

	local BarBorder = not Properties.Window.IsFlat
			and Creator.EditableSupported
			and BorderModule:New({
				IsSlice = true,
				IsChange = true,

				IsTransparent = true,

				Parent = Bar,
			})
		or nil

	local function GetCursorPos(PosX)
		return (PosX - Frame.AbsolutePosition.X) / Frame.AbsoluteSize.X
	end

	local IsHolding = false
	local CursorPosX
	--local CurrentFingerInput
	local TabsHoldInput

	local LastCursorX = 0
	local LastTime = os.clock()
	local Velocity = 0

	Creator:AddSignal(Frame.InputBegan, function(Input: InputObject)
		if Creator:IsInputClick(Input) and not Creator:IsInputExist(Input) and not TabsHoldInput then
			--Creator.CurrentInput = TabsHoldInput
			--CurrentFingerInput = Input

			TabsHoldInput = Creator:AddInput(Input)
			IsHolding = true

			CursorPosX = GetCursorPos(Creator:GetCursor(Input).X)

			local OptionIndex = math.clamp(math.floor(CursorPosX * #Select.Options) + 1, 1, #Select.Options)
			Select:Select(Select:GetOption(OptionIndex))

			Creator.TweenModule:Tween(Highlight, 0.09, { ImageTransparency = 0.88 }):Play()
			if not Properties.Window.IsFlat then
				Creator.TweenModule:CustomTween(Bar.UIScale, 0.55, { Scale = 1.5 }, "Spring")

				if BarBorder then
					Creator.TweenModule:Tween(BarBorder.BlackBorder, 0.2, { ImageTransparency = 0.9 }):Play()
					Creator.TweenModule:Tween(BarBorder.WhiteBorder, 0.2, { ImageTransparency = 0.8 }):Play()
					Creator.TweenModule:Tween(BarBorder.BlackShade, 0.2, { ImageTransparency = 0.78 }):Play()
					Creator.TweenModule:Tween(BarBorder.WhiteShade, 0.2, { ImageTransparency = 0.78 }):Play()
				end
				Bar.Shadow.Visible = true
			end
		end
	end)

	Creator:AddSignal(Creator.Services.UserInputService.InputChanged, function(Input: InputObject)
		if
			Creator:IsInputMove(Input)
			and Creator:IsInputExist(Input)
			and Creator:CompareInputs(TabsHoldInput, Input)
		then
			if not IsHolding then
				return
			end

			CursorPosX = GetCursorPos(Creator:GetCursor(Input).X)

			local CursorX = Creator:GetCursor(Input).X
			local Now = os.clock()
			local Dt = math.max(Now - LastTime, 1 / 240)

			local InstantVelocity = math.abs(CursorX - LastCursorX) / Dt

			Velocity = Velocity + (InstantVelocity - Velocity) * 0.35

			LastCursorX = CursorX
			LastTime = Now

			local Alpha = math.clamp(Velocity / 2000, 0, 1)
			local Max = not Properties.Window.IsFlat and 0.65 or 0.3
			local Min = not Properties.Window.IsFlat and 0.14 or 0.1
			local TweenTime = (Max - (Max - Min) * Alpha)

			local OptionIndex = math.clamp(math.floor(CursorPosX * #Select.Options) + 1, 1, #Select.Options)
			Select:Select(Select:GetOption(OptionIndex), nil, TweenTime)
		end
	end)

	Creator:AddSignal(Creator.Services.UserInputService.InputEnded, function(Input: InputObject)
		if
			Creator:IsInputClick(Input)
			and Creator:IsInputExist(Input)
			and Creator:CompareInputs(TabsHoldInput, Input)
		then
			if not IsHolding then
				return
			end

			IsHolding = false
			--Creator.CurrentInput = nil
			TabsHoldInput = Creator:RemoveInput(Input)

			Creator.TweenModule:Tween(Highlight, 0.09, { ImageTransparency = 1 }):Play()
			if not Properties.Window.IsFlat then
				Creator.TweenModule
					:Tween(Bar.UIScale, 0.54, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					:Play()

				if BarBorder then
					Creator.TweenModule:Tween(BarBorder.BlackBorder, 0.2, { ImageTransparency = 1 }):Play()
					Creator.TweenModule:Tween(BarBorder.WhiteBorder, 0.2, { ImageTransparency = 1 }):Play()
					Creator.TweenModule:Tween(BarBorder.BlackShade, 0.2, { ImageTransparency = 1 }):Play()
					Creator.TweenModule:Tween(BarBorder.WhiteShade, 0.2, { ImageTransparency = 1 }):Play()
				end
				--Bar.Border.Visible = false
				Bar.Shadow.Visible = false
			end
		end
	end)

	function Select:Update(Options)
		self.Options = Options

		OptionsObjects = {}

		for _, Child in next, Frame.Content:GetChildren() do
			if not table.find({ "UIListLayout" }, Child.ClassName) then
				Child:Destroy()
			end
		end

		for Index, Option in next, Options do
			local Icon
			local Title = Option

			--local Index = Creator:GenerateGUID()

			if typeof(Option) == "table" then
				Title = Option.Title
				Icon = Option.Icon
			end

			local HStack = Creator:New("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Name = "Option",
				Parent = Frame.Content,
			}, {
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					VerticalAlignment = "Center",
					HorizontalAlignment = "Center",
				}),
				Creator:New("TextLabel", {
					AutomaticSize = "XY",
					BackgroundTransparency = 1,
					Text = Title,
					Name = "Title",
					TextSize = 13,
					FontFace = Creator:SetFont("Medium"),
					ThemeTag = {
						TextColor3 = Select.TitleColor,
					},
				}),
			})

			OptionsObjects[Index] = { Title = Title, Icon = Icon, Frame = HStack, Index = Index }

			--[[Creator:AddSignal(HStack.InputBegan, function(Input: InputObject)
				if
					Input.UserInputType == Enum.UserInputType.Touch
					or Input.UserInputType == Enum.UserInputType.MouseButton1
				then
					if Creator.CurrentInput and Creator.CurrentInput ~= TabsHoldInput then
						return
					end

					Creator.CurrentInput = TabsHoldInput
					IsHolding = true
				end

				if
					Input.UserInputType == Enum.UserInputType.Touch
					or Input.UserInputType == Enum.UserInputType.MouseButton1
					or Input.UserInputType == Enum.UserInputType.MouseMovement
				then
					if IsHolding then
						if self.Selected ~= Title then
							Select:Select(Title)
						end

						-- hold
						Creator.TweenModule:CustomTween(Bar.UIScale, 0.5, { Scale = 1.5 }, "Spring")
					end
				end
			end)

			Creator:AddSignal(Creator.Services.UserInputService.InputEnded, function(Input: InputObject)
				if
					Input.UserInputType == Enum.UserInputType.Touch
					or Input.UserInputType == Enum.UserInputType.MouseButton1
				then
					if Creator.CurrentInput and Creator.CurrentInput ~= TabsHoldInput then
						return
					end

					Creator.CurrentInput = nil
					IsHolding = false

					-- release
					Creator.TweenModule
						:Tween(Bar.UIScale, 0.54, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
						:Play()
				end
			end)]]
		end

		return self
	end

	function Select:Select(NewOption, IsNoAnim, TweenTime)
		self.Selected = NewOption

		if self.OnChange then
			self.OnChange(NewOption)
		end

		for Index, Option in next, OptionsObjects do
			if Option.Title == NewOption then
				local PosX = ((Index - 1) / (#Select.Options - 1))
				--Frame.BarHolder.Position = UDim2.new(PosX - (((PosX - 0.5) * 2) * (1 / #Select.Options / 2)), 0, 0.5, 0)
				Creator.TweenModule
					:Tween(
						Frame.BarHolder,
						IsNoAnim and 0 or (TweenTime or 0.4),
						{ Position = UDim2.new(PosX - (((PosX - 0.5) * 2) * (1 / #Select.Options / 2)), 0, 0.5, 0) },
						Enum.EasingStyle.Quint,
						Enum.EasingDirection.Out
					)
					:Play()

				local SelectedTitleColor =
					Creator.ThemeModule:SetThemeTag(Option.Frame.Title, "TextColor3", Select.SelectedTitleColor)
				Creator.TweenModule
					:Tween(Option.Frame.Title, IsNoAnim and 0 or 0.12, {
						TextColor3 = SelectedTitleColor.Color,
						TextTransparency = SelectedTitleColor.Transparency,
					})
					:Play()

				if Option.Icon then
					local SelectedIconColor =
						Creator.ThemeModule:SetThemeTag(Option.Frame.Icon, "ImageColor3", Select.SelectedIconColor)
					Creator.TweenModule
						:Tween(Option.Frame.Icon, IsNoAnim and 0 or 0.12, {
							ImageColor3 = SelectedIconColor.Color,
							ImageTransparency = SelectedIconColor.Transparency,
						})
						:Play()
				end
			else
				local TitleColor = Creator.ThemeModule:SetThemeTag(Option.Frame.Title, "TextColor3", Select.TitleColor)
				Creator.TweenModule
					:Tween(Option.Frame.Title, IsNoAnim and 0 or 0.12, {
						TextColor3 = TitleColor.Color,
						TextTransparency = TitleColor.Transparency,
					})
					:Play()

				if Option.Icon then
					local IconColor =
						Creator.ThemeModule:SetThemeTag(Option.Frame.Icon, "ImageColor3", Select.IconColor)
					Creator.TweenModule
						:Tween(Option.Frame.Icon, IsNoAnim and 0 or 0.12, {
							ImageColor3 = IconColor.Color,
							ImageTransparency = IconColor.Transparency,
						})
						:Play()
				end
			end
		end

		return self
	end

	function Select:GetOption(Index)
		local Option = self.Options[Index]
		if typeof(Option) == "table" then
			return Option.Title
		end
		return Option
	end

	Select:Update(Select.Options)
	Select:Select(Select.Selected, true)

	Select.HolderFrame = Frame

	return Select
end

return SelectModule
