local Creator = require(script.Parent.Parent.Parent.modules.creator)
local Types = require(script.Parent.Parent.Parent.types)

type NotificationModuleType = {
	Init: (self: NotificationModuleType, ScreenGui: ScreenGui) -> NotificationModuleType,
	New: (
		self: NotificationModuleType,
		Properties: Types.NotificationComponentPropertiesType
	) -> Types.NotificationComponentType,
	Width: number,
	Padding: number,
	Container: Frame,
	LastID: number,
}

local NotificationModule: NotificationModuleType = {
	Init = nil,
	New = nil,

	Width = math.round(200 * Creator.GlobalScale) + (math.round(6 * Creator.GlobalScale) * 2),
	Padding = math.round(6 * Creator.GlobalScale),
	Container = nil,

	LastID = 0,
}

local ButtonModule = require(script.Parent.Button)
local StretchButtonModule = require(script.Parent.StretchButton)

function NotificationModule:Init(ScreenGui)
	--local TopLeft, _BottomRight = Creator.Services.GuiService:GetGuiInset()
	local CalibrateFrame = ScreenGui:WaitForChild("Calibrate")

	local TopLeft = CalibrateFrame.AbsolutePosition
	local Right = ScreenGui.AbsoluteSize.X - CalibrateFrame.AbsolutePosition.X

	local Frame = Creator:New("Frame", {
		Size = UDim2.new(0, self.Width, 1, TopLeft.Y),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, -TopLeft.Y),
		BackgroundTransparency = 1,
		Parent = ScreenGui.Overlay,
		ZIndex = 999999999,
	}, {
		--[[Creator:New("UIScale", {
			Scale = 1.28,
            }),]]
		Creator:New("UIListLayout", {
			FillDirection = "Vertical",
			VerticalAlignment = "Top",
			HorizontalAlignment = "Right",
			Padding = UDim.new(0, self.Padding),
		}),
		Creator:New("UIPadding", {
			PaddingTop = UDim.new(0, self.Padding),
			PaddingLeft = UDim.new(0, self.Padding),
			PaddingRight = UDim.new(0, self.Padding),
			PaddingBottom = UDim.new(0, self.Padding),
		}),
	})

	self.Container = Frame

	--print(TopLeft)

	Creator.Services.RunService.RenderStepped:Connect(function()
		if
			TopLeft == CalibrateFrame.AbsolutePosition
			and Right == ScreenGui.AbsoluteSize.X - CalibrateFrame.AbsolutePosition.X
		then
			return
		end

		TopLeft = CalibrateFrame.AbsolutePosition
		Right = ScreenGui.AbsoluteSize.X - CalibrateFrame.AbsolutePosition.X

		Frame.Size = UDim2.new(0, self.Width, 1, TopLeft.Y)
		Frame.Position = UDim2.new(1, -Right, 0, -TopLeft.Y)
	end)
end

