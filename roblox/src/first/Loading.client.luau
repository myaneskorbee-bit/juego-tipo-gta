--!strict
-- Bahía Sol · pantalla de carga: ilustración animada (sol, mar, coche que avanza) que cuenta una historia
-- y un tutorial de conducción mientras se carga el juego. Botón para entrar cuando está listo.
local Players = game:GetService("Players")
local RF = game:GetService("ReplicatedFirst")
local RunService = game:GetService("RunService")
local plr = Players.LocalPlayer
RF:RemoveDefaultLoadingScreen()

local gui = Instance.new("ScreenGui")
gui.Name = "Carga"
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.ResetOnSpawn = false
gui.Parent = plr:WaitForChild("PlayerGui")

local function frame(parent: Instance, pos: UDim2, size: UDim2, col: Color3, z: number): Frame
	local f = Instance.new("Frame")
	f.Position = pos
	f.Size = size
	f.BackgroundColor3 = col
	f.BorderSizePixel = 0
	f.ZIndex = z
	f.Parent = parent
	return f
end
local function round(f: GuiObject, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(r, 0)
	c.Parent = f
end
local function text(parent: Instance, t: string, pos: UDim2, size: UDim2, z: number, font: Enum.Font?, col: Color3?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position = pos
	l.Size = size
	l.Text = t
	l.TextScaled = true
	l.TextWrapped = true
	l.Font = font or Enum.Font.GothamBold
	l.TextColor3 = col or Color3.new(1, 1, 1)
	l.ZIndex = z
	l.Parent = parent
	local s = Instance.new("UIStroke")
	s.Thickness = 2
	s.Color = Color3.fromRGB(20, 12, 40)
	s.Parent = l
	return l
end

-- cielo de atardecer, sol, ciudad, mar y carretera
local sky = frame(gui, UDim2.new(), UDim2.fromScale(1, 1), Color3.new(1, 1, 1), 1)
local g = Instance.new("UIGradient")
g.Rotation = 90
g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(70, 40, 140)), ColorSequenceKeypoint.new(0.45, Color3.fromRGB(240, 90, 120)), ColorSequenceKeypoint.new(0.7, Color3.fromRGB(255, 180, 80)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 220, 120)) })
g.Parent = sky
local sun = frame(gui, UDim2.fromScale(0.62, 0.3), UDim2.fromScale(0.16, 0.16), Color3.fromRGB(255, 220, 90), 2)
local ar = Instance.new("UIAspectRatioConstraint")
ar.Parent = sun
round(sun, 1)
for k = 0, 9 do
	local h = 0.12 + (k * 37 % 11) / 40
	frame(gui, UDim2.fromScale(0.05 + k * 0.09, 0.62 - h), UDim2.fromScale(0.07, h), Color3.fromRGB(62, 50, 104), 3)
end
local sea = frame(gui, UDim2.fromScale(0, 0.62), UDim2.fromScale(1, 0.18), Color3.fromRGB(30, 150, 220), 3)
local sg = Instance.new("UIGradient")
sg.Rotation = 90
sg.Color = ColorSequence.new(Color3.fromRGB(40, 170, 230), Color3.fromRGB(16, 90, 170))
sg.Parent = sea
local waves = {}
for k = 0, 5 do
	table.insert(waves, frame(gui, UDim2.fromScale(k * 0.2, 0.66 + (k % 3) * 0.04), UDim2.fromScale(0.08, 0.008), Color3.fromRGB(255, 240, 180), 4))
end
frame(gui, UDim2.fromScale(0, 0.8), UDim2.fromScale(1, 0.2), Color3.fromRGB(50, 52, 58), 3)
local dashes = {}
for k = 0, 9 do
	table.insert(dashes, frame(gui, UDim2.fromScale(k * 0.12, 0.89), UDim2.fromScale(0.06, 0.012), Color3.fromRGB(255, 255, 255), 4))
end
-- coche morado que avanza (con su muñeco al volante)
local car = frame(gui, UDim2.fromScale(0.1, 0.8), UDim2.fromScale(0.16, 0.06), Color3.fromRGB(96, 72, 150), 6)
round(car, 0.3)
local roof = frame(car, UDim2.fromScale(0.22, -0.7), UDim2.fromScale(0.5, 0.8), Color3.fromRGB(70, 52, 120), 6)
round(roof, 0.3)
local head = frame(roof, UDim2.fromScale(0.55, 0.15), UDim2.fromScale(0.18, 0.6), Color3.fromRGB(240, 200, 160), 7)
round(head, 1)
for _, x in { 0.12, 0.7 } do
	local w = frame(car, UDim2.fromScale(x, 0.65), UDim2.fromScale(0.18, 0.9), Color3.fromRGB(20, 20, 22), 7)
	local wa = Instance.new("UIAspectRatioConstraint")
	wa.Parent = w
	round(w, 1)
