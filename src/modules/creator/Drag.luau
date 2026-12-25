local Types = require(script.Parent.Parent.Parent.types)

local DragModule: Types.DragModuleType = {
	Init = nil,
	New = nil,
}

local Creator: Types.CreatorType

function DragModule:Init(CreatorObj: Types.CreatorType)
	Creator = CreatorObj

	return self
end

function DragModule:New(FrameToMove, FramesThatMove, OnHold, OnRelease, OnMove, IsSmooth)
	local Drag: Types.DragType = {
		CurrentMoving = nil,

		Disable = nil,
		Enable = nil,

		Allowed = true,
	}

	--local Allowed = true

	--local CurrentFingerInput

	for _, MoveFrame in next, FramesThatMove do
		local MoveFrameInput
		local CurrentPos
		local CurrentFramePos

		local LastCursor
		local LastTime = os.clock()
		local Velocity = 0

		Creator:AddSignal(MoveFrame.InputBegan, function(Input: InputObject)
			if Drag.Allowed then
				if Creator:IsInputClick(Input) and not Creator:IsInputExist(Input) and not MoveFrameInput then
					if Drag.CurrentMoving and Drag.CurrentMoving ~= MoveFrame then
						return
					end

					Drag.CurrentMoving = MoveFrame
					MoveFrameInput = Creator:AddInput(Input)

					LastCursor = Creator:GetCursor(Input)
					LastCursor = Vector2.new(LastCursor.X, LastCursor.Y)
					LastTime = os.clock()
					Velocity = 0

					--Creator.CurrentInput = MoveFrameInput
					--CurrentFingerInput = Input

					CurrentPos = Creator.Services.UserInputService.MouseEnabled
							and Creator.Services.UserInputService:GetMouseLocation()
						or Input.Position

					CurrentFramePos = FrameToMove.Position

					OnHold(MoveFrame)
				end
			end
		end)

		Creator:AddSignal(Creator.Services.UserInputService.InputEnded, function(Input: InputObject)
			if
				Creator:IsInputClick(Input)
				and Creator:IsInputExist(Input)
				and Creator:CompareInputs(MoveFrameInput, Input)
			then
				if Drag.CurrentMoving ~= MoveFrame then
					return
				end

				--Creator.CurrentInput = nil
				Drag.CurrentMoving = nil
				--CurrentFingerInput = nil
				MoveFrameInput = Creator:RemoveInput(Input)

				CurrentPos = nil
				CurrentFramePos = nil

				LastCursor = nil

				OnRelease(MoveFrame)
			end
		end)

		Creator:AddSignal(Creator.Services.UserInputService.InputChanged, function(Input: InputObject)
			if Drag.Allowed then
				if
					Creator:IsInputMove(Input)
					and Creator:IsInputExist(Input)
					and Creator:CompareInputs(MoveFrameInput, Input)
				then
					if Drag.CurrentMoving ~= MoveFrame then
						return
					end

					local NewPos = Creator.Services.UserInputService.MouseEnabled
							and Creator.Services.UserInputService:GetMouseLocation()
						or Input.Position

					local NewFramePos = CurrentFramePos
						+ (UDim2.fromOffset(NewPos.X, NewPos.Y) - UDim2.fromOffset(CurrentPos.X, CurrentPos.Y))

					if NewFramePos == CurrentFramePos then
						return
					end

					OnMove(MoveFrame)

					local Cursor = Creator:GetCursor(Input)
					local Now = os.clock()
					local Dt = math.max(Now - LastTime, 1 / 240)

					local InstantVelocity = math.abs(Vector2.new(Cursor.X, Cursor.Y).Magnitude - LastCursor.Magnitude)
						/ Dt

					Velocity = Velocity + (InstantVelocity - Velocity) * 0.35

					LastCursor = Vector2.new(Cursor.X, Cursor.Y)
					LastTime = Now

					local Alpha = math.clamp(Velocity / 2000, 0, 1)
					local TweenTime = (0.3 - (0.3 - 0.05) * Alpha)

					if IsSmooth then
						Creator.TweenModule
							:Tween(
								FrameToMove,
								TweenTime,
								{ Position = NewFramePos },
								Enum.EasingStyle.Quint,
								Enum.EasingDirection.Out
							)
							:Play()
					else
						FrameToMove.Position = NewFramePos
					end
				end
			end
		end)
	end

	function Drag:Enable()
		self.Allowed = true

		return self
	end

	function Drag:Disable()
		self.Allowed = false

		return self
	end

	return Drag
end

return DragModule
