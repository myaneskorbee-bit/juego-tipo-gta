--!strict
-- Bahía Sol · tren de cercanías: doble vía en anillo, estaciones al lado de la vía (sin tocar el tren) y trenes automáticos
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local B = require(script.Parent:WaitForChild("Build"))
local rgb = B.rgb

local Out = {}

-- una red de tren en anillo (cercanías en superficie o metro bajo tierra), con sus estaciones, trenes y paneles
local function make(cfg: any)
local Rail = {}
local R = cfg.R
local TRK = { R + cfg.off, R - cfg.off } -- vía 1 (fuera) y vía 2 (dentro)
local FY = cfg.FY
local GY = cfg.GY -- suelo bajo los andenes
local CAR_L, GAP, NCAR = 40, 1, 4
local TRAIN_L = NCAR * (CAR_L + GAP)
local PLAT_L = TRAIN_L + 16
local RED, WHITE, DARK = rgb(208, 16, 42), rgb(244, 244, 241), rgb(21, 24, 29)

local announce: RemoteEvent

local function posAt(r: number, s: number): (Vector3, Vector3, Vector3)
	local a = s / r
	local p = Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
	local t = Vector3.new(-math.sin(a), 0, math.cos(a))
	return p, t, p.Unit
end

local stations = {} :: { { name: string, a: number } }
-- paneles de "próximos trenes" de cada andén: se actualizan cada segundo
local boards = {} :: { { st: number, track: number, rows: { TextLabel } } }
local GAME_MIN = 20 -- 1 minuto de juego = 20 segundos reales

local function board(parent: Instance, cf: CFrame, st: number, track: number, name: string)
	local p = B.part(parent, Vector3.new(0.4, 4.4, 12), cf, rgb(18, 20, 26), Enum.Material.SmoothPlastic)
	B.part(parent, Vector3.new(0.3, 3, 0.3), cf * CFrame.new(0, 3.6, 0), rgb(80, 84, 90), Enum.Material.Metal)
	local rows = {}
	for _, face in { Enum.NormalId.Left, Enum.NormalId.Right } do
		local g = Instance.new("SurfaceGui")
		g.Face = face
		g.CanvasSize = Vector2.new(600, 220)
		g.LightInfluence = 0
		g.Parent = p
		local head = Instance.new("TextLabel")
		head.Size = UDim2.new(1, 0, 0, 50)
		head.BackgroundColor3 = RED
		head.BorderSizePixel = 0
		head.TextColor3 = WHITE
		head.Font = Enum.Font.GothamBlack
		head.TextScaled = true
		head.Text = "  " .. name .. " · Vía " .. track .. " · Próximos trenes"
		head.TextXAlignment = Enum.TextXAlignment.Left
		head.Parent = g
		for k = 1, 3 do
			local l = Instance.new("TextLabel")
			l.Position = UDim2.new(0, 10, 0, 50 + (k - 1) * 56)
			l.Size = UDim2.new(1, -20, 0, 52)
			l.BackgroundTransparency = 1
			l.TextColor3 = Color3.fromRGB(255, 190, 40)
			l.Font = Enum.Font.Code
			l.TextScaled = true
			l.TextXAlignment = Enum.TextXAlignment.Left
			l.Text = ""
			l.Parent = g
			table.insert(rows, l)
		end
	end
	table.insert(boards, { st = st, track = track, rows = rows })
end

local function buildTrack(folder: Instance)
	local N = 280
	for k, r in TRK do
		for i = 0, N - 1 do
			local a0, a1 = i / N * math.pi * 2, (i + 1) / N * math.pi * 2
			local p0 = Vector3.new(math.cos(a0) * r, 0, math.sin(a0) * r)
			local p1 = Vector3.new(math.cos(a1) * r, 0, math.sin(a1) * r)
			local mid, len = (p0 + p1) / 2, (p1 - p0).Magnitude + 0.3
			local cf = CFrame.lookAt(mid, p1)
			B.part(folder, Vector3.new(10, 1, len), cf + Vector3.new(0, FY - 1.9, 0), rgb(120, 112, 100), Enum.Material.Slate)
			B.part(folder, Vector3.new(7, 0.3, 1.2), cf + Vector3.new(0, FY - 1.3, 0), rgb(92, 70, 52), Enum.Material.Wood)
			for _, x in { -2.5, 2.5 } do
				B.part(folder, Vector3.new(0.4, 0.5, len), cf * CFrame.new(x, 0, 0) + Vector3.new(0, FY - 1, 0), rgb(150, 155, 162), Enum.Material.Metal)
			end
		end
		local _ = k
	end
	-- metro: túnel cerrado (suelo, paredes, techo y luces) a lo largo de todo el anillo
	if cfg.tunnel then
		for i = 0, N - 1, 2 do
			local a0, a1 = i / N * math.pi * 2, (i + 2) / N * math.pi * 2
			local p0 = Vector3.new(math.cos(a0) * R, 0, math.sin(a0) * R)
			local p1 = Vector3.new(math.cos(a1) * R, 0, math.sin(a1) * R)
			local mid, len = (p0 + p1) / 2, (p1 - p0).Magnitude + 0.5
			local cf = CFrame.lookAt(mid, p1)
			B.part(folder, Vector3.new(64, 2, len), cf + Vector3.new(0, FY - 3.4, 0), rgb(70, 70, 74), Enum.Material.Concrete)
			B.part(folder, Vector3.new(64, 2, len), cf + Vector3.new(0, FY + 15, 0), rgb(90, 90, 96), Enum.Material.Concrete)
			for _, x in { -32, 32 } do
				B.part(folder, Vector3.new(2, 20, len), cf * CFrame.new(x, 0, 0) + Vector3.new(0, FY + 5.6, 0), rgb(150, 150, 156), Enum.Material.Concrete)
			end
			if i % 8 == 0 then
				local lp = B.part(folder, Vector3.new(1, 0.4, 4), cf + Vector3.new(0, FY + 13.8, 0), rgb(255, 250, 230), Enum.Material.Neon)
				local l = Instance.new("PointLight")
				l.Range = 40
				l.Brightness = 1.4
				l.Parent = lp
			end
		end
	end
