local Creator = require(script.Parent.Parent.Parent.modules.creator)
local Types = require(script.Parent.Parent.Parent.types)

export type DropdownModuleType = {
	New: (self: DropdownModuleType, Properties: Types.DropdownComponentPropertiesType) -> Types.DropdownComponentType,
}

local DropdownModule: DropdownModuleType = {
	New = nil,
}

function DropdownModule:New(Properties)
	local Dropdown: Types.DropdownComponentType = {
		Index = Creator:GenerateGUID(),

		Options = Properties.Options or {},
		Selected = Properties.Selected,

		Advanced = Properties.Advanced or false,

		IsSearchBar = Properties.IsSearchBar or false,

		IsMulti = Properties.IsMulti or false,
		AllowNone = Properties.AllowNone ~= false,

		Width = Properties.Width or 240,

		Padding = math.round(4 * Creator.GlobalScale),

		MenuColor = Properties.MenuColor or "Dropdown",
		IsTween = Properties.IsTween ~= false,

		Radius = Properties.Window.ElementRadius + 4,

		Open = nil,
		Close = nil,

		Set = nil,
		SetOptions = nil,
		Select = nil,
		Refresh = nil,
	}

	if Dropdown.IsMulti and not Dropdown.Selected then
		Dropdown.Selected = {}
	end

	local MaxHeight = 600

	local OptionsObjects = {}
	--local SelectedOptions = typeof(Dropdown.Selected) == "table" and Dropdown.Selected or {}
	local SelectedOptions = {}

	local Opened = false
	local IsClosing = false

	--local Inset = Creator:GetPaddingByScreenRadius(Properties.Window.Radius, Dropdown.Padding)

	local Content = Creator:New("ScrollingFrame", {
		Size = UDim2.new(0, Dropdown.Width, 0, 0),
		--AutomaticSize = "Y",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		ScrollingDirection = "Y",
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(1, 0, 0, 0),
		AutomaticCanvasSize = "Y",
		ScrollBarImageTransparency = 1,
	}, {
		Creator:New("UIListLayout", {
			FillDirection = "Vertical",
			HorizontalAlignment = "Center",
			VerticalAlignment = "Top",
			Padding = UDim.new(0, math.round(2.5 * Creator.GlobalScale)),
		}),
		Creator:New("UIPadding", {
			PaddingTop = UDim.new(0, Dropdown.Padding),
			PaddingLeft = UDim.new(0, Dropdown.Padding),
			PaddingRight = UDim.new(0, Dropdown.Padding),
			PaddingBottom = UDim.new(0, Dropdown.Padding),
		}),
	})

	local MenuBackground, MenuBackgroundWrapper = Creator:DynamicShape(9999, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		Name = "Background",
		--[[ThemeTag = {
			ImageColor3 = "DropdownHidden",
		},]]
		ImageColor3 = Color3.fromHex("#FFFFFF"),
	})

	local Menu, _MenuWrapper = Creator:New("Frame", {
		Size = UDim2.new(
			0,
			math.round(Properties.HoldFrame.AbsoluteSize.X / Creator.UIScale),
			0,
			math.round(Properties.HoldFrame.AbsoluteSize.Y / Creator.UIScale)
		),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Name = "Background",
		--ImageTransparency = 1,
		BackgroundTransparency = 1,
		--ThemeTag = {
		--	ImageColor3 = "DropdownHidden",
		--},
		--Visible = false,
	}, {
		Creator:New("CanvasGroup", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			ThemeTag = {
				GroupColor3 = "DropdownHidden",
			},
			Name = "Background",
		}, {
			Creator:New("Frame", {
				Name = "Fallback",
				Size = UDim2.new(1, -2, 1, -2),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromHex("#FFFFFF"),
				--ThemeTag = {
				--BackgroundColor3 = "Dropdown",
				--},
				Visible = Creator.EditableSupported,
			}, {
				Creator:New("UICorner", {
					CornerRadius = UDim.new(1, 0),
				}),
			}),
			MenuBackground,
		}),

		Creator:New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Name = "Shadow",
			ZIndex = -9,
		}, {

			Creator:New("UIShadow", {

				BlurRadius = UDim.new(0, 48),
				ThemeTag = {
					Color = "ShadowHidden",
				},
				ShowBehindParent = false,
			}),
			Creator:New("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}),
			Creator:New("UIBlur", {
				Strength = "Medium",
				Transparency = 1,
			}),
		}),
		--
		Creator:New("CanvasGroup", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Name = "Transparency",
			GroupTransparency = 1,
		}, {
			Creator:New("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}),
		}),
		Creator:New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Name = "Static",
		}, {
			Content,
		}),
	})

	local Holder = Creator:New("Frame", {
		--[[Size = UDim2.new(
			0,
			math.round(Properties.HoldFrame.AbsoluteSize.X / Creator.UIScale),
			0,
			math.round(Properties.HoldFrame.AbsoluteSize.Y / Creator.UIScale)
		),]]
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 0, 0, 0),
		AnchorPoint = Vector2.new(1, 0),
		Visible = false,
		Position = UDim2.new(
			0,
			math.round(Properties.HoldFrame.AbsolutePosition.X / Creator.UIScale)
				+ math.round(Properties.HoldFrame.AbsoluteSize.X / Creator.UIScale),
			0,
			math.round(Properties.HoldFrame.AbsolutePosition.Y / Creator.UIScale)
		),
		ZIndex = 999999999,
		Parent = Properties.Library.ScreenGui.Overlay,
	}, {
		Menu,
		Creator:New("Frame", {
			Size = UDim2.new(0, Dropdown.Width, 0, 0),
			Position = UDim2.new(1, 0, 0, ((Content.AbsoluteSize.Y / Creator.UIScale) / 2)),
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0.5),
			Name = "Pos",
		}),
	})

	local function GetMenuPos()
		local Inset = Creator:GetPaddingByScreenRadius(Dropdown.Radius, Dropdown.Padding)

		local Pos = UDim2.new(1, 0, 0, ((Content.AbsoluteSize.Y / Creator.UIScale) / 2))

		local TopLeft, _RightBottom = Creator.Services.GuiService:GetGuiInset()
		local Left = Properties.Library.ScreenGui.AbsoluteSize.X
			- Properties.Library.ScreenGui.Calibrate.AbsolutePosition.X

		local Offset = Vector2.zero

		local AbPos = Holder.Pos.AbsolutePosition
		local Size = UDim2.new(
			0,
			Dropdown.Width,
			0,
			math.min(Content.UIListLayout.AbsoluteContentSize.Y / Creator.UIScale + (Dropdown.Padding * 2), MaxHeight)
		)

		local ScreenSize = Properties.Library.ScreenGui.AbsoluteSize

		--local X =  AbPos.X
		local ScreenSizeWithInsets =
			Vector2.new(ScreenSize.X - Size.X.Offset - Inset - Left, ScreenSize.Y - Size.Y.Offset - Inset - TopLeft.Y)

		MaxHeight = ScreenSize.Y - Inset - Inset

		if AbPos.X > ScreenSizeWithInsets.X then
			Offset = Vector2.new((ScreenSizeWithInsets.X - AbPos.X), Offset.Y)
		elseif AbPos.X + Left < Inset then
			Offset = Vector2.new(-AbPos.X + Inset - Left, Offset.Y)
		end

		if AbPos.Y > ScreenSizeWithInsets.Y then
			Offset = Vector2.new(Offset.X, (ScreenSizeWithInsets.Y - AbPos.Y))
		elseif AbPos.Y + TopLeft.Y < Inset then
			Offset = Vector2.new(Offset.X, -AbPos.Y - TopLeft.Y + Inset)
		end

		Pos = Pos + UDim2.new(0, Offset.X, 0, Offset.Y)

		--print(Offset, TopLeft)
		--print(Left, Inset, Properties.Creator.ScreenRadius)

		return Pos
	end

	local function ResetPos()
		local TopRight = Properties.Library.ScreenGui.Calibrate.AbsolutePosition
		local Left = Properties.Library.ScreenGui.AbsoluteSize.X
			- Properties.Library.ScreenGui.Calibrate.AbsolutePosition.X

		Holder.Size = UDim2.new(
			0,
			math.round(Properties.HoldFrame.AbsoluteSize.X / Creator.UIScale),
			0,
			math.round(Properties.HoldFrame.AbsoluteSize.Y / Creator.UIScale)
		)
		Holder.Position = UDim2.new(
			0,
			math.round(Properties.HoldFrame.AbsolutePosition.X / Creator.UIScale)
				+ (Properties.HoldFrame.Visible and math.round(Properties.HoldFrame.AbsoluteSize.X / Creator.UIScale) or 0)
				+ Left,
			0,
			math.round(Properties.HoldFrame.AbsolutePosition.Y / Creator.UIScale) - TopRight.Y
		)
		if Opened and not IsClosing then
			Menu.Position = GetMenuPos()
		end
		if not Opened and not IsClosing then
			Menu.Position = UDim2.new(1, 0, 0.5, 0)
		end
	end

	local function ResetContentSize()
		Content.Size = UDim2.new(
			0,
			Dropdown.Width,
			0,
			math.min(Content.UIListLayout.AbsoluteContentSize.Y / Creator.UIScale + (Dropdown.Padding * 2), MaxHeight)
		)

		--print(Content.Size)
	end

	Creator:AddSignal(Properties.HoldFrame:GetPropertyChangedSignal("AbsolutePosition"), ResetPos)
	ResetPos()

	Creator:AddSignal(Content.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), ResetContentSize)
	ResetContentSize()
	--

	function Dropdown:Open()
		--MenuWrapper:SetRadius(9999, true, 0.095 + 0.12, "Squircle")
		Opened = true
		IsClosing = nil

		Holder.Visible = true

		Content.Parent = Menu:FindFirstChild("Transparency")
		Content.Visible = true

		GetMenuPos()
		ResetContentSize()

		Properties.Window.ActiveDialogs[Dropdown.Index] = Dropdown
		Properties.Window:ShowSomething()

		local MenuColor = Creator.ThemeModule:SetThemeTag(Menu.Background, "GroupColor3", Dropdown.MenuColor)

		Creator.TweenModule
			:Tween(Menu.Background, 0.11, {
				GroupColor3 = MenuColor.Color,
				GroupTransparency = MenuColor.Transparency,
			})
			:Play()

		task.spawn(function()
			task.wait(0.11 - 0.06)

			--local MenuFallbackColor = Creator.ThemeModule:SetThemeTag(Menu.Fallback, "BackgroundColor3", "Dropdown")

			--[[Creator.TweenModule
				:Tween(Menu.Fallback, 0.11, {
					ImageColor3 = MenuFallbackColor.Color,
					ImageTransparency = MenuFallbackColor.Transparency,
				})
				:Play()]]
			--Menu.Fallback.BackgroundColor3 = MenuFallbackColor.Color
			--Menu.Fallback.BackgroundTransparency = MenuFallbackColor.Transparency

			--Menu.Fallback.Visible = true
		end)

		local ShadowColor = Creator.ThemeModule:SetThemeTag(Menu.Shadow.UIShadow, "Color", "Shadow")

		Creator.TweenModule
			:Tween(Menu.Shadow.UIShadow, 0.11, {
				Color = ShadowColor.Color,
				Transparency = ShadowColor.Transparency,
			})
			:Play()

		Creator.TweenModule
			:Tween(Menu.Shadow.UIBlur, 0.11, {
				Transparency = 0,
			})
			:Play()

		Creator.TweenModule
			:Tween(Menu:FindFirstChild("Transparency"), 0.56, {
				GroupTransparency = 0,
			})
			:Play()

		local SizeTween = Creator.TweenModule:Tween(Menu, 0.6, {
			Size = UDim2.new(
				0,
				math.round(Properties.HoldFrame.AbsoluteSize.X / Creator.UIScale) / 2,
				0,
				math.round(Properties.HoldFrame.AbsoluteSize.X / Creator.UIScale) / 1.75
			),
		}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
		SizeTween:Play()
		Creator.TweenModule:CustomTween(Menu, 0.6, {
			Position = GetMenuPos(),
		}, "Spring")

		task.spawn(function()
			task.wait(0.09)
			if not IsClosing then
				SizeTween:Pause()
				--SizeTween = nil

				Creator.TweenModule
					:Tween(Menu, 0.49, {
						Size = UDim2.new(0, Dropdown.Width, 0, Content.AbsoluteSize.Y / Creator.UIScale),
					}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					:Play()

				task.spawn(function()
					task.wait(0.08)

					if not IsClosing then
						--MenuWrapper:SetType("Squircle")
						--MenuWrapper:SetRadius(Properties.Window.Radius, true, 0.45)
						MenuBackgroundWrapper:SetRadius(Menu.Size.Y.Offset / 2)
						MenuBackgroundWrapper:SetRadius(Dropdown.Radius, true, 0.45)

						Menu:FindFirstChild("Transparency").UICorner.CornerRadius = UDim.new(0, Menu.Size.Y.Offset / 2)

						Creator.TweenModule
							:Tween(Menu:FindFirstChild("Transparency").UICorner, 0.45, {
								CornerRadius = UDim.new(0, Dropdown.Radius),
							}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
							:Play()

						Menu.Shadow.UICorner.CornerRadius = UDim.new(0, Menu.Size.Y.Offset / 2)

						Creator.TweenModule
							:Tween(Menu.Shadow.UICorner, 0.45, {
								CornerRadius = UDim.new(0, Dropdown.Radius),
							}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
							:Play()

						Menu.Background.Fallback.UICorner.CornerRadius = UDim.new(0, Menu.Size.Y.Offset / 2)

						Creator.TweenModule
							:Tween(Menu.Background.Fallback.UICorner, 0.45, {
								CornerRadius = UDim.new(0, Dropdown.Radius),
							}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
							:Play()
					end
				end)
				task.spawn(function()
					task.wait(0.43)

					if not IsClosing then
						Content.Parent = Menu.Static
					end
				end)
			end
		end)

		if Properties.OnOpen then
			Properties.OnOpen()
		end

		return self
	end

	function Dropdown:Close()
		local CurrentClosingID = Creator:GenerateGUID()

		IsClosing = CurrentClosingID

		Content.Parent = Menu:FindFirstChild("Transparency")

		Properties.Window.ActiveDialogs[Dropdown.Index] = nil
		if next(Properties.Window.ActiveDialogs) == nil then
			Properties.Window:HideSomething()
		end

		Creator.TweenModule
			:Tween(Menu, 0.3, {
				Size = UDim2.new(
					0,
					math.round(Properties.HoldFrame.AbsoluteSize.X / Creator.UIScale),
					0,
					math.round(Properties.HoldFrame.AbsoluteSize.Y / Creator.UIScale)
				),
				--Position = UDim2.new(0, 0, 0, (Content.AbsoluteSize.Y / Creator.UIScale) / 2),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			:Play()

		Creator.TweenModule
			:Tween(Menu:FindFirstChild("Transparency"), 0.3, {
				GroupTransparency = 1,
			})
			:Play()

		local ShadowColor = Creator.ThemeModule:SetThemeTag(Menu.Shadow.UIShadow, "Color", "ShadowHidden")

		Creator.TweenModule
			:Tween(Menu.Shadow.UIShadow, 0.11, {
				Color = ShadowColor.Color,
				Transparency = ShadowColor.Transparency,
			})
			:Play()

		task.spawn(function()
			task.wait(0.3)

			if IsClosing == CurrentClosingID then
				Content.Visible = false
			end
		end)

		task.spawn(function()
			--task.wait(0.72 - 0.3)

			if Properties.OnFullClose then
				Properties.OnFullClose()
			end
		end)

		task.spawn(function()
			task.wait(0.09)

			if IsClosing == CurrentClosingID then
				Creator.TweenModule:CustomTween(Menu, 1.1, {
					Position = UDim2.new(1, 0, 0.5, 0),
				}, "Spring")

				--MenuWrapper:SetType("SquircleH")
				--MenuWrapper:SetRadius(9999, true, 0.45)
				MenuBackgroundWrapper:SetRadius(9999, true, 0.45)

				Creator.TweenModule
					:Tween(Menu:FindFirstChild("Transparency").UICorner, 0.45, {
						CornerRadius = UDim.new(1, 0),
					}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					:Play()

				Creator.TweenModule
					:Tween(Menu.Shadow.UICorner, 0.45, {
						CornerRadius = UDim.new(1, 0),
					}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					:Play()

				Creator.TweenModule
					:Tween(Menu.Background.Fallback.UICorner, 0.45, {
						CornerRadius = UDim.new(1, 0),
					}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					:Play()

				Creator.TweenModule
					:Tween(Menu.Shadow.UIBlur, 0.11, {
						Transparency = 1,
					})
					:Play()

				task.spawn(function()
					--task.wait(0.72 - 0.)

					if IsClosing == CurrentClosingID then
						local MenuColor =
							Creator.ThemeModule:SetThemeTag(Menu.Background, "GroupColor3", "DropdownHidden")

						Creator.TweenModule
							:Tween(Menu.Background, 0.3, {
								GroupColor3 = MenuColor.Color,
								GroupTransparency = MenuColor.Transparency,
							}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
							:Play()

						--[[local MenuFallbackColor =
							Creator.ThemeModule:SetThemeTag(Menu.Fallback, "BackgroundColor3", "DropdownHidden")

						Menu.Fallback.BackgroundColor3 = MenuFallbackColor.Color
						Menu.Fallback.BackgroundTransparency = MenuFallbackColor.Transparency]]

						--Menu.Fallback.Visible = false
					end
				end)

				task.spawn(function()
					task.wait(0.75)

					if IsClosing == CurrentClosingID then
						Opened = false
						Holder.Visible = false

						IsClosing = nil
					end
				end)
			end
		end)

		return self
	end

	local function FindOption(Option)
		for _, OptionObject in next, OptionsObjects do
			if OptionObject.Title == Option then
				return OptionObject
			end
		end

		return nil
	end

	function Dropdown:Set(NewOption, IgnoreCallback)
		if self.Advanced then
			return
		end
		if not self.IsMulti and typeof(NewOption) == "table" then
			return
		end

		if not self.IsMulti and not self.AllowNone and (NewOption == nil or NewOption == "") then
			NewOption = self.Selected
		end

		if Dropdown.IsMulti then
			local NewSelectedOptions = {}

			if typeof(NewOption) == "string" then
				local CurrentOption = FindOption(NewOption)
				if CurrentOption then
					NewSelectedOptions[CurrentOption.Index] = CurrentOption.Title
				end
			else
				for _, Opt in next, NewOption or {} do
					local CurrentOption = FindOption(Opt)
					if CurrentOption then
						NewSelectedOptions[CurrentOption.Index] = CurrentOption.Title
					end
				end
			end

			SelectedOptions = NewSelectedOptions
		end

		self.Selected = self.IsMulti and SelectedOptions or NewOption

		local PrettyValue = {}

		if self.IsMulti then
			for _, Val in next, self.Selected do
				table.insert(PrettyValue, Val)
			end
		end

		self.Value = self.IsMulti and PrettyValue or self.Selected

		if not IgnoreCallback and Properties.OnChange then
			Properties.OnChange(self.Value)
		end

		for _, Option in next, OptionsObjects do
			if (self.IsMulti and SelectedOptions[Option.Index] or nil) or (self.Selected == Option.Title) then
				Option.Selected = true
				Option:Set("Selected")

				--[[if self.IsMulti then
					SelectedOptions[Option.Index] = Option
				else
					self.Selected = Option
				end]]
			else
				Option.Selected = false
				Option:Set("")

				--[[if self.IsMulti then
					SelectedOptions[Option.Index] = nil
				else
					self.Selected = nil
				end]]
			end
		end

		if Properties.OnChange2 then
			Properties.OnChange2(self.Value)
		end

		if Properties.Config then
			Properties.Config:SaveChanges(Properties)
		end

		return self
	end

	function Dropdown:SetOptions(Options)
		self.Options = Options

		OptionsObjects = {}

		for _, Child in next, Content:GetChildren() do
			if not table.find({ "UIListLayout", "UIPadding" }, Child.ClassName) then
				Child:Destroy()
			end
		end

		for _, NewOption in next, self.Options do
			local OptionConfig = typeof(NewOption) == "table" and NewOption or {}

			local Option = {
				Index = Creator:GenerateGUID(),

				Title = OptionConfig.Title or NewOption,
				Icon = OptionConfig.Icon or nil,
				Content = OptionConfig.Content or nil,
				OnClick = OptionConfig.OnClick or nil,

				Color = OptionConfig.Color,

				Selected = false,
				IconSize = math.round(12 * Creator.GlobalScale),

				OptionColor = OptionConfig.OptionColor or "DropdownOption",
				IconColor = OptionConfig.IconColor or "DropdownOptionIcon",
				TitleColor = OptionConfig.TitleColor or "DropdownOptionTitle",
				ContentColor = OptionConfig.ContentColor or "DropdownOptionContent",
				CheckmarkIconColor = OptionConfig.CheckmarkIconColor or "DropdownOptionCheckmarkIcon",

				SelectedOptionColor = OptionConfig.SelectedOptionColor or "DropdownOptionSelected",
				SelectedIconColor = OptionConfig.SelectedIconColor or "DropdownOptionIconSelected",
				SelectedTitleColor = OptionConfig.SelectedTitleColor or "DropdownOptionTitleSelected",
				SelectedContentColor = OptionConfig.SelectedContentColor or "DropdownOptionContentSelected",
				SelectedCheckmarkIconColor = OptionConfig.SelectedCheckmarkIconColor
					or "DropdownOptionCheckmarkIconSelected",
			}

			local _Hovering = false

			if Dropdown.Advanced then
				Option.OptionColor = Option.SelectedOptionColor
				Option.IconColor = Option.SelectedIconColor
				Option.TitleColor = Option.SelectedTitleColor
				Option.ContentColor = Option.SelectedContentColor
				Option.CheckmarkIconColor = "Transparent"
			end

			local Icon = Option.Icon
					and not Option.Color
					and Creator.IconsModule:GetImage({
						Icon = Option.Icon,
						IconSize = Option.IconSize,
						IconTheme = Option.IconColor,
					})
				or nil

			if Option.Color then
				Icon = Creator:DynamicShape(999, "Squircle", {
					Size = UDim2.new(0, Option.IconSize, 0, Option.IconSize),
					ImageColor3 = Option.Color,
				})
			end

			if Icon and not Option.Color then
				Creator:New("UICorner", {
					CornerRadius = UDim.new(0, 4),
					Parent = Icon,
				})
			end

			local CheckmarkIcon = Creator.IconsModule:GetImage({
				Icon = "lucide:check",
				IconSize = Option.IconSize,
				IconTheme = Option.CheckmarkIconColor,
			})

			local function CreateTitle(Title, Type)
				return Creator:New("TextLabel", {
					Text = Title,
					TextSize = Type == "Title" and 17 or 14,
					FontFace = Type == "Title" and Creator:SetFont("Medium") or Creator:SetFont("Regular"),
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = "Y",
					TextXAlignment = "Left",
					TextWrapped = true,
					ThemeTag = {
						TextColor3 = Option[Type .. "Color"],
					},
				})
			end

			local TitleFrame = CreateTitle(Option.Title, "Title")
			local ContentFrame = Option.Content and CreateTitle(Option.Content, "Content") or nil

			local PaddingX = (Properties.Window.Radius - Dropdown.Padding) - (Option.IconSize / 2)

			local Frame = Creator:DynamicShape(Dropdown.Radius - Dropdown.Padding, "Squircle", {
				Size = UDim2.new(1, 0, 0, (Dropdown.Radius - Dropdown.Padding) * 2),
				AutomaticSize = "Y",
				ThemeTag = {
					ImageColor3 = "DropdownOption",
				},
				--Parent = Content,
			}, {
				Icon,
				Creator:New("Frame", {
					Name = "Center",
					Size = UDim2.new(1, -Option.IconSize - PaddingX - (Icon and Option.IconSize + PaddingX or 0), 0, 0),
					AutomaticSize = "Y",
					BackgroundTransparency = 1,
				}, {
					TitleFrame,
					ContentFrame,
					Creator:New("UIListLayout", {
						FillDirection = "Vertical",
						Padding = UDim.new(0, 2),
						VerticalAlignment = "Center",
						HorizontalAlignment = "Left",
					}),
					Creator:New("UIPadding", {
						PaddingTop = UDim.new(0, 2),
						PaddingLeft = UDim.new(0, 3),
						PaddingRight = UDim.new(0, 3),
						PaddingBottom = UDim.new(0, 2),
					}),
				}),
				CheckmarkIcon,
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					Padding = UDim.new(0, PaddingX),
					VerticalAlignment = "Center",
				}),
				Creator:New("UIPadding", {
					PaddingTop = UDim.new(0, Dropdown.Padding),
					PaddingLeft = UDim.new(0, PaddingX),
					PaddingRight = UDim.new(0, PaddingX),
					PaddingBottom = UDim.new(0, Dropdown.Padding),
				}),
			}, true)

			local Highlight = Creator:DynamicShape(Dropdown.Radius - Dropdown.Padding, "Squircle", {
				Name = "Highlight",
				--ImageColor3 =
				Size = UDim2.new(1, 0, 1, 0),
				ImageTransparency = 1,
			})

			local _Holder = Creator:New("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = "Y",
				BackgroundTransparency = 1,
				Parent = Content,
			}, {
				Frame,
				Highlight,
			})

			function Option:Set(Type)
				local FrameColor = Creator.ThemeModule:SetThemeTag(
					Frame,
					"ImageColor3",
					Type == "Selected" and Option.SelectedOptionColor or Option.OptionColor
				)
				local TitleColor = Creator.ThemeModule:SetThemeTag(
					TitleFrame,
					"TextColor3",
					Type == "Selected" and Option.SelectedTitleColor or Option.TitleColor
				)

				if Dropdown.IsTween then
					Creator.TweenModule
						:Tween(Frame, 0.08, {
							ImageColor3 = FrameColor.Color,
							ImageTransparency = FrameColor.Transparency,
						})
						:Play()

					Creator.TweenModule
						:Tween(TitleFrame, 0.08, {
							TextColor3 = TitleColor.Color,
							TextTransparency = TitleColor.Transparency,
						})
						:Play()
				end

				if ContentFrame then
					local ContentColor = Creator.ThemeModule:SetThemeTag(
						ContentFrame,
						"TextColor3",
						Type == "Selected" and Option.SelectedContentColor or Option.ContentColor
					)

					if Dropdown.IsTween then
						Creator.TweenModule
							:Tween(ContentFrame, 0.08, {
								TextColor3 = ContentColor.Color,
								TextTransparency = ContentColor.Transparency,
							})
							:Play()
					end
				end

				if Icon and not Option.Color then
					local IconColor = Creator.ThemeModule:SetThemeTag(
						Icon,
						"ImageColor3",
						Type == "Selected" and Option.SelectedIconColor or Option.IconColor
					)

					if Dropdown.IsTween then
						Creator.TweenModule
							:Tween(Icon, 0.08, {
								ImageColor3 = IconColor.Color,
								ImageTransparency = IconColor.Transparency,
							})
							:Play()
					end
				end

				local CheckmarkIconColor = Creator.ThemeModule:SetThemeTag(
					CheckmarkIcon,
					"ImageColor3",
					Type == "Selected" and Option.SelectedCheckmarkIconColor or Option.CheckmarkIconColor
				)

				if Dropdown.IsTween then
					Creator.TweenModule
						:Tween(CheckmarkIcon, 0.08, {
							ImageColor3 = CheckmarkIconColor.Color,
							ImageTransparency = CheckmarkIconColor.Transparency,
						})
						:Play()
				end
			end

			table.insert(OptionsObjects, Option)

			Creator:AddSignal(Frame.MouseButton1Click, function()
				if Dropdown.IsMulti then
					if SelectedOptions[Option.Index] then
						local SelectedCount = 0
						for _ in next, SelectedOptions do
							SelectedCount += 1
						end

						if Dropdown.AllowNone or SelectedCount > 1 then
							SelectedOptions[Option.Index] = nil
						end
					else
						SelectedOptions[Option.Index] = Option.Title
					end

					Dropdown:Select(SelectedOptions)
				else
					Dropdown:Select(
						self.AllowNone and (self.Selected ~= Option.Title and Option.Title or "") or Option.Title
					)
					--print(self.Selected)
				end

				if Option.OnClick then
					pcall(function(...)
						Option.OnClick(Dropdown)
					end)
				end
			end)

			Creator.ThemeModule.OnThemeChange:Connect(function()
				Highlight.ImageColor3 = Creator.ThemeModule:GetProperty(Option.OptionColor).Transparency < 0.5
						and (Creator.ColorModule:GetPerceivedBrightness(
							Creator.ThemeModule:GetProperty(Option.OptionColor).Color
						) > 0.45 and Color3.fromHex("#000000") or Color3.fromHex("#ffffff"))
					or Creator.ThemeModule:GetProperty("Hover").Color
			end)

			Creator:AddSignal(Frame.MouseEnter, function(Input: InputObject)
				--if not Option.Selected then
				_Hovering = true

				--[[local HoverColor = Creator.ThemeModule:SetThemeTag(Frame, "ImageColor3", "DropdownOptionHover")

					Creator.TweenModule
						:Tween(
							Frame,
							0.12,
							{ ImageColor3 = HoverColor.Color, ImageTransparency = HoverColor.Transparency }
						)
						:Play()
						]]

				Highlight.ImageColor3 = Creator.ThemeModule:GetProperty(Option.OptionColor).Transparency < 0.5
						and (Creator.ColorModule:GetPerceivedBrightness(
							Creator.ThemeModule:GetProperty(Option.OptionColor).Color
						) > 0.45 and Color3.fromHex("#000000") or Color3.fromHex("#ffffff"))
					or Creator.ThemeModule:GetProperty("Hover").Color

				Creator.TweenModule:Tween(Highlight, 0.12, { ImageTransparency = 0.94 }):Play()
				--end
			end)

			Creator:AddSignal(Frame.InputEnded, function(Input: InputObject)
				if Creator:IsInputMove(Input) then
					_Hovering = false

					--[[local DefaultColor = Creator.ThemeModule:SetThemeTag(
						Frame,
						"ImageColor3",
						Option.Selected and Option.SelectedOptionColor or "DropdownOption"
						)
						
						Creator.TweenModule
						:Tween(
							Frame,
							0.12,
							{ ImageColor3 = DefaultColor.Color, ImageTransparency = DefaultColor.Transparency }
							)
							:Play()]]

					Creator.TweenModule:Tween(Highlight, 0.12, { ImageTransparency = 1 }):Play()
				end
			end)
		end

		if not self.IsMulti then
			local CurrentOption = FindOption(self.Selected)

			if not CurrentOption then
				self.Selected = nil
			end
		end

		Dropdown:Set(Dropdown.Selected or "", true)

		if Properties.OnRefresh then
			Properties.OnRefresh(self.Selected)
		end

		return self
	end

	Dropdown:SetOptions(Dropdown.Options)
	Dropdown:Set(Dropdown.Selected or "", true)

	--

	function Dropdown:Select(Options, ...)
		return self:Set(Options, ...)
	end

	function Dropdown:Refresh(Options)
		return self:SetOptions(Options)
	end

	--

	--

	Creator:AddSignal(Creator.Services.UserInputService.InputBegan, function(Input: InputObject)
		if
			Opened
			and not IsClosing
			and Creator:IsInputClick(Input)
			and not Creator:IsPointInFrame(Creator:GetCursor(Input), Menu)
		then
			Dropdown:Close()
		end
	end)

	return Dropdown
end

return DropdownModule
