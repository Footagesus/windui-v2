local Creator = require(script.Parent.Parent.Parent.modules.creator)
local Types = require(script.Parent.Parent.Parent.types)

local ElementModule = require(script.Parent.Element)

type ViewportModuleType = {
	New: (self: ViewportModuleType, Properties: Types.ViewportPropertiesType) -> Types.ViewportType,
}

local ViewportModule: ViewportModuleType = {
	New = nil,
}

function ViewportModule:New(Properties)
	local Viewport: Types.ViewportType = {
		Object = Properties.Object,
		Camera = Properties.Camera or Creator:New("Camera")._Instance,

		Interactive = Properties.Interactive or false,
		Height = Properties.Height or 200,
		Focused = Properties.Focused ~= false,

		ViewportFrame = nil,

		Focus = nil,
		Destroy = nil,
	}

	local Frame = ElementModule:New({
		Title = "", --

		Parent = Properties.Parent,
		Window = Properties.Window,
	})
	Frame.Title = nil --
	Frame.Frame.Left.Visible = false
	Frame.Frame.AutomaticSize = "None"
	Frame.Frame.Size = UDim2.new(1, 0, 0, Viewport.Height)
	Frame.Frame.Active = Viewport.Interactive
	Frame.Frame.UIPadding:Destroy()

	local ViewportFrame = Creator:New("ViewportFrame", {
		Size = UDim2.new(1, 0, 1, 0),
		--Parent = Frame.Frame,
		BackgroundTransparency = 1,
		CurrentCamera = Viewport.Camera,
		--Active = Viewport.Interactive,
	}, {
		Viewport.Object,
	})

	local _CanvasGroup = Creator:New("CanvasGroup", { -- noooo
		Size = UDim2.new(1, 0, 1, 0),
		Parent = Frame.Frame,
		BackgroundTransparency = 1,
	}, {
		ViewportFrame,
		Creator:New("UICorner", {
			CornerRadius = UDim.new(0, Frame.Radius),
		}),
	})

	if Creator.EditableSupported then
		Creator:DynamicShape(Frame.Radius, "SquircleSubtract", {
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = "Panel",
			},
			Parent = Frame.Frame,
		})
	end

	local ViewportHoldInput
	local Holding = false
	local Pinching = false
	local ScrollBlocked = false
	local LastMousePos, LastPinchDist = nil, 0

	Creator:AddSignal(Frame.Frame.InputBegan, function(Input: InputObject)
		if not Viewport.Interactive then
			return
		end

		if Creator:IsInputClick(Input) and not Creator:IsInputExist(Input) and not ViewportHoldInput then
			ViewportHoldInput = Creator:AddInput(Input)
			Holding = true

			LastMousePos = Input.Position
		end

		if Creator:IsInputMove(Input) then
			if Properties.ScrollFrame then
				--print(Properties.ScrollFrame)
				ScrollBlocked = true
				Properties.ScrollFrame.ScrollingEnabled = false
			end
		end
		--print("a", Input.UserInputType)
	end)
	Creator:AddSignal(Frame.Frame.InputEnded, function(Input: InputObject)
		--print("E")
		if Creator.Services.UserInputService.MouseEnabled and Viewport.Interactive and Creator:IsInputMove(Input) then
			if Properties.ScrollFrame then
				ScrollBlocked = false
				Properties.ScrollFrame.ScrollingEnabled = true
			end
		end
	end)

	Creator:AddSignal(Creator.Services.UserInputService.InputEnded, function(Input: InputObject)
		if
			Viewport.Interactive
			and Creator:IsInputClick(Input)
			and Creator:IsInputExist(Input)
			and Creator:CompareInputs(Input, ViewportHoldInput)
		then
			ViewportHoldInput = Creator:RemoveInput(Input)
			Holding = false
			--Pinching = false

			if not Creator.Services.UserInputService.MouseEnabled and Properties.ScrollFrame then
				ScrollBlocked = false
				Properties.ScrollFrame.ScrollingEnabled = true
			end
		end
	end)

	Creator:AddSignal(Creator.Services.UserInputService.InputChanged, function(Input: InputObject)
		if
			Viewport.Interactive
			and Creator:IsInputMove(Input)
			and Creator:IsInputExist(Input)
			and Holding
			and not Pinching
			and ViewportHoldInput
		then
			local MouseDelta = Input.Position - LastMousePos
			LastMousePos = Input.Position

			local Object = Viewport.Object
			local Position = Object:GetPivot().Position
			local Camera = Viewport.Camera

			local RotationY = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), -MouseDelta.X * 0.02)
			Camera.CFrame = CFrame.new(Position) * RotationY * CFrame.new(-Position) * Camera.CFrame

			local RotationX = CFrame.fromAxisAngle(Camera.CFrame.RightVector, -MouseDelta.Y * 0.02)
			local PitchedCFrame = CFrame.new(Position) * RotationX * CFrame.new(-Position) * Camera.CFrame

			if PitchedCFrame.UpVector.Y > 0.1 then
				Camera.CFrame = PitchedCFrame
			end
		end
	end)

	Creator:AddSignal(Frame.Frame.InputChanged, function(Input: InputObject)
		if Viewport.Interactive and ScrollBlocked and Input.UserInputType == Enum.UserInputType.MouseWheel then
			--Viewport.Camera.CFrame += Viewport.Camera.CFrame.LookVector * Input.Position.Z * 2

			Creator.TweenModule
				:Tween(Viewport.Camera, 0.35, {
					CFrame = Viewport.Camera.CFrame + (Viewport.Camera.CFrame.LookVector * (Input.Position.Z * 10)),
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				:Play()

			--[[if Properties.ScrollFrame then
				--print(Properties.ScrollFrame)
				Properties.ScrollFrame.ScrollingEnabled = false
			end]]
		end
	end)

	Creator:AddSignal(
		Creator.Services.UserInputService.TouchPinch,
		function(TouchPositions: { Vector2 }, Scale: number, Velocity: number, State: Enum.UserInputState)
			if not Pinching then
				if
					Creator:IsPointInFrame(TouchPositions[1], Frame.Frame)
					and Creator:IsPointInFrame(TouchPositions[2], Frame.Frame)
				then
					Pinching = true
					--print(Pinching)
				end
			end

			if Viewport.Interactive and Pinching then
				if State == Enum.UserInputState.Begin then
					Pinching = true
					Holding = false

					LastPinchDist = (TouchPositions[1] - TouchPositions[2]).Magnitude
				elseif State == Enum.UserInputState.Change then
					if Pinching then
						local CurrentDist = (TouchPositions[1] - TouchPositions[2]).Magnitude
						local Delta = (CurrentDist - LastPinchDist) * 0.03

						LastPinchDist = CurrentDist

						Viewport.Camera.CFrame += Viewport.Camera.CFrame.LookVector * Delta
					end
				elseif State == Enum.UserInputState.End or State == Enum.UserInputState.Cancel then
					Pinching = false
				end
			end
		end
	)

	function Viewport:Focus(Force)
		local Object = self.Object

		if not Object then
			return
		end

		local ModelSize = Viewport.Object:IsA("BasePart") and Viewport.Object.Size
			or select(2, Object:GetBoundingBox(0))
		local MaxExtent = math.max(ModelSize.X, ModelSize.Y, ModelSize.Z)

		local CameraDistance = MaxExtent * 2
		local ModelPosition = Object:GetPivot().Position

		if Force then
			Viewport.Camera.CFrame =
				CFrame.new(ModelPosition + Vector3.new(0, MaxExtent / 2, CameraDistance), ModelPosition)
		else
			Creator.TweenModule
				:Tween(Viewport.Camera, 0.3, {
					CFrame = CFrame.new(ModelPosition + Vector3.new(0, MaxExtent / 2, CameraDistance), ModelPosition),
				}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
				:Play()
		end
	end

	function Viewport:Destroy(...)
		Frame:Destroy(...)
		return self
	end

	if Viewport.Focused then
		Viewport:Focus()
	end

	return Viewport
end

return ViewportModule
