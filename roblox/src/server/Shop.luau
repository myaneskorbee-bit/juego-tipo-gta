--!strict
-- Bahía Sol · datos guardados, tienda y personajes.
-- Guarda dinero, permisos, puntos, coches, profesiones compradas y personaje (DataStore; en Studio activa
-- "Permitir acceso de Studio a los servicios de API" en Configuración del juego > Seguridad para probarlo).
-- Profesiones: gratis, con dinero del juego o con Robux (pase de juego) y prueba gratis de 10 minutos.
-- Dinero con Robux: productos para desarrolladores. Concesionario: compra modelos y diseña su color.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local MPS = game:GetService("MarketplaceService")
local DSS = game:GetService("DataStoreService")
local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local B = require(script.Parent:WaitForChild("Build"))
local Jobs = require(script.Parent:WaitForChild("Jobs"))
local Cars = require(script.Parent:WaitForChild("Cars"))
local rgb = B.rgb

local Shop = {}
local ev: RemoteEvent
local store: any = nil
local data = {} :: { [Player]: any }
local myCar = {} :: { [Player]: any }
Shop.spawnAt = nil :: CFrame?

local function money(plr: Player): IntValue?
	local ls = plr:FindFirstChild("leaderstats")
	local m = ls and ls:FindFirstChild("Dinero")
	return if m and m:IsA("IntValue") then m else nil
end
local function jobByKey(key: string): any
	for _, j in Config.JOBS do
		if j.key == key then
			return j
		end
	end
	return nil
end
local function ownsPass(plr: Player, id: number): boolean
	if id <= 0 then
		return false
	end
	local ok, res = pcall(function()
		return MPS:UserOwnsGamePassAsync(plr.UserId, id)
	end)
	return ok and res == true
end

function Shop.dataOf(plr: Player): any
	return data[plr]
end
Shop.houseInfo = nil :: ((Player) -> any)?
-- estado que ve el menú del jugador
local function push(plr: Player)
	local d = data[plr]
	if not d then
		return
	end
	local jobs = {}
	for _, j in Config.JOBS do
		local owned = j.tier == "free" or d.jobs[j.key] == true or (j.tier == "robux" and ownsPass(plr, j.pass or 0))
		local trial = d.trial[j.key]
		table.insert(jobs, { key = j.key, icon = j.icon, tier = j.tier, price = j.price, robux = j.robux or 0, pay = j.pay, owned = owned, trialLeft = if typeof(trial) == "number" then math.max(0, math.floor(trial - os.time())) else -1 })
	end
	ev:FireClient(plr, "state", { cars = d.cars, jobs = jobs, char = d.char, robuxMoney = Config.ROBUX_MONEY, inv = d.inv, house = if Shop.houseInfo then Shop.houseInfo(plr) else nil })
end
Shop.push = push

-- ¿puede entrar en esta profesión?
function Shop.access(plr: Player, j: any): (boolean, string?)
	local d = data[plr]
	if not d then
		return false, "Cargando tus datos…"
	end
	if j.tier == "free" or d.jobs[j.key] then
		return true, nil
	end
	if j.tier == "robux" and ownsPass(plr, j.pass or 0) then
		return true, nil
	end
	-- prueba gratis de 10 minutos (una vez por profesión de Robux)
	if j.tier == "robux" then
		local t = d.trial[j.key]
		if t == nil then
			d.trial[j.key] = os.time() + Config.TRIAL_MINUTES * 60
			push(plr)
			return true, nil
		elseif typeof(t) == "number" and t > os.time() then
			return true, nil
		end
		return false, "Se acabó tu prueba gratis de " .. j.key .. ". Cómprala en el menú ▸ Trabajos (" .. (if (j.pass or 0) > 0 then j.robux .. " Robux" else "$" .. j.price) .. ")"
	end
	-- profesiones de dinero: se compran en el quiosco si tienes suficiente
	local m = money(plr)
	if m and m.Value >= j.price then
		m.Value -= j.price
		d.jobs[j.key] = true
		push(plr)
		return true, nil
	end
	return false, "Para ser " .. string.lower(j.key) .. " necesitas $" .. j.price .. ". ¡Trabaja en otras profesiones para ahorrar!"
end

