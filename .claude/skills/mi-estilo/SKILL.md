---
name: mi-estilo
description: Estilo de edición de video aprobado por la usuaria (reels verticales en español, estética rosa pastel/crema/vino, títulos sans + script, ritmo rápido, música continua). Úsalo SIEMPRE que edites, montes, subtitules, animes o exportes un video para ella, con Remotion, HyperFrames, FFmpeg o cualquier otra herramienta.
---

# Mi estilo de edición

Hoja de marca aprobada, destilada de 7 reels de referencia. Es la base de todos los videos. Se permiten variaciones según el estilo y el contenido de cada video, pero lo marcado como **Base** se cumple siempre.

Valores exactos en formato máquina: `tokens.json` (en esta carpeta). Úsalos directamente en Remotion/HyperFrames.
Hoja visual: https://claude.ai/artifact/4D9SBKAkupdK8VSC9Nv6Vt

## Base (siempre)

1. **Formato:** vertical 1080 × 1920, 30 fps, H.264 + AAC, pantalla completa sin bordes.
2. **Paleta:** rosa pastel `#F4BCD6` + blanco `#FFFFFF` siempre; crema `#FCEEB5` para títulos en sans gruesa; vino `#671E24` como acento. Nada de colores saturados ajenos a la paleta.
3. **Título gancho** visible desde el fotograma 0, centrado en la banda y = 150–580 px.
4. **Mezcla tipográfica:** palabra fuerte en sans gruesa + complemento en cursiva/script (ej. "ÁRBOLES / *de navidad*", "tu video / CASI LISTO").
5. **Ritmo:** algo cambia en pantalla cada 1,5–2,5 s (corte, B-roll o texto nuevo). Nunca más de ~3 s sin cambio.
6. **Música continua** de principio a fin, sin silencios.
7. **Voz desde el segundo 0**, sin intro ni logo, pausas y respiraciones recortadas (queda a 3,3–3,8 palabras/s).
8. **Adornos:** pocas estrellas ★ y brillos pequeños, blancos o crema, alrededor del título.
9. **Volumen final:** −14 LUFS integrado (`ffmpeg -af loudnorm=I=-14:TP=-1.5:LRA=11`).

## Color

| Token | Hex | Uso |
|---|---|---|
| Rosa pastel | `#F4BCD6` (alt. `#F9C7DE`) | Títulos principales, cajas de etiqueta |
| Crema mantequilla | `#FCEEB5` (clara `#FEFAD6`) | Títulos en sans gruesa / display en arco, precios |
| Vino | `#671E24` | Texto sobre rosa, palabra de énfasis, checks, títulos script elegantes |
| Blanco | `#FFFFFF` | Textos de apoyo, estrellas, píldora de subtítulo, notas de papel |
| Sombra marrón | `#5A3A33` | Sombra dura bajo títulos crema, 4–6 px hacia abajo, sin blur. Nunca negro puro |
| Resaltador | fondo `#F6C9D8`, texto `#7C1E3A` | Palabra clave dentro del subtítulo píldora |

**Gradación:** cálida y luminosa (pieles rosadas, blancos limpios, luz ámbar). Sin filtros fríos ni contraste duro. Blanco y negro solo para un "recuerdo / toma fallida" de 2–3 s.

## Tipografía (Google Fonts, tamaños para 1080 px de ancho)

| Rol | Fuente | Tamaño | Uso |
|---|---|---|---|
| A · Sans gruesa | Poppins ExtraBold 800 | 120–200 px, interlineado 0,95 | Palabra principal, crema o rosa |
| B · Display en arco | Rubik Black 900 | 130–170 px, arco ±15° | Títulos de sección, crema + sombra marrón |
| C · Serif cursiva | Playfair Display Bold Italic | 70–110 px | Complemento, o vino sobre caja rosa |
| D · Script | Yellowtail | 90–130 px | Complemento elegante, blanco o rosa |
| E · Manuscrita | Caveat Bold | 50–70 px | Notas, listas, comentarios "a mano" |
| F · Apoyo | Inter SemiBold 600 | 40–48 px | Antetítulos, conectores, subtítulos |

Jerarquía: palabra principal 100 % → complemento ~55–65 % → antetítulo/conector ~30 %.
Si la usuaria entrega archivos de sus fuentes exactas de CapCut/Instagram, sustituyen a estas.

## Composición

- Títulos: centrados, y = 150–580 px, ancho máx. ~900 px.
- Persona: encuadre medio, cabeza en el tercio central. El texto nunca tapa la cara.
- Subtítulo / texto de voz: y ≈ 1380 px.
- Libres: últimos 350 px abajo (interfaz de Instagram) y ~120 px a la derecha a media altura.
- Stickers y fotos pequeñas: esquinas del tercio superior, giradas 5–12°.

