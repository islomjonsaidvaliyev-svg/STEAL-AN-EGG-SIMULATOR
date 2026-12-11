--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("SimulatorRemotes")
local requestHatch = remotes:WaitForChild("RequestHatch") :: RemoteEvent
local notify = remotes:WaitForChild("Notify") :: RemoteEvent

local gui = player:WaitForChild("PlayerGui"):WaitForChild("SimulatorHUD") :: ScreenGui

local hatch = Instance.new("TextButton")
hatch.Name = "HatchButton"
hatch.AnchorPoint = Vector2.new(1, 1)
hatch.Position = UDim2.new(1, -18, 1, -24)
hatch.Size = UDim2.fromOffset(170, 54)
hatch.BackgroundColor3 = Color3.fromRGB(130, 72, 255)
hatch.TextColor3 = Color3.new(1, 1, 1)
hatch.Text = "HATCH EGG"
hatch.TextScaled = true
hatch.Font = Enum.Font.GothamBlack
hatch.AutoButtonColor = true
hatch.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = hatch

hatch.Activated:Connect(function()
	requestHatch:FireServer()
end)

local notice = Instance.new("TextLabel")
notice.Name = "Notice"
notice.AnchorPoint = Vector2.new(0.5, 0)
notice.Position = UDim2.new(0.5, 0, 0, 72)
notice.Size = UDim2.fromOffset(320, 42)
notice.BackgroundColor3 = Color3.fromRGB(20, 24, 40)
notice.BackgroundTransparency = 0.1
notice.TextColor3 = Color3.new(1, 1, 1)
notice.TextScaled = true
notice.Font = Enum.Font.GothamBold
notice.Visible = false
notice.Parent = gui
local noticeCorner = Instance.new("UICorner")
noticeCorner.CornerRadius = UDim.new(0, 10)
noticeCorner.Parent = notice

local sequence = 0
notify.OnClientEvent:Connect(function(message: string)
	sequence += 1
	local current = sequence
	notice.Text = tostring(message)
	notice.Visible = true
	task.delay(2.5, function()
		if sequence == current then notice.Visible = false end
	end)
end)
