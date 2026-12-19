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
local theory = {} :: { [Player]: { qs: { number }, deadline: number, start: number, seat: Seat? } }
local desks = {} :: { Seat }
local practical = {} :: { [Player]: { v: any, step: number, faults: { string }, fatal: string?, deadline: number, cls: string, npcs: { Instance }, route: { Vector3 } } }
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
	local cita = prompt(desk, "Pedir cita examen teórico", "Cita previa", 0.5)
	cita.MaxActivationDistance = 16
	cita.Triggered:Connect(function(plr)
		if theory[plr] then
			return
		end
		if not plr:GetAttribute("Edad") and not plr:GetAttribute("Admin") then
			ev:FireClient(plr, "age")
			return
		end
		local okAge, why = ageAllows(plr, nil)
		if not okAge then
			Jobs.say(plr, why)
			return
		end
		local now = Lighting.ClockTime
		local h = math.floor(now) + 2
		plr:SetAttribute("Cita", h % 24)
		Jobs.say(plr, "📅 Cita para el examen teórico: hoy a las " .. clock(h % 24) .. ". Quédate en la Jefatura: a esa hora te sentarán en un puesto")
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
	Exam.travel = CFrame.new(x, y + 3, z + 60)
end

-- ----------------------------- teórico -----------------------------
local function startTheory(plr: Player)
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
	-- te sienta en un puesto libre de la sala
	local seat: Seat? = nil
	for _, d in desks do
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
	local BRIEF, DUR = 15, 15 * 60
	theory[plr] = { qs = qs, deadline = os.clock() + BRIEF + DUR + 5, start = os.clock() + BRIEF, seat = seat }
	local deskN = if seat then table.find(desks, seat) else nil
	if seat then
		local scr = seat:FindFirstChild("Pantalla") :: ObjectValue?
		local sp = scr and scr.Value :: BasePart?
		if sp then
			for _, g in sp:GetChildren() do
				g:Destroy()
			end
			B.sign(sp, Enum.NormalId.Back, "Puesto " .. tostring(deskN) .. " · " .. plr.Name .. " · Teórico común B", rgb(15, 30, 60), rgb(255, 255, 255))
		end
	end
	local send = {}
	for _, i in qs do
		-- la respuesta correcta solo viaja al administrador
		table.insert(send, { QUESTIONS[i][1], QUESTIONS[i][2], if plr:GetAttribute("Admin") then QUESTIONS[i][3] else nil, QUESTIONS[i][4] })
	end
	ev:FireClient(plr, "theory", send, DUR, { brief = BRIEF, test = "Teórico común", cls = "Permiso B", desk = deskN })
	Jobs.say(plr, "📝 Puesto " .. tostring(deskN or "-") .. ": escucha las instrucciones. 30 preguntas, 15 minutos. Apto con 3 fallos como máximo")
end

local function grade(plr: Player, answers: any)
	local t = theory[plr]
	if not t then
		return
	end
	theory[plr] = nil
	local wrong = 0
	for k, i in t.qs do
		local a = if typeof(answers) == "table" then answers[k] else nil
		if a ~= QUESTIONS[i][3] then
			wrong += 1
		end
	end
	-- 3 fallos como máximo; al administrador se le da por válido hasta con 9
	local ok = wrong <= (if plr:GetAttribute("Admin") then 9 else 3)
	ev:FireClient(plr, "result", ok, wrong)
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
		local exa = npc(v.chassis.CFrame * CFrame.new(-1.2, 0.4, 4.5), rgb(60, 60, 66), "Examinador DGT", v.model)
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
	practical[plr] = { v = v, step = 1, faults = {}, fatal = nil, deadline = os.clock() + 8 * 60, cls = cls, npcs = npcs, route = route }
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
		if what == "submit" then
			local t = theory[plr]
			-- no se puede entregar antes del minuto 10
			if t and os.clock() - t.start >= 600 - 2 then
				grade(plr, data)
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(plr)
		theory[plr] = nil
		local e = practical[plr]
		if e then
			practical[plr] = nil
			Cars.remove(e.v)
		end
	end)
end

local acc = 0
local lastHour = -1
function Exam.update(dt: number)
	acc += dt
	if acc < 0.5 then
		return
	end
	acc = 0
	-- convocatoria: al llegar la hora de la cita, examina a todos los que están en la sala
	local hour = math.floor(Lighting.ClockTime)
	local newHour = hour ~= lastHour
	lastHour = hour
	for _, plr in Players:GetPlayers() do
		local c = plr:GetAttribute("Cita")
		if typeof(c) == "number" and not theory[plr] then
			local ch = plr.Character
			local near = ch ~= nil and (ch:GetPivot().Position - POS).Magnitude < 160
			if c == hour and near then
				plr:SetAttribute("Cita", nil)
				startTheory(plr)
			elseif newHour and hour == (c + 1) % 24 then
				plr:SetAttribute("Cita", nil)
				Jobs.say(plr, "⌛ Has perdido tu cita del examen teórico: no estabas en la Jefatura. Pide otra")
			elseif newHour and c == hour and not near then
				Jobs.say(plr, "📅 ¡Es la hora de tu examen teórico! Ve a la Jefatura de Tráfico (☰ ▸ Viajar)")
			end
		end
	end
	-- examen: si te levantas del puesto o sacas el móvil, se anula
	for plr, t in theory do
		local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
		if os.clock() - t.start > 3 and t.seat and (not h or h.SeatPart ~= t.seat) then
			theory[plr] = nil
			ev:FireClient(plr, "cancel")
			Jobs.say(plr, "❌ Examen anulado: te has levantado del puesto. Pide otra cita")
		elseif plr:GetAttribute("PhoneOpen") then
			theory[plr] = nil
			ev:FireClient(plr, "cancel")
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
