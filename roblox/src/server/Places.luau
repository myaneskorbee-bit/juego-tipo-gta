--!strict
-- Bahía Sol · sitios donde entrar y trabajar: hotel, escuela, hospital, cuartel (Guardia Civil y SWAT) con helipuerto,
-- concesionario con taller, puerto con lanchas y crucero, y el interior de los portales (telefonillo, conserje, piso).
-- Misiones de taxista y repartidor con destino marcado en pantalla.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local B = require(script.Parent:WaitForChild("Build"))
local Jobs = require(script.Parent:WaitForChild("Jobs"))
local rgb = B.rgb

local Places = {}
local W: any
local folder: Folder
local G = Config.GROUND
local IY = -300 -- los interiores están bajo el mapa
local backTo = {} :: { [Player]: CFrame }
local cds = {} :: { [string]: number }
local missions = {} :: { [Player]: { pos: Vector3, pay: number, text: string } }
Places.ship = nil :: any
Places.travel = {} :: { [string]: CFrame }

local function prompt(parent: BasePart, action: string, object: string, hold: number, dist: number, key: Enum.KeyCode?): ProximityPrompt
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText = action
	pr.ObjectText = object
	pr.HoldDuration = hold
	pr.MaxActivationDistance = dist
	pr.RequiresLineOfSight = false
	if key then
		pr.KeyboardKeyCode = key
	end
	pr.Parent = parent
	return pr
end
local function spot(cf: CFrame): BasePart
	local p = B.part(folder, Vector3.new(1, 1, 1), cf, rgb(255, 255, 255))
	p.Transparency = 1
	p.CanCollide = false
	return p
end
local function teamIs(plr: Player, name: string): boolean
	return plr.Team ~= nil and plr.Team.Name == name
end
-- trabajo con pausa entre cobros (por jugador)
local function work(plr: Player, team: string, id: string, cd: number, pay: number, text: string, hint: string)
	if team ~= "" and not teamIs(plr, team) then
		Jobs.say(plr, hint)
		return
	end
	local k = id .. plr.UserId
	if (cds[k] or 0) > os.clock() then
		Jobs.say(plr, "Espera " .. math.ceil(cds[k] - os.clock()) .. " s")
		return
	end
	cds[k] = os.clock() + cd
	if pay ~= 0 then
		Jobs.pay(plr, pay)
	end
	Jobs.say(plr, text)
end
local function goInside(plr: Player, cf: CFrame, back: CFrame?)
	local ch = plr.Character
	if not ch then
		return
	end
	local h = ch:FindFirstChildOfClass("Humanoid")
	if h and h.SeatPart then
		return
	end
	if back then
		backTo[plr] = back
	end
	ch:PivotTo(cf)
end
local function goOut(plr: Player, default: CFrame)
	local ch = plr.Character
	if ch then
		ch:PivotTo(backTo[plr] or default)
	end
	backTo[plr] = nil
end

-- caja de habitación cerrada (suelo, paredes, techo y luz)
local function room(cx: number, cz: number, w: number, d: number, h: number, wall: Color3, floor: Color3, fmat: Enum.Material)
	local y = IY
	B.part(folder, Vector3.new(w, 1, d), CFrame.new(cx, y - 0.5, cz), floor, fmat)
	B.part(folder, Vector3.new(w, 1, d), CFrame.new(cx, y + h + 0.5, cz), rgb(245, 245, 240), Enum.Material.Plaster)
	B.part(folder, Vector3.new(w, h, 1), CFrame.new(cx, y + h / 2, cz - d / 2), wall, Enum.Material.Plaster)
	B.part(folder, Vector3.new(w, h, 1), CFrame.new(cx, y + h / 2, cz + d / 2), wall, Enum.Material.Plaster)
	B.part(folder, Vector3.new(1, h, d), CFrame.new(cx - w / 2, y + h / 2, cz), wall, Enum.Material.Plaster)
	B.part(folder, Vector3.new(1, h, d), CFrame.new(cx + w / 2, y + h / 2, cz), wall, Enum.Material.Plaster)
	for _, lx in { -w / 4, w / 4 } do
		local l = B.part(folder, Vector3.new(3, 0.3, 3), CFrame.new(cx + lx, y + h - 0.2, cz), rgb(255, 250, 230), Enum.Material.Neon)
		local pl = Instance.new("PointLight")
		pl.Range = 40
		pl.Brightness = 1.4
		pl.Parent = l
	end
end
local function sofa(x: number, z: number, y: number, col: Color3, rot: number)
	local cf = CFrame.new(x, y, z) * CFrame.Angles(0, rot, 0)
	B.part(folder, Vector3.new(8, 1.6, 3), cf * CFrame.new(0, 0.8, 0), col, Enum.Material.Fabric)
	B.part(folder, Vector3.new(8, 2.4, 0.8), cf * CFrame.new(0, 2, 1.2), col, Enum.Material.Fabric)
	for _, sx in { -2.4, 0, 2.4 } do
		local s = Instance.new("Seat")
		s.Anchored = true
		s.Size = Vector3.new(2, 0.4, 2)
		s.CFrame = cf * CFrame.new(sx, 1.7, -0.2) * CFrame.Angles(0, math.pi, 0)
		s.Transparency = 1
		s.Parent = folder
	end
end
local function tv(x: number, z: number, y: number, rot: number, text: string)
	local t = B.part(folder, Vector3.new(7, 4, 0.3), CFrame.new(x, y + 5, z) * CFrame.Angles(0, rot, 0), rgb(10, 10, 12), Enum.Material.SmoothPlastic)
	local g = B.sign(t, Enum.NormalId.Front, text, rgb(200, 16, 46), rgb(255, 255, 255))
	local l = g:FindFirstChildOfClass("TextLabel")
	if l then
		table.insert(B.screens, l)
	end
