--!strict
-- Procedural 3D environment. Designed to remain reasonably light on mobile devices.
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local MapBuilder = {}

local PALETTE = {
	Night = Color3.fromRGB(14, 22, 39),
	DeepBlue = Color3.fromRGB(22, 48, 78),
	GlassBlue = Color3.fromRGB(72, 190, 255),
	Gold = Color3.fromRGB(255, 190, 65),
	White = Color3.fromRGB(230, 241, 255),
	Grass = Color3.fromRGB(77, 139, 76),
	Soil = Color3.fromRGB(91, 66, 48),
}

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end

local function neonTrim(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, transparency: number?)
	local p = part(parent, name, size, cf, color, Enum.Material.Neon)
	p.Transparency = transparency or 0
	p.CanCollide = false
	return p
end

local function label(parent: BasePart, text: string, width: number?)
	local gui = Instance.new("BillboardGui")
	gui.Name = "WorldLabel"
	gui.Size = UDim2.fromOffset(width or 260, 54)
	gui.StudsOffset = Vector3.new(0, 5, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 240
	gui.Parent = parent

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = PALETTE.Night
	frame.BackgroundTransparency = 0.12
	frame.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.Color = PALETTE.GlassBlue
	stroke.Thickness = 2
	stroke.Transparency = 0.15
	stroke.Parent = frame

	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.fromScale(0.94, 0.86)
	textLabel.Position = UDim2.fromScale(0.03, 0.07)
	textLabel.BackgroundTransparency = 1
	textLabel.Text = text
	textLabel.TextColor3 = PALETTE.White
	textLabel.TextStrokeTransparency = 0.8
	textLabel.Font = Enum.Font.GothamBlack
	textLabel.TextScaled = true
	textLabel.Parent = frame
end

local function pointLight(parent: BasePart, color: Color3, brightness: number, range: number)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Brightness = brightness
	light.Range = range
	light.Shadows = true
	light.Parent = parent
	return light
end

local function makeTree(parent: Instance, position: Vector3, scale: number, leafColor: Color3)
	local tree = Instance.new("Model")
	tree.Name = "LowPolyTree"
	tree.Parent = parent
	local trunk = part(tree, "Trunk", Vector3.new(2.1, 8, 2.1) * scale, CFrame.new(position + Vector3.new(0, 4 * scale, 0)), Color3.fromRGB(103, 69, 43), Enum.Material.Wood)
	part(tree, "CanopyLower", Vector3.new(8, 7, 8) * scale, CFrame.new(position + Vector3.new(0, 9 * scale, 0)), leafColor, Enum.Material.Grass, Enum.PartType.Ball)
	part(tree, "CanopyUpper", Vector3.new(6, 6, 6) * scale, CFrame.new(position + Vector3.new(0, 13 * scale, 0)), leafColor:Lerp(Color3.new(1,1,1), 0.12), Enum.Material.Grass, Enum.PartType.Ball)
	trunk.CanCollide = true
end

local function makeRock(parent: Instance, position: Vector3, scale: number, color: Color3)
	local rock = part(parent, "Rock", Vector3.new(5, 3, 4) * scale, CFrame.new(position) * CFrame.Angles(0, math.rad(math.random(0, 359)), math.rad(math.random(-12, 12))), color, Enum.Material.Slate, Enum.PartType.Ball)
	rock.CanCollide = true
end

local function buildBase(plot: Model, index: number, center: Vector3)
	local floor = part(plot, "BaseFloor", Vector3.new(58, 3, 48), CFrame.new(center), Color3.fromRGB(32, 43, 63), Enum.Material.Slate)
	floor.MaterialVariant = ""
	part(plot, "FloorInset", Vector3.new(50, 0.25, 40), CFrame.new(center + Vector3.new(0, 1.65, 0)), Color3.fromRGB(42, 61, 83), Enum.Material.Metal)
	neonTrim(plot, "FrontNeon", Vector3.new(58, 0.65, 0.7), CFrame.new(center + Vector3.new(0, 2, 24)), PALETTE.GlassBlue)
	neonTrim(plot, "LeftNeon", Vector3.new(0.7, 0.65, 48), CFrame.new(center + Vector3.new(-29, 2, 0)), PALETTE.GlassBlue)
	neonTrim(plot, "RightNeon", Vector3.new(0.7, 0.65, 48), CFrame.new(center + Vector3.new(29, 2, 0)), PALETTE.GlassBlue)

	local wall = part(plot, "BackGlassWall", Vector3.new(58, 17, 1.2), CFrame.new(center + Vector3.new(0, 10, -23)), Color3.fromRGB(68, 157, 205), Enum.Material.Glass)
	wall.Transparency = 0.48
	wall.CastShadow = false
	for _, x in ipairs({-29, 29}) do
		local side = part(plot, "SideGlassWall", Vector3.new(1.2, 17, 48), CFrame.new(center + Vector3.new(x, 10, 0)), Color3.fromRGB(68, 157, 205), Enum.Material.Glass)
		side.Transparency = 0.52
		side.CastShadow = false
	end

	local sign = part(plot, "BaseSign", Vector3.new(18, 5, 0.8), CFrame.new(center + Vector3.new(0, 14, -22)), PALETTE.DeepBlue, Enum.Material.Metal)
	label(sign, "PLAYER BASE " .. index .. "  •  0 / 20 ROBOTS", 290)
	neonTrim(plot, "SignTopGlow", Vector3.new(18, 0.22, 0.3), sign.CFrame * CFrame.new(0, 2.6, -0.5), PALETTE.GlassBlue)

	for slot = 1, 8 do
		local row = math.floor((slot - 1) / 4)
		local col = (slot - 1) % 4
		local pos = center + Vector3.new(-18 + col * 12, 3, -10 + row * 17)
		local stand = part(plot, "RobotStand_" .. slot, Vector3.new(7, 1, 7), CFrame.new(pos), Color3.fromRGB(54, 66, 88), Enum.Material.Metal)
		stand:SetAttribute("Slot", slot)
		neonTrim(plot, "StandRing_" .. slot, Vector3.new(7.2, 0.18, 7.2), CFrame.new(pos + Vector3.new(0, 0.58, 0)), Color3.fromRGB(77, 196, 255), 0.18)
	end
	plot:SetAttribute("BaseIndex", index)
	plot:SetAttribute("OwnerUserId", 0)
	plot:SetAttribute("RobotCapacity", 20)
end

local function buildBases(root: Folder)
	local bases = Instance.new("Folder")
	bases.Name = "PlayerBases"
	bases.Parent = root
	for index = 1, Config.MAX_PLAYERS do
		local angle = ((index - 1) / Config.MAX_PLAYERS) * math.pi * 2
		local center = Vector3.new(math.cos(angle) * 112, 2, math.sin(angle) * 112)
		local plot = Instance.new("Model")
		plot.Name = "Base" .. index
		plot.Parent = bases
		buildBase(plot, index, center)
	end
end

local function buildCenter(root: Folder)
	local center = Instance.new("Folder")
	center.Name = "CentralHub"
	center.Parent = root

	local foundation = part(center, "CircularFoundation", Vector3.new(176, 8, 176), CFrame.new(0, -1, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(21, 31, 51), Enum.Material.Concrete, Enum.PartType.Cylinder)
	local deck = part(center, "PolishedHubFloor", Vector3.new(158, 2, 158), CFrame.new(0, 4, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(40, 54, 76), Enum.Material.Slate, Enum.PartType.Cylinder)
	neonTrim(center, "OuterCircularGlow", Vector3.new(180, 0.8, 180), CFrame.new(0, 3, 0) * CFrame.Angles(0, 0, math.rad(90)), PALETTE.GlassBlue, 0.08)
	label(deck, "STEAL AN EGG SIMULATOR", 330)

	-- Radial floor markings and decorative light pylons.
	for i = 1, 12 do
		local a = (i / 12) * math.pi * 2
		local pos = Vector3.new(math.cos(a) * 68, 5.2, math.sin(a) * 68)
		local marker = part(center, "HubFloorMarker", Vector3.new(2, 0.22, 20), CFrame.new(pos) * CFrame.Angles(0, -a, 0), Color3.fromRGB(80, 119, 151), Enum.Material.Metal)
		marker.CanCollide = false
		local pillar = part(center, "LightPylon", Vector3.new(2, 14, 2), CFrame.new(math.cos(a) * 79, 10, math.sin(a) * 79), PALETTE.DeepBlue, Enum.Material.Metal)
		neonTrim(center, "PylonLight", Vector3.new(2.3, 0.4, 2.3), pillar.CFrame * CFrame.new(0, 5.7, 0), PALETTE.GlassBlue)
		pointLight(pillar, PALETTE.GlassBlue, 1.4, 22)
	end

	local arena = part(center, "FightArena", Vector3.new(48, 3, 48), CFrame.new(0, 7, 0), Color3.fromRGB(45, 27, 67), Enum.Material.Metal)
	neonTrim(center, "ArenaOutline", Vector3.new(51, 0.5, 51), CFrame.new(0, 8.7, 0), Color3.fromRGB(190, 80, 255), 0.08)
	label(arena, "ROBOT 1V1 ARENA", 260)
	for _, x in ipairs({-22, 22}) do
		for _, z in ipairs({-22, 22}) do
			local post = part(center, "ArenaCorner", Vector3.new(2, 13, 2), CFrame.new(x, 14, z), Color3.fromRGB(65, 43, 94), Enum.Material.Metal)
			neonTrim(center, "ArenaCornerGlow", Vector3.new(2.2, 0.4, 2.2), post.CFrame * CFrame.new(0, 5.8, 0), Color3.fromRGB(206, 100, 255))
		end
	end

	local conveyor = part(center, "EggConveyor", Vector3.new(74, 2, 13), CFrame.new(0, 6, 58), Color3.fromRGB(39, 48, 62), Enum.Material.Metal)
	label(conveyor, "EGG CONVEYOR")
	for lane = -1, 1, 2 do
		neonTrim(center, "ConveyorEdge", Vector3.new(74, 0.35, 0.35), CFrame.new(0, 7.2, 58 + lane * 6), PALETTE.Gold)
	end
	for i = 1, 10 do
		part(center, "ConveyorRoller", Vector3.new(1.2, 0.7, 12.4), CFrame.new(-34 + i * 7, 7.1, 58), Color3.fromRGB(100, 112, 129), Enum.Material.Metal, Enum.PartType.Cylinder).Orientation = Vector3.new(0, 0, 90)
	end

	local nest = part(center, "EggNest", Vector3.new(28, 3, 22), CFrame.new(0, 6, -58), Color3.fromRGB(102, 72, 43), Enum.Material.WoodPlanks)
	label(nest, "EGG NEST  •  5 EGGS")
	for i = 1, 5 do
		local egg = part(center, "NestEgg" .. i, Vector3.new(4.4, 5.4, 4.4), CFrame.new((i - 3) * 5, 11, -58) * CFrame.Angles(0, math.rad(i * 17), math.rad((i % 2 == 0) and 8 or -8)), Color3.fromHSV(i / 5, 0.62, 1), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		egg:SetAttribute("EggIndex", i)
		local highlight = Instance.new("Highlight")
		highlight.FillColor = egg.Color
		highlight.FillTransparency = 0.68
		highlight.OutlineTransparency = 0.2
		highlight.Parent = egg
	end
end

local function buildTraining(root: Folder)
	local folder = Instance.new("Folder")
	folder.Name = "TrainingAndGates"
	folder.Parent = root

	for i, treadmill in ipairs(Config.TREADMILLS) do
		local x = (i - 3.5) * 19
		local base = CFrame.new(x, 5, -145)
		local deck = part(folder, "Treadmill_" .. i, Vector3.new(15, 2, 25), base, Color3.fromRGB(35, 46, 65), Enum.Material.Metal)
		deck:SetAttribute("Tier", i)
		deck:SetAttribute("SpeedPerSecond", treadmill.SpeedPerSecond)
		label(deck, treadmill.Name .. "  •  +" .. treadmill.SpeedPerSecond .. " SPEED / SEC", 250)
		neonTrim(folder, "TreadmillSideGlow", Vector3.new(0.35, 0.25, 23), base * CFrame.new(-7.4, 1.1, 0), Color3.fromHSV(i / 8, 0.75, 1))
		neonTrim(folder, "TreadmillSideGlow", Vector3.new(0.35, 0.25, 23), base * CFrame.new(7.4, 1.1, 0), Color3.fromHSV(i / 8, 0.75, 1))
		for roller = 1, 7 do
			part(folder, "TreadmillRoller", Vector3.new(1.1, 0.5, 13), base * CFrame.new(-6 + roller * 2, 1.25, 0), Color3.fromRGB(115, 126, 143), Enum.Material.Metal, Enum.PartType.Cylinder).Orientation = Vector3.new(0, 0, 90)
		end
	end

	for i, gate in ipairs(Config.TRAIL_GATES) do
		local x = (i - 4) * 21
		local color = Color3.fromHSV(i / 8, 0.78, 1)
		local left = part(folder, gate.Name .. "_Left", Vector3.new(2.4, 19, 2.4), CFrame.new(x - 8, 11, 160), color, Enum.Material.Metal)
		local right = part(folder, gate.Name .. "_Right", Vector3.new(2.4, 19, 2.4), CFrame.new(x + 8, 11, 160), color, Enum.Material.Metal)
		local top = part(folder, gate.Name .. "_Top", Vector3.new(18.5, 2.4, 2.4), CFrame.new(x, 20, 160), color, Enum.Material.Metal)
		neonTrim(folder, "GateLeftGlow", Vector3.new(0.5, 18, 0.5), left.CFrame, color)
		neonTrim(folder, "GateRightGlow", Vector3.new(0.5, 18, 0.5), right.CFrame, color)
		neonTrim(folder, "GateTopGlow", Vector3.new(17, 0.5, 0.5), top.CFrame, color)
		top:SetAttribute("RequiredSpeed", gate.RequiredSpeed)
		label(top, gate.Name .. "  •  " .. gate.RequiredSpeed .. " SPEED", 220)
	end
end

local function buildWorlds(root: Folder)
	local worlds = Instance.new("Folder")
	worlds.Name = "WorldZones"
	worlds.Parent = root

	local worldColors = {
		Color3.fromRGB(91, 157, 82), Color3.fromRGB(213, 166, 91),
		Color3.fromRGB(185, 222, 244), Color3.fromRGB(255, 145, 208),
		Color3.fromRGB(198, 72, 45), Color3.fromRGB(42, 137, 170),
		Color3.fromRGB(170, 205, 255), Color3.fromRGB(60, 75, 133),
		Color3.fromRGB(106, 80, 173), Color3.fromRGB(53, 35, 105),
	}
	for i, world in ipairs(Config.WORLDS) do
		local angle = ((i - 1) / #Config.WORLDS) * math.pi * 2
		local center = Vector3.new(math.cos(angle) * 355, 0, math.sin(angle) * 355)
		local color = worldColors[i] or Color3.fromHSV(i / #Config.WORLDS, 0.65, 0.85)
		local model = Instance.new("Model")
		model.Name = "World_" .. i .. "_" .. world.Name:gsub("%s+", "")
		model.Parent = worlds

		local island = part(model, "IslandTerrain", Vector3.new(112, 13, 112), CFrame.new(center + Vector3.new(0, -5, 0)), color, Enum.Material.Grass, Enum.PartType.Cylinder)
		island.Orientation = Vector3.new(0, 0, 90)
		local rim = part(model, "IslandRockRim", Vector3.new(116, 8, 116), CFrame.new(center + Vector3.new(0, -11, 0)), Color3.fromRGB(76, 83, 101), Enum.Material.Rock, Enum.PartType.Cylinder)
		rim.Orientation = Vector3.new(0, 0, 90)
		local path = part(model, "MainPath", Vector3.new(14, 0.5, 74), CFrame.new(center + Vector3.new(0, 1.8, 5)), Color3.fromRGB(190, 176, 145), Enum.Material.Cobblestone)
		path.CanCollide = true

		local portal = part(model, "WorldPortal", Vector3.new(18, 22, 2), CFrame.new(center + Vector3.new(0, 12, -42)), color, Enum.Material.Glass)
		portal.Transparency = 0.48
		portal.CanCollide = false
		neonTrim(model, "PortalFrame", Vector3.new(20, 1, 1), portal.CFrame * CFrame.new(0, 11, 0), color)
		neonTrim(model, "PortalBase", Vector3.new(20, 1, 1), portal.CFrame * CFrame.new(0, -11, 0), color)
		label(portal, world.Name .. "  •  " .. world.RequiredSpeed .. " SPEED", 260)
		pointLight(portal, color, 1.5, 35)

		for treeIndex = 1, 5 do
			local a = (treeIndex / 5) * math.pi * 2
			local pos = center + Vector3.new(math.cos(a) * 38, 2, math.sin(a) * 34)
			makeTree(model, pos, 0.7 + (treeIndex % 3) * 0.12, color:Lerp(Color3.fromRGB(40, 105, 57), 0.35))
		end
		for rockIndex = 1, 4 do
			local a = (rockIndex / 4) * math.pi * 2 + 0.4
			makeRock(model, center + Vector3.new(math.cos(a) * 48, 2, math.sin(a) * 45), 0.7 + rockIndex * 0.08, Color3.fromRGB(91, 96, 105))
		end
		island:SetAttribute("RequiredSpeed", world.RequiredSpeed)
		island:SetAttribute("WorldIndex", i)
	end
end

local function buildOcean(root: Folder)
	local ocean = part(root, "Ocean", Vector3.new(1600, 8, 1600), CFrame.new(0, -19, 0), Color3.fromRGB(25, 112, 157), Enum.Material.Water)
	ocean.Transparency = 0.12
	ocean.Reflectance = 0.08
	ocean.CanCollide = false
end

function MapBuilder.Build()
	local old = Workspace:FindFirstChild("SimulatorMap")
	if old then old:Destroy() end
	local root = Instance.new("Folder")
	root.Name = "SimulatorMap"
	root.Parent = Workspace

	buildOcean(root)
	buildCenter(root)
	buildBases(root)
	buildTraining(root)
	buildWorlds(root)

	Workspace.Gravity = 196.2
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "MainSpawn"
	spawn.Size = Vector3.new(14, 1.2, 14)
	spawn.Position = Vector3.new(0, 9, 0)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Material = Enum.Material.Metal
	spawn.Color = PALETTE.GlassBlue
	spawn.Parent = root
	pointLight(spawn, PALETTE.GlassBlue, 1.2, 18)
	return root
end

return MapBuilder