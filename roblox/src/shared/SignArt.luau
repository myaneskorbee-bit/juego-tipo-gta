--!strict
-- Bahía Sol · dibujo de las señales de tráfico españolas con marcos de interfaz.
-- Lo usan las señales de las calles (SurfaceGui) y las preguntas del examen teórico (pantalla del jugador).
local SignArt = {}
local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local RED, WHITE, BLACK = rgb(204, 22, 32), rgb(250, 250, 250), rgb(18, 18, 18)
local BLUE, YELLOW, GREY = rgb(0, 82, 165), rgb(255, 204, 0), rgb(150, 154, 160)
SignArt.RED, SignArt.WHITE, SignArt.GREY = RED, WHITE, GREY

local function frame(parent: Instance, x: number, y: number, w: number, h: number, col: Color3, z: number, round: number?, rot: number?): Frame
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(x, y)
	f.Size = UDim2.fromScale(w, h)
	f.BackgroundColor3 = col
	f.BorderSizePixel = 0
	f.ZIndex = z
	f.Rotation = rot or 0
	if round then
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(round, 0)
		c.Parent = f
	end
	f.Parent = parent
	return f
end

local function text(parent: Instance, t: string, x: number, y: number, w: number, h: number, col: Color3, z: number, font: Enum.Font?): TextLabel
	local l = Instance.new("TextLabel")
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromScale(x, y)
	l.Size = UDim2.fromScale(w, h)
	l.BackgroundTransparency = 1
	l.Text = t
	l.TextColor3 = col
	l.Font = font or Enum.Font.GothamBlack
	l.TextScaled = true
	l.ZIndex = z
	l.Parent = parent
	return l
end

-- dibujo de cada señal redonda o cuadrada dentro de un SurfaceGui
local function circle(g: Instance, outer: Color3, inner: Color3, ring: number): Frame
	frame(g, 0.5, 0.5, 1, 1, outer, 1, 0.5)
	return frame(g, 0.5, 0.5, 1 - ring, 1 - ring, inner, 2, 0.5)
end

local function car(g: Instance, x: number, y: number, s: number, col: Color3)
	frame(g, x, y, 0.24 * s, 0.1 * s, col, 4, 0.2)
	frame(g, x, y - 0.07 * s, 0.14 * s, 0.07 * s, col, 4, 0.3)
	for _, wx in { -0.07, 0.07 } do
		frame(g, x + wx * s, y + 0.06 * s, 0.05 * s, 0.05 * s, BLACK, 5, 0.5)
	end
end

local DRAW: { [string]: (Instance, any) -> () } = {}
DRAW["R-301"] = function(g, n)
	circle(g, RED, WHITE, 0.24)
	text(g, tostring(n or 50), 0.5, 0.52, 0.62, 0.42, BLACK, 3, Enum.Font.GothamBold)
end
DRAW["R-501"] = function(g, n)
	circle(g, GREY, WHITE, 0.04)
	text(g, tostring(n or 50), 0.5, 0.52, 0.62, 0.42, GREY, 3, Enum.Font.GothamBold)
	frame(g, 0.5, 0.5, 0.95, 0.07, BLACK, 4, nil, -45)
end
DRAW["R-500"] = function(g)
	circle(g, GREY, WHITE, 0.04)
	for k = -2, 2 do
		frame(g, 0.5 + k * 0.06, 0.5 + k * 0.06, 0.9 - math.abs(k) * 0.18, 0.025, BLACK, 4, nil, -45)
	end
end
DRAW["R-101"] = function(g)
	circle(g, RED, RED, 0)
	frame(g, 0.5, 0.5, 0.74, 0.18, WHITE, 3)
end
DRAW["R-305"] = function(g)
	circle(g, RED, WHITE, 0.24)
	car(g, 0.37, 0.53, 1, RED)
	car(g, 0.63, 0.53, 1, BLACK)
end
DRAW["R-308"] = function(g)
	circle(g, RED, BLUE, 0.2)
	frame(g, 0.5, 0.5, 0.82, 0.1, RED, 3, nil, -45)
end
DRAW["R-307"] = function(g)
	circle(g, RED, BLUE, 0.2)
	frame(g, 0.5, 0.5, 0.82, 0.1, RED, 3, nil, -45)
	frame(g, 0.5, 0.5, 0.82, 0.1, RED, 3, nil, 45)
