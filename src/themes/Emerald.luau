local Types = require(script.Parent.Parent.types)

return function(Creator: Types.CreatorType)
	return {
		Background = Creator:SetColor(Color3.fromHex("#0D0F0E"), 0),
		Foreground = Creator:SetColor(Color3.fromHex("#ECF3EF"), 0),

		-- main accent color of theme
		Accent = Creator:SetColor(Color3.fromHex("#0CF27F"), 0),
		PrimaryForeground = Creator:SetColor(Color3.fromHex("#010D07"), 0),

		Primary = "Accent",
		PrimaryTransparent = Creator:SetColor("Accent", 1),
		Icon = "Accent",

		Panel = Creator:SetColor(Color3.fromHex("#191B1A"), 0),
		Element = Creator:SetColor(Color3.fromHex("#242626"), 0),

		SwitchEnabled = "Accent",
		SwitchDisabled = Creator:SetColor(Color3.fromHex("#353737"), 0),
		SliderAccent = "Accent",

		--

		BottomButtonIcon = Creator:SetColor("Foreground", 0.3),
	}
end
