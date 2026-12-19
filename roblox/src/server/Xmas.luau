--!strict
-- Bahía Sol · modo Navidad:
--  · cuenta atrás para Navidad (25 dic), Año Nuevo (campanadas y 12 uvas) y Reyes (6 ene), con la hora de España
--  · Polo Norte: Papá Noel, el trineo con sus renos volando y la gran montaña de regalos
--  · Reyes Magos en la plaza del Ayuntamiento, con seguridad, cita previa y 1 minuto por persona
--  · árbol gigante y arcos de luces en la plaza, bola del reloj en Nochevieja y fuegos artificiales
-- Config.NAVIDAD: "auto" (del 20 de noviembre al 7 de enero), true (siempre) o false (nunca)
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local B = require(script.Parent:WaitForChild("Build"))
local rgb = B.rgb

local Xmas = {}
Xmas.say = function(_p: Player, _t: string) end
Xmas.pay = function(_p: Player, _n: number) end

-- ---------------- fechas (hora peninsular de España, UTC+1 en invierno) ----------------
local function days(y: number, m: number, d: number): number
	if m <= 2 then
		y -= 1
	end
	local era = math.floor(y / 400)
	local yoe = y - era * 400
	local mp = (m + 9) % 12
	local doy = math.floor((153 * mp + 2) / 5) + d - 1
	local doe = yoe * 365 + math.floor(yoe / 4) - math.floor(yoe / 100) + doy
	return era * 146097 + doe - 719468
end
local function stamp(y: number, m: number, d: number): number
	return days(y, m, d) * 86400 - 3600
end
Xmas.stamp = stamp

local GRACE = 150 -- segundos de fiesta después de llegar a cero
local override: { phase: string, t: number }? = nil

-- devuelve fase ("navidad", "nochevieja", "reyes" o "fuera"), hora objetivo, año nuevo y si la temporada está activa
function Xmas.phase(now: number): (string, number, number, boolean)
	local t = os.date("!*t", now + 3600) :: any
	local Y = if t.month >= 7 then t.year else t.year - 1
	local xmas, ny, reyes = stamp(Y, 12, 25), stamp(Y + 1, 1, 1), stamp(Y + 1, 1, 6)
	local season = now >= stamp(Y, 11, 20) and now < stamp(Y + 1, 1, 8)
	if Config.NAVIDAD == true then
		season = true
	elseif Config.NAVIDAD == false then
		season = false
	end
	if override then
		if now < override.t + GRACE then
			return override.phase, override.t, Y + 1, true
		end
		override = nil
	end
	if now < xmas + GRACE then
		return "navidad", xmas, Y + 1, season
	elseif now < ny + GRACE then
		return "nochevieja", ny, Y + 1, season
	elseif now < reyes + GRACE then
		return "reyes", reyes, Y + 1, season
	end
	return "fuera", stamp(Y + 1, 12, 25), Y + 2, season
end

-- ---------------- figuras ----------------
local folder: Folder
local function figure(parent: Instance, cf: CFrame, robe: Color3, skin: Color3, beard: Color3?, hat: string, name: string): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	local function p(size: Vector3, off: CFrame, col: Color3, mat: Enum.Material?): Part
		local q = B.part(m, size, cf * off, col, mat or Enum.Material.Fabric)
		q.CanCollide = false
		return q
	end
	p(Vector3.new(1.6, 3, 1.4), CFrame.new(-0.9, 1.5, 0), robe:Lerp(Color3.new(), 0.4))
	p(Vector3.new(1.6, 3, 1.4), CFrame.new(0.9, 1.5, 0), robe:Lerp(Color3.new(), 0.4))
	p(Vector3.new(4.2, 4.4, 2.4), CFrame.new(0, 5.2, 0), robe)
	p(Vector3.new(4.4, 0.6, 2.6), CFrame.new(0, 3.2, 0), rgb(230, 190, 60), Enum.Material.Metal)
	p(Vector3.new(1.2, 3.8, 1.3), CFrame.new(-2.7, 5, 0), robe)
	p(Vector3.new(1.2, 3.8, 1.3), CFrame.new(2.7, 5, 0), robe)
	p(Vector3.new(1, 1, 1), CFrame.new(-2.7, 2.8, 0), skin, Enum.Material.SmoothPlastic)
	p(Vector3.new(1, 1, 1), CFrame.new(2.7, 2.8, 0), skin, Enum.Material.SmoothPlastic)
	p(Vector3.new(4.8, 6.4, 0.3), CFrame.new(0, 4.6, 1.3), robe:Lerp(rgb(255, 255, 255), 0.15))
	p(Vector3.new(2.5, 2.5, 2.5), CFrame.new(0, 8.7, 0), skin, Enum.Material.SmoothPlastic)
	p(Vector3.new(0.35, 0.35, 0.1), CFrame.new(-0.55, 9, -1.27), rgb(25, 25, 30), Enum.Material.SmoothPlastic)
	p(Vector3.new(0.35, 0.35, 0.1), CFrame.new(0.55, 9, -1.27), rgb(25, 25, 30), Enum.Material.SmoothPlastic)
	if beard then
		p(Vector3.new(2.4, 2.2, 0.7), CFrame.new(0, 7.4, -1.2), beard)
		p(Vector3.new(1.6, 0.4, 0.3), CFrame.new(0, 8.25, -1.35), beard)
	end
	if hat == "corona" then
		local cr = p(Vector3.new(1.4, 2.8, 2.8), CFrame.new(0, 10.6, 0) * CFrame.Angles(0, 0, math.pi / 2), rgb(240, 200, 50), Enum.Material.Metal)
		cr.Shape = Enum.PartType.Cylinder
		for k = 0, 4 do
			local a = k * math.pi * 2 / 5
			p(Vector3.new(0.45, 0.9, 0.45), CFrame.new(math.cos(a) * 1.2, 11.6, math.sin(a) * 1.2), rgb(240, 200, 50), Enum.Material.Metal)
			p(Vector3.new(0.35, 0.35, 0.35), CFrame.new(math.cos(a) * 1.4, 10.6, math.sin(a) * 1.4), if k % 2 == 0 then rgb(220, 30, 60) else rgb(40, 120, 230), Enum.Material.Neon)
		end
	elseif hat == "noel" then
		p(Vector3.new(2.8, 0.6, 2.8), CFrame.new(0, 10, 0), rgb(250, 250, 250))
		p(Vector3.new(2.2, 1.6, 2.2), CFrame.new(0, 11, 0.2), rgb(200, 20, 30))
		p(Vector3.new(1.2, 1.4, 1.2), CFrame.new(0, 12, 0.8) * CFrame.Angles(0.5, 0, 0), rgb(200, 20, 30))
		local pom = p(Vector3.new(0.8, 0.8, 0.8), CFrame.new(0, 12.4, 1.5), rgb(255, 255, 255))
		pom.Shape = Enum.PartType.Ball
		p(Vector3.new(4.4, 0.5, 2.6), CFrame.new(0, 7.2, 0), rgb(250, 250, 250))
	elseif hat == "gorra" then
		p(Vector3.new(2.7, 0.8, 2.9), CFrame.new(0, 10.2, -0.2), rgb(20, 22, 30))
		p(Vector3.new(4.3, 1.2, 0.1), CFrame.new(0, 5.8, -1.25), rgb(240, 200, 40), Enum.Material.Neon)
	end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(160, 30)
	bb.StudsOffset = Vector3.new(0, 4, 0)
	bb.AlwaysOnTop = false
	bb.MaxDistance = 90
	local tl = Instance.new("TextLabel")
	tl.Size = UDim2.fromScale(1, 1)
	tl.BackgroundTransparency = 0.3
	tl.BackgroundColor3 = rgb(27, 16, 48)
	tl.TextColor3 = rgb(255, 230, 140)
	tl.TextScaled = true
	tl.Font = Enum.Font.GothamBold
	tl.Text = name
	tl.Parent = bb
	local head = m:GetChildren()[10] :: BasePart
	bb.Adornee = head
	bb.Parent = head
	return m
