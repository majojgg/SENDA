# Steven · mis 2 pantallas

**Steven Chininin** · Líder de backend y seguridad; Scrum Master

| # | Pantalla | Archivo | API que consume | Cómo abrirla |
|---|---|---|---|---|
| 1 | **¿Dónde estudiar?** | `donde_estudiar_screen.dart` | `GET /ofertas?carrera=…&presupuesto=…&tipo=…&modalidad=…` | Se abre sola al entrar a «Steven: mis 2 pantallas». |
| 2 | **Detalle de institución** | `detalle_oferta_screen.dart` | `GET /ofertas/{id}` y `POST /ofertas/{id}/guardada` | Desde «¿Dónde estudiar?» toca una institución (o ábrela directo con `steven2`). |

Widgets principales: pantalla 1 → DropdownButtonFormField, Slider, FilterChip, ListView de Cards, esqueleto con shimmer. Pantalla 2 → ListView, Cards, filas con ícono, esqueleto con shimmer, RefreshIndicator.

> Los datos son de ejemplo y vienen de una **API simulada** (`app/assets/api/*.json`). No necesitas internet ni backend.

## GPE S4 · Navegación y estado (cómo probarlo)

1. `flutter run --dart-define=PANTALLA=steven1` y toca una institución (dos toques rápidos abren un solo detalle).
2. En el detalle toca **Guardar en mis opciones**: el botón muestra «Guardando…» y queda deshabilitado.
3. Vuelve con la flecha o con el gesto atrás: la tarjeta muestra «En mis opciones» y sale el SnackBar en la lista.
4. Gira el teléfono en el detalle: lo guardado se conserva (vive en el `State` de la pantalla).
5. Frasco → «Carga lenta (4 s)», abre un detalle y vuelve antes de que cargue: no hay errores en la terminal.

Dónde vive cada dato: la lista de ofertas vive en el `State` de «¿Dónde estudiar?»; la oferta que se está viendo
(y si está guardada) vive en el `State` del detalle; «enviando» vive solo en el botón `_BotonGuardar`.
El detalle devuelve la oferta con `Navigator.pop`, y la lista la reemplaza por `id` en su `setState`.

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
flutter run --dart-define=PANTALLA=steven     # menú «Steven: mis 2 pantallas»
flutter run --dart-define=PANTALLA=steven1    # solo la pantalla 1: ¿Dónde estudiar?
flutter run --dart-define=PANTALLA=steven2    # solo la pantalla 2: Detalle de institución
```

Sin `--dart-define` se abre la portada con los tres integrantes. Si tienes varios dispositivos, agrega `-d <id>` (el id sale en `flutter devices`).

## 4. Los 4 estados de cada pantalla

El ícono del **frasco** (arriba a la derecha) cambia el modo de la API: *Con datos*, *Carga lenta (4 s)*, *Error de conexión* y *Sin datos (vacío)*. El modo es el mismo para todas las pantallas; al terminar vuelve a «Con datos».

**Pantalla 1 · ¿Dónde estudiar?**

| Estado | Cómo mostrarlo en el teléfono |
|---|---|
| Carga | Al abrir se ven las tarjetas «esqueleto» (shimmer), o frasco → «Carga lenta (4 s)» |
| Con datos | Frasco → «Con datos»: 15 opciones ordenadas por distancia |
| Error | Frasco → «Error de conexión»: «Sin conexión» y «Reintentar» |
| Vacío | Carrera «Marketing» y presupuesto hasta USD 1.500: «No hay ofertas con ese presupuesto» (también frasco → «Sin datos») |

**Pantalla 2 · Detalle de institución**

| Estado | Cómo mostrarlo en el teléfono |
|---|---|
| Carga | Frasco → «Carga lenta (4 s)» y toca una institución |
| Con datos | Toca «UIDE · Loja – Psicología Clínica»: USD 14.811,12 y bus de USD 3 a 11 |
| Error | Frasco → «Error de conexión» y toca una institución → «Reintentar» |
| Vacío | Frasco → «Sin datos (vacío)» y toca una institución: «Esta oferta ya no está disponible» |

## 5. Capturas (8 en total: 4 por pantalla)

Toma la captura en el teléfono (encendido + bajar volumen) y pásala a la PC. Guárdalas en `docs/capturas/` con **estos nombres exactos**:

```
steven_1_carga.png   steven_1_error.png   steven_1_vacio.png   steven_1_datos.png
steven_2_carga.png   steven_2_error.png   steven_2_vacio.png   steven_2_datos.png
```

## 6. Video en tu teléfono (1 a 2 minutos)

Graba con el **grabador de pantalla** de tu Android (desliza el panel de arriba → «Grabar pantalla»). Guion sugerido:

1. Di tu nombre y muestra el teléfono con la app corriendo (`flutter run` en la PC se ve de fondo si puedes).
2. Pantalla 1: muestra *con datos*, luego cambia con el frasco a *carga*, *error* (toca «Reintentar») y *vacío*. Di qué API consume.
3. Pantalla 2: lo mismo.
4. Cierra diciendo qué parte del proyecto es tuya.

Sube el video a Google Drive o YouTube (no listado), copia el enlace y pégalo en el informe (`VIDEOS` en `docs/informe/generar_informe.py`, o directo en el Word). **Graba también un video de respaldo** por si algo falla en la presentación.

## 7. Para la defensa (el docente pregunta por tu pantalla)

- Qué widgets usé y por qué: `DropdownButtonFormField`, `Slider`, `FilterChip`, `ListView`, `Shimmer` para la carga.
- Cómo consumo la API: `OfertasService` (lista filtrada y detalle). El filtro de presupuesto y el orden por distancia los hace la «API» (hoy simulada; en Fase II, una Cloud Function).
- De dónde salen los datos: dataset D4 (sitios oficiales de cada institución, consultados en nov-2026); lo que no se publica se muestra como «consultar».
- Qué toma el proyecto de otras materias en mi parte: Ingeniería de Software (contratos de la API, historias de usuario HU4) y Redes (HTTPS, reglas de seguridad de Firestore).

## 8. Subir tus cambios

```bash
git pull
git add docs/capturas app/lib/screens/steven
git commit -m "Steven: capturas y ajustes de mis 2 pantallas"
git push
```
