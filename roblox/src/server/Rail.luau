--!strict
-- Bahía Sol · tren de cercanías: doble vía en anillo, estaciones al lado de la vía (sin tocar el tren) y trenes automáticos
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local B = require(script.Parent:WaitForChild("Build"))
local rgb = B.rgb

local Rail = {}

local R = Config.RAIL_R
local TRK = { R + Config.TRACK_OFF, R - Config.TRACK_OFF } -- vía 1 (fuera) y vía 2 (dentro)
local FY = Config.FLOOR_Y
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

local function buildTrack(folder: Instance)
	local N = 280
	for k, r in TRK do
		for i = 0, N - 1 do
			local a0, a1 = i / N * math.pi * 2, (i + 1) / N * math.pi * 2
			local p0 = Vector3.new(math.cos(a0) * r, 0, math.sin(a0) * r)
			local p1 = Vector3.new(math.cos(a1) * r, 0, math.sin(a1) * r)
			local mid, len = (p0 + p1) / 2, (p1 - p0).Magnitude + 0.3
			local cf = CFrame.lookAt(mid, p1)
			B.part(folder, Vector3.new(10, 1, len), cf + Vector3.new(0, 4.6, 0), rgb(120, 112, 100), Enum.Material.Slate)
			B.part(folder, Vector3.new(7, 0.3, 1.2), cf + Vector3.new(0, 5.2, 0), rgb(92, 70, 52), Enum.Material.Wood)
			for _, x in { -2.5, 2.5 } do
				B.part(folder, Vector3.new(0.4, 0.5, len), cf * CFrame.new(x, 0, 0) + Vector3.new(0, 5.5, 0), rgb(150, 155, 162), Enum.Material.Metal)
			end
		end
		local _ = k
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

local function buildStation(folder: Instance, name: string, a: number)
	local st = Instance.new("Model")
	st.Name = "Estación " .. name
	st.Parent = folder
	local sc = a * R
	for k, r in TRK do
		local side = if k == 1 then 1 else -1 -- andén de la vía 1 por fuera, de la vía 2 por dentro
		local e0 = r + side * 5.5 -- borde del andén (el tren mide 10 de ancho: queda medio stud libre)
		local e1 = r + side * 19.5
		local lo, hi = math.min(e0, e1), math.max(e0, e1)
		arcBox(st, sc, PLAT_L / 2, lo, hi, 4, FY + 0.5, rgb(210, 206, 198), Enum.Material.Concrete)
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
		end
		-- escalón de acceso por la parte de atrás (nunca por el lado de la vía)
		arcBox(st, sc, PLAT_L / 2, math.min(e1, e1 + side * 3), math.max(e1, e1 + side * 3), 4, 5.75, rgb(190, 186, 178), Enum.Material.Concrete)
	end
end

-- un coche del tren (hueco por dentro, con puertas, asientos y cabina roja en los extremos)
type CarT = { root: BasePart, doors: { [number]: { { w: Weld, base: CFrame, sgn: number } } }, seats: { Seat } }

local function makeCar(parent: Instance, lineColor: Color3, cabFront: boolean, cabBack: boolean): CarT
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

local function step(tr: TrainT, dt: number)
	if tr.state == "stop" then
		tr.t -= dt
		local open = if tr.t > 3.5 and tr.t < 13 then 1 else 0
		tr.door += math.clamp(open - tr.door, -dt * 1.2, dt * 1.2)
		setDoors(tr, tr.door)
		if tr.t <= 3.5 and not tr.said then
			tr.said = true
			local nx = nextStation(tr)
			announce:FireAllClients("depart", stations[nx].name, tr.line.id, tr.track, tr.cars[2].root.CFrame.Position)
		end
		if tr.t <= 0 then
			tr.state = "run"
			tr.said = false
		end
		return
	end
	local i, d = nextStation(tr)
	local vmax = 70
	local brake = math.sqrt(2 * 9 * math.max(0, d))
	local target = math.min(vmax, brake)
	if target > tr.v then
		tr.v = math.min(target, tr.v + 12 * dt)
	else
		tr.v = target
	end
	local mv = math.min(tr.v * dt, d)
	tr.s += tr.dir * mv
	if d - mv < 0.05 then
		tr.s = stopTarget(tr, i)
		tr.v = 0
		tr.state = "stop"
		tr.t = 18
		tr.last = i
		tr.said = false
		pay(tr)
		announce:FireAllClients("arrive", stations[i].name, tr.line.id, tr.track, tr.cars[2].root.CFrame.Position)
	end
	placeTrain(tr)
end

function Rail.build()
	announce = Instance.new("RemoteEvent")
	announce.Name = "Announce"
	announce.Parent = RS
	local folder = Instance.new("Folder")
	folder.Name = "Tren"
	folder.Parent = workspace
	buildTrack(folder)
	for i, name in Config.STATIONS do
		local a = (i - 1) / #Config.STATIONS * math.pi * 2 + math.pi / 6
		table.insert(stations, { name = name, a = a })
		buildStation(folder, name, a)
	end
	-- 4 trenes: 2 por la vía 1 en un sentido y 2 por la vía 2 en el otro
	local plan = { { 1, 1, 1 }, { 2, 1, 4 }, { 3, 2, 2 }, { 4, 2, 5 } }
	for _, pl in plan do
		local line = Config.LINES[pl[1]]
		local m = Instance.new("Model")
		m.Name = "Tren " .. line.id
		m.Parent = folder
		local tr: TrainT = { line = line, track = pl[2], dir = if pl[2] == 1 then 1 else -1, s = 0, v = 0, state = "stop", t = 10 + pl[1] * 3, cars = {}, last = pl[3], door = 0, said = false }
		for j = 1, NCAR do
			table.insert(tr.cars, makeCar(m, line.color, j == 1, j == NCAR))
		end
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

function Rail.update(dt: number)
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
