local Creator = require(script.Parent.Parent.Parent.modules.creator)
local Types = require(script.Parent.Parent.Parent.types)

type InputModuleType = {
	New: (self: InputModuleType, Properties: Types.InputComponentPropertiesType) -> Types.InputComponentType,
}

local InputModule: InputModuleType = {
	New = nil,
}

local ButtonModule = require(script.Parent.Button)

function InputModule:New(Properties)
	local Input: Types.InputComponentType = {
		Placeholder = Properties.Placeholder or "Enter...",
		Value = Properties.Value or "",
		InputIcon = Properties.InputIcon,

		AccentColor = Properties.AccentColor or "StretchButton2",
		StrokeColor = Properties.StrokeColor,
		PlaceholderColor = Properties.PlaceholderColor or "Placeholder2",
		TitleColor = Properties.TitleColor or "Foreground",
		IconColor = Properties.IconColor or "StretchButtonForeground",

		OnChange = Properties.OnChange,

		IsBlur = Properties.IsBlur or false,

		FullWidth = Properties.FullWidth or false,

		InputFrame = nil,
		HolderFrame = nil,

		ShowStroke = nil,
		HideStroke = nil,
		Set = nil,
	}

	local Frame = ButtonModule:New({
		IsTextBox = true,
		Title = Input.Value,
		Icon = Input.InputIcon,

		AccentColor = Input.AccentColor,
		StrokeColor = Input.StrokeColor,
		IconColor = Input.IconColor,
		TitleColor = Input.TitleColor,
		Placeholder = Input.Placeholder,
		PlaceholderColor = Input.PlaceholderColor,

		MaxWidth = 300,
		AutoTitleSize = Properties.AutoTitleSize,

		PaddingX = math.round(6 * Creator.GlobalScale),

		Radius = Properties.Radius,

		IsBlur = Input.IsBlur,

		FullWidth = Input.FullWidth,

		Parent = Properties.Parent,
		Window = Properties.Window,
		Library = Properties.Library,
	})

	Input.InputFrame = Frame.ButtonFrame
	Input.HolderFrame = Frame.HolderFrame

	function Input:Set(NewValue, IsNoTextBox, EnterPressed)
		if not IsNoTextBox then
			Frame.ButtonFrame.Highlight.TextBox.Text = NewValue
		end

		self.Value = NewValue

		if self.OnChange then
			self.OnChange(NewValue, EnterPressed or false)
		end

		if Properties.Config then
			Properties.Config:SaveChanges(Properties)
		end

		return self
	end

	--if Input.OnChange then
	Creator:AddSignal(Frame.ButtonFrame.Highlight.TextBox.FocusLost, function(EnterPressed)
		Input:Set(Frame.ButtonFrame.Highlight.TextBox.Text, true, EnterPressed)
	end)
	--end

	if Input.StrokeColor then
		Creator:AddSignal(Frame.ButtonFrame.Highlight.TextBox.Focused, function()
			Frame:ShowStroke(Input.StrokeColor)
		end)

		Creator:AddSignal(Frame.ButtonFrame.Highlight.TextBox.FocusLost, function(EnterPressed)
			Frame:HideStroke()
		end)
	end

	function Input:ShowStroke(Color)
		Frame:ShowStroke(Color)

		return self
	end

	function Input:HideStroke()
		Frame:HideStroke()

		return self
	end

	return Input
end

return InputModule
