--!strict
-- Bahía Sol · isla, ciudad, playa, palmeras y farolas
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))
local B = require(script.Parent:WaitForChild("Build"))
local rgb = B.rgb

local World = {}
World.lamps = {} :: { Light }
World.carSpots = {} :: { CFrame }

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
local function building(parent: Instance, x: number, z: number, y: number, w: number, d: number, h: number)
	local cols = { rgb(232, 226, 214), rgb(205, 214, 222), rgb(240, 214, 196), rgb(186, 196, 210), rgb(250, 240, 220), rgb(214, 190, 170) }
	local m = Instance.new("Model")
	m.Name = "Edificio"
	m.Parent = parent
	B.part(m, Vector3.new(w, h, d), CFrame.new(x, y + h / 2, z), cols[math.random(#cols)], Enum.Material.Concrete)
	local glass = if math.random() < 0.5 then rgb(40, 70, 110) else rgb(60, 90, 96)
	local yy = 6
	while yy < h - 4 do
		local g = B.part(m, Vector3.new(w + 0.4, 3.2, d + 0.4), CFrame.new(x, y + yy, z), glass, Enum.Material.Glass)
		g.Reflectance = 0.15
		yy += 8
	end
	-- puerta y toldo
	B.part(m, Vector3.new(6, 7, 0.4), CFrame.new(x, y + 3.5, z + d / 2 + 0.2), rgb(40, 40, 44), Enum.Material.Glass)
	B.part(m, Vector3.new(9, 0.5, 3), CFrame.new(x, y + 7.6, z + d / 2 + 1.5), rgb(200, 16, 46), Enum.Material.Fabric)
	-- azotea
	B.part(m, Vector3.new(w * 0.3, 3, d * 0.3), CFrame.new(x + w * 0.2, y + h + 1.5, z - d * 0.2), rgb(150, 154, 160), Enum.Material.Metal)
	return m
end

function World.build()
	local folder = Instance.new("Folder")
	folder.Name = "Isla"
	folder.Parent = workspace

	-- terreno: mar, playa y hierba
	local T = workspace.Terrain
	T:FillBlock(CFrame.new(0, -8, 0), Vector3.new(3200, 20, 3200), Enum.Material.Water)
	T:FillCylinder(CFrame.new(0, -3, 0), 12, Config.ISLAND_R, Enum.Material.Sand)
	T:FillCylinder(CFrame.new(0, -2, 0), 12, Config.ISLAND_R - 60, Enum.Material.Grass)

	-- base de la ciudad
	B.part(folder, Vector3.new(SPAN + 40, 1, SPAN + 40), CFrame.new(0, G, 0), rgb(150, 150, 146), Enum.Material.Pavement)
	local top = G + 0.5

	-- calles con línea central discontinua
	for i = 0, C.NB do
		local p = roadCenter(i)
		B.part(folder, Vector3.new(C.ROAD, 0.2, SPAN), CFrame.new(p, top + 0.1, 0), rgb(52, 54, 58), Enum.Material.Asphalt)
		B.part(folder, Vector3.new(SPAN, 0.2, C.ROAD), CFrame.new(0, top + 0.1, p), rgb(52, 54, 58), Enum.Material.Asphalt)
		for j = 0, C.NB - 1 do
			local b = blockCenter(j)
			for k = -4, 4 do
				local o = b + k * 11
				B.part(folder, Vector3.new(0.5, 0.05, 6), CFrame.new(p, top + 0.22, o), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
				B.part(folder, Vector3.new(6, 0.05, 0.5), CFrame.new(o, top + 0.22, p), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
			end
			-- sitios para aparcar coches (carril derecho, mirando hacia -Z)
			if (i + j) % 2 == 0 then
				table.insert(World.carSpots, CFrame.new(p + C.ROAD / 4, top + 3, b + 20))
			end
		end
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
				B.part(folder, Vector3.new(C.BLOCK - 10, 0.2, C.BLOCK - 10), CFrame.new(bx, y + 0.1, bz), rgb(222, 206, 170), Enum.Material.Sandstone)
				local fu = B.part(folder, Vector3.new(3, 18, 18), CFrame.new(bx, y + 1.5, bz + 18) * CFrame.Angles(0, 0, math.pi / 2), rgb(220, 220, 225), Enum.Material.Marble)
				fu.Shape = Enum.PartType.Cylinder
				local wa = B.part(folder, Vector3.new(0.4, 15, 15), CFrame.new(bx, y + 3.1, bz + 18) * CFrame.Angles(0, 0, math.pi / 2), rgb(80, 170, 230), Enum.Material.Glass)
				wa.Shape = Enum.PartType.Cylinder
				wa.Transparency = 0.2
				local ay = B.part(folder, Vector3.new(50, 26, 24), CFrame.new(bx, y + 13, bz - 22), rgb(240, 226, 196), Enum.Material.Sandstone)
				B.part(folder, Vector3.new(10, 26, 10), CFrame.new(bx, y + 39, bz - 22), rgb(230, 214, 180), Enum.Material.Sandstone)
				local clock = B.part(folder, Vector3.new(7, 7, 0.4), CFrame.new(bx, y + 46, bz - 16.8), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
				B.sign(clock, Enum.NormalId.Front, "🕐", rgb(255, 255, 255), rgb(20, 20, 20))
				local sg = B.part(folder, Vector3.new(30, 4, 0.4), CFrame.new(bx, y + 22, bz - 9.8), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
				B.sign(sg, Enum.NormalId.Back, "AYUNTAMIENTO", rgb(122, 90, 30), rgb(255, 255, 255))
				ay.Name = "Ayuntamiento"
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
		local r = 470 + math.random() * 150
		tree(folder, math.cos(a) * r, math.sin(a) * r, G - 0.5)
	end
end

return World
