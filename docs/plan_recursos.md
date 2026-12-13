# Plan de corrección de recursos · GTA S7 (Grupo 4 · Senda)

Revisión hecha sobre el commit `b38ba13` de `main`. El informe completo es `GTA_S7_Grupo_4.pdf`.

## Quién revisó qué

| Integrante | Pantallas | Recursos globales |
|---|---|---|
| María Guanca | Mis carreras · Ficha de carrera | Imágenes (`assets/images/`) y rutas de assets |
| Aurora Zhuma | Sesión con el tutor · Mini retos | Textos, ARB, plurales y formatos; ícono |
| Steven Chininin | ¿Dónde estudiar? · Detalle de institución · Inicio | `pubspec.yaml`, fuentes, tema, `main.dart`, tamaño del APK |

## Resultado de la lista (12 ítems)

| # | Ítem | Resultado |
|---|---|---|
| 1 | Carpetas de assets declaradas | ✅ Cumple |
| 2 | Rutas de assets en una clase de constantes | ❌ No cumple |
| 3 | Variantes 2.0x/3.0x o vectores | ❌ No cumple |
| 4 | Fotos no más grandes de lo necesario | ✅ Cumple |
| 5 | Recursos con transparencia en claro y oscuro | ➖ No aplica (no hay imágenes con transparencia: `brote.png` es RGB sin alfa; aun así se ve en claro y oscuro) |
| 6 | Sin assets sin uso | ✅ Cumple |
| 7 | Un archivo de fuente por peso, con `weight` | ❌ No cumple |
| 8 | Fuente aplicada desde el tema | ❌ No cumple |
| 9 | Textos visibles en ARB | ❌ No cumple |
| 10 | Plurales y formatos del idioma | ❌ No cumple |
| 11 | Delegados de localización en `MaterialApp` | ❌ No cumple |
| 12 | Ícono propio de la app | ❌ No cumple |

## Hallazgos priorizados

### 🔴 Alta

**H1 · Ítem 11: sin delegados de localización** · Responsable: **Steven** (primero; los demás dependen de esto)
- Evidencia: `app/lib/main.dart`: `MaterialApp` sin `localizationsDelegates` ni `supportedLocales`; `pubspec.yaml` sin `flutter_localizations`.
- Corrección:
  - `pubspec.yaml`: en `dependencies` agregar `flutter_localizations: { sdk: flutter }` e `intl: any`; en `flutter:` agregar `generate: true`.
  - Crear `app/l10n.yaml`:
    ```yaml
    arb-dir: lib/l10n
    template-arb-file: app_es.arb
    output-localization-file: app_localizations.dart
    ```
  - `main.dart`: `import 'l10n/app_localizations.dart';` (no usar `package:flutter_gen`, que Flutter retiró) y en `MaterialApp`:
    ```dart
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('es'), Locale('en')],
    ```
- Por qué alta: sin esto no funciona ningún ARB y los textos propios de Material salen en inglés.

**H2 · Ítem 9: 212 textos dentro de los widgets (incluye 4 tooltips)** · Responsables: **los tres, cada uno en sus pantallas**
- Evidencia: no existe `lib/l10n/`; conteo con `docs/contar_textos.sh`: Inicio 40, Mis carreras 20, Ficha 19, Sesión 10, Mini retos 14, ¿Dónde estudiar? 51, Detalle 35, compartidos 23.
- Corrección: crear `lib/l10n/app_es.arb` y `app_en.arb`, y cambiar cada literal por `AppLocalizations.of(context)!.clave`. Ejemplo: `etiquetaBoton: 'Reintentar'` → `etiquetaBoton: t.reintentar`, con `"reintentar": "Reintentar"` en `app_es.arb`.
- Por qué alta: la app solo puede existir en español.

### 🟡 Media

