--!strict
-- Bahía Sol · pantalla del jugador:
-- logo, dinero, hora y tiempo, estrellas, trabajo, permiso y puntos, avisos, megafonía del tren,
-- cuadro de mandos del coche (luces, intermitentes, ADAS, límite de velocidad, cinturón),
-- teléfono (112, mensajes, cámara de fotos, radio y tele), menú (viajar, trabajos, coches, personajes, ajustes),
-- examen teórico de la Jefatura de Tráfico, cámara libre (1ª persona, 3ª persona, lejana) y lluvia.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")

local plr = Players.LocalPlayer
local Shared = RS:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local RED = Color3.fromRGB(200, 16, 46)
local DARK = Color3.fromRGB(27, 16, 48)
local WHITE = Color3.new(1, 1, 1)

local gui = Instance.new("ScreenGui")
gui.Name = "BahiaSolHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = plr:WaitForChild("PlayerGui")

local function corner(p: Instance, r: number?)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = p
end
local function label(parent: Instance, text: string, pos: UDim2, size: UDim2, bg: Color3?, fg: Color3?): TextLabel
	local t = Instance.new("TextLabel")
	t.Position = pos
	t.Size = size
	t.BackgroundColor3 = bg or DARK
	t.BackgroundTransparency = if bg then 0 else 0.2
	t.TextColor3 = fg or WHITE
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.Text = text
	corner(t)
	local p = Instance.new("UIPadding")
	p.PaddingLeft = UDim.new(0, 6)
	p.PaddingRight = UDim.new(0, 6)
	p.PaddingTop = UDim.new(0, 2)
	p.PaddingBottom = UDim.new(0, 2)
	p.Parent = t
	t.Parent = parent
	return t
end
local function button(parent: Instance, text: string, pos: UDim2, size: UDim2, bg: Color3?, cb: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Position = pos
	b.Size = size
	b.BackgroundColor3 = bg or DARK
	b.TextColor3 = WHITE
	b.Font = Enum.Font.GothamBold
	b.TextScaled = true
	b.Text = text
	b.AutoButtonColor = true
	corner(b, 8)
	local p = Instance.new("UIPadding")
	p.PaddingLeft = UDim.new(0, 4)
	p.PaddingRight = UDim.new(0, 4)
	p.PaddingTop = UDim.new(0, 3)
	p.PaddingBottom = UDim.new(0, 3)
	p.Parent = b
	b.Parent = parent
	b.Activated:Connect(cb)
	return b
end
local function sfx(id: string, vol: number?)
	if id == "" then
		return
	end
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = vol or 0.6
	s.Parent = SoundService
	s:Play()
	s.Ended:Connect(function()
		s:Destroy()
	end)
end

-- ---------------- logo (más pequeño) y datos de arriba ----------------
do
	local Logo = require(Shared:WaitForChild("Logo"))
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.Position = UDim2.new(0, 6, 0, 4)
	holder.Size = UDim2.new(0, 92, 0, 74)
	holder.Parent = gui
	Logo.draw(holder, 1, "ISLAS · PLAYA · CIUDAD")
end
local money = label(gui, "$100", UDim2.new(1, -142, 0, 6), UDim2.new(0, 132, 0, 34), nil, Color3.fromRGB(120, 255, 160))
local clock = label(gui, "12:00", UDim2.new(1, -142, 0, 44), UDim2.new(0, 132, 0, 26))
local stars = label(gui, "", UDim2.new(1, -142, 0, 74), UDim2.new(0, 132, 0, 26), nil, Color3.fromRGB(255, 214, 40))
local job = label(gui, "🙂 Ciudadanos", UDim2.new(1, -182, 0, 104), UDim2.new(0, 172, 0, 24))
local permit = label(gui, "🪪 Sin permiso", UDim2.new(1, -182, 0, 132), UDim2.new(0, 172, 0, 24))
local jail = label(gui, "", UDim2.new(0.5, -160, 0, 120), UDim2.new(0, 320, 0, 40), RED)
jail.Visible = false
local mission = label(gui, "", UDim2.new(0.5, -220, 0, 6), UDim2.new(0, 440, 0, 30))
mission.Visible = false
local arrow = label(gui, "⬆", UDim2.new(0.5, -22, 0, 40), UDim2.new(0, 44, 0, 44), Color3.fromRGB(255, 200, 0), Color3.fromRGB(20, 20, 20))
arrow.Visible = false

-- avisos (Notify) apilados
local toasts = Instance.new("Frame")
toasts.BackgroundTransparency = 1
toasts.Position = UDim2.new(0.5, -240, 1, -250)
toasts.Size = UDim2.new(0, 480, 0, 150)
toasts.Parent = gui
local tl = Instance.new("UIListLayout")
tl.VerticalAlignment = Enum.VerticalAlignment.Bottom
tl.Padding = UDim.new(0, 4)
tl.Parent = toasts
local function toast(text: string)
	local t = label(toasts, text, UDim2.new(), UDim2.new(1, 0, 0, 34))
	t.TextWrapped = true
	sfx(Config.SOUNDS.beep, 0.25)
	task.delay(6, function()
		t:Destroy()
	end)
	local n = #toasts:GetChildren() - 1
	if n > 4 then
		for _, c in toasts:GetChildren() do
			if c:IsA("TextLabel") then
				c:Destroy()
				break
			end
		end
	end
end
(RS:WaitForChild("Notify") :: RemoteEvent).OnClientEvent:Connect(function(text: string)
	toast(text)
end)

-- dinero, estrellas, trabajo y permiso
task.spawn(function()
	local ls = plr:WaitForChild("leaderstats")
	local m = ls:WaitForChild("Dinero") :: IntValue
	local st = ls:WaitForChild("Estrellas") :: IntValue
	local function upd()
		money.Text = if m.Value < 0 then "DEUDA −$" .. -m.Value else "$" .. m.Value
		money.TextColor3 = if m.Value < 0 then Color3.fromRGB(255, 90, 90) else Color3.fromRGB(120, 230, 140)
		stars.Text = if st.Value > 0 then string.rep("★", st.Value) .. " BUSCADO" else ""
		stars.Visible = st.Value > 0
	end
	m.Changed:Connect(upd)
	st.Changed:Connect(upd)
	upd()
end)

-- ---------------- música de fondo (original de Bahía Sol) ----------------
if Config.SOUNDS.theme ~= "" then
	local theme = Instance.new("Sound")
	theme.Name = "MusicaBahiaSol"
	theme.SoundId = Config.SOUNDS.theme
	theme.Looped = true
	theme.Volume = 0.18
	theme.Parent = SoundService
	theme:Play()
end

-- ---------------- megafonía del tren ----------------
local ann = label(gui, "", UDim2.new(0.5, -300, 0, 84), UDim2.new(0, 600, 0, 60))
ann.Visible = false
ann.TextWrapped = true
local annT = 0
local annEv = RS:WaitForChild("Announce") :: RemoteEvent
annEv.OnClientEvent:Connect(function(kind: string, st: string, line: string, track: number, pos: Vector3)
	local ch = plr.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
	-- solo si vas en ese tren o estás en su andén (fuera de los trenes no sale nada)
	if not hrp then
		return
	end
	local dp = hrp.Position - pos
	if Vector3.new(dp.X, 0, dp.Z).Magnitude > 75 or math.abs(dp.Y) > 12 then
		return
	end
	sfx(Config.PA.timbre_megafonia or Config.SOUNDS.chime, 0.7)
	-- voz grabada de la estación (si has subido los audios y puesto sus ids en Config.PA)
	local slug = string.lower(st)
	for a, b in pairs({ ["á"] = "a", ["é"] = "e", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["ñ"] = "n", ["Á"] = "a", ["É"] = "e" }) do
		slug = string.gsub(slug, a, b)
	end
	slug = string.gsub(string.gsub(slug, "[^%w]+", "_"), "^_+", "")
	local key = (if string.sub(line, 1, 1) == "M" then "metro_" else "tren_") .. (if kind == "arrive" then "llegada_" else "salida_") .. slug
	local voice = Config.PA[key]
	if voice then
		task.delay(1.6, function()
			sfx(voice, 1)
		end)
	end
	if kind == "arrive" then
		ann.Text = "📢 " .. line .. " · Vía " .. track .. " · Estación " .. st .. ". Bienvenidos.  🇬🇧 Station " .. st .. ". Welcome."
	else
		ann.Text = "📢 Atención: cierre de puertas. Próxima estación: " .. st .. ".  🇬🇧 Doors closing. Next station: " .. st .. "."
	end
	ann.Visible = true
	annT = 7
end)

-- ---------------- cuadro de mandos del vehículo ----------------
local veh = RS:WaitForChild("VehAction") :: RemoteEvent
local dash = Instance.new("Frame")
dash.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
dash.BackgroundTransparency = 0.15
dash.Position = UDim2.new(0.5, -230, 1, -158)
dash.Size = UDim2.new(0, 460, 0, 96)
dash.Visible = false
dash.Parent = gui
-- cuadro de mandos compacto (70 %) y se puede ocultar con la tecla N
local dashScale = Instance.new("UIScale")
dashScale.Scale = 0.7
dashScale.Parent = dash
dash.AnchorPoint = Vector2.new(0.5, 1)
dash.Position = UDim2.new(0.5, 0, 1, -8)
local dashHidden = false
corner(dash, 14)
local spd = label(dash, "0", UDim2.new(0.5, -55, 0, 6), UDim2.new(0, 110, 0, 46), Color3.fromRGB(12, 14, 20))
local kmh = label(dash, "km/h", UDim2.new(0.5, -30, 0, 50), UDim2.new(0, 60, 0, 16), Color3.fromRGB(12, 14, 20), Color3.fromRGB(180, 180, 190))
local _ = kmh
local limitL = label(dash, "50", UDim2.new(0, 8, 0, 8), UDim2.new(0, 48, 0, 48), WHITE, Color3.fromRGB(20, 20, 20))
corner(limitL, 24)
do
	local s = Instance.new("UIStroke")
	s.Color = RED
	s.Thickness = 5
	s.Parent = limitL
end
local roadL = label(dash, "Ciudad", UDim2.new(0, 4, 0, 62), UDim2.new(0, 80, 0, 18), Color3.fromRGB(12, 14, 20), Color3.fromRGB(180, 200, 255))
local indL = label(dash, "◀", UDim2.new(0.5, -110, 0, 10), UDim2.new(0, 40, 0, 36), Color3.fromRGB(12, 14, 20), Color3.fromRGB(60, 60, 60))
local indR = label(dash, "▶", UDim2.new(0.5, 70, 0, 10), UDim2.new(0, 40, 0, 36), Color3.fromRGB(12, 14, 20), Color3.fromRGB(60, 60, 60))
local lightL = label(dash, "💡 Apagadas", UDim2.new(1, -128, 0, 6), UDim2.new(0, 122, 0, 20), Color3.fromRGB(12, 14, 20))
local beltL = label(dash, "🪢 Cinturón (B)", UDim2.new(1, -128, 0, 28), UDim2.new(0, 122, 0, 20), Color3.fromRGB(12, 14, 20), RED)
local cruiseL = label(dash, "", UDim2.new(1, -128, 0, 50), UDim2.new(0, 122, 0, 20), Color3.fromRGB(12, 14, 20), Color3.fromRGB(120, 220, 255))
local adasL = label(dash, "", UDim2.new(0, 90, 1, -22), UDim2.new(1, -100, 0, 18), Color3.fromRGB(12, 14, 20), Color3.fromRGB(110, 230, 140))
local warnL = label(gui, "", UDim2.new(0.5, -150, 1, -200), UDim2.new(0, 300, 0, 36), Color3.fromRGB(255, 170, 0), Color3.fromRGB(20, 20, 20))
warnL.Visible = false
local bsmL = label(gui, "◤ Ángulo muerto", UDim2.new(0, 10, 0.5, -20), UDim2.new(0, 160, 0, 34), Color3.fromRGB(255, 120, 0))
local bsmR = label(gui, "Ángulo muerto ◥", UDim2.new(1, -170, 0.5, -20), UDim2.new(0, 160, 0, 34), Color3.fromRGB(255, 120, 0))
bsmL.Visible, bsmR.Visible = false, false
-- botones táctiles del coche (móvil y ratón)
local vbtn = Instance.new("Frame")
vbtn.BackgroundTransparency = 1
vbtn.Position = UDim2.new(1, -236, 0.5, 30)
vbtn.Size = UDim2.new(0, 226, 0, 160)
vbtn.Visible = false
vbtn.Parent = gui
local vgrid = Instance.new("UIGridLayout")
vgrid.CellSize = UDim2.new(0, 52, 0, 46)
vgrid.CellPadding = UDim2.new(0, 4, 0, 4)
vgrid.Parent = vbtn
local heliOn = false
for _, d in { { "◀", "indL" }, { "⚠", "hazard" }, { "▶", "indR" }, { "💡", "light" }, { "🪢", "belt" }, { "📯", "horn" }, { "🚨", "siren" }, { "⏩", "cruise" }, { "🤖", "auto" }, { "⬆", "up" }, { "⬇", "down" } } do
	local b = button(vbtn, d[1], UDim2.new(), UDim2.new(), DARK, function()
		if d[2] == "up" then
			veh:FireServer("alt", 1)
			task.delay(0.6, function()
				veh:FireServer("alt", 0)
			end)
		elseif d[2] == "down" then
			veh:FireServer("alt", -1)
			task.delay(0.6, function()
				veh:FireServer("alt", 0)
			end)
		else
			veh:FireServer(d[2])
		end
	end)
	b.BackgroundTransparency = 0.25
end

-- ---------------- cámara libre ----------------
local camModes = { "3ª persona", "1ª persona", "Lejana" }
local camI = 1
local function applyCam()
	if camI == 2 then
		plr.CameraMode = Enum.CameraMode.LockFirstPerson
	else
		plr.CameraMode = Enum.CameraMode.Classic
		plr.CameraMinZoomDistance = if camI == 3 then 40 else 0.5
		plr.CameraMaxZoomDistance = 160
	end
	toast("🎥 Cámara: " .. camModes[camI] .. " (gírala con el botón derecho del ratón o arrastrando; zoom con la rueda)")
end
plr.CameraMaxZoomDistance = 160

-- ---------------- teléfono ----------------
local openCounter: (any, any) -> () = function() end
local openSlides: (any) -> () = function() end
local openReview: (any, any, any) -> () = function() end
local openCams: () -> () = function() end
local phoneEv = RS:WaitForChild("Phone") :: RemoteEvent
local phone = Instance.new("Frame")
phone.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
phone.Position = UDim2.new(1, -300, 1, -470)
phone.Size = UDim2.new(0, 260, 0, 420)
phone.Visible = false
phone.Parent = gui
corner(phone, 22)
local screen = Instance.new("Frame")
screen.BackgroundColor3 = Color3.fromRGB(240, 244, 250)
screen.Position = UDim2.new(0, 10, 0, 34)
screen.Size = UDim2.new(1, -20, 1, -90)
screen.ClipsDescendants = true
screen.Parent = phone
corner(screen, 12)
local pTitle = label(phone, "📱 Bahía Phone", UDim2.new(0, 10, 0, 4), UDim2.new(1, -20, 0, 26), Color3.fromRGB(18, 18, 24))
local tabs = Instance.new("Frame")
tabs.BackgroundTransparency = 1
tabs.Position = UDim2.new(0, 10, 1, -52)
tabs.Size = UDim2.new(1, -20, 0, 44)
tabs.Parent = phone
local tg = Instance.new("UIGridLayout")
tg.CellSize = UDim2.new(1 / 7, -4, 1, 0)
tg.CellPadding = UDim2.new(0, 4, 0, 0)
tg.Parent = tabs
local function clearScreen()
	for _, c in screen:GetChildren() do
		if not c:IsA("UICorner") then
			c:Destroy()
		end
	end
end
local function list(parent: Instance): ScrollingFrame
	local sf = Instance.new("ScrollingFrame")
	sf.BackgroundTransparency = 1
	sf.Size = UDim2.new(1, 0, 1, 0)
	sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sf.CanvasSize = UDim2.new()
	sf.ScrollBarThickness = 6
	sf.Parent = parent
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 4)
	l.Parent = sf
	local p = Instance.new("UIPadding")
	p.PaddingLeft, p.PaddingRight, p.PaddingTop = UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 6)
	p.Parent = sf
	return sf
