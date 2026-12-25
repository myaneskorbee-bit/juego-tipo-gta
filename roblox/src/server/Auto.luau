--!strict
-- Bahía Sol · piloto automático («parte automática») de todos los vehículos de carretera.
-- Tecla J o botón 🤖: va por el carril central de su sentido, respeta el límite de la vía,
-- se para en los semáforos en rojo o ámbar y en los cruces gira (hacia tu misión o destino si tienes uno).
-- Fuera de la ciudad mantiene el rumbo y la velocidad (autovías). Se desconecta si giras o frenas fuerte.
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local Auto = {}
Auto.say = function(_p: Player, _t: string) end
local W: any
local Traffic: any
local C = Config.CITY
local NB = C.NB
local NOT_ROAD = { plane = true, heli = true, boat = true }

function Auto.init(world: any, traffic: any)
	W = world
	Traffic = traffic
end

local function snap(v: Vector3): Vector3
	if math.abs(v.X) > math.abs(v.Z) then
		return Vector3.new(math.sign(v.X), 0, 0)
	end
	return Vector3.new(0, 0, if v.Z >= 0 then 1 else -1)
end
local function rightOf(f: Vector3): Vector3
	return Vector3.new(-f.Z, 0, f.X)
end
local function nearestRoad(v: number): (number, number)
	local best, bi = math.huge, 0
	for i = 0, NB do
		local d = math.abs(v - W.roadCenter(i))
		if d < best then
			best, bi = d, i
		end
	end
	return bi, best
end

function Auto.step(c: any, dt: number, thr: number, steer: number, driver: Player): (number, number)
	if NOT_ROAD[c.kind] then
		c.auto = false
		return thr, steer
	end
	-- el conductor toma el control
	if math.abs(steer) > 0.6 or thr < -0.6 then
		c.auto = false
		Auto.say(driver, "🤖 Piloto automático desconectado: conduces tú")
		return thr, steer
	end
	local cf = c.chassis.CFrame
	local p = cf.Position
	local lk = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
	if lk.Magnitude < 0.01 then
		return thr, steer
	end
	lk = lk.Unit
	local half = W.SPAN / 2
	local inCity = math.abs(p.X) < half + 4 and math.abs(p.Z) < half + 4
	local lim = c.seat:GetAttribute("Limit")
	local target = (if typeof(lim) == "number" and lim > 0 then lim else 50) / Config.KMH * 0.9
	local aim: Vector3
	if inCity then
		local d = c.autoDir or snap(lk)
		c.autoDir = d
		local right = rightOf(d)
		-- coordenada lateral de la calle y carril central de su sentido (a 9 studs del eje)
		local alongX = math.abs(d.X) > 0
		local _, lateral = nil, 0
		if alongX then
			local j = nearestRoad(p.Z)
			lateral = W.roadCenter(j)
		else
			local i = nearestRoad(p.X)
			lateral = W.roadCenter(i)
		end
		local laneOff = C.ROAD / 4
		local s = p:Dot(d)
		local ahead = p + d * 16
		if alongX then
			aim = Vector3.new(ahead.X, p.Y, lateral) + right * laneOff
		else
			aim = Vector3.new(lateral, p.Y, ahead.Z) + right * laneOff
		end
		-- siguiente cruce
		local nextS, nextK = math.huge, -1
		for k = 0, NB do
			local rcv = W.roadCenter(k) * (if alongX then d.X else d.Z)
			if rcv > s - 2 and rcv - s < nextS then
				nextS, nextK = rcv - s, k
			end
		end
		local H = C.ROAD / 2
		-- semáforo: rojo o ámbar para nuestro eje → parar antes del cruce
		if Traffic and nextS < H + 18 and nextS > H - 1 then
			local ns, ew = Traffic.phase(Traffic.now())
			local light = if alongX then ew else ns
			if light ~= "G" then
				target = math.max(0, (nextS - H - 2) * 0.8)
			end
		end
		-- en medio del cruce: elegir el nuevo sentido
		if nextS < 3 and c.autoK ~= nextK * 100 + (if alongX then 1 else 0) then
			c.autoK = nextK * 100 + (if alongX then 1 else 0)
			local opts = {}
			for _, o in { d, right, -right } do
				local q = p + o * (C.BLOCK + C.ROAD)
				if math.abs(q.X) < half and math.abs(q.Z) < half then
					table.insert(opts, o)
				end
			end
			if #opts > 0 then
				local goal = driver:GetAttribute("MisionPos")
				local pick = opts[1]
				if typeof(goal) == "Vector3" then
					local best = math.huge
					for _, o in opts do
						local dd = (p + o * (C.BLOCK + C.ROAD) - goal).Magnitude
						if dd < best then
							best, pick = dd, o
						end
					end
				else
					local r = math.random()
					pick = if r < 0.55 and table.find(opts, d) then d else opts[math.random(#opts)]
				end
				if pick ~= d then
					c.autoDir = pick
					target = math.min(target, 22 / Config.KMH * 1.1)
				end
			end
		end
	else
		-- autovía / carretera: mantiene rumbo
		c.autoDir = nil
		aim = p + lk * 20
	end
	local to = aim - p
	to = Vector3.new(to.X, 0, to.Z)
	local st = 0
	if to.Magnitude > 0.1 then
		local r = lk:Cross(Vector3.yAxis)
		st = math.clamp(to.Unit:Dot(r) * 2.4, -1, 1)
	end
	local th = math.clamp((target - c.speed) * 0.2, -1, 1)
	local _ = dt
	return th, st
end

return Auto
