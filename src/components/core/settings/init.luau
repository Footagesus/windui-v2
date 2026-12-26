local ConfigModule = require(script.Parent.Parent.Parent.modules.config)
local Creator = require(script.Parent.Parent.Parent.modules.creator)

--local ModalModule = require(script.Parent.Parent.ui.Modal)
local AdvancedDialogModule = require(script.Parent.Parent.ui.AdvancedDialog)

local SettingsModule = {
	GlobalPath = "windui/settings.json",
}

function SettingsModule:Init(Properties, Window, Library)
	local Settings = {
		AllElementsWithFlag = {},
		Flags = {},
		Elements = {},

		Radius = Window.Radius,

		Config = {
			Path = self.GlobalPath,
			AutoSave = true,
			AutoLoad = true,
		},

		OnReset = nil,
		OnConfirm = nil,
	} :: any

	Settings.Flags = setmetatable({}, {
		__index = function(_, Flag: string): any
			print(Settings.AllElementsWithFlag[Flag].Value)
			return Settings.AllElementsWithFlag[Flag].Value
		end,
		__newindex = function(_, Flag: string, Value: any)
			task.spawn(function()
				repeat
					task.wait()
				until Settings.AllElementsWithFlag[Flag] and Settings.AllElementsWithFlag[Flag].Set

				Settings.AllElementsWithFlag[Flag]:Set(Value)
			end)
		end,
		__iter = function()
			local key: string?
			return function()
				local element
				key, element = next(Settings.AllElementsWithFlag, key)
				if key then
					--print(key, element)
					return key, element.Value
				end
				return nil
			end
		end,
	}) :: any

	local Config = ConfigModule:Init(Settings, Creator)
	Settings.Config = setmetatable({}, {
		__index = function(_, Key: string)
			return Config[Key]
		end,
		__newindex = function(_, Key: string, Value: any)
			if Key == "Path" and typeof(Value) == "string" then
				Config:SetPath(Value)
			else
				Config[Key] = Value
			end
		end,
		__iter = function()
			return next, Config
		end,
	}) :: any

	local Dialog = AdvancedDialogModule:New({
		Title = "Settings",
		Config = Settings.Config,
		Window = Window,
		Library = Library,
		--BackgroundColor = "Panel",
		Size = Vector2.new(385, 345),
		OnFlag = function(Flag, Element)
			Settings.AllElementsWithFlag[Flag] = Element
		end,
		ActionsSeparated = true,
		Actions = {
			{
				Title = "Reset",
				Icon = "solar:restart-bold",
				AccentColor = "StretchButton",
				IconColor = "StretchButtonIcon",
				OnClick = function()
					if Settings.OnReset then
						Settings.OnReset()
					end
				end,
			},
			{
				Title = "Confirm",
				--Icon = "",
				AccentColor = Window.AccentColor,
				TitleColor = Window.AccentForegroundColor,
				OnClick = function()
					if Settings.OnConfirm then
						Settings.OnConfirm()
					end
				end,
			},
		},
	})

	function Settings:Open()
		Dialog:Open()

		return self
	end
	function Settings:Close()
		Dialog:Close()

		return self
	end

	--
	require(script.Usage)(Dialog, Window, Library, Settings)

	return Settings
end

return SettingsModule