end
DRAW["R-400"] = function(g, dir)
	circle(g, WHITE, BLUE, 0.04)
	text(g, if dir == "der" then "➜" elseif dir == "izq" then "⬅" else "⬆", 0.5, 0.5, 0.7, 0.7, WHITE, 3, Enum.Font.GothamBlack)
end
DRAW["R-402"] = function(g)
	circle(g, WHITE, BLUE, 0.04)
	text(g, "⟳", 0.5, 0.48, 0.8, 0.8, WHITE, 3, Enum.Font.GothamBlack)
end
DRAW["R-2"] = function(g)
	-- octógono: 4 barras giradas 0/45/90/135 grados
	local a = 1 / (1 + math.sqrt(2))
	for k = 0, 3 do
		frame(g, 0.5, 0.5, 1, a, WHITE, 1, nil, k * 45)
	end
	for k = 0, 3 do
		frame(g, 0.5, 0.5, 0.92, a * 0.92, RED, 2, nil, k * 45)
	end
	text(g, "STOP", 0.5, 0.5, 0.78, 0.32, WHITE, 3, Enum.Font.GothamBold)
end
DRAW["S-1"] = function(g, label)
	frame(g, 0.5, 0.5, 1, 1, BLUE, 1, 0.08)
	frame(g, 0.5, 0.5, 0.92, 0.92, WHITE, 2, 0.06)
	frame(g, 0.5, 0.5, 0.86, 0.86, BLUE, 3, 0.05)
	-- puente y dos calzadas en perspectiva
	frame(g, 0.5, 0.3, 0.64, 0.08, WHITE, 4)
	frame(g, 0.24, 0.36, 0.06, 0.12, WHITE, 4)
	frame(g, 0.76, 0.36, 0.06, 0.12, WHITE, 4)
	frame(g, 0.38, 0.64, 0.12, 0.42, WHITE, 4, nil, 12)
	frame(g, 0.62, 0.64, 0.12, 0.42, WHITE, 4, nil, -12)
	if label then
		text(g, label, 0.5, 0.92, 0.8, 0.1, WHITE, 5, Enum.Font.GothamBold)
	end
end
DRAW["S-1a"] = function(g, label)
	DRAW["S-1"](g, label)
	frame(g, 0.5, 0.64, 0.03, 0.4, BLUE, 5)
end
DRAW["S-2"] = function(g, label)
	DRAW["S-1"](g, label)
	frame(g, 0.5, 0.5, 1.2, 0.08, RED, 6, nil, -45)
end
DRAW["S-13"] = function(g)
	frame(g, 0.5, 0.5, 1, 1, BLUE, 1, 0.08)
	frame(g, 0.5, 0.56, 0.7, 0.62, WHITE, 2, 0.08)
	text(g, "🚶", 0.5, 0.56, 0.5, 0.5, BLACK, 3)
	for k = 0, 3 do
		frame(g, 0.29 + k * 0.14, 0.84, 0.08, 0.06, BLACK, 4)
	end
end
DRAW["S-17"] = function(g)
	frame(g, 0.5, 0.5, 1, 1, BLUE, 1, 0.08)
	text(g, "P", 0.5, 0.5, 0.8, 0.8, WHITE, 2, Enum.Font.GothamBlack)
end
DRAW["S-28"] = function(g)
	frame(g, 0.5, 0.5, 1, 1, BLUE, 1, 0.08)
	frame(g, 0.5, 0.5, 0.86, 0.86, WHITE, 2, 0.05)
	text(g, "🏠⚽🚶", 0.5, 0.5, 0.8, 0.5, BLACK, 3)
end
DRAW["H"] = function(g)
	frame(g, 0.5, 0.5, 1, 1, BLUE, 1, 0.08)
	frame(g, 0.5, 0.5, 0.7, 0.7, WHITE, 2, 0.05)
	text(g, "H", 0.5, 0.5, 0.6, 0.6, RED, 3, Enum.Font.GothamBlack)
end
DRAW["PEAJE"] = function(g)
	frame(g, 0.5, 0.5, 1, 1, BLUE, 1, 0.08)
	text(g, "PEAJE", 0.5, 0.4, 0.86, 0.3, WHITE, 2, Enum.Font.GothamBlack)
	text(g, "💳 💶", 0.5, 0.72, 0.6, 0.26, WHITE, 2)
