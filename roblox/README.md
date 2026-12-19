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

## Novedades (lote grande)

- **Conducción real**: luces de posición, cruce y carretera (L), intermitentes (Q/E), warning (Z), cinturón (B), claxon (G), sirena (F), crucero (C).
- **ADAS en todos los coches**: ISA, AEB, LKA, ACC, BSM, sensores de aparcamiento, detector de fatiga, eCall, ESS, ABS y ESP.
- **Normas DGT**: radar con el cuadro de sanciones, semáforo en rojo, cinturón, móvil, distancia de seguridad, sentido contrario, luces de noche e intermitente. Carné por puntos: 8 de novel y hasta 15.
- **Jefatura Provincial de Tráfico**: cita previa, examen teórico de 30 preguntas, práctico con profesor y examinador, permisos B, A, C y D, cursos de recuperación de puntos, seguridad y sala de control.
- **Sitios**: hotel, escuela, hospital, cuartel de la Guardia Civil y del SWAT con helipuerto, concesionario y taller, puerto con lanchas y crucero, portales con telefonillo, cámara y piso por dentro, iglesias con campanas y misa.
- **El campo** por la AP-7 de peaje: granjas, animales, tractores, obra con grúa y aerogeneradores.
- **Islas** unidas por las autovías A-1 a A-4, mini circuito, polideportivo y plaza de toros.
- **Profesiones**: gratis, con dinero del juego o con Robux, con 10 minutos de prueba gratis.
- **12 personajes** para elegir, o vuelve a tu propio avatar.
- **Teléfono**: 112, mensajes, fotos, radio y TV en directo.
- **Tiempo**: lluvia y tormentas.
- **Pantalla de carga** con historia y tutorial.

### Cobrar con Robux

1. En el Creator Dashboard, entra en tu juego > Monetización.
2. Crea un **pase** para cada profesión de Robux (Guardia Civil, SWAT, Piloto de helicóptero).
3. Pega el número de cada pase en `pass` dentro de `src/shared/Config.luau`, en la parte de JOBS. Precios sugeridos: 149, 249 y 199 Robux.
4. Para vender dinero del juego, crea **productos para desarrolladores** y pega sus números en `ROBUX_MONEY`.
5. Para que se guarde la partida, activa en Studio: Configuración del juego > Seguridad > "Permitir acceso de Studio a los servicios de API".

## Administrador

El creador del juego (y, en Roblox Studio, quien lo prueba) es administrador automáticamente:

- Conduce cualquier vehículo sin carnet y sin perder el permiso por puntos. Si quiere sacarse el carnet, el teórico se le da por válido hasta con 9 fallos (al resto de jugadores, 3 como máximo). El práctico lo tiene que hacer y pagar igual que todos.
- Los demás jugadores pueden conducir sin carnet, pero cada 90 s reciben una multa de $500; el dinero puede quedar en negativo (deuda).
- Permisos: A moto, B coche, C camión, D autobús y P piloto (avión y helicóptero). Cada práctico tiene tasa: A $150, B $200, C $400, D $500, P $900.
- En el examen teórico ve el botón **👁 Ver respuesta**, que marca la respuesta correcta. El servidor solo manda las respuestas al administrador; el resto de jugadores necesita aprobar el teórico y el práctico.
- Para añadir más administradores, pon su UserId en `Config.ADMINS` (`src/shared/Config.luau`).

## Señales y carreteras

- Señales oficiales españolas dibujadas con piezas, sin subir imágenes (`src/server/Signs.luau` y `src/shared/SignArt.luau`): STOP, ceda el paso, velocidad máxima, fin de límite, prohibiciones, peligro (niños, semáforos, glorieta, paso a nivel, animales…), autopista, autovía, fin, paso de peatones, parking, poblado, hospital y peaje.
- Límites según la vía: ciudad 50, zona escolar 30, carretera 90, autovías A-1 a A-4 y autopista AP-7 120. Camiones 90 y autobuses 100 en autovía, y 80 en carretera. El cuadro muestra el nombre de la vía.
- Tráfico automático en autovías y autopista: turismos a 108–118 km/h y camiones a 85 km/h por el carril derecho. Frenan si hay alguien delante.
- El examen teórico incluye preguntas con la señal dibujada, todas con el mismo tamaño de letra. Antes de empezar, la examinadora da instrucciones. Dura 15 minutos y se puede entregar a partir del minuto 10.
