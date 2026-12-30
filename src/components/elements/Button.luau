local ButtonElement = {}

function ButtonElement:New(Properties)
	Properties.IsClick = true
	Properties.IsHover = true
	Properties.BackgroundColor = Properties.BackgroundColor == "Transparent" and "Transparent" or Properties.AccentColor
	Properties.TextXAlignment = Properties.TextXAlignment or "Center"

	if Properties.Icon then
		Properties.IsTextFullWidth = false
	end

	local Button = require(script.Parent).Element:New(Properties)

	if Button and Button.Frame then
		--Button.Frame.Right.Visible = true

		if Button.TitleFrame then
			Button.TitleFrame.TextXAlignment = Button.TextXAlignment
		end
		if Button.ContentFrame then
			Button.ContentFrame.TextXAlignment = Button.TextXAlignment
		end
		Button.Frame.Left.UIListLayout.HorizontalAlignment = Button.TextXAlignment

		--[[if Properties.OnClick then
			Properties.Creator:AddSignal(Button.Frame.MouseButton1Click, function()
				Properties.OnClick()
			end)
		end]]
	end

	return Button
end
return ButtonElement
