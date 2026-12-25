
--[[
local CameraPosPart: Part = workspace:WaitForChild("CameraPosition", 999999)

local TweenService = game:GetService("TweenService")
local CurrentCamera = workspace.CurrentCamera

if CameraPosPart then
	CurrentCamera.CameraType = Enum.CameraType.Scriptable
	--CurrentCamera.CFrame = CameraPosPart.CFrame
end

while true do
	if not CameraPosPart then
		return
	end

	local StartCFrame = CameraPosPart.CFrame * CFrame.new(0, 0, CameraPosPart.Size.Z)
	local EndCFrame = CameraPosPart.CFrame * CFrame.new(0, 0, -CameraPosPart.Size.Z)

	CurrentCamera.CFrame = StartCFrame
	TweenService:Create(CurrentCamera, TweenInfo.new(2, Enum.EasingStyle.Linear), { CFrame = EndCFrame }):Play()

	task.wait(2)
end

]]