## Subtítulos

- **Por defecto: palabras clave sueltas.** Solo 1–4 palabras importantes de lo que se dice, 1–2,5 s cada bloque, entrada con pop o letra por letra, combinadas con la mezcla sans + script.
- **Píldora blanca** en videos a cámara de más de 45 s, o cuando el contenido lo pida: fondo blanco, radio completo, padding 14 × 26 px, sombra suave, Inter SemiBold 44 px `#2B1A1D`, palabra clave resaltada (`#F6C9D8` / `#7C1E3A`), 2–5 palabras por bloque, cambio en el corte de frase.
- Transcribir con whisper.cpp (`-l es`, modelo `ggml-small` o superior) y revisar nombres propios y marcas a mano.

## Cortes y ritmo

- Duración: con voz 30–45 s; solo música 10–12 s.
- Corte seco por defecto.
- B-roll de 0,8–2 s que ilustre literalmente lo que se dice.
- Gancho opcional con montaje rápido: planos de 0,3–0,5 s en los primeros 2,5 s, bajo un título fijo.
- **Zooms:** punch-in 100 % → 115–125 % en un corte para enfatizar una frase; push-in lento ~5 % en planos de producto de más de 2 s; ningún zoom en planos fijos estéticos.

## Motion graphics (en fotogramas a 30 fps)

Recursos frecuentes, úsalos según el contenido:
- **Pop de título:** escala 60 % → 108 % → 100 % en 8–10 fotogramas, rebote suave.
- **Palabra a palabra:** cada palabra entra 3–4 fotogramas después de la anterior.
- **Máquina de escribir:** 1 letra cada 2 fotogramas, cursor "|" parpadeando.
- **Texto en arco** (±15°) para títulos de sección en mayúsculas.
- **Lista con checks:** tarjeta blanca o texto sobre imagen; cada ítem se marca al decirlo.
- **Marco de móvil:** video dentro de un iPhone sobre fondo desenfocado (opcional moño de regalo).
- **Recortes flotantes:** producto recortado que sale del plano; miniaturas de memes/películas en esquinas.

Recursos ocasionales (aparecieron en un solo video; úsalos solo cuando encajen claramente con el contenido):
- Destello blanco de 2–3 fotogramas al 70 % entre planos del gancho.
- Selección con cursor: imagen oscurecida, un cursor dibuja un rectángulo azul y revela el plano siguiente (~1,5 s).
- Antes / después en 3 franjas con "ANTES" / "DESPUÉS" a máquina sobre negro.
- Barra de progreso tipo "Work in progress".
- Sobre rosa que se abre y revela el título de una serie.
- Blanco y negro 2–3 s; collage 2×2 de clips antiguos.

## Audio

- Música pop alegre / de tendencia en loop, sin cortes audibles; en videos sin voz, una canción reconocible.
- Bajo la voz, música ~18–22 dB por debajo; la voz siempre manda.
- Voz cercana y directa ("Amigas", "Chicas de…", "Girls").
- Efectos de sonido escasos: whoosh en revelaciones de producto y en el antes/después. Nunca en cada texto.
- Masterizar a −14 LUFS.

## Estructura (video de ~35 s)

1. **Gancho (0–3 s):** pregunta o promesa en título grande ("¿Qué me hice en el cabello?", "cómo insultar…"), voz desde 0,0 s.
2. **Desarrollo:** un bloque por idea (3–6 s), cada uno con su título de sección ("ÁRBOLES de navidad", "OPCIONES para regalar"); listas cuando hay pasos.
3. **Cierre (últimos ~5 s):** pregunta al público ("¿me quedo rubia o qué?") o dato de lugar/precio ("¡YA DISPONIBLE! · TIENDA – LUGAR").

## Nunca

- Marcas de agua de herramientas (p. ej. "clideo.com").
- Texto sobre la cara o en la zona inferior de 350 px.
- Negro puro como sombra de texto; colores fuera de la paleta.
- Intros, logos al inicio o silencios.

## Flujo de trabajo

1. `source ~/video-tools/env.sh` (si falta, `bash setup.sh` en la raíz del repo).
2. Transcribir el audio con whisper.cpp y marcar las palabras clave.
3. Cortar pausas con FFmpeg; montar en Remotion o HyperFrames con los valores de `tokens.json`.
4. Render 1080 × 1920 @ 30 fps, normalizar a −14 LUFS.
5. Revisar con fotogramas (`ffmpeg ... tile`) que se cumplen las reglas Base antes de entregar.

Las referencias originales están en `referencias/` (fuera de git).
