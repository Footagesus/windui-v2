local Types = require(script.Parent.Parent.Parent.types)

local LabelElement = {}

function LabelElement:New(Properties)
	local Label: Types.LabelType = {
		Text = Properties.Text or "Label",
		TextSize = Properties.TextSize or 16,
		TextColor = Properties.TextColor or "Foreground",
		TextXAlignment = Properties.TextXAlignment or "Left",
		Weight = Properties.Weight or "Regular",
		IsPadding = Properties.IsPadding or false,

		LabelFrame = nil,

		Set = nil,
		Destroy = nil,
	}

	local Frame = Properties.Creator:New("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Text = Label.Text,
		TextSize = Label.TextSize,
		TextWrapped = true,
		FontFace = Properties.Creator:SetFont(Label.Weight),
		ThemeTag = {
			TextColor3 = Label.TextColor,
		},
		Parent = Properties.Parent,
		TextXAlignment = Label.TextXAlignment,
	}, {
		Label.IsPadding and Properties.Creator:New("UIPadding", {
			PaddingLeft = UDim.new(0, 9 * Properties.Creator.GlobalScale),
			PaddingRight = UDim.new(0, 9 * Properties.Creator.GlobalScale),
		}) or nil,
	})

	Label.LabelFrame = Frame

	function Label:Set(Text)
		self.Text = Text
		Frame.Text = Text

		return self
	end
	function Label:Destroy(IsForce)
		Label:Destroy()

		return self
	end

	return Label
end

return LabelElement
