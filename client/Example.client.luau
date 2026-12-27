-- studio

local WindUI
local IsExploit = writefile and true or false

if IsExploit then
	local WindUILoader =
		loadstring(game:HttpGet("https://github.com/Footagesus/windui-v2/releases/latest/download/main.luau"))
	if WindUILoader then
		WindUI = WindUILoader()
	end
else
	local ReplicatedStorage = game.ReplicatedStorage
	local Types = require(ReplicatedStorage.WindUI.types)

	WindUI = require(ReplicatedStorage.WindUI) :: Types.LibraryType
end

local Players = WindUI.Creator.Services.Players
--

local IsKeySystemValid = false

WindUI:KeySystem({
	Icon = "solar:notebook-minimalistic-bold",
	Title = "WindUI V2",
	Author = "Key system",
	Body = "Key system preview. \n\nKey: 1234",
	GetKey = "text-or-url-to-copy",
	--Radius = 18,
	Thumbnail = {
		Enabled = true,
		Image = "rbxassetid://83586272272791",
		--Side = "Right",
	},
	OnKey = function(Key)
		if Key == "1234" then
			IsKeySystemValid = true
			return true
		end

		return false
	end,
})

repeat
	task.wait()
until IsKeySystemValid == true

--

--types

local Window: Types.WindowType

--
--local Window
Window = WindUI:Window({
	Title = "WindUI",
	Author = "V2",
	Icon = "solar:notebook-minimalistic-bold",
	IconColor = "Primary",

	--SidebarOnlyIcon = true,

	--IsRefraction = true,

	IsSearchBar = true,
	IsSidebarToggle = true,

	--IsFlat = true,

	Config = {
		AutoLoad = true,
		AutoSave = true,
		Path = "examplehub/configfile_example", -- [executor]/examplehub/configfile_example.json ( automatically converts to .json)
	},
})

Window.Title = "aaa"
Window.Config.Path = "aaaefbweijohbjhjok"

--[[
Window2 = WindUI:Window({
	Title = "Window 2",

	IsSearchBar = true,
	IsSidebarToggle = true,

	--IsFlat = true,

	Config = {
		AutoLoad = false,
		AutoSave = true,
		Path = "examplehub/configfile_example2", -- [executor]/examplehub/configfile_example.json ( automatically converts to .json)
	},
})
	]]

Window:Open()
--Window2:Open()

--[[

local WelcomeDialog
WelcomeDialog = Window:Dialog({
	Icon = "solar:confetti-bold",
	Title = "Welcome to WindUI V2",
	Content = "In this version, I rewrote everything from scratch and made the interface more pleasant for both PC and mobile.",
	IconColor = "Blue",
	ActionsDirection = "Vertical",
	Actions = {
		{
			Title = "Let's explore!",
			AccentColor = "Blue",
			IsTitleBold = true,
			OnClick = function()
				WelcomeDialog:Close(true)
			end,
		},
	},
})

]]
--[[

local Notification
Notification = WindUI:Notification({
	Icon = "solar:notebook-minimalistic-bold",
	Title = "Notification",
	Content = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Morbi ullamcorper sagittis leo at vulputate. Morbi accumsan scelerisque magna dignissim suscipit.",

	IconColor = "Indigo",

	Actions = {
		{
			Title = "Button",
			--AccentColor = "",
			OnClick = function()
				Notification:Hide()
			end,
		},
		{
			Title = "Button",
			AccentColor = "Indigo",
			OnClick = function()
				Notification:Hide()
			end,
		},
	},
})

WindUI:Notification({
	Icon = "solar:notebook-minimalistic-bold",
	Title = "Notification",
	Content = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. ",

	IconColor = "Indigo",
	DurationColor = "Indigo",

	Duration = 11,
})
WindUI:Notification({
	Icon = "solar:notebook-minimalistic-bold",
	Title = "Notification",
	Content = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. ",

	IconColor = "Red",
	DurationColor = "Red",

	Duration = 12,
})
WindUI:Notification({
	Icon = "solar:notebook-minimalistic-bold",
	Title = "Notification",
	Content = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. ",

	IconColor = "Yellow",
	DurationColor = "Yellow",

	Duration = 13,
})

ExampleNotification1 = WindUI:Notification({
	Icon = "lucide:smile",
	Title = "BLa blab blaaaaa",
	Content = "femfwfwmefmwegnweinraugjvaigeknrgkiaenr ",

	IconColor = "Green",
	DurationColor = "Green",

	--Duration = 13,

	Actions = {
		{
			Title = "wfwfw",
			AccentColor = "Red",
			OnClick = function(CurrentNotification)
				CurrentNotification:Hide()
			end,
		},
		{
			Title = "wfwwf",
			AccentColor = "Yellow",
			TitleColor = "Black",
			OnClick = function(CurrentNotification)
				CurrentNotification:Hide()
			end,
		},
		{
			Title = "gwgw",
			AccentColor = "Green",
			OnClick = function(CurrentNotification)
				CurrentNotification:Hide()
			end,
		},
	},
})

]]