**H3 · Ítem 10: plurales, montos y fechas** · Responsables: **María** (plurales) y **Steven** (`formato.dart`)
- Evidencia: `'${carrera.semestres} semestres'` en `mis_carreras_screen.dart:312`, `tarjeta_oferta.dart:76` y `detalle_oferta.dart:58`; `usd()` hecho a mano en `core/formato.dart`; fecha cruda «2026-11» en `detalle_oferta.dart:157`.
- Corrección:
  - Plural en el ARB: `"semestres": "{n, plural, =1{1 semestre} other{{n} semestres}}"`.
  - Montos con `NumberFormat.currency(locale: Localizations.localeOf(context).toString(), name: 'USD ')`.
  - Fecha con `DateFormat.yMMMM(locale)`.

**H4 · Ítem 7: fuentes variables declaradas sin `weight`** · Responsable: **Steven**
- Evidencia: `pubspec.yaml` declara `Fredoka.ttf` y `NunitoSans.ttf` sin `weight`; son variables (eje `wght`).
- Corrección: archivos estáticos por peso usado, solo con caracteres latinos (se generan con fontTools: `varLib.instancer` + `pyftsubset`):
  ```yaml
  fonts:
    - family: Fredoka
      fonts:
        - asset: assets/fonts/Fredoka-SemiBold.ttf
          weight: 600
    - family: NunitoSans
      fonts:
        - asset: assets/fonts/NunitoSans-Medium.ttf
          weight: 500
        - asset: assets/fonts/NunitoSans-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/NunitoSans-Bold.ttf
          weight: 700
        - asset: assets/fonts/NunitoSans-ExtraBold.ttf
          weight: 800
        - asset: assets/fonts/NunitoSans-Black.ttf
          weight: 900
  ```
  Luego quitar `fontVariations` de `tema_app.dart` y `core/tema.dart`.
- Mejora medida: fuentes de 713 KB → 143 KB (comprimidas en el APK: 354 KB → 79 KB).

**H5 · Ítem 3: `brote.png` sin variantes de densidad** · Responsable: **María**
- Evidencia: `assets/images/brote.png` 512×512 sin `2.0x/` ni `3.0x/`; se dibuja entre 38 y 150 dp.
- Corrección: `assets/images/brote.webp` (160 px), `assets/images/2.0x/brote.webp` (320 px) y `assets/images/3.0x/brote.webp` (480 px). Pasan de 89 KB a 11,5 KB.

**H6 · Ítem 12: ícono por defecto de Flutter** · Responsable: **Aurora**
- Evidencia: `android/app/src/main/res/mipmap-*/ic_launcher.png` es el logo de Flutter.
- Corrección: agregar `flutter_launcher_icons` en `dev_dependencies` con `image_path: "assets/images/brote.png"` y `android: true`, y correr `dart run flutter_launcher_icons`.

### 🟢 Baja

**H7 · Ítem 8: fuente aplicada en cada `Text`** · Responsables: **cada uno en sus pantallas**; Steven en `tema_app.dart`
- Evidencia: 78 usos de `SendaTexto.titulo/cuerpo` en 13 archivos.
- Corrección: definir los estilos en `textTheme` (`tema_app.dart`) y usar `Theme.of(context).textTheme.titleLarge` y similares; quitar `fontFamily` de `SendaTexto`.

**H8 · Ítem 2: rutas de assets sueltas** · Responsable: **María**
- Evidencia: `lib/core/widgets.dart:56` y `lib/services/api_simulada.dart:95`.
- Corrección: crear `lib/core/recursos.dart`:
  ```dart
  class Recursos {
    static const brote = 'assets/images/brote.webp';
    static const api = 'assets/api/';
  }
  ```

## GPE S7 (jueves): corrección de prioridad alta por integrante

| Integrante | Qué hace | Pantalla |
|---|---|---|
| Steven Chininin | H1 completo (localización en `pubspec.yaml`, `l10n.yaml` y `main.dart`) y H2 en su pantalla. **Sube esto primero.** | ¿Dónde estudiar? |
| María Guanca | H2 en su pantalla (20 textos), con el plural de «semestres» (H3) | Mis carreras |
| Aurora Zhuma | H2 en su pantalla (10 textos y el tooltip «Enviar») | Sesión con el tutor |

## Tamaño medido (`flutter build apk --analyze-size --target-platform android-arm64`)

