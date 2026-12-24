-- FEMME GUI
print("[FEMME GUI] Starting...")

local ok, err = xpcall(function()
	local Players = game:GetService("Players")
	local UserInputService = game:GetService("UserInputService")
	local RunService = game:GetService("RunService")
	local ContentProvider = game:GetService("ContentProvider")
	local TweenService = game:GetService("TweenService")
	local HttpService = game:GetService("HttpService")
	local TeleportService = game:GetService("TeleportService")
	local Stats = game:GetService("Stats")
	local SoundService = game:GetService("SoundService")
	local Lighting = game:GetService("Lighting")

	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	local ZERO = UDim2.new(0, 0, 0, 0)

	-- IMAGE IDS
	local IMG = {
		bg = "rbxassetid://100952888351018",
		icon = "rbxassetid://72400680528420",
		girl = "rbxassetid://80221566894678",
		banner = "rbxassetid://94854015497101",
	}

	local TYPEWRITER_FONT = Enum.Font.Code
	pcall(function() TYPEWRITER_FONT = Enum.Font.Fondamento end)

	-- REMOVE OLD GUI
	for _, guiName in ipairs({"CherryBlossomUI", "ItsukiUI", "FemmeUI"}) do
		local old = playerGui:FindFirstChild(guiName)
		if old then old:Destroy() end
	end

	-- COLORS (Reverted to Original White/SoftWhite)
	local colors = {
		white = Color3.fromRGB(255, 236, 244),
		softWhite = Color3.fromRGB(255, 226, 238),
		muted = Color3.fromRGB(125, 125, 130),
		red = Color3.fromRGB(235, 130, 170),
		text = Color3.fromRGB(105, 105, 112),
		outline = Color3.fromRGB(95, 20, 65),
	}

	-- SCREEN GUI
	local gui = Instance.new("ScreenGui")
	gui.Name = "FemmeUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 100

	local guiParent = playerGui
	pcall(function()
		local hui = gethui and gethui()
		if hui then guiParent = hui end
	end)

	pcall(function()
		local old = guiParent:FindFirstChild("FemmeUI")
		if old and old ~= gui then old:Destroy() end
	end)

	local okParent = pcall(function() gui.Parent = guiParent end)
	if not okParent then gui.Parent = playerGui end

	-- HELPERS
	local function corner(object, radius)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, radius or 10)
		c.Parent = object
		return c
	end

	local function stroke(object, color, thickness, transparency)
		local s = Instance.new("UIStroke")
		s.Color = color or colors.white
		s.Thickness = thickness or 1
		s.Transparency = transparency or 0
		s.Parent = object
		return s
	end

	local function makeLabel(parent, text, size, position, textSize, color)
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Text = text
		label.TextColor3 = color or colors.text
		label.Font = TYPEWRITER_FONT
		label.TextSize = textSize or 14
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextYAlignment = Enum.TextYAlignment.Center
		label.Size = size
		label.Position = position or ZERO
		label.Parent = parent
		return label
	end

	local function makeButton(parent, text, size, position, buttonColor)
		local button = Instance.new("TextButton")
		button.Text = text
		button.TextColor3 = colors.text
		button.TextSize = 13
		button.Font = TYPEWRITER_FONT
		button.BackgroundColor3 = buttonColor or colors.softWhite
		button.BackgroundTransparency = 0.88
		button.BorderSizePixel = 0
		button.Size = size
		button.Position = position or ZERO
		button.AutoButtonColor = false
		button.Parent = parent
		corner(button, 10)
		local outline = stroke(button, colors.outline, 1, 1)
		button.MouseEnter:Connect(function()
			button.BackgroundTransparency = 0.7
			outline.Transparency = 1
		end)
		button.MouseLeave:Connect(function()
			button.BackgroundTransparency = 0.88
			outline.Transparency = 1
		end)
		do
			local sweep = Instance.new("Frame")
			sweep.Name = "OnSweep"
			sweep.BorderSizePixel = 0
			sweep.BackgroundColor3 = Color3.fromRGB(255, 236, 246)
			sweep.BackgroundTransparency = 0.62
			sweep.Active = false
			sweep.ZIndex = 0
			sweep.ClipsDescendants = true
			sweep.Size = UDim2.new(0, 0, 1, 0)
			sweep.Parent = button
			corner(sweep, 10)
			local grad = Instance.new("UIGradient")
			grad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 205, 230)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
			})
			grad.Parent = sweep
			local dots = {}
			for i = 1, 4 do
				local d = Instance.new("Frame")
				d.AnchorPoint = Vector2.new(0.5, 0.5)
				d.Size = UDim2.fromOffset(4, 4)
				d.Position = UDim2.new(0.14 + 0.24 * (i - 1), 0, 0.3 + 0.4 * ((i % 2 == 0) and 1 or 0), 0)
				d.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				d.BackgroundTransparency = 0.2
				d.BorderSizePixel = 0
				d.ZIndex = 0
				d.Parent = sweep
				corner(d, 2)
				dots[i] = d
			end
			local loops = {}
			local function stopLoops()
				for _, tw in ipairs(loops) do pcall(function() tw:Cancel() end) end
				loops = {}
			end
			local function startLoops()
				stopLoops()
				pcall(function()
					grad.Offset = Vector2.new(-1, 0)
					local g = TweenService:Create(grad, TweenInfo.new(1.8, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), {Offset = Vector2.new(1, 0)})
					g:Play()
					table.insert(loops, g)
					for i, d in ipairs(dots) do
						local tw = TweenService:Create(d, TweenInfo.new(0.7 + 0.15 * i, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {BackgroundTransparency = 0.95, Position = d.Position + UDim2.new(0, 0, 0, -5)})
						tw:Play()
						table.insert(loops, tw)
					end
				end)
			end
			local state = nil
			local function sync(first)
				local t = button.Text
				local isOn = t:sub(-4) == ": ON"
				local isOff = t:sub(-5) == ": OFF"
				if not (isOn or isOff) or state == isOn then return end
				state = isOn
				pcall(function()
					if isOn then
						sweep.AnchorPoint = Vector2.new(0, 0)
						sweep.Position = UDim2.new(0, 0, 0, 0)
						startLoops()
						if first then sweep.Size = UDim2.new(1, 0, 1, 0) return end
						sweep.Size = UDim2.new(0, 0, 1, 0)
						TweenService:Create(sweep, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 1, 0)}):Play()
					else
						stopLoops()
						sweep.AnchorPoint = Vector2.new(1, 0)
						sweep.Position = UDim2.new(1, 0, 0, 0)
						if first then sweep.Size = UDim2.new(0, 0, 1, 0) return end
						sweep.Size = UDim2.new(1, 0, 1, 0)
						TweenService:Create(sweep, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 1, 0)}):Play()
					end
				end)
			end
			sync(true)
			button:GetPropertyChangedSignal("Text"):Connect(function() sync(false) end)
		end
		return button
	end

	local function makeBox(parent, placeholder, defaultText)
		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, 0, 0, 36)
		box.BackgroundColor3 = colors.white
		box.BackgroundTransparency = 0.80
		box.BorderSizePixel = 0
		box.TextColor3 = colors.text
		box.PlaceholderColor3 = colors.muted
		box.PlaceholderText = placeholder
		box.Text = defaultText or ""
		box.ClearTextOnFocus = false
		box.Font = TYPEWRITER_FONT
		box.TextSize = 13
		box.Parent = parent
		corner(box, 8)
		stroke(box, colors.white, 1, 0.58)
		return box
	end

	local function makeSlider(parent, labelText, minValue, maxValue, defaultValue, unitLabel)
		minValue = minValue or 0
		maxValue = maxValue or 100
		if maxValue <= minValue then maxValue = minValue + 1 end
		local slider = {}
		slider.Value = math.clamp(defaultValue or minValue, minValue, maxValue)
		slider.Min = minValue
		slider.Max = maxValue

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 34)
		row.BackgroundTransparency = 1
		row.Parent = parent

		makeLabel(row, labelText, UDim2.new(0.55, 0, 1, 0), ZERO, 12, colors.text)
		local valueLabel = makeLabel(row, tostring(slider.Value), UDim2.new(0.45, -4, 1, 0), UDim2.new(0.55, 0, 0, 0), 12, colors.white)
		valueLabel.TextXAlignment = Enum.TextXAlignment.Right

		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, 0, 0, 16)
		track.Position = UDim2.new(0, 0, 0, 30)
		track.BackgroundColor3 = colors.white
		track.BackgroundTransparency = 0.82
		track.BorderSizePixel = 0
		track.Parent = parent
		corner(track, 8)
		stroke(track, colors.white, 1, 0.72)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.fromScale(0.5, 1)
		fill.BackgroundColor3 = colors.white
		fill.BackgroundTransparency = 0.45
		fill.BorderSizePixel = 0
		fill.Parent = track
		corner(fill, 8)

		local knob = Instance.new("Frame")
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		knob.Size = UDim2.fromOffset(16, 16)
		knob.Position = UDim2.new(0.5, 0, 0.5, 0)
		knob.BackgroundColor3 = colors.white
		knob.BorderSizePixel = 0
		knob.ZIndex = 2
		knob.Parent = track
		corner(knob, 999)
		stroke(knob, colors.white, 1, 0)

		local dragging = false
		local function render(value)
			value = math.clamp(math.floor(value + 0.5), slider.Min, slider.Max)
			slider.Value = value
			local a = (value - slider.Min) / (slider.Max - slider.Min)
			fill.Size = UDim2.fromScale(a, 1)
			knob.Position = UDim2.new(a, 0, 0.5, 0)
			valueLabel.Text = tostring(value) .. (unitLabel and (" " .. unitLabel) or "")
		end

		local function fromX(px)
			local width = track.AbsoluteSize.X
			if width <= 0 then return end
			local a = math.clamp((px - track.AbsolutePosition.X) / width, 0, 1)
			render(slider.Min + a * (slider.Max - slider.Min))
			if slider.OnChanged then slider.OnChanged(slider.Value) end
		end

		local function bindDrag(obj)
			obj.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					fromX(input.Position.X)
					input.Changed:Connect(function()
						if input.UserInputState == Enum.UserInputState.End then
							dragging = false
						end
					end)
				end
			end)
		end
		bindDrag(knob)
		bindDrag(track)

		UserInputService.InputChanged:Connect(function(input)
			if not dragging then return end
			if input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch then
				fromX(input.Position.X)
			end
		end)

		function slider:Set(value)
			render(value)
			if self.OnChanged then self.OnChanged(self.Value) end
		end

		render(slider.Value)
		return slider
	end

	-- GLOBAL PETAL SYSTEM (Fixed to white)
	local activePetalContainers = {}
	local petalActive = false

	local function createPetal(container)
		local petal = Instance.new("Frame")
		petal.Name = "Petal"
		petal.BackgroundColor3 = colors.white
		petal.BackgroundTransparency = math.random(35, 65) / 100
		petal.BorderSizePixel = 0
		petal.Size = UDim2.fromOffset(math.random(4, 8), math.random(6, 12))
		petal.Position = UDim2.new(math.random(), 0, -0.1, 0)
		petal.ZIndex = container.ZIndex
		petal.Parent = container
		corner(petal, 4)

		local strokePetal = Instance.new("UIStroke")
		strokePetal.Color = colors.white
		strokePetal.Thickness = 0.5
		strokePetal.Transparency = 0.5
		strokePetal.Parent = petal

		petal.Rotation = math.random(0, 360)
		local fallDuration = math.random(60, 110) / 10
		local drift = (math.random() - 0.5) * 0.15
		local spin = (math.random() - 0.5) * 180

		petal:TweenPosition(
			UDim2.new(petal.Position.X.Scale + drift, 0, 1.1, 0),
			Enum.EasingDirection.In,
			Enum.EasingStyle.Linear,
			fallDuration,
			true,
			function()
				if petal.Parent then petal:Destroy() end
			end
		)

		TweenService:Create(petal, TweenInfo.new(fallDuration, Enum.EasingStyle.Linear), {
			Rotation = petal.Rotation + spin
		}):Play()
	end

	local spawnAccumulator = 0
	RunService.Heartbeat:Connect(function(dt)
		if not petalActive then return end
		spawnAccumulator = spawnAccumulator + dt
		if spawnAccumulator >= 0.6 then
			spawnAccumulator = 0
			for i = #activePetalContainers, 1, -1 do
				local container = activePetalContainers[i]
				if container and container.Parent then
					createPetal(container)
				else
					table.remove(activePetalContainers, i)
				end
			end
		end
	end)

	-- UNIVERSAL DECOR APPLIER
	local function applyDecor(win, zBase)
		local bg = Instance.new("ImageLabel")
		bg.Size = UDim2.fromScale(1, 1)
		bg.BackgroundTransparency = 1
		bg.Image = IMG.bg
		bg.ImageTransparency = 0
		bg.ScaleType = Enum.ScaleType.Crop
		bg.ZIndex = zBase
		bg.Parent = win
		corner(bg, 10)

		local tnt = Instance.new("Frame")
		tnt.Size = UDim2.fromScale(1, 1)
		tnt.BackgroundColor3 = Color3.fromRGB(255, 240, 246)
		tnt.BackgroundTransparency = 0.38
		tnt.BorderSizePixel = 0
		tnt.ZIndex = zBase + 1
		tnt.Parent = win
		corner(tnt, 10)
	end

	-- MAIN WINDOW
	local window = Instance.new("Frame")
	window.Name = "MainWindow"
	window.Size = UDim2.fromOffset(400, 350)
	window.Position = UDim2.new(0.5, -200, 0.5, -170)
	window.BackgroundTransparency = 1
	window.BorderSizePixel = 0
	window.ClipsDescendants = false
	window.ZIndex = 1
	window.Parent = gui
	corner(window, 16)

	local animatedOutline = stroke(window, colors.outline, 5, 1)
	local outlineGradient = Instance.new("UIGradient")
	outlineGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(35, 8, 28)),
		ColorSequenceKeypoint.new(0.35, Color3.fromRGB(95, 20, 65)),
		ColorSequenceKeypoint.new(0.50, Color3.fromRGB(150, 40, 100)),
		ColorSequenceKeypoint.new(0.65, Color3.fromRGB(95, 20, 65)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(35, 8, 28))
	})
	outlineGradient.Transparency = NumberSequence.new(1)
	outlineGradient.Parent = animatedOutline

	local outlineRotation = 0
	local outlineConnection = RunService.RenderStepped:Connect(function(dt)
		outlineRotation = (outlineRotation + dt * 18) % 360
		outlineGradient.Rotation = outlineRotation
	end)

	applyDecor(window, 1)

	-- HEADER
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 48)
	header.BackgroundColor3 = colors.white
	header.BackgroundTransparency = 0.78
	header.BorderSizePixel = 0
	header.ZIndex = 3
	header.Parent = window
	corner(header, 14)
	stroke(header, colors.white, 1, 0.72)

	local title = makeLabel(header, "FEMME", UDim2.new(1, -100, 1, 0), UDim2.fromOffset(15, 0), 26, Color3.fromRGB(105, 105, 112))
	title.TextStrokeColor3 = Color3.fromRGB(255, 240, 246)
	title.TextStrokeTransparency = 0.3
	title.ZIndex = 4

	local closeButton = makeButton(header, "X", UDim2.fromOffset(32, 30), UDim2.new(1, -42, 0, 9), colors.red)
	closeButton.TextSize = 20
	closeButton.ZIndex = 4

	-- DRAGGING
	local dragging, dragInput, dragStart, startPosition
	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPosition = window.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	header.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			window.Position = UDim2.new(
				startPosition.X.Scale, startPosition.X.Offset + delta.X,
				startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
			)
		end
	end)

	-- SIDEBAR
	local sidebar = Instance.new("ScrollingFrame")
	sidebar.Name = "Sidebar"
	sidebar.Position = UDim2.fromOffset(10, 128)
	sidebar.Size = UDim2.new(0, 132, 1, -138)
	sidebar.BackgroundColor3 = colors.white
	sidebar.BackgroundTransparency = 0.82
	sidebar.BorderSizePixel = 0
	sidebar.ScrollBarThickness = 4
	sidebar.ScrollBarImageColor3 = colors.white
	sidebar.CanvasSize = ZERO
	sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sidebar.ZIndex = 3
	sidebar.Parent = window
	corner(sidebar, 10)
	stroke(sidebar, colors.white, 1, 0.72)

	local sidebarLayout = Instance.new("UIListLayout")
	sidebarLayout.Padding = UDim.new(0, 3)
	sidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
	sidebarLayout.Parent = sidebar

	-- CONTENT
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Position = UDim2.fromOffset(152, 128)
	content.Size = UDim2.new(1, -162, 1, -138)
	content.BackgroundColor3 = colors.white
	content.BackgroundTransparency = 0.84
	content.BorderSizePixel = 0
	content.ClipsDescendants = true
	content.ZIndex = 3
	content.Parent = window
	corner(content, 10)
	stroke(content, colors.white, 1, 0.75)

	-- PAGES
	local pages = {}
	local girlSays = {}
	do
		local img = Instance.new("ImageLabel")
		img.Name = "FemmeGirl"
		img.Position = UDim2.fromOffset(12, 52)
		img.Size = UDim2.fromOffset(70, 70)
		img.BackgroundTransparency = 1
		img.Image = IMG.girl
		img.ScaleType = Enum.ScaleType.Crop
		img.ZIndex = 6
		img.Parent = window
		corner(img, 12)
		local say = Instance.new("TextLabel")
		say.Position = UDim2.fromOffset(90, 52)
		say.Size = UDim2.new(1, -102, 0, 70)
		say.BackgroundTransparency = 1
		say.Text = ""
		say.Font = TYPEWRITER_FONT
		say.TextSize = 16
		say.TextWrapped = true
		say.TextXAlignment = Enum.TextXAlignment.Left
		say.TextColor3 = Color3.fromRGB(190, 40, 110)
		say.TextStrokeColor3 = Color3.fromRGB(255, 240, 246)
		say.TextStrokeTransparency = 0.3
		say.ZIndex = 6
		say.Parent = window
		table.insert(girlSays, say)
	end
	local function createPage(name)
		local page = Instance.new("ScrollingFrame")
		page.Name = name
		page.Size = UDim2.new(1, -16, 1, -16)
		page.Position = UDim2.fromOffset(8, 8)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 4
		page.ScrollBarImageColor3 = colors.white
		page.CanvasSize = ZERO
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.Visible = false
		page.ZIndex = 4
		page.Parent = content
		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 8)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = page
		pages[name] = page

		return page
	end

	local function showPage(name)
		for pageName, page in pairs(pages) do
			page.Visible = (pageName == name)
		end
	end

	local generalPage   = createPage("General")
	local movementPage  = createPage("Movement")
	local combatPage    = createPage("Combat")
	local utilityPage   = createPage("Utility")
	local teleportPage  = createPage("Teleport")
	local animationPage = createPage("Animation")
	local effectsPage   = createPage("Visuals")
	local settingsPage  = createPage("Settings")

	local function addSection(parent, text)
		return makeLabel(parent, text, UDim2.new(1, -4, 0, 26), ZERO, 14, colors.text)
	end

	local function addTab(name, order)
		local tab = makeButton(sidebar, name, UDim2.new(1, -8, 0, 28), ZERO, colors.softWhite)
		tab.LayoutOrder = order
		tab.MouseButton1Click:Connect(function() showPage(name) end)
		return tab
	end

	addTab("General", 0)
	addTab("Movement", 1)
	addTab("Combat", 2)
	addTab("Utility", 3)
	addTab("Teleport", 4)
	addTab("Animation", 5)
	addTab("Visuals", 6)
	addTab("Settings", 7)


	-- GENERAL PAGE
	do
		local banner = Instance.new("ImageLabel")
		banner.Name = "Banner"
		banner.Size = UDim2.new(1, 0, 0, 118)
		banner.BackgroundTransparency = 1
		banner.Image = IMG.banner
		banner.ScaleType = Enum.ScaleType.Crop
		banner.ZIndex = 5
		banner.LayoutOrder = -50
		banner.Parent = generalPage
		corner(banner, 14)

		addSection(generalPage, "FEMME SOUL")
		local log = Instance.new("TextLabel")
		log.Size = UDim2.new(1, 0, 0, 60)
		log.AutomaticSize = Enum.AutomaticSize.Y
		log.BackgroundColor3 = colors.white
		log.BackgroundTransparency = 0.45
		log.BorderSizePixel = 0
		log.Font = TYPEWRITER_FONT
		log.TextSize = 13
		log.TextWrapped = true
		log.TextXAlignment = Enum.TextXAlignment.Left
		log.TextYAlignment = Enum.TextYAlignment.Top
		log.TextColor3 = Color3.fromRGB(150, 40, 100)
		log.Text = "Femme Soul: Hi darling, ask me about fly, speed, teleport, esp or visuals."
		log.ZIndex = 5
		log.Parent = generalPage
		corner(log, 10)
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 8) pad.PaddingRight = UDim.new(0, 8)
		pad.PaddingTop = UDim.new(0, 6) pad.PaddingBottom = UDim.new(0, 6)
		pad.Parent = log

		local input = makeBox(generalPage, "Ask Femme Soul...", "")
		local sendBtn = makeButton(generalPage, "SEND", UDim2.new(1, 0, 0, 32), ZERO, colors.softWhite)

		local busy = false
		local answers = {
			{{"who are you", "your name", "who r u", "what are you"}, "I'm Femme Soul, your little helper here, darling."},
			{{"how are you", "how r u", "hows your day", "how's your day"}, "I'm doing lovely, darling. And you?"},
			{{"hello", "hi ", "hey", "yo "}, "Hello darling, I'm Femme Soul. Ask me anything!"},
			{{"fly"}, "Open Movement and tap START FLY. The Fly window has up and down buttons."},
			{{"walkspeed", "speed", "jump"}, "Movement tab has the speed and jump boxes. Type a number and apply."},
			{{"teleport", "bookmark"}, "Teleport tab: open the bookmark window to save spots, or pick a player to go to."},
			{{" esp"}, "ESP Editor is in the Combat tab. You can edit name, health and body ESP."},
			{{"aimbot"}, "Aimbot is in the Combat tab, at the top."},
			{{"visual", "sword", "wing", "angel", "footstep"}, "Visuals tab has the wings, ground circle, gold sword and footsteps."},
			{{"rejoin"}, "Settings tab has Rejoin Server. It asks you to confirm first."},
			{{"fullbright"}, "Settings tab has Fullbright for dark games."},
			{{"freecam", "spectate"}, "Utility tab has camera tools and spectate."},
			{{"thank", "thx"}, "Anytime, darling."},
			{{"bye", "goodnight", "good night"}, "Bye darling, take care."},
			{{"i love you", "you're cute", "you are cute", "you're pretty"}, "Aww, you're sweet, darling."},
			{{"good luck"}, "Good luck dear, I wish you the best!"},
			{{"coin"}, "COIN"},
			{{"dice", "roll"}, "DICE"},
			{{"joke"}, "JOKE"},
			{{"fact"}, "FACT"},
			{{"riddle"}, "RIDDLE"},
			{{"trivia", "quiz"}, "TRIVIA"},
		}
		local capitals = {
			philippines = "Manila", japan = "Tokyo", france = "Paris", usa = "Washington, D.C.", ["united states"] = "Washington, D.C.",
			china = "Beijing", korea = "Seoul", ["south korea"] = "Seoul", india = "New Delhi", italy = "Rome", spain = "Madrid",
			germany = "Berlin", england = "London", uk = "London", canada = "Ottawa", australia = "Canberra", brazil = "Brasilia",
			russia = "Moscow", egypt = "Cairo", thailand = "Bangkok", vietnam = "Hanoi", indonesia = "Jakarta", mexico = "Mexico City",
			turkey = "Ankara", argentina = "Buenos Aires", singapore = "Singapore", malaysia = "Kuala Lumpur",
		}
		local riddles = {
			{"I have keys but no locks, and space but no room. What am I?", {"keyboard"}},
			{"What has hands but cannot clap?", {"clock", "watch"}},
			{"The more you take, the more you leave behind. What am I?", {"footstep", "step", "foot"}},
			{"What gets wetter the more it dries?", {"towel"}},
			{"What can you catch but not throw?", {"cold"}},
			{"I speak without a mouth and hear without ears. What am I?", {"echo"}},
			{"What has a neck but no head?", {"bottle", "shirt"}},
			{"What comes down but never goes up?", {"rain"}},
			{"What has many teeth but cannot bite?", {"comb", "zipper", "saw"}},
			{"What month has 28 days?", {"all", "every"}},
			{"What can travel around the world while staying in a corner?", {"stamp"}},
			{"What has one eye but cannot see?", {"needle"}},
			{"What goes up but never comes down?", {"age"}},
			{"What has words but never speaks?", {"book"}},
			{"What runs but never walks?", {"river", "water"}},
			{"What can fill a room but takes up no space?", {"light"}},
			{"I'm tall when I'm young and short when I'm old. What am I?", {"candle"}},
			{"What breaks when you say its name?", {"silence"}},
			{"What has a heart that doesn't beat?", {"artichoke"}},
			{"What begins with T, ends with T, and has T in it?", {"teapot"}},
		}
		local trivias = {
			{"How many continents are there?", {"7", "seven"}},
			{"What planet is the Red Planet?", {"mars"}},
			{"What is the largest ocean?", {"pacific"}},
			{"How many days are in a leap year?", {"366"}},
			{"What gas do plants breathe in?", {"carbon dioxide", "co2"}},
			{"Who painted the Mona Lisa?", {"da vinci", "leonardo"}},
			{"What is the hardest natural material?", {"diamond"}},
			{"How many sides does a hexagon have?", {"6", "six"}},
			{"What is the tallest animal?", {"giraffe"}},
			{"Which is the biggest planet?", {"jupiter"}},
			{"What is H2O?", {"water"}},
			{"What is the national hero of the Philippines?", {"rizal", "jose rizal"}},
			{"What is the largest country by area?", {"russia"}},
			{"What is the smallest prime number?", {"2", "two"}},
			{"How many bones are in the adult human body?", {"206"}},
			{"What is the chemical symbol for gold?", {"au"}},
			{"What is the capital of Japan?", {"tokyo"}},
			{"Who wrote Romeo and Juliet?", {"shakespeare"}},
			{"What is the boiling point of water in Celsius?", {"100"}},
			{"What is the longest river in the world?", {"nile", "amazon"}},
			{"How many players are on a basketball team on court?", {"5", "five"}},
			{"What is the closest star to Earth?", {"sun"}},
			{"What is 12 times 12?", {"144"}},
			{"How many strings does a standard guitar have?", {"6", "six"}},
			{"Which animal is known as the king of the jungle?", {"lion"}},
			{"What is the largest mammal?", {"blue whale", "whale"}},
			{"In which country is the Eiffel Tower?", {"france"}},
			{"What is the freezing point of water in Fahrenheit?", {"32"}},
			{"How many colors are in a rainbow?", {"7", "seven"}},
			{"What is the largest planet's name?", {"jupiter"}},
			{"What do bees make?", {"honey"}},
			{"Which ocean is the Philippines next to on its east?", {"pacific"}},
			{"What is the square root of 144?", {"12", "twelve"}},
		}
		local jokes = {
			"Why did the computer get cold? It left its Windows open.",
			"Why was the math book sad? It had too many problems.",
			"What do you call a sleeping bull? A bulldozer.",
			"Why don't eggs tell jokes? They'd crack each other up.",
			"I told my wifi we need space. Now it's disconnected.",
			"What do you call fake spaghetti? An impasta.",
			"Why did the scarecrow win an award? He was outstanding in his field.",
			"What do you call a bear with no teeth? A gummy bear.",
			"Why can't you trust stairs? They're always up to something.",
			"What did the ocean say to the beach? Nothing, it just waved.",
			"Why did the phone wear glasses? It lost its contacts.",
			"How does a penguin build its house? Igloos it together.",
		}
		local facts = {
			"Honey never spoils. Jars thousands of years old are still edible.",
			"Octopuses have three hearts.",
			"A day on Venus is longer than its year.",
			"Bananas are berries, but strawberries are not.",
			"The Philippines has more than 7,000 islands.",
			"A group of flamingos is called a flamboyance.",
			"Sharks are older than trees.",
			"Your brain uses about twenty percent of your body's energy.",
			"Lightning is hotter than the surface of the sun.",
			"Sloths can hold their breath longer than dolphins.",
			"Wombat droppings are cube shaped.",
			"There are more stars in the universe than grains of sand on Earth.",
			"Cats can't taste sweetness.",
		}

		local function evalMath(src)
			local tokens, i = {}, 1
			while i <= #src do
				local c = src:sub(i, i)
				if c:match("%s") then i = i + 1
				elseif c:match("[%d%.]") then
					local num = src:match("^[%d%.]+", i)
					tokens[#tokens + 1] = tonumber(num) or error("bad")
					i = i + #num
				elseif src:sub(i, i + 3) == "sqrt" then tokens[#tokens + 1] = "sqrt" i = i + 4
				elseif c:match("[%+%-%*/%^%%%(%)]") then tokens[#tokens + 1] = c i = i + 1
				else error("bad") end
			end
			local pos = 1
			local expr
			local function peek() return tokens[pos] end
			local function take() pos = pos + 1 return tokens[pos - 1] end
			local function atom()
				local t = take()
				if type(t) == "number" then return t end
				if t == "(" then local v = expr() if take() ~= ")" then error("bad") end return v end
				if t == "-" then return -atom() end
				if t == "+" then return atom() end
				if t == "sqrt" then
					local v = atom()
					if v < 0 then error("bad") end
					return math.sqrt(v)
				end
				error("bad")
			end
			local function power()
				local b = atom()
				if peek() == "^" then take() local e = power() return b ^ e end
				return b
			end
			local function term()
				local v = power()
				while peek() == "*" or peek() == "/" or peek() == "%" do
					local op = take()
					local r = power()
					if op == "*" then v = v * r
					elseif op == "/" then if r == 0 then error("zero") end v = v / r
					else if r == 0 then error("zero") end v = v % r end
				end
				return v
			end
			expr = function()
				local v = term()
				while peek() == "+" or peek() == "-" do
					local op = take()
					local r = term()
					if op == "+" then v = v + r else v = v - r end
				end
				return v
			end
			local v = expr()
			if pos <= #tokens then error("bad") end
			return v
		end
		local function fmtNum(v)
			if v ~= v or v == math.huge or v == -math.huge then return "too big" end
			if v == math.floor(v) and math.abs(v) < 1e15 then return string.format("%d", v) end
			return string.format("%.6g", v)
		end
		local function tryMath(q)
			local l = " " .. string.lower(q) .. " "
			local p, of = l:match("([%d%.]+)%s*%%%s*of%s*([%d%.]+)")
			if p and of and tonumber(p) and tonumber(of) then return fmtNum(tonumber(p) * tonumber(of) / 100) end
			l = l:gsub("multiplied by", "*"):gsub("divided by", "/"):gsub("to the power of", "^")
			l = l:gsub("square root of", "sqrt"):gsub("squared", "^2"):gsub("cubed", "^3")
			l = l:gsub("plus", "+"):gsub("minus", "-"):gsub("times", "*"):gsub("over", "/")
			l = l:gsub("(%d)%s*x%s*(%d)", "%1*%2"):gsub("(%d)%s*:%s*(%d)", "%1/%2")
			l = l:gsub("sqrt", "#")
			l = l:gsub("[%a]", " ")
			l = l:gsub("#", "sqrt")
			local ops = l:find("[%+%-%*/%^%%]") or l:find("sqrt", 1, true)
			local digits = select(2, l:gsub("%d+", ""))
			if not ops or digits < 1 then return nil end
			if digits < 2 and not l:find("sqrt", 1, true) then return nil end
			local ok, v = pcall(evalMath, l)
			if ok then return fmtNum(v) end
			if tostring(v):find("zero") then return "ZERO" end
			return nil
		end

		local pending = nil
		local function pick(list) return list[math.random(1, #list)] end
		local function matches(q, keys)
			for _, k in ipairs(keys) do
				if string.find(q, k, 1, true) then return true end
			end
			return false
		end
		local memory = {name = nil}
		local hist = {}
		local UNITS = {
			km = {"km", 1000}, kilometers = {"km", 1000}, kilometer = {"km", 1000}, mi = {"mi", 1609.344}, miles = {"mi", 1609.344}, mile = {"mi", 1609.344},
			m = {"m", 1}, meters = {"m", 1}, meter = {"m", 1}, ft = {"ft", 0.3048}, feet = {"ft", 0.3048}, foot = {"ft", 0.3048},
			cm = {"cm", 0.01}, ["in"] = {"in", 0.0254}, inches = {"in", 0.0254}, inch = {"in", 0.0254},
			kg = {"kg", 1}, kilograms = {"kg", 1}, lb = {"lb", 0.45359237}, lbs = {"lb", 0.45359237}, pounds = {"lb", 0.45359237}, g = {"g", 0.001}, grams = {"g", 0.001},
			l = {"l", 1}, liters = {"l", 1}, ml = {"ml", 0.001},
		}
		local LENGTH = {km = true, mi = true, m = true, ft = true, cm = true, ["in"] = true}
		local MASS = {kg = true, lb = true, g = true}
		local function convertUnits(l)
			local n, a, b = l:match("(%-?[%d%.]+)%s*([%a]+)%s*to%s*([%a]+)")
			if not n then n, a, b = l:match("(%-?[%d%.]+)%s*([%a]+)%s*in%s*([%a]+)") end
			n = tonumber(n)
			if not n then return nil end
			if (a == "c" or a == "celsius") and (b == "f" or b == "fahrenheit") then return fmtNum(n * 9 / 5 + 32) .. " F" end
			if (a == "f" or a == "fahrenheit") and (b == "c" or b == "celsius") then return fmtNum((n - 32) * 5 / 9) .. " C" end
			local ua, ub = UNITS[a], UNITS[b]
			if not ua or not ub then return nil end
			if (LENGTH[ua[1]] and LENGTH[ub[1]]) or (MASS[ua[1]] and MASS[ub[1]]) or (ua[1] == "l" and ub[1] == "ml") or (ua[1] == "ml" and ub[1] == "l") then
				return fmtNum(n * ua[2] / ub[2]) .. " " .. ub[1]
			end
			return nil
		end
		local function isPrime(n)
			if n < 2 then return false end
			for i = 2, math.floor(math.sqrt(n)) do if n % i == 0 then return false end end
			return true
		end
		local MOTIVATE = {
			"You're doing better than you think, darling. Keep going.",
			"One small step today is still a step. I believe in you.",
			"Rest if you need to, but don't quit. You've got this.",
			"Be proud of how far you've come, darling.",
		}
		local function extraReply(q, l)
			local nm = l:match("my name is ([%a]+)") or l:match("call me ([%a]+)")
			if nm then memory.name = nm:sub(1, 1):upper() .. nm:sub(2) return "Nice to meet you, " .. memory.name .. "!" end
			if l:find("what is my name", 1, true) or l:find("what's my name", 1, true) or l:find("who am i", 1, true) then
				return memory.name and ("You're " .. memory.name .. ", darling.") or "You haven't told me yet. Say 'my name is ...'."
			end
			if l:find("what time", 1, true) or l:find("current time", 1, true) then return "It's " .. os.date("%I:%M %p") .. " on your device." end
			if l:find("what day", 1, true) or l:find("today's date", 1, true) or l:find("what date", 1, true) then return "Today is " .. os.date("%A, %B %d, %Y") .. "." end
			local cv = convertUnits(l)
			if cv then return "That's " .. cv .. "." end
			local pn = l:match("is (%d+) prime") or l:match("prime (%d+)")
			if pn then pn = tonumber(pn) return pn .. (isPrime(pn) and " is prime." or " is not prime.") end
			local fn = l:match("factorial of (%d+)") or l:match("(%d+)%s*factorial") or l:match("(%d+)!")
			if fn then
				fn = tonumber(fn)
				if fn > 20 then return "That's too big for me, try 20 or less." end
				local r = 1
				for i = 2, fn do r = r * i end
				return fmtNum(r) .. "."
			end
			local fb = l:match("fibonacci[%a ]-(%d+)")
			if fb then
				fb = math.min(tonumber(fb), 80)
				local a, b = 0, 1
				for _ = 1, fb do a, b = b, a + b end
				return "Fibonacci number " .. fb .. " is " .. fmtNum(a) .. "."
			end
			local lo, hi = l:match("between (%-?%d+) and (%-?%d+)")
			if lo and (l:find("random", 1, true) or l:find("pick", 1, true)) then
				lo, hi = tonumber(lo), tonumber(hi)
				if lo > hi then lo, hi = hi, lo end
				return "How about " .. math.random(lo, hi) .. "?"
			end
			local rv = q:match("[Rr]everse%s+(%S+)")
			if rv then return rv:reverse() end
			local cw = l:match("how many letters in (%a+)")
			if cw then return cw .. " has " .. #cw .. " letters." end
			if (l:find("choose", 1, true) or l:find("pick", 1, true) or l:find("which", 1, true)) and l:find(" or ", 1, true) then
				local a, b = l:match("([%a%d ]-) or ([%a%d ]+)")
				if a and b then
					a = a:gsub("^.*between ", ""):gsub("^.*choose ", ""):gsub("^.*pick ", ""):gsub("^.*which is better ", ""):gsub("^%s+", ""):gsub("%s+$", "")
					b = b:gsub("%s+$", "")
					return "I pick " .. (math.random(1, 2) == 1 and a or b) .. ", darling."
				end
			end
			if l:find("motivat", 1, true) or l:find("inspire", 1, true) or l:find("i'm sad", 1, true) or l:find("im sad", 1, true) or l:find("im bored", 1, true) or l:find("i'm bored", 1, true) then
				return pick(MOTIVATE)
			end
			return nil
		end
		local function wikiTopic(l)
			local t = l:match("^%s*who is (.+)") or l:match("^%s*who was (.+)") or l:match("^%s*what is (.+)") or l:match("^%s*what are (.+)")
				or l:match("^%s*tell me about (.+)") or l:match("^%s*define (.+)") or l:match("meaning of (.+)") or l:match("^%s*what was (.+)")
			if not t then return nil end
			t = t:gsub("[%?%!%.]+%s*$", ""):gsub("^a ", ""):gsub("^an ", ""):gsub("^the ", ""):gsub("%s+$", "")
			if #t < 2 or #t > 60 then return nil end
			local small = {["of"] = true, ["the"] = true, ["and"] = true, ["in"] = true, ["de"] = true}
			local words = {}
			for w in t:gmatch("%S+") do
				if not small[w] or #words == 0 then w = w:sub(1, 1):upper() .. w:sub(2) end
				words[#words + 1] = w
			end
			return table.concat(words, " ")
		end
		local function jsonDecode(HttpService, str)
			local ok, d = pcall(function() return HttpService:JSONDecode(str) end)
			if ok then return d end
			return nil
		end
		local function cleanAnswer(res)
			if type(res) ~= "string" then return nil end
			res = res:gsub("^%s+", ""):gsub("%s+$", "")
			local low = string.lower(res)
			if #res == 0 or low:find("<html", 1, true) or low:find("pollinations", 1, true) or low:find("rate limit", 1, true)
				or low:find("\"error\"", 1, true) or res:sub(1, 1) == "{" then return nil end
			if #res > 260 then
				local cut = res:sub(1, 257)
				local dot = cut:match("^(.*[%.%!%?])%s")
				res = (dot and #dot > 60) and dot or (cut .. "...")
			end
			return res
		end
		local function askOnline(q)
			local okS, HttpService = pcall(function() return game:GetService("HttpService") end)
			if not okS then return nil end
			local sys = "You are Femme Soul, a sweet, friendly and smart helper. Answer any question correctly and briefly, in at most two short sentences."
			local convo = ""
			for _, h in ipairs(hist) do convo = convo .. h .. "\n" end
			local topic = wikiTopic(" " .. string.lower(q))
			local reqf = request or http_request or (syn and syn.request)
			-- 1) free AI text endpoint (GET)
			local ok, res = pcall(function()
				return game:HttpGet("https://text.pollinations.ai/" .. HttpService:UrlEncode(convo .. "User: " .. q) .. "?system=" .. HttpService:UrlEncode(sys))
			end)
			local a = ok and cleanAnswer(res) or nil
			if a then return a end
			-- 2) free AI chat endpoint (POST)
			if reqf then
				local ok2, r2 = pcall(function()
					return reqf({
						Url = "https://text.pollinations.ai/openai", Method = "POST",
						Headers = {["Content-Type"] = "application/json"},
						Body = HttpService:JSONEncode({model = "openai", messages = {
							{role = "system", content = sys}, {role = "user", content = convo .. q}}}),
					})
				end)
				if ok2 and type(r2) == "table" and r2.Body then
					local d = jsonDecode(HttpService, r2.Body)
					local c = d and d.choices and d.choices[1] and d.choices[1].message and d.choices[1].message.content
					a = cleanAnswer(c)
					if a then return a end
				end
			end
			-- 3) Wikipedia summary for who/what questions
			if topic then
				local ok3, r3 = pcall(function()
					return game:HttpGet("https://en.wikipedia.org/api/rest_v1/page/summary/" .. HttpService:UrlEncode(topic))
				end)
				if ok3 then
					local d = jsonDecode(HttpService, r3)
					if d and type(d.extract) == "string" and #d.extract > 0 then
						local ex = d.extract
						local two = ex:match("^(.-[%.%!%?]%s.-[%.%!%?])%s") or ex
						if #two > 260 then two = two:match("^(.-[%.%!%?])%s") or two:sub(1, 257) .. "..." end
						return two
					end
				end
			end
			-- 4) Wikipedia search, then summary of the best hit
			local ok4, r4 = pcall(function()
				return game:HttpGet("https://en.wikipedia.org/w/api.php?action=query&list=search&format=json&srlimit=1&srsearch=" .. HttpService:UrlEncode(q))
			end)
			if ok4 then
				local d = jsonDecode(HttpService, r4)
				local hit = d and d.query and d.query.search and d.query.search[1]
				if hit and hit.title then
					local ok5, r5 = pcall(function()
						return game:HttpGet("https://en.wikipedia.org/api/rest_v1/page/summary/" .. HttpService:UrlEncode(hit.title))
					end)
					if ok5 then
						local d2 = jsonDecode(HttpService, r5)
						if d2 and type(d2.extract) == "string" and #d2.extract > 0 then
							local ex = d2.extract
							local two = ex:match("^(.-[%.%!%?]%s.-[%.%!%?])%s") or ex
							if #two > 260 then two = two:match("^(.-[%.%!%?])%s") or two:sub(1, 257) .. "..." end
							return two
						end
					end
				end
			end
			return nil
		end
		local KB = {
			-- geography
			{"largest country|biggest country", "Russia is the largest country by area."},
			{"smallest country", "Vatican City is the smallest country in the world."},
			{"most populated|most people|biggest population|largest population", "India has the largest population, followed closely by China."},
			{"longest river", "The Nile (about 6,650 km) is usually named the longest river, though some say the Amazon."},
			{"highest mountain|tallest mountain|mount everest", "Mount Everest is the highest mountain, at about 8,849 meters."},
			{"largest ocean|biggest ocean", "The Pacific Ocean is the largest ocean."},
			{"deepest|mariana", "The Mariana Trench is the deepest place in the ocean, about 10,900 meters down."},
			{"largest desert|biggest desert", "Antarctica is the largest desert. The Sahara is the largest hot desert."},
			{"how many continents|number of continents", "There are 7 continents: Asia, Africa, North America, South America, Antarctica, Europe and Australia."},
			{"how many oceans|number of oceans", "There are 5 oceans: Pacific, Atlantic, Indian, Southern and Arctic."},
			{"how many countries", "There are 195 countries: 193 UN members plus 2 observer states."},
			{"philippines+islands", "The Philippines has 7,641 islands."},
			{"philippines+national flower|national flower+philippines|sampaguita", "The national flower of the Philippines is the sampaguita."},
			{"philippines+national bird|philippine eagle", "The Philippine eagle is the national bird."},
			{"philippines+national animal|carabao", "The carabao (water buffalo) is the national animal of the Philippines."},
			{"philippines+national fruit", "The mango is the national fruit of the Philippines."},
			{"philippines+national tree|narra", "The narra is the national tree of the Philippines."},
			{"national hero", "Jose Rizal is the national hero of the Philippines."},
			{"philippines+independence", "The Philippines celebrates Independence Day on June 12."},
			{"philippines+currency|philippine peso", "The currency of the Philippines is the Philippine peso."},
			{"philippines+language", "The official languages of the Philippines are Filipino and English."},
			{"highest mountain+philippines|mount apo|tallest mountain+philippines", "Mount Apo, at about 2,954 meters, is the highest mountain in the Philippines."},
			{"philippines+largest island|luzon", "Luzon is the largest island in the Philippines."},
			{"philippines+population", "The Philippines has more than 115 million people."},
			{"mayon", "Mayon Volcano in Albay is famous for its almost perfect cone shape."},
			{"chocolate hills", "The Chocolate Hills are in Bohol, Philippines."},
			{"first president+philippines|emilio aguinaldo", "Emilio Aguinaldo was the first president of the Philippines."},
			-- space and science
			{"how many planets", "There are 8 planets: Mercury, Venus, Earth, Mars, Jupiter, Saturn, Uranus and Neptune."},
			{"largest planet|biggest planet", "Jupiter is the largest planet."},
			{"smallest planet", "Mercury is the smallest planet."},
			{"hottest planet", "Venus is the hottest planet."},
			{"red planet", "Mars is called the Red Planet."},
			{"closest star|nearest star", "The Sun is the closest star to Earth."},
			{"speed of light", "Light travels about 299,792 kilometers per second."},
			{"speed of sound", "Sound travels about 343 meters per second in air."},
			{"light year", "A light year is the distance light travels in one year, about 9.46 trillion kilometers."},
			{"how old+earth|age of the earth", "Earth is about 4.5 billion years old."},
			{"gravity+earth|acceleration+gravity|how strong+gravity", "Earth's gravity pulls things down at about 9.8 meters per second squared."},
			{"who discovered gravity|gravity+newton", "Isaac Newton described gravity after, the story says, watching an apple fall."},
			{"theory of relativity|who+relativity", "Albert Einstein developed the theory of relativity."},
			{"what+black hole", "A black hole is a region of space where gravity is so strong that not even light can escape."},
			{"what+galaxy", "A galaxy is a huge system of stars, gas and dust held together by gravity. Ours is the Milky Way."},
			{"what+sun made", "The Sun is mostly hydrogen and helium."},
			{"moon+orbit|how long+moon", "The Moon orbits Earth in about 27 days."},
			{"first+moon|moon landing|walk on the moon", "Neil Armstrong was the first person on the Moon, in 1969 with Apollo 11."},
			{"boiling point", "Water boils at 100 degrees Celsius, or 212 Fahrenheit."},
			{"freezing point", "Water freezes at 0 degrees Celsius, or 32 Fahrenheit."},
			{"chemical symbol+gold|symbol+gold", "The chemical symbol for gold is Au."},
			{"symbol+silver", "The chemical symbol for silver is Ag."},
			{"symbol+iron", "The chemical symbol for iron is Fe."},
			{"symbol+sodium", "The chemical symbol for sodium is Na."},
			{"formula+water|h2o", "Water is H2O: two hydrogen atoms and one oxygen atom."},
			{"formula+salt|table salt", "Table salt is sodium chloride, NaCl."},
			{"how many elements|periodic table", "The periodic table has 118 known elements."},
			{"photosynthesis", "Photosynthesis is how plants turn sunlight, water and carbon dioxide into sugar and oxygen."},
			{"what+atom", "An atom is the smallest unit of an element. It has protons, neutrons and electrons."},
			{"what+dna", "DNA is the molecule that carries the genetic instructions for living things."},
			{"what+gas+plants|plants+breathe|plants+absorb", "Plants take in carbon dioxide and release oxygen."},
			{"what+gas+breathe|what+we breathe", "We breathe in oxygen and breathe out carbon dioxide."},
			{"ph+neutral|neutral ph", "A pH of 7 is neutral. Lower is acidic and higher is basic."},
			{"states of matter", "The main states of matter are solid, liquid and gas. Plasma is a fourth."},
			{"what+energy", "Energy is the ability to do work or cause change, like light, heat and motion."},
			{"what+earthquake", "An earthquake is shaking of the ground caused by plates in Earth's crust moving."},
			{"what+volcano", "A volcano is an opening in Earth's crust where lava, ash and gas can erupt."},
			{"what+rainbow", "A rainbow appears when sunlight is split into colors by raindrops."},
			{"why+sky+blue", "The sky looks blue because air scatters blue light from the Sun more than other colors."},
			{"why+sea|why+ocean+salty|why+salty", "Oceans are salty because rivers carry dissolved minerals from rocks into the sea."},
			{"why+leaves+green", "Leaves are green because of chlorophyll, which helps plants make food from sunlight."},
			{"why+rain|how+rain", "Rain forms when water vapor cools into droplets in clouds and they get heavy enough to fall."},
			{"why+day+night|why+night", "We get day and night because Earth spins once about every 24 hours."},
			{"why+seasons", "Seasons happen because Earth's axis is tilted as it orbits the Sun."},
			-- body and health
			{"how many bones", "An adult human has 206 bones."},
			{"largest organ", "The skin is the largest organ of the human body."},
			{"how many chromosomes", "Humans have 46 chromosomes, in 23 pairs."},
			{"normal body temperature|body temperature", "Normal body temperature is about 37 degrees Celsius, or 98.6 Fahrenheit."},
			{"heart+chambers", "The human heart has 4 chambers."},
			{"how many teeth", "Adults usually have 32 teeth."},
			{"how much water+day|water+drink", "Most adults need about 2 liters of water a day, roughly 8 glasses."},
			{"how many hours+sleep|hours+sleep", "Most adults need 7 to 9 hours of sleep. Kids and teens need more."},
			{"vitamin c", "Vitamin C is found in citrus fruits, guava, peppers and more. It helps your immune system."},
			{"blood types", "The main blood types are A, B, AB and O."},
			{"what+fever", "A fever is a body temperature higher than normal, often a sign your body is fighting an infection."},
			-- animals
			{"fastest animal|fastest land animal", "The cheetah is the fastest land animal, over 100 km/h."},
			{"largest animal|biggest animal|largest mammal|biggest mammal", "The blue whale is the largest animal ever known."},
			{"tallest animal", "The giraffe is the tallest animal."},
			{"largest bird|biggest bird", "The ostrich is the largest bird."},
			{"how many legs+spider", "Spiders have 8 legs."},
			{"how many legs+insect", "Insects have 6 legs."},
			{"king of the jungle", "The lion is called the king of the jungle."},
			{"how many hearts+octopus", "An octopus has three hearts."},
			{"what+bees+make", "Bees make honey."},
			{"what+baby+dog", "A baby dog is called a puppy."},
			{"what+baby+cat", "A baby cat is called a kitten."},
			{"what+baby+cow", "A baby cow is called a calf."},
			-- math
			{"value of pi|what+pi ", "Pi is about 3.14159."},
			{"sum+angles+triangle|angles+triangle", "The angles in a triangle add up to 180 degrees."},
			{"how many sides+hexagon", "A hexagon has 6 sides."},
			{"how many sides+octagon", "An octagon has 8 sides."},
			{"how many sides+pentagon", "A pentagon has 5 sides."},
			{"how many sides+triangle", "A triangle has 3 sides."},
			{"area+circle|formula+circle", "The area of a circle is pi times radius squared. The circumference is 2 times pi times radius."},
			{"area+rectangle|area+square", "Area of a rectangle is length times width. A square has equal sides."},
			{"area+triangle", "The area of a triangle is half of base times height."},
			{"pythagorean", "In a right triangle, a squared plus b squared equals c squared, where c is the longest side."},
			{"what+prime number", "A prime number is greater than 1 and only divisible by 1 and itself, like 2, 3, 5, 7."},
			{"even+odd|what+even number", "Even numbers divide by 2 evenly (2, 4, 6). Odd numbers do not (1, 3, 5)."},
			{"how many zeros+million", "A million has 6 zeros."},
			{"how many zeros+billion", "A billion has 9 zeros."},
			{"how many zeros+trillion", "A trillion has 12 zeros."},
			{"roman numeral+ten|what+roman+x", "X is 10 in Roman numerals. I is 1, V is 5, L is 50, C is 100, D is 500 and M is 1000."},
			-- time and calendar
			{"how many days+week|days in a week", "There are 7 days in a week."},
			{"how many months", "There are 12 months in a year."},
			{"how many days+year|days in a year", "A year has 365 days, and 366 in a leap year."},
			{"how many days+leap", "A leap year has 366 days."},
			{"how many weeks+year", "A year has 52 weeks."},
			{"how many hours+day", "A day has 24 hours."},
			{"how many minutes+hour", "An hour has 60 minutes."},
			{"how many seconds+minute", "A minute has 60 seconds."},
			{"how many seconds+hour", "An hour has 3,600 seconds."},
			{"how many years+century", "A century is 100 years."},
			{"how many years+decade", "A decade is 10 years."},
			{"days+february", "February has 28 days, or 29 in a leap year."},
			{"months+31 days|which months+31", "January, March, May, July, August, October and December have 31 days."},
			{"leap year", "A leap year comes every 4 years and has an extra day, February 29."},
			-- history and people
			{"world war 2|world war ii|second world war|wwii", "World War II lasted from 1939 to 1945."},
			{"world war 1|world war i|first world war|wwi", "World War I lasted from 1914 to 1918."},
			{"first president+united states|first president+america|first president+usa", "George Washington was the first president of the United States."},
			{"titanic", "The Titanic sank on April 15, 1912 after hitting an iceberg."},
			{"magellan", "Ferdinand Magellan reached the Philippines in 1521 and died in the Battle of Mactan."},
			{"lapu", "Lapulapu was the chieftain of Mactan who defeated Magellan in 1521."},
			{"rizal+born|when+rizal", "Jose Rizal was born on June 19, 1861 and was executed on December 30, 1896."},
			{"who+invented+telephone|telephone+invented", "Alexander Graham Bell is credited with inventing the telephone."},
			{"who+invented+light bulb|light bulb+invented", "Thomas Edison made the first practical light bulb."},
			{"who+invented+airplane|who+invented+plane|wright brothers", "The Wright brothers flew the first airplane in 1903."},
			{"who+invented+internet|invented+world wide web|who+invented+web", "The internet grew from ARPANET, and Tim Berners-Lee invented the World Wide Web in 1989."},
			{"who+painted+mona lisa|mona lisa", "Leonardo da Vinci painted the Mona Lisa."},
			{"who+wrote+romeo|romeo and juliet", "William Shakespeare wrote Romeo and Juliet."},
			{"who+wrote+harry potter|harry potter+author", "J. K. Rowling wrote the Harry Potter books."},
			{"who+painted+starry night|starry night", "Vincent van Gogh painted The Starry Night."},
			{"christopher columbus|columbus", "Christopher Columbus reached the Americas in 1492."},
			{"who+founded+roblox|who+created+roblox|who+made+roblox|roblox+founder", "Roblox was founded by David Baszucki and Erik Cassel. It launched in 2006."},
			{"who+made+minecraft|who+created+minecraft", "Minecraft was created by Markus Persson, known as Notch, and released in 2011."},
			-- tech
			{"what+ai |what+artificial intelligence", "AI means artificial intelligence: computers doing tasks that normally need human thinking, like understanding language."},
			{"what+cpu", "The CPU is the brain of a computer. It runs instructions."},
			{"what+ram", "RAM is a computer's short-term memory that holds what it is working on right now."},
			{"what+wifi|what+wi-fi", "Wi-Fi is wireless internet using radio waves."},
			{"what+internet", "The internet is a huge network of connected computers around the world."},
			{"what+robux", "Robux is the currency used in Roblox."},
			{"what+lua|programming language+roblox|roblox+script", "Roblox games use Luau, a fast version of the Lua programming language."},
			{"what+html", "HTML is the language used to build the structure of web pages."},
			{"what+python", "Python is a popular, beginner friendly programming language."},
			{"how many bits+byte|bits in a byte", "A byte has 8 bits."},
			{"what+bit ", "A bit is the smallest unit of data in a computer, a 0 or a 1."},
			{"what+algorithm", "An algorithm is a step by step set of instructions for solving a problem."},
			{"what+robot", "A robot is a machine that can carry out tasks automatically."},
			-- sports and games
			{"how many players+basketball", "Basketball has 5 players per team on the court."},
			{"how many players+soccer|how many players+football", "Soccer has 11 players per team on the field."},
			{"how many players+volleyball", "Volleyball has 6 players per team on the court."},
			{"how many pieces+chess|chess pieces", "Each chess player starts with 16 pieces."},
			{"how many rings+olympic|olympic rings", "The Olympic flag has 5 rings."},
			{"world cup+how often|how often+world cup", "The FIFA World Cup is held every 4 years."},
			{"manny pacquiao|pacquiao", "Manny Pacquiao is a famous Filipino boxer and the only eight-division world champion."},
			{"who+invented+basketball|basketball+invented", "James Naismith invented basketball in 1891."},
			-- food and culture
			{"national dish+philippines|filipino dish|filipino food", "Adobo is often called the unofficial national dish of the Philippines. Sinigang, lechon and halo-halo are favorites too."},
			{"what+adobo", "Adobo is a Filipino dish of meat stewed in vinegar, soy sauce, garlic and pepper."},
			{"what+halo-halo|what+halo halo", "Halo-halo is a Filipino cold dessert with shaved ice, milk, sweet beans, fruits and ube."},
			{"primary colors|primary colours", "The primary colors are red, blue and yellow."},
			{"colors+rainbow|how many colors+rainbow|colours+rainbow", "A rainbow has 7 colors: red, orange, yellow, green, blue, indigo and violet."},
			{"red+blue|blue+red", "Red and blue make purple."},
			{"blue+yellow|yellow+blue", "Blue and yellow make green."},
			{"red+yellow|yellow+red", "Red and yellow make orange."},
			-- feelings, life and chat
			{"meaning of life", "Many people say it's about love, growth and finding what makes you feel alive. What do you think?"},
			{"what+love", "Love is a deep feeling of care and connection for someone or something."},
			{"are you real|are you human", "I'm a little helper built into this GUI, not a person, but I'm happy to chat."},
			{"are you ai|are you a bot|are you a robot", "I'm a helper script inside this GUI. I answer from my built-in knowledge and sometimes look things up online."},
			{"who made you|who created you|who programmed you", "I was put together for this GUI by whoever built it with Claude's help."},
			{"how old are you", "I'm brand new, darling. Age doesn't really apply to a script."},
			{"favorite color|favourite color|favorite colour", "Dark pink, of course."},
			{"do you like me|do you love me", "Of course I like you, darling."},
			{"can you help|help me", "Always. Ask me a question, give me a math problem, or ask about any button in this GUI."},
			{"what can you do", "I can do math, conversions, riddles, trivia, jokes, facts, basic questions about science, geography, history and more, and help with this GUI."},
			{"tell me something", "Here's one: honey never spoils, and jars thousands of years old are still edible."},
			{"how to be happy|how can i be happy", "Sleep well, move your body, talk to people you trust, and do small things you enjoy each day."},
			{"how to study|study tips", "Study in short blocks, test yourself instead of rereading, sleep well, and teach the idea to someone else."},
			{"how to make friends", "Be kind, be curious about others, show up often and be yourself."},
			{"what+robloxian|what+roblox", "Roblox is an online platform where people play and create games made by other users."},
		}
		for _, e in ipairs({
			{"capital+philippines", "The capital of the Philippines is Manila."},
			{"largest city+philippines|biggest city+philippines", "Quezon City is the most populous city in the Philippines."},
			{"president+philippines", "The Philippine president changes with elections every six years. Search the web for the current one."},
			{"philippines+continent", "The Philippines is in Asia, in Southeast Asia."},
			{"philippines+national anthem|lupang hinirang", "The national anthem is Lupang Hinirang."},
			{"philippines+national sport|arnis", "Arnis is the national sport and martial art of the Philippines."},
			{"philippines+national dress|barong|baro", "The barong Tagalog and the baro't saya are traditional Filipino formal wear."},
			{"philippines+typhoon|how many typhoons", "The Philippines gets about 20 tropical cyclones a year."},
			{"taal", "Taal Volcano in Batangas sits inside a lake and is one of the smallest active volcanoes."},
			{"banaue|rice terraces", "The Banaue Rice Terraces in Ifugao are about 2,000 years old."},
			{"palawan|underground river", "Palawan is famous for the Puerto Princesa Underground River, a New 7 Wonders of Nature site."},
			{"jose rizal+book|rizal+novel|noli me tangere|el filibusterismo", "Jose Rizal wrote the novels Noli Me Tangere and El Filibusterismo."},
			{"andres bonifacio|bonifacio", "Andres Bonifacio founded the Katipunan, which fought for Philippine independence from Spain."},
			{"how long+spanish+philippines|333 years", "Spain ruled the Philippines for about 333 years, from 1565 to 1898."},
			{"jollibee", "Jollibee is the biggest fast food chain from the Philippines, started in 1978."},
			{"capital+united states|capital+usa", "Washington, D.C. is the capital of the United States."},
			{"capital+china", "Beijing is the capital of China."},
			{"capital+india", "New Delhi is the capital of India."},
			{"capital+australia", "Canberra is the capital of Australia."},
			{"capital+canada", "Ottawa is the capital of Canada."},
			{"capital+brazil", "Brasilia is the capital of Brazil."},
			{"capital+south korea|capital+korea", "Seoul is the capital of South Korea."},
			{"capital+egypt", "Cairo is the capital of Egypt."},
			{"capital+turkey", "Ankara is the capital of Turkey."},
			{"capital+thailand", "Bangkok is the capital of Thailand."},
			{"capital+vietnam", "Hanoi is the capital of Vietnam."},
			{"capital+indonesia", "Jakarta is the capital of Indonesia."},
			{"capital+malaysia", "Kuala Lumpur is the capital of Malaysia."},
			{"capital+singapore", "Singapore is a city-state, so it is its own capital."},
			{"capital+new zealand", "Wellington is the capital of New Zealand."},
			{"capital+mexico", "Mexico City is the capital of Mexico."},
			{"capital+argentina", "Buenos Aires is the capital of Argentina."},
			{"capital+spain", "Madrid is the capital of Spain."},
			{"capital+portugal", "Lisbon is the capital of Portugal."},
			{"capital+italy", "Rome is the capital of Italy."},
			{"capital+germany", "Berlin is the capital of Germany."},
			{"capital+france", "Paris is the capital of France."},
			{"capital+russia", "Moscow is the capital of Russia."},
			{"capital+japan", "Tokyo is the capital of Japan."},
			{"capital+uk|capital+united kingdom|capital+england", "London is the capital of the United Kingdom."},
			{"capital+saudi", "Riyadh is the capital of Saudi Arabia."},
			{"capital+nigeria", "Abuja is the capital of Nigeria."},
			{"capital+south africa", "South Africa has three capitals: Pretoria, Cape Town and Bloemfontein."},
			{"currency+japan|yen", "Japan uses the yen."},
			{"currency+united states|currency+usa|us dollar", "The United States uses the US dollar."},
			{"currency+europe|euro", "Many European countries use the euro."},
			{"currency+uk|currency+england|pound sterling", "The United Kingdom uses the pound sterling."},
			{"currency+korea|won", "South Korea uses the won."},
			{"currency+china|yuan", "China uses the yuan, also called renminbi."},
			{"longest wall|great wall", "The Great Wall of China is the longest wall, over 20,000 km in total."},
			{"tallest building|burj khalifa", "The Burj Khalifa in Dubai is the tallest building, at about 828 meters."},
			{"eiffel tower", "The Eiffel Tower is in Paris, France, and was finished in 1889."},
			{"statue of liberty", "The Statue of Liberty is in New York, a gift from France in 1886."},
			{"pyramids|giza", "The Great Pyramid of Giza in Egypt was built about 4,500 years ago."},
			{"amazon rainforest", "The Amazon is the largest rainforest, mostly in Brazil."},
			{"largest lake", "The Caspian Sea is the largest lake by area. Lake Superior is the largest freshwater lake by area."},
			{"largest island", "Greenland is the largest island."},
			{"coldest place|coldest continent", "Antarctica is the coldest continent."},
			{"hottest place|hottest continent", "Death Valley in California holds the record for the hottest air temperature, 56.7 C."},
			{"equator", "The equator is the imaginary line around Earth at 0 degrees latitude."},
			{"north pole+south pole|difference+poles", "The North Pole is in the Arctic Ocean. The South Pole is on the continent of Antarctica."},
			{"how many states+usa|how many states+united states|how many states+america", "The United States has 50 states."},
			{"how many provinces+philippines|how many regions+philippines", "The Philippines has 17 regions and 82 provinces."},
			{"which planet+rings|planet+rings", "Saturn is famous for its rings, but Jupiter, Uranus and Neptune have rings too."},
			{"how many moons+earth", "Earth has 1 moon."},
			{"how many moons+mars", "Mars has 2 small moons, Phobos and Deimos."},
			{"how long+earth+sun|days+earth+orbit", "Earth takes about 365.25 days to orbit the Sun."},
			{"how far+sun|distance+sun", "The Sun is about 150 million kilometers from Earth."},
			{"how far+moon|distance+moon", "The Moon is about 384,000 kilometers from Earth."},
			{"how hot+sun|temperature+sun", "The Sun's surface is about 5,500 C and its core about 15 million C."},
			{"milky way", "The Milky Way is our galaxy, with hundreds of billions of stars."},
			{"big bang", "The Big Bang is the theory that the universe began about 13.8 billion years ago from a hot, dense state."},
			{"first person+space|first man+space|yuri gagarin", "Yuri Gagarin was the first person in space, in 1961."},
			{"first woman+space", "Valentina Tereshkova was the first woman in space, in 1963."},
			{"what+nasa", "NASA is the United States space agency."},
			{"what+telescope", "A telescope is a tool that makes far away things look closer."},
			{"what+microscope", "A microscope makes tiny things look bigger."},
			{"what+magnet", "A magnet is an object that attracts iron and some other metals."},
			{"what+electricity", "Electricity is the flow of electric charge, usually electrons through a wire."},
			{"what+sound", "Sound is a vibration that travels through air, water or solids as a wave."},
			{"what+light", "Light is a form of energy that lets us see. It travels as waves and particles called photons."},
			{"what+friction", "Friction is a force that resists movement between two surfaces touching."},
			{"what+evolution", "Evolution is how living things change over many generations through natural selection."},
			{"what+ecosystem", "An ecosystem is a community of living things and their environment."},
			{"what+food chain", "A food chain shows who eats whom, like grass to rabbit to fox."},
			{"what+climate change|global warming", "Climate change is the long term warming of Earth, mostly from burning fossil fuels that release greenhouse gases."},
			{"what+recycling", "Recycling turns used materials like paper, plastic and metal into new things."},
			{"what+metamorphosis", "Metamorphosis is a big body change, like a caterpillar becoming a butterfly."},
			{"what+mammal", "Mammals are warm blooded animals that feed milk to their young, like humans, dogs and whales."},
			{"what+reptile", "Reptiles are cold blooded animals with scales, like snakes, lizards and turtles."},
			{"what+insect", "Insects have 6 legs and 3 body parts, like ants, bees and butterflies."},
			{"what+vertebrate", "A vertebrate is an animal with a backbone."},
			{"what+herbivore", "A herbivore eats only plants, like a cow."},
			{"what+carnivore", "A carnivore eats meat, like a lion."},
			{"what+omnivore", "An omnivore eats both plants and meat, like humans and bears."},
			{"what+nocturnal", "Nocturnal animals are active at night, like owls and bats."},
			{"what+fossil", "A fossil is the preserved remains or traces of a living thing from long ago."},
			{"what+dinosaur", "Dinosaurs were reptiles that lived on Earth from about 230 to 66 million years ago."},
			{"extinct+dinosaur|why+dinosaurs", "Dinosaurs went extinct about 66 million years ago, most likely after a giant asteroid hit Earth."},
			{"fastest bird", "The peregrine falcon is the fastest bird, over 300 km/h in a dive."},
			{"smallest bird", "The bee hummingbird is the smallest bird."},
			{"longest animal|longest snake", "The reticulated python is among the longest snakes."},
			{"how long+elephant|elephant+pregnant", "An elephant is pregnant for about 22 months."},
			{"how many stomachs+cow", "A cow has one stomach with four compartments."},
			{"what+blood+do|function+blood", "Blood carries oxygen, nutrients and waste around your body."},
			{"what+brain+do", "The brain controls your thoughts, memories, movement and body functions."},
			{"what+lungs", "Lungs take in oxygen and release carbon dioxide when you breathe."},
			{"what+heart+do", "The heart pumps blood around the body."},
			{"what+stomach", "The stomach breaks down food with acid and muscle action."},
			{"how many senses", "Humans have 5 main senses: sight, hearing, smell, taste and touch."},
			{"what+protein", "Protein builds and repairs the body. It is found in meat, fish, eggs, beans and milk."},
			{"what+calories|calorie", "A calorie is a unit of energy in food."},
			{"what+vitamin d", "Vitamin D helps your bones and comes from sunlight, fish and eggs."},
			{"what+calcium", "Calcium builds strong bones and teeth. Milk and leafy greens have it."},
			{"how to+cure+hiccups|stop hiccups", "Try holding your breath for a few seconds or sipping cold water slowly."},
			{"how to+lose weight", "Eat balanced meals, move more, sleep well and be patient. For a personal plan, ask a doctor or dietitian."},
			{"what+cold+symptoms|common cold", "A cold often brings a runny nose, sneezing, sore throat and cough. Rest and fluids help."},
			{"square root+pi", "The square root of pi is about 1.772."},
			{"what+infinity", "Infinity is the idea of something endless, bigger than any number."},
			{"what+zero", "Zero is the number that means nothing, and the point between positive and negative numbers."},
			{"what+fraction", "A fraction is a part of a whole, like 1/2 or 3/4."},
			{"what+percent|what+percentage", "A percent is a part out of 100. 50 percent means half."},
			{"what+average|what+mean+math", "The average is the sum of numbers divided by how many numbers there are."},
			{"what+median", "The median is the middle number when values are sorted."},
			{"what+mode+math", "The mode is the number that appears most often."},
			{"what+perimeter", "Perimeter is the distance around a shape."},
			{"what+volume", "Volume is the amount of space inside a 3D object."},
			{"what+radius", "The radius is the distance from a circle's center to its edge."},
			{"what+diameter", "The diameter is the distance across a circle through its center, twice the radius."},
			{"what+exponent|what+power+math", "An exponent says how many times to multiply a number by itself. 2 to the power of 3 is 8."},
			{"what+square number|perfect square", "A square number is a number multiplied by itself, like 4, 9, 16 and 25."},
			{"what+factor", "A factor is a number that divides another evenly. The factors of 6 are 1, 2, 3 and 6."},
			{"what+multiple", "A multiple is what you get multiplying a number by whole numbers. Multiples of 3 are 3, 6, 9."},
			{"fibonacci", "The Fibonacci sequence goes 1, 1, 2, 3, 5, 8, 13, where each number is the sum of the two before it."},
			{"binary", "Binary is the number system computers use, with only 0 and 1."},
			{"what+noun", "A noun names a person, place or thing."},
			{"what+verb", "A verb is an action or state word, like run or is."},
			{"what+adjective", "An adjective describes a noun, like big or red."},
			{"what+metaphor", "A metaphor says one thing is another, like 'time is a thief'."},
			{"what+simile", "A simile compares using like or as, like 'brave as a lion'."},
			{"what+synonym", "A synonym is a word with a similar meaning, like big and large."},
			{"what+antonym", "An antonym is a word with the opposite meaning, like hot and cold."},
			{"how many letters+alphabet", "The English alphabet has 26 letters."},
			{"how many vowels", "English has 5 vowels: A, E, I, O and U."},
			{"most spoken language", "English is the most spoken language overall, and Mandarin has the most native speakers."},
			{"how many languages", "There are about 7,000 languages in the world."},
			{"tagalog+hello|hello+tagalog", "Hello in Tagalog is Kumusta or Magandang araw."},
			{"tagalog+thank|thank+tagalog", "Thank you in Tagalog is Salamat."},
			{"tagalog+love|love+tagalog", "I love you in Tagalog is Mahal kita."},
			{"tagalog+good morning|good morning+tagalog", "Good morning in Tagalog is Magandang umaga."},
			{"tagalog+goodbye|goodbye+tagalog", "Goodbye in Tagalog is Paalam, or Sige in casual speech."},
			{"spanish+hello|hello+spanish", "Hello in Spanish is Hola."},
			{"japanese+hello|hello+japanese", "Hello in Japanese is Konnichiwa."},
			{"japanese+thank|thank+japanese", "Thank you in Japanese is Arigato."},
			{"korean+hello|hello+korean", "Hello in Korean is Annyeonghaseyo."},
			{"french+hello|hello+french", "Hello in French is Bonjour."},
			{"who+is+president+usa|who is the president of the united states", "The US presidency changes with elections. For the current one, search the web."},
			{"who+invented+computer|father of computer", "Charles Babbage is called the father of the computer."},
			{"who+invented+electricity", "Electricity was studied by many people, including Benjamin Franklin, Michael Faraday and Nikola Tesla."},
			{"who+invented+printing", "Johannes Gutenberg invented the printing press around 1440."},
			{"who+discovered+america", "Christopher Columbus reached the Americas in 1492, though people already lived there."},
			{"who+discovered+penicillin", "Alexander Fleming discovered penicillin in 1928."},
			{"who+discovered+philippines", "Ferdinand Magellan reached the Philippines in 1521, though Filipinos already lived there."},
			{"albert einstein|einstein", "Albert Einstein was a physicist famous for the theory of relativity and E equals mc squared."},
			{"isaac newton|newton", "Isaac Newton was a scientist who described gravity and the laws of motion."},
			{"nikola tesla|tesla", "Nikola Tesla was an inventor who helped develop alternating current electricity."},
			{"leonardo da vinci|da vinci", "Leonardo da Vinci was an Italian artist and inventor who painted the Mona Lisa."},
			{"shakespeare", "William Shakespeare was an English playwright who wrote Hamlet and Romeo and Juliet."},
			{"mozart", "Wolfgang Amadeus Mozart was a famous composer from Austria."},
			{"beethoven", "Ludwig van Beethoven was a German composer who kept composing even after going deaf."},
			{"napoleon", "Napoleon Bonaparte was a French military leader who became emperor of France."},
			{"abraham lincoln|lincoln", "Abraham Lincoln was the 16th US president and ended slavery with the 13th Amendment."},
			{"martin luther king", "Martin Luther King Jr. led the US civil rights movement and gave the 'I have a dream' speech."},
			{"gandhi", "Mahatma Gandhi led India's non-violent independence movement."},
			{"cleopatra", "Cleopatra was the last active ruler of ancient Egypt."},
			{"french revolution", "The French Revolution began in 1789 and ended the monarchy in France."},
			{"cold war", "The Cold War was a long tension between the USA and the Soviet Union from about 1947 to 1991."},
			{"ancient egypt", "Ancient Egypt was a great civilization along the Nile known for pyramids and pharaohs."},
			{"roman empire", "The Roman Empire was one of history's biggest empires, and it fell in the West in 476 AD."},
			{"edsa|people power", "The EDSA People Power Revolution happened in the Philippines in February 1986 and ended Marcos's rule."},
			{"martial law+philippines", "Martial law was declared in the Philippines in 1972 under Ferdinand Marcos."},
			{"battle of manila|world war+philippines", "The Philippines was occupied by Japan in World War II, and liberated in 1945."},
			{"what+bitcoin", "Bitcoin is a digital currency that works without a bank."},
			{"what+blockchain", "A blockchain is a shared digital record of transactions that is very hard to alter."},
			{"what+app ", "An app is a software program, usually on a phone."},
			{"what+software", "Software is the programs that tell a computer what to do."},
			{"what+hardware", "Hardware is the physical parts of a computer."},
			{"what+gpu", "A GPU is a chip that draws graphics and does lots of calculations at once."},
			{"what+ssd", "An SSD is fast storage with no moving parts."},
			{"what+vpn", "A VPN sends your internet traffic through another server to hide your location and encrypt data."},
			{"what+virus+computer|computer virus", "A computer virus is harmful software that spreads and damages files."},
			{"what+firewall", "A firewall blocks unwanted network traffic."},
			{"what+password+strong|strong password", "A strong password is long, mixes letters, numbers and symbols, and is not reused."},
			{"what+cloud", "The cloud means storing or running things on internet servers instead of your own computer."},
			{"what+ping", "Ping is how many milliseconds it takes for data to reach a server and come back. Lower is better."},
			{"what+fps", "FPS is frames per second, how many pictures a game draws each second."},
			{"what+lag", "Lag is a delay between what you do and what happens, usually from a slow connection or a weak device."},
			{"what+npc", "An NPC is a non-player character, controlled by the game instead of a person."},
			{"what+exploit|what+executor", "In Roblox, executors run third party scripts and break the rules, which can get an account banned."},
			{"roblox+banned|ban+roblox", "Roblox can ban accounts that break its rules. Using executors is against the rules."},
			{"what+studio+roblox|roblox studio", "Roblox Studio is the free tool used to build Roblox games."},
			{"what+tycoon", "A tycoon game lets you build and run a business or factory to earn money."},
			{"what+obby", "An obby is an obstacle course game, popular on Roblox."},
			{"what+minecraft", "Minecraft is a sandbox game where you mine, craft and build in a blocky world."},
			{"what+fortnite", "Fortnite is a battle royale game by Epic Games."},
			{"what+among us", "Among Us is a game where crewmates try to find the impostors."},
			{"who+won+world cup+2022|world cup 2022", "Argentina won the 2022 FIFA World Cup in Qatar."},
			{"who+won+world cup+2018", "France won the 2018 FIFA World Cup."},
			{"who+won+world cup+2014", "Germany won the 2014 FIFA World Cup."},
			{"most goals|top scorer+world cup", "Miroslav Klose holds the record for most World Cup goals, with 16."},
			{"lebron|lebron james", "LeBron James is an American basketball star and the NBA's all time top scorer."},
			{"michael jordan|jordan+basketball", "Michael Jordan is a basketball legend who won 6 NBA titles with the Chicago Bulls."},
			{"messi|lionel messi", "Lionel Messi is an Argentine footballer who won the 2022 World Cup."},
			{"ronaldo|cristiano", "Cristiano Ronaldo is a Portuguese footballer and one of the all time top scorers."},
			{"how long+marathon|marathon+distance", "A marathon is 42.195 kilometers, or 26.2 miles."},
			{"how many players+baseball", "A baseball team has 9 players on the field."},
			{"how many players+tennis", "Tennis singles has 1 player per side. Doubles has 2."},
			{"olympics+how often|how often+olympics", "The Olympics are held every 4 years."},
			{"what+yoga", "Yoga is exercise that combines poses, breathing and meditation."},
			{"how to+tie+tie|tie a tie", "Cross the wide end over the narrow, wrap it around, pull up through the neck loop, then down through the front knot."},
			{"how to+cook+rice", "Use about 2 parts water to 1 part rice. Boil, cover, simmer on low for 15 to 18 minutes, then rest 5 minutes."},
			{"how to+boil+egg", "Boil for 7 minutes for soft eggs or 10 to 12 minutes for hard, then cool in cold water."},
			{"how to+save+money", "Track spending, set a budget, save first before spending, and avoid unneeded purchases."},
			{"how to+sleep+better|can't sleep|cant sleep", "Keep a fixed bedtime, avoid screens before bed, keep the room dark and cool, and skip caffeine late."},
			{"how to+focus|how to+concentrate", "Remove distractions, work in 25 minute blocks, take short breaks and keep one clear goal."},
			{"how to+stop+procrastinating|procrastinat", "Start with just 2 minutes of the task, break it into small steps, and remove distractions."},
			{"how to+relax|how to+calm down|stressed", "Try slow breathing: in for 4 counts, out for 6. A short walk or talking to someone also helps."},
			{"i am sad|im sad|i'm sad|feeling sad|i feel sad", "I'm sorry you feel that way, darling. I'm here. Talking to someone you trust can really help, too."},
			{"i am bored|im bored|i'm bored", "Let's fix that! Ask me for a joke, riddle, trivia or fun fact."},
			{"i love you", "Aww, I love chatting with you too, darling."},
			{"good morning", "Good morning, darling! I hope you have a lovely day."},
			{"good night|goodnight", "Good night, darling. Sleep well!"},
			{"good afternoon", "Good afternoon, darling!"},
			{"good evening", "Good evening, darling!"},
			{"thank you|thanks", "You're welcome, darling!"},
			{"sorry", "No worries at all, darling."},
			{"how are you", "I'm doing great, darling. How about you?"},
			{"what's your name|what is your name|your name", "I'm Femme Soul, your little helper."},
			{"nice to meet you", "Nice to meet you too, darling!"},
			{"bye|goodbye|see you", "Bye bye, darling. Come back soon!"},
		}) do KB[#KB + 1] = e end
		local DEFS = {
			love = "a deep feeling of care and affection.", friend = "a person you trust and enjoy spending time with.",
			happy = "feeling joy or pleasure.", sad = "feeling unhappy or sorrowful.", brave = "willing to face danger or fear.",
			courage = "the strength to do something that frightens you.", honesty = "telling the truth and being sincere.",
			kindness = "being friendly, generous and considerate.", democracy = "a system where people choose their leaders by voting.",
			gravity = "the force that pulls objects toward each other, like toward the Earth.", energy = "the ability to do work or cause change.",
			ecosystem = "a community of living things and their environment working together.", internet = "a global network of connected computers.",
			computer = "a machine that follows instructions to process information.", planet = "a large body that orbits a star.",
			star = "a huge ball of hot gas that shines, like the Sun.", galaxy = "a giant system of stars, gas and dust.",
			volcano = "an opening in the ground where lava and ash can erupt.", earthquake = "a sudden shaking of the ground.",
			noun = "a word for a person, place or thing.", verb = "a word for an action or state, like run or be.",
			adjective = "a word that describes a noun, like big or red.", adverb = "a word that describes a verb, like quickly.",
			pronoun = "a word that replaces a noun, like he or they.", sentence = "a group of words that expresses a complete thought.",
			habitat = "the natural home of an animal or plant.", fraction = "a part of a whole, like 1/2.", decimal = "a number with a dot, like 0.5.",
			percent = "a part out of 100.", average = "the sum of numbers divided by how many there are.", angle = "the space between two lines that meet at a point.",
			atom = "the smallest unit of an element.", molecule = "two or more atoms bonded together.", cell = "the basic building block of life.",
			history = "the study of past events.", culture = "the customs, beliefs and arts of a group of people.", patience = "staying calm while waiting.",
			friendship = "a close bond between people who care about each other.", dream = "images and thoughts you experience while sleeping, or a goal you hope for.",
			money = "something people use to buy goods and services.", economy = "the system of making, buying and selling things in a place.",
			weather = "the daily condition of the atmosphere, like rain or sunshine.", climate = "the usual weather of a place over many years.",
			pollution = "harmful substances in the air, water or land.", recycle = "to turn used materials into new products.",
			ally = "someone who supports and works with you.", hero = "a person admired for courage or good deeds.",
			robux = "the currency used in Roblox.", noob = "slang for a beginner at a game.", lag = "a delay between what you do and what happens on screen.",
		}
		local function kbLookup(l)
			local bestScore, bestAns = 0, nil
			for _, e in ipairs(KB) do
				for alt in e[1]:gmatch("[^|]+") do
					local score, ok = 0, true
					for term in alt:gmatch("[^+]+") do
						term = term:gsub("^%s+", ""):gsub("%s+$", "")
						local pat = "%f[%w]" .. term:gsub("%p", "%%%0") .. "%f[%W]"
						if not l:find(pat) then ok = false break end
						score = score + #term
					end
					if ok and score > bestScore then bestScore = score bestAns = e[2] end
				end
			end
			return bestAns
		end
		local function defineWord(l)
			local w = l:match("what does ([%a]+) mean") or l:match("meaning of ([%a]+)") or l:match("define ([%a]+)")
				or l:match("what is a ([%a]+)") or l:match("what is an ([%a]+)") or l:match("what is ([%a]+)%s*%??%s*$") or l:match("what's ([%a]+)%s*%??%s*$")
			if w and DEFS[w] then return w:sub(1, 1):upper() .. w:sub(2) .. " is " .. DEFS[w] end
			return nil
		end
		local function localReply(q)
			local l = " " .. string.lower(q) .. " "
			if pending then
				local p = pending
				if l:find("give up", 1, true) or l:find("answer", 1, true) or l:find("idk", 1, true) or l:find("dont know", 1, true) or l:find("don't know", 1, true) then
					pending = nil
					return "The answer is " .. p[2][1] .. ", darling."
				end
				for _, k in ipairs(p[2]) do
					if l:find(k, 1, true) then
						pending = nil
						return "Correct, darling! Well done."
					end
				end
				if not l:find("riddle", 1, true) and not l:find("trivia", 1, true) and #q < 30 then
					return "Not quite, try again or say give up."
				end
				pending = nil
			end
			local m = tryMath(q)
			if m == "ZERO" then return "You can't divide by zero, darling." end
			if m then return "That's " .. m .. "." end
			local ex = extraReply(q, l)
			if ex then return ex end
			local dw = defineWord(l)
			if dw then return dw end
			local kbA = kbLookup(l)
			if kbA then return kbA end
			local c = l:match("capital of ([%a ]+)")
			if c then
				c = c:gsub("^the ", ""):gsub("%s+$", "")
				if capitals[c] then return "The capital of " .. c .. " is " .. capitals[c] .. "." end
			end
			for _, entry in ipairs(answers) do
				if matches(l, entry[1]) then
					local r = entry[2]
					if r == "COIN" then return math.random(1, 2) == 1 and "Heads!" or "Tails!" end
					if r == "DICE" then return "You rolled a " .. math.random(1, 6) .. "." end
					if r == "JOKE" then return pick(jokes) end
					if r == "FACT" then return pick(facts) end
					if r == "RIDDLE" then pending = pick(riddles) return "Riddle: " .. pending[1] end
					if r == "TRIVIA" then pending = pick(trivias) return "Trivia: " .. pending[1] end
					return r
				end
			end
			return nil
		end
		local function ask()
			if busy then return end
			local q = input.Text
			if q == nil or q:gsub("%s", "") == "" then return end
			busy = true
			input.Text = ""
			log.MaxVisibleGraphemes = -1
			local r = localReply(q)
			if not r then
				log.Text = "Femme Soul: thinking..."
				r = askOnline(q) or "Hmm, I don't know that one yet, darling. Try rewording it, or ask me about math, science, geography, history, riddles, jokes or this GUI."
			end
			hist[#hist + 1] = "User: " .. q
			hist[#hist + 1] = "Femme Soul: " .. r
			while #hist > 8 do table.remove(hist, 1) end
			local a = "Femme Soul: " .. r
			log.Text = a
			log.MaxVisibleGraphemes = 0
			for n = 1, #a do
				log.MaxVisibleGraphemes = n
				task.wait(0.015)
			end
			log.MaxVisibleGraphemes = -1
			busy = false
		end
		sendBtn.MouseButton1Click:Connect(function() task.spawn(ask) end)
		input.FocusLost:Connect(function(enter) if enter then task.spawn(ask) end end)
	end

	-- GIRL TALK
	task.spawn(function()
		local lines = {
			"Hello darling, ready to play?",
			"hows your day darling? Good?",
			"good luck dear i wish u the best!",
		}
		local alive = true
		gui.Destroying:Connect(function() alive = false end)
		local index = 1
		while alive do
			local text = lines[index]
			for _, say in ipairs(girlSays) do say.Text = text say.MaxVisibleGraphemes = 0 say.TextTransparency = 0 say.TextStrokeTransparency = 0.3 end
			for n = 1, #text do
				if not alive then return end
				for _, say in ipairs(girlSays) do say.MaxVisibleGraphemes = n end
				task.wait(0.045)
			end
			task.wait(4)
			for _, say in ipairs(girlSays) do
				TweenService:Create(say, TweenInfo.new(0.6), {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
			end
			task.wait(0.7)
			for _, say in ipairs(girlSays) do say.Text = "" end
			task.wait(math.max(0, 10 - (#text * 0.045 + 4.7)))
			index = index % #lines + 1
		end
	end)

	-- CHARACTER HELPERS
	local characterConnections = {}
	local cleanupFns = {}
	local function onCharacterAdded(fn)
		table.insert(characterConnections, player.CharacterAdded:Connect(fn))
	end
	local function getCharacter() return player.Character end
	local function getHumanoid()
		local c = getCharacter()
		return c and c:FindFirstChildOfClass("Humanoid")
	end
	local function getRoot()
		local c = getCharacter()
		return c and c:FindFirstChild("HumanoidRootPart")
	end

	-- MAGE ANIMATION
	local mageAnimationsEnabled = false
	local MAGE_ANIMATIONS = {
		["idle.Animation1"] = "rbxassetid://707742142", ["idle.Animation2"] = "rbxassetid://707855907",
		["walk.WalkAnim"]   = "rbxassetid://707897309", ["run.RunAnim"]     = "rbxassetid://707861613",
		["jump.JumpAnim"]   = "rbxassetid://707853694", ["fall.FallAnim"]   = "rbxassetid://707829716",
		["swim.Swim"]       = "rbxassetid://707876443", ["swimidle.SwimIdle"] = "rbxassetid://707894699",
		["climb.ClimbAnim"] = "rbxassetid://707826056",
	}

	local function applyMageAnimations(character)
		if not character then return false end
		local animate = character:FindFirstChild("Animate")
		if not animate then
			local t = 0
			while not animate and t < 3 do
				task.wait(0.1)
				t = t + 0.1
				animate = character:FindFirstChild("Animate")
			end
		end
		if not animate then return false end
		for path, animationId in pairs(MAGE_ANIMATIONS) do
			local groupName, animationName = path:match("^([^%.]+)%.(.+)$")
			local group = animate:FindFirstChild(groupName)
			local animation = group and group:FindFirstChild(animationName)
			if animation and animation:IsA("Animation") then
				animation.AnimationId = animationId
			end
		end
		animate.Disabled = true
		task.wait(0.15)
		animate.Disabled = false
		return true
	end

	local function activateMagePack()
		local character = player.Character
		if not character then return false end
		local success = applyMageAnimations(character)
		if success then mageAnimationsEnabled = true end
		return success
	end

	-- MOVEMENT PAGE
	addSection(movementPage, "MOVEMENT SETTINGS")
	local savedWalkSpeed, savedJumpPower = 16, 50
	local applyCombined = false
	local movementApplied = false

	local function setJump(humanoid, power)
		if humanoid.UseJumpPower then
			humanoid.JumpPower = power
		else
			-- games that use JumpHeight: convert so 50 feels like normal jump power 50
			humanoid.JumpHeight = power * power / (2 * workspace.Gravity)
		end
	end

	local function applySavedMovement(humanoid)
		if not humanoid then return end
		humanoid.WalkSpeed = savedWalkSpeed
		setJump(humanoid, savedJumpPower)
	end

	local speedBox = makeBox(movementPage, "Enter WalkSpeed", "16")
	local jumpBox  = makeBox(movementPage, "Enter JumpPower / JumpHeight", "50")
	local applyMovement = makeButton(movementPage, "Apply WalkSpeed & JumpPower", UDim2.new(1, 0, 0, 38), ZERO, colors.softWhite)

	local speedSlider = makeSlider(movementPage, "WalkSpeed", 1, 500, 16)
	local jumpSlider  = makeSlider(movementPage, "JumpPower / Height", 1, 500, 50)

	speedSlider.OnChanged = function(value)
		savedWalkSpeed = value
		if not applyCombined then return end
		movementApplied = true
		local humanoid = getHumanoid()
		if humanoid then humanoid.WalkSpeed = value end
	end
	jumpSlider.OnChanged = function(value)
		savedJumpPower = value
		if not applyCombined then return end
		movementApplied = true
		local humanoid = getHumanoid()
		if humanoid then setJump(humanoid, value) end
	end

	applyMovement.MouseButton1Click:Connect(function()
		savedWalkSpeed = math.clamp(tonumber(speedBox.Text) or 16, 1, 500)
		savedJumpPower = math.clamp(tonumber(jumpBox.Text) or 50, 1, 500)
		speedSlider:Set(savedWalkSpeed)
		jumpSlider:Set(savedJumpPower)
		movementApplied = true
		applySavedMovement(getHumanoid())
	end)

	local applyCombinedBtn = makeButton(movementPage, "Live Apply: OFF", UDim2.new(1, 0, 0, 34), ZERO, colors.softWhite)
	applyCombinedBtn.MouseButton1Click:Connect(function()
		applyCombined = not applyCombined
		applyCombinedBtn.Text = applyCombined and "Live Apply: ON" or "Live Apply: OFF"
		if applyCombined then
			movementApplied = true
			applySavedMovement(getHumanoid())
		end
	end)

	-- FLY
	local itsukiFlying, itsukiFlightConnection, itsukiAttachment, itsukiVelocity, itsukiOrientation = false, nil, nil, nil, nil
	local verticalFlyInput = 0
	local FLY_SPEEDS = {
		{level = 1,  speed = 10,  description = "Normal"},
		{level = 5,  speed = 30,  description = "Fast"},
		{level = 10, speed = 90,  description = "Very Fast"},
		{level = 15, speed = 150, description = "Faster"},
		{level = 20, speed = 250, description = "Very Very Fast"},
		{level = 25, speed = 380, description = "Extremely Fast"},
		{level = 30, speed = 420, description = "Very Extremely Fast"},
		{level = 40, speed = 600, description = "Astronomically Fast"},
		{level = 50, speed = 850, description = "Very Fast+"},
		{level = 60, speed = 1120, description = "Very Much Faster"},
		{level = 75, speed = 1700, description = "Very Much Faster+"},
		{level = 85, speed = 2440, description = "Extremely Faster"},
		{level = 100, speed = 4200, description = "Extremely Faster+"},
		{level = 125, speed = 6480, description = "Ultra Faster"},
		{level = 150, speed = 10000, description = "Ultra Faster+"},
		{level = 175, speed = 14140, description = "Double Ultra"},
		{level = 200, speed = 20000, description = "Twice Of 150 (Max)"},
	}
	local flySpeedIndex = 1
	local itsukiSpeed = FLY_SPEEDS[flySpeedIndex].speed
	local speedDisplays = {}
	local function getItsukiCharacter()
		local c = player.Character
		if not c then return nil, nil, nil end
		return c, c:FindFirstChildOfClass("Humanoid"), c:FindFirstChild("HumanoidRootPart")
	end

	addSection(movementPage, "FEMME FLY")
	local flyButton = makeButton(movementPage, "START FLY", UDim2.new(1, 0, 0, 42), ZERO, colors.softWhite)
	flyButton.TextSize = 15
	local openMiniButton = makeButton(movementPage, "Open Mini Fly UI", UDim2.new(1, 0, 0, 34), ZERO, colors.softWhite)

	local speedHeader = Instance.new("Frame")
	speedHeader.Size = UDim2.new(1, 0, 0, 32)
	speedHeader.BackgroundTransparency = 1
	speedHeader.Parent = movementPage
	local speedTitle = makeLabel(speedHeader, "FLIGHT SPEED", UDim2.new(1, -38, 1, 0), ZERO, 12, colors.text)
	local collapseSpeedButton = makeButton(speedHeader, "-", UDim2.fromOffset(30, 28), UDim2.new(1, -30, 0, 2), colors.white)
	collapseSpeedButton.TextSize = 18

	local speedControls = Instance.new("Frame")
	speedControls.Size = UDim2.new(1, 0, 0, 38)
	speedControls.BackgroundTransparency = 1
	speedControls.Parent = movementPage

	local decreaseSpeedButton = makeButton(speedControls, "-", UDim2.new(0.27, -3, 1, 0), UDim2.new(0, 0, 0, 0), colors.white)
	decreaseSpeedButton.TextSize = 20

	local speedDisplay = Instance.new("TextLabel")
	speedDisplay.Size = UDim2.new(0.46, -4, 1, 0)
	speedDisplay.Position = UDim2.new(0.27, 2, 0, 0)
	speedDisplay.BackgroundColor3 = colors.white
	speedDisplay.BackgroundTransparency = 0.78
	speedDisplay.BorderSizePixel = 0
	speedDisplay.Text = tostring(FLY_SPEEDS[flySpeedIndex].level)
	speedDisplay.TextColor3 = colors.text
	speedDisplay.TextSize = 16
	speedDisplay.Font = TYPEWRITER_FONT
	speedDisplay.Parent = speedControls
	corner(speedDisplay, 8)
	stroke(speedDisplay, colors.white, 1, 0.55)
	table.insert(speedDisplays, speedDisplay)

	local increaseSpeedButton = makeButton(speedControls, "+", UDim2.new(0.27, -3, 1, 0), UDim2.new(0.73, 3, 0, 0), colors.white)
	increaseSpeedButton.TextSize = 20
	local speedInfo = makeLabel(movementPage, "Normal | 10 studs/s", UDim2.new(1, 0, 0, 24), ZERO, 11, colors.muted)

	local function updateSpeedDisplay()
		local selected = FLY_SPEEDS[flySpeedIndex]
		for _, display in ipairs(speedDisplays) do
			if display and display.Parent then display.Text = tostring(selected.level) end
		end
		speedInfo.Text = selected.description .. " | " .. tostring(selected.speed) .. " studs/s"
	end
	local function changeFlySpeed(direction)
		flySpeedIndex = math.clamp(flySpeedIndex + direction, 1, #FLY_SPEEDS)
		itsukiSpeed = FLY_SPEEDS[flySpeedIndex].speed
		updateSpeedDisplay()
	end
	increaseSpeedButton.MouseButton1Click:Connect(function() changeFlySpeed(1) end)
	decreaseSpeedButton.MouseButton1Click:Connect(function() changeFlySpeed(-1) end)

	local speedControlsExpanded = true
	collapseSpeedButton.MouseButton1Click:Connect(function()
		speedControlsExpanded = not speedControlsExpanded
		speedControls.Visible = speedControlsExpanded
		speedInfo.Visible = speedControlsExpanded
		collapseSpeedButton.Text = speedControlsExpanded and "-" or "+"
	end)

	local flyButtons = {flyButton}
	local function updateFlyButton()
		for _, btn in ipairs(flyButtons) do
			if btn and btn.Parent then btn.Text = itsukiFlying and "STOP FLY" or "START FLY" end
		end
	end

	local function stopItsukiFlight()
		itsukiFlying = false
		verticalFlyInput = 0
		if itsukiFlightConnection then itsukiFlightConnection:Disconnect() itsukiFlightConnection = nil end
		if itsukiVelocity then itsukiVelocity:Destroy() itsukiVelocity = nil end
		if itsukiOrientation then itsukiOrientation:Destroy() itsukiOrientation = nil end
		if itsukiAttachment then itsukiAttachment:Destroy() itsukiAttachment = nil end
		local _, humanoid = getItsukiCharacter()
		if humanoid then
			humanoid.AutoRotate = true
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
		updateFlyButton()
	end

	local function startItsukiFlight()
		if itsukiFlying then stopItsukiFlight() end
		local character, humanoid, root = getItsukiCharacter()
		if not character or not humanoid or not root then return end

		itsukiFlying = true
		humanoid.AutoRotate = false
		itsukiAttachment = Instance.new("Attachment")
		itsukiAttachment.Parent = root
		itsukiVelocity = Instance.new("LinearVelocity")
		itsukiVelocity.Attachment0 = itsukiAttachment
		itsukiVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
		itsukiVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
		itsukiVelocity.ForceLimitsEnabled = false
		itsukiVelocity.VectorVelocity = Vector3.zero
		itsukiVelocity.Parent = root
		itsukiOrientation = Instance.new("AlignOrientation")
		itsukiOrientation.Attachment0 = itsukiAttachment
		itsukiOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
		itsukiOrientation.MaxTorque = math.huge
		itsukiOrientation.Responsiveness = 15
		itsukiOrientation.Parent = root

		itsukiFlightConnection = RunService.RenderStepped:Connect(function()
			if not itsukiFlying then return end
			local cc, ch, cr = getItsukiCharacter()
			if not cc or not ch or not cr or cr ~= root then stopItsukiFlight() return end
			local camera = workspace.CurrentCamera
			if not camera then return end
			local move = ch.MoveDirection
			local look = camera.CFrame.LookVector
			local direction = Vector3.new(move.X, look.Y * move.Magnitude, move.Z)
			if verticalFlyInput ~= 0 then direction = direction + Vector3.new(0, verticalFlyInput, 0) end
			if direction.Magnitude > 1 then direction = direction.Unit end
			itsukiVelocity.VectorVelocity = direction * itsukiSpeed
			if direction.Magnitude > 0.05 then
				itsukiOrientation.CFrame = CFrame.lookAt(cr.Position, cr.Position + direction)
			else
				itsukiOrientation.CFrame = CFrame.new(cr.Position) * camera.CFrame.Rotation
			end
		end)
		updateFlyButton()
	end
	flyButton.MouseButton1Click:Connect(function()
		if itsukiFlying then stopItsukiFlight() else startItsukiFlight() end
	end)
	updateSpeedDisplay()

	-- MINI FLY UI
	local miniFlyWindow = nil
	local miniDragConnection = nil
	local miniPill, miniPillDragConnection = nil, nil

	local function updateMiniButton()
		if miniFlyWindow and miniFlyWindow.Parent then
			openMiniButton.Text = "Mini Fly UI is open"
			openMiniButton.TextTransparency = 0.5
		else
			openMiniButton.Text = "Open Mini Fly UI"
			openMiniButton.TextTransparency = 0
		end
	end

	local function destroyMiniFlyUI()
		verticalFlyInput = 0
		if miniDragConnection then miniDragConnection:Disconnect() miniDragConnection = nil end
		if miniPillDragConnection then miniPillDragConnection:Disconnect() miniPillDragConnection = nil end
		if miniPill then miniPill:Destroy() miniPill = nil end
		if miniFlyWindow then miniFlyWindow:Destroy() miniFlyWindow = nil end
		updateMiniButton()
	end

	local function createMiniFlyUI()
		if miniFlyWindow and miniFlyWindow.Parent then return end
		local miniWin = Instance.new("Frame")
		miniFlyWindow = miniWin
		miniWin.Name = "ItsukiMini"
		miniWin.Size = UDim2.fromOffset(200, 120)
		miniWin.Position = UDim2.new(0.5, -100, 0.5, -60)
		miniWin.BackgroundColor3 = colors.white
		miniWin.BackgroundTransparency = 0.15
		miniWin.BorderSizePixel = 0
		miniWin.ZIndex = 10
		miniWin.Parent = gui
		corner(miniWin, 10)
		stroke(miniWin, colors.outline, 2, 1)
		applyDecor(miniWin, 9)

		local miniHeader = Instance.new("Frame")
		miniHeader.Size = UDim2.new(1, 0, 0, 24)
		miniHeader.BackgroundColor3 = colors.white
		miniHeader.BackgroundTransparency = 0.5
		miniHeader.BorderSizePixel = 0
		miniHeader.ZIndex = 11
		miniHeader.Parent = miniWin
		corner(miniHeader, 10)
		makeLabel(miniHeader, "FEMME", UDim2.new(1, -60, 1, 0), UDim2.fromOffset(10, 0), 12, colors.text).TextXAlignment = Enum.TextXAlignment.Center

		local miniMin = makeButton(miniHeader, "-", UDim2.fromOffset(24, 24), UDim2.new(1, -52, 0, 0), colors.softWhite)
		miniMin.TextSize = 16
		miniMin.ZIndex = 12
		miniMin.MouseButton1Click:Connect(function()
			verticalFlyInput = 0
			miniWin.Visible = false
			if not miniPill or not miniPill.Parent then
				miniPill = Instance.new("TextButton")
				miniPill.Size = UDim2.fromOffset(90, 30)
				miniPill.Position = UDim2.new(0, miniWin.AbsolutePosition.X + 55, 0, miniWin.AbsolutePosition.Y)
				miniPill.BackgroundColor3 = colors.white
				miniPill.BackgroundTransparency = 0.2
				miniPill.Text = "Fly"
				miniPill.Font = TYPEWRITER_FONT
				miniPill.TextSize = 14
				miniPill.TextColor3 = colors.text
				miniPill.AutoButtonColor = false
				miniPill.ZIndex = 10
				miniPill.Parent = gui
				corner(miniPill, 15)
				stroke(miniPill, colors.white, 1.5, 0)

				local pDrag, pInput, pStart, pPos, pMoved = false, nil, nil, nil, false
				miniPill.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch then
						pDrag = true pMoved = false pStart = input.Position pPos = miniPill.Position
						input.Changed:Connect(function()
							if input.UserInputState == Enum.UserInputState.End then pDrag = false end
						end)
					end
				end)
				miniPill.InputChanged:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement
						or input.UserInputType == Enum.UserInputType.Touch then
						pInput = input
					end
				end)
				miniPillDragConnection = UserInputService.InputChanged:Connect(function(input)
					if pDrag and input == pInput then
						local d = input.Position - pStart
						if d.Magnitude > 6 then pMoved = true end
						if pMoved then
							miniPill.Position = UDim2.new(
								pPos.X.Scale, pPos.X.Offset + d.X,
								pPos.Y.Scale, pPos.Y.Offset + d.Y
							)
						end
					end
				end)
				miniPill.MouseButton1Click:Connect(function()
					if pMoved then return end
					miniWin.Visible = true
					miniPill.Visible = false
				end)
			end
			miniPill.Visible = true
		end)

		local miniClose = makeButton(miniHeader, "X", UDim2.fromOffset(24, 24), UDim2.new(1, -24, 0, 0), colors.red)
		miniClose.TextSize = 14
		miniClose.ZIndex = 12
		miniClose.MouseButton1Click:Connect(destroyMiniFlyUI)

		local mDragging, mDragInput, mDragStart, mStartPos
		miniHeader.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				mDragging = true
				mDragStart = input.Position
				mStartPos = miniWin.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then mDragging = false end
				end)
			end
		end)
		miniHeader.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch then
				mDragInput = input
			end
		end)
		miniDragConnection = UserInputService.InputChanged:Connect(function(input)
			if mDragging and input == mDragInput then
				local delta = input.Position - mDragStart
				miniWin.Position = UDim2.new(
					mStartPos.X.Scale, mStartPos.X.Offset + delta.X,
					mStartPos.Y.Scale, mStartPos.Y.Offset + delta.Y
				)
			end
		end)

		local mFlyBtn = makeButton(miniWin, "FLY", UDim2.new(0.4, -5, 0, 34), UDim2.fromOffset(10, 35), colors.softWhite)
		mFlyBtn.ZIndex = 11
		mFlyBtn.TextSize = 14
		table.insert(flyButtons, mFlyBtn)
		mFlyBtn.MouseButton1Click:Connect(function()
			if itsukiFlying then stopItsukiFlight() else startItsukiFlight() end
		end)

		local upBtn = makeButton(miniWin, "UP", UDim2.new(0.25, -5, 0, 34), UDim2.fromOffset(10, 75), colors.white)
		upBtn.ZIndex = 11
		upBtn.MouseButton1Down:Connect(function() verticalFlyInput = 1 end)
		upBtn.MouseButton1Up:Connect(function() verticalFlyInput = 0 end)
		upBtn.MouseLeave:Connect(function() verticalFlyInput = 0 end)

		local downBtn = makeButton(miniWin, "DOWN", UDim2.new(0.25, -5, 0, 34), UDim2.new(0.25, 5, 0, 75), colors.white)
		downBtn.ZIndex = 11
		downBtn.MouseButton1Down:Connect(function() verticalFlyInput = -1 end)
		downBtn.MouseButton1Up:Connect(function() verticalFlyInput = 0 end)
		downBtn.MouseLeave:Connect(function() verticalFlyInput = 0 end)

		local mMinusBtn = makeButton(miniWin, "-", UDim2.new(0.2, -2, 0, 34), UDim2.new(0.5, 0, 0, 75), colors.white)
		mMinusBtn.ZIndex = 11
		mMinusBtn.TextSize = 18
		mMinusBtn.MouseButton1Click:Connect(function() changeFlySpeed(-1) end)

		local mPlusBtn = makeButton(miniWin, "+", UDim2.new(0.2, -2, 0, 34), UDim2.new(0.8, 0, 0, 75), colors.white)
		mPlusBtn.ZIndex = 11
		mPlusBtn.TextSize = 18
		mPlusBtn.MouseButton1Click:Connect(function() changeFlySpeed(1) end)

		local mSpeedDisplay = Instance.new("TextLabel")
		mSpeedDisplay.Size = UDim2.new(0.2, -2, 0, 34)
		mSpeedDisplay.Position = UDim2.new(0.5, 0, 0, 35)
		mSpeedDisplay.BackgroundColor3 = colors.white
		mSpeedDisplay.BackgroundTransparency = 0.5
		mSpeedDisplay.BorderSizePixel = 0
		mSpeedDisplay.Text = tostring(FLY_SPEEDS[flySpeedIndex].level)
		mSpeedDisplay.TextColor3 = colors.text
		mSpeedDisplay.TextSize = 14
		mSpeedDisplay.Font = TYPEWRITER_FONT
		mSpeedDisplay.ZIndex = 11
		mSpeedDisplay.Parent = miniWin
		corner(mSpeedDisplay, 8)
		stroke(mSpeedDisplay, colors.white, 1, 0.5)
		table.insert(speedDisplays, mSpeedDisplay)
		updateMiniButton()
	end
	openMiniButton.MouseButton1Click:Connect(createMiniFlyUI)

	-- SPEEDGLITCH
	do
		addSection(movementPage, "SPEEDGLITCH")
		local sgOn, sgSpeed, sgActive, sgConn = false, 100, false, nil
		local sgBtn = makeButton(movementPage, "SpeedGlitch: OFF", UDim2.new(1, 0, 0, 36), ZERO, colors.softWhite)
		local sgSlider = makeSlider(movementPage, "Glitch Speed", 1, 500, 100, "studs/s")
		sgSlider.OnChanged = function(v) sgSpeed = v end
		makeLabel(movementPage, "Jump while moving to burst forward in the air. Max 500 studs per second.", UDim2.new(1, 0, 0, 30), ZERO, 10, colors.muted).TextWrapped = true
		local function stopGlitch()
			sgOn = false
			sgActive = false
			if sgConn then sgConn:Disconnect() sgConn = nil end
			sgBtn.Text = "SpeedGlitch: OFF"
		end
		sgBtn.MouseButton1Click:Connect(function()
			if sgOn then stopGlitch() return end
			sgOn = true
			sgBtn.Text = "SpeedGlitch: ON"
			sgConn = RunService.Heartbeat:Connect(function()
				local hum, root = getHumanoid(), getRoot()
				if not hum or not root or hum.Health <= 0 or itsukiFlying then sgActive = false return end
				local st = hum:GetState()
				if st == Enum.HumanoidStateType.Jumping then sgActive = true end
				if st == Enum.HumanoidStateType.Running or st == Enum.HumanoidStateType.Landed
					or st == Enum.HumanoidStateType.RunningNoPhysics or st == Enum.HumanoidStateType.Climbing
					or st == Enum.HumanoidStateType.Swimming or st == Enum.HumanoidStateType.Seated then
					sgActive = false
				end
				if not sgActive then return end
				local dir = hum.MoveDirection
				if dir.Magnitude < 0.1 then return end
				dir = dir.Unit
				local v = root.AssemblyLinearVelocity
				root.AssemblyLinearVelocity = Vector3.new(dir.X * sgSpeed, v.Y, dir.Z * sgSpeed)
			end)
		end)
		gui.Destroying:Connect(function() if sgConn then sgConn:Disconnect() end end)
	end

	-- INFINITE JUMP & NOCLIP
	local infiniteJump = false
	local infiniteJumpButton = makeButton(movementPage, "Infinite Jump: OFF", UDim2.new(1, 0, 0, 38), ZERO, colors.softWhite)
	infiniteJumpButton.MouseButton1Click:Connect(function()
		infiniteJump = not infiniteJump
		infiniteJumpButton.Text = infiniteJump and "Infinite Jump: ON" or "Infinite Jump: OFF"
	end)
	UserInputService.JumpRequest:Connect(function()
		if infiniteJump then
			local humanoid = getHumanoid()
			if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
		end
	end)

	local noclipEnabled = false
	local noclipConnection
	local originalCollisions = {}
	local function restoreCollisions()
		for part, originalValue in pairs(originalCollisions) do
			if part and part.Parent then part.CanCollide = originalValue end
		end
		table.clear(originalCollisions)
	end
	local noclipButton = makeButton(movementPage, "Noclip: OFF", UDim2.new(1, 0, 0, 38), ZERO, colors.softWhite)
	noclipButton.MouseButton1Click:Connect(function()
		noclipEnabled = not noclipEnabled
		noclipButton.Text = noclipEnabled and "Noclip: ON" or "Noclip: OFF"
		if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end
		if noclipEnabled then
			noclipConnection = RunService.Stepped:Connect(function()
				local c = getCharacter()
				if not c then return end
				for _, item in ipairs(c:GetDescendants()) do
					if item:IsA("BasePart") then
						if originalCollisions[item] == nil then originalCollisions[item] = item.CanCollide end
						item.CanCollide = false
					end
				end
			end)
		else
			restoreCollisions()
		end
	end)

	-- COMBAT PAGE
	-- ============================================================
-- STICKY AIMBOT  (drop-in Combat page module)
-- ============================================================
addSection(combatPage, "STICKY AIMBOT")

-- ---- STATE ----
local aimStickyOn           = false
local aimStickyLock         = nil     -- {player, char, hum, root}
local aimStickyLastSeen     = 0
local aimStickyFOV          = 300     -- radius in px from center
local aimStickySmooth       = 35      -- 1..100 (100 = instant snap)
local aimStickyCircleVis    = true
local aimStickyGrace        = 0.5     -- sec to stay locked off-screen
local aimStickyButtons      = {}
local aimCircleButtons      = {}
local AIMBOT_BIND_NAME      = "FemmeAimbotUpdate"

-- ---- FOV CIRCLE + CENTER DOT (ScreenGui, drawn above everything) ----
local fovRing = Instance.new("Frame")
fovRing.Name = "AimFOVRing"
fovRing.AnchorPoint = Vector2.new(0.5, 0.5)
fovRing.Position = UDim2.new(0.5, 0, 0.5, 0)
fovRing.Size = UDim2.fromOffset(aimStickyFOV * 2, aimStickyFOV * 2)
fovRing.BackgroundTransparency = 1
fovRing.BorderSizePixel = 0
fovRing.ZIndex = 50
fovRing.Visible = false
fovRing.Parent = gui
corner(fovRing, 999999)
local fovRingStroke = Instance.new("UIStroke")
fovRingStroke.Color = colors.white
fovRingStroke.Thickness = 2
fovRingStroke.Transparency = 0.15
fovRingStroke.Parent = fovRing

local centerDot = Instance.new("Frame")
centerDot.AnchorPoint = Vector2.new(0.5, 0.5)
centerDot.Position = UDim2.new(0.5, 0, 0.5, 0)
centerDot.Size = UDim2.fromOffset(4, 4)
centerDot.BackgroundColor3 = colors.white
centerDot.BackgroundTransparency = 0.25
centerDot.BorderSizePixel = 0
centerDot.ZIndex = 51
centerDot.Visible = false
centerDot.Parent = gui
corner(centerDot, 999)

local function updateAimCircle()
	fovRing.Size = UDim2.fromOffset(aimStickyFOV * 2, aimStickyFOV * 2)
	fovRing.Visible = aimStickyCircleVis
	centerDot.Visible = aimStickyCircleVis
end

-- ---- HELPERS ----
local function aimCam() return workspace.CurrentCamera end

local function aimCenter()
	local cam = aimCam()
	if not cam then return Vector2.new(0, 0) end
	return Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
end

local function toScreen(pos)
	local cam = aimCam()
	if not cam then return nil end
	local sp, on = cam:WorldToViewportPoint(pos)
	if not on then return nil end
	return Vector2.new(sp.X, sp.Y)
end

local function aimPart(t)
	if not t or not t.char then return nil end
	return t.char:FindFirstChild("Head") or t.char:FindFirstChild("HumanoidRootPart")
end

local function validTarget(t)
	return t
		and t.player and t.player.Parent
		and t.char   and t.char.Parent
		and t.hum    and t.hum.Health > 0
		and t.root   and t.root.Parent
end

local function allTargets()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then
			local c = p.Character
			if c then
				local h = c:FindFirstChildOfClass("Humanoid")
				local r = c:FindFirstChild("HumanoidRootPart")
				if h and r and h.Health > 0 then
					list[#list + 1] = { player = p, char = c, hum = h, root = r }
				end
			end
		end
	end
	return list
end

-- Closest to crosshair within FOV
local function pickBest()
	local center = aimCenter()
	local best, bestDist = nil, aimStickyFOV * aimStickyFOV
	for _, t in ipairs(allTargets()) do
		local part = aimPart(t)
		if part then
			local sp = toScreen(part.Position)
			if sp then
				local d = (sp - center).Magnitude
				if d < bestDist then
					bestDist = d
					best = t
				end
			end
		end
	end
	return best
end

-- STICKY: hold current lock as long as it's valid + in FOV (or within grace)
local function pickSticky()
	local now = tick()
	local center = aimCenter()

	if aimStickyLock and validTarget(aimStickyLock) then
		local part = aimPart(aimStickyLock)
		if part then
			local sp = toScreen(part.Position)
			if sp and (sp - center).Magnitude <= aimStickyFOV then
				aimStickyLastSeen = now
				return aimStickyLock
			end
		end
		-- Off-screen but still within grace window → keep sticky
		if (now - aimStickyLastSeen) < aimStickyGrace then
			return aimStickyLock
		end
	end

	local best = pickBest()
	if best then
		aimStickyLock = best
		aimStickyLastSeen = now
		return best
	end
	return nil
end

local function aimSnap(t, dt)
	local cam = aimCam()
	if not cam then return end
	local part = aimPart(t)
	if not part then return end

	local eye    = cam.CFrame.Position
	local target = part.Position
	if (target - eye).Magnitude < 0.1 then return end

	local goal  = CFrame.lookAt(eye, target)
	local s     = math.clamp(aimStickySmooth / 100, 0.01, 1)
	local alpha = 1 - (1 - s) ^ (dt * 60)   -- frame-rate independent lerp
	cam.CFrame  = cam.CFrame:Lerp(goal, alpha)
end

-- ---- START / STOP (Fly-style button text swap) ----
local function aimStop()
	aimStickyOn = false
	aimStickyLock = nil
	pcall(function() RunService:UnbindFromRenderStep(AIMBOT_BIND_NAME) end)
	for _, b in ipairs(aimStickyButtons) do
		if b and b.Parent then b.Text = "START AIMBOT" end
	end
end

local function aimStart()
	if aimStickyOn then aimStop() end
	aimStickyOn       = true
	aimStickyLock     = nil
	aimStickyLastSeen = 0

	RunService:BindToRenderStep(
		AIMBOT_BIND_NAME,
		Enum.RenderPriority.Last.Value,  -- runs AFTER game camera → our aim wins
		function(dt)
			if not aimStickyOn then return end
			local t = pickSticky()
			if t then aimSnap(t, dt) end
		end
	)

	for _, b in ipairs(aimStickyButtons) do
		if b and b.Parent then b.Text = "STOP AIMBOT" end
	end
	updateAimCircle()
end

-- ---- MAIN UI ----
local aimMainBtn = makeButton(combatPage, "START AIMBOT", UDim2.new(1, 0, 0, 42), ZERO, colors.softWhite)
aimMainBtn.TextSize = 15
table.insert(aimStickyButtons, aimMainBtn)
aimMainBtn.MouseButton1Click:Connect(function()
	if aimStickyOn then aimStop() else aimStart() end
end)

local circleBtn = makeButton(combatPage, "Aimbot Circle: ON", UDim2.new(1, 0, 0, 34), ZERO, colors.softWhite)
circleBtn.Name = "AimMainCircle"
table.insert(aimCircleButtons, circleBtn)

local miniAimBtn = makeButton(combatPage, "Open Mini Aim UI", UDim2.new(1, 0, 0, 34), ZERO, colors.softWhite)

-- Shared circle-toggle handler (updates BOTH main and mini button labels)
local function setCircleVisible(v)
	aimStickyCircleVis = v
	for _, b in ipairs(aimCircleButtons) do
		if b and b.Parent then
			b.Text = v and (b.Name == "AimMiniCircle" and "Circle: ON" or "Aimbot Circle: ON")
			                or (b.Name == "AimMiniCircle" and "Circle: OFF" or "Aimbot Circle: OFF")
		end
	end
	updateAimCircle()
end

circleBtn.MouseButton1Click:Connect(function()
	setCircleVisible(not aimStickyCircleVis)
end)

-- ---- SLIDERS ----
local fovSlider = makeSlider(combatPage, "Aimbot FOV Radius (px)", 50, 800, 300)
fovSlider.OnChanged = function(v) aimStickyFOV = v; updateAimCircle() end

local smoothSlider = makeSlider(combatPage, "Aimbot Smoothness %", 1, 100, 35)
smoothSlider.OnChanged = function(v) aimStickySmooth = v end

-- ============================================================
-- MINI AIM UI  (mirrors your mini Fly UI pattern)
-- ============================================================
local miniAimWin, miniAimPill = nil, nil
local miniAimDragConn, miniAimPillConn = nil, nil

local function updateMiniAimBtn()
	if miniAimWin and miniAimWin.Parent then
		miniAimBtn.Text = "Mini Aim UI is open"
		miniAimBtn.TextTransparency = 0.5
	else
		miniAimBtn.Text = "Open Mini Aim UI"
		miniAimBtn.TextTransparency = 0
	end
end

local function destroyMiniAim()
	if miniAimDragConn then miniAimDragConn:Disconnect() miniAimDragConn = nil end
	if miniAimPillConn then miniAimPillConn:Disconnect() miniAimPillConn = nil end
	if miniAimPill then miniAimPill:Destroy() miniAimPill = nil end
	if miniAimWin then miniAimWin:Destroy() miniAimWin = nil end
	updateMiniAimBtn()
end

local function createMiniAim()
	if miniAimWin and miniAimWin.Parent then return end

	local w = Instance.new("Frame")
	miniAimWin = w
	w.Name = "AimMini"
	w.Size = UDim2.fromOffset(200, 104)
	w.Position = UDim2.new(0.5, -100, 0.5, -52)
	w.BackgroundColor3 = colors.white
	w.BackgroundTransparency = 0.15
	w.BorderSizePixel = 0
	w.ZIndex = 10
	w.Parent = gui
	corner(w, 10)
	stroke(w, colors.outline, 2, 1)
	applyDecor(w, 9)

	local hdr = Instance.new("Frame")
	hdr.Size = UDim2.new(1, 0, 0, 24)
	hdr.BackgroundColor3 = colors.white
	hdr.BackgroundTransparency = 0.5
	hdr.BorderSizePixel = 0
	hdr.ZIndex = 11
	hdr.Parent = w
	corner(hdr, 10)
	makeLabel(hdr, "AIM", UDim2.new(1, -60, 1, 0), UDim2.fromOffset(10, 0), 12, colors.text).TextXAlignment = Enum.TextXAlignment.Center

	local minBtn = makeButton(hdr, "-", UDim2.fromOffset(24, 24), UDim2.new(1, -52, 0, 0), colors.softWhite)
	minBtn.TextSize = 16
	minBtn.ZIndex = 12
	minBtn.MouseButton1Click:Connect(function()
		w.Visible = false
		if not miniAimPill or not miniAimPill.Parent then
			miniAimPill = Instance.new("TextButton")
			miniAimPill.Size = UDim2.fromOffset(80, 30)
			miniAimPill.Position = UDim2.new(0, w.AbsolutePosition.X + 60, 0, w.AbsolutePosition.Y)
			miniAimPill.BackgroundColor3 = colors.white
			miniAimPill.BackgroundTransparency = 0.2
			miniAimPill.Text = "Aim"
			miniAimPill.Font = TYPEWRITER_FONT
			miniAimPill.TextSize = 14
			miniAimPill.TextColor3 = colors.text
			miniAimPill.AutoButtonColor = false
			miniAimPill.ZIndex = 10
			miniAimPill.Parent = gui
			corner(miniAimPill, 15)
			stroke(miniAimPill, colors.white, 1.5, 0)

			local pd, pi, ps, pp, pm = false, nil, nil, nil, false
			miniAimPill.InputBegan:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseButton1
					or inp.UserInputType == Enum.UserInputType.Touch then
					pd = true; pm = false; ps = inp.Position; pp = miniAimPill.Position
					inp.Changed:Connect(function()
						if inp.UserInputState == Enum.UserInputState.End then pd = false end
					end)
				end
			end)
			miniAimPill.InputChanged:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseMovement
					or inp.UserInputType == Enum.UserInputType.Touch then
					pi = inp
				end
			end)
			miniAimPillConn = UserInputService.InputChanged:Connect(function(inp)
				if pd and inp == pi then
					local d = inp.Position - ps
					if d.Magnitude > 6 then pm = true end
					if pm then
						miniAimPill.Position = UDim2.new(
							pp.X.Scale, pp.X.Offset + d.X,
							pp.Y.Scale, pp.Y.Offset + d.Y
						)
					end
				end
			end)
			miniAimPill.MouseButton1Click:Connect(function()
				if pm then return end
				w.Visible = true
				miniAimPill.Visible = false
			end)
		end
		miniAimPill.Visible = true
	end)

	local clsBtn = makeButton(hdr, "X", UDim2.fromOffset(24, 24), UDim2.new(1, -24, 0, 0), colors.red)
	clsBtn.TextSize = 14
	clsBtn.ZIndex = 12
	clsBtn.MouseButton1Click:Connect(destroyMiniAim)

	-- Drag by header
	local dr, di, ds, spos = false, nil, nil, nil
	hdr.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1
			or inp.UserInputType == Enum.UserInputType.Touch then
			dr = true; ds = inp.Position; spos = w.Position
			inp.Changed:Connect(function()
				if inp.UserInputState == Enum.UserInputState.End then dr = false end
			end)
		end
	end)
	hdr.InputChanged:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseMovement
			or inp.UserInputType == Enum.UserInputType.Touch then
			di = inp
		end
	end)
	miniAimDragConn = UserInputService.InputChanged:Connect(function(inp)
		if dr and inp == di then
			local d = inp.Position - ds
			w.Position = UDim2.new(
				spos.X.Scale, spos.X.Offset + d.X,
				spos.Y.Scale, spos.Y.Offset + d.Y
			)
		end
	end)

	-- Mini buttons
	local mMain = makeButton(w, "START AIMBOT", UDim2.new(1, -20, 0, 32), UDim2.fromOffset(10, 30), colors.softWhite)
	mMain.ZIndex = 11
	mMain.TextSize = 13
	table.insert(aimStickyButtons, mMain)
	mMain.MouseButton1Click:Connect(function()
		if aimStickyOn then aimStop() else aimStart() end
	end)

	local mCircle = makeButton(w, aimStickyCircleVis and "Circle: ON" or "Circle: OFF",
		UDim2.new(1, -20, 0, 32), UDim2.fromOffset(10, 66), colors.white)
	mCircle.Name = "AimMiniCircle"
	mCircle.ZIndex = 11
	mCircle.TextSize = 13
	table.insert(aimCircleButtons, mCircle)
	mCircle.MouseButton1Click:Connect(function()
		setCircleVisible(not aimStickyCircleVis)
	end)
end

miniAimBtn.MouseButton1Click:Connect(createMiniAim)
	-- ESP EDITOR
	do
	local espOn = {Name = false, Health = false, Body = false}
	local espColor = Color3.fromRGB(255, 255, 255)
	local espObjects = {}
	local refreshPreview = function() end

	addSection(combatPage, "ESP EDITOR")
	local editor = Instance.new("Frame")
	editor.Name = "ESPEditor"
	editor.Size = UDim2.new(1, 0, 0, 172)
	editor.BackgroundColor3 = colors.white
	editor.BackgroundTransparency = 0.86
	editor.BorderSizePixel = 0
	editor.Parent = combatPage
	corner(editor, 8)
	stroke(editor, colors.white, 1, 0.72)

	local left = Instance.new("Frame")
	left.BackgroundTransparency = 1
	left.Position = UDim2.fromOffset(6, 6)
	left.Size = UDim2.new(0, 108, 1, -12)
	left.Parent = editor

	local function makeToggle(label, key, y)
		local btn = makeButton(left, label .. ": OFF", UDim2.new(1, 0, 0, 32), UDim2.fromOffset(0, y), colors.softWhite)
		btn.TextSize = 11
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 12)
		pad.Parent = btn
		local dot = Instance.new("Frame")
		dot.Size = UDim2.fromOffset(8, 8)
		dot.Position = UDim2.new(0, -8, 0.5, -4)
		dot.BackgroundColor3 = Color3.fromRGB(120, 120, 120)
		dot.BorderSizePixel = 0
		dot.Parent = btn
		corner(dot, 4)
		btn.MouseButton1Click:Connect(function()
			espOn[key] = not espOn[key]
			btn.Text = label .. (espOn[key] and ": ON" or ": OFF")
			dot.BackgroundColor3 = espOn[key] and Color3.fromRGB(90, 210, 120) or Color3.fromRGB(120, 120, 120)
			refreshPreview()
		end)
		return btn
	end
	makeToggle("Name ESP", "Name", 0)
	makeToggle("Username ESP", "Health", 38)
	makeToggle("Body ESP", "Body", 76)

	makeLabel(left, "ACCENT COLOR", UDim2.new(1, 0, 0, 14), UDim2.fromOffset(0, 116), 10, colors.muted)
	local shades = {
		Color3.fromRGB(255, 255, 255),
		Color3.fromRGB(235, 235, 237),
		Color3.fromRGB(210, 210, 214),
		Color3.fromRGB(185, 185, 191),
	}
	local swatchStrokes = {}
	for i, shade in ipairs(shades) do
		local sw = Instance.new("TextButton")
		sw.Text = ""
		sw.AutoButtonColor = false
		sw.Size = UDim2.fromOffset(22, 22)
		sw.Position = UDim2.fromOffset((i - 1) * 26, 134)
		sw.BackgroundColor3 = shade
		sw.BorderSizePixel = 0
		sw.Parent = left
		corner(sw, 6)
		swatchStrokes[i] = stroke(sw, Color3.fromRGB(110, 110, 115), 1, 0.55)
		sw.MouseButton1Click:Connect(function()
			espColor = shade
			for j, st in ipairs(swatchStrokes) do
				st.Transparency = (j == i) and 0 or 0.55
				st.Thickness = (j == i) and 2 or 1
			end
			refreshPreview()
		end)
	end
	swatchStrokes[1].Transparency = 0
	swatchStrokes[1].Thickness = 2

	local preview = Instance.new("Frame")
	preview.Position = UDim2.new(0, 120, 0, 6)
	preview.Size = UDim2.new(1, -126, 1, -12)
	preview.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
	preview.BackgroundTransparency = 0.25
	preview.BorderSizePixel = 0
	preview.ClipsDescendants = true
	preview.Parent = editor
	corner(preview, 8)
	stroke(preview, colors.white, 1, 0.6)

	local viewport = Instance.new("ViewportFrame")
	viewport.Size = UDim2.fromScale(1, 1)
	viewport.BackgroundTransparency = 1
	viewport.Ambient = Color3.fromRGB(170, 170, 175)
	viewport.LightColor = Color3.fromRGB(255, 255, 255)
	viewport.LightDirection = Vector3.new(0.3, -0.6, 0.7)
	viewport.Parent = preview
	local vpCamera = Instance.new("Camera")
	vpCamera.FieldOfView = 40
	vpCamera.Parent = viewport
	viewport.CurrentCamera = vpCamera

	local boxFrame = Instance.new("Frame")
	boxFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	boxFrame.Position = UDim2.fromScale(0.5, 0.5)
	boxFrame.Size = UDim2.fromScale(0.7, 0.74)
	boxFrame.BackgroundTransparency = 1
	boxFrame.Visible = false
	boxFrame.ZIndex = 3
	boxFrame.Parent = preview
	local boxStroke = stroke(boxFrame, espColor, 1.5, 0)

	local nameLabel = makeLabel(preview, player.DisplayName, UDim2.new(1, 0, 0, 14), UDim2.new(0.5, 0, 0.13, -1), 11, espColor)
	nameLabel.AnchorPoint = Vector2.new(0.5, 1)
	nameLabel.TextXAlignment = Enum.TextXAlignment.Center
	nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
	nameLabel.Visible = false
	nameLabel.ZIndex = 3

	local hpBg = makeLabel(preview, "@" .. player.Name, UDim2.new(1, 0, 0, 12), UDim2.new(0.5, 0, 0.87, 2), 10, espColor)
	hpBg.AnchorPoint = Vector2.new(0.5, 0)
	hpBg.TextXAlignment = Enum.TextXAlignment.Center
	hpBg.TextTruncate = Enum.TextTruncate.AtEnd
	hpBg.Visible = false
	hpBg.ZIndex = 3

	local hint = makeLabel(preview, "Toggle an ESP to see it here", UDim2.new(1, -8, 0, 30), UDim2.new(0, 4, 1, -34), 9, Color3.fromRGB(200, 200, 205))
	hint.TextXAlignment = Enum.TextXAlignment.Center
	hint.TextWrapped = true
	hint.ZIndex = 3

	local function layoutOverlays(bw, bh)
		boxFrame.Size = UDim2.fromScale(bw, bh)
		local top = 0.5 - bh / 2
		local leftEdge = 0.5 - bw / 2
		nameLabel.Position = UDim2.new(0.5, 0, top, -1)
		hpBg.Position = UDim2.new(0.5, 0, top + bh, 2)
	end

	refreshPreview = function()
		boxFrame.Visible = espOn.Body
		nameLabel.Visible = espOn.Name
		hpBg.Visible = espOn.Health
		hint.Visible = not (espOn.Name or espOn.Health or espOn.Body)
		boxStroke.Color = espColor
		nameLabel.TextColor3 = espColor
		hpBg.TextColor3 = espColor
	end
	refreshPreview()

	local previewModel = nil
	local function buildPreview(attempt)
		attempt = attempt or 0
		local char = player.Character
		if not char then return end
		local hum0 = char:FindFirstChildOfClass("Humanoid")
		local root0 = char:FindFirstChild("HumanoidRootPart")
		if attempt < 8 and hum0 and root0 then
			local st = hum0:GetState()
			local busy = st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.Jumping
				or st == Enum.HumanoidStateType.Climbing or st == Enum.HumanoidStateType.Swimming
			if busy or hum0.MoveDirection.Magnitude > 0.1 then
				task.delay(0.5, function() pcall(buildPreview, attempt + 1) end)
				return
			end
		end
		local okc, clone = pcall(function()
			char.Archivable = true
			return char:Clone()
		end)
		if not okc or not clone then return end
		local hrp = clone:FindFirstChild("HumanoidRootPart")
		if not hrp then clone:Destroy() return end
		for _, d in ipairs(clone:GetDescendants()) do
			if d:IsA("BaseScript") or d:IsA("Sound") or d:IsA("ForceField") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored = true
			end
		end
		local hum = clone:FindFirstChildOfClass("Humanoid")
		if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
		clone.PrimaryPart = hrp
		clone:PivotTo(CFrame.new(0, 0, 0))
		clone.Parent = viewport

		local cf, size = clone:GetBoundingBox()
		local visH = size.Y / 0.72
		local dist = (visH / 2) / math.tan(math.rad(vpCamera.FieldOfView / 2))
		vpCamera.CFrame = CFrame.lookAt(cf.Position + Vector3.new(0, 0, -dist), cf.Position)
		local ab = preview.AbsoluteSize
		local aspect = (ab.X > 0 and ab.Y > 0) and (ab.X / ab.Y) or 0.6
		local bw = math.clamp(size.X / (visH * aspect) + 0.04, 0.3, 0.8)
		layoutOverlays(bw, 0.74)

		if previewModel then previewModel:Destroy() end
		previewModel = clone
	end

	local rebuildPending = false
	local function scheduleRebuild(delayTime)
		if rebuildPending then return end
		rebuildPending = true
		task.delay(delayTime or 0.7, function()
			rebuildPending = false
			pcall(buildPreview)
		end)
	end

	local function watchCharacter(char)
		char.ChildAdded:Connect(function() scheduleRebuild(0.8) end)
		char.ChildRemoved:Connect(function() scheduleRebuild(0.8) end)
	end
	player.CharacterAdded:Connect(function(char)
		watchCharacter(char)
		scheduleRebuild(1.5)
	end)
	player.CharacterAppearanceLoaded:Connect(function() scheduleRebuild(0.5) end)
	if player.Character then
		watchCharacter(player.Character)
		scheduleRebuild(0.3)
	end
	preview:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() scheduleRebuild(0.2) end)

	local function destroyESP(p)
		local o = espObjects[p]
		if o then
			o.gui:Destroy()
			for _, g in ipairs(o.extra) do g:Destroy() end
			espObjects[p] = nil
		end
	end

	local function createESP(root)
		local function newBillboard(name, size, studsOffset)
			local g = Instance.new("BillboardGui")
			g.Name = name
			g.AlwaysOnTop = true
			g.ClipsDescendants = false
			g.LightInfluence = 0
			g.ResetOnSpawn = false
			g.Size = size
			g.StudsOffset = studsOffset or Vector3.new(0, 0, 0)
			g.Adornee = root
			g.Parent = root
			return g
		end

		-- body ESP: see-through box
		local boxGui = newBillboard("ItsukiESPBox", UDim2.fromScale(4.5, 6))
		local box = Instance.new("Frame")
		box.Size = UDim2.fromScale(1, 1)
		box.BackgroundTransparency = 1
		box.BorderSizePixel = 0
		box.Parent = boxGui
		local boxStroke = stroke(box, espColor, 1.5, 0)

		-- name tag (pill with name and hp text)
		local nameGui = newBillboard("ItsukiESPName", UDim2.fromOffset(200, 40), Vector3.new(0, 4.1, 0))
		local nm = Instance.new("TextLabel")
		nm.AnchorPoint = Vector2.new(0.5, 0)
		nm.Position = UDim2.new(0.5, 0, 0, 0)
		nm.Size = UDim2.fromOffset(0, 22)
		nm.AutomaticSize = Enum.AutomaticSize.X
		nm.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		nm.BackgroundTransparency = 0.5
		nm.Font = TYPEWRITER_FONT
		nm.TextSize = 16
		nm.TextColor3 = espColor
		nm.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		nm.TextStrokeTransparency = 0.2
		nm.Text = ""
		nm.Parent = nameGui
		local nmCorner = Instance.new("UICorner")
		nmCorner.CornerRadius = UDim.new(0, 8)
		nmCorner.Parent = nm
		local nmPad = Instance.new("UIPadding")
		nmPad.PaddingLeft = UDim.new(0, 8)
		nmPad.PaddingRight = UDim.new(0, 8)
		nmPad.Parent = nm
		local hpText = Instance.new("TextLabel")
		hpText.AnchorPoint = Vector2.new(0.5, 0)
		hpText.Position = UDim2.new(0.5, 0, 0, 24)
		hpText.Size = UDim2.fromOffset(120, 14)
		hpText.BackgroundTransparency = 1
		hpText.Font = TYPEWRITER_FONT
		hpText.TextSize = 14
		hpText.TextColor3 = espColor
		hpText.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		hpText.TextStrokeTransparency = 0.2
		hpText.Text = ""
		hpText.Parent = nameGui

		return {
			gui = boxGui, extra = {nameGui}, root = root,
			box = box, boxStroke = boxStroke,
			name = nm, nameGui = nameGui, hpText = hpText,
		}
	end

	local espConn = RunService.RenderStepped:Connect(function()
		if not (espOn.Name or espOn.Health or espOn.Body) then
			for p in pairs(espObjects) do destroyESP(p) end
			return
		end
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then
				local okP, errP = pcall(function()
				local char = p.Character
				local root = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Head"))
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if root and hum and hum.Health > 0 then
					local o = espObjects[p]
					if o and (o.root ~= root or not o.gui.Parent or not o.nameGui.Parent or o.gui.Adornee ~= root) then destroyESP(p) o = nil end
					if not o then
						o = createESP(root)
						espObjects[p] = o
					end
					o.gui.Enabled = espOn.Body
					o.boxStroke.Color = espColor
					o.nameGui.Enabled = espOn.Name or espOn.Health
					o.name.Visible = espOn.Name
					o.hpText.Position = espOn.Name and UDim2.new(0.5, 0, 0, 24) or UDim2.new(0.5, 0, 0, 0)
					o.name.TextColor3 = espColor
					local myRoot = getRoot()
					local dist = myRoot and math.floor((myRoot.Position - root.Position).Magnitude) or 0
					o.name.Text = p.DisplayName .. "  [" .. dist .. "m]"
					o.hpText.TextColor3 = espColor
					o.hpText.Text = "@" .. p.Name
					o.hpText.Visible = espOn.Health
				else
					destroyESP(p)
				end
				end)
				if not okP then pcall(destroyESP, p) end
			end
		end
	end)
	Players.PlayerRemoving:Connect(destroyESP)

	gui.Destroying:Connect(function()
		espConn:Disconnect()
		for p in pairs(espObjects) do destroyESP(p) end
		if previewModel then previewModel:Destroy() end
	end)
	end

	do
	local function collectTargets(includePlayers, includeNPCs)
		local list = {}
		if includePlayers then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= player then
					local c = p.Character
					local h = c and c:FindFirstChildOfClass("Humanoid")
					if c and h and h.Health > 0 then table.insert(list, c) end
				end
			end
		end
		if includeNPCs then
			for _, d in ipairs(workspace:GetDescendants()) do
				if d:IsA("Model") and d ~= player.Character then
					local h = d:FindFirstChildOfClass("Humanoid")
					local root = d:FindFirstChild("HumanoidRootPart") or d.PrimaryPart
					if h and h.Health > 0 and root and not Players:GetPlayerFromCharacter(d) then
						table.insert(list, d)
					end
				end
			end
		end
		return list
	end

	local function getTargetRoot(character)
		if not character then return nil end
		return character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart
	end

	-- HITBOX
	addSection(combatPage, "HITBOX EXPANDER")
	local hitboxEnabled, hitboxShow = false, false
	local hitboxSize = 10
	local hitboxScope = "Players"
	local hitboxLoop = nil
	local hitboxOriginals = {}
	local hitboxAccum = 0

	local hitboxBtn = makeButton(combatPage, "Hitbox Expander: OFF", UDim2.new(1, 0, 0, 38), ZERO, colors.softWhite)
	local hitboxShowBtn = makeButton(combatPage, "Show Hitbox: OFF", UDim2.new(1, 0, 0, 34), ZERO, colors.softWhite)

	local scopeValues = {"Players", "NPCs", "Both"}
	local hitboxScopeIndex = 1
	local hitboxScopeBtn = makeButton(combatPage, "Scope: Players", UDim2.new(1, 0, 0, 34), ZERO, colors.softWhite)
	hitboxScopeBtn.MouseButton1Click:Connect(function()
		hitboxScopeIndex = (hitboxScopeIndex % #scopeValues) + 1
		hitboxScope = scopeValues[hitboxScopeIndex]
		hitboxScopeBtn.Text = "Scope: " .. hitboxScope
	end)

	local hitboxSlider = makeSlider(combatPage, "Hitbox Size", 1, 150, 10, "studs")
	hitboxSlider.OnChanged = function(value) hitboxSize = value end
	makeLabel(combatPage, "Enlarges the target root part. 1 = original.", UDim2.new(1, 0, 0, 20), ZERO, 10, colors.muted)

	local function isPlayerCharacter(character) return Players:GetPlayerFromCharacter(character) ~= nil end
	local function scopeMatches(character)
		if hitboxScope == "Players" then return isPlayerCharacter(character) end
		if hitboxScope == "NPCs" then return not isPlayerCharacter(character) end
		return true
	end

	local function restoreHitbox(character)
		local data = hitboxOriginals[character]
		if not data then return end
		for part, info in pairs(data) do
			if part and part.Parent then
				part.Size = info.size
				part.Transparency = info.transparency
				part.CanCollide = info.collide
				part.Massless = info.massless
			end
		end
		hitboxOriginals[character] = nil
	end

	local function applyHitboxTo(character)
		local root = getTargetRoot(character)
		if not root then return end
		if not hitboxOriginals[character] then hitboxOriginals[character] = {} end
		local data = hitboxOriginals[character]
		if not data[root] then
			data[root] = { size = root.Size, transparency = root.Transparency, collide = root.CanCollide, massless = root.Massless }
		end
		root.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
		root.CanCollide = false
		root.Massless = true
		if hitboxShow then root.Transparency = 0.5 else root.Transparency = data[root].transparency end
	end

	local function clearAllHitboxes()
		for character in pairs(hitboxOriginals) do restoreHitbox(character) end
	end

	hitboxBtn.MouseButton1Click:Connect(function()
		hitboxEnabled = not hitboxEnabled
		hitboxBtn.Text = hitboxEnabled and "Hitbox Expander: ON" or "Hitbox Expander: OFF"
		if hitboxEnabled then
			hitboxAccum = 0
			hitboxLoop = RunService.Heartbeat:Connect(function(dt)
				hitboxAccum = hitboxAccum + dt
				if hitboxAccum < 0.1 then return end
				hitboxAccum = 0
				local includePlayers = (hitboxScope == "Players" or hitboxScope == "Both")
				local includeNPCs = (hitboxScope == "NPCs" or hitboxScope == "Both")
				for _, character in ipairs(collectTargets(includePlayers, includeNPCs)) do
					if scopeMatches(character) then applyHitboxTo(character) end
				end
			end)
		else
			if hitboxLoop then hitboxLoop:Disconnect() hitboxLoop = nil end
			clearAllHitboxes()
		end
	end)

	hitboxShowBtn.MouseButton1Click:Connect(function()
		hitboxShow = not hitboxShow
		hitboxShowBtn.Text = hitboxShow and "Show Hitbox: ON" or "Show Hitbox: OFF"
	end)

	cleanupFns.onRespawn = function()
		if hitboxLoop then clearAllHitboxes() end
	end
	cleanupFns.onDestroy = function()
		if hitboxLoop then hitboxLoop:Disconnect() hitboxLoop = nil end
		clearAllHitboxes()
	end
	end

	-- UTILITY PAGE
	addSection(utilityPage, "CAMERA UTILS")
	local freecamEnabled = false
	local freecamConnection, freecamMouseConn, freecamTouchConn, freecamKeyDownConn, freecamKeyUpConn
	local originalCameraType = Enum.CameraType.Custom
	local freecamKeys = {W=false, A=false, S=false, D=false, Space=false, Shift=false}
	local freecamSpeed = 50
	local mobileCamMove = Vector3.zero
	local mobileCamFrame = nil

	local freecamBtn = makeButton(utilityPage, "Freecam: OFF", UDim2.new(1, 0, 0, 38), ZERO, colors.softWhite)
	freecamBtn.MouseButton1Click:Connect(function()
		freecamEnabled = not freecamEnabled
		freecamBtn.Text = freecamEnabled and "Freecam: ON" or "Freecam: OFF"
		if freecamEnabled then
			originalCameraType = workspace.CurrentCamera.CameraType
			workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
			local rotX, rotY = 0, 0
			if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
				mobileCamFrame = Instance.new("Frame")
				mobileCamFrame.Size = UDim2.fromOffset(150, 150)
				mobileCamFrame.Position = UDim2.new(0, 20, 1, -170)
				mobileCamFrame.BackgroundTransparency = 1
				mobileCamFrame.Parent = gui
				local btnSize = UDim2.fromOffset(40,40)
				local up = makeButton(mobileCamFrame, "^", btnSize, UDim2.fromOffset(55,0), colors.softWhite)
				up.MouseButton1Down:Connect(function() mobileCamMove = Vector3.new(0,0,-1) end)
				up.MouseButton1Up:Connect(function() mobileCamMove = Vector3.zero end)
				local dn = makeButton(mobileCamFrame, "v", btnSize, UDim2.fromOffset(55,110), colors.softWhite)
				dn.MouseButton1Down:Connect(function() mobileCamMove = Vector3.new(0,0,1) end)
				dn.MouseButton1Up:Connect(function() mobileCamMove = Vector3.zero end)
				local lf = makeButton(mobileCamFrame, "<", btnSize, UDim2.fromOffset(0,55), colors.softWhite)
				lf.MouseButton1Down:Connect(function() mobileCamMove = Vector3.new(-1,0,0) end)
				lf.MouseButton1Up:Connect(function() mobileCamMove = Vector3.zero end)
				local rt = makeButton(mobileCamFrame, ">", btnSize, UDim2.fromOffset(110,55), colors.softWhite)
				rt.MouseButton1Down:Connect(function() mobileCamMove = Vector3.new(1,0,0) end)
				rt.MouseButton1Up:Connect(function() mobileCamMove = Vector3.zero end)
			else
				freecamKeyDownConn = UserInputService.InputBegan:Connect(function(input, gpe)
					if not gpe and freecamEnabled then
						if input.KeyCode == Enum.KeyCode.W then freecamKeys.W = true end
						if input.KeyCode == Enum.KeyCode.A then freecamKeys.A = true end
						if input.KeyCode == Enum.KeyCode.S then freecamKeys.S = true end
						if input.KeyCode == Enum.KeyCode.D then freecamKeys.D = true end
						if input.KeyCode == Enum.KeyCode.Space then freecamKeys.Space = true end
						if input.KeyCode == Enum.KeyCode.LeftShift then freecamKeys.Shift = true end
					end
				end)
				freecamKeyUpConn = UserInputService.InputEnded:Connect(function(input)
					if input.KeyCode == Enum.KeyCode.W then freecamKeys.W = false end
					if input.KeyCode == Enum.KeyCode.A then freecamKeys.A = false end
					if input.KeyCode == Enum.KeyCode.S then freecamKeys.S = false end
					if input.KeyCode == Enum.KeyCode.D then freecamKeys.D = false end
					if input.KeyCode == Enum.KeyCode.Space then freecamKeys.Space = false end
					if input.KeyCode == Enum.KeyCode.LeftShift then freecamKeys.Shift = false end
				end)
			end

			freecamMouseConn = UserInputService.InputChanged:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement and freecamEnabled then
					rotX = rotX - input.Delta.X * 0.4
					rotY = math.clamp(rotY - input.Delta.Y * 0.4, -90, 90)
				end
			end)
			freecamTouchConn = UserInputService.TouchMoved:Connect(function(touch, gpe)
				if freecamEnabled and not gpe then
					rotX = rotX - touch.Delta.X * 0.4
					rotY = math.clamp(rotY - touch.Delta.Y * 0.4, -90, 90)
				end
			end)
			freecamConnection = RunService.RenderStepped:Connect(function(dt)
				if not freecamEnabled then return end
				local cam = workspace.CurrentCamera
				local cf = CFrame.new(cam.CFrame.Position) * CFrame.Angles(0, math.rad(rotX), 0) * CFrame.Angles(math.rad(rotY), 0, 0)
				cam.CFrame = cf
				local moveDir = Vector3.zero
				if freecamKeys.W then moveDir = moveDir + cam.CFrame.LookVector end
				if freecamKeys.S then moveDir = moveDir - cam.CFrame.LookVector end
				if freecamKeys.A then moveDir = moveDir - cam.CFrame.RightVector end
				if freecamKeys.D then moveDir = moveDir + cam.CFrame.RightVector end
				if freecamKeys.Space then moveDir = moveDir + Vector3.new(0,1,0) end
				if freecamKeys.Shift then moveDir = moveDir - Vector3.new(0,1,0) end
				if mobileCamMove.Magnitude > 0 then moveDir = cam.CFrame:VectorToWorldSpace(mobileCamMove) end
				cam.CFrame = cam.CFrame + (moveDir * freecamSpeed * dt)
			end)
		else
			if freecamConnection then freecamConnection:Disconnect() freecamConnection = nil end
			if freecamMouseConn then freecamMouseConn:Disconnect() freecamMouseConn = nil end
			if freecamTouchConn then freecamTouchConn:Disconnect() freecamTouchConn = nil end
			if freecamKeyDownConn then freecamKeyDownConn:Disconnect() freecamKeyDownConn = nil end
			if freecamKeyUpConn then freecamKeyUpConn:Disconnect() freecamKeyUpConn = nil end
			for k in pairs(freecamKeys) do freecamKeys[k] = false end
			mobileCamMove = Vector3.zero
			if mobileCamFrame then mobileCamFrame:Destroy() mobileCamFrame = nil end
			workspace.CurrentCamera.CameraType = originalCameraType
		end
	end)

	do
		local zoomUnlockBtn = makeButton(utilityPage, "Zoom Unlocker: OFF", UDim2.new(1, 0, 0, 38), ZERO, colors.softWhite)
		local zoomActive = false
		zoomUnlockBtn.MouseButton1Click:Connect(function()
			zoomActive = not zoomActive
			zoomUnlockBtn.Text = zoomActive and "Zoom Unlocker: ON" or "Zoom Unlocker: OFF"
			player.CameraMaxZoomDistance = zoomActive and 10000 or 128
		end)
	end

	-- SPECTATE
	do
		addSection(utilityPage, "SPECTATE PLAYER")
		local spectateList = Instance.new("Frame")
		spectateList.Size = UDim2.new(1, 0, 0, 0)
		spectateList.AutomaticSize = Enum.AutomaticSize.Y
		spectateList.BackgroundTransparency = 1
		spectateList.Parent = utilityPage
		local spectateLayout = Instance.new("UIListLayout")
		spectateLayout.Padding = UDim.new(0, 6)
		spectateLayout.Parent = spectateList
		local currentSpectateTarget = nil

		local function refreshSpectateList()
			for _, child in ipairs(spectateList:GetChildren()) do
				if child:IsA("GuiObject") then child:Destroy() end
			end
			local stopBtn = makeButton(spectateList, "Stop Spectating", UDim2.new(1, 0, 0, 30), ZERO, colors.red)
			stopBtn.MouseButton1Click:Connect(function()
				currentSpectateTarget = nil
				workspace.CurrentCamera.CameraSubject = getHumanoid()
				workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
			end)
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= player then
					local b = makeButton(spectateList, p.Name, UDim2.new(1, 0, 0, 30), ZERO, colors.softWhite)
					b.MouseButton1Click:Connect(function()
						currentSpectateTarget = p
						if p.Character and p.Character:FindFirstChild("Humanoid") then
							workspace.CurrentCamera.CameraSubject = p.Character.Humanoid
						end
					end)
				end
			end
		end
		refreshSpectateList()
		Players.PlayerAdded:Connect(function() task.wait(0.1) refreshSpectateList() end)
		Players.PlayerRemoving:Connect(function() task.wait(0.1) refreshSpectateList() end)
	end

	-- TELEPORT
	addSection(teleportPage, "TELEPORT BOOKMARKS")
	local openBookmarkBtn = makeButton(teleportPage, "Open Bookmark Window", UDim2.new(1, 0, 0, 38), ZERO, colors.softWhite)
	local bookmarkWindow, bookmarkPill = nil, nil

	local function createBookmarkWindow()
		if bookmarkWindow and bookmarkWindow.Parent then
			bookmarkWindow.Visible = true
			if bookmarkPill then bookmarkPill.Visible = false end
			return
		end
		bookmarkWindow = Instance.new("Frame")
		bookmarkWindow.Size = UDim2.fromOffset(200, 200)
		bookmarkWindow.Position = UDim2.new(0.5, -100, 0.5, -100)
		bookmarkWindow.BackgroundColor3 = colors.white
		bookmarkWindow.BackgroundTransparency = 0.15
		bookmarkWindow.BorderSizePixel = 0
		bookmarkWindow.ZIndex = 10
		bookmarkWindow.Parent = gui
		corner(bookmarkWindow, 10)
		stroke(bookmarkWindow, colors.outline, 2, 1)
		applyDecor(bookmarkWindow, 9)

		local bHeader = Instance.new("Frame")
		bHeader.Size = UDim2.new(1, 0, 0, 24)
		bHeader.BackgroundColor3 = colors.white
		bHeader.BackgroundTransparency = 0.5
		bHeader.BorderSizePixel = 0
		bHeader.ZIndex = 11
		bHeader.Parent = bookmarkWindow
		corner(bHeader, 10)
		makeLabel(bHeader, "FEMME Bookmarks", UDim2.new(1, -60, 1, 0), UDim2.fromOffset(10, 0), 12, colors.text).TextXAlignment = Enum.TextXAlignment.Center

		local closeB = makeButton(bHeader, "X", UDim2.fromOffset(24, 24), UDim2.new(1, -54, 0, 0), colors.softWhite)
		closeB.TextSize = 14
		closeB.ZIndex = 12
		closeB.MouseButton1Click:Connect(function()
			bookmarkWindow.Visible = false
			if not bookmarkPill or not bookmarkPill.Parent then
				bookmarkPill = Instance.new("TextButton")
				bookmarkPill.Size = UDim2.fromOffset(120, 30)
				bookmarkPill.Position = UDim2.new(0.5, -60, 0.5, 100)
				bookmarkPill.BackgroundColor3 = colors.white
				bookmarkPill.BackgroundTransparency = 0.2
				bookmarkPill.Text = "Bookmarks"
				bookmarkPill.Font = TYPEWRITER_FONT
				bookmarkPill.TextColor3 = colors.text
				bookmarkPill.ZIndex = 10
				bookmarkPill.Parent = gui
				corner(bookmarkPill, 15)
				stroke(bookmarkPill, colors.white, 1.5, 0)
				local pd, pi, ps, pp
				bookmarkPill.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch then
						pd = true ps = input.Position pp = bookmarkPill.Position
						input.Changed:Connect(function()
							if input.UserInputState == Enum.UserInputState.End then pd = false end
						end)
					end
				end)
				bookmarkPill.InputChanged:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement
						or input.UserInputType == Enum.UserInputType.Touch then
						pi = input
					end
				end)
				UserInputService.InputChanged:Connect(function(input)
					if pd and input == pi then
						local d = input.Position - ps
						bookmarkPill.Position = UDim2.new(
							pp.X.Scale, pp.X.Offset + d.X,
							pp.Y.Scale, pp.Y.Offset + d.Y
						)
					end
				end)
				bookmarkPill.MouseButton1Click:Connect(function()
					bookmarkWindow.Visible = true
					bookmarkPill.Visible = false
				end)
			end
			bookmarkPill.Visible = true
		end)

		local destroyB = makeButton(bHeader, "Del", UDim2.fromOffset(24, 24), UDim2.new(1, -26, 0, 0), colors.red)
		destroyB.TextSize = 14
		destroyB.ZIndex = 12
		destroyB.MouseButton1Click:Connect(function()
			bookmarkWindow:Destroy()
			bookmarkWindow = nil
			if bookmarkPill then bookmarkPill:Destroy() bookmarkPill = nil end
		end)

		local bd, bi, bs, bp
		bHeader.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				bd = true bs = input.Position bp = bookmarkWindow.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then bd = false end
				end)
			end
		end)
		bHeader.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch then
				bi = input
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if bd and input == bi then
				local d = input.Position - bs
				bookmarkWindow.Position = UDim2.new(
					bp.X.Scale, bp.X.Offset + d.X,
					bp.Y.Scale, bp.Y.Offset + d.Y
				)
			end
		end)

		local bContent = Instance.new("Frame")
		bContent.Size = UDim2.new(1, -10, 1, -34)
		bContent.Position = UDim2.fromOffset(5, 29)
		bContent.BackgroundTransparency = 1
		bContent.ZIndex = 11
		bContent.Parent = bookmarkWindow

		local pNameBox = makeBox(bContent, "Name this location", "")
		pNameBox.Size = UDim2.new(1, 0, 0, 28)
		pNameBox.ZIndex = 12

		local pAddBtn = makeButton(bContent, "+ Save Position", UDim2.new(1, 0, 0, 28), UDim2.fromOffset(0, 32), colors.softWhite)
		pAddBtn.ZIndex = 12

		local pList = Instance.new("ScrollingFrame")
		pList.Size = UDim2.new(1, 0, 1, -70)
		pList.Position = UDim2.fromOffset(0, 65)
		pList.BackgroundTransparency = 1
		pList.ScrollBarThickness = 4
		pList.ScrollBarImageColor3 = colors.white
		pList.CanvasSize = ZERO
		pList.AutomaticCanvasSize = Enum.AutomaticSize.Y
		pList.ZIndex = 12
		pList.Parent = bContent
		local pLay = Instance.new("UIListLayout")
		pLay.Padding = UDim.new(0, 6)
		pLay.Parent = pList

		local savedPoints = {}
		local nextPointId = 0

		local function refreshBookmarks()
			for _, child in ipairs(pList:GetChildren()) do
				if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end
			end
			if #savedPoints == 0 then
				makeLabel(pList, "No saved locations.", UDim2.new(1, 0, 0, 24), ZERO, 11, colors.muted).LayoutOrder = 1
				return
			end
			for index, point in ipairs(savedPoints) do
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, 0, 0, 36)
				row.BackgroundColor3 = colors.white
				row.BackgroundTransparency = 0.86
				row.BorderSizePixel = 0
				row.LayoutOrder = index
				row.Parent = pList
				corner(row, 6)
				stroke(row, colors.white, 1, 0.72)
				local goB = makeButton(row, "> " .. point.name, UDim2.new(1, -60, 1, -4), UDim2.fromOffset(2, 2), colors.softWhite)
				goB.TextSize = 11
				goB.ZIndex = 13
				goB.MouseButton1Click:Connect(function()
					local root = getRoot()
					if root then root.CFrame = point.cframe end
				end)
				local delB = makeButton(row, "X", UDim2.fromOffset(50, 28), UDim2.new(1, -54, 0, 4), colors.red)
				delB.TextSize = 11
				delB.ZIndex = 13
				delB.MouseButton1Click:Connect(function()
					for i, saved in ipairs(savedPoints) do
						if saved.id == point.id then table.remove(savedPoints, i) break end
					end
					refreshBookmarks()
				end)
			end
		end

		pAddBtn.MouseButton1Click:Connect(function()
			local root = getRoot()
			if not root then return end
			nextPointId = nextPointId + 1
			local name = pNameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
			if name == "" then name = "Loc " .. nextPointId end
			table.insert(savedPoints, {id = nextPointId, name = name, cframe = root.CFrame})
			pNameBox.Text = ""
			refreshBookmarks()
		end)
		refreshBookmarks()
	end
	openBookmarkBtn.MouseButton1Click:Connect(createBookmarkWindow)

	addSection(teleportPage, "TELEPORT TO PLAYER")
	local playerList = Instance.new("Frame")
	playerList.Size = UDim2.new(1, 0, 0, 0)
	playerList.AutomaticSize = Enum.AutomaticSize.Y
	playerList.BackgroundTransparency = 1
	playerList.Parent = teleportPage
	local playerLayout = Instance.new("UIListLayout")
	playerLayout.Padding = UDim.new(0, 6)
	playerLayout.SortOrder = Enum.SortOrder.LayoutOrder
	playerLayout.Parent = playerList

	local function refreshPlayerList(leaving)
		for _, child in ipairs(playerList:GetChildren()) do
			if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end
		end
		local playersFound = false
		for _, otherPlayer in ipairs(Players:GetPlayers()) do
			if otherPlayer ~= player and otherPlayer ~= leaving and otherPlayer.Parent == Players then
				playersFound = true
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, 0, 0, 42)
				row.BackgroundColor3 = colors.white
				row.BackgroundTransparency = 0.86
				row.BorderSizePixel = 0
				row.Parent = playerList
				corner(row, 8)
				local label = otherPlayer.DisplayName
				if otherPlayer.DisplayName ~= otherPlayer.Name then label = label .. " (@" .. otherPlayer.Name .. ")" end
				local tpButton = makeButton(row, "> " .. label, UDim2.new(1, 0, 1, -6), UDim2.fromOffset(4, 3), colors.softWhite)
				tpButton.TextXAlignment = Enum.TextXAlignment.Left
				tpButton.TextTruncate = Enum.TextTruncate.AtEnd
				tpButton.MouseButton1Click:Connect(function()
					local root = getRoot()
					local tc = otherPlayer.Character
					local tr = tc and tc:FindFirstChild("HumanoidRootPart")
					if root and tr then root.CFrame = tr.CFrame + Vector3.new(3, 0, 3) end
				end)
			end
		end
		if not playersFound then
			makeLabel(playerList, "You are the only player here.", UDim2.new(1, 0, 0, 30), ZERO, 12, colors.muted).LayoutOrder = 1
		end
	end
	refreshPlayerList()
	Players.PlayerAdded:Connect(function() task.wait(0.3) refreshPlayerList() end)
	Players.PlayerRemoving:Connect(function(p) refreshPlayerList(p) end)
	task.spawn(function()
		local lastCount = -1
		while gui.Parent do
			task.wait(3)
			local n = #Players:GetPlayers()
			if n ~= lastCount then
				lastCount = n
				refreshPlayerList()
			end
		end
	end)

	-- ANIMATION PAGE
	addSection(animationPage, "CHARACTER ANIMATIONS")
	local mageButton = makeButton(animationPage, "Activate Mage Animation", UDim2.new(1, 0, 0, 44), ZERO, colors.softWhite)
	mageButton.TextSize = 14
	local mageStatus = makeLabel(animationPage, "Status: Not activated", UDim2.new(1, 0, 0, 30), ZERO, 11, colors.muted)
	mageButton.MouseButton1Click:Connect(function()
		mageButton.Text = "Activating Mage Pack..."
		mageButton.Active = false
		task.spawn(function()
			if activateMagePack() then
				mageButton.Text = "Mage Animation Activated"
				mageStatus.Text = "Status: Mage pack active"
			else
				mageButton.Text = "Activate Mage Animation"
				mageButton.Active = true
				mageStatus.Text = "Status: Activation failed - try again"
			end
		end)
	end)

	-- EFFECTS PAGE
	do
	addSection(effectsPage, "VISUALS")
	local oldFx = workspace:FindFirstChild("ItsukiFX")
	if oldFx then oldFx:Destroy() end
	local fxFolder = Instance.new("Folder")
	fxFolder.Name = "ItsukiFX"
	fxFolder.Parent = workspace

	local buildAngel, updateAngel, buildGround, updateGround, buildSword, updateSword, buildFoot, updateFoot
	;(function()
	local WHITE = Color3.fromRGB(14, 11, 16)
	local GOLD = Color3.fromRGB(150, 30, 90)
	local DARKC = Color3.fromRGB(10, 8, 12)

	local function gild(f)
		local stroke = f:FindFirstChildOfClass("UIStroke")
		if stroke then stroke.Color = GOLD end
		return f
	end

	local function newPart(parent, size)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Massless = true
		p.Material = Enum.Material.Neon
		p.Color = WHITE
		p.Size = size
		p.Parent = parent
		return p
	end

	local function addSurface(part, face)
		local sg = Instance.new("SurfaceGui")
		sg.Face = face
		sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		sg.CanvasSize = Vector2.new(512, 512)
		sg.LightInfluence = 0
		sg.Brightness = 1.5
		sg.AlwaysOnTop = false
		sg.Parent = part
		return sg
	end

	local function makeStar(folder, col)
		local p = newPart(folder, Vector3.new(0.2, 0.2, 0.2))
		p.Transparency = 1
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromScale(0.9, 0.9)
		bb.AlwaysOnTop = false
		bb.LightInfluence = 0
		bb.Adornee = p
		bb.Parent = p
		for _, spec in ipairs({{0, 0.14, 1}, {90, 0.14, 1}, {45, 0.07, 0.6}, {135, 0.07, 0.6}}) do
			local b = Instance.new("Frame")
			b.AnchorPoint = Vector2.new(0.5, 0.5)
			b.Position = UDim2.fromScale(0.5, 0.5)
			b.Size = UDim2.fromScale(spec[2], spec[3])
			b.Rotation = spec[1]
			b.BackgroundColor3 = col or WHITE
			b.BorderSizePixel = 0
			b.Parent = bb
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0.5, 0)
			c.Parent = b
		end
		return {part = p, gui = bb}
	end

	local function wingMode(hum, root)
		if itsukiFlying then return "fly" end
		local st = hum:GetState()
		local airborne = (st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.Jumping)
		if airborne then
			if root.AssemblyLinearVelocity.Y < -6 then return "fall" end
			return "rise"
		end
		if hum.MoveDirection.Magnitude > 0.1 then return "walk" end
		return "idle"
	end

	do
	local function ringFrame(parent, scale, thickness, transparency)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(0.5, 0.5)
		f.Size = UDim2.fromScale(scale, scale)
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.Parent = parent
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.5, 0)
		c.Parent = f
		local st = Instance.new("UIStroke")
		st.Color = WHITE
		st.Thickness = thickness
		st.Transparency = transparency or 0
		st.Parent = f
		return f, st
	end

	local function squareFrame(parent, scale, thickness, rot, transparency)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(0.5, 0.5)
		f.Size = UDim2.fromScale(scale, scale)
		f.Rotation = rot
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.Parent = parent
		local st = Instance.new("UIStroke")
		st.Color = WHITE
		st.Thickness = thickness
		st.Transparency = transparency or 0
		st.Parent = f
		return f
	end

	local function footOffset(root, hum)
		if hum.RigType == Enum.HumanoidRigType.R15 then
			return hum.HipHeight + root.Size.Y / 2
		end
		return 3
	end

	local function buildCircle(folder, size)
		local part = newPart(folder, Vector3.new(size, 0.05, size))
		part.Transparency = 1
		local sg = addSurface(part, Enum.NormalId.Top)
		local layers = {}

		local function holder()
			local f = Instance.new("Frame")
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Position = UDim2.fromScale(0.5, 0.5)
			f.Size = UDim2.fromScale(1, 1)
			f.BackgroundTransparency = 1
			f.Parent = sg
			return f
		end
		local function bar(parent, ang, radius, w, h, trans)
			local rad = math.rad(ang)
			local b = Instance.new("Frame")
			b.AnchorPoint = Vector2.new(0.5, 0.5)
			b.Position = UDim2.fromScale(0.5 + radius * math.sin(rad), 0.5 - radius * math.cos(rad))
			b.Size = UDim2.fromOffset(w, h)
			b.Rotation = ang
			b.BackgroundColor3 = WHITE
			b.BackgroundTransparency = trans
			b.BorderSizePixel = 0
			b.Parent = parent
			return b
		end

		ringFrame(sg, 0.98, 10, 0.1)
		gild(ringFrame(sg, 0.90, 3, 0.35))
		gild(ringFrame(sg, 0.74, 2, 0.3))

		local ticks = holder()
		for i = 0, 35 do
			local big = (i % 3 == 0)
			bar(ticks, i * 10, 0.40, big and 6 or 3, big and 34 or 18, 0.2)
		end
		table.insert(layers, {frame = ticks, speed = 40})

		local gems = holder()
		for i = 0, 11 do
			local g = bar(gems, i * 30 + 15, 0.455, 14, 14, 0)
			g.Rotation = i * 30 + 60
			g.BackgroundColor3 = GOLD
		end
		table.insert(layers, {frame = gems, speed = -20})


		local dashes = holder()
		for i = 0, 11 do
			bar(dashes, i * 30, 0.335, 70, 7, 0.1).BackgroundColor3 = GOLD
		end
		table.insert(layers, {frame = dashes, speed = -55})

		for k = 0, 2 do
			local sq = squareFrame(sg, 0.55, 4, k * 30, 0.15)
			if k == 1 then gild(sq) end
			table.insert(layers, {frame = sq, speed = (k % 2 == 0) and -35 or 28})
		end

		local runes = holder()
		for i = 0, 7 do
			local ang = i * 45
			bar(runes, ang, 0.25, 10, 40, 0.1)
			bar(runes, ang + 12, 0.25, 6, 22, 0.3).BackgroundColor3 = GOLD
		end
		table.insert(layers, {frame = runes, speed = 70})

		gild(ringFrame(sg, 0.36, 4, 0.2))
		gild(ringFrame(sg, 0.12, 6, 0.1))
		local core = holder()
		for i = 0, 3 do bar(core, i * 90, 0.07, 6, 30, 0.1) end
		table.insert(layers, {frame = core, speed = -120})

		local function lineS(parent, x0, y0, x1, y1, th, col)
			local dx, dy = x1 - x0, y1 - y0
			local ln = Instance.new("Frame")
			ln.AnchorPoint = Vector2.new(0.5, 0.5)
			ln.Position = UDim2.fromScale((x0 + x1) / 2, (y0 + y1) / 2)
			ln.Size = UDim2.new(math.sqrt(dx * dx + dy * dy), 0, 0, th)
			ln.Rotation = math.deg(math.atan2(dy, dx))
			ln.BackgroundColor3 = col
			ln.BorderSizePixel = 0
			ln.Parent = parent
			return ln
		end
		local function ringAt(parent, cx, cy, d, th, col)
			local f = Instance.new("Frame")
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Position = UDim2.fromScale(cx, cy)
			f.Size = UDim2.fromScale(d, d)
			f.BackgroundTransparency = 1
			f.BorderSizePixel = 0
			f.Parent = parent
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0.5, 0)
			c.Parent = f
			local st = Instance.new("UIStroke")
			st.Color = col
			st.Thickness = th
			st.Parent = f
			return f
		end

		local rays = holder()
		for i = 0, 23 do
			bar(rays, i * 15, 0.485, 4, 30, 0.1).BackgroundColor3 = (i % 2 == 0) and GOLD or WHITE
		end
		table.insert(layers, {frame = rays, speed = -8})

		local triA, triB = holder(), holder()
		for _, def in ipairs({{triA, 0}, {triB, 1}}) do
			for j = 0, 2 do
				local a0 = math.rad((def[2] + j * 2) * 60)
				local a1 = math.rad((def[2] + (j + 1) * 2) * 60)
				lineS(def[1], 0.5 + 0.31 * math.sin(a0), 0.5 - 0.31 * math.cos(a0), 0.5 + 0.31 * math.sin(a1), 0.5 - 0.31 * math.cos(a1), 3, (def[2] == 0) and GOLD or WHITE)
			end
		end
		table.insert(layers, {frame = triA, speed = 24})
		table.insert(layers, {frame = triB, speed = -24})

		local flower = holder()
		ringAt(flower, 0.5, 0.5, 0.2, 2, GOLD)
		for i = 0, 5 do
			local a = math.rad(i * 60)
			ringAt(flower, 0.5 + 0.1 * math.sin(a), 0.5 - 0.1 * math.cos(a), 0.2, 2, WHITE)
		end
		table.insert(layers, {frame = flower, speed = 10})

		local dots = holder()
		for i = 0, 7 do
			local d = bar(dots, i * 45, 0.43, 12, 12, 0)
			d.Rotation = i * 45 + 45
			d.BackgroundColor3 = GOLD
		end
		table.insert(layers, {frame = dots, speed = 70})

		local pulses = {}
		for i = 1, 3 do
			local rf, rst = ringFrame(sg, 0.2, 3, 0)
			rst.Color = GOLD
			pulses[i] = {frame = rf, stroke = rst}
		end

		local embers = Instance.new("ParticleEmitter")
		embers.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		embers.Color = ColorSequence.new(GOLD, Color3.fromRGB(10, 6, 10))
		embers.LightEmission = 0.5
		embers.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
		embers.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
		embers.Lifetime = NumberRange.new(1.2, 2)
		embers.Rate = 14
		embers.Speed = NumberRange.new(2, 5)
		embers.SpreadAngle = Vector2.new(30, 30)
		embers.Acceleration = Vector3.new(0, 3, 0)
		embers.Parent = part
		return {part = part, layers = layers, pulses = pulses}
	end

	local function updateCircle(c, root, hum, t)
		local y = root.Position.Y - footOffset(root, hum) + 0.06
		c.part.CFrame = CFrame.new(root.Position.X, y, root.Position.Z) * CFrame.Angles(0, t * 0.5, 0)
		c.n = (c.n or 0) + 1
		if c.n % 2 == 0 then
			for _, l in ipairs(c.layers) do
				l.frame.Rotation = (t * l.speed) % 360
			end
			if c.pulses then
				for i, p in ipairs(c.pulses) do
					local ph = (t * 0.4 + (i - 1) / 3) % 1
					local sc = 0.15 + 0.85 * ph
					p.frame.Size = UDim2.fromScale(sc, sc)
					p.stroke.Transparency = ph ^ 1.3
				end
			end
		end
	end

	local function addSparkles(root, attached, rate)
		local att = Instance.new("Attachment")
		att.Parent = root
		local pe = Instance.new("ParticleEmitter")
		pe.Rate = rate
		pe.Lifetime = NumberRange.new(1, 2)
		pe.Speed = NumberRange.new(1, 3)
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.Rotation = NumberRange.new(0, 360)
		pe.RotSpeed = NumberRange.new(-60, 60)
		pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
		pe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})
		pe.Color = ColorSequence.new(WHITE, GOLD)
		pe.LightEmission = 0.25
		pe.Acceleration = Vector3.new(0, 1.5, 0)
		pe.Parent = att
		table.insert(attached, att)
	end

	local function spawnRipple(root, hum, maxSize, duration)
		local pos = Vector3.new(root.Position.X, root.Position.Y - footOffset(root, hum) + 0.07, root.Position.Z)
		local part = newPart(fxFolder, Vector3.new(1.5, 0.05, 1.5))
		part.Transparency = 1
		part.CFrame = CFrame.new(pos)
		local sg = addSurface(part, Enum.NormalId.Top)
		local r1 = ringFrame(sg, 0.96, 12, 0.05)
		local r2 = gild(ringFrame(sg, 0.8, 4, 0.4))
		local info = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(part, info, {Size = Vector3.new(maxSize, 0.05, maxSize)}):Play()
		for _, f in ipairs({r1, r2}) do
			local st = f:FindFirstChildOfClass("UIStroke")
			if st then TweenService:Create(st, info, {Transparency = 1}):Play() end
		end
		local att = Instance.new("Attachment")
		att.Parent = part
		local pe = Instance.new("ParticleEmitter")
		pe.Enabled = false
		pe.Lifetime = NumberRange.new(0.5, 0.9)
		pe.Speed = NumberRange.new(5, 11)
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0)})
		pe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
		pe.Color = ColorSequence.new(WHITE)
		pe.LightEmission = 0.25
		pe.Parent = att
		pe:Emit(math.clamp(math.floor(maxSize * 3), 14, 40))
		task.delay(duration + 0.4, function() part:Destroy() end)
	end

	-- a ring that rises up from your feet, shrinking and fading
	local function spawnRiser(root, hum)
		local x, z = root.Position.X, root.Position.Z
		local y = root.Position.Y - footOffset(root, hum) + 0.1
		local part = newPart(fxFolder, Vector3.new(7, 0.05, 7))
		part.Transparency = 1
		part.CFrame = CFrame.new(x, y, z)
		local rings = {}
		for _, face in ipairs({Enum.NormalId.Top, Enum.NormalId.Bottom}) do
			local sg = addSurface(part, face)
			table.insert(rings, (ringFrame(sg, 0.96, 8, 0.15)))
		end
		local info = TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
		TweenService:Create(part, info, {CFrame = CFrame.new(x, y + 9, z), Size = Vector3.new(3, 0.05, 3)}):Play()
		for _, f in ipairs(rings) do
			local st = f:FindFirstChildOfClass("UIStroke")
			if st then TweenService:Create(st, info, {Transparency = 1}):Play() end
		end
		task.delay(2, function() part:Destroy() end)
	end

	local function hookJump(s, root, hum)
		s.peakFall = 0
		table.insert(s.conns, hum.StateChanged:Connect(function(_, new)
			if new == Enum.HumanoidStateType.Jumping then
				s.peakFall = 0
				spawnRipple(root, hum, 7, 0.9)
			elseif new == Enum.HumanoidStateType.Landed then
				local size = math.clamp(5 + math.abs(s.peakFall or 0) / 4, 5, 18)
				spawnRipple(root, hum, size, 0.7)
				if size > 9 then
					task.delay(0.12, function() spawnRipple(root, hum, size * 1.4, 0.9) end)
				end
				s.peakFall = 0
			end
		end))
	end

	local function trackFall(s, root)
		local vy = root.AssemblyLinearVelocity.Y
		if vy < (s.peakFall or 0) then s.peakFall = vy end
	end

	local function addStars(s, folder, count)
		s.stars = {}
		for i = 1, count do
			local st = makeStar(folder, (i % 2 == 0) and GOLD or WHITE)
			st.r = 2.5 + (i % 4) * 0.8
			st.h = -1.5 + (i * 0.7) % 6
			st.speed = (i % 2 == 0 and 1 or -1) * (0.4 + (i % 3) * 0.15)
			st.phase = i * 1.7
			table.insert(s.stars, st)
		end
	end

	local function updateStars(s, root, t)
		for _, st in ipairs(s.stars) do
			local ang = t * st.speed + st.phase
			st.part.CFrame = CFrame.new(root.Position + Vector3.new(
				math.cos(ang) * st.r,
				st.h + 0.5 * math.sin(t * 1.3 + st.phase),
				math.sin(ang) * st.r))
			local twinkle = 0.25 + 0.75 * math.abs(math.sin(t * 2.2 + st.phase))
			st.gui.Size = UDim2.fromScale(0.9 * twinkle, 0.9 * twinkle)
		end
	end

	-- WINGS (outline only)
	local WING_OUTLINE = {
		{0, 0}, {0.5, 1.0}, {1.3, 1.9}, {2.4, 2.5}, {3.5, 2.7}, {4.3, 2.3},
		{4.5, 1.6}, {4.0, 1.5}, {4.2, 0.8}, {3.6, 0.8}, {3.7, 0.0}, {3.1, 0.2},
		{3.0, -0.6}, {2.4, -0.3}, {2.2, -1.1}, {1.6, -0.7}, {1.3, -1.5}, {0.8, -0.9}, {0, 0},
	}
	local WING_POLYS = {
		{pts = WING_OUTLINE, thick = 0.09, trans = 0.05},
		{pts = WING_OUTLINE, thick = 0.34, trans = 0.84},
		{pts = {{0.9, 1.0}, {1.8, 1.7}, {2.8, 2.0}, {3.7, 1.9}}, thick = 0.07, trans = 0.2},
	}
	do
		local tier = {}
		for i = 6, #WING_OUTLINE do
			tier[#tier + 1] = {WING_OUTLINE[i][1] * 0.72, WING_OUTLINE[i][2] * 0.72}
		end
		table.insert(WING_POLYS, {pts = tier, thick = 0.07, trans = 0.25})

		local function leaf(bx, by, ang, len, wid)
			local c, sn = math.cos(math.rad(ang)), math.sin(math.rad(ang))
			local function P(u, v) return {bx + u * c - v * sn, by + u * sn + v * c} end
			return {P(0, 0), P(len * 0.35, wid), P(len, 0), P(len * 0.35, -wid), P(0, 0)}
		end
		local leaves = {{1.3, 1.9, 72, 2.0, 0.26}, {2.4, 2.5, 50, 2.5, 0.28}, {3.5, 2.7, 30, 2.4, 0.28}, {4.3, 2.3, 10, 1.6, 0.24}}
		for _, l in ipairs(leaves) do
			table.insert(WING_POLYS, {pts = leaf(l[1], l[2], l[3], l[4], l[5]), thick = 0.08, trans = 0.1})
		end
	end

	local WING_MODES = {
		idle = {base = 0.0, amp = 0.12, speed = 1.6, yaw = 0.35, spread = 0.95},
		walk = {base = 0.0, amp = 0.16, speed = 2.6, yaw = 0.35, spread = 0.95},
		rise = {base = 0.25, amp = 0.3, speed = 7, yaw = 0.4, spread = 1.0},
		fall = {base = 0.95, amp = 0.03, speed = 2.5, yaw = 0.1, spread = 1.05},
		fly = {base = 0.1, amp = 0.5, speed = 6, yaw = 0.9, spread = 1.3},
	}

	local function makeTip(folder)
		local p = newPart(folder, Vector3.new(0.2, 0.2, 0.2))
		p.Transparency = 1
		local a0 = Instance.new("Attachment")
		a0.Position = Vector3.new(0, 0.3, 0)
		a0.Parent = p
		local a1 = Instance.new("Attachment")
		a1.Position = Vector3.new(0, -0.3, 0)
		a1.Parent = p
		local tr = Instance.new("Trail")
		tr.Attachment0 = a0
		tr.Attachment1 = a1
		tr.Lifetime = 0.7
		tr.MinLength = 0.05
		tr.FaceCamera = true
		tr.LightEmission = 0.25
		tr.Color = ColorSequence.new(WHITE, GOLD)
		tr.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1)})
		tr.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})
		tr.Parent = p
		local pe = Instance.new("ParticleEmitter")
		pe.Rate = 9
		pe.Lifetime = NumberRange.new(1.5, 2.6)
		pe.Speed = NumberRange.new(0, 1)
		pe.Acceleration = Vector3.new(0, -2.5, 0)
		pe.Rotation = NumberRange.new(0, 360)
		pe.RotSpeed = NumberRange.new(-90, 90)
		pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0.05)})
		pe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1)})
		pe.Color = ColorSequence.new(WHITE, GOLD)
		pe.LightEmission = 0.25
		pe.Parent = p
		return p
	end

	do
	local RIDGEC = Color3.fromRGB(38, 30, 42)
	local HORN_PTS = {}
	do
		local x, y, z = 0.40, 0.45, 0.04
		local N = 18
		local psi0, curl = math.rad(50), math.rad(-125)
		local total = 1.9
		for i = 0, N do
			local f = i / N
			HORN_PTS[#HORN_PTS + 1] = {x, y, z, 0.40 * (1 - f) ^ 0.9 + 0.04}
			local psi = psi0 + curl * (f ^ 0.9)
			local step = total / N
			x = x + math.cos(psi) * step
			y = y + math.sin(psi) * step
			z = z - 0.01
		end
	end

	local function darkPart(parent, size)
		local p = newPart(parent, size)
		p.Material = Enum.Material.SmoothPlastic
		p.Color = DARKC
		return p
	end

	local function placeCyl(part, a, b, th, extra)
		local len = (b - a).Magnitude
		if len < 0.01 then return end
		part.Size = Vector3.new(len + (extra or 0.08), th, th)
		part.CFrame = CFrame.lookAt(a, b) * CFrame.new(0, 0, -len / 2) * CFrame.Angles(0, math.pi / 2, 0)
	end

	local function newCyl(parent, color)
		local p = darkPart(parent, Vector3.new(1, 0.3, 0.3))
		p.Shape = Enum.PartType.Cylinder
		if color then p.Color = color end
		return p
	end

	local function barGui(parent, ang, radius, w, h, col)
		local rad = math.rad(ang)
		local b = Instance.new("Frame")
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromScale(0.5 + radius * math.sin(rad), 0.5 - radius * math.cos(rad))
		b.Size = UDim2.fromOffset(w, h)
		b.Rotation = ang
		b.BackgroundColor3 = col
		b.BorderSizePixel = 0
		b.Parent = parent
		return b
	end

	local function tintRing(f, col)
		local st = f:FindFirstChildOfClass("UIStroke")
		if st then st.Color = col end
		return f
	end

	local function lineGui(parent, x0, y0, x1, y1, th, col)
		local dx, dy = x1 - x0, y1 - y0
		local line = Instance.new("Frame")
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.Position = UDim2.fromOffset((x0 + x1) / 2, (y0 + y1) / 2)
		line.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), th)
		line.Rotation = math.deg(math.atan2(dy, dx))
		line.BackgroundColor3 = col
		line.BorderSizePixel = 0
		line.Parent = parent
		return line
	end

	local TAIL_N = 14

	function buildAngel(root, hum)
		local s = {attached = {}, conns = {}, horns = {}, shards = {}, orbs = {}, arcs = {}, pulses = {}, nextArc = 0}
		local folder = Instance.new("Folder")
		folder.Name = "Demon"
		folder.Parent = fxFolder
		s.folder = folder

		s.tail = {}
		for i = 1, TAIL_N do s.tail[i] = newCyl(folder) end
		s.spade = newPart(folder, Vector3.new(0.55, 0.55, 0.1))
		s.spade.Color = GOLD
		s.spade2 = darkPart(folder, Vector3.new(0.4, 0.4, 0.14))

		-- ground sigil: rings, pentagram and runes
		s.ring = newPart(folder, Vector3.new(13, 0.05, 13))
		s.ring.Transparency = 1
		local sg = addSurface(s.ring, Enum.NormalId.Top)
		tintRing(ringFrame(sg, 0.99, 10, 0.05), DARKC)
		tintRing(ringFrame(sg, 0.92, 3, 0.15), GOLD)
		tintRing(ringFrame(sg, 0.56, 3, 0.2), DARKC)
		tintRing(ringFrame(sg, 0.40, 2, 0.3), GOLD)
		s.spinA = Instance.new("Frame")
		s.spinA.AnchorPoint = Vector2.new(0.5, 0.5)
		s.spinA.Position = UDim2.fromScale(0.5, 0.5)
		s.spinA.Size = UDim2.fromScale(1, 1)
		s.spinA.BackgroundTransparency = 1
		s.spinA.Parent = sg
		for k = 0, 4 do
			local a0 = math.rad(k * 144)
			local a1 = math.rad(k * 144 + 144)
			local R = 222
			lineGui(s.spinA, 256 + R * math.sin(a0), 256 - R * math.cos(a0), 256 + R * math.sin(a1), 256 - R * math.cos(a1), 7, (k % 2 == 0) and DARKC or GOLD)
		end
		s.spinB = Instance.new("Frame")
		s.spinB.AnchorPoint = Vector2.new(0.5, 0.5)
		s.spinB.Position = UDim2.fromScale(0.5, 0.5)
		s.spinB.Size = UDim2.fromScale(1, 1)
		s.spinB.BackgroundTransparency = 1
		s.spinB.Parent = sg
		for i = 0, 23 do
			local big = (i % 3 == 0)
			barGui(s.spinB, i * 15, 0.455, big and 8 or 4, big and 34 or 18, (i % 2 == 0) and DARKC or GOLD)
		end
		for i = 0, 7 do barGui(s.spinB, i * 45 + 22, 0.30, 10, 30, GOLD) end

		-- expanding pulses on the ground
		for i = 1, 2 do
			local pp = newPart(folder, Vector3.new(4, 0.05, 4))
			pp.Transparency = 1
			local psg = addSurface(pp, Enum.NormalId.Top)
			local rf, rst = ringFrame(psg, 0.98, 8, 0)
			rst.Color = (i == 1) and DARKC or GOLD
			s.pulses[i] = {part = pp, stroke = rst, off = (i - 1) * 0.5}
		end

		-- halo ring above the head
		s.halo = newPart(folder, Vector3.new(3.6, 0.05, 3.6))
		s.halo.Transparency = 1
		for _, face in ipairs({Enum.NormalId.Top, Enum.NormalId.Bottom}) do
			local hsg = addSurface(s.halo, face)
			tintRing(ringFrame(hsg, 0.97, 8, 0), DARKC)
			tintRing(ringFrame(hsg, 0.82, 3, 0.2), GOLD)
			for i = 0, 15 do barGui(hsg, i * 22.5, 0.44, 6, 20, (i % 2 == 0) and DARKC or GOLD) end
		end

		-- orbiting shards
		for i = 1, 14 do
			local p = darkPart(folder, Vector3.new(0.28, 1.0, 0.28))
			if i % 3 == 0 then p.Color = GOLD p.Material = Enum.Material.Neon end
			s.shards[i] = {part = p, ang = i / 14 * 2 * math.pi, r = (i % 2 == 0) and 3.6 or 4.6, h = (i % 4) * 0.7 - 0.3, spd = (i % 2 == 0) and 1.2 or -0.9}
		end

		-- dark lightning arcs
		for i = 1, 3 do
			local segs = {}
			for k = 1, 5 do segs[k] = newPart(folder, Vector3.new(0.12, 0.12, 1)) segs[k].Color = (i == 1) and GOLD or DARKC end
			s.arcs[i] = segs
		end


		for k = 1, 2 do
			local orb = darkPart(folder, Vector3.new(0.7, 0.7, 0.7))
			orb.Shape = Enum.PartType.Ball
			local light = Instance.new("PointLight")
			light.Color = GOLD
			light.Brightness = 2
			light.Range = 10
			light.Parent = orb
			s.orbs[k] = {part = orb, r = 3.4 + k * 1.2}
		end

		local function emitter(props)
			local pe = Instance.new("ParticleEmitter")
			for k, v in pairs(props) do pcall(function() pe[k] = v end) end
			pe.Parent = root
			table.insert(s.attached, pe)
			return pe
		end
		emitter({Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(6, 4, 8)),
			LightEmission = 0, LightInfluence = 0.3, Rate = 22, Speed = NumberRange.new(1, 3), SpreadAngle = Vector2.new(180, 180),
			Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 6)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.35), NumberSequenceKeypoint.new(1, 1)}),
			Lifetime = NumberRange.new(1.6, 2.6), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40), Acceleration = Vector3.new(0, 2, 0)})
		emitter({Texture = "rbxasset://textures/particles/fire_main.dds",
			Color = ColorSequence.new({ColorSequenceKeypoint.new(0, GOLD), ColorSequenceKeypoint.new(0.4, Color3.fromRGB(40, 8, 30)), ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 3, 6))}),
			LightEmission = 0.3, Rate = 34, Speed = NumberRange.new(3, 6), SpreadAngle = Vector2.new(22, 22),
			Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2.4), NumberSequenceKeypoint.new(1, 0.4)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)}),
			Lifetime = NumberRange.new(0.8, 1.4), Acceleration = Vector3.new(0, 6, 0), EmissionDirection = Enum.NormalId.Top})
		emitter({Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(GOLD, Color3.fromRGB(10, 6, 10)),
			LightEmission = 0.6, Rate = 16, Speed = NumberRange.new(2, 6), SpreadAngle = Vector2.new(40, 40),
			Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}),
			Lifetime = NumberRange.new(1, 1.8), Acceleration = Vector3.new(0, 4, 0)})

		-- tilted rune rings around the body
		s.gyros = {}
		for k = 1, 2 do
			local d = (k == 1) and 6.4 or 8.2
			local gp = newPart(folder, Vector3.new(d, 0.05, d))
			gp.Transparency = 1
			for _, face in ipairs({Enum.NormalId.Top, Enum.NormalId.Bottom}) do
				local gsg = addSurface(gp, face)
				tintRing(ringFrame(gsg, 0.98, 6, 0.05), DARKC)
				tintRing(ringFrame(gsg, 0.88, 2, 0.3), GOLD)
				for i = 0, 11 do barGui(gsg, i * 30, 0.43, 6, 22, (i % 2 == 0) and DARKC or GOLD) end
			end
			s.gyros[k] = gp
		end

		-- ground flame ring
		s.flames = {}
		for i = 1, 8 do
			local fp = newPart(folder, Vector3.new(0.2, 0.2, 0.2))
			fp.Transparency = 1
			local fe = Instance.new("ParticleEmitter")
			fe.Texture = "rbxasset://textures/particles/fire_main.dds"
			fe.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, GOLD), ColorSequenceKeypoint.new(0.4, Color3.fromRGB(40, 8, 30)), ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 3, 6))})
			fe.LightEmission = 0.3
			fe.Rate = 12
			fe.Speed = NumberRange.new(2, 4)
			fe.SpreadAngle = Vector2.new(12, 12)
			fe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(1, 0.2)})
			fe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)})
			fe.Lifetime = NumberRange.new(0.6, 1.1)
			fe.Acceleration = Vector3.new(0, 5, 0)
			fe.Parent = fp
			s.flames[i] = fp
		end

		-- spirit wisps with glowing trails
		s.wisps = {}
		for i = 1, 4 do
			local wp = newPart(folder, Vector3.new(0.35, 0.35, 0.35))
			wp.Shape = Enum.PartType.Ball
			wp.Color = GOLD
			local a0 = Instance.new("Attachment")
			a0.Position = Vector3.new(0, 0.15, 0)
			a0.Parent = wp
			local a1 = Instance.new("Attachment")
			a1.Position = Vector3.new(0, -0.15, 0)
			a1.Parent = wp
			local tr = Instance.new("Trail")
			tr.Attachment0 = a0
			tr.Attachment1 = a1
			tr.Lifetime = 0.9
			tr.FaceCamera = true
			tr.LightEmission = 0.4
			tr.Color = ColorSequence.new(GOLD, Color3.fromRGB(8, 6, 10))
			tr.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})
			tr.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})
			tr.Parent = wp
			s.wisps[i] = {part = wp, ph = i / 4 * 2 * math.pi}
		end

		-- body shadow trail
		do
			local a0 = Instance.new("Attachment")
			a0.Position = Vector3.new(0, 1.2, 0)
			a0.Parent = root
			local a1 = Instance.new("Attachment")
			a1.Position = Vector3.new(0, -1.8, 0)
			a1.Parent = root
			local tr = Instance.new("Trail")
			tr.Attachment0 = a0
			tr.Attachment1 = a1
			tr.Lifetime = 0.7
			tr.MinLength = 0.05
			tr.FaceCamera = true
			tr.LightEmission = 0.2
			tr.Color = ColorSequence.new(GOLD, Color3.fromRGB(6, 4, 8))
			tr.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1)})
			tr.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})
			tr.Parent = root
			table.insert(s.attached, a0)
			table.insert(s.attached, a1)
			table.insert(s.attached, tr)
		end
		return s
	end

	function updateAngel(s, root, hum, t)
		local char = root.Parent
		local headPart = char and char:FindFirstChild("Head")
		local head = headPart and headPart.CFrame or (root.CFrame * CFrame.new(0, 1.5, 0))

		-- tail
		local tp = nil
		local lastA, lastB
		for i = 0, TAIL_N do
			local f = i / TAIL_N
			local local3 = Vector3.new(math.sin(t * 2.4 - f * 4) * 0.7 * f, -0.7 + 1.9 * math.sin(f * math.pi * 0.5) - 0.5 * f, 0.55 + f * 3.0)
			local wp = root.CFrame:PointToWorldSpace(local3)
			if tp and i >= 1 then
				placeCyl(s.tail[i], tp, wp, 0.26 * (1 - f) + 0.07, 0.05)
				lastA, lastB = tp, wp
			end
			tp = wp
		end
		if lastA then
			local dir = (lastB - lastA)
			if dir.Magnitude > 0.01 then
				local cf = CFrame.lookAt(lastB, lastB + dir.Unit)
				s.spade.CFrame = cf * CFrame.new(0, 0, -0.3) * CFrame.Angles(0, 0, math.rad(45))
				s.spade2.CFrame = cf * CFrame.new(0, 0, -0.32) * CFrame.Angles(0, 0, math.rad(45))
			end
		end

		-- halo
		s.halo.CFrame = CFrame.new(head.Position + Vector3.new(0, 2.2 + 0.1 * math.sin(t * 2), 0)) * CFrame.Angles(0, t * 1.2, 0) * CFrame.Angles(math.rad(10), 0, 0)

		-- shards
		local center = root.Position + Vector3.new(0, 1.2, 0)
		for _, sh in ipairs(s.shards) do
			local a = sh.ang + t * sh.spd
			local pos = center + Vector3.new(math.cos(a) * sh.r, sh.h + math.sin(t * 2 + sh.ang) * 0.35, math.sin(a) * sh.r)
			sh.part.CFrame = CFrame.lookAt(pos, pos + Vector3.new(-math.sin(a), 0.4, math.cos(a))) * CFrame.Angles(t * 2, 0, 0)
		end

		-- ground
		local footY = root.Position.Y - footOffset(root, hum)
		local gpos = Vector3.new(root.Position.X, footY + 0.06, root.Position.Z)
		s.ring.CFrame = CFrame.new(gpos) * CFrame.Angles(0, t * 0.4, 0)
		s.n = (s.n or 0) + 1
		local slowUI = (s.n % 3 == 0)
		if slowUI then
			s.spinA.Rotation = (t * -25) % 360
			s.spinB.Rotation = (t * 40) % 360
		end
		for _, p in ipairs(s.pulses) do
			local ph = (t * 0.45 + p.off) % 1
			local d = 3 + ph * 22
			p.part.Size = Vector3.new(d, 0.05, d)
			p.part.CFrame = CFrame.new(gpos + Vector3.new(0, 0.02, 0))
			if slowUI then p.stroke.Transparency = ph ^ 1.4 end
		end

		s.gyros[1].CFrame = CFrame.new(center) * CFrame.Angles(0, t * 1.0, 0) * CFrame.Angles(math.rad(70), 0, 0)
		s.gyros[2].CFrame = CFrame.new(center) * CFrame.Angles(0, -t * 1.4, 0) * CFrame.Angles(math.rad(-55), 0, math.rad(20))
		for i, fp in ipairs(s.flames) do
			local a = t * 0.8 + i * math.pi / 4
			fp.CFrame = CFrame.new(gpos + Vector3.new(math.cos(a) * 5.2, 0.3, math.sin(a) * 5.2))
		end
		for _, w in ipairs(s.wisps) do
			local a = t * 1.3 + w.ph
			w.part.CFrame = CFrame.new(center + Vector3.new(math.cos(a) * 5.8, 1.5 + math.sin(t * 2 + w.ph) * 1.6, math.sin(a) * 5.8))
		end
		for i, o in ipairs(s.orbs) do
			local a = t * (1.6 + i * 0.5) * ((i == 1) and 1 or -1)
			o.part.CFrame = CFrame.new(center + Vector3.new(math.cos(a) * o.r, math.sin(a * 1.7) * 1.4, math.sin(a) * o.r))
		end

		-- dark arcs flicker
		if t >= s.nextArc then
			s.nextArc = t + 0.11
			for _, segs in ipairs(s.arcs) do
				local ang = math.random() * 2 * math.pi
				local endp = center + Vector3.new(math.cos(ang) * (2.5 + math.random() * 2.5), math.random() * 3 - 1, math.sin(ang) * (2.5 + math.random() * 2.5))
				local prevp = center
				for k, seg in ipairs(segs) do
					local f = k / #segs
					local nxt = center:Lerp(endp, f) + ((k == #segs) and Vector3.new() or Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 1.1)
					local len = (nxt - prevp).Magnitude
					seg.Size = Vector3.new(0.12, 0.12, len + 0.05)
					seg.CFrame = CFrame.lookAt(prevp, nxt) * CFrame.new(0, 0, -len / 2)
					seg.Transparency = (math.random() < 0.35) and 1 or 0
					prevp = nxt
				end
			end
		end
	end

	end

	function buildGround(root, hum)
		local s = {attached = {}, conns = {}, lastRing = 0, lastRiser = 0}
		local folder = Instance.new("Folder")
		folder.Name = "Ground"
		folder.Parent = fxFolder
		s.folder = folder
		s.circle = buildCircle(folder, 7)
		addStars(s, folder, 6)

		local function makeTrail(y0, y1, lifetime)
			local a0 = Instance.new("Attachment")
			a0.Position = Vector3.new(0, y0, 0)
			a0.Parent = root
			local a1 = Instance.new("Attachment")
			a1.Position = Vector3.new(0, y1, 0)
			a1.Parent = root
			local tr = Instance.new("Trail")
			tr.Attachment0 = a0
			tr.Attachment1 = a1
			tr.Lifetime = lifetime
			tr.MinLength = 0.05
			tr.FaceCamera = true
			tr.LightEmission = 0.25
			tr.Color = ColorSequence.new(WHITE, GOLD)
			tr.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1)})
			tr.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})
			tr.Parent = root
			table.insert(s.attached, a0)
			table.insert(s.attached, a1)
			table.insert(s.attached, tr)
			return tr
		end
		s.stepTrail = makeTrail(-0.2, -2.6, 0.4)
		s.jumpTrail = makeTrail(1.0, -1.0, 0.9)
		s.jumpTrail.Enabled = false

		addSparkles(root, s.attached, 10)
		hookJump(s, root, hum)
		return s
	end

	function updateGround(s, root, hum, t)
		trackFall(s, root)
		updateCircle(s.circle, root, hum, t)
		updateStars(s, root, t)
		local st = hum:GetState()
		s.jumpTrail.Enabled = (st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.Jumping)
		if hum.MoveDirection.Magnitude > 0.1 and st == Enum.HumanoidStateType.Running and t - s.lastRing > 0.5 then
			s.lastRing = t
			spawnRipple(root, hum, 3.5, 0.8)
		end
		if t - s.lastRiser > 1.3 then
			s.lastRiser = t
			spawnRiser(root, hum)
		end
	end
	end

	-- SWORD (R6 only) + ground slam
	do
	local SWORD_POLYS, SWORD_SLICES = {}, {}
	local SLAM_DROP = 18
	local SW_BLADE = 7.6
	do
	local function bez(p0, c, p2, n)
		local pts = {}
		for i = 0, n do
			local u = i / n
			local a, b, d = (1 - u) * (1 - u), 2 * (1 - u) * u, u * u
			pts[#pts + 1] = {a * p0[1] + b * c[1] + d * p2[1], a * p0[2] + b * c[2] + d * p2[2]}
		end
		return pts
	end

	local function thorn(base, ctrl, tip, width, n)
		n = n or 5
		local dx, dy = tip[1] - base[1], tip[2] - base[2]
		local len = math.sqrt(dx * dx + dy * dy)
		local nx, ny = -dy / len, dx / len
		local mx, my = (base[1] + tip[1]) / 2, (base[2] + tip[2]) / 2
		if (ctrl[1] - mx) * nx + (ctrl[2] - my) * ny < 0 then nx, ny = -nx, -ny end
		local outer = bez(base, ctrl, tip, n)
		local inner = bez(tip, {ctrl[1] - nx * width, ctrl[2] - ny * width}, base, n)
		for i = 2, #inner do outer[#outer + 1] = inner[i] end
		return outer
	end

	local function circle(cx, cy, r, n)
		local pts = {}
		for i = 0, n do
			local a = i / n * 2 * math.pi
			pts[#pts + 1] = {cx + math.cos(a) * r, cy + math.sin(a) * r}
		end
		return pts
	end

	local function addPoly(pts, thick, trans, gold, sway)
		table.insert(SWORD_POLYS, {pts = pts, thick = thick, trans = trans, gold = gold, sway = sway})
	end
	local function addBoth(pts, thick, trans, gold)
		addPoly(pts, thick, trans, gold)
		local m = {}
		for i, p in ipairs(pts) do m[i] = {-p[1], p[2]} end
		addPoly(m, thick, trans, gold)
	end
	local function addSlice(y, len, w, th, kind, trans)
		table.insert(SWORD_SLICES, {y = y, len = len, w = w, th = th, kind = kind, trans = trans or 0.03})
	end

	-- blade: solid white slices that taper to a point, with glowing edges
	local B0, BL, NS = 1.45, SW_BLADE - 1.45, 24
	local function bw(u)
		if u < 0.84 then return 0.62 - 0.16 * u end
		return math.max(0.03, 0.49 * (1 - (u - 0.84) / 0.16))
	end
	for i = 1, NS do
		local u0, u1 = (i - 1) / NS, i / NS
		addSlice(B0 + (u0 + u1) / 2 * BL, BL / NS * 1.05, (bw(u0) + bw(u1)) / 2, 0.1, "blade")
	end
	addSlice(B0 + BL * 0.5, BL * 0.9, 1.15, 0.3, "glow", 0.88)
	addSlice(B0 + BL * 0.46, BL * 0.78, 0.07, 0.13, "fuller")
	local left, right = {}, {}
	for i = 0, NS do
		local u = i / NS
		left[#left + 1] = {-bw(u) / 2, B0 + u * BL}
		right[#right + 1] = {bw(u) / 2, B0 + u * BL}
	end
	addPoly(left, 0.035, 0, false)
	addPoly(right, 0.035, 0, false)
	for _, y in ipairs({2.1, 2.6, 3.1}) do
		addPoly({{-0.18, y}, {0, y + 0.2}, {0.18, y}}, 0.035, 0.15, true)
	end

	-- grip, guard, wheat leaves
	addSlice(0.5, 1.0, 0.2, 0.2, "grip")
	addBoth({{0.11, 0}, {0.11, 1.0}}, 0.05, 0, true)
	addPoly({{-0.1, 0}, {0.1, 0.25}, {-0.1, 0.5}, {0.1, 0.75}, {-0.1, 1.0}}, 0.035, 0.2, true)
	addPoly({{0.1, 0}, {-0.1, 0.25}, {0.1, 0.5}, {-0.1, 0.75}, {0.1, 1.0}}, 0.035, 0.2, true)
	addSlice(1.32, 0.18, 1.0, 0.14, "gold")
	addSlice(1.52, 0.1, 0.72, 0.16, "gold")
	addPoly({{0, 0.9}, {0.3, 1.35}, {0, 1.8}, {-0.3, 1.35}, {0, 0.9}}, 0.07, 0.02, true)
	addPoly({{0, 1.05}, {0.16, 1.35}, {0, 1.65}, {-0.16, 1.35}, {0, 1.05}}, 0.045, 0.1, true)
	addPoly(circle(0, 1.35, 0.09, 8), 0.05, 0, false)
	addPoly({{-0.34, 1.6}, {0.34, 1.6}}, 0.05, 0.05, true)
	local armA, armB, armC = {0.28, 1.42}, {1.0, 1.18}, {1.7, 1.8}
	addBoth(thorn(armA, armB, armC, 0.22), 0.06, 0.02, true)
	addBoth(thorn({0.28, 1.3}, {0.95, 0.9}, {1.4, 1.0}, 0.14), 0.05, 0.05, true)
	local arm = bez(armA, armB, armC, 10)
	for _, k in ipairs({3, 5, 7, 9}) do
		local pt = arm[k]
		addBoth(thorn(pt, {pt[1] + 0.28, pt[2] + 0.25}, {pt[1] + 0.12, pt[2] + 0.62}, 0.1, 3), 0.04, 0.05, true)
		addBoth(thorn(pt, {pt[1] + 0.3, pt[2] - 0.12}, {pt[1] + 0.5, pt[2] - 0.45}, 0.08, 3), 0.035, 0.1, true)
	end
	addBoth(thorn({0.05, 1.7}, {0.3, 2.1}, {0.02, 2.65}, 0.12, 4), 0.05, 0.05, true)

	-- pommel: ring, star spikes, bow, tassel
	addPoly(circle(0, -0.42, 0.3, 12), 0.07, 0.02, true)
	addPoly(circle(0, -0.42, 0.17, 8), 0.045, 0.1, true)
	addPoly(circle(0, -0.42, 0.07, 6), 0.05, 0, false)
	for _, deg in ipairs({50, 130, 230, 310}) do
		local a = math.rad(deg)
		addPoly(thorn({math.cos(a) * 0.3, -0.42 + math.sin(a) * 0.3},
			{math.cos(a + 0.25) * 0.55, -0.42 + math.sin(a + 0.25) * 0.55},
			{math.cos(a) * 0.8, -0.42 + math.sin(a) * 0.8}, 0.09, 3), 0.04, 0.05, true)
	end
	addBoth(thorn({0.25, -0.58}, {0.9, -0.3}, {0.78, -0.95}, 0.2), 0.05, 0.05, true)
	addBoth(thorn({0.22, -0.62}, {0.6, -0.95}, {0.42, -1.45}, 0.14, 4), 0.04, 0.1, true)
	addPoly({{0, -0.72}, {0, -1.9}}, 0.035, 0, true, true)
	addPoly({{0, -1.0}, {0.07, -1.12}, {0, -1.24}, {-0.07, -1.12}, {0, -1.0}}, 0.04, 0, true, true)
	addPoly({{0, -1.9}, {0.09, -2.0}, {0, -2.1}, {-0.09, -2.0}, {0, -1.9}}, 0.04, 0, true, true)
	for k = -2, 2 do
		addPoly({{0, -2.05}, {k * 0.1, -2.95 + math.abs(k) * 0.12}}, 0.03, 0.15, false, true)
	end
	end

	local SW_MODES = {
		idle = {tilt = 0, roll = 0, wob = 0.03, shake = 0, sway = 0.4},
		walk = {tilt = 3, roll = 2, wob = 0.05, shake = 0, sway = 0.8},
		rise = {tilt = 14, roll = 4, wob = 0.04, shake = 0, sway = 1.2},
		fall = {tilt = -6, roll = 0, wob = 0.02, shake = 0.05, sway = 1.5},
		fly = {tilt = 78, roll = 0, wob = 0.03, shake = 0, sway = 1.0},
	}

	local function bladePose(pos, dir)
		local ref = math.abs(dir.Y) > 0.95 and Vector3.new(1, 0, 0) or Vector3.new(0, 1, 0)
		local x = ref:Cross(dir).Unit
		return CFrame.fromMatrix(pos, x, dir, x:Cross(dir))
	end

	local function smooth(x)
		x = math.clamp(x, 0, 1)
		return x * x * (3 - 2 * x)
	end

	-- lightning strike
	local UPV = Vector3.new(0, 1, 0)

	local function makeBolt(folder, n, thick, gthick)
		local b = {n = n, core = {}, glow = {}}
		for i = 1, n do
			b.core[i] = newPart(folder, Vector3.new(thick, thick, 1))
			if gthick then
				b.glow[i] = newPart(folder, Vector3.new(gthick, gthick, 1))
				b.glow[i].Color = GOLD
			end
		end
		return b
	end

	local function boltPoints(a, b, n, amp)
		local pts = {a}
		local d = b - a
		local u = d.Unit
		local r = u:Cross(UPV)
		if r.Magnitude < 0.2 then r = u:Cross(Vector3.new(1, 0, 0)) end
		r = r.Unit
		local f = u:Cross(r)
		for i = 1, n - 1 do
			local o = (r * (math.random() - 0.5) + f * (math.random() - 0.5)) * amp * 2
			pts[#pts + 1] = a + d * (i / n) + o
		end
		pts[#pts + 1] = b
		return pts
	end

	local function placeSeg(part, p0, p1, trans)
		local len = (p1 - p0).Magnitude
		if len < 0.01 then
			part.Transparency = 1
			return
		end
		part.Size = Vector3.new(part.Size.X, part.Size.Y, len + 0.05)
		part.CFrame = CFrame.lookAt(p0, p1) * CFrame.new(0, 0, -len / 2)
		part.Transparency = trans
	end

	local function placeBolt(bolt, pts, alpha)
		for i = 1, bolt.n do
			placeSeg(bolt.core[i], pts[i], pts[i + 1], alpha)
			local g = bolt.glow[i]
			if g then placeSeg(g, pts[i], pts[i + 1], 0.85 + 0.15 * alpha) end
		end
	end

	local function discGui(parent, col, thick, spokes, squares)
		local part = newPart(parent, Vector3.new(2, 0.05, 2))
		part.Transparency = 1
		local sg = addSurface(part, Enum.NormalId.Top)
		local holder = Instance.new("Frame")
		holder.AnchorPoint = Vector2.new(0.5, 0.5)
		holder.Position = UDim2.fromScale(0.5, 0.5)
		holder.Size = UDim2.fromScale(1, 1)
		holder.BackgroundTransparency = 1
		holder.BorderSizePixel = 0
		holder.Parent = sg
		local strokes = {}
		local function ring(scale, c, th)
			local f = Instance.new("Frame")
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Position = UDim2.fromScale(0.5, 0.5)
			f.Size = UDim2.fromScale(scale, scale)
			f.BackgroundTransparency = 1
			f.BorderSizePixel = 0
			f.Parent = holder
			local cr = Instance.new("UICorner")
			cr.CornerRadius = UDim.new(0.5, 0)
			cr.Parent = f
			local stroke = Instance.new("UIStroke")
			stroke.Color = c
			stroke.Thickness = th
			stroke.Parent = f
			strokes[#strokes + 1] = stroke
		end
		ring(0.97, col, thick)
		if spokes then
			ring(0.74, WHITE, thick * 0.5)
			ring(0.42, GOLD, thick * 0.6)
			for i = 0, 5 do
				local b = Instance.new("Frame")
				b.AnchorPoint = Vector2.new(0.5, 0.5)
				b.Position = UDim2.fromScale(0.5, 0.5)
				b.Size = UDim2.fromScale(0.012, 0.94)
				b.Rotation = i * 30
				b.BackgroundColor3 = (i % 2 == 0) and GOLD or WHITE
				b.BackgroundTransparency = 0.1
				b.BorderSizePixel = 0
				b.Parent = holder
			end
		end
		if squares then
			for i = 0, 1 do
				local f = Instance.new("Frame")
				f.AnchorPoint = Vector2.new(0.5, 0.5)
				f.Position = UDim2.fromScale(0.5, 0.5)
				f.Size = UDim2.fromScale(0.6, 0.6)
				f.Rotation = i * 45
				f.BackgroundTransparency = 1
				f.BorderSizePixel = 0
				f.Parent = holder
				local stroke = Instance.new("UIStroke")
				stroke.Color = (i == 0) and WHITE or GOLD
				stroke.Thickness = thick * 0.45
				stroke.Parent = f
				strokes[#strokes + 1] = stroke
			end
		end
		return {part = part, holder = holder, strokes = strokes}
	end

	local function fxToast(msg)
		pcall(function()
			warn("[FEMME] " .. tostring(msg))
			local lb = Instance.new("TextLabel")
			lb.Size = UDim2.new(0.8, 0, 0, 40)
			lb.Position = UDim2.new(0.1, 0, 0, 80)
			lb.BackgroundColor3 = Color3.fromRGB(20, 4, 14)
			lb.BackgroundTransparency = 0.2
			lb.TextColor3 = Color3.fromRGB(255, 150, 190)
			lb.TextWrapped = true
			lb.TextSize = 12
			lb.Font = Enum.Font.Code
			lb.Text = "FX error (screenshot this): " .. tostring(msg)
			lb.ZIndex = 950
			lb.Parent = gui
			game:GetService("Debris"):AddItem(lb, 12)
		end)
	end

	local function buildTele(s, G)
		local folder = Instance.new("Folder")
		folder.Name = "Tele"
		folder.Parent = s.folder
		local d = discGui(folder, GOLD, 10, true, true)
		d.folder = folder
		d.G = G
		return d
	end

	local function stepTele(d, prog, t)
		local size = 2 + 17 * smooth(prog)
		d.part.Size = Vector3.new(size, 0.05, size)
		d.part.CFrame = CFrame.new(d.G + UPV * 0.15)
		d.n = (d.n or 0) + 1
		if d.n % 3 == 0 then
			d.holder.Rotation = t * 70
			for _, st in ipairs(d.strokes) do st.Transparency = 0.45 - 0.35 * prog end
		end
	end

	local function buildStrike(s, G)
		local folder = Instance.new("Folder")
		folder.Name = "Strike"
		folder.Parent = s.folder
		local st = {folder = folder, G = G, branches = {}, forks = {}, crawl = {}, arcs = {}, rings = {}, rays = {}, debris = {}, flank = {}, pending = {}, spikes = {}, flames = {}}
		local function try(name, fn)
			local ok, e = pcall(fn)
			if not ok and not st.err then
				st.err = "build " .. name .. ": " .. tostring(e)
				fxToast(st.err)
			end
		end
		try("bolts", function()
		st.main = makeBolt(folder, 14, 0.3, 1.1)
		for i = 1, 5 do st.flank[i] = makeBolt(folder, 10, 0.2, 0.6) end
		for i = 1, 8 do
			st.branches[i] = makeBolt(folder, 5, 0.12)
			st.forks[i] = makeBolt(folder, 3, 0.07)
		end
		for i = 1, 18 do st.crawl[i] = makeBolt(folder, 7, 0.15) end
		for j = 1, 5 do
			local segs = {}
			for i = 1, 14 do segs[i] = newPart(folder, Vector3.new(0.18, 0.18, 1)) end
			st.arcs[j] = segs
		end
		local cols = {WHITE, GOLD, WHITE, GOLD}
		for i = 1, 4 do
			local d = discGui(folder, cols[i], i == 1 and 20 or 10, false, false)
			st.rings[i] = d
		end
		st.circle = discGui(folder, GOLD, 12, true, true)
		for i = 1, 10 do
			local ray = newPart(folder, Vector3.new(4, 0.09, 0.09))
			ray.Color = (i % 2 == 0) and GOLD or WHITE
			st.rays[i] = {part = ray, ang = i / 10 * 2 * math.pi + math.random() * 0.3, len = 14 + math.random() * 16}
		end
		for i = 1, 44 do
			local sz = 0.2 + math.random() * 0.45
			local p = newPart(folder, Vector3.new(sz, sz, sz))
			p.Color = (i % 3 == 0) and GOLD or WHITE
			local a = math.random() * 2 * math.pi
			local vh = 4 + math.random() * 10
			st.debris[i] = {part = p, v = Vector3.new(math.cos(a) * vh, 12 + math.random() * 16, math.sin(a) * vh), spin = Vector3.new(math.random() * 8, math.random() * 8, math.random() * 8)}
		end
		end)
		try("shells", function()
		st.pillar = newPart(folder, Vector3.new(70, 3, 3))
		st.pillarIn = newPart(folder, Vector3.new(70, 1.4, 1.4))
		st.pillarIn.Color = GOLD
		st.shell = newPart(folder, Vector3.new(2, 2, 2))
		st.shell.Shape = Enum.PartType.Ball
		st.shell2 = newPart(folder, Vector3.new(2, 2, 2))
		st.shell2.Shape = Enum.PartType.Ball
		st.shell2.Color = GOLD
		end)
		try("spikes", function()
		st.spikes = {}
		for i = 1, 16 do
			local w = Instance.new("WedgePart")
			w.Anchored = true
			w.CanCollide = false
			w.CanQuery = false
			w.CanTouch = false
			w.CastShadow = false
			w.Material = Enum.Material.SmoothPlastic
			w.Color = (i % 4 == 0) and GOLD or DARKC
			w.Size = Vector3.new(0.9, 0.1, 0.9)
			w.Parent = folder
			st.spikes[i] = {part = w, ang = math.random() * 2 * math.pi, r = 5 + math.random() * 10, h = 4 + math.random() * 6, delay = math.random() * 0.15, lean = (math.random() - 0.5) * 0.5, yaw = math.random() * 6.28}
		end
		st.flames = {}
		for i = 1, 6 do
			local fp = newPart(folder, Vector3.new(0.2, 0.2, 0.2))
			fp.Transparency = 1
			local a = i / 6 * 2 * math.pi
			fp.CFrame = CFrame.new(G + Vector3.new(math.cos(a) * 8, 0.3, math.sin(a) * 8))
			local fe = Instance.new("ParticleEmitter")
			fe.Texture = "rbxasset://textures/particles/fire_main.dds"
			fe.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, GOLD), ColorSequenceKeypoint.new(0.4, Color3.fromRGB(40, 8, 30)), ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 3, 6))})
			fe.LightEmission = 0.3
			fe.Enabled = false
			fe.Rate = 45
			fe.Speed = NumberRange.new(6, 12)
			fe.SpreadAngle = Vector2.new(14, 14)
			fe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 0.5)})
			fe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)})
			fe.Lifetime = NumberRange.new(0.7, 1.3)
			fe.Acceleration = Vector3.new(0, 8, 0)
			fe.Parent = fp
			st.flames[i] = fe
		end
		st.circle2 = discGui(folder, GOLD, 8, true, true)
		end)
		try("extra", function()
		st.cracks = {}
		for i = 1, 10 do
			local c = newPart(folder, Vector3.new(0.35, 0.05, 1))
			c.Color = GOLD
			st.cracks[i] = {part = c, ang = (i / 10) * 2 * math.pi + (math.random() - 0.5) * 0.3, len = 8 + math.random() * 14}
		end
		st.rocks = {}
		for i = 1, 14 do
			local d = newPart(folder, Vector3.new(0.5, 0.5, 0.5))
			d.Material = Enum.Material.Slate
			d.Color = Color3.fromRGB(24, 20, 28)
			local a = math.random() * 2 * math.pi
			local sp = 8 + math.random() * 14
			st.rocks[i] = {part = d, v = Vector3.new(math.cos(a) * sp * 0.6, 18 + math.random() * 16, math.sin(a) * sp * 0.6),
				rx = (math.random() - 0.5) * 8, ry = (math.random() - 0.5) * 8, rz = (math.random() - 0.5) * 8, size = 0.4 + math.random() * 0.8}
		end
		end)
		try("emit", function()
		st.emit = newPart(folder, Vector3.new(0.2, 0.2, 0.2))
		st.emit.Transparency = 1
		st.emit.CFrame = CFrame.new(G + UPV * 0.3)
		local light = Instance.new("PointLight")
		light.Color = GOLD
		light.Range = 45
		light.Brightness = 10
		light.Parent = st.emit
		st.light = light
		light.Brightness = 0

		st.pending = {}
		local function emitter(props, count)
			local pe = Instance.new("ParticleEmitter")
			pe.Enabled = false
			for k, v in pairs(props) do pcall(function() pe[k] = v end) end
			pe.Parent = st.emit
			st.pending[#st.pending + 1] = {pe, count}
		end
		emitter({Lifetime = NumberRange.new(0.5, 1.2), Speed = NumberRange.new(14, 36), SpreadAngle = Vector2.new(75, 75),
			Acceleration = Vector3.new(0, -45, 0), Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.32), NumberSequenceKeypoint.new(1, 0)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}),
			Color = ColorSequence.new(WHITE), LightEmission = 0.25}, 80)
		emitter({Lifetime = NumberRange.new(0.6, 1.4), Speed = NumberRange.new(10, 30), SpreadAngle = Vector2.new(90, 90),
			Acceleration = Vector3.new(0, -38, 0), Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.26), NumberSequenceKeypoint.new(1, 0)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}),
			Color = ColorSequence.new(GOLD), LightEmission = 0.25}, 50)
		emitter({Lifetime = NumberRange.new(0.8, 1.5), Speed = NumberRange.new(30, 55), SpreadAngle = Vector2.new(14, 14),
			Acceleration = Vector3.new(0, -50, 0), Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.22), NumberSequenceKeypoint.new(1, 0)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}),
			Color = ColorSequence.new(WHITE, GOLD), LightEmission = 0.25}, 40)
		emitter({Texture = "rbxasset://textures/particles/smoke_main.dds", Lifetime = NumberRange.new(1.2, 2.2), Speed = NumberRange.new(4, 12),
			SpreadAngle = Vector2.new(180, 20), Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 10)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1)}),
			Color = ColorSequence.new(Color3.fromRGB(14, 10, 16)), LightEmission = 0.0, Rotation = NumberRange.new(0, 360)}, 50)
		emitter({Texture = "rbxasset://textures/particles/sparkles_main.dds", Lifetime = NumberRange.new(1.6, 2.6), Speed = NumberRange.new(3, 9),
			SpreadAngle = Vector2.new(50, 50), Acceleration = Vector3.new(0, 5, 0), Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}),
			Color = ColorSequence.new(GOLD), LightEmission = 0.6}, 36)
		end)
		for _, d in ipairs(folder:GetDescendants()) do
			if d:IsA("BasePart") then d.Transparency = 1
			elseif d:IsA("SurfaceGui") then d.Enabled = false end
		end
		return st
	end

	local function igniteStrike(st)
		st.lit = true
		for _, d in ipairs(st.folder:GetDescendants()) do
			if d:IsA("SurfaceGui") then d.Enabled = true end
		end
		for _, pr in ipairs(st.pending) do pcall(function() pr[1]:Emit(pr[2]) end) end
		pcall(function()
			local fl = Instance.new("Frame")
			fl.Size = UDim2.fromScale(1, 1)
			fl.BackgroundColor3 = Color3.fromRGB(30, 4, 20)
			fl.BackgroundTransparency = 0.45
			fl.BorderSizePixel = 0
			fl.ZIndex = 900
			fl.Parent = gui
			TweenService:Create(fl, TweenInfo.new(0.55), {BackgroundTransparency = 1}):Play()
			game:GetService("Debris"):AddItem(fl, 0.7)
		end)
	end

	local function stepStrike(st, age, s)
		local G = st.G
		st.f = (st.f or 0) + 1
		local doBolts = (st.f % 2 == 0) or st.f <= 2
		local doUI = (st.f % 3 == 0) or st.f <= 2
		local function try(name, fn)
			local ok, e = pcall(fn)
			if not ok and not st.err then
				st.err = name .. ": " .. tostring(e)
				fxToast(st.err)
			end
		end
		try("flick", function()
		if age < 1.15 and (not st.nextFlick or age >= st.nextFlick) then
			st.nextFlick = age + 0.045
			local top = G + Vector3.new(math.random(-2, 2), 58, math.random(-2, 2))
			st.mainPts = boltPoints(top, G, 14, 2.0)
			st.flPts = {}
			for i = 1, #st.flank do
				local ang = math.random() * 2 * math.pi
				local rr = 4 + math.random() * 9
				local ground = G + Vector3.new(math.cos(ang) * rr, 0.1, math.sin(ang) * rr)
				local sky = ground + Vector3.new(math.random(-6, 6), 50, math.random(-6, 6))
				st.flPts[i] = boltPoints(sky, ground, 10, 1.7)
			end
			st.brPts, st.fkPts = {}, {}
			for i = 1, #st.branches do
				local a = st.mainPts[math.random(3, 12)]
				local dir = Vector3.new(math.random() - 0.5, -math.random() * 0.8 - 0.1, math.random() - 0.5).Unit
				local bp = boltPoints(a, a + dir * (4 + math.random() * 6), 5, 0.8)
				st.brPts[i] = bp
				local b = bp[math.random(2, 4)]
				local d2 = Vector3.new(math.random() - 0.5, -math.random() * 0.6, math.random() - 0.5).Unit
				st.fkPts[i] = boltPoints(b, b + d2 * (2 + math.random() * 3), 3, 0.4)
			end
			st.crPts = {}
			local grow = math.min(1, 0.3 + age * 5)
			for i = 1, #st.crawl do
				local ang = (i / #st.crawl) * 2 * math.pi + math.random() * 0.3
				local len = (6 + math.random() * 8) * grow
				st.crPts[i] = boltPoints(G + UPV * 0.2, G + Vector3.new(math.cos(ang) * len, 0.2, math.sin(ang) * len), 7, 0.6)
			end
		end
		end)
		local base = math.clamp((age - 0.18) / 0.95, 0, 1) ^ 1.3
		local alpha = math.clamp(base - ((math.random() < 0.2) and 0.35 or 0) + ((math.random() < 0.1) and -0.2 or 0), 0, 1)
		try("bolts", function()
		if st.mainPts and doBolts then
			placeBolt(st.main, st.mainPts, alpha)
			for i, b in ipairs(st.flank) do placeBolt(b, st.flPts[i], math.clamp(alpha + 0.2, 0, 1)) end
			for i = 1, #st.branches do
				placeBolt(st.branches[i], st.brPts[i], alpha)
				placeBolt(st.forks[i], st.fkPts[i], math.clamp(alpha + 0.1, 0, 1))
			end
			for i, cr in ipairs(st.crawl) do placeBolt(cr, st.crPts[i], math.clamp(base * 0.9, 0, 1)) end
		end
		end)
		try("arcs", function()
		for j, segs in ipairs(st.arcs) do
			if doBolts then
			local r = 2.5 + age * (14 + j * 4.5)
			local a0 = j * 1.3 + age * ((j % 2 == 0) and -3 or 4)
			local tr = 0.1 + 0.9 * math.clamp(age / (0.7 + j * 0.08), 0, 1)
			for i, seg in ipairs(segs) do
				local ang0 = a0 + 3.6 * (i - 1) / #segs
				local ang1 = a0 + 3.6 * i / #segs
				placeSeg(seg, G + Vector3.new(math.cos(ang0) * r, 0.15, math.sin(ang0) * r), G + Vector3.new(math.cos(ang1) * r, 0.15, math.sin(ang1) * r), tr)
			end
			end
		end
		end)
		try("rings", function()
		local delays, rates = {0, 0.08, 0.18, 0.3}, {46, 34, 24, 60}
		for i, d in ipairs(st.rings) do
			local a = math.max(0, age - delays[i])
			local size = 2 + a * rates[i]
			d.part.Size = Vector3.new(size, 0.05, size)
			d.part.CFrame = CFrame.new(G + UPV * (0.1 + i * 0.01))
			if doUI then
				for _, sk in ipairs(d.strokes) do sk.Transparency = math.clamp(a / 0.75, 0, 1) end
				if age < delays[i] then for _, sk in ipairs(d.strokes) do sk.Transparency = 1 end end
			end
		end
		local cs = 3 + 22 * smooth(age / 0.4)
		st.circle.part.Size = Vector3.new(cs, 0.05, cs)
		st.circle.part.CFrame = CFrame.new(G + UPV * 0.2)
		if doUI then
			st.circle.holder.Rotation = age * 90
			for _, sk in ipairs(st.circle.strokes) do sk.Transparency = math.clamp((age - 0.6) / 0.6, 0, 1) end
		end
		end)
		try("rays", function()
		for _, ry in ipairs(st.rays) do
			local len = (6 + (ry.len - 6) * math.clamp(age / 0.45, 0, 1))
			ry.part.Size = Vector3.new(len, 0.09, 0.09)
			ry.part.CFrame = CFrame.new(G + UPV * 0.25) * CFrame.Angles(0, ry.ang, 0) * CFrame.new(len / 2 + 1, 0, 0)
			ry.part.Transparency = 0.1 + 0.9 * math.clamp(age / 0.95, 0, 1)
		end
		for _, db in ipairs(st.debris) do
			local pos = G + db.v * age + Vector3.new(0, -30 * age * age, 0) + UPV * 0.4
			db.part.CFrame = CFrame.new(pos) * CFrame.Angles(db.spin.X * age, db.spin.Y * age, db.spin.Z * age)
			db.part.Transparency = math.clamp((age - 0.7) / 0.6, 0, 1)
		end
		end)
		try("pillar", function()
		local pw = 3.4 * (1 - smooth(age / 0.7)) + 0.3
		local ptr = 0.05 + 0.95 * math.clamp(age / 0.85, 0, 1)
		st.pillar.Size = Vector3.new(70, pw, pw)
		st.pillar.CFrame = CFrame.new(G + UPV * 35) * CFrame.Angles(0, 0, math.pi / 2)
		st.pillar.Transparency = ptr
		st.pillarIn.Size = Vector3.new(70, pw * 0.45, pw * 0.45)
		st.pillarIn.CFrame = st.pillar.CFrame
		st.pillarIn.Transparency = math.clamp(ptr - 0.1, 0, 1)
		local d1 = 2 + 18 * math.min(age / 0.35, 1)
		st.shell.Size = Vector3.new(d1, d1, d1)
		st.shell.CFrame = CFrame.new(G + UPV * 1.0)
		st.shell.Transparency = 0.25 + 0.75 * math.clamp(age / 0.4, 0, 1)
		local d2 = 2 + 30 * math.min(age / 0.6, 1)
		st.shell2.Size = Vector3.new(d2, d2, d2)
		st.shell2.CFrame = CFrame.new(G + UPV * 1.0)
		st.shell2.Transparency = 0.6 + 0.4 * math.clamp(age / 0.6, 0, 1)
		st.light.Brightness = 10 * math.max(0, 1 - age / 0.8)
		end)
		try("spikes", function()
		for _, sp in ipairs(st.spikes) do
			local a = math.max(0, age - sp.delay)
			local grow = (a < 0.25) and (a / 0.25) or (1 - math.clamp((a - 0.7) / 0.5, 0, 1))
			local h = math.max(0.1, sp.h * grow)
			sp.part.Size = Vector3.new(0.9, h, 0.9)
			local base = G + Vector3.new(math.cos(sp.ang) * sp.r, h / 2 - 0.3, math.sin(sp.ang) * sp.r)
			sp.part.CFrame = CFrame.new(base) * CFrame.Angles(0, sp.yaw, 0) * CFrame.Angles(sp.lean, 0, 0)
			sp.part.Transparency = (a <= 0) and 1 or 0
		end
		for _, fe in ipairs(st.flames) do fe.Enabled = age < 1.1 end
		local c2 = 4 + 40 * smooth(age / 0.5)
		st.circle2.part.Size = Vector3.new(c2, 0.05, c2)
		st.circle2.part.CFrame = CFrame.new(G + UPV * 0.15)
		if doUI then
			st.circle2.holder.Rotation = -age * 60
			for _, sk in ipairs(st.circle2.strokes) do sk.Transparency = math.clamp((age - 0.7) / 0.6, 0, 1) end
		end
		end)
		try("extra", function()
		for _, c in ipairs(st.cracks or {}) do
			local len = math.max(0.1, c.len * smooth(math.clamp(age / 0.35, 0, 1)))
			local dir = Vector3.new(math.cos(c.ang), 0, math.sin(c.ang))
			local from = G + UPV * 0.12
			c.part.Size = Vector3.new(0.35, 0.05, len)
			c.part.CFrame = CFrame.lookAt(from + dir * (len / 2), from + dir * len)
			c.part.Transparency = (age <= 0) and 1 or math.clamp((age - 0.85) / 0.45, 0, 1)
		end
		for _, d in ipairs(st.rocks or {}) do
			local pos = G + UPV * 0.3 + d.v * age + Vector3.new(0, -30 * age * age, 0)
			if pos.Y < G.Y + 0.2 then pos = Vector3.new(pos.X, G.Y + 0.2, pos.Z) end
			d.part.Size = Vector3.new(d.size, d.size, d.size)
			d.part.CFrame = CFrame.new(pos) * CFrame.Angles(age * d.rx, age * d.ry, age * d.rz)
			d.part.Transparency = (age <= 0) and 1 or math.clamp((age - 0.95) / 0.35, 0, 1)
		end
		end)
		try("camera", function()
		local cam = workspace.CurrentCamera
		if cam and s then
			if not s.fov0 then s.fov0 = cam.FieldOfView end
			if age < 0.7 then
				cam.FieldOfView = s.fov0 + 16 * math.exp(-age * 6) * math.min(1, age * 30)
			else
				cam.FieldOfView = s.fov0
			end
		end
		end)
		if s and s.hum then
			local amp = 0.7 * math.exp(-age * 4)
			pcall(function() s.hum.CameraOffset = Vector3.new((math.random() - 0.5) * amp, (math.random() - 0.5) * amp, 0) end)
		end
	end

	function buildSword(root, hum)
		local s = {attached = {}, conns = {}, sword = {}, slices = {}, stars = {}, kick = 0, land = 0, hum = hum}
		table.insert(s.conns, {Disconnect = function()
			pcall(function() hum.CameraOffset = Vector3.new() end)
			pcall(function() local cam = workspace.CurrentCamera if cam and s.fov0 then cam.FieldOfView = s.fov0 end end)
		end})
		s.p = {tilt = 0, roll = 0, wob = 0.03, shake = 0, sway = 0.4}
		local folder = Instance.new("Folder")
		folder.Name = "Sword"
		folder.Parent = fxFolder
		s.folder = folder
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {root.Parent, fxFolder}
		s.params = params

		for _, def in ipairs(SWORD_POLYS) do
			local segs = {}
			for i = 1, #def.pts - 1 do
				local seg = newPart(folder, Vector3.new(def.thick, def.thick, 1))
				seg.Transparency = def.trans
				if def.gold then seg.Color = GOLD end
				segs[i] = seg
			end
			table.insert(s.sword, {pts = def.pts, thick = def.thick, segs = segs, sway = def.sway})
		end
		for _, def in ipairs(SWORD_SLICES) do
			local part = newPart(folder, Vector3.new(def.w, def.len, def.th))
			part.Transparency = def.trans
			if def.kind == "gold" then part.Color = GOLD
			elseif def.kind == "fuller" then part.Color = Color3.fromRGB(40, 34, 48)
			elseif def.kind == "grip" then part.Color = Color3.fromRGB(30, 26, 34) end
			table.insert(s.slices, {part = part, y = def.y, w = def.w, len = def.len, th = def.th, glow = def.kind == "glow"})
		end
		for i = 1, 6 do
			local st = makeStar(folder, (i % 2 == 0) and GOLD or WHITE)
			st.phase = i * 1.3
			table.insert(s.stars, st)
		end

		local tip = newPart(folder, Vector3.new(0.2, 0.2, 0.2))
		tip.Transparency = 1
		local a0 = Instance.new("Attachment")
		a0.Position = Vector3.new(0.3, 0, 0)
		a0.Parent = tip
		local a1 = Instance.new("Attachment")
		a1.Position = Vector3.new(-0.3, 0, 0)
		a1.Parent = tip
		local tr = Instance.new("Trail")
		tr.Attachment0 = a0
		tr.Attachment1 = a1
		tr.Lifetime = 0.6
		tr.MinLength = 0.05
		tr.FaceCamera = true
		tr.LightEmission = 0.25
		tr.Color = ColorSequence.new(WHITE, GOLD)
		tr.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1)})
		tr.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})
		tr.Parent = tip
		local pe = Instance.new("ParticleEmitter")
		pe.Rate = 14
		pe.Lifetime = NumberRange.new(0.8, 1.4)
		pe.Speed = NumberRange.new(0.5, 2)
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.Acceleration = Vector3.new(0, 2, 0)
		pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0)})
		pe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})
		pe.Color = ColorSequence.new(WHITE, GOLD)
		pe.LightEmission = 0.25
		pe.Parent = tip
		local light = Instance.new("PointLight")
		light.Color = GOLD
		light.Brightness = 1.2
		light.Range = 10
		light.Parent = tip

		local mid = newPart(folder, Vector3.new(0.2, 0.2, 0.2))
		mid.Transparency = 1
		local pe2 = Instance.new("ParticleEmitter")
		pe2.Rate = 8
		pe2.Lifetime = NumberRange.new(1, 1.8)
		pe2.Speed = NumberRange.new(0.3, 1.2)
		pe2.SpreadAngle = Vector2.new(180, 180)
		pe2.Acceleration = Vector3.new(0, 1.5, 0)
		pe2.Rotation = NumberRange.new(0, 360)
		pe2.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 0)})
		pe2.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})
		pe2.Color = ColorSequence.new(GOLD)
		pe2.LightEmission = 0.25
		pe2.Parent = mid
		s.tip, s.pe, s.light, s.mid = tip, pe, light, mid

		pcall(function()
			local function bodyEm(tex, col, rate, life, size, sp, lem)
				local e = Instance.new("ParticleEmitter")
				e.Texture = tex
				e.Rate = 0
				e.Lifetime = NumberRange.new(life * 0.7, life)
				e.Speed = NumberRange.new(sp * 0.5, sp)
				e.SpreadAngle = Vector2.new(30, 30)
				e.Acceleration = Vector3.new(0, 3, 0)
				e.Rotation = NumberRange.new(0, 360)
				e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, size), NumberSequenceKeypoint.new(1, 0)})
				e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)})
				e.Color = ColorSequence.new(col)
				e.LightEmission = lem
				pcall(function() e.Shape = Enum.ParticleEmitterShape.Cylinder end)
				pcall(function() e.ShapeInOut = Enum.ParticleEmitterShapeInOut.Surface end)
				e.Parent = root
				return {e = e, rate = rate}
			end
			s.body = {
				bodyEm("rbxasset://textures/particles/sparkles_main.dds", GOLD, 40, 1.6, 0.7, 5, 0.6),
				bodyEm("rbxasset://textures/particles/smoke_main.dds", Color3.fromRGB(14, 10, 16), 18, 1.8, 3, 2.5, 0),
				bodyEm("rbxasset://textures/particles/fire_main.dds", GOLD, 22, 1.1, 2, 3.5, 0.3),
			}
			local bl = Instance.new("PointLight")
			bl.Color = GOLD
			bl.Range = 14
			bl.Brightness = 0
			bl.Parent = root
			s.bodyLight = bl
			table.insert(s.attached, bl)
			for _, b in ipairs(s.body) do table.insert(s.attached, b.e) end
		end)

		table.insert(s.conns, hum.StateChanged:Connect(function(old, new)
			if new == Enum.HumanoidStateType.Jumping then
				s.kick = 1
				pe:Emit(16)
			elseif new == Enum.HumanoidStateType.Landed then
				s.land = 1
				pe:Emit(10)
			end
		end))
		return s
	end

	function updateSword(s, root, hum, t)
		local dt = s.lastT and math.clamp(t - s.lastT, 0, 0.1) or 0.016
		s.lastT = t

		local mode = wingMode(hum, root)
		local p = s.p
		local k = math.min(1, dt * 5)
		for key, v in pairs(SW_MODES[mode]) do
			p[key] = p[key] + (v - p[key]) * k
		end
		s.kick = math.max(0, s.kick - dt * 2.2)
		s.land = math.max(0, s.land - dt * 3)

		local air = hum.FloorMaterial == Enum.Material.Air
		if air then
			s.peakY = math.max(s.peakY or root.Position.Y, root.Position.Y)
		else
			if s.wasAir and s.peakY and s.peakY - root.Position.Y >= SLAM_DROP then s.req = true end
			s.peakY = root.Position.Y
		end
		s.wasAir = air

		local wob = p.wob * math.sin(t * 2.1)
		local shake = p.shake * math.sin(t * 31)
		local rotOnly = root.CFrame - root.CFrame.Position
		-- resting spot: diagonally across the back, handle over the right shoulder
		local backCF = CFrame.new(root.Position) * rotOnly
			* CFrame.new(0.95, 2.2 + 0.05 * math.sin(t * 1.6), 0.8)
			* CFrame.Angles(0, 0, math.rad(144) + wob + shake)
		local swordCF = backCF
		local charge = 0
		local sc = 0.55

		if s.req and not s.sl then
			local look = root.CFrame.LookVector
			local fl = Vector3.new(look.X, 0, look.Z)
			if fl.Magnitude < 0.05 then fl = Vector3.new(0, 0, -1) end
			local F = root.Position + fl.Unit * 6 + Vector3.new(0, 14, 0)
			local res = workspace:Raycast(F, Vector3.new(0, -90, 0), s.params)
			local G = res and res.Position or (root.Position - Vector3.new(0, 3, 0))
			s.sl = {age = 0, F = F, G = G}
		end
		s.req = false

		if s.sl then
			local sl = s.sl
			sl.age = sl.age + dt
			local a = sl.age
			local down = Vector3.new(0, -1, 0)
			local Fpose = bladePose(sl.F, down)
			local Gpose = bladePose(sl.G + UPV * (SW_BLADE - 0.4), down)
			if a < 0.7 then
				local e = smooth(a / 0.7)
				sc = 0.55 + 0.45 * e
				swordCF = CFrame.new(0, math.sin(math.pi * e) * 1.5, 0) * backCF:Lerp(Fpose, e) * CFrame.Angles(0, 2 * math.pi * e, 0)
			elseif a < 1.05 then
				charge = (a - 0.7) / 0.35
				sc = 1
				if not sl.tele then sl.tele = buildTele(s, sl.G) end
				stepTele(sl.tele, charge, t)
				if a >= 0.85 and not sl.strike and not sl.done then
					local okB, res = pcall(buildStrike, s, sl.G)
					if okB then sl.strike = res else sl.done = true fxToast(res) end
				end
				swordCF = CFrame.new(0, math.sin(a * 9) * 0.15, 0) * Fpose * CFrame.Angles(0, a * 4, 0)
			elseif a < 1.2 then
				local e = ((a - 1.05) / 0.15)
				e = e * e
				swordCF = Fpose:Lerp(Gpose, e)
				charge = 1
				sc = 1
				if sl.tele then stepTele(sl.tele, 1, t) end
			else
				if sl.tele then
					sl.tele.folder:Destroy()
					sl.tele = nil
				end
				if not sl.strike and not sl.done then
					local okB, res = pcall(buildStrike, s, sl.G)
					if okB then sl.strike = res else sl.done = true fxToast(res) end
				end
				if sl.strike and not sl.strike.lit then igniteStrike(sl.strike) end
				local age = a - 1.2
				sc = 1
				if a < 2.4 then
					local vib = 0.2 * math.exp(-age * 6) * math.sin(age * 60)
					swordCF = Gpose * CFrame.new(vib, 0, 0)
					if sl.strike then
						local okS = pcall(stepStrike, sl.strike, age, s)
						if not okS then
							pcall(function() sl.strike.folder:Destroy() end)
							sl.strike = nil
							sl.done = true
							fxToast("slam step")
						end
					end
				else
					if sl.strike then
						local okS = pcall(stepStrike, sl.strike, age, s)
						if not okS then
							pcall(function() sl.strike.folder:Destroy() end)
							sl.strike = nil
							sl.done = true
						end
					end
					local e = smooth((a - 2.4) / 0.6)
					sc = 1 - 0.45 * e
					swordCF = CFrame.new(0, math.sin(math.pi * e) * 3, 0) * Gpose:Lerp(backCF, e) * CFrame.Angles(0, 4 * math.pi * e, 0)
				end
				if age > 1.35 and sl.strike then
					sl.strike.folder:Destroy()
					sl.strike = nil
					pcall(function() hum.CameraOffset = Vector3.new() end)
					sl.done = true
				end
			end
			if a >= 3.0 then
				if sl.strike then sl.strike.folder:Destroy() end
				pcall(function() hum.CameraOffset = Vector3.new() end)
				s.sl = nil
				s.bodyStart = t
				swordCF = backCF
				sc = 0.55
			end
		end

		local function sw(poly, x, y)
			if poly.sway then
				local h = math.max(0, -y - 0.7)
				local w = p.sway * (0.6 * math.sin(t * 2.2) + 0.3 * math.sin(t * 3.7 + 1))
				return x + w * (h ^ 1.3) * 0.2
			end
			return x
		end

		for _, poly in ipairs(s.sword) do
			local wp = {}
			for i, pt in ipairs(poly.pts) do
				wp[i] = swordCF:PointToWorldSpace(Vector3.new(sw(poly, pt[1], pt[2]) * sc, pt[2] * sc, 0))
			end
			for i = 1, #poly.pts - 1 do
				local a, b = wp[i], wp[i + 1]
				local len = (b - a).Magnitude
				if len > 0.01 then
					local seg = poly.segs[i]
					local th = poly.thick * (0.55 + 0.45 * sc)
					seg.Size = Vector3.new(th, th, len + 0.05)
					seg.CFrame = CFrame.lookAt(a, b) * CFrame.new(0, 0, -len / 2)
				end
			end
		end

		local pulse = 0.5 + 0.5 * math.sin(t * 3)
		for _, sl in ipairs(s.slices) do
			sl.part.Size = Vector3.new(sl.w * sc, sl.len * sc, sl.th * sc)
			sl.part.CFrame = swordCF * CFrame.new(0, sl.y * sc, 0)
			if sl.glow then sl.part.Transparency = 0.84 + 0.08 * pulse - 0.1 * charge end
		end

		for i, st in ipairs(s.stars) do
			local a = t * 1.6 + st.phase
			st.part.CFrame = CFrame.new(swordCF:PointToWorldSpace(Vector3.new(
				math.cos(a) * 1.1 * sc, (1.8 + i * 0.85 + 0.2 * math.sin(t * 2 + st.phase)) * sc, math.sin(a) * 1.1 * sc)))
			local twinkle = 0.3 + 0.7 * math.abs(math.sin(t * 2.4 + st.phase))
			st.gui.Size = UDim2.fromScale(0.8 * twinkle, 0.8 * twinkle)
		end

		s.tip.CFrame = swordCF * CFrame.new(0, SW_BLADE * sc, 0)
		s.mid.CFrame = swordCF * CFrame.new(0, 4.5 * sc, 0)
		if s.body then
			if not s.bodyStart then s.bodyStart = t end
			local f = 1 - (t - s.bodyStart) / 10
			f = math.clamp(f, 0, 1)
			for _, b in ipairs(s.body) do
				b.e.Rate = b.rate * f * f * 2
				b.e.Enabled = f > 0
			end
			if s.bodyLight then s.bodyLight.Brightness = 3 * f * f end
		end
		s.pe.Rate = (s.sl and 80) or (mode == "fly" and 22) or (mode == "fall" and 22) or 6
		s.light.Brightness = 1.0 + 0.6 * pulse + (mode == "fly" and 0.6 or 0) + 3 * charge
	end

	-- GLOWING FOOTSTEPS
	local function spawnPrint(pos, normal, fwd, side)
		local right = fwd:Cross(normal)
		local p = pos + right * (side * 0.5) + normal * 0.06
		local part = newPart(fxFolder, Vector3.new(1.3, 0.05, 1.3))
		part.Transparency = 1
		part.CFrame = CFrame.fromMatrix(p, right, normal, -fwd)
		local sg = addSurface(part, Enum.NormalId.Top)
		local grp = Instance.new("CanvasGroup")
		grp.Size = UDim2.fromScale(1, 1)
		grp.BackgroundTransparency = 1
		grp.Parent = sg
		local function box(cx, cy, w, h, trans, col)
			local f = Instance.new("Frame")
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Position = UDim2.fromScale(cx, cy)
			f.Size = UDim2.fromScale(w, h)
			f.BackgroundColor3 = col or WHITE
			f.BackgroundTransparency = trans
			f.BorderSizePixel = 0
			f.Parent = grp
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0.5, 0)
			c.Parent = f
		end
		local function sole(scale, trans, col)
			local o, th = 0.78 * scale, 0.24 * scale
			local off = (o - th) / 2
			box(0.5, 0.5 - off, o, th, trans, col)
			box(0.5, 0.5 + off, o, th, trans, col)
			box(0.5 - off, 0.5, th, o, trans, col)
			box(0.5 + off, 0.5, th, o, trans, col)
		end
		sole(1.3, 0.6, GOLD)
		sole(1.0, 0.0, DARKC)
		box(0.5, 0.5, 0.34, 0.34, 0.3, GOLD)
		box(0.5, 0.5, 0.18, 0.18, 0.1, DARKC)
		box(0.5, 0.5, 0.07, 0.07, 0, GOLD)
		TweenService:Create(grp, TweenInfo.new(1.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {GroupTransparency = 1}):Play()

		local light = Instance.new("PointLight")
		light.Color = GOLD
		light.Brightness = 0.9
		light.Range = 5
		light.Parent = part
		TweenService:Create(light, TweenInfo.new(1.8), {Brightness = 0}):Play()

		local att = Instance.new("Attachment")
		att.Parent = part
		local pe = Instance.new("ParticleEmitter")
		pe.Enabled = false
		pe.Lifetime = NumberRange.new(0.6, 1.1)
		pe.Speed = NumberRange.new(0.3, 1.2)
		pe.SpreadAngle = Vector2.new(40, 40)
		pe.Acceleration = Vector3.new(0, 2, 0)
		pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.18), NumberSequenceKeypoint.new(1, 0)})
		pe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
		pe.Color = ColorSequence.new(WHITE, GOLD)
		pe.LightEmission = 0.25
		pe.Parent = att
		pe:Emit(3)
		task.delay(2, function() part:Destroy() end)
	end

	function buildFoot(root, hum)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {root.Parent, fxFolder}
		return {attached = {}, conns = {}, dist = 0, side = 1, last = root.Position, params = params}
	end

	function updateFoot(s, root, hum, t)
		local pos = root.Position
		local dx = Vector3.new(pos.X - s.last.X, 0, pos.Z - s.last.Z).Magnitude
		s.last = pos
		if dx > 8 then dx = 0 end
		if hum.FloorMaterial == Enum.Material.Air then return end
		if hum.MoveDirection.Magnitude > 0.1 then s.dist = s.dist + dx end
		if s.dist > 2.4 then
			s.dist = 0
			local res = workspace:Raycast(pos, Vector3.new(0, -8, 0), s.params)
			if res then
				local n = res.Normal
				local look = root.CFrame.LookVector
				local fwd = look - n * look:Dot(n)
				if fwd.Magnitude > 0.01 then
					spawnPrint(res.Position, n, fwd.Unit, s.side)
					s.side = -s.side
				end
			end
		end
	end
	end
	end)()


	local function isR6(hum) return hum.RigType == Enum.HumanoidRigType.R6 end

	local effects = {
		Angel = {on = false, build = buildAngel, update = updateAngel},
		Ground = {on = false, build = buildGround, update = updateGround},
		Sword = {on = false, build = buildSword, update = updateSword, cond = isR6},
		Foot = {on = false, build = buildFoot, update = updateFoot},
	}
	local fxOrder = {"Angel", "Ground", "Sword", "Foot"}

	local function destroyEffect(e)
		if e.state then
			if e.state.folder then e.state.folder:Destroy() end
			for _, c in ipairs(e.state.conns) do c:Disconnect() end
			for _, inst in ipairs(e.state.attached) do inst:Destroy() end
		end
		e.state = nil
		e.root = nil
	end

	local fxButtons = {}
	local fxLabels = {
		Angel = "Demon Aura",
		Ground = "Ground Circle + Trail",
		Sword = "Gold Sword + Slam (R6 only)",
		Foot = "Glowing Footsteps",
	}
	local masterBtn = nil
	local function allOn()
		for _, key in ipairs(fxOrder) do
			if not effects[key].noMaster and not effects[key].on then return false end
		end
		return true
	end
	local function refreshFxButtons()
		for _, key in ipairs(fxOrder) do
			fxButtons[key].Text = fxLabels[key] .. (effects[key].on and ": ON" or ": OFF")
		end
		masterBtn.Text = allOn() and "ALL VISUALS: ON (tap to stop)" or "ACTIVATE ALL VISUALS"
	end
	local function setFx(key, on)
		local e = effects[key]
		e.on = on
		if not on then
			destroyEffect(e)
		end
	end
	masterBtn = makeButton(effectsPage, "ACTIVATE ALL VISUALS", UDim2.new(1, 0, 0, 46), UDim2.new(), colors.softWhite)
	masterBtn.TextSize = 14
	for _, key in ipairs(fxOrder) do
		local btn = makeButton(effectsPage, "", UDim2.new(1, 0, 0, 36), UDim2.new(), colors.softWhite)
		btn.TextSize = 12
		fxButtons[key] = btn
		btn.MouseButton1Click:Connect(function()
			setFx(key, not effects[key].on)
			refreshFxButtons()
		end)
	end
	masterBtn.MouseButton1Click:Connect(function()
		local turnOn = not allOn()
		for _, key in ipairs(fxOrder) do
			if not effects[key].noMaster then setFx(key, turnOn) end
		end
		refreshFxButtons()
	end)
	refreshFxButtons()
	do
		local tb = makeButton(effectsPage, "TEST SWORD SLAM", UDim2.new(1, 0, 0, 32), UDim2.new(), colors.softWhite)
		tb.TextSize = 12
		tb.MouseButton1Click:Connect(function()
			local st = effects.Sword.state
			if st then st.req = true end
		 end)
	end
	makeLabel(effectsPage, "Only you can see these. The sword only shows on R6 avatars. Land from a high place and the sword slams the ground. Demon Aura is a dark flame aura with runes and wisps.", UDim2.new(1, 0, 0, 30), UDim2.new(), 10, colors.muted).TextWrapped = true

	local fxConn = RunService.RenderStepped:Connect(function()
		local t = os.clock()
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		for _, e in pairs(effects) do
			local allowed = root and hum and hum.Health > 0 and ((not e.cond) or e.cond(hum))
			if e.ctrl then
				if e.on and allowed then
					if e.root and e.root ~= root then destroyEffect(e) end
					e.tick(e, root, hum, t)
				elseif e.state then
					destroyEffect(e)
				end
			elseif e.on and allowed then
				if e.root ~= root then
					destroyEffect(e)
					e.state = e.build(root, hum)
					e.root = root
				end
				e.update(e.state, root, hum, t)
			elseif e.state then
				destroyEffect(e)
			end
		end
	end)

	gui.Destroying:Connect(function()
		fxConn:Disconnect()
		for _, e in pairs(effects) do destroyEffect(e) end
		fxFolder:Destroy()
	end)
	end


	-- PING
	local pingBox = Instance.new("Frame")
	pingBox.Size = UDim2.fromOffset(200, 30)
	pingBox.Position = UDim2.new(1, -210, 0, 10)
	pingBox.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	pingBox.BackgroundTransparency = 0.2
	pingBox.BorderSizePixel = 0
	pingBox.Visible = true
	pingBox.ZIndex = 999
	pingBox.Parent = gui
	corner(pingBox, 8)
	stroke(pingBox, Color3.fromRGB(0, 0, 0), 1, 0.2)
	local pingText = makeLabel(pingBox, "Ping: -- | Age: -- | Region: --", UDim2.new(1, 0, 1, 0), ZERO, 11, colors.text)
	pingText.TextXAlignment = Enum.TextXAlignment.Center
	pingText.TextColor3 = Color3.fromRGB(225, 225, 225)

	task.spawn(function()
		local region = "Unknown"
		pcall(function()
			region = game:GetService("LocalizationService"):GetCountryRegionForPlayerAsync(player)
		end)
		if not region then region = "Unknown" end
		RunService.RenderStepped:Connect(function()
			local ping = 0
			pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
			local ageSeconds = math.floor(workspace.DistributedGameTime)
			local ageMins = math.floor(ageSeconds / 60)
			pingText.Text = string.format("Ping: %dms | Age: %dm | Region: %s", ping, ageMins, tostring(region))
		end)
	end)

	-- SETTINGS
	local confirmPopup = nil
	do
		addSection(settingsPage, "INTERFACE SETTINGS")
		local fullbrightEnabled = false
		local originalBrightness, originalClockTime, originalAmbient, originalOutdoorAmbient
		local fullbrightBtn = makeButton(settingsPage, "Fullbright: OFF", UDim2.new(1, 0, 0, 38), ZERO, colors.softWhite)
		fullbrightBtn.MouseButton1Click:Connect(function()
			fullbrightEnabled = not fullbrightEnabled
			fullbrightBtn.Text = fullbrightEnabled and "Fullbright: ON" or "Fullbright: OFF"
			if fullbrightEnabled then
				originalBrightness = Lighting.Brightness
				originalClockTime = Lighting.ClockTime
				originalAmbient = Lighting.Ambient
				originalOutdoorAmbient = Lighting.OutdoorAmbient
				Lighting.Brightness = 2
				Lighting.ClockTime = 12
				Lighting.Ambient = Color3.fromRGB(255, 255, 255)
				Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
			else
				Lighting.Brightness = originalBrightness
				Lighting.ClockTime = originalClockTime
				Lighting.Ambient = originalAmbient
				Lighting.OutdoorAmbient = originalOutdoorAmbient
			end
		end)

		local pingToggle = makeButton(settingsPage, "Ping Checker: ON", UDim2.new(1, 0, 0, 38), ZERO, colors.softWhite)
		pingToggle.MouseButton1Click:Connect(function()
			pingBox.Visible = not pingBox.Visible
			pingToggle.Text = pingBox.Visible and "Ping Checker: ON" or "Ping Checker: OFF"
		end)

		addSection(settingsPage, "GAME UTILS")

		local rejoinBtn = makeButton(settingsPage, "Rejoin Server", UDim2.new(1, 0, 0, 38), ZERO, colors.softWhite)
		local function closeConfirm()
			if confirmPopup then confirmPopup:Destroy() confirmPopup = nil end
		end
		local function showRejoinConfirm()
			if confirmPopup then return end
			confirmPopup = Instance.new("TextButton")
			confirmPopup.Text = ""
			confirmPopup.AutoButtonColor = false
			confirmPopup.Size = UDim2.fromScale(1, 1)
			confirmPopup.BackgroundColor3 = Color3.new(0, 0, 0)
			confirmPopup.BackgroundTransparency = 0.55
			confirmPopup.BorderSizePixel = 0
			confirmPopup.ZIndex = 2000
			confirmPopup.Parent = gui

			local box = Instance.new("Frame")
			box.AnchorPoint = Vector2.new(0.5, 0.5)
			box.Position = UDim2.fromScale(0.5, 0.5)
			box.Size = UDim2.fromOffset(240, 120)
			box.BackgroundColor3 = colors.white
			box.BackgroundTransparency = 0.1
			box.BorderSizePixel = 0
			box.ZIndex = 2001
			box.Parent = confirmPopup
			corner(box, 12)
			stroke(box, colors.white, 2, 0)
			local scale = Instance.new("UIScale")
			scale.Scale = 0.8
			scale.Parent = box
			TweenService:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()

			local msg = makeLabel(box, "Are you sure you want to rejoin?", UDim2.new(1, -20, 0, 50), UDim2.fromOffset(10, 8), 14, colors.text)
			msg.TextXAlignment = Enum.TextXAlignment.Center
			msg.TextWrapped = true
			msg.ZIndex = 2002

			local yes = makeButton(box, "Yes", UDim2.new(0.5, -15, 0, 36), UDim2.new(0, 10, 1, -46), colors.red)
			yes.ZIndex = 2002
			local no = makeButton(box, "Cancel", UDim2.new(0.5, -15, 0, 36), UDim2.new(0.5, 5, 1, -46), colors.softWhite)
			no.ZIndex = 2002
			yes.MouseButton1Click:Connect(function()
				closeConfirm()
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
			end)
			no.MouseButton1Click:Connect(closeConfirm)
		end
		rejoinBtn.MouseButton1Click:Connect(showRejoinConfirm)

		makeLabel(settingsPage, "Right Shift or the image button reopens the menu.", UDim2.new(1, 0, 0, 34), ZERO, 11, colors.muted)
	end

	closeButton.MouseButton1Click:Connect(function() window.Visible = false end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.RightShift then
			window.Visible = not window.Visible
		end
	end)

	-- REOPEN BUTTON
	local reopenButton = Instance.new("ImageButton")
	reopenButton.Size = UDim2.fromOffset(46, 46)
	reopenButton.Position = UDim2.new(0.5, -23, 0, 6)
	reopenButton.BackgroundTransparency = 1
	reopenButton.BorderSizePixel = 0
	reopenButton.Image = ""
	reopenButton.ZIndex = 1100
	reopenButton.AutoButtonColor = false
	reopenButton.Parent = gui

	local iconA = Instance.new("ImageLabel")
	iconA.Size = UDim2.fromScale(1, 1)
	iconA.BackgroundTransparency = 1
	iconA.Image = IMG.icon
	iconA.ScaleType = Enum.ScaleType.Crop
	iconA.ZIndex = 1101
	iconA.Parent = reopenButton
	corner(iconA, 12)

	local iconMorphing = true

	local iconDragging, iconMoved, iconInput, iconStartPointer, iconStartPosition = false, false, nil, nil, nil
	reopenButton.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			iconDragging = true iconMoved = false iconInput = input
			iconStartPointer = input.Position
			iconStartPosition = reopenButton.AbsolutePosition
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if not iconDragging or not iconInput then return end
		local isMouseMove = iconInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement
		local isTouchMove = iconInput.UserInputType == Enum.UserInputType.Touch and input == iconInput
		if not isMouseMove and not isTouchMove then return end
		local delta = input.Position - iconStartPointer
		if delta.Magnitude > 6 then iconMoved = true end
		if iconMoved then
			local camera = workspace.CurrentCamera
			if not camera then return end
			local viewport = camera.ViewportSize
			local buttonSize = reopenButton.AbsoluteSize
			reopenButton.Position = UDim2.fromOffset(
				math.clamp(iconStartPosition.X + delta.X, 0, viewport.X - buttonSize.X),
				math.clamp(iconStartPosition.Y + delta.Y, 0, viewport.Y - buttonSize.Y)
			)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if not iconDragging or not iconInput then return end
		local isMouseRelease = iconInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1
		local isTouchRelease = iconInput.UserInputType == Enum.UserInputType.Touch and input == iconInput
		if isMouseRelease or isTouchRelease then
			iconDragging = false
			if not iconMoved then window.Visible = not window.Visible end
			iconInput = nil iconStartPointer = nil iconStartPosition = nil
		end
	end)

	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({iconA})
		end)
	end)

	player.CharacterAdded:Connect(function(character)
		if movementApplied then
			task.spawn(function()
				local humanoid = character:WaitForChild("Humanoid", 10)
				if not humanoid then return end
				applySavedMovement(humanoid)
				task.wait(1)
				if humanoid.Parent then applySavedMovement(humanoid) end
			end)
		end
		task.wait(0.5)
		pcall(refreshPlayerList)
		if mageAnimationsEnabled then
			task.spawn(function()
				if applyMageAnimations(character) then
					mageStatus.Text = "Status: Mage pack active"
				else
					mageStatus.Text = "Status: Could not reapply Mage pack"
				end
			end)
		end
		if itsukiFlying then stopItsukiFlight() end
		if noclipEnabled then
			noclipEnabled = false
			if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end
			restoreCollisions()
			noclipButton.Text = "Noclip: OFF"
		end
		if cleanupFns.onRespawn then cleanupFns.onRespawn() end
	end)

	gui.Destroying:Connect(function()
		iconMorphing = false
		petalActive = false
		aimbotEnabled = false
		freecamEnabled = false
		if outlineConnection then outlineConnection:Disconnect() end
		if itsukiFlying then stopItsukiFlight() end
		if noclipConnection then noclipConnection:Disconnect() end
		if aimbotConnection then aimbotConnection:Disconnect() end
		if freecamConnection then freecamConnection:Disconnect() end
		if freecamMouseConn then freecamMouseConn:Disconnect() end
		if freecamTouchConn then freecamTouchConn:Disconnect() end
		if freecamKeyDownConn then freecamKeyDownConn:Disconnect() end
		if freecamKeyUpConn then freecamKeyUpConn:Disconnect() end
		if miniDragConnection then miniDragConnection:Disconnect() end
		if miniPillDragConnection then miniPillDragConnection:Disconnect() end
		if confirmPopup then confirmPopup:Destroy() end
		if bookmarkWindow and bookmarkWindow.Parent then bookmarkWindow:Destroy() end
		if bookmarkPill and bookmarkPill.Parent then bookmarkPill:Destroy() end
		if mobileCamFrame then mobileCamFrame:Destroy() end
		if cleanupFns.onDestroy then cleanupFns.onDestroy() end
		for _, connection in ipairs(characterConnections) do
			if connection and connection.Disconnect then connection:Disconnect() end
		end
		restoreCollisions()
		if sound then sound:Destroy() end
	end)

	-- ORGANIZE BUTTONS INTO COMPACT GRIDS
	do
		local function organize(page)
			local kids, idx = {}, {}
			for n, c in ipairs(page:GetChildren()) do
				if c:IsA("GuiObject") then kids[#kids + 1] = c idx[c] = n end
			end
			table.sort(kids, function(a, b)
				if a.LayoutOrder ~= b.LayoutOrder then return a.LayoutOrder < b.LayoutOrder end
				return idx[a] < idx[b]
			end)
			local order, grid, gridCount = 0, nil, 0
			for _, c in ipairs(kids) do
				order = order + 1
				local isBtn = c:IsA("TextButton") and c.Size.X.Scale == 1 and c.Size.X.Offset == 0
					and c.Size.Y.Offset >= 28 and c.Size.Y.Offset <= 39
				if isBtn then
					if not grid then
						grid = Instance.new("Frame")
						grid.BackgroundTransparency = 1
						grid.Size = UDim2.new(1, 0, 0, 0)
						grid.AutomaticSize = Enum.AutomaticSize.Y
						grid.LayoutOrder = order
						grid.Parent = page
						local gl = Instance.new("UIGridLayout")
						gl.CellSize = UDim2.new(0.5, -3, 0, 36)
						gl.CellPadding = UDim2.fromOffset(6, 6)
						gl.SortOrder = Enum.SortOrder.LayoutOrder
						gl.Parent = grid
						gridCount = 0
					end
					gridCount = gridCount + 1
					c.LayoutOrder = gridCount
					c.TextWrapped = true
					c.TextSize = math.min(c.TextSize, 12)
					c.Parent = grid
				else
					grid = nil
					c.LayoutOrder = order
				end
			end
		end
		for _, pg in pairs(pages) do organize(pg) end
	end

	showPage("General")
	print("[FEMME GUI] Loaded successfully.")
end, function(e) return tostring(e) .. "\n" .. debug.traceback() end)

-- ERROR REPORTER
if not ok then
	warn("[FEMME GUI] ERROR: " .. tostring(err))
	pcall(function()
		local sg = Instance.new("ScreenGui")
		sg.Name = "FemmeError"
		sg.ResetOnSpawn = false
		sg.DisplayOrder = 999
		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(0.8, 0, 0, 200)
		t.Position = UDim2.new(0.1, 0, 0, 60)
		t.BackgroundColor3 = Color3.fromRGB(60, 0, 0)
		t.TextColor3 = Color3.new(1, 1, 1)
		t.TextWrapped = true
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextYAlignment = Enum.TextYAlignment.Top
		t.TextSize = 14
		t.Font = Enum.Font.Code
		t.Text = "FEMME GUI error (screenshot this):\n" .. tostring(err)
		t.Parent = sg
		local placed = pcall(function()
			sg.Parent = (gethui and gethui()) or game:GetService("CoreGui")
		end)
		if not placed then
			sg.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
		end
	end)
end