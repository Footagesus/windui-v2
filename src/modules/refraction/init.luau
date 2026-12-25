--[[
    src/modules/creator/Refraction.luau

    Refraction
    Renders the scene below a GuiObject as it is seen through a refracting squircle glass

    Refraction.Render(Glass, Layers, Options, Target) -> EditableImage
    Refraction.Bind(Glass, Layers, Options)           -> Controller (auto update)
    Refraction.CollectLayers(Root, Glass)             -> { GuiObject } (back to front)

    Layers are drawn in the given order, first one is the lowest.
    Supported: Frame (color, transparency, UICorner), ImageLabel / ImageButton with EditableImage
    (Stretch, Fit, Crop, Slice, ImageColor3, ImageTransparency). Rotation is ignored.
]]

local AssetService = game:GetService("AssetService")
local RunService = game:GetService("RunService")

local AppleCurve = {
	{ { 1.528665, 0 }, { 1.088493, 0 }, { 0.868407, 0 }, { 0.669934, 0.065496 } },
	{ { 0.631494, 0.074911 }, { 0.502159, 0.121985 }, { 0.386550, 0.196463 }, { 0.291507, 0.291507 } },
}
local CircleCurve = {
	{ { 1, 0 }, { 0.871620, 0 }, { 0.744425, 0.024727 }, { 0.625393, 0.072816 } },
	{ { 0.625393, 0.072816 }, { 0.500897, 0.123116 }, { 0.387834, 0.197949 }, { 0.292893, 0.292893 } },
}

local SmoothExtent = 0.528665
local CurveSteps = 8
local MaxImageSize = 1024
local MapCacheSize = 8
local MapStride = 12

local Debug = false

local Defaults = {
	Radius = 28,
	Bezel = 18,
	Thickness = 14,
	IOR = 1.5,
	Strength = 1,
	Blur = 0,
	Dispersion = 0,
	Specular = 0,
	SpecularAngle = math.rad(-45),
	Saturation = 1,
	Tint = Color3.new(1, 1, 1),
	TintAlpha = 0,
	Background = nil,
	Scale = 1,
	MinSize = 256,
	MaxSize = 512,
	UIScale = 1,
	MaxFps = 30,
	MotionSize = 160,
	SettleTime = 0.2,
	Dynamic = nil,
	Debug = false,
	CacheScene = true,
	SettleFrames = 8,
	MaxCachePixels = 1200000,
	Continuous = false,
	Static = nil,
	HoldTime = 2,
	ImageRefresh = 1,
}

local Maps = {}
local MapOrder = {}
local Warned = setmetatable({}, { __mode = "k" })
local ImageCache = setmetatable({}, { __mode = "k" })
local Sprites = setmetatable({}, { __mode = "k" })
local StaticSets = setmetatable({}, { __mode = "k" })
local White = Color3.new(1, 1, 1)
local Scratch

local Refraction = {}

local function Merge(Options)
	local Settings = table.clone(Defaults)

	if Options then
		for Key, Value in next, Options do
			Settings[Key] = Value
		end
	end

	return Settings
end

local function BuildHalf(Smooth, Radius)
	local Xs, Ys = {}, {}

	for Segment = 1, 2 do
		local P = {}
		for i = 1, 4 do
			local C, A = CircleCurve[Segment][i], AppleCurve[Segment][i]
			P[i] = { (C[1] + (A[1] - C[1]) * Smooth) * Radius, (C[2] + (A[2] - C[2]) * Smooth) * Radius }
		end

		for Step = 0, CurveSteps do
			local T = Step / CurveSteps
			local M = 1 - T
			local A, B, C, D = M ^ 3, 3 * M * M * T, 3 * M * T * T, T ^ 3

			table.insert(Xs, P[1][1] * A + P[2][1] * B + P[3][1] * C + P[4][1] * D)
			table.insert(Ys, P[1][2] * A + P[2][2] * B + P[3][2] * C + P[4][2] * D)
		end
	end

	return Xs, Ys
end

local function BuildOutline(Radius, SmoothX, SmoothY, Big)
	if Radius < 0.5 then
		return { Big, 0, 0 }, { 0, 0, Big }
	end

	local HX, HY = BuildHalf(SmoothX, Radius)
	local VX, VY = BuildHalf(SmoothY, Radius)
	local Xs, Ys = { Big }, { 0 }

	for i = 1, #HX do
		table.insert(Xs, HX[i])
		table.insert(Ys, HY[i])
	end

	for i = #VX - 1, 1, -1 do
		table.insert(Xs, VY[i])
		table.insert(Ys, VX[i])
	end

	table.insert(Xs, 0)
	table.insert(Ys, Big)

	return Xs, Ys
end

