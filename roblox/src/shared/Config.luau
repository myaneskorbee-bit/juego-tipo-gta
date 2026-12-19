--!strict
-- Bahía Sol · configuración común (servidor y jugadores)
local Config = {
	GROUND = 4, -- altura del suelo de la isla
	ISLAND_R = 900, -- radio de la isla (studs)
	CITY = { NB = 5, BLOCK = 100, ROAD = 24 }, -- manzanas por lado, tamaño de manzana y ancho de calle
	RAIL_R = 700, -- radio del anillo del tren
	TRACK_OFF = 7, -- separación de cada vía respecto al centro (vía 1 fuera, vía 2 dentro)
	FLOOR_Y = 6.5, -- altura del suelo de los coches del tren (andén a la misma altura)
	STATIONS = { "Fuengirola", "Playa Sur", "Cala Dorada", "Puerto Este", "Los Pinos", "Montes del Norte" },
	LINES = {
		{ id = "L1", color = Color3.fromRGB(214, 40, 40) },
		{ id = "L2", color = Color3.fromRGB(242, 194, 0) },
		{ id = "L3", color = Color3.fromRGB(42, 157, 85) },
		{ id = "L4", color = Color3.fromRGB(31, 95, 191) },
	},
	-- Sube logo.webp a Roblox (Ver > Administrador de recursos > Importar) y pega aquí su id, por ejemplo "rbxassetid://123456".
	-- Mientras esté vacío se muestra el texto BAHÍA SOL.
	LOGO_ID = "",
	DAY_MINUTES = 12, -- duración de un día completo en minutos reales
}
return Config
