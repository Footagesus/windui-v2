local Creator = require(script.Parent.Parent.Parent.modules.creator)
local Types = require(script.Parent.Parent.Parent.types)

type AccordionModuleType = {
	New: (self: AccordionModuleType, Properties: Types.AccordionPropertiesType) -> Types.AccordionType,
}

local AccordionModule: AccordionModuleType = {
	New = nil,
}

function AccordionModule:New(Properties)
	local Accordion: Types.AccordionType = {
		Index = Creator:GenerateGUID(),

		Title = Properties.Title or "Accordion",
		Content = Properties.Content,
		Icon = Properties.Icon,

		IconSize = Properties.IconSize,
		IconColor = Properties.IconColor,

		TitleColor = Properties.TitleColor,
		ContentColor = Properties.ContentColor,

		Opened = Properties.Opened or false,

		IsPadding = Properties.IsPadding ~= false,

		Elements = {},

		BackgroundColor = nil,
		HoverBackgroundColor = nil,

		IsTextFullWidth = nil,

		Holder = nil,
		Frame = nil,
		TitleFrame = nil,
		ContentFrame = nil,
		HighlightFrame = nil,

		Open = nil,
		Close = nil,

		SetIcon = nil,
		SetTitle = nil,
		SetContent = nil,
		SetShape = nil,
		Destroy = nil,

		IsHover = false,
		IsClick = false,

		Destroyed = false,

		Radius = nil,

		--Elements = {},

		-- #ELEMENT#1#ACCORDION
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
		Viewport = nil,
		Label = nil,
		Space = nil,
		Divider = nil,
		Keybind = nil,
	}

	local Padding = Accordion.IsPadding and math.round(8.5 * Creator.GlobalScale) or 0

	Properties.IsClickOnLeftFrame = true
	local Frame = require(script.Parent.Element):New(Properties)

	--[[if Frame.HighlightFrame then
		Frame.HighlightFrame:Destroy()
	end]]

	local Holder = Creator:New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Parent = Frame.Holder:FindFirstChild("Static"),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(
			0.5,
			0,
			0,
			(Frame.Frame.Left.AbsoluteSize.Y / Creator.UIScale) + math.round(2.5 * Creator.GlobalScale)
		),
		ZIndex = 9999999999,
		--ClipsDescendants = true,
	}, {
		Creator:New("UIListLayout", {
			FillDirection = "Vertical",
			Padding = UDim.new(0, 4 * Creator.GlobalScale),
		}),
		Creator:New("UIPadding", {
			PaddingLeft = UDim.new(0, math.round(6 * Creator.GlobalScale)),
			PaddingRight = UDim.new(0, math.round(6 * Creator.GlobalScale)),
		}),
	})

	local ChevronIcon = Creator.IconsModule:GetImage({
		Icon = "lucide:chevron-down",
		IconSize = 18,
		IconTheme = "TertiaryForeground",
	})
	ChevronIcon.Parent = Frame.Frame
	ChevronIcon.AnchorPoint = Vector2.new(1, 0.5)
	ChevronIcon.Position = UDim2.new(1, -Padding, 0, (Frame.Frame.Left.AbsoluteSize.Y / Creator.UIScale) / 2)

	Frame.Frame.UIPadding.PaddingTop = UDim.new(0, 0)
	Frame.Frame.UIPadding.PaddingLeft = UDim.new(0, 0)
	Frame.Frame.UIPadding.PaddingRight = UDim.new(0, 0)
	Frame.Frame.UIPadding.PaddingBottom = UDim.new(0, 0)

	--Frame.Frame.Left.UIPadding.PaddingTop = UDim.new(0, 0)
	Frame.Frame.Left.UIPadding.PaddingLeft = UDim.new(0, Padding + math.round(4 * Creator.GlobalScale))
	Frame.Frame.Left.UIPadding.PaddingRight = UDim.new(0, Padding + math.round(4 * Creator.GlobalScale))
	--Frame.Frame.Left.UIPadding.PaddingBottom = UDim.new(0, 0)

	Frame.Holder.Size = UDim2.new(1, math.round(6 * Creator.GlobalScale) * 2, 0, 0)
	Frame.Holder.ClipsDescendants = true
	Frame.Holder.AutomaticSize = "None"

	Frame.Frame.Size = UDim2.new(1, 0, 0, 0)
	--Frame.Frame.ClipsDescendants = true
	--Frame.Frame.AutomaticSize = "None"

	local TransparentColor = Creator.ThemeModule:SetThemeTag(Frame.Frame, "ImageColor3", "Transparent")
	Frame.Frame.ImageColor3 = TransparentColor.Color
	Frame.Frame.ImageTransparency = TransparentColor.Transparency

	Creator:AddSignal(Frame.Frame.Left.MouseButton1Click, function()
		if not Frame.Destroyed then
			if Accordion.Opened then
				Accordion:Close()
			else
				Accordion:Open()
			end
		end
	end)

	Creator:AddSignal(Frame.Frame.Left:GetPropertyChangedSignal("AbsoluteSize"), function()
		Holder.Position = UDim2.new(
			0.5,
			0,
			0,
			(Frame.Frame.Left.AbsoluteSize.Y / Creator.UIScale) + math.round(2.5 * Creator.GlobalScale)
		)
	end)

	Creator:AddSignal(Holder.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		if not Frame.Destroyed then
			if Accordion.Opened then
				Accordion:Open()
			else
				Accordion:Close()
			end
		end
	end)

	function Accordion:Open()
		self.Opened = true

		Creator.TweenModule
			:Tween(Frame.Holder, 0.3, {
				Size = UDim2.new(
					1,
					--Frame.Frame.UIPadding.PaddingLeft.Offset * 2,
					math.round(6 * Creator.GlobalScale) * 2,
					0,
					Frame.Frame.Left.AbsoluteSize.Y / Creator.UIScale
						+ (
							#Accordion.Elements == 0 and 0
							or (Holder.AbsoluteSize.Y / Creator.UIScale) + math.round(3 * Creator.GlobalScale)
						)
				),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			:Play()

		Creator.TweenModule
			:Tween(ChevronIcon, 0.3, {
				Rotation = 180,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			:Play()

		task.spawn(function()
			task.wait(0.3)

			if self.Opened then
				Frame.Holder.ClipsDescendants = false
			end
		end)

		return self
	end

	function Accordion:Close()
		self.Opened = false

		Frame.Holder.ClipsDescendants = true

		Creator.TweenModule
			:Tween(Frame.Holder, 0.3, {
				Size = UDim2.new(
					1,
					--Frame.Frame.UIPadding.PaddingLeft.Offset * 2,
					math.round(6 * Creator.GlobalScale) * 2,
					0,
					Frame.Frame.Left.AbsoluteSize.Y / Creator.UIScale
				),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			:Play()

		Creator.TweenModule
			:Tween(ChevronIcon, 0.3, {
				Rotation = 0,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			:Play()

		return self
	end

	if Accordion.Opened then
		Accordion:Open()
	else
		Accordion:Close()
	end

	function Accordion:SetIcon(...)
		Frame:SetIcon(...)
		return self
	end
	function Accordion:SetTitle(...)
		Frame:SetTitle(...)
		return self
	end
	function Accordion:SetContent(...)
		Frame:SetContent(...)
		return self
	end
	function Accordion:Destroy(...)
		Frame:Destroy(...)
		return self
	end

	--Accordion:Open()

	for _, Element in next, script.Parent.Parent.elements:GetChildren() do
		Accordion[Element.Name] = function(self, ElementProperties)
			ElementProperties = ElementProperties or {}
			ElementProperties.Parent = Holder
			ElementProperties.Window = Properties.Window
			ElementProperties.Library = Properties.Library
			ElementProperties.Creator = Properties.Creator
			ElementProperties.ScrollFrame = Properties.ScrollFrame or Properties.Parent
			ElementProperties.ListPadding = Holder.UIListLayout.Padding.Offset

			local ElementInfo = require(Element)
			local Element = ElementInfo:New(ElementProperties)

			if ElementProperties.Flag then
				Properties.Window.AllElementsWithFlag[ElementProperties.Flag] = Element
			end

			--Element.Frame.LayoutOrder = #Accordion.Elements

			--Accordion.Elements[#Accordion.Elements + 1] = Element
			Accordion.Elements[#Accordion.Elements + 1] = Element

			return Element
		end
	end

	return Accordion
end

return AccordionModule
