local Creator = require(script.Parent.Parent.Parent.modules.creator)
local Types = require(script.Parent.Parent.Parent.types)

type ModalModuleType = {
	New: (self: ModalModuleType, Properties: Types.ModalPropertiesType) -> Types.ModalType,
}

local ModalModule: ModalModuleType = {
	New = nil,
}

function ModalModule:New(Properties)
	local Modal: Types.ModalType = {
		Index = Creator:GenerateGUID(),

		Size = Properties.Size or Vector2.new(220, 120),
		DefaultScale = Properties.DefaultScale or 1,

		Radius = Properties.Radius or Properties.Window.Radius,

		BackgroundColor = Properties.BackgroundColor or "Background",

		HolderFrame = nil,
		ModalFrame = nil,

		Closed = true,

		Open = nil,
		Close = nil,
	}

	local Frame = Creator:DynamicShape(Modal.Radius, "Squircle", {
		Size = UDim2.new(1, 0, 1, 0),
		ThemeTag = {
			ImageColor3 = Modal.BackgroundColor,
		},
		Active = true,
	})

	local Holder = Creator:New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(Modal.Size.X, Modal.Size.Y),
		Name = "Modal",
		Visible = false,
		Parent = Properties.Parent,
		Active = true,
		ZIndex = 9999,
	}, {
		Creator:New("UIScale", {
			Scale = Modal.DefaultScale,
		}),
		Creator:New("UICorner", {
			CornerRadius = UDim.new(0, Modal.Radius),
		}),
		Creator:New("UIShadow", {
			Name = "Shadow",
			BlurRadius = UDim.new(0, 48),
			ThemeTag = {
				Color = "ShadowHidden",
			},
		}),
		Creator:New("Frame", {
			Name = "Static",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
		}),
		Creator:New("CanvasGroup", {
			Name = "Transparency",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			GroupTransparency = 1,
		}, {
			Frame,
		}),
	})

	--local ModalFrameInput = Creator:GenerateGUID()
	Creator:AddSignal(Frame.InputBegan, function(Input: InputObject)
		if Creator:IsInputClick(Input) and not Creator:IsInputExist(Input) then
			--Creator.CurrentInput = DarkeningFrameInput
			Creator:AddInput(Input)
		end
	end)

	Modal.HolderFrame = Holder
	Modal.ModalFrame = Frame

	function Modal:Open()
		self.Closed = false

		Frame.Parent = Holder:FindFirstChild("Transparency")
		Holder.Visible = true

		if Properties.Window and Properties.Window.ActiveDialogs then
			Properties.Window:ShowSomething()
			Properties.Window.ActiveDialogs[Modal.Index] = Modal
		end

		local ShadowColor = Creator.ThemeModule:SetThemeTag(Holder.Shadow, "Color", "Shadow")
		Creator.TweenModule:Tween(Holder:FindFirstChild("Transparency"), 0.18, { GroupTransparency = 0 }):Play()
		Creator.TweenModule
			:Tween(
				Holder:FindFirstChild("Shadow"),
				0.18,
				{ Color = ShadowColor.Color, Transparency = ShadowColor.Transparency }
			)
			:Play()

		task.spawn(function()
			task.wait(0.18)

			if not self.Closed then
				Frame.Parent = Holder.Static
			end
		end)

		return self
	end

	function Modal:Close(DestroyOnClose)
		self.Closed = true

		Frame.Parent = Holder:FindFirstChild("Transparency")

		if Properties.Window and Properties.Window.ActiveDialogs then
			Properties.Window.ActiveDialogs[Modal.Index] = nil

			if next(Properties.Window.ActiveDialogs) == nil then
				Properties.Window:HideSomething()
			end
		end

		local ShadowHiddenColor = Creator.ThemeModule:SetThemeTag(Holder.Shadow, "Color", "ShadowHidden")
		Creator.TweenModule:Tween(Holder:FindFirstChild("Transparency"), 0.18, { GroupTransparency = 1 }):Play()
		Creator.TweenModule
			:Tween(
				Holder:FindFirstChild("Shadow"),
				0.18,
				{ Color = ShadowHiddenColor.Color, Transparency = ShadowHiddenColor.Transparency }
			)
			:Play()

		task.spawn(function()
			task.wait(0.18)

			if self.Closed then
				Holder.Visible = false

				if DestroyOnClose then
					Holder:Destroy()
				end
			end
		end)

		return self
	end

	return Modal
end

return ModalModule
