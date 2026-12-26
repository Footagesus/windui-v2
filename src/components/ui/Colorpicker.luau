local Creator = require(script.Parent.Parent.Parent.modules.creator)
local Types = require(script.Parent.Parent.Parent.types)

type ColorpickerModuleType = {
	New: (
		self: ColorpickerModuleType,
		Properties: Types.ColorpickerComponentPropertiesType
	) -> Types.ColorpickerComponentType,
}

local ColorpickerModule: ColorpickerModuleType = {
	New = nil,
}

local ModalModule = require(script.Parent.Modal)
local ButtonModule = require(script.Parent.Button)
local SliderModule = require(script.Parent.Slider)
local SelectModule = require(script.Parent.Select)
local StretchButtonModule = require(script.Parent.StretchButton)

function ColorpickerModule:New(Properties)
	local Colorpicker: Types.ColorpickerComponentType = {
		Color = Properties.Color or Color3.fromRGB(255, 255, 255),
		Transparency = Properties.Transparency or 0,
		IsTransparent = Properties.IsTransparent or false,

		OnChange = Properties.OnChange,

		Width = math.round(150 * Creator.GlobalScale),
		Padding = math.round(7 * Creator.GlobalScale),

		Set = nil,
	}

	local ColorCopy = Colorpicker.Color
	local TransparencyCopy = Colorpicker.Transparency

	local Closed = false

	local TopbarHeight = math.round(16 * Creator.GlobalScale) * 2
	local SliderHeight = math.round(13 * Creator.GlobalScale)

	local TabsContents = {}

	local H, S, B
	if Properties.HSB then
		H, S, B = Properties.HSB.H, Properties.HSB.S, Properties.HSB.B
	else
		H, S, B = Colorpicker.Color:ToHSV()
	end

	local Frame = ModalModule:New({
		Size = Vector2.new(Colorpicker.Width, 0),
		Window = Properties.Window,
		Parent = Properties.Parent,
		DefaultScale = 1.28,
	})
	Frame.HolderFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	Frame.HolderFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	Frame.HolderFrame.AutomaticSize = "Y"
	Frame.ModalFrame.AutomaticSize = "Y"

	Creator:New("UIListLayout", {
		Parent = Frame.ModalFrame,
		FillDirection = "Vertical",
		Padding = UDim.new(0, -Colorpicker.Padding),
	})

	--
	local Topbar = Creator:New("Frame", {
		Size = UDim2.new(1, 0, 0, TopbarHeight),
		BackgroundTransparency = 1,
		Parent = Frame.ModalFrame,
		ZIndex = 9999,
	}, {
		Creator:New("UIListLayout", {
			FillDirection = "Horizontal",
			Padding = UDim.new(0, Colorpicker.Padding),
			VerticalAlignment = "Center",
		}),
		Creator:New("UIPadding", {
			PaddingTop = UDim.new(0, Colorpicker.Padding),
			PaddingLeft = UDim.new(0, Colorpicker.Padding),
			PaddingRight = UDim.new(0, Colorpicker.Padding),
			PaddingBottom = UDim.new(0, Colorpicker.Padding),
		}),
	})

	local Footer = Creator:New("Frame", {
		Size = UDim2.new(1, 0, 0, TopbarHeight),
		BackgroundTransparency = 1,
		Parent = Frame.ModalFrame,
		LayoutOrder = 999,
	}, {
		Creator:New("UIListLayout", {
			FillDirection = "Horizontal",
			Padding = UDim.new(0, Colorpicker.Padding / 2),
			HorizontalFlex = "Fill",
			VerticalAlignment = "Center",
		}),
		Creator:New("UIPadding", {
			PaddingTop = UDim.new(0, Colorpicker.Padding),
			PaddingLeft = UDim.new(0, math.round(6 * Creator.GlobalScale)),
			PaddingRight = UDim.new(0, math.round(6 * Creator.GlobalScale)),
			PaddingBottom = UDim.new(0, math.round(6 * Creator.GlobalScale)),
		}),
	})

	local Options = { "RGB", "HEX", "HSB" }
	local CurrentOption = "RGB"

	local function CloseColorpickerModal(...)
		if Properties.OnClose then
			Properties.OnClose(...)
		end

		if Closed then
			return
		end

		Closed = true

		Frame:Close(true)

		if ... and Properties.Config then
			Properties.Config:SaveChanges(Properties)
		end
	end

	--local CloseButton =
	StretchButtonModule:New({
		Icon = "lucide:x",
		IconSize = math.round(10 * Creator.GlobalScale),
		Size = math.round(18 * Creator.GlobalScale),
		--AccentColor = "Red",
		--IconColor = "Foreground",
		Parent = Topbar,
		Window = Properties.Window,
		OnClick = function()
			CloseColorpickerModal()
		end,
	})

	--

	local ResetButton

	local ConfirmButton = ButtonModule:New({
		FullWidth = true,
		Title = "Confirm",
		--Icon = "solar:restart-bold",
		AccentColor = "StretchButton",
		IconColor = "StretchButtonIcon",
		Parent = Footer,
		Window = Properties.Window,

		IsCustomColors = true,

		OnClick = function()
			--[[if Properties.OnClose then
				Properties.OnClose(
					
				)
			end

			Closed = false

			Frame:Close(true)
			]]

			CloseColorpickerModal(
				Colorpicker.Color,
				Colorpicker.IsTransparent and Colorpicker.Transparency or nil,
				{ H = H, S = S, B = B }
			)
		end,
	})
	ConfirmButton.ButtonFrame.Highlight.TextLabel.TextSize = math.round(10 * Creator.GlobalScale)

	--ConfirmButton.ButtonFrame.ImageColor3 = Colorpicker.Color
	--ConfirmButton.ButtonFrame.Highlight.TextLabel.TextColor3 = Creator.ColorModule:GetContrastColor(Colorpicker.Color)

	--

	local HStack = Creator:New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Name = "HStack",
		Parent = Frame.ModalFrame,
	}, {
		Creator:New("UIListLayout", {
			Parent = Frame.ModalFrame,
			FillDirection = "Horizontal",
			Padding = UDim.new(0, -Colorpicker.Padding),
			HorizontalFlex = "Fill",
		}),
		Creator:New("Frame", {
			Size = UDim2.new(1, 0, 0, 100),
			AutomaticSize = "Y",
			BackgroundTransparency = 1,
			Name = "Left",
			ZIndex = 9999,
		}, {
			Creator:New("UIListLayout", {
				Parent = Frame.ModalFrame,
				FillDirection = "Vertical",
				Padding = UDim.new(0, Colorpicker.Padding / 2),
			}),
			Creator:New("UIPadding", {
				PaddingTop = UDim.new(0, Colorpicker.Padding),
				PaddingLeft = UDim.new(0, Colorpicker.Padding),
				PaddingRight = UDim.new(0, Colorpicker.Padding),
				PaddingBottom = UDim.new(0, Colorpicker.Padding),
			}),
		}),
		Creator:New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			BackgroundTransparency = 1,
			Name = "Right",
			ClipsDescendants = true,
		}, {
			Creator:New("Frame", {
				Size = UDim2.new(0, Colorpicker.Padding, 1, 0),
				Name = "GradientLeft",
				ZIndex = 9999,
				ThemeTag = {
					BackgroundColor3 = "Background",
				},
			}, {
				Creator:New("UIGradient", {
					Rotation = 180,
					ThemeTag = {
						Color = "HeaderGradient",
					},
				}),
			}),
			Creator:New("Frame", {
				Size = UDim2.new(0, Colorpicker.Padding, 1, 0),
				Name = "GradientRight",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 0, 0, 0),
				ZIndex = 9999,
				ThemeTag = {
					BackgroundColor3 = "Background",
				},
			}, {
				Creator:New("UIGradient", {
					Rotation = 0,
					ThemeTag = {
						Color = "HeaderGradient",
					},
				}),
			}),
			--[[Creator:New("UIListLayout", {
				Parent = Frame.ModalFrame,
				FillDirection = "Vertical",
				Padding = UDim.new(0, Colorpicker.Padding / 2),
			}),]]
			--[[Creator:New("UIPadding", {
				PaddingTop = UDim.new(0, Colorpicker.Padding),
				PaddingLeft = UDim.new(0, Colorpicker.Padding),
				PaddingRight = UDim.new(0, Colorpicker.Padding),
				PaddingBottom = UDim.new(0, Colorpicker.Padding),
			}),]]
		}),
	})

	--

	local GradientThing = Creator:DynamicShape(Properties.Window.Radius - Colorpicker.Padding + 2, "Squircle", {
		Size = UDim2.new(1, 0, 0, 0),
		ImageColor3 = Color3.fromHSV(H, 1, 1),
		Parent = HStack.Left,
		ZIndex = 99999,
	}, {

		Creator:New("Frame", {
			Name = "Bar",
			Size = UDim2.new(0, 13, 0, 13),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(S, 0, 1 - B, 0),
			BackgroundColor3 = Colorpicker.Color,
			ZIndex = 99999,
		}, {
			Creator:New("UICorner", {
				CornerRadius = UDim.new(Properties.Window.Radius - Colorpicker.Padding),
			}),
			Creator:New("UIStroke", {
				Thickness = 1.5,
				ThemeTag = {
					Color = "White",
				},
			}),
			Creator:New("UIShadow", {
				BlurRadius = UDim.new(0, 6),
				ThemeTag = {
					Color = "Shadow",
				},
			}),
		}),
		Creator:New("UIAspectRatioConstraint", {
			AspectRatio = 1,
			AspectType = "ScaleWithParentSize",
			DominantAxis = "Width",
		}),

		Creator:DynamicShape(Properties.Window.Radius - Colorpicker.Padding + 1, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			ImageColor3 = Color3.fromHex("#ffffff"),
			Name = "White",
		}, {
			Creator:New("UIGradient", {
				--Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromHex("#ffffff")),
					ColorSequenceKeypoint.new(1, Color3.fromHex("#ffffff")),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}),
		}),
		Creator:DynamicShape(Properties.Window.Radius - Colorpicker.Padding, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			ImageColor3 = Color3.fromHex("#000000"),
			Name = "Black",
		}, {
			Creator:New("UIGradient", {
				Rotation = -90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromHex("#ffffff")),
					ColorSequenceKeypoint.new(1, Color3.fromHex("#ffffff")),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}),
		}),
		Creator.EditableSupported
				and Creator:DynamicShape(Properties.Window.Radius - Colorpicker.Padding, "SquircleStroke_Inner_1", {
					Size = UDim2.new(1, 0, 1, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					ThemeTag = {
						ImageColor3 = "Hover2",
					},
					Name = "Mask",
				})
			or Creator:New("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			}, {
				Creator:New("UICorner", {
					CornerRadius = UDim.new(0, Properties.Window.Radius - Colorpicker.Padding),
				}),
				Creator:New("UIStroke", {
					Thickness = 1,
					BorderStrokePosition = "Inner",
					ThemeTag = {
						Color = "Hover2",
					},
				}),
			}),
		Creator.EditableSupported
				and Creator:DynamicShape(Properties.Window.Radius - Colorpicker.Padding, "SquircleStroke_Outer_2", {
					Size = UDim2.new(1, 3, 1, 3),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					ThemeTag = {
						ImageColor3 = "Background",
					},
					Name = "Mask",
				})
			or nil,
	})

	local OldColorStack = Creator:DynamicShape(--[[Properties.Window.Radius - Colorpicker.Padding - 2]] 999, "Squircle", {
		Size = UDim2.new(1, 0, 0, (Properties.Window.Radius - Colorpicker.Padding - 2) * 2),
		ImageColor3 = Colorpicker.Color,
		Name = "Old",
	}, {
		Creator:New("ImageLabel", {
			Image = "rbxassetid://129880790026070",
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ScaleType = "Crop",
			ImageTransparency = 1 - Colorpicker.Transparency,
			--ZIndex = -9999,
		}, {
			Creator:New("UICorner", {
				CornerRadius = UDim.new(0, Properties.Window.Radius),
			}),
		}),
	})
	local NewColorStack = Creator:DynamicShape(--[[Properties.Window.Radius - Colorpicker.Padding - 2]] 999, "Squircle", {
		Size = UDim2.new(1, 0, 0, (Properties.Window.Radius - Colorpicker.Padding - 2) * 2),
		ImageColor3 = Colorpicker.Color,
		Name = "New",
	}, {
		Creator:New("ImageLabel", {
			Image = "rbxassetid://129880790026070",
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ScaleType = "Crop",
			ImageTransparency = 1 - Colorpicker.Transparency,
			--ZIndex = -9999,
		}, {
			Creator:New("UICorner", {
				CornerRadius = UDim.new(0, Properties.Window.Radius),
			}),
		}),
	})

	local _OldAndNewColorStack = Creator:New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Name = "Colors",
		Parent = HStack.Left,
	}, {
		OldColorStack,
		NewColorStack,
		Creator:New("UIListLayout", {
			Parent = Frame.ModalFrame,
			FillDirection = "Horizontal",
			Padding = UDim.new(0, Colorpicker.Padding / 2),
			HorizontalFlex = "Fill",
		}),
	})

	local SliderBarColor = Creator:DynamicShape(Properties.Window.Radius - 2, "Squircle", {
		Size = UDim2.new(1, -3, 1, -3),
		--Parent = HueSliderFrame.BarFrame,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		ImageColor3 = Color3.fromHSV(H, 1, 1),
		ZIndex = 9999 - 1,
	})

	local HueSliderFrame
	local TransparentSliderFrame

	local function UpdateVisualThings(NewColor, IsNoAnim)
		--local H, S, B = NewColor:ToHSV()

		Creator.TweenModule
			:Tween(
				GradientThing,
				IsNoAnim and 0 or 0.2,
				{ ImageColor3 = Color3.fromHSV(H, 1, 1) },
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			)
			:Play()

		Creator.TweenModule
			:Tween(
				SliderBarColor,
				IsNoAnim and 0 or 0.2,
				{ ImageColor3 = Color3.fromHSV(H, 1, 1) },
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			)
			:Play()

		if HueSliderFrame.BarFrame:FindFirstChild("Value") then
			Creator.TweenModule
				:Tween(
					HueSliderFrame.BarFrame.Value,
					IsNoAnim and 0 or 0.2,
					{ TextColor3 = Creator.ColorModule:GetContrastColor(Color3.fromHSV(H, 1, 1), 0.45) },
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				)
				:Play()
		end

		--[[Creator.TweenModule
			:Tween(
				ConfirmButton.ButtonFrame.Background,
				IsNoAnim and 0 or 0.2,
				{ ImageColor3 = NewColor, ImageTransparency = Colorpicker.Transparency },
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			)
			:Play()
			Creator.TweenModule
				:Tween(ConfirmButton.ButtonFrame.Highlight.TextLabel, IsNoAnim and 0 or 0.2, {
					TextColor3 = Colorpicker.Transparency > 0.5 and Color3.fromHex("#ffffff")
						or Creator.ColorModule:GetContrastColor(NewColor, 0.5),
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				:Play()
			]]

		ConfirmButton:SetCustomColor(
			NewColor,
			Colorpicker.Transparency,
			nil,
			Colorpicker.Transparency > 0.5 and Color3.fromHex("#ffffff")
				or Creator.ColorModule:GetContrastColor(NewColor, 0.5)
		)

		Creator.TweenModule
			:Tween(
				NewColorStack,
				IsNoAnim and 0 or 0.2,
				{ ImageColor3 = NewColor },
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			)
			:Play()

		Creator.TweenModule
			:Tween(
				NewColorStack.ImageLabel,
				IsNoAnim and 0 or 0.2,
				{ ImageTransparency = 1 - Colorpicker.Transparency },
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			)
			:Play()

		Creator.TweenModule
			:Tween(
				GradientThing.Bar,
				IsNoAnim and 0 or 0.2,
				{ BackgroundColor3 = NewColor },
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			)
			:Play()

		if TransparentSliderFrame then
			Creator.TweenModule
				:Tween(
					TransparentSliderFrame.LineFrame,
					IsNoAnim and 0 or 0.2,
					{ ImageColor3 = Color3.fromHSV(H, 1, 1) },
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				)
				:Play()
		end
	end

	local function UpdateMovingBar(NewColor, IsNoAnim)
		--local H, S, B = NewColor:ToHSV()
		Creator.TweenModule
			:Tween(
				GradientThing.Bar,
				IsNoAnim and 0 or 0.2,
				{ Position = UDim2.new(S, 0, 1 - B, 0) },
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			)
			:Play()
	end

	--

	--

	local function CreateTabContent(Parent, Index)
		return Creator:New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			Position = UDim2.new(
				Index - 1,
				0,
				0,
				(
					SliderHeight
					+ Colorpicker.Padding
					+ (Colorpicker.IsTransparent and SliderHeight + Colorpicker.Padding or 0)
				)
			),
			BackgroundTransparency = 1,
			AutomaticSize = "Y",
			Parent = Parent or HStack.Right,
			Name = "Content",
		}, {
			Creator:New("UIListLayout", {
				FillDirection = "Vertical",
				Padding = UDim.new(0, Colorpicker.Padding / 2),
			}),
			Creator:New("UIPadding", {
				PaddingTop = UDim.new(0, Colorpicker.Padding),
				PaddingLeft = UDim.new(0, Colorpicker.Padding),
				PaddingRight = UDim.new(0, Colorpicker.Padding),
				PaddingBottom = UDim.new(0, Colorpicker.Padding),
			}),
		})
	end

	--

	local function CreateKeyValue(KeyValueProperties: {
		Title: string,
		Value: number | string,
		Min: number?,
		Max: number?,
		Prefix: string?,
		Parent: Instance,
		Width: number,
		OnChange: (Value: number) -> any,
	})
		local KeyValue = {}

		--local OldValue = KeyValueProperties.Value

		local IsHEX = not tonumber(KeyValueProperties.Value)

		local Title = Creator:New("TextLabel", {
			Text = KeyValueProperties.Title,
			TextSize = 12,
			BackgroundTransparency = 1,
			AutomaticSize = "XY",
			FontFace = Creator:SetFont("Medium"),
			ThemeTag = {
				TextColor3 = "Placeholder2",
			},
		})

		local Prefix = KeyValueProperties.Prefix
				and Creator:New("TextLabel", {
					Text = KeyValueProperties.Prefix,
					TextSize = 11,
					BackgroundTransparency = 1,
					AutomaticSize = "X",
					FontFace = Creator:SetFont("Regular"),
					Size = UDim2.new(0, 0, 1, 0),
					ThemeTag = {
						TextColor3 = "Placeholder2",
					},
				})
			or nil

		local TextBoxFrame = Creator:DynamicShape(Properties.Window.Radius, "Squircle", {
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = "X",
			ThemeTag = {
				ImageColor3 = "Hover2",
			},
		}, {
			Creator:New("TextBox", {
				Text = KeyValueProperties.Value,
				TextSize = 12,
				Size = UDim2.new(0, KeyValueProperties.Width, 1, 0),
				BackgroundTransparency = 1,
				--AutomaticSize = "X",
				FontFace = Creator:SetFont("Medium"),
				ThemeTag = {
					PlaceholderColor3 = "Placeholder2",
					TextColor3 = "Foreground",
				},
				TextXAlignment = "Center",
			}),
			Prefix,
			Creator:New("UIListLayout", {
				FillDirection = "Horizontal",
				VerticalAlignment = "Center",
				HorizontalAlignment = "Center",
				Padding = UDim.new(0, math.round(1.5 * Creator.GlobalScale)),
			}),
			Creator:New("UIPadding", {
				--PaddingTop = UDim.new(0, math.round(3*Creator.GlobalScale)),
				PaddingLeft = UDim.new(0, math.round(4 * Creator.GlobalScale)),
				PaddingRight = UDim.new(0, math.round(4 * Creator.GlobalScale)),
				--PaddingBottom = UDim.new(0, math.round(3*Creator.GlobalScale)),
			}),
		})

		local _HStack = Creator:New("Frame", {
			Size = UDim2.new(1, 0, 0, math.round(11 * Creator.GlobalScale)),
			BackgroundTransparency = 1,
			Parent = KeyValueProperties.Parent,
		}, {
			Title,
			TextBoxFrame,
			Creator:New("UIListLayout", {
				FillDirection = "Horizontal",
				VerticalAlignment = "Center",
				HorizontalFlex = "SpaceBetween",
			}),
		})

		local function IsValidHex(Str)
			return #Str == 7 and string.find(Str, "^#") ~= nil
		end

		function KeyValue:Set(NewValue)
			if tonumber(NewValue) then
				KeyValueProperties.Value =
					math.clamp(NewValue or 0, (KeyValueProperties.Min or 0), (KeyValueProperties.Max or 0))
			elseif IsHEX and IsValidHex(NewValue) then
				KeyValueProperties.Value = NewValue
			end

			TextBoxFrame.TextBox.Text = KeyValueProperties.Value
		end

		TextBoxFrame.TextBox.FocusLost:Connect(function(EnterPressed)
			if EnterPressed then
				if not IsHEX and not tonumber(TextBoxFrame.TextBox.Text) then
					TextBoxFrame.TextBox.Text = KeyValueProperties.Value

					return
				end
				if IsHEX and not IsValidHex(TextBoxFrame.TextBox.Text) then
					TextBoxFrame.TextBox.Text = KeyValueProperties.Value

					return
				end

				KeyValue:Set(TextBoxFrame.TextBox.Text)

				KeyValueProperties.OnChange(TextBoxFrame.TextBox.Text)
			end
		end)

		return KeyValue
	end

	--

	local function GetChangedColorRGB(Original, R, G, B)
		return Color3.fromRGB(
			R or math.round(Original.R * 255),
			G or math.round(Original.G * 255),
			B or math.round(Original.B * 255)
		)
	end

	---rgb
	local RGB_RInput
	local RGB_GInput
	local RGB_BInput
	local RGB_AInput
	---hex
	local HEX_Input
	local HEX_AInput
	---
	local HSB_HInput
	local HSB_SInput
	local HSB_BInput
	local HSB_AInput

	local OptionContentsHolder = Creator:New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Parent = HStack.Right,
	})

	local IndexedOptions = {}

	for Index, Option in next, Options do
		IndexedOptions[Option] = Index
		local OptionFrame = CreateTabContent(OptionContentsHolder, Index)

		TabsContents[Option] = OptionFrame

		-- bruh this is so idk

		if Option == "RGB" then
			RGB_RInput = CreateKeyValue({
				Title = "Red",
				Min = 0,
				Max = 255,
				Value = 0,
				Width = 21,
				Parent = OptionFrame,
				OnChange = function(Value)
					Colorpicker.Color = GetChangedColorRGB(Colorpicker.Color, Value, nil, nil)
					H, S, B = Colorpicker.Color:ToHSV()

					UpdateVisualThings(Colorpicker.Color)
					UpdateMovingBar(Colorpicker.Color)

					if HueSliderFrame then
						HueSliderFrame:Set(H * 360)
					end
				end,
			})
			RGB_GInput = CreateKeyValue({
				Title = "Green",
				Min = 0,
				Max = 255,
				Value = 0,
				Width = 21,
				Parent = OptionFrame,
				OnChange = function(Value)
					Colorpicker.Color = GetChangedColorRGB(Colorpicker.Color, nil, Value, nil)
					H, S, B = Colorpicker.Color:ToHSV()

					UpdateVisualThings(Colorpicker.Color)
					UpdateMovingBar(Colorpicker.Color)

					if HueSliderFrame then
						HueSliderFrame:Set(H * 360)
					end
				end,
			})
			RGB_BInput = CreateKeyValue({
				Title = "Blue",
				Min = 0,
				Max = 255,
				Value = 0,
				Width = 21,
				Parent = OptionFrame,
				OnChange = function(Value)
					Colorpicker.Color = GetChangedColorRGB(Colorpicker.Color, nil, nil, Value)
					H, S, B = Colorpicker.Color:ToHSV()

					UpdateVisualThings(Colorpicker.Color)
					UpdateMovingBar(Colorpicker.Color)

					if HueSliderFrame then
						HueSliderFrame:Set(H * 360)
					end
				end,
			})
			if Colorpicker.IsTransparent then
				RGB_AInput = CreateKeyValue({
					Title = "Alpha",
					Min = 0,
					Max = 100,
					Value = 0,
					Width = 21,
					Parent = OptionFrame,
					Prefix = "%",
					OnChange = function(Value)
						Colorpicker.Transparency = (Value / 100)

						UpdateVisualThings(Colorpicker.Color)
						UpdateMovingBar(Colorpicker.Color)

						if TransparentSliderFrame then
							TransparentSliderFrame:Set(math.round(Colorpicker.Transparency * 100))
						end
					end,
				})
			end
		elseif Option == "HEX" then
			HEX_Input = CreateKeyValue({
				Title = "HEX",
				--Min = 0,
				--Max = 255,
				Width = 50,
				Value = Colorpicker.Color:ToHex(),
				Parent = OptionFrame,
				OnChange = function(Value)
					Colorpicker.Color = Color3.fromHex(Value)
					H, S, B = Colorpicker.Color:ToHSV()

					UpdateVisualThings(Colorpicker.Color)
					UpdateMovingBar(Colorpicker.Color)

					if HueSliderFrame then
						HueSliderFrame:Set(H * 360)
					end
				end,
			})
			if Colorpicker.IsTransparent then
				HEX_AInput = CreateKeyValue({
					Title = "Alpha",
					Min = 0,
					Max = 100,
					Value = 0,
					Width = 21,
					Parent = OptionFrame,
					Prefix = "%",
					OnChange = function(Value)
						Colorpicker.Transparency = Value / 100

						UpdateVisualThings(Colorpicker.Color)
						UpdateMovingBar(Colorpicker.Color)

						if TransparentSliderFrame then
							TransparentSliderFrame:Set(math.round(Colorpicker.Transparency * 100))
						end
					end,
				})
			end
		elseif Option == "HSB" then
			HSB_HInput = CreateKeyValue({
				Title = "Hue",
				Min = 0,
				Max = 360,
				Prefix = "°",
				Width = 23,
				Value = math.round(H * 360),
				Parent = OptionFrame,
				OnChange = function(Value)
					Colorpicker.Color = Color3.fromHSV(Value / 360, S, B)
					H, S, B = Colorpicker.Color:ToHSV()
					H = Value / 360

					UpdateVisualThings(Colorpicker.Color)
					UpdateMovingBar(Colorpicker.Color)

					if HueSliderFrame then
						HueSliderFrame:Set(H * 360)
					end
				end,
			})
			HSB_SInput = CreateKeyValue({
				Title = "Saturation",
				Min = 0,
				Max = 100,
				Prefix = "%",
				Width = 21,
				Value = math.round(S * 100),
				Parent = OptionFrame,
				OnChange = function(Value)
					Colorpicker.Color = Color3.fromHSV(H, Value / 100, B)
					H, S, B = Colorpicker.Color:ToHSV()
					S = Value / 100

					UpdateVisualThings(Colorpicker.Color)
					UpdateMovingBar(Colorpicker.Color)

					if HueSliderFrame then
						HueSliderFrame:Set(H * 360)
					end
				end,
			})
			HSB_BInput = CreateKeyValue({
				Title = "Brightness",
				Min = 0,
				Max = 100,
				Prefix = "%",
				Width = 21,
				Value = math.round(B * 100),
				Parent = OptionFrame,
				OnChange = function(Value)
					Colorpicker.Color = Color3.fromHSV(H, S, Value / 100)
					H, S, B = Colorpicker.Color:ToHSV()
					B = Value / 100

					UpdateVisualThings(Colorpicker.Color)
					UpdateMovingBar(Colorpicker.Color)

					if HueSliderFrame then
						HueSliderFrame:Set(H * 360)
					end
				end,
			})
			if Colorpicker.IsTransparent then
				HSB_AInput = CreateKeyValue({
					Title = "Alpha",
					Min = 0,
					Max = 100,
					Value = 0,
					Parent = OptionFrame,
					Prefix = "%",
					Width = 24,
					OnChange = function(Value)
						Colorpicker.Transparency = Value / 100

						UpdateVisualThings(Colorpicker.Color)
						UpdateMovingBar(Colorpicker.Color)

						--print(Value, Colorpicker.Transparency)
						if TransparentSliderFrame then
							TransparentSliderFrame:Set(math.round(Colorpicker.Transparency * 100))
						end
					end,
				})
			end
		end
	end

	--

	local SelectBar = SelectModule:New({
		Options = Options,
		Selected = CurrentOption,
		Parent = Topbar,
		Window = Properties.Window,

		OnChange = function(Option)
			local Index = IndexedOptions[Option]

			if Index then
				Creator.TweenModule
					:Tween(
						OptionContentsHolder,
						0.45,
						{ Position = UDim2.new(-(Index - 1), 0, 0, 0) },
						Enum.EasingStyle.Quint,
						Enum.EasingDirection.Out
					)
					:Play()
				--OptionContentsHolder.Position = UDim2.new(Index - 1, 0, 0, 0)
			end
		end,
	})
	SelectBar.HolderFrame.LayoutOrder = -9999
	SelectBar.HolderFrame.Size = UDim2.new(1, -math.round(18 * Creator.GlobalScale) - Colorpicker.Padding, 1, 0)

	--

	local function UpdateInputs()
		local Color = Color3.fromHSV(H, S, B)

		---rgb
		RGB_RInput:Set(math.round(Color.R * 255))
		RGB_GInput:Set(math.round(Color.G * 255))
		RGB_BInput:Set(math.round(Color.B * 255))
		if RGB_AInput then
			RGB_AInput:Set(100 - math.round(Colorpicker.Transparency * 100))
		end
		---hex
		HEX_Input:Set("#" .. Color:ToHex())
		if HEX_AInput then
			HEX_AInput:Set(100 - math.round(Colorpicker.Transparency * 100))
		end
		---hsb
		HSB_HInput:Set(math.round(H * 360))
		HSB_SInput:Set(math.round(S * 100))
		HSB_BInput:Set(math.round(B * 100))
		if HSB_AInput then
			HSB_AInput:Set(100 - math.round(Colorpicker.Transparency * 100))
		end
	end

	UpdateInputs()

	--

	--

	local SliderHolder = Creator:New("Frame", {
		Size = UDim2.new(
			1,
			0,
			0,
			SliderHeight
				+ (Colorpicker.Padding * 2)
				+ (Colorpicker.IsTransparent and SliderHeight + Colorpicker.Padding or 0)
		),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Parent = HStack.Right,
	}, {
		Creator:New("UIListLayout", {
			FillDirection = "Vertical",
			Padding = UDim.new(0, 5),
			VerticalAlignment = "Center",
		}),
		Creator:New("UIPadding", {
			--PaddingTop = UDim.new(0, Colorpicker.Padding),
			PaddingLeft = UDim.new(0, Colorpicker.Padding),
			PaddingRight = UDim.new(0, Colorpicker.Padding),
			--PaddingBottom = UDim.new(0, Colorpicker.Padding),
		}),
	})

	do
		-- HUE
		HueSliderFrame = SliderModule:New({
			Min = 0,
			Max = 360,
			Value = H * 360,

			Parent = SliderHolder,
			Window = Properties.Window,

			Thickness = math.round(5 * Creator.GlobalScale),

			--[[IsTooltip = true,
			IsTooltipOnBottom = true,
			TooltipAccentColor = "Tertiary",
			TooltipTitleColor = "Foreground",]]

			--IsLabelOnBar = true,

			AutoSensitivity = false,

			AccentColor = "Transparent",
			SecondaryColor = "White",

			BarSize = Properties.Window.IsFlat
					and Vector2.new(math.round(11 * Creator.GlobalScale), math.round(11 * Creator.GlobalScale))
				or nil,

			IsNoAnim = true,

			IsLabel = false,
			Width = UDim.new(1, 0),

			OnChange = function(Value)
				H = Value / 360

				Colorpicker.Color = Color3.fromHSV(H, S, B)

				UpdateVisualThings(Colorpicker.Color, true)
				UpdateInputs()

				--UpdateMovingThings(Colorpicker.Color, true)
			end,
		})
		HueSliderFrame.HolderFrame.Size = UDim2.new(1, 0, 0, SliderHeight)
		SliderBarColor.Parent = HueSliderFrame.BarFrame

		local GradientColors = {}

		for I = 0, 18 do
			table.insert(GradientColors, ColorSequenceKeypoint.new(I / 18, Color3.fromHSV(I * 20 / 360, 1, 1)))
		end

		Creator:New("UIGradient", {
			Parent = HueSliderFrame.HolderFrame.Line,
			Color = ColorSequence.new(GradientColors),
		})

		-- Htransparenct
		if Colorpicker.IsTransparent then
			TransparentSliderFrame = SliderModule:New({
				Min = 0,
				Max = 100,
				Value = 100 - math.round(Colorpicker.Transparency * 100),

				Parent = SliderHolder,
				Window = Properties.Window,

				Thickness = math.round(5 * Creator.GlobalScale),

				--[[IsTooltip = true,
				TooltipAccentColor = "Tertiary",
				TooltipTitleColor = "Foreground",]]

				--IsLabelOnBar = true,

				BarSize = Properties.Window.IsFlat
						and Vector2.new(math.round(11 * Creator.GlobalScale), math.round(11 * Creator.GlobalScale))
					or nil,

				AutoSensitivity = false,

				AccentColor = "Transparent",
				SecondaryColor = "NOCOLOR",

				IsNoAnim = true,

				IsLabel = false,
				Width = UDim.new(1, 0),

				OnChange = function(Value)
					Colorpicker.Transparency = 1 - (Value / 100)

					UpdateVisualThings(Colorpicker.Color, true)
					UpdateInputs()

					--UpdateMovingThings(Colorpicker.Color, true)
				end,
			})
			TransparentSliderFrame.HolderFrame.Size = UDim2.new(1, 0, 0, SliderHeight)
			TransparentSliderFrame.LineFrame.ImageColor3 = Colorpicker.Color

			Creator:New("ImageLabel", {
				Parent = TransparentSliderFrame.HolderFrame.Line,
				Image = "rbxassetid://129880790026070",
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ScaleType = "Crop",
				ZIndex = -9999,
			}, {
				Creator:New("UIGradient", {
					Parent = TransparentSliderFrame.HolderFrame.Line,
					Rotation = 0,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromHex("#FFFFFF")),
						ColorSequenceKeypoint.new(1, Color3.fromHex("#FFFFFF")),
					}),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
				Creator:New("UICorner", {
					CornerRadius = UDim.new(0, Properties.Window.Radius),
				}),
			})
		end
	end

	--

	function Colorpicker:Set(NewColor, NewTransparency, IsNoAnim)
		if NewColor ~= self.Color then
			self.Color = NewColor

			H, S, B = self.Color:ToHSV()
		end
		if NewTransparency then
			self.Transparency = NewTransparency
		end

		--

		UpdateVisualThings(NewColor, IsNoAnim)
		UpdateMovingBar(NewColor, IsNoAnim)
		UpdateInputs()

		HueSliderFrame:Set(H * 360)
		if TransparentSliderFrame then
			TransparentSliderFrame:Set(100 - math.round(Colorpicker.Transparency * 100))
		end
	end

	Colorpicker:Set(Colorpicker.Color, Colorpicker.Transparency)

	ResetButton = ButtonModule:New({
		FullWidth = true,
		Title = "Reset",
		Icon = "solar:restart-bold",
		AccentColor = "StretchButton",
		IconColor = "StretchButtonIcon",
		Parent = Footer,
		Window = Properties.Window,

		OnClick = function()
			Colorpicker:Set(ColorCopy, TransparencyCopy)
		end,
	})
	ResetButton.ButtonFrame.Highlight.TextLabel.TextSize = math.round(10 * Creator.GlobalScale)
	ResetButton.HolderFrame.LayoutOrder = -999

	--

	-- graidnet bar move

	local function GetCursorPos(CursorPos)
		return (((Vector2.new(CursorPos.X, CursorPos.Y)) - GradientThing.AbsolutePosition) / GradientThing.AbsoluteSize)
	end

	local BarHoldInput
	local IsHolding = false
	local PosSB

	Creator:AddSignal(
		GradientThing.InputBegan,
		function(Input: InputObject) --  I LOVE .INPUTBEGAN  ITS SO UNDERRATED BRO
			if Creator:IsInputClick(Input) and not Creator:IsInputExist(Input) and not BarHoldInput then
				--Creator.CurrentInput = BarHoldInput
				BarHoldInput = Creator:AddInput(Input)
				IsHolding = true

				PosSB = GetCursorPos(Creator:GetCursor(Input))

				S = math.clamp(PosSB.X, 0, 1)
				B = 1 - math.clamp(PosSB.Y, 0, 1)

				Colorpicker.Color = Color3.fromHSV(H, S, B)

				UpdateVisualThings(Colorpicker.Color, true)
				UpdateMovingBar(Colorpicker.Color, true)
				UpdateInputs()
			end
		end
	)

	Creator:AddSignal(Creator.Services.UserInputService.InputEnded, function(Input: InputObject)
		if
			Creator:IsInputClick(Input)
			and Creator:IsInputExist(Input)
			and Creator:CompareInputs(BarHoldInput, Input)
		then
			if not IsHolding then
				return
			end

			--Creator.CurrentInput = nil
			BarHoldInput = Creator:RemoveInput(Input)
			IsHolding = false
		end
	end)

	Creator:AddSignal(Creator.Services.UserInputService.InputChanged, function(Input: InputObject)
		if
			Creator:IsInputMove(Input)
			and Creator:IsInputExist(Input)
			and Creator:CompareInputs(BarHoldInput, Input)
		then
			if not IsHolding then
				return
			end

			PosSB = GetCursorPos(Creator:GetCursor(Input))

			S = math.clamp(PosSB.X, 0, 1)
			B = 1 - math.clamp(PosSB.Y, 0, 1)

			Colorpicker.Color = Color3.fromHSV(H, S, B)

			UpdateVisualThings(Colorpicker.Color, true)
			UpdateMovingBar(Colorpicker.Color, true)
			UpdateInputs()
		end
	end)

	--

	Frame:Open()

	return Colorpicker
end

return ColorpickerModule
