--

local Types = require(script.Parent.Parent.Parent.types)
local Creator = require(script.Parent.Parent.Parent.modules.creator)

local ModalModule = require(script.Parent.Parent.ui.Modal)
local StretchButtonModule = require(script.Parent.Parent.ui.StretchButton)

local FilterModule = require(script.Filter)

local ElementModule = require(script.Parent.Parent.ui.Element)

type SearchModuleType = {
	New: (self: SearchModuleType, Properties: Types.SearchBarPropertiesType) -> Types.SearchBarType,
}

local SearchModule: SearchModuleType = {
	New = nil,
}

function SearchModule:New(Properties)
	local Search: Types.SearchBarType = {
		Width = Properties.Width or 320,
		Height = 48,

		MaxHeight = Properties.MaxHeight or 300,

		Padding = 11,

		Refresh = nil,
		Close = nil,
	}

	local IsEmpty = true

	local Frame = ModalModule:New({
		Size = Vector2.new(Search.Width, Search.Height),

		Parent = Properties.Window.DarkeningFrame,
		Window = Properties.Window,

		Radius = Search.Height / 2,

		BackgroundColor = "SearchBar",
	})

	--Frame.ModalFrame.ClipsDescendants = true
	Frame.HolderFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	Frame.HolderFrame.Position = UDim2.new(0.5, 0, 0.5, 0)

	local Fallback = Creator:New("Frame", {
		Size = UDim2.new(1, -2, 1, -2),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		ThemeTag = {
			BackgroundColor3 = "Background",
		},
		Parent = Frame.ModalFrame,
	}, {
		Creator:New("UICorner", {
			CornerRadius = UDim.new(0, (Search.Height / 2) - 1),
		}),
	})

	Frame:Open()

	local ButtonSize = Search.Height - (Search.Padding * 1.5)
	local CloseButton = StretchButtonModule:New({
		Icon = "lucide:x",
		Size = ButtonSize,
		IconSize = ButtonSize - 12,
		Window = Properties.Window,
		Parent = Frame.ModalFrame,

		OnClick = function()
			Search:Close()
		end,
	})
	CloseButton.HolderFrame.Position =
		UDim2.new(1, -((Search.Height - ButtonSize) / 2), 0, ((Search.Height - ButtonSize) / 2))
	CloseButton.HolderFrame.AnchorPoint = Vector2.new(1, 0)
	CloseButton.HolderFrame.ZIndex = 999999

	local TextBox = Creator:New("TextBox", {
		Size = UDim2.new(1, -(Search.Padding * 2 * 1.75) - ButtonSize - ((Search.Height - ButtonSize) / 2), 1, 0),
		Position = UDim2.new(0, Search.Padding * 1.75, 0, 0),
		BackgroundTransparency = 1,
		FontFace = Creator:SetFont("Medium"),
		TextSize = 17,
		Text = "",
		PlaceholderText = "Search...",
		ThemeTag = {
			PlaceholderColor3 = "SearchBarPlaceholder",
			TextColor3 = "SearchBarForeground",
		},
		TextXAlignment = "Left",
		ZIndex = 999999,
	})

	local Topbar = Creator:New("Frame", {
		Size = UDim2.new(1, 0, 0, Search.Height),
		BackgroundTransparency = 1,
		Parent = Frame.ModalFrame,
		ClipsDescendants = true,
		ZIndex = 99999,
		Active = true,
	}, {
		TextBox,
		--CloseButton.HolderFrame,
		Creator:DynamicShape(Search.Height / 2, "Squircle", {
			Size = UDim2.new(1, 0, 4, 0),
			Name = "Cut",
			Visible = false,
			ThemeTag = {
				ImageColor3 = "SearchBar",
			},
		}, {
			Creator:New("UIGradient", {
				ThemeTag = {
					Color = "HeaderHalfHalfHalfGradient",
				},
				Rotation = -90,
			}),
		}),
	})

	local Content = Creator:New("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, -(Search.Height / 2) * 0.5),
		Position = UDim2.new(0, 0, 0, (Search.Height / 2) * 0.5),
		--AutomaticSize = "Y",
		BackgroundTransparency = 1,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = "Y",
		ClipsDescendants = true,
		Parent = Frame.ModalFrame,
	}, {
		Creator:New("UIListLayout", {
			FillDirection = "Vertical",
			--Padding = UDim.new(0, Search.Padding / 1.5),
		}),
		Creator:New("UIPadding", {
			PaddingTop = UDim.new(0, Search.Height - (Search.Height / 2) * 0.5),
			PaddingLeft = UDim.new(0, Search.Padding / 1.75),
			PaddingRight = UDim.new(0, Search.Padding / 1.75),
			PaddingBottom = UDim.new(0, Search.Padding / 1.75),
		}),
		--[[Creator:New("UISizeConstraint", {
			MaxSize = Vector2.new(math.huge, Search.MaxHeight),
		}),]]
	})

	Creator:AddSignal(TextBox:GetPropertyChangedSignal("Text"), function()
		Search:Refresh(TextBox.Text)
	end)

	--Creator:AddSignal(Content.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
	--Content.Size = UDim2.new(1, 0, 0, Content.UIListLayout.AbsoluteContentSize.Y + Search.Height + Search.Padding)
	--end)

	function Search:Refresh(Query)
		for _, Child in next, Content:GetChildren() do
			if table.find({ "UIListLayout", "UIPadding", "UISizeConstraint" }, Child.ClassName) == nil then
				--print("destroy", Child)
				Child:Destroy()
			end
		end

		local Filtered = FilterModule:Filter(Properties.Window.AllElements, Query)

		--print(Filtered)

		if next(Filtered) ~= nil then
			IsEmpty = false

			for Index, Element in next, Filtered do
				local ElementFrame = ElementModule:New({
					Title = Element.Title.Raw,
					Content = Element.Content.Raw,

					BackgroundColor = "Transparent",
					--HoverBackgroundColor = "Hover",

					IsHover = true,
					IsClick = true,

					Parent = Content,

					Window = { ElementRadius = (Search.Height / 2) - 3 - 4 },
				})

				Creator:AddSignal(ElementFrame.Frame.MouseButton1Click, function()
					Search:Close()
				end)
			end
		else
			IsEmpty = true
		end

		return self
	end

	function Search:Close()
		Frame:Close()

		if Properties.OnClose then
			Properties.OnClose()
		end

		return self
	end

	Creator:AddSignal(Content.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		--print(IsEmpty)
		if not IsEmpty then
			Topbar.Cut.Visible = true

			--Frame.HolderFrame.Size = UDim2.new(0, Search.Width, 0, Search.Height + Content.AbsoluteSize.Y)
			Creator.TweenModule
				:Tween(Frame.HolderFrame, 0.43, {
					Size = UDim2.new(
						0,
						Search.Width,
						0,
						Search.Height
							+ math.min(
								Search.MaxHeight,
								math.round(Content.UIListLayout.AbsoluteContentSize.Y / Creator.UIScale)
							)
							+ Search.Padding
					),
				}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
				:Play()
		else
			Topbar.Cut.Visible = false

			Creator.TweenModule
				:Tween(Frame.HolderFrame, 0.38, {
					Size = UDim2.new(
						0,
						Search.Width,
						0,
						Search.Height + (Content.UIListLayout.AbsoluteContentSize.Y / Creator.UIScale)
					),
				}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
				:Play()
		end
	end)

	return Search
end

return SearchModule