end
local inbox = {} :: { string }
local photos = {} :: { ViewportFrame }
local msgTo = ""
local radioOn = false
local radioSound: Sound? = nil
local function where(): string
	local ch = plr.Character
	if not ch then
		return "Bahía Sol"
	end
	local p = ch:GetPivot().Position
	if math.abs(p.X) < 380 and math.abs(p.Z) < 380 then
		return "Centro de Bahía Sol"
	end
	local best, bn = 1e9, "Bahía Sol"
	for _, I in Config.ISLANDS do
		local a = math.rad(I.angle)
		local c = Vector3.new(math.cos(a) * I.dist, 0, math.sin(a) * I.dist)
		local d = (Vector3.new(p.X, 0, p.Z) - c).Magnitude
		if d < best then
			best, bn = d, I.name
		end
	end
	if (Vector3.new(p.X, 0, p.Z) - Config.CAMPO.center).Magnitude < Config.CAMPO.r then
		return "El Campo"
	end
	return if best < 500 then bn else "Costa de Bahía Sol"
end
local function hhmm(): string
	local t = Lighting.ClockTime
	return string.format("%02d:%02d", math.floor(t), math.floor((t % 1) * 60))
end
local showApp: (string) -> ()
local function takePhoto()
	local cam = workspace.CurrentCamera
	local vf = Instance.new("ViewportFrame")
	vf.BackgroundColor3 = Color3.fromRGB(150, 200, 240)
	vf.Size = UDim2.new(1, 0, 0, 150)
	vf.Ambient = Color3.fromRGB(200, 200, 200)
	vf.LightColor = Color3.new(1, 1, 1)
	local vc = Instance.new("Camera")
	vc.CFrame = cam.CFrame
	vc.FieldOfView = cam.FieldOfView
	vc.Parent = vf
	vf.CurrentCamera = vc
	local n = 0
	local origin = cam.CFrame.Position
	for _, d in workspace:GetDescendants() do
		if n > 600 then
			break
		end
		if d:IsA("BasePart") and d.Transparency < 1 and (d.Position - origin).Magnitude < 160 and (d.Position - origin):Dot(cam.CFrame.LookVector) > 0 then
			local ok, c = pcall(function()
				return d:Clone()
			end)
			if ok and c then
				for _, k in c:GetChildren() do
					if not k:IsA("SpecialMesh") then
						k:Destroy()
					end
				end
				c.Anchored = true
				c.CFrame = d.CFrame
				c.Parent = vf
				n += 1
			end
		end
	end
	local cap = Instance.new("TextLabel")
	cap.BackgroundTransparency = 0.4
	cap.BackgroundColor3 = Color3.new(0, 0, 0)
	cap.TextColor3 = WHITE
	cap.Font = Enum.Font.GothamBold
	cap.TextScaled = true
	cap.Size = UDim2.new(1, 0, 0, 18)
	cap.Position = UDim2.new(0, 0, 1, -18)
	cap.Text = "📍 " .. where() .. " · " .. hhmm()
	cap.Parent = vf
	table.insert(photos, 1, vf)
	if #photos > 6 then
		table.remove(photos):Destroy()
	end
	sfx("rbxasset://sounds/clickfast.wav", 1)
	toast("📸 ¡Foto hecha! 📍 " .. where())
	showApp("cam")
end
showApp = function(app: string)
	clearScreen()
	if app == "112" then
		pTitle.Text = "🆘 Emergencias 112"
		local sf = list(screen)
		for _, k in { { "👮 Policía", "policia" }, { "🚒 Bomberos", "bomberos" }, { "🚑 Ambulancia", "ambulancia" } } do
			button(sf, k[1], UDim2.new(), UDim2.new(1, 0, 0, 56), RED, function()
				phoneEv:FireServer("112", k[2])
			end)
		end
	elseif app == "msg" then
		pTitle.Text = "💬 Mensajes"
		local sf = list(screen)
		local to = label(sf, if msgTo == "" then "Elige a quién escribir:" else "Para: " .. msgTo, UDim2.new(), UDim2.new(1, 0, 0, 24), Color3.fromRGB(220, 226, 236), Color3.fromRGB(20, 20, 30))
		local _ = to
		for _, p in Players:GetPlayers() do
			if p ~= plr then
				button(sf, p.DisplayName, UDim2.new(), UDim2.new(1, 0, 0, 28), Color3.fromRGB(31, 95, 191), function()
					msgTo = p.Name
					showApp("msg")
				end)
			end
		end
		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, 0, 0, 40)
		box.PlaceholderText = "Escribe tu mensaje…"
		box.Text = ""
		box.ClearTextOnFocus = false
		box.TextWrapped = true
		box.Font = Enum.Font.Gotham
		box.TextSize = 15
		box.Parent = sf
		button(sf, "Enviar ✉️", UDim2.new(), UDim2.new(1, 0, 0, 30), Color3.fromRGB(42, 157, 85), function()
			if msgTo ~= "" and box.Text ~= "" then
				phoneEv:FireServer("msg", msgTo, box.Text)
				box.Text = ""
			end
		end)
		for _, m in inbox do
			local l = label(sf, m, UDim2.new(), UDim2.new(1, 0, 0, 40), Color3.fromRGB(255, 255, 255), Color3.fromRGB(20, 20, 30))
			l.TextWrapped = true
		end
	elseif app == "cam" then
		pTitle.Text = "📷 Cámara"
		local sf = list(screen)
		button(sf, "📸 Hacer foto", UDim2.new(), UDim2.new(1, 0, 0, 40), RED, takePhoto)
		for _, vf in photos do
			vf.Parent = sf
		end
	elseif app == "radio" then
		pTitle.Text = "📻 Radio Bahía Sol"
		local sf = list(screen)
		button(sf, if radioOn then "⏹ Apagar la radio" else "▶ Encender la radio", UDim2.new(), UDim2.new(1, 0, 0, 40), Color3.fromRGB(230, 93, 4), function()
			radioOn = not radioOn
			if radioOn and Config.SOUNDS.music ~= "" then
				local s = Instance.new("Sound")
				s.SoundId = Config.SOUNDS.music
				s.Looped = true
				s.Volume = 0.4
				s.Parent = SoundService
				s:Play()
				radioSound = s
			elseif radioSound then
				radioSound:Destroy()
				radioSound = nil
			end
			showApp("radio")
		end)
		local n = label(sf, "🎙️ " .. ((RS:FindFirstChild("News") :: StringValue?) and (RS :: any).News.Value or ""), UDim2.new(), UDim2.new(1, 0, 0, 120), Color3.fromRGB(30, 30, 40))
		n.TextWrapped = true
	elseif app == "dgt" then
		pTitle.Text = "🪪 Mi DGT"
		local sf = list(screen)
		local perm = plr:GetAttribute("Permisos")
		local pts = plr:GetAttribute("Licencia")
		local info = "Titular: " .. plr.DisplayName .. "\nNº de expediente: " .. string.format("%08d", plr.UserId % 100000000)
			.. "\nPermisos: " .. (if typeof(perm) == "string" and perm ~= "" then perm else "ninguno")
			.. "\nPuntos: " .. tostring(pts or 12) .. (if plr:GetAttribute("Novel") then " (novel)" else "")
			.. "\nTeórico: " .. (if plr:GetAttribute("Teorico") then "APROBADO ✅" else "pendiente")
		local c = plr:GetAttribute("Cita")
		if typeof(c) == "number" then
			info ..= string.format("\n📅 Convocatoria: %02d:%02d (%s)", math.floor(c), math.floor((c % 1) * 60), tostring(plr:GetAttribute("CitaCls") or "B"))
		end
		local l1 = label(sf, info, UDim2.new(), UDim2.new(1, 0, 0, 130), Color3.fromRGB(16, 60, 130))
		l1.TextWrapped = true
		label(sf, "📋 Resultados de exámenes", UDim2.new(), UDim2.new(1, 0, 0, 24), Color3.fromRGB(40, 40, 52))
		local h = plr:GetAttribute("DGTHist")
		if typeof(h) == "string" and h ~= "" then
			for _, line in string.split(h, "|") do
				local r = label(sf, line, UDim2.new(), UDim2.new(1, 0, 0, 40), if string.find(line, "NO APTO") then Color3.fromRGB(160, 30, 40) else Color3.fromRGB(30, 120, 60))
				r.TextWrapped = true
			end
		else
			label(sf, "Aún no tienes resultados", UDim2.new(), UDim2.new(1, 0, 0, 30), Color3.fromRGB(90, 90, 100))
		end
	elseif app == "biz" then
		pTitle.Text = "🏪 Empresas de Bahía Sol"
		local sf = list(screen)
		local bf = RS:FindFirstChild("Empresas")
		local any = false
		if bf then
			for _, v in bf:GetChildren() do
				if v:IsA("StringValue") then
					any = true
					local r = label(sf, v.Value, UDim2.new(), UDim2.new(1, 0, 0, 74), Color3.fromRGB(40, 30, 70))
					r.TextWrapped = true
				end
			end
		end
		if not any then
			label(sf, "Todavía no hay empresas. ¡Compra un local en la Galería Comercial y crea la tuya!", UDim2.new(), UDim2.new(1, 0, 0, 80), Color3.fromRGB(90, 90, 100)).TextWrapped = true
		end
		local tx = plr:GetAttribute("TaxiLog")
		if typeof(tx) == "string" and tx ~= "" then
			label(sf, "🚕 Mi coche taxi", UDim2.new(), UDim2.new(1, 0, 0, 24), Color3.fromRGB(200, 160, 0))
			for _, line in string.split(tx, "|") do
				label(sf, line, UDim2.new(), UDim2.new(1, 0, 0, 30), Color3.fromRGB(60, 50, 20)).TextWrapped = true
			end
		end
	elseif app == "tv" then
		pTitle.Text = "📺 TV Bahía Sol en directo"
		local sf = list(screen)
		button(sf, "📹 Ver las cámaras en directo", UDim2.new(), UDim2.new(1, 0, 0, 40), Color3.fromRGB(200, 16, 46), function()
			phone.Visible = false
			phoneEv:FireServer("open", false)
			openCams()
		end)
		local n = label(sf, "🔴 EN DIRECTO · " .. hhmm() .. "\n" .. ((RS:FindFirstChild("News") :: StringValue?) and (RS :: any).News.Value or ""), UDim2.new(), UDim2.new(1, 0, 0, 180), Color3.fromRGB(10, 14, 30))
		n.TextWrapped = true
	end