end

-- andén que sigue la curva: trozos cortos a lo largo del arco, a 0,5 studs del costado del tren
local function arcBox(folder: Instance, sc: number, half: number, r0: number, r1: number, y0: number, y1: number, color: Color3, mat: Enum.Material)
	local step = 8
	local n = math.ceil(2 * half / step)
	for i = 0, n - 1 do
		local s0 = sc - half + i * 2 * half / n
		local s1 = s0 + 2 * half / n
		local rm = (r0 + r1) / 2
		local a0, a1 = s0 / R, s1 / R
		local p0 = Vector3.new(math.cos(a0) * rm, 0, math.sin(a0) * rm)
		local p1 = Vector3.new(math.cos(a1) * rm, 0, math.sin(a1) * rm)
		local cf = CFrame.lookAt((p0 + p1) / 2, p1)
		B.part(folder, Vector3.new(math.abs(r1 - r0), y1 - y0, (p1 - p0).Magnitude + 0.15), cf + Vector3.new(0, (y0 + y1) / 2, 0), color, mat)
	end
end

local function buildStation(folder: Instance, name: string, a: number, idx: number)
	local st = Instance.new("Model")
	st.Name = "Estación " .. name
	st.Parent = folder
	local sc = a * R
	for k, r in TRK do
		local side = if k == 1 then 1 else -1 -- andén de la vía 1 por fuera, de la vía 2 por dentro
		local e0 = r + side * 5.5 -- borde del andén (el tren mide 10 de ancho: queda medio stud libre)
		local e1 = r + side * 19.5
		local lo, hi = math.min(e0, e1), math.max(e0, e1)
		arcBox(st, sc, PLAT_L / 2, lo, hi, GY, FY + 0.5, rgb(210, 206, 198), Enum.Material.Concrete)
		-- borde blanco y línea amarilla
		arcBox(st, sc, PLAT_L / 2, math.min(e0, e0 + side * 0.6), math.max(e0, e0 + side * 0.6), FY + 0.5, FY + 0.56, WHITE, Enum.Material.SmoothPlastic)
		arcBox(st, sc, PLAT_L / 2, math.min(e0 + side * 1.4, e0 + side * 1.9), math.max(e0 + side * 1.4, e0 + side * 1.9), FY + 0.5, FY + 0.58, rgb(255, 210, 0), Enum.Material.Neon)
		-- marquesina blanca con frontal rojo
		arcBox(st, sc, PLAT_L / 2 - 30, math.min(e0 + side * 4, e1), math.max(e0 + side * 4, e1), FY + 11, FY + 11.6, WHITE, Enum.Material.Metal)
		arcBox(st, sc, PLAT_L / 2 - 30, math.min(e0 + side * 4, e0 + side * 4.4), math.max(e0 + side * 4, e0 + side * 4.4), FY + 10.2, FY + 12, RED, Enum.Material.SmoothPlastic)
		for s = sc - PLAT_L / 2 + 34, sc + PLAT_L / 2 - 34, 18 do
			local p, t, n = posAt(R, s)
			local q = (p.Unit * (r + side * 14))
			B.part(st, Vector3.new(0.6, 11, 0.6), CFrame.new(q.X, FY + 5.5, q.Z), rgb(80, 84, 90), Enum.Material.Metal)
			local _ = t
			local _n = n
		end
		-- bancos y cartel rojo con el nombre
		for _, ds in { -20, 20 } do
			local p, t = posAt(R, sc + ds)
			local q = p.Unit * (r + side * 13)
			B.part(st, Vector3.new(1.6, 1, 6), CFrame.lookAt(Vector3.new(q.X, FY + 1.2, q.Z), Vector3.new(q.X, FY + 1.2, q.Z) + t), rgb(60, 110, 190), Enum.Material.SmoothPlastic)
		end
		do
			local p, t = posAt(R, sc)
			local q = p.Unit * (r + side * 9)
			local pos = Vector3.new(q.X, FY + 8, q.Z)
			local sg = B.part(st, Vector3.new(0.4, 2.6, 16), CFrame.lookAt(pos, pos + t), RED, Enum.Material.SmoothPlastic)
			B.sign(sg, Enum.NormalId.Left, name, RED, WHITE)
			B.sign(sg, Enum.NormalId.Right, name, RED, WHITE)
			local q2 = p.Unit * (r + side * 17)
			local pos2 = Vector3.new(q2.X, FY + 5, q2.Z)
			local logo = B.part(st, Vector3.new(0.4, 4.5, 5.6), CFrame.lookAt(pos2, pos2 + t), WHITE, Enum.Material.SmoothPlastic)
			B.sign(logo, Enum.NormalId.Left, "BAHÍA SOL", WHITE, RED, true)
			B.sign(logo, Enum.NormalId.Right, "BAHÍA SOL", WHITE, RED, true)
			-- dos paneles de próximos trenes en el andén y otro en el acceso de la calle
			for _, ds in { -32, 32 } do
				local pb, tb = posAt(R, sc + ds)
				local qb = pb.Unit * (r + side * 11)
				local posb = Vector3.new(qb.X, FY + 6.5, qb.Z)
				board(st, CFrame.lookAt(posb, posb + tb), idx, k, name)
			end
			local qe = p.Unit * (e1 + side * 6)
			local pose = Vector3.new(qe.X, GY + 4, qe.Z)
			board(st, CFrame.lookAt(pose, pose + t), idx, k, name)
		end
		-- señales del andén: número de vía grande, líneas que paran, aviso de no cruzar y salida
		do
			for _, ds in { -48, 48 } do
				local pv, tv = posAt(R, sc + ds)
				local qv = pv.Unit * (r + side * 9)
				local posv = Vector3.new(qv.X, FY + 8, qv.Z)
				local via = B.part(st, Vector3.new(0.4, 3.4, 3.4), CFrame.lookAt(posv, posv + tv), rgb(16, 60, 130), Enum.Material.SmoothPlastic)
				B.sign(via, Enum.NormalId.Left, tostring(k), rgb(16, 60, 130), WHITE)
				B.sign(via, Enum.NormalId.Right, tostring(k), rgb(16, 60, 130), WHITE)
				local ln = B.part(st, Vector3.new(0.4, 1.6, 8), CFrame.lookAt(posv, posv + tv) * CFrame.new(0, -2.6, 0), WHITE, Enum.Material.SmoothPlastic)
				local ids = {}
				for _, L in cfg.lines do
					table.insert(ids, L.id)
				end
				B.sign(ln, Enum.NormalId.Left, table.concat(ids, " · "), WHITE, rgb(16, 60, 130))
				B.sign(ln, Enum.NormalId.Right, table.concat(ids, " · "), WHITE, rgb(16, 60, 130))
			end
			local pw, tw = posAt(R, sc - 60)
			local qw = pw.Unit * (r + side * 18)
			local posw = Vector3.new(qw.X, FY + 4, qw.Z)
			local warn = B.part(st, Vector3.new(0.3, 3, 5), CFrame.lookAt(posw, posw + tw), rgb(255, 210, 0), Enum.Material.SmoothPlastic)
			B.sign(warn, Enum.NormalId.Left, "⚠ PROHIBIDO CRUZAR LAS VÍAS", rgb(255, 210, 0), DARK)
			B.sign(warn, Enum.NormalId.Right, "⚠ PROHIBIDO CRUZAR LAS VÍAS", rgb(255, 210, 0), DARK)
			local px, tx = posAt(R, sc + 60)
			local qx = px.Unit * (r + side * 18)
			local posx = Vector3.new(qx.X, FY + 8, qx.Z)
			local exit = B.part(st, Vector3.new(0.3, 1.6, 6), CFrame.lookAt(posx, posx + tx), rgb(20, 140, 60), Enum.Material.Neon)
			B.sign(exit, Enum.NormalId.Left, "🚪 SALIDA · CALLE", rgb(20, 140, 60), WHITE)
			B.sign(exit, Enum.NormalId.Right, "🚪 SALIDA · CALLE", rgb(20, 140, 60), WHITE)
			-- tótem de entrada desde la calle
			local qt = pw.Unit * (e1 + side * 10)
			local post = Vector3.new(qt.X, GY + 7, qt.Z)
			local tot = B.part(st, Vector3.new(1.2, 14, 4), CFrame.lookAt(post, post + tw), RED, Enum.Material.SmoothPlastic)
			B.sign(tot, Enum.NormalId.Left, cfg.brand .. " · " .. name, RED, WHITE)
			B.sign(tot, Enum.NormalId.Right, cfg.brand .. " · " .. name, RED, WHITE)
			local cap = B.part(st, Vector3.new(4.5, 4.5, 4.5), CFrame.new(post + Vector3.new(0, 9.4, 0)), WHITE, Enum.Material.SmoothPlastic)
			for _, f in { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right } do
				B.sign(cap, f, "BAHÍA SOL", WHITE, RED, true)
			end
		end
		-- escalón de acceso por la parte de atrás (nunca por el lado de la vía)
		arcBox(st, sc, PLAT_L / 2, math.min(e1, e1 + side * 3), math.max(e1, e1 + side * 3), GY, GY + 1.75, rgb(190, 186, 178), Enum.Material.Concrete)
	end
