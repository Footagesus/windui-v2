local Types = require(script.types)
--local DynamicShapeModule = require(script.modules.creator.DynamicShape)

local Library: Types.LibraryType = {
	Windows = {},

	-- funcs  --
	Init = nil,
	Window = nil,
	KeySystem = nil,
	Notification = nil,
	--
	AddLanguage = nil,
	SetLanguage = nil,
	--
	LoadAsset = nil,

	-- objs --
	ScreenGui = nil,
	HUI = gethui and gethui() or game:GetService("CoreGui") or game.Players.LocalPlayer.PlayerGui,

	-- modules --
	Creator = nil,

	--
	Island = nil,
}

function Library:Init(Parent)
	self.Creator = require(script.modules.creator):Init(Library)
	repeat
		task.wait()
	until self.Creator.IsLoaded

	-- global screengui & island (soon)
	-- _G._W_ScreenGui
	-- _G._W_Island

	self.ScreenGui = -- _G._W_ScreenGui or
		self.Creator:New("ScreenGui", {
			Name = "WindUI",
			Parent = Parent,
			ScreenInsets = "None",
			IgnoreGuiInset = true,
		}, {
			self.Creator:New("Folder", {
				Name = "Overlay",
			}),
			self.Creator:New("Folder", {
				Name = "Windows",
				Parent = Library.ScreenGui,
			}),
			self.Creator:New("Folder", {
				Name = "KeySystem",
				Parent = Library.ScreenGui,
			}),
			self.Creator:New("Frame", {
				Name = "Calibrate",
				Size = UDim2.new(0, 0, 0, 0),
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 0, 0, 0),
			}),
		})

	--[[DynamicShapeModule:Prewarm({ "Squircle" }, {
		Parent = self.ScreenGui,
		Budget = 6,
	})]]

	self.Creator:SetUIScale(self.Creator.UIScale)
	require(script.components.ui.Notification):Init(self.ScreenGui)

	--

	self.Island = -- _G._W_Islandor
		require(script.components.core.island):New({ Parent = self.ScreenGui.Overlay, Draggable = true })

	--[[
	if not _G._W_ScreenGui then
		_G._W_ScreenGui = self.ScreenGui
	end
	if not _G._W_Island then
		_G._W_Island = self.Island
	end
	]]

	return self
end

--

function Library:AddLanguage(Lang, Values)
	self.Creator.LanguageModule.Localizations[Lang] = Values

	return self
end
function Library:SetLanguage(Language)
	self.Creator.LanguageModule:SetLanguage(Language)

	return self
end

function Library:LoadAsset(...)
	return self.Creator:LoadAsset(...)
end

--

function Library:Window(Properties)
	return require(script.components.ui.Window):New(Properties, self)
end

function Library:Notification(Properties)
	return require(script.components.ui.Notification):New(Properties)
end

function Library:KeySystem(Properties)
	return require(script.components.ui.KeySystem):New(Properties, self)
end

_G.WindUI = Library

return Library:Init(Library.HUI)
