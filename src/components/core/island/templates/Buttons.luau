--[[ template example ]]

local Types = require(script.Parent.Parent.Parent.Parent.Parent.types) -- optional
local Creator = require(script.Parent.Parent.Parent.Parent.Parent.modules.creator)

local ButtonModule = require(script.Parent.Parent.Parent.Parent.ui.Button)

-- optional
type ButtonsTemplateType = {
	New: Types.IslandTemplateButtonsFunc<ButtonsTemplateType>,
}

local ButtonsTemplate: ButtonsTemplateType = {
	New = nil,
}

function ButtonsTemplate:New(Properties) -- `:New(Properties)` is important
	--

	local Frame = Creator:New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		Creator:New("UIListLayout", {
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
			HorizontalFlex = Properties.Filled and "Fill" or nil,
			HorizontalAlignment = Properties.Alignment or "Right",
			Padding = UDim.new(0, 8),
		}),
		Creator:New("UIPadding", {
			PaddingTop = UDim.new(0, 12),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 12),
		}),
	})

	for _, Action in next, Properties.Actions do
		Action.FullWidth = Properties.Filled
		Action.FullHeight = true
		Action.Window = {
			Radius = 99,
		}
		Action.PaddingX = math.round(7 * Creator.GlobalScale)
		Action.Parent = Frame
		Action.FlatMode = true
		Action.AccentColor = Action.AccentColor or "Button2"
		Action.TitleColor = Action.TitleColor or "Foreground"

		--local Button =
		ButtonModule:New(Action)
		--Button.HolderFrame.Size = UDim2.new(0, 0, 1, 0)
		--Button.ButtonFrame.Size = UDim2.new(0, 0, 1, 0)
	end

	return Frame
end

return ButtonsTemplate