Window:Tag({
	Title = "V2",
	AccentColor = "Primary",
	TitleColor = "PrimaryForeground",
})

Window:BottomButton({
	Title = "Custom",
	Icon = "lucide:bird",
})
Window:BottomButton({
	Title = "Reload",
	Icon = "lucide:refresh-ccw",
})

local function CreateCustomTab(Props)
	return Window:Tab({
		Icon = Props.Icon,
		Title = Props.Title,

		IconColor = "TertiaryForeground",
		--AccentColor = "PrimaryTransparent",
		SelectedIconColor = "Primary",
		SelectedTitleColor = "Foreground",
		--SelectedAccentColor = "Primary",
	})
end

local Tabs = {
	AboutTab = CreateCustomTab({ Icon = "solar:document-text-bold", Title = "About" }),
	GeneralTab = CreateCustomTab({ Icon = "solar:stars-bold", Title = "General" }),
	SettingsTab = CreateCustomTab({ Icon = "lucide:cog", Title = "Settings" }),
	IslandTab = CreateCustomTab({ Icon = "lucide:circle", Title = "Island" }),
	DialogTab = CreateCustomTab({ Icon = "solar:notebook-square-bold", Title = "Dialog" }),
	ExampleTab = CreateCustomTab({ Icon = "lucide:pyramid", Title = "Example" }),
	Test1Tab = CreateCustomTab({ Title = "Test" }),
	Test2Tab = CreateCustomTab({ Title = "Test" }),
	Test3Tab = CreateCustomTab({ Title = "Test" }),
	Test4Tab = CreateCustomTab({ Title = "Test" }),
	Test5Tab = CreateCustomTab({ Title = "Test" }),
	Test6Tab = CreateCustomTab({ Title = "Test" }),
	Test7Tab = CreateCustomTab({ Title = "Test" }),
}

-- about
Tabs.AboutTab:Image({
	--Image = "rbxassetid://83586272272791",
	Image = WindUI:LoadAsset(
		"https://img.magnific.com/free-photo/view-old-tree-lake-with-snow-covered-mountains-cloudy-day_181624-28954.jpg?semt=ais_hybrid&w=740&q=80"
	),
	Height = 96,
	ScaleType = "Crop",
	IsStroke = true,
})

Tabs.AboutTab:Space({ Height = 4 })

Tabs.AboutTab:Label({
	Text = "Welcome to WindUI V2!",
	TextSize = 21,
	Weight = "SemiBold",
	IsPadding = true,
})
Tabs.AboutTab:Label({
	Text = "In this version, I rewrote everything from scratch and made the interface more pleasant for both PC and mobile.",
	--TextSize = 18,
	--Weight = "SemiBold",
	TextColor = "SecondaryForeground",
	IsPadding = true,
})