end

-- un coche del tren (hueco por dentro, con puertas, asientos y cabina roja en los extremos)
type CarT = { root: BasePart, doors: { [number]: { { w: Weld, base: CFrame, sgn: number } } }, seats: { Seat } }

local function makeCar(parent: Instance, lineColor: Color3, cabFront: boolean, cabBack: boolean, lineId: string?, screens: { TextLabel }?): CarT
	local m = Instance.new("Model")
	m.Name = "Coche"
	m.Parent = parent
	local root = B.part(m, Vector3.new(10, 1, CAR_L), CFrame.new(0, 300, 0), rgb(90, 96, 104), Enum.Material.SmoothPlastic, true)
	root.Name = "Suelo"
	m.PrimaryPart = root
	local car: CarT = { root = root, doors = { [1] = {}, [-1] = {} }, seats = {} }
	local function add(size: Vector3, x: number, y: number, z: number, col: Color3, mat: Enum.Material?, rot: CFrame?): Part
		local p = B.part(m, size, root.CFrame * CFrame.new(x, y, z) * (rot or CFrame.identity), col, mat, false)
		p.Massless = true
		B.weld(root, p)
		return p
	end
	local hz = CAR_L / 2
	local segs = { { -hz, -12 }, { -8, 8 }, { 12, hz } }
	for _, sx in { -1, 1 } do
		local x = sx * 4.7
		for _, sg in segs do
			local len, cz = sg[2] - sg[1], (sg[1] + sg[2]) / 2
			add(Vector3.new(0.6, 4, len), x, 2.5, cz, WHITE)
			local g = add(Vector3.new(0.6, 3, len), x, 6, cz, DARK, Enum.Material.Glass)
			g.Transparency = 0.35
			add(Vector3.new(0.6, 2.5, len), x, 8.75, cz, WHITE)
			add(Vector3.new(0.1, 0.8, len), x + sx * 0.35, 3.4, cz, RED, Enum.Material.SmoothPlastic)
			add(Vector3.new(0.1, 1.1, len), x + sx * 0.35, 1.1, cz, RED, Enum.Material.SmoothPlastic)
			add(Vector3.new(0.1, 0.35, len), x + sx * 0.35, 7.9, cz, lineColor, Enum.Material.Neon)
		end
		for _, dz in { -10, 10 } do
			add(Vector3.new(0.6, 2.5, 4), x, 8.75, dz, WHITE)
			for _, half in { -1, 1 } do
				local d = B.part(m, Vector3.new(0.4, 7, 2), root.CFrame * CFrame.new(x, 4, dz + half), RED, Enum.Material.SmoothPlastic, false)
				d.Massless = true
				local w = Instance.new("Weld")
				w.Part0 = root
				w.Part1 = d
				w.C0 = CFrame.new(x, 4, dz + half)
				w.Parent = d
				table.insert(car.doors[sx], { w = w, base = w.C0, sgn = half })
			end
		end
		-- logo en el costado
		local lg = add(Vector3.new(0.12, 3.4, 4.2), x + sx * 0.36, 2.4, 0, WHITE)
		B.sign(lg, if sx > 0 then Enum.NormalId.Right else Enum.NormalId.Left, "BAHÍA SOL", WHITE, RED, true)
	end
	local roof = add(Vector3.new(10, 0.8, CAR_L), 0, 10.4, 0, rgb(200, 204, 210), Enum.Material.Metal)
	-- pantallas de información dentro del coche (próxima estación, minutos y puertas)
	if screens then
		for _, sz in { -hz + 1, hz - 1 } do
			local sc = add(Vector3.new(6, 1.2, 0.2), 0, 8.6, sz, rgb(10, 10, 14))
			for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
				local g = Instance.new("SurfaceGui")
				g.Face = face
				g.CanvasSize = Vector2.new(500, 100)
				g.LightInfluence = 0
				g.Parent = sc
				local l = Instance.new("TextLabel")
				l.Size = UDim2.fromScale(1, 1)
				l.BackgroundColor3 = rgb(10, 10, 14)
				l.TextColor3 = rgb(255, 176, 0)
				l.Font = Enum.Font.Code
				l.TextScaled = true
				l.Text = (lineId or "") .. " · Bahía Sol"
				l.Parent = g
				table.insert(screens, l)
			end
		end
	end
	local light = Instance.new("PointLight")
	light.Range = 22
	light.Brightness = 1.2
	light.Parent = roof
	add(Vector3.new(6, 1, 8), 0, 11.3, 0, rgb(170, 176, 184), Enum.Material.Metal)
	for _, ez in { -1, 1 } do
		local cab = (ez < 0 and cabFront) or (ez > 0 and cabBack)
		add(Vector3.new(10, 10, 0.6), 0, 5.5, ez * (hz - 0.3), if cab then RED else WHITE)
		if cab then
			local nz = ez * (hz + 2)
			add(Vector3.new(10, 6, 4), 0, 3.5, nz, RED)
			add(Vector3.new(10, 0.6, 5.2), 0, 8, ez * (hz + 1.5), RED, nil, CFrame.Angles(ez * math.rad(-35), 0, 0))
			add(Vector3.new(9, 0.3, 3.6), 0, 8.35, ez * (hz + 1.4), DARK, Enum.Material.Glass, CFrame.Angles(ez * math.rad(-35), 0, 0))
			-- letrero LED de destino sobre el parabrisas
			local led = add(Vector3.new(7, 1.1, 0.3), 0, 6.9, ez * (hz + 3.2), rgb(12, 12, 14))
			local lg2 = B.sign(led, if ez < 0 then Enum.NormalId.Front else Enum.NormalId.Back, (lineId or "") .. "  CIRCULAR", rgb(12, 12, 14), rgb(255, 176, 0))
			local _ = lg2
			-- franja del color de la línea en el morro
			add(Vector3.new(10.1, 0.5, 4.1), 0, 5.2, nz, lineColor, Enum.Material.Neon)
			for _, lx in { -3, 3 } do
				add(Vector3.new(1.6, 0.7, 0.2), lx, 3, ez * (hz + 4.05), if ez < 0 then rgb(255, 246, 200) else rgb(255, 40, 40), Enum.Material.Neon)
			end
		end
	end
	for _, bz in { -13, 13 } do
		add(Vector3.new(8, 1.4, 6), 0, -1.2, bz, rgb(42, 44, 48), Enum.Material.Metal)
	end
	-- asientos azules mirando hacia delante
	for z = -17, 17, 3.5 do
		if math.abs(math.abs(z) - 10) > 2.6 then
			for _, sx in { -3.2, -1.6, 1.6, 3.2 } do
				local s = Instance.new("Seat")
				s.Size = Vector3.new(1.4, 1, 1.6)
				s.CFrame = root.CFrame * CFrame.new(sx, 1, z)
				s.Color = rgb(47, 95, 168)
				s.Massless = true
				s.TopSurface = Enum.SurfaceType.Smooth
				s.Parent = m
				B.weld(root, s)
				local back = add(Vector3.new(1.4, 1.6, 0.3), sx, 2.1, z + 0.75, rgb(47, 95, 168))
				local _ = back
				table.insert(car.seats, s)
			end
		end
	end
	return car
