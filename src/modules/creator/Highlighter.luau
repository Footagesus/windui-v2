-- Credits: https://devforum.roblox.com/t/realtime-richtext-lua-syntax-highlighting/2500399
-- Modified by me (Footagesus)

local Highlighter = {
	Keywords = {
		Lua = {
			"and",
			"break",
			"or",
			"else",
			"elseif",
			"if",
			"then",
			"until",
			"repeat",
			"while",
			"do",
			"for",
			"in",
			"end",
			"local",
			"return",
			"function",
			"export",
		},
		Rbx = {
			"game",
			"workspace",
			"script",
			"math",
			"string",
			"table",
			"task",
			"wait",
			"select",
			"next",
			"Enum",
			"tick",
			"assert",
			"shared",
			"loadstring",
			"tonumber",
			"tostring",
			"type",
			"typeof",
			"unpack",
			"Instance",
			"CFrame",
			"Vector3",
			"Vector2",
			"Color3",
			"UDim",
			"UDim2",
			"Ray",
			"BrickColor",
			"OverlapParams",
			"RaycastParams",
			"Axes",
			"Random",
			"Region3",
			"Rect",
			"TweenInfo",
			"collectgarbage",
			"not",
			"utf8",
			"pcall",
			"xpcall",
			"_G",
			"setmetatable",
			"getmetatable",
			"os",
			"pairs",
			"ipairs",
		},
		Operators = {
			"#",
			"+",
			"-",
			"*",
			"%",
			"/",
			"^",
			"=",
			"~",
			"<",
			">",
		},
	},

	DefaultColors = { -- theme
		Default = "CatpucciniMocha_Default",
		Numbers = "CatpucciniMocha_Numbers",
		Boolean = "CatpucciniMocha_Boolean",
		Operator = "CatpucciniMocha_Operator",
		Lua = "CatpucciniMocha_Lua",
		Rbx = "CatpucciniMocha_Rbx",
		String = "CatpucciniMocha_String",
		Comment = "CatpucciniMocha_Comment",
		Null = "CatpucciniMocha_Null",
		Call = "CatpucciniMocha_Call",
		SelfCall = "CatpucciniMocha_SelfCall",
		LocalProperty = "CatpucciniMocha_LocalProperty",
	},
}

local function CreateKeywordSet(KeywordList)
	local KeywordSet = {}
	for _, Keyword in ipairs(KeywordList) do
		KeywordSet[Keyword] = true
	end
	return KeywordSet
end

local LuaSet = CreateKeywordSet(Highlighter.Keywords.Lua)
local RbxSet = CreateKeywordSet(Highlighter.Keywords.Rbx)
local OperatorsSet = CreateKeywordSet(Highlighter.Keywords.Operators)

local function GetHighlight(Tokens, Index, Colors)
	local Token = Tokens[Index]

	if tonumber(Token) then
		return Colors.Numbers
	elseif Token == "nil" then
		return Colors.Null
	elseif Token:sub(1, 2) == "--" then
		return Colors.Comment
	elseif OperatorsSet[Token] then
		return Colors.Operator
	elseif LuaSet[Token] then
		return Colors.Lua
	elseif RbxSet[Token] then
		return Colors.Rbx
	elseif Token:sub(1, 1) == '"' or Token:sub(1, 1) == "'" then
		return Colors.String
	elseif Token == "true" or Token == "false" then
		return Colors.Boolean
	end

	if Tokens[Index + 1] == "(" then
		if Tokens[Index - 1] == ":" then
			return Colors.SelfCall
		end

		return Colors.Call
	end

	if Tokens[Index - 1] == "." then
		if Tokens[Index - 2] == "Enum" then
			return Colors.Rbx
		end

		return Colors.LocalProperty
	end

	return nil
end

local function Tokenize(Source)
	local Tokens = {}
	local CurrentToken = ""

	local InString = false
	local InComment = false
	local CommentPersist = false

	local function Push(Token)
		if Token ~= "" then
			table.insert(Tokens, Token)
		end
	end

	for Index = 1, #Source do
		local Character = Source:sub(Index, Index)

		if InComment then
			if Character == "\n" and not CommentPersist then
				Push(CurrentToken)
				Push(Character)
				CurrentToken = ""

				InComment = false
			elseif Source:sub(Index - 1, Index) == "]]" and CommentPersist then
				CurrentToken = CurrentToken .. Character

				Push(CurrentToken)
				CurrentToken = ""

				InComment = false
				CommentPersist = false
			else
				CurrentToken = CurrentToken .. Character
			end
		elseif InString then
			CurrentToken = CurrentToken .. Character

			if (Character == InString and Source:sub(Index - 1, Index - 1) ~= "\\") or Character == "\n" then
				Push(CurrentToken)
				CurrentToken = ""

				InString = false
			end
		else
			if Source:sub(Index, Index + 1) == "--" then
				Push(CurrentToken)
				CurrentToken = "-"
				InComment = true
				CommentPersist = Source:sub(Index + 2, Index + 3) == "[["
			elseif Character == '"' or Character == "'" then
				Push(CurrentToken)
				CurrentToken = Character
				InString = Character
			elseif OperatorsSet[Character] then
				Push(CurrentToken)
				Push(Character)
				CurrentToken = ""
			elseif Character:match("[%w_]") then
				CurrentToken = CurrentToken .. Character
			else
				Push(CurrentToken)
				Push(Character)
				CurrentToken = ""
			end
		end
	end

	Push(CurrentToken)

	return Tokens
end

function Highlighter:Run(Source, NewColors)
	local Colors = table.clone(self.DefaultColors)

	if NewColors ~= nil then
		for Name, Color in next, NewColors do
			Colors[Name] = Color
		end
	end

	local Tokens = Tokenize(Source)
	local Lines = { {} }

	for Index, Token in ipairs(Tokens) do
		local Color = GetHighlight(Tokens, Index, Colors)

		local PartIndex = 0
		for Part in (Token .. "\n"):gmatch("(.-)\n") do
			PartIndex += 1

			if PartIndex > 1 then
				table.insert(Lines, {})
			end

			if Part ~= "" then
				table.insert(Lines[#Lines], {
					Text = Part,
					Color = Color or self.DefaultColors.Default,
				})
			end
		end
	end

	return Lines
end

return Highlighter
