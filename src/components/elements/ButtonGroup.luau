local ButtonGroupElement = {}

function ButtonGroupElement:New(Properties)
	local ButtonGroup = require(script.Parent).Element:New(Properties)

	if ButtonGroup and ButtonGroup.Frame then
		ButtonGroup.Frame.Right.Visible = true

		--Properties.Parent = ButtonGroup.Frame.Right
		for _, Action in next, Properties.Actions do
			Action.Parent = ButtonGroup.Frame.Right
			Action.Window = Properties.Window
			Action.IsTitleBold = true
			Action.AutoTitleSize = false
			Action.FlatMode = Action.FlatMode ~= false
			Action.Radius = Properties.Window.ElementRadius - 6
			--Action.ScaleAndHighlightOnHover = true

			require(script.Parent.Parent.ui.Button):New(Action)
		end
	end

	return ButtonGroup
end
return ButtonGroupElement
