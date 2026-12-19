--!strict
-- Bahía Sol · configuración común (servidor y jugadores)
local Config = {
	GROUND = 4, -- altura del suelo de la isla
	ISLAND_R = 900, -- radio de la isla (studs)
	CITY = { NB = 5, BLOCK = 100, ROAD = 36 }, -- manzanas por lado, tamaño de manzana y ancho de calle (6 carriles)
	LANE = 6, -- ancho de cada carril: 3 carriles por sentido
	RAIL_R = 700, -- radio del anillo del tren
	TRACK_OFF = 7, -- separación de cada vía respecto al centro (vía 1 fuera, vía 2 dentro)
	FLOOR_Y = 6.5, -- altura del suelo de los coches del tren (andén a la misma altura)
	STATIONS = { "Fuengirola", "Playa Sur", "Cala Dorada", "Puerto Este", "Los Pinos", "Montes del Norte" },
	-- metro bajo la ciudad: anillo de radio 260 a 40 studs bajo tierra
	METRO = {
		r = 260,
		y = -40,
		stations = { "Plaza del Sol", "Ayuntamiento", "Mercado Central", "Hospital" },
		lines = {
			{ id = "M1", color = Color3.fromRGB(240, 120, 20) },
			{ id = "M2", color = Color3.fromRGB(150, 60, 190) },
		},
	},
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
	-- islas separadas, unidas a Bahía Sol por autovías elevadas (pasan por encima del tren)
	ISLANDS = {
		{ name = "Isla Esmeralda", angle = 60, dist = 2400, r = 380, kind = "tropical" },
		{ name = "Isla Norte", angle = 300, dist = 2400, r = 380, kind = "norte" },
		{ name = "Isla del Volcán", angle = 180, dist = 2400, r = 420, kind = "volcan" },
		{ name = "Isla Polo Norte", angle = 240, dist = 2500, r = 380, kind = "polo" },
	},
	RACE = Vector3.new(0, 0, 520), -- mini circuito de carreras (al sur de la ciudad)
	SPORT = Vector3.new(-80, 0, -520), -- polideportivo (al norte), con la plaza de toros al lado
	BULLRING = Vector3.new(95, 0, -520),
	-- PROFESIONES. tier: "free" gratis · "money" se compra con dinero del juego · "robux" con un pase de juego (Robux).
	-- Los de Robux se pueden PROBAR GRATIS 10 minutos una vez. Para cobrarlos: crea el pase en el Creator Dashboard
	-- (tu juego > Monetización > Pases), ponle precio y pega su número en pass. Mientras pass sea 0 se compran con dinero (price).
	JOBS = {
		{ key = "CIUDADANO", team = "Ciudadanos", color = "White", icon = "🙂", tier = "free", price = 0, pay = 0 },
		{ key = "CONDUCTOR", team = "Conductores", color = "Bright yellow", icon = "🚌", tier = "free", price = 0, pay = 25 },
		{ key = "TAXISTA", team = "Taxistas", color = "New Yeller", icon = "🚕", tier = "free", price = 0, pay = 25 },
		{ key = "REPARTIDOR", team = "Repartidores", color = "Brown", icon = "📦", tier = "free", price = 0, pay = 25 },
		{ key = "BANQUERO", team = "Banqueros", color = "Dark green", icon = "🏦", tier = "free", price = 0, pay = 25 },
		{ key = "AZAFATO", team = "Azafatos", color = "Pink", icon = "🧳", tier = "free", price = 0, pay = 25 },
		{ key = "PROFESOR", team = "Profesores", color = "Bright orange", icon = "👩‍🏫", tier = "free", price = 0, pay = 25 },
		{ key = "RECEPCIONISTA", team = "Recepcionistas", color = "Lavender", icon = "🛎️", tier = "free", price = 0, pay = 25 },
		{ key = "AGRICULTOR", team = "Agricultores", color = "Bright green", icon = "🚜", tier = "free", price = 0, pay = 25 },
		{ key = "ALBAÑIL", team = "Albañiles", color = "Neon orange", icon = "🏗️", tier = "free", price = 0, pay = 25 },
		{ key = "MECÁNICO", team = "Mecánicos", color = "Dark stone grey", icon = "🔧", tier = "free", price = 0, pay = 25 },
		{ key = "POLICÍA", team = "Policía", color = "Bright blue", icon = "👮", tier = "money", price = 500, pay = 35 },
		{ key = "BOMBERO", team = "Bomberos", color = "Bright red", icon = "🚒", tier = "money", price = 500, pay = 35 },
		{ key = "MÉDICO", team = "Médicos", color = "Institutional white", icon = "🚑", tier = "money", price = 600, pay = 35 },
		{ key = "PILOTO", team = "Pilotos", color = "Navy blue", icon = "✈️", tier = "money", price = 800, pay = 40 },
		{ key = "CAPITÁN", team = "Capitanes", color = "Deep blue", icon = "🚢", tier = "money", price = 800, pay = 40 },
		{ key = "GUARDIA CIVIL", team = "Guardia Civil", color = "Earth green", icon = "🟢", tier = "robux", price = 3000, pass = 0, robux = 149, pay = 50 },
		{ key = "SWAT", team = "SWAT", color = "Really black", icon = "🛡️", tier = "robux", price = 5000, pass = 0, robux = 249, pay = 60 },
		{ key = "PILOTO HELICÓPTERO", team = "Helicópteros", color = "Bright orange", icon = "🚁", tier = "robux", price = 4000, pass = 0, robux = 199, pay = 55 },
	},
	POLICE_TEAMS = { ["Policía"] = true, ["Guardia Civil"] = true, ["SWAT"] = true },
	TRIAL_MINUTES = 10, -- prueba gratis de las profesiones de Robux
	-- Comprar dinero del juego con Robux: crea "Productos para desarrolladores" y pega su número en id.
	ROBUX_MONEY = {
		{ id = 0, robux = 25, money = 1000 },
		{ id = 0, robux = 99, money = 5000 },
		{ id = 0, robux = 299, money = 20000 },
	},
	-- concesionario: coches que se compran con el dinero del juego (se guardan en tu garaje)
	CAR_MODELS = {
		{ key = "utilitario", name = "Utilitario", price = 0, max = 105, acc = 32 },
		{ key = "berlina", name = "Berlina", price = 1500, max = 120, acc = 38 },
		{ key = "suv", name = "SUV", price = 2500, max = 115, acc = 36 },
		{ key = "deportivo", name = "Deportivo", price = 6000, max = 150, acc = 55 },
		{ key = "super", name = "Superdeportivo", price = 15000, max = 175, acc = 70 },
		{ key = "moto", name = "Moto", price = 1200, max = 130, acc = 50 },
		{ key = "ciclomotor", name = "Ciclomotor", price = 800, max = 41, acc = 30 },
		{ key = "pickup", name = "Pickup", price = 3500, max = 110, acc = 34 },
		{ key = "van", name = "Furgoneta adaptada", price = 2000, max = 100, acc = 28 },
		{ key = "bike", name = "Bicicleta", price = 150, max = 30, acc = 16 },
		{ key = "scooter", name = "Patinete eléctrico", price = 300, max = 23, acc = 18 },
	},
	PAINTS = { { "Rojo", 214, 40, 40 }, { "Blanco", 240, 240, 236 }, { "Negro", 30, 30, 34 }, { "Azul", 31, 95, 191 }, { "Amarillo", 242, 194, 0 }, { "Verde", 42, 157, 85 }, { "Gris", 150, 155, 162 }, { "Naranja", 255, 120, 40 }, { "Rosa", 240, 110, 170 }, { "Morado", 120, 60, 170 } },
	-- personajes para elegir (o volver a tu propio avatar de Roblox cuando quieras)
	-- piel, camiseta, pantalón, altura, sombrero y color del sombrero
	CHARACTERS = {
		{ name = "Lucía la Surfista", skin = { 234, 192, 160 }, shirt = { 0, 170, 200 }, pants = { 250, 220, 120 }, h = 1.0, hat = "gorra", hatC = { 255, 120, 40 } },
		{ name = "Marco el Mecánico", skin = { 200, 150, 110 }, shirt = { 40, 60, 120 }, pants = { 40, 60, 120 }, h = 1.05, hat = "gorra", hatC = { 200, 30, 30 } },
		{ name = "Abuela Carmen", skin = { 240, 205, 180 }, shirt = { 150, 60, 120 }, pants = { 60, 60, 70 }, h = 0.9, hat = "moño", hatC = { 200, 200, 205 } },
		{ name = "Chef Paco", skin = { 220, 175, 140 }, shirt = { 250, 250, 250 }, pants = { 30, 30, 34 }, h = 1.0, hat = "chef", hatC = { 255, 255, 255 } },
		{ name = "Vaquero Juan", skin = { 190, 140, 100 }, shirt = { 160, 50, 40 }, pants = { 50, 80, 140 }, h = 1.1, hat = "vaquero", hatC = { 130, 90, 50 } },
		{ name = "Astronauta Sol", skin = { 230, 190, 150 }, shirt = { 240, 240, 240 }, pants = { 240, 240, 240 }, h = 1.0, hat = "casco", hatC = { 250, 250, 250 } },
		{ name = "Princesa Mar", skin = { 245, 210, 190 }, shirt = { 240, 120, 180 }, pants = { 240, 120, 180 }, h = 0.95, hat = "corona", hatC = { 255, 210, 40 } },
		{ name = "Rapero Leo", skin = { 120, 80, 55 }, shirt = { 20, 20, 20 }, pants = { 90, 90, 100 }, h = 1.05, hat = "gorra", hatC = { 240, 200, 0 } },
		{ name = "Robot BS-1", skin = { 160, 165, 175 }, shirt = { 110, 115, 125 }, pants = { 80, 85, 95 }, h = 1.15, hat = "antena", hatC = { 255, 40, 40 } },
		{ name = "Pirata Rocío", skin = { 225, 180, 140 }, shirt = { 255, 255, 255 }, pants = { 40, 30, 30 }, h = 1.0, hat = "pirata", hatC = { 20, 20, 20 } },
		{ name = "Mago Merlín", skin = { 235, 200, 170 }, shirt = { 60, 40, 140 }, pants = { 60, 40, 140 }, h = 1.1, hat = "mago", hatC = { 60, 40, 140 } },
		{ name = "Deportista Ana", skin = { 160, 110, 80 }, shirt = { 42, 157, 85 }, pants = { 250, 250, 250 }, h = 1.0, hat = "cinta", hatC = { 255, 255, 255 } },
	},
	-- supermercado: comida, bebida y cosas para tu casa (los muebles aparecen en tu piso)
	SUPER = {
		{ "🍞 Pan", 2 }, { "🥛 Leche", 2 }, { "🍎 Fruta", 3 }, { "💧 Agua", 1 }, { "🍦 Helado", 3 }, { "🥘 Paella para llevar", 12 },
		{ "💐 Flores", 8 }, { "🎮 Videoconsola", 250, "consola" }, { "🪴 Planta", 30, "planta" }, { "🖼️ Cuadro", 60, "cuadro" },
		{ "🐠 Acuario", 180, "acuario" }, { "📺 TV gigante", 400, "tv" }, { "🛋️ Sofá de lujo", 350, "sofa" }, { "🎱 Billar", 600, "billar" },
	},
	HOUSE_PRICE = 2000, -- piso propio en cualquier edificio de la ciudad
	-- tasas de alcohol de la DGT (mg/l en aire espirado)
	ALCOHOL = { general = 0.25, novel = 0.15, high = 0.50, highNovel = 0.30, crime = 0.60 },
	-- normas de la DGT: límites de velocidad (km/h) y carné por puntos
	LIMITS = { city = 50, school = 30, motorway = 120, island = 90, race = 999 },
	LICENSE_POINTS = 12,
	KMH = 1.1, -- 1 stud/s = 1,1 km/h en el velocímetro
	CAMPO = { center = Vector3.new(4400, 0, -340), r = 1100 }, -- el campo: granjas, pueblo con iglesia y obra (AP-7 de peaje)
	CHURCH = Vector3.new(-420, 0, -420), -- iglesia de la ciudad
	AI_CARS = 26, -- coches que circulan solos por la ciudad
	PEDESTRIANS = 34, -- peatones por las aceras
	-- Sonidos. Los que empiezan por rbxasset:// vienen con Roblox. Para el resto: en Studio abre la Caja de herramientas,
	-- pestaña Audio, busca (por ejemplo "car engine", "car horn", "police siren", "train", "music"),
	-- clic derecho en el sonido > Copiar ID del recurso y pégalo aquí como "rbxassetid://NÚMERO".
	-- megafonía con voz: sube los mp3 de roblox/audio (tren_llegada_..., metro_salida_...) y pega aquí cada id,
	-- por ejemplo tren_llegada_fuengirola = "rbxassetid://123". El timbre es timbre_megafonia.mp3
	PA = {} :: { [string]: string },
	SOUNDS = {
		chime = "rbxasset://sounds/electronicpingshort.wav", -- aviso de megafonía
		engine = "", -- motor de coches y camiones (en bucle)
		plane = "", -- motor del avión (en bucle)
		horn = "", -- claxon (tecla G)
		siren = "", -- sirena de policía y bomberos (tecla F)
		train = "", -- tren en marcha (en bucle)
		crossing = "", -- campana del paso a nivel
		music = "", -- música de la radio del coche
		theme = "", -- música de fondo del juego (sube roblox/audio/musica_bahia_sol.mp3 y pega su id)
		fire = "", -- fuego
		tick = "rbxasset://sounds/clickfast.wav", -- intermitente
		beep = "rbxasset://sounds/electronicpingshort.wav", -- sensores de aparcamiento y avisos ADAS
		ship = "", -- bocina del crucero
		bell = "", -- campanas de la iglesia
		rain = "", -- lluvia (en bucle)
		thunder = "", -- trueno
		moto = "", -- motor de moto (en bucle)
		cow = "", -- vaca
		dog = "", -- perro
		crash = "", -- choque (roblox/audio/choque.mp3)
		belt = "", -- aviso del cinturón
		navidad = "", -- música de Navidad (roblox/audio/musica_navidad.mp3)
		campanada = "", -- campanada del reloj en Nochevieja (roblox/audio/campanada.mp3)
		fireworks = "", -- fuegos artificiales (roblox/audio/fuegos_artificiales.mp3)
	},
}
-- modo Navidad: "auto" (del 20 de noviembre al 7 de enero), true (siempre) o false (nunca)
Config.NAVIDAD = "auto" :: any
-- UserId de administradores extra (el creador del juego ya lo es siempre)
Config.ADMINS = {} :: { number }

return Config
