--!strict
-- utilidades para crear piezas
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))
local Logo = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Logo"))
local B = {}

B.rgb = Color3.fromRGB

function B.part(parent: Instance, size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material?, anchored: boolean?): Part
	local p = Instance.new("Part")
	p.Anchored = if anchored == nil then true else anchored
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

function B.weld(a: BasePart, b: BasePart)
	local w = Instance.new("WeldConstraint")
	w.Part0 = a
	w.Part1 = b
	w.Parent = b
end

-- cartel con texto (o con el logo si LOGO_ID está puesto)
B.screens = {} :: { TextLabel }
function B.sign(p: BasePart, face: Enum.NormalId, text: string, bg: Color3, fg: Color3, useLogo: boolean?)
	local g = Instance.new("SurfaceGui")
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 30
	g.Parent = p
	if useLogo and Config.LOGO_ID == "" then
		g.PixelsPerStud = 60
		local bgf = Instance.new("Frame")
		bgf.Size = UDim2.fromScale(1, 1)
		bgf.BackgroundColor3 = bg
		bgf.BackgroundTransparency = if bg == fg then 1 else 0
		bgf.BorderSizePixel = 0
		bgf.Parent = g
		Logo.draw(bgf, math.max(1, math.floor(math.min(p.Size.Y, p.Size.Z) * 2)))
	elseif useLogo then
		local im = Instance.new("ImageLabel")
		im.Size = UDim2.fromScale(1, 1)
		im.BackgroundTransparency = 1
		im.Image = Config.LOGO_ID
		im.ScaleType = Enum.ScaleType.Fit
		im.Parent = g
	else
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundColor3 = bg
		t.BackgroundTransparency = if bg == fg then 1 else 0
		t.TextColor3 = fg
		t.TextScaled = true
		t.Font = Enum.Font.GothamBlack
		t.Text = text
		t.Parent = g
	end
	return g
end

return B
