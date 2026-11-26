# María · mis 2 pantallas

**María Guanca** · Líder de la app

| # | Pantalla | Archivo | API que consume | Cómo abrirla |
|---|---|---|---|---|
| 1 | **Mis carreras** | `mis_carreras_screen.dart` | `GET /perfil/{codigo}` | Se abre sola al entrar a «María: mis 2 pantallas». |
| 2 | **Ficha de carrera** | `ficha_carrera_screen.dart` | `GET /carreras/{id}` | Desde «Mis carreras» toca una carrera del top 3 (o ábrela directo con `maria2`). |

Widgets principales: pantalla 1 → Radar RIASEC con fl_chart (RadarChart), top 3 en Cards con LinearProgressIndicator, RefreshIndicator. Pantalla 2 → ListView, Cards, fila de datos (afinidad, semestres, perfil ideal), lista con checks, RefreshIndicator.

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
flutter run --dart-define=PANTALLA=maria     # menú «María: mis 2 pantallas»
flutter run --dart-define=PANTALLA=maria1    # solo la pantalla 1: Mis carreras
flutter run --dart-define=PANTALLA=maria2    # solo la pantalla 2: Ficha de carrera
```

Sin `--dart-define` se abre la portada con los tres integrantes. Si tienes varios dispositivos, agrega `-d <id>` (el id sale en `flutter devices`).

## 4. Los 4 estados de cada pantalla

El ícono del **frasco** (arriba a la derecha) cambia el modo de la API: *Con datos*, *Carga lenta (4 s)*, *Error de conexión* y *Sin datos (vacío)*. El modo es el mismo para todas las pantallas; al terminar vuelve a «Con datos».

**Pantalla 1 · Mis carreras**

| Estado | Cómo mostrarlo en el teléfono |
|---|---|
| Carga | Entra a la pantalla (se ve el círculo girando) o frasco → «Carga lenta (4 s)» |
| Con datos | Frasco → «Con datos»: radar y top 3 |
| Error | Frasco → «Error de conexión»: sale el mensaje y el botón «Reintentar». Luego frasco → «Con datos» y toca «Reintentar» |
| Vacío | Frasco → «Sin datos (vacío)»: sale «Completa tu primera sesión» |

**Pantalla 2 · Ficha de carrera**

| Estado | Cómo mostrarlo en el teléfono |
|---|---|
| Carga | Frasco → «Carga lenta (4 s)» y vuelve a entrar |
| Con datos | Toca Arquitectura (o Psicología) en «Mis carreras» |
| Error | Frasco → «Error de conexión» → «Reintentar» |
| Vacío | Toca «Ingeniería Ambiental» (todavía no tiene ficha) o frasco → «Sin datos» |

## 5. Capturas (8 en total: 4 por pantalla)

Toma la captura en el teléfono (encendido + bajar volumen) y pásala a la PC. Guárdalas en `docs/capturas/` con **estos nombres exactos**:

```
maria_1_carga.png   maria_1_error.png   maria_1_vacio.png   maria_1_datos.png
maria_2_carga.png   maria_2_error.png   maria_2_vacio.png   maria_2_datos.png
```

## 6. Video en tu teléfono (1 a 2 minutos)

Graba con el **grabador de pantalla** de tu Android (desliza el panel de arriba → «Grabar pantalla»). Guion sugerido:

1. Di tu nombre y muestra el teléfono con la app corriendo (`flutter run` en la PC se ve de fondo si puedes).
2. Pantalla 1: muestra *con datos*, luego cambia con el frasco a *carga*, *error* (toca «Reintentar») y *vacío*. Di qué API consume.
3. Pantalla 2: lo mismo.
4. Cierra diciendo qué parte del proyecto es tuya.

Sube el video a Google Drive o YouTube (no listado), copia el enlace y pégalo en el informe (`VIDEOS` en `docs/informe/generar_informe.py`, o directo en el Word). **Graba también un video de respaldo** por si algo falla en la presentación.

## 7. Para la defensa (el docente pregunta por tu pantalla)

- Qué widgets usé y por qué: `ListView`, `Card`/`TarjetaSenda`, `LinearProgressIndicator`, `RadarChart` (fl_chart), `RefreshIndicator`.
- Cómo consumo la API: `PerfilService` y `FichaService` llaman con `package:http`; un `MockClient` responde con JSON de `app/assets/api/`.
- Cómo manejo los 4 estados: un `enum _Estado` (cargando, error, vacío, datos) y un `setState` en `_cargar()`.
- Qué toma el proyecto de otras materias en mi parte: Estructura de Datos (tabla hash para buscar fichas por id, heap para el top 3) y Minería de Datos (los puntajes RIASEC y la afinidad).

## 8. Subir tus cambios

```bash
git pull
git add docs/capturas app/lib/screens/maria
git commit -m "María: capturas y ajustes de mis 2 pantallas"
git push
```
