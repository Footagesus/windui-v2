local ProgressElement = {}

function ProgressElement:New(Properties)
	local Progress = require(script.Parent).Element:New(Properties)

	if Progress and Progress.Frame then
		Progress.Frame.Right.Visible = true

		Properties.ScrollFrame = Properties.ScrollFrame or Properties.Parent
		Properties.Parent = Progress.Frame.Right
		Properties.Parent.UIPadding.PaddingRight = UDim.new(0, 8)
		Properties.IsLabel = Properties.IsLabel ~= false
		Properties.IsBar = false

		local Component = require(script.Parent.Parent.ui.Slider):New(Properties)

		Progress.AccentColor = Component.AccentColor
		Progress.SecondaryColor = Component.SecondaryColor
		--Progress.BarColor = Component.BarColor
		Progress.IsLabel = Component.IsLabel
		Progress.Thickness = Component.Thickness
		Progress.OnChange = Component.OnChange
		Progress.Value = Component.Value
		Progress.Min = Component.Min
		Progress.Max = Component.Max

		--Progress.Set = Component.Set
		--Progress.SetMin = Component.SetMin
		--Progress.SetMax = Component.SetMax

		function Progress:Set(...)
			Component:Set(...)
			Progress.Value = ...

			return self
		end
		function Progress:SetMax(...)
			Component:SetMax(...)
			Progress.Max = ...

			return self
		end
		function Progress:SetMin(...)
			Component:SetMin(...)
			Progress.Min = ...

			return self
		end
	end

	return Progress
end
return ProgressElement
