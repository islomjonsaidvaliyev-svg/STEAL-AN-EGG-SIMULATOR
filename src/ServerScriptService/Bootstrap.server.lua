--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local DataStoreService = game:GetService("DataStoreService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local MapBuilder = require(script.Parent:WaitForChild("MapBuilder"))
local PlayerStore = DataStoreService:GetDataStore("StealAnEgg_PlayerData_v1")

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

local function getIntStat(player: Player, statName: string): number
	local stats = player:FindFirstChild("leaderstats")
	local value = stats and stats:FindFirstChild(statName)
	if value and value:IsA("IntValue") then
		return math.max(0, value.Value)
	end
	return 0
end

local function createStats(player: Player)
	if player:FindFirstChild("leaderstats") then return end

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

	local robots = Instance.new("Folder")
	robots.Name = "Robots"
	robots.Parent = player

	player:SetAttribute("EquippedTrail", "Default")
	player:SetAttribute("RobotCount", 0)
	player:SetAttribute("DataLoaded", false)
	player:SetAttribute("DataSaveAllowed", false)
end

local function loadPlayer(player: Player)
	createStats(player)
	local key = "Player_" .. player.UserId
	local loadedData
	local success = false

	for attempt = 1, 3 do
		local ok, result = pcall(function()
			return PlayerStore:GetAsync(key)
		end)
		if ok then
			loadedData = result
			success = true
			break
		end
		warn("[PlayerData] Load attempt " .. attempt .. " failed for " .. player.UserId .. ": " .. tostring(result))
		task.wait(attempt * 1.5)
	end

	if not player.Parent then return end

	if success and typeof(loadedData) == "table" then
		local stats = player:FindFirstChild("leaderstats")
		if stats then
			local coins = stats:FindFirstChild("Coins") :: IntValue
			local speed = stats:FindFirstChild("Speed") :: IntValue
			local eggs = stats:FindFirstChild("Eggs") :: IntValue
			coins.Value = math.max(0, math.floor(tonumber(loadedData.Coins) or Config.STARTING_COINS))
			speed.Value = math.max(0, math.floor(tonumber(loadedData.Speed) or Config.STARTING_SPEED))
			eggs.Value = math.max(0, math.floor(tonumber(loadedData.Eggs) or Config.STARTING_EGGS))
		end

		local robots = player:FindFirstChild("Robots")
		if robots and typeof(loadedData.Robots) == "table" then
			for _, rarity in ipairs(loadedData.Robots) do
				if typeof(rarity) == "string" and Config.ROBOT_INCOME[rarity] then
					local robot = Instance.new("StringValue")
					robot.Name = rarity .. " Robot"
					robot.Value = rarity
					robot.Parent = robots
				end
			end
		end
	elseif not success then
		warn("[PlayerData] DataStore load failed for " .. player.UserId .. "; session uses defaults and saving is disabled to protect existing data.")
	end
	player:SetAttribute("DataSaveAllowed", success)

	local robots = player:FindFirstChild("Robots")
	player:SetAttribute("RobotCount", robots and #robots:GetChildren() or 0)
	player:SetAttribute("DataLoaded", true)
end

local function savePlayer(player: Player)
	if player:GetAttribute("DataLoaded") ~= true or player:GetAttribute("DataSaveAllowed") ~= true then
		warn("[PlayerData] Skip save because data was not safely loaded for " .. player.UserId)
		return
	end

	local robotsToSave = {}
	local robots = player:FindFirstChild("Robots")
	if robots then
		for _, robot in ipairs(robots:GetChildren()) do
			if robot:IsA("StringValue") and Config.ROBOT_INCOME[robot.Value] then
				table.insert(robotsToSave, robot.Value)
			end
		end
	end

	local payload = {
		Coins = getIntStat(player, "Coins"),
		Speed = getIntStat(player, "Speed"),
		Eggs = getIntStat(player, "Eggs"),
		Robots = robotsToSave,
		UpdatedAt = os.time(),
	}

	local key = "Player_" .. player.UserId
	for attempt = 1, 3 do
		local ok, err = pcall(function()
			PlayerStore:UpdateAsync(key, function()
				return payload
			end)
		end)
		if ok then return end
		warn("[PlayerData] Save attempt " .. attempt .. " failed for " .. player.UserId .. ": " .. tostring(err))
		task.wait(attempt * 1.5)
	end
end

local function assignBase(player: Player)
	local map = workspace:FindFirstChild("SimulatorMap")
	local bases = map and map:FindFirstChild("PlayerBases")
	if not bases then return end

	for _, base in ipairs(bases:GetChildren()) do
		if base:IsA("Model") and (base:GetAttribute("OwnerUserId") or 0) == 0 then
			base:SetAttribute("OwnerUserId", player.UserId)
			player:SetAttribute("BaseName", base.Name)
			local floor = base:FindFirstChild("BaseFloor")
			if floor and floor:IsA("BasePart") then
				local function moveToBase(character: Model)
					local root = character:WaitForChild("HumanoidRootPart", 10)
					if root and root:IsA("BasePart") then
						root.CFrame = floor.CFrame * CFrame.new(0, 5, 0)
					end
				end
				player.CharacterAdded:Connect(moveToBase)
				if player.Character then
					task.spawn(moveToBase, player.Character)
				end
			end
			return
		end
	end
	player:SetAttribute("BaseName", "")
end

local function releaseBase(player: Player)
	local map = workspace:FindFirstChild("SimulatorMap")
	local bases = map and map:FindFirstChild("PlayerBases")
	if not bases then return end
	for _, base in ipairs(bases:GetChildren()) do
		if base:IsA("Model") and base:GetAttribute("OwnerUserId") == player.UserId then
			base:SetAttribute("OwnerUserId", 0)
		end
	end
end

Players.PlayerAdded:Connect(function(player)
	assignBase(player)
	task.spawn(loadPlayer, player)
end)

Players.PlayerRemoving:Connect(function(player)
	savePlayer(player)
	releaseBase(player)
end)

for _, player in ipairs(Players:GetPlayers()) do
	assignBase(player)
	task.spawn(loadPlayer, player)
end

game:BindToClose(function()
	local pending = 0
	for _, player in ipairs(Players:GetPlayers()) do
		pending += 1
		task.spawn(function()
			savePlayer(player)
			pending -= 1
		end)
	end
	local deadline = os.clock() + 25
	while pending > 0 and os.clock() < deadline do
		task.wait(0.1)
	end
end)

setupLighting()
MapBuilder.Build()

-- Players can join before the map is ready; assign their plots after it is generated.
for _, player in ipairs(Players:GetPlayers()) do
	assignBase(player)
end

print("[STEAL-AN-EGG-SIMULATOR] Server foundation loaded.")
