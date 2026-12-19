--!strict
-- Bahía Sol · patrullas de policía automáticas: persiguen al jugador buscado (estrellas) por las calles de la ciudad
-- (siempre por la calzada, girando en los cruces) y fuera de ella van directas a por él. Si te alcanzan y estás parado
-- o a pie, te detienen y vas al calabozo. Cuantas más estrellas, más patrullas (máximo 3).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local B = require(script.Parent:WaitForChild("Build"))
local rgb = B.rgb

local Police = {}
Police.arrest = nil :: ((Player) -> ())?
local W: any
local folder: Folder
local G = Config.GROUND
local C = Config.CITY

type UnitT = { target: Player, model: Model, root: BasePart, pos: Vector3, axis: string, v: number, near: number, blue: { BasePart }, t: number }
local units = {} :: { UnitT }

local function rc(i: number): number
	return W.roadCenter(i)
end
local function nearestRoad(v: number): number
	local best, bd = 0, math.huge
	for i = 0, C.NB do
		local d = math.abs(rc(i) - v)
		if d < bd then
			bd, best = d, i
		end
	end
	return best
end
local function inCity(p: Vector3): boolean
	return math.abs(p.X) < W.SPAN / 2 and math.abs(p.Z) < W.SPAN / 2
end

local function makeCar(cf: CFrame): (Model, BasePart, { BasePart })
	local m = Instance.new("Model")
	m.Name = "Patrulla de policía"
	m.Parent = folder
	local root = B.part(m, Vector3.new(6, 2.2, 13), cf, rgb(245, 245, 248), Enum.Material.SmoothPlastic)
	root.CanCollide = true
	root.CollisionGroup = "Vehiculo"
	local blue = {}
	local function add(size: Vector3, off: CFrame, col: Color3, mat: Enum.Material?): Part
		local p = B.part(m, size, cf * off, col, mat or Enum.Material.SmoothPlastic, false)
		p.CanCollide = false
		p.Massless = true
		B.weld(root, p)
		return p
	end
	add(Vector3.new(5.4, 2, 7), CFrame.new(0, 2, 0.5), rgb(245, 245, 248))
	add(Vector3.new(6.05, 0.7, 13.05), CFrame.new(0, 0.2, 0), rgb(20, 60, 160))
	add(Vector3.new(5.2, 1.6, 0.2), CFrame.new(0, 2.1, -3), rgb(30, 40, 50), Enum.Material.Glass)
	local bar = add(Vector3.new(3.6, 0.5, 1), CFrame.new(0, 3.25, 0.5), rgb(30, 30, 30))
	local _ = bar
	for _, x in { -1, 1 } do
		table.insert(blue, add(Vector3.new(1.6, 0.5, 0.9), CFrame.new(x * 0.9, 3.55, 0.5), rgb(30, 80, 255), Enum.Material.Neon))
	end
	for _, wx in { -2.9, 2.9 } do
		for _, wz in { -4, 4 } do
			add(Vector3.new(0.8, 2.2, 2.2), CFrame.new(wx, -0.8, wz), rgb(25, 25, 28))
		end
	end
	local sg = add(Vector3.new(0.1, 1, 4), CFrame.new(3.05, 1, 0.5), rgb(20, 60, 160))
	B.sign(sg, Enum.NormalId.Right, "POLICÍA", rgb(20, 60, 160), rgb(255, 255, 255))
	if Config.SOUNDS.siren ~= "" then
		local s = Instance.new("Sound")
		s.SoundId = Config.SOUNDS.siren
		s.Looped = true
		s.Volume = 0.6
		s.RollOffMaxDistance = 300
		s.Parent = root
		s:Play()
	end
	return m, root, blue
end

local function spawnFor(plr: Player)
	local ch = plr.Character
	if not ch then
		return
	end
	local p = ch:GetPivot().Position
	local pos: Vector3
	local axis = "x"
	if inCity(p) then
		-- sale de un cruce a unas manzanas del jugador
		local i = math.clamp(nearestRoad(p.X) + (if math.random() < 0.5 then -2 else 2), 0, C.NB)
		local j = nearestRoad(p.Z)
		pos = Vector3.new(rc(i), G + 2.3, rc(j))
		axis = "x"
	else
		local dir = CFrame.Angles(0, math.random() * math.pi * 2, 0).LookVector
		pos = p + dir * 160
		pos = Vector3.new(pos.X, p.Y, pos.Z)
		axis = "free"
	end
	local m, root, blue = makeCar(CFrame.new(pos))
	table.insert(units, { target = plr, model = m, root = root, pos = pos, axis = axis, v = 0, near = 0, blue = blue, t = 0 })