end
DRAW["S-500"] = function(g, name)
	frame(g, 0.5, 0.5, 1, 1, BLACK, 1, 0.04)
	frame(g, 0.5, 0.5, 0.95, 0.9, WHITE, 2, 0.03)
	text(g, string.upper(name or "BAHÍA SOL"), 0.5, 0.5, 0.86, 0.6, BLACK, 3, Enum.Font.GothamBold)
end
DRAW["S-510"] = function(g, name)
	DRAW["S-500"](g, name)
	frame(g, 0.5, 0.5, 1.05, 0.06, RED, 4, nil, -24)
end

-- símbolos de las señales de peligro (triángulo blanco con borde rojo)
local DANGER: { [string]: string } = {
	["P-1"] = "✚",
	["P-4"] = "⟳",
	["P-7"] = "▥",
	["P-8"] = "🚂",
	["P-13a"] = "↰",
	["P-13b"] = "↱",
	["P-18"] = "🚧",
	["P-20"] = "🚶",
	["P-21"] = "🚸",
	["P-22"] = "🚲",
	["P-23"] = "🐄",
	["P-24"] = "🦌",
	["P-50"] = "!",
}


-- ---------------- situaciones de tráfico vistas desde arriba (preguntas del examen) ----------------
local GRASS, ROAD, LINE = rgb(96, 160, 80), rgb(70, 72, 78), rgb(245, 245, 245)
local function topCar(g: Instance, x: number, y: number, rot: number, col: Color3, s: number?)
	local k = s or 1
	local c = frame(g, x, y, 0.08 * k, 0.14 * k, col, 6, 0.25, rot)
	frame(c, 0.5, 0.3, 0.8, 0.22, rgb(170, 210, 240), 7, 0.2)
	frame(c, 0.5, 0.82, 0.8, 0.12, rgb(170, 210, 240), 7, 0.2)
	return c
end
local function arrow(g: Instance, x: number, y: number, ch: string, col: Color3?)
	text(g, ch, x, y, 0.16, 0.16, col or rgb(255, 210, 0), 9)
end
local function you(g: Instance, x: number, y: number, rot: number)
	topCar(g, x, y, rot, rgb(31, 95, 191))
	text(g, "TÚ", x, y + 0.1, 0.1, 0.06, WHITE, 10)
end
local function dashes(g: Instance, x: number, y0: number, y1: number, vertical: boolean, solid: boolean?)
	if solid then
		if vertical then
			frame(g, x, (y0 + y1) / 2, 0.012, y1 - y0, LINE, 3)
		else
			frame(g, (y0 + y1) / 2, x, y1 - y0, 0.012, LINE, 3)
		end
		return
	end
	local n = 7
	for k = 0, n - 1 do
		local t = y0 + (k + 0.5) * (y1 - y0) / n
		if vertical then
			frame(g, x, t, 0.012, (y1 - y0) / n * 0.5, LINE, 3)
		else
			frame(g, t, x, (y1 - y0) / n * 0.5, 0.012, LINE, 3)
		end
	end
end
local SIT: { [string]: (Instance) -> () } = {}
SIT["SIT-glorieta"] = function(g)
	frame(g, 0.5, 0.5, 0.3, 1, ROAD, 2)
	frame(g, 0.5, 0.5, 1, 0.3, ROAD, 2)
	frame(g, 0.5, 0.5, 0.78, 0.78, ROAD, 3, 0.5)
	frame(g, 0.5, 0.5, 0.36, 0.36, GRASS, 4, 0.5)
	topCar(g, 0.5, 0.2, 90, rgb(200, 30, 40))
	arrow(g, 0.72, 0.24, "↻")
	you(g, 0.42, 0.9, 0)
end
SIT["SIT-cruce"] = function(g)
	frame(g, 0.5, 0.5, 0.3, 1, ROAD, 2)
	frame(g, 0.5, 0.5, 1, 0.3, ROAD, 2)
	you(g, 0.57, 0.85, 0)
	topCar(g, 0.88, 0.43, 90, rgb(220, 140, 20))
	arrow(g, 0.74, 0.3, "←")
	arrow(g, 0.57, 0.66, "↑")
end
SIT["SIT-peatones"] = function(g)
	frame(g, 0.5, 0.5, 0.5, 1, ROAD, 2)
	for k = 0, 5 do
		frame(g, 0.29 + k * 0.084, 0.38, 0.05, 0.12, LINE, 3)
	end
	text(g, "🚶", 0.36, 0.38, 0.12, 0.12, BLACK, 8)
	you(g, 0.62, 0.78, 0)
	arrow(g, 0.62, 0.58, "↑")
