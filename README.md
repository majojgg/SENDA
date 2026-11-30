# SENDA

Orientación vocacional con inteligencia artificial y minería de datos para estudiantes de 2.º y 3.º de bachillerato de Catacocha (Loja).
Proyecto integrador del quinto nivel · UIDE Sede Loja · Grupo 4 · Cliente piloto: Unidad Educativa Paltas.

**Equipo:** María Guanca · Aurora Zhuma · Steven Chininin

## Estructura del repositorio

| Carpeta | Contenido |
|---|---|
| `app/` | App Flutter (Android). Fase I: pantallas con API simulada |
| `backend/` | Cloud Functions en Python, reglas de Firestore y prompts del tutor (**Fase II: todavía vacío**) |
| `modelo/` | Cuaderno de Colab (KDD), modelos `.pkl` y perfiles de carreras en JSON (se va llenando) |
| `docs/` | Informe de la Fase I, figuras, capturas, vista previa de pantallas, generador del informe y la presentación (`docs/presentacion/index.html`, con su `guion.md`) |

## Requisitos

| Para | Necesitas |
|---|---|
| La app (Fase I) | **Flutter SDK 3.x** (con Dart), **Android Studio** o las herramientas de línea de comandos de Android, un teléfono Android con cable USB (o un emulador) y **Git** |
| El backend (Fase II) | **Firebase CLI** y **Python 3.11** (aún no hacen falta para correr la app) |
| Regenerar el informe | Python 3 y `pip install python-docx` |

Comprueba tu instalación con `flutter doctor`.

## Cómo correr el proyecto en un teléfono Android

1. En el teléfono: Ajustes → Acerca del teléfono → toca 7 veces «Número de compilación» →
   Opciones de desarrollador → activa **Depuración USB**.
2. Conecta el teléfono por cable USB y acepta el aviso «¿Permitir depuración USB?».
3. En una terminal:

```bash
git clone https://github.com/majojgg/SENDA.git
cd SENDA/app
flutter pub get
flutter devices          # el teléfono debe aparecer en la lista
flutter run              # abre la portada con los tres integrantes
```

Si ya lo tienes clonado, antes de empezar: `git pull`. Si hay varios dispositivos, agrega `-d <id>` (el id sale en `flutter devices`).

Para ir directo a tu pantalla, sin pasar por la portada:

```bash
flutter run --dart-define=PANTALLA=maria1    # María · Mis carreras
flutter run --dart-define=PANTALLA=aurora1   # Aurora · Sesión con el tutor
flutter run --dart-define=PANTALLA=steven1   # Steven · ¿Dónde estudiar?
```

**En Visual Studio Code:** abre la carpeta `SENDA` (la raíz del repositorio), elige el teléfono abajo a la derecha,
entra a «Ejecutar y depurar» (Ctrl+Shift+D), escoge tu pantalla en la lista (por ejemplo «María · Mis carreras») y pulsa F5.
La lista sale de `.vscode/launch.json`.

Con `maria`, `aurora` o `steven` (sin número) se abre el menú de las pantallas de esa persona; `maria2`, `aurora2` y
`steven2` abren la segunda pantalla de apoyo.

## Las pantallas

Cada integrante tiene su carpeta en `app/lib/screens/` con su pantalla y una guía `LEEME.md`
(cómo correrla, cómo mostrar los 4 estados y qué capturas entregar).

| Integrante | Carpeta y guía | Pantalla de la Fase I | Pantalla de apoyo |
|---|---|---|---|
| María Guanca | [`maria/`](app/lib/screens/maria/LEEME.md) | Mis carreras (radar + top 3) | Ficha de carrera |
| Aurora Zhuma | [`aurora/`](app/lib/screens/aurora/LEEME.md) | Sesión con el tutor (chat) | Mini retos de profesiones |
| Steven Chininin | [`steven/`](app/lib/screens/steven/LEEME.md) | ¿Dónde estudiar? | Detalle de institución |

Cada pantalla muestra los estados **carga, error, vacío y con datos**. En la esquina superior derecha hay un ícono
de frasco (modo de demostración) para cambiar el modo de la API simulada y verlos en el teléfono.
Vista previa de cada pantalla (4 estados): [`docs/vista_previa/`](docs/vista_previa)
(`hoja_maria.png`, `hoja_aurora.png`, `hoja_steven.png`; son imágenes hechas en la computadora, no capturas del teléfono).

## Diagrama de navegación

Cajas = pantallas; cada flecha lleva el dato que viaja. Cada integrante agrega aquí su parte.

```mermaid
flowchart LR
  subgraph Steven
    L["¿Dónde estudiar?<br/>(lista de ofertas)"] -- "push · Oferta (constructor, required)" --> D["Detalle de institución"]
    D -- "pop · Oferta actualizada (guardada) o null" --> L
    D -. "POST /ofertas/{id}/guardada" .-> API[(API)]
  end
```

- **Steven:** la lista abre el detalle con `Navigator.push(MaterialPageRoute)` pasando la `Oferta`. En el detalle se
  marca «Guardar en mis opciones» (el botón se deshabilita mientras se envía). Al volver con la flecha o con el
  gesto atrás de Android, `PopScope` devuelve la oferta con `Navigator.pop(oferta)`; la lista la recibe con `await`,
  revisa `mounted`, ignora `null`, actualiza la tarjeta («En mis opciones») y muestra el SnackBar.

## API simulada o API real

Por defecto la app usa una **API simulada**: las pantallas llaman con `package:http` a rutas REST
(`GET /perfil/{codigo}`, `GET /chat/historial`, `POST /chat`, `GET /ofertas`, `POST /ofertas/{id}/guardada`, entre otras) y un `MockClient`
(`app/lib/services/api_simulada.dart`) responde con los JSON de `app/assets/api/`, con retardo artificial.
Los datos de María y Aurora son de ejemplo del prototipo; los de Steven salen del dataset D4 (nov-2026) y los
campos `null` se muestran como «consultar».

Para apuntar la app a un backend **real** (cuando exista, en la Fase II) solo se pasa su URL:

```bash
flutter run --dart-define=API_URL=https://tu-backend.example.com
```

Con `API_URL` la app usa `http.Client()` de verdad y deja de usar la simulada. Hoy **no hay backend desplegado**.

## Pruebas

```bash
cd app
flutter analyze
flutter test
```

## Capturas de la Fase I

Las capturas del informe se leen de `docs/capturas/` con este nombre: `maria_1_carga.png`, `maria_1_error.png`,
`maria_1_vacio.png`, `maria_1_datos.png` (igual con `aurora_1_…` y `steven_1_…`). Si una captura no existe,
el informe usa la vista previa de `docs/vista_previa/`. Para regenerar el informe: `python docs/informe/generar_informe.py`.

## Reglas del proyecto

Senda orienta, no diagnostica y no decide. En desarrollo solo se usan datos ficticios; a la IA solo llega texto
anónimo.