end
Places.tv = tv
local function bed(x: number, z: number, y: number)
	B.part(folder, Vector3.new(7, 1.6, 9), CFrame.new(x, y + 0.8, z), rgb(110, 80, 60), Enum.Material.Wood)
	B.part(folder, Vector3.new(6.6, 0.8, 8.6), CFrame.new(x, y + 2, z), rgb(250, 250, 250), Enum.Material.Fabric)
	B.part(folder, Vector3.new(5, 0.6, 1.6), CFrame.new(x, y + 2.6, z - 3.4), rgb(200, 220, 240), Enum.Material.Fabric)
	B.part(folder, Vector3.new(7, 4, 0.6), CFrame.new(x, y + 2, z - 4.6), rgb(90, 60, 45), Enum.Material.Wood)
end

-- ---------------- interior de los portales: vestíbulo con conserje, buzones, ascensor y un piso ----------------
local lobbyIn: CFrame
local function buildPortal()
	room(0, 0, 50, 36, 14, rgb(236, 230, 220), rgb(200, 190, 175), Enum.Material.Marble)
	B.part(folder, Vector3.new(12, 3.6, 3), CFrame.new(-12, IY + 1.8, -8), rgb(120, 90, 60), Enum.Material.Wood)
	local mon = B.part(folder, Vector3.new(4, 2.6, 0.3), CFrame.new(-12, IY + 5, -9.4), rgb(15, 15, 15), Enum.Material.SmoothPlastic)
	B.sign(mon, Enum.NormalId.Front, "📹 CÁMARA PORTAL · EN DIRECTO", rgb(15, 30, 20), rgb(90, 255, 120))
	for k = 0, 11 do
		B.part(folder, Vector3.new(2, 1.4, 0.6), CFrame.new(10 + (k % 6) * 2.2, IY + 3 + math.floor(k / 6) * 1.6, -17.3), rgb(150, 120, 70), Enum.Material.Metal)
	end
	local lift = B.part(folder, Vector3.new(8, 11, 0.6), CFrame.new(18, IY + 5.5, 17.6), rgb(170, 175, 182), Enum.Material.DiamondPlate)
	sofa(-14, 10, IY, rgb(60, 90, 140), 0)
	lobbyIn = CFrame.new(0, IY + 3, 12)
	local out = B.part(folder, Vector3.new(8, 10, 0.6), CFrame.new(0, IY + 5, 17.6), rgb(40, 40, 44), Enum.Material.Glass)
	prompt(out, "Salir a la calle", "Portal", 0, 10).Triggered:Connect(function(plr)
		goOut(plr, W.spots.jailExit)
	end)
	local post = B.part(folder, Vector3.new(1, 1, 1), CFrame.new(12, IY + 3, -16), rgb(150, 120, 70))
	post.Transparency = 1
	prompt(post, "Mirar el buzón", "Buzones", 0, 8).Triggered:Connect(function(plr)
		work(plr, "", "buzon", 60, 0, "📬 En tu buzón: publicidad de Pizzería Bahía y una postal de Isla Esmeralda", "")
	end)
	-- piso: salón, cocina, dormitorio y baño
	local px, pz = 120, 0
	room(px, pz, 60, 44, 12, rgb(245, 240, 232), rgb(170, 130, 90), Enum.Material.WoodPlanks)
	B.part(folder, Vector3.new(1, 12, 20), CFrame.new(px, IY + 6, pz - 12), rgb(245, 240, 232), Enum.Material.Plaster)
	sofa(px - 18, pz + 8, IY, rgb(200, 80, 60), 0)
	tv(px - 18, pz - 2, IY, math.pi, "TV BAHÍA SOL · NOTICIAS")
	B.part(folder, Vector3.new(6, 2.4, 4), CFrame.new(px - 18, IY + 1.2, pz + 2), rgb(90, 60, 40), Enum.Material.Wood)
	B.part(folder, Vector3.new(16, 3.6, 3), CFrame.new(px - 18, IY + 1.8, pz - 19.5), rgb(240, 240, 240), Enum.Material.Marble)
	B.part(folder, Vector3.new(3, 7, 3), CFrame.new(px - 8, IY + 3.5, pz - 19.5), rgb(220, 220, 225), Enum.Material.Metal)
	bed(px + 16, pz - 14, IY)
	B.part(folder, Vector3.new(4, 3, 4), CFrame.new(px + 25, IY + 1.5, pz + 17), rgb(250, 250, 250), Enum.Material.Marble)
	local win = B.part(folder, Vector3.new(20, 6, 0.4), CFrame.new(px + 12, IY + 6, pz + 21.4), rgb(140, 200, 240), Enum.Material.Glass)
	win.Transparency = 0.3
	B.sign(win, Enum.NormalId.Back, "🌅 Vistas a la Bahía", rgb(255, 170, 90), rgb(255, 255, 255))
	local flatIn = CFrame.new(px - 22, IY + 3, pz + 14)
	prompt(lift, "Subir a casa (ascensor)", "Ascensor", 0.5, 10).Triggered:Connect(function(plr)
		goInside(plr, flatIn, nil)
	end)
	local fl = B.part(folder, Vector3.new(6, 9, 0.6), CFrame.new(px - 26, IY + 4.5, pz + 21.6), rgb(120, 90, 60), Enum.Material.Wood)
	prompt(fl, "Bajar al portal", "Puerta del piso", 0, 10).Triggered:Connect(function(plr)
		goInside(plr, lobbyIn, nil)
	end)
	local fr = spot(CFrame.new(px - 18, IY + 2, pz - 17))
	prompt(fr, "Coger algo de la nevera", "Cocina", 0, 8).Triggered:Connect(function(plr)
		work(plr, "", "nevera", 30, 0, "🥪 Te has hecho un bocadillo. ¡Qué rico!", "")
	end)
	local bp = spot(CFrame.new(px + 16, IY + 2, pz - 14))
	prompt(bp, "Dormir", "Cama", 1.5, 8).Triggered:Connect(function(plr)
		work(plr, "", "dormir", 120, 0, "😴 Has descansado: se te quita el cansancio al volante", "")
	end)
	-- todos los edificios de la ciudad: telefonillo para entrar
	for _, d in W.doors do
		local pr = prompt(d.tf, "Llamar al telefonillo", "Portal", 0.6, 9)
		pr.Triggered:Connect(function(plr)
			local s = Instance.new("Sound")
			s.SoundId = Config.SOUNDS.chime
			s.Parent = d.tf
			s:Play()
			game:GetService("Debris"):AddItem(s, 3)
			Jobs.say(plr, "🔔 «¿Quién es?» … «¡Sube, sube!» Te abren el portal")
			task.delay(0.8, function()
				goInside(plr, lobbyIn, d.cf)
			end)
		end)
	end
