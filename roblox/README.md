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

## Edad, ciclomotor, robos y persecuciones

- Roblox no le da al juego la edad del jugador. Por eso, antes del primer examen, cada jugador declara su edad una sola vez, con un aviso de que debe ser la de su cuenta.
  - Menos de 16 años: ningún permiso.
  - 16 o 17 años: solo el de ciclomotor (AM).
  - 18 o más: todos.
  - El administrador puede cambiarla.
- Nuevo vehículo: ciclomotor (máximo 45 km/h). Pide permiso AM; también vale con el A o el B. Tiene examen práctico ($100), está a la venta en el concesionario y hay ciclomotores aparcados en el parking.
- Cada vehículo lleva encima un cartel con su tipo oficial, el permiso que pide y de quién es: libre, de un vecino, de otro jugador u oficial. Al subir, el cuadro muestra "Estás conduciendo: …".
- Robos:
  - el coche de otro jugador o uno aparcado de un vecino: 2 estrellas;
  - un vehículo oficial sin ser de ese cuerpo: 3 estrellas.
  - Al dueño le llega un aviso.
- Patrullas automáticas: persiguen al buscado por las calles (girando en los cruces) y fuera de la ciudad van directas a por él. Salen 1, 2 o 3 patrullas según las estrellas. Si te alcanzan y estás parado o a pie, vas al calabozo.

## 🎄 Modo Navidad
- **Cuenta atrás** arriba a la derecha (pulsa en ella para ver las novedades): Navidad (25 dic), Año Nuevo y Reyes (6 ene), con la hora de España.
- **Polo Norte** (☰ ▸ Viajar ▸ Isla Polo Norte): Papá Noel delante de su casa, el trineo con 8 renos y Rudolph volando en círculos, otro trineo aparcado para fotos, la gran montaña de regalos y nieve.
- **Reyes Magos** en la plaza del Ayuntamiento: carpa con seguridad. Se pide cita en el mostrador (o en el panel de novedades). Cuando te toca, te avisa; pulsas «Ir ahora» y seguridad te lleva dentro. Tienes **1 minuto**: es como un cómic, eliges A/B/C/D, pides tu regalo y te haces una foto. Igual con Papá Noel en el Polo Norte.
- **Nochevieja**: la bola del reloj del Ayuntamiento baja en los últimos 15 s, suenan las 12 campanadas (una cada 3 s) y te comes las uvas con la tecla **U**. Con las 12 uvas ganas $120. Luego fuegos artificiales.
- **Navidad**: Papá Noel vuela sobre la plaza y deja regalos bajo el árbol ($300 cada uno). **Reyes**: $500 y lo que pediste en la carta (y carbón dulce si dijiste que te portaste «regular»).
- `Config.NAVIDAD = "auto"` (del 20 de noviembre al 7 de enero), `true` (siempre) o `false` (nunca).
- Como creador puedes probarlo ya: en el panel de novedades salen los botones 🧪 navidad / nochevieja / reyes, que ponen la fiesta a 20 segundos.

## 🏗️ Poner tus propios edificios
1. Al darle a ▶ Play en Studio, la salida (Output) muestra «🏗️ Parcelas de Bahía Sol…» con el nombre de cada edificio (Ayuntamiento, BANCO DEL SOL, Portal 1, Portal 2…).
2. Diseña tu edificio (o cógelo de la Toolbox) y agrúpalo en un **Model** (Ctrl+G).
3. Ponle de nombre exactamente el de la parcela, por ejemplo `BANCO DEL SOL`.
4. Arrástralo a **ServerStorage** dentro de una carpeta llamada `EdificiosReales`.
5. Al jugar, el juego quita la fachada generada, pone la tuya del mismo tamaño en el mismo sitio y **conserva el interior** (ventanillas, mostradores, telefonillo…). Los scripts que traiga el modelo se borran por seguridad.

## 🚗 Poner tus propios coches
- Carpeta `ServerStorage/CochesPropios`. Nombra el Model como el estilo (`sedan`, `deportivo`, `suv`…) o el tipo (`car`, `moto`, `truck`, `bus`, `moped`…).
- Todos los coches, los que ya hay y los que añadas, reciben solos: conducción, luces, intermitentes, ADAS, cinturón, límites, choques, etiqueta con el tipo y el dueño, y se reducen al tamaño del carril.

## 🔊 Subir los sonidos
Roblox no deja meter mp3 dentro del archivo: hay que subirlos (Studio ▸ Ver ▸ Gestor de recursos ▸ Importar, o create.roblox.com ▸ Audio), copiar el id y pegarlo en `src/shared/Config.luau` como `"rbxassetid://NÚMERO"`.

| Archivo en `roblox/audio/` | Clave en Config |
|---|---|
| motor_coche.mp3 | `SOUNDS.engine` |
| motor_moto.mp3 | `SOUNDS.moto` |
| motor_avion.mp3 | `SOUNDS.plane` |
| claxon.mp3 | `SOUNDS.horn` |
| sirena.mp3 | `SOUNDS.siren` |
| choque.mp3 | `SOUNDS.crash` |
| tren_marcha.mp3 | `SOUNDS.train` |
| campana_paso_nivel.mp3 | `SOUNDS.crossing` |
| campana_iglesia.mp3 | `SOUNDS.bell` |
| lluvia.mp3 | `SOUNDS.rain` |
| aviso_cinturon.mp3 | `SOUNDS.belt` |
| musica_bahia_sol.mp3 | `SOUNDS.theme` |
| musica_navidad.mp3 | `SOUNDS.navidad` |
| campanada.mp3 | `SOUNDS.campanada` |
| fuegos_artificiales.mp3 | `SOUNDS.fireworks` |
| timbre_megafonia.mp3 | `PA.timbre_megafonia` |
| tren_llegada_*.mp3, tren_salida_*.mp3, metro_*.mp3 | `PA.<nombre del archivo sin .mp3>` (por ejemplo `PA.tren_llegada_fuengirola`) |

`motor_camion.mp3` es para camiones y autobuses si quieres cambiar `SOUNDS.engine` por otro distinto en el futuro.

## Otras novedades de este lote
- **Metro subterráneo** M1 y M2 (4 estaciones, nunca choca: va por su túnel a -40). Bocas de metro con la «M» en la calle.
- **Túnel de la Sierra**: el tren pasa por dentro de una montaña.
- Trenes más rápidos y paradas más cortas; megafonía con timbre y voz.
- Deuda máxima de $200; al día siguiente la ayuda diaria la paga y te deja $25.
- Choques: todos los vehículos tienen caja de choque y los coches ya no se suben unos encima de otros.
- Cuadro de mandos más pequeño; la tecla **N** lo esconde o lo enseña.
