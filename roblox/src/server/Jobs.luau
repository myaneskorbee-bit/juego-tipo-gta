--!strict
-- Bahía Sol · trabajos y ley: policía, bombero, banquero, conductor, piloto y azafato/a.
-- Estrellas de "buscado" por delitos, la policía arresta y lleva a la cárcel, atraco al banco, incendios y sueldos.
local Players = game:GetService("Players")
local Teams = game:GetService("Teams")
local RS = game:GetService("ReplicatedStorage")
local World = require(script.Parent:WaitForChild("World"))
local B = require(script.Parent:WaitForChild("Build"))
local rgb = B.rgb

local Jobs = {}
local notify: RemoteEvent

local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local JOBS = Config.JOBS
local POL = Config.POLICE_TEAMS
local function isCop(p: Player): boolean
	return p.Team ~= nil and POL[p.Team.Name] == true
end
Jobs.isCop = isCop
-- permiso para entrar en una profesión (lo pone la tienda: dinero, Robux o prueba gratis)
Jobs.access = nil :: ((Player, any) -> (boolean, string?))?
Jobs.teamOf = {} :: { [string]: Team }
Jobs.onNews = nil :: ((string) -> ())?
local function news(t: string)
	if Jobs.onNews then
		Jobs.onNews(t)
	end
end
local teamOf = {} :: { [string]: Team }
local iconOf = {} :: { [Team]: string }

local function say(plr: Player, text: string)
	notify:FireClient(plr, text)
end
Jobs.say = say

local function sayCops(text: string)
	for _, p in Players:GetPlayers() do
		if isCop(p) then
			notify:FireClient(p, text)
		end
	end
end
local function sayTeam(teamName: string, text: string)
	for _, p in Players:GetPlayers() do
		if p.Team and p.Team.Name == teamName then
			say(p, text)
		end
	end
end
Jobs.sayTeam = sayTeam

local function stat(plr: Player, name: string): IntValue?
	local ls = plr:FindFirstChild("leaderstats")
	local v = ls and ls:FindFirstChild(name)
	return if v and v:IsA("IntValue") then v else nil
end

-- la deuda nunca pasa de $200: las multas que no puedes pagar se quedan ahí
Jobs.MAX_DEBT = 200
function Jobs.pay(plr: Player, n: number)
	local m = stat(plr, "Dinero")
	if m then
		m.Value = math.max(-Jobs.MAX_DEBT, m.Value + n)
	end
end