end

-- ---------------- edificios grandes de la ciudad ----------------
local function hotel(x: number, z: number, y: number)
	W.hall(folder, x, z, y, 90, 70, 24, rgb(250, 246, 238), "HOTEL BAHÍA SOL ★★★★", rgb(200, 150, 30), 14)
	-- torre de habitaciones encima
	B.part(folder, Vector3.new(70, 90, 40), CFrame.new(x, y + 24 + 45, z - 12), rgb(250, 246, 238), Enum.Material.Concrete)
	for k = 0, 10 do
		local g = B.part(folder, Vector3.new(70.4, 3, 40.4), CFrame.new(x, y + 30 + k * 8, z - 12), rgb(60, 110, 150), Enum.Material.Glass)
		g.Reflectance = 0.2
	end
	-- recepción, bar, recreativos, gimnasio y piscina cubierta
	B.part(folder, Vector3.new(20, 4, 3), CFrame.new(x - 20, y + 2, z - 20), rgb(150, 110, 60), Enum.Material.Wood)
	local rec = spot(CFrame.new(x - 20, y + 3, z - 17))
	prompt(rec, "Pedir habitación ($50)", "Recepción", 0, 10).Triggered:Connect(function(plr)
		local m = plr:FindFirstChild("leaderstats") and (plr :: any).leaderstats:FindFirstChild("Dinero")
		if m and m.Value >= 50 then
			m.Value -= 50
			Jobs.say(plr, "🛎️ Habitación 1207, con vistas al mar. ¡Disfruta!")
			goInside(plr, CFrame.new(0, IY + 3, 112), CFrame.new(x, y + 3, z + 40))
		else
			Jobs.say(plr, "No tienes $50 para la habitación")
		end
	end)
	prompt(rec, "Atender recepción", "Recepcionista", 1, 10, Enum.KeyCode.R).Triggered:Connect(function(plr)
		work(plr, "Recepcionistas", "recep", 8, 15, "🛎️ Has hecho un check-in. +$15", "Hazte recepcionista en el quiosco del hotel")
	end)
	B.part(folder, Vector3.new(14, 4, 3), CFrame.new(x + 22, y + 2, z - 22), rgb(60, 40, 30), Enum.Material.Wood)
	local bar = spot(CFrame.new(x + 22, y + 3, z - 19))
	prompt(bar, "Tomar un refresco ($5)", "Bar", 0, 8).Triggered:Connect(function(plr)
		local m = (plr :: any).leaderstats and (plr :: any).leaderstats:FindFirstChild("Dinero")
		if m and m.Value >= 5 then
			m.Value -= 5
			Jobs.say(plr, "🥤 ¡Refrescante!")
		end
	end)
	for k = 0, 2 do
		local ar = B.part(folder, Vector3.new(3, 6, 3), CFrame.new(x + 35, y + 3, z - 5 + k * 6), rgb(80, 30, 140), Enum.Material.SmoothPlastic)
		B.sign(ar, Enum.NormalId.Left, "🎰", rgb(80, 30, 140), rgb(255, 220, 0))
		prompt(ar, "Jugar ($5)", "Máquina recreativa", 0.5, 7).Triggered:Connect(function(plr)
			local m = (plr :: any).leaderstats and (plr :: any).leaderstats:FindFirstChild("Dinero")
			if not m or m.Value < 5 then
				return
			end
			m.Value -= 5
			local r = math.random()
			local win = if r < 0.05 then 50 elseif r < 0.3 then 10 else 0
			m.Value += win
			Jobs.say(plr, if win > 0 then "🎉 ¡Premio! +$" .. win else "🎰 Casi… inténtalo otra vez")
		end)
	end
	local pool = B.part(folder, Vector3.new(30, 0.4, 16), CFrame.new(x - 15, y + 0.3, z + 12), rgb(60, 190, 230), Enum.Material.Glass)
	pool.Transparency = 0.15
	for k = 0, 2 do
		local gym = B.part(folder, Vector3.new(3, 3, 6), CFrame.new(x + 18 + k * 6, y + 1.5, z + 18), rgb(40, 40, 44), Enum.Material.Metal)
		prompt(gym, "Entrenar", "Gimnasio", 2, 7).Triggered:Connect(function(plr)
			work(plr, "", "gym", 30, 0, "💪 ¡Buen entrenamiento! Corres un poco más rápido un rato", "")
			local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
			if h then
				h.WalkSpeed = 22
				task.delay(60, function()
					if h.Parent then
						h.WalkSpeed = 16
					end
				end)
			end
		end)
	end
	W.kiosk(folder, x + 38, z + 42, y, "RECEPCIONISTA", rgb(150, 120, 200))
	-- habitación del hotel (interior)
	room(0, 112, 40, 30, 12, rgb(240, 232, 214), rgb(160, 120, 90), Enum.Material.Carpet)
	bed(8, 105, IY)
	sofa(-10, 120, IY, rgb(200, 170, 120), 0)
	tv(-10, 110, IY, math.pi, "🏨 HOTEL BAHÍA SOL · Bienvenido")
	local d = B.part(folder, Vector3.new(6, 9, 0.6), CFrame.new(-14, IY + 4.5, 126.6), rgb(120, 90, 60), Enum.Material.Wood)
	prompt(d, "Bajar a recepción", "Habitación 1207", 0, 10).Triggered:Connect(function(plr)
		goOut(plr, CFrame.new(x, y + 3, z + 40))
	end)
	Places.travel["Hotel"] = CFrame.new(x, y + 3, z + 45)
