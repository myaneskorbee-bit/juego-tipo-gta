--!strict
-- Bahía Sol · pantalla del jugador: dinero, hora, velocímetro, megafonía del tren y ayuda
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local plr = Players.LocalPlayer
local RED = Color3.fromRGB(200, 16, 46)

local gui = Instance.new("ScreenGui")
gui.Name = "BahiaSolHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = plr:WaitForChild("PlayerGui")

local function label(parent: Instance, text: string, pos: UDim2, size: UDim2, bg: Color3?, fg: Color3?): TextLabel
	local t = Instance.new("TextLabel")
	t.Position = pos
	t.Size = size
	t.BackgroundColor3 = bg or Color3.fromRGB(27, 16, 48)
	t.BackgroundTransparency = if bg then 0 else 0.2
	t.TextColor3 = fg or Color3.new(1, 1, 1)
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.Text = text
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 10)
	c.Parent = t
	local p = Instance.new("UIPadding")
	p.PaddingLeft = UDim.new(0, 8)
	p.PaddingRight = UDim.new(0, 8)
	p.PaddingTop = UDim.new(0, 3)
	p.PaddingBottom = UDim.new(0, 3)
	p.Parent = t
	t.Parent = parent
	return t
end

do
	local Logo = require(RS:WaitForChild("Shared"):WaitForChild("Logo"))
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.Position = UDim2.new(0, 8, 0, 4)
	holder.Size = UDim2.new(0, 124, 0, 100)
	holder.Parent = gui
	Logo.draw(holder, 2)
end
local money = label(gui, "$100", UDim2.new(1, -142, 0, 8), UDim2.new(0, 130, 0, 38), nil, Color3.fromRGB(120, 255, 160))
local clock = label(gui, "12:00", UDim2.new(1, -112, 0, 52), UDim2.new(0, 100, 0, 28))
local speed = label(gui, "0 km/h", UDim2.new(0.5, -70, 1, -70), UDim2.new(0, 140, 0, 44))
speed.Visible = false
local ann = label(gui, "", UDim2.new(0.5, -300, 0, 60), UDim2.new(0, 600, 0, 64))
ann.Visible = false
ann.TextWrapped = true
local help = label(gui, "", UDim2.new(0.5, -260, 0.5, -150), UDim2.new(0, 520, 0, 300))
help.TextScaled = false
help.TextSize = 17
help.TextWrapped = true
help.TextXAlignment = Enum.TextXAlignment.Left
help.TextYAlignment = Enum.TextYAlignment.Top
help.Text = "BAHÍA SOL · CÓMO SE JUEGA\n\n• Muévete con W A S D y salta con Espacio.\n• Coches: acércate y pulsa E para conducir. W acelera, S frena y marcha atrás, A/D giran. Espacio para bajarte.\n• Tren de cercanías: 2 vías y 6 estaciones. Espera en el andén detrás de la línea amarilla, entra cuando se abran las puertas y siéntate. Ganas $10 en cada estación.\n• Los andenes están al lado de la vía, sin tocar el tren. Se sube al andén por el escalón de atrás.\n• De noche se encienden solas las farolas.\n\nPulsa H para cerrar esta ayuda."
help.Visible = true
local hb = Instance.new("TextButton")
hb.Position = UDim2.new(0, 140, 0, 10)
hb.Size = UDim2.new(0, 40, 0, 34)
hb.BackgroundColor3 = Color3.fromRGB(27, 16, 48)
hb.TextColor3 = Color3.new(1, 1, 1)
hb.Font = Enum.Font.GothamBlack
hb.TextScaled = true
hb.Text = "?"
hb.Parent = gui
local hc = Instance.new("UICorner")
hc.Parent = hb
hb.Activated:Connect(function()
	help.Visible = not help.Visible
end)
UIS.InputBegan:Connect(function(i, gp)
	if not gp and i.KeyCode == Enum.KeyCode.H then
		help.Visible = not help.Visible
	end
end)
task.delay(12, function()
	help.Visible = false
end)

-- dinero
task.spawn(function()
	local ls = plr:WaitForChild("leaderstats")
	local m = ls:WaitForChild("Dinero") :: IntValue
	local function upd()
		money.Text = "$" .. m.Value
	end
	m.Changed:Connect(upd)
	upd()
end)

-- megafonía del tren en español y en inglés
local annT = 0
local ev = RS:WaitForChild("Announce") :: RemoteEvent
ev.OnClientEvent:Connect(function(kind: string, st: string, line: string, track: number, pos: Vector3)
	local ch = plr.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hrp or (hrp.Position - pos).Magnitude > 260 then
		return
	end
	if kind == "arrive" then
		ann.Text = "📢 " .. line .. " · Vía " .. track .. " · Estación " .. st .. ". Bienvenidos.  🇬🇧 Station " .. st .. ". Welcome."
	else
		ann.Text = "📢 Atención: cierre de puertas. Próxima estación: " .. st .. ".  🇬🇧 Doors closing. Next station: " .. st .. "."
	end
	ann.Visible = true
	annT = 7
end)

RunService.RenderStepped:Connect(function(dt)
	local t = Lighting.ClockTime
	clock.Text = string.format("%02d:%02d %s", math.floor(t), math.floor((t % 1) * 60), if t > 6.5 and t < 19.5 then "☀" else "☾")
	if annT > 0 then
		annT -= dt
		if annT <= 0 then
			ann.Visible = false
		end
	end
	local ch = plr.Character
	local h = ch and ch:FindFirstChildOfClass("Humanoid")
	local s = h and h.SeatPart
	if s and s:IsA("VehicleSeat") then
		speed.Visible = true
		local v = s.AssemblyLinearVelocity
		speed.Text = math.floor(Vector3.new(v.X, 0, v.Z).Magnitude * 1.1) .. " km/h"
	else
		speed.Visible = false
	end
end)
