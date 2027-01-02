--1
--[[
local ReplicatedStorage = game.ReplicatedStorage
local Types = require(ReplicatedStorage.WindUI.types)
--]]

--2
local WindUI --: Types.LibraryType
local IsExploit = writefile and true or false

if IsExploit then
	local WindUILoader =
		loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/windui-v2/main/dist/main.luau"))
	if WindUILoader then
		WindUI = WindUILoader()
	end
	WindUI = _G.WindUI
else
	--3--[[
	local ReplicatedStorage = game.ReplicatedStorage
	--]]

	WindUI = require(ReplicatedStorage.WindUI)
end

local AccentColor = "Yellow"
local AccentForegroundColor = "Black"

--[[
local JetBrainsMonoJSON = {
	name = "JetBrainsMono",
	faces = {
		{
			name = "Medium",
			weight = 500,
			style = "normal",
			assetId = getcustomasset("Cache/JetBrainsMono-Medium.ttf"),
		},
	},
}

WindUI.Creator.FileSystemModule:WriteFile(
	"JetBrainsMono.json",
	WindUI.Creator.Services.HttpService:JSONEncode(JetBrainsMonoJSON)
)

WindUI.Creator:UpdateFont(getcustomasset("JetBrainsMono.json"))
]]

--WindUI.Creator:UpdateFont("rbxassetid://11702779517")
--

--ru
WindUI:AddLanguage("ru", {
	ANOTHER_HUB = "Очередной хаб",
	INFO = "Инфо",
	AIMBOT = "Аимбот",
	AUTO_FARM = "Авто фарм",
	VISUALS = "Визуалы",
	PLAYER = "Игрок",
	MISC = "Разное",
})
--en
WindUI:AddLanguage("en", {
	ANOTHER_HUB = "Another hub",
	INFO = "Info",
	AIMBOT = "Aimbot",
	AUTO_FARM = "Auto farm",
	VISUALS = "Visuals",
	PLAYER = "Player",
	MISC = "Misc",
})

--print(WindUI.Creator.LanguageModule:GetAvailableLanguages())

-- set language: WindUI:SetLanguage("ru")

--[[
WindUI:KeySystem({
	Title = "Custom Thumbnail",
	Thumbnail = {
		Enabled = true,
		Image = WindUI:LoadAsset("https://images.pexels.com/photos/38118567/pexels-photo-38118567.jpeg"),
	},
	ButtonAccentColor = "White",
	ButtonTitleColor = "Black",
	OnKey = function() end,
})
]]

--

local IsKeyValid = false

WindUI:KeySystem({
	Icon = "solar:bolt-bold",
	IconColor = AccentColor,
	Title = "[ANOTHER_HUB]",
	Author = "Key system",
	Body = "Key system preview. \n\nKey: 1234",
	GetKey = "text-or-url-to-copy", --
	ButtonAccentColor = AccentColor,
	ButtonTitleColor = AccentForegroundColor,
	--Size = Vector2.new(300 + 150, 220 + 80),
	Size = Vector2.new(300, 220),
	--Thumbnail = {
	--	Enabled = false,
	--	Image = WindUI:LoadImage(
	--		"https://github.com/Footagesus/WindUI/blob/main/docs/WindUI%20–%20Themes.png?raw=true"
	--	),
	--},
	OnKey = function(Key) -- Key: entered key
		-- your function to check the code

		-- example:
		if Key == "1234" then
			IsKeyValid = true

			return true -- valid (closes keysystem popup)
		end

		return false --
	end,
})

repeat
	task.wait()
until IsKeyValid == true

local Window = WindUI:Window({
	Title = "[ANOTHER_HUB]",
	Icon = "solar:bolt-bold",
	IconColor = AccentColor,
	AccentColor = AccentColor,
	AccentForegroundColor = AccentForegroundColor,

	IsRefraction = true,

	Config = {
		Path = "idk",
		AutoSave = true,
		AutoLoad = true,
	},

	--SidebarOnlyIcon = true,

	--IsFlat = true,

	User = {
		Enabled = true,
		Anonymous = true,
		--[[OnClick = function()
			print("Clicked")
		end,]]
	},

	--SidebarOnlyIcon = true
})

--Window:Tag({ Title = "v1.2.3", AccentColor = AccentColor, TitleColor = AccentForegroundColor })

