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
