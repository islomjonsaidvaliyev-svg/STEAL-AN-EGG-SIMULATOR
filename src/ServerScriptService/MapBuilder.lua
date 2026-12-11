--!strict
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local MapBuilder = {}

local function makePart(parent: Instance, name: string, size: Vector3, position: Vector3, color: Color3, material: Enum.Material, anchored: boolean?): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = material
	part.Anchored = anchored ~= false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function makeBillboard(parent: BasePart, text: string)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Label"
	gui.Size = UDim2.fromOffset(220, 48)
	gui.StudsOffset = Vector3.new(0, 4, 0)
	gui.AlwaysOnTop = true
	gui.Parent = parent

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.25
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Parent = gui
end

local function buildBases(root: Folder)
	local bases = Instance.new("Folder")
	bases.Name = "PlayerBases"
	bases.Parent = root

	for index = 1, Config.MAX_PLAYERS do
		local angle = ((index - 1) / Config.MAX_PLAYERS) * math.pi * 2
		local center = Vector3.new(math.cos(angle) * 105, 2, math.sin(angle) * 105)
		local plot = Instance.new("Model")
		plot.Name = "Base" .. index
		plot.Parent = bases

		local floor = makePart(plot, "BaseFloor", Vector3.new(54, 2, 42), center, Color3.fromRGB(28, 34, 52), Enum.Material.Glass)
		floor.Transparency = 0.18
		makePart(plot, "BackWall", Vector3.new(54, 18, 2), center + Vector3.new(0, 9, -21), Color3.fromRGB(65, 190, 255), Enum.Material.Neon).Transparency = 0.35
		makePart(plot, "LeftWall", Vector3.new(2, 18, 42), center + Vector3.new(-26, 9, 0), Color3.fromRGB(65, 190, 255), Enum.Material.Neon).Transparency = 0.45
		makePart(plot, "RightWall", Vector3.new(2, 18, 42), center + Vector3.new(26, 9, 0), Color3.fromRGB(65, 190, 255), Enum.Material.Neon).Transparency = 0.45
		makeBillboard(floor, "PLAYER BASE " .. index .. "  |  20 ROBOT SLOTS")
		plot:SetAttribute("BaseIndex", index)
		plot:SetAttribute("OwnerUserId", 0)
	end
end

local function buildCenter(root: Folder)
	local center = Instance.new("Folder")
	center.Name = "CentralHub"
	center.Parent = root

	local platform = makePart(center, "SpawnPlatform", Vector3.new(150, 4, 150), Vector3.new(0, 0, 0), Color3.fromRGB(25, 31, 52), Enum.Material.SmoothPlastic)
	platform.Shape = Enum.PartType.Cylinder
	platform.Orientation = Vector3.new(0, 0, 90)
	makeBillboard(platform, "STEAL AN EGG SIMULATOR")

	local arena = makePart(center, "FightArena", Vector3.new(48, 2, 48), Vector3.new(0, 3, 0), Color3.fromRGB(45, 24, 65), Enum.Material.Neon)
	arena.Transparency = 0.2
	makeBillboard(arena, "1V1 ROBOT ARENA")

	local conveyor = makePart(center, "EggConveyor", Vector3.new(70, 2, 12), Vector3.new(0, 3, 58), Color3.fromRGB(35, 42, 60), Enum.Material.Metal)
	makeBillboard(conveyor, "EGG CONVEYOR")

	local nest = makePart(center, "EggNest", Vector3.new(26, 2, 20), Vector3.new(0, 3, -58), Color3.fromRGB(60, 42, 28), Enum.Material.WoodPlanks)
	makeBillboard(nest, "EGG NEST  |  5 EGGS")
	for i = 1, 5 do
		local egg = Instance.new("Part")
		egg.Name = "NestEgg" .. i
		egg.Shape = Enum.PartType.Ball
		egg.Size = Vector3.new(5, 6, 5)
		egg.Position = nest.Position + Vector3.new((i - 3) * 4.5, 4, 0)
		egg.Color = Color3.fromHSV(i / 5, 0.75, 1)
		egg.Material = Enum.Material.Neon
		egg.Anchored = true
		egg.Parent = center
	end
end

local function buildTraining(root: Folder)
	local folder = Instance.new("Folder")
	folder.Name = "TrainingAndGates"
	folder.Parent = root

	for i, treadmill in ipairs(Config.TREADMILLS) do
		local x = (i - 3.5) * 18
		local pad = makePart(folder, "Treadmill_" .. i, Vector3.new(14, 2, 24), Vector3.new(x, 3, -125), Color3.fromHSV(i / 8, 0.75, 1), Enum.Material.Neon)
		makeBillboard(pad, treadmill.Name .. "  |  +" .. treadmill.SpeedPerSecond .. " SPEED/S")
		pad:SetAttribute("Tier", i)
		pad:SetAttribute("SpeedPerSecond", treadmill.SpeedPerSecond)
	end

	for i, gate in ipairs(Config.TRAIL_GATES) do
		local x = (i - 4) * 20
		local postA = makePart(folder, gate.Name .. "_Left", Vector3.new(2, 18, 2), Vector3.new(x - 8, 9, 145), Color3.fromHSV(i / 8, 0.8, 1), Enum.Material.Neon)
		local postB = makePart(folder, gate.Name .. "_Right", Vector3.new(2, 18, 2), Vector3.new(x + 8, 9, 145), postA.Color, Enum.Material.Neon)
		local top = makePart(folder, gate.Name .. "_Top", Vector3.new(18, 2, 2), Vector3.new(x, 18, 145), postA.Color, Enum.Material.Neon)
		makeBillboard(top, gate.Name .. "  |  " .. gate.RequiredSpeed .. " SPEED")
		top:SetAttribute("RequiredSpeed", gate.RequiredSpeed)
		postB:SetAttribute("RequiredSpeed", gate.RequiredSpeed)
	end
end

local function buildWorlds(root: Folder)
	local worlds = Instance.new("Folder")
	worlds.Name = "WorldZones"
	worlds.Parent = root
	for i, world in ipairs(Config.WORLDS) do
		local angle = ((i - 1) / #Config.WORLDS) * math.pi * 2
		local position = Vector3.new(math.cos(angle) * 330, -2, math.sin(angle) * 330)
		local zone = makePart(worlds, "World_" .. i, Vector3.new(90, 4, 90), position, Color3.fromHSV(i / #Config.WORLDS, 0.65, 0.85), Enum.Material.SmoothPlastic)
		makeBillboard(zone, world.Name .. "  |  " .. world.RequiredSpeed .. " SPEED")
		zone:SetAttribute("RequiredSpeed", world.RequiredSpeed)
		zone:SetAttribute("WorldIndex", i)
	end
end

function MapBuilder.Build()
	local old = Workspace:FindFirstChild("SimulatorMap")
	if old then old:Destroy() end

	local root = Instance.new("Folder")
	root.Name = "SimulatorMap"
	root.Parent = Workspace

	buildCenter(root)
	buildBases(root)
	buildTraining(root)
	buildWorlds(root)

	Workspace.Gravity = 196.2
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "MainSpawn"
	spawn.Size = Vector3.new(12, 1, 12)
	spawn.Position = Vector3.new(0, 4, 0)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Parent = root

	return root
end

return MapBuilder