local function CreateTab(Title, Icon)
	return Window:Tab({
		Icon = Icon,
		Title = Title,

		IsTopbar = false,

		IconColor = AccentColor,

		SelectedIconColor = AccentColor,

		--SelectedIconColor = AccentForegroundColor,
		--SelectedTitleColor = AccentForegroundColor,
		--SelectedAccentColor = AccentColor,
	})
end

local Tabs = {
	Info = CreateTab("[INFO]", "solar:notebook-bookmark-bold"),
	Aimbot = CreateTab("[AIMBOT]", "solar:eye-scan-bold"),
	AutoFarm = CreateTab("[AUTO_FARM]", "solar:bolt-bold"),
	Visuals = CreateTab("[VISUALS]", "solar:eye-bold"),
	Player = CreateTab("[PLAYER]", "solar:user-bold"),
	Misc = CreateTab("[MISC]", "solar:settings-minimalistic-bold"),
	Accordion = CreateTab("Accordion"),
	Button = CreateTab("Button"),
	Code = CreateTab("Code"),
	Colorpicker = CreateTab("Colorpicker"),
	Dropdown = CreateTab("Dropdown"),
	Group = CreateTab("Group"),
	HStack = CreateTab("HStack"),
	VStack = CreateTab("VStack"),
	HStackAndVStack = CreateTab("HStack And VStack"),
	Image = CreateTab("Image"),
	Input = CreateTab("Input"),
	Label = CreateTab("Label"),
	Paragraph = CreateTab("Paragraph"),
	Progress = CreateTab("Progress"),
	Slider = CreateTab("Slider"),
	Space = CreateTab("Space"),
	Switch = CreateTab("Switch"),
	Viewport = CreateTab("Viewport"),
	Keybind = CreateTab("Keybind"),
	Dialog = CreateTab("Dialog"),
	Checkbox = CreateTab("Checkbox"),
	Island = CreateTab("Island"),
	Notification = CreateTab("Notification"),
}

--[[Window:Tag({
	Title = "Tag",
	Icon = "solar:box-bold",
	AccentColor = AccentColor,
	TitleColor = AccentForegroundColor,
	IconColor = AccentForegroundColor,
})]]

Tabs.Info:Space({ Height = 4 })
Tabs.Info:Label({
	Text = "Information about hub",
	Weight = "Medium",
	TextSize = 24,
	IsPadding = true,
})

Tabs.Info:Space({ Height = 4 })
Tabs.Info:Label({
	Text = "About library",
	Weight = "Medium",
	TextColor = "SecondaryForeground",
	IsPadding = true,
})
Tabs.Info:Paragraph({
	Title = "WindUI V2",
	Content = "A reimagined UI library inspired by iOS 27, with mobile support and refreshed effects and animations.",
	Icon = "solar:info-circle-bold",
	IconColor = AccentColor,
})

Tabs.Info:Space({ Height = 4 })
Tabs.Info:Label({
	Text = "Configurations",
	Weight = "Medium",
	TextColor = "SecondaryForeground",
	IsPadding = true,
})

local Group1 = Tabs.Info:Group()
Group1:Switch({
	Title = "Enabled",
	Value = true,
	EnabledAccentColor = AccentColor,
})
Group1:Input({
	Title = "Config name",
	Value = "config.json",
	StrokeColor = AccentColor,
})
Group1:Dropdown({
	Title = "Select config",
	Selected = "config.json",
	Options = {
		"config.json",
		"config2.json",
		"config3.json",
		"config4.json",
		"config5.json",
		"config6.json",
	},
})

Tabs.Info:Space({ Height = 4 })
Tabs.Info:Label({
	Text = "Current session",
	Weight = "Medium",
	TextColor = "SecondaryForeground",
	IsPadding = true,
})

--local PlaceId = game.PlaceId
--local LocalPlayer = WindUI.Creator.Services.Players.LocalPlayer
local PlaceId = 0
local LocalPlayer = {
	DisplayName = "Anonymous",
	Name = "anonymous",
	UserId = 1,
	AccountAge = 0,
}
Tabs.Info:Paragraph({
	Title = LocalPlayer.DisplayName,
	Content = string.format(
		"@%s | User ID: %d\nAccount age: %d days\nPlace ID: %d",
		LocalPlayer.Name,
		LocalPlayer.UserId,
		LocalPlayer.AccountAge,
		PlaceId
	),
	Icon = "solar:user-circle-bold",
	IconColor = AccentColor,
})

