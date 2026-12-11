--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local remotes = ReplicatedStorage:WaitForChild("SimulatorRemotes")
local requestHatch = remotes:WaitForChild("RequestHatch") :: RemoteEvent
local notify = remotes:WaitForChild("Notify") :: RemoteEvent

local lastTreadmillTick: {[Player]: number} = {}
local lastHatchTime: {[Player]: number} = {}
local incomeClock = 0

local function getStat(player: Player, name: string): IntValue?
	local stats = player:FindFirstChild("leaderstats")
	local value = stats and stats:FindFirstChild(name)
	if value and value:IsA("IntValue") then return value end
	return nil
end

local function notifyPlayer(player: Player, message: string)
	notify:FireClient(player, message)
end

local function chooseRarity(): string
	local roll = math.random(1, 1000) / 10
	if roll <= 2 then return "Secret" end
	if roll <= 8 then return "Legendary" end
	if roll <= 28 then return "Rare" end
	if roll <= 58 then return "Uncommon" end
	return "Common"
end

local function setupEggs()
	local map = workspace:WaitForChild("SimulatorMap", 20)
	if not map then return end
	local center = map:WaitForChild("CentralHub")
	for _, item in ipairs(center:GetChildren()) do
		if item:IsA("BasePart") and item.Name:match("^NestEgg") then
			local prompt = Instance.new("ProximityPrompt")
			prompt.ActionText = "Collect Egg"
			prompt.ObjectText = "Nest Egg"
			prompt.HoldDuration = 0.4
			prompt.MaxActivationDistance = 12
			prompt.RequiresLineOfSight = false
			prompt.Parent = item
			prompt.Triggered:Connect(function(player)
				local eggs = getStat(player, "Eggs")
				if not eggs then return end
				if item:GetAttribute("Collected") == true then
					notifyPlayer(player, "This egg has already been collected.")
					return
				end
				item:SetAttribute("Collected", true)
				item.Transparency = 0.75
				prompt.Enabled = false
				eggs.Value += 1
				notifyPlayer(player, "+1 Egg collected!")
				task.delay(12, function()
					if item.Parent then
						item:SetAttribute("Collected", false)
						item.Transparency = 0
						prompt.Enabled = true
					end
				end)
			end)
		end
	end
end

requestHatch.OnServerEvent:Connect(function(player)
	local now = os.clock()
	if now - (lastHatchTime[player] or 0) < 0.8 then return end
	lastHatchTime[player] = now
	local eggs = getStat(player, "Eggs")
	local coins = getStat(player, "Coins")
	if not eggs or not coins then return end
	if player:GetAttribute("DataLoaded") ~= true then
		notifyPlayer(player, "Your data is still loading. Please wait.")
		return
	end
	if eggs.Value < 1 then
		notifyPlayer(player, "Collect an egg before hatching.")
		return
	end

	eggs.Value -= 1
	local rarity = chooseRarity()
	local robots = player:FindFirstChild("Robots")
	if not robots then return end
	local robot = Instance.new("StringValue")
	robot.Name = rarity .. " Robot"
	robot.Value = rarity
	robot.Parent = robots
	player:SetAttribute("RobotCount", #robots:GetChildren())
	notifyPlayer(player, "You hatched a " .. rarity .. " Robot!")
end)

RunService.Heartbeat:Connect(function(deltaTime)
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local speed = getStat(player, "Speed")
		if root and root:IsA("BasePart") and speed then
			local map = workspace:FindFirstChild("SimulatorMap")
			local training = map and map:FindFirstChild("TrainingAndGates")
			if training then
				for _, pad in ipairs(training:GetChildren()) do
					if pad:IsA("BasePart") and pad.Name:match("^Treadmill_") then
						local localPoint = pad.CFrame:PointToObjectSpace(root.Position)
						local inside = math.abs(localPoint.X) <= pad.Size.X / 2
							and math.abs(localPoint.Z) <= pad.Size.Z / 2
							and localPoint.Y >= 0 and localPoint.Y <= 9
						if inside then
							local tier = pad:GetAttribute("Tier")
							local treadmill = typeof(tier) == "number" and Config.TREADMILLS[tier]
							if treadmill then
								local now = os.clock()
								local previous = lastTreadmillTick[player] or now
								if now - previous >= 1 then
									speed.Value += treadmill.SpeedPerSecond
									lastTreadmillTick[player] = now
								end
							end
							break
						end
					end
				end
			end
		end
	end

	incomeClock += deltaTime
	if incomeClock >= 5 then
		incomeClock = 0
		for _, player in ipairs(Players:GetPlayers()) do
			local coins = getStat(player, "Coins")
			local robots = player:FindFirstChild("Robots")
			if coins and robots then
				local income = 0
				for _, robot in ipairs(robots:GetChildren()) do
					if robot:IsA("StringValue") then
						income += Config.ROBOT_INCOME[robot.Value] or 0
					end
				end
				coins.Value += income * 5
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	lastTreadmillTick[player] = nil
	lastHatchTime[player] = nil
end)

task.spawn(setupEggs)