end

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude

local function groundY(p: Vector3, ignore: { Instance }): number
	params.FilterDescendantsInstances = ignore
	local r = workspace:Raycast(p + Vector3.new(0, 40, 0), Vector3.new(0, -120, 0), params)
	return if r then r.Position.Y else G
end

function Police.build(world: any)
	W = world
	folder = Instance.new("Folder")
	folder.Name = "Patrullas"
	folder.Parent = workspace
end

local acc = 0
function Police.update(dt: number)
	acc += dt
	-- cada 2 s: cuántas patrullas necesita cada buscado
	if acc > 2 then
		acc = 0
		for _, plr in Players:GetPlayers() do
			local ls = plr:FindFirstChild("leaderstats")
			local st = ls and ls:FindFirstChild("Estrellas") :: IntValue?
			local stars = if st then st.Value else 0
			if plr:GetAttribute("JailUntil") then
				stars = 0
			end
			local want = if stars >= 4 then 3 elseif stars >= 2 then 2 elseif stars >= 1 then 1 else 0
			local have = 0
			for _, u in units do
				if u.target == plr then
					have += 1
				end
			end
			if have < want then
				spawnFor(plr)
			end
		end
	end
	for k = #units, 1, -1 do
		local u = units[k]
		local plr = u.target
		local ch = plr.Parent and plr.Character
		local ls = plr:FindFirstChild("leaderstats")
		local st = ls and ls:FindFirstChild("Estrellas") :: IntValue?
		if not ch or not st or st.Value <= 0 or plr:GetAttribute("JailUntil") then
			u.model:Destroy()
			table.remove(units, k)
			continue
		end
		u.t += dt
		-- luces azules intermitentes
		for i, b in u.blue do
			b.Color = if (math.floor(u.t * 6) + i) % 2 == 0 then rgb(30, 80, 255) else rgb(10, 10, 30)
		end
		local tp = ch:GetPivot().Position
		local vmax = 95
		local goal: Vector3
		if u.axis ~= "free" and inCity(u.pos) and inCity(tp) then
			-- por las calles: avanza por su eje y gira en el cruce que le acerca al jugador
			local ti, tj = nearestRoad(tp.X), nearestRoad(tp.Z)
			if u.axis == "x" then
				local ci = nearestRoad(u.pos.X)
				local gz = if ci == ti then tp.Z else rc(tj)
				goal = Vector3.new(rc(ci), u.pos.Y, gz)
				if ci ~= ti and math.abs(u.pos.Z - rc(tj)) < 1.5 then
					u.axis = "z"
				end
			else
				local cj = nearestRoad(u.pos.Z)
				local gx = if cj == tj then tp.X else rc(ti)
				goal = Vector3.new(gx, u.pos.Y, rc(cj))
				if cj ~= tj and math.abs(u.pos.X - rc(ti)) < 1.5 then
					u.axis = "x"
				end
			end
		else
			u.axis = if inCity(u.pos) and inCity(tp) then "x" else "free"
			goal = Vector3.new(tp.X, u.pos.Y, tp.Z)
		end
		local d = Vector3.new(goal.X - u.pos.X, 0, goal.Z - u.pos.Z)
		local dist = Vector3.new(tp.X - u.pos.X, 0, tp.Z - u.pos.Z).Magnitude
		local target = if dist < 20 then math.max(0, (dist - 10) * 3) else vmax
		u.v += math.clamp(target - u.v, -60 * dt, 30 * dt)
		if d.Magnitude > 0.1 then
			local step = math.min(d.Magnitude, u.v * dt)
			u.pos += d.Unit * step
		end
		local y = groundY(u.pos, { u.model, ch }) + 2.3
		u.pos = Vector3.new(u.pos.X, y, u.pos.Z)
		local look = if d.Magnitude > 0.1 then d.Unit else u.root.CFrame.LookVector
		u.root.CFrame = CFrame.lookAt(u.pos, u.pos + Vector3.new(look.X, 0, look.Z))
		-- detención: cerca del jugador y él parado (o a pie) un par de segundos
		local hrp = ch:FindFirstChild("HumanoidRootPart") :: BasePart?
		local speed = if hrp then hrp.AssemblyLinearVelocity.Magnitude else 0
		if dist < 16 and speed < 12 then
			u.near += dt
			if u.near > 2 and Police.arrest then
				Police.arrest(plr)
			end
		else
			u.near = 0
		end
	end
end

return Police