end
SIT["SIT-continua"] = function(g)
	frame(g, 0.5, 0.5, 0.56, 1, ROAD, 2)
	dashes(g, 0.5, 0, 1, true, true)
	topCar(g, 0.62, 0.38, 0, rgb(120, 120, 130))
	you(g, 0.62, 0.78, 0)
	arrow(g, 0.42, 0.55, "↖", rgb(255, 80, 80))
end
SIT["SIT-incorporacion"] = function(g)
	frame(g, 0.4, 0.5, 0.5, 1, ROAD, 2)
	dashes(g, 0.4, 0, 1, true)
	frame(g, 0.72, 0.65, 0.16, 0.7, ROAD, 2)
	dashes(g, 0.645, 0.3, 1, true)
	topCar(g, 0.52, 0.42, 0, rgb(200, 30, 40))
	you(g, 0.72, 0.8, 0)
	arrow(g, 0.66, 0.5, "↖")
	text(g, "AUTOVÍA", 0.25, 0.08, 0.3, 0.07, WHITE, 9)
end
SIT["SIT-ambar"] = function(g)
	frame(g, 0.5, 0.5, 0.4, 1, ROAD, 2)
	frame(g, 0.5, 0.35, 0.4, 0.015, LINE, 3)
	local s = frame(g, 0.82, 0.25, 0.12, 0.34, BLACK, 5, 0.2)
	frame(s, 0.5, 0.18, 0.7, 0.24, rgb(60, 20, 20), 6, 0.5)
	frame(s, 0.5, 0.5, 0.7, 0.24, rgb(255, 180, 0), 6, 0.5)
	frame(s, 0.5, 0.82, 0.7, 0.24, rgb(20, 60, 20), 6, 0.5)
	you(g, 0.5, 0.75, 0)
end
SIT["SIT-ciclista"] = function(g)
	frame(g, 0.5, 0.5, 0.56, 1, ROAD, 2)
	dashes(g, 0.5, 0, 1, true)
	text(g, "🚴", 0.7, 0.4, 0.12, 0.12, BLACK, 8)
	you(g, 0.66, 0.82, 0)
	arrow(g, 0.46, 0.55, "↖")
	text(g, "1,5 m", 0.56, 0.24, 0.16, 0.07, WHITE, 9)
end
SIT["SIT-niebla"] = function(g)
	frame(g, 0.5, 0.5, 0.56, 1, ROAD, 2)
	dashes(g, 0.5, 0, 1, true)
	you(g, 0.62, 0.78, 0)
	frame(g, 0.5, 0.35, 1, 0.7, rgb(230, 230, 235), 8).BackgroundTransparency = 0.25
	text(g, "NIEBLA", 0.5, 0.3, 0.4, 0.1, rgb(90, 90, 100), 9)
end
SIT["SIT-emergencia"] = function(g)
	frame(g, 0.5, 0.5, 0.56, 1, ROAD, 2)
	dashes(g, 0.5, 0, 1, true)
	you(g, 0.62, 0.42, 0)
	topCar(g, 0.62, 0.84, 0, WHITE)
	text(g, "🚑", 0.62, 0.84, 0.1, 0.1, BLACK, 9)
	arrow(g, 0.74, 0.3, "↗")
end
SIT["SIT-stop"] = function(g)
	frame(g, 0.5, 0.5, 0.3, 1, ROAD, 2)
	frame(g, 0.5, 0.5, 1, 0.3, ROAD, 2)
	frame(g, 0.575, 0.68, 0.15, 0.025, LINE, 3)
	text(g, "STOP", 0.575, 0.74, 0.14, 0.05, LINE, 4)
	you(g, 0.575, 0.86, 0)
	topCar(g, 0.15, 0.57, 90, rgb(40, 150, 70))
	arrow(g, 0.3, 0.57, "→")
end
SIT["SIT-autobus"] = function(g)
	frame(g, 0.5, 0.5, 0.56, 1, ROAD, 2)
	dashes(g, 0.5, 0, 1, true)
	frame(g, 0.66, 0.38, 0.12, 0.3, rgb(240, 190, 30), 6, 0.1)
	text(g, "BUS", 0.66, 0.38, 0.1, 0.06, BLACK, 7)
	arrow(g, 0.58, 0.24, "↖")
	you(g, 0.66, 0.84, 0)
	text(g, "⏏", 0.84, 0.38, 0.08, 0.08, WHITE, 8)