end

type TrainT = { line: any, track: number, dir: number, s: number, v: number, state: string, t: number, cars: { CarT }, last: number, door: number, said: boolean, snd: Sound? }
local trains = {} :: { TrainT }

local function stopTarget(tr: TrainT, i: number): number
	local r = TRK[tr.track]
	return stations[i].a * r + tr.dir * (TRAIN_L / 2)
end

local function distTo(tr: TrainT, tgt: number): number
	local Cc = 2 * math.pi * TRK[tr.track]
	return ((tgt - tr.s) * tr.dir) % Cc
end

local function nextStation(tr: TrainT): (number, number)
	local best, bd = 1, math.huge
	for i = 1, #stations do
		local d = distTo(tr, stopTarget(tr, i))
		if i == tr.last and d > 2 * math.pi * TRK[tr.track] - 5 then
			continue
		end
		if i ~= tr.last and d < bd then
			bd, best = d, i
		end
	end
	return best, bd
end

local function placeTrain(tr: TrainT)
	local r = TRK[tr.track]
	for j, c in tr.cars do
		local s = tr.s - tr.dir * ((j - 1) * (CAR_L + GAP) + CAR_L / 2)
		local p, t = posAt(r, s)
		local pos = Vector3.new(p.X, FY, p.Z)
		c.root.CFrame = CFrame.lookAt(pos, pos + t * tr.dir)
	end
