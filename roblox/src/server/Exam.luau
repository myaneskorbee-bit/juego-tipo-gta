--!strict
-- Bahía Sol · Jefatura Provincial de Tráfico.
-- Cita previa -> examen teórico en sala (30 preguntas, 30 minutos, aprobado con 3 fallos como máximo)
-- -> examen práctico con profesor de autoescuela (copiloto) y examinador (detrás) -> permiso B, A, C o D.
-- Seguridad: arco detector, vigilantes y cámaras. Sala de control con las cámaras de autovías y autopista.
-- Recuperar puntos: curso de 6 puntos o, si los pierdes todos, curso + examen teórico.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local QUESTIONS = require(RS:WaitForChild("Shared"):WaitForChild("Questions"))
local B = require(script.Parent:WaitForChild("Build"))
local Jobs = require(script.Parent:WaitForChild("Jobs"))
local Cars = require(script.Parent:WaitForChild("Cars"))
local Drive = require(script.Parent:WaitForChild("Drive"))
local rgb = B.rgb

-- edad declarada por el jugador (Roblox no da la edad al juego): "menor" (<16), "16" (16-17) o "18" (18 o más).
-- Menores de 16: ningún permiso. 16 y 17: solo ciclomotor (AM). 18 o más: todos. El administrador, todo.
local function ageAllows(plr: Player, cls: string?): (boolean, string)
	if plr:GetAttribute("Admin") then
		return true, ""
	end
	local e = plr:GetAttribute("Edad")
	if e == "18" then
		return true, ""
	elseif e == "16" then
		if cls == nil or cls == "AM" then
			return true, ""
		end
		return false, "🔞 Con 16 o 17 años solo puedes sacarte el permiso de ciclomotor (AM). El resto, a partir de los 18"
	elseif e == "menor" then
		return false, "🚲 Hasta los 16 años no puedes sacarte ningún permiso. ¡Puedes moverte en bici, patinete, tren o autobús!"
	end
	return false, "Primero dinos tu edad en el mostrador de la Jefatura"
end

local Exam = {}
Exam.ageAllows = ageAllows
local folder: Folder
local W: any
local G = Config.GROUND
local POS = Vector3.new(-420, 0, 420)
local ev: RemoteEvent
local room: Vector3
local theory = {} :: { [Player]: { qs: { number }, deadline: number, start: number, seat: Seat?, practice: boolean, cls: string } }
local desks = {} :: { Seat }
-- turnos con número, convocatorias cada media hora, puerta de la sala, 5 examinadores y autoescuela
local tickets = { next = 0, called = 0, t = 0 }
local myTicket = {} :: { [Player]: number }
local turnScreen: TextLabel? = nil
local sessScreen: TextLabel? = nil
local roomDoor: BasePart? = nil
local EXAMINERS = { "Sr. Martínez", "Sra. López", "Sr. García", "Sra. Ruiz", "Sr. Navarro" }
local busyEx = {} :: { [string]: Player }
local leaving = {} :: { [Player]: number }
local SCHOOL = Vector3.new(-420, 0, 560)
local CLASSNAME = { AM = "Ciclomotor (AM)", A = "Moto (A)", B = "Coche (B)", C = "Camión (C)", D = "Autobús (D)", P = "Piloto (P)" }
local function gameClock(): string
	local h = Lighting.ClockTime
	return string.format("%02d:%02d", math.floor(h), math.floor((h % 1) * 60))
end
-- historial de la app «Mi DGT» (últimos 8 resultados)
local function hist(plr: Player, text: string)
	local h = plr:GetAttribute("DGTHist")
	local list = if typeof(h) == "string" and h ~= "" then string.split(h, "|") else {}
	table.insert(list, 1, gameClock() .. " · " .. text)
	while #list > 8 do
		table.remove(list)
	end
	plr:SetAttribute("DGTHist", table.concat(list, "|"))
end
local practical = {} :: { [Player]: { v: any, step: number, faults: { string }, fatal: string?, deadline: number, cls: string, npcs: { Instance }, route: { Vector3 }, examiner: string } }
Exam.travel = CFrame.new()

local function money(plr: Player): IntValue?
	local ls = plr:FindFirstChild("leaderstats")
	local m = ls and ls:FindFirstChild("Dinero")
	return if m and m:IsA("IntValue") then m else nil
end
local function prompt(p: BasePart, action: string, obj: string, hold: number): ProximityPrompt
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText = action
	pr.ObjectText = obj
	pr.HoldDuration = hold
	pr.MaxActivationDistance = 10
	pr.RequiresLineOfSight = false
	pr.Parent = p
	return pr
end
local function npc(cf: CFrame, shirt: Color3, name: string, parent: Instance): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	local skin = rgb(234, 192, 160)
	B.part(m, Vector3.new(2, 2, 1), cf * CFrame.new(0, 3, 0), shirt, Enum.Material.SmoothPlastic)
	B.part(m, Vector3.new(1.2, 1.2, 1.2), cf * CFrame.new(0, 4.6, 0), skin, Enum.Material.SmoothPlastic)
	B.part(m, Vector3.new(2, 2, 1), cf * CFrame.new(0, 1, 0), rgb(40, 44, 60), Enum.Material.SmoothPlastic)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(140, 26)
	bb.StudsOffset = Vector3.new(0, 6, 0)
	bb.MaxDistance = 60
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.TextColor3 = rgb(255, 255, 255)
	t.TextStrokeTransparency = 0.3
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.Text = name
	t.Parent = bb
	bb.Parent = m
	return m
end

-- logo propio de la Jefatura (franjas inclinadas como carriles + JPT), dibujado con marcos
local function jptLogo(part: BasePart, face: Enum.NormalId)
	local g = Instance.new("SurfaceGui")
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 40
	g.Parent = part
	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = rgb(255, 255, 255)
	bg.BorderSizePixel = 0
	bg.ClipsDescendants = true
	bg.Parent = g
	local cols = { rgb(16, 60, 130), rgb(40, 140, 215), rgb(16, 60, 130) }
	for k = 1, 3 do
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Size = UDim2.fromScale(0.07, 1.3)
		f.Position = UDim2.fromScale(0.08 + k * 0.07, 0.5)
		f.Rotation = 18
		f.BackgroundColor3 = cols[k]
		f.BorderSizePixel = 0
		f.Parent = bg
	end
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = UDim2.fromScale(0.36, 0.05)
	t.Size = UDim2.fromScale(0.6, 0.55)
	t.Font = Enum.Font.GothamBlack
	t.TextScaled = true
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextColor3 = rgb(16, 60, 130)
	t.Text = "JPT"
	t.Parent = bg
	local s2 = Instance.new("TextLabel")
	s2.BackgroundTransparency = 1
	s2.Position = UDim2.fromScale(0.36, 0.6)
	s2.Size = UDim2.fromScale(0.62, 0.32)
	s2.Font = Enum.Font.GothamMedium
	s2.TextScaled = true
	s2.TextXAlignment = Enum.TextXAlignment.Left
	s2.TextColor3 = rgb(16, 60, 130)
	s2.Text = "Jefatura Provincial\nde Tráfico · Bahía Sol"
	s2.Parent = bg
