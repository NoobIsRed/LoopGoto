-- ==============================
-- SERVICES
-- ==============================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local lp = Players.LocalPlayer
local guiParent = lp:WaitForChild("PlayerGui")

-- ==============================
-- CLEAN GUI
-- ==============================
local GUI_NAME = "LoopGoto_UI_TOGGLE_FULL"
for _,v in ipairs(guiParent:GetChildren()) do
	if v:IsA("ScreenGui") and v.Name == GUI_NAME then
		v:Destroy()
	end
end

-- ==============================
-- STATE
-- ==============================
local targetName = nil
local distance = 12
local running = false
local conn = nil
local uiOpen = true

-- ==============================
-- GUI ROOT
-- ==============================
local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = guiParent

-- ==============================
-- MAIN FRAME
-- ==============================
local main = Instance.new("Frame", gui)
main.Size = UDim2.fromOffset(190,180)
main.Position = UDim2.fromScale(0.05,0.45)
main.BackgroundColor3 = Color3.fromRGB(20,20,28)
main.Active = true
main.Draggable = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0,16)

-- ==============================
-- TITLE
-- ==============================
local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1,-30,0,26)
title.Position = UDim2.new(0,0,0,0)
title.Text = "🔹 LOOP GOTO"
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextColor3 = Color3.fromRGB(240,240,245)
title.BackgroundTransparency = 1

-- ==============================
-- UI TOGGLE BUTTON
-- ==============================
local uiToggle = Instance.new("TextButton", main)
uiToggle.Size = UDim2.fromOffset(26,26)
uiToggle.Position = UDim2.new(1,-28,0,0)
uiToggle.Text = "📂"
uiToggle.Font = Enum.Font.Gotham
uiToggle.TextSize = 14
uiToggle.BackgroundTransparency = 1
uiToggle.ZIndex = 30

-- ==============================
-- BUTTON CREATOR
-- ==============================
local function makeBtn(y, emoji, text)
	local holder = Instance.new("Frame", main)
	holder.Size = UDim2.new(1,-16,0,32)
	holder.Position = UDim2.new(0,8,0,y)
	holder.BackgroundColor3 = Color3.fromRGB(45,45,60)
	Instance.new("UICorner", holder).CornerRadius = UDim.new(0,12)

	local icon = Instance.new("TextLabel", holder)
	icon.Size = UDim2.fromOffset(26,26)
	icon.Position = UDim2.new(0,6,0.5,-13)
	icon.Text = emoji
	icon.TextSize = 18
	icon.BackgroundTransparency = 1

	local btn = Instance.new("TextButton", holder)
	btn.Size = UDim2.new(1,-40,1,0)
	btn.Position = UDim2.new(0,40,0,0)
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.Text = text
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 12
	btn.TextColor3 = Color3.fromRGB(230,230,235)
	btn.BackgroundTransparency = 1

	return holder, btn
end

-- ==============================
-- BUTTONS
-- ==============================
local toggleHolder,toggleBtn = makeBtn(30,"⭕","OFF")
local playerHolder,playerBtn = makeBtn(68,"👥","Select Player")
local distHolder,distBtn     = makeBtn(106,"📐","Distance : 12")

-- ==============================
-- DROPDOWN (SCROLL)
-- ==============================
local drop = Instance.new("ScrollingFrame", main)
drop.Position = UDim2.new(0,8,0,142)
drop.Size = UDim2.new(1,-16,0,0)
drop.CanvasSize = UDim2.new(0,0,0,0)
drop.ScrollBarThickness = 4
drop.BackgroundColor3 = Color3.fromRGB(30,30,45)
drop.Visible = false
drop.ClipsDescendants = true
drop.ZIndex = 20
Instance.new("UICorner", drop).CornerRadius = UDim.new(0,10)

local function closeDrop()
	drop.Visible = false
	drop:ClearAllChildren()
	drop.CanvasSize = UDim2.new(0,0,0,0)
	drop.Size = UDim2.new(1,-16,0,0)
end

