local Types = require(script.Parent.Parent.Parent.types)
local Creator = require(script.Parent.Parent.Parent.modules.creator)

local IslandModule: Types.IslandModuleType = {
	New = nil,
}

function IslandModule:New(Properties)
	local Island: Types.IslandType = {
		Position = Properties.Position or UDim2.new(0.5, 0, 0, (44 + 12 + 12) / 2),
		--Position = Properties.Position or UDim2.new(0.5, 0, 0.5, 0), --test
		SafeSize = Properties.SafeSize or Vector2.new(80, 36),
		Draggable = Properties.Draggable,

		OpenHoldDuration = 0.35,

		Activity = nil,
		RefreshActivities = nil,

		Opened = nil,
		Closed = nil,
		Refreshing = nil,

		BigOpened = false,

		Padding = 8,

		Activities = {},
		CurrentActivity = nil,
		BigCurrentActivity = nil,

		Templates = require(script.templates),
	}

	local HiddenActivities = {}

	local SubActivityObjects = {}

	local Dragged = false
	local IsLastBigOpened = false

	--local CurrentActivityHolding = nil

	local function CreateIsland(Parent, IsSub)
		local SmallFrame = Creator:New("Frame", {
			Name = "Small",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
		}, {
			Creator:New("Frame", {
				Name = "Left",
				BackgroundTransparency = 1,
				AutomaticSize = "X",
				Size = UDim2.new(0, 0, 1, 0),
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0),
			}, {
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					VerticalAlignment = "Center",
					HorizontalAlignment = "Center",
					Padding = UDim.new(0, -4),
				}),
			}),
			Creator:New("Frame", {
				Name = "Right",
				BackgroundTransparency = 1,
				AutomaticSize = "X",
				Size = UDim2.new(0, 0, 1, 0),
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
			}, {
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					VerticalAlignment = "Center",
					HorizontalAlignment = "Center",
					Padding = UDim.new(0, -4),
				}),
			}),
		})
		local BigFrame = Creator:New("Frame", {
			Name = "Big",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			AnchorPoint = Vector2.new(0.5, 0.25),
			Position = UDim2.new(0.5, 0, 0.25, 0),
		}, {
			Creator:New("Frame", {
				Name = "Left",
				BackgroundTransparency = 1,
				AutomaticSize = "X",
				Size = UDim2.new(0.5, 0, 1, -(Island.SafeSize.Y * 2) + 8),
				AnchorPoint = Vector2.new(0, 0),
				Position = UDim2.new(0, 0, 0, 0),
			}),
			Creator:New("Frame", {
				Name = "Right",
				BackgroundTransparency = 1,
				AutomaticSize = "X",
				Size = UDim2.new(0.5, 0, 1, -(Island.SafeSize.Y * 2) + 8),
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 0, 0, 0),
			}),
			Creator:New("Frame", {
				Name = "Footer",
				BackgroundTransparency = 1,
				AutomaticSize = "X",
				Size = UDim2.new(1, 0, 0, (Island.SafeSize.Y * 2) - 8),
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, 0),
			}),
		})

		local UIScale = Creator:New("UIScale", {
			Scale = 1, -- 1.2
		})

		local Background = Creator:DynamicShape(IsSub and 9999 or Island.SafeSize.Y, "Squircle", {
			Size = UDim2.new(1, -2, 1, -2),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Name = "Background",
			ThemeTag = {
				ImageColor3 = "IslandTransparent",
			},
		}, nil, nil, nil, UIScale)

		local Stroke = Creator:DynamicShape(IsSub and 9999 or Island.SafeSize.Y, "SquircleStroke_Outer_1", {
			Size = UDim2.new(1, 2, 1, 2),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Name = "Stroke",
			ThemeTag = {
				ImageColor3 = "IslandStrokeTransparent",
			},
		}, {
			Background,
			Creator:New("Frame", {
				Size = UDim2.new(1, -4, 1, -4),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Name = "Fallback",
				Visible = false,
				ThemeTag = {
					BackgroundColor3 = "Island",
				},
			}, {
				Creator:New("UICorner", {
					CornerRadius = UDim.new(0, IsSub and 999 or Island.SafeSize.Y),
				}),
			}),
		}, nil, nil, UIScale)

		local Frame = Creator:New("TextButton", {
			--Size = UDim2.new(0, Island.SafeSize.X, 0, Island.SafeSize.Y),
			Size = UDim2.new(0, 0, 0, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BackgroundTransparency = 1,
			Text = "",
			Parent = Parent,
		}, {
			UIScale,
			Creator:New("UICorner", {
				CornerRadius = UDim.new(0, IsSub and 999 or Island.SafeSize.Y),
			}),
			Creator:New("UIShadow", {
				Name = "Shadow",
				BlurRadius = UDim.new(0, 48),
				ThemeTag = {
					Color = "IslandShadowTransparent",
				},
			}),
			Stroke,
			Creator:New("Frame", {
				Name = "Small",
				BackgroundTransparency = 1,
				--AutomaticSize = "X",
				Size = UDim2.new(1, 0, 1, 0),
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0),
			}, {
				Creator:New("CanvasGroup", {
					Name = "Transparency",
					BackgroundTransparency = 1,
					GroupTransparency = 1,
					Size = UDim2.new(1, 0, 1, 0),
				}, {
					SmallFrame,
				}),
				Creator:New("Frame", {
					Name = "Static",
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 1, 0),
				}),
			}),
			Creator:New("Frame", {
				Name = "Big",
				BackgroundTransparency = 1,
				--AutomaticSize = "X",
				Size = UDim2.new(1, 0, 1, 0),
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 0),
				Visible = false,
			}, {
				Creator:New("CanvasGroup", {
					Name = "Transparency",
					BackgroundTransparency = 1,
					GroupTransparency = 1,
					Size = UDim2.new(1, 0, 1, 0),
				}, {
					BigFrame,
					Creator:New("UICorner", {
						CornerRadius = UDim.new(0, Island.SafeSize.Y),
					}),
				}),
				Creator:New("Frame", {
					Name = "Static",
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 1, 0),
				}),
			}),
		})

		return Frame, Stroke, Background, SmallFrame, BigFrame
	end

	local Frame, Stroke, Background, SmallFrame, BigFrame = CreateIsland()
	Frame.ZIndex = 9999999999

	local Holder = Creator:New("Frame", {
		Name = "Island",
		Size = UDim2.new(0, Island.SafeSize.X, 0, Island.SafeSize.Y),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = Island.Position,
		BackgroundTransparency = 1,
		Parent = Properties.Parent,
		ZIndex = 9999999999,
	}, {
		Frame,
	})

	--local DragWrapper
	local IsHolding = false
	local HoldDuration

	--local MainActivityHoldID = Creator:GenerateGUID()

	--
	do
		-- drag

		if Island.Draggable then
			--DragWrapper =
			Creator.DragModule:New(Holder, { Frame }, function()
				if not Island.BigOpened then
					Creator.TweenModule:Tween(Frame.UIScale, 0.6, { Scale = 1.2 }, Enum.EasingStyle.Quint):Play()
				end

				IsHolding = true
			end, function()
				Dragged = false
				IsHolding = false

				--CurrentActivityHolding = nil

				Creator.TweenModule
					:Tween(Frame.UIScale, 0.6, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					:Play()
			end, function()
				--print("a")
				if not Dragged then
					Dragged = true
					IsHolding = false

					--CurrentActivityHolding = nil

					Creator.TweenModule
						:Tween(Frame.UIScale, 0.6, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
						:Play()
				end
			end, true)
		else
			-- scale on hold ^
			local IslandHoldInput

			Creator:AddSignal(Frame.InputBegan, function(Input: InputObject)
				if Creator:IsInputClick(Input) and not Creator:IsInputExist(Input) and not IslandHoldInput then
					IslandHoldInput = Creator:AddInput(Input)

					Creator.TweenModule:Tween(Frame.UIScale, 0.6, { Scale = 1.2 }, Enum.EasingStyle.Quint):Play()

					IsHolding = true
				end
			end)

			Creator:AddSignal(Creator.Services.UserInputService.InputEnded, function(Input: InputObject)
				if Creator:IsInputClick(Input) and Creator:IsInputExist(Input) and IslandHoldInput then
					IslandHoldInput = Creator:RemoveInput(Input)

					Creator.TweenModule
						:Tween(Frame.UIScale, 0.6, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
						:Play()

					IsHolding = false
					--CurrentActivityHolding = nil
				end
			end)
		end

		Creator:AddSignal(Frame.MouseButton1Click, function()
			if not Island.BigOpened and not Dragged and Island.CurrentActivity and Island.CurrentActivity.OnClick then
				Island.CurrentActivity.OnClick(Island.CurrentActivity)
			end
		end)

		Creator:AddSignal(Creator.Services.RunService.Heartbeat, function(DeltaTime)
			if
				IsHolding
				and not Island.BigOpened
				and Island.CurrentActivity
				and Island.CurrentActivity.OpenBigOnHold
			then
				if Island.BigCurrentActivity then
					return
				end

				--CurrentActivityHolding = MainActivityHoldID

				if HoldDuration < Island.OpenHoldDuration then
					HoldDuration += DeltaTime
					--print(HoldDuration)
				end
				if HoldDuration >= Island.OpenHoldDuration then
					Island.BigOpened = true
					IsLastBigOpened = true
					Island.BigCurrentActivity = Island.CurrentActivity

					Island:RefreshActivities()

					IsHolding = false

					Creator.TweenModule
						:Tween(Frame.UIScale, 0.6, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
						:Play()
				end
			else
				if HoldDuration ~= 0 then
					HoldDuration = 0
				end
			end
		end)

		Creator:AddSignal(Creator.Services.UserInputService.InputBegan, function(Input)
			if
				Island.BigOpened
				and Creator:IsInputClick(Input)
				and not Creator:IsPointInFrame(Creator:GetCursor(Input), Frame)
			then
				Island.BigOpened = false
				Island:RefreshActivities()

				Island.BigCurrentActivity = nil
				--CurrentActivityHolding = nil
			end
		end)
	end

	--

	local function GetEarliest(List)
		local Earliest = nil

		for _, Current in next, List do
			if not Current or Current.Hidden == true then
				continue
			end

			if not Earliest or Current.TimeStamp < Earliest.TimeStamp then
				Earliest = Current
			end
		end

		return Earliest
	end

	local function SortActivities(List, ExcludedIDs): { Types.ActivityType }
		local Sorted = {}

		for _, Activity in next, List do
			local IsExcluded = ExcludedIDs and ExcludedIDs[Activity.ID] == true

			if not IsExcluded and ExcludedIDs then
				IsExcluded = table.find(ExcludedIDs, Activity.ID) ~= nil
			end

			if not IsExcluded and not Activity.Hidden then
				table.insert(Sorted, Activity)
			end
		end

		table.sort(Sorted, function(First, Second)
			return First.TimeStamp < Second.TimeStamp
		end)

		return Sorted
	end

	local function ClearSide(Side, IsParentNil)
		for _, Child in next, Side:GetChildren() do
			if table.find({ "UIListLayout" }, Child.ClassName) == nil then
				if IsParentNil then
					Child.Parent = nil
				else
					Child:Destroy()
				end
			end
		end
	end

	local function CreateIcon(Icon, Theme, Type, Parent, Size)
		local IconFrame = Icon
				and Creator.IconsModule:GetImage({
					Icon = Icon,
					IconSize = Size or 20,
					IconTheme = Theme,
					Radius = 6,
				})
			or nil

		if not IconFrame then
			return
		end

		IconFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		IconFrame.Position = UDim2.new(0.5, 0, 0.5, 0)

		return Creator:New("Frame", {
			Name = "Icon",
			BackgroundTransparency = 1,
			Size = UDim2.new(0, Island.SafeSize.Y, 0, Island.SafeSize.Y), --sq
			Parent = Parent,
		}, {
			IconFrame,
		})
	end

	local function CreateTitle(Title, Theme, Type, Parent)
		if not Title then
			return
		end

		return Creator:New("TextLabel", {
			AutomaticSize = "X",
			Size = UDim2.new(0, 0, 1, 0),
			BackgroundTransparency = 1,
			Parent = Parent,
			Text = Title,
			TextSize = 16,
			FontFace = Creator:SetFont("SemiBold"),
			ThemeTag = {
				TextColor3 = Theme,
			},
			--AnchorPoint = Vector2.new(0.5, 0.5),
			--Position = UDim2.new(0.5, 0, 0.5, 0),
		}, {
			Creator:New("UIPadding", {
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
			}),
		})
	end

	local function SetColors(Frame, Stroke, Background, SmallFrame, Type, StrokeColor)
		local StrokeTheme = StrokeColor or ("IslandStroke" .. Type)
		local StrokeColorValue = Creator.ThemeModule:SetThemeTag(Stroke, "ImageColor3", StrokeTheme)
		Creator.TweenModule
			:Tween(Stroke, 0.2, {
				ImageColor3 = StrokeColorValue.Color,
				ImageTransparency = StrokeColorValue.Transparency,
			})
			:Play()

		local BackgroundColor = Creator.ThemeModule:SetThemeTag(Background, "ImageColor3", "Island" .. Type)
		Creator.TweenModule
			:Tween(Background, 0.2, {
				ImageColor3 = BackgroundColor.Color,
				ImageTransparency = BackgroundColor.Transparency,
			})
			:Play()

		local ShadowColor = Creator.ThemeModule:SetThemeTag(Frame.Shadow, "Color", "IslandShadow" .. Type)
		Creator.TweenModule
			:Tween(Frame.Shadow, 0.2, {
				Color = ShadowColor.Color,
				Transparency = ShadowColor.Transparency,
			})
			:Play()
	end

	function Island:RefreshActivities()
		local CurrentRefreshing = Creator:GenerateGUID()
		local CurrentOpened = Creator:GenerateGUID()

		if
			self.BigCurrentActivity
			and (
				self.BigCurrentActivity.Hidden
				or self.Activities[self.BigCurrentActivity.ID] ~= self.BigCurrentActivity
			)
		then
			self.BigCurrentActivity = nil
			self.BigOpened = false
			--CurrentActivityHolding = nil
		elseif self.BigOpened and not self.BigCurrentActivity then
			self.BigOpened = false
		end

		self.Opened = CurrentOpened
		self.Refreshing = CurrentRefreshing
		SmallFrame.Parent = Frame.Small:FindFirstChild("Transparency")
		BigFrame.Parent = Frame.Big:FindFirstChild("Transparency")

		if
			not self.CurrentActivity
			or self.CurrentActivity.Hidden
			or self.Activities[self.CurrentActivity.ID] ~= self.CurrentActivity
		then
			self.CurrentActivity = GetEarliest(self.Activities)

			--print("a")
		end

		if self.CurrentActivity then
			Holder.Visible = true
			self.Closed = nil
		end

		local StrokeActivity = self.CurrentActivity
		if self.BigOpened and self.BigCurrentActivity then
			StrokeActivity = self.BigCurrentActivity
		end

		SetColors(Frame, Stroke, Background, SmallFrame, "", StrokeActivity and StrokeActivity.StrokeColor)
		--DragWrapper:Enable()

		if not IsLastBigOpened then
			--if self.CurrentActivity and not self.CurrentActivity.Hidden then
			Creator.TweenModule
				:Tween(Frame, 0.5, {
					Size = UDim2.new(0, Island.SafeSize.X, 0, Island.SafeSize.Y),
					Position = UDim2.new(0.5, 0, 0.5, 0),
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				:Play()
			--end
		end

		Creator.TweenModule:Tween(Frame.Small:FindFirstChild("Transparency"), 0.16, { GroupTransparency = 1 }):Play()
		Creator.TweenModule:Tween(Frame.Big:FindFirstChild("Transparency"), 0.16, { GroupTransparency = 1 }):Play()

		for Index, Activity in next, SubActivityObjects do
			SubActivityObjects[Index] = nil

			--Activity.Frame.UIScale.Scale = 0.85

			Activity.Frame.Stroke.Fallback.Visible = false

			Creator.TweenModule
				:Tween(Activity.Frame, 0.3 + (0.1 * (Index - 1)), {
					--Size = UDim2.new(0, Island.SafeSize.X, 0, Island.SafeSize.Y),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Size = UDim2.new(0, Island.SafeSize.X, 0, Island.SafeSize.Y),
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				:Play()

			Creator.TweenModule
				:Tween(Activity.Frame.UIScale, 0.18, {
					Scale = 0.75,
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				:Play()

			Activity.SmallFrame.Parent = Activity.Frame.Small:FindFirstChild("Transparency")
			Creator.TweenModule
				:Tween(Activity.Frame.Small:FindFirstChild("Transparency"), 0.16, { GroupTransparency = 1 })
				:Play()

			task.spawn(function()
				task.wait(0.1)

				SetColors(Activity.Frame, Activity.Stroke, Activity.Background, Activity.SmallFrame, "Transparent")
			end)

			task.spawn(function()
				task.wait(0.3)

				Activity.Frame:Destroy()
			end)
		end

		task.spawn(function()
			task.wait(0.16)

			if not self.BigOpened then
				Frame.Big.Visible = false
			end
		end)

		task.spawn(function()
			if not IsLastBigOpened then
				task.wait(0.3)
			end

			-- start

			ClearSide(SmallFrame.Left)
			ClearSide(SmallFrame.Right)
			ClearSide(BigFrame.Left, true)
			ClearSide(BigFrame.Footer, true)
			ClearSide(BigFrame.Right, true)

			if not self.BigOpened and self.Refreshing == CurrentRefreshing and not GetEarliest(self.Activities) then
				task.wait(0.1)

				if self.Refreshing == CurrentRefreshing and not GetEarliest(self.Activities) then
					local CurrentClosed = Creator:GenerateGUID()

					self.Closed = CurrentClosed
					self.Opened = nil

					Creator.TweenModule
						:Tween(
							Frame,
							0.75,
							{ Size = UDim2.new(0, 0, 0, 0) },
							Enum.EasingStyle.Quint,
							Enum.EasingDirection.Out
						)
						:Play()

					task.spawn(function()
						task.wait(0.11)

						SetColors(Frame, Stroke, Background, SmallFrame, "Transparent")
					end)

					task.spawn(function()
						task.wait(0.5)

						if self.Closed == CurrentClosed and not GetEarliest(self.Activities) then
							Holder.Visible = false
						end
					end)
				end
			end

			if not self.BigOpened and self.Refreshing == CurrentRefreshing then
				if self.CurrentActivity and not self.CurrentActivity.Hidden then
					if self.CurrentActivity and not self.CurrentActivity.Hidden then
						self.CurrentActivity.SmallLeftIconObject = CreateIcon(
							self.CurrentActivity.SmallLeftIcon,
							self.CurrentActivity.SmallLeftIconColor,
							"SmallLeftIcon",
							SmallFrame.Left,
							self.CurrentActivity.SmallLeftIconSize
						)

						self.CurrentActivity.SmallRightIconObject = CreateIcon(
							self.CurrentActivity.SmallRightIcon,
							self.CurrentActivity.SmallRightIconColor,
							"SmallRightIcon",
							SmallFrame.Right,
							self.CurrentActivity.SmallRightIconSize
						)

						self.CurrentActivity.SmallLeftTitleObject = CreateTitle(
							self.CurrentActivity.SmallLeftTitle,
							self.CurrentActivity.SmallLeftTitleColor,
							"SmallLeftTitle",
							SmallFrame.Left
						)

						self.CurrentActivity.SmallRightTitleObject = CreateTitle(
							self.CurrentActivity.SmallRightTitle,
							self.CurrentActivity.SmallRightTitleColor,
							"SmallRightTitle",
							SmallFrame.Right
						)
					end

					local Left = SmallFrame.Left.AbsoluteSize.X / Creator.UIScale
					local Right = (SmallFrame.Right.AbsoluteSize.X / Creator.UIScale)

					local SizeX = Left + Right + self.SafeSize.X

					local Center = -(Left - Right) / 2

					--

					local OffsetX = self.SafeSize.X / 2 + Right

					--spawn
					for Index, Activity in
						next,
						SortActivities(self.Activities, { (self.CurrentActivity and self.CurrentActivity.ID or nil) })
					do
						if Activity.ID ~= self.CurrentActivity.ID then
							local SubFrame, Stroke, Background, SubSmallFrame = CreateIsland(Holder, true)

							if not Activity.SmallTitle then
								SubSmallFrame.Left.Size = UDim2.new(1, 0, 1, 0)
							end

							Activity.SmallIconObject = CreateIcon(
								Activity.SmallIcon,
								Activity.SmallIconColor,
								"SmallIcon",
								SubSmallFrame.Left,
								Activity.SmallLeftIconSize
							)
							Activity.SmallTitleObject = CreateTitle(
								Activity.SmallTitle,
								Activity.SmallTitleColor,
								"SmallTitle",
								SubSmallFrame.Right
							)

							SubFrame.UIScale.Scale = 1
							--task.wait()

							local ActivitySizeX = Activity.SmallTitleObject
									and math.max(
										(Activity.SmallIconObject and self.SafeSize.Y - self.Padding or 0)
											+ (SubSmallFrame.Right.AbsoluteSize.X / Creator.UIScale),
										-- - self.Padding,
										math.round(self.SafeSize.Y * 1)
									)
								or math.round(self.SafeSize.Y * 1)

							SubFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
							SubFrame.Size = UDim2.new(0, ActivitySizeX, 0, self.SafeSize.Y)

							--OffsetX += (self.SafeSize.X / 2) + (ActivitySizeX / 2) + self.Padding

							--print(OffsetX)

							--OffsetX += ActivitySizeX + self.Padding
							local CenterX = OffsetX + self.Padding + ActivitySizeX / 2

							Creator.TweenModule
								:Tween(SubFrame, 0.35 + (0.05 * (Index - 1)), {
									Position = UDim2.new(0.5, CenterX, 0.5, 0),
								}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
								:Play()

							SubFrame.Stroke.Fallback.Visible = true

							OffsetX += self.Padding + ActivitySizeX

							--task.wait()
							SubFrame.UIScale.Scale = 0.75

							Creator.TweenModule:CustomTween(SubFrame.UIScale, 0.9 + (0.08 * (Index - 1)), {
								Scale = 1,
							}, "Spring")

							SetColors(SubFrame, Stroke, Background, SubSmallFrame, "", Activity.StrokeColor)

							SubSmallFrame.Parent = SubFrame.Small:FindFirstChild("Transparency")
							Creator.TweenModule
								:Tween(SubFrame.Small:FindFirstChild("Transparency"), 0.16, { GroupTransparency = 0 })
								:Play()

							task.spawn(function()
								task.wait(0.16)

								if self.Opened == CurrentOpened then
									SubSmallFrame.Parent = SubFrame.Small:FindFirstChild("Static")
								end
							end)

							SubActivityObjects[#SubActivityObjects + 1] = {
								ID = Activity.ID,
								Frame = SubFrame,
								SmallFrame = SubSmallFrame,
								Stroke = Stroke,
								Background = Background,
							}

							-- scale on hold ^
							local IslandHoldInput
							local IsSubHolding = false
							local SubHoldDuration = 0
							--local SubActivityHoldID = Creator:GenerateGUID()

							Creator:AddSignal(SubFrame.InputBegan, function(Input: InputObject)
								if
									Creator:IsInputClick(Input)
									and not Creator:IsInputExist(Input)
									and not IslandHoldInput
								then
									IslandHoldInput = Creator:AddInput(Input)

									Creator.TweenModule
										:Tween(SubFrame.UIScale, 0.6, { Scale = 1.2 }, Enum.EasingStyle.Quint)
										:Play()

									IsSubHolding = true
								end
							end)

							Creator:AddSignal(Creator.Services.UserInputService.InputEnded, function(Input: InputObject)
								if Creator:IsInputClick(Input) and Creator:IsInputExist(Input) and IslandHoldInput then
									IslandHoldInput = Creator:RemoveInput(Input)

									if SubFrame:FindFirstChild("UIScale") then
										Creator.TweenModule
											:Tween(
												SubFrame.UIScale,
												0.6,
												{ Scale = 1 },
												Enum.EasingStyle.Quint,
												Enum.EasingDirection.Out
											)
											:Play()
									end

									IsSubHolding = false
								end
							end)

							Creator:AddSignal(Creator.Services.RunService.Heartbeat, function(DeltaTime)
								if IsSubHolding and not Island.BigOpened and Activity.OpenBigOnHold then
									if Island.BigCurrentActivity then
										return
									end

									--	CurrentActivityHolding = SubActivityHoldID

									if SubHoldDuration < Island.OpenHoldDuration then
										SubHoldDuration += DeltaTime
									end
									if SubHoldDuration >= Island.OpenHoldDuration then
										Island.BigOpened = true
										IsLastBigOpened = true

										Island.BigCurrentActivity = Activity

										Island:RefreshActivities()

										IsSubHolding = false

										Creator.TweenModule
											:Tween(
												Frame.UIScale,
												0.6,
												{ Scale = 1 },
												Enum.EasingStyle.Quint,
												Enum.EasingDirection.Out
											)
											:Play()
									end
								else
									if SubHoldDuration ~= 0 then
										SubHoldDuration = 0
									end
								end
							end)

							Creator:AddSignal(SubFrame.MouseButton1Click, function()
								if not Dragged and Activity.OnClick and not Island.BigOpened then
									Activity.OnClick(Activity)
								end
							end)
						end
					end

					--

					Creator.TweenModule
						:Tween(Frame, 0.53, {
							Size = UDim2.new(0, SizeX, 0, self.SafeSize.Y),
							Position = UDim2.new(0.5, Center, 0.5, 0),
						}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
						:Play()

					Frame.Stroke.Fallback.Visible = true

					Creator.TweenModule
						:Tween(Frame.Small:FindFirstChild("Transparency"), 0.4, { GroupTransparency = 0 })
						:Play()

					task.spawn(function()
						--print(self.Activities, self.CurrentActivity)
						task.wait(0.4) -- tr ^

						if self.Refreshing == CurrentRefreshing then
							self.Refreshing = nil

							SmallFrame.Parent = Frame.Small.Static
						end
					end)
				end
			end

			local BigCurrentActivity = Island.BigCurrentActivity

			if self.BigOpened and BigCurrentActivity and BigCurrentActivity.OpenBigOnHold then
				Frame.Big.Visible = true

				BigFrame.Size = UDim2.new(0, BigCurrentActivity.BigSize.X, 0, BigCurrentActivity.BigSize.Y)
				--Frame.Big.Size = UDim2.new(0, BigCurrentActivity.BigSize.X, 0, BigCurrentActivity.BigSize.Y)
				BigFrame.Left.Size = BigCurrentActivity.BigFooter
						and UDim2.new(BigCurrentActivity.BigRight and 0.5 or 1, 0, 1, -(Island.SafeSize.Y * 2) + 8)
					or UDim2.new(BigCurrentActivity.BigRight and 0.5 or 1, 0, 1, 0)
				BigFrame.Right.Size = BigCurrentActivity.BigFooter
						and UDim2.new(BigCurrentActivity.BigLeft and 0.5 or 1, 0, 1, -(Island.SafeSize.Y * 2) + 8)
					or UDim2.new(BigCurrentActivity.BigLeft and 0.5 or 1, 0, 1, 0)
				BigFrame.Footer.Visible = BigCurrentActivity.BigFooter and true or false

				Creator.TweenModule:Tween(Frame, 0.45, {
					Size = UDim2.new(0, BigCurrentActivity.BigSize.X, 0, BigCurrentActivity.BigSize.Y),
					Position = UDim2.new(0.5, 0, 0.5, (BigCurrentActivity.BigSize.Y / 2) - (self.SafeSize.Y / 2)),
				}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

				Creator.TweenModule
					:Tween(Frame.Big:FindFirstChild("Transparency"), 0.4, { GroupTransparency = 0 })
					:Play()

				local function SetParentThings(Things, Parent)
					if Things then
						for _, Child in next, Things do
							Child.Parent = Parent
						end
					end
				end

				SetParentThings(BigCurrentActivity.BigLeft, BigFrame.Left)
				SetParentThings(BigCurrentActivity.BigRight, BigFrame.Right)
				SetParentThings(BigCurrentActivity.BigFooter, BigFrame.Footer)

				task.spawn(function()
					task.wait(0.4)

					if self.Refreshing == CurrentRefreshing then
						self.Refreshing = nil

						BigFrame.Parent = Frame.Big.Static
					end
				end)
			end
		end)

		IsLastBigOpened = Island.BigOpened
		--
	end

	function Island:Activity(Properties)
		local Activity: Types.ActivityType = {
			ID = Properties.ID or Creator:GenerateGUID(),
			TimeStamp = os.time(),

			SmallIcon = Properties.SmallIcon,
			SmallTitle = Properties.SmallTitle,
			SmallIconSize = Properties.SmallIconSize or 20,
			SmallLeftIcon = Properties.SmallLeftIcon,
			SmallLeftIconSize = Properties.SmallLeftIconSize or 20,
			SmallRightIcon = Properties.SmallRightIcon,
			SmallRightIconSize = Properties.SmallRightIconSize or 20,
			SmallLeftTitle = Properties.SmallLeftTitle,
			SmallRightTitle = Properties.SmallRightTitle,

			SmallIconColor = Properties.SmallIconColor or "IslandSmallIcon",
			SmallTitleColor = Properties.SmallTitleColor or "IslandSmallTitle",
			SmallLeftIconColor = Properties.SmallLeftIconColor or "IslandSmallIcon",
			SmallRightIconColor = Properties.SmallRightIconColor or "IslandSmallIcon",
			SmallLeftTitleColor = Properties.SmallLeftTitleColor or "IslandSmallTitle",
			SmallRightTitleColor = Properties.SmallRightTitleColor or "IslandSmallTitle",

			BigLeft = Properties.BigLeft,
			BigRight = Properties.BigRight,
			BigFooter = Properties.BigFooter,
			BigSize = Properties.BigSize
				or Vector2.new(320, Properties.BigFooter and (66 + ((Island.SafeSize.Y * 2) - 8)) or 66),

			OpenBigOnHold = Properties.OpenBigOnHold or false,
			OnClick = Properties.OnClick,

			StrokeColor = Properties.StrokeColor or "IslandStroke",

			Hidden = Properties.Hidden or false,

			ShowAsBig = nil,
			HideBig = nil,
			Show = nil,
			Hide = nil,
		}

		--

		function Activity:Show()
			self.Hidden = false

			Island.Activities[Activity.ID] = self
			HiddenActivities[Activity.ID] = nil

			Island:RefreshActivities()

			return self
		end
		function Activity:ShowAsBig()
			Island.BigOpened = true
			IsLastBigOpened = true

			Island.BigCurrentActivity = self

			return Activity:Show()
		end
		function Activity:HideBig()
			Island.BigOpened = false
			IsLastBigOpened = true

			Island.BigCurrentActivity = nil

			Island:RefreshActivities()

			return self --Activity:Show()
		end
		function Activity:Hide(IsDestroy)
			self.Hidden = true
			IsLastBigOpened = false

			if IsDestroy then
				Island.Activities[Activity.ID] = nil

				if Island.CurrentActivity == self then
					Island.CurrentActivity = nil
				end
			else
				HiddenActivities[Activity.ID] = Activity
			end

			Island:RefreshActivities()

			return self
		end

		--

		if not Activity.Hidden then
			self.Activities[Activity.ID] = Activity
		else
			HiddenActivities[Activity.ID] = Activity
		end
		self:RefreshActivities()

		return Activity
	end

	return Island
end

return IslandModule