Tabs.AboutTab:Space({ Height = 4 })

local HStack = Tabs.AboutTab:HStack()
local HGroup = Tabs.AboutTab:Group({ Direction = "Horizontal" })

HStack:Label({
	Text = "Switch",
	TextSize = 14,
	Weight = "SemiBold",
	TextColor = "SecondaryForeground",
	IsPadding = true,
})

HGroup:Switch({
	Title = "Switch",
	IsLabel = true,
})

HStack:Label({
	Text = "Colorpicker",
	TextSize = 14,
	Weight = "SemiBold",
	TextColor = "SecondaryForeground",
	IsPadding = true,
})

HGroup:Colorpicker({
	Title = "Color",
})

HStack:Label({
	Text = "Slider",
	TextSize = 14,
	Weight = "SemiBold",
	TextColor = "SecondaryForeground",
	IsPadding = true,
})

local SliderTest = HGroup:Slider({
	FullWidth = true,
	IsLabel = false,
	IsLabelOnBar = true,
	IsTooltip = true,

	TooltipAccentColor = "Blue",
	TooltipTitleColor = "White",
})

Tabs.AboutTab:Code({
	Code = [[local a = 12
local b = 24

print(a+b)]],
})

Tabs.AboutTab:Code({
	Title = "Pisun.luau",
	MaxHeight = 200,
	Code = [[local Window
Window = WindUI:Window({
	Title = "WindUI",

	IsSearchBar = true,
	IsSidebarToggle = true,

	--IsFlat = true,

	Config = {
		AutoLoad = false,
		AutoSave = true,
		Path = "examplehub/configfile_example", 
	},
})
	
local RandomSlopCode = "Lorem ipsum"

print(RandomSlopCode)

print("a")
print("a")
print("a")
print("a")
print("a")
print("a")
print("a")
]],
})

--[[Tabs.SettingsTab:Tag({
	Title = "",
})]]

local AccordionExample = Tabs.AboutTab:Accordion({
	Icon = "solar:backpack-bold-duotone",
	Title = "afaefaefa",
	IsPadding = true,
	--Content = "afaefaefa",
})

AccordionExample:Slider({
	FullWidth = true,
	IsLabel = false,
	IsLabelOnBar = not Window.IsFlat,
	AccentColor = "Indigo",
	IsTooltip = true,
	TooltipAccentColor = "Indigo",
	TooltipTitleColor = "White",
})
AccordionExample:Switch({
	Title = "Aefsgrdg",
	EnabledAccentColor = "Indigo",
})

--AccordionExample:Open()

--

Tabs.AboutTab:Image({
	Image = "rbxassetid://83586272272791",
	--Height = 128,
	Radius = 0,
	AspectRatio = 16 / 9,
	IsStroke = true,
	ScaleType = "Crop",
})

local NumberTag = Tabs.SettingsTab:Tag({
	Title = "1+",
	AccentColor = "Tertiary",
	TitleColor = "White",
})

Tabs.SettingsTab.OnSelect:Connect(function(IsCurrent)
	NumberTag:SetAccentColor(IsCurrent and "Primary" or "Tertiary")
	--NumberTag:SetTitleColor(IsCurrent and "Black" or "White")
end)

--[[
for I = 1, 100 do
	Tabs.AboutTab:Progress({
		Title = "Progress Bar example",

		Min = 0,
		Max = 100,
		Value = I,
	})
end
]]

-- general tab
local InfoGroup = Tabs.GeneralTab:Group()

InfoGroup:Paragraph({
	Title = "Welcome to WindUI V2!",
	--Content = "",
})
InfoGroup:Paragraph({
	Title = "This is Example of Paragraph element",
	Content = "This is Example of Paragraph element",
})

local SomeGroup = Tabs.GeneralTab:Group()

