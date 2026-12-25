--!strict
-- Bahía Sol · conducción real: luces (posición, cruce, carretera), intermitentes, warning, luz de freno y marcha atrás,
-- sistemas ADAS de serie en TODOS los coches y normas de la DGT con carné por puntos.
-- ADAS (como exige la UE desde 2024): ISA limitador inteligente de velocidad, AEB frenada de emergencia,
-- LKA mantenimiento de carril + aviso de salida de carril, ACC control de crucero adaptativo, BSM ángulo muerto,
-- sensores de aparcamiento, DDAW detector de fatiga, eCall llamada automática al 112, ESS luces de freno de emergencia,
-- ABS y ESP.
-- La información va al cuadro de mandos del jugador como atributos del asiento (el HUD los lee).
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local B = require(script.Parent:WaitForChild("Build"))
local rgb = B.rgb

local Drive = {}
Drive.fine = nil :: ((Player, number, number, string) -> ())?
Drive.ecall = nil :: ((Player) -> ())?
Drive.others = nil :: (() -> { Vector3 })?
Drive.isNight = function(): boolean
	local t = game:GetService("Lighting").ClockTime
	return t < 7 or t > 19.5
end

local ROAD_KINDS = { moped = true, pickup = true, van = true, tractor = true, car = true, police = true, taxi = true, guardia = true, ambulance = true, swat = true, truck = true, fire = true, bus = true, moto = true }
Drive.ROAD_KINDS = ROAD_KINDS
local G = Config.GROUND
local C = Config.CITY
local SPAN = C.NB * C.BLOCK + (C.NB + 1) * C.ROAD
local function roadCenter(i: number): number
	return -SPAN / 2 + C.ROAD / 2 + i * (C.BLOCK + C.ROAD)
end
local SCHOOL = Vector3.new(-SPAN / 2 + C.ROAD + 1 * (C.BLOCK + C.ROAD) + C.BLOCK / 2, 0, -SPAN / 2 + C.ROAD + 4 * (C.BLOCK + C.ROAD) + C.BLOCK / 2)

-- límite de velocidad (km/h) y nombre de la vía donde estás
-- tramos de autovía / autopista registrados al construirlos: {a, b, límite, nombre}
Drive.zones = {} :: { { a: Vector3, b: Vector3, limit: number, name: string } }
local function zoneAt(p: Vector3): (number?, string?)
	for _, z in Drive.zones do
		local ab = Vector3.new(z.b.X - z.a.X, 0, z.b.Z - z.a.Z)
		local ap = Vector3.new(p.X - z.a.X, 0, p.Z - z.a.Z)
		local t = math.clamp(ap:Dot(ab) / ab:Dot(ab), 0, 1)
		if (ap - ab * t).Magnitude < 26 then
			return z.limit, z.name
		end
	end
	return nil, nil
end

function Drive.limitAt(p: Vector3): (number, string)
	local L = Config.LIMITS
	local r = Config.RACE
	if math.abs(p.X - r.X) < 150 and math.abs(p.Z - r.Z) < 75 then
		return L.race, "Circuito"
	end
	if Vector3.new(p.X - SCHOOL.X, 0, p.Z - SCHOOL.Z).Magnitude < 90 then
		return L.school, "Zona escolar"
	end
	if math.abs(p.X) < SPAN / 2 + 4 and math.abs(p.Z) < SPAN / 2 + 4 then
		return L.city, "Ciudad"
	end
	local zl, zn = zoneAt(p)
	if zl and zn then
		return zl, zn
	end
	if p.Y > G + 9 then
		return L.motorway, "Autovía"
	end
	return L.island, "Carretera"
end

