--!strict
-- Bahía Sol · tráfico automático: semáforos en todos los cruces, coches que van por su carril
-- (3 por sentido), paran en rojo y guardan la distancia, peatones por las aceras y barreras del paso a nivel.
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))
local B = require(script.Parent:WaitForChild("Build"))
local World = require(script.Parent:WaitForChild("World"))
local Cars = require(script.Parent:WaitForChild("Cars"))
local rgb = B.rgb

local Traffic = {}
Traffic.onHitPedestrian = nil :: ((Player) -> ())?
Traffic.onRedLight = nil :: ((Player) -> ())?
Traffic.trainPositions = nil :: (() -> { Vector3 })?

local C = Config.CITY
local NB, H, LW = C.NB, C.ROAD / 2, Config.LANE
local rc = World.roadCenter
local T = 0
local folder: Folder

-- semáforos: ciclo de 32 s (norte-sur verde 13 s, ámbar 3 s; luego este-oeste)
local function phase(t: number): (string, string)
	local k = t % 32
	local ns = if k < 13 then "G" elseif k < 16 then "Y" else "R"
	local ew = if k >= 16 and k < 29 then "G" elseif k >= 29 then "Y" else "R"
	return ns, ew
end
Traffic.phase = phase
function Traffic.now(): number
	return T
end

local lamps = {} :: { { axis: string, r: BasePart, y: BasePart, g: BasePart } }
local lastPhase = ""

local function rightOf(f: Vector3): Vector3
	return Vector3.new(-f.Z, 0, f.X)
end