end

local function setDoors(tr: TrainT, u: number)
	local r = TRK[tr.track]
	local platDir = if tr.track == 1 then 1 else -1
	for _, c in tr.cars do
		local radial = Vector3.new(c.root.CFrame.Position.X, 0, c.root.CFrame.Position.Z).Unit * platDir
		local side = if c.root.CFrame.RightVector:Dot(radial) > 0 then 1 else -1
		for sd, list in c.doors do
			local uu = if sd == side then u else 0
			for _, d in list do
				d.w.C0 = d.base * CFrame.new(0, 0, d.sgn * 2 * uu)
			end
		end
	end
	local _ = r
end

local function pay(tr: TrainT)
	for _, c in tr.cars do
		for _, s in c.seats do
			local h = s.Occupant
			if h then
				local pl = Players:GetPlayerFromCharacter(h.Parent)
				if pl then
					local ls = pl:FindFirstChild("leaderstats")
					local m = ls and ls:FindFirstChild("Dinero")
					if m and m:IsA("IntValue") then
						m.Value += 10
					end
				end
			end
		end
	end
end

local function setEstado(tr: TrainT, txt: string)
	local tm = (tr :: any).model
	if tm then
		tm:SetAttribute("Estado", txt)
	end
	for _, l in (tr :: any).screens or {} do
		l.Text = txt
	end