function NotificationModule:New(Properties)
	local Notification: Types.NotificationComponentType = {
		ID = self.LastID - 1,
		Icon = Properties.Icon,
		Title = Properties.Title or "Notification",
		Content = Properties.Content,
		Actions = Properties.Actions or {},
		Duration = Properties.Duration,

		Radius = Properties.Radius or math.round(16 * Creator.GlobalScale),
		IsFlat = Properties.IsFlat or false,

		CanClose = Properties.CanClose ~= false,

		BackgroundColor = Properties.BackgroundColor or "Notification",
		DurationColor = Properties.DurationColor or "NotificationDuration",
		IconColor = Properties.IconColor or "NotificationIcon",
		TitleColor = Properties.TitleColor or "NotificationTitle",
		ContentColor = Properties.ContentColor or "NotificationContent",

		Show = nil,
		Hide = nil,
	}

	self.LastID = Notification.ID

	local Closed = true

	local TopbarHeight = math.round(16 * Creator.GlobalScale) * 2
	local IconHolderSize = math.round(40 * Creator.GlobalScale)
	local IconSize = math.round(20 * Creator.GlobalScale)

	local function CreateTitle(Title, TextSize, FontFace, Color)
		return Creator:New("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			BackgroundTransparency = 1,
			TextSize = TextSize,
			FontFace = FontFace,
			Text = Title,
			TextXAlignment = "Left",
			TextWrapped = true,
			ThemeTag = {
				TextColor3 = Color,
			},
		})
	end

	local Icon = Notification.Icon
			and Creator.IconsModule:GetImage({
				Icon = Notification.Icon,
				IconSize = IconSize,
				IconTheme = Notification.IconColor,
			})
		or nil

	if Icon then
		Icon.AnchorPoint = Vector2.new(0.5, 0.5)
		Icon.Position = UDim2.new(0.5, 0, 0.5, 0)
	end

	local Title = CreateTitle(
		Notification.Title,
		math.round(12.4 * Creator.GlobalScale),
		Creator:SetFont("SemiBold"),
		Notification.TitleColor
	)
	local Content = Notification.Content
			and CreateTitle(
				Notification.Content,
				math.round(10 * Creator.GlobalScale),
				Creator:SetFont("Regular"),
				Notification.ContentColor
			)
		or nil

	local Frame = Creator:New("Frame", {
		Size = UDim2.new(1, 0, 0, TopbarHeight),
		Position = UDim2.new(2, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
	}, {
		Creator:New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			Name = "Content",
			BackgroundTransparency = 1,
		}, {
			Creator:New("UICorner", {
				CornerRadius = UDim.new(0, Notification.Radius),
			}),
			Creator:New("UIShadow", {
				Name = "Shadow",
				BlurRadius = UDim.new(0, 48),
				ThemeTag = {
					Color = "Shadow",
				},
			}),

			Creator:New("Frame", {
				Size = UDim2.new(1, -2, 1, -2),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundTransparency = 1,
			}, {
				Creator:New("UICorner", {
					CornerRadius = UDim.new(0, Notification.Radius),
				}),
				Creator:New("UIBlur", {
					Strength = "Heavy",
				}),
			}),

			Notification.Duration and Creator:New("CanvasGroup", {
				Size = UDim2.new(1, 0, 1, 0),
				Name = "Duration",
				BackgroundTransparency = 1,
				ZIndex = 9999,
			}, {
				Creator:New("UICorner", {
					CornerRadius = UDim.new(0, Notification.Radius),
				}),
				Creator:DynamicShape(Notification.Radius, "Squircle", {
					Name = "Bar",
					Size = UDim2.new(0, 0, 0, 3),
					ThemeTag = {
						ImageColor3 = Notification.DurationColor,
					},
				}),
			}) or nil,
			Creator:DynamicShape(Notification.Radius, "Squircle", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = "Y",
				BackgroundTransparency = 1,
				Name = "VStack",
				ThemeTag = {
					ImageColor3 = Notification.BackgroundColor,
				},
			}, {
				Creator:New("Frame", {
					Name = "HStack",
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = "Y",
					BackgroundTransparency = 1,
				}, {
					Notification.Icon and Creator:New("Frame", {
						Name = "Icon",
						BackgroundTransparency = 1,
						Size = UDim2.new(0, IconHolderSize, 0, IconHolderSize),
					}, {
						Icon,
					}) or nil,
					Creator:New("Frame", {
						Name = "Title",
						BackgroundTransparency = 1,
						Size = UDim2.new(
							1,
							Notification.Icon and -IconHolderSize + ((IconHolderSize - IconSize) / 2) or 0,
							1,
							0
						),
						AutomaticSize = "Y",
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, 0, 0, 0),
					}, {
						Title,
						Content,
						Creator:New("UIListLayout", {
							FillDirection = "Vertical",
							VerticalAlignment = "Center",
							Padding = UDim.new(0, math.round(2 * Creator.GlobalScale)),
						}),
						Creator:New("UIPadding", {
							PaddingTop = UDim.new(0, math.round(9 * Creator.GlobalScale)),
							PaddingLeft = UDim.new(0, math.round(11 * Creator.GlobalScale)),
							PaddingRight = UDim.new(0, math.round(11 * Creator.GlobalScale)),
							PaddingBottom = UDim.new(0, math.round(9 * Creator.GlobalScale)),
						}),
					}),
				}),
				Creator:New("UIListLayout", {
					FillDirection = "Vertical",
					Padding = UDim.new(0, -math.round(6 * Creator.GlobalScale)),
				}),
				next(Notification.Actions) ~= nil and Creator:New("Frame", {
					Size = UDim2.new(1, 0, 0, TopbarHeight + 2),
					BackgroundTransparency = 1,
					Name = "Buttons",
				}, {
					Creator:New("UIListLayout", {
						FillDirection = "Horizontal",
						HorizontalFlex = "Fill",
						Padding = UDim.new(0, math.round(9 * Creator.GlobalScale) / 2),
					}),
					Creator:New("UIPadding", {
						PaddingTop = UDim.new(0, math.round(6 * Creator.GlobalScale)),
						PaddingLeft = UDim.new(0, math.round(6 * Creator.GlobalScale)),
						PaddingRight = UDim.new(0, math.round(6 * Creator.GlobalScale)),
						PaddingBottom = UDim.new(0, math.round(6 * Creator.GlobalScale)),
					}),
				}) or nil,
			}),
		}),
	})

	local Holder = Creator:New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		--AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Parent = self.Container,
		LayoutOrder = Notification.ID,
	}, {
		Frame,
	})

	if Notification.CanClose then
		local CloseButton = StretchButtonModule:New({
			Icon = "lucide:x",
			Size = 22,
			IconSize = 13,
			AccentColor = "StretchButton",
			IsBlur = true,
			Parent = Frame,
			Window = Notification,
			OnClick = function()
				Notification:Hide()
			end,
		})
		CloseButton.HolderFrame.Position = UDim2.new(0, 4, 0, 4)
		CloseButton.HolderFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	end

	Creator:AddSignal(Frame:GetPropertyChangedSignal("AbsoluteSize"), function()
		if Closed then
			return
		end

		Holder.Size = UDim2.new(1, 0, 0, Frame.AbsoluteSize.Y)
	end)

	local function ResetButtons()
		if next(Notification.Actions) == nil then
			return
		end

		for _, Child in next, Frame.Content.VStack.Buttons:GetChildren() do
			if not table.find({ "UIListLayout", "UIPadding" }, Child.ClassName) then
				Child:Destroy()
			end
		end

		for _, Action in next, Notification.Actions do
			Action.Parent = Frame.Content.VStack.Buttons
			Action.FullWidth = true
			Action.Window = Notification
			Action.AccentColor = Action.AccentColor or "Button"

			local OnClickClone = Action.OnClick
			Action.OnClick = function()
				return OnClickClone and OnClickClone(Notification) or nil
			end

			--local ButtonFrame =
			ButtonModule:New(Action)
		end
	end

	ResetButtons()

	function Notification:Show()
		--Closed = false

		if Closed then
			Creator.TweenModule
				:Tween(
					Frame,
					0.55,
					{ Position = UDim2.new(0, 0, 0, 0) },
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				)
				:Play()

			Creator.TweenModule
				:Tween(
					Holder,
					0.62,
					{ Size = UDim2.new(1, 0, 0, Frame.AbsoluteSize.Y) },
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				)
				:Play()

			if Notification.Duration then
				Creator.TweenModule
					:Tween(
						Frame.Content.Duration.Bar,
						Notification.Duration,
						{ Size = UDim2.new(1, 0, 0, Frame.Content.Duration.Bar.Size.Y.Offset) },
						Enum.EasingStyle.Linear
					)
					:Play()

				task.delay(Notification.Duration, function()
					--print(Notification.Duration)

					Notification:Hide()
				end)
			end

			task.spawn(function()
				task.wait(0.62)

				Closed = false
			end)
		end
	end

	function Notification:Hide()
		if not Closed then
			Closed = true

			Creator.TweenModule
				:Tween(
					Frame,
					0.6,
					{ Position = UDim2.new(2, 0, 0, 0) },
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				)
				:Play()

			Creator.TweenModule
				:Tween(
					Holder,
					0.5,
					{ Size = UDim2.new(1, 0, 0, -NotificationModule.Padding) },
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				)
				:Play()

			task.delay(0.6, function()
				if Closed then
					Holder:Destroy()
				end
			end)
		end
	end

	--[[task.spawn(function()
		task.wait(3.5)
		Notification:Show()
		--task.wait(3.5)
		--Notification:Hide()
	end)]]
	Notification:Show()

	return Notification
end

return NotificationModule
