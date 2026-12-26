local Types = require(script.Parent.Parent.types)

local Library: Types.LibraryType

local Creator: Types.CreatorType
Creator = {
	CurrentFont = "rbxassetid://12187365364", -- inter
	UIScale = 1,
	UIScaleObject = nil,

	--[[Fonts = {
		Inter = ,
	},]]
	FontObjects = {},

	SetUIScale = nil,
	GenerateGUID = nil,

	EditableSupported = false,

	IsLoaded = false,

	New = nil,
	SetFont = nil,
	CloneRef = nil,
	AddSignal = nil,
	SetColor = nil,
	SetGradient = nil,

	UpdateFont = nil,

	IsExploit = nil,

	GetCursor = nil,

	GetOverflow = nil,
	GetOverflowMultiplier = nil,
	GetStretch = nil,

	HashString = nil,
	LoadAsset = nil,

	ThemeModule = nil,
	LanguageModule = nil,
	TweenModule = nil,
	IconsModule = nil,
	DragModule = nil,
	ColorModule = nil,
	FileSystemModule = nil,
	SignalModule = nil,
	TextModule = nil,

	DefaultProperties = nil,

	DynamicShape = nil,
	Services = nil,

	Signals = {},

	GlobalScale = 1.5, -- dont change

	CurrentInput = nil,
	CurrentMouseInput = nil,
	CurrentInputs = {},

	IsInputExist = nil,
	AddInput = nil,
	RemoveInput = nil,

	IsInputClick = nil,
	IsInputMove = nil,

	CompareInputs = nil,

	IsPointInFrame = nil,

	ScreenRadius = 0,
	GetPaddingByScreenRadius = nil,

	LookAt = nil,

	Init = nil,
}

function Creator:IsExploit()
	return request and true or false
end

function Creator:SetUIScale(Scale) -- :  src/init.luau  :Init()
	self.UIScale = Scale

	if not self.UIScaleObject and Library then
		self.UIScaleObject = self:New("UIScale", {
			Scale = self.UIScale,
			Parent = Library.ScreenGui,
		})
	end

	if self.UIScaleObject then
		self.UIScaleObject.Scale = self.UIScale
	end
end

function Creator:SetFont(Weight: string?, Style: string?)
	return Font.new(
		self.CurrentFont,
		Enum.FontWeight[Weight or "Medium"] :: Enum.FontWeight,
		Enum.FontStyle[Style or "Normal"] :: Enum.FontStyle
	)
end

function Creator:UpdateFont(FontId)
	self.CurrentFont = FontId

	for _, Obj in next, self.FontObjects do
		Obj.FontFace = Font.new(self.CurrentFont, Obj.FontFace.Weight, Obj.FontFace.Style)
	end
end

function Creator:SetColor(Value, Transparency)
	if typeof(Value) == "Color3" then
		return {
			_Type = "Color3",
			Color = Value,
			Transparency = Transparency or 0,
		}
	end

	if typeof(Value) == "string" then
		return {
			_Type = "ThemeRef",
			Ref = Value,
			Transparency = Transparency,
		}
	end

	return
end

function Creator:SetGradient(ColorSeq, TransparencySeq)
	if typeof(ColorSeq[1].Color) == "Color3" then
		return {
			_Type = "Gradient",
			ColorSeq = ColorSeq,
			TransparencySeq = TransparencySeq or 0,
		}
	end

	if typeof(ColorSeq[1].Color) == "string" then
		return {
			_Type = "GradientThemeRef",
			RefSeq = ColorSeq,
			TransparencySeq = TransparencySeq,
		}
	end

	return
end

function Creator:AddSignal(Signal, Function)
	local Connection = Signal:Connect(Function)
	table.insert(Creator.Signals, Connection)
	return Connection
end

function Creator:GenerateGUID()
	local Template = "xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx"

	return (
		Template:gsub("[xy]", function(Char)
			local Random = math.random(0, 15)

			if Char == "y" then
				Random = bit32.bor(bit32.band(Random, 0x3), 0x8)
			end

			return string.format("%x", Random)
		end)
	)
end

function Creator:GetCursor(Input)
	local TopLeft, _RightBottom = Creator.Services.GuiService:GetGuiInset()

	return Creator.Services.UserInputService.MouseEnabled
			and Creator.Services.UserInputService:GetMouseLocation() - TopLeft
		or Input.Position
end

function Creator:GetOverflow(Pos: number): number
	if Pos < 0 then
		return Pos
	end
	return math.max(Pos - 1, 0)
end

function Creator:GetOverflowMultiplier(Overflow: number): number
	return 1 + math.abs(Overflow) ^ (1 / 2.2)
end

function Creator:GetStretch(Pos: number, Width: number): number
	local OverflowPx = (Pos - math.clamp(Pos, 0, 1)) * Width
	if OverflowPx == 0 then
		return 0
	end

	return OverflowPx / Creator:GetOverflowMultiplier(OverflowPx)
end

function Creator:IsInputClick(Input)
	return Input.UserInputType == Enum.UserInputType.Touch or Input.UserInputType == Enum.UserInputType.MouseButton1
end
function Creator:IsInputMove(Input)
	return Input.UserInputType == Enum.UserInputType.Touch or Input.UserInputType == Enum.UserInputType.MouseMovement
end

function Creator:IsInputExist(Input)
	if
		self.Services.UserInputService.MouseEnabled
		and (
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.MouseMovement
		)
	then
		return self.CurrentMouseInput
	end

	--[[if HoldID then
		for _, Input in next, self.CurrentInputs do
			if Input.ID == HoldID then
				return true
			end
		end
	end]]

	if self.CurrentInputs[Input] then
		return true
	end

	return false
end