local function buildLights(top: number)
	for i = 0, NB do
		for j = 0, NB do
			local I = Vector3.new(rc(i), top, rc(j))
			for _, f in { Vector3.new(0, 0, 1), Vector3.new(0, 0, -1), Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0) } do
				-- solo si existe la calle por la que se llega
				local fromI, fromJ = i, j
				if f.Z ~= 0 then
					fromJ = j - f.Z
				else
					fromI = i - f.X
				end
				if fromI < 0 or fromI > NB or fromJ < 0 or fromJ > NB then
					continue
				end
				local r = rightOf(f)
				local p = I - f * (H + 3) + r * (H + 2.5)
				B.part(folder, Vector3.new(0.6, 13, 0.6), CFrame.new(p.X, top + 6.5, p.Z), rgb(40, 42, 46), Enum.Material.Metal)
				-- brazo sobre la calzada con la cabeza del semáforo
				local armC = p - r * 6
				B.part(folder, Vector3.new(0.4, 0.4, 0.4) + Vector3.new(math.abs(r.X) * 12, 0, math.abs(r.Z) * 12), CFrame.new(armC.X, top + 12.6, armC.Z), rgb(40, 42, 46), Enum.Material.Metal)
				local hp = p - r * 9
				local head = B.part(folder, Vector3.new(1.4, 4.2, 1.4), CFrame.lookAt(Vector3.new(hp.X, top + 10.6, hp.Z), Vector3.new(hp.X, top + 10.6, hp.Z) - f), rgb(25, 25, 28), Enum.Material.SmoothPlastic)
				local function lamp(dy: number): BasePart
					local c = head.CFrame * CFrame.new(0, dy, -0.72)
					return B.part(folder, Vector3.new(1, 1, 0.1), c, rgb(40, 40, 40), Enum.Material.Neon)
				end
				table.insert(lamps, { axis = if f.Z ~= 0 then "ns" else "ew", r = lamp(1.3), y = lamp(0), g = lamp(-1.3) })
				-- señal de velocidad máxima 50 en la acera
				local sp = I - f * (H + 14) + r * (H + 3)
				B.part(folder, Vector3.new(0.3, 7, 0.3), CFrame.new(sp.X, top + 3.5, sp.Z), rgb(160, 160, 165), Enum.Material.Metal)
				local sg = B.part(folder, Vector3.new(2.4, 2.4, 0.2), CFrame.lookAt(Vector3.new(sp.X, top + 7.5, sp.Z), Vector3.new(sp.X, top + 7.5, sp.Z) - f), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
				local g = B.sign(sg, Enum.NormalId.Front, "50", rgb(255, 255, 255), rgb(10, 10, 10))
				local st = Instance.new("UIStroke")
				st.Color = rgb(210, 20, 30)
				st.Thickness = 6
				st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				local lbl = g:FindFirstChildOfClass("TextLabel")
				if lbl then
					st.Parent = lbl
					local cr = Instance.new("UICorner")
					cr.CornerRadius = UDim.new(0.5, 0)
					cr.Parent = lbl
				end
			end
		end
	end
end

local function updateLights()
	local ns, ew = phase(T)
	local key = ns .. ew
	if key == lastPhase then
		return
	end
	lastPhase = key
	for _, l in lamps do
		local s = if l.axis == "ns" then ns else ew
		l.r.Color = if s == "R" then rgb(255, 30, 30) else rgb(50, 20, 20)
		l.y.Color = if s == "Y" then rgb(255, 190, 0) else rgb(50, 40, 10)
		l.g.Color = if s == "G" then rgb(40, 255, 90) else rgb(15, 45, 20)
	end
end

-- ---------------- coches automáticos ----------------
type AiT = { root: BasePart, kind: string, axis: string, road: number, dir: number, lane: number, t: number, v: number, vmax: number, hl: number, mode: string, arc: any, pos: Vector3, f: Vector3 }
local ai = {} :: { AiT }
local roadY = 0

local function fwd(axis: string, dir: number): Vector3
	return if axis == "z" then Vector3.new(0, 0, dir) else Vector3.new(dir, 0, 0)
end
local function laneOff(k: number): number
	return (k - 0.5) * LW
end
local function linePoint(axis: string, road: number, t: number): Vector3
	return if axis == "z" then Vector3.new(rc(road), roadY, t) else Vector3.new(t, roadY, rc(road))
end
local function inRange(k: number): boolean
	return k >= 0 and k <= NB
end

local function poseDrive(c: AiT)
	local f = fwd(c.axis, c.dir)
	c.f = f
	c.pos = linePoint(c.axis, c.road, c.t) + rightOf(f) * laneOff(c.lane)
end

local function spawnAi(kind: string, color: Color3)
	for _ = 1, 30 do
		local axis = if math.random() < 0.5 then "x" else "z"
		local road = math.random(0, NB)
		local seg = math.random(0, NB - 1)
		local dir = if math.random() < 0.5 then 1 else -1
		local lane = if kind == "car" then math.random(1, 3) else math.random(2, 3)
		local t = World.blockCenter(seg) + (math.random() - 0.5) * 50
		local ok = true
		for _, o in ai do
			if o.axis == axis and o.road == road and o.dir == dir and o.lane == lane and math.abs(o.t - t) < 30 then
				ok = false
				break
			end
		end
		if ok then
			local sp = Cars.SPEC[kind]
			local m = Instance.new("Model")
			m.Name = "Tráfico"
			m.Parent = folder
			local root = B.part(m, sp.size, CFrame.new(0, 200, 0), rgb(40, 40, 44), Enum.Material.Metal, true)
			m.PrimaryPart = root
			Cars.body(m, root, kind, color)
			Cars.crashBox(m, root, sp.size, true)
			local c: AiT = { root = root, kind = kind, axis = axis, road = road, dir = dir, lane = lane, t = t, v = 0, vmax = if kind == "car" then 34 + math.random() * 8 else 26, hl = sp.size.Z / 2, mode = "drive", arc = nil, pos = Vector3.zero, f = Vector3.zero }
			poseDrive(c)
			table.insert(ai, c)
			return
		end
	end
end

-- en el cruce: recto, a la derecha (solo desde el carril derecho) o cambio de sentido si se acaba la ciudad
local function decide(c: AiT, m: number)
	local f = fwd(c.axis, c.dir)
	local r = rightOf(f)
	local I = if c.axis == "z" then Vector3.new(rc(c.road), roadY, rc(m)) else Vector3.new(rc(m), roadY, rc(c.road))
	local o = laneOff(c.lane)
	local straightOk = inRange(m + c.dir)
	local newAxis = if c.axis == "z" then "x" else "z"
	local newDir = if newAxis == "x" then (if r.X > 0 then 1 else -1) else (if r.Z > 0 then 1 else -1)
	local rightOk = c.lane == 3 and inRange(c.road + newDir)
	local choice = "u"
	if rightOk and (not straightOk or math.random() < 0.45) then
		choice = "r"
	elseif straightOk then
		choice = "s"
	end
	if choice == "s" then
		return
	end
	if choice == "r" then
		local R = H - o
		c.arc = { kind = "r", C = I - f * H + r * H, R = R, f = f, r = r, u = 0, len = R * math.pi / 2, axis = newAxis, dir = newDir, road = m }
	else
		c.arc = { kind = "u", C = I - f * H, R = o, f = f, r = r, u = 0, len = o * math.pi, axis = c.axis, dir = -c.dir, road = c.road }
	end
	c.mode = "arc"
end

local function arcPose(c: AiT)
	local a = c.arc
	if a.kind == "r" then
		local th = a.u * math.pi / 2
		c.pos = a.C + (-a.r * math.cos(th) + a.f * math.sin(th)) * a.R
		local tg = a.r * math.sin(th) + a.f * math.cos(th)
		c.f = tg.Unit
	else
		local th = a.u * math.pi
		c.pos = a.C + (a.r * math.cos(th) + a.f * math.sin(th)) * a.R
		local tg = -a.r * math.sin(th) + a.f * math.cos(th)
		c.f = tg.Unit
	end
end

local function aheadLimit(c: AiT, others: { Vector3 }, otherF: { Vector3 }): number
	local lim = math.huge
	local r = rightOf(c.f)
	for k, p in others do
		local dp = p - c.pos
		local along = dp:Dot(c.f)
		if along > 0.5 and along < 40 and math.abs(dp:Dot(r)) < 3.6 and otherF[k]:Dot(c.f) > -0.3 then
			lim = math.min(lim, math.max(0, along - (c.hl + 9)) * 1.4)
		end
	end
	return lim
end

local function stepAi(c: AiT, dt: number, others: { Vector3 }, otherF: { Vector3 })
	local ns, ew = phase(T)
	if c.mode == "drive" then
		-- próximo cruce
		local m, e = -1, 0
		for k = 0, NB do
			local ek = rc(k) - c.dir * H
			if (ek - c.t) * c.dir >= -0.3 and (m < 0 or (ek - c.t) * c.dir < (e - c.t) * c.dir) then
				m, e = k, ek
			end
		end
		local lim = math.min(c.vmax, aheadLimit(c, others, otherF))
		if m >= 0 then
			local light = if c.axis == "z" then ns else ew
			local stopAt = rc(m) - c.dir * (H + 7) - c.dir * c.hl
			local ds = (stopAt - c.t) * c.dir
			if light ~= "G" and ds > -0.5 and not (light == "Y" and ds < 6) then
				lim = math.min(lim, math.max(0, ds) * 1.3)
			end
		end
		if lim > c.v then
			c.v = math.min(lim, c.v + 14 * dt)
		else
			c.v = lim
		end
		c.t += c.dir * c.v * dt
		if m >= 0 and (e - c.t) * c.dir <= 0 then
			decide(c, m)
		end
		if c.mode == "drive" then
			poseDrive(c)
		end
	end
	if c.mode == "arc" then
		local a = c.arc
		local lim = math.min(if a.kind == "r" then 12 else 9, aheadLimit(c, others, otherF) + 2)
		c.v = math.min(lim, c.v + 10 * dt)
		a.u += c.v * dt / a.len
		if a.u >= 1 then
			a.u = 1
			arcPose(c)
			c.axis, c.dir, c.road, c.mode = a.axis, a.dir, a.road, "drive"
			c.t = if c.axis == "x" then c.pos.X else c.pos.Z
			poseDrive(c)
		else
			arcPose(c)
		end
	end
	c.root.CFrame = CFrame.lookAt(c.pos, c.pos + c.f)
end

-- ---------------- peatones ----------------
type PedT = { parts: { BasePart }, bx: number, bz: number, p: number, sp: number, down: number }
local peds = {} :: { PedT }
local blockTop = 0

local function spawnPed()
	local shirts = { rgb(220, 60, 60), rgb(60, 120, 220), rgb(250, 200, 40), rgb(80, 180, 90), rgb(240, 240, 240), rgb(150, 80, 200), rgb(255, 140, 60) }
	local skins = { rgb(255, 214, 170), rgb(214, 160, 120), rgb(150, 100, 70), rgb(90, 60, 40) }
	local m = Instance.new("Model")
	m.Name = "Peatón"
	m.Parent = folder
	local shirt, skin, pants = shirts[math.random(#shirts)], skins[math.random(#skins)], rgb(40 + math.random(0, 60), 50, 80)
	local parts = {
		B.part(m, Vector3.new(2, 2, 1), CFrame.new(), shirt),
		B.part(m, Vector3.new(1.2, 1.2, 1.2), CFrame.new(), skin),
		B.part(m, Vector3.new(0.9, 2, 0.9), CFrame.new(), pants),
		B.part(m, Vector3.new(0.9, 2, 0.9), CFrame.new(), pants),
		B.part(m, Vector3.new(0.8, 2, 0.8), CFrame.new(), skin),
		B.part(m, Vector3.new(0.8, 2, 0.8), CFrame.new(), skin),
	}
	for _, p in parts do
		p.CanCollide = false
	end
	table.insert(peds, { parts = parts, bx = World.blockCenter(math.random(0, NB - 1)), bz = World.blockCenter(math.random(0, NB - 1)), p = math.random() * 4, sp = (if math.random() < 0.5 then 1 else -1) * (0.035 + math.random() * 0.02), down = 0 })
end

local function stepPed(pd: PedT, dt: number)
	local side = C.BLOCK - 6
	local P = pd.parts
	if pd.down > 0 then
		pd.down -= dt
		return
	end
	pd.p = (pd.p + pd.sp * dt) % 4
	local k = math.floor(pd.p)
	local u = pd.p - k
	local hs = side / 2
	local corners = { Vector3.new(-hs, 0, -hs), Vector3.new(hs, 0, -hs), Vector3.new(hs, 0, hs), Vector3.new(-hs, 0, hs) }
	local a, b = corners[k + 1], corners[(k + 1) % 4 + 1]
	local pos = Vector3.new(pd.bx, blockTop, pd.bz) + a:Lerp(b, u)
	local f = (b - a).Unit * math.sign(pd.sp)
	local base = CFrame.lookAt(pos, pos + f)
	local sw = math.sin(T * 7 + pd.bx) * 0.5
	P[1].CFrame = base * CFrame.new(0, 3, 0)
	P[2].CFrame = base * CFrame.new(0, 4.6, 0)
	P[3].CFrame = base * CFrame.new(-0.5, 2, 0) * CFrame.Angles(sw, 0, 0) * CFrame.new(0, -1, 0)
	P[4].CFrame = base * CFrame.new(0.5, 2, 0) * CFrame.Angles(-sw, 0, 0) * CFrame.new(0, -1, 0)
	P[5].CFrame = base * CFrame.new(-1.4, 4, 0) * CFrame.Angles(-sw, 0, 0) * CFrame.new(0, -1, 0)
	P[6].CFrame = base * CFrame.new(1.4, 4, 0) * CFrame.Angles(sw, 0, 0) * CFrame.new(0, -1, 0)
end

local function knockPed(pd: PedT)
	pd.down = 6
	local p = pd.parts[1].CFrame.Position
	local base = CFrame.new(p.X, blockTop + 0.6, p.Z) * CFrame.Angles(math.pi / 2, 0, 0)
	for i, part in pd.parts do
		part.CFrame = base * CFrame.new((i - 3) * 0.4, (i - 1) * 0.5 - 2, 0)
	end
end

-- ---------------- paso a nivel ----------------
local cross = { arms = {} :: { { part: BasePart, pivot: Vector3, s: number } }, lights = {} :: { BasePart }, u = 1, hold = 0, bell = nil :: Sound? }

local function buildCrossing()
	local X = World.spots.crossing
	if X.Magnitude < 1 then
		return
	end
	local G = Config.GROUND
	local half = (math.abs(X.X - math.sqrt((Config.RAIL_R - Config.TRACK_OFF - 8) ^ 2 - X.Z ^ 2)))
	for _, d in { { -1, 1 }, { 1, -1 } } do
		local x = X.X + d[1] * (half + 4)
		local zEdge = X.Z + d[2] * 16
		local pivot = Vector3.new(x, G + 3.5, zEdge)
		B.part(folder, Vector3.new(1, 4, 1), CFrame.new(x, G + 1.8, zEdge), rgb(230, 230, 230), Enum.Material.Metal)
		local arm = B.part(folder, Vector3.new(0.5, 0.5, 15), CFrame.new(pivot), rgb(230, 30, 30), Enum.Material.SmoothPlastic)
		table.insert(cross.arms, { part = arm, pivot = pivot, s = d[2] })
		for _, dz in { -0.6, 0.6 } do
			table.insert(cross.lights, B.part(folder, Vector3.new(0.6, 0.6, 0.3), CFrame.new(x - d[1] * 0.6, G + 5, zEdge + dz), rgb(60, 10, 10), Enum.Material.Neon))
		end
	end
	if Config.SOUNDS.crossing ~= "" then
		local s = Instance.new("Sound")
		s.SoundId = Config.SOUNDS.crossing
		s.Looped = true
		s.RollOffMaxDistance = 150
		s.Parent = cross.lights[1]
		cross.bell = s
	end
end

local function stepCrossing(dt: number)
	if #cross.arms == 0 then
		return
	end
	local X = World.spots.crossing
	local near = false
	if Traffic.trainPositions then
		for _, p in Traffic.trainPositions() do
			if Vector3.new(p.X - X.X, 0, p.Z - X.Z).Magnitude < 170 then
				near = true
				break
			end
		end
	end
	if near then
		cross.hold = 6
	else
		cross.hold -= dt
	end
	local closed = cross.hold > 0
	cross.u = math.clamp(cross.u + (if closed then -dt else dt) * 0.5, 0, 1)
	for _, a in cross.arms do
		a.part.CFrame = CFrame.new(a.pivot) * CFrame.Angles(-a.s * cross.u * math.pi / 2, 0, 0) * CFrame.new(0, 0, a.s * 7.5)
	end
	local ph = math.floor(T * 3) % 2
	for k, l in cross.lights do
		l.Color = if closed and (k + ph) % 2 == 0 then rgb(255, 30, 30) else rgb(60, 10, 10)
	end
	local bell = cross.bell
	if bell then
		if closed and not bell.IsPlaying then
			bell:Play()
		elseif not closed and bell.IsPlaying then
			bell:Stop()
		end
	end
end

function Traffic.build()
	folder = Instance.new("Folder")
	folder.Name = "Trafico"
	folder.Parent = workspace
	roadY = World.spots.roadTop + Cars.SPEC.car.hover
	blockTop = World.spots.roadTop + 0.4
	buildLights(World.spots.roadTop)
	updateLights()
	local cols = { rgb(214, 40, 40), rgb(240, 240, 236), rgb(30, 30, 34), rgb(31, 95, 191), rgb(150, 155, 162), rgb(42, 157, 85), rgb(255, 120, 40) }
	for k = 1, Config.AI_CARS do
		local kind = if k % 9 == 0 then "bus" elseif k % 7 == 0 then "truck" else "car"
		spawnAi(kind, cols[(k - 1) % #cols + 1])
	end
	for _ = 1, Config.PEDESTRIANS do
		spawnPed()
	end
	buildCrossing()
end

local redCD = {} :: { [Player]: number }

function Traffic.update(dt: number)
	T += dt
	updateLights()
	-- posiciones de todos los vehículos (automáticos y de jugadores) para guardar la distancia
	local others, otherF = {}, {}
	for _, c in ai do
		table.insert(others, c.pos)
		table.insert(otherF, c.f)
	end
	for _, v in Cars.list do
		local cf = v.chassis.CFrame
		table.insert(others, cf.Position)
		table.insert(otherF, cf.LookVector)
	end
	for k, c in ai do
		-- no frenar por sí mismo
		local p0, f0 = others[k], otherF[k]
		others[k] = Vector3.new(1e6, 0, 1e6)
		stepAi(c, dt, others, otherF)
		others[k], otherF[k] = c.pos, c.f
		local _ = p0
		local _f = f0
	end
	for _, pd in peds do
		stepPed(pd, dt)
	end
	-- jugadores: atropellos y saltarse un semáforo en rojo
	local ns, ew = phase(T)
	for _, v in Cars.list do
		local plr = Cars.driverOf(v)
		if plr and math.abs(v.speed) > 15 and v.kind ~= "plane" then
			local p = v.chassis.CFrame.Position
			for _, pd in peds do
				if pd.down <= 0 then
					local q = pd.parts[1].CFrame.Position
					if Vector3.new(q.X - p.X, 0, q.Z - p.Z).Magnitude < 5 then
						knockPed(pd)
						if Traffic.onHitPedestrian then
							Traffic.onHitPedestrian(plr)
						end
					end
				end
			end
			-- dentro de un cruce con el semáforo en rojo para su dirección
			local lv = v.chassis.CFrame.LookVector
			for i = 0, NB do
				for j = 0, NB do
					if math.abs(p.X - rc(i)) < H - 2 and math.abs(p.Z - rc(j)) < H - 2 then
						local light = if math.abs(lv.Z) > math.abs(lv.X) then ns else ew
						if light == "R" and (redCD[plr] or 0) < T then
							redCD[plr] = T + 12
							if Traffic.onRedLight then
								Traffic.onRedLight(plr)
							end
						end
					end
				end
			end
		end
	end
	stepCrossing(dt)
end

return Traffic