end

-- segundos que le faltan al tren para llegar a la estación i (contando las paradas intermedias)
local function eta(tr: TrainT, i: number): number
	if tr.state == "stop" and i == tr.last then
		return 0
	end
	local d = distTo(tr, stopTarget(tr, i))
	local stops = 0
	for j = 1, #stations do
		if j ~= i and j ~= tr.last and distTo(tr, stopTarget(tr, j)) < d then
			stops += 1
		end
	end
	local wait = if tr.state == "stop" then math.max(0, tr.t) else 0
	return wait + d / 65 + stops * 17 + 3
end

local function fmt(sec: number): string
	if sec < 10 then
		return "Llegando"
	end
	local m = math.ceil(sec / GAME_MIN)
	return m .. (if m == 1 then " minuto" else " minutos")
end

local function updateBoards()
	for _, bd in boards do
		local list = {}
		for _, tr in trains do
			if tr.track == bd.track then
				local here = tr.state == "stop" and tr.last == bd.st
				table.insert(list, { tr = tr, t = eta(tr, bd.st), here = here })
			end
		end
		table.sort(list, function(a, b)
			return a.t < b.t
		end)
		local texts = {}
		for k = 1, 3 do
			local e = list[k]
			if e then
				local nx = if e.here then stations[nextStation(e.tr)].name else nil
				texts[k] = string.format("%-4s %-16s %s", e.tr.line.id, if e.here then "→ " .. (nx or "") else "Circular", if e.here then "EN ANDÉN" else fmt(e.t))
			else
				texts[k] = ""
			end
		end
		for n, l in bd.rows do
			l.Text = texts[(n - 1) % 3 + 1]
		end
	end
end

local function step(tr: TrainT, dt: number)
	if tr.state == "stop" then
		tr.t -= dt
		local open = if tr.t > 3.5 and tr.t < 11.5 then 1 else 0
		tr.door += math.clamp(open - tr.door, -dt * 1.2, dt * 1.2)
		setDoors(tr, tr.door)
		if tr.t <= 3.5 and not tr.said then
			tr.said = true
			local nx = nextStation(tr)
			announce:FireAllClients("depart", stations[nx].name, tr.line.id, tr.track, tr.cars[2].root.CFrame.Position)
			setEstado(tr, "🔔 Cierre de puertas · Próxima: " .. stations[nx].name)
		end
		if tr.t <= 0 then
			tr.state = "run"
			tr.said = false
		end
		return
	end
	local i, d = nextStation(tr)
	do
		setEstado(tr, "🚆 Próxima estación: " .. stations[i].name .. " · faltan " .. fmt(d / math.max(tr.v, 30) + 3) .. "  (1 min = 20 s)")
	end
	local vmax = 95
	local brake = math.sqrt(2 * 9 * math.max(0, d))
	local target = math.min(vmax, brake)
	if target > tr.v then
		tr.v = math.min(target, tr.v + 16 * dt)
	else
		tr.v = target
	end
	local mv = math.min(tr.v * dt, d)
	tr.s += tr.dir * mv
	if d - mv < 0.05 then
		tr.s = stopTarget(tr, i)
		tr.v = 0
		tr.state = "stop"
		tr.t = 14
		tr.last = i
		tr.said = false
		pay(tr)
		announce:FireAllClients("arrive", stations[i].name, tr.line.id, tr.track, tr.cars[2].root.CFrame.Position)
		setEstado(tr, "🚉 Estación " .. stations[i].name .. " · Puertas abiertas (lado del andén)")
	end
	placeTrain(tr)
end

