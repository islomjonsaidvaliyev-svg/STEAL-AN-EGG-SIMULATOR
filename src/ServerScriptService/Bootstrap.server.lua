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
	Lighting.Technology = Enum.Technology.Future
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = 0.32
	Lighting.ClockTime = 15.2
	Lighting.Brightness = 2.1
	Lighting.ExposureCompensation = 0.05
	Lighting.Ambient = Color3.fromRGB(72, 83, 110)
	Lighting.OutdoorAmbient = Color3.fromRGB(125, 139, 164)
	Lighting.EnvironmentDiffuseScale = 0.42
	Lighting.EnvironmentSpecularScale = 0.72

	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosphere.Density = 0.28
	atmosphere.Offset = 0.12
	atmosphere.Color = Color3.fromRGB(199, 220, 255)
	atmosphere.Decay = Color3.fromRGB(82, 104, 145)
	atmosphere.Glare = 0.18
	atmosphere.Haze = 1.1
	atmosphere.Parent = Lighting

	local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
	bloom.Intensity = 0.32
	bloom.Size = 28
	bloom.Threshold = 1.15
	bloom.Parent = Lighting

	local rays = Lighting:FindFirstChildOfClass("SunRaysEffect") or Instance.new("SunRaysEffect")
	rays.Intensity = 0.055
	rays.Spread = 0.78
	rays.Parent = Lighting

	local color = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect")
	color.Brightness = 0.015
	color.Contrast = 0.12
	color.Saturation = 0.08
	color.TintColor = Color3.fromRGB(226, 235, 255)
	color.Parent = Lighting

	local sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
	sky.CelestialBodiesShown = true
	sky.StarCount = 1800
	sky.SunAngularSize = 11
	sky.MoonAngularSize = 8
	sky.Parent = Lighting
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