end
for _, t in { { "🆘", "112" }, { "💬", "msg" }, { "📷", "cam" }, { "📻", "radio" }, { "📺", "tv" }, { "🪪", "dgt" }, { "🏪", "biz" } } do
	button(tabs, t[1], UDim2.new(), UDim2.new(), Color3.fromRGB(40, 40, 52), function()
		showApp(t[2])
	end)
end
local examOpen = function(): boolean
	return false
end
local function togglePhone()
	if examOpen() or plr:GetAttribute("MovilApagado") then
		toast("📵 Tu móvil está apagado en la mochila hasta que termines el examen")
		return
	end
	phone.Visible = not phone.Visible
	phoneEv:FireServer("open", phone.Visible)
	if phone.Visible then
		showApp("112")
	end
end
phoneEv.OnClientEvent:Connect(function(kind: string, who: string, text: string)
	if kind == "msg" then
		table.insert(inbox, 1, "📩 " .. who .. ": " .. text)
		toast("📩 Mensaje de " .. who .. ": " .. text)
	else
		table.insert(inbox, 1, "✉️ Tú a " .. who .. ": " .. text)
	end
	if #inbox > 12 then
		table.remove(inbox)
	end
end)
local news = RS:WaitForChild("News") :: StringValue
news.Changed:Connect(function()
	if radioOn then
		toast("📻 " .. news.Value)
	end
end)

-- ---------------- menú ----------------
local shopEv = RS:WaitForChild("Shop") :: RemoteEvent
local travelEv = RS:WaitForChild("Travel") :: RemoteEvent
local state: any = { cars = {}, jobs = {}, char = 0 }
local menu = Instance.new("Frame")
menu.BackgroundColor3 = Color3.fromRGB(20, 16, 34)
menu.BackgroundTransparency = 0.05
menu.Position = UDim2.new(0.5, -360, 0.5, -240)
menu.Size = UDim2.new(0, 720, 0, 480)
menu.Visible = false
menu.Parent = gui
corner(menu, 16)
local mTitle = label(menu, "☰ Menú de Bahía Sol", UDim2.new(0, 10, 0, 8), UDim2.new(1, -60, 0, 32), Color3.fromRGB(20, 16, 34))
button(menu, "✕", UDim2.new(1, -44, 0, 8), UDim2.new(0, 34, 0, 32), RED, function()
	menu.Visible = false
end)
local mTabs = Instance.new("Frame")
mTabs.BackgroundTransparency = 1
mTabs.Position = UDim2.new(0, 10, 0, 46)
mTabs.Size = UDim2.new(1, -20, 0, 36)
mTabs.Parent = menu
local mtl = Instance.new("UIGridLayout")
mtl.CellSize = UDim2.new(1 / 8, -4, 1, 0)
mtl.CellPadding = UDim2.new(0, 4, 0, 0)
mtl.Parent = mTabs
local body = Instance.new("Frame")
body.BackgroundTransparency = 1
body.Position = UDim2.new(0, 10, 0, 88)
body.Size = UDim2.new(1, -20, 1, -98)
body.Parent = menu
local paint = 1
local showTab: (string) -> ()
local function grid(cell: UDim2): ScrollingFrame
	for _, c in body:GetChildren() do
		c:Destroy()
	end
	local sf = Instance.new("ScrollingFrame")
	sf.BackgroundTransparency = 1
	sf.Size = UDim2.new(1, 0, 1, 0)
	sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sf.CanvasSize = UDim2.new()
	sf.ScrollBarThickness = 6
	sf.Parent = body
	local g = Instance.new("UIGridLayout")
	g.CellSize = cell
	g.CellPadding = UDim2.new(0, 6, 0, 6)
	g.SortOrder = Enum.SortOrder.LayoutOrder
	g.Parent = sf
	return sf
end
showTab = function(tab: string)
	if tab == "viajar" then
		mTitle.Text = "🗺️ Viajar (viaje rápido)"
		local sf = grid(UDim2.new(0.25, -6, 0, 44))
		local tlv = RS:FindFirstChild("TravelList") :: StringValue?
		if tlv then
			for _, n in string.split(tlv.Value, "|") do
				button(sf, n, UDim2.new(), UDim2.new(), Color3.fromRGB(31, 95, 191), function()
					travelEv:FireServer(n)
					menu.Visible = false
				end)
			end
		end
	elseif tab == "trabajos" then
		mTitle.Text = "💼 Trabajos y profesiones"
		local sf = grid(UDim2.new(0.5, -6, 0, 52))
		for _, j in state.jobs do
			local txt = j.icon .. " " .. j.key .. "  ·  $" .. j.pay .. "/min\n"
			local col = Color3.fromRGB(42, 157, 85)
			if j.owned then
				txt ..= if plr.Team and plr.Team.Name and j.key == "CIUDADANO" then "Dejar el trabajo" else "▶ Trabajar"
			elseif j.tier == "money" then
				txt ..= "Comprar por $" .. j.price
				col = Color3.fromRGB(230, 140, 0)
			else
				txt ..= (if j.trialLeft == -1 then "🎁 Prueba gratis 10 min · " elseif j.trialLeft > 0 then "⏱️ Prueba: " .. math.ceil(j.trialLeft / 60) .. " min · " else "") .. "💎 " .. j.robux .. " Robux"
				col = Color3.fromRGB(120, 60, 200)
			end
			local b = button(sf, txt, UDim2.new(), UDim2.new(), col, function()
				if j.owned or (j.tier == "robux" and j.trialLeft ~= 0) then
					shopEv:FireServer("job", j.key)
				else
					shopEv:FireServer("buyJob", j.key)
				end
				task.delay(0.5, function()
					shopEv:FireServer("refresh")
				end)
			end)
			b.TextWrapped = true
		end
		for i, p in Config.ROBUX_MONEY do
			button(sf, "💎 " .. p.robux .. " Robux → $" .. p.money, UDim2.new(), UDim2.new(), Color3.fromRGB(0, 140, 200), function()
				shopEv:FireServer("buyMoney", i)
			end)
		end
	elseif tab == "coches" then
		mTitle.Text = "🚗 Concesionario y mi garaje · diseña tu coche"
		local sf = grid(UDim2.new(1 / 3, -6, 0, 52))
		for i, p in Config.PAINTS do
			local b = button(sf, (if i == paint then "✔ " else "") .. p[1], UDim2.new(), UDim2.new(), Color3.fromRGB(p[2], p[3], p[4]), function()
				paint = i
				showTab("coches")
			end)
			b.TextStrokeTransparency = 0.3
		end
		for _, c in Config.CAR_MODELS do
			local have = state.cars[c.key] == true
			button(sf, c.name .. " · " .. c.max .. " km/h\n" .. (if have then "▶ Sacar mi coche" else "Comprar $" .. c.price), UDim2.new(), UDim2.new(), if have then Color3.fromRGB(42, 157, 85) else Color3.fromRGB(230, 140, 0), function()
				if have then
					shopEv:FireServer("spawnCar", c.key, paint)
					menu.Visible = false
				else
					shopEv:FireServer("buyCar", c.key)
				end
			end)
		end
	elseif tab == "personajes" then
		mTitle.Text = "🎭 Elige tu personaje"
		local sf = grid(UDim2.new(0.25, -6, 0, 60))
		button(sf, (if state.char == 0 then "✔ " else "") .. "🙂 Mi propio avatar", UDim2.new(), UDim2.new(), Color3.fromRGB(42, 157, 85), function()
			shopEv:FireServer("char", 0)
		end)
		for i, c in Config.CHARACTERS do
			local b = button(sf, (if state.char == i then "✔ " else "") .. c.name, UDim2.new(), UDim2.new(), Color3.fromRGB(c.shirt[1], c.shirt[2], c.shirt[3]), function()
				shopEv:FireServer("char", i)
			end)
			b.TextStrokeTransparency = 0.2
			b.TextWrapped = true
		end
	elseif tab == "ajustes" then
		mTitle.Text = "⚙️ Ajustes"
		local sf = grid(UDim2.new(1 / 3, -6, 0, 48))
		button(sf, "🔊 Sonido: " .. (if SoundService.AmbientReverb then "sí" else "sí"), UDim2.new(), UDim2.new(), DARK, function()
			local v = if SoundService.Volume ~= nil then SoundService.Volume else 1
			SoundService.Volume = if v > 0.1 then 0 else 1
			toast(if SoundService.Volume == 0 then "🔇 Sonido apagado" else "🔊 Sonido encendido")
		end)
		for i, m in camModes do
			button(sf, "🎥 " .. m, UDim2.new(), UDim2.new(), DARK, function()
				camI = i
				applyCam()
			end)
		end
		for _, a in { { "ISA", "Limitador de velocidad (ISA)" }, { "LKA", "Mantener carril (LKA)" }, { "ACC", "Crucero adaptativo (ACC)" }, { "PARK", "Sensores de aparcamiento" } } do
			button(sf, "🚗 " .. a[2] .. " on/off", UDim2.new(), UDim2.new(), Color3.fromRGB(31, 95, 191), function()
				veh:FireServer("adas", a[1])
			end)
		end
	elseif tab == "casa" then
		mTitle.Text = "🏠 Mi casa"
		local houseEv = RS:WaitForChild("House") :: RemoteEvent
		local sf = grid(UDim2.new(1 / 3, -6, 0, 48))
		local hi = state.house or {}
		if hi.has then
			button(sf, "🚪 Ir a mi casa", UDim2.new(), UDim2.new(), Color3.fromRGB(42, 157, 85), function()
				houseEv:FireServer("go")
				menu.Visible = false
			end)
			button(sf, if hi.open then "🔒 Cerrar a visitas" else "🔓 Abrir a visitas", UDim2.new(), UDim2.new(), Color3.fromRGB(31, 95, 191), function()
				houseEv:FireServer("open")
			end)
			button(sf, "🏷️ Vender ($" .. math.floor(Config.HOUSE_PRICE / 2) .. ")", UDim2.new(), UDim2.new(), RED, function()
				houseEv:FireServer("sell")
			end)
			for _, p in Players:GetPlayers() do
				if p ~= plr then
					button(sf, "🎁 Regalar a " .. p.DisplayName, UDim2.new(), UDim2.new(), Color3.fromRGB(150, 60, 160), function()
						houseEv:FireServer("give", p.Name)
					end)
				end
			end
		else
			local l = label(sf, "Aún no tienes casa. Ve a cualquier edificio de la ciudad y pulsa U en el telefonillo para comprar un piso ($" .. Config.HOUSE_PRICE .. ")", UDim2.new(), UDim2.new(), Color3.fromRGB(30, 26, 50))
			l.TextWrapped = true
		end
		for _, n in hi.visits or {} do
			button(sf, "🏡 Visitar a " .. n, UDim2.new(), UDim2.new(), Color3.fromRGB(230, 140, 0), function()
				houseEv:FireServer("visit", n)
				menu.Visible = false
			end)
		end
	elseif tab == "super" then
		mTitle.Text = "🛒 Supermercado y mochila"
		local houseEv = RS:WaitForChild("House") :: RemoteEvent
		local sf = grid(UDim2.new(0.25, -6, 0, 48))
		for i, it in Config.SUPER do
			button(sf, it[1] .. " · $" .. it[2], UDim2.new(), UDim2.new(), if it[3] then Color3.fromRGB(150, 60, 160) else Color3.fromRGB(42, 157, 85), function()
				houseEv:FireServer("buy", i)
			end)
		end
		for name, n in state.inv or {} do
			button(sf, "🎒 " .. name .. " ×" .. n .. " (usar)", UDim2.new(), UDim2.new(), Color3.fromRGB(60, 64, 80), function()
				houseEv:FireServer("use", name)
			end)
		end
	elseif tab == "ayuda" then
		mTitle.Text = "❓ Cómo se juega"
		for _, c in body:GetChildren() do
			c:Destroy()
		end
		local t = label(body, "", UDim2.new(), UDim2.new(1, 0, 1, 0), Color3.fromRGB(30, 26, 50))
		t.TextScaled = false
		t.TextSize = 15
		t.TextWrapped = true
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextYAlignment = Enum.TextYAlignment.Top
		t.Text = "• Andar: W A S D · saltar: Espacio · cámara: botón derecho + ratón, rueda para el zoom, V cambia 1ª/3ª persona.\n"
			.. "• Vehículos: E para subir. W acelera, S frena, A/D giran, Espacio para bajar.\n"
			.. "• Luces L (posición → cruce → carretera) · intermitentes Q / E · warning Z · cinturón B · claxon G · sirena F · crucero C · helicóptero R sube / T baja.\n"
			.. "• Para conducir necesitas el permiso (B coche, A moto, C camión, D autobús): pide cita en la Jefatura de Tráfico, aprueba el teórico (30 preguntas) y el práctico.\n"
			.. "• Normas: respeta los límites (señal redonda), semáforos, cinturón, distancia de seguridad, nada de móvil conduciendo. Las multas quitan dinero y puntos.\n"
			.. "• Pasajero: J · maletero: K · comprar piso: U en el telefonillo · la policía hace la prueba de alcoholemia con Y. Si bebes, no conduzcas.\n"
			.. "• P abre el teléfono (112, mensajes, fotos, radio y tele) · M abre este menú · H ayuda."
	end
