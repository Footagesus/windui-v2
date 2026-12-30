local KeybindElement = {}

local CheckboxModule = require(script.Parent.Parent.ui.Checkbox)

local function Display(Key)
	if typeof(Key) == "string" then
		return Key
	else
		return Key.Name
	end
end

function KeybindElement:New(Properties)
	local Keybind = require(script.Parent).Element:New(Properties)

	if Keybind and Keybind.Frame then
		Keybind.Frame.Right.Visible = true

		Keybind.KeyCode = Properties.KeyCode or Enum.KeyCode.G
		Keybind.IgnoreKeyCodes = Properties.IgnoreKeyCodes
			or { Enum.UserInputType.MouseButton1, Enum.UserInputType.MouseButton2 }

		Keybind.CanToggled = Properties.CanToggled or false
		Keybind.Enabled = Properties.Enabled ~= false
		Keybind.Value = { KeyCode = Keybind.KeyCode.Name, Enabled = Keybind.CanToggled and Keybind.Enabled or nil }

		local Listening = false

		local ButtonFrame
		ButtonFrame = require(script.Parent.Parent.ui.Button):New({
			Parent = Keybind.Frame.Right,
			Window = Properties.Window,
			Library = Properties.Library,
			IsTitleBold = true,
			AutoTitleSize = false,
			Radius = Properties.Window.ElementRadius - 6,

			Title = Display(Keybind.KeyCode),
			--Icon = "lucide:chevron-down",
			AccentColor = "StretchButton2",
			--IconColor = "StretchButtonIcon",

			MaxWidth = Properties.MaxButtonWidth or 180,

			OnClick = function()
				if not Listening then
					Listening = true
					ButtonFrame:SetTitle("···")
				else
					Listening = false
					ButtonFrame:SetTitle(Display(Keybind.KeyCode))
				end
			end,
		})
		ButtonFrame.HolderFrame.ZIndex = -99
		ButtonFrame.HolderFrame.LayoutOrder = 99

		ButtonFrame.HolderFrame.Size = UDim2.new(
			ButtonFrame.HolderFrame.Size.X.Scale,
			ButtonFrame.HolderFrame.Size.X.Offset,
			0,
			math.round(16 * Properties.Creator.GlobalScale)
		)

		local Checkbox
		if Keybind.CanToggled then
			local PropertiesCopy = table.clone(Keybind)
			PropertiesCopy.Value.Enabled = Keybind.Enabled
			PropertiesCopy.Parent = Keybind.Frame.Right
			PropertiesCopy.Config = nil
			--PropertiesCopy.RefractionLayers = { ButtonFrame.ButtonFrame.Background }
			PropertiesCopy.OnToggle = function(Value)
				Keybind.Enabled = Value

				Keybind.Value.Enabled = Value

				if Keybind.Config then
					Keybind.Config:SaveChanges(Keybind)
				end
			end

			Checkbox = CheckboxModule:New(PropertiesCopy)
		end

		function Keybind:Set(KeyCode: Enum.KeyCode | { KeyCode: string, Enabled: boolean? })
			--print(typeof(KeyCode), KeyCode.Enabled, KeyCode.KeyCode)
			self.KeyCode = typeof(KeyCode) == "string" and Enum.KeyCode[KeyCode]
				or typeof(KeyCode) == "table" and Enum.KeyCode[KeyCode.KeyCode]
				or KeyCode
			self.Value.KeyCode = self.KeyCode.Name

			if typeof(KeyCode) == "table" then
				Keybind.Enabled = KeyCode.Enabled or Keybind.Enabled
			end

			ButtonFrame:SetTitle(Display(self.KeyCode))

			if Keybind.Config then
				Keybind.Config:SaveChanges(Keybind)
			end

			return self
		end

		Properties.Creator:AddSignal(
			Properties.Creator.Services.UserInputService.InputBegan,
			function(Input: InputObject, GameProcessed)
				if GameProcessed then
					return
				end

				local NewKeyCode
				if
					Input.UserInputType == Enum.UserInputType.MouseButton1
					or Input.UserInputType == Enum.UserInputType.MouseButton2
				then
					NewKeyCode = Input.UserInputType
				elseif Input.KeyCode ~= Enum.KeyCode.None then
					NewKeyCode = Input.KeyCode
				end

				if Listening then
					if NewKeyCode then
						if table.find(Keybind.IgnoreKeyCodes, NewKeyCode) then
							return
						end

						Listening = false
						Keybind:Set(NewKeyCode)
					end
				elseif NewKeyCode == Keybind.KeyCode and Keybind.OnKeyCode and Keybind.Enabled then
					Keybind.OnKeyCode(NewKeyCode)
				end
			end
		)
	end

	return Keybind
end
return KeybindElement
