--!strict
-- Bahía Sol · señales de tráfico españolas dibujadas con piezas (no hace falta subir imágenes a Roblox).
-- Códigos del Catálogo de señales de circulación: R (reglamentación), P (peligro), S (indicación).
--   R-1 Ceda el paso · R-2 STOP · R-101 Dirección prohibida · R-301 Velocidad máxima · R-305 Adelantamiento prohibido
--   R-307 Parada y estacionamiento prohibido · R-308 Estacionamiento prohibido · R-400 Sentido obligatorio
--   R-402 Glorieta · R-500 Fin de prohibiciones · R-501 Fin de velocidad máxima
--   P-1 Intersección · P-3 Semáforos · P-4 Glorieta · P-7/P-8 Paso a nivel · P-13a/b Curva · P-18 Obras
--   P-20 Peatones · P-21 Niños · P-22 Ciclistas · P-23 Animales domésticos · P-24 Animales en libertad · P-50 Otros peligros
--   S-1 Autopista · S-1a Autovía · S-2/S-2a Fin · S-13 Paso para peatones · S-17 Estacionamiento · S-28 Calle residencial
--   S-500 Entrada a poblado · S-510 Fin de poblado · Hospital · Peaje
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local B = require(script.Parent:WaitForChild("Build"))
local rgb = B.rgb

local Signs = {}
local RED, WHITE, BLACK = rgb(204, 22, 32), rgb(250, 250, 250), rgb(18, 18, 18)
local BLUE, YELLOW, GREY = rgb(0, 82, 165), rgb(255, 204, 0), rgb(150, 154, 160)
local SIZE = 3.4 -- diámetro / lado de la señal en studs
Signs.count = 0

local SignArt = require(RS:WaitForChild("Shared"):WaitForChild("SignArt"))
local frame = SignArt.frame
local DRAW = SignArt.DRAW
local DANGER = SignArt.DANGER
local function gui(p: BasePart, face: Enum.NormalId): SurfaceGui
	local g = Instance.new("SurfaceGui")
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	g.CanvasSize = Vector2.new(300, 300 * p.Size.Y / p.Size.X)
	g.LightInfluence = 0.4
	g.Parent = p
	return g
end

-- dos cuñas forman un triángulo (punta arriba o abajo) en el plano de la señal
local function triangle(parent: Instance, V: CFrame, w: number, h: number, col: Color3, down: boolean)
	local L, U = V.LookVector, V.UpVector
	for _, sx in { 1, -1 } do
		local pos = (V * CFrame.new(sx * w / 4, 0, 0)).Position
		local cf
		if not down then
			cf = if sx > 0 then CFrame.fromMatrix(pos, -L, U) else CFrame.fromMatrix(pos, L, U)
		else
			cf = if sx > 0 then CFrame.fromMatrix(pos, L, -U) else CFrame.fromMatrix(pos, -L, -U)
		end
		local wp = Instance.new("WedgePart")
		wp.Anchored = true
		wp.CanCollide = false
		wp.CastShadow = false
		wp.Size = Vector3.new(0.12, h, w / 2)
		wp.CFrame = cf
		wp.Color = col
		wp.Material = Enum.Material.SmoothPlastic
		wp.TopSurface = Enum.SurfaceType.Smooth
		wp.BottomSurface = Enum.SurfaceType.Smooth
		wp.Parent = parent
	end
end

-- tamaño de la placa (ancho, alto) según el código
local function dims(code: string): (number, number)
	if code == "S-500" or code == "S-510" then
		return SIZE * 1.9, SIZE * 0.8
	end
	return SIZE, SIZE
end

-- crea la señal (sin poste) centrada en "pos", mirando hacia "n" (hacia los conductores que llegan)
function Signs.face(parent: Instance, pos: Vector3, n: Vector3, code: string, arg: any?)
	Signs.count += 1
	n = Vector3.new(n.X, 0, n.Z).Unit
	local V = CFrame.lookAt(pos + n, pos) -- "cámara" del conductor mirando a la señal
	if DANGER[code] or code == "R-1" or code == "P-3" then
		local down = code == "R-1"
		local w, h = SIZE * 1.12, SIZE
		triangle(parent, V, w, h, RED, down)
		triangle(parent, V * CFrame.new(0, if down then 0.12 else -0.16, 0.04), w * 0.72, h * 0.72, WHITE, down)
		-- reverso gris
		triangle(parent, V * CFrame.new(0, 0, -0.1), w, h, GREY, down)
		if not down then
			local sp = B.part(parent, Vector3.new(w * 0.4, h * 0.4, 0.05), CFrame.lookAt(pos + n * 0.12 + Vector3.new(0, -h * 0.12, 0), pos + n * 2 + Vector3.new(0, -h * 0.12, 0)), WHITE, Enum.Material.SmoothPlastic)
			sp.Transparency = 1
			sp.CanCollide = false
			local g = gui(sp, Enum.NormalId.Front)
			SignArt.symbol(g, code)
		end
		return
	end
	local w, h = dims(code)
	local p = B.part(parent, Vector3.new(w, h, 0.12), CFrame.lookAt(pos, pos + n), WHITE, Enum.Material.SmoothPlastic)
	p.Transparency = 1
	p.CanCollide = false
	local g = gui(p, Enum.NormalId.Front)
	local draw = DRAW[code] or DRAW["R-301"]
	draw(g, arg)
	-- reverso: misma forma en gris
	local back = gui(p, Enum.NormalId.Back)
	if code == "R-2" then
		local a = 1 / (1 + math.sqrt(2))
		for k = 0, 3 do
			frame(back, 0.5, 0.5, 1, a, GREY, 1, nil, k * 45)
		end
	elseif string.sub(code, 1, 1) == "R" then
		frame(back, 0.5, 0.5, 1, 1, GREY, 1, 0.5)
	else
		frame(back, 0.5, 0.5, 1, 1, GREY, 1, 0.06)
	end
end

-- poste con una o varias señales apiladas (la primera arriba)
function Signs.post(parent: Instance, ground: Vector3, n: Vector3, codes: { any })
	local total = 0
	for _, c in codes do
		local code = if typeof(c) == "table" then c[1] else c
		local _, h = dims(code)
		total += h + 0.3
	end
	local top = ground.Y + 6.5 + total
	B.part(parent, Vector3.new(0.3, top - ground.Y, 0.3), CFrame.new(ground.X, (ground.Y + top) / 2, ground.Z), rgb(130, 134, 140), Enum.Material.Metal)
	local y = top
	local nn = Vector3.new(n.X, 0, n.Z).Unit
	for _, c in codes do
		local code = if typeof(c) == "table" then c[1] else c
		local arg = if typeof(c) == "table" then c[2] else nil
		local _, h = dims(code)
		y -= h / 2
		Signs.face(parent, Vector3.new(ground.X, y, ground.Z) + nn * 0.25, nn, code, arg)
		y -= h / 2 + 0.3
	end
end

local _ = Config
return Signs
