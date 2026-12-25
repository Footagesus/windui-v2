--[[
thanks claude
]]

--[[
local AssetService = game:GetService("AssetService")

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
RadiusValue:GetPropertyChangedSignal("Value"):Connect(UpdateImage)

]]