local ExampleSwitch
ExampleSwitch = SomeGroup:Switch({
	--Icon = "solar:bell-bold",

	Title = "Switch Element",
	--Content = "",

	Flag = "FlagToggleExample",

	EnabledAccentColor = "Red",

	Value = false,

	OnSwitch = function(Value)
		ExampleSwitch:SetIcon(Value and "solar:bell-bold" or nil)
	end,
})

SomeGroup:ButtonGroup({
	Title = "Button element",
	--Content = "Multi Buttons!",
	Actions = {
		{
			Icon = "lucide:check",
			Title = "Accept",
			AccentColor = "Green",
			TitleColor = "White",
			IconColor = "White",
			OnClick = function()
				print("Clicked 'Accept'")

				Window.Flags.FlagToggleExample = true
			end,
		},
		{
			Title = "Cancel",
			AccentColor = "Red",
			TitleColor = "White",
			IconColor = "White",
			OnClick = function()
				print("Clicked 'Cancel'")

				Window.Flags.FlagToggleExample = false
			end,
		},
	},
})

SomeGroup:ButtonGroup({
	Title = "Create notification",
	--Content = "Multi Buttons!",
	Actions = {
		{
			Title = "only title",
			AccentColor = "Button",
			OnClick = function()
				WindUI:Notification({
					Title = "notification example",
					Duration = 10,
					DurationColor = "Red",
				})
			end,
		},
		{
			Title = "with icon",
			AccentColor = "Button",
			OnClick = function()
				WindUI:Notification({
					Icon = "solar:bell-bold",
					Title = "notification example",
					Duration = 10,
					IconColor = "Red",
					DurationColor = "Red",
				})
			end,
		},
		{
			Title = "with content and buttons",
			AccentColor = "Button",
			OnClick = function()
				WindUI:Notification({
					Icon = "solar:bell-bold",
					Title = "notification example",
					Content = "ofaejsnhiadjofesaodajowefhswijidwjofeshrgefjijcaonsvhb",
					--Duration = 10,
					IconColor = "Blue",
					DurationColor = "Blue",
					CanClose = false,
					Actions = {
						{
							Title = "BlaBla!",
							AccentColor = "Button",
							OnClick = function(CurrentNotification)
								CurrentNotification:Hide()
							end,
						},
						{
							Title = "BlaBla!",
							AccentColor = "Blue",
							TitleColor = "White",
							OnClick = function(CurrentNotification)
								CurrentNotification:Hide()
							end,
						},
					},
				})
			end,
		},
	},
})

local SlidersGroup = Tabs.GeneralTab:Group()

SlidersGroup:Slider({
	Title = "Slider",
	--Content = `Default Thickness ({math.round(6 * WindUI.Creator.GlobalScale)})`,

	Min = 1,
	Max = 5,
	Value = 2,
})

SlidersGroup:Slider({
	Title = "Slider",
	--Content = "Thickness 10",

	Min = 1,
	Max = 2,
	Value = 2,
	Step = 0.1,

	Thickness = 10,

	AccentColor = "Red",
	--[[
	OnChange = function(Value)
		print("Changed:", Value)
	end,
	]]
})

SlidersGroup:Slider({
	Title = "Slider",
	Content = "Thickness 24",

	Min = 1,
	Max = 10,
	Value = 2,

	Thickness = 24,

	AccentColor = "Yellow",
	--[[
	OnChange = function(Value)
		print("Changed:", Value)
	end,
	]]
})

SlidersGroup:Slider({
	Title = "Slider",
	--Content = "Thickness 30",

	Min = 0,
	Max = 120,
	Value = 100,

	Thickness = 30,

	AccentColor = "Green",
	--[[
	OnChange = function(Value)
		print("Changed:", Value)
	end,
	]]
})

Tabs.GeneralTab:Progress({
	Title = "Progress Bar example",
	Content = "from 0 to 100; value 50",

	Min = 0,
	Max = 100,
	Value = 50,
})