end

local function reindeer(parent: Instance, cf: CFrame, red: boolean): Model
	local m = Instance.new("Model")
	m.Name = if red then "Rudolph" else "Reno"
	m.Parent = parent
	local brown = rgb(120, 80, 48)
	local function p(size: Vector3, off: CFrame, col: Color3, mat: Enum.Material?): Part
		local q = B.part(m, size, cf * off, col, mat or Enum.Material.Fabric)
		q.CanCollide = false
		return q
	end
	p(Vector3.new(2.2, 2.2, 4.6), CFrame.new(0, 4, 0), brown)
	for _, o in { Vector3.new(-0.7, 0, -1.6), Vector3.new(0.7, 0, -1.6), Vector3.new(-0.7, 0, 1.6), Vector3.new(0.7, 0, 1.6) } do
		p(Vector3.new(0.6, 3, 0.6), CFrame.new(o.X, 1.5, o.Z), brown:Lerp(Color3.new(), 0.3))
	end
	p(Vector3.new(1, 2.4, 1), CFrame.new(0, 5.6, -2.2) * CFrame.Angles(-0.5, 0, 0), brown)
	p(Vector3.new(1.4, 1.4, 2.2), CFrame.new(0, 6.6, -3), brown)
	local nose = p(Vector3.new(0.7, 0.7, 0.7), CFrame.new(0, 6.5, -4.15), if red then rgb(255, 20, 20) else rgb(30, 20, 15), if red then Enum.Material.Neon else Enum.Material.SmoothPlastic)
	nose.Shape = Enum.PartType.Ball
	if red then
		local l = Instance.new("PointLight")
		l.Color = rgb(255, 40, 40)
		l.Range = 12
		l.Parent = nose
	end
	for _, s in { -1, 1 } do
		p(Vector3.new(0.3, 2.2, 0.3), CFrame.new(s * 0.6, 8.2, -2.7) * CFrame.Angles(0, 0, -s * 0.3), rgb(210, 180, 130), Enum.Material.Wood)
		p(Vector3.new(1.4, 0.3, 0.3), CFrame.new(s * 1.2, 8.8, -2.7), rgb(210, 180, 130), Enum.Material.Wood)
		p(Vector3.new(0.3, 0.3, 0.3), CFrame.new(s * 0.45, 6.9, -4.1), rgb(20, 20, 20), Enum.Material.SmoothPlastic)
	end
	p(Vector3.new(0.6, 0.6, 0.5), CFrame.new(0, 4.6, 2.5), rgb(250, 250, 245))
	p(Vector3.new(2.3, 0.4, 0.5), CFrame.new(0, 5, -1.4), rgb(200, 20, 30), Enum.Material.Fabric)
	return m
end

