--!strict
-- Bahía Sol · vehículos que se conducen: coches, camiones, autobús, policía, bomberos y aviones.
-- E para subir · W/S acelerar y frenar · A/D girar · Espacio para bajarte · G claxon · F sirena (policía y bomberos)
-- Avión: W para acelerar; a más de 70 despega y sube solo; S para frenar y bajar; A/D para girar.
-- Los vehículos "flotan" a la altura de la suspensión con un rayo hacia el suelo: suben bordillos sin atascarse.
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local B = require(script.Parent:WaitForChild("Build"))
local Drive = require(script.Parent:WaitForChild("Drive"))
local Custom = require(script.Parent:WaitForChild("Custom"))
local rgb = B.rgb
-- grupos de colisión: los vehículos chocan entre sí y con edificios, pero no empujan ni lanzan a las personas
local PhysicsService = game:GetService("PhysicsService")
pcall(function()
	PhysicsService:RegisterCollisionGroup("Vehiculo")
	PhysicsService:RegisterCollisionGroup("Personaje")
	PhysicsService:CollisionGroupSetCollidable("Vehiculo", "Personaje", false)
end)
local Cars = {}
export type VehT = { model: Model, chassis: BasePart, seat: VehicleSeat, lv: LinearVelocity, ao: AlignOrientation, yaw: number, speed: number, kind: string, spec: any, engine: Sound?, siren: boolean, lights: { BasePart }, alt: number }
local list = {} :: { VehT }
Cars.list = list
-- caja invisible de choque que cubre toda la carrocería
function Cars.crashBox(m: Model, root: BasePart, size: Vector3, anchored: boolean): BasePart
	local h = math.max(2.6, size.Y * 2.4)
	local box = B.part(m, Vector3.new(size.X, h, size.Z), root.CFrame * CFrame.new(0, h / 2 - size.Y / 2, 0), rgb(255, 0, 0), Enum.Material.SmoothPlastic, false)
	box.Name = "Choque"
	box.Transparency = 1
	box.CanCollide = true
	box.CanQuery = false
	box.Massless = true
	box.CollisionGroup = "Vehiculo"
	root.CollisionGroup = "Vehiculo"
	if anchored then
		box.Anchored = false
	end
	B.weld(root, box)
	return box
end

Cars.onCabin = nil :: ((Player, boolean, number) -> number)?
local COLORS = { rgb(214, 40, 40), rgb(240, 240, 236), rgb(30, 30, 34), rgb(31, 95, 191), rgb(242, 194, 0), rgb(42, 157, 85), rgb(150, 155, 162), rgb(255, 120, 40) }

-- datos de cada tipo: tamaño del chasis, altura de suspensión, velocidades
local SPEC = {
	car = { size = Vector3.new(6, 1.2, 13), hover = 2.1, max = 115, acc = 38, turn = 1.7, name = "Coche" },
	police = { size = Vector3.new(6, 1.2, 13.5), hover = 2.1, max = 125, acc = 42, turn = 1.8, name = "Coche de policía" },
	truck = { size = Vector3.new(7, 1.5, 22), hover = 2.5, max = 80, acc = 18, turn = 1.1, name = "Camión" },
	fire = { size = Vector3.new(7.4, 1.5, 24), hover = 2.5, max = 90, acc = 22, turn = 1.1, name = "Camión de bomberos" },
	bus = { size = Vector3.new(7.6, 1.5, 28), hover = 2.5, max = 75, acc = 16, turn = 1.0, name = "Autobús" },
	plane = { size = Vector3.new(5, 2, 38), hover = 3.4, max = 170, acc = 26, turn = 0.9, name = "Avión" },
	taxi = { size = Vector3.new(6, 1.2, 13), hover = 2.1, max = 115, acc = 38, turn = 1.7, name = "Taxi" },
	guardia = { size = Vector3.new(6, 1.2, 13.5), hover = 2.1, max = 130, acc = 44, turn = 1.8, name = "Guardia Civil" },
	ambulance = { size = Vector3.new(6.8, 1.4, 16), hover = 2.3, max = 120, acc = 36, turn = 1.5, name = "Ambulancia" },
	swat = { size = Vector3.new(7, 1.5, 17), hover = 2.4, max = 115, acc = 34, turn = 1.4, name = "Furgón SWAT" },
	moto = { size = Vector3.new(2.2, 1, 7), hover = 1.7, max = 130, acc = 50, turn = 2.3, name = "Moto" },
	boat = { size = Vector3.new(8, 1.5, 20), hover = 1.4, max = 90, acc = 30, turn = 1.3, name = "Lancha" },
	pickup = { size = Vector3.new(6.4, 1.3, 15), hover = 2.3, max = 110, acc = 34, turn = 1.5, name = "Pickup" },
	van = { size = Vector3.new(6.8, 1.4, 15), hover = 2.3, max = 100, acc = 28, turn = 1.4, name = "Furgoneta adaptada" },
	bike = { size = Vector3.new(1.4, 0.8, 5), hover = 1.2, max = 30, acc = 16, turn = 2.4, name = "Bicicleta" },
	moped = { size = Vector3.new(2, 0.9, 6), hover = 1.6, max = 41, acc = 30, turn = 2.4, name = "Ciclomotor" },
	scooter = { size = Vector3.new(1.4, 0.6, 4), hover = 0.9, max = 23, acc = 18, turn = 2.6, name = "Patinete eléctrico" },
	tractor = { size = Vector3.new(6, 1.4, 10), hover = 2.6, max = 45, acc = 20, turn = 1.6, name = "Tractor" },
	heli = { size = Vector3.new(6, 2, 20), hover = 2.6, max = 110, acc = 30, turn = 1.6, name = "Helicóptero" },
}
-- vehículos de emergencia con sirena
local SIREN = { police = true, fire = true, guardia = true, ambulance = true, swat = true }
Cars.SIREN = SIREN
Cars.autopilot = nil :: ((any, number, number, number, Player) -> (number, number))?
Cars.inputs = {} :: { [Player]: { thr: number, steer: number, t: number } }
function Cars.input(plr: Player): (number, number)
	local inp = Cars.inputs[plr]
	if inp and os.clock() - inp.t < 0.6 then
		return inp.thr, inp.steer
	end
	local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
	local s = h and h.SeatPart
	if s and s:IsA("VehicleSeat") then
		return s.ThrottleFloat, s.SteerFloat
	end
	return 0, 0
end
Cars.SPEC = SPEC

