--!strict
-- Tyau preview: open this file to see the palette in action.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local MAX_HEALTH: number = 100
local REGEN_RATE = 2.5

export type Stats = {
	health: number,
	name: string,
	alive: boolean?,
}

local Character = {}
Character.__index = Character

--- Creates a new character wrapper.
function Character.new(player: Player, stats: Stats?): typeof(Character)
	local self = setmetatable({}, Character)
	self.player = player
	self.stats = stats or { health = MAX_HEALTH, name = player.Name, alive = true }
	return self
end

@native
function Character:Damage(amount: number)
	if amount <= 0 or not self.stats.alive then
		return
	end

	self.stats.health = math.max(self.stats.health - amount, 0)
	print(`{self.stats.name} took {amount} damage\n`)

	if self.stats.health == 0 then
		self.stats.alive = false
	end
end

local function regen<T>(list: { T }, dt: number)
	for _, char in list do
		local c = char :: any
		if c.stats.alive and c.stats.health < MAX_HEALTH then
			c.stats.health += REGEN_RATE * dt
		end
	end
end

RunService.Heartbeat:Connect(function(dt)
	regen({}, dt)
end)

return Character