Tabs.Misc:Paragraph({
	Title = "Paragraph",
	Icon = "lucide:bird",
})
Tabs.Misc:ButtonGroup({
	Title = "Button",
	Icon = "lucide:book-open",
	IconColor = AccentColor,
	Actions = {
		{
			Title = "User.Enabled",
			AccentColor = AccentColor,
			TitleColor = AccentForegroundColor,
			OnClick = function()
				Window.User.Enabled = not Window.User.Enabled
			end,
		},
		{
			Title = "User.Anonymous",
			AccentColor = AccentColor,
			TitleColor = AccentForegroundColor,
			OnClick = function()
				Window.User.Anonymous = not Window.User.Anonymous
			end,
		},
	},
})

local Languages = {}

for _, Lang in next, WindUI.Creator.LanguageModule:GetAvailableLanguages() do
	table.insert(Languages, {
		Title = Lang,
		--AccentColor = "Blue",
		--TitleColor = "White",
		OnClick = function()
			WindUI:SetLanguage(Lang)
		end,
	})
end

Tabs.Misc:ButtonGroup({
	Title = "SetLanguage",
	Actions = Languages,
})
Tabs.Misc:Switch({
	Title = "Switch",
	Icon = "lucide:glass-water",
	IconColor = "Blue",
	AccentColor = AccentColor,
})
Tabs.Misc:Slider({
	Title = "Slider",
	Icon = "lucide:glass-water",
	IconColor = "Pink",
})

--

Tabs.Accordion:Accordion({
	Title = "What is WindUI?",
})
Tabs.Accordion:Accordion({
	Title = "Who created this library?",
})
local AccordionElements = Tabs.Accordion:Accordion({
	Title = "Show some elements",
	--Content = "Show some elements",
})

local HStack = AccordionElements:HStack()
HStack:Switch({
	Title = "Toggle",
	EnabledAccentColor = AccentColor,
})
HStack:Slider({
	Title = "",
	FullWidth = true,
	Min = 0,
	Max = 100,
	Value = 50,
	IsLabel = false,
	IsTooltip = true,
	AccentColor = AccentColor,
	TooltipAccentColor = AccentColor,
	TooltipTitleColor = AccentForegroundColor,
})
HStack:ButtonGroup({
	Title = "Button",
	Actions = {
		{
			Title = "Button",
			AccentColor = AccentColor,
			TitleColor = AccentForegroundColor,
			OnClick = function()
				AccordionElements:Destroy()
			end,
		},
	},
})
Tabs.Accordion:Accordion({
	Title = "efwfniewiwhf ?",
})

local RefractionsSwitch = AccordionElements:Switch({
	Title = "Refraction enabled",
	Value = Window.IsRefraction,
	OnSwitch = function(Value)
		Window.IsRefraction = Value
	end,
})

Window.OnValueChange:Connect(function(K, V)
	if K == "IsRefraction" and V ~= RefractionsSwitch.Value then
		RefractionsSwitch:Set(V)
	end
end)

--
Tabs.Button:Space()
Tabs.Button:Label({
	Text = "Button",
	IsPadding = true,
	Weight = "Medium",
	TextColor = "SecondaryForeground",
})

Tabs.Button:Button({
	--Icon = "lucide:bird",
	Title = "Button element",
	Content = "Button element",
	AccentColor = AccentColor,
	--IconColor = AccentForegroundColor,
	TitleColor = AccentForegroundColor,
	ContentColor = AccentForegroundColor,
	OnClick = function(SelfButton)
		SelfButton:Destroy()
	end,
})
Tabs.Button:Button({
	Title = "Button element",
	TitleColor = AccentColor,
	OnClick = function(SelfButton)
		SelfButton:Destroy()
	end,
})

Tabs.Button:Space()
Tabs.Button:Label({
	Text = "ButtonGroup",
	IsPadding = true,
	Weight = "Medium",
	TextColor = "SecondaryForeground",
})

