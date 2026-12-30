local InputElement = {}

function InputElement:New(Properties)
	local Input = require(script.Parent).Element:New(Properties)

	if Input and Input.Frame then
		Input.Frame.Right.Visible = true

		--Properties.ScrollFrame = Properties.Parent
		Properties.Parent = Input.Frame.Right
		Properties.AutoTitleSize = false
		Properties.Radius = Properties.Window.ElementRadius - 6

		local OnChangeCopy = Properties.OnChange
		Properties.OnChange = function(...)
			Input.Value = ...

			if OnChangeCopy then
				OnChangeCopy(...)
			end
		end

		local Component = require(script.Parent.Parent.ui.Input):New(Properties)

		Component.HolderFrame.Size = UDim2.new(
			Component.HolderFrame.Size.X.Scale,
			Component.HolderFrame.Size.X.Offset,
			0,
			math.round(16 * Properties.Creator.GlobalScale)
		)

		Input.AccentColor = Component.AccentColor
		Input.SecondaryColor = Component.SecondaryColor
		Input.BarColor = Component.BarColor
		Input.IsLabel = Component.IsLabel
		Input.Thickness = Component.Thickness
		Input.OnChange = Component.OnChange
		Input.Value = Component.Value

		--Input.Set = Component.Set
		--Input.SetMin = Component.SetMin
		--Input.SetMax = Component.SetMax

		function Input:Set(...)
			Component:Set(...)
			Input.Value = ...

			return self
		end
	end

	return Input
end
return InputElement
