--!strict
-- Bahía Sol para Roblox · arranque del servidor
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))

local World = require(script.Parent:WaitForChild("World"))
local Rail = require(script.Parent:WaitForChild("Rail"))
local Cars = require(script.Parent:WaitForChild("Cars"))

math.randomseed(2024)
World.build()
Rail.build()
Cars.build(World.carSpots)

-- dinero de cada jugador
local function setup(plr: Player)
	if plr:FindFirstChild("leaderstats") then
		return
	end
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	ls.Parent = plr
	local m = Instance.new("IntValue")
	m.Name = "Dinero"
	m.Value = 100
	m.Parent = ls
end
Players.PlayerAdded:Connect(setup)
for _, plr in Players:GetPlayers() do
	setup(plr)
end

-- día y noche; las farolas se encienden solas
local wasNight: boolean? = nil
RunService.Heartbeat:Connect(function(dt)
	Lighting.ClockTime = (Lighting.ClockTime + dt * 24 / (Config.DAY_MINUTES * 60)) % 24
	local night = Lighting.ClockTime < 6.5 or Lighting.ClockTime > 19.5
	if night ~= wasNight then
		wasNight = night
		for _, l in World.lamps do
			l.Enabled = night
		end
	end
	Rail.update(dt)
	Cars.update(dt)
end)