Tabs.GeneralTab:Progress({
	Title = "Progress Bar example 2",
	Content = "from 0 to 100; value 50; Thickness 14; AccentColor Green",

	Min = 0,
	Max = 100,
	Value = 50,

	Thickness = 14,
	AccentColor = "Green",
})

---

---
Tabs.SettingsTab:Space({ Height = 12 })

Tabs.SettingsTab:Label({
	Text = "Silent Mode",
	TextSize = 16,
	Weight = "Medium",
	TextColor = "SecondaryForeground",
	IsPadding = true,
})

Tabs.SettingsTab:Switch({
	Title = "Silent mode",
	--Content = "* will not play ringtones, alerts, and system sounds. * will still play alarms, timers, music, and audio from videos.",
	EnabledAccentColor = "Red",
	Icon = "sfsymbols:bellSlashFill",
	IconSize = 23,
	IconColor = "Red",
})

Tabs.SettingsTab:Label({
	Text = "* will not play ringtones, alerts, and system sounds. * will still play alarms, timers, music, and audio from videos.",
	TextSize = 13,
	Weight = "Regular",
	TextColor = "TertiaryForeground",
	IsPadding = true,
})
Tabs.SettingsTab:Space({ Height = 6 })

Tabs.SettingsTab:Colorpicker({
	Icon = "solar:paint-roller-bold",
	Title = "Colorcpieer examlel",
	Content = "eeaeeafdfdfvfdbadii",

	Flag = "Colorpiriririeeek",

	Color = WindUI.Creator.ThemeModule:GetProperty("Pink").Color,

	IsTransparent = true,
	Transparency = 0.1,
})

Tabs.SettingsTab:Input({
	Title = "BlaBlaBla!",
	InputIcon = "solar:key-minimalistic-bold",
	Value = "Key Pisun!",

	Flag = "idk1111input",

	StrokeColor = "Red",

	OnChange = function(Value)
		print(Value)
	end,
})

local DropdownAAA = Tabs.SettingsTab:Dropdown({
	Title = "EE",
	Content = "EE",

	Advanced = true,

	ButtonTitle = "Dropdown Example",

	Options = {
		{
			Title = "New File",
			Content = "Create a new file",
			Icon = "solar:file-text-bold",
			OnClick = function(CurrentDropdown)
				print("Clicked dropdown option: new file")
				CurrentDropdown:Close()
			end,
		},
		{
			Title = "Open file",
			Content = "Open an existing file",
			Icon = "solar:folder-bold",
			OnClick = function(CurrentDropdown)
				print("Clicked dropdown option: open file")
				CurrentDropdown:Close()
			end,
		},
		{
			Title = "Save file",
			Content = "Save the current file",
			Icon = "solar:diskette-bold",
			OnClick = function(CurrentDropdown)
				print("Clicked dropdown option: save file")
				CurrentDropdown:Close()
			end,
		},
		{
			Title = "Delete file",
			Content = "Move to trash",
			Icon = "solar:trash-bin-trash-bold",
			IconColor = "Red",
			SelectedIconColor = "Red",

			OnClick = function(CurrentDropdown)
				print("Clicked dropdown option: delete file")
				CurrentDropdown:Close()
			end,
		},
	},
	--Selected = "Optio",
})

--DropdownAAA:SetIcon("lucide:bird")

local ExampleOptions = {}
for I = 1, 100 do
	table.insert(ExampleOptions, "Option " .. I)
end

local DropdownTest1 = Tabs.SettingsTab:Dropdown({
	Title = "EE2",
	--Content = "EE",

	Options = ExampleOptions,
	--AllowNone = false,
	--Selected = "aaa",

	Flag = "idk1111dropdown",

	IsMulti = true,
	OnChange = function(Value)
		print(Value)
	end,
})

DropdownTest1:Select({ "Option 2", "Option 3" })
--DropdownTest1:Select("Option 3")

