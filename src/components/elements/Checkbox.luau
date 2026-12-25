local CheckboxElement = {}

function CheckboxElement:New(Properties)
	local Checkbox = require(script.Parent).Element:New(Properties)

	if Checkbox and Checkbox.Frame then
		Checkbox.Frame.Right.Visible = true

		Properties.ScrollFrame = Properties.ScrollFrame or Properties.Parent
		Properties.Parent = Checkbox.Frame.Right
		Properties.Parent.UIPadding.PaddingRight = UDim.new(0, 8)
		Properties.Parent.UIPadding.PaddingLeft = UDim.new(0, 8)

		local OnCheckboxCopy = Properties.OnCheckbox
		Properties.OnCheckbox = function(...)
			Checkbox.Value = ...

			if OnCheckboxCopy then
				OnCheckboxCopy(...)
			end
		end

		local Component = require(script.Parent.Parent.ui.Checkbox):New(Properties)

		Checkbox.EnabledAccentColor = Component.EnabledAccentColor
		Checkbox.EnabledIconColor = Component.EnabledIconColor
		Checkbox.DisabledAccentColor = Component.DisabledAccentColor
		Checkbox.DisabledIconColor = Component.DisabledIconColor

		Checkbox.Value = Component.Value

		--Checkbox.Set = Component.Set
		function Checkbox:Set(...)
			Component:Set(...)
			Checkbox.Value = ...

			return self
		end
	end

	return Checkbox
end

return CheckboxElement