local function nameTag(plr: Player)
	local ch = plr.Character
	local head = ch and ch:FindFirstChild("Head")
	if not head then
		return
	end
	local old = head:FindFirstChild("Trabajo")
	if old then
		old:Destroy()
	end
	local t = plr.Team
	if not t or t.Name == "Ciudadanos" then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Name = "Trabajo"
	bb.Size = UDim2.fromOffset(150, 28)
	bb.StudsOffset = Vector3.new(0, 2.6, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 90
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundColor3 = t.TeamColor.Color
	l.BackgroundTransparency = 0.15
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextScaled = true
	l.Font = Enum.Font.GothamBold
	l.Text = (iconOf[t] or "") .. " " .. t.Name
	l.Parent = bb
	bb.Parent = head
end

-- estrellas de "buscado": se puede arrestar al que tenga alguna
local function setStars(plr: Player, n: number)
	local s = stat(plr, "Estrellas")
	if not s then
		return
	end
	s.Value = math.clamp(n, 0, 5)
	local ch = plr.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	if hrp then
		local pr = hrp:FindFirstChild("Arrestar") :: ProximityPrompt?
		if s.Value > 0 and not pr then
			local np = Instance.new("ProximityPrompt")
			np.Name = "Arrestar"
			np.ActionText = "Arrestar"
			np.ObjectText = plr.DisplayName .. " (buscado)"
			np.HoldDuration = 0.8
			np.MaxActivationDistance = 10
			np.RequiresLineOfSight = false
			np.KeyboardKeyCode = Enum.KeyCode.R
			np.Parent = hrp
			np.Triggered:Connect(function(cop: Player)
				Jobs.arrest(cop, plr)
			end)
		elseif s.Value == 0 and pr then
			pr:Destroy()
		end
	end
end

function Jobs.addStar(plr: Player, n: number, why: string)
	if plr:GetAttribute("JailUntil") then
		return
	end
	local s = stat(plr, "Estrellas")
	if not s then
		return
	end
	setStars(plr, s.Value + n)
	plr:SetAttribute("LastCrime", os.clock())
	say(plr, "⭐ " .. why .. ". La policía te busca (" .. s.Value .. " estrellas)")
	sayCops("🚨 " .. plr.DisplayName .. " está buscado: " .. why)
end

local function toJail(plr: Player)
	local ch = plr.Character
	local h = ch and ch:FindFirstChildOfClass("Humanoid")
	if h then
		h.Sit = false
		local sp = h.SeatPart
		if sp then
			local w = sp:FindFirstChild("SeatWeld")
			if w then
				w:Destroy()
			end
		end
	end
	task.wait(0.2)
	if plr.Character then
		plr.Character:PivotTo(World.spots.jail)
	end
end

function Jobs.arrest(cop: Player, plr: Player)
	if cop == plr then
		return
	end
	if not isCop(cop) then
		say(cop, "Solo la policía puede arrestar. Hazte policía en la comisaría")
		return
	end
	local s = stat(plr, "Estrellas")
	if not s or s.Value == 0 then
		return
	end
	local secs = 20 * s.Value
	setStars(plr, 0)
	plr:SetAttribute("JailUntil", workspace:GetServerTimeNow() + secs)
	Jobs.pay(cop, 100)
	say(cop, "👮 Has arrestado a " .. plr.DisplayName .. ". +$100")
	news("La policía detiene a un sospechoso en Bahía Sol")
	say(plr, "🚔 Te ha arrestado " .. cop.DisplayName .. ". Estarás " .. secs .. " s en el calabozo")
	task.spawn(toJail, plr)
end

-- detención por una patrulla automática
function Jobs.npcArrest(plr: Player)
	local s = stat(plr, "Estrellas")
	if not s or s.Value == 0 or plr:GetAttribute("JailUntil") then
		return
	end
	local secs = 20 * s.Value
	setStars(plr, 0)
	plr:SetAttribute("JailUntil", workspace:GetServerTimeNow() + secs)
	news("Una patrulla de la Policía detiene a un sospechoso tras una persecución")
	say(plr, "🚔 ¡Detenido por la patrulla! Estarás " .. secs .. " s en el calabozo")
	task.spawn(toJail, plr)
end

-- ---------------- incendios ----------------
local fireOn: BasePart? = nil
local fireT = 0
local function startFire()
	if fireOn then
		return
	end
	local list = {}
	local isla = workspace:FindFirstChild("Isla")
	if not isla then
		return
	end
	for _, m in isla:GetChildren() do
		if m:IsA("Model") and m.Name == "Edificio" then
			table.insert(list, m)
		end
	end
	if #list == 0 then
		return
	end
	local b = list[math.random(#list)]
	local core = b:FindFirstChildWhichIsA("BasePart")
	if not core then
		return
	end
	-- el fuego sale por la fachada (ventanas de delante y azotea), donde se ve bien
	local cf, sz = core.CFrame, core.Size
	local flames = {}
	for _, off in { Vector3.new(0, sz.Y / 2, 0), Vector3.new(-sz.X / 4, sz.Y * 0.2, sz.Z / 2 + 0.5), Vector3.new(sz.X / 4, -sz.Y * 0.1, sz.Z / 2 + 0.5) } do
		local fp = Instance.new("Part")
		fp.Anchored = true
		fp.CanCollide = false
		fp.Transparency = 1
		fp.Size = Vector3.new(4, 4, 4)
		fp.CFrame = cf + off
		fp.Name = "Llamas"
		fp.Parent = core
		local ff = Instance.new("Fire")
		ff.Size = 18
		ff.Heat = 18
		ff.Parent = fp
		local l = Instance.new("PointLight")
		l.Color = Color3.fromRGB(255, 120, 30)
		l.Range = 40
		l.Brightness = 3
		l.Parent = fp
		table.insert(flames, fp)
	end
	fireOn = core
	fireT = 150
	local f = Instance.new("Fire")
	f.Size = 25
	f.Heat = 20
	f.Name = "Incendio"
	f.Parent = flames[2]
	local s = Instance.new("Smoke")
	s.Name = "Humo"
	s.Size = 20
	s.RiseVelocity = 12
	s.Parent = flames[1]
	-- punto para apagar: en la acera, delante del edificio
	local ground = Instance.new("Part")
	ground.Anchored = true
	ground.CanCollide = false
	ground.Transparency = 1
	ground.Size = Vector3.new(2, 2, 2)
	ground.Name = "Llamas"
	ground.CFrame = CFrame.new(cf.X, cf.Y - sz.Y / 2 + 3, cf.Z + sz.Z / 2 + 8)
	ground.Parent = core
	local gf = Instance.new("Fire")
	gf.Size = 6
	gf.Parent = ground
	table.insert(flames, ground)
	local pr = Instance.new("ProximityPrompt")
	pr.Name = "Apagar"
	pr.ActionText = "Apagar el fuego"
	pr.ObjectText = "Incendio"
	pr.HoldDuration = 3
	pr.MaxActivationDistance = 30
	pr.RequiresLineOfSight = false
	pr.Parent = ground
	-- mientras mantienes pulsado, sale agua de la manguera hacia el fuego
	local hoses = {} :: { [Player]: Instance }
	pr.PromptButtonHoldBegan:Connect(function(plr: Player)
		local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not root then
			return
		end
		local a0 = Instance.new("Attachment")
		a0.Parent = root
		local e = Instance.new("ParticleEmitter")
		e.Color = ColorSequence.new(Color3.fromRGB(170, 210, 255))
		e.Size = NumberSequence.new(0.6, 2)
		e.Transparency = NumberSequence.new(0.2, 1)
		e.Speed = NumberRange.new(60, 70)
		e.Lifetime = NumberRange.new(0.6, 0.9)
		e.Rate = 200
		e.SpreadAngle = Vector2.new(6, 6)
		e.Acceleration = Vector3.new(0, -30, 0)
		e.EmissionDirection = Enum.NormalId.Front
		e.Parent = a0
		a0.WorldCFrame = CFrame.lookAt(root.Position + Vector3.new(0, 1, 0), flames[1].Position)
		hoses[plr] = a0
	end)
	pr.PromptButtonHoldEnded:Connect(function(plr: Player)
		local h = hoses[plr]
		if h then
			h:Destroy()
			hoses[plr] = nil
		end
	end)
	pr.Triggered:Connect(function(plr: Player)
		local h = hoses[plr]
		if h then
			task.delay(1.5, function()
				h:Destroy()
			end)
			hoses[plr] = nil
		end
		for _, fp in flames do
			local ff = fp:FindFirstChildOfClass("Fire")
			if ff then
				ff:Destroy()
			end
			local sm = Instance.new("Smoke")
			sm.Color = Color3.fromRGB(200, 200, 200)
			sm.Size = 12
			sm.Parent = fp
			game:GetService("Debris"):AddItem(fp, 12)
		end
		local isF = plr.Team and plr.Team.Name == "Bomberos"
		Jobs.pay(plr, if isF then 150 else 30)
		say(plr, "🧯 ¡Fuego apagado! +$" .. (if isF then 150 else 30))
		Jobs.stopFire()
	end)
	for _, p in Players:GetPlayers() do
		say(p, "🔥 ¡Incendio en un edificio de la ciudad! Bomberos, salid ya (mira el humo)")
		news("ÚLTIMA HORA: incendio en un edificio del centro. Los bomberos ya van de camino")
	end
end
function Jobs.stopFire()
	local c = fireOn
	if c then
		for _, n in { "Incendio", "Humo", "Apagar" } do
			local x = c:FindFirstChild(n)
			if x then
				x:Destroy()
			end
		end
		for _, x in c:GetChildren() do
			if x.Name == "Llamas" and x:FindFirstChildOfClass("Fire") then
				x:Destroy()
			end
		end
	end
	fireOn = nil
end

-- ---------------- construcción ----------------
local function promptPart(cf: CFrame, action: string, object: string, hold: number, dist: number): ProximityPrompt
	local p = B.part(workspace, Vector3.new(1, 1, 1), cf, rgb(255, 255, 255))
	p.Transparency = 1
	p.CanCollide = false
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText = action
	pr.ObjectText = object
	pr.HoldDuration = hold
	pr.MaxActivationDistance = dist
	pr.RequiresLineOfSight = false
	pr.Parent = p
	return pr
end

local robCD = 0
local workCD = {} :: { [Player]: number }

function Jobs.build()
	notify = Instance.new("RemoteEvent")
	notify.Name = "Notify"
	notify.Parent = RS
	for _, j in JOBS do
		local t = Instance.new("Team")
		t.Name = j.team
		t.TeamColor = BrickColor.new(j.color)
		t.AutoAssignable = j.key == "CIUDADANO"
		t.Parent = Teams
		teamOf[j.key] = t
		iconOf[t] = j.icon
		Jobs.teamOf[j.key] = t
	end
	-- quioscos para hacerte de cada trabajo (o dejarlo); también desde el menú del teléfono
	for _, k in World.spots.jobs do
		local t = teamOf[k.job]
		if t then
			local pr = promptPart(k.cf, "Trabajar de " .. string.lower(k.job), t.Name, 0.5, 10)
			pr.Triggered:Connect(function(plr: Player)
				Jobs.join(plr, k.job)
			end)
		end
	end
	-- atraco al banco
	local rob = promptPart(World.spots.vault, "Atracar el banco", "Cámara acorazada", 4, 10)
	rob.Triggered:Connect(function(plr: Player)
		if isCop(plr) or (plr.Team and plr.Team.Name == "Banqueros") then
			say(plr, "Con tu uniforme no puedes atracar el banco")
			return
		end
		if os.clock() < robCD then
			say(plr, "La cámara está vacía. Vuelve dentro de " .. math.ceil(robCD - os.clock()) .. " s")
			return
		end
		robCD = os.clock() + 180
		Jobs.pay(plr, 500)
		Jobs.addStar(plr, 3, "Atraco al Banco del Sol")
		sayTeam("Banqueros", "🚨 ¡Están atracando el Banco del Sol!")
		news("ÚLTIMA HORA: atraco en el Banco del Sol. La policía busca a los ladrones")
	end)
	-- banquero: atender en el mostrador
	local desk = promptPart(World.spots.vault * CFrame.new(0, 0, 19), "Atender clientes", "Mostrador", 2, 10)
	desk.Triggered:Connect(function(plr: Player)
		if not (plr.Team and plr.Team.Name == "Banqueros") then
			say(plr, "Hazte banquero en el quiosco verde de la puerta del banco")
			return
		end
		if (workCD[plr] or 0) > os.clock() then
			return
		end
		workCD[plr] = os.clock() + 8
		Jobs.pay(plr, 15)
		say(plr, "🏦 Has atendido a un cliente. +$15")
	end)
end

function Jobs.jobOf(key: string): any
	for _, j in JOBS do
		if j.key == key then
			return j
		end
	end
	return nil
end
function Jobs.join(plr: Player, key: string)
	local t = teamOf[key]
	local j = Jobs.jobOf(key)
	if not t or not j then
		return
	end
	if plr.Team == t or key == "CIUDADANO" then
		plr.Team = teamOf.CIUDADANO
		say(plr, "Has dejado el trabajo. Vuelves a ser ciudadano")
		nameTag(plr)
		return
	end
	if plr:GetAttribute("JailUntil") then
		say(plr, "Desde el calabozo no puedes cambiar de trabajo")
		return
	end
	if POL[t.Name] and (stat(plr, "Estrellas") :: IntValue).Value > 0 then
		say(plr, "No puedes ser agente si te están buscando")
		return
	end
	if Jobs.access then
		local ok, msg = Jobs.access(plr, j)
		if not ok then
			say(plr, msg or "Todavía no tienes esta profesión")
			return
		end
	end
	plr.Team = t
	say(plr, j.icon .. " ¡Ahora trabajas de " .. string.lower(key) .. "! Cobras $" .. j.pay .. " cada minuto")
	nameTag(plr)
end

function Jobs.setup(plr: Player)
	local ls = plr:WaitForChild("leaderstats")
	local s = Instance.new("IntValue")
	s.Name = "Estrellas"
	s.Value = 0
	s.Parent = ls
	plr.Team = teamOf.CIUDADANO
	plr.CharacterAdded:Connect(function()
		task.wait(0.5)
		nameTag(plr)
		setStars(plr, s.Value)
		if plr:GetAttribute("JailUntil") then
			task.spawn(toJail, plr)
		end
	end)
end

local acc, salaryT, decayT, fireTimer = 0, 0, 0, 120
function Jobs.update(dt: number)
	acc += dt
	if acc < 1 then
		return
	end
	local step = acc
	acc = 0
	-- salida del calabozo
	local now = workspace:GetServerTimeNow()
	for _, p in Players:GetPlayers() do
		local j = p:GetAttribute("JailUntil")
		if j and now >= j then
			p:SetAttribute("JailUntil", nil)
			if p.Character then
				p.Character:PivotTo(World.spots.jailExit)
			end
			say(p, "🔓 Has cumplido tu condena. ¡Pórtate bien!")
		end
	end
	-- sueldo cada minuto
	salaryT += step
	if salaryT >= 60 then
		salaryT = 0
		for _, p in Players:GetPlayers() do
			local j = nil
			for _, jj in JOBS do
				if p.Team and jj.team == p.Team.Name then
					j = jj
				end
			end
			if j and j.pay > 0 and not p:GetAttribute("JailUntil") then
				Jobs.pay(p, j.pay)
				say(p, "💶 Sueldo de " .. j.team .. ": +$" .. j.pay)
			end
		end
	end
	-- las estrellas bajan si pasas un rato sin delitos
	decayT += step
	if decayT >= 20 then
		decayT = 0
		for _, p in Players:GetPlayers() do
			local s = stat(p, "Estrellas")
			local last = p:GetAttribute("LastCrime") or 0
			if s and s.Value > 0 and os.clock() - last > 90 then
				setStars(p, s.Value - 1)
				p:SetAttribute("LastCrime", os.clock())
				if s.Value == 0 then
					say(p, "La policía ha dejado de buscarte")
				end
			end
		end
	end
	-- incendios cada 2–3 minutos
	if fireOn then
		fireT -= step
		if fireT <= 0 then
			Jobs.stopFire()
		end
	else
		fireTimer -= step
		if fireTimer <= 0 then
			fireTimer = 120 + math.random() * 60
			startFire()
		end
	end
end

-- llamada de emergencia desde el teléfono
function Jobs.emergency(plr: Player, kind: string)
	local ch = plr.Character
	local pos = ch and ch:GetPivot().Position or Vector3.zero
	local where = string.format("(%d, %d)", math.floor(pos.X), math.floor(pos.Z))
	if kind == "policia" then
		sayCops("📞 112: " .. plr.DisplayName .. " pide ayuda a la policía en " .. where)
	elseif kind == "bomberos" then
		sayTeam("Bomberos", "📞 112: " .. plr.DisplayName .. " avisa de un fuego en " .. where)
	else
		sayTeam("Médicos", "📞 112: " .. plr.DisplayName .. " necesita una ambulancia en " .. where)
		sayTeam("Bomberos", "📞 112: " .. plr.DisplayName .. " necesita ayuda sanitaria en " .. where)
	end
	say(plr, "📞 112: hemos recibido tu llamada. Ya va una unidad de camino")
end

return Jobs
