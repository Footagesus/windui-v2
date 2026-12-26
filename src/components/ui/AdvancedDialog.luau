local Types = require(script.Parent.Parent.Parent.types)
local Creator = require(script.Parent.Parent.Parent.modules.creator)

local ModalModule = require(script.Parent.Modal)
local ButtonModule = require(script.Parent.Button)
local StretchButtonModule = require(script.Parent.StretchButton)

type AdvancedDialogModuleType = {
	New: (self: AdvancedDialogModuleType, Properties: Types.AdvancedDialogPropertiesType) -> Types.AdvancedDialogType,
}

local AdvancedDialogModule: AdvancedDialogModuleType = {
	New = nil,
}

function AdvancedDialogModule:New(Properties)
	local Dialog: Types.AdvancedDialogType = {
		Index = Creator:GenerateGUID(),

		Icon = Properties.Icon,
		IconColor = Properties.IconColor or "SecondaryForeground",

		Title = Properties.Title,

		Opened = false,
		Padding = math.round(8 * Creator.GlobalScale),

		Size = Properties.Size or Vector2.new(370, 300),

		CanClose = Properties.CanClose or false,

		BackgroundColor = Properties.BackgroundColor or "Background",

		Open = nil,
		Close = nil,

		Elements = {},

		ContentFrame = nil,

		OnOpen = nil,
		OnOpenFuncs = {},

		Actions = Properties.Actions or {},
		ActionsDirection = Properties.ActionsDirection or "Horizontal",
		ActionsSeparated = Properties.ActionsSeparated or false,

		-- #ELEMENT#1#ADVANCED_DIALOG
		Paragraph = nil,
		Switch = nil,
		Checkbox = nil,
		ButtonGroup = nil,
		Button = nil,
		Slider = nil,
		Input = nil,
		Colorpicker = nil,
		Tag = nil,
		Group = nil,
		Progress = nil,
		Code = nil,
		Dropdown = nil,
		HStack = nil,
		VStack = nil,
		Image = nil,
		Accordion = nil,
		Viewport = nil,
		Label = nil,
		Space = nil,
		Divider = nil,
		Keybind = nil,
	}

	Dialog.OnOpen = Creator.SignalModule:New(Dialog.OnOpenFuncs)

	local Modal = ModalModule:New({
		Parent = Properties.Window.DarkeningFrame,
		Window = Properties.Window,
		Radius = math.round(Properties.Window.Radius * 1.28),
		BackgroundColor = Dialog.BackgroundColor,
		Size = Dialog.Size,
	})
	Modal.HolderFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	Modal.HolderFrame.Position = UDim2.new(0.5, 0, 0.5, 0)

	local TopbarHeight = Modal.Radius * 2
	local PaddingByRadius = math.round(Modal.Radius * (1 - (1 / math.sqrt(2))))
	--local PaddingByRadius = 0

	local IsTopbarEnabled = Dialog.Title ~= nil or Dialog.CanClose ~= false
	local CloseButtonSize = math.round(24 * Creator.GlobalScale)

	local HolderFrame = Creator:New("Frame", { -- older: canvas group
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Parent = Modal.ModalFrame,
	}, {
		Creator:New("UICorner", {
			CornerRadius = UDim.new(0, Modal.Radius + 1),
		}),
		Creator:New("ScrollingFrame", {
			Size = UDim2.new(
				1,
				0,
				1,
				-((IsTopbarEnabled and PaddingByRadius or 0) + (next(Dialog.Actions) ~= nil and PaddingByRadius or 0))
			),
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, IsTopbarEnabled and PaddingByRadius or 0),
			BackgroundTransparency = 1,
			ScrollingDirection = "Y",
			ScrollBarThickness = 0,
			ScrollBarImageTransparency = 1,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = "Y",
		}, {
			Creator:New("UIPadding", {
				PaddingTop = UDim.new(
					0,
					IsTopbarEnabled and TopbarHeight - PaddingByRadius
						or math.round(7 * Creator.GlobalScale) - PaddingByRadius
				),
				PaddingLeft = UDim.new(0, math.round(7 * Creator.GlobalScale)),
				PaddingRight = UDim.new(0, math.round(7 * Creator.GlobalScale)),
				PaddingBottom = UDim.new(
					0,
					next(Dialog.Actions) ~= nil and TopbarHeight - PaddingByRadius
						or math.round(7 * Creator.GlobalScale)
				),
			}),
			Creator:New("UIListLayout", {
				Padding = UDim.new(0, 4 * Creator.GlobalScale),
				FillDirection = "Vertical",
			}),
		}),
	})

	local Topbar = IsTopbarEnabled
			and Creator:New("Frame", {
				Size = UDim2.new(1, 0, 0, TopbarHeight),
				BackgroundTransparency = 1,
				Parent = Modal.ModalFrame,
			}, {
				Creator:New("TextLabel", {
					Size = UDim2.new(1, Dialog.CanClose and -CloseButtonSize - Dialog.Padding or 0, 1, 0),
					Text = Dialog.Title,
					--AutomaticSize = "Y",
					TextSize = 21,
					FontFace = Creator:SetFont("SemiBold"),
					ThemeTag = {
						TextColor3 = "DialogTitle",
					},
					BackgroundTransparency = 1,
					TextXAlignment = "Left",
					Name = "Title",
					--TextWrapped = true,
					TextTruncate = "AtEnd",
					ZIndex = 99999999,
				}, {
					Creator:New("UIPadding", {
						PaddingLeft = UDim.new(0, (Dialog.Padding / 2) + 4),
						--PaddingRight = UDim.new(0, (TopbarHeight - CloseButtonSize) / 2),
					}),
				}),
				Creator:New("UIPadding", {
					PaddingLeft = UDim.new(0, (TopbarHeight - CloseButtonSize) / 2),
					PaddingRight = UDim.new(0, (TopbarHeight - CloseButtonSize) / 2),
				}),

				Creator:New("Frame", {
					Size = UDim2.new(1, (TopbarHeight - CloseButtonSize), 1, 0),
					ClipsDescendants = true,
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.new(0.5, 0, 0, 0),
					Name = "Mask",
					ZIndex = 9999999,
				}, {
					Creator:DynamicShape(Modal.Radius, "Squircle", {
						Size = UDim2.new(1, 0, 2, 0),
						Name = "Cut",
						--AnchorPoint = Vector2.new(0, 1),
						--Position = UDim2.new(0, 0, 1, 0),
						ThemeTag = {
							ImageColor3 = Dialog.BackgroundColor,
						},
					}, {
						Creator:New("UIGradient", {
							ThemeTag = {
								Color = "HeaderHalfGradient2",
							},
							Rotation = -90,
						}),
					}),
				}),
			})
		or nil

	if Topbar then
		local CloseButton = StretchButtonModule:New({
			Icon = "lucide:x",
			IconSize = math.round(14 * Creator.GlobalScale),
			Size = CloseButtonSize,
			Parent = Topbar,
			Window = Properties.Window,
			IsBlur = true,
			OnClick = function()
				Dialog:Close()
			end,
		})

		CloseButton.HolderFrame.AnchorPoint = Vector2.new(1, 0.5)
		CloseButton.HolderFrame.Position = UDim2.new(1, 0, 0.5, 0)
		CloseButton.HolderFrame.ZIndex = 999999999
	end

	local Footer = Creator:New("Frame", {
		AutomaticSize = "Y",
		Size = UDim2.new(1, 0, 0, 0),
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		BackgroundTransparency = 1,
		Name = "Footer",
		Parent = Modal.ModalFrame,
	}, {})

	Dialog.ContentFrame = HolderFrame

	local ButtonsStack = next(Dialog.Actions) ~= nil
			and Creator:New("Frame", {
				Size = UDim2.new(1, 0, 0, TopbarHeight),
				AutomaticSize = "Y",
				BackgroundTransparency = 1,
				Parent = Footer,
				Name = "Buttons",
				ZIndex = 999999999,
			}, {
				Creator:New("UIListLayout", {
					FillDirection = Dialog.ActionsDirection,
					HorizontalFlex = Dialog.ActionsSeparated and "SpaceBetween" or "Fill",
					Padding = UDim.new(0, Dialog.Padding / 2),
				}),
				Creator:New("UIPadding", {
					PaddingTop = UDim.new(0, Dialog.Padding),
					PaddingLeft = UDim.new(0, Dialog.Padding),
					PaddingRight = UDim.new(0, Dialog.Padding),
					PaddingBottom = UDim.new(0, Dialog.Padding),
				}),
			})
		or nil

	if ButtonsStack then
		Creator:New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			ClipsDescendants = true,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Name = "Mask",
			Parent = Footer,
			ZIndex = 9999999,
		}, {
			Creator:DynamicShape(Modal.Radius, "Squircle", {
				Size = UDim2.new(1, 0, 2, 0),
				Name = "Cut",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, 0),
				ThemeTag = {
					ImageColor3 = Dialog.BackgroundColor,
				},
			}, {
				Creator:New("UIGradient", {
					ThemeTag = {
						Color = "HeaderHalfGradient2",
					},
					Rotation = 90,
				}),
			}),
		})
	end

	if Dialog.ActionsDirection ~= "Horizontal" and ButtonsStack then
		Creator:AddSignal(ButtonsStack:GetPropertyChangedSignal("AbsoluteSize"), function()
			HolderFrame.ScrollingFrame.UIPadding.PaddingBottom =
				UDim.new(0, (ButtonsStack.AbsoluteSize.Y / Creator.UIScale) - PaddingByRadius)
		end)
	end

	local function UpdateButtons()
		for _, Child in next, ButtonsStack:GetChildren() do
			if not table.find({ "UIListLayout", "UIPadding" }, Child.ClassName) then
				Child:Destroy()
			end
		end

		for _, Action in next, Dialog.Actions do
			Action.Parent = ButtonsStack
			Action.Window = Properties.Window
			Action.AccentColor = Action.AccentColor or "Button"
			Action.FullWidth = not Dialog.ActionsSeparated and true or false
			Action.IconSize = math.round(15 * Creator.GlobalScale)
			Action.Radius = Modal.Radius - math.round(3 * Creator.GlobalScale)
			Action.PaddingX = 12

			local OnClickCopy = Action.OnClick

			if OnClickCopy then
				Action.OnClick = function()
					OnClickCopy(Dialog)
				end
			end

			local ActionFrame = ButtonModule:New(Action)
			ActionFrame.ButtonFrame.Highlight.TextLabel.TextSize = math.round(13 * Creator.GlobalScale)

			ActionFrame.ButtonFrame.Size =
				UDim2.new(Dialog.ActionsSeparated and 0 or 1, 0, 0, TopbarHeight - Dialog.Padding * 2)
			ActionFrame.HolderFrame.Size =
				UDim2.new(Dialog.ActionsSeparated and 0 or 1, 0, 0, TopbarHeight - Dialog.Padding * 2)
		end
	end

	if ButtonsStack and next(Dialog.Actions) ~= nil then
		UpdateButtons()
	end

	function Dialog:Open()
		self.Opened = true
		Modal:Open()

		for _, Func in next, self.OnOpenFuncs do
			task.spawn(function()
				local _, _ = pcall(function(...)
					return Func()
				end)
			end)
		end

		return self
	end
	function Dialog:Close()
		self.Opened = false
		Modal:Close()

		return self
	end

	-- #ELEMENTS#0#ADVANCED_DIALOG
	for _, Element in next, script.Parent.Parent.elements:GetChildren() do
		Dialog[Element.Name] = function(self, ElementProperties)
			ElementProperties = ElementProperties or {}
			ElementProperties.Parent = HolderFrame.ScrollingFrame
			ElementProperties.Window = Properties.Window
			ElementProperties.Config = Properties.Config or Properties.Window.Config
			ElementProperties.Library = Properties.Library
			ElementProperties.Creator = Creator
			ElementProperties.ScrollFrame = Properties.ScrollFrame or Properties.Parent
			ElementProperties.ListPadding = HolderFrame.ScrollingFrame.UIListLayout.Padding.Offset
			ElementProperties.BackgroundColor = "Element2"

			local ElementInfo = require(Element)
			local Element = ElementInfo:New(ElementProperties)

			if ElementProperties.Flag then
				--Properties.Window.AllElementsWithFlag[ElementProperties.Flag] = Element

				if Properties.OnFlag then
					Properties.OnFlag(ElementProperties.Flag, Element)
				else
					Properties.Window.AllElementsWithFlag[ElementProperties.Flag] = Element
				end
			end

			Dialog.Elements[#Dialog.Elements + 1] = Element

			return Element
		end
	end

	return Dialog
end

return AdvancedDialogModule