function Rail.build()
	announce = RS:FindFirstChild("Announce") :: RemoteEvent?
	if not announce then
		local a = Instance.new("RemoteEvent")
		a.Name = "Announce"
		a.Parent = RS
		announce = a
	end
	local folder = Instance.new("Folder")
	folder.Name = cfg.folder
	folder.Parent = workspace
	Rail.folder = folder
	buildTrack(folder)
	for i, name in cfg.stations do
		local a = (i - 1) / #cfg.stations * math.pi * 2 + cfg.a0
		table.insert(stations, { name = name, a = a })
		buildStation(folder, name, a, i)
	end
	Rail.stations = stations
	-- trenes: {línea, vía, estación de salida}
	for _, pl in cfg.plan do
		local line = cfg.lines[pl[1]]
		local m = Instance.new("Model")
		m.Name = "Tren " .. line.id
		m.Parent = folder
		local tr: TrainT = { line = line, track = pl[2], dir = if pl[2] == 1 then 1 else -1, s = 0, v = 0, state = "stop", t = 10 + pl[1] * 3, cars = {}, last = pl[3], door = 0, said = false }
		;(tr :: any).screens = {}
		for j = 1, NCAR do
			table.insert(tr.cars, makeCar(m, line.color, j == 1, j == NCAR, line.id, (tr :: any).screens))
		end
		;(tr :: any).model = m
		m:SetAttribute("Linea", line.id)
		m:SetAttribute("Via", pl[2])
		if Config.SOUNDS.train ~= "" then
			local snd = Instance.new("Sound")
			snd.SoundId = Config.SOUNDS.train
			snd.Looped = true
			snd.RollOffMaxDistance = 200
			snd.Parent = tr.cars[1].root
			tr.snd = snd
		end
		tr.s = stopTarget(tr, pl[3])
		placeTrain(tr)
		table.insert(trains, tr)
	end
end

function Rail.positions(): { Vector3 }
	local out = {}
	for _, tr in trains do
		for _, c in tr.cars do
			table.insert(out, c.root.CFrame.Position)
		end
	end
	return out
end

local boardT = 0
function Rail.update(dt: number)
	boardT -= dt
	if boardT <= 0 then
		boardT = 1
		updateBoards()
	end
	for _, tr in trains do
		step(tr, dt)
		local snd = tr.snd
		if snd then
			if tr.v > 1 and not snd.IsPlaying then
				snd:Play()
			elseif tr.v <= 1 and snd.IsPlaying then
				snd:Stop()
			end
			snd.PlaybackSpeed = 0.6 + tr.v / 100
		end
	end
end

return Rail
end

-- cercanías en superficie (anillo exterior) y metro bajo la ciudad (no se cruzan: van a distinto radio y altura)
local train = make({
	R = Config.RAIL_R,
	off = Config.TRACK_OFF,
	FY = Config.FLOOR_Y,
	GY = 4,
	folder = "Tren",
	brand = "CERCANÍAS",
	stations = Config.STATIONS,
	lines = Config.LINES,
	a0 = math.pi / 6,
	plan = { { 1, 1, 1 }, { 2, 1, 4 }, { 3, 2, 2 }, { 4, 2, 5 } },
})
local metro = make({
	R = Config.METRO.r,
	off = Config.TRACK_OFF,
	FY = Config.METRO.y,
	GY = Config.METRO.y - 2.5,
	folder = "Metro",
	brand = "METRO",
	stations = Config.METRO.stations,
	lines = Config.METRO.lines,
	a0 = math.pi / 4,
	plan = { { 1, 1, 1 }, { 2, 2, 3 } },
	tunnel = true,
})
Out.metro = metro

-- montaña con túnel por donde pasa el cercanías (entre las estaciones de 270° y 330°)
local function mountain()
	local T = workspace.Terrain
	local R = Config.RAIL_R
	local ac = math.rad(287)
	local c = Vector3.new(math.cos(ac) * R, Config.GROUND - 30, math.sin(ac) * R)
	T:FillBall(c, 95, Enum.Material.Rock)
	T:FillBall(c + Vector3.new(0, 30, 0), 70, Enum.Material.Ground)
	T:FillBall(c + Vector3.new(0, 52, 0), 40, Enum.Material.Snow)
	-- túnel: se vacía la roca a lo largo de la vía
	local FY = Config.FLOOR_Y
	local span = 100 / R
	local n = 30
	for k = 0, n do
		local a = ac - span + 2 * span * k / n
		local p = Vector3.new(math.cos(a) * R, FY + 7, math.sin(a) * R)
		local t = Vector3.new(-math.sin(a), 0, math.cos(a))
		T:FillBlock(CFrame.lookAt(p, p + t), Vector3.new(44, 22, 2 * span * R / n + 4), Enum.Material.Air)
	end
	-- bocas del túnel de hormigón
	local folder = workspace:FindFirstChild("Tren")
	for _, a in { ac - span * 0.85, ac + span * 0.85 } do
		local p = Vector3.new(math.cos(a) * R, FY, math.sin(a) * R)
		local t = Vector3.new(-math.sin(a), 0, math.cos(a))
		local cf = CFrame.lookAt(p, p + t)
		for _, x in { -22, 22 } do
			B.part(folder, Vector3.new(4, 22, 6), cf * CFrame.new(x, 9, 0), rgb(170, 168, 160), Enum.Material.Concrete)
		end
		local top = B.part(folder, Vector3.new(48, 6, 6), cf * CFrame.new(0, 21, 0), rgb(170, 168, 160), Enum.Material.Concrete)
		B.sign(top, Enum.NormalId.Front, "TÚNEL DE LA SIERRA", rgb(170, 168, 160), rgb(30, 30, 30))
		B.sign(top, Enum.NormalId.Back, "TÚNEL DE LA SIERRA", rgb(170, 168, 160), rgb(30, 30, 30))
	end
