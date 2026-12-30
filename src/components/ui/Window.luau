local Types = require(script.Parent.Parent.Parent.types)
local Creator = require(script.Parent.Parent.Parent.modules.creator)

local WindowModule = {
	DefaultRadius = math.round(16 * Creator.GlobalScale),

	DefaultSize = Vector2.new(460 * Creator.GlobalScale, 260 * Creator.GlobalScale),
	DefaultMinSize = Vector2.new(360 * Creator.GlobalScale, 200 * Creator.GlobalScale),
	DefaultMaxSize = Vector2.new(620 * Creator.GlobalScale, 480 * Creator.GlobalScale),
}

local TabModule = require(script.Parent.Tab)
--local StretchButtonModule = require(script.Parent.StretchButton)
local ModalModule = require(script.Parent.Modal)
local ButtonModule = require(script.Parent.Button)
local ConfigModule = require(script.Parent.Parent.Parent.modules.config)
local TagModule = require(script.Parent.Tag)
--local SearchModule = require(script.Parent.Parent.core.search)
local BottomButtonModule = require(script.Parent.BottomButton)
local SettingsModule = require(script.Parent.Parent.core.settings)
local AdvancedDialogModule = require(script.Parent.AdvancedDialog)

local LastWindowClicked = nil

function WindowModule:New(Properties: Types.WindowPropertiesType, Library: Types.LibraryType)
	local Window: Types.WindowType =
		{
			Index = Creator:GenerateGUID(),

			Icon = Properties.Icon,
			Title = Properties.Title,
			Author = Properties.Author,

			Size = Properties.Size or WindowModule.DefaultSize,
			MinSize = Properties.MinSize or WindowModule.DefaultMinSize,
			MaxSize = Properties.MaxSize or WindowModule.DefaultMaxSize,

			Radius = Properties.Radius or WindowModule.DefaultRadius,
			SidebarWidth = Properties.SidebarWidth or Properties.SidebarOnlyIcon and ((math.round(
				12 * Creator.GlobalScale
			) * 2) + (math.round(4 * Creator.GlobalScale) * 2)) or (140 * Creator.GlobalScale),
			SidebarOnlyIcon = Properties.SidebarOnlyIcon or false,
			DragWidth = Properties.DragWidth or 140,

			ElementRadius = 0,

			User = Properties.User or { Anonymous = false, Enabled = false },

			--TopbarStyle = Properties.TopbarStyle or "Default",

			Padding = math.round(4 * Creator.GlobalScale),

			IconColor = Properties.IconColor or "WindowIcon",
			IconSize = Properties.IconSize or 18,

			IsRefraction = Properties.IsRefraction or false,

			Opened = false,
			ShowingSomething = false,

			ShowSomething = nil,
			HideSomething = nil,

			BottomButton = nil,

			--IsSearchBar = Properties.IsSearchBar or false,
			--IsSidebarToggle = Properties.IsSidebarToggle or false,

			IsFlat = Properties.IsFlat or false,

			AccentColor = Properties.AccentColor or "Blue",
			AccentForegroundColor = Properties.AccentForegroundColor or "White",

			Holder = nil,

			Open = nil,
			Close = nil,
			Destroy = nil,

			SetTitle = nil,

			Tab = nil,
			Tag = nil,
			Dialog = nil,
			AdvancedDialog = nil,

			DarkeningFrame = nil,

			ActiveDialogs = {},

			Config = Properties.Config,
			Flags = {},

			AllElementsWithFlag = {},
			AllElements = {},

			OnValueChange = nil,
			OnValueChangeFuncs = {},

			--

			--FileSystemModule = nil,
		}

	Window.ElementRadius = Window.Radius - (Window.IsFlat and 9 or 4)

	local IsOpening = false
	--local IsSearchBarOpened = false

	--local SettingsOpened = false

	local TopbarHeight = math.round(16 * Creator.GlobalScale) * 2

	local ResizeTweenTime = 0.1

	Window.OnValueChange = Creator.SignalModule:New(Window.OnValueChangeFuncs)

	Window.User.OnValueChangeFuncs = {}

	--print(TopbarHeight)

	Window.Size = Vector2.new(
		math.clamp(Window.Size.X, Window.MinSize.X, Window.MaxSize.X),
		math.clamp(Window.Size.Y, Window.MinSize.Y, Window.MaxSize.Y)
	)

	Window.Flags = setmetatable({}, {
		__index = function(_, Flag: string): any
			return Window.AllElementsWithFlag[Flag].Value
		end,
		__newindex = function(_, Flag: string, Value: any)
			task.spawn(function()
				repeat
					task.wait()
				until Window.AllElementsWithFlag[Flag] and Window.AllElementsWithFlag[Flag].Set

				Window.AllElementsWithFlag[Flag]:Set(Value)
			end)
		end,
		__iter = function()
			local key: string?
			return function()
				local element
				key, element = next(Window.AllElementsWithFlag, key)
				if key then
					--print(key, element)
					return key, element.Value
				end
				return nil
			end
		end,
	}) :: any

	if Window.Config and Window.Config.Path then
		local Config = ConfigModule:Init(Window, Creator)
		Window.Config = setmetatable({}, {
			__index = function(_, Key: string)
				return Config[Key]
			end,
			__newindex = function(_, Key: string, Value: any)
				if Key == "Path" and typeof(Value) == "string" then
					Config:SetPath(Value)
				else
					Config[Key] = Value
				end
			end,
			__iter = function()
				return next, Config
			end,
		}) :: any
	end

	table.insert(Library.Windows, Window)

	-- activity

	local _WindowActivity = Library.Island:Activity({
		ID = "Window" .. Window.Index,

		SmallLeftIcon = Window.Icon,
		--SmallLeftIcon = "solar:notebook-minimalistic-bold",
		SmallLeftIconColor = Window.IconColor,
		SmallRightTitle = Window.Title,

		SmallIcon = Window.Icon,
		SmallIconColor = Window.IconColor,
		SmallTitle = Window.Title,

		--Hidden = true,

		OpenBigOnHold = true,

		BigSize = Vector2.new(360, 66),
		BigLeft = {
			Library.Island.Templates:Title({
				Icon = Window.Icon,
				Title = Window.Title,
				Content = Window.Author,

				IconColor = Window.IconColor,
			}),
		},
		BigRight = {
			Library.Island.Templates:Buttons({
				Actions = {
					{
						Title = "Unload",
						AccentColor = "RedHalf2Transparent",
						TitleColor = "Red",
						OnClick = function()
							Window:Destroy()
						end,
					},
					{
						Title = "Show",
						AccentColor = Window.AccentColor,
						TitleColor = Window.AccentForegroundColor,
						OnClick = function()
							if Window.Opened then
								Window:Close()
							else
								Window:Open()
							end
						end,
					},
				},
			}),
		},

		OnClick = function(CurrentActivity)
			--CurrentActivity:Hide()
			--Library.Island:RefreshActivities()

			if Window.Opened then
				Window:Close()
			else
				Window:Open()
			end
		end,
	})

	--Window.FileSystemModule = require(script.Parent.Parent.Parent.modules.creator.FileSystem):Init(Library, Window)

	local ShadowFrame = Creator:New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		Name = "Shadow",
		BackgroundTransparency = 1,
	}, {
		Creator:New("UICorner", {
			Name = "Corner",
			CornerRadius = UDim.new(0, Window.Radius),
		}),
		Creator:New("UIShadow", {
			Name = "Shadow",
			BlurRadius = UDim.new(0, 48),
			ThemeTag = {
				Color = "Shadow",
			},
		}),
	})

	local DarkeningFrame = Creator:DynamicShape(Window.Radius, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 1,
		ImageColor3 = Color3.fromRGB(0, 0, 0),
		Name = "Darkening",
		ZIndex = 999999999,
		Active = true,
		Visible = false,
	})

	Window.DarkeningFrame = DarkeningFrame

	--local DarkeningFrameInput = Creator:GenerateGUID()
	Creator:AddSignal(DarkeningFrame.InputBegan, function(Input: InputObject) -- damn i love this input system
		if next(Window.ActiveDialogs) == nil then
			return
		end

		if Creator:IsInputClick(Input) and not Creator:IsInputExist(Input) then
			--Creator.CurrentInput = DarkeningFrameInput
			Creator:AddInput(Input)
		end
	end)

	local WindowHolder = Creator:New("Frame", {
		--AutomaticSize = "XY",
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 0, 0, 0),
		Parent = Library.ScreenGui:FindFirstChild("Windows"),
		--AnchorPoint = Vector2.new(0.5, 0.5),
		--Position = UDim2.new(0.5, 0, 0.5, 0),
		Position = UDim2.new(0.5, -Window.Size.X / 2, 0.5, -Window.Size.Y / 2),
		Name = "Window",
		Visible = false,
		ZIndex = 0,
	}, {
		ShadowFrame,
		DarkeningFrame,

		Creator:New("Frame", {
			Name = "Blur",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			--BackgroundTransparency = 0,
			--ThemeTag = {
			--	BackgroundColor3 = "BackgroundHalfTransparent",
			--},
			ZIndex = -99999,
		}, {
			Creator:New("UICorner", {
				CornerRadius = UDim.new(0, Window.Radius),
			}),
			Creator:New("UIBlur", {
				Strength = "Heavy",
				Color = Color3.fromHex("#ffffff"),
			}),
		}),
	})

	Window.Holder = WindowHolder

	Creator:AddSignal(WindowHolder.InputBegan, function(Input: InputObject)
		if Creator:IsInputClick(Input) then
			if LastWindowClicked and LastWindowClicked ~= Window.Index then
				return
			end

			LastWindowClicked = Window.Index

			WindowHolder.ZIndex = 9999

			for _, OtherWindow in next, Library.Windows do
				if OtherWindow.Index ~= Window.Index then
					OtherWindow.Holder.ZIndex = 0
				end
			end
		end
	end)

	Creator:AddSignal(WindowHolder.InputEnded, function(Input: InputObject)
		if Creator:IsInputClick(Input) then
			if LastWindowClicked and LastWindowClicked ~= Window.Index then
				return
			end

			LastWindowClicked = nil
		end
	end)

	local WindowStaticHolder = Creator:New("Frame", {
		AutomaticSize = "XY",
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 0, 0, 0),
		Parent = WindowHolder,
		--AnchorPoint = Vector2.new(0.5, 0.5),
		--Position = UDim2.new(0.5, 0, 0.5, 0),
		Name = "Static",
	})
	local WindowCanvasGroupHolder =
		Creator:New("CanvasGroup", { -- canvas group are suck bcus its so blury on lowend deviceds bruh
			AutomaticSize = "XY",
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 0, 0, 0),
			Parent = WindowHolder,
			Name = "Transparency",
			GroupTransparency = 1,
		})

	local WindowContentHolder = Creator:New("Frame", {
		AutomaticSize = "XY",
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 0, 0, 0),
		Parent = WindowCanvasGroupHolder,
		Name = "Content",
	}, {
		Creator:New("UIListLayout", {
			FillDirection = "Vertical",
			Padding = UDim.new(0, 0),
		}),
	})

	--local Icon
	--[[ = Window.Icon
		and Creator.IconsModule:GetImage({
			Icon = Window.Icon,
			IconTheme = Window.IconColor,
			IconSize = Window.IconSize,
		})]]

	local Title = Window.Title
			and Creator:New("TextLabel", {
				Size = UDim2.new(0, 0, 0, 0),
				AutomaticSize = "XY",
				BackgroundTransparency = 1,
				FontFace = Creator:SetFont("Medium"),
				Text = Properties.Title,
				TextSize = math.round(12 * Creator.GlobalScale),
				TextXAlignment = "Left",
				ThemeTag = {
					TextColor3 = "WindowTitle",
				},
			}, {
				Creator:New("UIPadding", {
					PaddingLeft = UDim.new(0, Window.Padding - 1),
					PaddingRight = UDim.new(0, Window.Padding - 1),
				}),
			})
		or nil

	--local TopbarButtons

	--[[if Window.TopbarStyle == "Mac" then
		local Buttons = {}

		TopbarButtons = Creator:New("Frame", {
			Size = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
			AutomaticSize = "XY",
		}, {
			Creator:New("UIListLayout", {
				FillDirection = "Horizontal",
				VerticalAlignment = "Center",
				Padding = UDim.new(0, Window.Padding * 1.2),
			}),
			Creator:New("UIPadding", {
				PaddingTop = UDim.new(0, 3),
				PaddingLeft = UDim.new(0, 3),
				PaddingRight = UDim.new(0, 3),
				PaddingBottom = UDim.new(0, 3),
			}),
		})

		local function CreateTopbarButton(Icon, Color, IconColor, IconHoverColor, OnClick)
			local ButtonIcon = Creator.IconsModule:GetImage({
				Icon = Icon,
				IconSize = 14,
				IconTheme = IconColor,
			})
			ButtonIcon.AnchorPoint = Vector2.new(0.5, 0.5)
			ButtonIcon.Position = UDim2.new(0.5, 0, 0.5, 0)

			local Button = Creator:DynamicShape(999, "Squircle", {
				Size = UDim2.new(0, Window.Padding * 2.2, 0, Window.Padding * 2.2),
				ThemeTag = {
					ImageColor3 = Color,
				},
				Parent = TopbarButtons,
			}, {
				ButtonIcon,
			})

			Buttons[#Buttons + 1] = { Icon = ButtonIcon, IconColor = IconColor, IconHoverColor = IconHoverColor }
		end

		CreateTopbarButton("lucide:x", "Red", "BlackTransparent", "Black", function() end)
		CreateTopbarButton("lucide:minus", "Yellow", "BlackTransparent", "Black", function() end)
		CreateTopbarButton("lucide:chevrons-up-down", "Green", "BlackTransparent", "Black", function() end)

		Creator:AddSignal(TopbarButtons.MouseEnter, function()
			for _, Button in next, Buttons do
				local IconColor = Creator.ThemeModule:SetThemeTag(Button.Icon, "ImageColor3", Button.IconHoverColor)
				Button.Icon.ImageColor3 = IconColor.Color
				Button.Icon.ImageTransparency = IconColor.Transparency
			end
		end)
		Creator:AddSignal(TopbarButtons.MouseLeave, function()
			for _, Button in next, Buttons do
				local IconColor = Creator.ThemeModule:SetThemeTag(Button.Icon, "ImageColor3", Button.IconColor)
				Button.Icon.ImageColor3 = IconColor.Color
				Button.Icon.ImageTransparency = IconColor.Transparency
			end
		end)
	end]]

	local Topbar = Creator:New("Frame", {
		Size = UDim2.new(1, 0, 0, TopbarHeight),
		Visible = not Window.SidebarOnlyIcon,
		BackgroundTransparency = 1,
		ZIndex = 99999999,
		Active = true,
	}, {
		--[[Creator:New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			ClipsDescendants = true,
			BackgroundTransparency = 1,
			Name = "Mask",
		}, {
			Creator:DynamicShape(Window.Radius, "Squircle-TL-BL", {
				Size = UDim2.new(1, 0, 2, 0),
				Name = "Cut",
				ThemeTag = {
					ImageColor3 = "Background",
				},
			}, {
				Creator:New("UIGradient", {
					ThemeTag = {
						Color = "HeaderHalfGradient",
					},
					Rotation = -90,
				}),
			}),
		}),]]
		Creator:New("Frame", {
			Name = "Content",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			Creator:New("ScrollingFrame", {
				Size = UDim2.new(1, 0, 1, 0),
				AutomaticCanvasSize = "X",
				ScrollingDirection = "X",
				ScrollBarThickness = 0,
				ScrollBarImageTransparency = 1,
				CanvasSize = UDim2.new(0, 0, 0, 0),
				Name = "Left",
				BackgroundTransparency = 1,
				ScrollingEnabled = false,
			}, {
				--TopbarButtons,
				--Icon,
				Title,
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					HorizontalAlignment = "Left",
					VerticalAlignment = "Center",
					Padding = UDim.new(0, Window.Padding / 1.5),
				}),
				Creator:New("UIPadding", {
					PaddingLeft = UDim.new(0, 13),
					PaddingRight = UDim.new(0, 13),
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
					PaddingLeft = UDim.new(0, math.round(3 * Creator.GlobalScale)),
					PaddingRight = UDim.new(0, math.round(3 * Creator.GlobalScale)),
				}),
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					HorizontalAlignment = "Right",
					VerticalAlignment = "Center",
					Padding = UDim.new(0, math.round(3 * Creator.GlobalScale)),
				}),
			}),
		}),
	})

	local UserFrameHeight = Window.SidebarOnlyIcon and TopbarHeight or math.round(TopbarHeight * 1.5)

	local UserFrame = Creator:New("TextButton", {
		Size = UDim2.new(1, -Window.Radius, 0, UserFrameHeight),
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		ZIndex = 99999999,
		Active = true,
		Visible = Window.User and Window.User.Enabled or false,
	}, {
		Creator:New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			ClipsDescendants = true,
			BackgroundTransparency = 1,
			Name = "Mask",
			ZIndex = 0,
		}, {
			Creator:DynamicShape(Window.Radius, "Squircle-TL-BL", {
				Size = UDim2.new(1, 0, 2, 0),
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, 0),
				Name = "Cut",
				ThemeTag = {
					ImageColor3 = "Background",
				},
			}, {
				Creator:New("UIGradient", {
					ThemeTag = {
						Color = "HeaderHalfGradient",
					},
					Rotation = 90,
				}),
			}),
		}),
		Creator:DynamicShape(Window.Radius - Window.Padding, "Squircle", {
			Name = "Background",
			Size = UDim2.new(1, -Window.Padding * 2, 1, -Window.Padding * 2),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			ThemeTag = {
				ImageColor3 = "UserFrame",
			},
			Active = true,
		}, {
			Creator:DynamicShape(999, "Squircle", {
				Size = not Window.SidebarOnlyIcon and UDim2.new(
					0,
					UserFrameHeight - (Window.Padding * 4),
					0,
					UserFrameHeight - (Window.Padding * 4)
				) or UDim2.new(1, 0, 1, 0),
				ThemeTag = {
					ImageColor3 = "UserIcon",
				},
				Name = "User",
			}, {
				Creator:New("ImageLabel", {
					Size = UDim2.new(1, 0, 1, 0),
					--[[Image = Creator.Services.Players:GetUserThumbnailAsync(
						Creator.Services.Players.LocalPlayer.UserId,
						Enum.ThumbnailType.HeadShot,
						Enum.ThumbnailSize.Size420x420
					),]]
					Name = "Icon",
					BackgroundTransparency = 1,
				}, {
					Creator:New("UICorner", {
						CornerRadius = UDim.new(1, 0),
					}),
				}),
			}),
			Creator:New("Frame", {
				Size = UDim2.new(1, (-(UserFrameHeight - (Window.Padding * 4)) - (Window.Padding * 2)), 1, 0),
				BackgroundTransparency = 1,
				Name = "VStack",
				Visible = not Window.SidebarOnlyIcon,
			}, {
				Creator:New("UIListLayout", {
					FillDirection = "Vertical",
					VerticalAlignment = "Center",
					Padding = UDim.new(0, 1),
				}),
				Creator:New("TextLabel", {
					Name = "UserDisplayName",
					Text = Window.User and Window.User.Anonymous and "Anonymous"
						or Creator.Services.Players.LocalPlayer.DisplayName,
					TextSize = 16,
					ThemeTag = {
						TextColor3 = "UserFrameTitle",
					},
					FontFace = Creator:SetFont("Medium"),
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = "Y",
					TextTruncate = "AtEnd",
					TextXAlignment = "Left",
				}),
				Creator:New("TextLabel", {
					Name = "UserName",
					Text = Window.User and Window.User.Anonymous and "@anonymous"
						or "@" .. Creator.Services.Players.LocalPlayer.Name,
					TextSize = 13,
					ThemeTag = {
						TextColor3 = "UserFrameContent",
					},
					FontFace = Creator:SetFont("Regular"),
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = "Y",
					TextTruncate = "AtEnd",
					TextXAlignment = "Left",
				}),
			}),
			not Window.SidebarOnlyIcon and Creator:New("UIPadding", {
				PaddingTop = UDim.new(0, Window.Padding),
				PaddingLeft = UDim.new(0, Window.Padding),
				PaddingRight = UDim.new(0, Window.Padding),
				PaddingBottom = UDim.new(0, Window.Padding),
			}) or nil,
			Creator:New("UIListLayout", {
				FillDirection = "Horizontal",
				VerticalAlignment = "Center",
				Padding = UDim.new(0, Window.Padding * 2),
			}),
		}),
	})

	if Window.User and Window.User.OnClick then
		Creator:AddSignal(UserFrame.InputBegan, function(Input: InputObject)
			if Creator:IsInputMove(Input) then
				local UserFrameHoverColor =
					Creator.ThemeModule:SetThemeTag(UserFrame.Background, "ImageColor3", "UserFrameHover")

				Creator.TweenModule
					:Tween(UserFrame.Background, 0.12, {
						ImageColor3 = UserFrameHoverColor.Color,
						ImageTransparency = UserFrameHoverColor.Transparency,
					})
					:Play()
			end
		end)

		Creator:AddSignal(UserFrame.InputEnded, function(Input: InputObject)
			if Creator:IsInputMove(Input) then
				local UserFrameColor = Creator.ThemeModule:SetThemeTag(UserFrame.Background, "ImageColor3", "UserFrame")

				Creator.TweenModule
					:Tween(
						UserFrame.Background,
						0.12,
						{ ImageColor3 = UserFrameColor.Color, ImageTransparency = UserFrameColor.Transparency }
					)
					:Play()
			end
		end)
	end

	task.spawn(function()
		UserFrame.Background.User.Icon.Image = Creator.Services.Players:GetUserThumbnailAsync(
			Window.User and Window.User.Anonymous and 1 or Creator.Services.Players.LocalPlayer.UserId,
			Enum.ThumbnailType.HeadShot,
			Enum.ThumbnailSize.Size180x180
		)
	end)

	--search
	--local SidebarSearchButton
	--[[if Window.IsSearchBar then
		--SidebarSearchButton =
		StretchButtonModule:New({
			Icon = "solar:magnifer-outline",
			IconSize = math.round(13 * Creator.GlobalScale),
			Size = math.round(23 * Creator.GlobalScale),
			Parent = Topbar.Content.Right,
			--IsRefraction = true,
			Window = Window,

			OnClick = function()
				if IsSearchBarOpened then
					return
				end

				IsSearchBarOpened = true

				SearchModule:New({
					Window = Window,
					OnClose = function()
						IsSearchBarOpened = false
					end,
				})
			end,
		})
	end]]

	-- sidebar btn

	--local SidebarToggleButton

	--[[if Window.IsSidebarToggle then
		--SidebarToggleButton =
		StretchButtonModule:New({
			Icon = "solar:sidebar-minimalistic-outline",
			IconSize = math.round(13 * Creator.GlobalScale),
			Size = math.round(23 * Creator.GlobalScale),
			Parent = Topbar.Content.Right,
			--IsRefraction = true,
			Window = Window,
		})
	end]]
	--

	local SidebarResizeIndicator
	local SidebarResize
	if not Window.SidebarOnlyIcon then
		SidebarResizeIndicator = Creator:DynamicShape(999, "Squircle", {
			Size = UDim2.new(0, 4, 0, 56 * Creator.GlobalScale), -- UDim2.new(0, 4, 0, 64 * Creator.GlobalScale)
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Name = "Indicator",
			ThemeTag = {
				ImageColor3 = "IndicatorHidden",
			},
		})
		SidebarResize = Creator:New("Frame", {
			Size = UDim2.new(0, Window.Padding, 0, (64 * Creator.GlobalScale)),
			BackgroundTransparency = 1,
			Name = "Resize",
			ZIndex = 999999999,
			Active = true,
		}, {
			SidebarResizeIndicator,
		})
	end

	local WindowFrame = Creator:DynamicShape(Window.Radius, "Squircle", {
		Size = UDim2.fromOffset(Window.Size.X, Window.Size.Y),
		ThemeTag = {
			ImageColor3 = "Background",
		},
		--ImageTransparency = 1,
		Parent = WindowContentHolder,
		Name = "Background",
		Active = true,
	}, {
		--[[Creator:New("Frame", { ----- soon
			Name = "Blur",
			Size = UDim2.new(1, 0, 1, 0),
			--BackgroundTransparency = 0,
			ThemeTag = {
				BackgroundColor3 = "BackgroundHalfTransparent",
			},
			ZIndex = -99999,
		}, {
			Creator:New("UICorner", {
				CornerRadius = UDim.new(0, Window.Radius),
			}),
			Creator:New("UIBlur", {
				Strength = "Heavy",
				Color = Color3.fromHex("#ffffff"),
			}),
		}),]]
		Creator:New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			ZIndex = 999,
			BackgroundTransparency = 1,
			Name = "Content",
		}, {
			Creator:New("UIListLayout", {
				FillDirection = "Horizontal",
				Padding = UDim.new(0, -Window.Padding),
				VerticalAlignment = "Center",
				HorizontalAlignment = "Center",
			}),
			Creator:New("Frame", {
				Name = "Sidebar",
				Size = UDim2.new(0, Window.SidebarWidth, 1, 0),
				BackgroundTransparency = 1,
				ZIndex = 999999,
			}, {
				Topbar,
				Creator:New("CanvasGroup", {
					Size = UDim2.new(1, Window.Radius, 1, 0),
					Name = "TabsHolder",
					BackgroundTransparency = 1,
				}, {
					Creator:New("Frame", {
						Size = UDim2.new(1, -Window.Radius, 0, TopbarHeight),
						ClipsDescendants = true,
						BackgroundTransparency = 1,
						Name = "Mask",
						Visible = not Window.SidebarOnlyIcon,
						ZIndex = 9999999,
					}, {
						Creator:DynamicShape(Window.Radius, "Squircle-TL-BL", {
							Size = UDim2.new(1, 0, 2, 0),
							Name = "Cut",
							ThemeTag = {
								ImageColor3 = "Background",
							},
						}, {
							Creator:New("UIGradient", {
								ThemeTag = {
									Color = "HeaderHalfGradient",
								},
								Rotation = -90,
							}),
						}),
					}),
					Creator:New("UICorner", {
						CornerRadius = UDim.new(0, Window.Radius),
					}),
					Creator:New("ScrollingFrame", {
						Name = "Scroll",
						Size = UDim2.new(1, -Window.Radius, 1, 0),
						BackgroundTransparency = 1,
						ScrollBarThickness = 0,
						ScrollBarImageTransparency = 1,
						ScrollingDirection = "Y",
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.new(0, 0, 1, 0),
						AutomaticCanvasSize = "Y",
					}, {
						Creator:New("UIListLayout", {
							FillDirection = "Vertical",
							Padding = UDim.new(0, 3 * Creator.GlobalScale), --listpadding
							--VerticalAlignment = Window.SidebarOnlyIcon and "Center" or "Top",
						}),
						Creator:New("UIPadding", {
							PaddingTop = UDim.new(0, not Window.SidebarOnlyIcon and TopbarHeight or Window.Padding),
							PaddingLeft = UDim.new(0, Window.Padding),
							PaddingRight = UDim.new(0, Window.Padding),
							PaddingBottom = UDim.new(
								0,
								Window.User and Window.User.Enabled and UserFrameHeight or Window.Padding
							),
						}),
					}),
					UserFrame,
				}),
			}),
			SidebarResize,
			Creator:New("Frame", {
				Name = "PanelHolder",
				Size = UDim2.new(1, -Window.SidebarWidth + Window.Padding, 1, 0),
				BackgroundTransparency = 1,
			}, {

				Creator:DynamicShape(Window.Radius - Window.Padding, "Squircle", {
					Size = UDim2.new(1, -Window.Padding * 2, 1, -Window.Padding * 2),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					ThemeTag = {
						ImageColor3 = "Panel",
					},
					Name = "Panel",
					ZIndex = -1,
				}, {
					Creator.EditableSupported
							and Creator:DynamicShape(Window.Radius - Window.Padding, "SquircleSubtract", {
								Size = UDim2.new(1, 0, 1, 0),
								ThemeTag = {
									ImageColor3 = "Background",
								},
								ZIndex = 999999999,
							})
						or nil,
				}),
				--[[Creator:New("Frame", {
					Name = "BorderMask",
					Size = UDim2.new(1, -Window.Padding * 2, 1, -Window.Padding * 2),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					ZIndex = 999,
				}, {
					Creator:New("UICorner", {
						CornerRadius = UDim.new(0, Window.Radius - Window.Padding),
					}),
					Creator:New("UIStroke", {
						ThemeTag = {
							Color = "Background",
						},
						Thickness = Window.Padding / 1.5,
						--BorderStrokePosition = "Inner",
					}),
				}),]]
				Creator.EditableSupported
						and Creator:DynamicShape(Window.Radius, "SquircleStroke_Inner_" .. Window.Padding, {
							Size = UDim2.new(1, 0, 1, 0),
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(0.5, 0, 0.5, 0),
							ZIndex = 999,
							ThemeTag = {
								ImageColor3 = "Background",
							},
						})
					or nil,
			}),
		}),
	})

	--[[local function RefreshLayers()
		local Layers = {}

		for _, Layer in next, WindowFrame.Content.Sidebar.Scroll:GetDescendants() do
			if Layer.ClassName == "ImageLabel" or Layer.ClassName == "ImageButton" then
				if Layer.ImageContent.SourceType == Enum.ContentSourceType.Object then
					table.insert(Layers, Layer)
				end
			end
		end

		if SidebarSearchButton then
			SidebarSearchButton.RefractionLayers = Layers
		end

		if SidebarToggleButton then
			SidebarToggleButton.RefractionLayers = Layers
		end
	end]]

	--Creator:AddSignal(WindowFrame.Content.Sidebar.Scroll.ChildAdded, RefreshLayers)
	--Creator:AddSignal(WindowFrame.Content.Sidebar.Scroll.ChildRemoved, RefreshLayers)
	--RefreshLayers()

	local WindowUser = Window.User

	if WindowUser and WindowUser ~= {} then
		function WindowUser:SetEnabled(Value)
			WindowUser.Enabled = Value

			UserFrame.Visible = Value
			WindowFrame.Content.Sidebar.TabsHolder.Scroll.UIPadding.PaddingBottom =
				UDim.new(0, Value and UserFrameHeight or Window.Padding)
		end
		function WindowUser:SetAnonymous(Value)
			WindowUser.Anonymous = Value

			UserFrame.Background.User.Icon.Image = ""

			task.spawn(function()
				UserFrame.Background.User.Icon.Image = Creator.Services.Players:GetUserThumbnailAsync(
					Value and 1 or Creator.Services.Players.LocalPlayer.UserId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size180x180
				)
			end)
			UserFrame.Background.VStack.UserDisplayName.Text = Value and "Anonymous"
				or Creator.Services.Players.LocalPlayer.DisplayName
			UserFrame.Background.VStack.UserName.Text = Value and "@anonymous"
				or "@" .. Creator.Services.Players.LocalPlayer.Name
		end

		WindowUser.OnValueChange = Creator.SignalModule:New(WindowUser.OnValueChangeFuncs)

		--[[if WindowUser.Anonymous then
			WindowUser:SetAnonymous(true)
		end]]
	end

	Window.User = setmetatable({}, {
		__index = function(_, Key: string)
			return WindowUser[Key]
		end,
		__newindex = function(_, Key: string, Value: any)
			if Key == "Enabled" and typeof(Value) == "boolean" then
				WindowUser:SetEnabled(Value)
			elseif Key == "Anonymous" and typeof(Value) == "boolean" then
				WindowUser:SetAnonymous(Value)
			else
				WindowUser[Key] = Value
			end

			for _, Func in next, WindowUser.OnValueChangeFuncs or {} do
				task.spawn(function()
					local _, _ = pcall(function(...)
						return Func(Key, Value)
					end)
				end)
			end
		end,
		__iter = function()
			return next, WindowUser
		end,
	}) :: any

	local DragIndicatorBackground = Creator:DynamicShape(9999, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		Name = "Background",
		ThemeTag = {
			ImageColor3 = "Indicator",
		},
	}, nil, nil, true, nil, Vector2.new(Window.SidebarWidth * 2, Window.SidebarWidth), false)

	local DragIndicatorBackground2 = Creator:DynamicShape(9999, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		Name = "Background2",
		ThemeTag = {
			ImageColor3 = "BackgroundTransparent",
		},
	}, nil, nil, true, nil, Vector2.new(Window.SidebarWidth * 2, Window.SidebarWidth), false)

	local BottomFrame = Creator:New("Frame", {
		Name = "Bottom",
		Size = UDim2.new(1, 0, 0, math.round(10 * Creator.GlobalScale)),
		Position = UDim2.new(0, 0, 1, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Parent = WindowHolder,
	}, {
		Creator:New("Frame", {
			--Text = "",
			Name = "Drag",
			Size = UDim2.new(0, Window.DragWidth + (4.5 * Creator.GlobalScale * 2), 1, 0),
			--AutomaticSize = "X",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Active = true,
		}, {
			Creator:New("TextButton", { -- hitbox
				Text = "",
				Name = "Hitbox",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Active = true,
				ZIndex = 9999,
			}),
			Creator:New("Frame", {
				Size = UDim2.new(0, Window.DragWidth, 0, 5),
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, Window.Padding),
				Name = "Indicator",
				BackgroundTransparency = 1,
				--ImageTransparency = 1,
				--[[ThemeTag = {
					ImageColor3 = "Indicator",
				},]]
			}, {
				Creator:New("Frame", {
					Name = "Blur",
					Size = UDim2.new(1, 0, 1, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					BackgroundTransparency = 1,
				}, {
					Creator:New("UICorner", {
						CornerRadius = UDim.new(1, 0),
					}),
					Creator:New("UIBlur", {
						Strength = "Medium",
					}),
				}),
				DragIndicatorBackground,
				DragIndicatorBackground2,
				Creator:New("TextButton", {
					Name = "Buttons",
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
				}, {
					Creator:New("UIListLayout", {
						FillDirection = "Horizontal",
						Padding = UDim.new(0, Window.Padding),
						VerticalAlignment = "Center",
						HorizontalAlignment = "Center",
					}),
					Creator:New("UIPadding", {
						PaddingLeft = UDim.new(0, Window.Padding),
						PaddingRight = UDim.new(0, Window.Padding),
					}),
				}),
			}),
			--Creator:New("UIPadding", {}),
		}),

		Creator:New("Frame", {
			Name = "Resize",
			Size = UDim2.new(0, 18, 0, 18),
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, math.round(7 * Creator.GlobalScale), 0, math.round(7 * Creator.GlobalScale)),
			BackgroundTransparency = 1,
			Active = true,
		}, {
			Creator:New("ImageLabel", {
				Name = "Indicator",
				Image = "rbxassetid://127698418912943",
				Size = UDim2.new(0, 27 * Creator.GlobalScale, 0, 27 * Creator.GlobalScale),
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, 0, 1, 0),
				ThemeTag = {
					ImageColor3 = "Indicator",
				},
			}),
		}),
	})

	-- topbar

	local function ResetTopbarLeftSize()
		--Topbar.Content.Left.Size = UDim2.new(1, -(Topbar.Content.Right.AbsoluteSize.X / Creator.GlobalScale), 1, 0)
		Topbar.Content.Left.UIPadding.PaddingRight =
			UDim.new(0, (Topbar.Content.Right.AbsoluteSize.X / Creator.UIScale))

		--[[if Topbar.Content.Left.AbsoluteSize.X < Topbar.Content.Left.AbsoluteCanvasSize.X then
			--print("aasdanfyub")
			Topbar.Content.Left.ScrollingEnabled = true
		else
			Topbar.Content.Left.ScrollingEnabled = false
		end]]
	end

	local function ResetHolderSize()
		--WindowHolder.Size = UDim2.new(0, Window.Size.X, 0, Window.Size.Y + math.round(10 * Creator.GlobalScale)) -- bottom bar
		Creator.TweenModule
			:Tween(
				WindowHolder,
				ResizeTweenTime,
				{ Size = UDim2.new(0, Window.Size.X, 0, Window.Size.Y) },
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			)
			:Play()
	end

	Creator:AddSignal(Topbar.Content.Right:GetPropertyChangedSignal("AbsoluteSize"), ResetTopbarLeftSize)
	Creator:AddSignal(Topbar.Content:GetPropertyChangedSignal("AbsoluteSize"), ResetTopbarLeftSize)
	ResetTopbarLeftSize()

	Creator:AddSignal(WindowFrame:GetPropertyChangedSignal("AbsoluteSize"), ResetHolderSize)
	ResetHolderSize()

	--  window drag

	local IsWindowDragHolding = false --
	local IsDragHandleHovering = false
	local IsWindowMoved = false
	local IsBottomBarOpened = false

	--

	local WindowDragWrapper = Creator.DragModule:New(
		WindowHolder,
		{ BottomFrame.Drag.Hitbox, Topbar },
		function(Frame: Instance)
			IsWindowMoved = false

			--print("a", Frame)

			if Frame == BottomFrame.Drag.Hitbox then
				IsWindowDragHolding = true

				--[[local IndicatorHoldColor =
			Creator.ThemeModule:SetThemeTag(BottomFrame.Drag.Indicator, "ImageColor3", "IndicatorHold")
			
			Creator.TweenModule
			:Tween(
				BottomFrame.Drag.Indicator,
				0.07,
				{ ImageColor3 = IndicatorHoldColor.Color, ImageTransparency = IndicatorHoldColor.Transparency }
				)
				:Play()
				]]
			end
		end,
		function(Frame: Instance)
			if Frame == BottomFrame.Drag.Hitbox then
				IsWindowDragHolding = false

				if IsDragHandleHovering then
					return
				end

				local DragIndicatorColor =
					Creator.ThemeModule:SetThemeTag(DragIndicatorBackground, "ImageColor3", "Indicator")

				Creator.TweenModule
					:Tween(DragIndicatorBackground, 0.22, {
						ImageColor3 = DragIndicatorColor.Color,
						ImageTransparency = DragIndicatorColor.Transparency,
					})
					:Play()
			end
		end,
		function(Frame: Instance)
			IsWindowMoved = true
		end,
		true
	)

	local BottomBar = BottomButtonModule:Init({ Holder = BottomFrame.Drag.Indicator.Buttons, Window = Window })

	do
		Creator:AddSignal(BottomFrame.Drag.Hitbox.InputBegan, function(Input: InputObject)
			if Creator:IsInputMove(Input) then
				IsDragHandleHovering = true

				if not IsWindowDragHolding and not IsBottomBarOpened then
					local DragIndicatorColor =
						Creator.ThemeModule:SetThemeTag(DragIndicatorBackground, "ImageColor3", "IndicatorHold")

					Creator.TweenModule
						:Tween(DragIndicatorBackground, 0.13, {
							ImageColor3 = DragIndicatorColor.Color,
							ImageTransparency = DragIndicatorColor.Transparency,
						})
						:Play()
				end
			end
		end)

		Creator:AddSignal(BottomFrame.Drag.Hitbox.InputEnded, function(Input: InputObject)
			if Creator:IsInputMove(Input) then
				--print(IsWindowDragHolding)
				IsDragHandleHovering = false

				if not IsWindowDragHolding then
					local DragIndicatorColor =
						Creator.ThemeModule:SetThemeTag(DragIndicatorBackground, "ImageColor3", "Indicator")

					Creator.TweenModule
						:Tween(DragIndicatorBackground, 0.22, {
							ImageColor3 = DragIndicatorColor.Color,
							ImageTransparency = DragIndicatorColor.Transparency,
						})
						:Play()
				end
			end
		end)

		-- bottom bar
		Creator:AddSignal(BottomFrame.Drag.Hitbox.MouseButton1Click, function()
			if not IsWindowMoved and not IsBottomBarOpened then
				IsBottomBarOpened = true
				WindowDragWrapper:Disable()

				BottomBar.Enabled = true
				BottomBar:Show()

				--BottomFrame.Drag.Indicator.Buttons.ZIndex = 999999999
				BottomFrame.Drag.Hitbox.Visible = false

				Creator.TweenModule
					:Tween(BottomFrame.Drag.Indicator, 0.56, {
						Size = UDim2.new(
							0,
							(BottomFrame.Drag.Indicator.Buttons.UIListLayout.AbsoluteContentSize.X / Creator.UIScale)
								+ (Window.Padding * 2),
							0,
							BottomBar.Size + (Window.Padding * 2)
						),
					}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
					:Play()

				local BottomBarColor =
					Creator.ThemeModule:SetThemeTag(DragIndicatorBackground2, "ImageColor3", "BottomBar")

				Creator.TweenModule
					:Tween(DragIndicatorBackground2, 0.28, {
						ImageColor3 = BottomBarColor.Color,
						ImageTransparency = BottomBarColor.Transparency,
					})
					:Play()

				local DragIndicatorColor =
					Creator.ThemeModule:SetThemeTag(DragIndicatorBackground, "ImageColor3", "Indicator")

				Creator.TweenModule
					:Tween(DragIndicatorBackground, 0.22, {
						ImageColor3 = DragIndicatorColor.Color,
						ImageTransparency = DragIndicatorColor.Transparency,
					})
					:Play()
			end
		end)

		Creator:AddSignal(Creator.Services.UserInputService.InputEnded, function(Input: InputObject)
			if
				IsBottomBarOpened
				and Creator:IsInputClick(Input)
				and not (
					Creator:IsPointInFrame(Creator:GetCursor(Input), BottomFrame.Drag.Indicator.Buttons)
					or Creator:IsPointInFrame(Creator:GetCursor(Input), BottomFrame.Drag)
				)
			then
				IsBottomBarOpened = false
				WindowDragWrapper:Enable()

				BottomBar.Enabled = false
				BottomBar:Hide()

				--BottomFrame.Drag.Indicator.Buttons.ZIndex = 0
				BottomFrame.Drag.Hitbox.Visible = true

				Creator.TweenModule
					:Tween(BottomFrame.Drag.Indicator, 0.5, {
						Size = UDim2.new(0, Window.DragWidth, 0, 5),
					}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
					:Play()

				local BottomBarColor =
					Creator.ThemeModule:SetThemeTag(DragIndicatorBackground2, "ImageColor3", "BackgroundTransparent")

				Creator.TweenModule
					:Tween(DragIndicatorBackground2, 0.13, {
						ImageColor3 = BottomBarColor.Color,
						ImageTransparency = BottomBarColor.Transparency,
					})
					:Play()
			end
		end)
	end

	-- * sidebar resize
	do
		if SidebarResize then
			local IsSidebarResizeHolding = false
			local IsSidebarResizeHovering = false
			local SidebarResizeInput
			--local CurrentFingerInput = nil
			--local OldInputPos = nil

			local ResizeStartX: number
			local ResizeStartWidth: number

			Creator:AddSignal(SidebarResize.MouseEnter, function()
				IsSidebarResizeHovering = true

				if not IsSidebarResizeHolding then
					local ResizeIndicatorColor =
						Creator.ThemeModule:SetThemeTag(SidebarResizeIndicator, "ImageColor3", "IndicatorHover")

					Creator.TweenModule
						:Tween(SidebarResizeIndicator, 0.13, {
							ImageColor3 = ResizeIndicatorColor.Color,
							ImageTransparency = ResizeIndicatorColor.Transparency,
							--Size = UDim2.new(0, 4, 0, 64 * Creator.GlobalScale),
						})
						:Play()
				end
			end)

			Creator:AddSignal(SidebarResize.InputEnded, function(Input: InputObject)
				if not Creator:IsInputMove(Input) then
					return
				end

				IsSidebarResizeHovering = false

				if not IsSidebarResizeHolding then
					local ResizeIndicatorColor =
						Creator.ThemeModule:SetThemeTag(SidebarResizeIndicator, "ImageColor3", "IndicatorHidden")

					Creator.TweenModule
						:Tween(SidebarResizeIndicator, 0.22, {
							ImageColor3 = ResizeIndicatorColor.Color,
							ImageTransparency = ResizeIndicatorColor.Transparency,
							--Size = UDim2.new(0, 4, 0, 48 * Creator.GlobalScale),
						})
						:Play()
				end
			end)

			Creator:AddSignal(SidebarResize.InputBegan, function(Input: InputObject)
				if Creator:IsInputClick(Input) and not Creator:IsInputExist(Input) and not SidebarResizeInput then
					IsSidebarResizeHolding = true
					--Creator.CurrentInput = SidebarResizeInput
					--CurrentFingerInput = Input
					SidebarResizeInput = Creator:AddInput(Input)

					ResizeStartX = Creator.Services.UserInputService.MouseEnabled
							and Creator.Services.UserInputService:GetMouseLocation().X
						or Input.Position.X
					ResizeStartWidth = Window.SidebarWidth

					local ResizeIndicatorColor =
						Creator.ThemeModule:SetThemeTag(SidebarResizeIndicator, "ImageColor3", "Indicator")

					Creator.TweenModule
						:Tween(SidebarResizeIndicator, 0.16, {
							ImageColor3 = ResizeIndicatorColor.Color,
							ImageTransparency = ResizeIndicatorColor.Transparency,
							Size = UDim2.new(0, 4, 0, 64 * Creator.GlobalScale),
						}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
						:Play()

					--print("Holding")
				end
			end)

			Creator:AddSignal(Creator.Services.UserInputService.InputEnded, function(Input: InputObject)
				if
					Creator:IsInputClick(Input)
					and Creator:IsInputExist(Input)
					and Creator:CompareInputs(SidebarResizeInput, Input)
				then
					--[[if CurrentFingerInput ~= Input then
					return
				end]]
					if not IsSidebarResizeHolding then
						return
					end

					--print(Input.UserInputType)

					IsSidebarResizeHolding = false
					--Creator.CurrentInput = nil
					--CurrentFingerInput = nil
					SidebarResizeInput = Creator:RemoveInput(Input)

					local ResizeIndicatorColor =
						Creator.ThemeModule:SetThemeTag(SidebarResizeIndicator, "ImageColor3", "IndicatorHidden")

					if IsSidebarResizeHovering then
						ResizeIndicatorColor =
							Creator.ThemeModule:SetThemeTag(SidebarResizeIndicator, "ImageColor3", "IndicatorHover")
					end

					Creator.TweenModule
						:Tween(SidebarResizeIndicator, 0.22, {
							ImageColor3 = ResizeIndicatorColor.Color,
							ImageTransparency = ResizeIndicatorColor.Transparency,
							Size = UDim2.new(0, 4, 0, 56 * Creator.GlobalScale),
						}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
						:Play()

					--print("Released")
				end
			end)

			Creator:AddSignal(Creator.Services.UserInputService.InputChanged, function(Input: InputObject)
				if
					Creator:IsInputMove(Input)
					and Creator:IsInputExist(Input)
					and Creator:CompareInputs(SidebarResizeInput, Input)
				then
					if not IsSidebarResizeHolding then
						return
					end

					local CurrentX = Creator.Services.UserInputService.MouseEnabled
							and Creator.Services.UserInputService:GetMouseLocation().X
						or Input.Position.X

					local NewWidth =
						math.clamp(math.round(ResizeStartWidth + (CurrentX - ResizeStartX) / Creator.UIScale), 140, 300)

					if NewWidth == Window.SidebarWidth then
						return
					end

					Window.SidebarWidth = NewWidth

					--WindowFrame.Content.Sidebar.Size = UDim2.new(0, NewWidth, 1, 0)
					--WindowFrame.Content.ContentHolder.Size = UDim2.new(1, -NewWidth + Window.Padding, 1, 0)

					Creator.TweenModule
						:Tween(
							WindowFrame.Content.Sidebar,
							0.18,
							{ Size = UDim2.new(0, NewWidth, 1, 0) },
							Enum.EasingStyle.Quint,
							Enum.EasingDirection.Out
						)
						:Play()

					Creator.TweenModule
						:Tween(
							WindowFrame.Content.PanelHolder,
							0.18,
							{ Size = UDim2.new(1, -NewWidth + Window.Padding, 1, 0) },
							Enum.EasingStyle.Quint,
							Enum.EasingDirection.Out
						)
						:Play()
				end
			end)
		end
	end

	-- * window resize
	do
		local IsResizeHandleHolding = false
		local IsResizeHandleHovering = false
		local ResizeCursorStart
		local ResizeSizeStart
		--local ResizePositionStart

		local WindowResizeInput

		local LastCursorX = 0
		local LastTime = os.clock()
		local Velocity = 0

		Creator:AddSignal(BottomFrame.Resize.MouseEnter, function()
			IsResizeHandleHovering = true

			if not IsResizeHandleHolding then
				local ResizeIndicatorColor =
					Creator.ThemeModule:SetThemeTag(BottomFrame.Resize.Indicator, "ImageColor3", "IndicatorHold")

				Creator.TweenModule
					:Tween(BottomFrame.Resize.Indicator, 0.13, {
						ImageColor3 = ResizeIndicatorColor.Color,
						ImageTransparency = ResizeIndicatorColor.Transparency,
					})
					:Play()
			end
		end)

		Creator:AddSignal(BottomFrame.Resize.InputEnded, function(Input: InputObject)
			if not Creator:IsInputMove(Input) then
				return
			end

			IsResizeHandleHovering = false

			if not IsResizeHandleHolding then
				local ResizeIndicatorColor =
					Creator.ThemeModule:SetThemeTag(BottomFrame.Resize.Indicator, "ImageColor3", "Indicator")

				Creator.TweenModule
					:Tween(BottomFrame.Resize.Indicator, 0.22, {
						ImageColor3 = ResizeIndicatorColor.Color,
						ImageTransparency = ResizeIndicatorColor.Transparency,
					})
					:Play()
			end
		end)

		--
		Creator:AddSignal(BottomFrame.Resize.InputBegan, function(Input: InputObject)
			if Creator:IsInputClick(Input) and not Creator:IsInputExist(Input) and not WindowResizeInput then
				--WindowDragWrapper:Disable()

				IsResizeHandleHolding = true
				WindowResizeInput = Creator:AddInput(Input)

				ResizeCursorStart = Creator:GetCursor(Input)
				ResizeSizeStart = Window.Size
				--ResizePositionStart = WindowHolder.Position

				LastCursorX = Creator:GetCursor(Input).X
				LastTime = os.clock()
				Velocity = 0
			end
		end)

		Creator:AddSignal(Creator.Services.UserInputService.InputEnded, function(Input: InputObject)
			if
				Creator:IsInputClick(Input)
				and Creator:IsInputExist(Input)
				and Creator:CompareInputs(WindowResizeInput, Input)
			then
				if not IsResizeHandleHolding then
					return
				end

				--WindowDragWrapper:Enable()

				IsResizeHandleHolding = false
				WindowResizeInput = Creator:RemoveInput(Input)

				local ResizeIndicatorColor =
					Creator.ThemeModule:SetThemeTag(BottomFrame.Resize.Indicator, "ImageColor3", "Indicator")

				if IsResizeHandleHovering then
					ResizeIndicatorColor =
						Creator.ThemeModule:SetThemeTag(BottomFrame.Resize.Indicator, "ImageColor3", "IndicatorHold")
				end

				Creator.TweenModule
					:Tween(BottomFrame.Resize.Indicator, 0.22, {
						ImageColor3 = ResizeIndicatorColor.Color,
						ImageTransparency = ResizeIndicatorColor.Transparency,
					}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					:Play()
			end
		end)

		Creator:AddSignal(Creator.Services.UserInputService.InputChanged, function(Input: InputObject)
			if
				Creator:IsInputMove(Input)
				and Creator:IsInputExist(Input)
				and Creator:CompareInputs(WindowResizeInput, Input)
			then
				if not WindowResizeInput then
					return
				end
				--[[if IsWindowDragHolding then
					return
				end]]

				local NewSizeX, NewSizeY =
					math.clamp(
						math.round(
							ResizeSizeStart.X + (Creator:GetCursor(Input).X - ResizeCursorStart.X) / Creator.UIScale
						),
						Window.MinSize.X,
						Window.MaxSize.X
					),
					math.clamp(
						math.round(
							ResizeSizeStart.Y + (Creator:GetCursor(Input).Y - ResizeCursorStart.Y) / Creator.UIScale
						),
						Window.MinSize.Y,
						Window.MaxSize.Y
					)

				local CursorX = Creator:GetCursor(Input).X
				local Now = os.clock()
				local Dt = math.max(Now - LastTime, 1 / 240)

				local InstantVelocity = math.abs(CursorX - LastCursorX) / Dt

				Velocity = Velocity + (InstantVelocity - Velocity) * 0.35

				LastCursorX = CursorX
				LastTime = Now

				local Alpha = math.clamp(Velocity / 2000, 0, 1)
				local TweenTime = (0.3 - (0.3 - 0.05) * Alpha)

				ResizeTweenTime = TweenTime

				--WindowHolder.Position = ResizePositionStart
				--	+ UDim2.fromOffset((NewSizeX - ResizeSizeStart.X) / 2, (NewSizeY - ResizeSizeStart.Y) / 2)

				Creator.TweenModule
					:Tween(
						WindowFrame,
						TweenTime,
						{ Size = UDim2.fromOffset(NewSizeX, NewSizeY) },
						Enum.EasingStyle.Quint,
						Enum.EasingDirection.Out
					)
					:Play()

				--WindowFrame.Size = UDim2.fromOffset(NewSizeX, NewSizeY)

				Window.Size = Vector2.new(NewSizeX, NewSizeY)
			end
		end)
	end

	function Window:Open()
		if self.ShowingSomething then
			return
		end

		self.Opened = true
		IsOpening = true
		WindowHolder.Visible = true

		--WindowActivity:Hide()

		Creator.TweenModule:Tween(WindowCanvasGroupHolder, 0.18, { GroupTransparency = 0 }):Play()

		Creator.TweenModule:Tween(WindowHolder.Blur.UIBlur, 0.3, { Transparency = 0 }):Play()

		local DragIndicatorColor = Creator.ThemeModule:SetThemeTag(DragIndicatorBackground, "ImageColor3", "Indicator")

		Creator.TweenModule
			:Tween(DragIndicatorBackground, 0.32, {
				ImageColor3 = DragIndicatorColor.Color,
				ImageTransparency = DragIndicatorColor.Transparency,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			:Play()
		Creator.TweenModule
			:Tween(BottomFrame.Drag.Indicator, 0.32, {
				Size = UDim2.new(0, Window.DragWidth, 0, 5),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			:Play()

		local ResizeIndicatorColor =
			Creator.ThemeModule:SetThemeTag(BottomFrame.Resize.Indicator, "ImageColor3", "Indicator")

		Creator.TweenModule
			:Tween(BottomFrame.Resize.Indicator, 0.32, {
				ImageColor3 = ResizeIndicatorColor.Color,
				ImageTransparency = ResizeIndicatorColor.Transparency,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			:Play()

		local ShadowColor = Creator.ThemeModule:SetThemeTag(ShadowFrame.Shadow, "Color", "Shadow")
		Creator.TweenModule
			:Tween(ShadowFrame.Shadow, 0.18, { Color = ShadowColor.Color, Transparency = ShadowColor.Transparency })
			:Play()

		task.delay(0.18, function()
			if Window.Opened then
				WindowContentHolder.Parent = WindowStaticHolder

				task.wait(0.1)

				IsOpening = false
			end
		end)
	end

	function Window:Close(IsDestroy)
		if self.ShowingSomething then
			return
		end

		self.Opened = false
		IsBottomBarOpened = false

		BottomBar.Enabled = false
		BottomBar:Hide()

		BottomFrame.Drag.Indicator.Buttons.Active = false

		BottomFrame.Drag.Hitbox.Visible = true

		--WindowActivity:Show()

		Creator.TweenModule:Tween(WindowCanvasGroupHolder, 0.18, { GroupTransparency = 1 }):Play()
		WindowContentHolder.Parent = WindowCanvasGroupHolder

		Creator.TweenModule:Tween(WindowHolder.Blur.UIBlur, 0.3, { Transparency = 1 }):Play()

		local DragIndicatorColor =
			Creator.ThemeModule:SetThemeTag(DragIndicatorBackground, "ImageColor3", "IndicatorHidden")

		Creator.TweenModule
			:Tween(DragIndicatorBackground, 0.37, {
				--Size = UDim2.new(0, Window.DragWidth - 32, 0, BottomFrame.Drag.Indicator.Size.Y.Offset),
				ImageColor3 = DragIndicatorColor.Color,
				ImageTransparency = DragIndicatorColor.Transparency,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			:Play()
		Creator.TweenModule
			:Tween(BottomFrame.Drag.Indicator, 0.32, {
				Size = UDim2.new(0, Window.DragWidth - 32, 0, 5),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			:Play()

		local BottomBarColor =
			Creator.ThemeModule:SetThemeTag(DragIndicatorBackground2, "ImageColor3", "BackgroundTransparent")

		Creator.TweenModule
			:Tween(DragIndicatorBackground2, 0.13, {
				ImageColor3 = BottomBarColor.Color,
				ImageTransparency = BottomBarColor.Transparency,
			})
			:Play()

		local ResizeIndicatorColor =
			Creator.ThemeModule:SetThemeTag(BottomFrame.Resize.Indicator, "ImageColor3", "IndicatorHidden")

		Creator.TweenModule
			:Tween(BottomFrame.Resize.Indicator, 0.37, {
				ImageColor3 = ResizeIndicatorColor.Color,
				ImageTransparency = ResizeIndicatorColor.Transparency,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			:Play()

		local ShadowColor = Creator.ThemeModule:SetThemeTag(ShadowFrame.Shadow, "Color", "ShadowHidden")
		Creator.TweenModule
			:Tween(ShadowFrame.Shadow, 0.18, { Color = ShadowColor.Color, Transparency = ShadowColor.Transparency })
			:Play()

		task.delay(0.18, function()
			if not Window.Opened then
				WindowHolder.Visible = false

				if IsDestroy then
					WindowHolder:Destroy()

					_WindowActivity:Hide(true)

					--Window = nil
				end
			end
		end)
	end

	function Window:Destroy()
		self:Close(true)
	end

	function Window:ShowSomething()
		if self.Opened then
			self.ShowingSomething = true

			DarkeningFrame.Active = true
			DarkeningFrame.Visible = true

			Creator.TweenModule
				:Tween(
					WindowCanvasGroupHolder,
					0.18,
					{ GroupTransparency = 0.75 },
					Enum.EasingStyle.Exponential,
					Enum.EasingDirection.Out
				)
				:Play()
			WindowContentHolder.Parent = WindowCanvasGroupHolder
		end
	end

	function Window:HideSomething()
		if self.Opened then
			self.ShowingSomething = false

			DarkeningFrame.Active = false

			Creator.TweenModule
				:Tween(
					WindowCanvasGroupHolder,
					0.18,
					{ GroupTransparency = 0 },
					Enum.EasingStyle.Exponential,
					Enum.EasingDirection.Out
				)
				:Play()

			task.delay(0.18, function()
				if not self.ShowingSomething then
					WindowContentHolder.Parent = WindowStaticHolder

					DarkeningFrame.Visible = false
				end
			end)
		end
	end

	local TabUIModule = TabModule:Init()

	--
	function Window:Tab(Properties)
		Properties.Window = self
		Properties.Library = Library
		Properties.Parent = WindowFrame.Content.Sidebar.TabsHolder.Scroll
		Properties.ContentParent = WindowFrame.Content.PanelHolder.Panel
		Properties.IgnoreFrames = { Topbar, UserFrame }

		return TabUIModule:New(Properties)
	end

	-- tag
	function Window:Tag(TagProperties)
		TagProperties.Parent = Topbar.Content.Left
		TagProperties.Window = self

		return TagModule:New(TagProperties)
	end

	--
	function Window:Dialog(Properties)
		local Dialog: Types.DialogType = {
			Index = Creator:GenerateGUID(),

			Title = Properties.Title or "Dialog",
			Icon = Properties.Icon,
			Content = Properties.Content,
			Actions = Properties.Actions or {},
			ActionsDirection = Properties.ActionsDirection or "Horizontal",

			IconColor = Properties.IconColor or "StretchButtonIcon",

			Width = Properties.Width or math.round(150 * Creator.GlobalScale),
			Padding = math.round(9 * Creator.GlobalScale),

			Opened = false,

			Close = nil,
			Open = nil,
		}

		local Frame = ModalModule:New({
			Size = Vector2.new(Dialog.Width, 0),
			Parent = DarkeningFrame,
			Window = Window,
			DefaultScale = 1.28,
		})
		Frame.HolderFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		Frame.HolderFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
		Frame.HolderFrame.AutomaticSize = "Y"
		Frame.ModalFrame.AutomaticSize = "Y"

		Creator:New("UIListLayout", {
			Parent = Frame.ModalFrame,
			FillDirection = "Vertical",
			Padding = UDim.new(0, -Dialog.Padding / 1.5),
		})

		local Icon = Dialog.Icon
				and Creator.IconsModule:GetImage({
					Icon = Dialog.Icon,
					IconSize = math.round(12 * Creator.GlobalScale),
					IconTheme = Dialog.IconColor,
				})
			or nil

		local Title = Creator:New("TextLabel", {
			Size = UDim2.new(1, Icon and (-math.round(12 * Creator.GlobalScale) - (Dialog.Padding / 2)) or 0, 0, 0),
			Text = Dialog.Title,
			AutomaticSize = "Y",
			TextSize = 16,
			FontFace = Creator:SetFont("SemiBold"),
			ThemeTag = {
				TextColor3 = "DialogTitle",
			},
			BackgroundTransparency = 1,
			TextXAlignment = "Left",
			Name = "Title",
			TextWrapped = true,
		})

		local Content = Dialog.Content
				and Creator:New("TextLabel", {
					Size = UDim2.new(1, 0, 0, 0),
					Text = Dialog.Content,
					AutomaticSize = "Y",
					TextSize = 14,
					FontFace = Creator:SetFont("Regular"),
					ThemeTag = {
						TextColor3 = "DialogContent",
					},
					BackgroundTransparency = 1,
					TextXAlignment = "Left",
					Name = "Content",
					TextWrapped = true,
				})
			or nil

		local _Body = Creator:New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
			AutomaticSize = "Y",
			Parent = Frame.ModalFrame,
			Name = "Body",
		}, {
			Creator:New("UIPadding", {
				PaddingTop = UDim.new(0, Dialog.Padding),
				PaddingLeft = UDim.new(0, Dialog.Padding),
				PaddingRight = UDim.new(0, Dialog.Padding),
				PaddingBottom = UDim.new(0, Dialog.Padding),
			}),
			Creator:New("UIListLayout", {
				FillDirection = "Vertical",
				Padding = UDim.new(0, 7),
			}),
			Creator:New("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = "Y",
				BackgroundTransparency = 1,
			}, {
				Icon,
				Title,
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					Padding = UDim.new(0, Dialog.Padding / 2),
					VerticalAlignment = "Center",
				}),
			}),
			Content,
		})

		local ButtonsStack = Creator:New("Frame", {
			Size = UDim2.new(1, 0, 0, TopbarHeight),
			AutomaticSize = "Y",
			BackgroundTransparency = 1,
			Parent = Frame.ModalFrame,
			Name = "Buttons",
		}, {
			Creator:New("UIListLayout", {
				FillDirection = Dialog.ActionsDirection,
				HorizontalFlex = "Fill",
				Padding = UDim.new(0, Dialog.Padding / 2),
			}),
			Creator:New("UIPadding", {
				PaddingTop = UDim.new(0, math.round(6 * Creator.GlobalScale)),
				PaddingLeft = UDim.new(0, math.round(6 * Creator.GlobalScale)),
				PaddingRight = UDim.new(0, math.round(6 * Creator.GlobalScale)),
				PaddingBottom = UDim.new(0, math.round(6 * Creator.GlobalScale)),
			}),
		})

		local function UpdateButtons()
			for _, Child in next, ButtonsStack:GetChildren() do
				if not table.find({ "UIListLayout", "UIPadding" }, Child.ClassName) then
					Child:Destroy()
				end
			end

			for _, Action in next, Dialog.Actions do
				Action.Parent = ButtonsStack
				Action.Window = Window
				Action.AccentColor = Action.AccentColor or "Button"
				Action.FullWidth = true
				Action.Radius = Window.Radius - math.round(3 * Creator.GlobalScale)

				local OnClickCopy = Action.OnClick

				if OnClickCopy then
					Action.OnClick = function()
						OnClickCopy(Dialog)
					end
				end

				local ActionFrame = ButtonModule:New(Action)
				ActionFrame.ButtonFrame.Size =
					UDim2.new(1, 0, 0, TopbarHeight - (math.round(6 * Creator.GlobalScale) * 2))
				ActionFrame.HolderFrame.Size =
					UDim2.new(1, 0, 0, TopbarHeight - (math.round(6 * Creator.GlobalScale) * 2))
				ActionFrame.ButtonFrame.Highlight.TextLabel.TextSize = math.round(10 * Creator.GlobalScale)
			end
		end

		UpdateButtons()

		-- open
		function Dialog:Open()
			task.spawn(function()
				repeat
					task.wait()
				until not IsOpening

				--task.wait()

				Dialog.Opened = true
				Window.ActiveDialogs[Dialog.Index] = Dialog

				Window:ShowSomething()
				Frame:Open()
			end)

			return self
		end

		function Dialog:Close()
			Dialog.Opened = false
			Window.ActiveDialogs[self.Index] = nil

			if next(Window.ActiveDialogs) == nil then
				Window:HideSomething()
			end
			Frame:Close()

			return self
		end

		return Dialog
	end

	--
	function Window:AdvancedDialog(Properties)
		Properties.Window = Window
		Properties.Config = Window.Config
		Properties.Library = Library

		return AdvancedDialogModule:New(Properties)
	end

	--
	function Window:BottomButton(Properties)
		Properties.Self = BottomBar
		return BottomBar:New(Properties)
	end

	--

	function Window:SetTitle(NewTitle: string)
		self.Title = NewTitle

		if Title then
			Title.Text = NewTitle
		end
	end

	local WindowMeta = setmetatable({}, {
		__index = function(_, Key: string)
			return Window[Key]
		end,
		__newindex = function(_, Key: string, Value: any)
			if Key == "Title" and typeof(Value) == "string" then
				Window:SetTitle(Value)
			else
				Window[Key] = Value
			end

			--print(Key, Value)

			for _, Func in next, Window.OnValueChangeFuncs or {} do
				task.spawn(function()
					local _, _ = pcall(function(...)
						return Func(Key, Value)
					end)
				end)
			end
		end,
		__iter = function()
			return next, Window
		end,
	})

	--setup

	local Settings = SettingsModule:Init({
		--Window = Window,
		--Library = Library,
	}, WindowMeta, Library)

	WindowMeta:BottomButton({
		Title = "Destroy",
		Icon = "lucide:x",
		OnClick = function()
			WindowDragWrapper:Enable()
			WindowMeta:HideSomething()
			WindowMeta:Destroy()
		end,
	})
	WindowMeta:BottomButton({
		Title = "Minimize",
		Icon = "lucide:minus",
		OnClick = function()
			WindowDragWrapper:Enable()
			WindowMeta:HideSomething()
			WindowMeta:Close()
		end,
	})
	WindowMeta:BottomButton({
		Title = "Settings",
		Icon = "lucide:cog",
		OnClick = function()
			--if not SettingsOpened then
			Settings:Open()
			--else
			--Settings:Close()
			--end

			--SettingsOpened = not SettingsOpened
		end,
	})

	-- FUCK I FORGOT TO FINISH IT
	--[[
	WindowMeta:BottomButton({
		Title = "Search",
		Icon = "lucide:search",
		OnClick = function()
			if IsSearchBarOpened then
				return
			end

			IsSearchBarOpened = true

			SearchModule:New({
				Window = Window,
				OnClose = function()
					IsSearchBarOpened = false
				end,
			})
		end,
	})
	]]

	--return Window

	return WindowMeta
end

return WindowModule