function Creator:IsPointInFrame(Position, Frame)
	local FramePosition = Frame.AbsolutePosition
	local FrameSize = Frame.AbsoluteSize

	return Position.X >= FramePosition.X
		and Position.X <= FramePosition.X + FrameSize.X
		and Position.Y >= FramePosition.Y
		and Position.Y <= FramePosition.Y + FrameSize.Y
end

function Creator:AddInput(Input)
	if
		self.Services.UserInputService.MouseEnabled
		and (
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.MouseMovement
		)
	then
		--print("A")
		self.CurrentMouseInput = Input

		return Input
	end

	if self.CurrentInputs[Input] then
		return
	end

	self.CurrentInputs[Input] = { ID = self:GenerateGUID() }
	return Input
end

function Creator:RemoveInput(Input)
	if
		self.Services.UserInputService.MouseEnabled
		and (
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.MouseMovement
		)
	then
		self.CurrentMouseInput = nil

		return nil
	end

	if self.CurrentInputs[Input] then
		self.CurrentInputs[Input] = nil
	end

	return nil
end

function Creator:CompareInputs(Input1, Input2)
	--print(Input1, Input2)
	if not (Input1 and Input2) then
		return false
	end

	local IsTouch = Input2.UserInputType == Enum.UserInputType.Touch
	local IsMouseClick = Input2.UserInputType == Enum.UserInputType.MouseButton1
		or Input2.UserInputType == Enum.UserInputType.MouseMovement

	--print(IsMouseClick)

	if not (IsTouch or IsMouseClick) then
		return false
	end

	if IsTouch and Input1 ~= Input2 then
		return false
	end

	if IsTouch ~= (Input1.UserInputType == Enum.UserInputType.Touch) then
		return false
	end

	return true
end

function Creator:LookAt(PointA, PointB)
	local Delta = PointB - PointA

	return {
		Rotation = math.deg(math.atan2(Delta.Y, Delta.X)),
		Length = Delta.Magnitude,
		Position = (PointA + PointB) / 2,
	}
end

function Creator:GetPaddingByScreenRadius(Radius, Offset)
	local Calibrate = Library.ScreenGui:FindFirstChild("Calibrate")
	self.ScreenRadius = Library.ScreenGui.AbsoluteSize.X - Calibrate.AbsolutePosition.X

	return math.max(self.ScreenRadius - Radius, Offset or 0)
end

function Creator:HashString(String: string): string
	local hash = 5381

	for i = 1, #String do
		local charCode = string.byte(String, i)
		hash = bit32.band(bit32.lshift(hash, 5) + hash + charCode, 0xFFFFFFFF)
	end

	return string.format("%08x", hash)
end

--[[local function GetImageExtension(Url)
	local Path = tostring(Url or ""):match("^[^?#]*") or ""
	local Filename = Path:match("([^/]+)$")
	local Extension = Filename and Filename:match("(%.[%w]+)$")

	return Extension and string.lower(Extension) or ""
end]]

function Creator:LoadAsset(Url)
	if self:IsExploit() then
		local Success, Result = pcall(function()
			return request({ Url = Url, Method = "GET", Headers = { ["User-Agent"] = "Mozilla/5.0" } })
		end)
		if Success and Result then
			local Filename = "cache/" .. self:HashString(Url)
			self.FileSystemModule:WriteFile(Filename, Result.Body)

			return getcustomasset(Filename)
		end

		return ""
	end

	return ""
end

function Creator:Init(LibraryObj: Types.LibraryType)
	Library = LibraryObj

	self.CloneRef = require(script.CloneRef).CloneRef
	self.Services = require(script.Services)(Creator)

	--

	self.IsLoaded = false

	local Success, Result = pcall(function()
		return self.Services.AssetService:CreateEditableImage({ Size = Vector2.new(64, 64) })
	end)

	if Success and Result then
		--self.EditableSupported = true
		self.IsLoaded = true
	else
		self.EditableSupported = false
		self.IsLoaded = true
		--warn("EditableImage creation failed:", img)
	end

	--

	repeat
		task.wait()
	until self.IsLoaded

	--print("Loaded:", Result, Success, self.EditableSupported)

	self.New = require(script.New):Init(Creator)

	self.DefaultProperties = require(script.DefaultProperties)(Creator)
	self.DynamicShape = require(script.DynamicShape):Init(Creator)

	self.SignalModule = require(script.Signal):Init(self)
	self.ThemeModule = require(script.Theme):Init(self, LibraryObj)
	self.TweenModule = require(script.Tween):Init(self)
	self.IconsModule = require(script.Icons):Init(self)
	self.DragModule = require(script.Drag):Init(self)
	self.ColorModule = require(script.Color)
	self.FileSystemModule = require(script.FileSystem):Init(Library, self)
	self.TextModule = require(script.Text):Init(self)
	self.LanguageModule = require(script.Language):Init(self)

	--

	local CurInput = Creator:GenerateGUID()

	self.Services.UserInputService.InputBegan:Connect(function(Input)
		task.defer(function()
			if self:IsInputClick(Input) and not self:IsInputExist(Input) then
				Creator.CurrentInput = CurInput

				self:AddInput(Input)
			end
		end)
	end)

	self.Services.UserInputService.InputChanged:Connect(function(Input)
		task.defer(function()
			if self:IsInputMove(Input) and not self:IsInputExist(Input) then
				Creator.CurrentInput = CurInput

				--self:AddInput(Input)
			end
		end)
	end)

	self.Services.UserInputService.InputEnded:Connect(function(Input)
		if self:IsInputClick(Input) and self:IsInputExist(Input) then
			Creator.CurrentInput = nil

			self:RemoveInput(Input)
		end
	end)

	return self
end

return Creator