-- personajes: aplica colores, altura y sombrero; 0 = tu propio avatar
local function applyChar(plr: Player)
	local d = data[plr]
	local ch = plr.Character
	local h = ch and ch:FindFirstChildOfClass("Humanoid")
	if not d or not h or not ch then
		return
	end
	local old = ch:FindFirstChild("SombreroBS")
	if old then
		old:Destroy()
	end
	if d.char == 0 then
		local ok, desc = pcall(function()
			return Players:GetHumanoidDescriptionFromUserId(math.max(1, plr.UserId))
		end)
		if ok and desc then
			pcall(function()
				h:ApplyDescription(desc)
			end)
		end
		return
	end
	local c = Config.CHARACTERS[d.char]
	if not c then
		return
	end
	local ok, desc = pcall(function()
		return h:GetAppliedDescription()
	end)
	if ok and desc then
		local dd = desc:Clone()
		local skin = rgb(c.skin[1], c.skin[2], c.skin[3])
		local sh = rgb(c.shirt[1], c.shirt[2], c.shirt[3])
		local pa = rgb(c.pants[1], c.pants[2], c.pants[3])
		dd.HeadColor, dd.LeftArmColor, dd.RightArmColor = skin, skin, skin
		dd.TorsoColor, dd.LeftLegColor, dd.RightLegColor = sh, pa, pa
		dd.Shirt, dd.Pants, dd.GraphicTShirt = 0, 0, 0
		dd.HatAccessory, dd.HairAccessory, dd.BackAccessory, dd.FaceAccessory = "", "", "", ""
		dd.HeightScale = c.h
		pcall(function()
			h:ApplyDescription(dd)
		end)
	end
	-- sombrero hecho con piezas
	local head = ch:FindFirstChild("Head") :: BasePart?
	if not head then
		return
	end
	local hm = Instance.new("Model")
	hm.Name = "SombreroBS"
	hm.Parent = ch
	local col = rgb(c.hatC[1], c.hatC[2], c.hatC[3])
	local function hp(size: Vector3, off: CFrame, shape: Enum.PartType?)
		local p = Instance.new("Part")
		p.Size = size
		p.Color = col
		p.Material = Enum.Material.SmoothPlastic
		p.CanCollide = false
		p.Massless = true
		if shape then
			p.Shape = shape
		end
		p.CFrame = (head :: BasePart).CFrame * off
		p.Parent = hm
		local w = Instance.new("WeldConstraint")
		w.Part0 = head
		w.Part1 = p
		w.Parent = p
	end
	local hy = head.Size.Y / 2
	if c.hat == "gorra" then
		hp(Vector3.new(1.3, 0.4, 1.3), CFrame.new(0, hy + 0.15, 0))
		hp(Vector3.new(1.1, 0.12, 0.8), CFrame.new(0, hy, -0.8))
	elseif c.hat == "chef" then
		hp(Vector3.new(1.1, 1.4, 1.1), CFrame.new(0, hy + 0.7, 0))
	elseif c.hat == "vaquero" then
		hp(Vector3.new(2.4, 0.15, 2.4), CFrame.new(0, hy, 0))
		hp(Vector3.new(1.2, 0.8, 1.2), CFrame.new(0, hy + 0.45, 0))
	elseif c.hat == "casco" then
		hp(Vector3.new(1.8, 1.8, 1.8), CFrame.new(0, 0.1, 0), Enum.PartType.Ball)
	elseif c.hat == "corona" then
		for k = 0, 4 do
			local a = k / 5 * math.pi * 2
			hp(Vector3.new(0.25, 0.5, 0.25), CFrame.new(math.cos(a) * 0.5, hy + 0.25, math.sin(a) * 0.5))
		end
		hp(Vector3.new(1.2, 0.15, 1.2), CFrame.new(0, hy + 0.05, 0))
	elseif c.hat == "antena" then
		hp(Vector3.new(0.12, 1, 0.12), CFrame.new(0, hy + 0.5, 0))
		hp(Vector3.new(0.35, 0.35, 0.35), CFrame.new(0, hy + 1.05, 0), Enum.PartType.Ball)
	elseif c.hat == "pirata" then
		hp(Vector3.new(1.8, 0.6, 0.9), CFrame.new(0, hy + 0.25, 0))
	elseif c.hat == "mago" then
		hp(Vector3.new(1.3, 0.3, 1.3), CFrame.new(0, hy + 0.1, 0))
		hp(Vector3.new(0.8, 1, 0.8), CFrame.new(0, hy + 0.7, 0))
		hp(Vector3.new(0.4, 0.8, 0.4), CFrame.new(0, hy + 1.5, 0))
	elseif c.hat == "moño" then
		hp(Vector3.new(0.7, 0.7, 0.7), CFrame.new(0, hy + 0.2, 0.4), Enum.PartType.Ball)
	elseif c.hat == "cinta" then
		hp(Vector3.new(1.25, 0.2, 1.25), CFrame.new(0, hy - 0.3, 0))
	end