-- cuadro de sanciones por velocidad de la DGT: {exceso desde, multa, puntos} según el límite de la vía
local SPEED_TABLE = {
	[30] = { { 31, 100, 0 }, { 51, 300, 2 }, { 61, 400, 4 }, { 71, 500, 6 }, { 81, 600, 6 } },
	[50] = { { 51, 100, 0 }, { 71, 300, 2 }, { 81, 400, 4 }, { 91, 500, 6 }, { 101, 600, 6 } },
	[80] = { { 81, 100, 0 }, { 111, 300, 2 }, { 131, 400, 4 }, { 141, 500, 6 }, { 151, 600, 6 } },
	[100] = { { 101, 100, 0 }, { 131, 300, 2 }, { 151, 400, 4 }, { 161, 500, 6 }, { 171, 600, 6 } },
	[90] = { { 91, 100, 0 }, { 121, 300, 2 }, { 141, 400, 4 }, { 151, 500, 6 }, { 161, 600, 6 } },
	[120] = { { 121, 100, 0 }, { 151, 300, 2 }, { 171, 400, 4 }, { 181, 500, 6 }, { 191, 600, 6 } },
}
function Drive.speedFine(kmh: number, limit: number): (number, number)
	local t = SPEED_TABLE[limit]
	if not t then
		return 0, 0
	end
	local f, pts = 0, 0
	for _, row in t do
		-- los radares aplican un margen de 5 km/h
		if kmh >= row[1] + 5 then
			f, pts = row[2], row[3]
		end
	end
	return f, pts
end
-- permiso que hace falta para cada vehículo
Drive.PERMIT = { moped = "AM", pickup = "B", van = "B", car = "B", police = "B", taxi = "B", guardia = "B", ambulance = "B", swat = "B", tractor = "B", moto = "A", truck = "C", fire = "C", bus = "D", plane = "P", heli = "P" }
-- permisos que tiene el jugador ("AM", "A", "B", "C", "D", "P"); se guardan juntos en un texto, p. ej. "AMBC"
function Drive.permits(plr: Player): { [string]: boolean }
	local set = {}
	local p = plr:GetAttribute("Permisos")
	if typeof(p) ~= "string" then
		return set
	end
	if string.find(p, "AM", 1, true) then
		set.AM = true
		p = string.gsub(p, "AM", "")
	end
	for ch in string.gmatch(p, "%u") do
		set[ch] = true
	end
	return set
end
function Drive.hasPermit(plr: Player, kind: string): boolean
	local need = Drive.PERMIT[kind]
	if not need or plr:GetAttribute("Admin") then
		return true
	end
	local set = Drive.permits(plr)
	-- el ciclomotor (AM) también se puede llevar con el A o el B, como en la DGT
	if need == "AM" then
		return set.AM or set.A or set.B or false
	end
	return set[need] == true
end
-- nombre oficial de cada vehículo y el permiso que pide
Drive.TIPO = {
	car = "🚗 Turismo",
	taxi = "🚕 Taxi (turismo)",
	pickup = "🛻 Pickup (turismo)",
	van = "🚐 Furgoneta adaptada",
	police = "🚓 Coche patrulla de Policía",
	guardia = "🚔 Patrulla de la Guardia Civil",
	ambulance = "🚑 Ambulancia",
	swat = "🚐 Furgón de operaciones especiales",
	moto = "🏍️ Motocicleta",
	moped = "🛵 Ciclomotor (máx. 45 km/h)",
	truck = "🚚 Camión",
	fire = "🚒 Camión de bomberos",
	bus = "🚌 Autobús",
	tractor = "🚜 Tractor agrícola",
	plane = "✈️ Avión",
	heli = "🚁 Helicóptero",
	boat = "🚤 Lancha",
	bike = "🚲 Bicicleta",
	scooter = "🛴 Patinete eléctrico (VMP)",
}
function Drive.label(kind: string): string
	local need = Drive.PERMIT[kind]
	return (Drive.TIPO[kind] or kind) .. " · " .. (if need then "permiso " .. need else "no necesita permiso")
end

