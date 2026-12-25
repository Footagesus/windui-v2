local Types = require(script.Parent.Parent.Parent.types)
local Creator: Types.CreatorType

local TextModule: Types.TextModuleType = {
	Init = nil,
	New = nil,
}

local Highlighter = require(script.Parent.Highlighter)

function TextModule:Init(CreatorObj)
	Creator = CreatorObj

	return self
end

function TextModule:New(Properties)
	local Text: Types.TextType = {
		Text = Properties.Text,
		TextSize = Properties.TextSize or 15,
		FullWidth = Properties.FullWidth or false,
		IsCode = Properties.IsCode or false,

		Set = nil,
	}

	if not Text.Text then
		return
	end

	local OldLines = {}

	local Frame = Creator:New("Frame", {
		Size = UDim2.new(Text.FullWidth and 1 or 0, 0, 0, 0),
		AutomaticSize = Text.FullWidth and "Y" or "XY",
		BackgroundTransparency = 1,
		Parent = Properties.Parent,
		Name = "DynamicText",
	}, {
		Creator:New("UIListLayout", {
			FillDirection = "Vertical",
			Padding = UDim.new(0, 0),
		}),
	})

	function Text:Set(NewText)
		self.Text = NewText

		local Lines

		if Text.IsCode then
			Lines = Highlighter:Run(Text.Text)
		else
			Lines = string.split(Text.Text:gsub("\r\n", "\n"), "\n")
		end

		for Index, Line in Lines do
			local LineFrame = Creator:New("Frame", {
				Size = UDim2.new(0, 0, 0, Text.TextSize),
				AutomaticSize = "XY",
				BackgroundTransparency = 1,
				Parent = Frame,
			}, {
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					Padding = UDim.new(0, 0),
				}),
			})

			local NewLine = Line

			if not Text.IsCode then
				--Line = {}
				NewLine = {}

				for _, CodePoints in utf8.codes(Line) do
					table.insert(NewLine, utf8.char(CodePoints))
				end

				Lines[Index] = NewLine
			end

			for LineIndex, Data in next, NewLine do
				--[[local OldTextLabel
				if OldLines then
					OldTextLabel = OldLines[Index][LineIndex]
				end

				if OldTextLabel then
					--print("E")
				end]]

				local TextLabel = Creator:New("TextLabel", {
					Text = Data.Text,
					TextSize = 16,
					Font = Text.IsCode and "Code" or nil,
					FontFace = not Text.IsCode and Creator:SetFont("Medium") or nil,
					BackgroundTransparency = 1,
					AutomaticSize = "XY",
					ThemeTag = {
						TextColor3 = Data.Color,
					},
					Parent = LineFrame,
				})
			end
		end

		OldLines = Lines
	end

	Text:Set(Text.Text)

	return Text
end

return TextModule
