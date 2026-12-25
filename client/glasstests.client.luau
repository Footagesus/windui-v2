--[[

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WindUI = require(ReplicatedStorage.WindUI)

repeat
	task.wait()
until WindUI.Creator and next(WindUI.Windows) ~= nil

local Refraction = require(ReplicatedStorage.WindUI.modules.refraction)

local Creator = WindUI.Creator

local ScreenGui = Creator:New("ScreenGui", {
	Parent = WindUI.HUI,
})

local HolderFrame = Creator:DynamicShape(24, "Squircle", {
	Size = UDim2.new(0, 300, 0, 260),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	ThemeTag = {
		ImageColor3 = "Background",
	},
	Parent = ScreenGui,
	Active = true,
})

local IdkFrame = Creator:DynamicShape(24, "Squircle", {
	Size = UDim2.new(0, 100, 0, 100),
	Position = UDim2.new(0.5, -45, 0.5, -45),
	AnchorPoint = Vector2.new(0.5, 0.5),
	ThemeTag = {
		ImageColor3 = "Red",
	},
	Parent = HolderFrame,
})

local IdkFrame2 = Creator:DynamicShape(24, "Squircle", {
	Size = UDim2.new(0, 100, 0, 100),
	Position = UDim2.new(0.5, -35, 0.5, -35),
	AnchorPoint = Vector2.new(0.5, 0.5),
	ThemeTag = {
		ImageColor3 = "Orange",
	},
	Parent = HolderFrame,
})

local IdkFrame3 = Creator:DynamicShape(24, "Squircle", {
	Size = UDim2.new(0, 100, 0, 100),
	Position = UDim2.new(0.5, -25, 0.5, -25),
	AnchorPoint = Vector2.new(0.5, 0.5),
	ThemeTag = {
		ImageColor3 = "Yellow",
	},
	Parent = HolderFrame,
})

local IdkFrame4 = Creator:DynamicShape(24, "Squircle", {
	Size = UDim2.new(0, 100, 0, 100),
	Position = UDim2.new(0.5, -15, 0.5, -15),
	AnchorPoint = Vector2.new(0.5, 0.5),
	ThemeTag = {
		ImageColor3 = "Green",
	},
	Parent = HolderFrame,
})
local IdkFrame5 = Creator:DynamicShape(24, "Squircle", {
	Size = UDim2.new(0, 100, 0, 100),
	Position = UDim2.new(0.5, -5, 0.5, -5),
	AnchorPoint = Vector2.new(0.5, 0.5),
	ThemeTag = {
		ImageColor3 = "Blue",
	},
	Parent = HolderFrame,
})


local Image = Creator.Services.AssetService:CreateEditableImageAsync("rbxassetid://84849795037195")

local Icon = Creator:New("ImageLabel", {
	Size = UDim2.new(0, 56, 0, 56),
	BackgroundTransparency = 1,
	--ImageContent = Content.fromAssetId(132284145117371),
	--ImageContent = Content.fromUri("rbxassetid://102930322246035"),
	ImageContent = Content.fromObject(Image),
	Position = UDim2.new(0.5, -5, 0.5, -5),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Parent = HolderFrame,
})

local Glass = Creator:DynamicShape(999, "Squircle", {
	Size = UDim2.new(0, 130, 0, 130),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	ImageTransparency = 1,
	Parent = ScreenGui,
	Active = true,
}, {
	Creator:New("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Name = "Glass",
	}),
	Creator:DynamicShape(999, "Squircle", {
		ThemeTag = {
			ImageColor3 = "Hover",
		},
		Size = UDim2.new(1, 0, 1, 0),
	}),
	require(ReplicatedStorage.WindUI.components.ui.Border):New({
		IsChange = true,
		IsSlice = false,
	}),
})

local Layers = { HolderFrame, IdkFrame, IdkFrame2, IdkFrame3, IdkFrame4, IdkFrame5, Icon }

local function RefreshLayers()
	Layers = { HolderFrame, IdkFrame, IdkFrame2, IdkFrame3, IdkFrame4, IdkFrame5, Icon }

	for _, Layer in next, WindUI.ScreenGui:GetDescendants() do
		if Layer.ClassName == "ImageLabel" or Layer.ClassName == "ImageButton" then
			if Layer.ImageContent.SourceType == Enum.ContentSourceType.Object then
				table.insert(Layers, Layer)
			end
		end
	end
end

local function Update()
	local Result = Refraction.Render(Glass, Layers, {
		Radius = 999,
		Bezel = 45,
		Thickness = 80,
		MinSize = 100,
		MaxSize = 100,
		Static = Layers,
		--Blur = 5,
	})

	Glass.Glass.ImageContent = Content.fromObject(Result)
end

--RefreshLayers()

Glass:GetPropertyChangedSignal("AbsolutePosition"):Connect(Update)
HolderFrame:GetPropertyChangedSignal("AbsolutePosition"):Connect(Update)
Update()

Creator.DragModule:New(
	Glass,
	{ Glass },
	function(Frame: Instance) end,
	function(Frame: Instance) end,
	function(Frame: Instance) end
)

Creator.DragModule:New(
	HolderFrame,
	{ HolderFrame },
	function(Frame: Instance) end,
	function(Frame: Instance) end,
	function(Frame: Instance) end
)

]]
