local Types = require(script.Parent.Parent.Parent.Parent.types)

type DialogType = Types.AllElementsTypes<DialogType> & Types.AllElementsType2Group<DialogType> & { [string]: any }

return function(Dialog: DialogType, Window: Types.WindowType, Library: Types.LibraryType, Settings)
	--

	local CachedValues = {}

	-- performance

	Dialog:Label({
		Text = "Performance",
		IsPadding = true,
		TextColor = "SecondaryForeground",
		Weight = "Medium",
	})

	local RefractionsSwitch = Dialog:Switch({
		Title = "Refractions",
		Content = "Enables glass refractions (can be laggy)",
		Value = Window.IsRefraction,
		Flag = "IsRefractions",
		OnSwitch = function(Value)
			--print("S", Value)
			Window.IsRefraction = Value
		end,
	})

	--

	Dialog:Space()

	-- customization

	Dialog:Label({
		Text = "Customization",
		IsPadding = true,
		TextColor = "SecondaryForeground",
		Weight = "Medium",
	})

	local CurrentTheme = Library.Creator.ThemeModule.CurrentTheme
	local Themes = {}
	local ThemesIdk = {}
	local ThemesIdk2 = {}
	local IsSyncingThemeDropdown = false
	local ThemesDropdown

	local function RefreshThemeValues()
		Themes = {}
		ThemesIdk = {}
		ThemesIdk2 = {}

		for Name, Theme in next, Library.Creator.ThemeModule.AllThemes do
			table.insert(Themes, { Title = Theme.Name or Name, Color = Theme.Accent.Color })
			ThemesIdk[Theme.Name or Name] = Name
			ThemesIdk2[Name] = Theme.Name or Name
		end
		CurrentTheme = Library.Creator.ThemeModule.CurrentTheme
	end

	local function SelectCurrentTheme()
		RefreshThemeValues()

		--IsSyncingThemeDropdown = true
		ThemesDropdown:Select(ThemesIdk2[CurrentTheme], true)

		--IsSyncingThemeDropdown = false
	end

	local function RefreshThemeDropdown()
		RefreshThemeValues()

		--IsSyncingThemeDropdown = true
		ThemesDropdown:Refresh(Themes)
		ThemesDropdown:Select(ThemesIdk2[CurrentTheme], true)

		--IsSyncingThemeDropdown = false
	end

	RefreshThemeValues()

	ThemesDropdown = Dialog:Dropdown({
		Title = "Theme",
		Options = Themes :: any,
		Selected = ThemesIdk2[CurrentTheme],
		Flag = "CurrentTheme",
		--IsTween = false,
		MenuColor = "Dropdown2",
		AllowNone = false,
		OnChange = function(Value)
			local ThemeName = ThemesIdk[Value]

			Library.Creator.ThemeModule:SetTheme(ThemeName)
			print("theme setted:", ThemeName, ThemesDropdown and ThemesDropdown.Selected or nil)
		end,
	})

	--

	local UserGroup = Dialog:Group()
	local UserEnabledSwitch = UserGroup:Switch({
		Title = "Show user frame",
		Value = Window.User.Enabled,
		Flag = "IsUserEnabled",
		OnSwitch = function(Value)
			Window.User.Enabled = Value
		end,
	})
	local UserAnonymousSwitch = UserGroup:Switch({
		Title = "Set user anonymous",
		Value = Window.User.Anonymous,
		Flag = "IsUserAnonymous",
		OnSwitch = function(Value)
			Window.User.Anonymous = Value
		end,
	})

	--

	-- onchange

	Window.OnValueChange:Connect(function(K, V)
		if K == "IsRefraction" and V ~= RefractionsSwitch.Value then
			RefractionsSwitch:Set(V)
			--[[elseif K == "User" then
			print("a")]]
		end
	end)
	Window.User.OnValueChange:Connect(function(K, V)
		if K == "Enabled" and V ~= UserEnabledSwitch.Value then
			UserEnabledSwitch:Set(V)
		elseif K == "Anonymous" and V ~= UserAnonymousSwitch.Value then
			UserAnonymousSwitch:Set(V)
		end
	end)

	--auto

	Library.Creator.ThemeModule.OnThemeChange:Connect(function()
		SelectCurrentTheme()
	end)

	Dialog.OnOpen:Connect(function()
		RefreshThemeDropdown()

		CachedValues.IsRefractions = RefractionsSwitch.Value
		CachedValues.CurrentTheme = ThemesDropdown.Selected
	end)

	Settings.OnReset = function()
		RefractionsSwitch:Set(CachedValues.IsRefractions)
		ThemesDropdown:Select(CachedValues.CurrentTheme)
	end
	Settings.OnConfirm = function()
		Settings:Close()
	end
end
