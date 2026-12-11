--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("SimulatorHUD")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SimulatorHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = playerGui

local function makeLabel(name: string, text: string, position: UDim2, size: UDim2, color: Color3)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Position = position
	label.Size = size
	label.BackgroundColor3 = Color3.fromRGB(18, 22, 38)
	label.BackgroundTransparency = 0.12
	label.BorderSizePixel = 0
	label.Text = text
	label.TextColor3 = color
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = label
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Transparency = 0.45
	stroke.Thickness = 1.5
	stroke.Parent = label
	return label
end

local coinsLabel = makeLabel("Coins", "🪙 0", UDim2.fromOffset(16, 16), UDim2.fromOffset(150, 42), Color3.fromRGB(255, 214, 80))
local speedLabel = makeLabel("Speed", "⚡ 0", UDim2.fromOffset(16, 66), UDim2.fromOffset(150, 42), Color3.fromRGB(80, 210, 255))
local eggsLabel = makeLabel("Eggs", "🥚 0", UDim2.fromOffset(16, 116), UDim2.fromOffset(150, 42), Color3.fromRGB(150, 255, 160))
makeLabel("GameTitle", "STEAL AN EGG", UDim2.new(0.5, -115, 0, 16), UDim2.fromOffset(230, 42), Color3.fromRGB(255, 255, 255))

local function bindStats()
	local stats = player:WaitForChild("leaderstats")
	local coins = stats:WaitForChild("Coins") :: IntValue
	local speed = stats:WaitForChild("Speed") :: IntValue
	local eggs = stats:WaitForChild("Eggs") :: IntValue

	local function refresh()
		coinsLabel.Text = "🪙 " .. tostring(coins.Value)
		speedLabel.Text = "⚡ " .. tostring(speed.Value)
		eggsLabel.Text = "🥚 " .. tostring(eggs.Value)
	end
	coins.Changed:Connect(refresh)
	speed.Changed:Connect(refresh)
	eggs.Changed:Connect(refresh)
	refresh()
end

task.spawn(bindStats)