-- piezas de la carrocería, pegadas al chasis (sirve también para los coches que circulan solos)
function Cars.body(m: Model, ch: BasePart, kind: string, color: Color3, style: string?, full: boolean?): ({ BasePart }, any)
	local lights = {}
	local extra: any = { pass = {} }
	local function add(size: Vector3, x: number, y: number, z: number, col: Color3, mat: Enum.Material?): Part
		local p = B.part(m, size, ch.CFrame * CFrame.new(x, y, z), col, mat, false)
		p.Massless = true
		p.CanCollide = false
		B.weld(ch, p)
		return p
	end
	local glassC = rgb(25, 30, 40)
	local function wheels(xs: number, zs: { number }, r: number)
		for _, z in zs do
			for _, x in { -xs, xs } do
				local wh = add(Vector3.new(1.1, r * 2, r * 2), x, -0.2, z, rgb(20, 20, 22), Enum.Material.SmoothPlastic)
				wh.Shape = Enum.PartType.Cylinder
			end
		end
	end
	local function logo(x: number, y: number, z: number, s: number)
		local lg = add(Vector3.new(0.1, s * 0.8, s), x, y, z, color)
		B.sign(lg, Enum.NormalId.Right, "BS", color, color, true)
	end
	if kind == "car" or kind == "police" or kind == "taxi" or kind == "guardia" or kind == "pickup" then
		local bodyC = if kind == "police" or kind == "taxi" then rgb(245, 245, 245) elseif kind == "guardia" then rgb(28, 92, 58) else color
		local st = if kind == "pickup" then "pickup" else style or "berlina"
		local roofH, roofL, low = 1.9, 6.4, 0
		if st == "suv" then
			roofH, roofL = 2.6, 8
		elseif st == "deportivo" then
			roofH, roofL, low = 1.4, 5, -0.3
		elseif st == "super" then
			roofH, roofL, low = 1.2, 4.4, -0.5
		elseif st == "utilitario" then
			roofH, roofL = 2.1, 7
		elseif st == "pickup" then
			roofH, roofL = 2.4, 5
		end
		local cz = if st == "pickup" then -1.6 else 0.8
		add(Vector3.new(6.4, 1.8, 13.4), 0, 1.2 + low, 0, bodyC, Enum.Material.SmoothPlastic)
		if not full then
			add(Vector3.new(5.8, roofH, roofL), 0, 2.1 + low + roofH / 2, cz, bodyC, Enum.Material.SmoothPlastic)
			local gl = add(Vector3.new(5.9, roofH * 0.72, roofL + 0.1), 0, 2.1 + low + roofH / 2 + 0.05, cz, glassC, Enum.Material.Glass)
			gl.Transparency = 0.25
		else
			-- habitáculo hueco: techo, pilares, lunas (normales o tintadas) e interior completo
			local H = roofH + 1.2
			local yb = 2.1 + low
			local front, back = cz - roofL / 2, cz + roofL / 2
			local tinted = math.random() < 0.4
			local gc = if tinted then rgb(25, 28, 34) else rgb(190, 215, 235)
			local gt = if tinted then 0.35 else 0.7
			add(Vector3.new(5.9, 0.3, roofL), 0, yb + H, cz, bodyC, Enum.Material.SmoothPlastic)
			for _, px in { -2.8, 2.8 } do
				for _, pz in { front, back } do
					add(Vector3.new(0.3, H, 0.3), px, yb + H / 2, pz, bodyC, Enum.Material.SmoothPlastic)
				end
			end
			local ws = add(Vector3.new(5.4, H - 0.2, 0.15), 0, yb + H / 2, front, rgb(190, 215, 235), Enum.Material.Glass)
			ws.Transparency = 0.75
			for _, g in { add(Vector3.new(5.4, H - 0.2, 0.15), 0, yb + H / 2, back, gc, Enum.Material.Glass), add(Vector3.new(0.15, H - 0.4, roofL - 0.4), -2.85, yb + H / 2, cz, gc, Enum.Material.Glass), add(Vector3.new(0.15, H - 0.4, roofL - 0.4), 2.85, yb + H / 2, cz, gc, Enum.Material.Glass) } do
				g.Transparency = gt
			end
			-- salpicadero, volante y retrovisores
			add(Vector3.new(5.4, 0.9, 1), 0, yb + 0.45, front + 0.6, rgb(30, 30, 34), Enum.Material.SmoothPlastic)
			local scr = add(Vector3.new(1.2, 0.7, 0.1), 0.6, yb + 1.1, front + 0.95, rgb(20, 60, 90), Enum.Material.Neon)
			scr.Transparency = 0.2
			local wheel = add(Vector3.new(0.2, 1.2, 1.2), -1.3, yb + 1.1, front + 1.3, rgb(25, 25, 25), Enum.Material.SmoothPlastic)
			wheel.Shape = Enum.PartType.Cylinder
			wheel.CFrame = ch.CFrame * CFrame.new(-1.3, yb + 1.1, front + 1.3) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, 0.35)
			local rm = add(Vector3.new(0.9, 0.3, 0.08), 0, yb + H - 0.4, front + 0.4, rgb(220, 230, 240), Enum.Material.Glass)
			rm.Reflectance = 0.8
			for _, sx in { -1, 1 } do
				add(Vector3.new(0.6, 0.12, 0.2), sx * 3.25, yb + 0.7, front + 0.4, bodyC, Enum.Material.SmoothPlastic)
				local sm = add(Vector3.new(0.25, 0.55, 0.8), sx * 3.6, yb + 0.75, front + 0.4, bodyC, Enum.Material.SmoothPlastic)
				local mg = add(Vector3.new(0.05, 0.45, 0.7), sx * 3.6, yb + 0.75, front + 0.82, rgb(220, 230, 240), Enum.Material.Glass)
				mg.Reflectance = 0.8
				local _ = sm
			end
			-- asientos (delanteros y banqueta trasera)
			local seatC = if tinted then rgb(30, 30, 34) else rgb(120, 90, 70)
			local fz = front + 2.4
			local rz = math.min(back - 0.9, fz + 2.6)
			for _, sp in { { -1.3, fz }, { 1.3, fz }, { -1.3, rz }, { 1.3, rz } } do
				add(Vector3.new(2, 0.5, 1.8), sp[1], yb - 0.05, sp[2], seatC, Enum.Material.Fabric)
				add(Vector3.new(2, 2.2, 0.4), sp[1], yb + 1, sp[2] + 1, seatC, Enum.Material.Fabric)
			end
			extra.driver = CFrame.new(-1.3, yb + 0.6, fz)
			for _, sp in { { 1.3, fz }, { -1.3, rz }, { 1.3, rz } } do
				if st ~= "deportivo" and st ~= "super" or sp[2] == fz then
					table.insert(extra.pass, CFrame.new(sp[1], yb + 0.6, sp[2]))
				end
			end
			-- maletero (o caja de la pickup)
			if st == "pickup" then
				for _, bx in { -3.05, 3.05 } do
					add(Vector3.new(0.3, 1.6, 6), bx, yb + 0.8, 3.6, bodyC, Enum.Material.SmoothPlastic)
				end
				add(Vector3.new(6.4, 1.6, 0.3), 0, yb + 0.8, 6.6, bodyC, Enum.Material.SmoothPlastic)
				add(Vector3.new(5.8, 0.1, 6), 0, yb + 0.02, 3.6, rgb(40, 40, 44), Enum.Material.DiamondPlate)
			else
				local lid = B.part(m, Vector3.new(6, 0.25, math.max(1, 6.7 - back)), ch.CFrame, bodyC, Enum.Material.SmoothPlastic, false)
				lid.Massless = true
				lid.CanCollide = false
				lid.Name = "Maletero"
				local hingeZ = back
				local w = Instance.new("Weld")
				w.Part0 = ch
				w.Part1 = lid
				w.C0 = CFrame.new(0, yb + 0.12, hingeZ)
				w.C1 = CFrame.new(0, 0, -lid.Size.Z / 2)
				w.Parent = lid
				extra.trunk = { lid = lid, weld = w, base = w.C0 }
			end
		end
		if st == "deportivo" or st == "super" then
			add(Vector3.new(6, 0.25, 1.4), 0, 2.4 + low, 6.6, rgb(20, 20, 20), Enum.Material.SmoothPlastic) -- alerón
			add(Vector3.new(6.5, 0.3, 13.5), 0, 0.35 + low, 0, rgb(20, 20, 22), Enum.Material.SmoothPlastic)
		end
		if kind == "taxi" then
			add(Vector3.new(6.45, 0.5, 13.45), 0, 1.4, 0, rgb(255, 196, 0), Enum.Material.SmoothPlastic)
			local tx = add(Vector3.new(2.4, 0.8, 1), 0, 4.4, 0.8, rgb(255, 255, 255), Enum.Material.Neon)
			B.sign(tx, Enum.NormalId.Front, "TAXI", rgb(255, 255, 255), rgb(20, 20, 20))
			B.sign(tx, Enum.NormalId.Back, "TAXI", rgb(255, 255, 255), rgb(20, 20, 20))
		end
		if kind == "guardia" then
			add(Vector3.new(6.5, 0.6, 13.5), 0, 1.4, 0, rgb(250, 250, 250), Enum.Material.SmoothPlastic)
			table.insert(lights, add(Vector3.new(1.6, 0.5, 0.8), -1, 4.2, 0.8, rgb(30, 60, 255), Enum.Material.Neon))
			table.insert(lights, add(Vector3.new(1.6, 0.5, 0.8), 1, 4.2, 0.8, rgb(30, 60, 255), Enum.Material.Neon))
			local sg = add(Vector3.new(0.1, 0.8, 6), 3.26, 1.4, 0.5, rgb(250, 250, 250))
			B.sign(sg, Enum.NormalId.Right, "GUARDIA CIVIL", rgb(250, 250, 250), rgb(28, 92, 58))
		end
		for _, x in { -2, 2 } do
			add(Vector3.new(1.3, 0.6, 0.2), x, 1.4, -6.75, rgb(255, 248, 210), Enum.Material.Neon)
			add(Vector3.new(1.3, 0.6, 0.2), x, 1.4, 6.75, rgb(255, 30, 30), Enum.Material.Neon)
		end
		wheels(3.1, { -4.2, 4.2 }, 1.3)
		if kind == "police" then
			add(Vector3.new(6.5, 0.7, 4), 0, 1.3, 0.5, rgb(31, 59, 153), Enum.Material.SmoothPlastic)
			table.insert(lights, add(Vector3.new(1.6, 0.5, 0.8), -1, 4.2, 0.8, rgb(30, 60, 255), Enum.Material.Neon))
			table.insert(lights, add(Vector3.new(1.6, 0.5, 0.8), 1, 4.2, 0.8, rgb(255, 30, 30), Enum.Material.Neon))
			local sg = add(Vector3.new(0.1, 0.8, 4), 3.26, 1.3, 0.5, rgb(31, 59, 153))
			B.sign(sg, Enum.NormalId.Right, "POLICÍA", rgb(31, 59, 153), rgb(255, 255, 255))
		end
		logo(3.25, 1.3, if kind == "police" or kind == "guardia" then -3.6 else 1, 1.1)
	elseif kind == "van" then
		-- furgoneta adaptada (PMR): rampa trasera, techo alto y símbolo de accesibilidad
		add(Vector3.new(6.8, 2, 15), 0, 1.4, 0, color, Enum.Material.SmoothPlastic)
		add(Vector3.new(6.8, 5.6, 11), 0, 4.9, 2, color, Enum.Material.SmoothPlastic)
		add(Vector3.new(6.6, 3, 4), 0, 3.8, -5.5, color, Enum.Material.SmoothPlastic)
		local gl = add(Vector3.new(6.7, 1.6, 3.6), 0, 4.3, -5.6, glassC, Enum.Material.Glass)
		gl.Transparency = 0.25
		for _, z in { -1, 3, 6 } do
			local w = add(Vector3.new(6.85, 1.4, 2.4), 0, 5.6, z, glassC, Enum.Material.Glass)
			w.Transparency = 0.3
		end
		local ramp = add(Vector3.new(4, 0.2, 3), 0, 1.6, 8.6, rgb(120, 124, 130), Enum.Material.DiamondPlate)
		ramp.CFrame = ch.CFrame * CFrame.new(0, 0.6, 8.8) * CFrame.Angles(0.3, 0, 0)
		local sg = add(Vector3.new(0.1, 2, 2), 3.46, 4.6, 2, rgb(31, 95, 191))
		B.sign(sg, Enum.NormalId.Right, "♿", rgb(31, 95, 191), rgb(255, 255, 255))
		wheels(3.3, { -4.6, 4.6 }, 1.4)
		logo(3.45, 2.4, -5, 1.1)
		for _, sp in { { 1.5, -4.5 }, { -1.4, 1 }, { 1.4, 1 }, { -1.4, 4 }, { 1.4, 4 } } do
			table.insert(extra.pass, CFrame.new(sp[1], 2.6, sp[2]))
		end
	elseif kind == "bike" or kind == "scooter" then
		local bike = kind == "bike"
		local fr = add(Vector3.new(0.3, 0.3, if bike then 3.6 else 3), 0, if bike then 1.8 else 0.5, 0, color, Enum.Material.Metal)
		local _ = fr
		add(Vector3.new(0.25, if bike then 2.6 else 3.4, 0.25), 0, if bike then 2.4 else 2, -1.6, color, Enum.Material.Metal)
		add(Vector3.new(2, 0.2, 0.2), 0, if bike then 3.6 else 3.6, -1.7, rgb(30, 30, 30), Enum.Material.SmoothPlastic)
		if bike then
			add(Vector3.new(0.8, 0.3, 1.2), 0, 2.9, 1, rgb(30, 30, 30), Enum.Material.Fabric)
			add(Vector3.new(0.25, 1.2, 0.25), 0, 2.3, 1, color, Enum.Material.Metal)
		end
		for _, z in { -1.8, 1.8 } do
			local w = add(Vector3.new(0.25, if bike then 2.6 else 1.2, if bike then 2.6 else 1.2), 0, if bike then 0.6 else -0.1, z, rgb(20, 20, 22), Enum.Material.SmoothPlastic)
			w.Shape = Enum.PartType.Cylinder
		end
	elseif kind == "ambulance" or kind == "swat" then
		local amb = kind == "ambulance"
		local bc = if amb then rgb(250, 250, 250) else rgb(26, 26, 30)
		add(Vector3.new(6.8, 2, 16), 0, 1.4, 0, bc, Enum.Material.SmoothPlastic)
		add(Vector3.new(6.8, 5, 11), 0, 4.6, 2.5, bc, Enum.Material.SmoothPlastic)
		add(Vector3.new(6.6, 3, 5), 0, 3.8, -5.5, bc, Enum.Material.SmoothPlastic)
		local gl = add(Vector3.new(6.7, 1.6, 4.6), 0, 4.2, -5.6, glassC, Enum.Material.Glass)
		gl.Transparency = 0.25
		if amb then
			add(Vector3.new(6.85, 0.8, 16), 0, 2.8, 0, rgb(255, 210, 0), Enum.Material.SmoothPlastic)
			add(Vector3.new(6.85, 0.5, 16), 0, 3.4, 0, rgb(30, 120, 60), Enum.Material.SmoothPlastic)
		end
		table.insert(lights, add(Vector3.new(2, 0.5, 0.8), -2, 7.3, -2.5, rgb(30, 60, 255), Enum.Material.Neon))
		table.insert(lights, add(Vector3.new(2, 0.5, 0.8), 2, 7.3, -2.5, if amb then rgb(30, 60, 255) else rgb(255, 30, 30), Enum.Material.Neon))
		local sg = add(Vector3.new(0.1, 1.4, 8), 3.46, 5, 2.5, bc)
		B.sign(sg, Enum.NormalId.Right, if amb then "AMBULANCIA 112" else "SWAT", bc, if amb then rgb(200, 20, 30) else rgb(255, 255, 255))
		local sg2 = add(Vector3.new(0.1, 1.4, 8), -3.46, 5, 2.5, bc)
		B.sign(sg2, Enum.NormalId.Left, if amb then "AMBULANCIA 112" else "SWAT", bc, if amb then rgb(200, 20, 30) else rgb(255, 255, 255))
		wheels(3.3, { -5, 5 }, 1.4)
		logo(3.45, 2.4, -5, 1.2)
	elseif kind == "moto" or kind == "moped" then
		add(Vector3.new(1.2, 1.4, 5.5), 0, 1.6, 0, color, Enum.Material.SmoothPlastic)
		add(Vector3.new(1, 0.5, 2.4), 0, 2.5, 1, rgb(20, 20, 20), Enum.Material.Fabric)
		add(Vector3.new(2.6, 0.3, 0.3), 0, 3.3, -2.4, rgb(150, 150, 150), Enum.Material.Metal)
		local wf = add(Vector3.new(0.5, 2.4, 2.4), 0, 0, -2.6, rgb(20, 20, 22), Enum.Material.SmoothPlastic)
		wf.Shape = Enum.PartType.Cylinder
		local wb = add(Vector3.new(0.6, 2.4, 2.4), 0, 0, 2.6, rgb(20, 20, 22), Enum.Material.SmoothPlastic)
		wb.Shape = Enum.PartType.Cylinder
		logo(0.62, 1.6, 0, 0.45)
	elseif kind == "boat" then
		add(Vector3.new(8, 2.6, 18), 0, 1, 0, rgb(250, 250, 250), Enum.Material.SmoothPlastic)
		local bow = add(Vector3.new(5.6, 2.6, 5.6), 0, 1, -9.5, rgb(250, 250, 250), Enum.Material.SmoothPlastic)
		bow.CFrame = ch.CFrame * CFrame.new(0, 1, -9) * CFrame.Angles(0, math.pi / 4, 0)
		add(Vector3.new(8.05, 0.6, 18), 0, 0.2, 0, rgb(31, 95, 191), Enum.Material.SmoothPlastic)
		local ws = add(Vector3.new(6, 2, 0.3), 0, 3.3, -3, glassC, Enum.Material.Glass)
		ws.Transparency = 0.4
		add(Vector3.new(2, 2, 2), 0, 1.6, 9.4, rgb(40, 40, 40), Enum.Material.Metal)
		local sg = add(Vector3.new(0.1, 1, 6), 4.03, 1.6, 2, rgb(250, 250, 250))
		B.sign(sg, Enum.NormalId.Right, "BAHÍA SOL", rgb(250, 250, 250), rgb(31, 95, 191))
	elseif kind == "tractor" then
		add(Vector3.new(4, 3, 7), 0, 2.4, -1, rgb(40, 140, 60), Enum.Material.SmoothPlastic)
		add(Vector3.new(4.4, 4.2, 4), 0, 5.4, 2, rgb(40, 140, 60), Enum.Material.SmoothPlastic)
		local gl = add(Vector3.new(4.5, 3, 4.1), 0, 5.8, 2, glassC, Enum.Material.Glass)
		gl.Transparency = 0.3
		add(Vector3.new(0.4, 3, 0.4), 1.2, 5, -3.5, rgb(40, 40, 40), Enum.Material.Metal)
		for _, x in { -3, 3 } do
			local wb = add(Vector3.new(1.6, 4.6, 4.6), x, 0.3, 2.5, rgb(25, 25, 25), Enum.Material.SmoothPlastic)
			wb.Shape = Enum.PartType.Cylinder
			local wf = add(Vector3.new(1, 2.4, 2.4), x * 0.8, -0.6, -3.5, rgb(25, 25, 25), Enum.Material.SmoothPlastic)
			wf.Shape = Enum.PartType.Cylinder
		end
		logo(2.25, 3, -1, 0.9)
	elseif kind == "heli" then
		add(Vector3.new(6, 6, 10), 0, 3, -3, rgb(255, 120, 20), Enum.Material.SmoothPlastic)
		local gl = add(Vector3.new(5.6, 3.6, 3), 0, 3.6, -8.4, glassC, Enum.Material.Glass)
		gl.Transparency = 0.25
		add(Vector3.new(1.4, 1.4, 12), 0, 4, 8, rgb(255, 120, 20), Enum.Material.SmoothPlastic)
		add(Vector3.new(0.4, 4, 2), 0, 5.5, 13.6, rgb(30, 30, 30), Enum.Material.SmoothPlastic)
		for _, x in { -2.6, 2.6 } do
			add(Vector3.new(0.5, 0.5, 12), x, -0.3, -3, rgb(40, 40, 40), Enum.Material.Metal)
		end
		add(Vector3.new(0.6, 1.2, 0.6), 0, 6.6, -3, rgb(40, 40, 40), Enum.Material.Metal)
		local rotor = add(Vector3.new(30, 0.25, 1.2), 0, 7.3, -3, rgb(30, 30, 30), Enum.Material.Metal)
		rotor.Name = "Rotor"
		local rotor2 = add(Vector3.new(1.2, 0.25, 30), 0, 7.3, -3, rgb(30, 30, 30), Enum.Material.Metal)
		rotor2.Name = "Rotor"
		table.insert(lights, add(Vector3.new(0.6, 0.6, 0.6), 0, 0.1, 2, rgb(255, 30, 30), Enum.Material.Neon))
		logo(3.03, 3, -3, 1.6)
	elseif kind == "truck" or kind == "fire" then
		local L = if kind == "fire" then 24 else 22
		local cabC = if kind == "fire" then rgb(200, 20, 30) else color
		add(Vector3.new(7, 5.5, 6), 0, 3.4, -L / 2 + 3, cabC, Enum.Material.SmoothPlastic)
		local gl = add(Vector3.new(7.05, 2, 5), 0, 4.6, -L / 2 + 3.2, glassC, Enum.Material.Glass)
		gl.Transparency = 0.25
		if kind == "fire" then
			add(Vector3.new(7, 4.5, L - 7), 0, 3, 3.5, rgb(200, 20, 30), Enum.Material.SmoothPlastic)
			add(Vector3.new(7.05, 0.5, L - 7), 0, 2.2, 3.5, rgb(240, 240, 240), Enum.Material.SmoothPlastic)
			add(Vector3.new(1.4, 0.6, L - 4), 0, 5.6, 2, rgb(200, 200, 205), Enum.Material.Metal)
			table.insert(lights, add(Vector3.new(2, 0.5, 0.8), -1.8, 6.4, -L / 2 + 3, rgb(30, 60, 255), Enum.Material.Neon))
			table.insert(lights, add(Vector3.new(2, 0.5, 0.8), 1.8, 6.4, -L / 2 + 3, rgb(255, 30, 30), Enum.Material.Neon))
			local sg = add(Vector3.new(0.1, 1.2, 8), 3.56, 3, 3, rgb(200, 20, 30))
			B.sign(sg, Enum.NormalId.Right, "BOMBEROS", rgb(200, 20, 30), rgb(255, 255, 255))
		else
			add(Vector3.new(7.2, 7, L - 7), 0, 4.2, 3.5, rgb(240, 240, 236), Enum.Material.SmoothPlastic)
			local sg = add(Vector3.new(0.1, 2.4, 9), 3.65, 4.5, 3.5, rgb(255, 255, 255))
			B.sign(sg, Enum.NormalId.Right, "BAHÍA SOL · REPARTO", rgb(255, 255, 255), rgb(200, 16, 46))
		end
		for _, x in { -2.4, 2.4 } do
			add(Vector3.new(1.3, 0.6, 0.2), x, 1.8, -L / 2 - 0.1, rgb(255, 248, 210), Enum.Material.Neon)
		end
		wheels(3.4, { -L / 2 + 4, L / 2 - 4, L / 2 - 7.5 }, 1.6)
		logo(3.55, 3.6, -L / 2 + 3, 1.4)
	elseif kind == "bus" then
		add(Vector3.new(7.6, 8.5, 28), 0, 4.8, 0, rgb(11, 122, 75), Enum.Material.SmoothPlastic)
		local gl = add(Vector3.new(7.7, 2.6, 26), 0, 6, 0, glassC, Enum.Material.Glass)
		gl.Transparency = 0.3
		add(Vector3.new(7.7, 0.6, 28), 0, 2.2, 0, rgb(240, 240, 236), Enum.Material.SmoothPlastic)
		local dsp = add(Vector3.new(5, 1, 0.2), 0, 8.4, -14.05, rgb(10, 10, 10))
		B.sign(dsp, Enum.NormalId.Front, "L1 · CENTRO", rgb(10, 10, 10), rgb(255, 160, 30))
		for _, x in { -2.6, 2.6 } do
			add(Vector3.new(1.3, 0.6, 0.2), x, 1.8, -14.1, rgb(255, 248, 210), Enum.Material.Neon)
		end
		wheels(3.6, { -9, 9 }, 1.6)
		logo(3.86, 3.6, 4, 2)
	elseif kind == "plane" then
		add(Vector3.new(5, 5, 36), 0, 3, 0, rgb(245, 245, 245), Enum.Material.SmoothPlastic)
		add(Vector3.new(4.2, 3, 4), 0, 2.6, -19.6, rgb(245, 245, 245), Enum.Material.SmoothPlastic)
		local ck = add(Vector3.new(4, 1.2, 2.6), 0, 4.1, -18.6, glassC, Enum.Material.Glass)
		ck.Transparency = 0.2
		add(Vector3.new(44, 0.6, 8), 0, 2, -1, rgb(230, 232, 236), Enum.Material.SmoothPlastic)
		add(Vector3.new(16, 0.5, 4), 0, 4, 16, rgb(230, 232, 236), Enum.Material.SmoothPlastic)
		add(Vector3.new(0.6, 7, 5), 0, 8, 15.5, rgb(200, 16, 46), Enum.Material.SmoothPlastic)
		add(Vector3.new(5.05, 0.6, 36), 0, 4.2, 0, rgb(200, 16, 46), Enum.Material.SmoothPlastic)
		for _, x in { -9, 9 } do
			local e = add(Vector3.new(4, 2.6, 2.6), x, 0.8, -3, rgb(150, 155, 162), Enum.Material.Metal)
			e.Shape = Enum.PartType.Cylinder
			e.CFrame = ch.CFrame * CFrame.new(x, 0.8, -3) * CFrame.Angles(0, math.pi / 2, 0)
		end
		for k = -6, 6 do
			add(Vector3.new(5.06, 0.8, 0.8), 0, 4.6 - 0.4, k * 2.3, glassC, Enum.Material.Glass)
		end
		add(Vector3.new(0.6, 2.2, 0.6), 0, -0.4, -14, rgb(40, 40, 40), Enum.Material.Metal)
		for _, x in { -3, 3 } do
			add(Vector3.new(0.6, 2.2, 0.6), x, -0.4, 2, rgb(40, 40, 40), Enum.Material.Metal)
		end
		table.insert(lights, add(Vector3.new(0.6, 0.6, 0.6), -22, 2, -1, rgb(255, 30, 30), Enum.Material.Neon))
		table.insert(lights, add(Vector3.new(0.6, 0.6, 0.6), 22, 2, -1, rgb(30, 255, 60), Enum.Material.Neon))
		logo(2.55, 3, -10, 2.4)
		local sg = add(Vector3.new(0.1, 1.4, 12), 2.56, 3.2, 4, rgb(245, 245, 245))
		B.sign(sg, Enum.NormalId.Right, "BAHÍA SOL AIR", rgb(245, 245, 245), rgb(200, 16, 46))
	end
	return lights, extra