-- piezas de luz en las esquinas del vehículo
function Drive.equip(v: any)
	if not ROAD_KINDS[v.kind] then
		return
	end
	local ch: BasePart = v.chassis
	local sx, sz = v.spec.size.X / 2, v.spec.size.Z / 2
	local yL = if (v.kind == "moto" or v.kind == "moped") then 1.6 else 1.4
	local function lamp(x: number, z: number, w: number, col: Color3): Part
		local p = B.part(v.model, Vector3.new(w, 0.45, 0.25), ch.CFrame * CFrame.new(x, yL, z), col, Enum.Material.Neon, false)
		p.Massless = true
		p.CanCollide = false
		p.CanQuery = false
		p.Transparency = 0.8
		B.weld(ch, p)
		return p
	end
	local dl = { front = {}, rear = {}, indL = {}, indR = {}, rev = {}, spots = {} }
	local xs = if (v.kind == "moto" or v.kind == "moped") then { 0 } else { -sx + 0.9, sx - 0.9 }
	for _, x in xs do
		local f = lamp(x, -sz - 0.35, 1.1, rgb(255, 250, 225))
		table.insert(dl.front, f)
		local sp = Instance.new("SpotLight")
		sp.Face = Enum.NormalId.Front
		sp.Angle = 55
		sp.Range = 60
		sp.Brightness = 3
		sp.Enabled = false
		sp.Parent = f
		table.insert(dl.spots, sp)
		table.insert(dl.rear, lamp(x, sz + 0.35, 1.1, rgb(255, 20, 20)))
	end
	table.insert(dl.rev, lamp(0, sz + 0.36, 0.7, rgb(255, 255, 255)))
	local ix = if (v.kind == "moto" or v.kind == "moped") then 0.8 else sx - 0.1
	for _, z in { -sz - 0.3, sz + 0.3 } do
		table.insert(dl.indL, lamp(-ix, z, 0.5, rgb(255, 150, 0)))
		table.insert(dl.indR, lamp(ix, z, 0.5, rgb(255, 150, 0)))
	end
	v.dl = dl
	v.lightMode = 0
	v.ind = 0
	v.cruise = 0
	v.adas = { ISA = true, AEB = true, LKA = true, ACC = true, BSM = true, PARK = true, DDAW = true, ECALL = true, ABS = true, ESP = true }
	v.driveT = 0
	v.stopT = 0
	v.fineCD = 0
	v.lightWarn = 0
	v.lastReal = 0
	v.turnAcc = 0
	v.turnT = 0
	v.belt = false
	v.beltT = 0
	v.tailT = 0
	v.wrongT = 0
	v.phoneT = 0
end

-- órdenes del jugador desde el cuadro de mandos
function Drive.command(v: any, what: string, arg: any)
	if not v.dl then
		return
	end
	if what == "light" then
		v.lightMode = (v.lightMode + 1) % 4
	elseif what == "indL" then
		v.ind = if v.ind == -1 then 0 else -1
	elseif what == "indR" then
		v.ind = if v.ind == 1 then 0 else 1
	elseif what == "hazard" then
		v.ind = if v.ind == 2 then 0 else 2
	elseif what == "belt" then
		v.belt = not v.belt
	elseif what == "auto" then
		-- piloto automático: sigue el carril, para en los semáforos y gira en los cruces (o hacia tu destino)
		v.auto = not v.auto
		v.autoDir = nil
	elseif what == "cruise" then
		v.cruise = if v.cruise > 0 or math.abs(v.speed) < 15 then 0 else v.speed
	elseif what == "adas" and typeof(arg) == "string" and v.adas[arg] ~= nil then
		-- de serie y obligatorios: solo se pueden apagar ISA, LKA y los sensores (como en un coche real)
		if arg == "ISA" or arg == "LKA" or arg == "PARK" or arg == "ACC" then
			v.adas[arg] = not v.adas[arg]
		end
	end
end

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude

local function obstacle(v: any, origin: Vector3, dir: Vector3, len: number): number?
	local hit = workspace:Raycast(origin, dir * len, params)
	if hit and hit.Normal.Y < 0.6 then
		return hit.Distance
	end
	return nil
end

