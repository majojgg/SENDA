# Aurora · mis 2 pantallas

**Aurora Zhuma** · Líder de IA y datos; relación con el cliente

| # | Pantalla | Archivo | API que consume | Cómo abrirla |
|---|---|---|---|---|
| 1 | **Sesión con el tutor** | `sesion_tutor_screen.dart` | `GET /chat/historial y POST /chat` | Se abre sola al entrar a «Aurora: mis 2 pantallas». |
| 2 | **Mini retos** | `mini_retos_screen.dart` | `GET /retos y POST /retos/resultado` | Desde el menú «Aurora: mis 2 pantallas» o directo con `aurora2`. |

Widgets principales: pantalla 1 → ListView de burbujas, TextField, IconButton.filled, botones de respuesta rápida, indicador «Brote está escribiendo…» (AnimationController). Pantalla 2 → Barra de progreso, tarjetas de opciones con InkWell, barras de resultado por tipo RIASEC.

> Los datos son de ejemplo y vienen de una **API simulada** (`app/assets/api/*.json`). No necesitas internet ni backend.

---

## 1. Preparar tu computadora (una sola vez)

1. Instala **Flutter** y **Android Studio** (o las herramientas de línea de comandos de Android). Comprueba con `flutter doctor`.
2. Baja el proyecto:

```bash
git clone https://github.com/majojgg/SENDA.git
cd SENDA/app
flutter pub get
```

Si ya lo tienes clonado, antes de empezar siempre: `git pull`.

## 2. Preparar tu teléfono Android

1. Ajustes → Acerca del teléfono → toca 7 veces **Número de compilación**.
2. Ajustes → Opciones de desarrollador → activa **Depuración USB**.
3. Conecta el cable USB y acepta «¿Permitir depuración USB?».
4. En la PC: `flutter devices`. Tu teléfono debe aparecer en la lista.

## 3. Correr tus pantallas

```bash
cd SENDA/app
flutter run --dart-define=PANTALLA=aurora     # menú «Aurora: mis 2 pantallas»
flutter run --dart-define=PANTALLA=aurora1    # solo la pantalla 1: Sesión con el tutor
flutter run --dart-define=PANTALLA=aurora2    # solo la pantalla 2: Mini retos
```

Sin `--dart-define` se abre la portada con los tres integrantes. Si tienes varios dispositivos, agrega `-d <id>` (el id sale en `flutter devices`).

## 4. Los 4 estados de cada pantalla

El ícono del **frasco** (arriba a la derecha) cambia el modo de la API: *Con datos*, *Carga lenta (4 s)*, *Error de conexión* y *Sin datos (vacío)*. El modo es el mismo para todas las pantallas; al terminar vuelve a «Con datos».

**Pantalla 1 · Sesión con el tutor**

| Estado | Cómo mostrarlo en el teléfono |
|---|---|
| Carga | Al abrir aparece «Brote está escribiendo…», o frasco → «Carga lenta (4 s)» |
| Con datos | Frasco → «Con datos»: conversación de la sesión 4. Toca una opción o escribe |
| Error | Con datos, frasco → «Error de conexión» y toca una opción: sale la burbuja con «Reintentar». Luego frasco → «Con datos» y «Reintentar» |
| Vacío | Frasco → «Sin datos (vacío)»: sale el saludo inicial y «¡Estoy listo!» |

**Pantalla 2 · Mini retos**

| Estado | Cómo mostrarlo en el teléfono |
|---|---|
| Carga | Al abrir (círculo girando) o frasco → «Carga lenta (4 s)» |
| Con datos | Frasco → «Con datos»: responde los 4 retos y mira el resultado |
| Error | Frasco → «Error de conexión» (o ponlo antes del último reto): sale «Reintentar» |
| Vacío | Frasco → «Sin datos (vacío)»: «Hoy no hay retos nuevos» |

## 5. Capturas (8 en total: 4 por pantalla)

Toma la captura en el teléfono (encendido + bajar volumen) y pásala a la PC. Guárdalas en `docs/capturas/` con **estos nombres exactos**:

```
aurora_1_carga.png   aurora_1_error.png   aurora_1_vacio.png   aurora_1_datos.png
aurora_2_carga.png   aurora_2_error.png   aurora_2_vacio.png   aurora_2_datos.png
```

## 6. Video en tu teléfono (1 a 2 minutos)

Graba con el **grabador de pantalla** de tu Android (desliza el panel de arriba → «Grabar pantalla»). Guion sugerido:

1. Di tu nombre y muestra el teléfono con la app corriendo (`flutter run` en la PC se ve de fondo si puedes).
2. Pantalla 1: muestra *con datos*, luego cambia con el frasco a *carga*, *error* (toca «Reintentar») y *vacío*. Di qué API consume.
3. Pantalla 2: lo mismo.
4. Cierra diciendo qué parte del proyecto es tuya.

Sube el video a Google Drive o YouTube (no listado), copia el enlace y pégalo en el informe (`VIDEOS` en `docs/informe/generar_informe.py`, o directo en el Word). **Graba también un video de respaldo** por si algo falla en la presentación.

## 7. Para la defensa (el docente pregunta por tu pantalla)

- Qué widgets usé y por qué: `ListView.separated`, `TextField`, burbujas con `Container`, `AnimationController` para los puntos.
- Cómo consumo la API: `ChatService` (historial + envío) y `RetosService`; el tutor real será Claude (Haiku) detrás de Cloud Functions, nunca desde la app.
- Por qué la app avisa «Brote es una IA. A la IA solo llega texto anónimo»: LOPDP y política de Anthropic para menores.
- Qué toma el proyecto de otras materias en mi parte: Inteligencia Artificial (tutor socrático con prompts) y Minería de Datos (los retos confirman el perfil RIASEC).

## 8. Subir tus cambios

```bash
git pull
git add docs/capturas app/lib/screens/aurora
git commit -m "Aurora: capturas y ajustes de mis 2 pantallas"
git push
```
