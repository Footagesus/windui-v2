--[[
    05.03.26
]]

local Types = require(script.Parent.Parent.Parent.types)
--local LocalizationService
--local Creator: Types.CreatorType

local LanguageModule: Types.LanguageModuleType = {
	CurrentLanguage = "en",
	Localizations = {},
	RegisteredObjects = {},

	SetLanguage = nil,
	GetText = nil,
	RegisterTextObject = nil,
	UnregisterTextObject = nil,
	UpdateAllObjects = nil,
	UpdateObject = nil,
	GetAvailableLanguages = nil,
	Init = nil,
}

function LanguageModule:SetLanguage(Language)
	if not self.Localizations[Language] then
		--[[
        warn(
			"Language '"
				.. Language
				.. "' not found. Available languages: "
				.. table.concat(self:GetAvailableLanguages(), ", ")
		)
        ]]
		return self
	end

	self.CurrentLanguage = Language
	self:UpdateAllObjects()

	return self
end

function LanguageModule:GetText(Key, Default)
	local Text = self.Localizations[self.CurrentLanguage][Key]

	if Text then
		return Text
	end

	if Default then
		return Default
	end

	warn("Localization key '" .. Key .. "' not found in language '" .. self.CurrentLanguage .. "'")
	return Key
end

function LanguageModule:RegisterTextObject(TextObject, LocalizationKey)
	if not TextObject.Text then
		warn("Object does not have a Text property: " .. tostring(TextObject))
		return self
	end

	self.RegisteredObjects[TextObject] = LocalizationKey
	self:UpdateObject(TextObject)

	return self
end

function LanguageModule:UnregisterTextObject(TextObject)
	self.RegisteredObjects[TextObject] = nil
	return self
end

function LanguageModule:UpdateObject(TextObject)
	local LocalizationKey = self.RegisteredObjects[TextObject]

	if not LocalizationKey then
		return self
	end

	local Text = self:GetText(LocalizationKey)
	TextObject.Text = Text

	return self
end

function LanguageModule:UpdateAllObjects()
	for TextObject, _ in next, self.RegisteredObjects do
		if TextObject and TextObject.Parent then
			self:UpdateObject(TextObject)
		else
			self:UnregisterTextObject(TextObject)
		end
	end

	return self
end

function LanguageModule:GetAvailableLanguages()
	local Languages = {}

	--[[for Short, Language in next, self.Localizations do
		Languages[Short] = Language.NAME
	end

	table.sort(Languages)]]

	for Name, _ in next, self.Localizations do
		table.insert(Languages, Name)
	end

	return Languages
end

function LanguageModule:Init(CreatorObj)
	--Creator = CreatorObj
	--LocalizationService = Creator.Services.LocalizationService

	--LanguageModule.CurrentLanguage = string.lower(string.sub(LocalizationService.SystemLocaleId, 1, 2))

	--print(LanguageModule.CurrentLanguage)

	-- ! change later

	--[[for Language, Content in next, require("./localizations/Init") do
		self.Localizations[Language] = Content
	end]]

	return self
end

return LanguageModule