end

-- bocas de metro en la acera (esquina del cruce más cercano) con ascensor al andén y vuelta
local function metroEntrances()
	local C = Config.CITY
	local SPAN = C.NB * C.BLOCK + (C.NB + 1) * C.ROAD
	local function rc(i: number): number
		return -SPAN / 2 + C.ROAD / 2 + i * (C.BLOCK + C.ROAD)
	end
	local function snap(v: number): number
		local best, bd = 0, math.huge
		for i = 0, C.NB do
			if math.abs(rc(i) - v) < bd then
				bd, best = math.abs(rc(i) - v), rc(i)
			end
		end
		return best
	end
	local G = Config.GROUND
	local M = Config.METRO
	local folder = metro.folder
	for _, st in metro.stations do
		local a = st.a
		local p = Vector3.new(math.cos(a) * M.r, 0, math.sin(a) * M.r)
		local street = Vector3.new(snap(p.X) + C.ROAD / 2 + 4, G + 0.5, snap(p.Z) + C.ROAD / 2 + 4)
		-- boca: barandillas, cartel "M" y escalera que baja
		local base = B.part(folder, Vector3.new(8, 0.4, 10), CFrame.new(street + Vector3.new(0, 0.2, 0)), rgb(60, 60, 66), Enum.Material.Concrete)
		for _, x in { -4, 4 } do
			B.part(folder, Vector3.new(0.3, 3, 10), CFrame.new(street + Vector3.new(x, 1.5, 0)), rgb(200, 200, 205), Enum.Material.Metal)
		end
		for k = 0, 5 do
			B.part(folder, Vector3.new(7, 0.4, 1.4), CFrame.new(street + Vector3.new(0, 0.5 - k * 0.1, -4 + k * 1.5)), rgb(150, 150, 156), Enum.Material.Concrete)
		end
		B.part(folder, Vector3.new(0.4, 9, 0.4), CFrame.new(street + Vector3.new(-4.5, 4.5, -5)), rgb(80, 84, 90), Enum.Material.Metal)
		local sign = B.part(folder, Vector3.new(3, 3, 0.4), CFrame.new(street + Vector3.new(-4.5, 9.5, -5)), rgb(240, 120, 20), Enum.Material.Neon)
		for _, f in { Enum.NormalId.Front, Enum.NormalId.Back } do
			B.sign(sign, f, "M", rgb(240, 120, 20), rgb(255, 255, 255))
		end
		local nm = B.part(folder, Vector3.new(8, 1.4, 0.3), CFrame.new(street + Vector3.new(0, 3.6, -5)), rgb(30, 30, 34), Enum.Material.SmoothPlastic)
		B.sign(nm, Enum.NormalId.Front, "METRO · " .. st.name, rgb(30, 30, 34), rgb(255, 255, 255))
		B.sign(nm, Enum.NormalId.Back, "METRO · " .. st.name, rgb(30, 30, 34), rgb(255, 255, 255))
		-- en el andén (vía 1, por fuera)
		local pr = M.r + Config.TRACK_OFF + 14
		local plat = Vector3.new(math.cos(a) * pr, M.y + 3.5, math.sin(a) * pr)
		local function lift(part: BasePart, text: string, dest: Vector3)
			local pp = Instance.new("ProximityPrompt")
			pp.ActionText = text
			pp.ObjectText = "Ascensor · Metro " .. st.name
			pp.HoldDuration = 0.3
			pp.MaxActivationDistance = 12
			pp.RequiresLineOfSight = false
			pp.Parent = part
			pp.Triggered:Connect(function(plr: Player)
				local ch = plr.Character
				if ch then
					ch:PivotTo(CFrame.new(dest))
				end
			end)
		end
		lift(base, "Bajar al andén", plat + Vector3.new(0, 3, 0))
		local door = B.part(folder, Vector3.new(6, 9, 1), CFrame.lookAt(plat + Vector3.new(0, 1, 0), Vector3.new(0, plat.Y + 1, 0)) * CFrame.new(0, 0, 4), rgb(200, 200, 205), Enum.Material.Metal)
		B.sign(door, Enum.NormalId.Front, "🛗 SALIDA · CALLE", rgb(200, 200, 205), rgb(20, 20, 20))
		B.sign(door, Enum.NormalId.Back, "🛗 SALIDA · CALLE", rgb(200, 200, 205), rgb(20, 20, 20))
		lift(door, "Subir a la calle", street + Vector3.new(0, 3, 8))
		local _ = base
	end
end

function Out.build()
	train.build()
	metro.build()
	mountain()
	metroEntrances()
end
Out.positions = function(): { Vector3 }
	return train.positions()
end
function Out.update(dt: number)
	train.update(dt)
	metro.update(dt)
end
return Out
