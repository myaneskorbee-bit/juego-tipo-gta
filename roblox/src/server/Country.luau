--!strict
-- Bahía Sol · el campo (tierra firme al este): autopista AP-7 de peaje, carretera convencional, granjas con animales,
-- casas de campo, olivares y cultivos, tractores, aerogeneradores, obra con grúa, pueblo con iglesia
-- (campanas cada hora y misa a las 12:00) y otra iglesia junto a la ciudad. Animales también en la ciudad.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local B = require(script.Parent:WaitForChild("Build"))
local Signs = require(script.Parent:WaitForChild("Signs"))
local Jobs = require(script.Parent:WaitForChild("Jobs"))
local rgb = B.rgb

local Country = {}
local folder: Folder
local W: any
local I: any
local G = Config.GROUND
local anims = {} :: { (number) -> () }
local bells = {} :: { BasePart }
local cds = {} :: { [string]: number }
Country.travel = {} :: { [string]: CFrame }

local function prompt(p: BasePart, action: string, obj: string, hold: number, dist: number?): ProximityPrompt
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText = action
	pr.ObjectText = obj
	pr.HoldDuration = hold
	pr.MaxActivationDistance = dist or 10
	pr.RequiresLineOfSight = false
	pr.Parent = p
	return pr
end
local function work(plr: Player, team: string, id: string, cd: number, pay: number, text: string, hint: string)
	if team ~= "" and not (plr.Team and plr.Team.Name == team) then
		Jobs.say(plr, hint)
		return
	end
	local k = id .. plr.UserId
	if (cds[k] or 0) > os.clock() then
		Jobs.say(plr, "Espera " .. math.ceil(cds[k] - os.clock()) .. " s")
		return
	end
	cds[k] = os.clock() + cd
	if pay > 0 then
		Jobs.pay(plr, pay)
	end
	Jobs.say(plr, text)
end

-- animal de cuatro patas que pasea por un cercado
local function beast(cx: number, cz: number, r: number, body: Color3, spot: Color3?, s: number, name: string)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = folder
	local y = G
	local parts = {}
	local defs = {
		{ Vector3.new(2.2, 2, 4.4), Vector3.new(0, 2.6, 0), body },
		{ Vector3.new(1.5, 1.5, 1.8), Vector3.new(0, 3.4, -2.8), body },
		{ Vector3.new(0.5, 1.6, 0.5), Vector3.new(-0.7, 0.8, -1.6), body },
		{ Vector3.new(0.5, 1.6, 0.5), Vector3.new(0.7, 0.8, -1.6), body },
		{ Vector3.new(0.5, 1.6, 0.5), Vector3.new(-0.7, 0.8, 1.6), body },
		{ Vector3.new(0.5, 1.6, 0.5), Vector3.new(0.7, 0.8, 1.6), body },
	}
	if spot then
		table.insert(defs, { Vector3.new(2.3, 1.2, 1.6), Vector3.new(0, 2.9, 0.6), spot })
	end
	for _, d in defs do
		local p = B.part(m, d[1] * s, CFrame.new(), d[3], Enum.Material.SmoothPlastic)
		p.CanCollide = false
		table.insert(parts, { p = p, off = d[2] * s })
	end
	local ph = math.random() * 10
	table.insert(anims, function(t: number)
		local a = t * 0.08 + ph
		local px, pz = cx + math.cos(a) * r, cz + math.sin(a * 1.3) * r * 0.6
		local nx, nz = cx + math.cos(a + 0.05) * r, cz + math.sin((a + 0.05) * 1.3) * r * 0.6
		local cf = CFrame.lookAt(Vector3.new(px, y, pz), Vector3.new(nx, y, nz))
		for i, q in parts do
			local leg = if i >= 3 and i <= 6 then math.sin(t * 5 + i) * 0.25 else 0
			q.p.CFrame = cf * CFrame.new(q.off) * CFrame.Angles(leg, 0, 0)
		end
	end)
end

local function fence(cx: number, cz: number, w: number, d: number)
	for _, e in { { 0, -d / 2, w, 0.4 }, { 0, d / 2, w, 0.4 }, { -w / 2, 0, 0.4, d }, { w / 2, 0, 0.4, d } } do
		B.part(folder, Vector3.new(e[3], 0.4, e[4]), CFrame.new(cx + e[1], G + 2.6, cz + e[2]), rgb(150, 110, 70), Enum.Material.Wood)
		B.part(folder, Vector3.new(e[3], 0.4, e[4]), CFrame.new(cx + e[1], G + 1.4, cz + e[2]), rgb(150, 110, 70), Enum.Material.Wood)
	end