local function BuildMap(Width, Height, Radius, Bezel, Thickness, IOR)
	local R = math.clamp(Radius, 0, math.min(Width, Height) / 2)

	local function GetSmooth(Length)
		return R > 0 and math.clamp((Length / 2 / R - 1) / SmoothExtent, 0, 1) or 0
	end

	local Xs, Ys = BuildOutline(R, GetSmooth(Width), GetSmooth(Height), math.max(Width, Height) * 2)
	local ExtentX, ExtentY = Xs[2], Ys[#Ys - 1]

	local QW, QH = math.ceil(Width / 2), math.ceil(Height / 2)
	local Map = buffer.create(QW * QH * MapStride)

	for i = 0, QW * QH - 1 do
		buffer.writeu8(Map, i * MapStride + 8, 255)
	end

	local Eta = 1 / IOR
	local RimWidth = math.max(Bezel * 0.35, 1.5)
	local MaxDisp = 0

	for QY = 0, QH - 1 do
		for QX = 0, QW - 1 do
			local Px, Py = QX + 0.5, QY + 0.5
			local D, Nx, Ny

			if Px >= ExtentX then
				if Py >= ExtentY and Px < Py then
					D, Nx, Ny = Px, 1, 0
				else
					D, Nx, Ny = Py, 0, 1
				end
			elseif Py >= ExtentY then
				D, Nx, Ny = Px, 1, 0
			else
				local Best, Segment, Qx, Qy = math.huge, 0, 0, 0

				for i = 1, #Xs - 1 do
					local Ax, Ay = Xs[i], Ys[i]
					local Dx, Dy = Xs[i + 1] - Ax, Ys[i + 1] - Ay
					local Length2 = Dx * Dx + Dy * Dy

					if Length2 > 0 then
						local T = math.clamp(((Px - Ax) * Dx + (Py - Ay) * Dy) / Length2, 0, 1)
						local X, Y = Ax + Dx * T, Ay + Dy * T
						local Distance2 = (Px - X) ^ 2 + (Py - Y) ^ 2

						if Distance2 < Best then
							Best, Segment, Qx, Qy = Distance2, i, X, Y
						end
					end
				end

				local Dx, Dy = Xs[Segment + 1] - Xs[Segment], Ys[Segment + 1] - Ys[Segment]
				local Length = math.sqrt(Dx * Dx + Dy * Dy)
				local InX, InY = Dy / Length, -Dx / Length
				local Distance = math.sqrt(Best)
				local IsInside = (Px - Xs[Segment]) * InX + (Py - Ys[Segment]) * InY >= 0

				if IsInside and Distance > 1e-6 then
					D, Nx, Ny = Distance, (Px - Qx) / Distance, (Py - Qy) / Distance
				else
					D, Nx, Ny = IsInside and 0 or -Distance, InX, InY
				end
			end

			if D < Bezel + 0.5 then
				local Index = (QY * QW + QX) * MapStride
				local Mag = 0

				if D > 0 and D < Bezel then
					local T = math.max(D / Bezel, 0.002)
					local U = 1 - T
					local Inner = 1 - U ^ 4
					local Height = Thickness * Inner ^ 0.25
					local Slope = Thickness / Bezel * U ^ 3 * Inner ^ -0.75

					local Len = math.sqrt(1 + Slope * Slope)
					local Cosi = 1 / Len
					local F = Eta * Cosi - math.sqrt(1 - Eta * Eta * (1 - Cosi * Cosi))

					Mag = (-F * Slope / Len) / (Eta - F * Cosi) * Height
					MaxDisp = math.max(MaxDisp, Mag)
				end

				buffer.writef32(Map, Index, Nx * Mag)
				buffer.writef32(Map, Index + 4, Ny * Mag)
				buffer.writeu8(Map, Index + 8, math.floor(math.clamp(D + 0.5, 0, 1) * 255 + 0.5))
				buffer.writeu8(Map, Index + 9, math.floor(math.clamp(1 - D / RimWidth, 0, 1) ^ 2 * 255 + 0.5))
				buffer.writei8(Map, Index + 10, math.round(Nx * 127))
				buffer.writei8(Map, Index + 11, math.round(Ny * 127))
			end
		end
	end

	local Plain = table.create(QH)

	for QY = 0, QH - 1 do
		local QX = QW - 1

		while QX >= 0 do
			local Index = (QY * QW + QX) * MapStride

			if
				buffer.readu8(Map, Index + 8) ~= 255
				or buffer.readu8(Map, Index + 9) ~= 0
				or buffer.readf32(Map, Index) ~= 0
				or buffer.readf32(Map, Index + 4) ~= 0
			then
				break
			end

			QX -= 1
		end

		Plain[QY + 1] = QX + 1
	end

	return { Buffer = Map, Width = QW, Height = QH, MaxDisp = MaxDisp, Plain = Plain }
end

local function GetMap(Width, Height, Radius, Bezel, Thickness, IOR)
	local Key = string.format("%d_%d_%.2f_%.2f_%.2f_%.3f", Width, Height, Radius, Bezel, Thickness, IOR)

	if not Maps[Key] then
		Maps[Key] = BuildMap(Width, Height, Radius, Bezel, Thickness, IOR)
		table.insert(MapOrder, Key)

		if #MapOrder > MapCacheSize then
			Maps[table.remove(MapOrder, 1)] = nil
		end
	end

	return Maps[Key]
end

local function Blend(Scene, Index, R, G, B, A)
	local Inv = 1 - A

	buffer.writef32(Scene, Index, R + buffer.readf32(Scene, Index) * Inv)
	buffer.writef32(Scene, Index + 4, G + buffer.readf32(Scene, Index + 4) * Inv)
	buffer.writef32(Scene, Index + 8, B + buffer.readf32(Scene, Index + 8) * Inv)
	buffer.writef32(Scene, Index + 12, A + buffer.readf32(Scene, Index + 12) * Inv)
end

local function DrawRect(Scene, SW, SH, X0, Y0, X1, Y1, Radius, R, G, B, A)
	local HalfW, HalfH = (X1 - X0) / 2, (Y1 - Y0) / 2
	local CX, CY = X0 + HalfW, Y0 + HalfH
	local InnerW, InnerH = HalfW - Radius, HalfH - Radius

	for Y = math.max(math.floor(Y0), 0), math.min(math.ceil(Y1), SH) - 1 do
		local CoverY = math.clamp(math.min(Y + 1, Y1) - math.max(Y, Y0), 0, 1)

		for X = math.max(math.floor(X0), 0), math.min(math.ceil(X1), SW) - 1 do
			local Cover = CoverY * math.clamp(math.min(X + 1, X1) - math.max(X, X0), 0, 1)

			if Radius > 0 then
				local QX = math.max(math.abs(X + 0.5 - CX) - InnerW, 0)
				local QY = math.max(math.abs(Y + 0.5 - CY) - InnerH, 0)

				if QX > 0 and QY > 0 then
					Cover *= math.clamp(0.5 - (math.sqrt(QX * QX + QY * QY) - Radius), 0, 1)
				end
			end

			local Alpha = A * Cover
			if Alpha >= 1 then
				local Index = (Y * SW + X) * 16

				buffer.writef32(Scene, Index, R)
				buffer.writef32(Scene, Index + 4, G)
				buffer.writef32(Scene, Index + 8, B)
				buffer.writef32(Scene, Index + 12, 1)
			elseif Alpha > 0 then
				Blend(Scene, (Y * SW + X) * 16, R * Alpha, G * Alpha, B * Alpha, Alpha)
			end
		end
	end
end

local function Texel(Pixels, IW, X, Y)
	local Index = (Y * IW + X) * 4
	local A = buffer.readu8(Pixels, Index + 3) / 255

	return buffer.readu8(Pixels, Index) / 255 * A,
		buffer.readu8(Pixels, Index + 1) / 255 * A,
		buffer.readu8(Pixels, Index + 2) / 255 * A,
		A
end

local ColU0, ColU1, ColFX, ColCover = {}, {}, {}, {}

local function DrawImage(Scene, SW, SH, Pixels, IW, SrcX0, SrcY0, SrcX1, SrcY1, X0, Y0, X1, Y1, Tint, Opacity)
	local ScaleX, ScaleY = (SrcX1 - SrcX0) / (X1 - X0), (SrcY1 - SrcY0) / (Y1 - Y0)
	local FromX, ToX = math.max(math.floor(X0), 0), math.min(math.ceil(X1), SW) - 1
	local TintR, TintG, TintB = Tint.R, Tint.G, Tint.B

	if ToX < FromX then
		return
	end

	for X = FromX, ToX do
		local U = math.clamp((X + 0.5 - X0) * ScaleX + SrcX0 - 0.5, SrcX0, SrcX1 - 1)
		local U0 = math.floor(U)

		ColU0[X], ColU1[X], ColFX[X] = U0 * 4, math.min(U0 + 1, SrcX1 - 1) * 4, U - U0
		ColCover[X] = math.clamp(math.min(X + 1, X1) - math.max(X, X0), 0, 1) * Opacity
	end

	for Y = math.max(math.floor(Y0), 0), math.min(math.ceil(Y1), SH) - 1 do
		local CoverY = math.clamp(math.min(Y + 1, Y1) - math.max(Y, Y0), 0, 1)
		local V = math.clamp((Y + 0.5 - Y0) * ScaleY + SrcY0 - 0.5, SrcY0, SrcY1 - 1)
		local Y0i = math.floor(V)
		local FY = V - Y0i
		local Row0, Row1 = Y0i * IW * 4, math.min(Y0i + 1, SrcY1 - 1) * IW * 4
		local Index = (Y * SW + FromX) * 16

		for X = FromX, ToX do
			local C0, C1, FX = ColU0[X], ColU1[X], ColFX[X]
			local P1, P2 = buffer.readu32(Pixels, Row0 + C0), buffer.readu32(Pixels, Row0 + C1)
			local P3, P4 = buffer.readu32(Pixels, Row1 + C0), buffer.readu32(Pixels, Row1 + C1)

			local A1, A2, A3, A4 = P1 // 16777216, P2 // 16777216, P3 // 16777216, P4 // 16777216
			local W1, W2, W3, W4 = (1 - FX) * (1 - FY), FX * (1 - FY), (1 - FX) * FY, FX * FY
			local Alpha = (A1 * W1 + A2 * W2 + A3 * W3 + A4 * W4) / 255

			if Alpha > 0 then
				local Cover = CoverY * ColCover[X]
				Alpha *= Cover

				if Alpha > 0 then
					local K = Cover * (1 / 255)
					local R = (
						(P1 % 256) * A1 * W1
						+ (P2 % 256) * A2 * W2
						+ (P3 % 256) * A3 * W3
						+ (P4 % 256) * A4 * W4
					)
						* K
						* TintR
					local G = (
						(P1 // 256 % 256) * A1 * W1
						+ (P2 // 256 % 256) * A2 * W2
						+ (P3 // 256 % 256) * A3 * W3
						+ (P4 // 256 % 256) * A4 * W4
					)
						* K
						* TintG
					local B = (
						(P1 // 65536 % 256) * A1 * W1
						+ (P2 // 65536 % 256) * A2 * W2
						+ (P3 // 65536 % 256) * A3 * W3
						+ (P4 // 65536 % 256) * A4 * W4
					)
						* K
						* TintB

					local Inv = 1 - Alpha
					buffer.writef32(Scene, Index, R * (1 / 255) + buffer.readf32(Scene, Index) * Inv)
					buffer.writef32(Scene, Index + 4, G * (1 / 255) + buffer.readf32(Scene, Index + 4) * Inv)
					buffer.writef32(Scene, Index + 8, B * (1 / 255) + buffer.readf32(Scene, Index + 8) * Inv)
					buffer.writef32(Scene, Index + 12, Alpha + buffer.readf32(Scene, Index + 12) * Inv)
				end
			end

			Index += 16
		end
	end
end

local function ReadImage(Layer, Refresh)
	local Content = Layer.ImageContent

	if Content.SourceType == Enum.ContentSourceType.Object and Content.Object then
		local Image = Content.Object
		local Now = os.clock()
		local Entry = ImageCache[Image]
		local Size = Image.Size

		if Entry and Now - Entry.Time < Refresh and Entry.Width == Size.X and Entry.Height == Size.Y then
			return Entry.Pixels, Entry.Width, Entry.Height
		end

		local Success, Pixels = pcall(function()
			return Image:ReadPixelsBuffer(Vector2.zero, Size)
		end)

		if Success then
			ImageCache[Image] = { Pixels = Pixels, Width = Size.X, Height = Size.Y, Time = Now }
			return Pixels, Size.X, Size.Y
		end
	end

	if Debug and not Warned[Layer] then
		Warned[Layer] = true
		warn("[ Refraction ] " .. Layer:GetFullName() .. " has no EditableImage, only its background is drawn")
	end

	return nil
end

local DrawLayer

local function DrawSprite(Scene, SW, SH, Layer, X0, Y0, Settings, Sx, Sy)
	local Size, Content = Layer.AbsoluteSize, Layer.ImageContent
	local Object = Content.SourceType == Enum.ContentSourceType.Object and Content.Object

	if not Object then
		return false
	end

	local Sprite = Sprites[Layer]
	if not Sprite then
		Sprite = {}
		Sprites[Layer] = Sprite
	end

	local ScaleType, SliceScale = Layer.ScaleType, Layer.SliceScale
	local IsSame = Sprite.Buffer
		and Sprite.SizeX == Size.X
		and Sprite.SizeY == Size.Y
		and Sprite.Sx == Sx
		and Sprite.UIScale == Settings.UIScale
		and Sprite.Object == Object
		and Sprite.ScaleType == ScaleType
		and Sprite.SliceScale == SliceScale

	if not IsSame then
		local IsStable = not Sprite.Buffer
			or (Sprite.PendingX == Size.X and Sprite.PendingY == Size.Y and Sprite.PendingScale == Sx)

		Sprite.PendingX, Sprite.PendingY, Sprite.PendingScale = Size.X, Size.Y, Sx

		if not IsStable then
			return false
		end

		local W, H = math.max(math.ceil(Size.X * Sx), 1), math.max(math.ceil(Size.Y * Sx), 1)
		local Buffer = buffer.create(W * H * 16)
		local Position = Layer.AbsolutePosition

		DrawLayer(Buffer, W, H, Layer, Position.X, Position.Y, Settings, Sx, Sy, 0, true)

		Sprite.Buffer, Sprite.Width, Sprite.Height = Buffer, W, H
		Sprite.SizeX, Sprite.SizeY, Sprite.Sx, Sprite.UIScale = Size.X, Size.Y, Sx, Settings.UIScale
		Sprite.Object, Sprite.ScaleType, Sprite.SliceScale = Object, ScaleType, SliceScale
	end

	local Tint, Opacity = Layer.ImageColor3, 1 - Layer.ImageTransparency
	local TR, TG, TB = Tint.R * Opacity, Tint.G * Opacity, Tint.B * Opacity
	local Buffer, W, H = Sprite.Buffer, Sprite.Width, Sprite.Height
	local DX, DY = math.round(X0), math.round(Y0)

	for Row = math.max(-DY, 0), math.min(H, SH - DY) - 1 do
		local From, To = math.max(-DX, 0), math.min(W, SW - DX) - 1
		local In = (Row * W + From) * 16
		local Out = ((Row + DY) * SW + DX + From) * 16

		for _ = From, To do
			local A = buffer.readf32(Buffer, In + 12)

			if A > 0 then
				local Alpha = A * Opacity
				local Inv = 1 - Alpha

				buffer.writef32(Scene, Out, buffer.readf32(Buffer, In) * TR + buffer.readf32(Scene, Out) * Inv)
				buffer.writef32(
					Scene,
					Out + 4,
					buffer.readf32(Buffer, In + 4) * TG + buffer.readf32(Scene, Out + 4) * Inv
				)
				buffer.writef32(
					Scene,
					Out + 8,
					buffer.readf32(Buffer, In + 8) * TB + buffer.readf32(Scene, Out + 8) * Inv
				)
				buffer.writef32(Scene, Out + 12, Alpha + buffer.readf32(Scene, Out + 12) * Inv)
			end

			In += 16
			Out += 16
		end
	end

	return true
end

function DrawLayer(Scene, SW, SH, Layer, OriginX, OriginY, Settings, Sx, Sy, Pad, ImageOnly)
	local Position, Size = Layer.AbsolutePosition, Layer.AbsoluteSize
	local X0, Y0 = (Position.X - OriginX) * Sx + Pad, (Position.Y - OriginY) * Sy + Pad
	local X1, Y1 = X0 + Size.X * Sx, Y0 + Size.Y * Sy

	if X1 <= 0 or Y1 <= 0 or X0 >= SW or Y0 >= SH or X1 <= X0 or Y1 <= Y0 then
		return
	end

	if not ImageOnly and Layer.BackgroundTransparency < 1 then
		local Corner = Layer:FindFirstChildOfClass("UICorner")
		local Radius = 0

		if Corner then
			Radius = (
				Corner.CornerRadius.Scale * math.min(Size.X, Size.Y) + Corner.CornerRadius.Offset * Settings.UIScale
			) * Sx
			Radius = math.clamp(Radius, 0, math.min(X1 - X0, Y1 - Y0) / 2)
		end

		local Color = Layer.BackgroundColor3
		DrawRect(Scene, SW, SH, X0, Y0, X1, Y1, Radius, Color.R, Color.G, Color.B, 1 - Layer.BackgroundTransparency)
	end

	if
		not (Layer:IsA("ImageLabel") or Layer:IsA("ImageButton")) or (Layer.ImageTransparency >= 1 and not ImageOnly)
	then
		return
	end

	if not ImageOnly and Settings.StaticSet and Settings.StaticSet[Layer] then
		if DrawSprite(Scene, SW, SH, Layer, X0, Y0, Settings, Sx, Sy) then
			return
		end
	end

	local Pixels, IW, IH = ReadImage(Layer, Settings.ImageRefresh)
	if not Pixels then
		return
	end

	local Tint, Opacity = Layer.ImageColor3, 1 - Layer.ImageTransparency
	if ImageOnly then
		Tint, Opacity = White, 1
	end
	local ScaleType = Layer.ScaleType
	local W, H = X1 - X0, Y1 - Y0

	if ScaleType == Enum.ScaleType.Slice then
		local Center = Layer.SliceCenter
		local K = Layer.SliceScale * Settings.UIScale * Sx
		local L, T, R, B = Center.Min.X, Center.Min.Y, IW - Center.Max.X, IH - Center.Max.Y
		local DL, DT, DR, DB = L * K, T * K, R * K, B * K

		if DL + DR > W then
			local Fit = W / (DL + DR)
			DL, DR = DL * Fit, DR * Fit
		end
		if DT + DB > H then
			local Fit = H / (DT + DB)
			DT, DB = DT * Fit, DB * Fit
		end

		local Xs = { X0, X0 + DL, X1 - DR, X1 }
		local Ys = { Y0, Y0 + DT, Y1 - DB, Y1 }
		if DL > 0 then
			Xs[2] = math.round(Xs[2])
		end
		if DR > 0 then
			Xs[3] = math.round(Xs[3])
		end
		if DT > 0 then
			Ys[2] = math.round(Ys[2])
		end
		if DB > 0 then
			Ys[3] = math.round(Ys[3])
		end

		local SrcX = { 0, L, IW - R, IW }
		local SrcY = { 0, T, IH - B, IH }

		for j = 1, 3 do
			for i = 1, 3 do
				if Xs[i + 1] > Xs[i] and Ys[j + 1] > Ys[j] and SrcX[i + 1] > SrcX[i] and SrcY[j + 1] > SrcY[j] then
					DrawImage(
						Scene,
						SW,
						SH,
						Pixels,
						IW,
						SrcX[i],
						SrcY[j],
						SrcX[i + 1],
						SrcY[j + 1],
						Xs[i],
						Ys[j],
						Xs[i + 1],
						Ys[j + 1],
						Tint,
						Opacity
					)
				end
			end
		end

		return
	end

	local SrcX0, SrcY0, SrcX1, SrcY1 = 0, 0, IW, IH
	local Ratio, DstRatio = IW / IH, W / H

	if ScaleType == Enum.ScaleType.Fit then
		if Ratio > DstRatio then
			local NewH = W / Ratio
			Y0, Y1 = Y0 + (H - NewH) / 2, Y0 + (H + NewH) / 2
		else
			local NewW = H * Ratio
			X0, X1 = X0 + (W - NewW) / 2, X0 + (W + NewW) / 2
		end
	elseif ScaleType == Enum.ScaleType.Crop then
		if Ratio > DstRatio then
			local NewW = IH * DstRatio
			SrcX0, SrcX1 = (IW - NewW) / 2, (IW + NewW) / 2
		else
			local NewH = IW / DstRatio
			SrcY0, SrcY1 = (IH - NewH) / 2, (IH + NewH) / 2
		end
	end

	DrawImage(Scene, SW, SH, Pixels, IW, SrcX0, SrcY0, SrcX1, SrcY1, X0, Y0, X1, Y1, Tint, Opacity)
end

local function BoxBlur(Scene, SW, SH, Radius)
	local Temp = buffer.create(SW * SH * 16)
	local Size = Radius * 2 + 1

	local function Pass(From, To, Count, Step, LineCount, LineStep)
		for Line = 0, LineCount - 1 do
			local Base = Line * LineStep

			for Channel = 0, 3 do
				local Offset = Channel * 4

				local Sum = buffer.readf32(From, Base + Offset) * (Radius + 2)

				for i = 1, Radius - 1 do
					Sum += buffer.readf32(From, Base + math.min(i, Count - 1) * Step + Offset)
				end

				for i = 0, Count - 1 do
					Sum += buffer.readf32(From, Base + math.min(i + Radius, Count - 1) * Step + Offset)
					Sum -= buffer.readf32(From, Base + math.max(i - Radius - 1, 0) * Step + Offset)
					buffer.writef32(To, Base + i * Step + Offset, Sum / Size)
				end
			end
		end
	end

	for _ = 1, 3 do
		Pass(Scene, Temp, SW, 16, SH, SW * 16)
		Pass(Temp, Scene, SH, SW * 16, SW, 16)
	end
end

local function Sample(Scene, SW, SH, X, Y)
	local U, V = math.clamp(X - 0.5, 0, SW - 1), math.clamp(Y - 0.5, 0, SH - 1)
	local X0, Y0 = math.floor(U), math.floor(V)
	local X1, Y1 = math.min(X0 + 1, SW - 1), math.min(Y0 + 1, SH - 1)
	local FX, FY = U - X0, V - Y0

	local I1, I2, I3, I4 = (Y0 * SW + X0) * 16, (Y0 * SW + X1) * 16, (Y1 * SW + X0) * 16, (Y1 * SW + X1) * 16
	local W1, W2, W3, W4 = (1 - FX) * (1 - FY), FX * (1 - FY), (1 - FX) * FY, FX * FY

	return buffer.readf32(Scene, I1) * W1
		+ buffer.readf32(Scene, I2) * W2
		+ buffer.readf32(Scene, I3) * W3
		+ buffer.readf32(Scene, I4) * W4,
		buffer.readf32(Scene, I1 + 4) * W1
			+ buffer.readf32(Scene, I2 + 4) * W2
			+ buffer.readf32(Scene, I3 + 4) * W3
			+ buffer.readf32(Scene, I4 + 4) * W4,
		buffer.readf32(Scene, I1 + 8) * W1
			+ buffer.readf32(Scene, I2 + 8) * W2
			+ buffer.readf32(Scene, I3 + 8) * W3
			+ buffer.readf32(Scene, I4 + 8) * W4,
		buffer.readf32(Scene, I1 + 12) * W1
			+ buffer.readf32(Scene, I2 + 12) * W2
			+ buffer.readf32(Scene, I3 + 12) * W3
			+ buffer.readf32(Scene, I4 + 12) * W4
end

local Reason = ""
local LastChange = ""
local DebugTime, DebugCount, DebugScene, DebugGlass, DebugBuilds = 0, 0, 0, 0, 0
local DebugBuildTime, DebugBuildMax, DebugLive = 0, 0, 0
local SceneCaches = setmetatable({}, { __mode = "k" })
local SnapshotFields = 20

local function IsDrawn(Layer, Glass)
	return Layer ~= Glass and Layer.Visible and not Layer:IsDescendantOf(Glass)
end

local function Snapshot(Layers, Glass, Out, PosX, PosY)
	local Count = 0

	for _, Layer in next, Layers do
		if IsDrawn(Layer, Glass) then
			local Base = Count * SnapshotFields
			Count += 1

			local Position, Size, Color = Layer.AbsolutePosition, Layer.AbsoluteSize, Layer.BackgroundColor3
			local Corner = Layer:FindFirstChildOfClass("UICorner")
			PosX[Count], PosY[Count] = Position.X, Position.Y

			Out[Base + 1], Out[Base + 2], Out[Base + 3] = Layer, Size.X, Size.Y
			Out[Base + 4], Out[Base + 5], Out[Base + 6], Out[Base + 7] =
				Layer.BackgroundTransparency, Color.R, Color.G, Color.B
			Out[Base + 8], Out[Base + 9] =
				Corner and Corner.CornerRadius.Scale or 0, Corner and Corner.CornerRadius.Offset or 0

			if Layer:IsA("ImageLabel") or Layer:IsA("ImageButton") then
				local Content, Tint, Center = Layer.ImageContent, Layer.ImageColor3, Layer.SliceCenter

				Out[Base + 10] = Content.SourceType == Enum.ContentSourceType.Object and Content.Object or false
				Out[Base + 11], Out[Base + 12], Out[Base + 13], Out[Base + 14] =
					Layer.ImageTransparency, Tint.R, Tint.G, Tint.B
				Out[Base + 15], Out[Base + 16] = Layer.ScaleType, Layer.SliceScale
				Out[Base + 17], Out[Base + 18], Out[Base + 19], Out[Base + 20] =
					Center.Min.X, Center.Min.Y, Center.Max.X, Center.Max.Y
			else
				for Field = 10, SnapshotFields do
					Out[Base + Field] = false
				end
			end
		end
	end

	return Count
end

local function ToBytes(Scene, Count)
	local Bytes = buffer.create(Count * 4)

	for i = 0, Count - 1 do
		local A = buffer.readf32(Scene, i * 16 + 12)

		if A > 0 then
			local K = 255 / A

			buffer.writeu8(Bytes, i * 4, math.min(math.floor(buffer.readf32(Scene, i * 16) * K + 0.5), 255))
			buffer.writeu8(Bytes, i * 4 + 1, math.min(math.floor(buffer.readf32(Scene, i * 16 + 4) * K + 0.5), 255))
			buffer.writeu8(Bytes, i * 4 + 2, math.min(math.floor(buffer.readf32(Scene, i * 16 + 8) * K + 0.5), 255))
			buffer.writeu8(Bytes, i * 4 + 3, math.min(math.floor(A * 255 + 0.5), 255))
		end
	end

	return Bytes
end

local FieldNames = {
	"layer",
	"width",
	"height",
	"background transparency",
	"background R",
	"background G",
	"background B",
	"corner scale",
	"corner offset",
	"image",
	"image transparency",
	"image R",
	"image G",
	"image B",
	"scale type",
	"slice scale",
	"slice min x",
	"slice min y",
	"slice max x",
	"slice max y",
}

local function SameValue(A, B)
	if A == B then
		return true
	end

	return type(A) == "number" and type(B) == "number" and math.abs(A - B) < 0.01
end

local function ComparePrefix(AV, AX, AY, AGX, AGY, ACount, BV, BX, BY, BGX, BGY, BCount)
	local Limit = math.min(ACount, BCount)
	local ValuesPrefix, ChangedLayer, ChangedField = Limit, nil, nil

	for i = 1, Limit * SnapshotFields do
		if not SameValue(AV[i], BV[i]) then
			ValuesPrefix = math.floor((i - 1) / SnapshotFields)
			ChangedLayer, ChangedField = ValuesPrefix + 1, (i - 1) % SnapshotFields + 1
			break
		end
	end

	local AbsFail, RelFail

	for i = 1, ValuesPrefix do
		if not AbsFail and (math.abs(AX[i] - BX[i]) > 0.01 or math.abs(AY[i] - BY[i]) > 0.01) then
			AbsFail = i
		end
		if
			not RelFail
			and (math.abs(AX[i] - AGX - (BX[i] - BGX)) > 0.01 or math.abs(AY[i] - AGY - (BY[i] - BGY)) > 0.01)
		then
			RelFail = i
		end
		if AbsFail and RelFail then
			break
		end
	end

	local AbsPrefix, RelPrefix = (AbsFail or ValuesPrefix + 1) - 1, (RelFail or ValuesPrefix + 1) - 1
	local IsAbsolute = AbsPrefix >= RelPrefix
	local Prefix = IsAbsolute and AbsPrefix or RelPrefix

	if not ChangedLayer and Prefix < ValuesPrefix then
		ChangedLayer, ChangedField = Prefix + 1, 0
	elseif not ChangedLayer and ACount > 0 and ACount ~= BCount then
		ChangedLayer, ChangedField = Limit + 1, -1
	end

	return Prefix, IsAbsolute, ChangedLayer, ChangedField
end

local function GetCachedScene(Glass, Layers, Settings, Sx, Sy, BlurRadius, Unit, OW, OH, WindowPad)
	local Now = os.clock()
	local Cache = SceneCaches[Glass]

	if not Cache then
		Cache = { Values = {}, PosX = {}, PosY = {}, Out = {}, Changed = setmetatable({}, { __mode = "k" }) }
		Cache.Current, Cache.CurrentX, Cache.CurrentY = {}, {}, {}
		Cache.Prev, Cache.PrevX, Cache.PrevY, Cache.PrevCount, Cache.PrevGX, Cache.PrevGY = {}, {}, {}, 0, 0, 0
		Cache.LastBuild, Cache.SkipUntil, Cache.K, Cache.CandK, Cache.CandFrames = 0, 0, 0, 0, 0
		SceneCaches[Glass] = Cache
	end

	Reason = ""

	local GlassPosition = Glass.AbsolutePosition
	local GX, GY = GlassPosition.X, GlassPosition.Y

	local Current, CurrentX, CurrentY = Cache.Prev, Cache.PrevX, Cache.PrevY
	local Prev, PrevX, PrevY = Cache.Current, Cache.CurrentX, Cache.CurrentY
	Cache.Current, Cache.CurrentX, Cache.CurrentY, Cache.Prev, Cache.PrevX, Cache.PrevY =
		Current, CurrentX, CurrentY, Prev, PrevX, PrevY

	local Count = Snapshot(Layers, Glass, Current, CurrentX, CurrentY)

	local StablePrefix, _, ChangedLayer, ChangedField = ComparePrefix(
		Prev,
		PrevX,
		PrevY,
		Cache.PrevGX,
		Cache.PrevGY,
		Cache.PrevCount,
		Current,
		CurrentX,
		CurrentY,
		GX,
		GY,
		Count
	)
	Cache.PrevCount, Cache.PrevGX, Cache.PrevGY = Count, GX, GY

	if ChangedLayer then
		local Name = Current[(ChangedLayer - 1) * SnapshotFields + 1]
		LastChange = string.format(
			"%s: %s",
			Name and tostring(Name.Name) or "a layer",
			ChangedField == 0 and "position" or ChangedField == -1 and "layer list" or FieldNames[ChangedField]
		)
	end

	if ChangedLayer and ChangedField ~= -1 then
		local Changed = Current[(ChangedLayer - 1) * SnapshotFields + 1]

		if Changed then
			Cache.Changed[Changed] = Now
		end
	end

	if Count == 0 then
		Reason = "no visible layers"
		return nil
	end

	local MaxK = Count

	if Settings.Dynamic then
		if Cache.DynamicSource ~= Settings.Dynamic then
			Cache.DynamicSource, Cache.DynamicSet = Settings.Dynamic, {}

			for _, Layer in next, Settings.Dynamic do
				Cache.DynamicSet[Layer] = true
			end
		end

		for i = 1, Count do
			if Cache.DynamicSet[Current[(i - 1) * SnapshotFields + 1]] then
				MaxK = i - 1
				break
			end
		end
	end

	if MaxK == 0 then
		Reason = "the lowest layer is in Dynamic"
		return nil
	end

	for i = 1, MaxK do
		local At = Cache.Changed[Current[(i - 1) * SnapshotFields + 1]]

		if At and Now - At < Settings.HoldTime then
			MaxK = i - 1
			break
		end
	end

	if MaxK == 0 then
		Reason = "the lowest layer keeps changing"
		return nil
	end

	StablePrefix = math.min(StablePrefix, MaxK)

	if StablePrefix == Cache.CandK then
		Cache.CandFrames += 1
	else
		Cache.CandK, Cache.CandFrames = StablePrefix, 0
	end

	if Now < Cache.SkipUntil then
		Reason = "scene is too big for the cache"
		return nil
	end

	local Pad = math.ceil(Settings.Thickness * Unit * Settings.Strength * (1 + Settings.Dispersion))
		+ BlurRadius * 3
		+ 2

	local Prefix, IsAbsolute = 0, true
	local IsSame = Cache.Scene
		and Cache.Sx == Sx
		and Cache.Sy == Sy
		and Cache.Pad == Pad
		and Cache.Blur == BlurRadius
		and Cache.UIScale == Settings.UIScale
		and Cache.Background == Settings.Background

	if IsSame then
		Prefix, IsAbsolute = ComparePrefix(
			Cache.Values,
			Cache.PosX,
			Cache.PosY,
			Cache.GlassX,
			Cache.GlassY,
			Cache.Count,
			Current,
			CurrentX,
			CurrentY,
			GX,
			GY,
			Count
		)
	end

	local K = Cache.K
	local ShiftX, ShiftY = 0, 0

	if IsSame and Prefix >= K and K > 0 and K <= MaxK then
		if not IsAbsolute then
			ShiftX, ShiftY = GX - Cache.GlassX, GY - Cache.GlassY
		end
	else
		K = StablePrefix

		if K == 0 then
			Reason = "the lowest layer keeps changing"
			return nil
		end

		if Cache.CandFrames < Settings.SettleFrames then
			Reason = "waiting for the scene to settle"
			return nil
		end

		if Cache.Scene and Now - Cache.LastBuild < 1 then
			Reason = "cache was rebuilt a moment ago"
			return nil
		end

		local MinX, MinY, MaxX, MaxY = math.huge, math.huge, -math.huge, -math.huge

		for i = 1, K do
			local Base = (i - 1) * SnapshotFields
			local X, Y = CurrentX[i], CurrentY[i]

			MinX, MinY = math.min(MinX, X), math.min(MinY, Y)
			MaxX, MaxY = math.max(MaxX, X + Current[Base + 2]), math.max(MaxY, Y + Current[Base + 3])
		end

		local OX, OY = math.floor(MinX * Sx) - Pad, math.floor(MinY * Sy) - Pad
		local WW, WH = math.ceil(MaxX * Sx) + Pad - OX, math.ceil(MaxY * Sy) + Pad - OY

		if WW <= 0 or WH <= 0 or WW * WH > Settings.MaxCachePixels then
			Cache.SkipUntil, Cache.Scene, Cache.Bytes = Now + 1, nil, nil
			Reason = "scene is too big for the cache: "
				.. WW
				.. "x"
				.. WH
				.. ", MaxCachePixels = "
				.. Settings.MaxCachePixels
			return nil
		end

		local BuildStart = os.clock()
		local Scene = buffer.create(WW * WH * 16)

		if Settings.Background then
			local Color = Settings.Background
			DrawRect(Scene, WW, WH, 0, 0, WW, WH, 0, Color.R, Color.G, Color.B, 1)
		end

		local Drawn = 0

		for _, Layer in next, Layers do
			if IsDrawn(Layer, Glass) then
				Drawn += 1

				if Drawn <= K then
					DrawLayer(Scene, WW, WH, Layer, OX / Sx, OY / Sy, Settings, Sx, Sy, 0)
				end
			end
		end

		if BlurRadius > 0 then
			BoxBlur(Scene, WW, WH, BlurRadius)
		end

		Cache.Scene, Cache.Bytes, Cache.Width, Cache.Height, Cache.OX, Cache.OY =
			Scene, ToBytes(Scene, WW * WH), WW, WH, OX, OY
		Cache.Sx, Cache.Sy, Cache.Pad, Cache.Blur, Cache.UIScale = Sx, Sy, Pad, BlurRadius, Settings.UIScale
		Cache.Background, Cache.Count, Cache.K, Cache.GlassX, Cache.GlassY, Cache.LastBuild =
			Settings.Background, Count, K, GX, GY, Now

		Cache.BuildMs = (os.clock() - BuildStart) * 1000

		for i = 1, Count * SnapshotFields do
			Cache.Values[i] = Current[i]
		end

		for i = 1, Count do
			Cache.PosX[i], Cache.PosY[i] = CurrentX[i], CurrentY[i]
		end
	end

	local OffX = math.floor(GX * Sx - Cache.OX - ShiftX * Sx + 0.5)
	local OffY = math.floor(GY * Sy - Cache.OY - ShiftY * Sy + 0.5)

	if OffX < 0 or OffY < 0 or OffX + OW > Cache.Width or OffY + OH > Cache.Height then
		Reason = "glass is outside of the layers"
		return nil
	end

	local Out = Cache.Out
	Out.Bytes, Out.BytesWidth, Out.BytesX, Out.BytesY, Out.Patch = Cache.Bytes, Cache.Width, OffX, OffY, nil
	Out.K, Out.Count, Out.Built, Out.WorldWidth, Out.WorldHeight =
		K, Count, Cache.LastBuild == Now, Cache.Width, Cache.Height
	Out.BuildMs, Out.LiveMs = Cache.LastBuild == Now and Cache.BuildMs or 0, 0

	if K == Count then
		Out.Scene, Out.Width, Out.Height, Out.X, Out.Y = Cache.Scene, Cache.Width, Cache.Height, OffX, OffY
		return Out
	end

	if BlurRadius > 0 then
		Reason = "Blur can't be used with live layers"
		return nil
	end

	local LiveStart = os.clock()
	local Size = OW + WindowPad * 2
	local Height = OH + WindowPad * 2
	local Window = Cache.Window

	if not Window or Cache.WindowWidth ~= Size or Cache.WindowHeight ~= Height then
		Window = buffer.create(Size * Height * 16)
		Cache.Window, Cache.WindowWidth, Cache.WindowHeight = Window, Size, Height
	else
		buffer.fill(Window, 0, 0)
	end

	local FromX = math.max(OffX - WindowPad, 0)
	local ToX = math.min(OffX + OW + WindowPad, Cache.Width)

	if ToX > FromX then
		for Row = 0, Height - 1 do
			local WorldY = OffY - WindowPad + Row

			if WorldY >= 0 and WorldY < Cache.Height then
				buffer.copy(
					Window,
					(Row * Size + (FromX - (OffX - WindowPad))) * 16,
					Cache.Scene,
					(WorldY * Cache.Width + FromX) * 16,
					(ToX - FromX) * 16
				)
			end
		end
	end

	local OriginX, OriginY = (Cache.OX + ShiftX * Sx + OffX) / Sx, (Cache.OY + ShiftY * Sy + OffY) / Sy
	local Patch = Cache.Patch or {}
	local MinX, MinY, MaxX, MaxY = math.huge, math.huge, -math.huge, -math.huge
	local Drawn = 0

	for _, Layer in next, Layers do
		if IsDrawn(Layer, Glass) then
			Drawn += 1

			if Drawn > K then
				local Position, LayerSize = Layer.AbsolutePosition, Layer.AbsoluteSize
				local X0, Y0 = (Position.X - OriginX) * Sx, (Position.Y - OriginY) * Sy

				MinX, MinY = math.min(MinX, X0), math.min(MinY, Y0)
				MaxX, MaxY = math.max(MaxX, X0 + LayerSize.X * Sx), math.max(MaxY, Y0 + LayerSize.Y * Sy)

				DrawLayer(Window, Size, Height, Layer, OriginX, OriginY, Settings, Sx, Sy, WindowPad)
			end
		end
	end

	Cache.Patch = Patch
	Patch.X0, Patch.Y0 = math.max(math.floor(MinX) - 1, 0), math.max(math.floor(MinY) - 1, 0)
	Patch.X1, Patch.Y1 = math.min(math.ceil(MaxX) + 1, OW - 1), math.min(math.ceil(MaxY) + 1, OH - 1)

	Out.Scene, Out.Width, Out.Height, Out.X, Out.Y, Out.Patch = Window, Size, Height, WindowPad, WindowPad, Patch
	Out.LiveMs = (os.clock() - LiveStart) * 1000

	return Out
end

function Refraction.Invalidate(Glass)
	SceneCaches[Glass] = nil
	Sprites = setmetatable({}, { __mode = "k" })
end

function Refraction.Render(Glass, Layers, Options, Target)
	local Settings = Merge(Options)
	local StartTime = os.clock()

	if Settings.Static then
		local Set = StaticSets[Settings.Static]

		if not Set then
			Set = {}
			for _, Layer in next, Settings.Static do
				Set[Layer] = true
			end
			StaticSets[Settings.Static] = Set
		end

		Settings.StaticSet = Set
	end

	local GW, GH = Glass.AbsoluteSize.X, Glass.AbsoluteSize.Y
	if GW < 2 or GH < 2 then
		return Target
	end

	local Longest = math.max(GW, GH)
	local Scale = math.clamp(Settings.Scale, Settings.MinSize / Longest, Settings.MaxSize / Longest)

	Scale = math.min(math.ceil(Scale * 8 - 1e-6) / 8, MaxImageSize / Longest)
	local OW, OH = math.max(math.round(GW * Scale), 2), math.max(math.round(GH * Scale), 2)

	local Sx, Sy = Scale, Scale

	local Unit = Scale * Settings.UIScale
	local Map = GetMap(
		OW,
		OH,
		Settings.Radius * Unit,
		math.max(Settings.Bezel * Unit, 1),
		Settings.Thickness * Unit * Settings.Strength,
		Settings.IOR
	)

	local BlurRadius = math.round(Settings.Blur * Unit)
	local WindowPad = math.ceil(Map.MaxDisp * (1 + Settings.Dispersion)) + BlurRadius * 3 + 2
	local Scene, SW, SH, OffX, OffY, Bytes, BytesWidth, BytesX, BytesY, Patch
	local Cached = Settings.CacheScene
		and GetCachedScene(Glass, Layers, Settings, Sx, Sy, BlurRadius, Unit, OW, OH, WindowPad)

	if Cached then
		Scene, SW, SH, OffX, OffY = Cached.Scene, Cached.Width, Cached.Height, Cached.X, Cached.Y
		Bytes, BytesWidth, BytesX, BytesY, Patch =
			Cached.Bytes, Cached.BytesWidth, Cached.BytesX, Cached.BytesY, Cached.Patch
	end

	if not Scene then
		local Pad = WindowPad
		SW, SH, OffX, OffY = OW + Pad * 2, OH + Pad * 2, Pad, Pad
		local Bytes16 = SW * SH * 16

		if Scratch and buffer.len(Scratch) == Bytes16 then
			Scene = Scratch
			buffer.fill(Scene, 0, 0, Bytes16)
		else
			Scene = buffer.create(Bytes16)
			Scratch = Scene
		end

		if Settings.Background then
			local Color = Settings.Background
			DrawRect(Scene, SW, SH, 0, 0, SW, SH, 0, Color.R, Color.G, Color.B, 1)
		end

		local GlassPosition = Glass.AbsolutePosition

		for _, Layer in next, Layers do
			if IsDrawn(Layer, Glass) then
				DrawLayer(Scene, SW, SH, Layer, GlassPosition.X, GlassPosition.Y, Settings, Sx, Sy, Pad)
			end
		end

		if BlurRadius > 0 then
			BoxBlur(Scene, SW, SH, BlurRadius)
		end
	end

	local SceneTime = os.clock()

	local Pixels = buffer.create(OW * OH * 4)
	local MapBuffer, QW, Plain = Map.Buffer, Map.Width, Map.Plain

	local Tint = Settings.Tint
	local TintAlpha = Settings.TintAlpha
	local TintR, TintG, TintB = Tint.R * TintAlpha, Tint.G * TintAlpha, Tint.B * TintAlpha
	local Saturation, Specular = Settings.Saturation, Settings.Specular
	local LightX, LightY = math.cos(Settings.SpecularAngle), math.sin(Settings.SpecularAngle)
	local Dispersion = Settings.Dispersion
	local IsNeutral = TintAlpha == 0 and Saturation == 1

	local IsFast = IsNeutral and Dispersion == 0 and Specular <= 0
	local MaxU, MaxV = SW - 1, SH - 1

	local function ShadePixel(X, Y, QY, FlipY)
		local QX = math.min(X, OW - 1 - X)
		local Index = (QY * QW + QX) * MapStride
		local Cover = buffer.readu8(MapBuffer, Index + 8)

		if Cover == 0 then
			return
		end

		local FlipX = X > OW - 1 - X and -1 or 1
		local Dx = buffer.readf32(MapBuffer, Index) * FlipX
		local Dy = buffer.readf32(MapBuffer, Index + 4) * FlipY
		local PX, PY = X + OffX + 0.5, Y + OffY + 0.5

		if IsFast then
			local U, V = math.clamp(PX + Dx - 0.5, 0, MaxU), math.clamp(PY + Dy - 0.5, 0, MaxV)
			local X0, Y0 = math.floor(U), math.floor(V)
			local X1, Y1 = math.min(X0 + 1, MaxU), math.min(Y0 + 1, MaxV)
			local FX, FY = U - X0, V - Y0
			local I1, I2, I3, I4 = (Y0 * SW + X0) * 16, (Y0 * SW + X1) * 16, (Y1 * SW + X0) * 16, (Y1 * SW + X1) * 16
			local W1, W2, W3, W4 = (1 - FX) * (1 - FY), FX * (1 - FY), (1 - FX) * FY, FX * FY

			local A = buffer.readf32(Scene, I1 + 12) * W1
				+ buffer.readf32(Scene, I2 + 12) * W2
				+ buffer.readf32(Scene, I3 + 12) * W3
				+ buffer.readf32(Scene, I4 + 12) * W4

			if A > 0 then
				local K = 255 / A
				local Out = (Y * OW + X) * 4
				local R = buffer.readf32(Scene, I1) * W1
					+ buffer.readf32(Scene, I2) * W2
					+ buffer.readf32(Scene, I3) * W3
					+ buffer.readf32(Scene, I4) * W4
				local G = buffer.readf32(Scene, I1 + 4) * W1
					+ buffer.readf32(Scene, I2 + 4) * W2
					+ buffer.readf32(Scene, I3 + 4) * W3
					+ buffer.readf32(Scene, I4 + 4) * W4
				local B = buffer.readf32(Scene, I1 + 8) * W1
					+ buffer.readf32(Scene, I2 + 8) * W2
					+ buffer.readf32(Scene, I3 + 8) * W3
					+ buffer.readf32(Scene, I4 + 8) * W4

				buffer.writeu8(Pixels, Out, math.min(math.floor(R * K + 0.5), 255))
				buffer.writeu8(Pixels, Out + 1, math.min(math.floor(G * K + 0.5), 255))
				buffer.writeu8(Pixels, Out + 2, math.min(math.floor(B * K + 0.5), 255))
				buffer.writeu8(Pixels, Out + 3, math.floor(math.min(A, 1) * Cover + 0.5))
			end

			return
		end

		local R, G, B, A

		if Dx == 0 and Dy == 0 then
			R, G, B, A = Sample(Scene, SW, SH, PX, PY)
		elseif Dispersion > 0 then
			R = Sample(Scene, SW, SH, PX + Dx * (1 + Dispersion), PY + Dy * (1 + Dispersion))
			local _
			_, G, _, A = Sample(Scene, SW, SH, PX + Dx, PY + Dy)
			_, _, B = Sample(Scene, SW, SH, PX + Dx * (1 - Dispersion), PY + Dy * (1 - Dispersion))
		else
			R, G, B, A = Sample(Scene, SW, SH, PX + Dx, PY + Dy)
		end

		local Inv = 1 - TintAlpha
		R, G, B, A = TintR + R * Inv, TintG + G * Inv, TintB + B * Inv, TintAlpha + A * Inv

		if A > 0 then
			R, G, B = R / A, G / A, B / A

			if Saturation ~= 1 then
				local Luma = R * 0.299 + G * 0.587 + B * 0.114
				R = math.clamp(Luma + (R - Luma) * Saturation, 0, 1)
				G = math.clamp(Luma + (G - Luma) * Saturation, 0, 1)
				B = math.clamp(Luma + (B - Luma) * Saturation, 0, 1)
			end
		end

		local Rim = buffer.readu8(MapBuffer, Index + 9)
		if Specular > 0 and Rim > 0 then
			local OutX = -buffer.readi8(MapBuffer, Index + 10) / 127 * FlipX
			local OutY = -buffer.readi8(MapBuffer, Index + 11) / 127 * FlipY
			local Light = math.min(math.abs(OutX * LightX + OutY * LightY) * Rim / 255 * Specular, 1)

			R, G, B = R + (1 - R) * Light, G + (1 - G) * Light, B + (1 - B) * Light
			A = A + (1 - A) * Light
		end

		local Out = (Y * OW + X) * 4
		buffer.writeu8(Pixels, Out, math.floor(math.min(R, 1) * 255 + 0.5))
		buffer.writeu8(Pixels, Out + 1, math.floor(math.min(G, 1) * 255 + 0.5))
		buffer.writeu8(Pixels, Out + 2, math.floor(math.min(B, 1) * 255 + 0.5))
		buffer.writeu8(Pixels, Out + 3, math.floor(math.min(A, 1) * Cover + 0.5))
	end

	for Y = 0, OH - 1 do
		local QY = math.min(Y, OH - 1 - Y)
		local FlipY = Y > OH - 1 - Y and -1 or 1

		local From = IsNeutral and Plain[QY + 1] or OW
		local To = OW - 1 - From

		for X = 0, (From <= To and From or OW) - 1 do
			ShadePixel(X, Y, QY, FlipY)
		end

		if From <= To then
			local In = ((Y + OffY) * SW + OffX + From) * 16
			local Out = (Y * OW + From) * 4

			if Bytes then
				buffer.copy(Pixels, Out, Bytes, ((Y + BytesY) * BytesWidth + BytesX + From) * 4, (To - From + 1) * 4)

				if Patch and Y >= Patch.Y0 and Y <= Patch.Y1 then
					for X = math.max(From, Patch.X0), math.min(To, Patch.X1) do
						local Source = ((Y + OffY) * SW + OffX + X) * 16
						local Target = (Y * OW + X) * 4
						local A = buffer.readf32(Scene, Source + 12)

						if A > 0 then
							local K = 255 / A

							buffer.writeu8(
								Pixels,
								Target,
								math.min(math.floor(buffer.readf32(Scene, Source) * K + 0.5), 255)
							)
							buffer.writeu8(
								Pixels,
								Target + 1,
								math.min(math.floor(buffer.readf32(Scene, Source + 4) * K + 0.5), 255)
							)
							buffer.writeu8(
								Pixels,
								Target + 2,
								math.min(math.floor(buffer.readf32(Scene, Source + 8) * K + 0.5), 255)
							)
							buffer.writeu8(Pixels, Target + 3, math.min(math.floor(A * 255 + 0.5), 255))
						else
							buffer.writeu32(Pixels, Target, 0)
						end
					end
				end
			end

			for _ = From, Bytes and -1 or To do
				local A = buffer.readf32(Scene, In + 12)

				if A > 0 then
					local K = 255 / A

					buffer.writeu8(Pixels, Out, math.min(math.floor(buffer.readf32(Scene, In) * K + 0.5), 255))
					buffer.writeu8(Pixels, Out + 1, math.min(math.floor(buffer.readf32(Scene, In + 4) * K + 0.5), 255))
					buffer.writeu8(Pixels, Out + 2, math.min(math.floor(buffer.readf32(Scene, In + 8) * K + 0.5), 255))
					buffer.writeu8(Pixels, Out + 3, math.min(math.floor(A * 255 + 0.5), 255))
				end

				In += 16
				Out += 4
			end

			for X = To + 1, OW - 1 do
				ShadePixel(X, Y, QY, FlipY)
			end
		end
	end

	local Size = Vector2.new(OW, OH)

	if Target and Target.Size ~= Size then
		local Success = pcall(function()
			Target:Resize(Size)
		end)

		if not Success or Target.Size ~= Size then
			Target:Destroy()
			Target = nil
		end
	end

	if not Target then
		local Success, Image = pcall(function()
			return AssetService:CreateEditableImage({ Size = Size })
		end)

		if Debug and not Success or not Image then
			warn("[ Refraction ] Failed to create EditableImage")
			return nil
		end

		Target = Image
	end

	Target:WritePixelsBuffer(Vector2.zero, Size, Pixels)

	if Settings.Debug then
		local Now = os.clock()
		DebugCount += 1
		DebugScene += SceneTime - StartTime
		DebugGlass += Now - SceneTime
		DebugBuilds += (Cached and Cached.Built) and 1 or 0
		if Cached then
			DebugBuildTime += Cached.BuildMs
			DebugBuildMax = math.max(DebugBuildMax, Cached.BuildMs)
			DebugLive += Cached.LiveMs
		else
			DebugLive += (SceneTime - StartTime) * 1000
		end

		if Now - DebugTime >= 1 then
			local Mode = "window only (no cache): " .. (Settings.CacheScene and Reason or "CacheScene = false")

			if Cached then
				Mode = Cached.K == Cached.Count and "cached"
					or string.format("cached %d of %d layers, the rest is live", Cached.K, Cached.Count)
				Mode ..= string.format(" (scene %dx%d)", Cached.WorldWidth, Cached.WorldHeight)
			end

			Mode ..= " | last change: " .. (LastChange ~= "" and LastChange or "none")

			print(
				string.format(
					"[ Refraction ] %dx%d | %s | %d renders, %d cache builds (%.0f ms, longest %.0f ms) | per render: scene %.1f ms (live layers %.1f ms), glass %.1f ms",
					OW,
					OH,
					Mode,
					DebugCount,
					DebugBuilds,
					DebugBuildTime,
					DebugBuildMax,
					DebugScene / DebugCount * 1000,
					DebugLive / DebugCount,
					DebugGlass / DebugCount * 1000
				)
			)

			DebugTime, DebugCount, DebugScene, DebugGlass, DebugBuilds = Now, 0, 0, 0, 0
			DebugBuildTime, DebugBuildMax, DebugLive = 0, 0, 0
		end
	end

	return Target
end

function Refraction.CollectLayers(Root, Glass)
	local Result = {}

	local function Visit(Parent)
		local Children = {}

		for Index, Child in next, Parent:GetChildren() do
			if Child:IsA("GuiObject") and Child ~= Glass then
				table.insert(Children, { Child = Child, Index = Index })
			end
		end

		table.sort(Children, function(A, B)
			if A.Child.ZIndex ~= B.Child.ZIndex then
				return A.Child.ZIndex < B.Child.ZIndex
			end

			return A.Index < B.Index
		end)

		for _, Item in next, Children do
			table.insert(Result, Item.Child)
			Visit(Item.Child)
		end
	end

	Visit(Root)

	return Result
end

local WatchedProperties = {
	"AbsolutePosition",
	"AbsoluteSize",
	"Visible",
	"BackgroundColor3",
	"BackgroundTransparency",
	"ImageContent",
	"ImageColor3",
	"ImageTransparency",
	"ScaleType",
	"SliceScale",
}

function Refraction.Bind(Glass, Layers, Options)
	local Settings = Merge(Options)
	local Controller = {}

	local CurrentLayers = {}
	local Image
	local IsDirty = true
	local LastTime = 0
	local Connections = {}
	local Watched = {}

	local LastRender = 0
	local LastDirty = 0
	local NeedsFinal = false

	local function MarkDirty()
		IsDirty = true
		LastDirty = os.clock()
	end

	local function Watch(Object)
		if Watched[Object] then
			return
		end
		Watched[Object] = true

		for _, Property in next, WatchedProperties do
			local Success, Signal = pcall(function()
				return Object:GetPropertyChangedSignal(Property)
			end)

			if Success then
				table.insert(Connections, Signal:Connect(MarkDirty))
			end
		end
	end

	local function Refresh()
		if typeof(Layers) == "Instance" then
			CurrentLayers = Refraction.CollectLayers(Layers, Glass)
		else
			CurrentLayers = Layers
		end

		for _, Layer in next, CurrentLayers do
			Watch(Layer)
		end

		IsDirty = true
	end

	Glass.Image = ""
	Glass.BackgroundTransparency = 1
	Glass.ScaleType = Enum.ScaleType.Stretch

	Watch(Glass)
	Refresh()

	if typeof(Layers) == "Instance" then
		table.insert(Connections, Layers.DescendantAdded:Connect(Refresh))
		table.insert(
			Connections,
			Layers.DescendantRemoving:Connect(function()
				task.defer(Refresh)
			end)
		)
	end

	table.insert(
		Connections,
		RunService.Heartbeat:Connect(function()
			local Now = os.clock()
			local IsSettled = NeedsFinal and Now - LastDirty >= Settings.SettleTime

			if not (IsDirty or IsSettled or Settings.Continuous) or not Glass.Visible then
				return
			end

			if Now - LastTime < 1 / Settings.MaxFps then
				return
			end

			local IsMoving = Settings.MotionSize and not IsSettled and Now - LastRender < Settings.SettleTime
			LastTime, LastRender = Now, Now
			IsDirty = false
			NeedsFinal = IsMoving

			local Quality = Settings
			if IsMoving then
				Quality = table.clone(Settings)
				Quality.MinSize = math.min(Settings.MinSize, Settings.MotionSize)
				Quality.MaxSize = Settings.MotionSize
			end

			local Result = Refraction.Render(Glass, CurrentLayers, Quality, Image)
			if Result and Result ~= Image then
				Image = Result
				Glass.ImageContent = Content.fromObject(Image)
			end
		end)
	)

	function Controller:Update()
		Refraction.Invalidate(Glass)
		MarkDirty()
	end

	function Controller:SetOptions(NewOptions)
		for Key, Value in next, NewOptions do
			Settings[Key] = Value
		end

		MarkDirty()
	end

	function Controller:Destroy()
		for _, Connection in next, Connections do
			Connection:Disconnect()
		end
		table.clear(Connections)

		if Image then
			Image:Destroy()
			Image = nil
		end
	end

	return Controller
end

return Refraction