end
SIT["SIT-adelanto"] = function(g)
	frame(g, 0.5, 0.5, 0.56, 1, ROAD, 2)
	dashes(g, 0.5, 0, 1, true)
	you(g, 0.62, 0.4, 0)
	topCar(g, 0.38, 0.62, 0, rgb(200, 30, 40))
	arrow(g, 0.38, 0.42, "↗")
end
SIT["SIT-curva"] = function(g)
	frame(g, 0.5, 0.75, 0.3, 0.5, ROAD, 2)
	frame(g, 0.75, 0.35, 0.5, 0.3, ROAD, 2)
	frame(g, 0.5, 0.35, 0.3, 0.3, ROAD, 2, 0.6)
	you(g, 0.57, 0.85, 0)
	topCar(g, 0.8, 0.29, 90, rgb(130, 60, 160))
	text(g, "40", 0.2, 0.3, 0.14, 0.14, BLACK, 9)
end
SignArt.SIT = SIT

-- descripción de lo que se ve en la imagen (sin decir lo que significa), por si no se ve bien
local DESC: { [string]: string } = {
	["R-1"] = "Señal triangular con el vértice hacia abajo, borde rojo y fondo blanco, sin dibujo",
	["R-2"] = "Señal octogonal roja con la palabra STOP en blanco",
	["R-101"] = "Señal redonda roja con una franja blanca horizontal en el centro",
	["R-301"] = "Señal redonda de borde rojo y fondo blanco con el número %s",
	["R-305"] = "Señal redonda de borde rojo con dos coches de frente, uno rojo y otro negro",
	["R-307"] = "Señal redonda azul con borde rojo y dos franjas rojas cruzadas en aspa",
	["R-308"] = "Señal redonda azul con borde rojo y una franja roja diagonal",
	["R-400"] = "Señal redonda azul con una flecha blanca",
	["R-402"] = "Señal redonda azul con tres flechas blancas en círculo",
	["R-500"] = "Señal redonda blanca con borde gris y varias rayas negras diagonales",
	["R-501"] = "Señal redonda blanca con el número %s en gris, tachado con una raya negra diagonal",
	["S-1"] = "Señal cuadrada azul con un puente y dos calzadas separadas en perspectiva (%s)",
	["S-1a"] = "Señal cuadrada azul con dos calzadas separadas en perspectiva (%s)",
	["S-2"] = "Señal cuadrada azul con dos calzadas en perspectiva, tachada con una franja roja (%s)",
	["S-13"] = "Señal cuadrada azul con una persona caminando sobre unas franjas",
	["S-17"] = "Señal cuadrada azul con una letra P blanca",
	["S-28"] = "Señal cuadrada azul con una casa, un balón y una persona",
	["S-500"] = "Cartel rectangular blanco con borde negro y el nombre «%s»",
	["S-510"] = "Cartel rectangular blanco con el nombre «%s» tachado con una franja roja",
	["P-1"] = "Triángulo de borde rojo con una cruz en el centro",
	["P-3"] = "Triángulo de borde rojo con un semáforo dibujado",
	["P-4"] = "Triángulo de borde rojo con flechas en círculo",
	["P-7"] = "Triángulo de borde rojo con una valla con barrotes",
	["P-8"] = "Triángulo de borde rojo con una locomotora",
	["P-13a"] = "Triángulo de borde rojo con una flecha que gira a la izquierda",
	["P-13b"] = "Triángulo de borde rojo con una flecha que gira a la derecha",
	["P-18"] = "Triángulo de borde rojo con una valla de obras",
	["P-20"] = "Triángulo de borde rojo con una persona caminando",
	["P-21"] = "Triángulo de borde rojo con dos niños corriendo",
	["P-22"] = "Triángulo de borde rojo con una bicicleta",
	["P-23"] = "Triángulo de borde rojo con una vaca",
	["P-24"] = "Triángulo de borde rojo con un ciervo",
	["P-50"] = "Triángulo de borde rojo con un signo de exclamación",
	["SIT-glorieta"] = "Vista desde arriba: una glorieta; un coche rojo ya circula dentro y tú (azul) vas a entrar",
	["SIT-cruce"] = "Vista desde arriba: cruce sin señales; tú (azul) vas recto y un coche naranja llega por tu derecha",
	["SIT-peatones"] = "Vista desde arriba: paso de peatones con una persona cruzando delante de ti (azul)",
	["SIT-continua"] = "Vista desde arriba: carretera con línea central continua y un coche gris delante de ti (azul)",
	["SIT-incorporacion"] = "Vista desde arriba: tú (azul) en el carril de aceleración y un coche rojo por la autovía",
	["SIT-ambar"] = "Vista desde arriba: tú (azul) llegando a un semáforo con la luz ámbar encendida",
	["SIT-ciclista"] = "Vista desde arriba: un ciclista delante de ti (azul) y una flecha para adelantarle",
	["SIT-niebla"] = "Vista desde arriba: carretera cubierta de niebla espesa y tú (azul) circulando",
	["SIT-emergencia"] = "Vista desde arriba: una ambulancia justo detrás de ti (azul)",
	["SIT-stop"] = "Vista desde arriba: tú (azul) ante una línea con la palabra STOP y un coche verde por la izquierda",
	["SIT-autobus"] = "Vista desde arriba: un autobús parado en su parada delante de ti (azul), con el intermitente puesto",
	["SIT-adelanto"] = "Vista desde arriba: un coche rojo te adelanta por la izquierda",
	["SIT-curva"] = "Vista desde arriba: curva cerrada a la derecha, con un cartel de 40 antes de ella",
}
function SignArt.describe(code: string, arg: any?): string
	local d = DESC[code]
	if not d then
		return "Imagen de una señal de tráfico"
	end
	if string.find(d, "%%s") then
		return string.format(d, tostring(arg or ""))
	end
	return d
