--!strict
-- Bahía Sol · islas separadas (Esmeralda, Norte, Volcán y Polo Norte) unidas por autovías elevadas,
-- mini circuito de carreras, polideportivo con piscina y plaza de toros al lado.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local B = require(script.Parent:WaitForChild("Build"))
local Drive = require(script.Parent:WaitForChild("Drive"))
local Signs = require(script.Parent:WaitForChild("Signs"))
local rgb = B.rgb
-- tramos de autovía con su perfil de altura, para el tráfico automático
type RoadT = { a: Vector3, u: Vector3, len: number, h: (number) -> number, right: Vector3, limit: number }
local roads = {} :: { RoadT }

local Islands = {}
Islands.travel = {} :: { [string]: CFrame }
Islands.polo = nil :: any
local folder: Folder
local G = Config.GROUND
local anims = {} :: { (number) -> () }
local W: any

local function islandCenter(I: any): Vector3
	local a = math.rad(I.angle)
	return Vector3.new(math.cos(a) * I.dist, 0, math.sin(a) * I.dist)
end

-- autovía elevada: 2 carriles por sentido, mediana, quitamiedos y pilares; sube por encima del tren
local function motorway(a: Vector3, b: Vector3, hTop: number, rampIn: number, rampOut: number, name: string?, limit: number?)
	local d = (b - a)
	local len = d.Magnitude
	local u = d.Unit
	local step = 20
	local n = math.ceil(len / step)
	local function hAt(s: number): number
		local h = hTop
		if s < rampIn then
			local k = s / rampIn
			h = G + 0.6 + (hTop - G - 0.6) * (k * k * (3 - 2 * k))
		elseif s > len - rampOut then
			local k = (len - s) / rampOut
			h = G + 0.6 + (hTop - G - 0.6) * (k * k * (3 - 2 * k))
		end
		return h
	end
	local lim = limit or Config.LIMITS.motorway
	table.insert(Drive.zones, { a = a, b = b, limit = lim, name = name or "Autovía" })
	local fwd = CFrame.lookAt(Vector3.zero, Vector3.new(u.X, 0, u.Z))
	table.insert(roads, { a = a, u = u, len = len, h = hAt, right = fwd.RightVector, limit = lim })
	for i = 0, n - 1 do
		local s0, s1 = i * len / n, (i + 1) * len / n
		local p0 = a + u * s0 + Vector3.new(0, hAt(s0), 0)
		local p1 = a + u * s1 + Vector3.new(0, hAt(s1), 0)
		local mid = (p0 + p1) / 2
		local cf = CFrame.lookAt(mid, p1)
		local sl = (p1 - p0).Magnitude + 0.2
		B.part(folder, Vector3.new(44, 1.4, sl), cf * CFrame.new(0, -0.7, 0), rgb(56, 58, 62), Enum.Material.Asphalt)
		B.part(folder, Vector3.new(1.4, 1.2, sl), cf * CFrame.new(0, 0.6, 0), rgb(200, 200, 196), Enum.Material.Concrete)
		for _, x in { -21.6, 21.6 } do
			B.part(folder, Vector3.new(0.8, 1.8, sl), cf * CFrame.new(x, 0.9, 0), rgb(190, 196, 202), Enum.Material.Metal)
		end
		for _, x in { -10.5, 10.5 } do
			B.part(folder, Vector3.new(0.4, 0.05, 6), cf * CFrame.new(x, 0.03, 0), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
		end
		local h = (hAt(s0) + hAt(s1)) / 2
		if i % 2 == 0 and h > 9 then
			local pb = a + u * ((s0 + s1) / 2)
			B.part(folder, Vector3.new(5, h + 12, 5), CFrame.new(pb.X, (h - 12) / 2 - 0.7, pb.Z), rgb(170, 170, 166), Enum.Material.Concrete)
		end
		-- farolas en la mediana
		if i % 4 == 0 then
			local lp = mid + Vector3.new(0, 8, 0)
			B.part(folder, Vector3.new(0.5, 8, 0.5), CFrame.new(mid + Vector3.new(0, 4, 0)), rgb(90, 94, 100), Enum.Material.Metal)
			local head = B.part(folder, Vector3.new(1.5, 0.5, 1.5), CFrame.new(lp), rgb(255, 244, 214), Enum.Material.Neon)
			local l = Instance.new("PointLight")
			l.Range = 40
			l.Enabled = false
			l.Parent = head
			table.insert(W.lamps, l)
		end
	end
end

local function sign(pos: Vector3, look: Vector3, text: string, bg: Color3)
	B.part(folder, Vector3.new(0.6, 10, 0.6), CFrame.new(pos + Vector3.new(-6, 5, 0)), rgb(120, 124, 130), Enum.Material.Metal)
	B.part(folder, Vector3.new(0.6, 10, 0.6), CFrame.new(pos + Vector3.new(6, 5, 0)), rgb(120, 124, 130), Enum.Material.Metal)
	local p = B.part(folder, Vector3.new(16, 4, 0.4), CFrame.lookAt(pos + Vector3.new(0, 11, 0), pos + Vector3.new(0, 11, 0) + look), bg, Enum.Material.SmoothPlastic)
	B.sign(p, Enum.NormalId.Front, text, bg, rgb(255, 255, 255))
	B.sign(p, Enum.NormalId.Back, text, bg, rgb(255, 255, 255))
end

local function house(x: number, z: number, y: number, col: Color3, roof: Color3)
	B.part(folder, Vector3.new(16, 10, 14), CFrame.new(x, y + 5, z), col, Enum.Material.Plaster)
	B.part(folder, Vector3.new(17, 1.2, 15), CFrame.new(x, y + 10.6, z), roof, Enum.Material.Slate)
	B.part(folder, Vector3.new(3, 6, 0.3), CFrame.new(x, y + 3, z + 7.05), rgb(110, 70, 40), Enum.Material.Wood)
	for _, wx in { -5, 5 } do
		local w = B.part(folder, Vector3.new(3, 3, 0.3), CFrame.new(x + wx, y + 6, z + 7.05), rgb(140, 200, 240), Enum.Material.Glass)
		w.Transparency = 0.2
	end
end

local function animal(x: number, z: number, y: number, body: Color3, belly: Color3, s: number, kind: string)
	local m = Instance.new("Model")
	m.Name = kind
	m.Parent = folder
	local b = B.part(m, Vector3.new(1.6, 2.2, 1.4) * s, CFrame.new(x, y + 1.1 * s, z), body, Enum.Material.SmoothPlastic)
	local bl = B.part(m, Vector3.new(1.2, 1.6, 0.2) * s, CFrame.new(x, y + 1 * s, z - 0.72 * s), belly, Enum.Material.SmoothPlastic)
	local hd = B.part(m, Vector3.new(1.1, 1, 1) * s, CFrame.new(x, y + 2.7 * s, z - 0.1 * s), body, Enum.Material.SmoothPlastic)
	local bk = B.part(m, Vector3.new(0.4, 0.25, 0.5) * s, CFrame.new(x, y + 2.6 * s, z - 0.7 * s), rgb(255, 160, 30), Enum.Material.SmoothPlastic)
	local parts = { b, bl, hd, bk }
	local base = {} :: { CFrame }
	for i, p in parts do
		base[i] = p.CFrame
	end
	local ph = math.random() * 6
	local cx, cz = x, z
	local r = 4 + math.random() * 8
	table.insert(anims, function(t: number)
		local a = t * 0.25 + ph
		local off = Vector3.new(math.cos(a) * r - r, math.abs(math.sin(t * 6 + ph)) * 0.2 * s, math.sin(a) * r)
		local rot = CFrame.Angles(0, -a, math.sin(t * 6 + ph) * 0.12)
		for i, p in parts do
			local rel = CFrame.new(cx, 0, cz):Inverse() * base[i]
			p.CFrame = CFrame.new(cx + off.X, off.Y, cz + off.Z) * rot * rel
		end
	end)
end

local function bear(x: number, z: number, y: number)
	local wht = rgb(245, 245, 240)
	B.part(folder, Vector3.new(4, 3.4, 7), CFrame.new(x, y + 3, z), wht, Enum.Material.SmoothPlastic)
	B.part(folder, Vector3.new(2.6, 2.4, 2.6), CFrame.new(x, y + 4, z - 4.4), wht, Enum.Material.SmoothPlastic)
	B.part(folder, Vector3.new(0.8, 0.6, 0.4), CFrame.new(x, y + 3.6, z - 5.8), rgb(20, 20, 20), Enum.Material.SmoothPlastic)
	for _, l in { { -1.4, -2.4 }, { 1.4, -2.4 }, { -1.4, 2.4 }, { 1.4, 2.4 } } do
		B.part(folder, Vector3.new(1.2, 2, 1.2), CFrame.new(x + l[1], y + 1, z + l[2]), wht, Enum.Material.SmoothPlastic)
	end
end

local function buildIsland(I: any)
	local c = islandCenter(I)
	local T = workspace.Terrain
	local r = I.r
	local top = G
	if I.kind == "polo" then
		T:FillCylinder(CFrame.new(c.X, -3, c.Z), 12, r, Enum.Material.Glacier)
		T:FillCylinder(CFrame.new(c.X, -2, c.Z), 12, r - 40, Enum.Material.Snow)
	else
		T:FillCylinder(CFrame.new(c.X, -3, c.Z), 12, r, Enum.Material.Sand)
		T:FillCylinder(CFrame.new(c.X, -2, c.Z), 12, r - 50, if I.kind == "volcan" then Enum.Material.Basalt else Enum.Material.Grass)
	end
	local inward = (-c).Unit
	-- cartel de bienvenida al final de la autovía
	local entry = c + inward * (r - 120)
	sign(entry + Vector3.new(0, top, 0) + inward:Cross(Vector3.yAxis) * 30, inward, "BIENVENIDOS A " .. string.upper(I.name), rgb(18, 110, 60))
	Islands.travel[I.name] = CFrame.new(c.X, top + 6, c.Z) * CFrame.new(inward * (r - 160))
	-- pueblo: casas de colores alrededor de una plaza
	local cols = { rgb(255, 236, 200), rgb(250, 210, 210), rgb(210, 235, 250), rgb(235, 250, 210), rgb(255, 255, 255) }
	local roofs = { rgb(190, 80, 50), rgb(60, 90, 140), rgb(90, 90, 96) }
	local town = c + inward * 60
	B.part(folder, Vector3.new(90, 0.6, 90), CFrame.new(town.X, top + 0.3, town.Z), if I.kind == "polo" then rgb(230, 240, 250) else rgb(214, 200, 170), Enum.Material.Cobblestone)
	for k = 0, 7 do
		local a = k * math.pi / 4
		local hx, hz = town.X + math.cos(a) * 62, town.Z + math.sin(a) * 62
		house(hx, hz, top, cols[k % #cols + 1], roofs[k % #roofs + 1])
	end
	if I.kind == "tropical" then
		-- hotel con piscina, sombrillas y palmeras
		local h = c - inward * 80
		B.part(folder, Vector3.new(60, 36, 24), CFrame.new(h.X, top + 18, h.Z), rgb(250, 250, 245), Enum.Material.Plaster)
		local sg = B.part(folder, Vector3.new(30, 5, 0.4), CFrame.new(h.X, top + 30, h.Z + 12.3), rgb(0, 150, 140), Enum.Material.SmoothPlastic)
		B.sign(sg, Enum.NormalId.Back, "HOTEL CORAL", rgb(0, 150, 140), rgb(255, 255, 255))
		local pool = B.part(folder, Vector3.new(40, 0.4, 16), CFrame.new(h.X, top + 0.5, h.Z + 26), rgb(60, 190, 230), Enum.Material.Glass)
		pool.Transparency = 0.2
		for k = 0, 40 do
			local a = k / 40 * math.pi * 2
			W.palm(folder, c.X + math.cos(a) * (r - 30), c.Z + math.sin(a) * (r - 30), top - 1)
		end
		for k = 0, 9 do
			local a = k / 10 * math.pi * 2
			local px, pz = c.X + math.cos(a) * (r - 18), c.Z + math.sin(a) * (r - 18)
			B.part(folder, Vector3.new(0.3, 6, 0.3), CFrame.new(px, top + 2, pz), rgb(240, 240, 240), Enum.Material.Wood)
			local um = B.part(folder, Vector3.new(1, 7, 7), CFrame.new(px, top + 5, pz) * CFrame.Angles(0, 0, math.pi / 2), if k % 2 == 0 then rgb(255, 90, 90) else rgb(255, 210, 60), Enum.Material.Fabric)
			um.Shape = Enum.PartType.Cylinder
		end
	elseif I.kind == "norte" then
		-- faro con luz que gira
		local f = c - inward * (r - 70)
		for k = 0, 7 do
			local tp = B.part(folder, Vector3.new(5, 10 - k * 0.4, 10 - k * 0.4), CFrame.new(f.X, top + 3 + k * 5, f.Z) * CFrame.Angles(0, 0, math.pi / 2), if k % 2 == 0 then rgb(255, 255, 255) else rgb(210, 30, 30), Enum.Material.SmoothPlastic)
			tp.Shape = Enum.PartType.Cylinder
		end
		local lamp = B.part(folder, Vector3.new(3, 3, 3), CFrame.new(f.X, top + 43, f.Z), rgb(255, 250, 200), Enum.Material.Neon)
		local sp = Instance.new("SpotLight")
		sp.Range = 60
		sp.Angle = 30
		sp.Brightness = 5
		sp.Face = Enum.NormalId.Front
		sp.Parent = lamp
		table.insert(anims, function(t: number)
			lamp.CFrame = CFrame.new(f.X, top + 43, f.Z) * CFrame.Angles(0, t * 1.2, 0)
		end)
		for k = 1, 30 do
			W.tree(folder, c.X + (math.random() - 0.5) * r * 1.2, c.Z + (math.random() - 0.5) * r * 1.2, top)
		end
	elseif I.kind == "volcan" then
		-- volcán con cráter de lava y humo
		local v = c - inward * 90
		for k = 0, 9 do
			T:FillCylinder(CFrame.new(v.X, top + 6 + k * 10, v.Z), 12, 180 - k * 16, Enum.Material.Basalt)
		end
		T:FillCylinder(CFrame.new(v.X, top + 100, v.Z), 6, 22, Enum.Material.CrackedLava)
		local core = B.part(folder, Vector3.new(10, 2, 10), CFrame.new(v.X, top + 104, v.Z), rgb(255, 90, 0), Enum.Material.Neon)
		local fi = Instance.new("Fire")
		fi.Size = 30
		fi.Parent = core
		local sm = Instance.new("Smoke")
		sm.Size = 40
		sm.RiseVelocity = 20
		sm.Parent = core
		local mus = B.part(folder, Vector3.new(40, 16, 24), CFrame.new(town.X, top + 8, town.Z), rgb(60, 50, 48), Enum.Material.Basalt)
		local sg = B.part(folder, Vector3.new(30, 4, 0.4), CFrame.new(town.X, top + 13, town.Z + 12.3), rgb(255, 90, 0), Enum.Material.SmoothPlastic)
		B.sign(sg, Enum.NormalId.Back, "MUSEO DE LA LAVA", rgb(255, 90, 0), rgb(255, 255, 255))
		local _ = mus
	elseif I.kind == "polo" then
		-- casa de Papá Noel, árbol de Navidad, iglús, elfos, pingüinos, focas y osos polares
		local h = c - inward * 70
		Islands.polo = { c = c, top = top, inward = inward, house = h, r = r }
		B.part(folder, Vector3.new(40, 18, 28), CFrame.new(h.X, top + 9, h.Z), rgb(200, 30, 40), Enum.Material.WoodPlanks)
		B.part(folder, Vector3.new(42, 2, 30), CFrame.new(h.X, top + 19, h.Z), rgb(255, 255, 255), Enum.Material.Snow)
		B.part(folder, Vector3.new(4, 10, 4), CFrame.new(h.X + 12, top + 24, h.Z), rgb(150, 70, 50), Enum.Material.Brick)
		local sg = B.part(folder, Vector3.new(30, 4, 0.4), CFrame.new(h.X, top + 14, h.Z + 14.3), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
		B.sign(sg, Enum.NormalId.Back, "CASA DE PAPÁ NOEL", rgb(255, 255, 255), rgb(200, 30, 40))
		local tr = c + inward * 60
		for k = 0, 4 do
			local cone = B.part(folder, Vector3.new(14 - k * 2.6, 5, 14 - k * 2.6), CFrame.new(tr.X, top + 4 + k * 4.5, tr.Z), rgb(30, 120, 50), Enum.Material.Grass)
			cone.Shape = Enum.PartType.Ball
		end
		B.part(folder, Vector3.new(2, 2, 2), CFrame.new(tr.X, top + 26, tr.Z), rgb(255, 220, 40), Enum.Material.Neon)
		for k = 0, 3 do
			local a = k * math.pi / 2 + 0.4
			local ig = B.part(folder, Vector3.new(12, 12, 12), CFrame.new(c.X + math.cos(a) * 140, top, c.Z + math.sin(a) * 140), rgb(235, 245, 255), Enum.Material.Ice)
			ig.Shape = Enum.PartType.Ball
		end
		for k = 1, 12 do
			local a = math.random() * math.pi * 2
			local rr = r - 50 - math.random() * 60
			animal(c.X + math.cos(a) * rr, c.Z + math.sin(a) * rr, top, rgb(25, 25, 30), rgb(250, 250, 250), 1, "Pingüino")
		end
		for k = 1, 6 do
			local a = math.random() * math.pi * 2
			animal(c.X + math.cos(a) * (r - 30), c.Z + math.sin(a) * (r - 30), top, rgb(120, 125, 135), rgb(170, 175, 180), 1.3, "Foca")
		end
		for k = 1, 8 do
			local a = math.random() * math.pi * 2
			animal(h.X + math.cos(a) * 30, h.Z + math.sin(a) * 30, top, rgb(40, 150, 60), rgb(200, 30, 40), 0.8, "Elfo")
		end
		for k = 1, 4 do
			local a = math.random() * math.pi * 2
			bear(c.X + math.cos(a) * 200, c.Z + math.sin(a) * 200, top)
		end
	end
end

-- ---------------- mini circuito de carreras ----------------
local race = {} :: { [Player]: { lap: number, half: boolean, t0: number, side: number } }
local raceC: Vector3
local function buildRace()
	raceC = Config.RACE
	local cx, cz, y = raceC.X, raceC.Z, G + 0.1
	local Lh, R, Wd = 90, 45, 24
	local function seg(p0: Vector3, p1: Vector3, i: number)
		local cf = CFrame.lookAt((p0 + p1) / 2, p1)
		local l = (p1 - p0).Magnitude + 0.3
		B.part(folder, Vector3.new(Wd, 1, l), cf, rgb(48, 50, 54), Enum.Material.Asphalt)
		for _, x in { -Wd / 2 - 1, Wd / 2 + 1 } do
			B.part(folder, Vector3.new(2, 1.2, l), cf * CFrame.new(x, 0.1, 0), if i % 2 == 0 then rgb(220, 30, 30) else rgb(255, 255, 255), Enum.Material.SmoothPlastic)
		end
	end
	local pts = {}
	for k = 0, 8 do
		table.insert(pts, Vector3.new(cx - Lh + k * Lh / 4, y, cz + R))
	end
	for k = 1, 12 do
		local a = math.pi / 2 - k * math.pi / 12
		table.insert(pts, Vector3.new(cx + Lh + math.cos(a) * R, y, cz + math.sin(a) * R))
	end
	for k = 1, 8 do
		table.insert(pts, Vector3.new(cx + Lh - k * Lh / 4, y, cz - R))
	end
	for k = 1, 12 do
		local a = -math.pi / 2 - k * math.pi / 12
		table.insert(pts, Vector3.new(cx - Lh + math.cos(a) * R, y, cz + math.sin(a) * R))
	end
	for i = 1, #pts - 1 do
		seg(pts[i], pts[i + 1], i)
	end
	-- línea de meta a cuadros y pórtico
	for k = -5, 5 do
		B.part(folder, Vector3.new(2.2, 0.05, 2), CFrame.new(cx + k * 2.2, y + 0.53, cz + R), if k % 2 == 0 then rgb(255, 255, 255) else rgb(10, 10, 10), Enum.Material.SmoothPlastic)
	end
	for _, x in { -14, 14 } do
		B.part(folder, Vector3.new(1, 14, 1), CFrame.new(cx + x, y + 7, cz + R), rgb(60, 60, 64), Enum.Material.Metal)
	end
	local gate = B.part(folder, Vector3.new(29, 3.5, 1), CFrame.new(cx, y + 14, cz + R), rgb(200, 16, 46), Enum.Material.SmoothPlastic)
	B.sign(gate, Enum.NormalId.Front, "SALIDA · META", rgb(200, 16, 46), rgb(255, 255, 255))
	B.sign(gate, Enum.NormalId.Back, "SALIDA · META", rgb(200, 16, 46), rgb(255, 255, 255))
	-- grada
	for k = 0, 4 do
		B.part(folder, Vector3.new(80, 1.5, 3), CFrame.new(cx, y + 1 + k * 1.5, cz + R + 20 + k * 3), rgb(200, 205, 210), Enum.Material.Concrete)
	end
	Islands.travel["Circuito de carreras"] = CFrame.new(cx - 30, y + 4, cz + R)
	-- coches de carreras en la salida
	return { { kind = "car", cf = CFrame.new(cx - 20, y + 2.6, cz + R - 6) * CFrame.Angles(0, -math.pi / 2, 0) }, { kind = "car", cf = CFrame.new(cx - 20, y + 2.6, cz + R + 6) * CFrame.Angles(0, -math.pi / 2, 0) } }
end

local function raceTick(drivers: { { plr: Player, pos: Vector3 } }, say: (Player, string) -> (), pay: (Player, number) -> ())
	local cx, cz = raceC.X, raceC.Z
	for _, d in drivers do
		local p = d.pos
		local inTrack = math.abs(p.X - cx) < 150 and math.abs(p.Z - cz) < 75
		local st = race[d.plr]
		if not inTrack then
			race[d.plr] = nil
			continue
		end
		local side = if p.X < cx then -1 else 1
		local onStart = math.abs(p.Z - (cz + 45)) < 14
		local onBack = math.abs(p.Z - (cz - 45)) < 14
		if not st then
			if onStart and math.abs(p.X - cx) < 6 then
				race[d.plr] = { lap = 0, half = false, t0 = os.clock(), side = side }
				say(d.plr, "🏁 ¡Carrera empezada! 3 vueltas")
			end
			continue
		end
		if onBack and math.abs(p.X - cx) < 10 then
			st.half = true
		end
		if onStart and math.abs(p.X - cx) < 6 and st.half then
			st.half = false
			st.lap += 1
			local t = os.clock() - st.t0
			if st.lap >= 3 then
				say(d.plr, string.format("🏆 ¡Meta! 3 vueltas en %.1f s. +$100", t))
				pay(d.plr, 100)
				race[d.plr] = nil
			else
				say(d.plr, string.format("Vuelta %d de 3 · %.1f s", st.lap, t))
			end
		end
	end
end

-- ---------------- polideportivo y plaza de toros ----------------
local function buildSport()
	local s = Config.SPORT
	local y = G + 0.5
	B.part(folder, Vector3.new(130, 1, 100), CFrame.new(s.X, G, s.Z), rgb(200, 198, 190), Enum.Material.Concrete)
	local hall = W.hall(folder, s.X, s.Z, y, 110, 80, 20, rgb(240, 240, 236), "POLIDEPORTIVO", rgb(230, 93, 4), 12)
	local _ = hall
	-- piscina con calles y trampolín, cancha de baloncesto
	local pool = B.part(folder, Vector3.new(50, 0.4, 25), CFrame.new(s.X - 22, y + 0.3, s.Z - 15), rgb(60, 190, 230), Enum.Material.Glass)
	pool.Transparency = 0.15
	for k = -2, 2 do
		B.part(folder, Vector3.new(50, 0.3, 0.3), CFrame.new(s.X - 22, y + 0.6, s.Z - 15 + k * 5), if k % 2 == 0 then rgb(255, 60, 60) else rgb(255, 255, 255), Enum.Material.SmoothPlastic)
	end
	B.part(folder, Vector3.new(3, 0.4, 8), CFrame.new(s.X - 49, y + 4, s.Z - 15), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
	B.part(folder, Vector3.new(3, 4, 3), CFrame.new(s.X - 51, y + 2, s.Z - 15), rgb(150, 150, 150), Enum.Material.Metal)
	B.part(folder, Vector3.new(40, 0.2, 24), CFrame.new(s.X + 28, y + 0.2, s.Z - 15), rgb(210, 120, 60), Enum.Material.WoodPlanks)
	for _, x in { -18, 18 } do
		B.part(folder, Vector3.new(0.5, 10, 0.5), CFrame.new(s.X + 28 + x, y + 5, s.Z - 15), rgb(60, 60, 60), Enum.Material.Metal)
		B.part(folder, Vector3.new(0.2, 3, 4), CFrame.new(s.X + 28 + x * 0.97, y + 10, s.Z - 15), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
	end
	Islands.travel["Polideportivo"] = CFrame.new(s.X, y + 4, s.Z + 50)
	-- plaza de toros: albero, barrera roja, gradas en anillo y puerta
	local b = Config.BULLRING
	local Rr = 34
	local sand = B.part(folder, Vector3.new(1, Rr * 2, Rr * 2), CFrame.new(b.X, G + 0.1, b.Z) * CFrame.Angles(0, 0, math.pi / 2), rgb(222, 180, 110), Enum.Material.Sand)
	sand.Shape = Enum.PartType.Cylinder
	for k = 0, 47 do
		local a = k / 48 * math.pi * 2
		if math.abs(k - 12) <= 1 then
			continue -- puerta (lado de la ciudad)
		end
		local p = Vector3.new(b.X + math.cos(a) * Rr, 0, b.Z + math.sin(a) * Rr)
		local cf = CFrame.lookAt(p, Vector3.new(b.X, 0, b.Z))
		B.part(folder, Vector3.new(4.6, 3, 0.8), cf + Vector3.new(0, G + 1.5, 0), rgb(160, 20, 20), Enum.Material.Wood)
		for t = 1, 5 do
			B.part(folder, Vector3.new(4.6 + t * 0.6, 1.6, 3), cf * CFrame.new(0, 0, -1.6 - t * 3) + Vector3.new(0, G + 1.5 + t * 1.8, 0), rgb(240, 226, 196), Enum.Material.Sandstone)
		end
		B.part(folder, Vector3.new(6, 9, 1), cf * CFrame.new(0, 0, -19) + Vector3.new(0, G + 7, 0), rgb(245, 235, 210), Enum.Material.Sandstone)
	end
	local sg = B.part(folder, Vector3.new(24, 4, 0.4), CFrame.lookAt(Vector3.new(b.X, G + 13, b.Z + Rr + 20), Vector3.new(b.X, G + 13, b.Z + Rr + 40)), rgb(139, 30, 30), Enum.Material.SmoothPlastic)
	B.sign(sg, Enum.NormalId.Front, "PLAZA DE TOROS", rgb(139, 30, 30), rgb(255, 255, 255))
	-- toro y torero en el ruedo
	local bull = Instance.new("Model")
	bull.Name = "Toro"
	bull.Parent = folder
	local bb = B.part(bull, Vector3.new(3, 3, 6), CFrame.new(), rgb(30, 24, 20), Enum.Material.SmoothPlastic)
	local bh = B.part(bull, Vector3.new(2.2, 2.2, 2.2), CFrame.new(), rgb(30, 24, 20), Enum.Material.SmoothPlastic)
	local hn = B.part(bull, Vector3.new(4, 0.4, 0.4), CFrame.new(), rgb(240, 230, 210), Enum.Material.SmoothPlastic)
	local cape = B.part(folder, Vector3.new(3, 2.4, 0.2), CFrame.new(), rgb(220, 20, 40), Enum.Material.Fabric)
	local man = B.part(folder, Vector3.new(1.6, 5, 1), CFrame.new(b.X, G + 3, b.Z), rgb(255, 210, 60), Enum.Material.SmoothPlastic)
	table.insert(anims, function(t: number)
		local a = t * 0.7
		local p = Vector3.new(b.X + math.cos(a) * 16, G + 2, b.Z + math.sin(a) * 16)
		local f = Vector3.new(-math.sin(a), 0, math.cos(a))
		local cf = CFrame.lookAt(p, p + f)
		bb.CFrame = cf
		bh.CFrame = cf * CFrame.new(0, 0.8, -3.8)
		hn.CFrame = cf * CFrame.new(0, 2, -3.8)
		local mp = Vector3.new(b.X + math.cos(a + 0.5) * 12, G + 3, b.Z + math.sin(a + 0.5) * 12)
		man.CFrame = CFrame.lookAt(mp, p)
		cape.CFrame = CFrame.lookAt(mp, p) * CFrame.new(1.4, -0.8, -1.2) * CFrame.Angles(0, math.sin(t * 3) * 0.6, 0)
	end)
	Islands.travel["Plaza de toros"] = CFrame.new(b.X, G + 4, b.Z + Rr + 12)
end

function Islands.build(world: any)
	W = world
	folder = Instance.new("Folder")
	folder.Name = "Islas"
	folder.Parent = workspace
	for n, I in Config.ISLANDS do
		buildIsland(I)
		-- autovía desde el borde de la ciudad hasta el pueblo de la isla
		local c = islandCenter(I)
		local d = c.Unit
		local edge = (W.SPAN / 2) / math.max(math.abs(d.X), math.abs(d.Z))
		local a = d * edge
		local b = c - d * 60
		motorway(a, b, 30, 280, I.r - 40, "Autovía A-" .. n, Config.LIMITS.motorway)
		-- cartel azul de autovía con su número y señales oficiales (S-1a + R-301 120 al entrar; fin y poblado al llegar)
		local side = Vector3.new(-d.Z, 0, d.X)
		local sp = a + d * 30 + side * 30 + Vector3.new(0, G, 0)
		sign(sp, -d, "A-" .. n .. "  " .. I.name .. "  ↑", rgb(20, 70, 160))
		-- en el sentido de la marcha (derecha): hacia la isla, la derecha es -side
		Signs.post(folder, a + d * 60 + side * 25 + Vector3.new(0, G, 0), -d, { { "S-1a", "A-" .. n }, { "R-301", 120 } })
		Signs.post(folder, a + d * 8 - side * 25 + Vector3.new(0, G, 0), d, { { "S-500", "Bahía Sol" }, { "R-301", 50 } })
		local e = b - d * 30
		Signs.post(folder, e + side * 25 + Vector3.new(0, G, 0), -d, { { "S-2", "A-" .. n }, { "S-500", I.name }, { "R-301", 50 } })
		Signs.post(folder, e - side * 25 + Vector3.new(0, G, 0), d, { { "S-1a", "A-" .. n }, { "R-301", 120 } })
		-- curva y animales a mitad de camino
		local mid = a + (b - a) * 0.5
		local _ = mid
	end
	local raceCars = buildRace()
	for _, v in raceCars do
		table.insert(W.spots.vehicles, v)
	end
	buildSport()
	Islands.travel["Plaza del Ayuntamiento"] = CFrame.new(W.blockCenter(2), G + 5, W.blockCenter(2) + 40)
	Islands.travel["Aeropuerto"] = CFrame.new(770, G + 4, 10)
	Islands.travel["Comisaría"] = CFrame.new(W.blockCenter(0), G + 5, W.blockCenter(0) + 45)
	-- viaje rápido desde el menú del jugador
	local ev = Instance.new("RemoteEvent")
	ev.Name = "Travel"
	ev.Parent = RS
	local names = {}
	for n in Islands.travel do
		table.insert(names, n)
	end
	table.sort(names)
	local list = Instance.new("StringValue")
	list.Name = "TravelList"
	list.Value = table.concat(names, "|")
	list.Parent = RS
	ev.OnServerEvent:Connect(function(plr: Player, name: any)
		local cf = typeof(name) == "string" and Islands.travel[name]
		if cf and plr.Character and not plr:GetAttribute("JailUntil") then
			local h = plr.Character:FindFirstChildOfClass("Humanoid")
			if h and h.SeatPart then
				return
			end
			plr.Character:PivotTo(cf)
		end
	end)
end

Islands.motorway = function(a: Vector3, b: Vector3, h: number, r1: number, r2: number, name: string?, limit: number?)
	motorway(a, b, h, r1, r2, name, limit)
end

-- ---------------- tráfico automático en autovías y autopista ----------------
-- coches y camiones que circulan por su carril derecho/izquierdo cumpliendo el límite de la vía
-- (turismos ~110-118 km/h con límite 120, camiones 85 km/h) y frenan si tienen a un jugador delante
type HwT = { road: RoadT, dir: number, lane: number, s: number, v: number, vmax: number, model: Model, root: BasePart }
local hw = {} :: { HwT }
local function hwCar(r: RoadT, dir: number, lane: number, s: number, truck: boolean)
	local m = Instance.new("Model")
	m.Name = if truck then "Camión autovía" else "Coche autovía"
	m.Parent = folder
	local cols = { rgb(200, 30, 40), rgb(240, 240, 240), rgb(30, 30, 34), rgb(40, 90, 170), rgb(150, 155, 160), rgb(20, 110, 70), rgb(230, 180, 40) }
	local col = cols[math.random(#cols)]
	local L = if truck then 22 else 13
	local root = B.part(m, Vector3.new(6, 2.2, L), CFrame.new(0, 300, 0), col, Enum.Material.SmoothPlastic)
	root.CanCollide = true
	root.CollisionGroup = "Vehiculo"
	local parts = {} :: { { p: BasePart, off: CFrame } }
	local function add(size: Vector3, off: CFrame, c: Color3, mat: Enum.Material?)
		local p = B.part(m, size, root.CFrame * off, c, mat or Enum.Material.SmoothPlastic)
		p.CanCollide = false
		table.insert(parts, { p = p, off = off })
	end
	if truck then
		add(Vector3.new(6, 4.4, 5), CFrame.new(0, 2.6, -L / 2 + 2.5), col)
		add(Vector3.new(5.6, 1.6, 0.2), CFrame.new(0, 3.4, -L / 2 - 0.05), rgb(30, 40, 50), Enum.Material.Glass)
		add(Vector3.new(6.2, 6.6, L - 6), CFrame.new(0, 3.6, 3), rgb(235, 235, 235))
	else
		add(Vector3.new(5.4, 2, L * 0.5), CFrame.new(0, 2, 0.5), col)
		add(Vector3.new(5.2, 1.6, 0.2), CFrame.new(0, 2.1, -L * 0.25 + 0.4), rgb(30, 40, 50), Enum.Material.Glass)
	end
	for _, wx in { -2.9, 2.9 } do
		for _, wz in { -L / 2 + 2.5, L / 2 - 2.5 } do
			add(Vector3.new(0.8, 2.2, 2.2), CFrame.new(wx, -0.8, wz), rgb(25, 25, 28))
		end
	end
	for _, lx in { -2.2, 2.2 } do
		add(Vector3.new(1, 0.5, 0.2), CFrame.new(lx, 0.4, -L / 2 - 0.05), rgb(255, 250, 220), Enum.Material.Neon)
		add(Vector3.new(1, 0.5, 0.2), CFrame.new(lx, 0.4, L / 2 + 0.05), rgb(255, 30, 30), Enum.Material.Neon)
	end
	for _, e in parts do
		e.p.Anchored = false
		e.p.Massless = true
		B.weld(root, e.p)
	end
	local kmh = if truck then 85 else 108 + math.random() * 10
	local vmax = math.min(kmh, if truck then 90 else r.limit) / Config.KMH
	table.insert(hw, { road = r, dir = dir, lane = lane, s = s, v = vmax, vmax = vmax, model = m, root = root })
end

local function hwPos(c: HwT, s: number): Vector3
	local r = c.road
	local off = r.right * c.dir * c.lane
	return r.a + r.u * s + off + Vector3.new(0, r.h(s) + 2.1, 0)
end

function Islands.startTraffic()
	for _, r in roads do
		for _, dir in { 1, -1 } do
			for k = 0, 2 do
				local s = (k + math.random() * 0.6) / 3 * r.len
				local truck = k == 2
				-- carril derecho (exterior) para camiones, izquierdo para los turismos que van más rápido
				hwCar(r, dir, if truck then 16 else (if k == 0 then 16 else 6), s, truck)
			end
		end
	end
end

local function hwStep(dt: number, drivers: { { plr: Player, pos: Vector3 } })
	for _, c in hw do
		local r = c.road
		local fwd = r.u * c.dir
		local here = hwPos(c, c.s)
		-- frena si hay un jugador o otro coche delante en su carril
		local target = c.vmax
		for _, d in drivers do
			local rel = d.pos - here
			local along = rel:Dot(fwd)
			local lat = math.abs(rel:Dot(r.right))
			if along > 0 and along < 80 and math.abs(lat - 0) < 4 and math.abs(rel.Y) < 8 then
				target = math.min(target, math.max(0, (along - 18) * 1.2))
			end
		end
		for _, o in hw do
			if o ~= c and o.road == r and o.dir == c.dir and o.lane == c.lane then
				local gap = (o.s - c.s) * c.dir
				if gap > 0 and gap < 70 then
					target = math.min(target, o.v + (gap - 30) * 0.8)
				end
			end
		end
		target = math.max(0, target)
		c.v += math.clamp(target - c.v, -40 * dt, 12 * dt)
		c.s += c.dir * c.v * dt
		if c.s > r.len then
			c.s -= r.len
		elseif c.s < 0 then
			c.s += r.len
		end
		local p0 = hwPos(c, c.s)
		local p1 = hwPos(c, c.s + c.dir * 2)
		c.root.CFrame = CFrame.lookAt(p0, p1)
	end
end
Islands.sign = function(pos: Vector3, look: Vector3, text: string, bg: Color3)
	sign(pos, look, text, bg)
end
Islands.animal = function(x: number, z: number, y: number, body: Color3, belly: Color3, s: number, kind: string)
	animal(x, z, y, body, belly, s, kind)
end
local T = 0
function Islands.update(dt: number, drivers: { { plr: Player, pos: Vector3 } }, say: (Player, string) -> (), pay: (Player, number) -> ())
	T += dt
	for _, f in anims do
		f(T)
	end
	raceTick(drivers, say, pay)
	hwStep(dt, drivers)
	local _ = Players
end

return Islands