end

local function sound(parent: Instance, id: string, looped: boolean, vol: number): Sound?
	if id == "" then
		return nil
	end
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Looped = looped
	s.Volume = vol
	s.RollOffMaxDistance = 160
	s.Parent = parent
	return s
end
Cars.sound = sound

local function makeVehicle(parent: Instance, cf: CFrame, kind: string, color: Color3, style: string?, over: any?): VehT
	local sp = SPEC[kind]
	if over then
		sp = table.clone(sp)
		sp.max, sp.acc, sp.name = over.max, over.acc, over.name
	end
	local m = Instance.new("Model")
	m.Name = sp.name
	m:SetAttribute("Tipo", Drive.label(kind))
	m.Parent = parent
	local ch = B.part(m, sp.size, cf, rgb(40, 40, 44), Enum.Material.Metal, false)
	ch.Name = "Chasis"
	ch.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0, 0, 100, 1)
	m.PrimaryPart = ch
	local lights, extra = Cars.body(m, ch, kind, color, style, true)
	-- tu propio modelo de coche (ServerStorage/CochesPropios), si lo has puesto
	Custom.car(m, ch, kind, style, sp.size, sp.hover, lights)
	Cars.crashBox(m, ch, sp.size, false)
	local seat = Instance.new("VehicleSeat")
	seat.Size = Vector3.new(2, 1, 2)
	local seatPos = if kind == "plane" then CFrame.new(0, 3.2, -15) elseif kind == "moto" or kind == "moped" then CFrame.new(0, 2.6, 0.6) elseif kind == "heli" then CFrame.new(-1.3, 2.2, -6) elseif kind == "boat" then CFrame.new(0, 2.6, -1) elseif kind == "ambulance" or kind == "swat" then CFrame.new(-1.5, 2.6, -5) elseif kind == "tractor" then CFrame.new(0, 4.4, 2) elseif kind == "van" then CFrame.new(-1.5, 2.6, -4.5) elseif kind == "bike" then CFrame.new(0, 3.3, 1) elseif kind == "scooter" then CFrame.new(0, 1.2, 0.4) elseif kind == "bus" then CFrame.new(-2, 2.6, -11.5) elseif kind == "truck" or kind == "fire" then CFrame.new(-1.6, 2.6, -sp.size.Z / 2 + 3) else CFrame.new(-1.3, 2.4, 1)
	if extra and extra.driver then
		seatPos = extra.driver
	end
	seat.CFrame = cf * seatPos
	seat.Color = rgb(30, 30, 30)
	seat.Massless = true
	seat.HeadsUpDisplay = false
	seat.Parent = m
	B.weld(ch, seat)
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText = if kind == "plane" or kind == "heli" then "Pilotar" elseif kind == "boat" then "Llevar el timón" else "Conducir"
	pr.ObjectText = sp.name
	pr.KeyboardKeyCode = Enum.KeyCode.E
	pr.MaxActivationDistance = if kind == "plane" or kind == "bus" then 22 else 12
	pr.RequiresLineOfSight = false
	pr.Parent = seat
	pr.Triggered:Connect(function(plr: Player)
		local c = plr.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		if h and not seat.Occupant then
			seat:Sit(h)
		end
	end)
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		pr.Enabled = seat.Occupant == nil
		task.defer(function()
			if ch:IsDescendantOf(workspace) then
				pcall(function()
					ch:SetNetworkOwner(nil)
				end)
			end
		end)
	end)
	-- asientos de pasajeros (se va dentro del coche) y maletero
	if extra and #extra.pass > 0 then
		local ps = {}
		for _, pc in extra.pass do
			local s = Instance.new("Seat")
			s.Size = Vector3.new(1.8, 0.4, 1.8)
			s.CFrame = cf * pc
			s.Transparency = 1
			s.Massless = true
			s.CanCollide = false
			s.Parent = m
			B.weld(ch, s)
			table.insert(ps, s)
		end
		local pp = Instance.new("ProximityPrompt")
		pp.ActionText = "Subir de pasajero"
		pp.ObjectText = sp.name
		pp.KeyboardKeyCode = Enum.KeyCode.J
		pp.MaxActivationDistance = 12
		pp.RequiresLineOfSight = false
		pp.UIOffset = Vector2.new(0, 70)
		pp.Parent = ch
		pp.Triggered:Connect(function(plr: Player)
			local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
			if not h or h.SeatPart then
				return
			end
			for _, s in ps do
				if not s.Occupant then
					s:Sit(h)
					return
				end
			end
		end)
	end
	if extra and extra.trunk then
		local tk = extra.trunk
		local open = false
		local tp = Instance.new("ProximityPrompt")
		tp.ActionText = "Abrir maletero"
		tp.ObjectText = sp.name
		tp.KeyboardKeyCode = Enum.KeyCode.K
		tp.MaxActivationDistance = 9
		tp.RequiresLineOfSight = false
		tp.Parent = tk.lid
		tp.Triggered:Connect(function()
			open = not open
			tk.weld.C0 = if open then tk.base * CFrame.Angles(-1.2, 0, 0) else tk.base
			tp.ActionText = if open then "Cerrar maletero" else "Abrir maletero"
		end)
	end
	local a0 = Instance.new("Attachment")
	a0.Parent = ch
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = a0
	lv.MaxForce = if kind == "plane" or kind == "bus" or kind == "truck" or kind == "fire" or kind == "boat" or kind == "heli" or kind == "swat" or kind == "ambulance" or kind == "van" then 600000 elseif kind == "bike" or kind == "scooter" then 60000 else 200000
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VectorVelocity = Vector3.zero
	lv.Parent = ch
	local ao = Instance.new("AlignOrientation")
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Attachment0 = a0
	ao.MaxTorque = 20000000
	ao.Responsiveness = 40
	local _, yaw, _ = cf:ToEulerAnglesYXZ()
	ao.CFrame = CFrame.Angles(0, yaw, 0)
	ao.Parent = ch
	pcall(function()
		ch:SetNetworkOwner(nil)
	end)
	-- avión: asientos de pasajeros y puerta (subir como pasajero o atender como azafato/a)
	if kind == "plane" then
		local seats = {}
		for k = 0, 5 do
			local s = Instance.new("Seat")
			s.Size = Vector3.new(1.6, 1, 1.6)
			s.CFrame = cf * CFrame.new(if k % 2 == 0 then -1.2 else 1.2, 2.2, -8 + math.floor(k / 2) * 5)
			s.Color = rgb(47, 95, 168)
			s.Massless = true
			s.Parent = m
			B.weld(ch, s)
			table.insert(seats, s)
		end
		local door = B.part(m, Vector3.new(0.2, 4, 2.4), cf * CFrame.new(-2.55, 3, -12), rgb(220, 220, 225), Enum.Material.SmoothPlastic, false)
		door.Massless = true
		door.CanCollide = false
		B.weld(ch, door)
		local p1 = Instance.new("ProximityPrompt")
		p1.ActionText = "Subir como pasajero"
		p1.ObjectText = "Avión"
		p1.MaxActivationDistance = 22
		p1.RequiresLineOfSight = false
		p1.KeyboardKeyCode = Enum.KeyCode.Q
		p1.Parent = door
		p1.Triggered:Connect(function(plr: Player)
			local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
			if not h then
				return
			end
			for _, s in seats do
				if not s.Occupant then
					s:Sit(h)
					return
				end
			end
		end)
		local p2 = Instance.new("ProximityPrompt")
		p2.ActionText = "Servir a bordo"
		p2.ObjectText = "Azafato/a"
		p2.MaxActivationDistance = 22
		p2.RequiresLineOfSight = false
		p2.KeyboardKeyCode = Enum.KeyCode.T
		p2.UIOffset = Vector2.new(0, 60)
		p2.Parent = door
		local cd = 0
		p2.Triggered:Connect(function(plr: Player)
			if Cars.onCabin then
				cd = Cars.onCabin(plr, seat.Occupant ~= nil, cd)
			end
		end)
	end
	local eng = sound(ch, if kind == "plane" or kind == "heli" then Config.SOUNDS.plane else Config.SOUNDS.engine, true, 0.5)
	local v: any = { model = m, chassis = ch, seat = seat, lv = lv, ao = ao, yaw = yaw, speed = 0, kind = kind, spec = sp, engine = eng, siren = false, lights = lights, alt = 0, vert = 0 }
	Drive.equip(v)
	return v