end
Exam.logo = jptLogo

-- hora del juego en formato HH:MM
local function clock(h: number): string
	return string.format("%02d:%02d", math.floor(h) % 24, math.floor((h % 1) * 60))
end

local function build()
	local x, z, y = POS.X, POS.Z, G + 0.6
	B.part(folder, Vector3.new(130, 0.6, 110), CFrame.new(x, G + 0.3, z), rgb(196, 192, 184), Enum.Material.Concrete)
	W.hall(folder, x, z - 10, y, 110, 80, 24, rgb(240, 242, 246), "JEFATURA PROVINCIAL DE TRÁFICO", rgb(16, 60, 130), 12)
	local lg = B.part(folder, Vector3.new(26, 10, 0.4), CFrame.new(x, y + 30, z + 30.8), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
	jptLogo(lg, Enum.NormalId.Back)
	jptLogo(lg, Enum.NormalId.Front)
	B.part(folder, Vector3.new(0.6, 14, 0.6), CFrame.new(x + 40, y + 7, z + 58), rgb(120, 124, 130), Enum.Material.Metal)
	local lg2 = B.part(folder, Vector3.new(12, 5, 0.4), CFrame.new(x + 40, y + 16, z + 58), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
	jptLogo(lg2, Enum.NormalId.Back)
	jptLogo(lg2, Enum.NormalId.Front)
	local lg3 = B.part(folder, Vector3.new(10, 4, 0.3), CFrame.new(x + 32, y + 13, z + 6), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
	jptLogo(lg3, Enum.NormalId.Back)
	-- seguridad: arco detector, vigilantes y cámaras
	for _, sx in { -5, 5 } do
		B.part(folder, Vector3.new(1, 9, 2), CFrame.new(x + sx, y + 4.5, z + 24), rgb(200, 200, 205), Enum.Material.Metal)
	end
	local arch = B.part(folder, Vector3.new(11, 1.2, 2), CFrame.new(x, y + 9.4, z + 24), rgb(200, 200, 205), Enum.Material.Metal)
	B.sign(arch, Enum.NormalId.Back, "CONTROL DE SEGURIDAD", rgb(200, 200, 205), rgb(16, 60, 130))
	npc(CFrame.new(x - 9, y, z + 22), rgb(30, 30, 34), "Vigilante de seguridad", folder)
	npc(CFrame.new(x + 9, y, z + 22), rgb(30, 30, 34), "Vigilante de seguridad", folder)
	for _, c in { { -54, -49 }, { 54, -49 }, { -54, 29 }, { 54, 29 } } do
		B.part(folder, Vector3.new(1, 0.8, 1.6), CFrame.new(x + c[1] * 0.97, y + 22, z + c[2] * 0.97), rgb(235, 235, 235), Enum.Material.SmoothPlastic)
	end
	-- cita previa e información
	B.part(folder, Vector3.new(22, 4, 3), CFrame.new(x + 32, y + 2, z + 8), rgb(16, 60, 130), Enum.Material.SmoothPlastic)
	local desk = B.part(folder, Vector3.new(22, 3, 0.4), CFrame.new(x + 32, y + 9, z + 6), rgb(16, 60, 130), Enum.Material.SmoothPlastic)
	B.sign(desk, Enum.NormalId.Back, "CITA PREVIA · EXÁMENES · PUNTOS", rgb(16, 60, 130), rgb(255, 255, 255))
	npc(CFrame.new(x + 32, y, z + 4), rgb(16, 60, 130), "Funcionaria DGT", folder)
	-- máquina de turnos: sacas número y esperas a que salga en la pantalla
	local tm = B.part(folder, Vector3.new(2.4, 5, 2), CFrame.new(x + 16, y + 2.5, z + 16), rgb(230, 232, 236), Enum.Material.Metal)
	local tms = B.part(folder, Vector3.new(2, 1.4, 0.2), CFrame.new(x + 16, y + 4.2, z + 17.05), rgb(16, 60, 130), Enum.Material.SmoothPlastic)
	B.sign(tms, Enum.NormalId.Back, "🎫 TURNO", rgb(16, 60, 130), rgb(255, 255, 255))
	prompt(tm, "🎫 Sacar número", "Turnos · Jefatura", 0.3).Triggered:Connect(function(plr)
		local mine = myTicket[plr]
		if mine and mine > tickets.called then
			Jobs.say(plr, string.format("🎫 Ya tienes el número A-%03d. Espera a que salga en la pantalla", mine))
			return
		end
		tickets.next += 1
		myTicket[plr] = tickets.next
		local ahead = tickets.next - tickets.called - 1
		Jobs.say(plr, string.format("🎫 Tu número es A-%03d. Delante de ti: %d. Mira la pantalla de turnos", tickets.next, ahead))
	end)
	local ts = B.part(folder, Vector3.new(12, 4, 0.3), CFrame.new(x + 14, y + 12, z + 6), rgb(10, 10, 14), Enum.Material.SmoothPlastic)
	local tg = B.sign(ts, Enum.NormalId.Back, "TURNO A-000 → MOSTRADOR 1", rgb(10, 10, 14), rgb(255, 200, 40))
	turnScreen = tg:FindFirstChildOfClass("TextLabel")
	local ss = B.part(folder, Vector3.new(16, 9, 0.3), CFrame.new(x - 14, y + 11, z + 6), rgb(10, 20, 40), Enum.Material.SmoothPlastic)
	local sg2 = B.sign(ss, Enum.NormalId.Back, "CONVOCATORIAS", rgb(10, 20, 40), rgb(255, 255, 255))
	sessScreen = sg2:FindFirstChildOfClass("TextLabel")
	if sessScreen then
		sessScreen.TextScaled = true
		sessScreen.Font = Enum.Font.Code
		sessScreen.TextXAlignment = Enum.TextXAlignment.Left
		sessScreen.TextYAlignment = Enum.TextYAlignment.Top
	end
	-- información: la azafata te explica los pasos
	local info = B.part(folder, Vector3.new(6, 3.4, 2), CFrame.new(x - 32, y + 1.7, z + 12), rgb(16, 60, 130), Enum.Material.SmoothPlastic)
	npc(CFrame.new(x - 32, y, z + 9.5), rgb(16, 60, 130), "Información", folder)
	prompt(info, "ℹ️ Pedir información", "Información · Jefatura", 0.2).Triggered:Connect(function(plr)
		Jobs.say(plr, "👩‍💼 1) Saca número en la máquina 🎫  2) Cuando salga tu turno, ve al mostrador y elige tu examen")
		Jobs.say(plr, "👩‍💼 3) Los exámenes teóricos son cada media hora: mira tu nombre en la pantalla de convocatorias")
		Jobs.say(plr, "👩‍💼 4) En la sala, el móvil apagado en la mochila. Con el teórico aprobado, paga y haz el práctico con uno de nuestros 5 examinadores")
		Jobs.say(plr, "👩‍💼 Para practicar, la autoescuela de al lado tiene clases y tests ilimitados")
	end)
	local cita = prompt(desk, "Ser atendido en el mostrador", "Mostrador · Cita previa", 0.5)
	cita.MaxActivationDistance = 16
	cita.Triggered:Connect(function(plr)
		if theory[plr] then
			return
		end
		if not plr:GetAttribute("Edad") and not plr:GetAttribute("Admin") then
			ev:FireClient(plr, "age")
			return
		end
		local mine = myTicket[plr]
		if not plr:GetAttribute("Admin") and (not mine or mine > tickets.called) then
			Jobs.say(plr, if mine then string.format("🎫 Aún no es tu turno (A-%03d). Espera a que salga en la pantalla", mine) else "🎫 Primero saca número en la máquina de turnos")
			return
		end
		myTicket[plr] = nil
		leaving[plr] = nil
		ev:FireClient(plr, "counter", plr:GetAttribute("Permisos") or "", plr:GetAttribute("Teorico") == true)
	end)
	local pts = prompt(desk, "Curso de recuperación de puntos ($300)", "Permiso por puntos", 2)
	pts.MaxActivationDistance = 16
	pts.KeyboardKeyCode = Enum.KeyCode.R
	pts.UIOffset = Vector2.new(0, 70)
	pts.Triggered:Connect(function(plr)
		local m = money(plr)
		local lic = plr:GetAttribute("Licencia") or 12
		if not m or m.Value < 300 then
			Jobs.say(plr, "El curso cuesta $300")
			return
		end
		if lic <= 0 then
			m.Value -= 300
			plr:SetAttribute("Recuperar", true)
			Jobs.say(plr, "📘 Curso de sensibilización hecho. Ahora aprueba el examen teórico para recuperar el permiso (8 puntos)")
		elseif lic < 12 then
			m.Value -= 300
			plr:SetAttribute("Licencia", math.min(15, lic + 6))
			Jobs.say(plr, "📘 Curso de recuperación hecho: +6 puntos")
		else
			Jobs.say(plr, "Tienes todos los puntos, no necesitas el curso")
		end
	end)
	-- sala de examen teórico: 24 puestos con pantalla
	room = Vector3.new(x - 25, y, z - 30)
	local rs = B.part(folder, Vector3.new(30, 4, 0.4), CFrame.new(room.X, y + 15, z - 49.2), rgb(16, 60, 130), Enum.Material.SmoothPlastic)
	B.sign(rs, Enum.NormalId.Back, "SALA DE EXÁMENES TEÓRICOS", rgb(16, 60, 130), rgb(255, 255, 255))
	for r = 0, 3 do
		for c = 0, 5 do
			local px, pz = room.X - 20 + c * 8, room.Z - 12 + r * 7
			B.part(folder, Vector3.new(5, 0.4, 2.6), CFrame.new(px, y + 3, pz), rgb(230, 230, 230), Enum.Material.SmoothPlastic)
			local scr = B.part(folder, Vector3.new(2.6, 1.8, 0.2), CFrame.new(px, y + 4.2, pz - 0.9), rgb(15, 30, 60), Enum.Material.Neon)
			scr.Transparency = 0.3
			local s = Instance.new("Seat")
			s.Anchored = true
			s.Size = Vector3.new(2, 0.4, 2)
			s.CFrame = CFrame.new(px, y + 1.8, pz + 2.2) * CFrame.Angles(0, math.pi, 0)
			s.Color = rgb(16, 60, 130)
			s.Parent = folder
			local link = Instance.new("ObjectValue")
			link.Name = "Pantalla"
			link.Value = scr
			link.Parent = s
			table.insert(desks, s)
		end
	end
	-- paredes de la sala de examen: la puerta se cierra mientras hay un examen
	local wc = rgb(236, 238, 242)
	B.part(folder, Vector3.new(27, 14, 0.8), CFrame.new(x - 41.5, y + 7, z - 15.5), wc, Enum.Material.Concrete)
	B.part(folder, Vector3.new(25, 14, 0.8), CFrame.new(x - 9.5, y + 7, z - 15.5), wc, Enum.Material.Concrete)
	B.part(folder, Vector3.new(6, 4, 0.8), CFrame.new(x - 25, y + 12, z - 15.5), wc, Enum.Material.Concrete)
	B.part(folder, Vector3.new(0.8, 14, 34.5), CFrame.new(x + 3, y + 7, z - 32.75), wc, Enum.Material.Concrete)
	local glass = B.part(folder, Vector3.new(20, 4, 0.9), CFrame.new(x - 9.5, y + 8, z - 15.5), rgb(170, 210, 240), Enum.Material.Glass)
	glass.Transparency = 0.5
	local door = B.part(folder, Vector3.new(6, 10, 0.5), CFrame.new(x - 25, y + 5, z - 15.5), rgb(120, 85, 50), Enum.Material.Wood)
	door.Transparency = 0.6
	door.CanCollide = false
	roomDoor = door
	local dsg = B.part(folder, Vector3.new(12, 1.6, 0.3), CFrame.new(x - 25, y + 15, z - 15.2), rgb(16, 60, 130), Enum.Material.SmoothPlastic)
	B.sign(dsg, Enum.NormalId.Back, "SALA DE EXAMEN · SILENCIO", rgb(16, 60, 130), rgb(255, 255, 255))
	-- sala de control con las cámaras de las carreteras
	local cx = x + 30
	for k = 0, 5 do
		local names = { "A-1 Isla Esmeralda", "A-2 Isla Norte", "A-3 Isla del Volcán", "A-4 Polo Norte", "AP-7 Campo (peaje)", "Ronda urbana" }
		local scr = B.part(folder, Vector3.new(9, 5, 0.3), CFrame.new(cx - 12 + (k % 3) * 10, y + 6 + math.floor(k / 3) * 6, z - 49.3), rgb(10, 20, 30), Enum.Material.SmoothPlastic)
		local g = B.sign(scr, Enum.NormalId.Back, "📹 " .. names[k + 1] .. " · fluido", rgb(10, 30, 20), rgb(120, 255, 150))
		local tl = g:FindFirstChildOfClass("TextLabel")
		if tl then
			tl.Name = "Cam"
		end
	end
	B.part(folder, Vector3.new(24, 3, 4), CFrame.new(cx, y + 1.5, z - 40), rgb(60, 64, 70), Enum.Material.Metal)
	npc(CFrame.new(cx, y, z - 36), rgb(16, 60, 130), "Centro de Gestión de Tráfico", folder)
	-- examen práctico: plazas de salida
	local sg = B.part(folder, Vector3.new(30, 4, 0.4), CFrame.new(x, y + 8, z + 50), rgb(16, 60, 130), Enum.Material.SmoothPlastic)
	B.sign(sg, Enum.NormalId.Back, "EXAMEN PRÁCTICO · AUTOESCUELA", rgb(16, 60, 130), rgb(255, 255, 255))
	B.sign(sg, Enum.NormalId.Front, "EXAMEN PRÁCTICO · AUTOESCUELA", rgb(16, 60, 130), rgb(255, 255, 255))
	local classes = { { "AM", "Ciclomotor (AM) $100" }, { "B", "Coche (B) $200" }, { "A", "Moto (A) $150" }, { "C", "Camión (C) $400" }, { "D", "Autobús (D) $500" }, { "P", "Piloto (P) $900" } }
	for k, cl in classes do
		local p = B.part(folder, Vector3.new(3, 5, 3), CFrame.new(x - 36 + k * 11, y + 2.5, z + 46), rgb(16, 60, 130), Enum.Material.SmoothPlastic)
		local top = B.part(folder, Vector3.new(3.2, 1.6, 3.2), CFrame.new(x - 36 + k * 11, y + 5.8, z + 46), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
		B.sign(top, Enum.NormalId.Back, "PERMISO " .. cl[1], rgb(255, 255, 255), rgb(16, 60, 130))
		local pr = prompt(p, "Examen práctico " .. cl[2], "Autoescuela", 0.5)
		pr.Triggered:Connect(function(plr)
			Exam.startPractical(plr, cl[1])
		end)
	end
	for k, n in EXAMINERS do
		npc(CFrame.new(x - 30 + k * 10, y, z + 54) * CFrame.Angles(0, math.pi, 0), rgb(60, 60, 66), "Examinador/a DGT · " .. n, folder)
	end
	Exam.travel = CFrame.new(x, y + 3, z + 60)
end

-- autoescuela: aula con diapositivas, profesor y tests de práctica ilimitados (30 minutos)
local SLIDES = {
	{ "🚦 Semáforo en rojo: detente antes de la línea. Ámbar fijo: detente si puedes hacerlo con seguridad", "P-3" },
	{ "🔄 Glorietas: tiene preferencia quien ya circula dentro. Entra por la derecha y señaliza la salida", "R-402" },
	{ "➡️ Cruce sin señales: cede el paso a los vehículos que vienen por tu DERECHA", "SIT-cruce" },
	{ "🔻 Ceda el paso: cede el paso a los que circulan por la vía a la que te incorporas", "R-1" },
	{ "🛑 STOP: detención obligatoria en la línea, aunque no venga nadie", "R-2" },
	{ "⛔ Entrada prohibida: no se puede entrar por esa calle", "R-101" },
	{ "🔴 Velocidad máxima: no superes el número indicado (km/h)", "R-301", 90 },
	{ "⚪ Fin de limitación: termina el límite que indica el número tachado", "R-501", 50 },
	{ "🚗🚗 Adelantamiento prohibido para todos los vehículos de motor", "R-305" },
	{ "🅿️ Estacionamiento prohibido (una franja) · Parada y estacionamiento prohibidos (aspa)", "R-308" },
	{ "❌ Parada y estacionamiento prohibidos", "R-307" },
	{ "⚪ Fin de todas las prohibiciones", "R-500" },
	{ "🛣️ Autopista: 120 km/h. Las de peaje llevan su nombre (AP-…)", "S-1", "AP-7" },
	{ "🛣️ Autovía: 120 km/h para turismos y motos", "S-1a", "A-1" },
	{ "🚸 Peligro: niños. Reduce la velocidad cerca de colegios y parques", "P-21" },
	{ "🐄 Peligro: animales domésticos sueltos en la calzada", "P-23" },
	{ "🔁 Peligro: intersección con circulación giratoria", "P-4" },
	{ "🚶 Paso para peatones: si hay alguien cruzando o a punto de cruzar, detente", "S-13" },
	{ "🅿️ Zona de estacionamiento", "S-17" },
	{ "🏘️ Poblado: 50 km/h (30 con un carril por sentido)", "S-500", "Bahía Sol" },
	{ "🚴 Para adelantar a un ciclista deja al menos 1,5 metros de separación", "SIT-ciclista" },
	{ "🌫️ Niebla densa: luz de cruce y antiniebla trasera. Aumenta la distancia de seguridad", "SIT-niebla" },
	{ "🚑 Vehículo de emergencia con sirena: apártate y facilítale el paso", "SIT-emergencia" },
	{ "🍷 Alcohol: 0,25 mg/l en aire (0,15 si eres novel o profesional). Lo mejor: 0,0" },
	{ "📱 Móvil en la mano: 6 puntos y 200 €. Cinturón: 4 puntos" },
	{ "🔢 Permiso por puntos: empiezas con 8 (novel). Sin multas en 2 años: 12, y hasta 15" },
}
Exam.SLIDES = SLIDES
local slideLabel: TextLabel? = nil
local slideI = 1
local function buildSchool()
	local sx, sz, y = SCHOOL.X, SCHOOL.Z, G + 0.6
	B.part(folder, Vector3.new(70, 0.6, 50), CFrame.new(sx, G + 0.3, sz), rgb(200, 196, 188), Enum.Material.Concrete)
	local hallM = W.hall(folder, sx, sz, y, 56, 36, 16, rgb(250, 248, 240), "AUTOESCUELA BAHÍA SOL", rgb(31, 95, 191), 10)
	hallM:SetAttribute("Parcela", "AUTOESCUELA BAHÍA SOL")
	local scr = B.part(folder, Vector3.new(24, 11, 0.3), CFrame.new(sx, y + 8, sz - 17), rgb(250, 250, 250), Enum.Material.SmoothPlastic)
	local g = B.sign(scr, Enum.NormalId.Back, SLIDES[1][1], rgb(20, 40, 90), rgb(255, 255, 255))
	slideLabel = g:FindFirstChildOfClass("TextLabel")
	if slideLabel then
		slideLabel.Font = Enum.Font.GothamBold
	end
	B.part(folder, Vector3.new(2, 1.2, 2), CFrame.new(sx, y + 13, sz - 2), rgb(40, 40, 46), Enum.Material.Metal)
	npc(CFrame.new(sx - 10, y, sz - 13), rgb(31, 95, 191), "Profesora de autoescuela", folder)
	for r = 0, 2 do
		for c = -3, 3 do
			local px, pz = sx + c * 6, sz - 4 + r * 6
			B.part(folder, Vector3.new(4, 0.3, 2), CFrame.new(px, y + 2.8, pz - 1.3), rgb(230, 230, 230), Enum.Material.Wood)
			local s = Instance.new("Seat")
			s.Anchored = true
			s.Size = Vector3.new(2, 0.4, 2)
			s.CFrame = CFrame.new(px, y + 1.6, pz) * CFrame.Angles(0, math.pi, 0)
			s.Color = rgb(31, 95, 191)
			s.Parent = folder
		end
	end
	local desk = B.part(folder, Vector3.new(8, 3.4, 2.4), CFrame.new(sx + 18, y + 1.7, sz + 10), rgb(31, 95, 191), Enum.Material.SmoothPlastic)
	prompt(desk, "📽️ Ver la clase (diapositivas)", "Autoescuela", 0.2).Triggered:Connect(function(plr)
		ev:FireClient(plr, "slides", SLIDES)
	end)
	local t2 = prompt(desk, "📝 Test de práctica (30 min)", "Autoescuela · ilimitados", 0.4)
	t2.KeyboardKeyCode = Enum.KeyCode.R
	t2.UIOffset = Vector2.new(0, 70)
	t2.Triggered:Connect(function(plr)
		Exam.practice(plr)
	end)
end

-- ----------------------------- teórico -----------------------------
local function startTheory(plr: Player, cls: string?, practice: boolean?)
	local klass = cls or "B"
	local idx = {}
	for i = 1, #QUESTIONS do
		table.insert(idx, i)
	end
	for i = #idx, 2, -1 do
		local j = math.random(i)
		idx[i], idx[j] = idx[j], idx[i]
	end
	local qs = {}
	for i = 1, math.min(30, #idx) do
		table.insert(qs, idx[i])
	end
	-- te sienta en un puesto libre de la sala (los tests de práctica se hacen en la autoescuela)
	local seat: Seat? = nil
	for _, d in (if practice then {} else desks) :: { Seat } do
		if not d.Occupant then
			seat = d
			break
		end
	end
	local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
	if seat and h then
		if h.SeatPart then
			h.Sit = false
		end
		plr.Character:PivotTo(seat.CFrame + Vector3.new(0, 3, 0))
		task.defer(function()
			seat:Sit(h)
		end)
	end
	-- 15 minutos (la mitad del oficial) tras 15 s de instrucciones; se puede entregar a partir del minuto 10
	local BRIEF, DUR = (if practice then 3 else 15), (if practice then 30 * 60 else 15 * 60)
	theory[plr] = { qs = qs, deadline = os.clock() + BRIEF + DUR + 5, start = os.clock() + BRIEF, seat = seat, practice = practice == true, cls = klass }
	if not practice then
		plr:SetAttribute("MovilApagado", true)
		Jobs.say(plr, "📵 Has apagado el móvil y lo has guardado en la mochila. La puerta de la sala se cierra")
	end
	local deskN = if seat then table.find(desks, seat) else nil
	if seat then
		local scr = seat:FindFirstChild("Pantalla") :: ObjectValue?
		local sp = scr and scr.Value :: BasePart?
		if sp then
			for _, g in sp:GetChildren() do
				g:Destroy()
			end
			B.sign(sp, Enum.NormalId.Back, "Puesto " .. tostring(deskN) .. " · " .. plr.Name .. " · Teórico común " .. klass, rgb(15, 30, 60), rgb(255, 255, 255))
		end
	end
	local send = {}
	for _, i in qs do
		-- la respuesta correcta solo viaja al administrador
		table.insert(send, { QUESTIONS[i][1], QUESTIONS[i][2], if plr:GetAttribute("Admin") then QUESTIONS[i][3] else nil, QUESTIONS[i][4] })
	end
	local test = if practice then "Test de práctica" elseif klass == "B" or klass == "AM" then "Teórico común" else "Teórico específico"
	ev:FireClient(plr, "theory", send, DUR, { brief = BRIEF, test = test, cls = "Permiso " .. (CLASSNAME[klass] or klass), desk = if practice then "Autoescuela" else deskN, practice = practice == true })
	if practice then
		Jobs.say(plr, "📝 Test de práctica: 30 preguntas, 30 minutos. Al entregar verás tus fallos. ¡Puedes repetir todas las veces que quieras!")
	else
		Jobs.say(plr, "📝 Puesto " .. tostring(deskN or "-") .. ": escucha las instrucciones. 30 preguntas, 15 minutos. Apto con 3 fallos como máximo")
	end
end

local function grade(plr: Player, answers: any)
	local t = theory[plr]
	if not t then
		return
	end
	theory[plr] = nil
	local wrong = 0
	local review = {}
	for k, i in t.qs do
		local a = if typeof(answers) == "table" then answers[k] else nil
		if a ~= QUESTIONS[i][3] then
			wrong += 1
			table.insert(review, { k, QUESTIONS[i][1], QUESTIONS[i][2][QUESTIONS[i][3]], if typeof(a) == "number" then QUESTIONS[i][2][a] else "(sin responder)" })
		end
	end
	if t.practice then
		ev:FireClient(plr, "practiceResult", wrong <= 3, wrong, review)
		Jobs.say(plr, (if wrong <= 3 then "✅ Test de práctica: APTO con " else "❌ Test de práctica: NO APTO con ") .. wrong .. " fallos. ¡Repite cuando quieras!")
		return
	end
	-- de la sala se sale a partir del minuto 10 (el examen se puede entregar antes)
	local waitOut = math.max(0.3, t.start + 600 - os.clock())
	leaving[plr] = os.clock() + waitOut
	if waitOut > 1 then
		Jobs.say(plr, string.format("📝 Examen entregado. Podrás salir de la sala en %d:%02d (a partir del minuto 10). Quédate en tu puesto en silencio", math.floor(waitOut / 60), math.floor(waitOut % 60)))
	end
	-- 3 fallos como máximo; al administrador se le da por válido hasta con 9
	local ok = wrong <= (if plr:GetAttribute("Admin") then 9 else 3)
	ev:FireClient(plr, "result", ok, wrong)
	hist(plr, "Teórico " .. t.cls .. ": " .. (if ok then "APTO" else "NO APTO") .. " (" .. wrong .. " fallos)")
	if ok then
		plr:SetAttribute("Teorico", true)
		if plr:GetAttribute("Recuperar") then
			plr:SetAttribute("Recuperar", nil)
			plr:SetAttribute("Licencia", 8)
			Jobs.say(plr, "✅ APTO con " .. wrong .. " fallos. Has recuperado tu permiso con 8 puntos")
		else
			Jobs.say(plr, "✅ APTO en el teórico con " .. wrong .. " fallos. Ya puedes hacer el examen práctico (fuera, en la autoescuela)")
		end
	else
		Jobs.say(plr, "❌ NO APTO: " .. wrong .. " fallos. Pide otra cita para repetir")
	end
end

function Exam.practice(plr: Player)
	if theory[plr] then
		Jobs.say(plr, "Ya estás haciendo un test")
		return
	end
	startTheory(plr, "B", true)
end

-- ----------------------------- práctico -----------------------------
local ROUTE = {} :: { Vector3 }
local function buildRoute()
	-- recorrido por la ciudad: cruces y calles, con vuelta a la Jefatura
	local rc = W.roadCenter
	local pts = { { 0, 0 }, { 0, 2 }, { 2, 2 }, { 2, 4 }, { 4, 4 }, { 4, 1 }, { 1, 1 }, { 1, 5 }, { 0, 5 } }
	for _, p in pts do
		table.insert(ROUTE, Vector3.new(rc(p[1]), G, rc(p[2])))
	end
	table.insert(ROUTE, Vector3.new(POS.X + 10, G, POS.Z + 40))
end
-- examen de piloto: despegar del aeropuerto, pasar por 3 balizas en el aire y aterrizar en la pista
local AIR = { Vector3.new(800, G, -120), Vector3.new(500, G + 120, -500), Vector3.new(200, G + 120, -200), Vector3.new(560, G + 120, 300), Vector3.new(800, G, 100) }
-- precio de cada examen práctico (la tasa se paga siempre, también el administrador)
local PRICE = { AM = 100, B = 200, A = 150, C = 400, D = 500, P = 900 }

function Exam.startPractical(plr: Player, cls: string)
	if practical[plr] then
		return
	end
	-- el teórico se le puede convalidar al administrador; el práctico no se regala a nadie
	if not plr:GetAttribute("Teorico") and not plr:GetAttribute("Admin") then
		Jobs.say(plr, "Primero tienes que aprobar el examen teórico (pide cita en el mostrador)")
		return
	end
	if not plr:GetAttribute("Edad") and not plr:GetAttribute("Admin") then
		ev:FireClient(plr, "age")
		return
	end
	local okAge, why = ageAllows(plr, cls)
	if not okAge then
		Jobs.say(plr, why)
		return
	end
	if Drive.permits(plr)[cls] then
		Jobs.say(plr, "Ya tienes el permiso " .. cls)
		return
	end
	local examiner: string? = nil
	for _, n in EXAMINERS do
		if not busyEx[n] then
			examiner = n
			break
		end
	end
	if not examiner then
		Jobs.say(plr, "⏳ Los 5 examinadores están ocupados en este momento. Espera un poco y vuelve a intentarlo")
		return
	end
	local price = PRICE[cls] or 200
	local m = money(plr)
	if not m or m.Value < price then
		Jobs.say(plr, "💶 La tasa del examen práctico " .. cls .. " cuesta $" .. price)
		return
	end
	m.Value -= price
	Jobs.say(plr, "💶 Tasa del examen práctico pagada: $" .. price)
	local kind = if cls == "AM" then "moped" elseif cls == "A" then "moto" elseif cls == "C" then "truck" elseif cls == "D" then "bus" elseif cls == "P" then "plane" else "car"
	local cf = if cls == "P" then CFrame.new(800, G + 3.5, 150) else CFrame.new(POS.X - 20, G + 3, POS.Z + 62) * CFrame.Angles(0, -math.pi / 2, 0)
	if cls == "P" and plr.Character then
		plr.Character:PivotTo(cf + Vector3.new(0, 6, 0))
	end
	local v = Cars.spawn(kind, cf, rgb(250, 250, 250), "berlina", nil)
	v.school = true
	v.exam = true
	local sgn = B.part(v.model, Vector3.new(1.6, 1.6, 0.2), v.chassis.CFrame * CFrame.new(0, 4.6, 0), rgb(31, 95, 191), Enum.Material.SmoothPlastic, false)
	sgn.Massless = true
	sgn.CanCollide = false
	B.weld(v.chassis, sgn)
	B.sign(sgn, Enum.NormalId.Front, "L", rgb(31, 95, 191), rgb(255, 255, 255))
	B.sign(sgn, Enum.NormalId.Back, "AUTOESCUELA", rgb(31, 95, 191), rgb(255, 255, 255))
	if kind ~= "moto" and kind ~= "moped" and kind ~= "plane" then
		local door = B.part(v.model, Vector3.new(0.1, 1.4, 3.4), v.chassis.CFrame * CFrame.new(3.27, 1.6, -0.5), rgb(255, 255, 255), Enum.Material.SmoothPlastic, false)
		door.Massless = true
		door.CanCollide = false
		B.weld(v.chassis, door)
		jptLogo(door, Enum.NormalId.Right)
	end
	-- profesor de copiloto y examinador detrás (en la moto van en el coche de la autoescuela que te sigue: aquí van de pie en la parada)
	local npcs = {}
	if kind ~= "moto" and kind ~= "moped" and kind ~= "plane" then
		local prof = npc(v.chassis.CFrame * CFrame.new(1.4, 0.4, 1), rgb(31, 95, 191), "Profesor de autoescuela", v.model)
		local exa = npc(v.chassis.CFrame * CFrame.new(-1.2, 0.4, 4.5), rgb(60, 60, 66), "Examinador/a DGT · " .. examiner, v.model)
		for _, m in { prof, exa } do
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") then
					d.Anchored = false
					d.Massless = true
					d.CanCollide = false
					B.weld(v.chassis, d)
				end
			end
			table.insert(npcs, m)
		end
	end
	local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
	if h then
		v.seat:Sit(h)
	end
	local route = if cls == "P" then AIR else ROUTE
	busyEx[examiner] = plr
	practical[plr] = { v = v, step = 1, faults = {}, fatal = nil, deadline = os.clock() + 8 * 60, cls = cls, npcs = npcs, route = route, examiner = examiner }
	Jobs.say(plr, "📋 Te examina: " .. examiner .. " (DGT)")
	plr:SetAttribute("MisionPos", route[1])
	if cls == "P" then
		plr:SetAttribute("Mision", "✈️ Examen de piloto: rueda por la pista, despega, pasa las 3 balizas y aterriza")
		Jobs.say(plr, "👨‍✈️ Examinador: «Rodaje por la pista, despegue y siga las balizas. Aterrice suave al final.»")
	else
		plr:SetAttribute("Mision", "🚗 Examen práctico (" .. cls .. "): sigue la flecha. Cinturón (B), luces, intermitentes y límites")
		Jobs.say(plr, "👨‍🏫 Examinador: «Póngase el cinturón (B), arranque y siga las indicaciones. Cuando quiera.»")
	end
end

-- las infracciones durante el examen cuentan como faltas
function Exam.fault(plr: Player, why: string, pts: number): boolean
	local e = practical[plr]
	if not e then
		return false
	end
	if pts >= 4 then
		e.fatal = why
	else
		table.insert(e.faults, why)
	end
	Jobs.say(plr, "📋 Examinador anota: " .. why)
	return true
end
function Exam.inPractical(plr: Player): boolean
	return practical[plr] ~= nil
end

local function endPractical(plr: Player, ok: boolean, msg: string)
	local e = practical[plr]
	if not e then
		return
	end
	practical[plr] = nil
	busyEx[e.examiner] = nil
	hist(plr, "Práctico " .. e.cls .. " con " .. e.examiner .. ": " .. (if ok then "APTO" else "NO APTO"))
	plr:SetAttribute("MisionPos", nil)
	plr:SetAttribute("Mision", nil)
	if ok then
		local p = plr:GetAttribute("Permisos")
		local cur = if typeof(p) == "string" then p else ""
		plr:SetAttribute("Permisos", cur .. e.cls)
		plr:SetAttribute("Novel", true)
		if (plr:GetAttribute("Licencia") or 0) <= 0 or not plr:GetAttribute("LicenciaDada") then
			plr:SetAttribute("Licencia", 8)
			plr:SetAttribute("LicenciaDada", true)
		end
		Jobs.say(plr, "🪪 ¡APTO! Ya tienes el permiso " .. e.cls .. ". Empiezas con 8 puntos (novel). ¡Conduce con cuidado!")
	else
		Jobs.say(plr, "❌ NO APTO: " .. msg .. ". Puedes repetir el práctico cuando quieras")
	end
	ev:FireClient(plr, "practical", ok, msg)
	task.delay(1, function()
		local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
		if h and h.SeatPart == e.v.seat then
			h.Sit = false
			h.Jump = true
		end
		task.wait(0.3)
		Cars.remove(e.v)
	end)
end

function Exam.build(world: any)
	W = world
	folder = Instance.new("Folder")
	folder.Name = "Jefatura de Tráfico"
	folder.Parent = workspace
	ev = Instance.new("RemoteEvent")
	ev.Name = "Exam"
	ev.Parent = RS
	build()
	buildSchool()
	buildRoute()
	ev.OnServerEvent:Connect(function(plr: Player, what: any, data: any)
		if what == "age" then
			-- la edad se declara una sola vez (el administrador puede cambiarla)
			if (data == "menor" or data == "16" or data == "18") and (not plr:GetAttribute("Edad") or plr:GetAttribute("Admin")) then
				plr:SetAttribute("Edad", data)
				local _, why = ageAllows(plr, nil)
				Jobs.say(plr, if data == "18" then "🪪 Edad registrada: 18 o más. Ya puedes pedir cita para el teórico" elseif data == "16" then "🪪 Edad registrada: 16-17. Puedes sacarte el permiso de ciclomotor (AM)" else why)
			end
			return
		end
		if what == "cita" and typeof(data) == "string" and CLASSNAME[data] then
			if theory[plr] or typeof(plr:GetAttribute("CitaT")) == "number" then
				Jobs.say(plr, "Ya tienes una convocatoria")
				return
			end
			local okAge, why = ageAllows(plr, data)
			if not okAge then
				Jobs.say(plr, why)
				return
			end
			-- convocatorias cada media hora (hora del juego), con al menos media hora de margen
			local now = Lighting.ClockTime
			local slot = math.ceil((now + 0.5) * 2) / 2
			local wait = ((slot - now) % 24) * Config.DAY_MINUTES * 60 / 24
			plr:SetAttribute("Cita", slot % 24)
			plr:SetAttribute("CitaT", os.clock() + wait)
			plr:SetAttribute("CitaCls", data)
			plr:SetAttribute("CitaAviso", nil)
			Jobs.say(plr, string.format("📅 Convocatoria del teórico (%s): hoy a las %s. Tu nombre sale en la pantalla de convocatorias. Quédate en la Jefatura", CLASSNAME[data], clock(slot % 24)))
			return
		elseif what == "practice" then
			Exam.practice(plr)
			return
		end
		if what == "submit" then
			local t = theory[plr]
			-- no se puede entregar antes del minuto 10
			if t then
				grade(plr, data)
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(plr)
		theory[plr] = nil
		local e = practical[plr]
		if e then
			practical[plr] = nil
			busyEx[e.examiner] = nil
			Cars.remove(e.v)
		end
		myTicket[plr] = nil
	end)
end

local acc = 0
function Exam.update(dt: number)
	acc += dt
	if acc < 0.5 then
		return
	end
	acc = 0
	-- pantalla de turnos: llama al siguiente cada 6 segundos
	tickets.t += 0.5
	if tickets.t >= 6 and tickets.called < tickets.next then
		tickets.t = 0
		tickets.called += 1
		local desk = (tickets.called - 1) % 3 + 1
		if turnScreen then
			turnScreen.Text = string.format("TURNO A-%03d → MOSTRADOR %d", tickets.called, desk)
		end
		for p, n in myTicket do
			if n == tickets.called then
				Jobs.say(p, string.format("🔔 ¡Turno A-%03d! Pasa al mostrador %d", n, desk))
			end
		end
	end
	-- convocatorias: lista en la pantalla y examen a la hora
	local lines = { "CONVOCATORIAS TEÓRICO · " .. gameClock() }
	for _, plr in Players:GetPlayers() do
		local ct = plr:GetAttribute("CitaT")
		if typeof(ct) == "number" and not theory[plr] then
			local c = plr:GetAttribute("Cita")
			table.insert(lines, string.format("%s  %-14s %s", if typeof(c) == "number" then clock(c) else "--:--", string.sub(plr.Name, 1, 14), tostring(plr:GetAttribute("CitaCls") or "B")))
			local ch = plr.Character
			local near = ch ~= nil and (ch:GetPivot().Position - POS).Magnitude < 160
			if os.clock() >= ct then
				if near then
					local cls = plr:GetAttribute("CitaCls")
					plr:SetAttribute("CitaT", nil)
					plr:SetAttribute("Cita", nil)
					startTheory(plr, if typeof(cls) == "string" then cls else "B", false)
				elseif os.clock() > ct + 25 then
					plr:SetAttribute("CitaT", nil)
					plr:SetAttribute("Cita", nil)
					Jobs.say(plr, "⌛ Has perdido tu convocatoria del examen teórico: no estabas en la Jefatura. Pide otra")
				elseif not plr:GetAttribute("CitaAviso") then
					plr:SetAttribute("CitaAviso", true)
					Jobs.say(plr, "📅 ¡Es la hora de tu examen teórico! Ve a la Jefatura de Tráfico (☰ ▸ Viajar)")
				end
			end
		end
	end
	if sessScreen then
		if #lines == 1 then
			table.insert(lines, "Sin convocatorias. Saca número 🎫")
		end
		sessScreen.Text = table.concat(lines, "\n")
	end
	-- salida de la sala a partir del minuto 10
	for p, tOut in leaving do
		if os.clock() >= tOut then
			leaving[p] = nil
			p:SetAttribute("MovilApagado", nil)
			Jobs.say(p, "📱 Ya puedes salir de la sala y encender el móvil")
			local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.Sit = false
			end
			task.delay(0.3, function()
				if p.Character then
					p.Character:PivotTo(CFrame.new(POS.X, G + 4, POS.Z + 4))
				end
			end)
		end
	end
	-- la puerta de la sala se cierra mientras alguien hace el examen oficial
	local busy = next(leaving) ~= nil
	for _, t in theory do
		if not t.practice then
			busy = true
		end
	end
	if roomDoor then
		roomDoor.CanCollide = busy
		roomDoor.Transparency = if busy then 0 else 0.6
	end
	-- diapositivas de la autoescuela
	slideI += 1
	if slideLabel and slideI % 16 == 0 then
		local k = (slideI // 16) % #SLIDES + 1
		slideLabel.Text = SLIDES[k][1]
	end
	-- examen: si te levantas del puesto o sacas el móvil, se anula
	for plr, t in theory do
		local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
		if t.practice then
			continue
		elseif os.clock() - t.start > 3 and t.seat and (not h or h.SeatPart ~= t.seat) then
			theory[plr] = nil
			ev:FireClient(plr, "cancel")
			plr:SetAttribute("MovilApagado", nil)
			Jobs.say(plr, "❌ Examen anulado: te has levantado del puesto. Pide otra cita")
		elseif plr:GetAttribute("PhoneOpen") then
			theory[plr] = nil
			ev:FireClient(plr, "cancel")
			plr:SetAttribute("MovilApagado", nil)
			Jobs.say(plr, "❌ Examen anulado: está prohibido usar el móvil en el examen")
		end
	end
	for plr, t in theory do
		if os.clock() > t.deadline then
			grade(plr, {})
		end
	end
	-- práctico: puntos del recorrido, faltas y tiempo
	for plr, e in practical do
		local seat = e.v.seat
		local occ = seat.Occupant
		if not occ or occ.Parent ~= plr.Character then
			if os.clock() - (e.deadline - 8 * 60) > 3 then
				endPractical(plr, false, "has abandonado el vehículo")
			end
			continue
		end
		if e.fatal then
			endPractical(plr, false, "falta eliminatoria: " .. e.fatal)
			continue
		end
		if #e.faults >= 3 then
			endPractical(plr, false, "3 faltas: " .. table.concat(e.faults, ", "))
			continue
		end
		if os.clock() > e.deadline then
			endPractical(plr, false, "se ha acabado el tiempo")
			continue
		end
		local pos = e.v.chassis.CFrame.Position
		local route = e.route
		local tgt = route[e.step]
		local air = e.cls == "P"
		local near = if air then (pos - tgt).Magnitude < (if e.step == #route then 40 else 50) else Vector3.new(pos.X - tgt.X, 0, pos.Z - tgt.Z).Magnitude < 22
		if near then
			e.step += 1
			if e.step > #route then
				endPractical(plr, true, "")
			else
				plr:SetAttribute("MisionPos", route[e.step])
				local tips = { "Siga recto", "En el próximo cruce, gire con el intermitente", "Respete el semáforo", "Cuidado con los peatones", "Mantenga la distancia de seguridad" }
				Jobs.say(plr, "👨‍🏫 " .. tips[math.random(#tips)] .. " (" .. (e.step - 1) .. "/" .. #route .. ")")
			end
		end
	end
end

return Exam
