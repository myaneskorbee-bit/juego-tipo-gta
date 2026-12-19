--!strict
-- Bahía Sol · vida en la ciudad: parking de varias plantas, restaurantes, supermercado, alquiler de bicis y patinetes,
-- alcoholemia (bares, pruebas de la policía y la Guardia Civil, controles en la carretera con las tasas de la DGT)
-- y casas propias: compra un piso en cualquier edificio, decóralo, ábrelo a visitas, véndelo o regálalo.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local B = require(script.Parent:WaitForChild("Build"))
local Jobs = require(script.Parent:WaitForChild("Jobs"))
local Shop = require(script.Parent:WaitForChild("Shop"))
local Drive = require(script.Parent:WaitForChild("Drive"))
local rgb = B.rgb

local Town = {}
local W: any
local folder: Folder
local G = Config.GROUND
local HY = -600 -- los pisos propios están bajo el mapa
local cds = {} :: { [string]: number }
local flats = {} :: { [Player]: { model: Model, inside: CFrame } }
local houseEv: RemoteEvent
Town.fine = nil :: ((Player, number, number, string) -> ())?
Town.travel = {} :: { [string]: CFrame }

local function money(plr: Player): IntValue?
	local ls = plr:FindFirstChild("leaderstats")
	local m = ls and ls:FindFirstChild("Dinero")
	return if m and m:IsA("IntValue") then m else nil
end
local function charge(plr: Player, n: number): boolean
	local m = money(plr)
	if m and m.Value >= n then
		m.Value -= n
		return true
	end
	Jobs.say(plr, "No tienes $" .. n)
	return false
end
local function prompt(p: BasePart, action: string, obj: string, hold: number, dist: number?, key: Enum.KeyCode?): ProximityPrompt
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText = action
	pr.ObjectText = obj
	pr.HoldDuration = hold
	pr.MaxActivationDistance = dist or 10
	pr.RequiresLineOfSight = false
	if key then
		pr.KeyboardKeyCode = key
	end
	pr.Parent = p
	return pr
end
local function cool(plr: Player, id: string, s: number): boolean
	local k = id .. plr.UserId
	if (cds[k] or 0) > os.clock() then
		return false
	end
	cds[k] = os.clock() + s
	return true
end
local function drink(plr: Player, mg: number, name: string, price: number)
	if not charge(plr, price) then
		return
	end
	local a = plr:GetAttribute("Alcohol") or 0
	plr:SetAttribute("Alcohol", math.min(1.2, a + mg))
	Jobs.say(plr, name .. (if mg > 0 then " 🍺 Si bebes, no conduzcas: la tasa máxima es 0,25 mg/l (0,15 si eres novel)" else ""))
end
local function eat(plr: Player, name: string, price: number)
	if not charge(plr, price) then
		return
	end
	local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
	if h then
		h.Health = h.MaxHealth
	end
	Jobs.say(plr, name .. " ¡Qué rico! 😋")
end