end

local folder: Folder
-- vehículo propio (concesionario/garaje) o de trabajo: aparece donde se pida
-- cartel flotante con el tipo de vehículo, el permiso y si es libre, tuyo o de otro
function Cars.tag(v: any)
	local old = v.chassis:FindFirstChild("Etiqueta")
	if old then
		old:Destroy()
	end
	local bb = Instance.new("BillboardGui")
	bb.Name = "Etiqueta"
	bb.Size = UDim2.fromOffset(230, 44)
	bb.StudsOffset = Vector3.new(0, v.spec.size.Y + 5, 0)
	bb.MaxDistance = 40
	bb.AlwaysOnTop = false
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundColor3 = Color3.fromRGB(12, 16, 26)
	l.BackgroundTransparency = 0.3
	l.TextColor3 = Color3.new(1, 1, 1)
	l.Font = Enum.Font.GothamBold
	l.TextScaled = true
	local who = if v.owner then "👤 De " .. v.owner.DisplayName elseif v.neighbor then "🔒 De un vecino: cogerlo es ROBAR" elseif SIREN[v.kind] then "🚨 Vehículo oficial" else "🔑 Libre para usar"
	l.Text = Drive.label(v.kind) .. "\n" .. who
	local c = Instance.new("UICorner")
	c.Parent = l
	l.Parent = bb
	bb.Parent = v.chassis