Tabs.Button:ButtonGroup({
	Title = "ButtonGroup element",
	Actions = {
		{
			Title = "Button 2",
			AccentColor = AccentColor .. "HalfTransparent",
			TitleColor = AccentColor,
			OnClick = function()
				print("jmafamafmejfewfijwe")
			end,
		},
		{
			Title = "Button",
			AccentColor = AccentColor,
			TitleColor = AccentForegroundColor,
		},
	},
})

--

Tabs.Code:Code({
	Code = 'print("Hello, world!")',
})

Tabs.Code:Code({
	Title = "Example",
	Code = 'print("Hello, world!")',
})

Tabs.Code:Code({
	Title = "Example",
	MaxHeight = 300,
	Code = [[local AssetService = game:GetService("AssetService")

local ScreenGui = Instance.new("ScreenGui", game:GetService("Players").LocalPlayer.PlayerGui)

local Size = Vector2.new(1024 / 4, 300 / 4)

local Radius = 150

local Image = Instance.new("ImageLabel", ScreenGui)
Image.Size = UDim2.new(0, Size.X, 0, Size.Y)
Image.AnchorPoint = Vector2.new(0.5, 0.5)
Image.Position = UDim2.new(0.5, 0, 0.5, 0)
Image.BackgroundTransparency = 1
Image.BorderSizePixel = 0
Image.ImageColor3 = Color3.fromHex("#ffffff")
Image.ZIndex = 99999

local RadiusValue = Instance.new("NumberValue", Image)
RadiusValue.Name = "Radius"
RadiusValue.Value = Radius

local V = Vector2.new


local APPLE = {
	{ V(1.528665, 0), V(1.088493, 0), V(0.868407, 0), V(0.669934, 0.065496) },
	{ V(0.631494, 0.074911), V(0.502159, 0.121985), V(0.386550, 0.196463), V(0.291507, 0.291507) },
}
local CIRCLE = {
	{ V(1, 0), V(0.871620, 0), V(0.744425, 0.024727), V(0.625393, 0.072816) },
	{ V(0.625393, 0.072816), V(0.500897, 0.123116), V(0.387834, 0.197949), V(0.292893, 0.292893) },
}

local function halfCorner(s: number, r: number): { Vector2 }
	local pts = {}
	for seg = 1, 2 do
		local p = {}
		for i = 1, 4 do
			p[i] = CIRCLE[seg][i]:Lerp(APPLE[seg][i], s) * r
		end
		for step = 0, 32 do
			local t = step / 32
			local m = 1 - t
			table.insert(pts, p[1] * (m ^ 3) + p[2] * (3 * m * m * t) + p[3] * (3 * m * t * t) + p[4] * (t ^ 3))
		end
	end
	return pts
end

local function createSquircle(w: number, h: number, radius: number)
	local r = math.min(radius, w / 2, h / 2)
	local function smooth(half: number): number
		if r <= 0 then
			return 0
		end
		return math.clamp((half / r - 1) / 0.528665, 0, 1)
	end

	-- контур левой верхней четверти (сверху вниз)
	local outline = halfCorner(smooth(w / 2), r)
	local side = halfCorner(smooth(h / 2), r)
	for i = #side, 1, -1 do
		table.insert(outline, V(side[i].Y, side[i].X))
	end

	local qw, qh = math.ceil(w / 2), math.ceil(h / 2)
	local buf = buffer.create(w * h * 4)
	local SUB = 8 -- качество сглаживания краёв
	local seg = 1

	for y = 0, qh - 1 do
		local edges = table.create(SUB, 0)
		for k = 1, SUB do
			local sy = y + (k - 0.5) / SUB
			while seg < #outline and outline[seg + 1].Y < sy do
				seg += 1
			end
			local a, b = outline[seg], outline[seg + 1]
			if b then
				edges[k] = a.X + (b.X - a.X) * (sy - a.Y) / (b.Y - a.Y)
			end -- ниже угла край = 0
		end

		for x = 0, qw - 1 do
			local cover = 0
			for k = 1, SUB do
				cover += math.clamp(x + 1 - edges[k], 0, 1)
			end
			local alpha = math.floor(cover / SUB * 255 + 0.5)
			local rgba = bit32.bor(0x00FFFFFF, bit32.lshift(alpha, 24))

			-- зеркалим на 4 угла
			for _, py in { y, h - 1 - y } do
				for _, px in { x, w - 1 - x } do
					buffer.writeu32(buf, (py * w + px) * 4, rgba)
				end
			end
		end
	end

	local image = AssetService:CreateEditableImage({ Size = V(w, h) })
	assert(image, "не хватило памяти под EditableImage")
	image:WritePixelsBuffer(Vector2.zero, V(w, h), buf)
	return image
end

local img = createSquircle(Size.X * 4, Size.Y * 4, RadiusValue.Value)

Image.ImageColor3 = Color3.fromRGB(255, 255, 255)
Image.ImageContent = Content.fromObject(img)

local function UpdateImage()
	local img = createSquircle(Image.Size.X.Offset * 4, Image.Size.Y.Offset * 4, RadiusValue.Value)

	Image.ImageColor3 = Color3.fromRGB(255, 255, 255)
	Image.ImageContent = Content.fromObject(img)
end

Image:GetPropertyChangedSignal("Size"):Connect(UpdateImage)
RadiusValue:GetPropertyChangedSignal("Value"):Connect(UpdateImage)]],
})