-- ---------------- parking de 3 plantas ----------------
local function garage(x: number, z: number, y: number)
	local m = Instance.new("Model")
	m.Name = "Parking"
	m.Parent = folder
	local Hf = 10
	for f = 0, 2 do
		local fy = y + f * Hf
		if f > 0 then
			B.part(m, Vector3.new(90, 0.8, 70), CFrame.new(x - 5, fy, z - 5), rgb(150, 150, 146), Enum.Material.Concrete)
		end
		for k = 0, 6 do
			B.part(m, Vector3.new(0.4, 0.05, 12), CFrame.new(x - 44 + k * 12, fy + 0.45, z - 30), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
			B.part(m, Vector3.new(0.4, 0.05, 12), CFrame.new(x - 44 + k * 12, fy + 0.45, z + 10), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
		end
		for _, px in { -48, -16, 16 } do
			for _, pz in { -38, 0, 28 } do
				B.part(m, Vector3.new(2, Hf, 2), CFrame.new(x + px, fy + Hf / 2, z + pz), rgb(170, 170, 166), Enum.Material.Concrete)
			end
		end
		local sgn = B.part(m, Vector3.new(0.4, 2, 6), CFrame.new(x - 49, fy + 6, z - 10), rgb(20, 70, 160), Enum.Material.SmoothPlastic)
		B.sign(sgn, Enum.NormalId.Right, "PLANTA " .. f, rgb(20, 70, 160), rgb(255, 255, 255))
		-- coches aparcados en cada planta
		for k = 0, 2 do
			local sty = ({ "berlina", "suv", "utilitario" })[k + 1]
			table.insert(W.spots.vehicles, { kind = "car", style = sty, cf = CFrame.new(x - 38 + k * 24, fy + 2.6, z - 30) })
		end
	end
	-- rampas entre plantas (por el lado este)
	for f = 0, 1 do
		local y0, y1 = y + f * Hf, y + (f + 1) * Hf
		local p0 = Vector3.new(x + 40, y0 + 0.4, z + 25)
		local p1 = Vector3.new(x + 40, y1 + 0.4, z - 30)
		local mid = (p0 + p1) / 2
		B.part(m, Vector3.new(14, 0.8, (p1 - p0).Magnitude), CFrame.lookAt(mid, p1), rgb(120, 120, 116), Enum.Material.Concrete)
	end
	-- entrada con barrera y caseta de pago
	local bar = B.part(m, Vector3.new(14, 0.4, 0.4), CFrame.new(x + 40, y + 3.5, z + 40), rgb(230, 30, 30), Enum.Material.SmoothPlastic)
	local booth = B.part(m, Vector3.new(4, 7, 4), CFrame.new(x + 30, y + 3.5, z + 40), rgb(240, 240, 240), Enum.Material.SmoothPlastic)
	local sg = B.part(m, Vector3.new(30, 5, 0.4), CFrame.new(x, y + 32, z + 30.5), rgb(20, 70, 160), Enum.Material.SmoothPlastic)
	B.sign(sg, Enum.NormalId.Back, "P  PARKING CENTRO · 3 PLANTAS", rgb(20, 70, 160), rgb(255, 255, 255))
	local up = false
	prompt(booth, "Pagar y abrir la barrera ($2)", "Parking", 0, 18).Triggered:Connect(function(plr)
		if up or not charge(plr, 2) then
			return
		end
		up = true
		bar.CFrame = CFrame.new(x + 40 - 7, y + 10, z + 40) * CFrame.Angles(0, 0, math.pi / 2)
		bar.CanCollide = false
		Jobs.say(plr, "🅿️ Barrera abierta. ¡Buen aparcamiento!")
		task.delay(8, function()
			up = false
			bar.CFrame = CFrame.new(x + 40, y + 3.5, z + 40)
			bar.CanCollide = true
		end)
	end)
	Town.travel["Parking"] = CFrame.new(x + 30, y + 3, z + 46)
end

-- ---------------- restaurantes y supermercado ----------------
local function restaurant(x: number, z: number, y: number, name: string, col: Color3, menu: { { any } })
	W.hall(folder, x, z, y, 38, 30, 14, rgb(250, 244, 232), name, col, 8)
	B.part(folder, Vector3.new(16, 4, 2.4), CFrame.new(x, y + 2, z - 10), col, Enum.Material.Wood)
	for k = -1, 1 do
		B.part(folder, Vector3.new(4, 0.4, 4), CFrame.new(x + k * 10, y + 3, z + 4), rgb(240, 240, 240), Enum.Material.Wood)
		for _, sx in { -2.6, 2.6 } do
			local s = Instance.new("Seat")
			s.Anchored = true
			s.Size = Vector3.new(1.8, 0.4, 1.8)
			s.CFrame = CFrame.new(x + k * 10 + sx, y + 1.8, z + 4) * CFrame.Angles(0, if sx < 0 then -math.pi / 2 else math.pi / 2, 0)
			s.Color = col
			s.Parent = folder
		end
	end
	for i, it in menu do
		local spot = B.part(folder, Vector3.new(1, 1, 1), CFrame.new(x - 6 + (i - 1) * 4, y + 3, z - 8), rgb(255, 255, 255))
		spot.Transparency = 1
		spot.CanCollide = false
		local pr = prompt(spot, it[1] .. " ($" .. it[2] .. ")", name, 0.3, 10)
		pr.UIOffset = Vector2.new(0, (i - 1) * 28)
		pr.Triggered:Connect(function(plr)
			if not cool(plr, "rest" .. name .. i, 3) then
				return
			end
			if it[3] then
				drink(plr, it[3], it[1], it[2])
			else
				eat(plr, it[1], it[2])
			end
		end)
	end
end

local function supermarket(x: number, z: number, y: number)
	W.hall(folder, x, z, y, 56, 40, 14, rgb(240, 250, 240), "SUPERMERCADO BAHÍA", rgb(42, 157, 85), 12)
	for r = 0, 2 do
		B.part(folder, Vector3.new(30, 6, 2.4), CFrame.new(x - 6, y + 3, z - 12 + r * 9), rgb(220, 220, 225), Enum.Material.Metal)
		for k = 0, 9 do
			B.part(folder, Vector3.new(2, 1.4, 1), CFrame.new(x - 20 + k * 3, y + 3 + (k % 3) * 1.4, z - 12 + r * 9 - 1.3), rgb(100 + (k * 47) % 155, 80 + (k * 91) % 175, 60 + (k * 23) % 195), Enum.Material.SmoothPlastic)
		end
	end
	local till = B.part(folder, Vector3.new(6, 3.4, 3), CFrame.new(x + 20, y + 1.7, z + 12), rgb(42, 157, 85), Enum.Material.SmoothPlastic)
	prompt(till, "Comprar en el súper", "Caja", 0, 14).Triggered:Connect(function(plr)
		local ev = RS:FindFirstChild("Shop") :: RemoteEvent?
		if ev then
			ev:FireClient(plr, "open", "super")
		end
	end)
	Town.travel["Supermercado"] = CFrame.new(x, y + 3, z + 26)
end

-- ---------------- casas propias ----------------
local function decorate(m: Model, o: Vector3, furniture: { [string]: boolean })
	local function p(size: Vector3, off: Vector3, col: Color3, mat: Enum.Material?): BasePart
		return B.part(m, size, CFrame.new(o + off), col, mat)
	end
	if furniture.planta then
		p(Vector3.new(1.6, 2, 1.6), Vector3.new(16, 1, -12), rgb(150, 90, 60), Enum.Material.Wood)
		local l = p(Vector3.new(3, 3, 3), Vector3.new(16, 3.4, -12), rgb(50, 150, 60), Enum.Material.Grass)
		l.Shape = Enum.PartType.Ball
	end
	if furniture.cuadro then
		local c = p(Vector3.new(6, 4, 0.2), Vector3.new(0, 7, -14.4), rgb(255, 255, 255))
		B.sign(c, Enum.NormalId.Back, "🌅", rgb(255, 170, 90), rgb(255, 255, 255))
	end
	if furniture.acuario then
		local a = p(Vector3.new(8, 4, 2.5), Vector3.new(-16, 4, -13), rgb(60, 160, 220), Enum.Material.Glass)
		a.Transparency = 0.3
		for k = 1, 4 do
			p(Vector3.new(0.6, 0.4, 0.2), Vector3.new(-19 + k * 1.4, 3.4 + (k % 2), -13), rgb(255, 120 + k * 30, 0), Enum.Material.Neon)
		end
	end
	if furniture.tv then
		local t = p(Vector3.new(12, 6.5, 0.3), Vector3.new(0, 5, 14.4), rgb(10, 10, 12))
		local g = B.sign(t, Enum.NormalId.Front, "TV BAHÍA SOL", rgb(10, 14, 30), rgb(255, 255, 255))
		local tl = g:FindFirstChildOfClass("TextLabel")
		if tl then
			table.insert(B.screens, tl)
		end
	end
	if furniture.sofa then
		p(Vector3.new(10, 1.6, 3.4), Vector3.new(0, 0.8, 8), rgb(120, 40, 60), Enum.Material.Fabric)
		p(Vector3.new(10, 2.6, 0.8), Vector3.new(0, 2, 9.4), rgb(120, 40, 60), Enum.Material.Fabric)
	end
	if furniture.billar then
		p(Vector3.new(8, 3, 4.6), Vector3.new(12, 1.5, 4), rgb(20, 110, 50), Enum.Material.Fabric)
	end
	if furniture.consola then
		local c = p(Vector3.new(2, 0.6, 1.4), Vector3.new(-4, 3.3, 12.6), rgb(20, 20, 24))
		prompt(c :: BasePart, "Jugar a la videoconsola", "Minijuego", 1, 10).Triggered:Connect(function(plr)
			if not cool(plr, "consola", 20) then
				return
			end
			local pts = math.random(0, 100)
			Jobs.say(plr, "🎮 Carrera de karts: " .. (if pts > 70 then "¡1º puesto! 🏆" elseif pts > 35 then "Has quedado 2º 🥈" else "Has quedado 5º… ¡otra!") .. " (" .. pts .. " puntos)")
		end)
	end
end

local function flatFor(owner: Player): { model: Model, inside: CFrame }
	local f = flats[owner]
	if f then
		return f
	end
	local slot = 0
	for _ in flats do
		slot += 1
	end
	local o = Vector3.new(-1000 + slot * 120, HY, 0)
	local m = Instance.new("Model")
	m.Name = "Piso de " .. owner.Name
	m.Parent = folder
	B.part(m, Vector3.new(50, 1, 30), CFrame.new(o + Vector3.new(0, -0.5, 0)), rgb(170, 130, 90), Enum.Material.WoodPlanks)
	B.part(m, Vector3.new(50, 1, 30), CFrame.new(o + Vector3.new(0, 12.5, 0)), rgb(250, 250, 250), Enum.Material.Plaster)
	for _, wv in { { 0, -15, 50, 1 }, { 0, 15, 50, 1 }, { -25, 0, 1, 30 }, { 25, 0, 1, 30 } } do
		B.part(m, Vector3.new(wv[3], 12, wv[4]), CFrame.new(o + Vector3.new(wv[1], 6, wv[2])), rgb(240, 236, 228), Enum.Material.Plaster)
	end
	local lamp = B.part(m, Vector3.new(3, 0.3, 3), CFrame.new(o + Vector3.new(0, 11.8, 0)), rgb(255, 250, 230), Enum.Material.Neon)
	local pl = Instance.new("PointLight")
	pl.Range = 40
	pl.Parent = lamp
	-- cama, cocina, mesa y nombre del dueño
	B.part(m, Vector3.new(7, 1.6, 9), CFrame.new(o + Vector3.new(18, 0.8, 8)), rgb(110, 80, 60), Enum.Material.Wood)
	B.part(m, Vector3.new(6.6, 0.8, 8.6), CFrame.new(o + Vector3.new(18, 2, 8)), rgb(250, 250, 250), Enum.Material.Fabric)
	B.part(m, Vector3.new(14, 3.6, 3), CFrame.new(o + Vector3.new(-16, 1.8, 12.5)), rgb(240, 240, 240), Enum.Material.Marble)
	B.part(m, Vector3.new(6, 3, 4), CFrame.new(o + Vector3.new(0, 1.5, 0)), rgb(140, 100, 60), Enum.Material.Wood)
	local nm = B.part(m, Vector3.new(14, 2.4, 0.2), CFrame.new(o + Vector3.new(0, 9, -14.4)), rgb(255, 255, 255))
	B.sign(nm, Enum.NormalId.Back, "🏠 Casa de " .. owner.DisplayName, rgb(255, 255, 255), rgb(200, 16, 46))
	local d = Shop.dataOf(owner)
	decorate(m, o, if d then d.furniture else {})
	local door = B.part(m, Vector3.new(6, 9, 0.6), CFrame.new(o + Vector3.new(-20, 4.5, -14.6)), rgb(120, 90, 60), Enum.Material.Wood)
	prompt(door, "Salir a la calle", "Puerta de casa", 0, 10).Triggered:Connect(function(plr)
		local back = plr:GetAttribute("HouseBack")
		if plr.Character then
			plr.Character:PivotTo(if typeof(back) == "CFrame" then back else W.spots.jailExit)
		end
	end)
	f = { model = m, inside = CFrame.new(o + Vector3.new(-20, 3, -10)) }
	flats[owner] = f
	return f
end

local function goHouse(plr: Player, owner: Player)
	local d = Shop.dataOf(owner)
	if not d or not d.house then
		return
	end
	local door = W.doors[d.house]
	local f = flatFor(owner)
	if plr.Character then
		local h = plr.Character:FindFirstChildOfClass("Humanoid")
		if h and h.SeatPart then
			Jobs.say(plr, "Bájate del vehículo primero")
			return
		end
		plr:SetAttribute("HouseBack", if door then door.cf else W.spots.jailExit)
		plr.Character:PivotTo(f.inside)
	end
end

local function houseInfo(plr: Player): any
	local d = Shop.dataOf(plr)
	local open = {}
	for _, p in Players:GetPlayers() do
		local pd = Shop.dataOf(p)
		if p ~= plr and pd and pd.house and pd.houseOpen then
			table.insert(open, p.Name)
		end
	end
	return { has = d ~= nil and d.house ~= nil, open = d ~= nil and d.houseOpen == true, visits = open }
end

function Town.build(world: any)
	W = world
	folder = Instance.new("Folder")
	folder.Name = "Ciudad"
	folder.Parent = workspace
	Shop.houseInfo = houseInfo
	for _, r in W.spots.reserved do
		if r.i == 3 and r.j == 0 then
			garage(r.x, r.z, r.y)
		elseif r.i == 2 and r.j == 4 then
			restaurant(r.x - 25, r.z - 25, r.y, "PIZZERÍA BAHÍA", rgb(200, 40, 40), { { "🍕 Pizza", 9 }, { "🥤 Refresco", 2, 0 }, { "🍺 Cerveza", 3, 0.12 } })
			restaurant(r.x + 25, r.z - 25, r.y, "BAR DE TAPAS EL PUERTO", rgb(150, 90, 40), { { "🦐 Tapas", 6 }, { "🍩 Churros", 4 }, { "🍷 Vino", 3, 0.15 }, { "🍺 Caña", 2, 0.1 }, { "☕ Café", 1, 0 } })
			restaurant(r.x - 25, r.z + 25, r.y, "BURGER SOL", rgb(230, 140, 0), { { "🍔 Hamburguesa", 7 }, { "🍟 Patatas", 3 }, { "🥤 Batido", 3, 0 } })
			supermarket(r.x + 22, r.z + 24, r.y)
			Town.travel["Restaurantes"] = CFrame.new(r.x, r.y + 3, r.z)
		end
	end
	-- churrería y alquiler de bicis y patinetes junto a la plaza
	local pb = W.blockCenter(2)
	for k = 0, 3 do
		table.insert(W.spots.vehicles, { kind = if k % 2 == 0 then "bike" else "scooter", cf = CFrame.new(pb + 22 + k * 3, G + 2, pb + 46) })
	end
	local bs = B.part(folder, Vector3.new(14, 3, 0.4), CFrame.new(pb + 26, G + 5, pb + 48.5), rgb(200, 16, 46), Enum.Material.SmoothPlastic)
	B.sign(bs, Enum.NormalId.Back, "🚲 BAHÍABICI · PATINETES", rgb(200, 16, 46), rgb(255, 255, 255))
	-- comprar piso en cualquier edificio
	for idx, d in W.doors do
		local pr = prompt(d.tf, "Comprar un piso aquí ($" .. Config.HOUSE_PRICE .. ")", "Inmobiliaria", 1.5, 9, Enum.KeyCode.U)
		pr.UIOffset = Vector2.new(0, 70)
		pr.Triggered:Connect(function(plr)
			local pd = Shop.dataOf(plr)
			if not pd then
				return
			end
			if pd.house then
				Jobs.say(plr, "Ya tienes casa. Véndela en el menú ▸ 🏠 Casa si quieres cambiarte")
				return
			end
			if charge(plr, Config.HOUSE_PRICE) then
				pd.house = idx
				Jobs.say(plr, "🏠 ¡Enhorabuena! Este piso es tuyo para siempre. Entra desde el menú ▸ 🏠 Casa")
				Shop.push(plr)
				Shop.save(plr)
			end
		end)
	end
	-- controles de alcoholemia de la Guardia Civil en la carretera (A-1 y AP-7)
	for _, cp in { Vector3.new(W.SPAN / 2 - 4, 0, -290), Vector3.new(-W.SPAN / 2 + 4, 0, 40) } do
		for k = 0, 5 do
			local cone = B.part(folder, Vector3.new(1, 2, 1), CFrame.new(cp.X, G + 1, cp.Z - 12 + k * 5), rgb(255, 120, 0), Enum.Material.SmoothPlastic)
			cone.CanCollide = false
		end
		local ag = B.part(folder, Vector3.new(2, 5, 1), CFrame.new(cp.X + math.sign(cp.X) * 3, G + 2.5, cp.Z), rgb(28, 92, 58), Enum.Material.SmoothPlastic)
		ag.Name = "ControlAlcoholemia"
		ag.CanCollide = false
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(200, 30)
		bb.StudsOffset = Vector3.new(0, 4, 0)
		bb.MaxDistance = 120
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.TextScaled = true
		t.Font = Enum.Font.GothamBold
		t.TextColor3 = rgb(255, 255, 255)
		t.TextStrokeTransparency = 0.3
		t.Text = "🟢 CONTROL DE ALCOHOLEMIA"
		t.Parent = bb
		bb.Parent = ag
		table.insert(Town.checkpoints, cp)
	end
	houseEv = Instance.new("RemoteEvent")
	houseEv.Name = "House"
	houseEv.Parent = RS
	houseEv.OnServerEvent:Connect(function(plr: Player, what: any, a: any)
		local d = Shop.dataOf(plr)
		if not d then
			return
		end
		if what == "go" and d.house then
			goHouse(plr, plr)
		elseif what == "open" and d.house then
			d.houseOpen = not d.houseOpen
			Jobs.say(plr, if d.houseOpen then "🚪 Tu casa está abierta a visitas" else "🔒 Tu casa está cerrada a visitas")
		elseif what == "sell" and d.house then
			d.house = nil
			d.houseOpen = nil
			Jobs.pay(plr, math.floor(Config.HOUSE_PRICE / 2))
			if flats[plr] then
				flats[plr].model:Destroy()
				flats[plr] = nil
			end
			Jobs.say(plr, "🏷️ Has vendido tu piso por $" .. math.floor(Config.HOUSE_PRICE / 2))
		elseif what == "give" and d.house and typeof(a) == "string" then
			local to = Players:FindFirstChild(a)
			local td = to and to:IsA("Player") and Shop.dataOf(to)
			if to and td and not td.house then
				td.house = d.house
				d.house = nil
				d.houseOpen = nil
				if flats[plr] then
					flats[plr].model:Destroy()
					flats[plr] = nil
				end
				Jobs.say(plr, "🎁 Has regalado tu piso a " .. (to :: Player).DisplayName)
				Jobs.say(to :: Player, "🎁 ¡" .. plr.DisplayName .. " te ha regalado un piso! Entra desde el menú ▸ 🏠 Casa")
				Shop.push(to :: Player)
			else
				Jobs.say(plr, "Esa persona ya tiene casa o no está en el juego")
			end
		elseif what == "visit" and typeof(a) == "string" then
			local to = Players:FindFirstChild(a)
			local td = to and to:IsA("Player") and Shop.dataOf(to)
			if to and td and td.house and td.houseOpen then
				goHouse(plr, to :: Player)
				Jobs.say(to :: Player, "🔔 " .. plr.DisplayName .. " ha venido de visita a tu casa")
			else
				Jobs.say(plr, "Esa casa no está abierta a visitas")
			end
		elseif what == "buy" and typeof(a) == "number" then
			local it = Config.SUPER[a]
			if it and charge(plr, it[2]) then
				if it[3] then
					d.furniture[it[3]] = true
					if flats[plr] then
						flats[plr].model:Destroy()
						flats[plr] = nil
					end
					Jobs.say(plr, "🛒 " .. it[1] .. " comprado. ¡Ya está en tu casa!" .. (if d.house then "" else " (cómprate un piso para verlo)"))
				else
					d.inv[it[1]] = (d.inv[it[1]] or 0) + 1
					Jobs.say(plr, "🛒 Has comprado " .. it[1])
				end
			end
		elseif what == "use" and typeof(a) == "string" and (d.inv[a] or 0) > 0 then
			d.inv[a] -= 1
			if d.inv[a] <= 0 then
				d.inv[a] = nil
			end
			local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
			if h then
				h.Health = h.MaxHealth
			end
			Jobs.say(plr, "😋 " .. a)
		end
		Shop.push(plr)
	end)
	-- prueba de alcoholemia: la hace un agente (policía, Guardia Civil o SWAT) a otro jugador
	local function addTest(plr: Player)
		plr.CharacterAdded:Connect(function(ch)
			local root = ch:WaitForChild("HumanoidRootPart", 10) :: BasePart?
			if not root then
				return
			end
			local pr = prompt(root, "Prueba de alcoholemia", plr.DisplayName, 1.5, 10, Enum.KeyCode.Y)
			pr.UIOffset = Vector2.new(0, -60)
			pr.Name = "Alcoholemia"
			pr.Triggered:Connect(function(cop)
				if cop == plr or not Jobs.isCop(cop) then
					return
				end
				if cool(cop, "test" .. plr.UserId, 30) then
					Town.test(plr, cop.DisplayName)
				end
			end)
		end)
	end
	Players.PlayerAdded:Connect(addTest)
	for _, p in Players:GetPlayers() do
		addTest(p)
	end
end
Town.checkpoints = {} :: { Vector3 }

-- resultado de la prueba con las tasas y sanciones de la DGT
function Town.test(plr: Player, by: string)
	local a = (plr:GetAttribute("Alcohol") or 0) :: number
	local reading = math.max(0, math.floor((a + (math.random() - 0.5) * 0.02) * 100) / 100)
	local A = Config.ALCOHOL
	local novel = plr:GetAttribute("Novel") == true
	local lim = if novel then A.novel else A.general
	local high = if novel then A.highNovel else A.high
	local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
	local driving = h ~= nil and h.SeatPart ~= nil and h.SeatPart:IsA("VehicleSeat")
	local txt = string.format("🎈 Alcoholemia (%s): %.2f mg/l (máximo %.2f)", by, reading, lim)
	Jobs.say(plr, txt)
	if not driving then
		Jobs.say(plr, "No estás conduciendo: no hay sanción")
		return
	end
	if reading > A.crime then
		Jobs.addStar(plr, 2, "Conducir con más de 0,60 mg/l (delito)")
		if Town.fine then
			Town.fine(plr, 1000, 6, "Alcoholemia positiva: " .. string.format("%.2f", reading) .. " mg/l (delito)")
		end
	elseif reading > high then
		if Town.fine then
			Town.fine(plr, 1000, 6, "Alcoholemia positiva: " .. string.format("%.2f", reading) .. " mg/l")
		end
	elseif reading > lim then
		if Town.fine then
			Town.fine(plr, 500, 4, "Alcoholemia positiva: " .. string.format("%.2f", reading) .. " mg/l")
		end
	else
		Jobs.say(plr, "✅ Negativo. Puede continuar, ¡buen viaje!")
	end
end

local acc = 0
function Town.update(dt: number, drivers: { { plr: Player, pos: Vector3 } })
	acc += dt
	if acc < 1 then
		return
	end
	local step = acc
	acc = 0
	-- el alcohol baja poco a poco
	for _, p in Players:GetPlayers() do
		local a = p:GetAttribute("Alcohol")
		if typeof(a) == "number" and a > 0 then
			local n = math.max(0, a - 0.004 * step)
			p:SetAttribute("Alcohol", if n > 0 then n else nil)
		end
	end
	-- controles en la carretera: soplan todos los conductores que pasan
	for _, d in drivers do
		for _, cp in Town.checkpoints do
			if Vector3.new(d.pos.X - cp.X, 0, d.pos.Z - cp.Z).Magnitude < 30 and cool(d.plr, "control", 90) then
				Town.test(d.plr, "Guardia Civil")
			end
		end
	end
	local _ = Drive
end

return Town
