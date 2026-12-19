--!strict
-- Logo de Bahía Sol dibujado con piezas de interfaz (no hace falta subir ninguna imagen):
-- círculo de atardecer con sol, mar, ciudad y palmera, "Bahía" en blanco y "Sol" en amarillo.
local Logo = {}

local function circle(parent: Instance, x: number, y: number, d: number, col: Color3, z: number): Frame
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(x, y)
	f.Size = UDim2.fromScale(d, d)
	f.BackgroundColor3 = col
	f.BorderSizePixel = 0
	f.ZIndex = z
	local a = Instance.new("UIAspectRatioConstraint")
	a.AspectRatio = 1
	a.Parent = f
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = f
	f.Parent = parent
	return f
end

local function rect(parent: Instance, x: number, y: number, w: number, h: number, col: Color3, z: number, rot: number?): Frame
	local f = Instance.new("Frame")
	f.Position = UDim2.fromScale(x, y)
	f.Size = UDim2.fromScale(w, h)
	f.BackgroundColor3 = col
	f.BorderSizePixel = 0
	f.ZIndex = z
	f.Rotation = rot or 0
	f.Parent = parent
	return f
end

local function text(parent: Instance, t: string, x: number, y: number, w: number, h: number, col: Color3, font: Enum.Font, z: number, rot: number, stroke: number): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position = UDim2.fromScale(x, y)
	l.Size = UDim2.fromScale(w, h)
	l.Text = t
	l.TextColor3 = col
	l.Font = font
	l.TextScaled = true
	l.ZIndex = z
	l.Rotation = rot
	local s = Instance.new("UIStroke")
	s.Thickness = stroke
	s.Color = Color3.fromRGB(10, 10, 14)
	s.Parent = l
	l.Parent = parent
	return l
end