end

local function school(x: number, z: number, y: number)
	W.hall(folder, x, z - 10, y, 90, 60, 20, rgb(250, 236, 200), "ESCUELA BAHÍA SOL", rgb(230, 93, 4), 12)
	-- dos aulas con pupitres y pizarra
	for _, ax in { -22, 22 } do
		local bd = B.part(folder, Vector3.new(24, 7, 0.4), CFrame.new(x + ax, y + 7, z - 39.2), rgb(30, 70, 50), Enum.Material.Slate)
		B.sign(bd, Enum.NormalId.Back, if ax < 0 then "Matemáticas: 7 × 8 = 56" else "Lengua: ¡Bienvenidos a clase!", rgb(30, 70, 50), rgb(255, 255, 255))
		prompt(bd, "Dar clase", "Pizarra", 2, 14).Triggered:Connect(function(plr)
			work(plr, "Profesores", "clase", 15, 25, "👩‍🏫 Has dado una clase. +$25", "Hazte profesor/a en el quiosco de la escuela")
		end)
		for r = 0, 2 do
			for c = -1, 1 do
				local px, pz = x + ax + c * 6, z - 28 + r * 7
				B.part(folder, Vector3.new(4, 0.4, 2.4), CFrame.new(px, y + 3, pz), rgb(200, 170, 120), Enum.Material.Wood)
				local s = Instance.new("Seat")
				s.Anchored = true
				s.Size = Vector3.new(2, 0.4, 2)
				s.CFrame = CFrame.new(px, y + 1.8, pz + 2) * CFrame.Angles(0, 0, 0)
				s.Color = rgb(31, 95, 191)
				s.Parent = folder
				local pr = prompt(s, "Atender en clase", "Alumno/a", 1.5, 6)
				pr.Triggered:Connect(function(plr)
					work(plr, "", "alumno", 30, 5, "📚 Has aprendido algo nuevo. +$5", "")
				end)
			end
		end
	end
	-- patio con canasta y señales de zona escolar
	B.part(folder, Vector3.new(60, 0.2, 26), CFrame.new(x, y + 0.1, z + 34), rgb(200, 90, 60), Enum.Material.Concrete)
	B.part(folder, Vector3.new(0.5, 10, 0.5), CFrame.new(x + 28, y + 5, z + 34), rgb(60, 60, 60), Enum.Material.Metal)
	B.part(folder, Vector3.new(0.2, 3, 4), CFrame.new(x + 27.6, y + 10, z + 34), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
	for _, o in { { -52, 0 }, { 52, 0 }, { 0, -52 }, { 0, 52 } } do
		local sp = B.part(folder, Vector3.new(0.4, 8, 0.4), CFrame.new(x + o[1], y + 4, z + o[2]), rgb(120, 124, 130), Enum.Material.Metal)
		local sg = B.part(folder, Vector3.new(3.4, 3.4, 0.3), CFrame.new(x + o[1], y + 9, z + o[2]) * CFrame.Angles(0, math.atan2(o[1], o[2]), 0), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
		B.sign(sg, Enum.NormalId.Back, "30 🚸", rgb(255, 255, 255), rgb(200, 20, 30))
		local _ = sp
	end
	W.kiosk(folder, x - 40, z + 42, y, "PROFESOR", rgb(230, 93, 4))
	Places.travel["Escuela"] = CFrame.new(x, y + 3, z + 40)
end

local function hospital(x: number, z: number, y: number)
	W.hall(folder, x, z - 8, y, 90, 64, 22, rgb(245, 248, 250), "HOSPITAL ✚", rgb(200, 20, 30), 14)
	for k = 0, 5 do
		bed(x - 35 + k * 10, z - 32, y)
		B.part(folder, Vector3.new(0.4, 4, 4), CFrame.new(x - 39 + k * 10, y + 4, z - 31), rgb(140, 200, 240), Enum.Material.Fabric)
	end
	B.part(folder, Vector3.new(16, 4, 3), CFrame.new(x + 25, y + 2, z + 5), rgb(240, 240, 240), Enum.Material.Marble)
	local pt = spot(CFrame.new(x - 10, y + 3, z - 26))
	prompt(pt, "Atender paciente", "Consulta", 2, 14).Triggered:Connect(function(plr)
		work(plr, "Médicos", "medico", 12, 30, "🩺 Has curado a un paciente. +$30", "Hazte médico/a en el quiosco del hospital")
	end)
	local cure = spot(CFrame.new(x + 25, y + 3, z + 8))
	prompt(cure, "Curarme", "Urgencias", 1, 10).Triggered:Connect(function(plr)
		local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
		if h then
			h.Health = h.MaxHealth
		end
		Jobs.say(plr, "✚ Estás como nuevo/a")
	end)
	table.insert(W.spots.vehicles, { kind = "ambulance", cf = CFrame.new(x - 20, y + 2.3, z + 38) * CFrame.Angles(0, math.pi / 2, 0) })
	table.insert(W.spots.vehicles, { kind = "ambulance", cf = CFrame.new(x + 5, y + 2.3, z + 38) * CFrame.Angles(0, math.pi / 2, 0) })
	W.kiosk(folder, x + 40, z + 42, y, "MÉDICO", rgb(200, 20, 30))
	Places.travel["Hospital"] = CFrame.new(x, y + 3, z + 44)
end

local function barracks(x: number, z: number, y: number)
	W.hall(folder, x - 22, z - 20, y, 50, 44, 20, rgb(236, 240, 230), "GUARDIA CIVIL", rgb(28, 92, 58), 10)
	W.hall(folder, x + 26, z - 20, y, 44, 44, 20, rgb(60, 62, 66), "SWAT", rgb(20, 20, 20), 10)
	table.insert(W.spots.vehicles, { kind = "guardia", cf = CFrame.new(x - 36, y + 2.2, z + 18) * CFrame.Angles(0, math.pi / 2, 0) })
	table.insert(W.spots.vehicles, { kind = "guardia", cf = CFrame.new(x - 14, y + 2.2, z + 18) * CFrame.Angles(0, math.pi / 2, 0) })
	table.insert(W.spots.vehicles, { kind = "swat", cf = CFrame.new(x + 26, y + 2.4, z + 18) * CFrame.Angles(0, math.pi / 2, 0) })
	-- helipuerto en la azotea del SWAT (se sube por la escalera exterior) y otro en el suelo
	local hp = B.part(folder, Vector3.new(30, 0.4, 30), CFrame.new(x + 26, y + 21, z - 20), rgb(60, 62, 66), Enum.Material.Concrete)
	B.sign(hp, Enum.NormalId.Top, "H", rgb(60, 62, 66), rgb(255, 255, 255))
	for k = 0, 20 do
		B.part(folder, Vector3.new(6, 1, 2), CFrame.new(x + 51, y + k, z - 40 + k * 2), rgb(120, 124, 130), Enum.Material.DiamondPlate)
	end
	table.insert(W.spots.vehicles, { kind = "heli", cf = CFrame.new(x + 26, y + 24, z - 20) })
	W.kiosk(folder, x - 44, z + 42, y, "GUARDIA CIVIL", rgb(28, 92, 58))
	W.kiosk(folder, x + 10, z + 42, y, "SWAT", rgb(20, 20, 20))
	W.kiosk(folder, x + 44, z + 42, y, "PILOTO HELICÓPTERO", rgb(255, 120, 20))
	Places.travel["Cuartel"] = CFrame.new(x, y + 3, z + 45)
end

local function dealer(x: number, z: number, y: number, shopEv: RemoteEvent)
	local m = W.hall(folder, x, z - 10, y, 90, 60, 18, rgb(230, 236, 244), "CONCESIONARIO Y TALLER", rgb(20, 20, 24), 30)
	local _ = m
	-- coches de exposición
	local Cars = require(script.Parent:WaitForChild("Cars"))
	local styles = { "utilitario", "berlina", "suv", "deportivo", "super" }
	for k, st in styles do
		local dm = Instance.new("Model")
		dm.Name = "Exposición " .. st
		dm.Parent = folder
		local ch = B.part(dm, Vector3.new(6, 1.2, 13), CFrame.new(x - 36 + k * 13, y + 2.2, z - 22) * CFrame.Angles(0, 0.4, 0), rgb(40, 40, 44), Enum.Material.Metal)
		local p = Config.PAINTS[k]
		Cars.body(dm, ch, "car", rgb(p[2], p[3], p[4]), st)
		for _, d in dm:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
			end
		end
		local info = Config.CAR_MODELS[k]
		local pr = prompt(ch, "Ver en el concesionario", info.name .. " · $" .. info.price, 0, 12)
		pr.Triggered:Connect(function(plr)
			shopEv:FireClient(plr, "open", "coches")
		end)
	end
	local lift = B.part(folder, Vector3.new(8, 0.6, 14), CFrame.new(x + 30, y + 1, z + 8), rgb(200, 30, 30), Enum.Material.DiamondPlate)
	prompt(lift, "Reparar coches", "Taller", 2, 14).Triggered:Connect(function(plr)
		work(plr, "Mecánicos", "taller", 12, 25, "🔧 Has reparado un coche. +$25", "Hazte mecánico/a en el quiosco del taller")
	end)
	local paint = B.part(folder, Vector3.new(10, 8, 0.5), CFrame.new(x + 10, y + 4, z + 19.5), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
	B.sign(paint, Enum.NormalId.Front, "🎨 DISEÑA TU COCHE", rgb(255, 255, 255), rgb(200, 16, 46))
	prompt(paint, "Diseñar mi coche", "Taller de pintura", 0, 14).Triggered:Connect(function(plr)
		shopEv:FireClient(plr, "open", "coches")
	end)
	W.kiosk(folder, x + 40, z + 42, y, "MECÁNICO", rgb(90, 90, 96))
	W.kiosk(folder, x - 40, z + 42, y, "TAXISTA", rgb(255, 196, 0))
	W.kiosk(folder, x - 28, z + 42, y, "REPARTIDOR", rgb(130, 90, 50))
	for k = 0, 2 do
		table.insert(W.spots.vehicles, { kind = "taxi", cf = CFrame.new(x - 44 + k * 10, y + 2.2, z + 32) })
	end
	Places.travel["Concesionario"] = CFrame.new(x, y + 3, z + 45)
	Places.dealerSpawn = CFrame.new(x + 10, y + 2.4, z + 34) * CFrame.Angles(0, math.pi / 2, 0)
end

-- ---------------- puerto, lanchas y crucero ----------------
local route = {} :: { Vector3 }
local function port()
	local a = math.rad(120)
	local d = Vector3.new(math.cos(a), 0, math.sin(a))
	local sideV = Vector3.new(-d.Z, 0, d.X)
	local p0 = d * 860
	local p1 = d * 1040
	local mid = (p0 + p1) / 2
	B.part(folder, Vector3.new(14, 1, (p1 - p0).Magnitude), CFrame.lookAt(mid + Vector3.new(0, G + 0.5, 0), p1 + Vector3.new(0, G + 0.5, 0)), rgb(150, 110, 70), Enum.Material.WoodPlanks)
	for k = 0, 9 do
		local pp = p0 + d * (k * 20)
		for _, s in { -6, 6 } do
			local q = pp + sideV * s
			B.part(folder, Vector3.new(1.2, 14, 1.2), CFrame.new(q.X, G - 6, q.Z), rgb(100, 75, 50), Enum.Material.Wood)
		end
	end
	local sgP = p0 + Vector3.new(0, G, 0) - d * 6
	local sg = B.part(folder, Vector3.new(24, 4, 0.4), CFrame.lookAt(sgP + Vector3.new(0, 10, 0), sgP + Vector3.new(0, 10, 0) - d), rgb(31, 95, 191), Enum.Material.SmoothPlastic)
	B.sign(sg, Enum.NormalId.Front, "PUERTO DE BAHÍA SOL", rgb(31, 95, 191), rgb(255, 255, 255))
	B.sign(sg, Enum.NormalId.Back, "PUERTO DE BAHÍA SOL", rgb(31, 95, 191), rgb(255, 255, 255))
	W.kiosk(folder, sgP.X + sideV.X * 10, sgP.Z + sideV.Z * 10, G, "CAPITÁN", rgb(31, 60, 120))
	for k = 0, 3 do
		local bp = d * (920 + k * 30) - sideV * 18
		local yaw = math.atan2(-d.X, -d.Z)
		table.insert(W.spots.vehicles, { kind = "boat", cf = CFrame.new(bp.X, 3.6, bp.Z) * CFrame.Angles(0, yaw, 0) })
	end
	Places.travel["Puerto"] = CFrame.new(sgP.X, G + 4, sgP.Z)
	-- ruta del crucero: sale del puerto, da la vuelta por fuera de las islas y vuelve
	local dock = d * 1040 + sideV * 30
	table.insert(route, dock)
	table.insert(route, d * 1700)
	-- de 120º a 330º por fuera de las islas (sin cruzar la AP-7 del campo) y vuelta por el mismo camino
	local arc = {}
	for k = 0, 28 do
		local ang = a + k / 28 * math.rad(210)
		table.insert(arc, Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3050)
	end
	for _, p in arc do
		table.insert(route, p)
	end
	for k = #arc - 1, 1, -1 do
		table.insert(route, arc[k])
	end
	table.insert(route, d * 1700)
	Places.portDock = dock
	Places.portPier = p1 + Vector3.new(0, G + 3, 0) - d * 6
end

local function cruise()
	local m = Instance.new("Model")
	m.Name = "Crucero Bahía Sol"
	m.Parent = folder
	local root = B.part(m, Vector3.new(28, 2, 120), CFrame.new(), rgb(250, 250, 250), Enum.Material.SmoothPlastic)
	root.Name = "Casco"
	m.PrimaryPart = root
	local function add(size: Vector3, cf: CFrame, col: Color3, mat: Enum.Material?): BasePart
		local p = B.part(m, size, cf, col, mat, false)
		p.Massless = true
		B.weld(root, p)
		return p
	end
	local base = CFrame.new(0, 0, 0)
	add(Vector3.new(28, 12, 120), base * CFrame.new(0, -6, 0), rgb(250, 250, 250), Enum.Material.SmoothPlastic)
	add(Vector3.new(28.2, 3, 120.2), base * CFrame.new(0, -10, 0), rgb(31, 60, 120), Enum.Material.SmoothPlastic)
	add(Vector3.new(20, 12, 20), base * CFrame.new(0, -6, -66) * CFrame.Angles(0, math.pi / 4, 0), rgb(250, 250, 250), Enum.Material.SmoothPlastic)
	add(Vector3.new(26, 1, 118), base * CFrame.new(0, 1.2, 0), rgb(170, 130, 90), Enum.Material.WoodPlanks)
	-- camarotes con ventanas, puente de mando y chimenea con el logo
	add(Vector3.new(22, 10, 60), base * CFrame.new(0, 6.5, 10), rgb(245, 245, 245), Enum.Material.SmoothPlastic)
	for k = -6, 6 do
		add(Vector3.new(22.2, 1.4, 2.4), base * CFrame.new(0, 7, 10 + k * 4.4), rgb(40, 80, 120), Enum.Material.Glass)
	end
	add(Vector3.new(22, 6, 14), base * CFrame.new(0, 14.5, -14), rgb(245, 245, 245), Enum.Material.SmoothPlastic)
	add(Vector3.new(22.2, 2, 14.2), base * CFrame.new(0, 15, -14), rgb(30, 40, 60), Enum.Material.Glass)
	local fun = add(Vector3.new(8, 12, 10), base * CFrame.new(0, 17.5, 28), rgb(200, 16, 46), Enum.Material.SmoothPlastic)
	B.sign(fun, Enum.NormalId.Right, "BS", rgb(200, 16, 46), rgb(255, 255, 255), true)
	B.sign(fun, Enum.NormalId.Left, "BS", rgb(200, 16, 46), rgb(255, 255, 255), true)
	local nm = add(Vector3.new(0.2, 3, 36), base * CFrame.new(14.15, -3, -20), rgb(250, 250, 250), Enum.Material.SmoothPlastic)
	B.sign(nm, Enum.NormalId.Right, "BAHÍA SOL CRUCEROS", rgb(250, 250, 250), rgb(31, 60, 120))
	local pool = add(Vector3.new(12, 0.4, 10), base * CFrame.new(0, 1.9, -40), rgb(60, 190, 230), Enum.Material.Glass)
	pool.Transparency = 0.2
	for _, x in { -13, 13 } do
		add(Vector3.new(0.4, 3, 118), base * CFrame.new(x, 3, 0), rgb(210, 214, 220), Enum.Material.Metal)
	end
	-- tumbonas y asientos de pasajeros
	local seats = {}
	for k = 0, 7 do
		local s = Instance.new("Seat")
		s.Size = Vector3.new(2, 0.6, 3)
		s.CFrame = base * CFrame.new(if k % 2 == 0 then -9 else 9, 2.2, -50 + math.floor(k / 2) * 5)
		s.Color = rgb(31, 95, 191)
		s.Massless = true
		s.Parent = m
		B.weld(root, s)
		table.insert(seats, s)
	end
	-- timón (capitán)
	local helm = Instance.new("VehicleSeat")
	helm.Size = Vector3.new(2, 1, 2)
	helm.CFrame = base * CFrame.new(0, 18.5, -16)
	helm.Massless = true
	helm.HeadsUpDisplay = false
	helm.Color = rgb(120, 90, 60)
	helm.Parent = m
	B.weld(root, helm)
	local hp = prompt(helm, "Llevar el timón", "Crucero", 0, 12)
	hp.Triggered:Connect(function(plr)
		if not teamIs(plr, "Capitanes") then
			Jobs.say(plr, "Solo el capitán puede llevar el crucero: hazte capitán en el puerto")
			return
		end
		local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
		if h and not helm.Occupant then
			helm:Sit(h)
		end
	end)
	helm:GetPropertyChangedSignal("Occupant"):Connect(function()
		hp.Enabled = helm.Occupant == nil
	end)
	-- subir y bajar por la pasarela
	local gang = add(Vector3.new(2, 4, 2), base * CFrame.new(-14, 3, 0), rgb(200, 200, 200), Enum.Material.Metal)
	gang.Transparency = 1
	gang.CanCollide = false
	local ship = { model = m, root = root, helm = helm, yaw = 0, speed = 0, wp = 1, wait = 25, pos = Places.portDock, seats = seats }
	prompt(gang, "Bajar al puerto", "Pasarela", 0, 16).Triggered:Connect(function(plr)
		if ship.wait > 0 and ship.wp == 1 then
			goInside(plr, CFrame.new(Places.portPier), nil)
		else
			Jobs.say(plr, "El crucero está navegando: baja cuando atraque en el puerto")
		end
	end)
	local pier = spot(CFrame.new(Places.portPier))
	prompt(pier, "Subir al crucero", "Crucero Bahía Sol", 0, 20).Triggered:Connect(function(plr)
		if ship.wp == 1 and ship.wait > 0 then
			goInside(plr, root.CFrame * CFrame.new(-6, 5, -30), nil)
			Jobs.say(plr, "🚢 ¡Bienvenido/a a bordo! El crucero da la vuelta a las islas")
		else
			Jobs.say(plr, "El crucero está navegando. Vuelve en unos minutos")
		end
	end)
	-- delfines que saltan junto al barco
	local dolphins = {}
	for k = 1, 4 do
		local dp = B.part(folder, Vector3.new(1.6, 1.6, 6), CFrame.new(), rgb(110, 130, 150), Enum.Material.SmoothPlastic)
		dp.CanCollide = false
		table.insert(dolphins, dp)
	end
	ship.dolphins = dolphins
	Places.ship = ship
end

local function shipUpdate(dt: number, T: number, input: (Player) -> (number, number))
	local s = Places.ship
	if not s then
		return
	end
	local occ = s.helm.Occupant
	local plr = occ and Players:GetPlayerFromCharacter(occ.Parent)
	local thr, steer = 0, 0
	if plr then
		thr, steer = input(plr)
		s.speed = math.clamp(s.speed + thr * 6 * dt, -6, 30)
		s.yaw -= steer * 0.25 * dt * math.clamp(math.abs(s.speed) / 10, 0, 1)
	else
		-- piloto automático por la ruta
		if s.wait > 0 then
			s.wait -= dt
			s.speed = 0
			if s.wait <= 0 then
				s.wp = 2
			end
		else
			local tgt = route[s.wp]
			local to = tgt - s.pos
			if to.Magnitude < 40 then
				s.wp += 1
				if s.wp > #route then
					s.wp = 1
				end
			end
			local want = math.atan2(-to.X, -to.Z)
			local dy = (want - s.yaw + math.pi) % (2 * math.pi) - math.pi
			s.yaw += math.clamp(dy, -0.12 * dt, 0.12 * dt)
			local target = if s.wp == 1 then math.clamp(to.Magnitude / 6, 2, 18) else 24
			s.speed += math.clamp(target - s.speed, -4 * dt, 4 * dt)
			if s.wp == 1 and to.Magnitude < 8 then
				s.wait = 30
				s.pos = tgt
				s.speed = 0
				for _, p in Players:GetPlayers() do
					Jobs.say(p, "🚢 El Crucero Bahía Sol ha atracado en el puerto. Sale en 30 s")
				end
			end
		end
	end
	local look = Vector3.new(-math.sin(s.yaw), 0, -math.cos(s.yaw))
	local nextPos = s.pos + look * s.speed * dt
	-- no puede salir del agua
	local hit = workspace:Raycast(nextPos + look * 62 + Vector3.new(0, 60, 0), Vector3.new(0, -80, 0))
	if hit and hit.Material ~= Enum.Material.Water and plr then
		s.speed = 0
	else
		s.pos = nextPos
	end
	local bob = math.sin(T * 0.8) * 0.3
	local cf = CFrame.new(s.pos.X, 14 + bob, s.pos.Z) * CFrame.Angles(0, s.yaw, 0) * CFrame.Angles(math.sin(T * 0.5) * 0.01, 0, math.sin(T * 0.6) * 0.015)
	s.root.CFrame = cf
	s.root.AssemblyLinearVelocity = look * s.speed
	for k, dp in s.dolphins do
		local ph = T * 1.6 + k * 1.3
		local side = if k % 2 == 0 then 22 else -22
		local jump = math.max(0, math.sin(ph)) * 5 - 1
		dp.CFrame = cf * CFrame.new(side, -12 + jump, -40 + k * 8) * CFrame.Angles(-math.cos(ph) * 0.6, 0, 0)
	end
end

-- ---------------- misiones de taxista y repartidor ----------------
local function newMission(plr: Player, kind: string)
	if #W.doors == 0 then
		return
	end
	local d = W.doors[math.random(#W.doors)]
	local pos = d.cf.Position
	local text = if kind == "taxi" then "🚕 Lleva al pasajero a la puerta marcada" else "📦 Entrega el paquete en el portal marcado"
	missions[plr] = { pos = pos, pay = if kind == "taxi" then 60 else 45, text = text }
	plr:SetAttribute("MisionPos", pos)
	plr:SetAttribute("Mision", text)
	Jobs.say(plr, text .. " (sigue la flecha amarilla)")
end

function Places.build(world: any)
	W = world
	folder = Instance.new("Folder")
	folder.Name = "Lugares"
	folder.Parent = workspace
	local shopEv = RS:FindFirstChild("Shop") :: RemoteEvent?
	if not shopEv then
		local e = Instance.new("RemoteEvent")
		e.Name = "Shop"
		e.Parent = RS
		shopEv = e
	end
	for _, r in W.spots.reserved do
		if r.i == 3 and r.j == 2 then
			hotel(r.x, r.z, r.y)
		elseif r.i == 1 and r.j == 4 then
			school(r.x, r.z, r.y)
		elseif r.i == 3 and r.j == 4 then
			hospital(r.x, r.z, r.y)
		elseif r.i == 0 and r.j == 2 then
			barracks(r.x, r.z, r.y)
		elseif r.i == 1 and r.j == 2 then
			dealer(r.x, r.z, r.y, shopEv :: RemoteEvent)
		end
	end
	buildPortal()
	port()
	cruise()
	-- parada de taxis y almacén de reparto: piden misión
	local taxiStop = spot(CFrame.new(W.blockCenter(2) + 30, G + 3, W.blockCenter(2) + 46))
	prompt(taxiStop, "Recoger pasajero", "Parada de taxis", 0.5, 30).Triggered:Connect(function(plr)
		if not teamIs(plr, "Taxistas") then
			Jobs.say(plr, "Hazte taxista en el quiosco amarillo del concesionario")
			return
		end
		newMission(plr, "taxi")
	end)
	local depot = spot(CFrame.new(W.blockCenter(4) - 30, G + 3, W.blockCenter(4) + 46))
	prompt(depot, "Cargar paquete", "Almacén de reparto", 0.5, 30).Triggered:Connect(function(plr)
		if not teamIs(plr, "Repartidores") then
			Jobs.say(plr, "Hazte repartidor en el quiosco marrón del concesionario")
			return
		end
		newMission(plr, "reparto")
	end)
	Players.PlayerRemoving:Connect(function(plr)
		missions[plr] = nil
		backTo[plr] = nil
	end)
end

local T, acc = 0, 0
function Places.update(dt: number, input: (Player) -> (number, number))
	T += dt
	shipUpdate(dt, T, input)
	acc += dt
	if acc < 0.5 then
		return
	end
	acc = 0
	for plr, m in missions do
		local ch = plr.Character
		if ch and (ch:GetPivot().Position - m.pos).Magnitude < 25 then
			Jobs.pay(plr, m.pay)
			Jobs.say(plr, "✅ ¡Entregado! +$" .. m.pay .. ". Pide otro en la parada o el almacén")
			missions[plr] = nil
			plr:SetAttribute("MisionPos", nil)
			plr:SetAttribute("Mision", nil)
		end
	end
end

return Places