--

Tabs.Colorpicker:Colorpicker({
	Title = "Accent color",
	Color = Color3.fromHex("#FFCC00"),
	IsTransparent = true,
	OnChange = function(Color, Transparency)
		print(Color, Transparency)
	end,
})

--

--[[Tabs.Dropdown:Dropdown({
	Title = "Select a Player",
	Options = {
		{
			Title = "Roblox",
			Content = "@Roblox",
			Icon = WindUI.Creator.Services.Players:GetUserThumbnailAsync(
				1,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size180x180
			),
		},
		{
			Title = "John Doe",
			Content = "@John Doe",
			Icon = WindUI.Creator.Services.Players:GetUserThumbnailAsync(
				2,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size180x180
			),
		},
		{
			Title = "Jane Doe",
			Content = "@Jane Doe",
			Icon = WindUI.Creator.Services.Players:GetUserThumbnailAsync(
				3,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size180x180
			),
		},
	},
	Selected = "Roblox",
	OnChange = function(Value)
		print("Selected: ", Value)
	end,
})]]

local _AdvancedDropdown = Tabs.Dropdown:Dropdown({
	Title = "Advanced dropdown example",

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
})

--Tabs.Dropdown:Dropdown({
--	Title = "Favorite color",
--	Options = { "Red", "Yellow", "Green", "Blue", "Brown" },
--	Selected = "Blue",
--	OnChange = function(Value)
--		print("Selected:", Value)
--	end,
--})

--

local Group = Tabs.Group:Group({
	Direction = "Horizontal",
})

Group:Button({
	Title = "First",
})

Group:Button({
	Title = "Second",
})

--

local HStack1 = Tabs.HStack:HStack()

HStack1:Button({
	Title = "First",
})

HStack1:Divider({ IsPadding = true })

HStack1:Button({
	Title = "Second",
})

--

local VStack1 = Tabs.VStack:VStack()

VStack1:Button({
	Title = "First",
})

VStack1:Button({
	Title = "Second",
})

--

local HStack2 = Tabs.HStackAndVStack:HStack()

local VStackLeft = HStack2:VStack()
local VStackRight = HStack2:VStack()

VStackLeft:Button({
	Title = "Left",
	Content = "Button on left side",
})
VStackLeft:Button({
	Title = "Left",
	Content = "Button on left side",
})

local RightGroup = VStackRight:Group()
RightGroup:Button({
	Title = "Right",
	Icon = "lucide:bird",
	OnClick = function(SelfButton)
		SelfButton:Destroy()
	end,
})
RightGroup:Button({
	Title = "Right",
	OnClick = function(SelfButton)
		SelfButton:Destroy()
	end,
})
RightGroup:Button({
	Title = "Right",
	OnClick = function(SelfButton)
		SelfButton:Destroy()
	end,
})
RightGroup:Button({
	Title = "Right",
	OnClick = function(SelfButton)
		SelfButton:Destroy()
	end,
})

--

Tabs.Image:Image({
	Image = "rbxassetid://135200629556173",
	AspectRatio = 16 / 9,
})

--

Tabs.Input:Input({
	Title = "Input element",
	Placeholder = "Enter something",
	InputIcon = "solar:chat-line-outline",
})

--

Tabs.Label:Space()

