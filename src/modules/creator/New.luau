--[[
    src/modules/creator/New.luau

    Created on 04.27.26
]]

local Types = require(script.Parent.Parent.Parent.types)
local Creator: Types.CreatorType

local NewModule = {
	New = nil,
	Init = nil,
}

function NewModule:New(Name, Properties, Children)
	local Object = Instance.new(Name)

	if Creator.DefaultProperties and Creator.DefaultProperties[Name] then
		for Name, Value in next, Creator.DefaultProperties[Name] or {} do
			Object[Name] = Value
		end
		if table.find({ "TextLabel", "TextButton", "TextBox" }, Name) then
			Object.FontFace = Creator:SetFont()
		end
	end

	if Properties then
		for Property, Value in next, Properties do
			if Property == "ThemeTag" then
				Creator.ThemeModule:AddObject(Object, Properties.ThemeTag)
				Creator.ThemeModule:UpdateTheme(Object)
			elseif Property == "Text" then
				local IsKey = typeof(Value) == "string" and Value:match("^%[[A-Z][A-Z_]*%]$") ~= nil

				if IsKey then
					Creator.LanguageModule:RegisterTextObject(Object, Value:sub(2, -2))
				else
					Object[Property] = Value
				end
			elseif Property == "FontFace" then
				table.insert(Creator.FontObjects, Object)
			else
				local Success, Result = pcall(function(...)
					if Property == "Parent" then
						local Parent = Value
						if typeof(Parent) == "table" then
							Parent = Parent._Instance or Parent
						end
						Object.Parent = Parent
					else
						Object[Property] = Value
					end
				end)

				if not Success then
					print(Name, Property, Value, Result)
				end
			end
		end
	end

	for _, Child in next, Children or {} do
		Child.Parent = Object
	end

	local ObjectMeta
	ObjectMeta = setmetatable({}, {
		__index = function(_, Key: string)
			if Key == "_Instance" then
				return Object
			end
			if Key == "_IsDynamicShape" then
				return false
			end

			local Value = Object[Key]
			if typeof(Value) == "function" then
				return function(...)
					local Arguments = table.pack(...)
					local First = Arguments[1] == ObjectMeta and 2 or 1
					return Value(Object, table.unpack(Arguments, First, Arguments.n))
				end
			end

			return Value
		end,
		__newindex = function(_, Key: string, Value: any)
			if Key == "Parent" and typeof(Value) == "table" and Value._Instance then
				Object.Parent = Value._Instance
			else
				Object[Key] = Value
			end
		end,
		__iter = function()
			return next, Object
		end,
	})

	return ObjectMeta
end

function NewModule:Init(CreatorObj: Types.CreatorType): Types.NewFunc
	Creator = CreatorObj
	return NewModule.New
end

return NewModule
