--!strict
-- Bahía Sol · coches que se conducen (W/S acelerar y frenar, A/D girar, Espacio para bajarte)
-- El coche "flota" a la altura de la suspensión con un rayo hacia el suelo: así sube bordillos sin atascarse.
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))
local B = require(script.Parent:WaitForChild("Build"))
local rgb = B.rgb

local Cars = {}
type CarT = { model: Model, chassis: BasePart, seat: VehicleSeat, lv: LinearVelocity, ao: AlignOrientation, yaw: number, speed: number }
local list = {} :: { CarT }
local COLORS = { rgb(214, 40, 40), rgb(240, 240, 236), rgb(30, 30, 34), rgb(31, 95, 191), rgb(242, 194, 0), rgb(42, 157, 85), rgb(150, 155, 162), rgb(255, 120, 40) }
local HOVER = 2.1

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude

local function makeCar(parent: Instance, cf: CFrame, color: Color3): CarT
	local m = Instance.new("Model")
	m.Name = "Coche"
	m.Parent = parent
	local ch = B.part(m, Vector3.new(6, 1.2, 13), cf, rgb(40, 40, 44), Enum.Material.Metal, false)
	ch.Name = "Chasis"
	ch.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0, 0, 100, 1)
	m.PrimaryPart = ch
	local function add(size: Vector3, x: number, y: number, z: number, col: Color3, mat: Enum.Material?): Part
		local p = B.part(m, size, cf * CFrame.new(x, y, z), col, mat, false)
		p.Massless = true
		p.CanCollide = false
		B.weld(ch, p)
		return p
	end
	add(Vector3.new(6.4, 1.8, 13.4), 0, 1.2, 0, color, Enum.Material.SmoothPlastic)
	add(Vector3.new(5.8, 1.9, 6.4), 0, 3, 0.8, color, Enum.Material.SmoothPlastic)
	local gl = add(Vector3.new(5.9, 1.4, 6.5), 0, 3.05, 0.8, rgb(25, 30, 40), Enum.Material.Glass)
	gl.Transparency = 0.25
	for _, x in { -2, 2 } do
		add(Vector3.new(1.3, 0.6, 0.2), x, 1.4, -6.75, rgb(255, 248, 210), Enum.Material.Neon)
		add(Vector3.new(1.3, 0.6, 0.2), x, 1.4, 6.75, rgb(255, 30, 30), Enum.Material.Neon)
	end
	for _, w in { { -3.1, -4.2 }, { 3.1, -4.2 }, { -3.1, 4.2 }, { 3.1, 4.2 } } do
		local wh = add(Vector3.new(1, 2.6, 2.6), w[1], -0.2, w[2], rgb(20, 20, 22), Enum.Material.SmoothPlastic)
		wh.Shape = Enum.PartType.Cylinder
	end
	-- logo pequeñito en un solo lado
	local lg = add(Vector3.new(0.1, 0.9, 0.9), 3.25, 1.3, 1, rgb(255, 255, 255))
	B.sign(lg, Enum.NormalId.Right, "BS", rgb(255, 255, 255), rgb(200, 16, 46), true)
	local seat = Instance.new("VehicleSeat")
	seat.Size = Vector3.new(2, 1, 2)
	seat.CFrame = cf * CFrame.new(-1.3, 2.4, 1)
	seat.Color = rgb(30, 30, 30)
	seat.Massless = true
	seat.HeadsUpDisplay = false
	seat.Parent = m
	B.weld(ch, seat)
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText = "Conducir"
	pr.ObjectText = "Coche"
	pr.KeyboardKeyCode = Enum.KeyCode.E
	pr.MaxActivationDistance = 12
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
	local a0 = Instance.new("Attachment")
	a0.Parent = ch
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = a0
	lv.MaxForce = 200000
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VectorVelocity = Vector3.zero
	lv.Parent = ch
	local ao = Instance.new("AlignOrientation")
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Attachment0 = a0
	ao.MaxTorque = 5000000
	ao.Responsiveness = 40
	local _, yaw, _ = cf:ToEulerAnglesYXZ()
	ao.CFrame = CFrame.Angles(0, yaw, 0)
	ao.Parent = ch
	pcall(function()
		ch:SetNetworkOwner(nil)
	end)
	return { model = m, chassis = ch, seat = seat, lv = lv, ao = ao, yaw = yaw, speed = 0 }
end

function Cars.build(spots: { CFrame })
	local folder = Instance.new("Folder")
	folder.Name = "Coches"
	folder.Parent = workspace
	for i, cf in spots do
		table.insert(list, makeCar(folder, cf, COLORS[(i - 1) % #COLORS + 1]))
	end
end

function Cars.update(dt: number)
	for _, c in list do
		local ch, seat = c.chassis, c.seat
		local thr, steer = 0, 0
		if seat.Occupant then
			thr, steer = seat.ThrottleFloat, seat.SteerFloat
		end
		-- velocidad: acelera, frena, marcha atrás y rozamiento
		if thr > 0 then
			c.speed += (if c.speed < 0 then 90 else 38) * thr * dt
		elseif thr < 0 then
			c.speed += (if c.speed > 0 then 90 else 22) * thr * dt
		else
			c.speed -= math.sign(c.speed) * math.min(math.abs(c.speed), 14 * dt)
		end
		c.speed = math.clamp(c.speed, -30, 115)
		-- si choca contra algo se para de verdad
		local real = Vector3.new(ch.AssemblyLinearVelocity.X, 0, ch.AssemblyLinearVelocity.Z).Magnitude
		if math.abs(c.speed) > real + 12 then
			c.speed = math.sign(c.speed) * (real + 12)
		end
		c.yaw -= steer * 1.7 * dt * math.clamp(c.speed / 25, -1, 1)
		c.ao.CFrame = CFrame.Angles(0, c.yaw, 0)
		params.FilterDescendantsInstances = { c.model, seat.Occupant and seat.Occupant.Parent or c.model }
		local hit = workspace:Raycast(ch.CFrame.Position, Vector3.new(0, -25, 0), params)
		local vy = -40
		if hit then
			vy = math.clamp((hit.Position.Y + HOVER - ch.CFrame.Position.Y) * 10, -40, 30)
		end
		local look = Vector3.new(-math.sin(c.yaw), 0, -math.cos(c.yaw))
		c.lv.VectorVelocity = look * c.speed + Vector3.new(0, vy, 0)
	end
	local _ = Config
end

return Cars