end
for _, t in { { "🗺️ Viajar", "viajar" }, { "💼 Trabajos", "trabajos" }, { "🚗 Coches", "coches" }, { "🎭 Personajes", "personajes" }, { "🏠 Casa", "casa" }, { "🛒 Súper", "super" }, { "⚙️ Ajustes", "ajustes" }, { "❓ Ayuda", "ayuda" } } do
	button(mTabs, t[1], UDim2.new(), UDim2.new(), Color3.fromRGB(50, 40, 80), function()
		shopEv:FireServer("refresh")
		showTab(t[2])
	end)
end
local function openMenu(tab: string)
	menu.Visible = true
	shopEv:FireServer("refresh")
	showTab(tab)
end
shopEv.OnClientEvent:Connect(function(kind: string, a: any)
	if kind == "state" then
		state = a
		if menu.Visible then
			local t = mTitle.Text
			if string.find(t, "Trabajos") then
				showTab("trabajos")
			elseif string.find(t, "Concesionario") then
				showTab("coches")
			elseif string.find(t, "personaje") then
				showTab("personajes")
			elseif string.find(t, "Mi casa") then
				showTab("casa")
			elseif string.find(t, "Supermercado") then
				showTab("super")
			end
		end
	elseif kind == "open" then
		openMenu(if a == "coches" or a == "super" then a else "viajar")
	end
end)

-- barra de abajo: teléfono, menú, cámara y ayuda
local bar = Instance.new("Frame")
bar.BackgroundTransparency = 1
bar.Position = UDim2.new(0, 8, 1, -54)
bar.Size = UDim2.new(0, 230, 0, 46)
bar.Parent = gui
local bl = Instance.new("UIListLayout")
bl.FillDirection = Enum.FillDirection.Horizontal
bl.Padding = UDim.new(0, 6)
bl.Parent = bar
button(bar, "📱", UDim2.new(), UDim2.new(0, 50, 1, 0), DARK, togglePhone)
button(bar, "☰", UDim2.new(), UDim2.new(0, 50, 1, 0), DARK, function()
	if menu.Visible then
		menu.Visible = false
	else
		openMenu("viajar")
	end
end)
button(bar, "🎥", UDim2.new(), UDim2.new(0, 50, 1, 0), DARK, function()
	camI = camI % #camModes + 1
	applyCam()
end)
button(bar, "?", UDim2.new(), UDim2.new(0, 50, 1, 0), DARK, function()
	openMenu("ayuda")
end)

-- ---------------- edad (antes de sacarse un permiso) ----------------
local ageBox = Instance.new("Frame")
ageBox.BackgroundColor3 = Color3.fromRGB(245, 247, 252)
ageBox.Position = UDim2.new(0.5, -300, 0.5, -200)
ageBox.Size = UDim2.new(0, 600, 0, 400)
ageBox.Visible = false
ageBox.ZIndex = 30
ageBox.Parent = gui
corner(ageBox, 14)
local ageHead = label(ageBox, "JEFATURA PROVINCIAL DE TRÁFICO · Edad", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 44), Color3.fromRGB(16, 60, 130))
ageHead.ZIndex = 31
local ageTxt = label(ageBox, "⚠️ Antes de sacarte un permiso dinos tu edad (la misma que tienes en tu cuenta de Roblox).\n\n"
	.. "• Menos de 16 años: no puedes sacarte ningún permiso.\n"
	.. "• 16 o 17 años: solo el de ciclomotor (AM).\n"
	.. "• 18 o más: todos (moto, coche, camión, autobús, piloto).\n\n"
	.. "Recuerda: si mientes con tu edad, estás incumpliendo las normas. Solo se puede elegir una vez.", UDim2.new(0, 20, 0, 54), UDim2.new(1, -40, 0, 250), Color3.fromRGB(245, 247, 252), Color3.fromRGB(20, 20, 30))
ageTxt.ZIndex = 31
ageTxt.TextScaled = false
ageTxt.TextSize = 19
ageTxt.TextWrapped = true
ageTxt.TextXAlignment = Enum.TextXAlignment.Left
ageTxt.TextYAlignment = Enum.TextYAlignment.Top
for k, opt in { { "menor", "Menos de 16" }, { "16", "16 o 17 años" }, { "18", "18 o más" } } do
	local b = button(ageBox, opt[2], UDim2.new(0, 20 + (k - 1) * 190, 1, -76), UDim2.new(0, 180, 0, 56), Color3.fromRGB(31, 95, 191), function()
		RS:WaitForChild("Exam"):FireServer("age", opt[1])
		ageBox.Visible = false
	end)
	b.ZIndex = 31
end

-- ---------------- examen teórico ----------------
local examEv = RS:WaitForChild("Exam") :: RemoteEvent
local exam = Instance.new("Frame")
examOpen = function(): boolean
	return exam.Visible
end
exam.BackgroundColor3 = Color3.fromRGB(245, 247, 252)
exam.Position = UDim2.new(0.5, -380, 0.5, -255)
exam.Size = UDim2.new(0, 760, 0, 510)
exam.Visible = false
exam.Parent = gui
corner(exam, 14)
local exHead = label(exam, "", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 44), Color3.fromRGB(16, 60, 130))
-- quién examina y de qué: usuario, prueba y puesto
local exWho = label(exam, "", UDim2.new(0, 0, 0, 46), UDim2.new(1, 0, 0, 26), Color3.fromRGB(230, 236, 246), Color3.fromRGB(16, 60, 130))
-- imagen de la pregunta (señal dibujada) a la izquierda
local exImg = Instance.new("Frame")
exImg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
exImg.Position = UDim2.new(0, 16, 0, 84)
exImg.Size = UDim2.new(0, 170, 0, 170)
exImg.Parent = exam
corner(exImg, 10)
local exArt = Instance.new("Frame")
exArt.BackgroundTransparency = 1
exArt.AnchorPoint = Vector2.new(0.5, 0.5)
exArt.Position = UDim2.fromScale(0.5, 0.5)
exArt.Size = UDim2.fromScale(0.86, 0.86)
exArt.Parent = exImg
local SignArt = require(Shared:WaitForChild("SignArt"))
-- descripción de la imagen (lo que se ve, sin la respuesta)
local exCap = label(exam, "", UDim2.new(0, 16, 0, 256), UDim2.new(0, 170, 0, 0), Color3.fromRGB(235, 238, 245), Color3.fromRGB(40, 40, 60))
exCap.Visible = false
-- todas las preguntas con el mismo tamaño de letra (no se escala con el texto)
local exQ = label(exam, "", UDim2.new(0, 200, 0, 84), UDim2.new(1, -216, 0, 170), Color3.fromRGB(245, 247, 252), Color3.fromRGB(20, 20, 30))
exQ.TextScaled = false
exQ.TextSize = 22
exQ.TextWrapped = true
exQ.TextXAlignment = Enum.TextXAlignment.Left
exQ.TextYAlignment = Enum.TextYAlignment.Top
local exBtns = {} :: { TextButton }
local qs = {} :: { any }
local answers = {} :: { number }
local qi = 1
local exEnd = 0
local exStart = 0
local adminReveal: () -> boolean = function()
	return false
end
local function drawQ()
	local q = qs[qi]
	if not q then
		return
	end
	exQ.Text = "Pregunta " .. qi .. " de " .. #qs .. "\n\n" .. q[1]
	if typeof(q[4]) == "table" then
		exQ.Text ..= "\n\n🖼️ En la imagen: " .. SignArt.describe(q[4][1], q[4][2])
	end
	exArt:ClearAllChildren()
	local img = q[4]
	exImg.Visible = typeof(img) == "table"
	if typeof(img) == "table" then
		SignArt.draw(exArt, img[1], img[2])
	end
	exCap.Visible = false
	for k, b in exBtns do
		b.Text = string.char(64 + k) .. ")  " .. q[2][k]
		b.BackgroundColor3 = if answers[qi] == k then Color3.fromRGB(31, 95, 191) else Color3.fromRGB(90, 96, 110)
		if adminReveal() and q[3] == k then
			b.Text ..= "   ✔ CORRECTA"
			b.BackgroundColor3 = Color3.fromRGB(42, 157, 85)
		end
	end
