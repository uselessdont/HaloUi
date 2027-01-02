--[[
    __  __      __      __  ___ 
   / / / ____ _/ ____  / / / (_)
  / /_/ / __ `/ / __ \/ / / / / 
 / __  / /_/ / / /_/ / /_/ / /  
/_/ /_/\__,_/_/\____/\____/_/
]]

--[[
 Adapted from FOKI-BEST-UI by Foki42.
 Copyright (c) 2026 Foki42

 Permission is hereby granted, free of charge, to any person obtaining a copy
 of this software and associated documentation files (the "Software"), to deal
 in the Software without restriction, including without limitation the rights
 to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 copies of the Software, and to permit persons to whom the Software is
 furnished to do so, subject to the following conditions:

 The above copyright notice and this permission notice shall be included in all
 copies or substantial portions of the Software.

 THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 SOFTWARE.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local HaloUi = {}

local ASSETS = {
	wing = "rbxassetid://124007954727471",
	leaderboard = "rbxassetid://131565822914884",
	dashboard = "rbxassetid://88657675485987",
	credits = "rbxassetid://93778134287293",
	visuals = "rbxassetid://84468681792706",
	settings = "rbxassetid://123754837094536",
	misc = "rbxassetid://76147248438597",
	search = "rbxassetid://88919398735570",
	close = "rbxassetid://73748957256621",
	pill = "rbxassetid://91331674599520",
	open = "rbxassetid://124007954727471",
}

HaloUi.Assets = ASSETS
HaloUi.IconSizes = {
	credits = 30,
	default = 18,
}

local DEFAULT_PILL_IMAGE = ASSETS.pill
local DEFAULT_OPEN_ICON = ASSETS.open

local COLLAPSED_SIZE = UDim2.fromOffset(210, 44)
local EXPANDED_SIZE = UDim2.fromOffset(420, 280)
local ANIMATION = TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
local ICON_ANIMATION = TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

local function create(className, properties, parent)
	local instance = Instance.new(className)
	for property, value in pairs(properties) do
		instance[property] = value
	end
	instance.Parent = parent
	return instance
end

function HaloUi.new(options)
	options = options or {}
	assert(type(options) == "table", "HaloUi.new expects an options table")

	local player = Players.LocalPlayer
	assert(player, "HaloUi can only be created on the client")

	local playerGui = player:WaitForChild("PlayerGui")
	local parent = options.Parent or playerGui
	assert(typeof(parent) == "Instance", "Parent must be a PlayerGui or ScreenGui")
	assert(parent:IsA("PlayerGui") or parent:IsA("ScreenGui"), "Parent must be a PlayerGui or ScreenGui")

	local ownsScreenGui = parent:IsA("PlayerGui")
	local screenGui = parent
	if ownsScreenGui then
		screenGui = create("ScreenGui", {
			Name = options.Name or "HaloUiGui",
			ResetOnSpawn = false,
			IgnoreGuiInset = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		}, playerGui)
	end

	local root = create("Frame", {
		Name = "FloatingPill",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = options.Position or UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.fromOffset(452, 320),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 10,
	}, screenGui)

	local button = create("ImageButton", {
		Name = "Pill",
		Active = true,
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = COLLAPSED_SIZE,
		BackgroundTransparency = 1,
		Image = options.PillImage or DEFAULT_PILL_IMAGE,
		ImageTransparency = 0,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(511, 223, 512, 335),
		ZIndex = 10,
	}, root)

	local buttonScale = create("UIScale", {
		Name = "Scale",
		Scale = 1,
	}, button)

	local content = create("Frame", {
		Name = "Content",
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromOffset(16, 52),
		Size = UDim2.new(1, -32, 0, 212),
		BackgroundColor3 = Color3.fromRGB(24, 27, 38),
		BackgroundTransparency = 0.08,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 11,
	}, button)

	create("UICorner", {
		CornerRadius = UDim.new(0, 10),
	}, content)

	local icon = create("ImageLabel", {
		Name = "OpenIcon",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(28, 28),
		BackgroundTransparency = 1,
		Image = options.OpenIcon or DEFAULT_OPEN_ICON,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 12,
	}, button)

	local iconScale = create("UIScale", {
		Name = "Scale",
		Scale = 1,
	}, icon)

	local expanded = false
	local destroyed = false
	local activeTweens = {}
	local connections = {}

	local function animate(instance, tweenInfo, properties)
		local previous = activeTweens[instance]
		if previous then
			previous:Cancel()
		end

		local current = TweenService:Create(instance, tweenInfo, properties)
		activeTweens[instance] = current
		current.Completed:Connect(function()
			if activeTweens[instance] == current then
				activeTweens[instance] = nil
			end
		end)
		current:Play()
	end

	local widget = {
		Gui = screenGui,
		Frame = root,
		Button = button,
		Content = content,
		OpenIcon = icon,
	}

	function widget:AddLeaderboard(options)
		options = options or {}

		for _, child in ipairs(content:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end

		local title = create("TextLabel", {
			Name = "Title",
			Position = UDim2.fromOffset(12, 8),
			Size = UDim2.new(1, -24, 0, 28),
			BackgroundTransparency = 1,
			Text = options.Title or "Leaderboard",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 15,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 12,
		}, content)

		local titleIcon = create("ImageLabel", {
			Name = "TitleIcon",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 8),
			Size = UDim2.fromOffset(24, 24),
			BackgroundTransparency = 1,
			Image = ASSETS.leaderboard,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 12,
		}, content)

		local header = create("Frame", {
			Name = "Header",
			Position = UDim2.fromOffset(12, 40),
			Size = UDim2.new(1, -24, 0, 28),
			BackgroundColor3 = Color3.fromRGB(38, 42, 58),
			BackgroundTransparency = 0.15,
			ZIndex = 12,
		}, content)
		create("UICorner", {CornerRadius = UDim.new(0, 7)}, header)

		local rankHeader = create("TextLabel", {
			Name = "Rank",
			Size = UDim2.fromOffset(46, 28),
			BackgroundTransparency = 1,
			Text = "#",
			TextColor3 = Color3.fromRGB(170, 178, 198),
			TextSize = 12,
			Font = Enum.Font.GothamMedium,
			ZIndex = 13,
		}, header)
		rankHeader.TextXAlignment = Enum.TextXAlignment.Center

		local playerHeader = create("TextLabel", {
			Name = "Player",
			Position = UDim2.fromOffset(46, 0),
			Size = UDim2.new(1, -46 - 92, 0, 28),
			BackgroundTransparency = 1,
			Text = "Player",
			TextColor3 = Color3.fromRGB(170, 178, 198),
			TextSize = 12,
			Font = Enum.Font.GothamMedium,
			ZIndex = 13,
		}, header)
		playerHeader.TextXAlignment = Enum.TextXAlignment.Left

		local scoreHeader = create("TextLabel", {
			Name = "Score",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -8, 0, 0),
			Size = UDim2.fromOffset(84, 28),
			BackgroundTransparency = 1,
			Text = options.ScoreName or "Score",
			TextColor3 = Color3.fromRGB(170, 178, 198),
			TextSize = 12,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 13,
		}, header)

		local scroll = create("ScrollingFrame", {
			Name = "Rows",
			Position = UDim2.fromOffset(12, 72),
			Size = UDim2.new(1, -24, 1, -84),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 4,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
			ZIndex = 12,
		}, content)

		create("UIListLayout", {
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, scroll)

		local getScore = options.GetScore
			or function(plr)
				local leaderstats = plr:FindFirstChild("leaderstats")
				if leaderstats then
					local value = leaderstats:FindFirstChild(options.ScoreName or "Score")
					if value and (value:IsA("IntValue") or value:IsA("NumberValue") or value:IsA("StringValue")) then
						return value.Value
					end
				end
				return 0
			end

		local sortRows = options.Sort or function(a, b)
			return getScore(a) > getScore(b)
		end

		local rows = {}

		local function refresh()
			for _, row in pairs(rows) do
				row:Destroy()
			end
			table.clear(rows)

			local list = Players:GetPlayers()
			table.sort(list, sortRows)

			for index, plr in ipairs(list) do
				local row = create("Frame", {
					Name = "Row_" .. tostring(plr.UserId),
					Size = UDim2.new(1, 0, 0, 34),
					LayoutOrder = index,
					BackgroundColor3 = index % 2 == 0 and Color3.fromRGB(31, 35, 48) or Color3.fromRGB(27, 30, 42),
					BackgroundTransparency = 0.05,
					ZIndex = 13,
				}, scroll)
				create("UICorner", {CornerRadius = UDim.new(0, 6)}, row)
				rows[plr] = row

				local rank = create("TextLabel", {
					Size = UDim2.fromOffset(46, 34),
					BackgroundTransparency = 1,
					Text = tostring(index),
					TextColor3 = plr == player and Color3.fromRGB(255, 220, 140) or Color3.fromRGB(220, 224, 236),
					TextSize = 12,
					Font = Enum.Font.GothamMedium,
					ZIndex = 14,
				}, row)
				rank.TextXAlignment = Enum.TextXAlignment.Center

				create("TextLabel", {
					Position = UDim2.fromOffset(46, 0),
					Size = UDim2.new(1, -46 - 92, 0, 34),
					BackgroundTransparency = 1,
					Text = plr.DisplayName,
					TextColor3 = plr == player and Color3.fromRGB(255, 220, 140) or Color3.fromRGB(235, 238, 246),
					TextSize = 12,
					Font = Enum.Font.GothamMedium,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 14,
				}, row)

				create("TextLabel", {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -8, 0, 0),
					Size = UDim2.fromOffset(84, 34),
					BackgroundTransparency = 1,
					Text = tostring(getScore(plr)),
					TextColor3 = plr == player and Color3.fromRGB(255, 220, 140) or Color3.fromRGB(220, 224, 236),
					TextSize = 12,
					Font = Enum.Font.GothamMedium,
					TextXAlignment = Enum.TextXAlignment.Right,
					ZIndex = 14,
				}, row)
			end
		end

		connections[#connections + 1] = Players.PlayerAdded:Connect(refresh)
		connections[#connections + 1] = Players.PlayerRemoving:Connect(refresh)

		if options.RefreshRate and options.RefreshRate > 0 then
			task.spawn(function()
				while not destroyed do
					task.wait(options.RefreshRate)
					refresh()
				end
			end)
		end

		refresh()
		return scroll
	end

	function widget:SetExpanded(value)
		if destroyed then
			return
		end

		value = not not value
		if expanded == value then
			return
		end
		expanded = value
		content.Visible = expanded

		if expanded then
			animate(button, ANIMATION, {Size = EXPANDED_SIZE})
			animate(buttonScale, ANIMATION, {Scale = 1.08})
			animate(icon, ICON_ANIMATION, {ImageTransparency = 1})
			animate(iconScale, ICON_ANIMATION, {Scale = 0.75})
		else
			animate(button, ANIMATION, {Size = COLLAPSED_SIZE})
			animate(buttonScale, ANIMATION, {Scale = 1})
			animate(icon, ICON_ANIMATION, {ImageTransparency = 0})
			animate(iconScale, ICON_ANIMATION, {Scale = 1})
		end
	end

	function widget:IsExpanded()
		return expanded
	end

	function widget:Toggle()
		self:SetExpanded(not expanded)
	end

	function widget:Destroy()
		if destroyed then
			return
		end
		destroyed = true

		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		for _, activeTween in pairs(activeTweens) do
			activeTween:Cancel()
		end

		root:Destroy()
		if ownsScreenGui then
			screenGui:Destroy()
		end
	end

	if options.OpenOnHover ~= false then
		connections[#connections + 1] = root.MouseEnter:Connect(function()
			if UserInputService.MouseEnabled then
				widget:SetExpanded(true)
			end
		end)
		connections[#connections + 1] = root.MouseLeave:Connect(function()
			if UserInputService.MouseEnabled then
				widget:SetExpanded(false)
			end
		end)
	end

	connections[#connections + 1] = button.Activated:Connect(function()
		if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
			widget:Toggle()
		else
			widget:SetExpanded(true)
		end
	end)

	return widget
end

local defaultWidget = HaloUi.new()
defaultWidget:AddLeaderboard({
	Title = "Leaderboard",
	ScoreName = "Score",
	RefreshRate = 1,
})
HaloUi.Instance = defaultWidget

return HaloUi
