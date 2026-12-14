# SENDA · Contexto de desarrollo (semana 4 a 6)

Resumen de lo que se hizo en la app desde la Fase I, para quien baje los cambios (`git pull`) y necesite saber qué
cambió y por qué. Todo está en la rama `main`. Corre con `cd app && flutter pub get && flutter run`.

## Qué pasó, en orden

| Commit | Asignación | Qué hizo |
|---|---|---|
| `f30cd65`, `9de8d80` | **GPE S4** · Estado y navegación | Lista → detalle de «¿Dónde estudiar?» |
| `747c28d` | **GTA S4** · Refactor Stateful/Stateless | Estado donde hace falta, widgets en `lib/widgets/` |
| `9f58354`, `b6ed107` | **GPE S6** · Tema claro/oscuro y diseño adaptable | Tema único, modo oscuro, pantallas adaptables |

### 1. GPE S4 · Navegación y estado (pantallas de Steven)

- `DondeEstudiarScreen` abre `DetalleOfertaScreen` con `Navigator.push(MaterialPageRoute)` y le pasa la `Oferta` por el
  constructor (`required`). Un doble toque abre un solo detalle (`_abriendoDetalle`).
- El detalle tiene el botón **«Guardar en mis opciones»** (`POST /ofertas/{id}/guardada` en la API simulada). Mientras
  envía queda deshabilitado y se revisa `mounted` después del `await`.
- El cambio vuelve a la lista con **`Navigator.pop(oferta)`** (opción A de la tarea): `PopScope` con `canPop` según haya
  cambios. La lista lo recibe con `await`, ignora `null`, reemplaza la oferta en su `setState` y muestra el SnackBar.
- Dónde vive cada dato: lista y filtro en el State de «¿Dónde estudiar?»; la oferta que se ve (y si está guardada) en el
  State del detalle; «enviando» solo en el botón.
- Nota para iPhone: con `PopScope(canPop: false)` el gesto de deslizar desde el borde no funciona tras guardar (límite de
  Flutter en iOS). En Android el gesto atrás sí devuelve el cambio.
- Cada integrante debe conectar su pantalla con otra y agregar su parte al **diagrama de navegación del README**.

### 2. GTA S4 · Refactor (pantallas de Steven)

- El valor del slider de presupuesto bajó a `SliderPresupuesto` (`StatefulWidget`): mover el slider ya no reconstruye la
  pantalla ni las tarjetas. Se sincroniza con `didUpdateWidget` cuando el padre cambia el filtro.
- Los métodos `_panelFiltros()`, `_chip()`, `_resultados()`, `_pantalla()` y `_cuerpo()` pasaron a widgets:
  `PanelFiltros`, `ChipFiltro`, `TarjetaOferta`, `DetalleOfertaCuerpo`, `FilaDato`, `BotonGuardar`.
- El código repetido quedó en `EtiquetaTipoOferta` y `CifraCosto`.
- Los widgets nuevos están en **`app/lib/widgets/`**. Esa carpeta es para widgets propios reutilizables.
- Para tu propia pantalla (Maria/Aurora): la receta es la misma; busca estado en la raíz que solo usa una hoja, métodos
  `_buildX()` y clases duplicadas.

### 3. GPE S6 · Tema y diseño adaptable (todo el grupo)

**Tema.** `app/lib/tema/tema_app.dart` es el único archivo de tema:

- `colorCliente` (verde #3F7A24) es la semilla; `temaClaro` y `temaOscuro` salen de `_construirTema`.
- `main.dart` usa `theme: temaClaro`, `darkTheme: temaOscuro`, `themeMode: ThemeMode.system`.
- **Ya no existe `SendaColores`.** Los colores se piden así:
  - Roles del tema: `context.colores.primary`, `.onSurface`, `.onSurfaceVariant`, `.outlineVariant`,
    `.surfaceContainerLow` (fondo de tarjetas), `.secondaryContainer`, `.error`, etc.
  - Colores de categoría (RIASEC, integrantes, tipo de institución): `ThemeExtension` `SendaAcentos`, con
    `context.acentos.fondo(Acento.lila)` y `context.acentos.texto(Acento.lila)`. `TipoRiasec` e `Integrante` guardan un
    `Acento`, ya no colores sueltos.
- `SendaTexto.titulo/cuerpo` (en `lib/core/tema.dart`) solo fijan fuente, tamaño y peso; **no fijan color**, así que el
  texto hereda `onSurface` y se ve bien en claro y oscuro. Si pasas `color:`, que sea un rol del tema.
- Regla: **no usar `Color(0x…)` ni `Colors.…` en pantallas.** La única excepción es `Colors.transparent` en el radar.
- Las pruebas de widgets deben envolver la pantalla con `MaterialApp(theme: temaClaro, ...)`; sin el tema, la
  extensión `SendaAcentos` no existe y falla.

**Diseño adaptable.**

| Pantalla | Herramienta | Umbral | Qué cambia |
|---|---|---|---|
| Inicio (`inicio_demo_screen.dart`) | `MediaQuery.sizeOf` | 600 | `NavigationBar` abajo; desde 600, `NavigationRail`. `GlobalKey` en el `IndexedStack` conserva el estado |
| ¿Dónde estudiar? | `LayoutBuilder` | 840 | Filtros a la izquierda y lista a la derecha |
| Sesión con el tutor | `LayoutBuilder` | 560 de alto | Con poca altura el encabezado se desplaza con el chat y las opciones se limitan al 30 % del alto |

La pantalla principal ahora tiene 4 pestañas (Inicio, María, Aurora, Steven); cada una muestra el menú de ese integrante.
Los umbrales 600 y 840 son los de las clases de ventana de Material 3.

**Robustez y contraste.**

- `app/test/adaptable_test.dart` abre las 7 pantallas en vertical (411×914), horizontal (914×411) y tableta (1280×800), en
  claro y oscuro, con letra al 100 % y 200 %. Falla si algo se desborda. Si tocas una pantalla, córrelo.
- Contraste medido con la fórmula WCAG (la de WebAIM): todo en 4.5:1 o más. Está en la tabla del README.
- Problemas que salieron y se corrigieron: el chat de Aurora se quedaba sin espacio en horizontal, la burbuja
  «Brote está escribiendo…» se desbordaba con letra grande, y el texto del selector de carrera no se veía en oscuro
  (faltaba color en `style`). Revisa tu pantalla en oscuro por el mismo motivo.

## Qué pantalla es de quién

| Integrante | Pantallas |
|---|---|
| María Guanca | Mis carreras · Ficha de carrera |
| Aurora Zhuma | Sesión con el tutor · Mini retos |
| Steven Chininin | ¿Dónde estudiar? · Detalle de institución · Inicio |

## Mapa rápido del código

```
app/lib/
  main.dart                      tema + themeMode.system
  tema/tema_app.dart             temaClaro, temaOscuro, SendaAcentos, context.colores / context.acentos
  core/                          tema.dart (solo tipografía), widgets.dart (TarjetaSenda, Etiqueta, ...), riasec.dart
  widgets/                       widgets de «¿Dónde estudiar?» y su detalle (S4)
  screens/                       maria/, aurora/, steven/, inicio_demo_screen.dart, menu_integrante_screen.dart
  services/                      API simulada (MockClient) y servicios
app/test/                        pantallas_test.dart (estados), adaptable_test.dart (S6)
```

## Cómo probar

```bash
cd app
flutter pub get
flutter analyze && flutter test          # 106 pruebas
flutter run --dart-define=PANTALLA=steven1   # maria1, aurora1, steven1 (o 2) abren una pantalla directa
```

Modo oscuro, letra grande y giro en Android (emulador o teléfono):

```bash
adb shell cmd uimode night yes            # o "no"
adb shell settings put system font_scale 2.0
adb shell settings put system accelerometer_rotation 0 && adb shell settings put system user_rotation 1   # 0 = vertical
```

## Pendiente / a tener en cuenta

- **Cada integrante defiende su pantalla** en GPE S6 (cambiar modo, girar, subir la letra, explicar una línea de su
  código). Conviene abrir tu pantalla en oscuro, en horizontal y con letra al máximo antes de la clase.
- La carpeta `app/ios/` **ya está en el repositorio** (desde el 14-dic-2026), sin equipo de firma: cada persona elige el
  suyo en Xcode. No subas ese cambio de `project.pbxproj`.
- Los PDF y el video de las entregas no se suben al repositorio.
- Contraste: se calculó con la fórmula WCAG; si el docente lo pide con Accessibility Scanner, hay que medirlo en un teléfono.
