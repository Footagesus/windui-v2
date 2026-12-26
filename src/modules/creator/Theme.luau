--[[
	theme module

	taken from my another project `Branchy`
]]

local Types = require(script.Parent.Parent.Parent.types)

local Creator: Types.CreatorType
--local Library: Types.LibraryType

local ThemeModule: Types.ThemeModuleType = {
	-- * main * --
	CurrentTheme = nil,
	DefaultTheme = "Dark", -- default reference
	CurrentThemeAllKeys = nil,
	AllThemes = nil,
	AllFallbacks = nil,
	Objects = {},
	--Callbacks = {},

	-- * functions * --
	Init = nil,
	AddObject = nil,
	RemoveObject = nil,
	UpdateTheme = nil,
	GetProperty = nil,
	SetTheme = nil,
	SetThemeTag = nil,
	NormalizeThemeValue = nil,
	ResolveThemeProperty = nil,
	ResolveGradientValue = nil,
	RebuildThemeKeys = nil,
	OnThemeChange = nil,
	OnThemeChangeFuncs = {},
}

function ThemeModule:Init(CreatorObj: Types.CreatorType, LibraryObj: Types.LibraryType): Types.ThemeModuleType
	Creator = CreatorObj
	--Library = LibraryObj

	-- * ! Set default theme * --
	self.CurrentTheme = "Dark"

	self.AllThemes = require(script.Parent.Parent.Parent.themes)(Creator)
	self.AllFallbacks = require(script.Parent.Parent.Parent.themes.Fallbacks)(Creator)

	self.OnThemeChange = Creator.SignalModule:New(self.OnThemeChangeFuncs)

	return self
end

function ThemeModule:SetTheme(Name)
	if Name and self.AllThemes and self.AllThemes[Name] then
		self.CurrentTheme = tostring(Name)
	elseif Name and not self.AllThemes[Name] then
		warn(`[WindUI] Theme '{Name}' not found`)
	end

	self:UpdateTheme()
	self:RebuildThemeKeys()

	for _, Func in next, self.OnThemeChangeFuncs do
		task.spawn(function()
			local _, _ = pcall(function()
				Func(self.CurrentTheme)
			end)
		end)
	end

	return self
end

function ThemeModule:AddObject(Object, Properties)
	if self.Objects[Object] then
		for Property, Value in next, Properties do
			self.Objects[Object].Properties[Property] = Value
		end
	else
		self.Objects[Object] = { Object = Object, Properties = Properties }
	end
end

function ThemeModule:SetThemeTag(Object, Property, Value)
	if typeof(Object) == "table" and Object._IsDynamicShape and not Creator.EditableSupported then
		if Property == "ImageColor3" then
			Property = "BackgroundColor3"
		end
	end
	if typeof(Object) == "table" and Object._Instance then
		Object = Object._Instance
	end

	self:AddObject(Object, { [Property] = Value })
	return self:GetProperty(Value)
end

function ThemeModule:UpdateTheme(TargetObject)
	local function UpdateObject(Object, Properties)
		for Property, ThemeKey in next, Properties do
			local Resolved = self:GetProperty(ThemeKey)
			if Resolved then
				--print(Creator.Services.HttpService:JSONEncode(Resolved))

				if Resolved._Type == "Gradient" then
					Object[Property] = Resolved.Color
					if Property == "Color" then
						Object.Transparency = Resolved.Transparency
					end
				elseif table.find({ "BackgroundColor3", "ImageColor3", "TextColor3", "Color3", "Color" }, Property) then
					Object[Property] = Resolved.Color
					Object[Property:gsub(Property == "Color" and "Color" or "Color3", "Transparency")] =
						Resolved.Transparency
				else
					Object[Property] = Resolved.Color
				end
			else
				--[[if typeof(ThemeKey) == "Color3" then
					Object[Property] = ThemeKey
				end]]
			end
		end
	end

	if TargetObject then
		local Entry = self.Objects[TargetObject]
		if Entry then
			UpdateObject(Entry.Object, Entry.Properties)
		end
	else
		for _, Entry in next, self.Objects do
			UpdateObject(Entry.Object, Entry.Properties)
		end
	end
end

function ThemeModule:RebuildThemeKeys()
	local ThemeValues = self.AllThemes and self.AllThemes[self.CurrentTheme] or {}
	local FallbackValues = self.AllFallbacks or {}

	self.CurrentThemeAllKeys = {}

	for Key in next, FallbackValues do
		self.CurrentThemeAllKeys[Key] = true
	end

	for Key in next, ThemeValues do
		self.CurrentThemeAllKeys[Key] = true
	end
end

function ThemeModule:NormalizeThemeValue(Value)
	local valueType = typeof(Value)

	if valueType == "Color3" then
		return {
			_Type = "Color3",
			Color = Value,
			Transparency = 0,
		}
	end

	if valueType == "table" then
		if Value._Type == "ThemeRef" then
			return Value
		end

		return {
			_Type = Value._Type or "Color3",
			Color = Value.Color or Color3.new(1, 1, 1),
			Transparency = if Value.Transparency ~= nil then Value.Transparency else 0,
			ColorSeq = Value.ColorSeq or Value.RefSeq,
			TransparencySeq = Value.TransparencySeq,
			RefSeq = Value.RefSeq,
		}
	end

	return nil
