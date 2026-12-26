--[[
	apple squircle render

	with editableimage

	 this can be laggy with animations


]]

local AssetService = game:GetService("AssetService")

local Types = require(script.Parent.Parent.Parent.types)
local Creator: Types.CreatorType

local AppleCurve = {
	{
		Vector2.new(1.528665, 0),
		Vector2.new(1.088493, 0),
		Vector2.new(0.868407, 0),
		Vector2.new(0.669934, 0.065496),
	},
	{
		Vector2.new(0.631494, 0.074911),
		Vector2.new(0.502159, 0.121985),
		Vector2.new(0.386550, 0.196463),
		Vector2.new(0.291507, 0.291507),
	},
}
local CircleCurve = {
	{
		Vector2.new(1, 0),
		Vector2.new(0.871620, 0),
		Vector2.new(0.744425, 0.024727),
		Vector2.new(0.625393, 0.072816),
	},
	{
		Vector2.new(0.625393, 0.072816),
		Vector2.new(0.500897, 0.123116),
		Vector2.new(0.387834, 0.197949),
		Vector2.new(0.292893, 0.292893),
	},
}

local SmoothExtent = 0.528665
local SmoothSteps = 4
local CurveSteps = 6
local SubtractCurveSteps = 12
local SubSamples = 4
local OutlineThickness = 0
local Resolutions = { 16, 32, 64 }
local Oversample = 2 -- * Pixels of the image per pixel of the radius. 1.5 = about 1.8x less pixels and a bit softer, 1 = 4x less * --
local GlassSideAlpha = 0
local MaxStrokeCorner = 500

local Cache = {}
local TypeCache = {}

local Fallback = {
	Image = "rbxassetid://111665032676235",
	Rect = Rect.new(1024 / 2, 1024 / 2, 1024 / 2, 1024 / 2),
	Radius = 1024 / 2,
}

local DynamicShapeModule: Types.DynamicShapeModuleType = {
	New = nil,
	Init = nil,

	--Supported = nil,

	Shapes = {
		["SquircleH-BorderWhite"] = {
			Image = "rbxassetid://130825644148273",
			Rect = Rect.new(1024 / 2, 650 / 2, 1024 / 2, 650 / 2),
			Radius = 650 / 2,
		},
		["SquircleH-BorderBlack"] = {
			Image = "rbxassetid://115360344805540",
			Rect = Rect.new(1024 / 2, 650 / 2, 1024 / 2, 650 / 2),
			Radius = 650 / 2,
		},
		SquircleStroke32 = {
			Image = "rbxassetid://85917276065240",
			Rect = Rect.new(116, 116, 116, 116),
			Radius = 160 / 2,
		},
		SquircleStroke42 = {
			Image = "rbxassetid://89860288089529",
			Rect = Rect.new(116, 116, 116, 116),
			Radius = 160 / 2,
		},
		SquircleStroke56 = {
			Image = "rbxassetid://95750855079222",
			Rect = Rect.new(116, 116, 116, 116),
			Radius = 160 / 2,
		},
	},
}

-- * "SquircleStroke_Outer_12", "SquircleStroke_Inner_1.5-TL-TR" * --
local function ParseType(Type)
	local Side, Width = string.match(Type, "Stroke_(%a+)_([%d%.]+)")
	Width = tonumber(Width)

	local Style = string.find(Type, "Subtract") and "Subtract"
		or string.find(Type, "Outline") and "Outline"
		or string.find(Type, "Glass") and "Glass"
		or "Fill"

	if Width and (Side == "Outer" or Side == "Inner") then
		Style = Side
	else
		Width = nil
	end

	if Type == "Square" then
		return Style, { TL = false, TR = false, BL = false, BR = false }, Width
	end

	local HasMask = string.find(Type, "-[TB][LR]") ~= nil
	local Corners = {}

	for _, Corner in next, { "TL", "TR", "BL", "BR" } do
		Corners[Corner] = not HasMask or string.find(Type, "-" .. Corner, 1, true) ~= nil
	end

	return Style, Corners, Width
