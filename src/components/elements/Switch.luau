local SwitchElement = {}

function SwitchElement:New(Properties)
	local Switch = require(script.Parent).Element:New(Properties)

	if Switch and Switch.Frame then
		Switch.Frame.Right.Visible = true

		Properties.ScrollFrame = Properties.ScrollFrame or Properties.Parent
		Properties.Parent = Switch.Frame.Right

		local OnSwitchCopy = Properties.OnSwitch
		Properties.OnSwitch = function(...)
			Switch.Value = ...

			if OnSwitchCopy then
				OnSwitchCopy(...)
			end
		end

		local Component = require(script.Parent.Parent.ui.Switch):New(Properties)

		Switch.EnabledAccentColor = Component.EnabledAccentColor
		Switch.EnabledBarColor = Component.EnabledBarColor
		Switch.DisabledAccentColor = Component.DisabledAccentColor
		Switch.DisabledBarColor = Component.DisabledBarColor

		Switch.Value = Component.Value

		--Switch.Set = Component.Set
		function Switch:Set(...)
			Component:Set(...)
			Switch.Value = ...

			return self
		end
	end

	return Switch
end

return SwitchElement