end

local function farmhouse(x: number, z: number, n: number)
	-- casa de campo blanca con tejado de teja, granero rojo, cercado y animales
	B.part(folder, Vector3.new(30, 14, 20), CFrame.new(x, G + 7, z), rgb(250, 248, 240), Enum.Material.Plaster)
	B.part(folder, Vector3.new(32, 2, 22), CFrame.new(x, G + 15, z), rgb(180, 80, 50), Enum.Material.Slate)
	B.part(folder, Vector3.new(4, 7, 0.4), CFrame.new(x, G + 3.5, z + 10.1), rgb(110, 70, 40), Enum.Material.Wood)
	local barn = B.part(folder, Vector3.new(26, 18, 34), CFrame.new(x + 40, G + 9, z - 4), rgb(170, 40, 35), Enum.Material.WoodPlanks)
	B.part(folder, Vector3.new(27, 2, 35), CFrame.new(x + 40, G + 19, z - 4), rgb(90, 90, 96), Enum.Material.CorrodedMetal)
	local sg = B.part(folder, Vector3.new(14, 3, 0.4), CFrame.new(x, G + 12, z + 10.3), rgb(250, 248, 240), Enum.Material.SmoothPlastic)
	local names = { "Cortijo El Olivar", "Granja Los Álamos", "Finca La Encina", "Granja San Isidro", "Cortijo Buenavista", "Finca El Molino" }
	B.sign(sg, Enum.NormalId.Back, names[(n - 1) % #names + 1], rgb(250, 248, 240), rgb(120, 70, 30))
	-- cercado con vacas, ovejas y cerdos
	local px, pz = x - 10, z + 50
	fence(px, pz, 60, 40)
	for k = 1, 3 do
		beast(px, pz, 14, rgb(250, 250, 250), rgb(30, 30, 30), 1.3, "Vaca")
	end
	for k = 1, 4 do
		beast(px + 5, pz, 10, rgb(240, 236, 220), nil, 0.7, "Oveja")
	end
	for k = 1, 2 do
		beast(px - 5, pz, 8, rgb(240, 170, 170), nil, 0.6, "Cerdo")
	end
	for k = 1, 5 do
		I.animal(x - 20 + k * 3, z + 16, G, rgb(250, 250, 250), rgb(220, 60, 40), 0.35, "Gallina")
	end
	local feed = B.part(folder, Vector3.new(6, 2, 2), CFrame.new(px + 25, G + 1, pz - 18), rgb(140, 100, 60), Enum.Material.Wood)
	prompt(feed, "Dar de comer a los animales", "Comedero", 2).Triggered:Connect(function(plr)
		work(plr, "Agricultores", "feed", 15, 25, "🐄 Has dado de comer a los animales. +$25", "Hazte agricultor/a en el quiosco verde de la granja")
	end)
	prompt(barn, "Ordeñar las vacas", "Granero", 2, 20).Triggered:Connect(function(plr)
		work(plr, "Agricultores", "milk", 20, 30, "🥛 Has ordeñado las vacas. +$30", "Hazte agricultor/a en el quiosco verde de la granja")
	end)
	-- campo de cultivo con surcos para cosechar
	local fx, fz = x + 40, z + 70
	B.part(folder, Vector3.new(70, 0.4, 60), CFrame.new(fx, G + 0.2, fz), rgb(120, 84, 50), Enum.Material.Ground)
	for k = -6, 6 do
		local row = B.part(folder, Vector3.new(66, 1.6, 1.6), CFrame.new(fx, G + 0.9, fz + k * 4.4), if n % 2 == 0 then rgb(220, 190, 60) else rgb(80, 160, 60), Enum.Material.Grass)
		if k % 3 == 0 then
			prompt(row, "Cosechar", "Cultivo", 2.5, 12).Triggered:Connect(function(plr)
				work(plr, "Agricultores", "crop" .. k .. n, 25, 35, "🌾 Has cosechado una fila. +$35", "Hazte agricultor/a en el quiosco verde de la granja")
			end)
		end
	end
	table.insert(W.spots.vehicles, { kind = "tractor", cf = CFrame.new(x + 40, G + 2.8, z + 22) * CFrame.Angles(0, math.pi / 2, 0) })
end

local function windmill(x: number, z: number)
	B.part(folder, Vector3.new(3, 70, 3), CFrame.new(x, G + 35, z), rgb(245, 245, 245), Enum.Material.SmoothPlastic)
	B.part(folder, Vector3.new(3, 3, 6), CFrame.new(x, G + 71, z), rgb(245, 245, 245), Enum.Material.SmoothPlastic)
	local blades = {}
	for k = 0, 2 do
		local b = B.part(folder, Vector3.new(1.4, 26, 0.4), CFrame.new(), rgb(250, 250, 250), Enum.Material.SmoothPlastic)
		table.insert(blades, b)
	end
	local ph = math.random() * 6
	table.insert(anims, function(t: number)
		for k, b in blades do
			b.CFrame = CFrame.new(x, G + 71, z - 3.4) * CFrame.Angles(0, 0, t * 0.8 + ph + k * 2.094) * CFrame.new(0, 13, 0)
		end
	end)
end

local function church(x: number, z: number, name: string)
	local m = W.hall(folder, x, z, G + 0.6, 40, 60, 26, rgb(240, 226, 196), name, rgb(120, 80, 40), 8)
	local _ = m
	-- campanario con campana
	B.part(folder, Vector3.new(12, 50, 12), CFrame.new(x - 14, G + 25, z + 24), rgb(232, 216, 186), Enum.Material.Sandstone)
	B.part(folder, Vector3.new(14, 2, 14), CFrame.new(x - 14, G + 50, z + 24), rgb(180, 80, 50), Enum.Material.Slate)
	local cross = B.part(folder, Vector3.new(0.8, 6, 0.8), CFrame.new(x - 14, G + 54, z + 24), rgb(200, 170, 60), Enum.Material.Metal)
	B.part(folder, Vector3.new(3.6, 0.8, 0.8), CFrame.new(x - 14, G + 55, z + 24), rgb(200, 170, 60), Enum.Material.Metal)
	local _ = cross
	local bell = B.part(folder, Vector3.new(3, 3, 3), CFrame.new(x - 14, G + 44, z + 24), rgb(190, 150, 50), Enum.Material.Metal)
	bell.Shape = Enum.PartType.Ball
	table.insert(bells, bell)
	-- bancos, altar y vidrieras
	for r = 0, 5 do
		for _, sx in { -9, 9 } do
			B.part(folder, Vector3.new(12, 1.6, 2), CFrame.new(x + sx, G + 1.4, z - 6 + r * 6), rgb(110, 70, 40), Enum.Material.Wood)
			for k = -1, 1 do
				local s = Instance.new("Seat")
				s.Anchored = true
				s.Size = Vector3.new(2, 0.4, 2)
				s.CFrame = CFrame.new(x + sx + k * 3.5, G + 2.4, z - 6 + r * 6)
				s.Transparency = 1
				s.Parent = folder
			end
		end
	end
	local altar = B.part(folder, Vector3.new(10, 4, 4), CFrame.new(x, G + 2.6, z - 25), rgb(250, 246, 236), Enum.Material.Marble)
	for _, wx in { -19.5, 19.5 } do
		for k = -2, 2 do
			local vw = B.part(folder, Vector3.new(0.4, 8, 3), CFrame.new(x + wx, G + 12, z + k * 10), if k % 2 == 0 then rgb(60, 90, 200) else rgb(200, 60, 60), Enum.Material.Glass)
			vw.Transparency = 0.2
		end
	end
	prompt(altar, "Rezar / escuchar misa", "Iglesia", 1, 30).Triggered:Connect(function(plr)
		local h = Lighting.ClockTime
		if h >= 12 and h < 13 then
			work(plr, "", "misa", 60, 0, "⛪ Estás en misa. «Podéis ir en paz»", "")
		else
			work(plr, "", "rezo", 30, 0, "🕯️ Has encendido una vela. La misa es a las 12:00", "")
		end
	end)
end

function Country.build(world: any, islands: any)
	W = world
	I = islands
	folder = Instance.new("Folder")
	folder.Name = "Campo"
	folder.Parent = workspace
	local C = Config.CAMPO
	local c = C.center
	local T = workspace.Terrain
	-- mar hasta el campo y tierra firme
	T:FillBlock(CFrame.new(c.X - 100, -4, c.Z), Vector3.new(2800, 12, 2800), Enum.Material.Water)
	T:FillCylinder(CFrame.new(c.X, -3, c.Z), 12, C.r, Enum.Material.Sand)
	T:FillCylinder(CFrame.new(c.X, -2, c.Z), 12, C.r - 40, Enum.Material.Grass)
	-- AP-7: autopista de peaje desde la ciudad (sale por la ronda norte, cruza por encima del tren y del mar)
	local a = Vector3.new(W.SPAN / 2, 0, -340)
	local b = Vector3.new(c.X - C.r + 120, 0, -340)
	I.motorway(a, b, 34, 300, 200, "Autopista AP-7", Config.LIMITS.motorway)
	-- S-1 autopista + 120 al salir de la ciudad, aviso de peaje y fin de autopista al llegar
	Signs.post(folder, a + Vector3.new(70, G, 25), Vector3.new(-1, 0, 0), { { "S-1", "AP-7" }, { "R-301", 120 } })
	Signs.post(folder, b + Vector3.new(-150, G, 25), Vector3.new(-1, 0, 0), { "PEAJE", { "R-301", 50 } })
	Signs.post(folder, b + Vector3.new(-20, G, 25), Vector3.new(-1, 0, 0), { { "S-2", "AP-7" }, { "R-301", 90 } })
	Signs.post(folder, a + Vector3.new(10, G, -25), Vector3.new(1, 0, 0), { { "S-500", "Bahía Sol" }, { "R-301", 50 } })
	Signs.post(folder, b + Vector3.new(-40, G, -25), Vector3.new(1, 0, 0), { { "S-1", "AP-7" }, { "R-301", 120 } })
	I.sign(a + Vector3.new(40, G, 30), Vector3.new(-1, 0, 0), "AP-7  Campo · Villa Campo  (PEAJE)", rgb(20, 70, 160))
	-- peaje al llegar al campo
	local tp = b + Vector3.new(-30, G, 0)
	for k = -2, 2 do
		B.part(folder, Vector3.new(4, 10, 3), CFrame.new(tp.X, G + 5, tp.Z + k * 10), rgb(240, 240, 240), Enum.Material.SmoothPlastic)
	end
	local roof = B.part(folder, Vector3.new(14, 1.2, 50), CFrame.new(tp.X, G + 10.6, tp.Z), rgb(20, 70, 160), Enum.Material.SmoothPlastic)
	B.sign(roof, Enum.NormalId.Left, "PEAJE AP-7", rgb(20, 70, 160), rgb(255, 255, 255))
	B.sign(roof, Enum.NormalId.Right, "PEAJE AP-7", rgb(20, 70, 160), rgb(255, 255, 255))
	Country.toll = tp
	-- carretera convencional por el campo (anillo, un carril por sentido) con su límite de 90
	local rr = C.r * 0.55
	local n = 48
	for k = 0, n - 1 do
		local a0, a1 = k / n * math.pi * 2, (k + 1) / n * math.pi * 2
		local p0 = Vector3.new(c.X + math.cos(a0) * rr, G + 0.2, c.Z + math.sin(a0) * rr)
		local p1 = Vector3.new(c.X + math.cos(a1) * rr, G + 0.2, c.Z + math.sin(a1) * rr)
		local cf = CFrame.lookAt((p0 + p1) / 2, p1)
		local l = (p1 - p0).Magnitude + 0.5
		B.part(folder, Vector3.new(16, 0.4, l), cf, rgb(60, 62, 66), Enum.Material.Asphalt)
		B.part(folder, Vector3.new(0.3, 0.05, l * 0.5), cf * CFrame.new(0, 0.22, 0), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
		for _, ex in { -7.6, 7.6 } do
			B.part(folder, Vector3.new(0.3, 0.05, l), cf * CFrame.new(ex, 0.22, 0), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
		end
		-- señales oficiales a la derecha de la calzada, de cara a los que llegan
		local spot = (cf * CFrame.new(11, -0.2, 0)).Position
		local face = -cf.LookVector
		if k % 12 == 0 then
			Signs.post(folder, spot, face, { { "R-301", 90 }, "R-305" })
		elseif k % 12 == 4 then
			Signs.post(folder, spot, face, { if k < 24 then "P-23" else "P-24" })
		elseif k == 21 then
			Signs.post(folder, spot, face, { "P-1" })
		elseif k % 12 == 8 then
			Signs.post(folder, spot, face, { "P-50" })
		end
	end
	-- acceso del peaje a la carretera
	local accA = b + Vector3.new(0, G + 0.2, 0)
	local accB = Vector3.new(c.X - rr, G + 0.2, c.Z)
	B.part(folder, Vector3.new(16, 0.4, (accB - accA).Magnitude), CFrame.lookAt((accA + accB) / 2, accB), rgb(60, 62, 66), Enum.Material.Asphalt)
	-- granjas
	for k = 1, 6 do
		local ang = k / 6 * math.pi * 2 + 0.3
		farmhouse(c.X + math.cos(ang) * (rr + 160), c.Z + math.sin(ang) * (rr + 160), k)
	end
	W.kiosk(folder, c.X + math.cos(0.3 + math.pi / 3) * (rr + 110), c.Z + math.sin(0.3 + math.pi / 3) * (rr + 110), G, "AGRICULTOR", rgb(40, 140, 60))
	-- olivos y aerogeneradores
	for k = 1, 80 do
		local ang = math.random() * math.pi * 2
		local d = rr + 40 + math.random() * (C.r - rr - 120)
		W.tree(folder, c.X + math.cos(ang) * d, c.Z + math.sin(ang) * d, G)
	end
	for k = 0, 7 do
		local ang = k / 8 * math.pi * 2
		windmill(c.X + math.cos(ang) * (C.r - 70), c.Z + math.sin(ang) * (C.r - 70))
	end
	-- Villa Campo: plaza, casas e iglesia en el centro
	B.part(folder, Vector3.new(120, 0.6, 120), CFrame.new(c.X, G + 0.3, c.Z), rgb(222, 206, 170), Enum.Material.Cobblestone)
	church(c.X, c.Z - 20, "IGLESIA DE VILLA CAMPO")
	for k = 0, 9 do
		local ang = k / 10 * math.pi * 2
		local hx, hz = c.X + math.cos(ang) * 95, c.Z + math.sin(ang) * 95
		B.part(folder, Vector3.new(16, 10, 14), CFrame.new(hx, G + 5, hz), rgb(250, 248, 240), Enum.Material.Plaster)
		B.part(folder, Vector3.new(17, 1.2, 15), CFrame.new(hx, G + 10.6, hz), rgb(180, 80, 50), Enum.Material.Slate)
	end
	-- obra: edificio a medio hacer, grúa que gira y montones de ladrillos
	local ox, oz = c.X + rr * 0.35, c.Z + rr * 0.6
	B.part(folder, Vector3.new(50, 0.6, 40), CFrame.new(ox, G + 0.3, oz), rgb(150, 130, 100), Enum.Material.Ground)
	for fl = 0, 3 do
		B.part(folder, Vector3.new(30, 0.8, 24), CFrame.new(ox, G + 1 + fl * 8, oz), rgb(170, 170, 166), Enum.Material.Concrete)
		for _, px in { -14, 14 } do
			for _, pz in { -11, 11 } do
				B.part(folder, Vector3.new(1.4, 8, 1.4), CFrame.new(ox + px, G + 5 + fl * 8, oz + pz), rgb(170, 170, 166), Enum.Material.Concrete)
			end
		end
	end
	B.part(folder, Vector3.new(3, 70, 3), CFrame.new(ox + 22, G + 35, oz - 16), rgb(255, 196, 0), Enum.Material.DiamondPlate)
	local jib = B.part(folder, Vector3.new(50, 2, 2), CFrame.new(), rgb(255, 196, 0), Enum.Material.DiamondPlate)
	table.insert(anims, function(t: number)
		jib.CFrame = CFrame.new(ox + 22, G + 70, oz - 16) * CFrame.Angles(0, t * 0.15, 0) * CFrame.new(12, 0, 0)
	end)
	for k = 0, 3 do
		local br = B.part(folder, Vector3.new(4, 3, 4), CFrame.new(ox - 20 + k * 6, G + 1.5, oz + 18), rgb(180, 80, 50), Enum.Material.Brick)
		if k == 0 then
			prompt(br, "Poner ladrillos", "Obra", 2.5, 14).Triggered:Connect(function(plr)
				work(plr, "Albañiles", "obra", 15, 30, "🧱 Has levantado un trozo de pared. +$30", "Hazte albañil en el quiosco naranja de la obra")
			end)
		end
	end
	local sgO = B.part(folder, Vector3.new(16, 4, 0.4), CFrame.new(ox, G + 4, oz + 21), rgb(255, 196, 0), Enum.Material.SmoothPlastic)
	B.sign(sgO, Enum.NormalId.Back, "⚠ OBRA · USO OBLIGATORIO DEL CASCO", rgb(255, 196, 0), rgb(20, 20, 20))
	W.kiosk(folder, ox - 28, oz + 26, G, "ALBAÑIL", rgb(255, 120, 20))
	Country.travel["Villa Campo"] = CFrame.new(c.X, G + 4, c.Z + 30)
	Country.travel["Granjas"] = CFrame.new(c.X + math.cos(0.3 + math.pi / 3) * (rr + 110), G + 4, c.Z + math.sin(0.3 + math.pi / 3) * (rr + 110) + 8)
	-- iglesia junto a la ciudad
	local ch = Config.CHURCH
	church(ch.X, ch.Z, "IGLESIA DE SAN PEDRO")
	Country.travel["Iglesia"] = CFrame.new(ch.X, G + 4, ch.Z + 40)
	-- animales por la ciudad: perros, gatos y palomas
	for k = 1, 10 do
		local i, j = math.random(0, 4), math.random(0, 4)
		local bx, bz = W.blockCenter(i), W.blockCenter(j)
		beast(bx + 46, bz, 14, if k % 2 == 0 then rgb(160, 110, 60) else rgb(40, 40, 40), nil, 0.45, if k % 3 == 0 then "Gato" else "Perro")
	end
	for k = 1, 12 do
		I.animal(W.blockCenter(2) + (math.random() - 0.5) * 60, W.blockCenter(2) + (math.random() - 0.5) * 60, G + 0.6, rgb(130, 130, 140), rgb(170, 170, 180), 0.3, "Paloma")
	end
end

local T, acc = 0, 0
local lastHour = -1
-- peaje: cobra al cruzar (con coche); si no tienes dinero, sanción
local tollCD = {} :: { [Player]: number }
function Country.update(dt: number, drivers: { { plr: Player, pos: Vector3 } })
	T += dt
	for _, f in anims do
		f(T)
	end
	acc += dt
	if acc < 0.3 then
		return
	end
	acc = 0
	local tp = Country.toll
	for _, d in drivers do
		if tp and math.abs(d.pos.X - tp.X) < 6 and math.abs(d.pos.Z - tp.Z) < 25 and (tollCD[d.plr] or 0) < os.clock() then
			tollCD[d.plr] = os.clock() + 20
			local ls = d.plr:FindFirstChild("leaderstats")
			local m = ls and ls:FindFirstChild("Dinero") :: IntValue?
			if m and m.Value >= 8 then
				m.Value -= 8
				Jobs.say(d.plr, "🛣️ Peaje AP-7: $8. ¡Buen viaje!")
			else
				Jobs.say(d.plr, "🛣️ No puedes pagar el peaje: te han puesto una sanción")
			end
		end
	end
	-- campanas cada hora del juego; misa a las 12:00
	local h = math.floor(Lighting.ClockTime)
	if h ~= lastHour then
		lastHour = h
		if h >= 8 and h <= 21 then
			for _, b in bells do
				if Config.SOUNDS.bell ~= "" then
					local s = Instance.new("Sound")
					s.SoundId = Config.SOUNDS.bell
					s.RollOffMaxDistance = 600
					s.Volume = 1
					s.Parent = b
					s:Play()
					game:GetService("Debris"):AddItem(s, 10)
				end
			end
			for _, b in bells do
				task.spawn(function()
					for k = 1, 6 do
						b.CFrame = b.CFrame * CFrame.Angles(0, 0, if k % 2 == 0 then 0.5 else -0.5)
						task.wait(0.4)
					end
				end)
			end
		end
		if h == 12 then
			for _, p in Players:GetPlayers() do
				Jobs.say(p, "⛪ Suenan las campanas: empieza la misa de las 12:00 en las iglesias")
			end
		end
	end
end

return Country
