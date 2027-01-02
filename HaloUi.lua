--[[
    __  __      __      __  ___ 
   / / / ____ _/ ____  / / / (_)
  / /_/ / __ `/ / __ \/ / / / / 
 / __  / /_/ / / /_/ / /_/ / /  
/_/ /_/\__,_/_/\____/\____/_/
]]

--[[
    __  __      __      __  ___ 
   / / / ____ _/ ____  / / / (_)
  / /_/ / __ `/ / __ \/ / / / / 
 / __  / /_/ / / /_/ / /_/ / /  
/_/ /_/\__,_/_/\____/\____/_/
]]
--
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local HaloUi = {}

local DEFAULT_PILL_IMAGE = "rbxassetid://91331674599520"
local DEFAULT_OPEN_ICON = "rbxassetid://110288557460934"

local COLLAPSED_SIZE = UDim2.fromOffset(210, 44)
local EXPANDED_SIZE = UDim2.fromOffset(300, 44)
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
		Size = UDim2.fromOffset(332, 72),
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
		Position = UDim2.fromOffset(44, 0),
		Size = UDim2.new(1, -52, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 11,
	}, button)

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

return HaloUi