- APK release: **17,9 MB**. `flutter_assets`: **565 KB** (3,1 %). `lib/arm64-v8a` (motor y Dart AOT): 16 MB; `package:senda`: 160 KB.
- Con H4 (fuentes estáticas, solo latín), `flutter_assets` baja a unos 290 KB (−49 %) y el APK a unos 17,6 MB.
- Tarea extra (Steven, media): actualizar Android Gradle Plugin a 9.1.1 o más y Gradle a 9.5 o más. Hoy hay que compilar con `--android-skip-build-dependency-validation`.

## Indicador de escalabilidad (archivos que hay que tocar)

Hoy = medido en `b38ba13`. Después = proyección al aplicar este plan (todavía no implementado).

| Cambio | Hoy | Después (proyección) |
|---|---|---|
| (a) Logotipo | 6 (`brote.png` + 5 `ic_launcher.png`) | 1 (`brote.png` + `dart run flutter_launcher_icons`) |
| (b) Tipografía | 3 (`pubspec.yaml`, `tema_app.dart`, `core/tema.dart`) | 2 (`pubspec.yaml`, `tema_app.dart`) |
| (c) Botón «Reintentar» | 6 pantallas | 1 (`app_es.arb`) |

## Estado después de la GPE S7 (13-dic-2026)

| # | Ítem | Estado | Qué se hizo |
|---|---|---|---|
| 2 | Rutas de assets en una clase de constantes | ✅ Corregido | `lib/core/recursos.dart`: `Imagenes.brote`, `Imagenes.broteOscuro`, `Imagenes.broteSegun(context)` y `DatosApi.ruta()`. Ninguna pantalla escribe `'assets/…'` (lo comprueba `test/recursos_test.dart`). |
| 3 | Variantes 2.0x/3.0x | ✅ Corregido | `brote.webp` y `brote_oscuro.webp` de 160 px (base), 320 px (`2.0x/`) y 480 px (`3.0x/`). Las 6 imágenes pesan 20,6 KB en total; antes `brote.png` pesaba 89 KB. La fuente de 512 px quedó en `disenio/brote.png` (no se empaqueta). |
| 5 | Recursos con transparencia | ➖ Sigue sin aplicar | No hay imágenes con transparencia. Aparte, la GPE S7 pide el logotipo por modo: `BroteAvatar` elige la imagen con `Theme.of(context).brightness`. La versión oscura es Brote sobre un degradado de los verdes Bosque `#2F5D43` y Tinta `#1F4A33` de la paleta. |
| 7 | Un archivo de fuente por peso, con `weight` | ✅ Corregido | Fredoka 600 y Nunito Sans 400, 500, 600, 700, 800 y 900, estáticos y solo con caracteres latinos (fontTools). Pasan de 713 KB a 220 KB. Licencia SIL OFL 1.1 en `assets/fonts/OFL-*.txt`. Ya no se usa `fontVariations`. |
| 8 | Fuente aplicada desde el tema | 🟡 Parcial | `fontFamily: Fuentes.cuerpo` en el constructor de `ThemeData`. `SendaTexto` sigue fijando la familia en cada estilo, pero desde las constantes de `Fuentes` (`tema_app.dart`). |
| 9–11 | Textos, plurales y delegados | ✅ Corregido | 160 claves, cada una con su descripción en `app_es.arb`. `nOpciones` tiene plural con 0, 1 y varias. |
| 12 | Ícono propio | ✅ Corregido | `flutter_launcher_icons` con `disenio/brote.png` (`dart run flutter_launcher_icons`). |

Además (reto): menú de idioma en cada pantalla con un `ValueNotifier` (`idiomaElegido`) y la opción «Idioma del teléfono»; `res/xml/locales_config.xml` para el idioma por app de Android 13+; y la pantalla **Muestra tipográfica** (botón Tt de la portada o `--dart-define=PANTALLA=tipografia`).

Pruebas: `flutter test test/pantallas_test.dart test/adaptable_test.dart test/recursos_test.dart` → 231 aprobadas. `flutter analyze` → 0 errores y 0 advertencias.
