--!strict
-- Bahía Sol · tus propios edificios y coches.
--
-- EDIFICIOS: en Roblox Studio crea en ServerStorage una carpeta llamada "EdificiosReales" y mete dentro los modelos
-- que quieras (de la Caja de herramientas o hechos por ti). Ponle a cada uno el nombre de la parcela que sustituye:
-- "BANCO DEL SOL", "AYUNTAMIENTO", "POLICÍA LOCAL", "BOMBEROS", "AEROPUERTO", "Portal 1", "Portal 2"…
-- (al probar el juego, la ventana Output lista todas las parcelas). El juego quita la fachada generada,
-- coloca tu modelo en el mismo sitio y a su tamaño, y conserva el interior, el telefonillo y las puertas.
--
-- COCHES: crea en ServerStorage una carpeta "CochesPropios" y mete modelos con el nombre del modelo o del tipo:
-- utilitario, berlina, suv, deportivo, super, pickup, moto, ciclomotor, car, taxi, police, guardia, ambulance,
-- truck, bus, fire, van, tractor, bike, scooter, plane, heli, boat. El juego lo escala al tamaño del vehículo
-- (para que quepa en el carril), lo pega al chasis y le pone TODO lo de un coche del juego: asiento, luces,
-- intermitentes, ADAS, permisos, sonidos, multas, choques y cartel con el tipo.
local ServerStorage = game:GetService("ServerStorage")

local Custom = {}

local function weldAll(model: Model, to: BasePart)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
			d.Massless = true
			local w = Instance.new("WeldConstraint")
			w.Part0 = to
			w.Part1 = d
			w.Parent = d
		elseif d:IsA("Script") or d:IsA("LocalScript") then
			-- los scripts de modelos de la caja de herramientas no se ejecutan (seguridad)
			d:Destroy()
		end
	end
end

-- escala "model" para que su caja quepa en "size" y lo coloca con la base en "bottom" mirando como "cf"
local function fit(model: Model, cf: CFrame, size: Vector3, bottomY: number, keepRatio: boolean)
	local _, bs = model:GetBoundingBox()
	local k = math.min(size.X / bs.X, size.Z / bs.Z)
	if not keepRatio then
		k = math.min(k, size.Y / bs.Y * 1.6)
	end
	if k > 0 and math.abs(k - 1) > 0.01 then
		pcall(function()
			model:ScaleTo(model:GetScale() * k)
		end)
	end
	local _, bs2 = model:GetBoundingBox()
	local rot = cf - cf.Position
	model:PivotTo(CFrame.new(cf.Position.X, bottomY + bs2.Y / 2, cf.Position.Z) * rot)
	-- ajuste fino: centra la caja real sobre el sitio
	local bcf = model:GetBoundingBox()
	local off = Vector3.new(cf.Position.X - bcf.Position.X, bottomY + bs2.Y / 2 - bcf.Position.Y, cf.Position.Z - bcf.Position.Z)
	model:PivotTo(model:GetPivot() + off)
end

-- sustituye las fachadas por los edificios que hayas puesto en ServerStorage/EdificiosReales
function Custom.buildings()
	local src = ServerStorage:FindFirstChild("EdificiosReales")
	local names = {}
	for _, m in workspace:GetDescendants() do
		if m:IsA("Model") and m:GetAttribute("Parcela") then
			local id = tostring(m:GetAttribute("Parcela"))
			table.insert(names, id)
			local real = src and src:FindFirstChild(id)
			if real and real:IsA("Model") then
				local cf, size = m:GetBoundingBox()
				local bottom = cf.Position.Y - size.Y / 2
				local copy = real:Clone()
				-- conserva interior, telefonillo, avisos y asientos del edificio original
				local keep = {}
				for _, d in m:GetChildren() do
					if d.Name == "Interior" or d.Name == "Telefonillo" or d:IsA("Seat") or d:FindFirstChildOfClass("ProximityPrompt") then
						table.insert(keep, d)
					end
				end
				for _, d in m:GetChildren() do
					if not table.find(keep, d) then
						d:Destroy()
					end
				end
				for _, d in copy:GetDescendants() do
					if d:IsA("BasePart") then
						d.Anchored = true
					elseif d:IsA("Script") or d:IsA("LocalScript") then
						d:Destroy()
					end
				end
				copy.Name = "Fachada"
				copy.Parent = m
				fit(copy, CFrame.new(cf.Position) * (cf - cf.Position), size, bottom, true)
			end
		end
	end
	table.sort(names)
	print("🏗️ Parcelas de Bahía Sol (nombres para ServerStorage/EdificiosReales): " .. table.concat(names, ", "))
end

-- coche propio: devuelve true si se ha puesto un modelo tuyo encima del chasis
function Custom.car(m: Model, ch: BasePart, kind: string, style: string?, size: Vector3, hover: number, keep: { BasePart }): boolean
	local src = ServerStorage:FindFirstChild("CochesPropios")
	if not src then
		return false
	end
	local real = (style and src:FindFirstChild(style)) or src:FindFirstChild(kind)
	if not real or not real:IsA("Model") then
		return false
	end
	-- esconde la carrocería generada (se quedan las luces, los asientos y el chasis)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d ~= ch and not table.find(keep, d) then
			d.Transparency = 1
		end
	end
	local copy = real:Clone()
	copy.Name = "Carroceria"
	copy.Parent = m
	fit(copy, ch.CFrame, Vector3.new(size.X + 0.4, size.Y * 3, size.Z + 0.6), ch.Position.Y - hover - 0.1, false)
	weldAll(copy, ch)
	return true
end

return Custom