end
for k = 1, 3 do
	local b = button(exam, "", UDim2.new(0, 16, 0, 266 + (k - 1) * 58), UDim2.new(1, -32, 0, 50), Color3.fromRGB(90, 96, 110), function()
		answers[qi] = k
		drawQ()
	end)
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.TextScaled = false
	b.TextSize = 18
	b.TextWrapped = true
	table.insert(exBtns, b)
end
button(exam, "◀ Anterior", UDim2.new(0, 16, 1, -52), UDim2.new(0, 140, 0, 40), Color3.fromRGB(60, 64, 80), function()
	qi = math.max(1, qi - 1)
	drawQ()
end)
button(exam, "Siguiente ▶", UDim2.new(0, 166, 1, -52), UDim2.new(0, 140, 0, 40), Color3.fromRGB(60, 64, 80), function()
	qi = math.min(#qs, qi + 1)
	drawQ()
end)
local submit = button(exam, "Entregar examen", UDim2.new(1, -236, 1, -52), UDim2.new(0, 220, 0, 40), Color3.fromRGB(42, 157, 85), function()
	local all = true
	for i = 1, #qs do
		if not answers[i] then
			all = false
		end
	end
	if not all then
		toast("⚠️ Has dejado preguntas sin responder: cuentan como fallo")
	end
	examEv:FireServer("submit", answers)
	exam.Visible = false
end)
-- se puede entregar cuando quieras; de la sala se sale a partir del minuto 10
submit.Visible = true
-- explicación de las normas antes de empezar: hasta que no lo diga la examinadora no se puede empezar
local brief = Instance.new("Frame")
brief.BackgroundColor3 = Color3.fromRGB(245, 247, 252)
brief.Position = UDim2.new(0, 0, 0, 74)
brief.Size = UDim2.new(1, 0, 1, -74)
brief.ZIndex = 20
brief.Visible = false
brief.Active = true
brief.Parent = exam
corner(brief, 14)
local briefT = label(brief, "", UDim2.new(0, 24, 0, 16), UDim2.new(1, -48, 1, -32), Color3.fromRGB(245, 247, 252), Color3.fromRGB(20, 20, 30))
briefT.ZIndex = 21
briefT.TextScaled = false
briefT.TextSize = 21
briefT.TextWrapped = true
briefT.TextXAlignment = Enum.TextXAlignment.Left
briefT.TextYAlignment = Enum.TextYAlignment.Top
local briefEnd = 0
local warned = false
-- solo el administrador ve este botón (y solo a él le manda el servidor la respuesta)
local reveal = false
local seeBtn = button(exam, "👁 Ver respuesta", UDim2.new(0, 316, 1, -52), UDim2.new(0, 112, 0, 40), Color3.fromRGB(150, 90, 20), function()
	reveal = not reveal
	drawQ()
end)
seeBtn.TextScaled = true
seeBtn.Visible = false
adminReveal = function()
	return reveal and Players.LocalPlayer:GetAttribute("Admin") == true
end
examEv.OnClientEvent:Connect(function(kind: string, a: any, b: any, c: any)
	if kind == "theory" then
		qs = a
		answers = {}
		qi = 1
		local info = if typeof(c) == "table" then c else {}
		briefEnd = os.clock() + (info.brief or 15)
		exStart = if info.practice then briefEnd - 600 else briefEnd
		exEnd = briefEnd + (b or 900)
		warned = false
		brief.Visible = true
		exWho.Text = "👤 " .. plr.Name .. "  ·  " .. (info.test or "Teórico común") .. "  ·  " .. (info.cls or "Permiso B") .. "  ·  Puesto " .. tostring(info.desk or "-")
		reveal = false
		seeBtn.Visible = Players.LocalPlayer:GetAttribute("Admin") == true
		exam.Visible = true
		menu.Visible = false
		if phone.Visible then
			phone.Visible = false
			phoneEv:FireServer("open", false)
		end
		drawQ()
	elseif kind == "age" then
		ageBox.Visible = true
	elseif kind == "result" then
		exam.Visible = false
		toast(if a then "✅ APTO en el teórico (" .. b .. " fallos)" else "❌ NO APTO (" .. b .. " fallos)")
	elseif kind == "cancel" then
		exam.Visible = false
	elseif kind == "counter" then
		openCounter(a, b)
	elseif kind == "slides" then
		openSlides(a)
	elseif kind == "practiceResult" then
		exam.Visible = false
		openReview(a, b, c)
	elseif kind == "practical" then
		toast(if a then "🪪 ¡APTO en el práctico!" else "❌ NO APTO en el práctico: " .. tostring(b))
	end
end)

-- ---------------- mostrador de la Jefatura, diapositivas, revisión del test y cámaras en directo ----------------
local function panel(title: string, w: number, h: number, col: Color3): (Frame, ScrollingFrame)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(0, w, 0, h)
	f.Position = UDim2.new(0.5, -w / 2, 0.5, -h / 2)
	f.BackgroundColor3 = Color3.fromRGB(245, 247, 252)
	f.ZIndex = 22
	f.Parent = gui
	corner(f, 14)
	label(f, title, UDim2.new(0, 10, 0, 8), UDim2.new(1, -64, 0, 36), col)
	button(f, "✕", UDim2.new(1, -48, 0, 8), UDim2.new(0, 38, 0, 36), RED, function()
		f:Destroy()
	end)
	local sf = Instance.new("ScrollingFrame")
	sf.BackgroundTransparency = 1
	sf.Position = UDim2.new(0, 10, 0, 52)
	sf.Size = UDim2.new(1, -20, 1, -62)
	sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sf.CanvasSize = UDim2.new()
	sf.ScrollBarThickness = 6
	sf.Parent = f
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 6)
	l.Parent = sf
	return f, sf
end
openCounter = function(perm: any, teorico: any)
	local f, sf = panel("🏛️ Mostrador · ¿Qué examen quieres hacer?", 520, 470, Color3.fromRGB(16, 60, 130))
	local t = label(sf, "👩‍💼 Funcionaria: «Buenos días. Elija el permiso. Le daré convocatoria para el próximo examen teórico (son cada media hora). Tiene sus permisos: " .. (if typeof(perm) == "string" and perm ~= "" then perm else "ninguno") .. (if teorico then ". Ya tiene el teórico aprobado: el práctico se hace fuera, en la autoescuela." else ".") .. "»", UDim2.new(), UDim2.new(1, -8, 0, 90), Color3.fromRGB(230, 236, 248), Color3.fromRGB(20, 20, 30))
	t.TextWrapped = true
	for _, c in { { "AM", "🛵 Ciclomotor (AM) · desde 16 años" }, { "A", "🏍️ Moto (A)" }, { "B", "🚗 Coche (B)" }, { "C", "🚚 Camión (C)" }, { "D", "🚌 Autobús (D)" }, { "P", "✈️ Piloto (P)" } } do
		button(sf, "📝 Teórico · " .. c[2], UDim2.new(), UDim2.new(1, -8, 0, 40), Color3.fromRGB(31, 95, 191), function()
			examEv:FireServer("cita", c[1])
			f:Destroy()
		end)
	end
	button(sf, "🚗 Examen práctico: pagar la tasa fuera, en los postes de la autoescuela", UDim2.new(), UDim2.new(1, -8, 0, 40), Color3.fromRGB(42, 157, 85), function()
		toast("🚗 Sal de la Jefatura: los postes azules «PERMISO …» están en la explanada, con los 5 examinadores")
		f:Destroy()
	end)