end
frame(car, UDim2.fromScale(0.97, 0.2), UDim2.fromScale(0.04, 0.25), Color3.fromRGB(255, 250, 200), 7)

text(gui, "Bahía Sol", UDim2.fromScale(0.05, 0.04), UDim2.fromScale(0.6, 0.14), 10, Enum.Font.GothamBlack)
text(gui, "ISLAS · PLAYA · CIUDAD", UDim2.fromScale(0.06, 0.17), UDim2.fromScale(0.35, 0.05), 10, Enum.Font.GothamBold, Color3.fromRGB(255, 230, 140))

-- historia y tutorial que van pasando
local SLIDES = {
	"Llegas a Bahía Sol en el tren de cercanías. El sol cae sobre el mar y la ciudad despierta…",
	"Aquí puedes trabajar de policía, bombero, médico, piloto, capitán de crucero, profesor, agricultor… ¡y mucho más!",
	"🪪 Para conducir necesitas el permiso: pide cita en la Jefatura Provincial de Tráfico, aprueba el teórico (30 preguntas) y el práctico.",
	"🚗 Conducir: W o ↑ acelera · S o ↓ frena y marcha atrás · A/D o ←/→ giran · E para subir · Espacio para bajar.",
	"💡 L luces (posición, cruce, carretera) · Q / E intermitentes · Z warning · B cinturón · G claxon · F sirena · C crucero.",
	"🛡️ Todos los coches llevan ADAS: frenada de emergencia, limitador de velocidad, mantenimiento de carril, ángulo muerto, sensores y eCall.",
	"🚦 Respeta semáforos, límites, cinturón y distancia de seguridad. Nada de móvil al volante: las multas quitan dinero y puntos.",
	"📱 P abre el teléfono: 112, mensajes, fotos, radio y TV en directo. ☰ M abre el menú: viajar, trabajos, coches y personajes.",
	"🏝️ Coge la autovía hacia las islas, la AP-7 hacia el campo… o súbete al crucero en el puerto. ¡Bienvenido/a!",
}
local box = frame(gui, UDim2.fromScale(0.08, 0.32), UDim2.fromScale(0.5, 0.22), Color3.fromRGB(20, 12, 40), 9)
box.BackgroundTransparency = 0.25
round(box, 0.08)
local story = text(box, SLIDES[1], UDim2.fromScale(0.05, 0.08), UDim2.fromScale(0.9, 0.84), 10, Enum.Font.GothamMedium)
local barBg = frame(gui, UDim2.fromScale(0.08, 0.57), UDim2.fromScale(0.5, 0.025), Color3.fromRGB(20, 12, 40), 9)
round(barBg, 1)
local bar = frame(barBg, UDim2.new(), UDim2.fromScale(0, 1), Color3.fromRGB(255, 200, 40), 10)
round(bar, 1)
local play = Instance.new("TextButton")
play.Position = UDim2.fromScale(0.62, 0.45)
play.Size = UDim2.fromScale(0.22, 0.1)
play.BackgroundColor3 = Color3.fromRGB(200, 16, 46)
play.TextColor3 = Color3.new(1, 1, 1)
play.Font = Enum.Font.GothamBlack
play.TextScaled = true
play.Text = "Cargando…"
play.ZIndex = 10
play.AutoButtonColor = true
play.Parent = gui
round(play, 0.2)

local t, slide, slideT = 0, 1, 0
local ready = false
local conn = RunService.RenderStepped:Connect(function(dt)
	t += dt
	slideT += dt
	if slideT > 4.5 then
		slideT = 0
		slide = slide % #SLIDES + 1
		story.Text = SLIDES[slide]
	end
	local x = (t * 0.12) % 1.3 - 0.2
	car.Position = UDim2.fromScale(x, 0.8 + math.sin(t * 12) * 0.002)
	for k, d in dashes do
		d.Position = UDim2.fromScale(((k - 1) * 0.12 - t * 0.2) % 1.2 - 0.1, 0.89)
	end
	for k, w in waves do
		w.Position = UDim2.fromScale(((k - 1) * 0.2 + t * 0.03) % 1.1 - 0.05, 0.66 + ((k - 1) % 3) * 0.04)
	end
	sun.Position = UDim2.fromScale(0.62, 0.3 + math.sin(t * 0.5) * 0.01)
	local p = if game:IsLoaded() then 1 else math.min(0.95, t / 12)
	bar.Size = UDim2.fromScale(p, 1)
	if game:IsLoaded() and t > 6 and not ready then
		ready = true
		play.Text = "▶ ¡A JUGAR!"
	end
end)
play.Activated:Connect(function()
	if ready then
		conn:Disconnect()
		gui:Destroy()
	end
end)
