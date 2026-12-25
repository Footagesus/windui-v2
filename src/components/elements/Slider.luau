local SliderElement = {}

function SliderElement:New(Properties)
	local Slider = require(script.Parent).Element:New(Properties)

	if Slider and Slider.Frame then
		Slider.Frame.Right.Visible = true

		Properties.ScrollFrame = Properties.ScrollFrame or Properties.Parent
		Properties.Parent = Slider.Frame.Right
		Properties.Parent.UIPadding.PaddingRight = UDim.new(0, 8)
		Properties.Parent.UIPadding.PaddingLeft = UDim.new(0, 8)
		Properties.IsLabel = not Properties.FullWidth and (Properties.IsLabel ~= false) or false

		--Properties.RefractionLayers = Properties.RefractionLayers or { Slider.Frame }

		local OnChangeCopy = Properties.OnChange
		Properties.OnChange = function(...)
			Slider.Value = ...

			if OnChangeCopy then
				OnChangeCopy(...)
			end
		end

		local Component = require(script.Parent.Parent.ui.Slider):New(Properties)

		Slider.AccentColor = Component.AccentColor
		Slider.SecondaryColor = Component.SecondaryColor
		Slider.BarColor = Component.BarColor
		Slider.IsLabel = Component.IsLabel
		Slider.Thickness = Component.Thickness
		Slider.OnChange = Component.OnChange
		Slider.Value = Component.Value
		Slider.Min = Component.Min
		Slider.Max = Component.Max

		--Slider.Set = Component.Set
		--Slider.SetMin = Component.SetMin
		--Slider.SetMax = Component.SetMax

		function Slider:Set(...)
			Component:Set(...)
			Slider.Value = ...

			return self
		end
		function Slider:SetMax(...)
			Component:SetMax(...)
			Slider.Max = ...

			return self
		end
		function Slider:SetMin(...)
			Component:SetMin(...)
			Slider.Min = ...

			return self
		end
	end

	return Slider
end
return SliderElement