end
openSlides = function(slides: any)
	if typeof(slides) ~= "table" then
		return
	end
	local f = Instance.new("Frame")
	f.Size = UDim2.new(0, 720, 0, 420)
	f.Position = UDim2.new(0.5, -360, 0.5, -210)
	f.BackgroundColor3 = Color3.fromRGB(20, 40, 90)
	f.ZIndex = 22
	f.Parent = gui
	corner(f, 12)
	local i = 1
	local head = label(f, "", UDim2.new(0, 12, 0, 10), UDim2.new(1, -70, 0, 34), Color3.fromRGB(31, 95, 191))
	local body = label(f, "", UDim2.new(0, 30, 0, 60), UDim2.new(1, -60, 1, -130), Color3.fromRGB(250, 250, 250), Color3.fromRGB(20, 30, 60))
	body.TextWrapped = true
	local art = Instance.new("Frame")
	art.BackgroundTransparency = 1
	art.Position = UDim2.new(0, 40, 0, 80)
	art.Size = UDim2.new(0, 200, 0, 200)
	art.ZIndex = 23
	art.Parent = f
	local function show()
		head.Text = "📽️ Autoescuela Bahía Sol · Diapositiva " .. i .. " de " .. #slides
		local sl = slides[i]
		art:ClearAllChildren()
		if typeof(sl) == "table" then
			body.Text = sl[1]
			if sl[2] then
				SignArt.draw(art, sl[2], sl[3])
				for _, d in art:GetDescendants() do
					if d:IsA("GuiObject") then
						d.ZIndex += 23
					end
				end
				body.Position = UDim2.new(0, 260, 0, 60)
				body.Size = UDim2.new(1, -290, 1, -130)
			else
				body.Position = UDim2.new(0, 30, 0, 60)
				body.Size = UDim2.new(1, -60, 1, -130)
			end
		else
			body.Text = tostring(sl)
		end
	end
	button(f, "✕", UDim2.new(1, -52, 0, 10), UDim2.new(0, 40, 0, 34), RED, function()
		f:Destroy()
	end)
	button(f, "◀ Anterior", UDim2.new(0, 30, 1, -58), UDim2.new(0, 160, 0, 44), Color3.fromRGB(60, 64, 80), function()
		i = math.max(1, i - 1)
		show()
	end)
	button(f, "Siguiente ▶", UDim2.new(1, -190, 1, -58), UDim2.new(0, 160, 0, 44), Color3.fromRGB(42, 157, 85), function()
		i = math.min(#slides, i + 1)
		show()
	end)
	button(f, "📝 Hacer un test", UDim2.new(0.5, -90, 1, -58), UDim2.new(0, 180, 0, 44), Color3.fromRGB(31, 95, 191), function()
		f:Destroy()
		examEv:FireServer("practice")
	end)
	show()
end
openReview = function(ok: any, wrong: any, review: any)
	local _, sf = panel((if ok then "✅ APTO" else "❌ NO APTO") .. " · Test de práctica · " .. tostring(wrong) .. " fallos", 620, 460, if ok then Color3.fromRGB(42, 157, 85) else RED)
	if typeof(review) ~= "table" or #review == 0 then
		label(sf, "¡Perfecto, sin fallos! 🎉", UDim2.new(), UDim2.new(1, -8, 0, 40), Color3.fromRGB(42, 157, 85))
	else
		for _, r in review do
			local l = label(sf, "Pregunta " .. tostring(r[1]) .. ": " .. tostring(r[2]) .. "\n✔ Correcta: " .. tostring(r[3]) .. "\n✘ Tu respuesta: " .. tostring(r[4]), UDim2.new(), UDim2.new(1, -8, 0, 96), Color3.fromRGB(235, 238, 245), Color3.fromRGB(20, 20, 30))
			l.TextWrapped = true
			l.TextScaled = false
			l.TextSize = 15
			l.TextXAlignment = Enum.TextXAlignment.Left
		end
	end
	button(sf, "🔁 Hacer otro test", UDim2.new(), UDim2.new(1, -8, 0, 40), Color3.fromRGB(31, 95, 191), function()
		examEv:FireServer("practice")
		local p = sf.Parent
		if p then
			p:Destroy()
		end
	end)
end
-- cámaras en directo (centro de control y tele)
local camBar = Instance.new("Frame")
camBar.Size = UDim2.new(0, 620, 0, 56)
camBar.Position = UDim2.new(0.5, -310, 0, 60)
camBar.BackgroundColor3 = Color3.fromRGB(10, 10, 16)
camBar.Visible = false
camBar.ZIndex = 24
camBar.Parent = gui
corner(camBar, 10)
local camName = label(camBar, "", UDim2.new(0, 70, 0, 8), UDim2.new(1, -230, 0, 40), Color3.fromRGB(10, 10, 16), Color3.fromRGB(255, 255, 255))
local camI = 1
local function camList(): { CFrameValue }
	local f = RS:FindFirstChild("Camaras")
	local out = {}
	if f then
		for _, v in f:GetChildren() do
			if v:IsA("CFrameValue") then
				table.insert(out, v)
			end
		end
	end
	table.sort(out, function(a, b)
		return a.Name < b.Name
	end)
	return out
end
local function showCam()
	local l = camList()
	if #l == 0 then
		return
	end
	camI = (camI - 1) % #l + 1
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = l[camI].Value
	camName.Text = "🔴 EN DIRECTO · " .. l[camI].Name
end
button(camBar, "◀", UDim2.new(0, 8, 0, 8), UDim2.new(0, 54, 0, 40), Color3.fromRGB(60, 64, 80), function()
	camI -= 1
	showCam()
end)
button(camBar, "▶", UDim2.new(1, -154, 0, 8), UDim2.new(0, 54, 0, 40), Color3.fromRGB(60, 64, 80), function()
	camI += 1
	showCam()
end)
button(camBar, "Salir", UDim2.new(1, -92, 0, 8), UDim2.new(0, 84, 0, 40), RED, function()
	camBar.Visible = false
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom
end)
openCams = function()
	camBar.Visible = true
	showCam()
end
local camEv = RS:WaitForChild("VerCamaras", 10) :: RemoteEvent?
if camEv then
	camEv.OnClientEvent:Connect(function()
		openCams()
	end)
end

-- ---------------- lluvia y tormenta ----------------
local rainPart = Instance.new("Part")
rainPart.Anchored = true
rainPart.CanCollide = false
rainPart.CanQuery = false
rainPart.Transparency = 1
rainPart.Size = Vector3.new(160, 1, 160)
rainPart.Parent = workspace
local rain = Instance.new("ParticleEmitter")
rain.Texture = "rbxasset://textures/particles/sparkles_main.dds"
rain.Color = ColorSequence.new(Color3.fromRGB(190, 210, 240))
rain.LightEmission = 0.2
rain.Size = NumberSequence.new(0.15)
rain.Lifetime = NumberRange.new(1, 1.4)
rain.Speed = NumberRange.new(70, 90)
rain.EmissionDirection = Enum.NormalId.Bottom
rain.Rate = 0
rain.Parent = rainPart
local cc = Instance.new("ColorCorrectionEffect")
cc.Parent = Lighting
local blur = Instance.new("BlurEffect")
blur.Size = 0
blur.Parent = Lighting
local rainSound: Sound? = nil

-- ---------------- teclas ----------------
local seatNow: VehicleSeat? = nil
UIS.InputBegan:Connect(function(i, gp)
	if gp then
		return
	end
	local k = i.KeyCode
	if exam.Visible and (k == Enum.KeyCode.M or k == Enum.KeyCode.P or k == Enum.KeyCode.H) then
		toast("📝 Durante el examen no puedes usar el móvil ni el menú")
		return
	end
	if k == Enum.KeyCode.M then
		if menu.Visible then
			menu.Visible = false
		else
			openMenu("viajar")
		end
	elseif k == Enum.KeyCode.P then
		togglePhone()
	elseif k == Enum.KeyCode.H then
		if menu.Visible then
			menu.Visible = false
		else
			openMenu("ayuda")
		end
	elseif k == Enum.KeyCode.N then
		dashHidden = not dashHidden
		toast(if dashHidden then "Cuadro de mandos oculto (N para verlo)" else "Cuadro de mandos visible")
	elseif k == Enum.KeyCode.V then
		camI = camI % #camModes + 1
		applyCam()
	elseif seatNow then
		local map = { [Enum.KeyCode.Q] = "indL", [Enum.KeyCode.E] = "indR", [Enum.KeyCode.Z] = "hazard", [Enum.KeyCode.L] = "light", [Enum.KeyCode.B] = "belt", [Enum.KeyCode.G] = "horn", [Enum.KeyCode.F] = "siren", [Enum.KeyCode.C] = "cruise", [Enum.KeyCode.J] = "auto" }
		if map[k] then
			veh:FireServer(map[k])
		elseif k == Enum.KeyCode.R then
			veh:FireServer("alt", 1)
		elseif k == Enum.KeyCode.T then
			veh:FireServer("alt", -1)
		end
	end
end)
UIS.InputEnded:Connect(function(i)
	if seatNow and (i.KeyCode == Enum.KeyCode.R or i.KeyCode == Enum.KeyCode.T) then
		veh:FireServer("alt", 0)
	end
end)

-- ---------------- dentro del tren: línea, próxima estación y puertas ----------------
local PPS = game:GetService("ProximityPromptService")
-- los avisos de "Arrestar" (R) y "Prueba de alcoholemia" (Y) son solo para agentes y nunca sobre uno mismo
local COP_ONLY = { Arrestar = true, Alcoholemia = true }
local function filterPrompt(pr: Instance)
	if not pr:IsA("ProximityPrompt") or not COP_ONLY[pr.Name] then
		return
	end
	local mine = plr.Character ~= nil and pr:IsDescendantOf(plr.Character)
	local cop = plr.Team ~= nil and Config.POLICE_TEAMS[plr.Team.Name] == true
	pr.Enabled = cop and not mine
end
local function refreshPrompts()
	for _, d in workspace:GetDescendants() do
		filterPrompt(d)
	end
end
workspace.DescendantAdded:Connect(filterPrompt)
plr:GetPropertyChangedSignal("Team"):Connect(refreshPrompts)
plr.CharacterAdded:Connect(function()
	task.wait(1)
	refreshPrompts()
end)
task.defer(refreshPrompts)
local trainBox = label(gui, "", UDim2.new(0.5, -250, 0, 150), UDim2.new(0, 500, 0, 44), Color3.fromRGB(200, 16, 46))
trainBox.Visible = false
local function trainOf(seat: Instance?): Instance?
	local x = seat
	while x and x ~= workspace do
		if x:IsA("Model") and string.sub(x.Name, 1, 5) == "Tren " then
			return x
		end
		x = x.Parent
	end
	return nil
end

-- ---------------- cada fotograma ----------------
local sendT, parkT, thunderT = 0, 0, 10
local lastInd = 0
RunService.RenderStepped:Connect(function(dt)
	local t = Lighting.ClockTime
	local w = RS:GetAttribute("Weather") or "Soleado"
	local icon = if w == "Lluvia" then "🌧" elseif w == "Tormenta" then "⛈" elseif w == "Nublado" then "☁" elseif t > 6.5 and t < 19.5 then "☀" else "☾"
	clock.Text = string.format("%02d:%02d %s", math.floor(t), math.floor((t % 1) * 60), icon)
	if annT > 0 then
		annT -= dt
		if annT <= 0 then
			ann.Visible = false
		end
	end
	-- trabajo, permiso y calabozo
	job.Text = (if plr.Team then plr.Team.Name else "Ciudadanos")
	local per = plr:GetAttribute("Permisos")
	local pts = plr:GetAttribute("Licencia")
	permit.Text = if typeof(per) == "string" and per ~= "" then "🪪 " .. per .. " · " .. tostring(pts) .. " pts" else "🪪 Sin permiso"
	local cita = plr:GetAttribute("Cita")
	if typeof(cita) == "number" then
		permit.Text = string.format("📅 Cita %02d:00", cita)
	end
	local ju = plr:GetAttribute("JailUntil")
	if typeof(ju) == "number" then
		jail.Visible = true
		jail.Text = "🔒 Calabozo: " .. math.max(0, math.ceil(ju - workspace:GetServerTimeNow())) .. " s"
	else
		jail.Visible = false
	end
	-- examen: tiempo
	if exam.Visible then
		local left = math.max(0, exEnd - os.clock())
		exHead.Text = string.format("JEFATURA PROVINCIAL DE TRÁFICO · Examen teórico · %02d:%02d", math.floor(left / 60), math.floor(left % 60))
		local bl = briefEnd - os.clock()
		brief.Visible = bl > 0
		if bl > 0 then
			exHead.Text = "JEFATURA PROVINCIAL DE TRÁFICO · Instrucciones del examen"
			briefT.Text = "👩‍💼 Examinadora:\n\n"
				.. "• Apaguen el móvil y el reloj inteligente y guárdenlos en la mochila.\n"
				.. "• Pueden entregar el examen cuando terminen, pero no se puede salir de la sala hasta el minuto 10.\n"
				.. "• Son 30 preguntas con 3 respuestas; solo una es correcta. Apto con 3 fallos como máximo.\n"
				.. "• Tienen 15 minutos. Si alguna imagen no se ve bien, debajo de la pregunta se describe lo que aparece.\n\n"
				.. string.format("No empiecen hasta que se lo indique…  %d", math.ceil(bl))
		end
		local inside = exStart + 600 - os.clock()
		submit.Visible = bl <= 0
		submit.Text = if inside > 0 then string.format("Entregar (salida en %d:%02d)", math.floor(inside / 60), math.floor(inside % 60)) else "Entregar y salir"
		if left < 120 and not warned then
			warned = true
			toast("⏰ Quedan 2 minutos de examen")
		end
	end
	-- misión: flecha hacia el destino
	local mp = plr:GetAttribute("MisionPos")
	local ch = plr.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
	if typeof(mp) == "Vector3" and root then
		mission.Visible = true
		arrow.Visible = true
		local cam = workspace.CurrentCamera
		local to = mp - root.Position
		local f = cam.CFrame.LookVector
		local a = math.atan2(to.X, to.Z) - math.atan2(f.X, f.Z)
		arrow.Rotation = -math.deg(a) + 180
		mission.Text = tostring(plr:GetAttribute("Mision") or "") .. "  ·  " .. math.floor(Vector3.new(to.X, 0, to.Z).Magnitude) .. " m"
	else
		mission.Visible = false
		arrow.Visible = false
	end
	-- vehículo
	local h = ch and ch:FindFirstChildOfClass("Humanoid")
	local s = h and h.SeatPart
	local tm = trainOf(s)
	if tm then
		trainBox.Visible = true
		trainBox.Text = tostring(tm:GetAttribute("Linea") or "") .. " · Vía " .. tostring(tm:GetAttribute("Via") or "") .. " · " .. tostring(tm:GetAttribute("Estado") or "")
		PPS.Enabled = false
	else
		trainBox.Visible = false
		PPS.Enabled = true
	end
	if s and s:IsA("VehicleSeat") then
		-- qué estás conduciendo y qué permiso pide
		local tipo = s.Parent and s.Parent:GetAttribute("Tipo")
		if tipo then
			trainBox.Visible = true
			trainBox.Text = "Estás conduciendo: " .. tostring(tipo)
		end
		if seatNow ~= s and tipo then
			toast("Estás conduciendo: " .. tostring(tipo))
		end
		seatNow = s
		dash.Visible = not dashHidden
		vbtn.Visible = true
		local v = s.AssemblyLinearVelocity
		local sp = math.floor(Vector3.new(v.X, 0, v.Z).Magnitude * Config.KMH)
		spd.Text = tostring(sp)
		local lim = s:GetAttribute("Limit") or 0
		limitL.Visible = lim > 0
		limitL.Text = tostring(lim)
		spd.TextColor3 = if lim > 0 and sp > lim then RED else WHITE
		roadL.Text = tostring(s:GetAttribute("Road") or "")
		local ind = s:GetAttribute("Ind") or 0
		local blink = math.floor(os.clock() * 3) % 2 == 0
		indL.TextColor3 = if (ind == -1 or ind == 2) and blink then Color3.fromRGB(60, 255, 90) else Color3.fromRGB(60, 60, 60)
		indR.TextColor3 = if (ind == 1 or ind == 2) and blink then Color3.fromRGB(60, 255, 90) else Color3.fromRGB(60, 60, 60)
		if ind ~= 0 and blink ~= (lastInd == 1) then
			sfx(Config.SOUNDS.tick, 0.2)
		end
		lastInd = if blink then 1 else 0
		local lm = s:GetAttribute("Lights") or 0
		lightL.Text = ({ "💡 Apagadas", "💡 Posición", "💡 Cruce", "💡 Carretera" })[lm + 1]
		local belt = s:GetAttribute("Belt")
		beltL.Text = if belt then "🪢 Cinturón ✔" else "🪢 ¡Cinturón! (B)"
		beltL.TextColor3 = if belt then Color3.fromRGB(110, 230, 140) else RED
		local cr = s:GetAttribute("Cruise") or 0
		cruiseL.Text = if cr > 0 then "⏩ Crucero " .. cr else ""
		adasL.Text = "ADAS: " .. tostring(s:GetAttribute("ADAS") or "") .. (if s:GetAttribute("Fatigue") then "  ☕ ¡Descansa!" else "")
		local warn = s:GetAttribute("Warn") or ""
		warnL.Visible = warn ~= ""
		warnL.Text = if warn == "AEB" then "⚠️ FRENADA DE EMERGENCIA (AEB)" elseif warn == "ISA" then "🚫 Límite de velocidad (ISA)" elseif warn == "LKA" then "↔️ Mantén tu carril (LKA)" elseif warn == "ECALL" then "🆘 eCall: aviso al 112" else warn
		local bsm = s:GetAttribute("BSM") or 0
		bsmL.Visible = bsm == -1
		bsmR.Visible = bsm == 1
		-- sensores de aparcamiento: pitidos más rápidos cuanto más cerca
		local pk = s:GetAttribute("Park") or -1
		if pk >= 0 then
			parkT -= dt
			if parkT <= 0 then
				parkT = math.clamp(pk / 12, 0.08, 0.8)
				sfx(Config.SOUNDS.beep, 0.35)
			end
		end
		-- mandos al servidor
		sendT -= dt
		if sendT <= 0 then
			sendT = 1 / 15
			veh:FireServer("input", { s.ThrottleFloat, s.SteerFloat })
		end
	else
		seatNow = nil
		dash.Visible = false
		vbtn.Visible = false
		warnL.Visible = false
		bsmL.Visible, bsmR.Visible = false, false
	end
	-- lluvia alrededor de la cámara
	local cam = workspace.CurrentCamera
	rainPart.CFrame = CFrame.new(cam.CFrame.Position + Vector3.new(0, 60, 0))
	local raining = w == "Lluvia" or w == "Tormenta"
	rain.Rate = if raining then (if w == "Tormenta" then 900 else 500) else 0
	if raining and not rainSound and Config.SOUNDS.rain ~= "" then
		local rs = Instance.new("Sound")
		rs.SoundId = Config.SOUNDS.rain
		rs.Looped = true
		rs.Volume = 0.3
		rs.Parent = SoundService
		rs:Play()
		rainSound = rs
	elseif not raining and rainSound then
		rainSound:Destroy()
		rainSound = nil
	end
	-- si has bebido: la vista se nubla y se balancea
	local alc = plr:GetAttribute("Alcohol")
	local al = if typeof(alc) == "number" then alc else 0
	blur.Size = math.clamp(al * 30, 0, 14)
	if al > 0.2 then
		cam.CFrame = cam.CFrame * CFrame.Angles(0, 0, math.sin(os.clock() * 1.3) * al * 0.08)
	end
	cc.Brightness = math.max(0, cc.Brightness - dt * 2)
	cc.Saturation = if raining then -0.2 else 0
	if w == "Tormenta" then
		thunderT -= dt
		if thunderT <= 0 then
			thunderT = 8 + math.random() * 12
			cc.Brightness = 0.6
			task.delay(0.8, function()
				sfx(Config.SOUNDS.thunder, 0.8)
			end)
		end
	end
end)
heliOn = heliOn

-- ---------------- modo Navidad: cuenta atrás, novedades, campanadas y visitas ----------------
local fiestaEv = RS:WaitForChild("Fiesta") :: RemoteEvent
local FNAME = { navidad = "🎄 Navidad", nochevieja = "🍇 Año Nuevo", reyes = "👑 Reyes", fuera = "🎄 Navidad" }
local function serverNow(): number
	return workspace:GetServerTimeNow()
end
local function hms(s: number): string
	s = math.max(0, math.floor(s))
	local d = math.floor(s / 86400)
	local h = math.floor(s % 86400 / 3600)
	local m = math.floor(s % 3600 / 60)
	local sec = s % 60
	if d > 0 then
		return string.format("%dd %02d:%02d:%02d", d, h, m, sec)
	end
	return string.format("%02d:%02d:%02d", h, m, sec)
end

-- novedades
local news = Instance.new("Frame")
news.Size = UDim2.new(0, 560, 0, 470)
news.Position = UDim2.new(0.5, -280, 0.5, -235)
news.BackgroundColor3 = Color3.fromRGB(20, 40, 30)
news.Visible = false
news.ZIndex = 20
news.Parent = gui
corner(news, 16)
local nst = Instance.new("UIStroke")
nst.Color = Color3.fromRGB(240, 200, 60)
nst.Thickness = 3
nst.Parent = news
label(news, "🎄 NOVEDADES DE NAVIDAD ✨", UDim2.new(0, 12, 0, 10), UDim2.new(1, -24, 0, 40), Color3.fromRGB(190, 20, 30))
local newsTxt = label(news, "", UDim2.new(0, 12, 0, 58), UDim2.new(1, -24, 0, 250), Color3.fromRGB(245, 247, 240), Color3.fromRGB(20, 30, 20))
newsTxt.TextScaled = false
newsTxt.TextSize = 15
newsTxt.TextWrapped = true
newsTxt.TextXAlignment = Enum.TextXAlignment.Left
newsTxt.TextYAlignment = Enum.TextYAlignment.Top
newsTxt.Font = Enum.Font.Gotham
newsTxt.Text = "🎅 Polo Norte (☰ ▸ Viajar ▸ Isla Polo Norte): Papá Noel, sus renos con Rudolph, el trineo volando y la gran montaña de regalos. Pide cita y habla con él 1 minuto.\n\n"
	.. "👑 Reyes Magos en la plaza del Ayuntamiento, con seguridad. Reserva tu cita con tiempo y tendrás 1 minuto para contarles qué regalo quieres y hacerte una foto.\n\n"
	.. "🍇 Nochevieja: campanadas en el reloj del Ayuntamiento. Cómete las 12 uvas con la tecla U (o el botón 🍇) en cada campanada.\n\n"
	.. "🎁 El día de Navidad y el de Reyes hay regalos para todos. 🎆 Fuegos artificiales en cada fiesta.\n\n"
	.. "🚇 Además: metro subterráneo, túnel de la sierra, megafonía con voz, choques reales e interiores del banco y del Ayuntamiento."
local nb = {
	{ "📅 Cita Papá Noel", function() fiestaEv:FireServer("book", "noel") end },
	{ "📅 Cita Reyes", function() fiestaEv:FireServer("book", "reyes") end },
	{ "✈ Ir al Polo Norte", function()
		fiestaEv:FireServer("polo")
		news.Visible = false
	end },
	{ "✈ Ir a la plaza", function()
		fiestaEv:FireServer("plaza")
		news.Visible = false
	end },
}
for i, b in nb do
	local col = (i - 1) % 2
	local row = math.floor((i - 1) / 2)
	button(news, b[1], UDim2.new(col * 0.5, 12 - col * 6, 0, 318 + row * 44), UDim2.new(0.5, -18, 0, 38), Color3.fromRGB(30, 110, 60), b[2])
end
local testRow = Instance.new("Frame")
testRow.BackgroundTransparency = 1
testRow.Position = UDim2.new(0, 12, 0, 410)
testRow.Size = UDim2.new(1, -120, 0, 44)
testRow.Visible = false
testRow.Parent = news
for i, k in { "navidad", "nochevieja", "reyes" } do
	button(testRow, "🧪 " .. k, UDim2.new((i - 1) / 3, 2, 0, 4), UDim2.new(1 / 3, -4, 0, 34), Color3.fromRGB(90, 60, 140), function()
		fiestaEv:FireServer("test", k)
		news.Visible = false
	end)
end
button(news, "Cerrar", UDim2.new(1, -104, 0, 414), UDim2.new(0, 92, 0, 36), RED, function()
	news.Visible = false
end)

-- cuenta atrás (pulsa para ver las novedades)
local cd = button(gui, "", UDim2.new(1, -182, 0, 160), UDim2.new(0, 172, 0, 46), Color3.fromRGB(160, 20, 30), function()
	testRow.Visible = plr:GetAttribute("Admin") == true
	news.Visible = not news.Visible
end)
cd.Visible = false
local big = label(gui, "", UDim2.new(0.5, -330, 0.18, 0), UDim2.new(0, 660, 0, 110), Color3.fromRGB(20, 16, 40), Color3.fromRGB(255, 220, 120))
big.Visible = false
big.ZIndex = 15

-- campanadas y 12 uvas
local grapes = Instance.new("Frame")
grapes.Size = UDim2.new(0, 460, 0, 130)
grapes.Position = UDim2.new(0.5, -230, 0.18, 120)
grapes.BackgroundColor3 = Color3.fromRGB(30, 16, 50)
grapes.Visible = false
grapes.Parent = gui
corner(grapes, 14)
local gTxt = label(grapes, "", UDim2.new(0, 10, 0, 8), UDim2.new(1, -20, 0, 50), Color3.fromRGB(30, 16, 50), Color3.fromRGB(200, 255, 160))
local eaten, chime, ateThis = 0, -1, true
local function eat()
	if grapes.Visible and not ateThis and chime >= 0 then
		ateThis = true
		eaten += 1
		gTxt.Text = string.rep("🍇", eaten) .. string.rep("⚪", 12 - eaten)
	end
end
button(grapes, "🍇 Comer uva (U)", UDim2.new(0.5, -110, 0, 72), UDim2.new(0, 220, 0, 46), Color3.fromRGB(110, 40, 140), eat)
UIS.InputBegan:Connect(function(i, gp)
	if not gp and i.KeyCode == Enum.KeyCode.U then
		eat()
	end
end)

-- música navideña en lugar de la normal
task.delay(3, function()
	if RS:GetAttribute("FiestaOn") == true and Config.SOUNDS.navidad ~= "" then
		local th = SoundService:FindFirstChild("MusicaBahiaSol") :: Sound?
		if th then
			th:Stop()
		end
		local s = Instance.new("Sound")
		s.Name = "MusicaNavidad"
		s.SoundId = Config.SOUNDS.navidad
		s.Looped = true
		s.Volume = 0.2
		s.Parent = SoundService
		s:Play()
	end
end)

local shownFor = ""
local nyStarted = false
local lastChime = -1
RunService.RenderStepped:Connect(function()
	local on = RS:GetAttribute("FiestaOn") == true
	local ph = RS:GetAttribute("Fiesta")
	local T = RS:GetAttribute("FiestaT")
	if not on or typeof(ph) ~= "string" or typeof(T) ~= "number" or ph == "fuera" then
		cd.Visible = false
		return
	end
	local rem = T - serverNow()
	local year = RS:GetAttribute("FiestaAnio") or ""
	cd.Visible = true
	if rem > 0 then
		cd.Text = (FNAME[ph] or "") .. " en\n" .. hms(rem)
	else
		cd.Text = if ph == "navidad" then "🎄 ¡Feliz Navidad!" elseif ph == "nochevieja" then "🎆 ¡Feliz " .. tostring(year) .. "!" else "👑 ¡Feliz día de Reyes!"
	end
	-- últimos 15 segundos: cuenta grande
	if rem > 0 and rem <= 15 then
		big.Visible = true
		big.Text = (if ph == "nochevieja" then "🔔 Bajada de la bola · " else (FNAME[ph] or "") .. " · ") .. tostring(math.ceil(rem))
	elseif rem <= 0 and ph ~= "nochevieja" and shownFor ~= ph .. T then
		shownFor = ph .. T
		big.Visible = true
		big.Text = if ph == "navidad" then "🎄 ¡FELIZ NAVIDAD! 🎁 Regalos bajo el árbol de la plaza" else "👑 ¡HAN LLEGADO LOS REYES MAGOS! 🎁"
		task.delay(8, function()
			big.Visible = false
		end)
	elseif rem > 15 then
		big.Visible = false
	end
	-- Nochevieja: 12 campanadas, una cada 3 segundos
	if ph == "nochevieja" and rem <= 0 and rem > -36 then
		if not nyStarted then
			nyStarted = true
			eaten, lastChime = 0, -1
			grapes.Visible = true
			big.Visible = true
		end
		local k = math.floor(-rem / 3)
		if k ~= lastChime and k <= 11 then
			lastChime = k
			chime = k
			ateThis = false
			sfx(if Config.SOUNDS.campanada ~= "" then Config.SOUNDS.campanada else Config.SOUNDS.bell ~= "" and Config.SOUNDS.bell or Config.SOUNDS.chime, 1)
			big.Text = "🔔 Campanada " .. (k + 1) .. " de 12"
			gTxt.Text = string.rep("🍇", eaten) .. string.rep("⚪", 12 - eaten)
		end
	elseif nyStarted and (ph ~= "nochevieja" or rem <= -36) then
		nyStarted = false
		chime = -1
		grapes.Visible = false
		big.Visible = true
		big.Text = "🎆 ¡FELIZ AÑO NUEVO " .. tostring(year) .. "! " .. (if eaten >= 12 then "🍇 ¡12 uvas!" else "Te has comido " .. eaten .. " de 12 uvas")
		fiestaEv:FireServer("uvas", eaten)
		task.delay(9, function()
			big.Visible = false
		end)
	end
end)

-- aviso de turno
local turn = Instance.new("Frame")
turn.Size = UDim2.new(0, 420, 0, 150)
turn.Position = UDim2.new(0.5, -210, 0.35, 0)
turn.BackgroundColor3 = Color3.fromRGB(40, 20, 60)
turn.Visible = false
turn.ZIndex = 25
turn.Parent = gui
corner(turn, 14)
local turnTxt = label(turn, "", UDim2.new(0, 10, 0, 10), UDim2.new(1, -20, 0, 70), Color3.fromRGB(40, 20, 60), Color3.fromRGB(255, 230, 140))
turnTxt.TextWrapped = true
local turnKey = ""
button(turn, "✅ Ir ahora", UDim2.new(0, 12, 0, 92), UDim2.new(0.5, -18, 0, 44), Color3.fromRGB(30, 140, 70), function()
	turn.Visible = false
	fiestaEv:FireServer("go", turnKey)
end)
button(turn, "Pasar turno", UDim2.new(0.5, 6, 0, 92), UDim2.new(0.5, -18, 0, 44), RED, function()
	turn.Visible = false
	fiestaEv:FireServer("skip", turnKey)
end)

-- la visita, como un cómic: eliges qué dices y tienes 1 minuto
local SCRIPT = {
	reyes = {
		{ "👑 Melchor", "¡Bienvenido/a, %s! Pasa, que los pajes ya nos han hablado de ti.", { "¡Hola, Majestades! 👋", "Hola… estoy un poco nervioso/a 😳" } },
		{ "👑 Gaspar", "Dinos la verdad: ¿te has portado bien este año?", { "¡Sí, muy bien! 😇", "Bueno… casi siempre 😅", "Regular… 🙈" }, "portado" },
		{ "👑 Baltasar", "¿Y qué te gustaría que te trajéramos?", { "🚗 Un coche deportivo", "🏠 Una casa en la playa", "📱 Un móvil nuevo", "🎮 Una consola" }, "regalo" },
		{ "👑 Melchor", "¡Apuntado en la carta! ¿Algo más?", { "❤️ Salud para mi familia", "🪪 Aprobar el carnet", "No, ¡ya está!" } },
		{ "👑 Gaspar", "¿Nos hacemos una foto juntos?", { "📸 ¡Sí, foto!", "No, gracias" }, "foto" },
		{ "👑 Baltasar", "Por cierto… ¿ya tienes mi regalo?", { "¡Ah, sí! 🎁", "Eh… ¡se me ha olvidado! 😅" } },
		{ "👑 Los Reyes", "¡Gracias, %s! Nos vemos la noche del 5 de enero. Deja agua para los camellos 🐪", { "👋 Despedirse" } },
	},
	noel = {
		{ "🎅 Papá Noel", "¡Jo, jo, jo! ¡Hola, %s! Ven, siéntate a mi lado.", { "¡Hola, Papá Noel! 👋", "¿Eres el de verdad? 😮" } },
		{ "🎅 Papá Noel", "Mis elfos lo apuntan todo… ¿has sido bueno/a este año?", { "¡Sí, muy bueno/a! 😇", "Bueno… casi siempre 😅", "Regular… 🙈" }, "portado" },
		{ "🎅 Papá Noel", "¿Qué quieres que te traiga en Navidad?", { "🚗 Un coche deportivo", "🏠 Una casa en la playa", "📱 Un móvil nuevo", "🎮 Una consola" }, "regalo" },
		{ "🎅 Papá Noel", "¡Rudolph, apúntalo! 🦌 ¿Nos hacemos una foto con los renos?", { "📸 ¡Sí, foto!", "No, gracias" }, "foto" },
		{ "🎅 Papá Noel", "¿Me dejarás leche y galletas en Nochebuena?", { "¡Ah, sí! 🥛🍪", "¡Y zanahorias para los renos! 🥕" } },
		{ "🎅 Papá Noel", "¡Feliz Navidad, %s! Esta noche paso volando por Bahía Sol 🛷", { "👋 Despedirse" } },
	},
}
local REACT = { "¡Eso nos han contado! 😊 ", "Mmm… casi siempre está bien 😉 ", "Vaya… 🤨 aún estás a tiempo de portarte bien. " }
local visit = Instance.new("Frame")
visit.Size = UDim2.new(0, 640, 0, 400)
visit.Position = UDim2.new(0.5, -320, 0.5, -200)
visit.BackgroundColor3 = Color3.fromRGB(255, 250, 235)
visit.Visible = false
visit.ZIndex = 30
visit.Parent = gui
corner(visit, 6)
local vst = Instance.new("UIStroke")
vst.Thickness = 5
vst.Color = Color3.fromRGB(20, 20, 20)
vst.Parent = visit
local vTitle = label(visit, "", UDim2.new(0, 10, 0, 8), UDim2.new(1, -20, 0, 34), Color3.fromRGB(120, 20, 60), Color3.fromRGB(255, 230, 140))
local barBg = Instance.new("Frame")
barBg.Position = UDim2.new(0, 10, 0, 46)
barBg.Size = UDim2.new(1, -20, 0, 12)
barBg.BackgroundColor3 = Color3.fromRGB(220, 220, 220)
barBg.Parent = visit
local bar = Instance.new("Frame")
bar.Size = UDim2.fromScale(1, 1)
bar.BackgroundColor3 = Color3.fromRGB(40, 170, 80)
bar.Parent = barBg
local portrait = label(visit, "", UDim2.new(0, 14, 0, 70), UDim2.new(0, 170, 0, 170), Color3.fromRGB(255, 230, 160), Color3.fromRGB(20, 20, 20))
local pst = Instance.new("UIStroke")
pst.Thickness = 3
pst.Parent = portrait
local who = label(visit, "", UDim2.new(0, 14, 0, 244), UDim2.new(0, 170, 0, 26), Color3.fromRGB(20, 20, 20), Color3.fromRGB(255, 255, 255))
local bubble = label(visit, "", UDim2.new(0, 200, 0, 70), UDim2.new(1, -214, 0, 200), Color3.fromRGB(255, 255, 255), Color3.fromRGB(20, 20, 20))
bubble.Font = Enum.Font.Cartoon
bubble.TextWrapped = true
local bst = Instance.new("UIStroke")
bst.Thickness = 3
bst.Parent = bubble
local opts = Instance.new("Frame")
opts.BackgroundTransparency = 1
opts.Position = UDim2.new(0, 10, 0, 280)
opts.Size = UDim2.new(1, -20, 0, 112)
opts.Parent = visit
local vKey, vStep, vEnds, vCam, vPicks = "", 1, 0, CFrame.new(), {} :: { [string]: any }
local LET = { "A", "B", "C", "D" }
local showStep: (number) -> ()
local function photo()
	local cam = workspace.CurrentCamera
	local was = cam.CameraType
	visit.Visible = false
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = vCam
	task.wait(1.2)
	local fl = Instance.new("Frame")
	fl.Size = UDim2.fromScale(1, 1)
	fl.BackgroundColor3 = Color3.new(1, 1, 1)
	fl.ZIndex = 50
	fl.Parent = gui
	sfx(Config.SOUNDS.tick, 1)
	task.wait(0.25)
	fl:Destroy()
	task.wait(0.8)
	cam.CameraType = if was == Enum.CameraType.Scriptable then Enum.CameraType.Custom else was
	toast("📸 Foto guardada en la galería de tu móvil")
	visit.Visible = vKey ~= ""
end
showStep = function(n: number)
	local sc = SCRIPT[vKey]
	local st = sc and sc[n]
	if not st then
		return
	end
	vStep = n
	for _, c in opts:GetChildren() do
		c:Destroy()
	end
	who.Text = st[1]
	portrait.Text = if vKey == "reyes" then "👑👑👑" else "🎅🦌"
	local text = string.format(st[2], plr.DisplayName)
	if n == 3 and vPicks.portado then
		text = REACT[vPicks.portado] .. text
	end
	bubble.Text = text
	sfx(Config.SOUNDS.beep, 0.2)
	local o = st[3]
	for i, t in o do
		local w = 1 / #o
		button(opts, LET[i] .. ") " .. t, UDim2.new((i - 1) * w, 3, 0, 0), UDim2.new(w, -6, 0, 52), Color3.fromRGB(60, 40, 110), function()
			if vStep ~= n then
				return
			end
			local k = st[4]
			if k == "portado" then
				vPicks.portado = i
			elseif k == "regalo" then
				vPicks.regalo = string.lower(t)
			end
			if k then
				fiestaEv:FireServer("pick", vKey, vPicks)
			end
			if n == #sc then
				fiestaEv:FireServer("done", vKey)
				return
			end
			if k == "foto" and i == 1 then
				task.spawn(function()
					photo()
					showStep(n + 1)
				end)
				return
			end
			showStep(n + 1)
		end)
	end
end
RunService.RenderStepped:Connect(function()
	if vKey ~= "" then
		local left = vEnds - os.clock()
		bar.Size = UDim2.fromScale(math.clamp(left / 60, 0, 1), 1)
		bar.BackgroundColor3 = if left < 10 then RED else Color3.fromRGB(40, 170, 80)
		vTitle.Text = (if vKey == "reyes" then "👑 Visita a los Reyes Magos" else "🎅 Visita a Papá Noel") .. " · ⏱ " .. math.max(0, math.ceil(left)) .. " s"
	end
end)
fiestaEv.OnClientEvent:Connect(function(kind: string, key: string, a: any, b: any)
	if kind == "turn" then
		turnKey = key
		turnTxt.Text = "🔔 ¡Es tu turno con " .. tostring(a) .. "! Tienes 30 segundos para entrar (seguridad te acompaña)"
		turn.Visible = true
		sfx(Config.SOUNDS.chime, 0.8)
		task.delay(30, function()
			turn.Visible = false
		end)
	elseif kind == "lost" then
		turn.Visible = false
	elseif kind == "start" then
		turn.Visible = false
		vKey = key
		vEnds = os.clock() + (a or 60)
		vCam = b
		vPicks = {}
		visit.Visible = true
		showStep(1)
	elseif kind == "end" then
		vKey = ""
		visit.Visible = false
	end
end)
task.delay(5, function()
	if RS:GetAttribute("FiestaOn") == true then
		testRow.Visible = plr:GetAttribute("Admin") == true
		news.Visible = true
	end
end)

-- bienvenida
task.delay(2, function()
	toast("¡Bienvenido/a a Bahía Sol! ☰ menú (M) · 📱 teléfono (P) · 🎥 cámara (V)")
	toast("🪪 Para conducir sácate el permiso en la Jefatura Provincial de Tráfico (☰ ▸ Viajar)")
end)