Tabs.SettingsTab:ButtonGroup({
	Title = "aa",
	Actions = {
		{
			Title = "Aaaaa",
			OnClick = function()
				DropdownTest1:Refresh({ "ee", "afnak", "Option 3" })
			end,
		},
	},
})

local Themes = {}

for Name, Theme in next, WindUI.Creator.ThemeModule.AllThemes do
	table.insert(Themes, {
		Title = Name,
		TitleColor = Theme.Foreground.Color,
		AccentColor = Theme.Accent.Color,
		OnClick = function()
			WindUI.Creator.ThemeModule:SetTheme(Name)
		end,
	})
end

Tabs.SettingsTab:ButtonGroup({
	Title = "Theme",

	Actions = Themes,
})
--[[
local Character = Players.LocalPlayer.Character or Players.LocalPlayer.CharacterAdded:Wait()
Character.Archivable = true

local CharacterClone = Character:Clone()
CharacterClone.Archivable = false
]]

Tabs.SettingsTab:Viewport({
	Object = Instance.new("Part"),
	--Object = CharacterClone,
	Interactive = true,
})

--

Tabs.IslandTab:ButtonGroup({
	Title = "Add Activity",
	Content = "Activity examples",
	Actions = {
		{
			Title = "Add Timer",
			Icon = "sfsymbols:alarmFill",
			AccentColor = "Orange",
			TitleColor = "Black",
			IconColor = "Black",
			OnClick = function()
				local AddTime = os.time() + (10 * 60)

				local IsPaused = false
				local PausedRemaining = 0

				local TimeActivity
				local BigTitleLabel
				local BigTimerLabel

				local TimerConn

				local function FormatTimer(Seconds: number)
					local Remaining = math.max(0, Seconds)
					local Minutes = math.floor(Remaining / 60)
					local SecondsLeft = Remaining % 60

					return string.format("%02d:%02d", Minutes, SecondsLeft)
				end

				local function GetRemaining()
					if IsPaused then
						return PausedRemaining
					end
					return math.max(0, AddTime - os.time())
				end

				local function UpdateTimer()
					local Remaining = GetRemaining()
					local TimerText = FormatTimer(Remaining)

					TimeActivity.SmallRightTitle = TimerText
					TimeActivity.SmallTitle = TimerText

					if TimeActivity.SmallRightTitleObject then
						TimeActivity.SmallRightTitleObject.Text = TimerText
					end
					if TimeActivity.SmallTitleObject then
						TimeActivity.SmallTitleObject.Text = TimerText
					end
					if BigTimerLabel then
						BigTimerLabel.Text = TimerText
					end

					if TimerText == "00:00" and not IsPaused then
						task.spawn(function()
							task.wait(1)

							if not TimeActivity.Hidden then
								TimeActivity:Hide(true)
							end
						end)
					end
				end

				TimeActivity = WindUI.Island:Activity({
					SmallIcon = "sfsymbols:alarmFill",
					SmallIconSize = 22,
					SmallIconColor = "Orange",

					SmallTitle = "00:00",
					SmallTitleColor = "Orange",

					SmallRightTitle = "00:00",
					SmallRightTitleColor = "Orange",

					SmallLeftIcon = "sfsymbols:alarmFill",
					SmallLeftIconColor = "Orange",
					SmallLeftIconSize = 22,

					StrokeColor = "OrangeHalfTransparent",

					--big

					OpenBigOnHold = true,

					BigSize = Vector2.new(320, 66),
					BigRight = {
						WindUI.Island.Templates:Title({
							Title = "Timer",
							Content = "00:00",

							TitleColor = "Orange",
							ContentColor = "Orange",

							TitleDirection = "Horizontal",

							TitleSize = 15,
							TitleWeight = "Medium",

							ContentSize = 66 - 12 - 12,
							ContentWeight = "Regular",

							HorizontalAlignment = "Right",
							VerticalAlignment = "Bottom",

							TitlePaddingX = 18,

							OnFrame = function(Frame)
								BigTitleLabel = Frame.Title.Title
								BigTimerLabel = Frame.Title.Content
							end,
						}),
					},
					BigLeft = {
						WindUI.Island.Templates:Buttons({
							Alignment = "Left",
							Actions = {
								{
									Icon = "sfsymbols:pauseFill",
									AccentColor = "OrangeHalf2Transparent",
									IconColor = "Orange",
									IconSize = 31,

									OnClick = function(SelfButton)
										IsPaused = not IsPaused

										if IsPaused then
											PausedRemaining = math.max(0, AddTime - os.time())

											if BigTitleLabel then
												BigTitleLabel.Text = "Paused"
											end
										else
											AddTime = os.time() + PausedRemaining
											if BigTitleLabel then
												BigTitleLabel.Text = "Timer"
											end
										end

										SelfButton:SetIcon(
											not IsPaused and "sfsymbols:pauseFill" or "sfsymbols:playFill"
										)
									end,
								},
								{
									Icon = "sfsymbols:xmark",
									--AccentColor = "Island_Button",
									IconColor = "Foreground",
									IconSize = 28,
									OnClick = function()
										TimerConn:Disconnect()

										TimeActivity:Hide(true)
									end,
								},
							},
						}),
					},

					OnClick = function()
						--TimeActivity:Hide(true)
						TimeActivity:ShowAsBig()
					end,
				})

				UpdateTimer()
				TimerConn = WindUI.Creator.Services.RunService.Heartbeat:Connect(function(DeltaTime: number)
					task.wait(0.1)
					UpdateTimer()
				end)
			end,
		},
		{
			Title = "Example",
			AccentColor = "Blue",

			OnClick = function()
				local ExampleActivity
				ExampleActivity = WindUI.Island:Activity({
					SmallTitle = "Example",
					SmallTitleColor = "Blue",

					SmallRightTitle = "Example",
					SmallRightTitleColor = "Blue",

					SmallLeftIcon = "sfsymbols:tramFill",
					SmallLeftIconColor = "Blue",
					SmallLeftIconSize = 22,

					OpenBigOnHold = true,

					StrokeColor = "BlueHalfTransparent",

					--BigSize = Vector2.new(320, 66+),
					BigLeft = {
						WindUI.Island.Templates:Title({
							Title = "Blue Example",
							TitlePaddingX = 21,
							TitleSize = 24,
							TitleWeight = "Medium",
						}),
					},
					BigRight = {
						WindUI.Island.Templates:Title({
							Icon = "solar:verified-check-bold",
							IconColor = "Blue",
							HorizontalAlignment = "Right",
						}),
					},
					BigFooter = {
						WindUI.Island.Templates:Buttons({
							Alignment = "Center",
							Filled = true,
							Actions = {
								{
									Title = "Close",
									--AccentColor = "Button2",

									OnClick = function()
										ExampleActivity:HideBig()
									end,
								},
								{
									Title = "Just button",
									AccentColor = "Blue",

									OnClick = function() end,
								},
							},
						}),
					},

					OnClick = function(self)
						self:Hide(true)
					end,
				})
			end,
		},
		{
			Title = "Example2",
			AccentColor = "Green",
			OnClick = function()
				WindUI.Island:Activity({
					SmallIcon = "solar:earth-bold",
					SmallIconSize = 22,
					SmallIconColor = "Green",

					--SmallTitle = "Example 2",
					--SmallTitleColor = "Green",

					SmallLeftTitle = "Example 2 Bla Bla Bla",
					--SmallLeftTitleColor = "", -- default white color

					SmallRightIcon = "solar:earth-bold",
					SmallRightIconColor = "Green",
					SmallRightIconSize = 22,

					StrokeColor = "GreenHalfTransparent",

					OpenBigOnHold = true,

					BigSize = Vector2.new(400, 500),

					OnClick = function(self)
						self:Hide(true)
					end,
				})
			end,
		},
	},
})

