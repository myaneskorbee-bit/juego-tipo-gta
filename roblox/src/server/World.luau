--!strict
-- Bahía Sol · isla, ciudad, playa, palmeras y farolas
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))
local B = require(script.Parent:WaitForChild("Build"))
local Signs = require(script.Parent:WaitForChild("Signs"))
local rgb = B.rgb

local World = {}
World.lamps = {} :: { Light }
World.carSpots = {} :: { CFrame }
-- sitios especiales que usan otros módulos
World.doors = {} :: { any }
World.plaza = Vector3.zero
World.spots = { vehicles = {} :: { { kind: string, cf: CFrame } }, jobs = {} :: { { job: string, cf: CFrame } }, jail = CFrame.new(), jailExit = CFrame.new(), vault = CFrame.new(), crossing = Vector3.zero, roadTop = 0, reserved = {} :: { any } }

local G = Config.GROUND
local C = Config.CITY
local SPAN = C.NB * C.BLOCK + (C.NB + 1) * C.ROAD
local X0 = -SPAN / 2

local function roadCenter(i: number): number
	return X0 + i * (C.BLOCK + C.ROAD) + C.ROAD / 2
end
local function blockCenter(i: number): number
	return X0 + C.ROAD + i * (C.BLOCK + C.ROAD) + C.BLOCK / 2
end
World.roadCenter = roadCenter
World.blockCenter = blockCenter
World.SPAN = SPAN

local function palm(parent: Instance, x: number, z: number, y: number)
	local h = 14 + math.random() * 6
	B.part(parent, Vector3.new(h, 1.3, 1.3), CFrame.new(x, y + h / 2, z) * CFrame.Angles(0, 0, math.pi / 2), rgb(128, 92, 58), Enum.Material.Wood).Shape = Enum.PartType.Cylinder
	for k = 0, 5 do
		local a = k * math.pi / 3 + math.random() * 0.3
		local cf = CFrame.new(x, y + h, z) * CFrame.Angles(0, a, 0) * CFrame.new(0, -0.6, -3.6) * CFrame.Angles(math.rad(-22), 0, 0)
		B.part(parent, Vector3.new(2.2, 0.3, 8), cf, rgb(46, 150, 62), Enum.Material.Grass)
	end
end
World.palm = palm

local function tree(parent: Instance, x: number, z: number, y: number)
	B.part(parent, Vector3.new(6, 1.2, 1.2), CFrame.new(x, y + 3, z) * CFrame.Angles(0, 0, math.pi / 2), rgb(110, 78, 50), Enum.Material.Wood).Shape = Enum.PartType.Cylinder
	local b = B.part(parent, Vector3.new(8, 8, 8), CFrame.new(x, y + 9, z), rgb(56, 140, 60), Enum.Material.Grass)
	b.Shape = Enum.PartType.Ball
end

local function lamp(parent: Instance, x: number, z: number, y: number)
	B.part(parent, Vector3.new(0.6, 14, 0.6), CFrame.new(x, y + 7, z), rgb(60, 64, 70), Enum.Material.Metal)
	local head = B.part(parent, Vector3.new(2.4, 0.6, 1.2), CFrame.new(x, y + 14.2, z), rgb(255, 244, 214), Enum.Material.Neon)
	local l = Instance.new("PointLight")
	l.Range = 40
	l.Brightness = 1.6
	l.Color = rgb(255, 214, 150)
	l.Enabled = false
	l.Parent = head
	table.insert(World.lamps, l)
end

