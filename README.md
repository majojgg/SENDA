# SENDA

Orientación vocacional con inteligencia artificial y minería de datos para estudiantes de 2.º y 3.º de bachillerato de Catacocha (Loja).
Proyecto integrador del quinto nivel · UIDE Sede Loja · Grupo 4 · Cliente piloto: Unidad Educativa Paltas.

**Equipo:** María Guanca · Aurora Zhuma · Steven Chininin

## Estructura del repositorio

| Carpeta | Contenido |
|---|---|
| `app/` | App Flutter (Android): la app de Senda (`lib/app/`) y las pantallas de la Fase I con API simulada |
| `backend/` | Cloud Functions en Python, reglas de Firestore y prompts del tutor (**Fase II: todavía vacío**) |
| `modelo/` | Cuaderno de Colab (KDD), modelos `.pkl` y perfiles de carreras en JSON (se va llenando) |
| `docs/` | Informe de la Fase I, figuras, capturas, vista previa de pantallas, generador del informe y la presentación (`docs/presentacion/index.html`, con su `guion.md`) |

Para ponerte al día con los cambios de las semanas 4 a 6 (navegación, refactor, tema y diseño adaptable) lee
[`docs/CONTEXTO_DESARROLLO.md`](docs/CONTEXTO_DESARROLLO.md).

## La app

Al abrirla: bienvenida → registro (con autorización del representante para menores) → **Senda** (saludo, reto rápido y camino
de cinco sesiones), **Brote** (sesión guiada), **Perfil** (radar RIASEC) y **Carreras** (top 3, ficha y «¿Dónde estudiar?»).
Sigue las pantallas del prototipo.

| Qué es real hoy | Qué falta (necesita servidor) |
|---|---|
| Cuenta en el teléfono (la contraseña se guarda con PBKDF2, nunca en claro) | Firebase Authentication y consentimiento firmado del representante |
| Perfil, top 3 y explicaciones calculados con las respuestas del estudiante; el avance se conserva | Random Forest y Firestore |
| Modo guiado sin IA | Tutor con Claude desde Cloud Functions |
| Aviso de apoyo (DECE y 911) ante frases de riesgo en el texto libre | Alerta al orientador y panel del DECE |
| Ofertas del dataset D4 y opciones guardadas | Actualización del catálogo sin publicar una versión nueva |

**Pendiente de validar antes de usarlo con estudiantes:** el cuestionario (`app/assets/datos/sesiones.json`, no es un test
psicométrico validado), el código Holland de cada carrera (`carreras.json`, provisional) y la lista de frases de riesgo
(`riesgo.json`). El catálogo solo tiene las 11 carreras con oferta registrada en D4.