end

SignArt.frame = frame
SignArt.text = text
SignArt.DRAW = DRAW
SignArt.DANGER = DANGER

function SignArt.isTriangle(code: string): boolean
	return DANGER[code] ~= nil or code == "R-1" or code == "P-3"
end

-- símbolo del interior de una señal de peligro
function SignArt.symbol(g: Instance, code: string)
	if code == "P-3" then
		frame(g, 0.5, 0.5, 0.36, 0.98, BLACK, 1, 0.2)
		for k, col in { RED, YELLOW, rgb(20, 170, 70) } do
			frame(g, 0.5, 0.2 + (k - 1) * 0.3, 0.26, 0.26, col, 2, 0.5)
		end
	elseif DANGER[code] then
		text(g, DANGER[code], 0.5, 0.5, 1, 1, BLACK, 1)
	end
end

-- dibuja cualquier señal en un marco 2D (los triángulos con franjas horizontales)
function SignArt.draw(g: Instance, code: string, arg: any?)
	if SIT[code] then
		frame(g, 0.5, 0.5, 1, 1, GRASS, 1, 0.05)
		SIT[code](g)
		return
	end
	if SignArt.isTriangle(code) then
		local down = code == "R-1"
		local N = 28
		for k = 0, N - 1 do
			local t = (k + 0.5) / N -- 0 arriba, 1 abajo
			local w = if down then 1 - t else t
			frame(g, 0.5, 0.05 + t * 0.87, w, 0.87 / N + 0.004, RED, 1)
			-- interior blanco (triángulo más pequeño)
			local ti = if down then (t - 0.06) / 0.72 else (t - 0.3) / 0.62
			if ti > 0 and ti < 1 then
				local wi = (if down then 1 - ti else ti) * 0.64
				frame(g, 0.5, 0.05 + t * 0.87, wi, 0.87 / N + 0.004, WHITE, 2)
			end
		end
		if not down then
			local inner = Instance.new("Frame")
			inner.BackgroundTransparency = 1
			inner.AnchorPoint = Vector2.new(0.5, 0.5)
			inner.Position = UDim2.fromScale(0.5, 0.68)
			inner.Size = UDim2.fromScale(0.36, 0.36)
			inner.ZIndex = 3
			inner.Parent = g
			SignArt.symbol(inner, code)
			for _, d in inner:GetDescendants() do
				if d:IsA("GuiObject") then
					d.ZIndex += 3
				end
			end
		end
		return
	end
	local f = DRAW[code] or DRAW["R-301"]
	f(g, arg)
end

return SignArt