-- edificio con bandas de ventanas
local SHOPS = { { "FARMACIA ✚", rgb(20, 150, 70) }, { "PANADERÍA", rgb(170, 110, 50) }, { "CAFETERÍA", rgb(120, 70, 40) }, { "ESTANCO", rgb(150, 40, 40) }, { "LIBRERÍA", rgb(40, 70, 140) }, { "MODA", rgb(30, 30, 34) }, { "ÓPTICA", rgb(31, 95, 191) }, { "FRUTERÍA", rgb(60, 150, 50) }, { "PELUQUERÍA", rgb(190, 60, 130) }, { "HELADERÍA", rgb(240, 120, 160) }, { "FERRETERÍA", rgb(200, 120, 20) }, { "ZAPATERÍA", rgb(90, 60, 40) } }
local function building(parent: Instance, x: number, z: number, y: number, w: number, d: number, h: number)
	local cols = { rgb(232, 226, 214), rgb(205, 214, 222), rgb(240, 214, 196), rgb(186, 196, 210), rgb(250, 240, 220), rgb(214, 190, 170), rgb(245, 245, 240), rgb(222, 200, 160) }
	local m = Instance.new("Model")
	m.Name = "Edificio"
	m:SetAttribute("Parcela", "Portal " .. (#World.doors + 1))
	m.Parent = parent
	local style = if h > 90 then "torre" elseif h > 40 then "residencial" else "clasico"
	local wallC = if style == "torre" then rgb(60, 70, 84) else cols[math.random(#cols)]
	B.part(m, Vector3.new(w, h, d), CFrame.new(x, y + h / 2, z), wallC, if style == "torre" then Enum.Material.Glass else Enum.Material.Plaster)
	local white = rgb(245, 245, 245)
	local glass = if math.random() < 0.5 then rgb(40, 70, 110) else rgb(60, 90, 96)
	local floors = math.floor((h - 8) / 8)
	if style == "torre" then
		-- muro cortina: bandas de forjado y montantes metálicos en las cuatro caras
		for f = 1, floors do
			B.part(m, Vector3.new(w + 0.3, 0.8, d + 0.3), CFrame.new(x, y + 8 + f * 8 - 4, z), rgb(200, 205, 210), Enum.Material.Metal)
		end
		local n = math.floor(w / 5)
		for k = 0, n do
			local o = -w / 2 + k * w / n
			B.part(m, Vector3.new(0.4, h - 8, 0.4), CFrame.new(x + o, y + 8 + (h - 8) / 2, z + d / 2 + 0.2), rgb(200, 205, 210), Enum.Material.Metal)
			B.part(m, Vector3.new(0.4, h - 8, 0.4), CFrame.new(x + o, y + 8 + (h - 8) / 2, z - d / 2 - 0.2), rgb(200, 205, 210), Enum.Material.Metal)
			B.part(m, Vector3.new(0.4, h - 8, 0.4), CFrame.new(x + w / 2 + 0.2, y + 8 + (h - 8) / 2, z + o * d / w), rgb(200, 205, 210), Enum.Material.Metal)
			B.part(m, Vector3.new(0.4, h - 8, 0.4), CFrame.new(x - w / 2 - 0.2, y + 8 + (h - 8) / 2, z + o * d / w), rgb(200, 205, 210), Enum.Material.Metal)
		end
		-- coronación y helipuerto
		B.part(m, Vector3.new(w + 1, 3, d + 1), CFrame.new(x, y + h + 1.5, z), rgb(200, 205, 210), Enum.Material.Metal)
		local hp = B.part(m, Vector3.new(w * 0.6, 0.4, d * 0.6), CFrame.new(x, y + h + 3.2, z), rgb(60, 62, 66), Enum.Material.Concrete)
		B.sign(hp, Enum.NormalId.Top, "H", rgb(60, 62, 66), rgb(255, 255, 255))
		local beacon = B.part(m, Vector3.new(0.6, 6, 0.6), CFrame.new(x + w / 2 - 2, y + h + 6, z - d / 2 + 2), rgb(80, 80, 80), Enum.Material.Metal)
		B.part(m, Vector3.new(1, 1, 1), beacon.CFrame * CFrame.new(0, 3.4, 0), rgb(255, 30, 30), Enum.Material.Neon)
	else
		-- ventanas con marco blanco en fachada delantera y trasera, y balcones
		local n = math.max(2, math.floor(w / 7))
		for f = 1, floors do
			local fy = y + 8 + (f - 1) * 8 + 4
			local row = B.part(m, Vector3.new(w - 2, 3.4, d + 0.3), CFrame.new(x, fy, z), glass, Enum.Material.Glass)
			row.Reflectance = 0.1
			for k = 0, n do
				local o = -w / 2 + 1 + k * (w - 2) / n
				B.part(m, Vector3.new(0.5, 3.6, d + 0.5), CFrame.new(x + o, fy, z), white, Enum.Material.SmoothPlastic)
			end
			if style == "residencial" and f % 2 == 0 then
				B.part(m, Vector3.new(w * 0.7, 0.5, 2.4), CFrame.new(x, fy - 2, z + d / 2 + 1.2), white, Enum.Material.Concrete)
				B.part(m, Vector3.new(w * 0.7, 1.6, 0.2), CFrame.new(x, fy - 1, z + d / 2 + 2.3), rgb(160, 200, 230), Enum.Material.Glass)
				-- aire acondicionado
				B.part(m, Vector3.new(2, 1.4, 1), CFrame.new(x + w / 2 - 3, fy - 1, z - d / 2 - 0.6), rgb(235, 235, 235), Enum.Material.Metal)
			elseif style == "clasico" then
				-- balcones de forja y contraventanas verdes
				for k = 0, n - 1 do
					local o = -w / 2 + 1 + (k + 0.5) * (w - 2) / n
					B.part(m, Vector3.new(3.4, 0.3, 1.6), CFrame.new(x + o, fy - 1.8, z + d / 2 + 0.8), rgb(40, 40, 44), Enum.Material.Metal)
					B.part(m, Vector3.new(3.4, 1.2, 0.15), CFrame.new(x + o, fy - 1.1, z + d / 2 + 1.6), rgb(40, 40, 44), Enum.Material.Metal)
					for _, sx in { -1.9, 1.9 } do
						B.part(m, Vector3.new(0.9, 3.4, 0.2), CFrame.new(x + o + sx, fy, z + d / 2 + 0.25), rgb(40, 110, 60), Enum.Material.Wood)
					end
				end
			end
		end
		if style == "clasico" then
			-- tejado de teja a dos aguas
			for _, sd in { -1, 1 } do
				B.part(m, Vector3.new(w + 1.5, 0.8, d / 2 + 2), CFrame.new(x, y + h + 2.5, z + sd * d / 4) * CFrame.Angles(sd * 0.35, 0, 0), rgb(180, 80, 50), Enum.Material.Slate)
			end
		else
			-- azotea: depósito, antenas y placas solares
			B.part(m, Vector3.new(w + 0.6, 1.2, d + 0.6), CFrame.new(x, y + h + 0.6, z), white, Enum.Material.Concrete)
			local tank = B.part(m, Vector3.new(5, 4, 4), CFrame.new(x - w / 4, y + h + 3, z - d / 4), rgb(200, 200, 205), Enum.Material.Metal)
			tank.Shape = Enum.PartType.Cylinder
			B.part(m, Vector3.new(0.3, 8, 0.3), CFrame.new(x + w / 3, y + h + 5, z - d / 3), rgb(90, 90, 96), Enum.Material.Metal)
			for k = 0, 2 do
				B.part(m, Vector3.new(5, 0.3, 3), CFrame.new(x + 4, y + h + 2, z + d / 6 + k * 3.4) * CFrame.Angles(0.3, 0, 0), rgb(30, 50, 110), Enum.Material.Glass)
			end
		end
	end
	-- planta baja: portal y una tienda con toldo y rótulo
	local shop = SHOPS[math.random(#SHOPS)]
	B.part(m, Vector3.new(w + 0.2, 7.6, d + 0.2), CFrame.new(x, y + 3.8, z), rgb(70, 66, 62), Enum.Material.Granite)
	B.part(m, Vector3.new(6, 7, 0.4), CFrame.new(x, y + 3.5, z + d / 2 + 0.2), rgb(40, 40, 44), Enum.Material.Glass)
	B.part(m, Vector3.new(7, 0.6, 0.6), CFrame.new(x, y + 7.3, z + d / 2 + 0.4), rgb(200, 170, 80), Enum.Material.Metal)
	local sw = math.min(14, w / 2 - 5)
	local sx = x - w / 2 + sw / 2 + 1.5
	local win = B.part(m, Vector3.new(sw, 5.4, 0.3), CFrame.new(sx, y + 3, z + d / 2 + 0.2), rgb(150, 190, 210), Enum.Material.Glass)
	win.Transparency = 0.2
	local aw = B.part(m, Vector3.new(sw + 1, 0.4, 3), CFrame.new(sx, y + 6.6, z + d / 2 + 1.5) * CFrame.Angles(-0.25, 0, 0), shop[2], Enum.Material.Fabric)
	local _ = aw
	local sg = B.part(m, Vector3.new(sw, 1.4, 0.3), CFrame.new(sx, y + 7.6, z + d / 2 + 0.4), shop[2], Enum.Material.SmoothPlastic)
	B.sign(sg, Enum.NormalId.Back, shop[1], shop[2], rgb(255, 255, 255))
	-- número del portal
	local num = B.part(m, Vector3.new(1.4, 1, 0.2), CFrame.new(x + 4.6, y + 6.4, z + d / 2 + 0.3), rgb(20, 70, 160), Enum.Material.SmoothPlastic)
	B.sign(num, Enum.NormalId.Back, tostring(#World.doors + 1), rgb(20, 70, 160), rgb(255, 255, 255))
	-- telefonillo junto a la puerta y cámara de seguridad sobre ella (con su luz roja)
	local tf = B.part(m, Vector3.new(1.2, 2, 0.3), CFrame.new(x + 4.2, y + 4, z + d / 2 + 0.3), rgb(170, 172, 176), Enum.Material.Metal)
	tf.Name = "Telefonillo"
	for k = 0, 3 do
		B.part(m, Vector3.new(0.3, 0.25, 0.1), CFrame.new(x + 4.2, y + 3.4 + k * 0.35, z + d / 2 + 0.48), rgb(40, 40, 40), Enum.Material.SmoothPlastic)
	end
	B.part(m, Vector3.new(0.8, 0.6, 1.4), CFrame.new(x - 4, y + 8.6, z + d / 2 + 0.9), rgb(235, 235, 235), Enum.Material.SmoothPlastic)
	B.part(m, Vector3.new(0.2, 0.2, 0.1), CFrame.new(x - 4, y + 8.6, z + d / 2 + 1.65), rgb(255, 0, 0), Enum.Material.Neon)
	table.insert(World.doors, { cf = CFrame.new(x, y + 3, z + d / 2 + 4), tf = tf, model = m })
	return m
end

-- edificio al que se puede entrar: paredes con puerta delante (lado +z), tejado y luz
local function hall(parent: Instance, cx: number, cz: number, y: number, w: number, d: number, h: number, col: Color3, title: string, tcol: Color3, doorW: number): Model
	local m = Instance.new("Model")
	m.Name = title
	m:SetAttribute("Parcela", title)
	m.Parent = parent
	local t = 1.2
	B.part(m, Vector3.new(w, h, t), CFrame.new(cx, y + h / 2, cz - d / 2), col, Enum.Material.Concrete)
	B.part(m, Vector3.new(t, h, d), CFrame.new(cx - w / 2, y + h / 2, cz), col, Enum.Material.Concrete)
	B.part(m, Vector3.new(t, h, d), CFrame.new(cx + w / 2, y + h / 2, cz), col, Enum.Material.Concrete)
	local side = (w - doorW) / 2
	B.part(m, Vector3.new(side, h, t), CFrame.new(cx - w / 2 + side / 2, y + h / 2, cz + d / 2), col, Enum.Material.Concrete)
	B.part(m, Vector3.new(side, h, t), CFrame.new(cx + w / 2 - side / 2, y + h / 2, cz + d / 2), col, Enum.Material.Concrete)
	B.part(m, Vector3.new(doorW, h - 12, t), CFrame.new(cx, y + 12 + (h - 12) / 2, cz + d / 2), col, Enum.Material.Concrete)
	local roof = B.part(m, Vector3.new(w + 2, 1, d + 2), CFrame.new(cx, y + h + 0.5, cz), rgb(90, 94, 100), Enum.Material.Metal)
	B.part(m, Vector3.new(w - 2, 0.2, d - 2), CFrame.new(cx, y + 0.1, cz), rgb(225, 222, 214), Enum.Material.Marble)
	for _, lx in { -w / 4, w / 4 } do
		local l = Instance.new("PointLight")
		l.Range = 45
		l.Brightness = 1.5
		local holder = B.part(m, Vector3.new(4, 0.4, 4), CFrame.new(cx + lx, y + h - 0.4, cz), rgb(255, 250, 230), Enum.Material.Neon)
		l.Parent = holder
	end
	local sg = B.part(m, Vector3.new(math.min(w - 6, 40), 5, 0.4), CFrame.new(cx, y + h - 3.5, cz + d / 2 + 0.9), tcol, Enum.Material.SmoothPlastic)
	B.sign(sg, Enum.NormalId.Back, title, tcol, rgb(255, 255, 255))
	local _ = roof
	return m
end

-- muebles de interior (van en una carpeta "Interior" dentro del edificio: se conservan si cambias la fachada)
local function interior(m: Model): Folder
	local f = m:FindFirstChild("Interior") :: Folder?
	if f then
		return f
	end
	local nf = Instance.new("Folder")
	nf.Name = "Interior"
	nf.Parent = m
	return nf
end
local function chair(parent: Instance, cf: CFrame, col: Color3)
	local s = Instance.new("Seat")
	s.Anchored = true
	s.Size = Vector3.new(2, 0.4, 2)
	s.CFrame = cf * CFrame.new(0, 1.6, 0)
	s.Color = col
	s.Parent = parent
	B.part(parent, Vector3.new(2, 2, 0.3), cf * CFrame.new(0, 2.6, 1), col, Enum.Material.Fabric)
	B.part(parent, Vector3.new(0.3, 1.4, 0.3), cf * CFrame.new(0, 0.7, 0), rgb(60, 60, 66), Enum.Material.Metal)
end
local function promptOn(part: BasePart, action: string, object: string, f: (Player) -> ())
	local pp = Instance.new("ProximityPrompt")
	pp.ActionText = action
	pp.ObjectText = object
	pp.HoldDuration = 0.3
	pp.MaxActivationDistance = 10
	pp.RequiresLineOfSight = false
	pp.Parent = part
	pp.Triggered:Connect(f)
end
World.say = nil :: ((Player, string) -> ())?
local function say(plr: Player, t: string)
	if World.say then
		World.say(plr, t)
	end
end

-- quiosco para cambiar de trabajo
local function kiosk(parent: Instance, x: number, z: number, y: number, job: string, col: Color3)
	B.part(parent, Vector3.new(4, 5, 2), CFrame.new(x, y + 2.5, z), col, Enum.Material.SmoothPlastic)
	local top = B.part(parent, Vector3.new(4.4, 2, 2.2), CFrame.new(x, y + 6, z), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
	B.sign(top, Enum.NormalId.Back, job, rgb(255, 255, 255), col)
	B.sign(top, Enum.NormalId.Front, job, rgb(255, 255, 255), col)
	table.insert(World.spots.jobs, { job = job, cf = CFrame.new(x, y + 2.5, z) })
end

World.building = building
World.tree = tree
World.hall = hall
World.kiosk = kiosk

function World.build()
	local folder = Instance.new("Folder")
	folder.Name = "Isla"
	folder.Parent = workspace

	-- terreno: mar, playa y hierba
	local T = workspace.Terrain
	T:FillBlock(CFrame.new(0, -4, 0), Vector3.new(6600, 12, 6600), Enum.Material.Water)
	T:FillCylinder(CFrame.new(0, -3, 0), 12, Config.ISLAND_R, Enum.Material.Sand)
	T:FillCylinder(CFrame.new(0, -2, 0), 12, Config.ISLAND_R - 60, Enum.Material.Grass)

	-- base de la ciudad
	B.part(folder, Vector3.new(SPAN + 40, 1, SPAN + 40), CFrame.new(0, G, 0), rgb(150, 150, 146), Enum.Material.Pavement)
	local top = G + 0.5

	-- calles de 6 carriles (3 por sentido): doble línea amarilla en el centro, líneas discontinuas entre carriles,
	-- línea de detención y paso de cebra antes de cada cruce
	World.spots.roadTop = top + 0.2
	local L = Config.LANE
	local H = C.ROAD / 2
	local WHITE, YEL = rgb(255, 255, 255), rgb(255, 204, 0)
	local function mark(size: Vector3, x: number, z: number, col: Color3)
		B.part(folder, size, CFrame.new(x, top + 0.22, z), col, Enum.Material.SmoothPlastic)
	end
	for i = 0, C.NB do
		local p = roadCenter(i)
		B.part(folder, Vector3.new(C.ROAD, 0.2, SPAN), CFrame.new(p, top + 0.1, 0), rgb(52, 54, 58), Enum.Material.Asphalt)
		B.part(folder, Vector3.new(SPAN, 0.2, C.ROAD), CFrame.new(0, top + 0.1, p), rgb(52, 54, 58), Enum.Material.Asphalt)
		for j = 0, C.NB - 1 do
			local b = blockCenter(j)
			local len = C.BLOCK - 14
			for _, o in { -0.5, 0.5 } do
				mark(Vector3.new(0.35, 0.05, len), p + o, b, YEL)
				mark(Vector3.new(len, 0.05, 0.35), b, p + o, YEL)
			end
			for _, o in { -2 * L, -L, L, 2 * L } do
				for k = -3, 3 do
					mark(Vector3.new(0.3, 0.05, 5), p + o, b + k * 12, WHITE)
					mark(Vector3.new(5, 0.05, 0.3), b + k * 12, p + o, WHITE)
				end
			end
			-- línea de detención (solo en el lado de los carriles que llegan al cruce) y paso de cebra
			for _, e in { -1, 1 } do
				local ez = b + e * (C.BLOCK / 2 - 1)
				-- calle norte-sur: los que van hacia +z llegan al cruce de abajo (e=1) por el carril de la izquierda (x<p)
				local sideNS = if e > 0 then -1 else 1
				mark(Vector3.new(H - 0.6, 0.05, 0.8), p + sideNS * (H / 2 + 0.3), ez - e * 6, WHITE)
				mark(Vector3.new(0.8, 0.05, H - 0.6), ez - e * 6, p - sideNS * (H / 2 + 0.3), WHITE)
				for k = -5, 5 do
					mark(Vector3.new(1.8, 0.05, 4), p + k * 3.2, ez - e * 2.5, WHITE)
					mark(Vector3.new(4, 0.05, 1.8), ez - e * 2.5, p + k * 3.2, WHITE)
				end
			end
		end
	end

	-- señales oficiales de la ciudad: paso de peatones (S-13) antes de cada paso de cebra, a la derecha del conductor,
	-- y en cada entrada a la ciudad: poblado (S-500) + 50 km/h
	local sy = top + 0.4
	for i = 0, C.NB do
		local p = roadCenter(i)
		for j = 0, C.NB - 1 do
			local b = blockCenter(j)
			for _, e in { -1, 1 } do
				local cz = b + e * (C.BLOCK / 2 - 1) - e * 9
				if (i + j) % 2 == 0 then
					Signs.post(folder, Vector3.new(p - e * (H + 1.5), sy, cz), Vector3.new(0, 0, -e), { "S-13" })
				else
					Signs.post(folder, Vector3.new(cz, sy, p + e * (H + 1.5)), Vector3.new(-e, 0, 0), { "S-13" })
				end
			end
		end
		local E = SPAN / 2 - 8
		Signs.post(folder, Vector3.new(p + H + 2, sy, E), Vector3.new(0, 0, 1), { { "S-500", "Bahía Sol" }, { "R-301", 50 } })
		Signs.post(folder, Vector3.new(p - H - 2, sy, -E), Vector3.new(0, 0, -1), { { "S-500", "Bahía Sol" }, { "R-301", 50 } })
		Signs.post(folder, Vector3.new(E, sy, p - H - 2), Vector3.new(1, 0, 0), { { "S-500", "Bahía Sol" }, { "R-301", 50 } })
		Signs.post(folder, Vector3.new(-E, sy, p + H + 2), Vector3.new(-1, 0, 0), { { "S-500", "Bahía Sol" }, { "R-301", 50 } })
	end
	-- zona escolar (manzana 1,4): niños + 30 en las cuatro esquinas; hospital (3,4); parking (3,0); calle residencial (4,4)
	do
		local sx, sz = blockCenter(1), blockCenter(4)
		for _, o in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
			Signs.post(folder, Vector3.new(sx + o[1] * (C.BLOCK / 2 - 2), sy, sz + o[2] * (C.BLOCK / 2 - 2)), Vector3.new(o[1], 0, o[2]), { "P-21", { "R-301", 30 } })
		end
		Signs.post(folder, Vector3.new(blockCenter(3) - C.BLOCK / 2 + 2, sy, blockCenter(4) - C.BLOCK / 2 + 2), Vector3.new(-1, 0, -1), { "H", "R-308" })
		Signs.post(folder, Vector3.new(blockCenter(3) + C.BLOCK / 2 - 2, sy, blockCenter(0) + C.BLOCK / 2 - 2), Vector3.new(1, 0, 1), { "S-17" })
		Signs.post(folder, Vector3.new(blockCenter(4) - C.BLOCK / 2 + 2, sy, blockCenter(4) + C.BLOCK / 2 - 2), Vector3.new(-1, 0, 1), { "S-28" })
		Signs.post(folder, Vector3.new(blockCenter(2) + C.BLOCK / 2 - 2, sy, blockCenter(2) - C.BLOCK / 2 + 2), Vector3.new(1, 0, -1), { "R-307" })
	end

	-- manzanas: acera elevada y edificios
	for i = 0, C.NB - 1 do
		for j = 0, C.NB - 1 do
			local bx, bz = blockCenter(i), blockCenter(j)
			B.part(folder, Vector3.new(C.BLOCK, 0.6, C.BLOCK), CFrame.new(bx, top + 0.3, bz), rgb(196, 192, 184), Enum.Material.Concrete)
			local y = top + 0.6
			local mid = math.floor(C.NB / 2)
			if i == mid and j == mid then
				-- plaza del Ayuntamiento
				World.plaza = Vector3.new(bx, y, bz)
				B.part(folder, Vector3.new(C.BLOCK - 10, 0.2, C.BLOCK - 10), CFrame.new(bx, y + 0.1, bz), rgb(222, 206, 170), Enum.Material.Sandstone)
				local fu = B.part(folder, Vector3.new(3, 18, 18), CFrame.new(bx, y + 1.5, bz + 18) * CFrame.Angles(0, 0, math.pi / 2), rgb(220, 220, 225), Enum.Material.Marble)
				fu.Shape = Enum.PartType.Cylinder
				local wa = B.part(folder, Vector3.new(0.4, 15, 15), CFrame.new(bx, y + 3.1, bz + 18) * CFrame.Angles(0, 0, math.pi / 2), rgb(80, 170, 230), Enum.Material.Glass)
				wa.Shape = Enum.PartType.Cylinder
				wa.Transparency = 0.2
				local ay = hall(folder, bx, bz - 22, y, 50, 24, 26, rgb(240, 226, 196), "AYUNTAMIENTO", rgb(122, 90, 30), 10)
				B.part(ay, Vector3.new(10, 26, 10), CFrame.new(bx, y + 39, bz - 22), rgb(230, 214, 180), Enum.Material.Sandstone)
				local ina = interior(ay)
				-- atención ciudadana, sala de plenos y despacho de la alcaldía
				B.part(ina, Vector3.new(2.4, 3.6, 10), CFrame.new(bx - 20, y + 1.8, bz - 20), rgb(140, 100, 60), Enum.Material.Wood)
				local ac = B.part(ina, Vector3.new(10, 1.4, 0.2), CFrame.new(bx, y + 9, bz - 33.2), rgb(122, 90, 30), Enum.Material.SmoothPlastic)
				B.sign(ac, Enum.NormalId.Back, "ATENCIÓN CIUDADANA", rgb(122, 90, 30), rgb(255, 255, 255))
				promptOn(ac, "Empadronarse", "Ayuntamiento de Bahía Sol", function(plr)
					plr:SetAttribute("Empadronado", true)
					say(plr, "🏛️ ¡Ya estás empadronado en Bahía Sol! Bienvenido/a, vecino/a")
				end)
				for r = 0, 2 do
					for c = -3, 3 do
						chair(ina, CFrame.new(bx + c * 3, y, bz - 20 - r * 3), rgb(140, 30, 40))
					end
				end
				B.part(ina, Vector3.new(20, 1, 4), CFrame.new(bx, y + 0.5, bz - 28), rgb(120, 90, 50), Enum.Material.Wood)
				B.part(ina, Vector3.new(14, 3, 2), CFrame.new(bx, y + 2.5, bz - 29), rgb(90, 60, 35), Enum.Material.Wood)
				local flag = B.part(ina, Vector3.new(0.3, 10, 0.3), CFrame.new(bx + 9, y + 5, bz - 30), rgb(200, 180, 60), Enum.Material.Metal)
				B.part(ina, Vector3.new(0.1, 3, 5), CFrame.new(bx + 9, y + 8.5, bz - 27.5), rgb(200, 16, 46), Enum.Material.Fabric)
				local _f = flag
				local clock = B.part(folder, Vector3.new(7, 7, 0.4), CFrame.new(bx, y + 46, bz - 16.8), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
				B.sign(clock, Enum.NormalId.Front, "🕐", rgb(255, 255, 255), rgb(20, 20, 20))
				local sg = B.part(folder, Vector3.new(30, 4, 0.4), CFrame.new(bx, y + 22, bz - 9.8), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
				B.sign(sg, Enum.NormalId.Back, "AYUNTAMIENTO", rgb(122, 90, 30), rgb(255, 255, 255))
				ay.Name = "Ayuntamiento"
				ay:SetAttribute("Parcela", "Ayuntamiento")
				-- gran cartel con el logo junto a la plaza
				B.part(folder, Vector3.new(1, 22, 1), CFrame.new(bx - 38, y + 11, bz + 30), rgb(60, 64, 70), Enum.Material.Metal)
				local bb = B.part(folder, Vector3.new(1, 20, 25), CFrame.new(bx - 38, y + 26, bz + 30), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
				B.sign(bb, Enum.NormalId.Right, "BAHÍA SOL", rgb(255, 255, 255), rgb(200, 16, 46), true)
				B.sign(bb, Enum.NormalId.Left, "BAHÍA SOL", rgb(255, 255, 255), rgb(200, 16, 46), true)
				local sp = Instance.new("SpawnLocation")
				sp.Anchored = true
				sp.Size = Vector3.new(10, 1, 10)
				sp.CFrame = CFrame.new(bx, y + 0.5, bz + 38)
				sp.Color = rgb(200, 16, 46)
				sp.Material = Enum.Material.Neon
				sp.Duration = 0
				sp.Parent = folder
			elseif i == 0 and j == C.NB - 1 then
				-- parque
				B.part(folder, Vector3.new(C.BLOCK - 6, 0.2, C.BLOCK - 6), CFrame.new(bx, y + 0.1, bz), rgb(86, 160, 72), Enum.Material.Grass)
				for k = 1, 14 do
					tree(folder, bx + (math.random() - 0.5) * 80, bz + (math.random() - 0.5) * 80, y)
				end
			elseif i == C.NB - 1 and j == 0 then
				-- TV Bahía Sol
				local tv = building(folder, bx, bz, y, 60, 60, 70)
				tv.Name = "TV Bahía Sol"
				local sg = B.part(folder, Vector3.new(40, 10, 0.4), CFrame.new(bx, y + 60, bz + 30.5), rgb(200, 16, 46), Enum.Material.SmoothPlastic)
				B.sign(sg, Enum.NormalId.Back, "TV BAHÍA SOL", rgb(200, 16, 46), rgb(255, 255, 255))
				-- pantalla gigante con la tele en directo
				local scr = B.part(folder, Vector3.new(44, 24, 0.6), CFrame.new(bx, y + 36, bz + 30.6), rgb(10, 10, 12), Enum.Material.SmoothPlastic)
				local g = B.sign(scr, Enum.NormalId.Back, "TV BAHÍA SOL · EN DIRECTO", rgb(10, 14, 30), rgb(255, 255, 255))
				local tl = g:FindFirstChildOfClass("TextLabel")
				if tl then
					table.insert(B.screens, tl)
				end
			elseif i == 0 and j == 0 then
				-- comisaría con calabozo
				hall(folder, bx, bz, y, 70, 50, 22, rgb(222, 230, 240), "POLICÍA LOCAL", rgb(31, 59, 153), 10)
				B.part(folder, Vector3.new(20, 4, 3), CFrame.new(bx + 10, y + 2, bz + 6), rgb(60, 70, 90), Enum.Material.Wood)
				-- calabozo en la esquina del fondo: rejas por delante y por el lado
				local cx, cz = bx - 25, bz - 16
				for k = -7, 7, 1.4 do
					B.part(folder, Vector3.new(0.4, 22, 0.4), CFrame.new(cx + k, y + 11, cz + 8), rgb(70, 72, 78), Enum.Material.Metal)
					B.part(folder, Vector3.new(0.4, 22, 0.4), CFrame.new(cx + 8, y + 11, cz + k), rgb(70, 72, 78), Enum.Material.Metal)
				end
				B.part(folder, Vector3.new(6, 1.2, 3), CFrame.new(cx - 3, y + 0.6, cz - 5), rgb(120, 110, 100), Enum.Material.Wood)
				World.spots.jail = CFrame.new(cx, y + 3, cz)
				World.spots.jailExit = CFrame.new(bx, y + 3, bz + 34)
				kiosk(folder, bx + 30, bz + 40, y, "POLICÍA", rgb(31, 59, 153))
				table.insert(World.spots.vehicles, { kind = "police", cf = CFrame.new(bx - 22, y + 2.2, bz + 38) * CFrame.Angles(0, math.pi / 2, 0) })
				table.insert(World.spots.vehicles, { kind = "police", cf = CFrame.new(bx + 2, y + 2.2, bz + 38) * CFrame.Angles(0, math.pi / 2, 0) })
			elseif i == 1 and j == 0 then
				-- parque de bomberos con garaje
				hall(folder, bx, bz, y, 70, 50, 24, rgb(240, 226, 214), "BOMBEROS", rgb(200, 20, 30), 30)
				kiosk(folder, bx + 30, bz + 40, y, "BOMBERO", rgb(200, 20, 30))
				table.insert(World.spots.vehicles, { kind = "fire", cf = CFrame.new(bx - 8, y + 2.6, bz + 4) })
				table.insert(World.spots.vehicles, { kind = "fire", cf = CFrame.new(bx + 8, y + 2.6, bz + 4) })
			elseif i == 2 and j == 0 then
				-- Banco del Sol: columnas, mostrador y cámara acorazada
				local bank = hall(folder, bx, bz, y, 60, 44, 26, rgb(244, 236, 214), "BANCO DEL SOL", rgb(20, 110, 70), 10)
				local inb = interior(bank)
				-- ventanillas con cristal y cajeros, cola con postes, sala de espera, despacho y cajeros automáticos
				for k = -1, 1 do
					local wx = bx + k * 11
					B.part(inb, Vector3.new(9, 0.3, 3.4), CFrame.new(wx, y + 4.1, bz + 2), rgb(230, 225, 215), Enum.Material.Marble)
					local gl = B.part(inb, Vector3.new(9, 5, 0.2), CFrame.new(wx, y + 6.7, bz + 3.4), rgb(200, 230, 240), Enum.Material.Glass)
					gl.Transparency = 0.6
					local num = B.part(inb, Vector3.new(3, 1.2, 0.2), CFrame.new(wx, y + 9.8, bz + 3.4), rgb(20, 110, 70), Enum.Material.SmoothPlastic)
					B.sign(num, Enum.NormalId.Back, "VENTANILLA " .. (k + 2), rgb(20, 110, 70), rgb(255, 255, 255))
					local scr = B.part(inb, Vector3.new(2.2, 1.6, 0.2), CFrame.new(wx - 2, y + 5.2, bz + 1), rgb(20, 24, 30), Enum.Material.SmoothPlastic)
					local _ = scr
					chair(inb, CFrame.new(wx, y, bz - 2) * CFrame.Angles(0, math.pi, 0), rgb(40, 40, 46))
				end
				for k = 0, 5 do
					B.part(inb, Vector3.new(0.4, 3.4, 0.4), CFrame.new(bx - 12 + k * 5, y + 1.7, bz + 10), rgb(200, 170, 60), Enum.Material.Metal)
				end
				local rope = B.part(inb, Vector3.new(25, 0.3, 0.3), CFrame.new(bx + 0.5, y + 3, bz + 10), rgb(150, 20, 40), Enum.Material.Fabric)
				local _r = rope
				for k = 0, 4 do
					chair(inb, CFrame.new(bx - 26, y, bz + 2 + k * 3) * CFrame.Angles(0, -math.pi / 2, 0), rgb(20, 110, 70))
				end
				local turn = B.part(inb, Vector3.new(2, 4, 1), CFrame.new(bx + 14, y + 2, bz + 16), rgb(230, 230, 230), Enum.Material.SmoothPlastic)
				B.sign(turn, Enum.NormalId.Back, "🎫 TURNO", rgb(230, 230, 230), rgb(20, 110, 70))
				promptOn(turn, "Coger número", "Banco del Sol", function(plr)
					say(plr, "🎫 Tu número es el " .. math.random(10, 99) .. ". Espera a que te llamen en la pantalla")
				end)
				-- despacho del director
				B.part(inb, Vector3.new(0.6, 12, 14), CFrame.new(bx + 20, y + 6, bz - 13), rgb(220, 214, 200), Enum.Material.Plaster)
				B.part(inb, Vector3.new(6, 3, 3), CFrame.new(bx + 25, y + 1.5, bz - 13), rgb(90, 60, 35), Enum.Material.Wood)
				chair(inb, CFrame.new(bx + 27, y, bz - 13) * CFrame.Angles(0, -math.pi / 2, 0), rgb(30, 30, 30))
				local dn = B.part(inb, Vector3.new(0.2, 1.2, 5), CFrame.new(bx + 19.6, y + 9, bz - 13), rgb(20, 110, 70), Enum.Material.SmoothPlastic)
				B.sign(dn, Enum.NormalId.Left, "DIRECCIÓN", rgb(20, 110, 70), rgb(255, 255, 255))
				-- cajeros automáticos en la fachada
				for k = -1, 1, 2 do
					local atm = B.part(inb, Vector3.new(3, 5, 1.4), CFrame.new(bx + k * 20, y + 2.5, bz + 22.8), rgb(60, 66, 74), Enum.Material.Metal)
					local sc2 = B.part(inb, Vector3.new(1.8, 1.2, 0.1), CFrame.new(bx + k * 20, y + 3.6, bz + 23.55), rgb(40, 120, 200), Enum.Material.Neon)
					B.sign(sc2, Enum.NormalId.Back, "CAJERO", rgb(40, 120, 200), rgb(255, 255, 255))
					promptOn(atm, "Consultar saldo", "Cajero automático", function(plr)
						local ls = plr:FindFirstChild("leaderstats")
						local mo = ls and ls:FindFirstChild("Dinero") :: IntValue?
						say(plr, "🏧 Saldo disponible: $" .. (if mo then mo.Value else 0))
					end)
				end
				for k = -2, 2 do
					local col = B.part(folder, Vector3.new(24, 2.4, 2.4), CFrame.new(bx + k * 11, y + 12, bz + 26) * CFrame.Angles(0, 0, math.pi / 2), rgb(250, 246, 236), Enum.Material.Marble)
					col.Shape = Enum.PartType.Cylinder
				end
				B.part(folder, Vector3.new(36, 4, 3), CFrame.new(bx, y + 2, bz + 2), rgb(120, 90, 50), Enum.Material.Wood)
				local vd = B.part(folder, Vector3.new(1, 12, 12), CFrame.new(bx, y + 6.5, bz - 21) * CFrame.Angles(0, math.pi / 2, 0), rgb(150, 155, 162), Enum.Material.DiamondPlate)
				vd.Shape = Enum.PartType.Cylinder
				World.spots.vault = CFrame.new(bx, y + 3, bz - 17)
				kiosk(folder, bx + 26, bz + 40, y, "BANQUERO", rgb(20, 110, 70))
			elseif (i == 3 and j == 2) or (i == 1 and j == 4) or (i == 3 and j == 4) or (i == 0 and j == 2) or (i == 1 and j == 2) or (i == 3 and j == 0) or (i == 2 and j == 4) then
				-- solares reservados: hotel, escuela, hospital, cuartel y concesionario (los construye Places)
				table.insert(World.spots.reserved, { i = i, j = j, x = bx, z = bz, y = y })
			elseif i == C.NB - 1 and j == C.NB - 1 then
				-- aparcamiento: coches, camiones y autobús
				B.part(folder, Vector3.new(C.BLOCK - 4, 0.2, C.BLOCK - 4), CFrame.new(bx, y + 0.1, bz), rgb(60, 62, 66), Enum.Material.Asphalt)
				for k = 0, 7 do
					local x = bx - 42 + k * 12
					B.part(folder, Vector3.new(0.4, 0.05, 16), CFrame.new(x - 6, y + 0.22, bz - 34), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
					local sty = { "utilitario", "berlina", "suv", "deportivo", "berlina", "pickup", "super", "utilitario" }
					table.insert(World.spots.vehicles, { kind = if sty[k + 1] == "pickup" then "pickup" else "car", style = sty[k + 1], cf = CFrame.new(x, y + 2.2, bz - 34) })
				end
				for k = 0, 2 do
					table.insert(World.spots.vehicles, { kind = "truck", cf = CFrame.new(bx - 36 + k * 14, y + 2.6, bz + 10) })
				end
				table.insert(World.spots.vehicles, { kind = "bus", cf = CFrame.new(bx + 28, y + 2.6, bz + 10) })
				-- motos y ciclomotores
				for k = 0, 3 do
					table.insert(World.spots.vehicles, { kind = if k < 2 then "moped" else "moto", cf = CFrame.new(bx - 40 + k * 5, y + 1.7, bz + 34) })
				end
				table.insert(World.spots.vehicles, { kind = "van", cf = CFrame.new(bx + 28, y + 2.4, bz + 34) })
				kiosk(folder, bx + 40, bz + 40, y, "CONDUCTOR", rgb(230, 170, 0))
			else
				-- cuatro solares por manzana: más altos cerca del centro
				local dc = math.max(math.abs(i - mid), math.abs(j - mid))
				for _, o in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
					local h = math.random(24, 60) + (2 - dc) * math.random(20, 50)
					building(folder, bx + o[1] * C.BLOCK / 4, bz + o[2] * C.BLOCK / 4, y, 38, 38, math.max(20, h))
				end
			end
		end
	end

	-- farolas en los cruces
	for i = 0, C.NB do
		for j = 0, C.NB do
			lamp(folder, roadCenter(i) + C.ROAD / 2 + 1.5, roadCenter(j) + C.ROAD / 2 + 1.5, top + 0.6)
		end
	end

	-- palmeras por toda la playa
	for k = 0, 89 do
		local a = k * math.pi * 2 / 90
		local r = Config.ISLAND_R - 35 + math.random() * 10
		palm(folder, math.cos(a) * r, math.sin(a) * r, G - 1)
	end
	-- árboles entre la ciudad y el tren
	for k = 1, 60 do
		local a = math.random() * math.pi * 2
		local r = 530 + math.random() * 120
		local tx, tz = math.cos(a) * r, math.sin(a) * r
		if math.abs(tx) > 200 or math.abs(math.abs(tz) - 520) > 120 then
			tree(folder, tx, tz, G - 0.5)
		end
	end
	-- carretera al aeropuerto (cruza la vía por un paso a nivel)
	local rz = roadCenter(3)
	local x0, x1 = SPAN / 2 + 20, 780
	local function road(xa: number, xb: number)
		B.part(folder, Vector3.new(xb - xa, 1.2, 30), CFrame.new((xa + xb) / 2, G - 0.1, rz), rgb(52, 54, 58), Enum.Material.Asphalt)
		for x = xa + 6, xb - 6, 14 do
			B.part(folder, Vector3.new(6, 0.05, 0.4), CFrame.new(x, G + 0.52, rz), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
		end
	end
	local rin = Config.RAIL_R - Config.TRACK_OFF - 8
	local rout = Config.RAIL_R + Config.TRACK_OFF + 8
	local xin = math.sqrt(rin * rin - rz * rz)
	local xout = math.sqrt(rout * rout - rz * rz)
	road(x0, xin)
	road(xout, x1)
	World.spots.crossing = Vector3.new((xin + xout) / 2, G, rz)
	-- P-7 paso a nivel con barreras, antes de llegar por cada lado
	Signs.post(folder, Vector3.new(xin - 80, G + 0.4, rz + 18), Vector3.new(-1, 0, 0), { "P-7", { "R-301", 50 } })
	Signs.post(folder, Vector3.new(xout + 80, G + 0.4, rz - 18), Vector3.new(1, 0, 0), { "P-7", { "R-301", 50 } })
	-- señales de paso a nivel
	for _, x in { xin - 4, xout + 4 } do
		B.part(folder, Vector3.new(0.5, 9, 0.5), CFrame.new(x, G + 4.5, rz - 17), rgb(220, 220, 220), Enum.Material.Metal)
		local cross = B.part(folder, Vector3.new(0.3, 1, 7), CFrame.new(x, G + 9, rz - 17) * CFrame.Angles(math.rad(45), 0, 0), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
		local cross2 = B.part(folder, Vector3.new(0.3, 1, 7), CFrame.new(x, G + 9, rz - 17) * CFrame.Angles(math.rad(-45), 0, 0), rgb(200, 20, 30), Enum.Material.SmoothPlastic)
		local _a, _b = cross, cross2
	end
	-- aeropuerto: pista con marcas, terminal y plataforma
	local ax = 800
	B.part(folder, Vector3.new(36, 1.2, 360), CFrame.new(ax, G - 0.1, 0), rgb(46, 48, 52), Enum.Material.Asphalt)
	for z = -160, 160, 24 do
		B.part(folder, Vector3.new(1, 0.05, 10), CFrame.new(ax, G + 0.52, z), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
	end
	for _, zz in { -172, 172 } do
		for k = -5, 5 do
			B.part(folder, Vector3.new(1.6, 0.05, 8), CFrame.new(ax + k * 3, G + 0.52, zz - math.sign(zz) * 6), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
		end
	end
	B.part(folder, Vector3.new(40, 1.2, 140), CFrame.new(ax - 38, G - 0.1, 20), rgb(80, 82, 86), Enum.Material.Concrete)
	local term = hall(folder, 752, -90, G + 0.5, 30, 60, 18, rgb(236, 242, 248), "AEROPUERTO", rgb(29, 78, 216), 10)
	term:PivotTo(term:GetPivot() * CFrame.Angles(0, math.pi / 2, 0))
	table.insert(World.spots.vehicles, { kind = "plane", cf = CFrame.new(ax, G + 3.5, 120) })
	table.insert(World.spots.vehicles, { kind = "plane", cf = CFrame.new(ax - 40, G + 3.5, 60) })
	kiosk(folder, 770, 30, G + 0.5, "PILOTO", rgb(29, 78, 216))
	kiosk(folder, 770, 44, G + 0.5, "AZAFATO", rgb(230, 90, 160))

end

return World