local function gift(parent: Instance, cf: CFrame, s: number, col: Color3?)
	local cols = { rgb(200, 30, 40), rgb(30, 120, 60), rgb(30, 90, 200), rgb(240, 190, 40), rgb(150, 50, 180), rgb(245, 245, 245) }
	local c = col or cols[math.random(1, #cols)]
	local rib = if c == rgb(240, 190, 40) then rgb(200, 30, 40) else rgb(240, 200, 60)
	local box = B.part(parent, Vector3.new(s, s * 0.85, s), cf, c, Enum.Material.SmoothPlastic)
	B.part(parent, Vector3.new(s + 0.05, s * 0.85 + 0.05, s * 0.18), cf, rib, Enum.Material.Fabric)
	B.part(parent, Vector3.new(s * 0.18, s * 0.85 + 0.05, s + 0.05), cf, rib, Enum.Material.Fabric)
	return box
end

local function sleigh(parent: Instance, cf: CFrame, withNoel: boolean): Model
	local m = Instance.new("Model")
	m.Name = "Trineo de Papá Noel"
	m.Parent = parent
	local function p(size: Vector3, off: CFrame, col: Color3, mat: Enum.Material?): Part
		local q = B.part(m, size, cf * off, col, mat or Enum.Material.SmoothPlastic)
		q.CanCollide = false
		return q
	end
	p(Vector3.new(7, 1.2, 11), CFrame.new(0, 2.2, 0), rgb(190, 20, 30), Enum.Material.Wood)
	p(Vector3.new(0.8, 3, 11), CFrame.new(-3.4, 3.6, 0), rgb(190, 20, 30), Enum.Material.Wood)
	p(Vector3.new(0.8, 3, 11), CFrame.new(3.4, 3.6, 0), rgb(190, 20, 30), Enum.Material.Wood)
	p(Vector3.new(7, 6, 1), CFrame.new(0, 5, 5), rgb(190, 20, 30), Enum.Material.Wood)
	p(Vector3.new(7, 2.4, 1), CFrame.new(0, 3.6, -5.4) * CFrame.Angles(-0.5, 0, 0), rgb(190, 20, 30), Enum.Material.Wood)
	p(Vector3.new(7.4, 0.4, 11.4), CFrame.new(0, 5.2, 0), rgb(240, 200, 60), Enum.Material.Metal)
	for _, x in { -2.8, 2.8 } do
		p(Vector3.new(0.4, 0.4, 13), CFrame.new(x, 0.2, 0), rgb(240, 200, 60), Enum.Material.Metal)
		p(Vector3.new(0.4, 2.4, 0.4), CFrame.new(x, 1.2, -3), rgb(240, 200, 60), Enum.Material.Metal)
		p(Vector3.new(0.4, 2.4, 0.4), CFrame.new(x, 1.2, 3), rgb(240, 200, 60), Enum.Material.Metal)
		p(Vector3.new(0.4, 2, 0.4), CFrame.new(x, 1.2, -6.8) * CFrame.Angles(0.8, 0, 0), rgb(240, 200, 60), Enum.Material.Metal)
	end
	local sack = p(Vector3.new(5, 5, 5), CFrame.new(0, 5.5, 2.8), rgb(150, 100, 60), Enum.Material.Fabric)
	sack.Shape = Enum.PartType.Ball
	for k = 1, 5 do
		gift(m, cf * CFrame.new(math.random() * 4 - 2, 6.5 + k * 0.4, 2 + math.random() * 2), 1.4)
	end
	if withNoel then
		figure(m, cf * CFrame.new(0, 1.6, -1.6), rgb(200, 20, 30), rgb(245, 205, 175), rgb(250, 250, 250), "noel", "Papá Noel")
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
		end
	end
	-- 4 parejas de renos y Rudolph delante
	for k = 0, 3 do
		for _, x in { -1.8, 1.8 } do
			reindeer(m, cf * CFrame.new(x, 0.6, -12 - k * 6.5), false)
		end
	end
	reindeer(m, cf * CFrame.new(0, 0.6, -38), true)
	for _, x in { -1.8, 1.8 } do
		local len = 30
		p(Vector3.new(0.15, 0.15, len), CFrame.new(x, 4.5, -6 - len / 2), rgb(240, 200, 60), Enum.Material.Metal)
	end
	m.PrimaryPart = m:GetChildren()[1] :: BasePart
	return m
end

local function tree(parent: Instance, base: Vector3, h: number)
	B.part(parent, Vector3.new(h * 0.08, h * 0.2, h * 0.08), CFrame.new(base + Vector3.new(0, h * 0.1, 0)), rgb(100, 60, 30), Enum.Material.Wood)
	local layers = 6
	for k = 0, layers - 1 do
		local w = h * 0.62 * (1 - k / layers)
		local cone = B.part(parent, Vector3.new(w, h * 0.16, w), CFrame.new(base + Vector3.new(0, h * 0.18 + k * h * 0.13, 0)), rgb(25, 110, 50), Enum.Material.Grass)
		cone.Shape = Enum.PartType.Ball
		local cols = { rgb(255, 40, 40), rgb(255, 210, 40), rgb(60, 140, 255), rgb(255, 255, 255), rgb(255, 120, 200) }
		for b = 1, 8 do
			local a = b * math.pi / 4 + k * 0.4
			local ball = B.part(parent, Vector3.new(1.2, 1.2, 1.2), CFrame.new(base + Vector3.new(math.cos(a) * w * 0.47, h * 0.18 + k * h * 0.13 - h * 0.03, math.sin(a) * w * 0.47)), cols[(b + k) % #cols + 1], Enum.Material.Neon)
			ball.Shape = Enum.PartType.Ball
			ball.CanCollide = false
		end
	end
	local star = B.part(parent, Vector3.new(h * 0.08, h * 0.08, h * 0.02), CFrame.new(base + Vector3.new(0, h * 1.0, 0)) * CFrame.Angles(0, 0, math.pi / 4), rgb(255, 220, 60), Enum.Material.Neon)
	B.part(parent, Vector3.new(h * 0.08, h * 0.08, h * 0.02), star.CFrame * CFrame.Angles(0, 0, math.pi / 4), rgb(255, 220, 60), Enum.Material.Neon)
	local l = Instance.new("PointLight")
	l.Range = 40
	l.Brightness = 2
	l.Color = rgb(255, 220, 140)
	l.Parent = star
	for k = 1, 10 do
		local a = k * math.pi / 5
		gift(parent, CFrame.new(base + Vector3.new(math.cos(a) * h * 0.3, 1.2, math.sin(a) * h * 0.3)) * CFrame.Angles(0, a, 0), 2 + math.random() * 1.5)
	end
end

local function guard(parent: Instance, cf: CFrame)
	figure(parent, cf, rgb(30, 34, 44), rgb(225, 185, 150), nil, "gorra", "Seguridad")
end

-- ---------------- citas: 1 minuto por persona ----------------
type Visit = { key: string, who: string, stand: CFrame, out: CFrame, cam: CFrame, queue: { Player }, cur: Player?, ends: number, offer: Player?, offerT: number, num: number }
local visits = {} :: { [string]: Visit }
local ev: RemoteEvent

local function tp(plr: Player, cf: CFrame)
	local ch = plr.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if hum and hum.SeatPart then
		local w = hum.SeatPart:FindFirstChild("SeatWeld")
		if w then
			w:Destroy()
		end
		hum.Sit = false
	end
	if ch then
		ch:PivotTo(cf)
	end
end

function Xmas.book(plr: Player, key: string)
	local v = visits[key]
	if not v then
		Xmas.say(plr, "Ahora mismo no hay citas con los Reyes: vuelve en temporada de Navidad")
		return
	end
	if v.cur == plr or v.offer == plr then
		Xmas.say(plr, "¡Ya es tu turno con " .. v.who .. "!")
		return
	end
	for i, p in v.queue do
		if p == plr then
			Xmas.say(plr, "📅 Ya tienes cita con " .. v.who .. ": vas el nº " .. i .. " de la cola")
			return
		end
	end
	table.insert(v.queue, plr)
	v.num += 1
	local busy = if v.cur or v.offer then math.max(0, v.ends - os.clock()) else 0
	local wait = (#v.queue - 1) * 70 + busy
	local ticket = string.format("%s-%03d", if key == "reyes" then "R" else "N", v.num)
	plr:SetAttribute("Cita_" .. key, ticket)
	Xmas.say(plr, string.format("📅 Cita con %s · ticket %s · te toca en unos %d min. Te avisamos: no hace falta esperar en la cola", v.who, ticket, math.max(1, math.ceil(wait / 60))))
end

local function finish(v: Visit, timeout: boolean)
	local p = v.cur
	v.cur = nil
	if p and p.Parent then
		tp(p, v.out)
		ev:FireClient(p, "end", v.key, timeout)
		Xmas.say(p, if timeout then "⌛ Se acabó tu minuto. Seguridad te acompaña a la salida" else "👋 ¡Gracias por tu visita! Seguridad te acompaña a la salida")
		p:SetAttribute("Cita_" .. v.key, nil)
	end
end

local function start(v: Visit, p: Player)
	v.offer = nil
	v.cur = p
	v.ends = os.clock() + 60
	tp(p, v.stand)
	ev:FireClient(p, "start", v.key, 60, v.cam)
end

local function visitTick()
	local now = os.clock()
	for _, v in visits do
		if v.cur then
			if not v.cur.Parent then
				v.cur = nil
			elseif now >= v.ends then
				finish(v, true)
			end
		elseif v.offer then
			if not v.offer.Parent then
				v.offer = nil
			elseif now >= v.offerT then
				Xmas.say(v.offer, "⌛ No has llegado a tiempo y has perdido tu turno con " .. v.who .. ". Puedes pedir otra cita")
				v.offer:SetAttribute("Cita_" .. v.key, nil)
				ev:FireClient(v.offer, "lost", v.key)
				v.offer = nil
			end
		elseif #v.queue > 0 then
			local p = table.remove(v.queue, 1) :: Player
			if p.Parent then
				v.offer = p
				v.offerT = now + 30
				v.ends = now + 90
				ev:FireClient(p, "turn", v.key, v.who)
			end
		end
	end
end

-- ---------------- fuegos artificiales ----------------
type Fx = { p: BasePart, t: number, v: Vector3, boom: boolean }
local fx = {} :: { Fx }
local fwUntil, fwT = 0, 0
local fwAt = Vector3.zero
local function rocket()
	local cols = { rgb(255, 60, 60), rgb(255, 210, 40), rgb(60, 200, 255), rgb(120, 255, 120), rgb(255, 120, 230), rgb(255, 255, 255) }
	local c = cols[math.random(1, #cols)]
	local p = B.part(folder, Vector3.new(0.6, 1.6, 0.6), CFrame.new(fwAt + Vector3.new(math.random(-40, 40), 1, math.random(-10, 40))), c, Enum.Material.Neon)
	p.CanCollide = false
	table.insert(fx, { p = p, t = 0, v = Vector3.new(math.random(-6, 6), 75 + math.random() * 25, math.random(-6, 6)), boom = false })
end
local function fxStep(dt: number)
	if os.clock() < fwUntil then
		fwT += dt
		if fwT > 0.45 then
			fwT = 0
			rocket()
		end
	end
	for i = #fx, 1, -1 do
		local f = fx[i]
		f.t += dt
		if not f.boom then
			f.v -= Vector3.new(0, 32 * dt, 0)
			f.p.CFrame += f.v * dt
			if f.t > 1.7 then
				f.boom = true
				f.p.Transparency = 1
				local pe = Instance.new("ParticleEmitter")
				pe.Color = ColorSequence.new(f.p.Color)
				pe.LightEmission = 1
				pe.Speed = NumberRange.new(28, 40)
				pe.SpreadAngle = Vector2.new(180, 180)
				pe.Lifetime = NumberRange.new(1, 1.8)
				pe.Size = NumberSequence.new(1.2, 0)
				pe.Drag = 2
				pe.Rate = 0
				pe.Parent = f.p
				pcall(function()
					pe:Emit(90)
				end)
				local l = Instance.new("PointLight")
				l.Color = f.p.Color
				l.Range = 60
				l.Brightness = 4
				l.Parent = f.p
				if Config.SOUNDS.fireworks ~= "" then
					local s = Instance.new("Sound")
					s.SoundId = Config.SOUNDS.fireworks
					s.Volume = 0.8
					s.RollOffMaxDistance = 600
					s.Parent = f.p
					s:Play()
				end
			end
		elseif f.t > 4.5 then
			f.p:Destroy()
			table.remove(fx, i)
		end
	end
end
function Xmas.fireworks(at: Vector3, seconds: number)
	fwAt = at
	fwUntil = os.clock() + seconds
end

-- ---------------- construcción ----------------
local plaza = Vector3.zero
local ball: BasePart?
local ballBase = 0
local flyer: Model?
local flyC, flyR, flyH, flyA = Vector3.zero, 140, 60, 0
local poloC = Vector3.zero
local cityUntil = 0
local giftsFolder: Folder?
local opened = {} :: { [Player]: boolean }
local seasonOn = false

local function promptOn(p: BasePart, action: string, object: string, cb: (Player) -> ())
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText = action
	pr.ObjectText = object
	pr.HoldDuration = 0.3
	pr.MaxActivationDistance = 12
	pr.RequiresLineOfSight = false
	pr.Parent = p
	pr.Triggered:Connect(cb)
end

local function buildPolo(polo: any)
	local f = Instance.new("Folder")
	f.Name = "Navidad Polo Norte"
	f.Parent = folder
	local c, top, inward, h = polo.c :: Vector3, polo.top :: number, polo.inward :: Vector3, polo.house :: Vector3
	poloC = c
	local side = inward:Cross(Vector3.yAxis).Unit
	-- Papá Noel delante de su casa, en su sillón, con un elfo de seguridad
	local seatPos = Vector3.new(h.X, top, h.Z + 26)
	local look = seatPos + Vector3.new(0, 0, 10)
	B.part(f, Vector3.new(24, 1, 16), CFrame.new(seatPos + Vector3.new(0, 0.5, 0)), rgb(160, 20, 30), Enum.Material.Fabric)
	B.part(f, Vector3.new(7, 9, 2), CFrame.lookAt(seatPos + Vector3.new(0, 5.5, -2.5), look + Vector3.new(0, 5.5, -2.5)), rgb(150, 20, 30), Enum.Material.Fabric)
	B.part(f, Vector3.new(7.6, 1, 2.4), CFrame.lookAt(seatPos + Vector3.new(0, 10.3, -2.5), look + Vector3.new(0, 10.3, -2.5)), rgb(240, 200, 60), Enum.Material.Metal)
	figure(f, CFrame.lookAt(seatPos + Vector3.new(0, 1, 0), look + Vector3.new(0, 1, 0)), rgb(200, 20, 30), rgb(245, 205, 175), rgb(250, 250, 250), "noel", "Papá Noel")
	for _, x in { -9, 9 } do
		guard(f, CFrame.lookAt(seatPos + Vector3.new(x, 1, 6), look + Vector3.new(x, 1, 6)))
	end
	-- mostrador de citas
	local desk = B.part(f, Vector3.new(8, 3.6, 2), CFrame.new(seatPos + Vector3.new(16, 1.8, 14)), rgb(120, 80, 40), Enum.Material.Wood)
	local ds = B.part(f, Vector3.new(8, 2, 0.3), CFrame.new(seatPos + Vector3.new(16, 5.2, 14)), rgb(200, 20, 30), Enum.Material.SmoothPlastic)
	B.sign(ds, Enum.NormalId.Back, "📅 CITA CON PAPÁ NOEL", rgb(200, 20, 30), rgb(255, 255, 255))
	promptOn(desk, "📅 Pedir cita", "Papá Noel (1 minuto)", function(p)
		Xmas.book(p, "noel")
	end)
	visits.noel = {
		key = "noel",
		who = "Papá Noel",
		stand = CFrame.lookAt(seatPos + Vector3.new(0, 3.5, 7), seatPos + Vector3.new(0, 3.5, 0)),
		out = CFrame.new(seatPos + Vector3.new(16, 3.5, 22)),
		cam = CFrame.lookAt(seatPos + Vector3.new(0, 7, 22), seatPos + Vector3.new(0, 5, 2)),
		queue = {},
		cur = nil,
		ends = 0,
		offer = nil,
		offerT = 0,
		num = 0,
	}
	-- trineo aparcado para fotos y el trineo que vuela con Papá Noel
	local park = c - side * 95
	sleigh(f, CFrame.lookAt(park + Vector3.new(0, top, 0), park + Vector3.new(0, top, 0) + inward), false)
	local sg = B.part(f, Vector3.new(16, 3, 0.4), CFrame.new(park.X, top + 9, park.Z) * CFrame.new(-side * 8), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
	B.sign(sg, Enum.NormalId.Back, "🦌 LOS RENOS DE PAPÁ NOEL", rgb(255, 255, 255), rgb(200, 20, 30))
	B.sign(sg, Enum.NormalId.Front, "🦌 LOS RENOS DE PAPÁ NOEL", rgb(255, 255, 255), rgb(200, 20, 30))
	flyC = Vector3.new(c.X, top, c.Z)
	flyH = top + 70
	flyer = sleigh(f, CFrame.new(c + Vector3.new(0, flyH, 0)), true)
	-- la gran montaña de regalos
	local g = c + side * 95
	local gf = Instance.new("Folder")
	gf.Name = "Montaña de regalos"
	gf.Parent = f
	for layer = 0, 6 do
		local n = 7 - layer
		for i = 1, n do
			for j = 1, n do
				if math.random() < 0.9 then
					local s = 3 + math.random() * 1.2
					gift(gf, CFrame.new(g.X + (i - (n + 1) / 2) * 4.4, top + layer * 3.7 + s * 0.42, g.Z + (j - (n + 1) / 2) * 4.4) * CFrame.Angles(0, math.random() * 0.6, 0), s)
				end
			end
		end
	end
	local big = gift(gf, CFrame.new(g.X, top + 7 * 3.7 + 4, g.Z), 9, rgb(200, 30, 40))
	for _, a in { 0.6, -0.6 } do
		local bow = B.part(gf, Vector3.new(3, 2.2, 0.6), CFrame.new(big.CFrame.Position + Vector3.new(0, 4.8, 0)) * CFrame.Angles(0, 0, a) * CFrame.new(a * 2, 0, 0), rgb(240, 200, 60), Enum.Material.Fabric)
		bow.CanCollide = false
	end
	local gs = B.part(f, Vector3.new(30, 4, 0.4), CFrame.new(g.X, top + 40, g.Z), rgb(200, 20, 30), Enum.Material.SmoothPlastic)
	B.sign(gs, Enum.NormalId.Back, "🎁 LA GRAN MONTAÑA DE REGALOS", rgb(200, 20, 30), rgb(255, 255, 255))
	B.sign(gs, Enum.NormalId.Front, "🎁 LA GRAN MONTAÑA DE REGALOS", rgb(200, 20, 30), rgb(255, 255, 255))
	-- nieve que cae
	local sn = B.part(f, Vector3.new(polo.r * 1.6, 1, polo.r * 1.6), CFrame.new(c.X, top + 90, c.Z), rgb(255, 255, 255))
	sn.Transparency = 1
	sn.CanCollide = false
	local pe = Instance.new("ParticleEmitter")
	pe.Rate = 220
	pe.Lifetime = NumberRange.new(9, 12)
	pe.Speed = NumberRange.new(8, 12)
	pe.Size = NumberSequence.new(0.35)
	pe.EmissionDirection = Enum.NormalId.Bottom
	pe.SpreadAngle = Vector2.new(12, 12)
	pe.Color = ColorSequence.new(rgb(255, 255, 255))
	pe.LightEmission = 0.4
	pe.Parent = sn
end

local function arch(parent: Instance, a: Vector3, b: Vector3, y: number)
	local mid = (a + b) / 2
	local len = (b - a).Magnitude
	local cf = CFrame.lookAt(Vector3.new(mid.X, y + 16, mid.Z), Vector3.new(b.X, y + 16, b.Z))
	B.part(parent, Vector3.new(0.5, 16, 0.5), CFrame.new(a.X, y + 8, a.Z), rgb(60, 60, 70), Enum.Material.Metal)
	B.part(parent, Vector3.new(0.5, 16, 0.5), CFrame.new(b.X, y + 8, b.Z), rgb(60, 60, 70), Enum.Material.Metal)
	local bar = B.part(parent, Vector3.new(0.5, 0.5, len), cf, rgb(255, 220, 140), Enum.Material.Neon)
	bar.CanCollide = false
	local cols = { rgb(255, 60, 60), rgb(255, 220, 80), rgb(80, 200, 255), rgb(255, 255, 255) }
	for k = 1, 7 do
		local d = (k / 8 - 0.5) * len
		local orn = B.part(parent, Vector3.new(1.4, 1.4, 1.4), cf * CFrame.new(0, -1.4 - (k % 2) * 0.8, d), cols[k % #cols + 1], Enum.Material.Neon)
		orn.Shape = Enum.PartType.Ball
		orn.CanCollide = false
	end
	local st = B.part(parent, Vector3.new(0.4, 3, 3), cf * CFrame.new(0, 1.8, 0) * CFrame.Angles(math.pi / 4, 0, 0), rgb(255, 220, 60), Enum.Material.Neon)
	st.CanCollide = false
	local l = Instance.new("PointLight")
	l.Range = 26
	l.Color = rgb(255, 220, 160)
	l.Parent = st
end

local function buildCity(world: any)
	local f = Instance.new("Folder")
	f.Name = "Navidad Ciudad"
	f.Parent = folder
	plaza = world.plaza :: Vector3
	local bx, y, bz = plaza.X, plaza.Y, plaza.Z
	tree(f, Vector3.new(bx - 26, y, bz + 10), 34)
	-- arcos de luces en las cuatro calles de la plaza
	local C = Config.CITY
	local off = C.BLOCK / 2 + C.ROAD / 2
	for _, s in { -1, 1 } do
		for _, d in { -30, 0, 30 } do
			arch(f, Vector3.new(bx + s * off - C.ROAD / 2, 0, bz + d), Vector3.new(bx + s * off + C.ROAD / 2, 0, bz + d), y)
			arch(f, Vector3.new(bx + d, 0, bz + s * off - C.ROAD / 2), Vector3.new(bx + d, 0, bz + s * off + C.ROAD / 2), y)
		end
	end
	-- bola del reloj del Ayuntamiento (baja en los últimos segundos del año)
	B.part(f, Vector3.new(0.6, 10, 0.6), CFrame.new(bx, y + 57, bz - 22), rgb(80, 80, 90), Enum.Material.Metal)
	ballBase = y + 53
	local bl = B.part(f, Vector3.new(4, 4, 4), CFrame.new(bx, ballBase + 8, bz - 22), rgb(240, 200, 60), Enum.Material.Neon)
	bl.Shape = Enum.PartType.Ball
	bl.CanCollide = false
	ball = bl
	-- carpa de los Reyes Magos, con seguridad y cita previa
	local sc = Vector3.new(bx + 30, y, bz + 6)
	local tf = Instance.new("Folder")
	tf.Name = "Reyes Magos"
	tf.Parent = f
	local W, D = 22, 18
	B.part(tf, Vector3.new(W, 1, D), CFrame.new(sc + Vector3.new(0, 0.5, 0)), rgb(150, 20, 40), Enum.Material.Fabric)
	B.part(tf, Vector3.new(W + 2, 0.6, D + 2), CFrame.new(sc + Vector3.new(0, 14, 0)), rgb(240, 200, 60), Enum.Material.Fabric)
	for _, z in { -D / 2, D / 2 } do
		for _, x in { -W / 2, W / 2 } do
			B.part(tf, Vector3.new(0.8, 14, 0.8), CFrame.new(sc + Vector3.new(x, 7, z)), rgb(240, 200, 60), Enum.Material.Metal)
		end
	end
	-- paredes de seguridad (solo se entra con cita: te acompañan dentro)
	local function wall(size: Vector3, pos: Vector3)
		local w = B.part(tf, size, CFrame.new(sc + pos), rgb(120, 20, 40), Enum.Material.Fabric)
		w.Transparency = 0.15
	end
	wall(Vector3.new(0.6, 10, D), Vector3.new(W / 2, 5, 0))
	wall(Vector3.new(W, 10, 0.6), Vector3.new(0, 5, -D / 2))
	wall(Vector3.new(W, 10, 0.6), Vector3.new(0, 5, D / 2))
	local front = B.part(tf, Vector3.new(0.6, 4, D), CFrame.new(sc + Vector3.new(-W / 2, 2, 0)), rgb(240, 200, 60), Enum.Material.Metal)
	front.Transparency = 0.3
	local inv = B.part(tf, Vector3.new(0.6, 14, D), CFrame.new(sc + Vector3.new(-W / 2, 7, 0)), rgb(255, 255, 255))
	inv.Transparency = 1
	local sg = B.part(tf, Vector3.new(20, 3, 0.4), CFrame.new(sc + Vector3.new(-W / 2 - 0.4, 16.5, 0)) * CFrame.Angles(0, math.pi / 2, 0), rgb(120, 20, 60), Enum.Material.SmoothPlastic)
	B.sign(sg, Enum.NormalId.Back, "👑 SS. MM. LOS REYES MAGOS DE ORIENTE", rgb(120, 20, 60), rgb(255, 220, 120))
	B.sign(sg, Enum.NormalId.Front, "👑 SS. MM. LOS REYES MAGOS DE ORIENTE", rgb(120, 20, 60), rgb(255, 220, 120))
	-- tronos y los tres Reyes
	local kings = {
		{ "Melchor", rgb(200, 160, 40), rgb(240, 205, 175), rgb(245, 245, 245) },
		{ "Gaspar", rgb(40, 120, 70), rgb(235, 195, 160), rgb(140, 80, 40) },
		{ "Baltasar", rgb(110, 30, 120), rgb(120, 80, 55), rgb(25, 20, 20) },
	}
	for k, kd in kings do
		local z = (k - 2) * 6
		local base = sc + Vector3.new(W / 2 - 4, 1, z)
		local face = base + Vector3.new(-10, 0, 0)
		B.part(tf, Vector3.new(2, 10, 5.4), CFrame.new(base + Vector3.new(2.2, 5, 0)), rgb(240, 200, 60), Enum.Material.Metal)
		B.part(tf, Vector3.new(1, 1, 1), CFrame.new(base + Vector3.new(2.2, 10.6, 0)), rgb(220, 30, 60), Enum.Material.Neon)
		figure(tf, CFrame.lookAt(base, face), kd[2], kd[3], kd[4], "corona", kd[1])
	end
	-- seguridad en la entrada y mostrador de cita previa
	for _, z in { -D / 2 - 2, D / 2 + 2 } do
		guard(tf, CFrame.lookAt(sc + Vector3.new(-W / 2 - 2, 1, z), sc + Vector3.new(-W / 2 - 20, 1, z)))
	end
	local desk = B.part(tf, Vector3.new(2, 3.6, 8), CFrame.new(sc + Vector3.new(-W / 2 - 8, 1.8, D / 2 + 8)), rgb(120, 80, 40), Enum.Material.Wood)
	local ds = B.part(tf, Vector3.new(0.3, 2, 8), CFrame.new(sc + Vector3.new(-W / 2 - 8, 5.2, D / 2 + 8)), rgb(120, 20, 60), Enum.Material.SmoothPlastic)
	B.sign(ds, Enum.NormalId.Left, "📅 CITA CON LOS REYES", rgb(120, 20, 60), rgb(255, 220, 120))
	guard(tf, CFrame.lookAt(sc + Vector3.new(-W / 2 - 5.5, 1, D / 2 + 8), sc + Vector3.new(-W / 2 - 20, 1, D / 2 + 8)))
	promptOn(desk, "📅 Pedir cita", "Reyes Magos (1 minuto)", function(p)
		Xmas.book(p, "reyes")
	end)
	visits.reyes = {
		key = "reyes",
		who = "los Reyes Magos",
		stand = CFrame.lookAt(sc + Vector3.new(W / 2 - 12, 4, 0), sc + Vector3.new(W / 2, 4, 0)),
		out = CFrame.new(sc + Vector3.new(-W / 2 - 14, 4, 0)),
		cam = CFrame.lookAt(sc + Vector3.new(-W / 2 + 1, 8, 0), sc + Vector3.new(W / 2 - 4, 5, 0)),
		queue = {},
		cur = nil,
		ends = 0,
		offer = nil,
		offerT = 0,
		num = 0,
	}
	local gfold = Instance.new("Folder")
	gfold.Name = "Regalos"
	gfold.Parent = f
	giftsFolder = gfold
end

local lastPhase, lastT = "", 0
local done = {} :: { [string]: boolean }
local function celebrate(phase: string, year: number)
	if phase == "navidad" then
		for _, p in Players:GetPlayers() do
			Xmas.say(p, "🎄 ¡FELIZ NAVIDAD! Papá Noel ha dejado regalos bajo el árbol de la plaza del Ayuntamiento")
		end
		-- Papá Noel vuela sobre la ciudad y deja regalos
		cityUntil = os.clock() + 180
		table.clear(opened)
		local gf = giftsFolder
		if gf then
			gf:ClearAllChildren()
			for k = 1, 12 do
				local a = k * math.pi / 6
				local b = gift(gf, CFrame.new(plaza + Vector3.new(-26 + math.cos(a) * 14, 1.6, 10 + math.sin(a) * 14)), 2.6)
				promptOn(b, "🎁 Abrir regalo", "Regalo de Papá Noel", function(p)
					if opened[p] then
						Xmas.say(p, "🎁 Ya has abierto tu regalo de Navidad")
						return
					end
					opened[p] = true
					local wish = p:GetAttribute("Carta_noel")
					Xmas.pay(p, 300)
					Xmas.say(p, "🎁 ¡Papá Noel te ha traído $300" .. (if typeof(wish) == "string" then " y " .. wish .. " (en miniatura 😄)" else "") .. "!")
				end)
			end
		end
		Xmas.fireworks(plaza, 60)
	elseif phase == "nochevieja" then
		-- las campanadas suenan en cada jugador; después, fuegos durante 2 minutos
		task.delay(36, function()
			Xmas.fireworks(plaza, 120)
			for _, p in Players:GetPlayers() do
				Xmas.say(p, "🎆 ¡FELIZ AÑO NUEVO " .. year .. "! ¡Que se cumplan todos tus deseos!")
			end
		end)
	elseif phase == "reyes" then
		for _, p in Players:GetPlayers() do
			local wish = p:GetAttribute("Carta_reyes")
			local bad = p:GetAttribute("Portado_reyes") == 3
			Xmas.pay(p, 500)
			Xmas.say(p, "👑 ¡Han llegado los Reyes Magos! Te han traído $500" .. (if typeof(wish) == "string" then " y " .. wish else "") .. (if bad then " … y un poco de carbón dulce 🪨" else "") .. " 🎁")
		end
		Xmas.fireworks(plaza, 45)
	end
end

function Xmas.build(world: any, islands: any)
	folder = Instance.new("Folder")
	folder.Name = "Navidad"
	folder.Parent = workspace
	ev = Instance.new("RemoteEvent")
	ev.Name = "Fiesta"
	ev.Parent = RS
	local now = os.time()
	local phase, target, year, on = Xmas.phase(now)
	seasonOn = on
	RS:SetAttribute("Fiesta", phase)
	RS:SetAttribute("FiestaT", target)
	RS:SetAttribute("FiestaAnio", year)
	RS:SetAttribute("FiestaOn", on)
	if islands and islands.polo then
		buildPolo(islands.polo)
	end
	if on then
		buildCity(world)
	end
	ev.OnServerEvent:Connect(function(plr: Player, what: string, a: any, b: any)
		if what == "book" and (a == "reyes" or a == "noel") then
			Xmas.book(plr, a)
		elseif what == "go" then
			local v = visits[a]
			if v and v.offer == plr then
				start(v, plr)
			end
		elseif what == "skip" then
			local v = visits[a]
			if v and v.offer == plr then
				v.offer = nil
				plr:SetAttribute("Cita_" .. v.key, nil)
				Xmas.say(plr, "Has pasado tu turno. Puedes pedir otra cita cuando quieras")
			end
		elseif what == "pick" then
			local v = visits[a]
			if v and v.cur == plr and typeof(b) == "table" then
				if typeof(b.regalo) == "string" and #b.regalo < 60 then
					plr:SetAttribute("Carta_" .. v.key, b.regalo)
				end
				if typeof(b.portado) == "number" then
					plr:SetAttribute("Portado_" .. v.key, b.portado)
				end
			end
		elseif what == "done" then
			local v = visits[a]
			if v and v.cur == plr then
				finish(v, false)
			end
		elseif what == "uvas" then
			local key = "uvas" .. tostring(RS:GetAttribute("FiestaT"))
			if typeof(a) == "number" and a >= 12 and plr:GetAttribute("Uvas") ~= key then
				plr:SetAttribute("Uvas", key)
				Xmas.pay(plr, 120)
				Xmas.say(plr, "🍇 ¡Te has comido las 12 uvas! +$120 y buena suerte todo el año")
			end
		elseif what == "polo" then
			local cf = islands and islands.travel and islands.travel["Isla Polo Norte"]
			if cf then
				tp(plr, cf)
			end
		elseif what == "plaza" then
			tp(plr, CFrame.new(plaza + Vector3.new(0, 4, 40)))
		elseif what == "test" and plr:GetAttribute("Admin") and (a == "navidad" or a == "nochevieja" or a == "reyes") then
			-- prueba para el creador: la fiesta llega en 20 segundos
			override = { phase = a, t = os.time() + 20 }
			if not seasonOn then
				seasonOn = true
				RS:SetAttribute("FiestaOn", true)
				buildCity(world)
			end
			Xmas.say(plr, "🧪 Prueba: " .. a .. " en 20 segundos")
		end
	end)
	Players.PlayerRemoving:Connect(function(p)
		opened[p] = nil
	end)
end

local acc = 0
function Xmas.update(dt: number)
	fxStep(dt)
	-- trineo volando: en círculos sobre el Polo Norte, y sobre la ciudad al llegar la Navidad
	local fl = flyer
	if fl then
		flyA += dt * 0.22
		local over = os.clock() < cityUntil
		local c = if over then Vector3.new(plaza.X, 0, plaza.Z) else flyC
		local h = if over then plaza.Y + 70 else flyH
		local r = if over then 90 else flyR
		local pos = Vector3.new(c.X + math.cos(flyA) * r, h + math.sin(flyA * 3) * 4, c.Z + math.sin(flyA) * r)
		local ahead = Vector3.new(c.X + math.cos(flyA + 0.05) * r, pos.Y, c.Z + math.sin(flyA + 0.05) * r)
		fl:PivotTo(CFrame.lookAt(pos, ahead))
	end
	acc += dt
	if acc < 0.5 then
		return
	end
	acc = 0
	visitTick()
	local now = os.time()
	local phase, target, year, on = Xmas.phase(now)
	if phase ~= lastPhase or target ~= lastT then
		lastPhase, lastT = phase, target
		RS:SetAttribute("Fiesta", phase)
		RS:SetAttribute("FiestaT", target)
		RS:SetAttribute("FiestaAnio", year)
	end
	if on ~= RS:GetAttribute("FiestaOn") and on then
		RS:SetAttribute("FiestaOn", true)
	end
	-- la bola del reloj baja en los últimos 15 s del año
	local bl = ball
	if bl then
		local rem = target - now
		local hgt = if phase ~= "nochevieja" or rem > 15 then 8 elseif rem > 0 then rem / 15 * 8 else 0
		local bp = bl.CFrame.Position
		bl.CFrame = CFrame.new(bp.X, ballBase + hgt, bp.Z)
	end
	local key = phase .. target
	if (on or seasonOn) and now >= target and not done[key] and phase ~= "fuera" then
		done[key] = true
		celebrate(phase, year)
	end
end

return Xmas
