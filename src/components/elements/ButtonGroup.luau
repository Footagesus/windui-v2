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

			local Button = require(script.Parent.Parent.ui.Button):New(Action)
			Button.HolderFrame.Size = UDim2.new(
				Button.HolderFrame.Size.X.Scale,
				Button.HolderFrame.Size.X.Offset,
				0,
				math.round(16 * Properties.Creator.GlobalScale)
			)

			local ButtonsListPadding = ButtonGroup.Frame.Right.UIListLayout.Padding.Offset

			--[[Properties.Creator:AddSignal(ButtonGroup.Frame.Right:GetPropertyChangedSignal("AbsoluteSize"), function()
				if ButtonGroup.Frame.Right.Size.X.Scale == 1 then
					Button.HolderFrame.Size = UDim2.new(
						1 / #Properties.Actions,
						ButtonsListPadding / #Properties.Actions,
						Button.HolderFrame.Size.Y.Scale,
						Button.HolderFrame.Size.Y.Offset
					)
					Button.HolderFrame.AutomaticSize = "None"
					Button.ButtonFrame.Size =
						UDim2.new(1, 0, Button.ButtonFrame.Size.Y.Scale, Button.ButtonFrame.Size.Y.Offset)
					Button.ButtonFrame.AutomaticSize = "None"
				else
					Button.HolderFrame.Size =
						UDim2.new(0, 0, Button.HolderFrame.Size.Y.Scale, Button.HolderFrame.Size.Y.Offset)
					Button.HolderFrame.AutomaticSize = "X"
					Button.ButtonFrame.Size =
						UDim2.new(0, 0, Button.ButtonFrame.Size.Y.Scale, Button.ButtonFrame.Size.Y.Offset)
					Button.ButtonFrame.AutomaticSize = "X"
				end
			end)]]
		end
	end

	return ButtonGroup
end
return ButtonGroupElement
