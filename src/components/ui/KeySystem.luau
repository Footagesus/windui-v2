local Creator = require(script.Parent.Parent.Parent.modules.creator)
local Types = require(script.Parent.Parent.Parent.types)

local StretchButtonModule = require(script.Parent.StretchButton)
local ButtonModule = require(script.Parent.Button)
local InputModule = require(script.Parent.Input)
local ModalModule = require(script.Parent.Modal)
local ImageModule = require(script.Parent.Image)
--local ThreeDModule = require(script.Parent.Parent.Parent.modules.threed)

type KeySystemModuleType = {
	New: (
		self: KeySystemModuleType,
		Properties: Types.KeySystemPropertiesType,
		Library: Types.LibraryType
	) -> Types.KeySystemType,
}
local KeySystemModule: KeySystemModuleType = {
	New = nil,
}

function KeySystemModule:New(Properties, Library)
	local KeySystem: Types.KeySystemType = {
		Icon = Properties.Icon,
		Title = Properties.Title or "Key System",
		Author = Properties.Author,
		Body = Properties.Body,
		GetKey = Properties.GetKey,
		OnKey = Properties.OnKey,

		IsFlat = Properties.IsFlat or false,

		Thumbnail = Properties.Thumbnail or nil,
		Size = Properties.Size
			or Vector2.new(math.round(360 * Creator.GlobalScale), math.round(230 * Creator.GlobalScale)),
		ButtonAccentColor = Properties.ButtonAccentColor or "Red",
		ButtonTitleColor = Properties.ButtonTitleColor or "White",
		IconColor = Properties.IconColor or "Red",

		IconSize = Properties.IconSize or 22,

		Radius = Properties.Radius or math.round(19 * Creator.GlobalScale),
		Padding = 4 * Creator.GlobalScale,

		Closed = false,
	}

	local TopbarHeight = math.round(19 * Creator.GlobalScale) * 2
	local ButtonsPadding = math.round(7.8 * Creator.GlobalScale) + 1

	local IsThumbnail = KeySystem.Thumbnail and KeySystem.Thumbnail.Enabled or false
	local ThumbnailWidth = IsThumbnail and KeySystem.Thumbnail and KeySystem.Thumbnail.Width
		or KeySystem.Size.X / 2 - KeySystem.Padding - 16
	local IsThumbnailRight = KeySystem.Thumbnail and KeySystem.Thumbnail.Side and KeySystem.Thumbnail.Side == "Right"

	local ThreeDPart = nil
	--ThreeDPart = ThreeDModule:New(Library)

	--[[local KeySystemFolder = Creator:New("Folder", {
		Name = "KeySystem",
		--Parent = ThreeDPart.SurfaceGui,
		Parent = Library.ScreenGui,
	})]]
	local KeySystemFolder = Library.ScreenGui.KeySystem

	local Icon = KeySystem.Icon
			and Creator.IconsModule:GetImage({
				Icon = KeySystem.Icon,
				IconSize = KeySystem.IconSize,
				IconTheme = KeySystem.IconColor,
			})
		or nil

	local Title = Creator:New("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Text = Properties.Title,
		TextSize = 17,
		--TextSize = KeySystem.Author ~= nil and 15 or 17,
		FontFace = Creator:SetFont("Medium"),
		TextXAlignment = "Left",
		ThemeTag = {
			TextColor3 = "KeySystemTitle",
		},
	})

	local Author = KeySystem.Author
			and Creator:New("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = "Y",
				BackgroundTransparency = 1,
				Text = Properties.Author,
				TextSize = 13,
				FontFace = Creator:SetFont("Regular"),
				TextXAlignment = "Left",
				ThemeTag = {
					TextColor3 = "KeySystemAuthor",
				},
			})
		or nil

	local Body = KeySystem.Body
			and Creator:New("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = "Y",
				BackgroundTransparency = 1,
				Text = Properties.Body,
				TextSize = 16,
				FontFace = Creator:SetFont("Regular"),
				TextXAlignment = "Left",
				ThemeTag = {
					TextColor3 = "KeySystemAuthor",
				},
				TextWrapped = true,
			})
		or nil

	local Topbar = Creator:New("Frame", {
		Name = "Topbar",
		Size = UDim2.new(1, 0, 0, TopbarHeight),
		BackgroundTransparency = 1,
		ZIndex = 99999,
	}, {
		Creator:New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			ClipsDescendants = true,
			BackgroundTransparency = 1,
			Name = "Mask",
		}, {
			Creator:DynamicShape(
				KeySystem.Radius,
				KeySystem.Thumbnail
						and KeySystem.Thumbnail.Enabled
						and (IsThumbnailRight and "Squircle-TL-BL" or "Squircle-TR-BR")
					or "Squircle",
				{
					Size = UDim2.new(1, 0, 4, 0),
					Name = "Cut",
					ThemeTag = {
						ImageColor3 = "Background",
					},
				},
				{
					Creator:New("UIGradient", {
						ThemeTag = {
							Color = "HeaderHalfHalfHalfGradient",
						},
						Rotation = -90,
					}),
				}
			),
		}),
		Creator:New("Frame", {
			Name = "Content",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			Creator:New("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				Name = "Left",
				BackgroundTransparency = 1,
			}, {
				Icon,
				Creator:New("Frame", {
					Size = UDim2.new(1, 0, 1, 0),
					Name = "Title",
					BackgroundTransparency = 1,
				}, {
					Title,
					Author,
					Creator:New("UIListLayout", {
						FillDirection = "Vertical",
						HorizontalAlignment = "Left",
						VerticalAlignment = "Center",
						Padding = UDim.new(0, 0),
					}),
				}),
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					HorizontalAlignment = "Left",
					VerticalAlignment = "Center",
					Padding = UDim.new(0, KeySystem.Padding * 2),
				}),
				Creator:New("UIPadding", {
					PaddingLeft = UDim.new(0, math.round(9 * Creator.GlobalScale)),
					PaddingRight = UDim.new(0, math.round(9 * Creator.GlobalScale)),
				}),
			}),
			Creator:New("Frame", {
				Size = UDim2.new(0, 0, 1, 0),
				Name = "Right",
				BackgroundTransparency = 1,
				AutomaticSize = "X",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				ZIndex = 999999,
			}, {
				--SidebarToggleButton.HolderFrame,
				Creator:New("UIPadding", {
					PaddingLeft = UDim.new(0, math.round(7.6 * Creator.GlobalScale)),
					PaddingRight = UDim.new(0, math.round(7.6 * Creator.GlobalScale)),
				}),
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					HorizontalAlignment = "Right",
					VerticalAlignment = "Center",
				}),
			}),
		}),
	})

	local Footer = Creator:New("Frame", {
		Name = "Footer",
		Size = UDim2.new(1, 0, 0, TopbarHeight * 2 - (ButtonsPadding * 1)),
		BackgroundTransparency = 1,
		ZIndex = 99999,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
	}, {
		Creator:New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			ClipsDescendants = true,
			BackgroundTransparency = 1,
			Name = "Mask",
		}, {
			Creator:DynamicShape(
				KeySystem.Radius,
				KeySystem.Thumbnail
						and KeySystem.Thumbnail.Enabled
						and (IsThumbnailRight and "Squircle-TL-BL" or "Squircle-TR-BR")
					or "Squircle",
				{
					Size = UDim2.new(1, 0, 4, 0),
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 0, 1, 0),
					Name = "Cut",
					ThemeTag = {
						ImageColor3 = "Background",
					},
				},
				{
					Creator:New("UIGradient", {
						ThemeTag = {
							Color = "HeaderHalfHalfHalfGradient",
						},
						Rotation = 90,
					}),
				}
			),
		}),
		Creator:New("Frame", {
			Size = UDim2.new(1, 0, 0, TopbarHeight),
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.new(0, 0, 0, 0),
			Name = "InputHolder",
			BackgroundTransparency = 1,
		}, {
			Creator:New("UIPadding", {
				PaddingTop = UDim.new(0, ButtonsPadding),
				PaddingLeft = UDim.new(0, ButtonsPadding),
				PaddingRight = UDim.new(0, ButtonsPadding),
				PaddingBottom = UDim.new(0, ButtonsPadding),
			}),
		}),
		Creator:New("Frame", {
			Name = "Content",
			Size = UDim2.new(1, 0, 0, TopbarHeight),
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			Creator:New("Frame", {
				Size = UDim2.new(0, 0, 1, 0),
				Name = "Left",
				BackgroundTransparency = 1,
				AutomaticSize = "X",
				ZIndex = 999999,
			}, {
				Creator:New("UIPadding", {
					PaddingTop = UDim.new(0, ButtonsPadding),
					PaddingLeft = UDim.new(0, ButtonsPadding),
					PaddingRight = UDim.new(0, ButtonsPadding),
					PaddingBottom = UDim.new(0, ButtonsPadding),
				}),
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					HorizontalAlignment = "Right",
					VerticalAlignment = "Center",
				}),
			}),
			Creator:New("Frame", {
				Size = UDim2.new(0, 0, 1, 0),
				Name = "Right",
				BackgroundTransparency = 1,
				AutomaticSize = "X",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				ZIndex = 999999,
			}, {
				--SidebarToggleButton.HolderFrame,
				Creator:New("UIPadding", {
					PaddingTop = UDim.new(0, ButtonsPadding),
					PaddingLeft = UDim.new(0, ButtonsPadding),
					PaddingRight = UDim.new(0, ButtonsPadding),
					PaddingBottom = UDim.new(0, ButtonsPadding),
				}),
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					HorizontalAlignment = "Right",
					VerticalAlignment = "Center",
					Padding = UDim.new(0, math.round(3.6 * Creator.GlobalScale) + 5),
				}),
			}),
		}),
	})

	--InputFrame.InputFrame.AutomaticSize = "None"
	--InputFrame.InputFrame.Size = UDim2.new(1, 0, 1, 0)

	local Frame = ModalModule:New({
		Size = Vector2.new(KeySystem.Size.X, KeySystem.Size.Y),
		Window = KeySystem,
		Parent = KeySystemFolder,
	})
	Frame.HolderFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	Frame.HolderFrame.Position = UDim2.new(0.5, 0, 0.5, 0)

	local function CheckKey(Key)
		if KeySystem.OnKey and KeySystem.OnKey(Key) then
			Frame:Close(true)
			return true
		end

		return false
	end

	local InputFrame = InputModule:New({
		Placeholder = "Enter a key...",
		Icon = "solar:key-minimalistic-linear",

		FullWidth = true,

		StrokeColor = KeySystem.ButtonAccentColor,

		IsBlur = true,

		AutoTitleSize = true,
		OnChange = function(Value, EnterPressed)
			if EnterPressed then
				CheckKey(Value)
			end
		end,

		Window = KeySystem,
		Library = Library,
		Parent = Footer.InputHolder,
	})

	--left and right
	do
		if IsThumbnail then
			--[[Creator:New("Frame", {
				Size = UDim2.new(
					0,
					IsThumbnail and KeySystem.Thumbnail and ThumbnailWidth + (KeySystem.Padding * 2)
						or KeySystem.Size.X + (KeySystem.Padding * 2),
					1,
					0
				),
				BackgroundTransparency = 1,
				Name = "Left",
				Parent = Frame.ModalFrame,
			}, {
				Creator:New("ImageLabel", {
					Size = UDim2.new(1, -KeySystem.Padding * 2, 1, -KeySystem.Padding * 2),
					BackgroundTransparency = 1,
					Image = IsThumbnail and KeySystem.Thumbnail and KeySystem.Thumbnail.Image or nil,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					ScaleType = "Crop",
					Name = "Image",
				}, {
					Creator:New("UICorner", {
						CornerRadius = UDim.new(0, KeySystem.Radius - KeySystem.Padding),
					}),
					Creator:New("Frame", {
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
					}, {
						Creator:New("UICorner", {
							CornerRadius = UDim.new(0, KeySystem.Radius - KeySystem.Padding),
						}),
						Creator:New("UIStroke", {
							Thickness = 1,
							BorderStrokePosition = "Inner",
							ThemeTag = {
								Color = "Hover",
							},
						}),
					}),
					Creator:DynamicShape(KeySystem.Radius - KeySystem.Padding, "SquircleSubtract", {
						Name = "Mask",
						Size = UDim2.new(1, 0, 1, 0),
						ThemeTag = {
							ImageColor3 = "Background",
						},
					}),
				}),
			})]]

			local LeftFrame = Creator:New("Frame", {
				Size = UDim2.new(
					0,
					IsThumbnail and KeySystem.Thumbnail and ThumbnailWidth + (KeySystem.Padding * 2)
						or KeySystem.Size.X + (KeySystem.Padding * 2),
					1,
					0
				),
				BackgroundTransparency = 1,
				Name = "Left",
				AnchorPoint = IsThumbnailRight and Vector2.new(1, 0) or Vector2.new(0, 0),
				Position = IsThumbnailRight and UDim2.new(1, 0, 0, 0) or UDim2.new(0, 0, 0, 0),
				Parent = Frame.ModalFrame,
			})

			local ImageFrame = ImageModule:New({
				Parent = LeftFrame,
				Image = KeySystem.Thumbnail and KeySystem.Thumbnail.Image or "",
				ScaleType = "Crop",
				Radius = KeySystem.Radius - KeySystem.Padding,
				IsStroke = true,
				Window = KeySystem,
			})
			ImageFrame.ImageFrame.Size = UDim2.new(1, -KeySystem.Padding * 2, 1, -KeySystem.Padding * 2)
			ImageFrame.ImageFrame.AnchorPoint = Vector2.new(0.5, 0.5)
			ImageFrame.ImageFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
		end

		Creator:New("Frame", {
			Size = UDim2.new(1, IsThumbnail and -ThumbnailWidth - KeySystem.Padding or 0, 1, 0),
			BackgroundTransparency = 1,
			AnchorPoint = IsThumbnailRight and Vector2.new(0, 0) or Vector2.new(1, 0),
			Position = IsThumbnailRight and UDim2.new(0, 0, 0, 0) or UDim2.new(1, 0, 0, 0),
			Name = "Right",
			Parent = Frame.ModalFrame,
		}, {
			Topbar,
			Creator:New("ScrollingFrame", {
				Size = UDim2.new(1, 0, 1, -TopbarHeight / 2),
				Position = UDim2.new(0, 0, 0, TopbarHeight / 4),
				ScrollingDirection = "Y",
				ScrollBarThickness = 0,
				ScrollBarImageTransparency = 1,
				BackgroundTransparency = 1,
				CanvasSize = UDim2.new(0, 0, 0, 0),
				AutomaticCanvasSize = "Y",
			}, {
				Creator:New("UIListLayout", {
					FillDirection = "Vertical",
					VerticalAlignment = "Top",
					HorizontalAlignment = "Left",
					Padding = UDim.new(0, KeySystem.Padding),
				}),
				Creator:New("UIPadding", {
					PaddingTop = UDim.new(0, TopbarHeight - (TopbarHeight / 4)),
					PaddingLeft = UDim.new(0, math.round(9 * Creator.GlobalScale)),
					PaddingRight = UDim.new(0, math.round(9 * Creator.GlobalScale)),
					PaddingBottom = UDim.new(0, (TopbarHeight * 2) - (TopbarHeight / 4) - ButtonsPadding),
				}),
				Body,
			}),
			Footer,
		})
	end

	--[[
	local Frame = Creator:DynamicShape(KeySystem.Radius, "Squircle", {
		Size = UDim2.new(0, KeySystem.Size.X, 0, KeySystem.Size.Y),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ThemeTag = {
			ImageColor3 = "Background",
		},
		Name = "KeySystem",
		Active = true,
		Parent = KeySystemFolder,
		ZIndex = 9999,
	}, {
		
	})
	]]

	-- close btn
	StretchButtonModule:New({
		Icon = "lucide:x",
		IconSize = math.round(13 * Creator.GlobalScale),
		Size = math.round(24 * Creator.GlobalScale),
		Parent = Topbar.Content.Right,
		Window = KeySystem,
		IsBlur = true,
		OnClick = function()
			if KeySystem.Closed then
				return
			end

			KeySystem.Closed = true

			--[[local Deg = 90

			for I = 1, Deg do
				ThreeDPart:SetOffset(CFrame.Angles(math.rad(I), 0, 0))
				task.wait(1 / 120)
			end]]

			--[[if ThreeDPart then
				Creator.TweenModule
					:Tween(
						ThreeDPart.Part.Offset,
						0.5,
						{ Value = CFrame.Angles(math.rad(90), 0, 0) },
						Enum.EasingStyle.Quart,
						Enum.EasingDirection.In
					)
					:Play()
			end]]

			Frame:Close(true)
		end,
	})

	-- contineue
	ButtonModule:New({
		Title = "Continue",
		Parent = Footer.Content.Right,
		PaddingX = math.round(6 * Creator.GlobalScale),
		AccentColor = KeySystem.ButtonAccentColor,
		TitleColor = KeySystem.ButtonTitleColor,
		Window = KeySystem,

		IsBlur = true,

		OnClick = function()
			CheckKey(InputFrame.InputFrame.Highlight.TextBox.Text)
		end,
	})

	-- getkey btn
	if KeySystem.GetKey then
		ButtonModule:New({
			Title = "Get key",
			Parent = Footer.Content.Left,
			PaddingX = math.round(6 * Creator.GlobalScale),
			AccentColor = "Button",
			Window = KeySystem,

			IsBlur = true,

			OnClick = function()
				if Creator:IsExploit() then
					setclipboard(KeySystem.GetKey)
				end
			end,
		})
	end

	Creator.DragModule:New(
		Frame.HolderFrame,
		{ Topbar, Frame.ModalFrame:FindFirstChild("Left") },
		function(Frame: Instance) end,
		function(Frame: Instance) end,
		function(Frame: Instance) end
	)

	Frame:Open()

	return KeySystem
end

return KeySystemModule
