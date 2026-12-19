# Bahía Sol para Roblox Studio

Versión de Bahía Sol hecha para Roblox. Todo el mundo (isla, ciudad, tren, coches) se crea con scripts al darle a **Play**, así que el archivo pesa muy poco.

## Cómo abrirlo
1. Abre **Roblox Studio**.
2. *Archivo → Abrir desde archivo…* y elige `BahiaSol.rbxlx`.
3. Pulsa **Play** (F5). Tarda unos segundos en construir la isla.
4. Para subirlo a Roblox: *Archivo → Publicar en Roblox*.

## Qué hay en esta primera versión
- Isla con playa, mar, palmeras y árboles.
- Ciudad de 5×5 manzanas con calles, líneas, farolas que se encienden de noche, Ayuntamiento con plaza y fuente, parque y edificio de TV Bahía Sol.
- Tren de cercanías blanco y rojo (cabina roja en los dos extremos), doble vía en anillo, 6 estaciones con andén al lado de la vía (sin tocar el tren), marquesinas, bancos, carteles rojos y línea amarilla.
- 4 trenes automáticos (L1–L4): paran a 0 m en cada estación, abren solo las puertas del lado del andén y avisan en español e inglés. Si vas sentado ganas $10 en cada estación.
- Coches que se conducen: E para subir, W/S/A/D, Espacio para bajar. Logo pequeñito en un lado.
- Ciclo de día y noche (12 minutos).

## Logo de Bahía Sol
1. En Studio: *Ver → Administrador de recursos → Importar* y sube `logo.webp` (pásalo antes a PNG).
2. Clic derecho en la imagen → *Copiar ID del recurso*.
3. Abre `ReplicatedStorage → Shared → Config` y pon el ID en `LOGO_ID`, por ejemplo `"rbxassetid://1234567890"`.

## Para programadores
El código está en `src/` y se puede sincronizar con [Rojo](https://rojo.space): `rojo build default.project.json -o BahiaSol.rbxlx` o `rojo serve`.
