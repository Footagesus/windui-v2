local Types = require(script.Parent.Parent.types)

return function(Creator: Types.CreatorType)
	return {
		Background = Creator:SetColor(Color3.fromHex("#F2F2F7"), 0), --
		Foreground = Creator:SetColor(Color3.fromHex("#000000"), 0),

		-- main accent color of theme
		Accent = Creator:SetColor(Color3.fromHex("#ffffff"), 0),

		Primary = "Blue",
		PrimaryForeground = "Foreground",
		PrimaryTransparent = "BlueTransparent",

		SecondaryForeground = Creator:SetColor("Foreground", 0.25),
		TertiaryForeground = Creator:SetColor("Foreground", 0.35),

		Transparent = Creator:SetColor(Color3.fromHex("#000000"), 1),

		Indicator = Creator:SetColor(Color3.fromHex("#ffffff"), 0.75),
		Shadow = Creator:SetColor(Color3.fromHex("#000000"), 0.85),
		Hover = Creator:SetColor(Color3.fromHex("#000000"), 0.94),

		Panel = Creator:SetColor(Color3.fromHex("#ffffff"), 0),
		Element = Creator:SetColor(Color3.fromHex("#F2F2F7"), 0), --

		Element2 = "Panel",

		White = Creator:SetColor(Color3.fromHex("#FFFFFF"), 0),
		Black = Creator:SetColor(Color3.fromHex("#000000"), 0),

		-- * Apple Colors: https://developer.apple.com/design/human-interface-guidelines/color#Specifications * --
		Red = Creator:SetColor(Color3.fromHex("#FF383C"), 0),
		RedIC = Creator:SetColor(Color3.fromHex("#EC6C6A"), 0),
		Orange = Creator:SetColor(Color3.fromHex("#FF8D28"), 0),
		OrangeIC = Creator:SetColor(Color3.fromHex("#F1A464"), 0),
		Yellow = Creator:SetColor(Color3.fromHex("#FFCC00"), 0),
		YellowIC = Creator:SetColor(Color3.fromHex("#F9E062"), 0),
		Green = Creator:SetColor(Color3.fromHex("#34C759"), 0),
		GreenIC = Creator:SetColor(Color3.fromHex("#75D675"), 0),
		Mint = Creator:SetColor(Color3.fromHex("#00C8B3"), 0),
		MintIC = Creator:SetColor(Color3.fromHex("#7DDCCB"), 0),
		Teal = Creator:SetColor(Color3.fromHex("#00C3D0"), 0),
		TealIC = Creator:SetColor(Color3.fromHex("#71DAE9"), 0),
		Cyan = Creator:SetColor(Color3.fromHex("#00C0E8"), 0),
		CyanIC = Creator:SetColor(Color3.fromHex("#89D6FB"), 0),
		Blue = Creator:SetColor(Color3.fromHex("#0088FF"), 0),
		BlueIC = Creator:SetColor(Color3.fromHex("#73B6F9"), 0),
		Indigo = Creator:SetColor(Color3.fromHex("#6155F5"), 0),
		IndigoIC = Creator:SetColor(Color3.fromHex("#A7AAF9"), 0),
		Purple = Creator:SetColor(Color3.fromHex("#CB30E0"), 0),
		PurpleIC = Creator:SetColor(Color3.fromHex("#DD91F9"), 0),
		Pink = Creator:SetColor(Color3.fromHex("#FF2D55"), 0),
		PinkIC = Creator:SetColor(Color3.fromHex("#EF90C2"), 0),
		Brown = Creator:SetColor(Color3.fromHex("#AC7F5E"), 0),
		BrownIC = Creator:SetColor(Color3.fromHex("#D3A87F"), 0),
		Tertiary = Creator:SetColor(Color3.fromHex("#D1D1D7"), 0),

		-- *  * --

		-- code syntax highlight

		CatpucciniMocha_Default = Color3.fromHex("#CDD6F4"),
		CatpucciniMocha_Numbers = Color3.fromHex("#FAB387"),
		CatpucciniMocha_Boolean = Color3.fromHex("#FAB387"),
		CatpucciniMocha_Operator = Color3.fromHex("#94E2D5"),
		CatpucciniMocha_Lua = Color3.fromHex("#CBA6F7"),
		CatpucciniMocha_Rbx = Color3.fromHex("#F38BA8"),
		CatpucciniMocha_String = Color3.fromHex("#A6E3A1"),
		CatpucciniMocha_Comment = Color3.fromHex("#9399B2"),
		CatpucciniMocha_Null = Color3.fromHex("#F38BA8"),
		CatpucciniMocha_Call = Color3.fromHex("#89B4FA"),
		CatpucciniMocha_SelfCall = Color3.fromHex("#89B4FA"),
		CatpucciniMocha_LocalProperty = Color3.fromHex("#CBA6F7"),

		---
		--- island

		Island = Color3.fromHex("#ffffff"),
		IslandStroke = Creator:SetColor("White", 0.96),
		IslandShadow = Creator:SetColor("Shadow", 0.55),
		IslandForeground = Creator:SetColor(Color3.fromHex("#000000"), 0.05),
		IslandTitle = "IslandForeground",
		IslandContent = Creator:SetColor("IslandForeground", 0.35),
		IslandIcon = Creator:SetColor("IslandForeground", 0.35),

		--

		StretchButton = Creator:SetColor("White", 0.55),
		StretchButton2 = Creator:SetColor("White", 0.55),

		Button = Creator:SetColor("White", 0.55),
		Button2 = Creator:SetColor("Foreground", 0.55),
		Button3 = Creator:SetColor("Foreground", 0.9),

		StretchButtonShadow = Creator:SetColor(Color3.fromHex("#000000"), 0.94),

		--GlassWhiteBorder = Creator:SetColor("White", 0.15),
		--GlassBlackBorder = Creator:SetColor("White", 0.95),

		GlassWhiteBorder = Creator:SetColor("White", 0),
		GlassBlackBorder = Creator:SetColor("Black", 0.87),

		--SwitchLabelEnabled = Creator:SetColor("White", 0),
		SwitchLabelDisabled = Creator:SetColor(Color3.fromHex("#A4A4AB"), 0),

		Tab = "Panel",

		--
		Placeholder = Creator:SetColor("Foreground", 0.3),
		Placeholder2 = Creator:SetColor(Color3.fromRGB(105, 105, 105), 0),

		--
		Select = "Panel",
		SelectBar = "Background",

		--

		BottomButtonIcon = Creator:SetColor("Icon", 0.3),
		BottomButtonTitle = Creator:SetColor("White", 1),
		BottomButtonHoverIcon = "White",
		BottomButtonHoverTitle = "White",
		BottomButtonHiddenIcon = Creator:SetColor("Icon", 1),

		--
	}
end
