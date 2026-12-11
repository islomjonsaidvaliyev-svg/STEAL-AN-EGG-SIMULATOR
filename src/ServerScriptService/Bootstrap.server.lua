--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local MapBuilder = require(script.Parent:WaitForChild("MapBuilder"))

local remotes = ReplicatedStorage:FindFirstChild("SimulatorRemotes") or Instance.new("Folder")
remotes.Name = "SimulatorRemotes"
remotes.Parent = ReplicatedStorage

local function getRemote(name: string): RemoteEvent
	local remote = remotes:FindFirstChild(name)
	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = remotes
	end
	return remote :: RemoteEvent
end

getRemote("StatsUpdated")
getRemote("RequestHatch")
getRemote("RequestUpgrade")
getRemote("Notify")

local function setupLighting()
	Lighting.ClockTime = 14
	Lighting.Brightness = 2.2
	Lighting.Ambient = Color3.fromRGB(105, 115, 150)
	Lighting.OutdoorAmbient = Color3.fromRGB(130, 140, 170)
	Lighting.EnvironmentDiffuseScale = 0.35
	Lighting.EnvironmentSpecularScale = 0.5
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosphere.Density = 0.25
	atmosphere.Offset = 0.1
	atmosphere.Color = Color3.fromRGB(190, 210, 255)
	atmosphere.Decay = Color3.fromRGB(80, 95, 140)
	atmosphere.Parent = Lighting
end

local function createStats(player: Player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Value = Config.STARTING_COINS
	coins.Parent = leaderstats

	local speed = Instance.new("IntValue")
	speed.Name = "Speed"
	speed.Value = Config.STARTING_SPEED
	speed.Parent = leaderstats

	local eggs = Instance.new("IntValue")
	eggs.Name = "Eggs"
	eggs.Value = Config.STARTING_EGGS
	eggs.Parent = leaderstats

	player:SetAttribute("EquippedTrail", "Default")
	player:SetAttribute("RobotCount", 0)
end

Players.PlayerAdded:Connect(createStats)
for _, player in ipairs(Players:GetPlayers()) do
	if not player:FindFirstChild("leaderstats") then
		createStats(player)
	end
end

setupLighting()
MapBuilder.Build()

print("[STEAL-AN-EGG-SIMULATOR] Server foundation loaded.")