**Cálculo.** Puntaje por tipo = lo elegido ÷ lo máximo que se podía elegir × 100. Afinidad = similitud de coseno entre el
perfil y el código de la carrera, ambos centrados en su media, llevada a 0–100. El presupuesto y la modalidad de la sesión 5
ponen primero las carreras al alcance.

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
flutter run              # abre la app de Senda
```

Si ya lo tienes clonado, antes de empezar: `git pull`. Si hay varios dispositivos, agrega `-d <id>` (el id sale en `flutter devices`).

Las pantallas de la Fase I (para las defensas) siguen disponibles:

```bash
flutter run --dart-define=PANTALLA=demo      # portada con los tres integrantes
flutter run --dart-define=PANTALLA=maria1    # María · Mis carreras
flutter run --dart-define=PANTALLA=aurora1   # Aurora · Sesión con el tutor
flutter run --dart-define=PANTALLA=steven1   # Steven · ¿Dónde estudiar?
```

**En Visual Studio Code:** abre la carpeta `SENDA` (la raíz del repositorio), elige el teléfono abajo a la derecha,
entra a «Ejecutar y depurar» (Ctrl+Shift+D), escoge tu pantalla en la lista (por ejemplo «María · Mis carreras») y pulsa F5.
La lista sale de `.vscode/launch.json`.

Con `maria`, `aurora` o `steven` (sin número) se abre el menú de las pantallas de esa persona; `maria2`, `aurora2` y
`steven2` abren la segunda pantalla de apoyo.

## Cómo correr el proyecto en un iPhone

Se necesita una Mac con Xcode. En el iPhone: Ajustes → Privacidad y seguridad → **Modo de desarrollador**.

1. Clona el repositorio, entra a `SENDA/app` y corre `flutter pub get`.
2. Abre `ios/Runner.xcworkspace` en Xcode → Runner → **Signing & Capabilities** → elige tu **Team** (tu cuenta de Apple).
   Si Xcode dice que el identificador `ec.edu.uide.senda` no está disponible, cámbialo (por ejemplo, `ec.edu.uide.senda.tunombre`).
3. Conecta el iPhone por cable y corre:

```bash
flutter run --release
```

No subas al repositorio el cambio de `project.pbxproj` con tu equipo. Con una cuenta de Apple gratuita la app deja de abrir a
los 7 días y hay que instalarla otra vez.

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

## GPE S6 · Tema claro/oscuro y diseño adaptable

**Tema.** Un solo archivo para el grupo, [`app/lib/tema/tema_app.dart`](app/lib/tema/tema_app.dart): la semilla es el verde de
Senda (`colorCliente`, #3F7A24) y `temaClaro` y `temaOscuro` salen de la misma función `_construirTema`. En `main.dart`:
`theme: temaClaro`, `darkTheme: temaOscuro` y `themeMode: ThemeMode.system`. Las pantallas ya no usan `Color(0x…)` ni
`Colors.…`: cada color es un rol de `Theme.of(context).colorScheme` (atajo `context.colores`) o un acento de la
`ThemeExtension` `SendaAcentos` (tipos RIASEC, integrantes, tipo de institución), que tiene versión clara y oscura.
La única excepción es `Colors.transparent` en el radar de «Mis carreras», que oculta la escala y no es un color de la paleta.

**Diseño adaptable.**

| Pantalla | Herramienta | Umbral | Qué cambia |
|---|---|---|---|
| Inicio (principal) | `MediaQuery.sizeOf` | 600 | `NavigationBar` abajo por debajo de 600; `NavigationRail` desde 600. La pila de pestañas tiene `GlobalKey` y conserva su estado al pasar de barra a riel |
| ¿Dónde estudiar? | `LayoutBuilder` | 840 | Desde 840 los filtros quedan en una columna de 340 a la izquierda y la lista a la derecha |
| Sesión con el tutor | `LayoutBuilder` | 560 de alto | Con poca altura (horizontal, teclado o letra grande) el encabezado se desplaza con el chat y las opciones se limitan al 30 % del alto |

600 y 840 son los límites de las clases de ventana de Material 3 (compacta, mediana, expandida). Se decide por el espacio
disponible, no por el tipo de dispositivo.

**Robustez.** `app/test/adaptable_test.dart` abre las 7 pantallas en vertical (411×914), horizontal (914×411) y tableta
(1280×800), en claro y en oscuro, con letra al 100 % y al 200 %: 84 casos sin desbordes. Todas las pantallas usan
`SafeArea` en el `body`.

**Contraste** (fórmula WCAG 2.x, la misma del verificador de WebAIM; mínimo AA 4.5:1 para texto normal):

| Elemento | Claro (texto / fondo) | Razón | Oscuro (texto / fondo) | Razón |
|---|---|---|---|---|
| Texto principal sobre fondo | #1F4A33 / #F7FBF1 | 9.60:1 | #E1E4D9 / #11140F | 14.42:1 |
| Texto secundario sobre fondo | #4F6B59 / #F7FBF1 | 5.59:1 | #C3C8BB / #11140F | 10.88:1 |
| Texto principal sobre tarjeta | #1F4A33 / #FFFFFF | 10.07:1 | #E1E4D9 / #191D16 | 13.27:1 |
| Texto secundario sobre tarjeta | #4F6B59 / #FFFFFF | 5.87:1 | #C3C8BB / #191D16 | 10.01:1 |
| Títulos verdes sobre fondo | #3F7A24 / #F7FBF1 | 4.98:1 | #A9D291 / #11140F | 10.89:1 |
| Texto de botón (onPrimary/primary) | #FFFFFF / #3F7A24 | 5.22:1 | #173807 / #A9D291 | 7.67:1 |
| Cifras (onSecondaryContainer) | #2F5D43 / #EEF5E4 | 6.80:1 | #D8E7CB / #3E4A36 | 7.25:1 |
| Aviso de error (onErrorContainer) | #93000A / #FFDAD6 | 7.24:1 | #FFDAD6 / #93000A | 7.24:1 |
| Etiqueta verde | #2A6E33 / #D5EBC2 | 4.88:1 | #D5EBC2 / #112C14 | 11.83:1 |
| Etiqueta celeste | #1F6A99 / #CFE5F5 | 4.52:1 | #CFE5F5 / #0C2A3D | 11.39:1 |
| Etiqueta lila | #5A3FA0 / #E3DBF4 | 5.92:1 | #E3DBF4 / #241940 | 12.18:1 |
| Etiqueta amarillo | #7A5A00 / #FBEFC0 | 5.53:1 | #FBEFC0 / #312400 | 13.18:1 |
| Etiqueta durazno | #933F24 / #F8D3C8 | 5.09:1 | #F8D3C8 / #3B190E | 11.37:1 |
| Etiqueta rosa | #A8324E / #F9D0D6 | 4.65:1 | #F9D0D6 / #43141F | 11.04:1 |

**Quién trabajó cada pantalla**

| Integrante | Pantallas |
|---|---|
| María Guanca | Mis carreras · Ficha de carrera |
| Aurora Zhuma | Sesión con el tutor · Mini retos |
| Steven Chininin | ¿Dónde estudiar? · Detalle de institución · Inicio (navegación adaptable) |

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