-- Dibuja el logo dentro de "parent" (SurfaceGui, ScreenGui o Frame). Devuelve el marco del logo.
function Logo.draw(parent: Instance, stroke: number?, seaText: string?): Frame
	local st = stroke or 2
	local root = Instance.new("Frame")
	root.Name = "LogoBahiaSol"
	root.BackgroundTransparency = 1
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.Size = UDim2.fromScale(1, 1)
	root.ClipsDescendants = true
	local ar = Instance.new("UIAspectRatioConstraint")
	ar.AspectRatio = 1.24
	ar.Parent = root
	root.Parent = parent

	-- borde negro y círculo del atardecer
	circle(root, 0.53, 0.56, 0.94, Color3.fromRGB(255, 196, 60), 0)
	circle(root, 0.53, 0.56, 0.9, Color3.fromRGB(12, 12, 16), 1)
	local sky = Instance.new("CanvasGroup")
	sky.AnchorPoint = Vector2.new(0.5, 0.5)
	sky.Position = UDim2.fromScale(0.53, 0.56)
	sky.Size = UDim2.fromScale(0.87, 0.87)
	sky.BackgroundColor3 = Color3.new(1, 1, 1)
	sky.BorderSizePixel = 0
	sky.ZIndex = 2
	local a = Instance.new("UIAspectRatioConstraint")
	a.AspectRatio = 1
	a.Parent = sky
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = sky
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(240, 96, 40)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(255, 170, 60)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 214, 110)),
	})
	g.Parent = sky
	sky.Parent = root
	-- rayos de sol y sol con halo
	for k = 0, 11 do
		local r = rect(sky, 0.5, 0.42, 0.7, 0.018, Color3.fromRGB(255, 226, 150), 3, k * 15)
		r.AnchorPoint = Vector2.new(0.5, 0.5)
		r.BackgroundTransparency = 0.55
	end
	circle(sky, 0.5, 0.42, 0.42, Color3.fromRGB(255, 220, 130), 3).BackgroundTransparency = 0.5
	circle(sky, 0.5, 0.42, 0.34, Color3.fromRGB(255, 240, 170), 3)
	-- gaviotas
	for _, gp in { { 0.26, 0.24 }, { 0.33, 0.3 } } do
		rect(sky, gp[1], gp[2], 0.05, 0.012, Color3.fromRGB(40, 30, 60), 4, 18)
		rect(sky, gp[1] + 0.042, gp[2], 0.05, 0.012, Color3.fromRGB(40, 30, 60), 4, -18)
	end
	-- ciudad con torre
	for _, b in { { 0.58, 0.36, 0.08, 0.3 }, { 0.66, 0.3, 0.07, 0.36 }, { 0.73, 0.2, 0.06, 0.46 }, { 0.79, 0.33, 0.1, 0.33 }, { 0.88, 0.38, 0.1, 0.3 } } do
		rect(sky, b[1], b[2], b[3], b[4], Color3.fromRGB(62, 50, 104), 4)
	end
	circle(sky, 0.76, 0.19, 0.05, Color3.fromRGB(62, 50, 104), 4)
	-- mar
	local sea = rect(sky, 0, 0.66, 1, 0.34, Color3.fromRGB(30, 150, 220), 5)
	local sg = Instance.new("UIGradient")
	sg.Rotation = 90
	sg.Color = ColorSequence.new(Color3.fromRGB(40, 170, 230), Color3.fromRGB(16, 90, 170))
	sg.Parent = sea
	rect(sky, 0.36, 0.7, 0.28, 0.02, Color3.fromRGB(255, 230, 140), 6)
	rect(sky, 0.4, 0.75, 0.2, 0.015, Color3.fromRGB(255, 230, 140), 6)
	rect(sky, 0.44, 0.79, 0.12, 0.012, Color3.fromRGB(255, 230, 140), 6)
	-- olas blancas
	for _, w in { { 0.08, 0.72 }, { 0.7, 0.74 }, { 0.16, 0.8 }, { 0.78, 0.81 } } do
		local o = rect(sky, w[1], w[2], 0.12, 0.012, Color3.new(1, 1, 1), 6)
		o.BackgroundTransparency = 0.35
		local oc = Instance.new("UICorner")
		oc.CornerRadius = UDim.new(1, 0)
		oc.Parent = o
	end
	-- palmera
	local dark = Color3.fromRGB(14, 14, 20)
	rect(root, 0.2, 0.12, 0.025, 0.42, dark, 7, 8)
	for _, r in { -40, -10, 20, 50, 160, 190, 220 } do
		rect(root, 0.12, 0.1, 0.2, 0.035, dark, 7, r)
	end
	-- coche morado en la carretera
	rect(root, 0.05, 0.86, 0.26, 0.08, Color3.fromRGB(96, 72, 150), 8)
	rect(root, 0.09, 0.81, 0.15, 0.06, Color3.fromRGB(70, 52, 120), 8)
	rect(root, 0.18, 0.88, 0.07, 0.02, Color3.fromRGB(255, 40, 40), 9)
	-- letras
	text(root, "Bahía", 0.03, 0.38, 0.7, 0.3, Color3.new(1, 1, 1), Enum.Font.GothamBlack, 10, 0, st)
	local sol = text(root, "Sol", 0.56, 0.58, 0.42, 0.34, Color3.new(1, 1, 1), Enum.Font.LuckiestGuy, 10, -8, st)
	local tg = Instance.new("UIGradient")
	tg.Rotation = 90
	tg.Color = ColorSequence.new(Color3.fromRGB(255, 214, 40), Color3.fromRGB(255, 140, 20))
	tg.Parent = sol
	-- texto pequeño en la parte azul del mar
	local sea2 = text(root, seaText or "ISLAS · PLAYA · CIUDAD", 0.27, 0.9, 0.46, 0.065, Color3.fromRGB(230, 248, 255), Enum.Font.GothamBold, 11, 0, 0)
	sea2.TextTransparency = 0.05
	return root
end

return Logo