Tabs.Label:Label({
	Text = "Label example",
	TextSize = 28,
	Weight = "SemiBold",
	IsPadding = true,
})
Tabs.Label:Label({
	Text = "Label example",
	TextColor = "SecondaryForeground",
	IsPadding = true,
})

--

Tabs.Paragraph:Paragraph({
	Title = "Information",
	Content = "This is a paragraph element.",
	Icon = "lucide:info",
	IconSize = 17,
	IconColor = AccentColor,
})

--

Tabs.Progress:Progress({
	Title = "Download",
	Content = "Downloading files...",
	AccentColor = AccentColor,
	Value = 45,
	Min = 0,
	Max = 100,
})

--

Tabs.Slider:Slider({
	Title = "Volume",
	Value = 50,
	Min = 0,
	Max = 100,
	Step = 1,
	AccentColor = AccentColor,
	--IsTooltip = true,
	--IsTooltipOnBottom = true, -- optional
	--TooltipAccentColor = AccentColor,
	--TooltipTitleColor = AccentForegroundColor,
	--FullWidth = true,
	OnChange = function(Value)
		print("Volume:", Value)
	end,
})

--

Tabs.Space:Paragraph({
	Title = "Example element 1",
})
Tabs.Space:Paragraph({
	Title = "Example element 2",
})
Tabs.Space:Paragraph({
	Title = "Example element 3",
})

Tabs.Space:Divider({ IsPadding = true })

Tabs.Space:Paragraph({
	Title = "Example element 4",
})
Tabs.Space:Paragraph({
	Title = "Example element 5",
})

--
Tabs.Switch:Switch({
	Title = "Enable feature",
	Value = false,
	EnabledAccentColor = AccentColor,
	OnSwitch = function(Value)
		print("Enabled:", Value)
	end,
})

--

Tabs.Viewport:Viewport({
	Object = Instance.new("Part"),
	Interactive = true,
	Height = 240,
})

--
Tabs.Keybind:Keybind({
	Title = "Keybind example",
	KeyCode = Enum.KeyCode.H,

	IgnoreKeyCodes = { Enum.KeyCode.LeftShift },

	OnKeyCode = function(KeyCode)
		print("Clicked:", KeyCode.Name)
	end,
})

Tabs.Keybind:Keybind({
	Title = "Keybind example with checkbox",
	KeyCode = Enum.KeyCode.LeftShift,

	Flag = "aaaajmmjm",
	IgnoreKeyCodes = {},

	EnabledAccentColor = AccentColor,
	EnabledIconColor = AccentForegroundColor,
	CanToggled = true,

	OnKeyCode = function(KeyCode)
		print("Clicked:", KeyCode.Name)
	end,
})

--
local function CreateSomeAdvDialog()
	local Dialog = Window:AdvancedDialog({
		Title = "Advanced dialog",
		CanClose = true,
		Size = Vector2.new(360, 300),
		Actions = {
			{
				Title = "Some button",
				--AccentColor = AccentColor,
				--TitleColor = AccentForegroundColor,
			},
			{
				Title = "Some button 2",
				AccentColor = AccentColor,
				TitleColor = AccentForegroundColor,
			},
		},
	})

	Dialog:Open()

	Dialog:Switch({
		Title = "Switch",
	})

	Dialog:Slider({
		Title = "Slider",
	})
end

Tabs.Dialog:Button({
	Title = "Create dialog",
	OnClick = function()
		Window
			:Dialog({
				Title = "Dialog example",
				Content = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Aenean tincidunt auctor risus eu volutpat. Nam bibendum lorem eget nisl viverra, quis ullamcorper sapien mollis.",
				Actions = {
					{
						Title = "Button 1",
						OnClick = function(CurrentDialog)
							CurrentDialog:Close()
						end,
					},
					{
						Title = "Button 2",
						AccentColor = AccentColor,
						TitleColor = AccentForegroundColor,
						OnClick = function(CurrentDialog)
							CurrentDialog:Close()
						end,
					},
				},
			})
			:Open()
	end,
})

Tabs.Dialog:Button({
	Title = "Create advanced dialog",
	OnClick = CreateSomeAdvDialog,
})

--

