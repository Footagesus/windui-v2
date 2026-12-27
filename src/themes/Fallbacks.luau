local Types = require(script.Parent.Parent.types)

return function(Creator: Types.CreatorType)
	return {
		ShadowHidden = Creator:SetColor("Shadow", 1),
		IndicatorHidden = Creator:SetColor("Indicator", 1),
		IndicatorHover = Creator:SetColor("Indicator", 0.85),
		IndicatorHold = Creator:SetColor("Indicator", 0.4),

		BackgroundTransparent = Creator:SetColor("Background", 1),
		BackgroundHalfTransparent = Creator:SetColor("Background", 0.19),
		PanelHalfTransparent = Creator:SetColor("Panel", 0.19),

		BlackTransparent = Creator:SetColor("Black", 1),

		Icon = "SecondaryForeground",

		Button = "StretchButton2",
		Button2 = "StretchButton",
		Button3 = "Button2",

		Hover2 = Creator:SetColor("Hover", 0.89),
		Hover3 = Creator:SetColor("Hover", 0.97),

		Divider = "Hover2",

		RedTransparent = Creator:SetColor("Red", 1),
		OrangeTransparent = Creator:SetColor("Orange", 1),
		YellowTransparent = Creator:SetColor("Yellow", 1),
		GreenTransparent = Creator:SetColor("Green", 1),
		MintTransparent = Creator:SetColor("Mint", 1),
		TealTransparent = Creator:SetColor("Teal", 1),
		CyanTransparent = Creator:SetColor("Cyan", 1),
		BlueTransparent = Creator:SetColor("Blue", 1),
		IndigoTransparent = Creator:SetColor("Indigo", 1),
		PurpleTransparent = Creator:SetColor("Purple", 1),
		PinkTransparent = Creator:SetColor("Pink", 1),
		BrownTransparent = Creator:SetColor("Brown", 1),

		RedHalfTransparent = Creator:SetColor("Red", 0.92),
		OrangeHalfTransparent = Creator:SetColor("Orange", 0.92),
		YellowHalfTransparent = Creator:SetColor("Yellow", 0.92),
		GreenHalfTransparent = Creator:SetColor("Green", 0.92),
		MintHalfTransparent = Creator:SetColor("Mint", 0.92),
		TealHalfTransparent = Creator:SetColor("Teal", 0.92),
		CyanHalfTransparent = Creator:SetColor("Cyan", 0.92),
		BlueHalfTransparent = Creator:SetColor("Blue", 0.92),
		IndigoHalfTransparent = Creator:SetColor("Indigo", 0.92),
		PurpleHalfTransparent = Creator:SetColor("Purple", 0.92),
		PinkHalfTransparent = Creator:SetColor("Pink", 0.92),
		BrownHalfTransparent = Creator:SetColor("Brown", 0.92),

		RedHalf2Transparent = Creator:SetColor("Red", 0.75),
		OrangeHalf2Transparent = Creator:SetColor("Orange", 0.75),
		YellowHalf2Transparent = Creator:SetColor("Yellow", 0.75),
		GreenHalf2Transparent = Creator:SetColor("Green", 0.75),
		MintHalf2Transparent = Creator:SetColor("Mint", 0.75),
		TealHalf2Transparent = Creator:SetColor("Teal", 0.75),
		CyanHalf2Transparent = Creator:SetColor("Cyan", 0.75),
		BlueHalf2Transparent = Creator:SetColor("Blue", 0.75),
		IndigoHalf2Transparent = Creator:SetColor("Indigo", 0.75),
		PurpleHalf2Transparent = Creator:SetColor("Purple", 0.75),
		PinkHalf2Transparent = Creator:SetColor("Pink", 0.75),
		BrownHalf2Transparent = Creator:SetColor("Brown", 0.75),

		RedHalf3Transparent = Creator:SetColor("Red", 0.5),
		OrangeHalf3Transparent = Creator:SetColor("Orange", 0.5),
		YellowHalf3Transparent = Creator:SetColor("Yellow", 0.5),
		GreenHalf3Transparent = Creator:SetColor("Green", 0.5),
		MintHalf3Transparent = Creator:SetColor("Mint", 0.5),
		TealHalf3Transparent = Creator:SetColor("Teal", 0.5),
		CyanHalf3Transparent = Creator:SetColor("Cyan", 0.5),
		BlueHalf3Transparent = Creator:SetColor("Blue", 0.5),
		IndigoHalf3Transparent = Creator:SetColor("Indigo", 0.5),
		PurpleHalf3Transparent = Creator:SetColor("Purple", 0.5),
		PinkHalf3Transparent = Creator:SetColor("Pink", 0.5),
		BrownHalf3Transparent = Creator:SetColor("Brown", 0.5),

		RedHalf4Transparent = Creator:SetColor("Red", 0.25),
		OrangeHalf4Transparent = Creator:SetColor("Orange", 0.25),
		YellowHalf4Transparent = Creator:SetColor("Yellow", 0.25),
		GreenHalf4Transparent = Creator:SetColor("Green", 0.25),
		MintHalf4Transparent = Creator:SetColor("Mint", 0.25),
		TealHalf4Transparent = Creator:SetColor("Teal", 0.25),
		CyanHalf4Transparent = Creator:SetColor("Cyan", 0.25),
		BlueHalf4Transparent = Creator:SetColor("Blue", 0.25),
		IndigoHalf4Transparent = Creator:SetColor("Indigo", 0.25),
		PurpleHalf4Transparent = Creator:SetColor("Purple", 0.25),
		PinkHalf4Transparent = Creator:SetColor("Pink", 0.25),
		BrownHalf4Transparent = Creator:SetColor("Brown", 0.25),

		Placeholder = Creator:SetColor("Foreground", 0.3),
		Placeholder2 = Creator:SetColor(Color3.fromRGB(180, 180, 180), 0),

		Tab = "Hover",
		TabForeground = Creator:SetColor("Hover", 0),
		TabIcon = "Icon",
		TabTitle = "TabForeground",
		TabHidden = Creator:SetColor("Tab", 1),
		TabHiddenForeground = Creator:SetColor("TabForeground", 0.45),
		TabHiddenIcon = "Icon",
		TabHiddenTitle = "TabHiddenForeground",
		TabHover = Creator:SetColor("Hover", 0.97),
		TabHoverForeground = Creator:SetColor("Hover", 0.35),
		TabHoverIcon = "Icon",
		TabHoverTitle = "TabHoverForeground",

		HeaderGradient = Creator:SetGradient({
			[0] = { Color = "White" },
			[1] = { Color = "White" },
		}, {
			[0] = 1,
			[1] = 0,
		}),

		HeaderHalfGradient = Creator:SetGradient({ -- 2:1
			[0] = { Color = "White" },
			[0.5] = { Color = "White" },
			[1] = { Color = "White" },
		}, {
			[0] = 1,
			[0.5] = 1,
			[0.75] = 0.4,
			[1] = 0.1,
		}),

		HeaderHalfGradient2 = Creator:SetGradient({ -- 2:1
			[0] = { Color = "White" },
			[0.5] = { Color = "White" },
			[1] = { Color = "White" },
		}, {
			[0] = 1,
			[0.5] = 1,
			[0.75] = 0.45,
			[0.91] = 0,
			[1] = 0,
		}),

		HeaderHalfHalfHalfGradient = Creator:SetGradient({ -- 4:1
			[0] = { Color = "White" },
			[0.5] = { Color = "White" },
			[1] = { Color = "White" },
		}, {
			[0] = 1,
			[0.75] = 1,
			[0.875] = 0.4,
			[0.9375] = 0,
			[1] = 0,
		}),

		WindowTitle = "Foreground",
		WindowIcon = "TertiaryForeground",

		GlassWhiteBorder = Creator:SetColor("White", 0.85),
		GlassBlackBorder = Creator:SetColor("Black", 1 - 0.3),

		GlassBlackBorderTransparent = Creator:SetColor("GlassBlackBorder", 1),
		GlassWhiteBorderTransparent = Creator:SetColor("GlassWhiteBorder", 1),

		ElementForeground = Creator:SetColor("Foreground", 0),
		ElementTitle = "ElementForeground",
		ElementContent = Creator:SetColor("ElementForeground", 0.4),

		Element2 = "Element",

		SwitchEnabled = Creator:SetColor("Green", 0),
		SwitchDisabled = Creator:SetColor("Tertiary", 0),
		SwitchBarEnabled = Creator:SetColor("White", 0),
		SwitchBarDisabled = Creator:SetColor("White", 0),

		SwitchLabelEnabled = Creator:SetColor("White", 0),
		SwitchLabelDisabled = Creator:SetColor("White", 0.5),

		SwitchShadow = "StretchButtonShadow",
		SwitchShadowHidden = Creator:SetColor("SwitchShadow", 1),

		CheckboxEnabled = "Primary",
		CheckboxEnabledHidden = Creator:SetColor("CheckboxEnabled", 1),
		CheckboxDisabled = "SwitchDisabled",
		CheckboxIconEnabled = Creator:SetColor("PrimaryForeground", 0),
		CheckboxIconDisabled = Creator:SetColor("CheckboxIconEnabled", 1),

		SliderAccent = Creator:SetColor("Blue", 0),
		SliderSecondary = Creator:SetColor("Tertiary", 0),
		SliderBar = Creator:SetColor("White", 0),
		SliderDots = Creator:SetColor("Hover", 0.8),

		TagAccent = Creator:SetColor("Blue", 0),
		TagForeground = Creator:SetColor("Foreground", 0),
		TagTitle = "TagForeground",
		TagIcon = "Icon",

		StretchButton = Creator:SetColor(Color3.fromHex("#2a2a2a"), 0.25),
		StretchButton2 = Creator:SetColor("Hover", 0.92),

		StretchButtonForeground = Creator:SetColor("Hover", 0.18),
		StretchButtonIcon = "StretchButtonForeground",
		StretchButtonShadow = Creator:SetColor(Color3.fromHex("#f7f7ff"), 0.97),

		KeySystemForeground = "Foreground",
		KeySystemTitle = Creator:SetColor("KeySystemForeground", 0),
		KeySystemAuthor = Creator:SetColor("KeySystemForeground", 0.3),
		KeySystemContent = Creator:SetColor("KeySystemForeground", 0.11),

		Dialog = "Background",
		DialogForeground = "Foreground",
		DialogTitle = Creator:SetColor("DialogForeground", 0),
		DialogContent = Creator:SetColor("DialogForeground", 0.3),

		Select = "Hover",
		SelectForeground = Creator:SetColor("Hover", 0.45),
		SelectIcon = "Icon",
		SelectTitle = "SelectForeground",
		SelectBar = Creator:SetColor("Hover", 0.91),

		Notification = "BackgroundHalfTransparent",
		--NotificationForeground = Creator:SetColor("Hover", 0.18),
		NotificationIcon = Creator:SetColor("Icon", 0.2),
		NotificationDuration = Creator:SetColor("Hover", 0.2),
		NotificationTitle = Creator:SetColor("Hover", 0.05),
		NotificationContent = Creator:SetColor("Hover", 0.3),

		Dropdown = "BackgroundHalfTransparent",
		Dropdown2 = "PanelHalfTransparent",
		DropdownHidden = Creator:SetColor("Background", 1),

		DropdownOption = Creator:SetColor("Hover", 1),
		DropdownOptionHover = Creator:SetColor("Hover", 0.96),
		DropdownOptionIcon = Creator:SetColor("Foreground", 0.4),
		DropdownOptionCheckmarkIcon = Creator:SetColor("Foreground", 1),
		DropdownOptionTitle = Creator:SetColor("Foreground", 0.25),
		DropdownOptionContent = Creator:SetColor("Foreground", 0.4),
		DropdownOptionSelected = Creator:SetColor("Hover", 0.92),
		DropdownOptionIconSelected = Creator:SetColor("Foreground", 0.3),
		DropdownOptionTitleSelected = "Foreground",
		DropdownOptionContentSelected = Creator:SetColor("Foreground", 0.3),
		DropdownOptionCheckmarkIconSelected = Creator:SetColor("Foreground", 0.2),

		Code = "Element",
		CodeTitle = "ElementTitle",

		--- island
		IslandTransparent = Creator:SetColor("Island", 1),
		IslandStrokeTransparent = Creator:SetColor("IslandStroke", 1),
		IslandShadowTransparent = Creator:SetColor("IslandShadow", 1),
		IslandSmallTitle = "IslandForeground",
		IslandSmallIcon = "Icon",

		--Island_Button = Creator:SetColor(Color3.fromHex("#f7f7ff"), 0.89),
		--Island_Button2 = Creator:SetColor(Color3.fromHex("#f7f7ff"), 0.92),
		--IslandForeground = Creator:SetColor(Color3.fromHex("#f7f7ff"), 0),

		--
		SearchBar = "Background",
		SearchBarPlaceholder = "Placeholder2",
		SearchBarForeground = "Foreground",

		--

		Tooltip = "Background",
		TooltipForeground = "Foreground",
		TooltipTitle = "TooltipForeground",

		--

		BottomButtonIcon = Creator:SetColor("Icon", 0.3),
		BottomButtonTitle = Creator:SetColor("Foreground", 1),
		BottomButtonHoverIcon = "Icon",
		BottomButtonHoverTitle = "Foreground",
		BottomButtonHiddenIcon = Creator:SetColor("Icon", 1),

		BottomBar = "BackgroundHalfTransparent",

		--

		UserFrameHover = "Hover",

		UserFrame = Creator:SetColor("Hover", 1),
		--UserIcon = "Hover",
		UserIcon = "Panel",
		UserFrameTitle = "Foreground",
		UserFrameContent = Creator:SetColor("Foreground", 0.3),
	}
end