-- ==============================
-- LOOP LOGIC
-- ==============================
local function startLoop()
	if conn then return end
	conn = RunService.Heartbeat:Connect(function()
		if not running or not targetName then return end

		local t = Players:FindFirstChild(targetName)
		if not t or not t.Character or not lp.Character then return end

		local tHRP = t.Character:FindFirstChild("HumanoidRootPart")
		local lHRP = lp.Character:FindFirstChild("HumanoidRootPart")
		if not tHRP or not lHRP then return end

		local pos = tHRP.Position + tHRP.CFrame.LookVector * distance
		lHRP.AssemblyLinearVelocity = Vector3.zero
		lHRP.CFrame = CFrame.new(
			pos,
			Vector3.new(tHRP.Position.X,pos.Y,tHRP.Position.Z)
		)
	end)
end

local function stopLoop()
	if conn then conn:Disconnect() conn = nil end
end

-- ==============================
-- TOGGLE LOOP
-- ==============================
toggleBtn.MouseButton1Click:Connect(function()
	running = not running
	if running then
		toggleBtn.Text = "🟢 ON"
		toggleHolder.BackgroundColor3 = Color3.fromRGB(0,120,255)
		startLoop()
	else
		toggleBtn.Text = "⭕ OFF"
		toggleHolder.BackgroundColor3 = Color3.fromRGB(45,45,60)
		stopLoop()
	end
	closeDrop()
end)

-- ==============================
-- PLAYER DROPDOWN
-- ==============================
playerBtn.MouseButton1Click:Connect(function()
	closeDrop()
	drop.Visible = true

	local y = 4
	for _,plr in ipairs(Players:GetPlayers()) do
		if plr ~= lp then
			local b = Instance.new("TextButton", drop)
			b.Size = UDim2.new(1,-8,0,26)
			b.Position = UDim2.new(0,4,0,y)
			b.Text = "👤 "..plr.Name
			b.Font = Enum.Font.Gotham
			b.TextSize = 12
			b.BackgroundColor3 = Color3.fromRGB(60,60,85)
			b.TextColor3 = Color3.new(1,1,1)
			b.ZIndex = 25
			Instance.new("UICorner", b).CornerRadius = UDim.new(0,8)

			b.MouseButton1Click:Connect(function()
				targetName = plr.Name
				playerBtn.Text = "👥 "..plr.Name
				closeDrop()
			end)

			y += 30
		end
	end

	drop.CanvasSize = UDim2.new(0,0,0,y)
	drop.Size = UDim2.new(1,-16,0,math.min(y+2,100))
end)

-- ==============================
-- DISTANCE INPUT
-- ==============================
distBtn.MouseButton1Click:Connect(function()
	closeDrop()
	drop.Visible = true

	local box = Instance.new("TextBox", drop)
	box.Size = UDim2.new(1,-8,0,26)
	box.Position = UDim2.new(0,4,0,4)
	box.PlaceholderText = "Nhập distance (vd: 7)"
	box.ClearTextOnFocus = false
	box.Font = Enum.Font.Gotham
	box.TextSize = 12
	box.BackgroundColor3 = Color3.fromRGB(70,70,95)
	box.TextColor3 = Color3.new(1,1,1)
	box.ZIndex = 25
	Instance.new("UICorner", box).CornerRadius = UDim.new(0,8)

	box.FocusLost:Connect(function()
		local n = tonumber(box.Text)
		if n and n > 0 then
			distance = n
			distBtn.Text = "📐 "..n
			closeDrop()
		end
	end)

	drop.CanvasSize = UDim2.new(0,0,0,34)
	drop.Size = UDim2.new(1,-16,0,34)
end)

-- ==============================
-- UI TOGGLE LOGIC
-- ==============================
uiToggle.MouseButton1Click:Connect(function()
	uiOpen = not uiOpen

	if uiOpen then
		uiToggle.Text = "📂"
		main.Size = UDim2.fromOffset(190,180)
		toggleHolder.Visible = true
		playerHolder.Visible = true
		distHolder.Visible = true
	else
		uiToggle.Text = "👁"
		closeDrop()
		toggleHolder.Visible = false
		playerHolder.Visible = false
		distHolder.Visible = false
		main.Size = UDim2.fromOffset(190,26)
	end
end)
