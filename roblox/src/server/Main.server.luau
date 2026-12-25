--!strict
-- Bahía Sol para Roblox · arranque del servidor
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))

local World = require(script.Parent:WaitForChild("World"))
local Rail = require(script.Parent:WaitForChild("Rail"))
local Cars = require(script.Parent:WaitForChild("Cars"))
local Traffic = require(script.Parent:WaitForChild("Traffic"))
local Jobs = require(script.Parent:WaitForChild("Jobs"))
local Islands = require(script.Parent:WaitForChild("Islands"))
local Places = require(script.Parent:WaitForChild("Places"))
local Country = require(script.Parent:WaitForChild("Country"))
local Exam = require(script.Parent:WaitForChild("Exam"))
local Shop = require(script.Parent:WaitForChild("Shop"))
local Town = require(script.Parent:WaitForChild("Town"))
local Police = require(script.Parent:WaitForChild("Police"))
local Custom = require(script.Parent:WaitForChild("Custom"))
local Drive = require(script.Parent:WaitForChild("Drive"))
local Xmas = require(script.Parent:WaitForChild("Xmas"))
local Auto = require(script.Parent:WaitForChild("Auto"))
local B = require(script.Parent:WaitForChild("Build"))

math.randomseed(2024)
World.build()
Islands.build(World)
Places.build(World)
Town.build(World)
Country.build(World, Islands)
Islands.startTraffic()
Exam.build(World)
Rail.build()
Cars.build(World.spots.vehicles)
Jobs.build()
Police.build(World)
Police.arrest = Jobs.npcArrest
Shop.build()
World.say = Jobs.say
-- tus edificios reales (ServerStorage/EdificiosReales) sustituyen a las fachadas generadas
Custom.buildings()
-- piloto automático
Auto.init(World, Traffic)
Auto.say = Jobs.say
Cars.autopilot = Auto.step
-- Navidad, Nochevieja y Reyes
Xmas.say = Jobs.say
Xmas.pay = Jobs.pay
Xmas.build(World, Islands)
Jobs.access = Shop.access

-- viaje rápido: junta todos los destinos
for k, v in Places.travel do
	Islands.travel[k] = v
end
for k, v in Town.travel do
	Islands.travel[k] = v
end
for k, v in Country.travel do
	Islands.travel[k] = v
end
Islands.travel["Jefatura de Tráfico"] = Exam.travel
do
	local names = {}
	for n in Islands.travel do
		table.insert(names, n)
	end
	table.sort(names)
	local tl = RS:FindFirstChild("TravelList") :: StringValue?
	if tl then
		tl.Value = table.concat(names, "|")
	end
end