--

Tabs.DialogTab:ButtonGroup({
	Title = "Dialog example",
	Actions = {
		{
			Title = "Welcome",
			AccentColor = "Blue",
			TitleColor = "White",

			OnClick = function()
				Window
					:Dialog({
						Icon = "solar:confetti-bold",
						Title = "Welcome to WindUI V2",
						Content = "In this version, I rewrote everything from scratch and made the interface more pleasant for both PC and mobile.",
						IconColor = "Blue",
						ActionsDirection = "Vertical",
						Actions = {
							{
								Title = "Let's explore!",
								AccentColor = "Blue",
								TitleColor = "White",
								IsTitleBold = true,
								OnClick = function(SelfDialog)
									SelfDialog:Close(true)
								end,
							},
						},
					})
					:Open()
			end,
		},
		{
			Title = "Example",
			AccentColor = "Red",
			TitleColor = "White",

			OnClick = function()
				Window
					:Dialog({
						Icon = "solar:confetti-bold",
						Title = "Lorem Ipsum",
						Content = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Donec nunc leo, molestie nec ex non, finibus finibus nibh. Praesent nec ante sit amet augue sodales fringilla eget id ipsum.",
						IconColor = "Red",
						ActionsDirection = "Horizontal",
						Actions = {
							{
								Title = "eh",
								--AccentColor = "Red",
								IsTitleBold = false,
								OnClick = function(SelfDialog)
									SelfDialog:Close(true)
								end,
							},
							{
								Title = "Ok",
								AccentColor = "Red",
								TitleColor = "White",
								IsTitleBold = true,
								OnClick = function(SelfDialog)
									SelfDialog:Close(true)
								end,
							},
						},
					})
					:Open()
			end,
		},
	},
})