end
Cars.onCrash = nil :: ((Player, any, number) -> ())?
-- aviso cuando alguien se sienta a conducir (para detectar robos)
Cars.onDrive = nil :: ((Player, any) -> ())?

function Cars.spawn(kind: string, cf: CFrame, color: Color3, style: string?, over: any?): any
	local v = makeVehicle(folder, cf, kind, color, style, over)
	task.defer(function()
		Cars.tag(v)
	end)
	table.insert(list, v)
	return v
end
function Cars.remove(v: any)
	local i = table.find(list, v)
	if i then
		table.remove(list, i)
	end
	v.model:Destroy()
end
function Cars.build(spots: { { kind: string, cf: CFrame } })
	folder = Instance.new("Folder")
	folder.Name = "Vehiculos"
	folder.Parent = workspace
	for i, s in spots do
		local v = makeVehicle(folder, s.cf, s.kind, COLORS[(i - 1) % #COLORS + 1], (s :: any).style)
		-- la mitad de los coches y motos aparcados son de vecinos: cogerlos es robar
		if (s.kind == "car" or s.kind == "pickup" or s.kind == "moto" or s.kind == "moped") and i % 2 == 0 then
			v.neighbor = true
		end
		Cars.tag(v)
		table.insert(list, v)
	end
	-- claxon y sirena desde el jugador
	local ev = Instance.new("RemoteEvent")
	ev.Name = "VehAction"
	ev.Parent = RS
	ev.OnServerEvent:Connect(function(plr: Player, what: any, arg: any)
		if typeof(what) ~= "string" then
			return
		end
		if what == "input" then
			local a, b = 0, 0
			if typeof(arg) == "table" then
				a, b = tonumber(arg[1]) or 0, tonumber(arg[2]) or 0
			end
			Cars.inputs[plr] = { thr = math.clamp(a, -1, 1), steer = math.clamp(b, -1, 1), t = os.clock() }
			return
		end
		for _, v: any in list do
			local occ = v.seat.Occupant
			if occ and occ.Parent == plr.Character then
				if what == "input" then
					continue
				end
				Drive.command(v, what, arg)
				if what == "alt" and typeof(arg) == "number" then
					v.vert = math.clamp(arg, -1, 1)
				end
				if what == "horn" then
					local s = sound(v.chassis, Config.SOUNDS.horn, false, 1)
					if s then
						s:Play()
						game:GetService("Debris"):AddItem(s, 3)
					end
				elseif what == "siren" and SIREN[v.kind] then
					v.siren = not v.siren
					local s = v.chassis:FindFirstChild("Sirena") :: Sound?
					if v.siren and not s and Config.SOUNDS.siren ~= "" then
						local ns = sound(v.chassis, Config.SOUNDS.siren, true, 0.8)
						if ns then
							ns.Name = "Sirena"
							ns:Play()
						end
					elseif not v.siren and s then
						s:Destroy()
					end
				end
			end
		end
	end)
end

-- jugador que conduce un vehículo (para multas, radar y atropellos)
function Cars.driverOf(v: VehT): Player?
	local occ = v.seat.Occupant
	return occ and game:GetService("Players"):GetPlayerFromCharacter(occ.Parent) or nil
end

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.IgnoreWater = false
-- el rayo de la suspensión solo ve lo que es sólido para un vehículo (no personas ni adornos)
pcall(function()
	params.RespectCanCollide = true
	params.CollisionGroup = "Vehiculo"
end)
local T = 0

function Cars.update(dt: number)
	T += dt
	for _, c in list do
		local ch, seat, sp = c.chassis, c.seat, c.spec
		local thr, steer = 0, 0
		local driver = nil
		if seat.Occupant then
			thr, steer = seat.ThrottleFloat, seat.SteerFloat
			driver = game:GetService("Players"):GetPlayerFromCharacter(seat.Occupant.Parent)
			-- mandos enviados por el propio jugador (más fiables que los del asiento)
			local inp = driver and Cars.inputs[driver]
			if inp and os.clock() - inp.t < 0.6 then
				thr, steer = inp.thr, inp.steer
			end
			if driver and c.lastDriver ~= driver then
				c.lastDriver = driver
				if Cars.onDrive then
					Cars.onDrive(driver, c)
				end
			end
			-- hace falta el permiso de conducir de su clase (B coche, A moto, C camión, D autobús) y tener puntos
			if driver and (Drive.ROAD_KINDS[c.kind] or Drive.PERMIT[c.kind]) and not c.school then
				local noPts = (driver:GetAttribute("Licencia") or 1) <= 0 and not driver:GetAttribute("Admin")
				local noPermit = not Drive.hasPermit(driver, c.kind)
				-- se puede conducir sin carnet, pero cada 90 s que te muevas te cae una multa (el dinero puede quedar en negativo: deuda)
				if noPts or noPermit then
					c.permitMsg = (c.permitMsg or 0) - dt
					if c.permitMsg <= 0 and math.abs(thr) > 0.1 then
						c.permitMsg = 90
						local need = Drive.PERMIT[c.kind] or "B"
						if Drive.fine then
							Drive.fine(driver, 500, 0, if noPts then "Conducir con el permiso retirado por pérdida de puntos" else "Conducir sin el permiso " .. need .. (if need == "P" then " (piloto)" else "") .. ". Sácatelo en la Jefatura Provincial de Tráfico")
						end
					end
				end
			end
		end
		if c.auto and driver and Cars.autopilot then
			thr, steer = Cars.autopilot(c, dt, thr, steer, driver)
		end
		thr, steer = Drive.step(c, dt, thr, steer, driver, T)
		if thr > 0 then
			c.speed += (if c.speed < 0 then 90 else sp.acc) * thr * dt
		elseif thr < 0 then
			c.speed += (if c.speed > 0 then 90 else 22) * thr * dt
		else
			c.speed -= math.sign(c.speed) * math.min(math.abs(c.speed), (if c.alt > 0 then 3 else 14) * dt)
		end
		c.speed = math.clamp(c.speed, -30, sp.max)
		local vel = ch.AssemblyLinearVelocity
		local real = Vector3.new(vel.X, 0, vel.Z).Magnitude
		-- choque: frenazo brusco contra algo (abolladura, sonido, airbag y aviso)
		local lastR = (c :: any).lastR or 0
		if lastR - real > 28 and os.clock() - ((c :: any).crashT or 0) > 2 then
			(c :: any).crashT = os.clock()
			c.speed = c.speed * 0.2
			if Config.SOUNDS.crash ~= "" then
				local s = sound(ch, Config.SOUNDS.crash, false, 1)
				if s then
					s:Play()
					game:GetService("Debris"):AddItem(s, 3)
				end
			end
			if driver then
				RS.Notify:FireClient(driver, if lastR > 45 then "💥 ¡Choque fuerte! Airbag activado" else "💥 ¡Choque!")
			end
			if Cars.onCrash and driver then
				Cars.onCrash(driver, c, lastR)
			end
		end
		;(c :: any).lastR = real
		if math.abs(c.speed) > real + 12 and c.alt <= 0 and c.kind ~= "heli" then
			c.speed = math.sign(c.speed) * (real + 12)
		end
		local flying = (c.kind == "plane" or c.kind == "heli") and c.alt > 0
		local turnK = if flying then 1 else math.clamp(c.speed / 25, -1, 1)
		c.yaw -= steer * sp.turn * dt * turnK
		params.FilterDescendantsInstances = { c.model, seat.Occupant and seat.Occupant.Parent or c.model }
		local pos = ch.CFrame.Position
		local hit = workspace:Raycast(pos, Vector3.new(0, -600, 0), params)
		local groundY = if hit then hit.Position.Y else pos.Y - 600
		local onWater = hit ~= nil and hit.Material == Enum.Material.Water
		-- la lancha solo navega por el agua; los coches en el agua apenas avanzan
		if c.kind == "boat" and not onWater then
			c.speed = math.clamp(c.speed, -6, 6)
		elseif onWater and c.kind ~= "boat" and c.kind ~= "plane" and c.kind ~= "heli" then
			c.speed = math.clamp(c.speed, -8, 8)
		end
		local target = groundY + sp.hover
		local pitch, roll = 0, 0
		if c.kind == "heli" then
			-- helicóptero: R sube, T baja; gira en el sitio cuando está en el aire
			if seat.Occupant then
				c.alt = math.clamp(c.alt + c.vert * 22 * dt, 0, 320)
			else
				c.alt = math.max(0, c.alt - 15 * dt)
			end
			target = groundY + sp.hover + c.alt
			roll = -steer * 0.25 * math.clamp(c.alt / 10, 0, 1)
			pitch = -math.clamp(c.speed / 400, -0.15, 0.25)
			for _, r in c.model:GetChildren() do
				if r.Name == "Rotor" and seat.Occupant then
					local w = r :: any
					local wl = w:FindFirstChildOfClass("WeldConstraint")
					if wl then
						wl.Enabled = false
						w.CFrame = ch.CFrame * CFrame.new(0, 7.3, -3) * CFrame.Angles(0, T * 18 + (if w.Size.X > 10 then 0 else math.pi / 2), 0)
						wl.Enabled = true
					end
				end
			end
		end
		if c.kind == "plane" then
			-- más de 70: despega y sube según la velocidad; si frenas por debajo de 70 baja hasta la pista
			if c.speed > 70 then
				c.alt = math.min(260, (c.speed - 70) * 3.2)
			else
				c.alt = math.max(0, c.alt - 25 * dt)
			end
			target = math.max(target, groundY + sp.hover + c.alt)
			roll = -steer * 0.5 * math.clamp(c.alt / 30, 0, 1)
		end
		local vy = math.clamp((target - pos.Y) * (if c.kind == "plane" then 1.5 elseif c.kind == "heli" then 3 else 10), -40, 30)
		if not hit then
			vy = -40
		end
		if c.kind == "plane" and math.abs(c.speed) > 1 then
			pitch = math.atan(vy / math.max(20, math.abs(c.speed)))
		end
		c.ao.CFrame = CFrame.Angles(0, c.yaw, 0) * CFrame.Angles(pitch, 0, 0) * CFrame.Angles(0, 0, roll)
		local look = Vector3.new(-math.sin(c.yaw), 0, -math.cos(c.yaw))
		c.lv.VectorVelocity = look * c.speed + Vector3.new(0, vy, 0)
		-- motor: suena más agudo cuanto más rápido
		if c.engine then
			if seat.Occupant and not c.engine.IsPlaying then
				c.engine:Play()
			elseif not seat.Occupant and c.engine.IsPlaying then
				c.engine:Stop()
			end
			c.engine.PlaybackSpeed = 0.7 + math.abs(c.speed) / 90
		end
		-- luces de emergencia parpadeando
		if #c.lights > 0 then
			local on = c.siren or c.kind == "plane" or c.kind == "heli"
			local ph = math.floor(T * 4) % 2
			for k, l in c.lights do
				l.Transparency = if on and ((k + ph) % 2 == 0 or c.kind == "plane" or c.kind == "heli") then 0 else 0.7
			end
		end
	end
end

return Cars