Tabs.Checkbox:Checkbox({
	Title = "Checkbox",
	Value = false,
	EnabledAccentColor = AccentColor,
	EnabledIconColor = AccentForegroundColor,
})
Tabs.Checkbox:Checkbox({
	Title = "Enable feature",
	Content = "this will enable feature",
	Value = false,
	EnabledAccentColor = AccentColor,
	EnabledIconColor = AccentForegroundColor,
	OnToggle = function(Value)
		print("Enabled:", Value)
	end,
})

--

local AdminActivitiesRecent = {}

Tabs.Island:Button({
	Title = "Call a warning activity",
	OnClick = function()
		local Icon = WindUI.Creator.Services.Players:GetUserThumbnailAsync(
			1,
			Enum.ThumbnailType.HeadShot,
			Enum.ThumbnailSize.Size180x180
		)

		local Name = "@roblox"

		local IsExclamationMark = false
		local RightFrameContent = "be careful"

		local RightFrame = WindUI.Island.Templates:Title({
			--Icon = "solar:shield-warning-bold",
			--IconColor = "Red",
			--IconAlign = "Right",
			Title = "Admin '" .. Name .. "' is here",
			TitleColor = "Red",
			Content = RightFrameContent,
			ContentColor = "RedHalf4Transparent",
			HorizontalAlignment = "Right",
			TitlePaddingX = 24,
		})

		local Activity = WindUI.Island:Activity({
			SmallTitle = "Admin is here",
			SmallTitleColor = "Red",
			SmallIcon = Icon,
			SmallLeftIcon = Icon,
			SmallRightTitle = 'Admin "' .. Name .. '" is here',

			OpenBigOnHold = true,

			StrokeColor = "RedHalfTransparent",

			BigSize = Vector2.new(280, 66),

			BigLeft = {
				WindUI.Island.Templates:Title({
					Icon = Icon,
					IconSize = 38,
					SubIcon = "solar:shield-warning-bold",
					SubIconColor = "Red",
				}),
			},
			BigRight = { RightFrame },
		})

		Activity:ShowAsBig()

		task.spawn(function()
			while not Activity.Hidden do
				task.wait(0.5)

				RightFrame.Title.Content.Text = (IsExclamationMark and "! " or "") .. RightFrameContent

				IsExclamationMark = not IsExclamationMark
			end
		end)

		table.insert(AdminActivitiesRecent, Activity)
	end,
})
Tabs.Island:Button({
	Title = "Remove admin activities",
	OnClick = function()
		for _, Activity in next, AdminActivitiesRecent do
			Activity:Hide(true)
		end
	end,
})

--

Tabs.Notification:Button({
	Title = "Call a notif",
	OnClick = function()
		WindUI:Notification({
			Title = "Notification",
			CanClose = true,
			Duration = 30,
			DurationColor = AccentColor,
		})
	end,
})
Tabs.Notification:Button({
	Title = "Call a notif 2",
	OnClick = function()
		WindUI:Notification({
			Title = "Notification",
			CanClose = true,
			Content = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Aliquam consequat bibendum metus, blandit commodo velit commodo eget. Suspendisse sed mi eget dolor luctus rhoncus.",
		})
	end,
})
Tabs.Notification:Button({
	Title = "Call a notif 3",
	OnClick = function()
		WindUI:Notification({
			Title = "Notification",
			CanClose = true,
			Actions = {
				{
					Title = "Button 1",
					OnClick = function(CurrentNotification)
						CurrentNotification:Hide()
					end,
				},
				{
					Title = "Button 2",
					AccentColor = AccentColor,
					TitleColor = AccentForegroundColor,
					OnClick = function(CurrentNotification)
						CurrentNotification:Hide()
					end,
				},
			},
		})
	end,
})
Tabs.Notification:Button({
	Title = "Call a notif 4",
	OnClick = function()
		WindUI:Notification({
			Title = "Notification",
			Icon = "solar:bell-bold",
			Content = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Aliquam consequat bibendum metus, blandit commodo velit commodo eget. Suspendisse sed mi eget dolor luctus rhoncus.",
			IconColor = "Yellow",
			Actions = {
				{
					Title = "Button 1",
					OnClick = function(CurrentNotification)
						CurrentNotification:Hide() -- closes the notif
					end,
				},
				{
					Title = "Button 2",
					AccentColor = "Yellow",
					TitleColor = "Black",
					OnClick = function(CurrentNotification)
						CurrentNotification:Hide() -- closes the notif
					end,
				},
			},
		})
	end,
})