end

local function GetTypeInfo(Type)
	local Parsed = TypeCache[Type]
	if not Parsed then
		Parsed = { ParseType(Type) }
		TypeCache[Type] = Parsed
	end

	return Parsed[1], Parsed[2], Parsed[3]
end

local function BuildCorner(Radius, SmoothX, SmoothY, Steps)
	local function BuildHalf(Smooth)
		local Points = {}

		for Segment = 1, 2 do
			local P = {}
			for i = 1, 4 do
				P[i] = CircleCurve[Segment][i]:Lerp(AppleCurve[Segment][i], Smooth) * Radius
			end

			for Step = 0, Steps do
				local T = Step / Steps
				local M = 1 - T

				table.insert(Points, P[1] * (M ^ 3) + P[2] * (3 * M * M * T) + P[3] * (3 * M * T * T) + P[4] * (T ^ 3))
			end
		end

		return Points
	end

	local Points = BuildHalf(SmoothX)
	local Side = BuildHalf(SmoothY)

	for i = #Side - 1, 1, -1 do
		table.insert(Points, Vector2.new(Side[i].Y, Side[i].X))
	end

	return Points
end

local function InsetCorner(Points, Thickness)
	local Result = table.create(#Points)

	for i, Point in next, Points do
		local Tangent = Points[math.min(i + 1, #Points)] - Points[math.max(i - 1, 1)]
		local Normal = Vector2.new(Tangent.Y, -Tangent.X).Unit

		Result[i] = Point + Normal * Thickness
	end

	return Result
end

local function GetDistance(Point, Points)
	local Result = math.huge

	for i = 1, #Points - 1 do
		local A, B = Points[i], Points[i + 1]
		local DX, DY = B.X - A.X, B.Y - A.Y
		local Length = DX * DX + DY * DY
		local T = Length > 0 and math.clamp(((Point.X - A.X) * DX + (Point.Y - A.Y) * DY) / Length, 0, 1) or 0
		local X, Y = Point.X - A.X - DX * T, Point.Y - A.Y - DY * T

		Result = math.min(Result, math.sqrt(X * X + Y * Y))
	end

	return Result
end

local function OffsetStroke(Points, Thickness)
	local Result = {}

	for _, Point in next, InsetCorner(Points, Thickness) do
		local Last = Result[#Result]
		local IsForward = not Last or (Thickness < 0) or (Point.X <= Last.X and Point.Y >= Last.Y)

		if IsForward and GetDistance(Point, Points) >= math.abs(Thickness) * 0.998 - 0.02 then
			table.insert(Result, Point)
		end
	end

	return Result
end

local function SampleEdges(Points, Rows)
	local Edges = table.create(Rows * SubSamples, 0)
	local First, Last = Points[1], Points[#Points]
	local Segment = 1

	for i = 1, Rows * SubSamples do
		local Y = (i - 0.5) / SubSamples

		if Y < First.Y then
			Edges[i] = math.huge
		elseif Y >= Last.Y then
			Edges[i] = Last.X
		else
			while Segment < #Points - 1 and Points[Segment + 1].Y < Y do
				Segment += 1
			end

			local A, B = Points[Segment], Points[Segment + 1]
			local Alpha = B.Y ~= A.Y and (Y - A.Y) / (B.Y - A.Y) or 1

			Edges[i] = A.X + (B.X - A.X) * Alpha
		end
	end

	return Edges
end

-- * One pixel is white and transparent: the color of the pixels that are not visible is white, so the edges don't get dark when the image is stretched * --
local ClearPixels, ClearSize = nil, 0

local function GetTransparent(Bytes)
	if ClearSize < Bytes then
		local Template = buffer.create(Bytes)
		buffer.writeu32(Template, 0, 0x00FFFFFF)

		local Filled = 4
		while Filled < Bytes do
			local Count = math.min(Filled, Bytes - Filled)
			buffer.copy(Template, Filled, Template, 0, Count)
			Filled += Count
		end

		ClearPixels, ClearSize = Template, Bytes
	end

	return ClearPixels
end

local function Render(Style, Corners, Radius, SmoothX, SmoothY, Thickness)
	local ExtentX = math.ceil(Radius * (1 + SmoothExtent * SmoothX))
	local ExtentY = math.ceil(Radius * (1 + SmoothExtent * SmoothY))
	local Pad = math.ceil(Thickness) + 1

	if Style == "Outer" then
		ExtentX = math.ceil(Radius * (1 + SmoothExtent * SmoothX) + Thickness)
		ExtentY = math.ceil(Radius * (1 + SmoothExtent * SmoothY) + Thickness)
	elseif Style == "Inner" then
		ExtentX = math.max(ExtentX, Pad)
		ExtentY = math.max(ExtentY, Pad)
	end

	local Left = (Corners.TL or Corners.BL) and ExtentX or Pad
	local Right = (Corners.TR or Corners.BR) and ExtentX or Pad
	local Top = (Corners.TL or Corners.TR) and ExtentY or Pad
	local Bottom = (Corners.BL or Corners.BR) and ExtentY or Pad

	local Width = Left + Right + 2
	local Height = Top + Bottom + 2
	local Rows = math.max(Top, Bottom) + 1

	local IsStroke = Style == "Outer" or Style == "Inner"
	local Steps = (Style == "Subtract" or IsStroke) and SubtractCurveSteps or CurveSteps
	local Curve = BuildCorner(Radius, SmoothX, SmoothY, Steps)
	local Sharp = { Vector2.zero, Vector2.zero }

	local RoundOuter = SampleEdges(Curve, Rows)
	local SharpOuter = SampleEdges(Sharp, Rows)
	local RoundInner, SharpInner

	if Style == "Subtract" then
		RoundOuter = SampleEdges(BuildCorner(Radius, 0, 0, Steps), Rows)
		RoundInner = SampleEdges(Curve, Rows)
		SharpInner = SharpOuter
	elseif Style == "Outer" then
		local Offset = Vector2.new(Thickness, Thickness)
		local Shifted = table.create(#Curve)
		for i, Point in next, Curve do
			Shifted[i] = Point + Offset
		end

		RoundOuter = SampleEdges(OffsetStroke(Shifted, -Thickness), Rows)
		RoundInner = SampleEdges(Shifted, Rows)
		SharpInner = SampleEdges({ Offset, Offset }, Rows)
	elseif Style == "Inner" then
		local Corner = Vector2.new(Thickness, Thickness)
		local Inset = Thickness < Radius * 0.9 and OffsetStroke(Curve, Thickness) or {}

		if #Inset < 2 then
			Inset = { Corner, Corner }
		end

		RoundInner = SampleEdges(Inset, Rows)
		SharpInner = SampleEdges({ Corner, Corner }, Rows)
	elseif Style ~= "Fill" then
		RoundInner = SampleEdges(InsetCorner(Curve, Thickness), Rows)
		SharpInner = SampleEdges({ Vector2.new(Thickness, Thickness), Vector2.new(Thickness, Thickness) }, Rows)
	end

	-- * Fill starts opaque and the outside of the corners is cleared, the others start transparent * --
	-- * so only the thin anti-aliased edge has to be written pixel by pixel * --
	local IsOpaque = Style == "Fill"
	local Pixels = buffer.create(Width * Height * 4)
	local Clear = GetTransparent(IsOpaque and Width * 4 or Width * Height * 4)

	if IsOpaque then
		buffer.fill(Pixels, 0, 255)
	else
		buffer.copy(Pixels, 0, Clear, 0, Width * Height * 4)
	end

	local Quadrants = {
		{ IsRight = false, IsBottom = false, Corner = "TL" },
		{ IsRight = true, IsBottom = false, Corner = "TR" },
		{ IsRight = false, IsBottom = true, Corner = "BL" },
		{ IsRight = true, IsBottom = true, Corner = "BR" },
	}

	local MaxRows = 0
	for _, Quadrant in next, Quadrants do
		Quadrant.Outer = Corners[Quadrant.Corner] and RoundOuter or SharpOuter
		Quadrant.Inner = Corners[Quadrant.Corner] and RoundInner or SharpInner
		Quadrant.SizeX = (Quadrant.IsRight and Right or Left) + 1
		Quadrant.SizeY = (Quadrant.IsBottom and Bottom or Top) + 1
		MaxRows = math.max(MaxRows, Quadrant.SizeY)
	end

	local Alphas = table.create(math.max(Left, Right) + 2, 0)

	-- * Rows of the four corners are the same when they have the same shape, so a row is calculated once * --
	for LocalY = 0, MaxRows - 1 do
		local LastOuter, LastInner, LastSizeX, Start, Stop

		for _, Quadrant in next, Quadrants do
			if LocalY < Quadrant.SizeY then
				local Outer, Inner, SizeX = Quadrant.Outer, Quadrant.Inner, Quadrant.SizeX

				if Outer ~= LastOuter or Inner ~= LastInner or SizeX ~= LastSizeX then
					LastOuter, LastInner, LastSizeX = Outer, Inner, SizeX

					local Base = LocalY * SubSamples
					local Min, Max = math.huge, 0
					local OuterMax, InnerMin = 0, math.huge

					for Sample = 1, SubSamples do
						local Edge = Outer[Base + Sample]
						Min = math.min(Min, Edge)
						OuterMax = math.max(OuterMax, Edge)
						Max = math.max(Max, Edge, Inner and Inner[Base + Sample] or 0)

						if Inner then
							InnerMin = math.min(InnerMin, Inner[Base + Sample])
						end
					end

					Start = math.clamp(math.floor(Min), 0, SizeX)
					Stop = math.clamp(math.ceil(Max), Start, SizeX)

					-- * Pixels that are inside the shape for every sub sample are solid, no need to count them * --
					local SolidFrom, SolidTo = math.huge, -1
					if Inner and Style ~= "Glass" then
						SolidFrom, SolidTo = math.ceil(OuterMax), math.floor(InnerMin) - 1
					end

					for X = Start, Stop - 1 do
						if X >= SolidFrom and X <= SolidTo then
							Alphas[X] = 255
							continue
						end

						local Coverage = 0

						for Sample = 1, SubSamples do
							local Value = math.clamp(X + 1 - Outer[Base + Sample], 0, 1)
							if Inner then
								Value = math.max(Value - math.clamp(X + 1 - Inner[Base + Sample], 0, 1), 0)
							end

							Coverage += Value
						end

						local Alpha = math.clamp(Coverage / SubSamples, 0, 1)
						if Style == "Glass" then
							Alpha *= GlassSideAlpha + (1 - GlassSideAlpha) * (X / math.max(X + LocalY, 1))
						end

						Alphas[X] = math.floor(Alpha * 255 + 0.5)
					end
				end

				local IsRight = Quadrant.IsRight
				local Y = Quadrant.IsBottom and Height - 1 - LocalY or LocalY
				local Row = Y * Width * 4

				-- * Transparent pixels in front of the edge, one copy * --
				if IsOpaque and Start > 0 then
					buffer.copy(Pixels, IsRight and Row + (Width - Start) * 4 or Row, Clear, 0, Start * 4)
				end

				for X = Start, Stop - 1 do
					buffer.writeu8(Pixels, Row + (IsRight and Width - 1 - X or X) * 4 + 3, Alphas[X])
				end
			end
		end
	end

	local Size = Vector2.new(Width, Height)
	local Success, EditableImage = pcall(function()
		return AssetService:CreateEditableImage({ Size = Size })
	end)

	if not Success or not EditableImage then
		return nil
	end

	EditableImage:WritePixelsBuffer(Vector2.zero, Size, Pixels)

	return {
		Content = Content.fromObject(EditableImage),
		Rect = Rect.new(Left, Top, Left + 2, Top + 2),
		Radius = Radius,
	}
end

local function GetShape(Type, Radius, X, Y)
	if DynamicShapeModule.Shapes[Type] then
		return DynamicShapeModule.Shapes[Type]
	end

	local Style, Corners, Width = GetTypeInfo(Type)

	if Style == "Inner" and Width * 2 >= math.min(X, Y) then
		Style, Width = "Fill", nil
	end

	if Style == "Outer" then
		X -= Width * 2
		Y -= Width * 2
	end

	Radius = math.max(Radius, 1)

	local Resolution = Resolutions[#Resolutions]
	for _, Value in next, Resolutions do
		if Value >= Radius * Oversample then
			Resolution = Value
			break
		end
	end

	if Width then
		local Longest = Radius * (1 + SmoothExtent) + Width
		Resolution = math.max(math.min(Resolution, math.floor(Radius * MaxStrokeCorner / Longest)), 1)
	end

	local function GetSmooth(Length, IsBothSides)
		local Span = IsBothSides and Length / 2 or Length
		local Smooth = math.clamp((Span / Radius - 1) / SmoothExtent, 0, 1)

		return math.floor(Smooth * SmoothSteps + 0.001) / SmoothSteps
	end

	local SmoothX = GetSmooth(X, (Corners.TL or Corners.BL) and (Corners.TR or Corners.BR))
	local SmoothY = GetSmooth(Y, (Corners.TL or Corners.TR) and (Corners.BL or Corners.BR))

	local Thickness = 0
	if Style == "Outline" or Style == "Glass" then
		Thickness = math.min(math.round(OutlineThickness * Resolution / Radius * 2) / 2, Resolution / 2)
		Thickness = math.max(Thickness, 0.5)
	elseif Width then
		Thickness = math.round(Width * Resolution / Radius * 4) / 4
	end

	local Mask = (Corners.TL and "1" or "0")
		.. (Corners.TR and "1" or "0")
		.. (Corners.BL and "1" or "0")
		.. (Corners.BR and "1" or "0")
	local Key = table.concat({ Style, Mask, Resolution, SmoothX, SmoothY, Thickness }, "_")

	if not Cache[Key] then
		Cache[Key] = Render(Style, Corners, Resolution, SmoothX, SmoothY, Thickness)

		if not Cache[Key] then
			warn("[ DynamicShape ] Failed to create EditableImage")
			return Fallback
		end
	end

	return Cache[Key]
end

function DynamicShapeModule:Init(CreatorObj)
	Creator = CreatorObj
	--self.Supported = Supported

	return self.New
end

function DynamicShapeModule:New(
	Radius,
	Type,
	Properties,
	Children,
	IsButton,
	IsSlice,
	CustomScale,
	CustomSize,
	IsChange
)
	IsChange = IsChange ~= false

	local Wrapper: Types.WrapperType = {
		Radius = Radius or 0,
		Type = Type or "Circle",

		GetRadius = nil,
		GetType = nil,

		SetRadius = nil,
		SetType = nil,
	}

	--[[repeat
		task.wait()
	until Creator.IsLoaded]]

	--print(Creator.EditableSupported)

	local IsTweenPlaying = false
	local TweenId = 0
	local CurrentShape

	if not Creator.EditableSupported and Properties and Properties.ThemeTag then
		--print("Wa")
		Properties.ThemeTag.BackgroundColor3 = Properties.ThemeTag.ImageColor3
		Properties.ThemeTag.BackgroundTransparency = Properties.ThemeTag.ImageTransparency

		Properties.ThemeTag.ImageColor3 = nil
		Properties.ThemeTag.ImageTransparency = nil
	end
	if not Creator.EditableSupported and Properties then
		Properties.BackgroundColor3 = Properties.ImageColor3
		Properties.BackgroundTransparency = Properties.ImageTransparency

		Properties.ImageColor3 = nil
		Properties.ImageTransparency = nil

		--print(Properties.Parent)
	end

	--[[print(
		Properties.ThemeTag and Properties.ThemeTag.ImageColor3,
		Properties.ThemeTag and Properties.ThemeTag.BackgroundColor3
	)]]

	local ImageLabel = Creator:New(
		Creator.EditableSupported and (IsButton and "ImageButton" or "ImageLabel")
			or (IsButton and "TextButton" or "Frame"),
		{
			Image = Creator.EditableSupported and "" or nil, --
			ScaleType = Creator.EditableSupported and (IsSlice ~= false and "Slice" or nil) or nil,
			SliceScale = Creator.EditableSupported and 1 or nil, --
			ThemeTag = Properties and Properties.ThemeTag or nil,
			BackgroundTransparency = Creator.EditableSupported and 1 or nil,
		},
		Children
	)

	local UICorner
	if not Creator.EditableSupported then
		UICorner = Creator:New("UICorner", {
			CornerRadius = UDim.new(0, Wrapper.Radius),
			Parent = ImageLabel,
		})
	end

	local function ApplyShape(Shape)
		if Shape == CurrentShape then
			return
		end
		CurrentShape = Shape

		if Shape.Content then
			ImageLabel.ImageContent = Shape.Content
		else
			ImageLabel.Image = Shape.Image
		end

		if IsSlice ~= false then
			ImageLabel.SliceCenter = Shape.Rect
		end
	end

	function Wrapper:SetRadius(NewRadius, IsTween, Time, CustomShape)
		Wrapper.Radius = NewRadius
		Wrapper.Type = CustomShape or Wrapper.Type

		if not Creator.EditableSupported then
			if IsTween then
				if not IsTweenPlaying then
					Creator.TweenModule
						:Tween(UICorner, Time, {
							CornerRadius = UDim.new(0, self.Radius),
						}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
						:Play()

					task.spawn(function()
						task.wait(Time)

						IsTweenPlaying = false
					end)
				end

				IsTweenPlaying = true
				--[[TweenId += 1
				local Id = TweenId

				task.delay(Time, function()
					if Id == TweenId then
						IsTweenPlaying = false
						Wrapper:SetRadius(Wrapper.Radius)
					end
				end)]]
			else
				if not IsTweenPlaying then
					if Wrapper.Type == "Squircle-TL-BL" then
						UICorner.TopLeftRadius = UDim.new(0, self.Radius)
						UICorner.TopRightRadius = UDim.new(0, 0)
						UICorner.BottomLeftRadius = UDim.new(0, self.Radius)
						UICorner.BottomRightRadius = UDim.new(0, 0)
					elseif Wrapper.Type == "Squircle-TL-TR" then
						UICorner.TopLeftRadius = UDim.new(0, self.Radius)
						UICorner.TopRightRadius = UDim.new(0, self.Radius)
						UICorner.BottomLeftRadius = UDim.new(0, 0)
						UICorner.BottomRightRadius = UDim.new(0, 0)
					elseif Wrapper.Type == "Squircle-TR-BR" then
						UICorner.TopLeftRadius = UDim.new(0, 0)
						UICorner.TopRightRadius = UDim.new(0, self.Radius)
						UICorner.BottomLeftRadius = UDim.new(0, 0)
						UICorner.BottomRightRadius = UDim.new(0, self.Radius)
					elseif Wrapper.Type == "Squircle-BL-BR" then
						UICorner.TopLeftRadius = UDim.new(0, 0)
						UICorner.TopRightRadius = UDim.new(0, 0)
						UICorner.BottomLeftRadius = UDim.new(0, self.Radius)
						UICorner.BottomRightRadius = UDim.new(0, self.Radius)
					else
						UICorner.CornerRadius = UDim.new(0, self.Radius)
					end
				end
			end
		else
			local Scale = Creator.UIScale * (CustomScale and CustomScale.Scale or 1)
			local X = CustomSize and CustomSize.X or math.round(ImageLabel.AbsoluteSize.X / Scale)
			local Y = CustomSize and CustomSize.Y or math.round(ImageLabel.AbsoluteSize.Y / Scale)

			if X <= 0 or Y <= 0 or (IsTweenPlaying and not IsTween) then
				return Wrapper
			end

			local Style, _, Width = GetTypeInfo(Wrapper.Type)
			local Padding = Style == "Outer" and Width * 2 or 0

			if X <= Padding or Y <= Padding then
				return Wrapper
			end

			local MaxRadius = math.min(X - Padding, Y - Padding) / 2
			local ClampedRadius = math.min(NewRadius, MaxRadius)

			if Width then
				ClampedRadius = math.max(ClampedRadius, 1)
			end

			local OldRadius = CurrentShape and ImageLabel.SliceScale * CurrentShape.Radius
			local Shape
			if IsSlice ~= false then
				Shape = GetShape(Wrapper.Type, ClampedRadius, X, Y)
			else
				Shape = GetShape(Wrapper.Type, NewRadius > 0 and math.min(NewRadius, MaxRadius) or MaxRadius, X, Y)
			end

			ApplyShape(Shape)

			local SliceScale = math.max(ClampedRadius / Shape.Radius, 0.0001)

			if IsTween then
				if OldRadius then
					ImageLabel.SliceScale = math.max(OldRadius / Shape.Radius, 0.0001)
				end

				Creator.TweenModule
					:Tween(ImageLabel, Time, {
						SliceScale = SliceScale,
					}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					:Play()

				IsTweenPlaying = true
				TweenId += 1
				local Id = TweenId

				task.delay(Time, function()
					if Id == TweenId then
						IsTweenPlaying = false
						Wrapper:SetRadius(Wrapper.Radius)
					end
				end)
			else
				ImageLabel.SliceScale = SliceScale
			end
		end

		return Wrapper
	end

	function Wrapper:SetType(NewType)
		Wrapper.Type = NewType or "Circle"

		Wrapper:SetRadius(Wrapper.Radius)

		return Wrapper
	end

	function Wrapper:GetRadius()
		return Wrapper.Radius
	end
	function Wrapper:GetType()
		return Wrapper.Type
	end

	if IsChange then
		Creator:AddSignal(ImageLabel:GetPropertyChangedSignal("AbsoluteSize"), function()
			Wrapper:SetRadius(Wrapper.Radius)
		end)
	end

	for Property, Value in next, Properties or {} do
		if not table.find({ "ThemeTag" }, Property) then
			ImageLabel[Property] = Value
		end
	end

	task.spawn(function()
		--[[repeat
			task.wait()
		until Creator.IsLoaded]]
		Wrapper:SetRadius(Wrapper.Radius)
	end)

	local ImageLabelMeta
	ImageLabelMeta = setmetatable({}, {
		__index = function(_, Key: string)
			if Key == "_Instance" then
				return ImageLabel._Instance
			end
			if Key == "_IsDynamicShape" then
				return true
			end

			local Value = ImageLabel[Key]
			if typeof(Value) == "function" then
				return function(...)
					local Arguments = table.pack(...)
					local First = Arguments[1] == ImageLabelMeta and 2 or 1
					return Value(ImageLabel, table.unpack(Arguments, First, Arguments.n))
				end
			end

			return Value
		end,
		__newindex = function(_, Key: string, Value: any)
			if not Creator.EditableSupported then
				if Key == "ImageColor3" and typeof(Value) == "Color3" then
					ImageLabel.BackgroundColor3 = Value
				elseif Key == "ImageTransparency" and typeof(Value) == "number" then
					ImageLabel.BackgroundTransparency = Value
				elseif Key == "Parent" and typeof(Value) == "table" and Value._Instance then
					ImageLabel.Parent = Value._Instance
				else
					ImageLabel[Key] = Value
				end
			elseif Key == "Parent" and typeof(Value) == "table" and Value._Instance then
				ImageLabel.Parent = Value._Instance
			else
				ImageLabel[Key] = Value
			end
		end,
		__iter = function()
			return next, ImageLabel
		end,
	})

	return ImageLabelMeta, Wrapper
end

return DynamicShapeModule