end

function ThemeModule:ResolveGradientValue(ThemeValues, FallbackValues, GradientValue, Seen)
	local ColorSeq = GradientValue.ColorSeq or GradientValue.RefSeq or {}
	local TransparencySeq = GradientValue.TransparencySeq or {}
	local ColorKeypoints = {}
	local TransparencyKeypoints = {}

	local function ResolveStopColor(Stop, SeenChain)
		SeenChain = SeenChain or {}

		if typeof(Stop) == "string" then
			local Resolved = self:ResolveThemeProperty(ThemeValues, FallbackValues, Stop, SeenChain)
			if Resolved then
				return Resolved.Color or Color3.new(1, 1, 1)
			end

			return Color3.new(1, 1, 1)
		end

		if typeof(Stop) == "Color3" then
			return Stop
		end

		if typeof(Stop) == "table" then
			if Stop._Type == "ThemeRef" then
				local Resolved = self:ResolveThemeProperty(ThemeValues, FallbackValues, Stop.Ref, SeenChain)
				if Resolved then
					return Resolved.Color or Color3.new(1, 1, 1)
				end
			elseif Stop._Type == "Color3" then
				return Stop.Color or Color3.new(1, 1, 1)
			elseif Stop.Color ~= nil then
				return ResolveStopColor(Stop.Color, SeenChain)
			end
		end

		return Color3.new(1, 1, 1)
	end

	for Index, Stop in next, ColorSeq do
		local Time = tonumber(Index)
		if Time ~= nil then
			local NormalizedTime = Time > 1 and Time / 100 or Time
			NormalizedTime = math.clamp(NormalizedTime, 0, 1)
			local Color = ResolveStopColor(Stop and Stop.Color or Stop, {})
			if typeof(Color) == "Color3" then
				table.insert(ColorKeypoints, ColorSequenceKeypoint.new(NormalizedTime, Color))
			end
		end
	end

	for Index, Transparency in next, TransparencySeq do
		local Time = tonumber(Index)
		if Time ~= nil then
			local NormalizedTime = Time > 1 and Time / 100 or Time
			NormalizedTime = math.clamp(NormalizedTime, 0, 1)
			table.insert(TransparencyKeypoints, NumberSequenceKeypoint.new(NormalizedTime, tonumber(Transparency) or 0))
		end
	end

	table.sort(ColorKeypoints, function(a, b)
		return a.Time < b.Time
	end)

	table.sort(TransparencyKeypoints, function(a, b)
		return a.Time < b.Time
	end)

	return {
		_Type = "Gradient",
		Color = ColorSequence.new(#ColorKeypoints > 0 and ColorKeypoints or {
			ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
		}),
		Transparency = NumberSequence.new(#TransparencyKeypoints > 0 and TransparencyKeypoints or {
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 0),
		}),
	}
end

function ThemeModule:ResolveThemeProperty(ThemeValues, FallbackValues, Property, Seen): Types.ThemePropertyValueType?
	if not Property or typeof(Property) ~= "string" then
		return nil
	end

	Seen = Seen or {}
	if Seen[Property] then
		return nil
	end
	Seen[Property] = true

	local Value
	if ThemeValues and ThemeValues[Property] ~= nil then
		Value = ThemeValues[Property]
	elseif FallbackValues and FallbackValues[Property] ~= nil then
		Value = FallbackValues[Property]
	elseif self.AllThemes[self.DefaultTheme][Property] then
		Value = self.AllThemes[self.DefaultTheme][Property]
	else
		return nil
	end

	--print(Creator.Services.HttpService:JSONEncode(Value))

	local Resolved = self:NormalizeThemeValue(Value)

	if Resolved then
		if Resolved._Type == "ThemeRef" then
			local Base = self:ResolveThemeProperty(ThemeValues, FallbackValues, Resolved.Ref, Seen)
			if not Base then
				return nil
			end

			return {
				_Type = "Color3",
				Color = Base.Color,
				Transparency = Resolved.Transparency ~= nil and Resolved.Transparency or Base.Transparency,
			}
		end

		if Resolved._Type == "GradientThemeRef" or Resolved._Type == "Gradient" then
			return self:ResolveGradientValue(ThemeValues, FallbackValues, Resolved, Seen)
		end

		return Resolved
	end

	if typeof(Value) == "string" then
		return self:ResolveThemeProperty(ThemeValues, FallbackValues, Value, Seen)
	end

	return nil
end

function ThemeModule:GetProperty(Property)
	if typeof(Property) == "string" then
		local ThemeValues = self.AllThemes and self.AllThemes[self.CurrentTheme]
		local FallbackValues = self.AllFallbacks

		return self:ResolveThemeProperty(ThemeValues, FallbackValues, Property)
	elseif typeof(Property) == "Color3" then
		return {
			Color = Property,
			Transparency = 0,
		}
	end

	return
end

function ThemeModule:RemoveObject(Object)
	self.Objects[Object] = nil
	return self
end

--[[function ThemeModule:OnThemeChange(Callback)
	table.insert(self.Callbacks, Callback)
	return self
end]]

return ThemeModule
