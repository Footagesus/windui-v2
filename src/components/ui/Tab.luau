local Creator = require(script.Parent.Parent.Parent.modules.creator)
local Types = require(script.Parent.Parent.Parent.types)

type TabModuleInitType = {
	SelectTab: (self: TabModuleInitType, Index: string) -> TabModuleInitType,
	New: (self: TabModuleInitType, Properties: Types.TabPropertiesType) -> Types.TabType,

	Tabs: { [string]: Types.TabType },
	CurrentTab: string,
	OnSelectFuncs: {},
}

type TabModuleType = {
	Init: (self: TabModuleType) -> TabModuleInitType,
}

--[[
type TabProps = {
	Title: string,
	Icon: string,
	IconSize: number?,
	Selected: boolean?,

	Window: Types.WindowType,

	Parent: Instance,
	ContentParent: Instance, -- parent for right contetn panel
}
]]

--

local TabModule: TabModuleType = {
	--Tabs = {},
	--CurrentTab = nil,

	--SelectTab = nil,
	--New = nil,
	Init = nil,

	--OnSelectFuncs = {},
}

local TagModule = require(script.Parent.Tag)

--

function TabModule:Init()
	local Self: TabModuleInitType = {
		Tabs = {},
		CurrentTab = nil,

		SelectTab = nil,
		New = nil,

		OnSelectFuncs = {},
	}

	function Self:SelectTab(NewIndex)
		self.CurrentTab = NewIndex

		for CustomIndex, Func in next, self.OnSelectFuncs do
			Func(NewIndex == CustomIndex)
		end

		for Index, Tab in next, self.Tabs do
			if Index ~= NewIndex then
				Tab.Selected = false

				Tab.ContentFrame.Visible = false

				local TabFrameColor = Creator.ThemeModule:SetThemeTag(Tab.TabFrame, "ImageColor3", Tab.AccentColor)
				local TitleFrameColor = Creator.ThemeModule:SetThemeTag(Tab.TitleFrame, "TextColor3", Tab.TitleColor)

				Creator.TweenModule
					:Tween(
						Tab.TabFrame,
						0.11,
						{ ImageColor3 = TabFrameColor.Color, ImageTransparency = TabFrameColor.Transparency }
					)
					:Play()

				Creator.TweenModule
					:Tween(
						Tab.TitleFrame,
						0.11,
						{ TextColor3 = TitleFrameColor.Color, TextTransparency = TitleFrameColor.Transparency }
					)
					:Play()

				if Tab.IconFrame then
					local IconFrameColor = Creator.ThemeModule:SetThemeTag(Tab.IconFrame, "ImageColor3", Tab.IconColor)

					Creator.TweenModule
						:Tween(
							Tab.IconFrame,
							0.11,
							{ ImageColor3 = IconFrameColor.Color, ImageTransparency = IconFrameColor.Transparency }
						)
						:Play()
				end
			else
				Tab.Selected = true

				Tab.ContentFrame.Visible = true

				local TabFrameColor =
					Creator.ThemeModule:SetThemeTag(Tab.TabFrame, "ImageColor3", Tab.SelectedAccentColor)
				local TitleFrameColor =
					Creator.ThemeModule:SetThemeTag(Tab.TitleFrame, "TextColor3", Tab.SelectedTitleColor)

				Creator.TweenModule
					:Tween(
						Tab.TabFrame,
						0.07,
						{ ImageColor3 = TabFrameColor.Color, ImageTransparency = TabFrameColor.Transparency }
					)
					:Play()

				Creator.TweenModule
					:Tween(
						Tab.TitleFrame,
						0.07,
						{ TextColor3 = TitleFrameColor.Color, TextTransparency = TitleFrameColor.Transparency }
					)
					:Play()

				if Tab.IconFrame then
					local IconFrameColor =
						Creator.ThemeModule:SetThemeTag(Tab.IconFrame, "ImageColor3", Tab.SelectedIconColor)

					Creator.TweenModule
						:Tween(
							Tab.IconFrame,
							0.07,
							{ ImageColor3 = IconFrameColor.Color, ImageTransparency = IconFrameColor.Transparency }
						)
						:Play()
				end
			end
		end
	end

	function Self:New(Properties)
		local Tab: Types.TabType = {
			Index = Creator:GenerateGUID(),
			Title = Properties.Title or "Tab",
			Icon = Properties.Icon,
			IconSize = Properties.IconSize or 12 * Creator.GlobalScale,
			Selected = Properties.Selected or false,

			IsTopbar = Properties.IsTopbar ~= false,

			SelectedAccentColor = Properties.SelectedAccentColor or "Tab",
			SelectedTitleColor = Properties.SelectedTitleColor or "TabTitle",
			SelectedIconColor = Properties.SelectedIconColor or "TabIcon",
			AccentColor = Properties.AccentColor or "TabHidden",
			TitleColor = Properties.TitleColor or "TabHiddenTitle",
			IconColor = Properties.IconColor or "TabHiddenIcon",

			OnSelect = nil,

			HolderFrame = nil,
			IconFrame = nil,
			TitleFrame = nil,
			TabFrame = nil,
			ContentFrame = nil,

			SetIcon = nil,
			SetTitle = nil,

			TopbarHeight = (22 * 2) - Properties.Window.Padding,
			Radius = math.round(12 * Creator.GlobalScale),

			-- #ELEMENT#1#TAB
			Paragraph = nil,
			Switch = nil,
			Checkbox = nil,
			ButtonGroup = nil,
			Button = nil,
			Slider = nil,
			Input = nil,
			Colorpicker = nil,
			Tag = nil,
			Group = nil,
			Progress = nil,
			Code = nil,
			Dropdown = nil,
			HStack = nil,
			VStack = nil,
			Image = nil,
			Accordion = nil,
			Viewport = nil,
			Label = nil,
			Space = nil,
			Divider = nil,
			Keybind = nil,

			--
		}

		local Title = Creator:New("TextLabel", {
			Text = Properties.Window.SidebarOnlyIcon and string.sub(Tab.Title, 1, 2) or Tab.Title,
			ThemeTag = {
				TextColor3 = Tab.TitleColor,
			},
			TextSize = Properties.Window.SidebarOnlyIcon and math.round(14 * Creator.GlobalScale)
				or math.round(12 * Creator.GlobalScale),
			FontFace = Properties.Window.SidebarOnlyIcon and Creator:SetFont("SemiBold") or Creator:SetFont("Medium"),
			Size = UDim2.new(1, 0, 1, 0),
			TextXAlignment = Properties.Window.SidebarOnlyIcon and "Center" or "Left",
			TextYAlignment = "Center",
			TextTruncate = not Properties.Window.SidebarOnlyIcon and "AtEnd" or nil,
			BackgroundTransparency = 1,
			Name = "Title",
		})

		local TabFrame = Creator:DynamicShape(Properties.Window.Radius - Properties.Window.Padding, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = Tab.AccentColor,
			},
			Name = "Content",
		}, {
			Creator:New("UIListLayout", {
				FillDirection = "Horizontal",
				Padding = UDim.new(0, -math.round((8 * Creator.GlobalScale))),
				VerticalAlignment = "Center",
				HorizontalAlignment = "Center",
			}),
			Creator:New("Frame", {
				Name = "Left",
				Size = UDim2.new(0, 0, 1, 0),
				BackgroundTransparency = 1,
				AutomaticSize = "X",
				Visible = false,
			}, {
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					Padding = UDim.new(0, 0),
					VerticalAlignment = "Center",
				}),
				Creator:New("UIPadding", {
					PaddingLeft = UDim.new(0, 6 * Creator.GlobalScale),
					PaddingRight = UDim.new(0, 6 * Creator.GlobalScale),
				}),
			}),
			Creator:New("Frame", {
				Name = "Center",
				Size = UDim2.new(0, 0, 1, 0),
				BackgroundTransparency = 1,
				Visible = not Properties.Window.SidebarOnlyIcon,
				--AutomaticSize = "X",
			}, {
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					Padding = UDim.new(0, 0),
					VerticalAlignment = "Center",
				}),
				Creator:New("UIPadding", {
					PaddingLeft = UDim.new(0, 8 * Creator.GlobalScale),
					PaddingRight = UDim.new(0, 8 * Creator.GlobalScale),
				}),

				Title,
			}),
			Creator:New("Frame", {
				Name = "Right",
				Size = UDim2.new(0, 0, 1, 0),
				BackgroundTransparency = 1,
				AutomaticSize = "X",
				Visible = false,
			}, {
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					Padding = UDim.new(0, 3 * Creator.GlobalScale),
					VerticalAlignment = "Center",
				}),
				Creator:New("UIPadding", {
					PaddingLeft = UDim.new(0, 5 * Creator.GlobalScale),
					PaddingRight = UDim.new(0, 5 * Creator.GlobalScale),
				}),
			}),
		}, true)

		local Highlight = Creator:DynamicShape(Properties.Window.Radius - Properties.Window.Padding, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			Name = "Highlight",
			ImageColor3 = Color3.fromHex("#f7f7ff"),
			ImageTransparency = 1, --0.95
		})

		local HolderFrame = Creator:New("Frame", {
			Size = UDim2.new(1, 0, 0, Tab.Radius * 2),
			Parent = Properties.Parent,
			Name = "Tab",
			BackgroundTransparency = 1,
		}, {
			TabFrame,
			Highlight,
		})

		local ContentTopbar = Tab.IsTopbar
				and Creator:New("Frame", {
					Size = UDim2.new(1, 0, 0, Tab.TopbarHeight),
					BackgroundTransparency = 1,
					ClipsDescendants = true,
					Name = "Topbar",
					ZIndex = 999,
				}, {
					--[[Creator:New("Frame", {
				Name = "Blur",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			}, {
				Creator:New("UICorner", {
					--CornerRadius = UDim.new(1, 0),
					TopLeftRadius = UDim.new(1, 0),
					TopRightRadius = UDim.new(1, 0),
					BottomLeftRadius = UDim.new(0, 0),
					BottomRightRadius = UDim.new(0, 0),
				}),
				Creator:New("UIBlur", {
					Strength = "Medium",
				}, {
	
					Creator:New("UIGradient", {
						ThemeTag = {
							Color = "HeaderGradient",
						},
						Rotation = -90,
					}),
				}),
			}),]]
					Creator:DynamicShape(Properties.Window.Radius - Properties.Window.Padding, "Squircle", {
						Size = UDim2.new(1, 0, 2, 0),
						ThemeTag = {
							ImageColor3 = "Panel",
						},
						ImageTransparency = 0.5,
					}, {
						Creator:New("UIGradient", {
							ThemeTag = {
								Color = "HeaderHalfGradient",
							},
							Rotation = -90,
						}),
					}),

					Creator:New("Frame", {
						Name = "Background",
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
					}, {

						Creator:New("UIListLayout", {
							FillDirection = "Horizontal",
							Padding = UDim.new(0, 0),
							VerticalAlignment = "Center",
						}),

						Creator:New("UIPadding", {
							PaddingLeft = UDim.new(0, 8 * Creator.GlobalScale),
							PaddingRight = UDim.new(0, 8 * Creator.GlobalScale),
						}),

						Creator:New("TextLabel", {
							Text = Tab.Title,
							ThemeTag = {
								TextColor3 = "Foreground",
							},
							TextSize = 14 * Creator.GlobalScale,
							FontFace = Creator:SetFont("Medium"),
							Size = UDim2.new(1, 0, 1, 0),
							TextXAlignment = "Left",
							TextYAlignment = "Center",
							TextWrapped = true,
							BackgroundTransparency = 1,
							Name = "Title",
						}),
					}),
				})
			or nil

		local ContentContent = Creator:New("ScrollingFrame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Name = "Content",
			ScrollingDirection = "Y",
			ScrollBarThickness = 0,
			ScrollBarImageTransparency = 1,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = "Y",
		}, {
			Creator:New("UIListLayout", {
				FillDirection = "Vertical",
				Padding = UDim.new(0, 4 * Creator.GlobalScale),
				HorizontalAlignment = "Center",
				--HorizontalFlex = "Fill",
			}),
			Creator:New("UIPadding", {
				PaddingTop = UDim.new(
					0,
					Tab.IsTopbar and (Tab.TopbarHeight + 2) or math.round(6 * Creator.GlobalScale)
				),
				PaddingLeft = UDim.new(0, math.round(6 * Creator.GlobalScale)),
				PaddingRight = UDim.new(0, math.round(6 * Creator.GlobalScale)),
				PaddingBottom = UDim.new(0, math.round(6 * Creator.GlobalScale)),
			}),
		})

		local ContentFrame = Creator:New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			Parent = Properties.ContentParent,
			BackgroundTransparency = 1,
			Visible = false,
			Name = "Content",
		}, {
			ContentContent,
			ContentTopbar,
		})

		Tab.OnSelect = Creator.SignalModule:New(self.OnSelectFuncs, Tab.Index)

		--

		function Tab:SetIcon(NewIcon)
			self.Icon = NewIcon

			if self.Icon then
				if self.IconFrame then
					local Icon = Creator.IconsModule:GetIcon({ Icon = self.Icon })

					if Icon then
						self.IconFrame.Image = Icon
					end
				else
					self.IconFrame = Creator.IconsModule:GetImage({
						Icon = Tab.Icon,
						IconSize = Tab.IconSize,
						IconTheme = Tab.IconColor,
					})

					self.IconFrame.Parent = TabFrame.Left
				end

				TabFrame.Left.Visible = true
			else
				self.Icon = nil

				if self.IconFrame then
					self.IconFrame:Destroy()
				end

				TabFrame.Left.Visible = false
			end

			--TabModule:SelectTab(self.Index)

			return self
		end

		function Tab:SetTitle(NewTitle)
			if Title then
				Title.Text = NewTitle
			end
			if ContentTopbar and ContentTopbar:FindFirstChild("Title") then
				ContentTopbar.Title.Text = NewTitle
			end

			return self
		end

		Tab:SetIcon(Tab.Icon)

		if not Tab.Icon and Properties.Window.SidebarOnlyIcon then
			TabFrame.Left.Visible = true
			Title.Parent = TabFrame.Left
		end

		--

		Tab.HolderFrame = HolderFrame
		Tab.TabFrame = TabFrame
		--Tab.IconFrame = TabFrame
		Tab.TitleFrame = Title
		Tab.ContentFrame = ContentFrame

		self.Tabs[Tab.Index] = Tab

		--print(Properties.Selected, self.CurrentTab, Tab.Index)
		if Tab.Selected and self.CurrentTab == nil then
			self:SelectTab(Tab.Index)
		end

		local TabHoldInput
		local IsAllowed = false

		Creator:AddSignal(TabFrame.InputBegan, function(Input: InputObject)
			if Creator:IsInputClick(Input) and not Creator:IsInputExist(Input) and not TabHoldInput then
				TabHoldInput = Creator:AddInput(Input)

				IsAllowed = true
			end
		end)

		Creator:AddSignal(TabFrame.MouseButton1Click, function()
			if IsAllowed then
				self:SelectTab(Tab.Index)

				IsAllowed = false
			end
		end)

		local function TweenHover()
			Creator.TweenModule:Tween(Highlight, 0.12, { ImageTransparency = 0.95 }):Play()
		end
		local function TweenUnHover()
			Creator.TweenModule:Tween(Highlight, 0.2, { ImageTransparency = 1 }):Play()
		end

		local HoverAllowed = true
		local Hovered = false

		--[[Creator:AddSignal(TabFrame.InputBegan, function(Input: InputObject)
			if Creator:IsInputMove(Input) then
				for _, Frame in next, Properties.IgnoreFrames or {} do
					if Creator:IsPointInFrame(Creator:GetCursor(Input), Frame) then
						HoverAllowed = false
					else
						HoverAllowed = true
					end
				end

				if HoverAllowed then
					Hovered = true

					TweenHover()
				else
					Hovered = false
					TweenUnHover()
				end
			end
		end)]]

		Creator:AddSignal(TabFrame.InputChanged, function(Input: InputObject)
			if Creator:IsInputMove(Input) then
				for _, Frame in next, Properties.IgnoreFrames or {} do
					if Frame.Visible and Creator:IsPointInFrame(Creator:GetCursor(Input), Frame) then
						HoverAllowed = false
					else
						HoverAllowed = true
					end
				end

				if HoverAllowed and not Hovered then
					--Hovered = true

					TweenHover()
				else
					Hovered = false

					TweenUnHover()
				end
			end
		end)

		Creator:AddSignal(
			TabFrame.InputEnded,
			function(Input: InputObject) -- .inputended is more stable than fucking .mouseleave
				--print(Creator:IsInputMove(Input))
				--print(Creator:IsInputExist(Input))
				--print(Creator:CompareInputs(TabHoldInput, Input))
				if
					Creator:IsInputMove(Input)
					--and not Creator:IsInputExist(Input)
					--and Creator:CompareInputs(TabHoldInput, Input)
				then
					TabHoldInput = nil
					IsAllowed = false
					Hovered = false

					TweenUnHover()
				end
			end
		)

		local function ResetSize()
			local function GetSideWidth(Side)
				if not Side.Visible then
					return 0
				end

				return Side.AbsoluteSize.X / Creator.UIScale + TabFrame.UIListLayout.Padding.Offset
				--- math.round(4 * Creator.GlobalScale)
				--- Side.UIPadding.PaddingRight.Offset
				--+ 2 * math.round(8 * Creator.GlobalScale)
			end

			TabFrame.Center.Size = UDim2.new(1, -(GetSideWidth(TabFrame.Left) + GetSideWidth(TabFrame.Right)), 1, 0)
		end

		Creator:AddSignal(TabFrame.Right:GetPropertyChangedSignal("Visible"), ResetSize)
		Creator:AddSignal(TabFrame.Right:GetPropertyChangedSignal("AbsoluteSize"), ResetSize)
		Creator:AddSignal(TabFrame.Left:GetPropertyChangedSignal("Visible"), ResetSize)
		Creator:AddSignal(TabFrame.Left:GetPropertyChangedSignal("AbsoluteSize"), ResetSize)

		-- #ELEMENTS#0#TAB
		for _, Element in next, script.Parent.Parent.elements:GetChildren() do
			local ElementInfo = require(Element)

			Tab[Element.Name] = function(self, ElementProperties)
				ElementProperties = ElementProperties or {}
				ElementProperties.Parent = ContentContent
				ElementProperties.Window = Properties.Window
				ElementProperties.Config = Properties.Window.Config
				ElementProperties.Library = Properties.Library
				ElementProperties.Creator = Creator
				ElementProperties.ScrollFrame = ContentContent
				ElementProperties.ListPadding = ContentContent.UIListLayout.Padding.Offset

				local Element = ElementInfo:New(ElementProperties)

				if ElementProperties.Flag then
					Properties.Window.AllElementsWithFlag[ElementProperties.Flag] = Element
				end
				table.insert(Properties.Window.AllElements, Element)

				return Element
			end
		end

		-- tag
		function Tab:Tag(TagProperties)
			TagProperties.Parent = TabFrame.Right
			TagProperties.Window = Properties.Window

			if not Properties.Window.SidebarOnlyIcon and not TabFrame.Right.Visible then
				TabFrame.Right.Visible = true
			end

			return TagModule:New(TagProperties)
		end

		return Tab
	end

	return Self
end

return TabModule