end

local function save(plr: Player)
	local d = data[plr]
	if not d or not store then
		return
	end
	local m = money(plr)
	d.money = if m then m.Value else d.money
	d.permits = plr:GetAttribute("Permisos") or ""
	d.points = plr:GetAttribute("Licencia") or 12
	d.teorico = plr:GetAttribute("Teorico") == true
	d.age = plr:GetAttribute("Edad")
	pcall(function()
		store:SetAsync("p" .. plr.UserId, d)
	end)
end
Shop.save = save

function Shop.load(plr: Player)
	local d: any = nil
	if store then
		local ok, res = pcall(function()
			return store:GetAsync("p" .. plr.UserId)
		end)
		if ok then
			d = res
		end
	end
	d = d or {}
	d.money = d.money or 100
	d.cars = d.cars or { utilitario = true }
	d.jobs = d.jobs or {}
	d.trial = d.trial or {}
	d.char = d.char or 0
	d.color = d.color or 1
	d.inv = d.inv or {}
	d.furniture = d.furniture or {}
	data[plr] = d
	local m = money(plr)
	if m then
		m.Value = d.money
	end
	plr:SetAttribute("Permisos", d.permits or "")
	plr:SetAttribute("Licencia", d.points or 12)
	if typeof(d.age) == "string" then
		plr:SetAttribute("Edad", d.age)
	end
	if d.points and d.points > 0 and (d.permits or "") ~= "" then
		plr:SetAttribute("LicenciaDada", true)
	end
	if d.teorico then
		plr:SetAttribute("Teorico", true)
	end
	plr.CharacterAppearanceLoaded:Connect(function()
		if data[plr] and data[plr].char ~= 0 then
			task.wait(0.2)
			applyChar(plr)
		end
	end)
	push(plr)
end

local function spawnCar(plr: Player, key: string, color: number)
	local d = data[plr]
	local info = nil
	for _, c in Config.CAR_MODELS do
		if c.key == key then
			info = c
		end
	end
	if not d or not info or not d.cars[key] then
		return
	end
	local ch = plr.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	if myCar[plr] then
		Cars.remove(myCar[plr])
		myCar[plr] = nil
	end
	local p = Config.PAINTS[color] or Config.PAINTS[1]
	d.color = color
	local look = root.CFrame.LookVector
	local pos = root.Position + look * 12 + Vector3.new(0, 3, 0)
	local kind = if key == "ciclomotor" then "moped" elseif key == "moto" or key == "pickup" or key == "van" or key == "bike" or key == "scooter" then key else "car"
	local v = Cars.spawn(kind, CFrame.lookAt(pos, pos + Vector3.new(look.X, 0, look.Z)), rgb(p[2], p[3], p[4]), key, { max = info.max, acc = info.acc, name = info.name .. " de " .. plr.DisplayName })
	v.owner = plr
	myCar[plr] = v
	Jobs.say(plr, "🚗 Aquí tienes tu " .. info.name .. " " .. string.lower(p[1]) .. ". Pulsa E para subir")
end