-- se llama en cada fotograma desde Cars.update: devuelve acelerador y volante corregidos por los ADAS
function Drive.step(v: any, dt: number, thr: number, steer: number, driver: Player?, T: number): (number, number)
	if not v.dl then
		return thr, steer
	end
	local seat: VehicleSeat = v.seat
	local ch: BasePart = v.chassis
	local cf = ch.CFrame
	local pos = cf.Position
	local yaw = v.yaw
	local look = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
	local right = Vector3.new(math.cos(yaw), 0, -math.sin(yaw))
	local sz = v.spec.size.Z / 2
	local kmh = math.abs(v.speed) * Config.KMH
	params.FilterDescendantsInstances = { v.model, seat.Occupant and seat.Occupant.Parent or v.model }
	local limit, road = Drive.limitAt(pos)
	-- límites genéricos por tipo de vehículo (DGT): camiones 90 y autobuses 100 en autopista/autovía, 80 en carretera
	if limit >= 120 and (v.kind == "truck" or v.kind == "fire" or v.kind == "tractor") then
		limit = 90
	elseif limit >= 120 and v.kind == "bus" then
		limit = 100
	elseif limit == 90 and (v.kind == "truck" or v.kind == "bus") then
		limit = 80
	end
	local emergency = v.siren == true
	local warn = ""
	local aeb = false
	if driver then
		-- ACC: control de crucero adaptativo (mantiene la velocidad y la distancia con el de delante)
		if v.cruise > 0 then
			if thr < 0 then
				v.cruise = 0
			elseif v.adas.ACC then
				local target = v.cruise
				local d = obstacle(v, pos + look * (sz + 0.5) + Vector3.new(0, 1, 0), look, 60)
				if d then
					target = math.min(target, math.max(0, (d - 8) * 1.2))
				end
				thr = math.clamp((target - v.speed) / 10, -1, 1)
			end
		end
		-- ISA: limitador inteligente (no te deja pasar del límite de la vía salvo con sirena)
		if v.adas.ISA and limit < 900 and not emergency and kmh > limit + 1 and thr > 0 then
			thr = 0
			warn = "ISA"
		end
		-- AEB: frenada automática si hay un obstáculo delante y no frenas
		if v.speed > 8 then
			local len = v.speed * 0.9 + 8
			local d = obstacle(v, pos + look * (sz + 0.5) + Vector3.new(0, 1, 0), look, len)
			if d and d < v.speed * 0.45 + 5 and v.adas.AEB then
				aeb = true
				thr = -1
				v.speed = math.max(0, v.speed - 70 * dt)
				warn = "AEB"
			end
		end
		-- ESP: menos giro a gran velocidad para no derrapar
		if v.adas.ESP then
			steer *= math.clamp(1.15 - math.abs(v.speed) / 220, 0.45, 1)
		end
		-- LKA: mantiene el coche en el centro del carril en la ciudad si no tocas el volante ni pones intermitente
		local inCity = math.abs(pos.X) < SPAN / 2 and math.abs(pos.Z) < SPAN / 2
		if inCity and v.speed > 18 and math.abs(steer) < 0.05 and v.ind == 0 and (v.kind ~= "moto" and v.kind ~= "moped") then
			local alongZ = math.abs(look.Z) > 0.94
			local alongX = math.abs(look.X) > 0.94
			local best, lat = 99, 0
			for i = 0, C.NB do
				local rc = roadCenter(i)
				if alongZ and math.abs(pos.X - rc) < C.ROAD / 2 then
					for _, o in { -15, -9, -3, 3, 9, 15 } do
						local dd = rc + o - pos.X
						if math.abs(dd) < math.abs(best) then
							best = dd
						end
					end
					lat = best * right.X
				elseif alongX and math.abs(pos.Z - rc) < C.ROAD / 2 then
					for _, o in { -15, -9, -3, 3, 9, 15 } do
						local dd = rc + o - pos.Z
						if math.abs(dd) < math.abs(best) then
							best = dd
						end
					end
					lat = best * right.Z
				end
			end
			if best ~= 99 then
				if math.abs(best) > 2.2 and v.adas.LKA then
					warn = if warn == "" then "LKA" else warn
				end
				if v.adas.LKA then
					steer = math.clamp(lat * 0.12, -0.3, 0.3)
				end
			end
		end
		-- lado de la calzada: se circula por la derecha
		v.wrongSide = false
		if inCity then
			for i = 0, C.NB do
				local rc = roadCenter(i)
				if math.abs(look.Z) > 0.94 and math.abs(pos.X - rc) < C.ROAD / 2 and math.abs(pos.Z) < SPAN / 2 - C.ROAD then
					local onCross = false
					for k = 0, C.NB do
						if math.abs(pos.Z - roadCenter(k)) < C.ROAD / 2 + 2 then
							onCross = true
						end
					end
					if not onCross and (pos.X - rc) * right.X < -1.5 then
						v.wrongSide = true
					end
				elseif math.abs(look.X) > 0.94 and math.abs(pos.Z - rc) < C.ROAD / 2 then
					local onCross = false
					for k = 0, C.NB do
						if math.abs(pos.X - roadCenter(k)) < C.ROAD / 2 + 2 then
							onCross = true
						end
					end
					if not onCross and (pos.Z - rc) * right.Z < -1.5 then
						v.wrongSide = true
					end
				end
			end
		end
		-- BSM: vehículos en el ángulo muerto (detrás y a los lados)
		local bsm = 0
		if Drive.others and v.adas.BSM and v.speed > 5 then
			for _, p in Drive.others() do
				local rel = p - pos
				local fwd = rel:Dot(look)
				local side = rel:Dot(right)
				if fwd < 2 and fwd > -sz - 16 and math.abs(side) > 3 and math.abs(side) < 11 and math.abs(rel.Y) < 6 then
					bsm = if side < 0 then -1 else 1
				end
			end
		end
		seat:SetAttribute("BSM", bsm)
		-- sensores de aparcamiento delante y detrás
		local park = -1
		if v.adas.PARK and math.abs(v.speed) < 10 then
			local dir = if v.speed < -0.5 or thr < 0 then -look else look
			local d = obstacle(v, pos + dir * (sz + 0.3) + Vector3.new(0, 0.5, 0), dir, 10)
			park = if d then math.floor(d * 10) / 10 else -1
		end
		seat:SetAttribute("Park", park)
		-- DDAW: aviso de fatiga tras 15 minutos seguidos conduciendo
		if math.abs(v.speed) > 3 then
			v.driveT += dt
			v.stopT = 0
		else
			v.stopT += dt
			if v.stopT > 30 then
				v.driveT = 0
			end
		end
		seat:SetAttribute("Fatigue", v.adas.DDAW and v.driveT > 900)
		-- eCall: si chocas fuerte, llamada automática al 112
		local vel = ch.AssemblyLinearVelocity
		local real = Vector3.new(vel.X, 0, vel.Z).Magnitude
		if v.lastReal - real > 45 and v.adas.ECALL and Drive.ecall then
			Drive.ecall(driver)
			warn = "ECALL"
		end
		v.lastReal = real
		-- NORMAS DE LA DGT: radar de velocidad, luces de noche, intermitente al girar
		v.fineCD -= dt
		if limit < 900 and not emergency and v.fineCD <= 0 and Drive.fine then
			local f, pts = Drive.speedFine(kmh, limit)
			if f > 0 then
				Drive.fine(driver, f, pts, string.format("📸 Radar: %d km/h en vía limitada a %d (%s)", kmh, limit, road))
				v.fineCD = 20
			end
		end
		-- cinturón de seguridad (tecla B): 200 € y 4 puntos
		if not v.belt and math.abs(v.speed) > 8 then
			v.beltT += dt
			if v.beltT > 12 and Drive.fine then
				Drive.fine(driver, 200, 4, "No llevar puesto el cinturón de seguridad (pulsa B)")
				v.beltT = -60
			end
		end
		seat:SetAttribute("Belt", v.belt)
		-- móvil en la mano conduciendo: 200 € y 6 puntos
		if driver:GetAttribute("PhoneOpen") and math.abs(v.speed) > 5 then
			v.phoneT += dt
			if v.phoneT > 3 and Drive.fine then
				Drive.fine(driver, 200, 6, "Usar el teléfono móvil mientras conduces")
				v.phoneT = -60
			end
		else
			v.phoneT = math.min(v.phoneT, 0) + 0
		end
		-- distancia de seguridad (al menos 2 segundos): 200 € y 4 puntos
		if kmh > 45 then
			local d = obstacle(v, pos + look * (sz + 0.5) + Vector3.new(0, 1, 0), look, v.speed * 1.2)
			if d and d < v.speed * 0.8 then
				v.tailT += dt
				if v.tailT > 4 and Drive.fine then
					Drive.fine(driver, 200, 4, "No mantener la distancia de seguridad")
					v.tailT = -40
				end
			else
				v.tailT = math.min(v.tailT, 0)
			end
		end
		-- circular en sentido contrario (por el lado izquierdo de la calzada): 500 € y 6 puntos
		if (v.wrongSide or false) and v.speed > 10 and (v.kind ~= "moto" and v.kind ~= "moped") then
			v.wrongT += dt
			if v.wrongT > 3 and Drive.fine then
				Drive.fine(driver, 500, 6, "Circular en sentido contrario")
				v.wrongT = -40
			end
		else
			v.wrongT = math.min(v.wrongT, 0)
		end
		if Drive.isNight() and v.lightMode < 2 and v.speed > 10 then
			v.lightWarn += dt
			if v.lightWarn > 25 and Drive.fine then
				Drive.fine(driver, 200, 0, "Circular de noche sin el alumbrado obligatorio (pulsa L)")
				v.lightWarn = -60
			end
		else
			v.lightWarn = math.max(0, v.lightWarn)
		end
		-- giro de más de 70º en un cruce sin poner el intermitente
		v.turnAcc += math.abs(steer) * v.spec.turn * dt * math.clamp(v.speed / 25, 0, 1)
		v.turnT += dt
		if v.ind ~= 0 then
			v.turnAcc = 0
			v.indUsedT = T
		end
		if v.turnT > 4 then
			if v.turnAcc > 1.2 and inCity and T - (v.indUsedT or -99) > 6 and Drive.fine and v.fineCD <= 0 then
				Drive.fine(driver, 80, 0, "Girar sin señalizar la maniobra con el intermitente (Q / E)")
				v.fineCD = 10
			end
			v.turnAcc = 0
			v.turnT = 0
		end
		-- el intermitente se quita solo al terminar el giro
		if (v.ind == -1 and steer < -0.3) or (v.ind == 1 and steer > 0.3) then
			v.indTurning = true
		elseif v.indTurning and math.abs(steer) < 0.05 then
			v.indTurning = false
			v.ind = 0
		end
	else
		seat:SetAttribute("BSM", 0)
		seat:SetAttribute("Park", -1)
		v.cruise = 0
		v.belt = false
	end
	-- luces
	local dl = v.dl
	local braking = (thr < 0 and v.speed > 1) or aeb
	local blink = math.floor(T * 3) % 2 == 0
	-- ESS: freno de emergencia a más de 60 km/h hace parpadear las luces de freno
	local ess = (aeb or (thr < -0.9 and kmh > 60)) and blink
	for _, p in dl.front do
		p.Transparency = if v.lightMode >= 1 then (if v.lightMode >= 2 then 0 else 0.45) else 0.8
	end
	for _, p in dl.rear do
		p.Transparency = if braking and not (aeb or thr < -0.9 and kmh > 60) then 0 elseif ess then 0 elseif v.lightMode >= 1 then 0.4 else 0.8
	end
	for _, s in dl.spots do
		s.Enabled = v.lightMode >= 2
		s.Range = if v.lightMode == 3 then 120 else 60
		s.Angle = if v.lightMode == 3 then 35 else 60
	end
	for _, p in dl.rev do
		p.Transparency = if v.speed < -0.5 then 0 else 0.85
	end
	local l = (v.ind == -1 or v.ind == 2) and blink
	local r = (v.ind == 1 or v.ind == 2) and blink
	for _, p in dl.indL do
		p.Transparency = if l then 0 else 0.8
	end
	for _, p in dl.indR do
		p.Transparency = if r then 0 else 0.8
	end
	-- cuadro de mandos
	seat:SetAttribute("Lights", v.lightMode)
	seat:SetAttribute("Ind", v.ind)
	seat:SetAttribute("Cruise", if v.cruise > 0 then math.floor(v.cruise * Config.KMH) else 0)
	seat:SetAttribute("Limit", if limit < 900 then limit else 0)
	seat:SetAttribute("Road", road)
	seat:SetAttribute("Auto", v.auto == true)
	seat:SetAttribute("Warn", warn)
	local on = {}
	for k, val in v.adas do
		if val then
			table.insert(on, k)
		end
	end
	table.sort(on)
	seat:SetAttribute("ADAS", table.concat(on, " "))
	return thr, steer
end

return Drive
