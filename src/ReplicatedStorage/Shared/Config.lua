--!strict
local Config = {}

Config.MAX_PLAYERS = 6
Config.STARTING_SPEED = 0
Config.STARTING_COINS = 100
Config.STARTING_EGGS = 0

Config.TREADMILLS = {
	{ Name = "Starter Treadmill", SpeedPerSecond = 1, Cost = 0 },
	{ Name = "Turbo Treadmill", SpeedPerSecond = 3, Cost = 250 },
	{ Name = "Neon Treadmill", SpeedPerSecond = 7, Cost = 1_000 },
	{ Name = "Plasma Treadmill", SpeedPerSecond = 15, Cost = 5_000 },
	{ Name = "Galaxy Treadmill", SpeedPerSecond = 35, Cost = 20_000 },
	{ Name = "Quantum Treadmill", SpeedPerSecond = 80, Cost = 100_000 },
}

Config.WORLDS = {
	{ Name = "Spawn Island", RequiredSpeed = 0 },
	{ Name = "Grass World", RequiredSpeed = 25 },
	{ Name = "Desert World", RequiredSpeed = 75 },
	{ Name = "Snow World", RequiredSpeed = 175 },
	{ Name = "Candy World", RequiredSpeed = 400 },
	{ Name = "Lava World", RequiredSpeed = 900 },
	{ Name = "Ocean World", RequiredSpeed = 2_000 },
	{ Name = "Cloud World", RequiredSpeed = 5_000 },
	{ Name = "Space World", RequiredSpeed = 12_000 },
	{ Name = "Galaxy World", RequiredSpeed = 30_000 },
}

Config.TRAIL_GATES = {
	{ Name = "Green Gate", RequiredSpeed = 10 },
	{ Name = "Blue Gate", RequiredSpeed = 50 },
	{ Name = "Purple Gate", RequiredSpeed = 150 },
	{ Name = "Gold Gate", RequiredSpeed = 500 },
	{ Name = "Red Gate", RequiredSpeed = 1_500 },
	{ Name = "Rainbow Gate", RequiredSpeed = 5_000 },
	{ Name = "Galaxy Gate", RequiredSpeed = 15_000 },
}

Config.EGGS = {
	{ Name = "Starter Egg", Cost = 50, Rarities = { Common = 70, Uncommon = 23, Rare = 7 } },
	{ Name = "Forest Egg", Cost = 250, Rarities = { Common = 55, Uncommon = 30, Rare = 12, Legendary = 3 } },
	{ Name = "Galaxy Egg", Cost = 5_000, Rarities = { Uncommon = 40, Rare = 35, Legendary = 20, Secret = 5 } },
}

Config.ROBOT_INCOME = {
	Common = 1,
	Uncommon = 3,
	Rare = 8,
	Legendary = 25,
	Secret = 100,
}

return Config