function Shop.build()
	ev = RS:FindFirstChild("Shop") :: RemoteEvent
	if not ev then
		ev = Instance.new("RemoteEvent")
		ev.Name = "Shop"
		ev.Parent = RS
	end
	pcall(function()
		store = DSS:GetDataStore("BahiaSol_v1")
	end)
	ev.OnServerEvent:Connect(function(plr: Player, what: any, a: any, b: any)
		local d = data[plr]
		if not d then
			return
		end
		if what == "refresh" then
			push(plr)
		elseif what == "job" and typeof(a) == "string" then
			Jobs.join(plr, a)
			push(plr)
		elseif what == "buyJob" and typeof(a) == "string" then
			local j = jobByKey(a)
			if not j or j.tier == "free" then
				return
			end
			if j.tier == "robux" and (j.pass or 0) > 0 then
				MPS:PromptGamePassPurchase(plr, j.pass)
				return
			end
			local m = money(plr)
			if m and m.Value >= j.price and not d.jobs[j.key] then
				m.Value -= j.price
				d.jobs[j.key] = true
				Jobs.say(plr, "✅ Has comprado la profesión " .. j.key)
				push(plr)
			elseif not d.jobs[j.key] then
				Jobs.say(plr, "Te faltan $" .. (j.price - (if m then m.Value else 0)))
			end
		elseif what == "buyMoney" and typeof(a) == "number" then
			local p = Config.ROBUX_MONEY[a]
			if p and p.id > 0 then
				MPS:PromptProductPurchase(plr, p.id)
			else
				Jobs.say(plr, "La compra con Robux todavía no está activada en este juego")
			end
		elseif what == "buyCar" and typeof(a) == "string" then
			for _, c in Config.CAR_MODELS do
				if c.key == a and not d.cars[a] then
					local m = money(plr)
					if m and m.Value >= c.price then
						m.Value -= c.price
						d.cars[a] = true
						Jobs.say(plr, "🎉 ¡Enhorabuena! Ya tienes un " .. c.name .. " en tu garaje")
						push(plr)
					else
						Jobs.say(plr, "Te faltan $" .. (c.price - (if m then m.Value else 0)) .. " para el " .. c.name)
					end
				end
			end
		elseif what == "spawnCar" and typeof(a) == "string" and typeof(b) == "number" then
			spawnCar(plr, a, b)
		elseif what == "char" and typeof(a) == "number" then
			if a == 0 or Config.CHARACTERS[a] then
				d.char = a
				applyChar(plr)
				Jobs.say(plr, if a == 0 then "🙂 Vuelves a tu propio personaje" else "🎭 Ahora eres " .. Config.CHARACTERS[a].name)
				push(plr)
			end
		end
	end)
	-- Robux: dinero del juego
	MPS.ProcessReceipt = function(info: any)
		local plr = Players:GetPlayerByUserId(info.PlayerId)
		if not plr then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		for _, p in Config.ROBUX_MONEY do
			if p.id == info.ProductId then
				Jobs.pay(plr, p.money)
				Jobs.say(plr, "💎 ¡Gracias! +$" .. p.money)
				save(plr)
				return Enum.ProductPurchaseDecision.PurchaseGranted
			end
		end
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	MPS.PromptGamePassPurchaseFinished:Connect(function(plr: Player, id: number, bought: boolean)
		if not bought then
			return
		end
		for _, j in Config.JOBS do
			if j.pass == id and data[plr] then
				data[plr].jobs[j.key] = true
				Jobs.say(plr, "💎 ¡Profesión " .. j.key .. " desbloqueada para siempre!")
				push(plr)
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(plr)
		save(plr)
		if myCar[plr] then
			Cars.remove(myCar[plr])
			myCar[plr] = nil
		end
		data[plr] = nil
	end)
	game:BindToClose(function()
		for _, p in Players:GetPlayers() do
			save(p)
		end
	end)
end

local acc, saveT = 0, 0
function Shop.update(dt: number)
	acc += dt
	if acc < 2 then
		return
	end
	saveT += acc
	acc = 0
	-- fin de la prueba gratis: vuelves a ser ciudadano
	for plr, d in data do
		local t = plr.Team
		if t then
			for _, j in Config.JOBS do
				if j.tier == "robux" and j.team == t.Name and not d.jobs[j.key] and not ownsPass(plr, j.pass or 0) then
					local tr = d.trial[j.key]
					if typeof(tr) == "number" and tr <= os.time() then
						Jobs.join(plr, "CIUDADANO")
						Jobs.say(plr, "⏱️ Se acabó tu prueba gratis de " .. j.key .. ". Si te ha gustado, cómprala en el menú ▸ Trabajos")
						push(plr)
					end
				end
			end
		end
	end
	if saveT > 90 then
		saveT = 0
		for plr in data do
			task.spawn(save, plr)
		end
	end
end

return Shop