-- example

Tabs.ExampleTab:Switch({
	Title = "Switch element",
	Value = true,
})

Tabs.ExampleTab:Slider({
	Title = "With AutoSensivity",
	Min = 0,
	Max = 1000,
	Value = 50,
	--Step = 2,
	IsTooltip = true,
	IsTooltipOnBottom = true,
	IsLabel = false,
	IsLabelOnBar = true,
	AccentColor = "Primary",
	TooltipAccentColor = "Primary",
	TooltipTitleColor = "PrimaryForeground",
})

Tabs.ExampleTab:Slider({
	Title = "No AutoSensitivity",
	AutoSensitivity = false,
	Min = 0,
	Max = 1000,
	Value = 50,
	--Step = 2,
	IsTooltip = true,
	IsTooltipOnBottom = false,
	IsLabel = false,
	IsLabelOnBar = true,
	AccentColor = "Primary",
	TooltipAccentColor = "Primary",
	TooltipTitleColor = "PrimaryForeground",
})

Tabs.ExampleTab:Slider({
	Title = "Thickness",
	AutoSensitivity = false,
	Min = 0,
	Max = 1000,
	Value = 50,
	--Step = 2,
	Thickness = 20,
	IsTooltip = true,
	IsTooltipOnBottom = false,
	IsLabel = false,
	IsLabelOnBar = true,
	AccentColor = "Primary",
	TooltipAccentColor = "Primary",
	TooltipTitleColor = "PrimaryForeground",
})

Tabs.ExampleTab:ButtonGroup({
	Title = "Button element",
	Actions = {
		{
			Title = "Button",
			AccentColor = "Primary",
			TitleColor = "PrimaryForeground",
			OnClick = function()
				print("Clicked")
			end,
		},
	},
})
Tabs.ExampleTab:Colorpicker({
	Title = "Colorpicker element",
	Color = Color3.fromHex("#0CF27F"),
})

--

--
do
	game:GetService("UserInputService").InputBegan:Connect(function(Input: InputObject, GP: boolean)
		if GP then
			return
		end

		if Input.KeyCode == Enum.KeyCode.RightShift then
			if Window.Opened then
				Window:Close()
			else
				Window:Open()
			end
		end
	end)
end
