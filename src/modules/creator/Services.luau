--[[
    src/modules/creator/Services.luau

    Created on 06.27.26
]]

local Types = require(script.Parent.Parent.Parent.types)

return function(Creator: Types.CreatorType)
	return {
		UserInputService = Creator:CloneRef(game:GetService("UserInputService")),
		Players = Creator:CloneRef(game:GetService("Players")),
		RunService = Creator:CloneRef(game:GetService("RunService")),
		ReplicatedStorage = Creator:CloneRef(game:GetService("ReplicatedStorage")),
		Workspace = Creator:CloneRef(game:GetService("Workspace")),
		TweenService = Creator:CloneRef(game:GetService("TweenService")),
		Debris = Creator:CloneRef(game:GetService("Debris")),
		HttpService = Creator:CloneRef(game:GetService("HttpService")),
		GuiService = Creator:CloneRef(game:GetService("GuiService")),
		ContextActionService = Creator:CloneRef(game:GetService("ContextActionService")),
		StarterGui = Creator:CloneRef(game:GetService("StarterGui")),
		Lighting = Creator:CloneRef(game:GetService("Lighting")),
		SoundService = Creator:CloneRef(game:GetService("SoundService")),
		CollectionService = Creator:CloneRef(game:GetService("CollectionService")),
		MarketplaceService = Creator:CloneRef(game:GetService("MarketplaceService")),
		TeleportService = Creator:CloneRef(game:GetService("TeleportService")),
		UserService = Creator:CloneRef(game:GetService("UserService")),
		AssetService = Creator:CloneRef(game:GetService("AssetService")),
		LocalizationService = Creator:CloneRef(game:GetService("LocalizationService")),
	}
end