-- noticias para la tele y la radio en directo
local headlines = { "Bienvenidos a TV Bahía Sol, en directo", "El tráfico es fluido en las autovías A-1, A-2, A-3 y A-4", "Los trenes L1 a L4 circulan con normalidad", "Recuerda: el cinturón y el móvil, ¡nada de distracciones al volante!" }
local newsV = Instance.new("StringValue")
newsV.Name = "News"
newsV.Value = headlines[1]
newsV.Parent = RS
local function news(t: string)
	if headlines[#headlines] == t then
		return
	end
	table.insert(headlines, t)
	if #headlines > 10 then
		table.remove(headlines, 1)
	end
	newsV.Value = t
end
Jobs.onNews = news

-- multas de la DGT: dinero y puntos del permiso (en el examen práctico cuentan como faltas)
local function fine(plr: Player, amount: number, pts: number, why: string)
	if Exam.fault(plr, why, pts) then
		return
	end
	Jobs.pay(plr, -amount)
	local lic = plr:GetAttribute("Licencia") or 12
	local left = math.max(0, lic - pts)
	if pts > 0 then
		plr:SetAttribute("Licencia", left)
	end
	plr:SetAttribute("LastFine", os.clock())
	Jobs.say(plr, "🚓 DENUNCIA DGT: " .. why .. ". Multa $" .. amount .. (if pts > 0 then " y −" .. pts .. " puntos (te quedan " .. left .. ")" else ""))
	if pts > 0 and left == 0 then
		Jobs.say(plr, "🚫 Has perdido todos los puntos: permiso retirado. Haz el curso en la Jefatura de Tráfico y aprueba el teórico")
		news("Un conductor pierde todos los puntos del carné en Bahía Sol")
	end
end
Drive.fine = fine
Town.fine = fine
Drive.ecall = function(plr)
	Jobs.emergency(plr, "ambulancia")
	Jobs.say(plr, "🆘 eCall: tu coche ha avisado al 112 por el accidente")
	news("Accidente de tráfico en Bahía Sol: el eCall avisa a emergencias")
end
Drive.others = function()
	local out = {}
	for _, v in Cars.list do
		table.insert(out, v.chassis.CFrame.Position)
	end
	return out
end
Traffic.onRedLight = function(plr)
	fine(plr, 200, 4, "Saltarse un semáforo en rojo")
end
Traffic.trainPositions = Rail.positions
-- robos de vehículos: el coche de otro jugador, uno aparcado de un vecino o uno oficial sin ser de ese cuerpo
local OFFICIAL = { police = "Policía", guardia = "Guardia Civil", swat = "SWAT", ambulance = "Médicos", fire = "Bomberos" }
Cars.onDrive = function(plr: Player, v: any)
	if v.school or plr:GetAttribute("Admin") then
		return
	end
	local team = plr.Team and plr.Team.Name or ""
	if v.owner and v.owner ~= plr then
		Jobs.addStar(plr, 2, "Robo del vehículo de " .. v.owner.DisplayName)
		Jobs.say(v.owner, "🚨 ¡" .. plr.DisplayName .. " te ha robado el vehículo! La policía ya le persigue")
		news("Roban un vehículo en Bahía Sol: la policía persigue al ladrón")
	elseif v.neighbor then
		Jobs.addStar(plr, 2, "Robo de un vehículo aparcado")
		news("Roban un vehículo aparcado en Bahía Sol: la policía persigue al ladrón")
	elseif OFFICIAL[v.kind] and team ~= OFFICIAL[v.kind] and not (v.kind == "police" and Jobs.isCop(plr)) then
		Jobs.addStar(plr, 3, "Robo de un vehículo oficial")
		news("Roban un vehículo oficial en Bahía Sol")
	end
end
Traffic.onHitPedestrian = function(plr)
	Jobs.addStar(plr, 1, "Has atropellado a un peatón")
end
Cars.onCabin = function(plr, flying, cd)
	if not (plr.Team and plr.Team.Name == "Azafatos") then
		Jobs.say(plr, "Hazte azafato/a en el quiosco rosa del aeropuerto para atender a bordo")
		return cd
	end
	if not flying then
		Jobs.say(plr, "Todavía no hay piloto: espera a que alguien pilote el avión")
		return cd
	end
	if os.clock() < cd then
		return cd
	end
	Jobs.pay(plr, 20)
	Jobs.say(plr, "🧳 Has servido bebidas y aperitivos a bordo. +$20")
	return os.clock() + 20
end
Traffic.build()

-- dinero de cada jugador
local function setup(plr: Player)
	if plr:FindFirstChild("leaderstats") then
		return
	end
	-- las personas van en su propio grupo de colisión: los coches no las lanzan por los aires
	local function group(ch: Model)
		for _, d in ch:GetDescendants() do
			if d:IsA("BasePart") then
				d.CollisionGroup = "Personaje"
			end
		end
		ch.DescendantAdded:Connect(function(d)
			if d:IsA("BasePart") then
				d.CollisionGroup = "Personaje"
			end
		end)
	end
	plr.CharacterAdded:Connect(group)
	if plr.Character then
		group(plr.Character)
	end
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	ls.Parent = plr
	local m = Instance.new("IntValue")
	m.Name = "Dinero"
	m.Value = 100
	m.Parent = ls
	-- administrador: el creador del juego (o quien esté en Config.ADMINS). Conduce sin carnet y ve las respuestas del teórico
	local admin = table.find(Config.ADMINS, plr.UserId) ~= nil
	pcall(function()
		if game:GetService("RunService"):IsStudio() then
			admin = true
		elseif game.CreatorType == Enum.CreatorType.User then
			admin = admin or plr.UserId == game.CreatorId
		else
			admin = admin or plr:GetRankInGroup(game.CreatorId) >= 255
		end
	end)
	if admin then
		plr:SetAttribute("Admin", true)
	end
	Jobs.setup(plr)
	Shop.load(plr)
end
Players.PlayerAdded:Connect(setup)
for _, plr in Players:GetPlayers() do
	task.spawn(setup, plr)
end

-- teléfono: llamadas al 112 y mensajes entre jugadores
local phone = Instance.new("RemoteEvent")
phone.Name = "Phone"
phone.Parent = RS
local lastMsg = {} :: { [Player]: number }
phone.OnServerEvent:Connect(function(plr: Player, what: string, a: any, b: any)
	if what == "open" then
		plr:SetAttribute("PhoneOpen", a == true)
	elseif what == "112" and typeof(a) == "string" then
		Jobs.emergency(plr, a)
	elseif what == "msg" and typeof(a) == "string" and typeof(b) == "string" then
		if (lastMsg[plr] or 0) > os.clock() then
			return
		end
		lastMsg[plr] = os.clock() + 1.5
		local to = Players:FindFirstChild(a)
		if to and to:IsA("Player") then
			local ok, filtered = pcall(function()
				local r = game:GetService("TextService"):FilterStringAsync(string.sub(b, 1, 200), plr.UserId)
				return r:GetChatForUserAsync(to.UserId)
			end)
			if ok then
				phone:FireClient(to, "msg", plr.DisplayName, filtered)
				phone:FireClient(plr, "sent", to.DisplayName, filtered)
			end
		end
	end
end)

-- el tiempo: sol, nubes, lluvia y tormenta (el jugador ve la lluvia y oye los truenos)
local atm = Instance.new("Atmosphere")
atm.Density = 0.25
atm.Parent = Lighting
local clouds = Instance.new("Clouds")
clouds.Cover = 0.4
clouds.Parent = workspace.Terrain
local WEATHERS = { { "Soleado", 0.25, 0.3, 0 }, { "Nublado", 0.35, 0.75, 0 }, { "Lluvia", 0.45, 0.9, 1 }, { "Tormenta", 0.55, 1, 2 }, { "Soleado", 0.25, 0.25, 0 } }
local weatherT, weatherI = 0, 1
RS:SetAttribute("Weather", "Soleado")
local function setWeather(i: number)
	weatherI = i
	local w = WEATHERS[i]
	atm.Density = w[2]
	clouds.Cover = w[3]
	RS:SetAttribute("Weather", w[1])
	if w[4] > 0 then
		news("El tiempo: " .. string.lower(w[1]) .. " en Bahía Sol. Conduce con precaución y aumenta la distancia de seguridad")
	end
end

-- día y noche; las farolas se encienden solas
local wasNight: boolean? = nil
local tvT, tvI, ptsT, drivers = 0, 1, 0, {} :: { { plr: Player, pos: Vector3 } }
RunService.Heartbeat:Connect(function(dt)
	local before = Lighting.ClockTime
	Lighting.ClockTime = (Lighting.ClockTime + dt * 24 / (Config.DAY_MINUTES * 60)) % 24
	-- nuevo día: quien tenga deuda recibe la ayuda diaria, que la paga y le deja $25 en positivo
	if Lighting.ClockTime < before then
		for _, p in Players:GetPlayers() do
			local ls = p:FindFirstChild("leaderstats")
			local m = ls and ls:FindFirstChild("Dinero") :: IntValue?
			if m and m.Value < 0 then
				local debt = -m.Value
				m.Value = 25
				Jobs.say(p, "🌅 Nuevo día: la ayuda diaria cubre tu deuda de $" .. debt .. " y te deja $25")
			end
		end
	end
	local night = Lighting.ClockTime < 6.5 or Lighting.ClockTime > 19.5
	if night ~= wasNight then
		wasNight = night
		for _, l in World.lamps do
			l.Enabled = night
		end
	end
	-- conductores (para circuito, peaje y radar)
	table.clear(drivers)
	for _, v in Cars.list do
		local d = Cars.driverOf(v)
		if d then
			table.insert(drivers, { plr = d, pos = v.chassis.CFrame.Position })
		end
	end
	Rail.update(dt)
	Cars.update(dt)
	Traffic.update(dt)
	Jobs.update(dt)
	Islands.update(dt, drivers, Jobs.say, Jobs.pay)
	Places.update(dt, Cars.input)
	Country.update(dt, drivers)
	Town.update(dt, drivers)
	Police.update(dt)
	Exam.update(dt)
	Shop.update(dt)
	Xmas.update(dt)
	-- cambio de tiempo cada 4 minutos
	weatherT += dt
	if weatherT > 240 then
		weatherT = 0
		setWeather(weatherI % #WEATHERS + 1)
	end
	-- tele en directo: titulares que van rotando
	tvT += dt
	if tvT > 6 then
		tvT = 0
		tvI = tvI % #headlines + 1
		local h = Lighting.ClockTime
		local txt = string.format("🔴 EN DIRECTO %02d:%02d · %s · %s", math.floor(h), math.floor((h % 1) * 60), RS:GetAttribute("Weather") or "", headlines[tvI])
		for _, l in B.screens do
			l.Text = txt
		end
	end
	-- recuperar puntos: +1 cada 10 minutos sin multas (hasta 12)
	ptsT += dt
	if ptsT > 30 then
		ptsT = 0
		for _, p in Players:GetPlayers() do
			local lic = p:GetAttribute("Licencia")
			local last = p:GetAttribute("LastFine") or -1e9
			if typeof(lic) == "number" and lic > 0 and lic < 12 and os.clock() - last > 600 then
				p:SetAttribute("Licencia", lic + 1)
				p:SetAttribute("LastFine", os.clock())
				Jobs.say(p, "🪪 +1 punto en tu permiso por conducir sin multas (" .. (lic + 1) .. ")")
			end
		end
	end
end)
